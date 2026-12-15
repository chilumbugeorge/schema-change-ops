from __future__ import annotations

import stat
from pathlib import Path

import pytest

from schema_change_ops.config.credentials import Credentials
from schema_change_ops.config.inventory import Cluster, ResolvedEndpoint
from schema_change_ops.config.settings import PtOscPolicy
from schema_change_ops.db.changelog import Changelog
from schema_change_ops.domain.models import AlterStrategy, Engine, Environment
from schema_change_ops.errors import ExecutionError, PreflightError
from schema_change_ops.execution.migrator import (
    ApplyOptions,
    ClusterMigrator,
    ClusterResult,
    ClusterStatus,
    FileOutcome,
)
from schema_change_ops.execution.plan import StepAction, build_plan
from schema_change_ops.execution.ptosc import PtOscExecutor, build_command, write_defaults_file
from schema_change_ops.safety.checks import (
    advisory_lock,
    check_engine,
    check_replica_lag,
    check_table_size,
    check_writable_primary,
)
from schema_change_ops.service import Workspace
from tests.conftest import MigrationWriter
from tests.unit.fakes import (
    FakeConnector,
    FakeCredentials,
    FakeDatabase,
    FakeServer,
    RecordingRunner,
)

GIB = 1024**3
ENDPOINT = ResolvedEndpoint("primary.main.uat", "replica.main.uat", 3306)
SQL = (
    "CREATE DATABASE IF NOT EXISTS app_dev;\n"
    "USE app_dev;\n"
    "CREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY);\n"
    "ALTER TABLE t ADD COLUMN IF NOT EXISTS note varchar(20);\n"
)


class TestPlan:
    def test_alter_goes_through_pt_osc_only_when_asked(
        self, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL)
        direct = build_plan(migration, Engine.MARIADB, AlterStrategy.DIRECT)
        assert {step.action for step in direct.steps} == {StepAction.DIRECT}
        online = build_plan(migration, Engine.MARIADB, AlterStrategy.PT_OSC)
        assert [step.action for step in online.steps] == [
            StepAction.DIRECT,
            StepAction.DIRECT,
            StepAction.DIRECT,
            StepAction.PT_OSC,
        ]
        assert online.steps[3].schema == "app_dev"
        assert online.command == "create database create table alter table"
        assert online.schema == "app_dev"
        assert online.checksum == migration.checksum()

    def test_table_rename_is_never_sent_to_pt_osc(self, write_migration: MigrationWriter) -> None:
        migration = write_migration("USE app_dev; ALTER TABLE t RENAME TO t2;")
        plan = build_plan(migration, Engine.MARIADB, AlterStrategy.PT_OSC)
        assert plan.steps[1].action is StepAction.DIRECT

    def test_auto_tries_instant_unless_the_author_chose_another_algorithm(
        self, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(
            "USE app_dev;\n"
            "ALTER TABLE t ADD COLUMN IF NOT EXISTS a int;\n"
            "ALTER TABLE t ADD COLUMN IF NOT EXISTS b int, ALGORITHM=INSTANT;\n"
            "ALTER TABLE t ADD INDEX IF NOT EXISTS ix_a (a), ALGORITHM = INPLACE;\n"
            "ALTER TABLE t RENAME TO t2;\n"
            "INSERT INTO t2 VALUES (1, 2);\n"
        )
        plan = build_plan(migration, Engine.MARIADB, AlterStrategy.AUTO)
        assert [step.action for step in plan.steps] == [
            StepAction.DIRECT,
            StepAction.INSTANT_OR_PT_OSC,
            StepAction.INSTANT_OR_PT_OSC,
            StepAction.PT_OSC,
            StepAction.DIRECT,
            StepAction.DIRECT,
        ]

    def test_schema_falls_back_to_the_file_name(self, write_migration: MigrationWriter) -> None:
        plan = build_plan(
            write_migration("ALTER TABLE t ADD COLUMN IF NOT EXISTS c int"),
            Engine.MARIADB,
            AlterStrategy.PT_OSC,
        )
        assert plan.steps[0].schema == "app_dev"


class TestPtOsc:
    def command(
        self, policy: PtOscPolicy | None = None, replica: str | None = "r.host"
    ) -> list[str]:
        return build_command(
            policy or PtOscPolicy(),
            defaults_file=Path("/tmp/x.cnf"),  # noqa: S108
            endpoint=ResolvedEndpoint("p.host", replica, 3306),
            metadata_database="percona",
            schema="app",
            table="orders",
            alter="ADD COLUMN note varchar(20)",
        )

    def test_command_carries_every_limit_from_the_original_script(self) -> None:
        assert self.command() == [
            "pt-online-schema-change",
            "--defaults-file=/tmp/x.cnf",
            "--max-load",
            "Threads_running=1500",
            "--critical-load",
            "Threads_running=1500",
            "--set-vars",
            "lock_wait_timeout=1",
            "--no-version-check",
            "--no-analyze-before-swap",
            "--no-drop-old-table",
            "--no-check-replication-filters",
            "--alter",
            "ADD COLUMN note varchar(20)",
            "--recursion-method=dsn=h=p.host,P=3306,D=percona,t=dsns",
            "--max-lag",
            "3s",
            "--check-slave-lag",
            "h=r.host,P=3306",
            "h=p.host,P=3306,D=app,t=orders",
            "--execute",
        ]

    def test_policy_overrides_and_missing_replica(self) -> None:
        command = self.command(
            PtOscPolicy(drop_old_table=True, max_lag_seconds=10, extra_args=("--print",)), None
        )
        assert "--drop-old-table" in command
        assert "--check-slave-lag" not in command
        assert command[-3:] == ["--print", "h=p.host,P=3306,D=app,t=orders", "--execute"]
        assert command[command.index("--max-lag") + 1] == "10s"

    def test_password_never_appears_in_the_command(self) -> None:
        runner = RecordingRunner()
        executor = PtOscExecutor(PtOscPolicy(), "percona", runner)
        executor.alter(Credentials("dba", 's3cr"et\\'), ENDPOINT, "app", "t", "ADD COLUMN c int")
        assert not any("s3cr" in part for part in runner.commands[0])
        assert runner.defaults == ['[client]\nuser="dba"\npassword="s3cr\\"et\\\\"\n']
        defaults_path = Path(runner.commands[0][1].removeprefix("--defaults-file="))
        assert not defaults_path.exists()

    def test_defaults_file_is_private(self) -> None:
        path = write_defaults_file(Credentials("dba", "pw"))
        try:
            assert stat.S_IMODE(path.stat().st_mode) == 0o600
        finally:
            path.unlink()

    def test_failure_is_reported_with_output(self) -> None:
        executor = PtOscExecutor(PtOscPolicy(), "percona", RecordingRunner(1, "no primary key"))
        with pytest.raises(ExecutionError, match="no primary key"):
            executor.alter(Credentials("dba", "pw"), ENDPOINT, "app", "t", "ADD COLUMN c int")

    def test_missing_binary_is_explained(self) -> None:
        policy = PtOscPolicy(executable="/nonexistent/pt-online-schema-change")
        with pytest.raises(ExecutionError, match="not installed"):
            PtOscExecutor(policy, "percona").alter(
                Credentials("dba", "pw"), ENDPOINT, "app", "t", "ADD COLUMN c int"
            )

    def test_unusual_identifiers_are_refused(self) -> None:
        with pytest.raises(ExecutionError, match="cannot address table"):
            build_command(
                PtOscPolicy(),
                defaults_file=Path("x"),
                endpoint=ENDPOINT,
                metadata_database="percona",
                schema="app",
                table="odd,name",
                alter="ADD c int",
            )


class TestChecks:
    def test_engine_must_match_the_inventory(self) -> None:
        db = FakeDatabase(FakeServer(version="8.4.3"))
        assert check_engine(db, Engine.MYSQL).passed
        mismatch = check_engine(db, Engine.MARIADB)
        assert not mismatch.passed
        assert "inventory says mariadb" in mismatch.detail

    @pytest.mark.parametrize("value", ["ON", "1", 1])
    def test_read_only_node_is_refused(self, value: str) -> None:
        result = check_writable_primary(FakeDatabase(FakeServer(read_only=value)), Engine.MARIADB)
        assert not result.passed
        assert "read_only" in result.detail

    def test_super_read_only_is_checked_on_mysql_only(self) -> None:
        server = FakeServer(version="8.4.3", super_read_only="ON")
        assert not check_writable_primary(FakeDatabase(server), Engine.MYSQL).passed
        assert check_writable_primary(FakeDatabase(server), Engine.MARIADB).passed

    @pytest.mark.parametrize(
        ("status", "passed", "text"),
        [
            ([], True, "not replicating"),
            ([{"Seconds_Behind_Master": 0}], True, "0s behind"),
            ([{"Seconds_Behind_Source": 2}], True, "2s behind"),
            ([{"Seconds_Behind_Master": 9}], False, "limit 3s"),
            ([{"Seconds_Behind_Master": None}], False, "not running"),
        ],
    )
    def test_replica_lag(self, status: list[dict[str, object]], passed: bool, text: str) -> None:
        connector = FakeConnector({"replica.main.uat": FakeServer(replica_status=status)})
        result = check_replica_lag(connector, ENDPOINT, Environment.UAT, 3)
        assert result.passed is passed
        assert text in result.detail

    def test_replica_lag_without_or_with_unreachable_replica(self) -> None:
        connector = FakeConnector({})
        no_replica = ResolvedEndpoint("p", None, 3306)
        assert check_replica_lag(connector, no_replica, Environment.UAT, 3).passed
        assert not check_replica_lag(connector, ENDPOINT, Environment.UAT, 3).passed

    def test_table_size_below_the_warning_reports_size_and_space_needed(self) -> None:
        server = FakeServer(table_sizes={("app", "t"): 3 * GIB, ("app", "other"): 50 * GIB})
        result = check_table_size(
            FakeDatabase(server),
            Engine.MARIADB,
            [("app", "t")],
            warn_bytes=10 * GIB,
            space_factor=2.0,
        )
        assert result.passed
        assert not result.warning
        assert result.detail == "pt-osc may rebuild app.t 3.0 GiB (needs ~6.0 GiB free)"

    def test_table_size_at_or_above_the_warning_warns_but_passes(self) -> None:
        server = FakeServer(table_sizes={("app", "small"): GIB, ("app", "big"): 40 * GIB})
        result = check_table_size(
            FakeDatabase(server),
            Engine.MARIADB,
            [("app", "small"), ("app", "big")],
            warn_bytes=10 * GIB,
            space_factor=2.5,
        )
        assert result.passed
        assert result.warning
        assert result.detail.startswith(
            "pt-osc may rebuild app.big 40.0 GiB (needs ~100.0 GiB free), app.small 1.0 GiB"
        )
        assert "app.big is at or above the 10.0 GiB warning size" in result.detail
        assert "at least 2.5x the table size free" in result.detail

    def test_table_size_skips_tables_that_do_not_exist_yet(self) -> None:
        result = check_table_size(
            FakeDatabase(FakeServer()),
            Engine.MARIADB,
            [("app", "new")],
            warn_bytes=1,
            space_factor=2.0,
        )
        assert result.passed
        assert not result.warning
        assert "no existing table" in result.detail

    def test_table_size_turns_off_mysql_stats_cache(self) -> None:
        mysql = FakeServer(version="8.4.3", table_sizes={("app", "t"): GIB})
        check_table_size(
            FakeDatabase(mysql), Engine.MYSQL, [("app", "t")], warn_bytes=GIB, space_factor=2.0
        )
        assert mysql.stats_expiry_disabled
        mariadb = FakeServer(table_sizes={("app", "t"): GIB})
        check_table_size(
            FakeDatabase(mariadb), Engine.MARIADB, [("app", "t")], warn_bytes=GIB, space_factor=2.0
        )
        assert not mariadb.stats_expiry_disabled

    def test_advisory_lock_refuses_a_second_run(self) -> None:
        with advisory_lock(FakeDatabase(FakeServer()), "schema_ops"):
            pass
        with (
            pytest.raises(PreflightError, match="another schema migration"),
            advisory_lock(FakeDatabase(FakeServer(locked=True)), "schema_ops"),
        ):
            pass


class Harness:
    def __init__(self, workspace: Workspace, server: FakeServer, env: Environment) -> None:
        self.workspace = workspace
        self.server = server
        self.env = env
        self.cluster: Cluster = workspace.inventory.cluster("dba-main-db")
        self.runner = RecordingRunner()
        suffix = env.value
        self.servers = {f"primary.main.{suffix}": server, f"replica.main.{suffix}": FakeServer()}
        settings = workspace.settings
        self.migrator = ClusterMigrator(
            settings,
            FakeConnector(self.servers),
            FakeCredentials(),
            PtOscExecutor(settings.pt_osc, settings.metadata_database, self.runner),
        )

    def run(
        self,
        *,
        dry_run: bool = False,
        allow_destructive: bool = False,
        strategy: AlterStrategy | None = None,
    ) -> ClusterResult:
        options = ApplyOptions(
            run_id="run-1",
            dry_run=dry_run,
            allow_destructive=allow_destructive,
            strategy=strategy,
        )
        return self.migrator.run(
            self.cluster, self.env, self.workspace.store.migrations(self.env), options
        )


def _uat_migration(write_migration: MigrationWriter) -> None:
    write_migration(
        SQL.replace("app_dev", "app_test"),
        env=Environment.UAT,
        name="20250101000000__app_test__create_table.sql",
    )


@pytest.fixture
def dev(workspace: Workspace) -> Harness:
    return Harness(workspace, FakeServer(), Environment.DEV)


class TestMigrator:
    def test_applies_and_records(self, dev: Harness, write_migration: MigrationWriter) -> None:
        migration = write_migration(SQL)
        result = dev.run()
        assert result.status is ClusterStatus.SUCCEEDED
        assert len(dev.server.executed) == 4
        row = dev.server.rows[("INFDBA-1", migration.filename)]
        assert dev.server.rows[("INFDBA-1", migration.filename)]["status"] == "Executed"
        assert row["database"] == "app_dev"
        assert row["executed_by"] == "dba_dev"
        assert row["command"] == "create database create table alter table"
        assert row["checksum"] == migration.checksum()
        assert row["statements_done"] == 4
        assert row["run_id"] == "run-1"
        assert dev.server.closed == dev.server.connections == 1

    def test_second_run_does_nothing(self, dev: Harness, write_migration: MigrationWriter) -> None:
        # The Bash tool executed the file again and then failed on the unique key.
        write_migration(SQL)
        dev.run()
        dev.server.executed.clear()
        result = dev.run()
        assert result.status is ClusterStatus.UP_TO_DATE
        assert dev.server.executed == []
        assert result.files[0].outcome is FileOutcome.ALREADY_EXECUTED

    def test_legacy_rows_without_checksum_count_as_executed(
        self, dev: Harness, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL)
        dev.server.columns = ["infdba"]
        dev.server.rows[("INFDBA-1", migration.filename)] = {
            "infdba": "INFDBA-1",
            "migration_file": migration.filename,
            "status": "Executed",
        }
        assert dev.run().status is ClusterStatus.UP_TO_DATE

    def test_dry_run_changes_nothing(self, dev: Harness, write_migration: MigrationWriter) -> None:
        write_migration(SQL)
        result = dev.run(dry_run=True)
        assert result.status is ClusterStatus.PLANNED
        assert dev.server.executed == []
        assert dev.server.rows == {}
        assert dev.server.columns == []
        assert len(result.files[0].steps) == 4

    def test_edited_file_is_refused_after_execution(
        self, dev: Harness, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL)
        dev.run()
        migration.path.write_text(SQL + "INSERT INTO t VALUES (1);\n", encoding="utf-8")
        dev.server.executed.clear()
        result = dev.run()
        assert result.status is ClusterStatus.FAILED
        assert "drifted" in (result.error or "")
        assert dev.server.executed == []

    def test_failure_is_recorded_and_the_next_run_resumes(
        self, dev: Harness, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL)
        later = write_migration(
            "USE app_dev; INSERT INTO t VALUES (1);",
            name="20250102000000__app_dev__insert_data.sql",
        )
        dev.server.fail_on = "ALTER TABLE"
        result = dev.run()
        assert result.status is ClusterStatus.FAILED
        assert [f.outcome for f in result.files] == [FileOutcome.FAILED, FileOutcome.BLOCKED]
        row = dev.server.rows[("INFDBA-1", migration.filename)]
        assert (row["status"], row["statements_done"]) == ("Failed", 3)
        assert "simulated failure" in row["error"]
        assert ("INFDBA-1", later.filename) not in dev.server.rows

        dev.server.fail_on = None
        dev.server.executed.clear()
        assert dev.run().status is ClusterStatus.SUCCEEDED
        # USE is replayed for session state; the two completed DDL statements are not.
        assert dev.server.executed == [
            "USE app_dev",
            "ALTER TABLE t ADD COLUMN IF NOT EXISTS note varchar(20)",
            "USE app_dev",
            "INSERT INTO t VALUES (1)",
        ]
        assert dev.server.rows[("INFDBA-1", migration.filename)]["status"] == "Executed"
        # The changelog row was overwritten; the history keeps both attempts.
        attempts = [
            (h["status"], h["resumed_at_statement"], h["statements_done"], bool(h["error"]))
            for h in dev.server.history
            if h["migration_file"] == migration.filename
        ]
        assert attempts == [("Failed", 0, 3, True), ("Executed", 3, 4, False)]

    def test_read_only_primary_is_refused_before_any_change(
        self, dev: Harness, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        dev.server.read_only = "ON"
        result = dev.run()
        assert result.status is ClusterStatus.FAILED
        assert "read_only" in (result.error or "")
        assert dev.server.executed == []
        assert dev.server.columns == []

    def test_engine_mismatch_and_held_lock_are_refused(
        self, dev: Harness, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        dev.server.locked = True
        assert "lock" in (dev.run().error or "")
        dev.server.locked = False
        dev.server.version = "8.0.40"
        assert "inventory says mariadb" in (dev.run().error or "")
        assert dev.server.executed == []

    def test_unreachable_cluster(self, dev: Harness, write_migration: MigrationWriter) -> None:
        write_migration(SQL)
        dev.servers.clear()
        result = dev.run()
        assert result.status is ClusterStatus.FAILED
        assert "failed to connect" in (result.error or "")

    def test_lint_errors_block_without_connecting(
        self, dev: Harness, write_migration: MigrationWriter
    ) -> None:
        write_migration("USE a; INSERT INTO t VALUES (1); USE b; INSERT INTO t VALUES (2);")
        result = dev.run()
        assert result.files[0].outcome is FileOutcome.BLOCKED
        assert dev.server.connections == 0

    def test_destructive_changes_need_the_flag(
        self, dev: Harness, write_migration: MigrationWriter
    ) -> None:
        write_migration("USE app_dev; DROP TABLE IF EXISTS t;")
        blocked = dev.run()
        assert "--allow-destructive" in blocked.files[0].detail
        assert dev.server.connections == 0
        assert dev.run(allow_destructive=True).status is ClusterStatus.SUCCEEDED

    def test_uat_uses_pt_osc_and_checks_replica_lag(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        uat = Harness(workspace, FakeServer(), Environment.UAT)
        write_migration(
            SQL.replace("app_dev", "app_test"),
            env=Environment.UAT,
            name="20250101000000__app_test__create_table.sql",
        )
        result = uat.run()
        assert result.status is ClusterStatus.SUCCEEDED
        assert [c.name for c in result.checks] == [
            "engine",
            "writable-primary",
            "replica-lag",
            "table-size",
        ]
        assert len(uat.server.executed) == 3
        (command,) = uat.runner.commands
        assert command[-2:] == ["h=primary.main.uat,P=3306,D=app_test,t=t", "--execute"]
        assert command[command.index("--alter") + 1] == "ADD COLUMN IF NOT EXISTS note varchar(20)"
        assert 'user="dba_uat"' in uat.runner.defaults[0]

    def test_large_pt_osc_table_warns_in_plan_and_apply_without_blocking(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        server = FakeServer(table_sizes={("app_test", "t"): 25 * GIB})
        uat = Harness(workspace, server, Environment.UAT)
        _uat_migration(write_migration)
        planned = uat.run(dry_run=True)
        (size,) = [c for c in planned.checks if c.name == "table-size"]
        assert size.warning
        assert "app_test.t 25.0 GiB (needs ~50.0 GiB free)" in size.detail
        assert planned.status is ClusterStatus.PLANNED
        applied = uat.run()
        assert applied.status is ClusterStatus.SUCCEEDED
        assert any(c.warning for c in applied.checks)
        assert len(uat.runner.commands) == 1

    def test_no_table_size_check_without_pt_osc_or_when_turned_off(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        server = FakeServer(table_sizes={("app_test", "t"): 25 * GIB})
        uat = Harness(workspace, server, Environment.UAT)
        _uat_migration(write_migration)
        direct = uat.run(dry_run=True, strategy=AlterStrategy.DIRECT)
        assert "table-size" not in [c.name for c in direct.checks]
        settings = workspace.settings.model_copy(
            update={
                "pt_osc": workspace.settings.pt_osc.model_copy(
                    update={"table_size_warning_gb": None}
                )
            }
        )
        uat.migrator._settings = settings
        off = uat.run(dry_run=True)
        assert "table-size" not in [c.name for c in off.checks]

    def test_lagging_replica_blocks_uat(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        uat = Harness(workspace, FakeServer(), Environment.UAT)
        uat.servers["replica.main.uat"].replica_status = [{"Seconds_Behind_Master": 60}]
        write_migration(SQL, env=Environment.UAT)
        result = uat.run(strategy=AlterStrategy.DIRECT)
        assert result.status is ClusterStatus.FAILED
        assert "60s behind" in (result.error or "")
        assert uat.server.executed == []

    def test_auto_runs_instant_alters_directly(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        uat = Harness(workspace, FakeServer(), Environment.UAT)
        _uat_migration(write_migration)
        uat.server.lock_wait_timeout = 50
        result = uat.run(strategy=AlterStrategy.AUTO)
        assert result.status is ClusterStatus.SUCCEEDED, result.error
        assert uat.server.executed[-1] == (
            "ALTER TABLE t ADD COLUMN IF NOT EXISTS note varchar(20), ALGORITHM=INSTANT"
        )
        assert uat.runner.commands == []
        assert result.files[0].steps[-1].startswith("[instant] ALTER TABLE t")
        # Every DDL gets the environment's metadata-lock wait (10s by default); the INSTANT
        # attempt uses its own shorter wait and then restores the session value.
        assert uat.server.lock_wait_timeouts == [10, 3, 10]

    @pytest.mark.parametrize(
        "error",
        [
            (1846, "ALGORITHM=INSTANT is not supported. Reason: Cannot change column type"),
            (1845, "ALGORITHM=INSTANT is not supported for this operation"),
            (1205, "Lock wait timeout exceeded; try restarting transaction"),
        ],
    )
    def test_auto_falls_back_to_pt_osc_when_instant_is_refused(
        self, workspace: Workspace, write_migration: MigrationWriter, error: tuple[int, str]
    ) -> None:
        uat = Harness(workspace, FakeServer(instant_error=error), Environment.UAT)
        _uat_migration(write_migration)
        result = uat.run(strategy=AlterStrategy.AUTO)
        assert result.status is ClusterStatus.SUCCEEDED, result.error
        (command,) = uat.runner.commands
        assert command[command.index("--alter") + 1] == "ADD COLUMN IF NOT EXISTS note varchar(20)"
        step = result.files[0].steps[-1]
        assert step.startswith("[pt-osc] ALTER TABLE t")
        assert f"INSTANT refused: {error[0]}" in step

    def test_auto_does_not_hide_real_errors(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        uat = Harness(
            workspace,
            FakeServer(instant_error=(1054, "Unknown column 'nope' in 't'")),
            Environment.UAT,
        )
        _uat_migration(write_migration)
        result = uat.run(strategy=AlterStrategy.AUTO)
        assert result.status is ClusterStatus.FAILED
        assert "Unknown column" in (result.error or "")
        assert uat.runner.commands == []
        assert uat.server.lock_wait_timeouts[-1] == uat.server.lock_wait_timeout

    def test_status_reports_each_file(self, dev: Harness, write_migration: MigrationWriter) -> None:
        done = write_migration(SQL)
        dev.run()
        failed = write_migration(
            "USE app_dev; INSERT INTO boom VALUES (1);",
            name="20250102000000__app_dev__insert_data.sql",
        )
        dev.server.fail_on = "boom"
        dev.run()
        write_migration(
            "USE app_dev; INSERT INTO t VALUES (2);",
            name="20250103000000__app_dev__insert_data.sql",
        )
        result = dev.migrator.status(
            dev.cluster, Environment.DEV, dev.workspace.store.migrations(Environment.DEV)
        )
        assert [(f.file, f.outcome) for f in result.files][:2] == [
            (done.filename, FileOutcome.ALREADY_EXECUTED),
            (failed.filename, FileOutcome.FAILED),
        ]
        assert result.files[2].outcome is FileOutcome.PENDING
        assert result.status is ClusterStatus.PLANNED

    def test_status_of_unreachable_cluster(
        self, dev: Harness, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        dev.servers.clear()
        result = dev.migrator.status(
            dev.cluster, Environment.DEV, dev.workspace.store.migrations(Environment.DEV)
        )
        assert result.error
        assert "failed to connect" in result.error


def test_bootstrap_adds_missing_columns_to_a_legacy_table() -> None:
    server = FakeServer(columns=["id", "infdba", "migration_file", "status"])
    Changelog(FakeDatabase(server), "percona").bootstrap()
    assert server.columns[4:] == [
        "checksum",
        "statements_done",
        "duration_ms",
        "error",
        "run_id",
        "git_sha",
        "override_reason",
        "waived_rules",
    ]
    before = list(server.columns)
    Changelog(FakeDatabase(server), "percona").bootstrap()
    assert server.columns == before
