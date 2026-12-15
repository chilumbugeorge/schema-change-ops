"""Apply a set of migrations to one cluster, safely and resumably."""

from __future__ import annotations

import logging
import time
from dataclasses import dataclass, field
from enum import StrEnum

from schema_change_ops.config.credentials import CredentialProvider
from schema_change_ops.config.inventory import Cluster, ResolvedEndpoint, resolve_endpoint
from schema_change_ops.config.settings import Settings
from schema_change_ops.db.changelog import Audit, Changelog, ChangelogRecord, ChangelogStatus
from schema_change_ops.db.connection import Connector, Database, error_code
from schema_change_ops.domain.models import (
    AlterStrategy,
    Engine,
    Environment,
    Migration,
    checksum_text,
)
from schema_change_ops.errors import ExecutionError, SchemaOpsError
from schema_change_ops.execution.plan import (
    MigrationPlan,
    Step,
    StepAction,
    build_plan,
    is_index_only,
    online_index_sql,
    pt_osc_spec,
    requested_algorithm,
)
from schema_change_ops.execution.ptosc import PtOscExecutor
from schema_change_ops.governance.policy import script_findings
from schema_change_ops.governance.settings import GovernanceSettings
from schema_change_ops.safety.checks import (
    CheckResult,
    advisory_lock,
    check_engine,
    check_replica_lag,
    check_table_size,
    check_writable_primary,
)
from schema_change_ops.sql.statements import Statement

logger = logging.getLogger(__name__)

ER_PARSE_ERROR = 1064

# Errors meaning "this ALTER cannot be done with ALGORITHM=INSTANT" (or could not get the
# metadata lock in time). Nothing was changed, so the statement can go to pt-osc instead.
INSTANT_REFUSED = {
    1205,  # ER_LOCK_WAIT_TIMEOUT: metadata lock not granted within the short wait
    1845,  # ER_ALTER_OPERATION_NOT_SUPPORTED
    1846,  # ER_ALTER_OPERATION_NOT_SUPPORTED_REASON
    4092,  # ER_INNODB_MAX_ROW_VERSION (MySQL: too many instant changes on the table)
    4170,  # ER_INNODB_INSTANT_ADD_NOT_SUPPORTED_MAX_SIZE (MySQL)
}


class FileOutcome(StrEnum):
    APPLIED = "applied"
    ALREADY_EXECUTED = "already-executed"
    PENDING = "pending"
    FAILED = "failed"
    BLOCKED = "blocked"
    DRIFTED = "drifted"  # recorded as executed, but the file has changed since


class ClusterStatus(StrEnum):
    SUCCEEDED = "succeeded"
    UP_TO_DATE = "up-to-date"
    PLANNED = "planned"
    FAILED = "failed"
    ABORTED = "aborted"


@dataclass(frozen=True, slots=True)
class ApplyOptions:
    run_id: str
    dry_run: bool = False
    allow_destructive: bool = False
    strategy: AlterStrategy | None = None
    # Recorded in the changelog and its history for every file this run touches.
    git_sha: str | None = None
    gate_override: str | None = None


@dataclass(slots=True)
class FileResult:
    file: str
    ticket: str
    outcome: FileOutcome
    detail: str = ""
    steps: list[str] = field(default_factory=list)
    duration_ms: int = 0


@dataclass(slots=True)
class ClusterResult:
    cluster: str
    status: ClusterStatus
    host: str = ""
    error: str | None = None
    checks: list[CheckResult] = field(default_factory=list)
    files: list[FileResult] = field(default_factory=list)

    @property
    def failed(self) -> bool:
        return self.status in {ClusterStatus.FAILED, ClusterStatus.ABORTED}


def static_problems(
    plan: MigrationPlan,
    env: Environment,
    governance: GovernanceSettings,
    *,
    allow_destructive: bool,
) -> list[str]:
    """Problems found by reading the file alone, before any connection is made.

    Lint errors always block. Governance rules block at the severity configured for
    ``env``; rules waived by ``--allow-destructive`` stop blocking when it is passed.
    """
    problems = [str(finding) for finding in plan.lint.errors]
    findings = script_findings(
        plan.lint.script, env, governance, allow_destructive=allow_destructive
    )
    problems += [str(finding) for finding in findings if finding.blocks_apply]
    return problems


def describe_step(step: Step) -> str:
    return f"[{step.action.value}] {step.statement.summary}"


class ClusterMigrator:
    def __init__(
        self,
        settings: Settings,
        connector: Connector,
        credentials: CredentialProvider,
        pt_osc: PtOscExecutor,
    ) -> None:
        self._settings = settings
        self._connector = connector
        self._credentials = credentials
        self._pt_osc = pt_osc

    def run(
        self,
        cluster: Cluster,
        env: Environment,
        migrations: list[Migration],
        options: ApplyOptions,
    ) -> ClusterResult:
        result = ClusterResult(cluster=cluster.name, status=ClusterStatus.FAILED)
        try:
            self._run(cluster, env, migrations, options, result)
        except SchemaOpsError as exc:
            result.status = ClusterStatus.FAILED
            result.error = str(exc)
        except Exception as exc:
            logger.exception("unexpected failure on %s", cluster.name)
            result.status = ClusterStatus.FAILED
            result.error = f"{type(exc).__name__}: {exc}"
        return result

    def _run(
        self,
        cluster: Cluster,
        env: Environment,
        migrations: list[Migration],
        options: ApplyOptions,
        result: ClusterResult,
    ) -> None:
        env_settings = self._settings.environment(env)
        endpoint = resolve_endpoint(cluster, env, env_settings)
        result.host = endpoint.primary
        strategy = options.strategy or env_settings.alter_strategy
        plans = [build_plan(migration, cluster.engine, strategy) for migration in migrations]
        blocked = False
        for plan in plans:
            problems = static_problems(
                plan, env, self._settings.governance, allow_destructive=options.allow_destructive
            )
            if problems:
                blocked = True
                result.files.append(
                    FileResult(
                        plan.migration.filename,
                        plan.migration.ticket,
                        FileOutcome.BLOCKED,
                        "; ".join(problems),
                    )
                )
        if blocked:
            result.error = "migration files failed validation; nothing was changed"
            return

        db = self._connector.connect(endpoint.primary, endpoint.port, env)
        try:
            result.checks += [
                check_engine(db, cluster.engine),
                check_writable_primary(db, cluster.engine),
            ]
            if self._checks_failed(result):
                return
            with advisory_lock(db, self._settings.lock_name):
                self._migrate(db, env, endpoint, plans, options, result, cluster.engine)
        finally:
            db.close()

    @staticmethod
    def _checks_failed(result: ClusterResult) -> bool:
        failures = [check.detail for check in result.checks if not check.passed]
        if failures:
            result.error = "; ".join(failures)
        return bool(failures)

    def _migrate(
        self,
        db: Database,
        env: Environment,
        endpoint: ResolvedEndpoint,
        plans: list[MigrationPlan],
        options: ApplyOptions,
        result: ClusterResult,
        cluster_engine: Engine,
    ) -> None:
        env_settings = self._settings.environment(env)
        changelog = Changelog(db, self._settings.metadata_database)
        known = changelog.exists()
        todo: list[tuple[MigrationPlan, ChangelogRecord | None]] = []
        for plan in plans:
            migration = plan.migration
            record = changelog.get(migration.ticket, migration.filename) if known else None
            if record is not None and record.executed:
                if record.checksum and record.checksum != plan.checksum:
                    result.files.append(
                        FileResult(
                            migration.filename,
                            migration.ticket,
                            FileOutcome.BLOCKED,
                            "the file changed after it was executed on this cluster; "
                            "create a new migration instead of editing an applied one",
                        )
                    )
                    result.error = f"{migration.filename} drifted from what was executed"
                    return
                result.files.append(
                    FileResult(migration.filename, migration.ticket, FileOutcome.ALREADY_EXECUTED)
                )
            else:
                todo.append((plan, record))

        if not todo:
            result.status = ClusterStatus.UP_TO_DATE
            return

        if env_settings.check_replica_lag:
            result.checks.append(
                check_replica_lag(
                    self._connector, endpoint, env, env_settings.max_replica_lag_seconds
                )
            )
            if self._checks_failed(result):
                return

        self._report_table_sizes(db, cluster_engine, endpoint, [plan for plan, _ in todo], result)

        if options.dry_run:
            for plan, record in todo:
                resume = self._resume_point(plan, record)
                detail = f"resumes at statement {resume + 1}" if resume else ""
                result.files.append(
                    FileResult(
                        plan.migration.filename,
                        plan.migration.ticket,
                        FileOutcome.PENDING,
                        detail,
                        [describe_step(step) for step in plan.steps],
                    )
                )
            result.status = ClusterStatus.PLANNED
            return

        changelog.bootstrap()
        # Every DDL waits at most this long for a metadata lock. While a DDL waits, new
        # queries on the table queue behind it, so a long wait is an outage.
        db.execute(
            "SET SESSION lock_wait_timeout = %s", (env_settings.ddl_lock_wait_timeout_seconds,)
        )
        user = self._credentials.credentials(env).user
        for position, (plan, record) in enumerate(todo):
            file_result = self._apply(db, env, endpoint, changelog, plan, record, user, options)
            result.files.append(file_result)
            if file_result.outcome is FileOutcome.FAILED:
                result.error = f"{file_result.file}: {file_result.detail}"
                for later, _ in todo[position + 1 :]:
                    result.files.append(
                        FileResult(
                            later.migration.filename,
                            later.migration.ticket,
                            FileOutcome.BLOCKED,
                            "not attempted because an earlier file failed",
                        )
                    )
                return
        result.status = ClusterStatus.SUCCEEDED

    def _report_table_sizes(
        self,
        db: Database,
        engine: Engine,
        endpoint: ResolvedEndpoint,
        plans: list[MigrationPlan],
        result: ClusterResult,
    ) -> None:
        """Add the size of the tables pt-osc may rebuild to the checks. It never blocks."""
        check = self._table_size_check(db, engine, plans)
        if check is None:
            return
        result.checks.append(check)
        if check.warning:
            logger.warning(
                "large table for pt-osc; check free disk",
                extra={"cluster_host": endpoint.primary, "detail": check.detail},
            )

    def _table_size_check(
        self, db: Database, engine: Engine, plans: list[MigrationPlan]
    ) -> CheckResult | None:
        """Size of every existing table a pt-osc step may rebuild, or None when none will."""
        policy = self._settings.pt_osc
        if policy.table_size_warning_gb is None:
            return None
        tables = {
            (step.schema, step.statement.table): None
            for plan in plans
            for step in plan.steps
            if step.action in {StepAction.PT_OSC, StepAction.INSTANT_OR_PT_OSC}
            and step.schema
            and step.statement.table
        }
        if not tables:
            return None
        return check_table_size(
            db,
            engine,
            list(tables),
            warn_bytes=int(policy.table_size_warning_gb * 1024**3),
            space_factor=policy.free_space_factor,
        )

    @staticmethod
    def _resume_point(plan: MigrationPlan, record: ChangelogRecord | None) -> int:
        """Statements already completed by an earlier, interrupted run of the same file."""
        if record is None or record.checksum != plan.checksum:
            return 0
        return min(record.statements_done, len(plan.steps))

    def _apply(
        self,
        db: Database,
        env: Environment,
        endpoint: ResolvedEndpoint,
        changelog: Changelog,
        plan: MigrationPlan,
        record: ChangelogRecord | None,
        user: str,
        options: ApplyOptions,
    ) -> FileResult:
        migration = plan.migration
        resume = self._resume_point(plan, record)
        changelog.start(
            ticket=migration.ticket,
            schema=plan.schema,
            executed_by=user,
            command=plan.command,
            migration_file=migration.filename,
            checksum=plan.checksum,
            statements_done=resume,
            run_id=options.run_id,
            audit=Audit(
                git_sha=options.git_sha,
                override_reason=options.gate_override,
                waived_rules=self._waived_rules(plan, env, options),
            ),
        )
        done = resume
        started = time.monotonic()
        outcome = FileResult(migration.filename, migration.ticket, FileOutcome.APPLIED)
        try:
            for step in plan.steps:
                position = step.statement.index
                if position < resume and not step.is_session_state:
                    continue
                logger.info(
                    "executing statement",
                    extra={
                        "cluster_host": endpoint.primary,
                        "ticket": migration.ticket,
                        "migration_file": migration.filename,
                        "statement": position + 1,
                        "action": step.action.value,
                    },
                )
                outcome.steps.append(self._execute(db, env, endpoint, step))
                if position >= resume:
                    done = position + 1
                    changelog.progress(migration.ticket, migration.filename, done)
        except Exception as exc:
            outcome.outcome = FileOutcome.FAILED
            outcome.detail = str(exc)
            outcome.duration_ms = int((time.monotonic() - started) * 1000)
            changelog.finish(
                migration.ticket,
                migration.filename,
                ChangelogStatus.FAILED,
                outcome.duration_ms,
                str(exc),
                run_id=options.run_id,
                statements_done=done,
            )
            return outcome
        outcome.duration_ms = int((time.monotonic() - started) * 1000)
        changelog.finish(
            migration.ticket,
            migration.filename,
            ChangelogStatus.EXECUTED,
            outcome.duration_ms,
            run_id=options.run_id,
            statements_done=done,
        )
        return outcome

    def _waived_rules(
        self, plan: MigrationPlan, env: Environment, options: ApplyOptions
    ) -> tuple[str, ...]:
        findings = script_findings(
            plan.lint.script,
            env,
            self._settings.governance,
            allow_destructive=options.allow_destructive,
        )
        return tuple(dict.fromkeys(f.rule for f in findings if f.waived))

    def _execute(
        self, db: Database, env: Environment, endpoint: ResolvedEndpoint, step: Step
    ) -> str:
        """Run one step and describe what was actually done."""
        statement = step.statement
        if step.action is StepAction.DIRECT:
            if is_index_only(statement):
                sql = online_index_sql(statement, step.original or statement)
                db.execute(sql)
                return f"[{StepAction.DIRECT.value}] {' '.join(sql.split())[:120]}"
            db.execute(statement.text)
            return describe_step(step)
        if step.action is StepAction.INSTANT_OR_PT_OSC:
            refusal = self._try_instant(db, env, statement)
            if refusal is None:
                return f"[{StepAction.INSTANT.value}] {statement.summary}"
            logger.info(
                "ALGORITHM=INSTANT refused; falling back to pt-osc",
                extra={"cluster_host": endpoint.primary, "reason": refusal},
            )
            self._pt_osc_alter(env, endpoint, step)
            return f"[{StepAction.PT_OSC.value}] {statement.summary} (INSTANT refused: {refusal})"
        self._pt_osc_alter(env, endpoint, step)
        return describe_step(step)

    def _try_instant(self, db: Database, env: Environment, statement: Statement) -> str | None:
        """Run the ALTER with ALGORITHM=INSTANT. Returns why the server refused, or None."""
        sql = statement.text
        appended = requested_algorithm(statement) is None
        if appended:
            sql += ", ALGORITHM=INSTANT"
        timeout = self._settings.environment(env).instant_lock_wait_timeout_seconds
        rows = db.query("SELECT @@SESSION.lock_wait_timeout AS value")
        previous = int(rows[0]["value"]) if rows else None
        db.execute("SET SESSION lock_wait_timeout = %s", (timeout,))
        try:
            db.execute(sql)
        except Exception as exc:
            code = error_code(exc)
            # A few ALTER forms (partitioning, for example) take no ALGORITHM clause at all.
            appended_badly = appended and code == ER_PARSE_ERROR
            if code not in INSTANT_REFUSED and not appended_badly:
                raise
            message = exc.args[1] if len(exc.args) > 1 else str(exc)
            return f"{code} {message}"
        finally:
            if previous is not None:
                db.execute("SET SESSION lock_wait_timeout = %s", (previous,))
        return None

    def _pt_osc_alter(self, env: Environment, endpoint: ResolvedEndpoint, step: Step) -> None:
        statement = step.statement
        if not step.schema or not statement.table or not statement.alter_spec:
            raise ExecutionError(
                f"cannot work out the schema and table for pt-osc: {statement.summary}"
            )
        self._pt_osc.alter(
            self._credentials.credentials(env),
            endpoint,
            step.schema,
            statement.table,
            pt_osc_spec(statement),
        )

    def status(
        self, cluster: Cluster, env: Environment, migrations: list[Migration]
    ) -> ClusterResult:
        """Report which files are executed, failed or pending, without changing anything."""
        result = ClusterResult(cluster=cluster.name, status=ClusterStatus.FAILED)
        try:
            endpoint = resolve_endpoint(cluster, env, self._settings.environment(env))
            result.host = endpoint.primary
            db = self._connector.connect(endpoint.primary, endpoint.port, env)
        except SchemaOpsError as exc:
            result.error = str(exc)
            return result
        try:
            changelog = Changelog(db, self._settings.metadata_database)
            known = changelog.exists()
            pending = False
            for migration in migrations:
                record = changelog.get(migration.ticket, migration.filename) if known else None
                checksum = checksum_text(migration.read_text())
                if record is not None and record.executed:
                    drifted = record.checksum is not None and record.checksum != checksum
                    outcome = FileOutcome.DRIFTED if drifted else FileOutcome.ALREADY_EXECUTED
                elif record is not None and record.status == ChangelogStatus.FAILED:
                    outcome = FileOutcome.FAILED
                else:
                    outcome = FileOutcome.PENDING
                pending = pending or outcome is not FileOutcome.ALREADY_EXECUTED
                result.files.append(FileResult(migration.filename, migration.ticket, outcome))
            result.status = ClusterStatus.PLANNED if pending else ClusterStatus.UP_TO_DATE
        except Exception as exc:
            result.error = f"{type(exc).__name__}: {exc}"
        finally:
            db.close()
        return result
