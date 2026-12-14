"""Application services: the use cases the CLI exposes, free of any terminal concerns."""

from __future__ import annotations

import json
import uuid
from collections.abc import Mapping
from dataclasses import dataclass, replace
from functools import cached_property
from pathlib import Path

from schema_change_ops.config.credentials import CredentialProvider
from schema_change_ops.config.inventory import (
    Cluster,
    Inventory,
    Selection,
    load_inventory,
    resolve_endpoint,
)
from schema_change_ops.config.settings import Settings, load_settings
from schema_change_ops.db.connection import Connector
from schema_change_ops.domain.models import AlterStrategy, Engine, Environment, Migration
from schema_change_ops.errors import (
    GateError,
    GovernanceError,
    InvalidInputError,
    MigrationNotFoundError,
    SqlSyntaxError,
)
from schema_change_ops.execution.migrator import (
    ApplyOptions,
    ClusterMigrator,
    ClusterResult,
    FileOutcome,
    static_problems,
)
from schema_change_ops.execution.plan import build_plan
from schema_change_ops.execution.ptosc import PtOscExecutor
from schema_change_ops.fleet.runner import FleetReport, FleetRunner, Listener, utc_now
from schema_change_ops.governance.policy import (
    CheckoutState,
    PolicyFinding,
    plans_alter,
    run_findings,
    script_findings,
)
from schema_change_ops.sql.statements import Script, parse_script
from schema_change_ops.store.promotion import gate_violations, promotion_problems
from schema_change_ops.store.repository import MigrationStore

NOMAD_TOOLS_NAMESPACE = "dba-tools-db"

Work = list[tuple[Cluster, list[Migration]]]


def parse_script_safely(migration: Migration) -> Script | None:
    """The parsed file, or None when it cannot be read; lint reports that case itself."""
    try:
        return parse_script(migration.read_text())
    except SqlSyntaxError:
        return None


def environment_from_nomad(environ: Mapping[str, str]) -> Environment | None:
    """Inside the DBA tools Nomad job the environment is fixed by the job, not the operator."""
    if environ.get("NOMAD_NAMESPACE") != NOMAD_TOOLS_NAMESPACE:
        return None
    parts = environ.get("NOMAD_META_ENVIRONMENT", "").split("-")
    if len(parts) < 2:
        return None
    try:
        return Environment(parts[1].lower())
    except ValueError:
        return None


@dataclass
class Workspace:
    """A checkout of this repository: settings, inventory and migration files."""

    root: Path

    @cached_property
    def settings(self) -> Settings:
        return load_settings(self.root / "config" / "settings.yaml")

    @cached_property
    def inventory(self) -> Inventory:
        return load_inventory(self.root / "config" / "inventory")

    @cached_property
    def store(self) -> MigrationStore:
        return MigrationStore(self.root / "migrations")

    @property
    def reports_dir(self) -> Path:
        return self.root / "reports"

    def target_engine(self, target: str) -> Engine:
        """The dialect a file must satisfy: MySQL as soon as any member cluster runs MySQL."""
        engines = {cluster.engine for cluster in self.inventory.resolve_target(target)}
        return Engine.MYSQL if Engine.MYSQL in engines else Engine.MARIADB

    def inventory_problems(self) -> list[str]:
        """Migration folders that name a target the inventory does not know."""
        problems = []
        for env in self.settings.promotion_order:
            for target in sorted({target for target, _ in self.store.tickets(env)}):
                if not self.inventory.is_target(target):
                    problems.append(
                        f"migrations/{env.value}/{target} is not a cluster or group "
                        "in the inventory"
                    )
        return problems

    def promotion_problems(self, paths: list[str] | None = None) -> dict[str, list[str]]:
        """Migrations that skipped an environment, by folder.

        With ``paths``, only the tickets those files belong to are checked, in every
        environment: changing the DEV file of a ticket can invalidate its UAT copy.
        """
        root = self.store.root
        tickets: set[tuple[str, str]] | None = None
        if paths is not None:
            tickets = set()
            for path in paths:
                try:
                    parts = (self.root / path).resolve().relative_to(root.resolve()).parts
                except ValueError:
                    raise InvalidInputError(f"{path} is not inside the migrations folder") from None
                if len(parts) >= 4:
                    tickets.add((parts[1], parts[2]))
        problems: dict[str, list[str]] = {}
        for env in self.settings.promotion_order:
            for target, ticket in self.store.tickets(env):
                if tickets is not None and (target, ticket) not in tickets:
                    continue
                files = self.store.migrations(env, ticket, target)
                found = promotion_problems(self.store, self.settings, env, files)
                if found:
                    problems[f"migrations/{env.value}/{target}/{ticket}"] = found
        return problems

    def resolve_work(
        self,
        env: Environment,
        ticket: str,
        selection: Selection,
        filename: str | None = None,
    ) -> Work:
        """Which files run on which clusters for a ticket, after operator filters."""
        self.inventory.validate_selection(selection)
        migrations = self.store.require_ticket(env, ticket)
        if filename is not None:
            migrations = [m for m in migrations if m.filename == filename]
            if not migrations:
                raise MigrationNotFoundError(
                    f"migration file {filename} not found for {ticket} in {env.value}"
                )
        per_cluster: dict[str, list[Migration]] = {}
        for migration in migrations:
            for cluster in self.inventory.resolve_target(migration.target):
                if cluster.exists_in(env) and self.inventory.matches(cluster, selection):
                    per_cluster.setdefault(cluster.name, []).append(migration)
        if not per_cluster:
            raise InvalidInputError(f"no clusters match the selection for {ticket} in {env.value}")
        return [
            (self.inventory.cluster(name), sorted(files, key=lambda m: m.filename))
            for name, files in sorted(per_cluster.items())
        ]


class MigrationService:
    def __init__(
        self, workspace: Workspace, connector: Connector, credentials: CredentialProvider
    ) -> None:
        self._workspace = workspace
        self._connector = connector
        settings = workspace.settings
        self._migrator = ClusterMigrator(
            settings,
            connector,
            credentials,
            PtOscExecutor(settings.pt_osc, settings.metadata_database),
        )

    def schema_presence(self, env: Environment, target: str, schema: str) -> dict[str, bool | str]:
        """Per cluster: whether ``schema`` exists, or why that could not be checked."""
        settings = self._workspace.settings
        presence: dict[str, bool | str] = {}
        for cluster in self._workspace.inventory.resolve_target(target):
            if not cluster.exists_in(env):
                continue
            try:
                endpoint = resolve_endpoint(cluster, env, settings.environment(env))
                db = self._connector.connect(endpoint.primary, endpoint.port, env)
                try:
                    rows = db.query(
                        "SELECT SCHEMA_NAME AS name FROM information_schema.SCHEMATA "
                        "WHERE SCHEMA_NAME = %s",
                        (schema,),
                    )
                finally:
                    db.close()
                presence[cluster.name] = bool(rows)
            except Exception as exc:  # any failure only means "could not check"
                presence[cluster.name] = str(exc) or type(exc).__name__
        return presence

    def validate(
        self,
        env: Environment,
        work: Work,
        *,
        strategy: AlterStrategy | None,
        allow_destructive: bool,
    ) -> list[str]:
        """Check every file against every engine it will meet, before touching any cluster."""
        chosen = strategy or self._workspace.settings.environment(env).alter_strategy
        problems: dict[str, None] = {}
        seen: set[tuple[Path, Engine]] = set()
        for cluster, migrations in work:
            for migration in migrations:
                if (migration.path, cluster.engine) in seen:
                    continue
                seen.add((migration.path, cluster.engine))
                plan = build_plan(migration, cluster.engine, chosen)
                problems_found = static_problems(
                    plan,
                    env,
                    self._workspace.settings.governance,
                    allow_destructive=allow_destructive,
                )
                for problem in problems_found:
                    problems[f"{migration.filename} [{cluster.engine.value}]: {problem}"] = None
        return list(problems)

    def run_policy(
        self,
        env: Environment,
        work: Work,
        *,
        strategy: AlterStrategy | None,
        allow_destructive: bool,
        checkout: CheckoutState | None,
    ) -> list[PolicyFinding]:
        """Every governance finding for this run: per file, then about the run itself.

        Raises ``GovernanceError`` when anything blocks; otherwise returns the warnings and
        waivers, which go into the run report.
        """
        settings = self._workspace.settings
        governance = settings.governance
        chosen = strategy or settings.environment(env).alter_strategy
        unique = {m.path: m for _, migrations in work for m in migrations}
        findings: list[PolicyFinding] = []
        has_alter = False
        for migration in unique.values():
            script = parse_script_safely(migration)
            has_alter = has_alter or plans_alter(script)
            for finding in script_findings(
                script, env, governance, allow_destructive=allow_destructive
            ):
                findings.append(
                    replace(finding, message=f"{migration.filename}: {finding.message}")
                )
        findings += run_findings(
            env, governance, strategy=chosen, has_alter=has_alter, checkout=checkout
        )
        blocking = [finding for finding in findings if finding.blocks_apply]
        if blocking:
            raise GovernanceError(
                f"governance rules block this run in {env.value}:\n  - "
                + "\n  - ".join(str(finding) for finding in blocking)
            )
        return findings

    def check_gate(self, env: Environment, work: Work, override_reason: str | None) -> list[str]:
        """Enforce the promotion order. Returns the violations that were overridden."""
        unique = {m.path: m for _, migrations in work for m in migrations}
        violations = gate_violations(
            self._workspace.store, self._workspace.settings, env, list(unique.values())
        )
        if violations and not override_reason:
            previous = self._workspace.settings.previous(env)
            raise GateError(
                f"these migrations may not run in {env.value} because they did not come "
                f"through {previous.value if previous else 'the previous environment'}:\n  - "
                + "\n  - ".join(violations)
                + "\nPromote the ticket with 'schema-migrate promote', or pass "
                "--override-gate with a reason for an emergency change"
            )
        return violations

    def run(
        self,
        env: Environment,
        ticket: str,
        work: Work,
        *,
        dry_run: bool,
        allow_destructive: bool = False,
        strategy: AlterStrategy | None = None,
        concurrency: int | None = None,
        max_failures: int | None = None,
        gate_override: str | None = None,
        listener: Listener | None = None,
        operator: str | None = None,
        git_sha: str | None = None,
        findings: list[PolicyFinding] | None = None,
    ) -> FleetReport:
        report = FleetReport(
            run_id=str(uuid.uuid4()),
            environment=env.value,
            ticket=ticket,
            dry_run=dry_run,
            started_at=utc_now(),
            gate_override=gate_override,
            operator=operator,
            git_sha=git_sha,
            policy=[str(finding) for finding in findings or []],
        )
        options = ApplyOptions(
            run_id=report.run_id,
            dry_run=dry_run,
            allow_destructive=allow_destructive,
            strategy=strategy,
            git_sha=git_sha,
            gate_override=gate_override,
        )
        files = {cluster.name: migrations for cluster, migrations in work}
        policy = self._workspace.settings.fleet
        updates = {
            key: value
            for key, value in (("concurrency", concurrency), ("max_failures", max_failures))
            if value is not None
        }
        runner = FleetRunner(
            policy.model_copy(update=updates),
            lambda cluster: self._migrator.run(cluster, env, files[cluster.name], options),
            listener,
        )
        report.results, report.aborted_reason = runner.run([cluster for cluster, _ in work])
        report.finished_at = utc_now()
        return report

    def status(self, env: Environment, work: Work) -> list[ClusterResult]:
        return [self._migrator.status(cluster, env, migrations) for cluster, migrations in work]

    def unapplied(self, env: Environment, work: Work) -> list[str]:
        """Files of a ticket that are not recorded as executed everywhere in ``env``."""
        missing = []
        for result in self.status(env, work):
            if result.error:
                missing.append(f"{result.cluster}: {result.error}")
            for item in result.files:
                if item.outcome is FileOutcome.DRIFTED:
                    missing.append(
                        f"{result.cluster}: {item.file} changed after it ran in {env.value}; "
                        "the edited version never ran there. Restore it, or put the change "
                        "in a new migration file"
                    )
                elif item.outcome is not FileOutcome.ALREADY_EXECUTED:
                    missing.append(f"{result.cluster}: {item.file} is {item.outcome.value}")
        return missing


def write_report(report: FleetReport, directory: Path) -> Path:
    directory.mkdir(parents=True, exist_ok=True)
    path = directory / f"{report.started_at:%Y%m%dT%H%M%S}-{report.ticket}-{report.run_id[:8]}.json"
    path.write_text(json.dumps(report.to_dict(), indent=2, default=str), encoding="utf-8")
    return path
