from __future__ import annotations

import subprocess
from pathlib import Path

import pytest
from pydantic import ValidationError

from schema_change_ops.domain.models import AlterStrategy, Environment
from schema_change_ops.execution.migrator import ClusterStatus
from schema_change_ops.execution.plan import as_alter_table, is_index_only, pt_osc_spec
from schema_change_ops.governance.policy import (
    BUILD_SHA_VARIABLE,
    CheckoutState,
    checkout_state,
    run_findings,
    script_findings,
)
from schema_change_ops.governance.settings import GovernanceSettings, Level
from schema_change_ops.service import Workspace
from schema_change_ops.sql.statements import parse_script
from tests.conftest import SETTINGS, MigrationWriter
from tests.unit.fakes import FakeServer
from tests.unit.test_cli import SQL, Cli
from tests.unit.test_execution import Harness

DEFAULT = GovernanceSettings()
TRIGGER = "CREATE TRIGGER x BEFORE INSERT ON t FOR EACH ROW SET NEW.a = 1"


def rules(sql: str, env: Environment = Environment.PROD, **kwargs: object) -> list[str]:
    findings = script_findings(parse_script(sql), env, DEFAULT, **kwargs)  # type: ignore[arg-type]
    return [f"{f.rule}:{f.level.value}" for f in findings]


class TestStatementRules:
    @pytest.mark.parametrize(
        ("sql", "expected"),
        [
            ("SET GLOBAL read_only = 1", "set-global:error"),
            ("SET @@global.max_connections = 10", "set-global:error"),
            ("SET PERSIST x = 1", "set-global:error"),
            ("SET sql_log_bin = 0", "binlog-disabled:error"),
            ("SET @@session.sql_log_bin = 0", "binlog-disabled:error"),
            ("SET foreign_key_checks = 0", "session-variable:warning"),
            ("CREATE USER 'a'@'%' IDENTIFIED BY 'secret'", "literal-password:error"),
            ("ALTER USER a IDENTIFIED WITH caching_sha2_password BY 'x'", "literal-password:error"),
            ("SET PASSWORD FOR a = PASSWORD('x')", "literal-password:error"),
            ("GRANT SELECT ON db.* TO 'a'@'%'", "account-change:warning"),
            ("DROP USER 'a'@'%'", "destructive:error"),
            ("REVOKE SELECT ON db.* FROM a", "destructive:error"),
            ("RENAME TABLE a TO b", "destructive:error"),
            ("ALTER TABLE a RENAME TO b", "destructive:error"),
            ("DELETE FROM t WHERE 1 = 1", "destructive:error"),
            ("DROP TABLE t", "destructive:error"),
            (TRIGGER, "unclassified-statement:error"),
            ("ALTER TABLE t ADD COLUMN c int, ALGORITHM=COPY", "blocking-alter:error"),
            ("CREATE INDEX i ON t (a) LOCK=EXCLUSIVE", "blocking-alter:error"),
            ("ALTER TABLE t MODIFY COLUMN a tinyint", "column-type-change:warning"),
        ],
    )  # fmt: skip
    def test_rule_fires(self, sql: str, expected: str) -> None:
        assert expected in rules(sql)

    @pytest.mark.parametrize(
        "sql",
        [
            "SET NAMES utf8mb4",
            "SET @batch := 10",
            "SET SESSION lock_wait_timeout = 5",
            "SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED",
            "CREATE OR REPLACE VIEW v AS SELECT 1",
            "ANALYZE TABLE t",
            "ALTER TABLE t ADD COLUMN c int, ALGORITHM=INSTANT",
            "ALTER TABLE t RENAME COLUMN a TO b",
            "DELETE FROM t WHERE id = 1",
        ],
    )
    def test_safe_statements_pass(self, sql: str) -> None:
        assert rules(sql) == []

    def test_password_hashes_are_only_an_account_change(self) -> None:
        sql = "CREATE USER a IDENTIFIED BY PASSWORD '*94BDCEBE19083CE2A1F959FD02F964C7AF4CFC29'"
        assert rules(sql) == ["account-change:warning"]

    def test_severity_depends_on_environment(self) -> None:
        sql = "CREATE TRIGGER x BEFORE INSERT ON t FOR EACH ROW SET NEW.a = 1"
        assert rules(sql, Environment.DEV) == ["unclassified-statement:warning"]
        assert rules(sql, Environment.UAT) == ["unclassified-statement:error"]

    def test_destructive_is_waived_by_the_flag(self) -> None:
        (finding,) = script_findings(
            parse_script("DROP TABLE t"), Environment.PROD, DEFAULT, allow_destructive=True
        )
        assert finding.waived
        assert not finding.blocks_apply
        assert not finding.blocks_review
        assert "waived by --allow-destructive" in str(finding)

    def test_teams_override_severities_and_allowlists(self) -> None:
        governance = GovernanceSettings.model_validate(
            {
                "allowed_session_variables": ["foreign_key_checks"],
                "allowed_other_statements": ["create trigger"],
                "rules": {
                    "account-change": {"severity": "error", "environments": {"dev": "off"}},
                },
            }
        )
        sql = (
            "SET foreign_key_checks = 0; GRANT SELECT ON d.* TO a;"
            "CREATE TRIGGER x BEFORE INSERT ON t FOR EACH ROW SET NEW.a = 1"
        )
        prod = script_findings(parse_script(sql), Environment.PROD, governance)
        assert [(f.rule, f.level) for f in prod] == [("account-change", Level.ERROR)]
        assert script_findings(parse_script(sql), Environment.DEV, governance) == []

    def test_unknown_rule_names_are_rejected(self) -> None:
        with pytest.raises(ValidationError, match="unknown governance rule"):
            GovernanceSettings.model_validate({"rules": {"no-such-rule": {"severity": "off"}}})


class TestRunRules:
    def test_alter_strategy_must_be_allowed(self) -> None:
        governance = GovernanceSettings.model_validate(
            {"environments": {"prod": {"allowed_alter_strategies": ["auto", "pt-osc"]}}}
        )
        found = run_findings(
            Environment.PROD,
            governance,
            strategy=AlterStrategy.DIRECT,
            has_alter=True,
            checkout=None,
        )
        assert [f.rule for f in found] == ["alter-strategy"]
        assert found[0].blocks_apply
        assert not run_findings(
            Environment.PROD, governance, strategy=AlterStrategy.DIRECT, has_alter=False,
            checkout=None,
        )  # fmt: skip

    def test_clean_checkout_findings(self) -> None:
        governance = GovernanceSettings.model_validate(
            {"environments": {"prod": {"require_clean_checkout": True}}}
        )
        state = CheckoutState(sha="abc", dirty=["migrations/x.sql"], on_release_branch=False)
        found = run_findings(
            Environment.PROD, governance, strategy=AlterStrategy.AUTO, has_alter=False,
            checkout=state,
        )  # fmt: skip
        messages = " ".join(f.message for f in found)
        assert "uncommitted changes" in messages
        assert "not on origin/main" in messages
        assert not run_findings(
            Environment.DEV, governance, strategy=AlterStrategy.AUTO, has_alter=False,
            checkout=state,
        )  # fmt: skip


def _git(root: Path, *args: str) -> None:
    subprocess.run(  # noqa: S603
        ["git", "-C", str(root), *args],  # noqa: S607
        check=True,
        capture_output=True,
    )


class TestCheckoutState:
    def test_reads_a_real_checkout(self, tmp_path: Path) -> None:
        remote, local = tmp_path / "remote.git", tmp_path / "local"
        _git(tmp_path, "init", "-q", "--bare", "-b", "main", str(remote))
        _git(tmp_path, "clone", "-q", str(remote), str(local))
        _git(local, "checkout", "-q", "-b", "main")
        (local / "migrations").mkdir()
        (local / "migrations" / "a.sql").write_text("SELECT 1;", encoding="utf-8")
        _git(local, "add", ".")
        _git(local, "-c", "user.name=t", "-c", "user.email=t@t", "commit", "-qm", "one")
        _git(local, "push", "-q", "origin", "main")
        governance = GovernanceSettings()
        state = checkout_state(local, governance)
        assert state.on_release_branch is True
        assert state.dirty == []
        assert state.problem is None

        (local / "migrations" / "a.sql").write_text("SELECT 2;", encoding="utf-8")
        assert checkout_state(local, governance).dirty == ["migrations/a.sql"]
        _git(local, "-c", "user.name=t", "-c", "user.email=t@t", "commit", "-qam", "two")
        assert checkout_state(local, governance).on_release_branch is False

    def test_image_build_sha_stands_in_for_git(
        self, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
    ) -> None:
        monkeypatch.delenv(BUILD_SHA_VARIABLE, raising=False)
        assert checkout_state(tmp_path, GovernanceSettings()).problem
        monkeypatch.setenv(BUILD_SHA_VARIABLE, "0123456789ab")
        state = checkout_state(tmp_path, GovernanceSettings())
        assert state.problem is None
        assert state.sha == "0123456789ab"


class TestIndexStatements:
    def test_create_index_becomes_alter_table(self) -> None:
        statement = parse_script(
            "CREATE UNIQUE INDEX idx USING BTREE ON app.t (a, b(10)) ALGORITHM=INPLACE LOCK=NONE"
        ).statements[0]
        assert statement.schema == "app"
        rewritten = as_alter_table(statement)
        assert rewritten is not None
        assert rewritten.text == (
            "ALTER TABLE app.t ADD UNIQUE INDEX idx USING BTREE (a, b(10)), "
            "ALGORITHM=INPLACE, LOCK=NONE"
        )
        assert rewritten.table == "t"
        assert pt_osc_spec(rewritten) == "ADD UNIQUE INDEX idx USING BTREE (a, b(10))"
        assert is_index_only(rewritten)

    def test_drop_index_becomes_alter_table(self) -> None:
        statement = parse_script("DROP INDEX IF EXISTS idx ON `t`").statements[0]
        rewritten = as_alter_table(statement)
        assert rewritten is not None
        assert rewritten.text == "ALTER TABLE `t` DROP INDEX IF EXISTS idx"

    def test_pt_osc_never_receives_algorithm_or_lock(self) -> None:
        statement = parse_script(
            "ALTER TABLE t ADD COLUMN c int, ALGORITHM=INSTANT, LOCK=NONE"
        ).statements[0]
        assert pt_osc_spec(statement) == "ADD COLUMN c int"
        assert not is_index_only(statement)

    def test_direct_index_changes_run_online(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        dev = Harness(workspace, FakeServer(), Environment.DEV)
        write_migration("USE app_dev;\nCREATE INDEX idx ON t (a);\n")
        result = dev.run(strategy=AlterStrategy.DIRECT)
        assert result.status is ClusterStatus.SUCCEEDED, result.error
        assert dev.server.executed[-1] == (
            "ALTER TABLE t ADD INDEX idx (a), ALGORITHM=INPLACE, LOCK=NONE"
        )
        assert dev.server.lock_wait_timeouts == [10]

    def test_index_changes_go_through_pt_osc(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        uat = Harness(workspace, FakeServer(), Environment.UAT)
        write_migration(
            "USE app_test;\nCREATE INDEX idx ON t (a);\n",
            env=Environment.UAT,
            name="20250101000000__app_test__alter_table.sql",
        )
        result = uat.run(strategy=AlterStrategy.PT_OSC)
        assert result.status is ClusterStatus.SUCCEEDED, result.error
        (command,) = uat.runner.commands
        assert command[command.index("--alter") + 1] == "ADD INDEX idx (a)"


@pytest.fixture
def governed(workspace: Workspace) -> Workspace:
    settings = workspace.root / "config" / "settings.yaml"
    settings.write_text(
        SETTINGS
        + """
governance:
  environments:
    prod:
      allowed_alter_strategies: [auto, pt-osc]
""",
        encoding="utf-8",
    )
    return Workspace(workspace.root)


class TestCli:
    def test_policy_check_fails_on_errors_only(
        self, run: Cli, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        ok = run("policy", "check")
        assert ok.exit_code == 0, ok.output
        bad = write_migration(
            "USE app_dev;\nSET GLOBAL read_only = 1;\n",
            name="20250101000001__app_dev__multiple_changes.sql",
        )
        result = run("policy", "check", str(bad.path.relative_to(run.workspace.root)))
        assert result.exit_code == 1
        assert "ERROR set-global (statement 2)" in result.output

    def test_destructive_files_pass_review_but_not_apply(
        self, run: Cli, write_migration: MigrationWriter
    ) -> None:
        write_migration("USE app_dev;\nDROP TABLE IF EXISTS t;\n")
        assert run("policy", "check").exit_code == 0
        lint = run("lint", "-t", "INFDBA-1", "--env", "dev")
        assert lint.exit_code == 0
        assert "apply needs --allow-destructive" in lint.output
        blocked = run("apply", "-t", "INFDBA-1", "--env", "dev")
        assert blocked.exit_code == 1
        assert "governance rules block this run" in blocked.output
        applied = run("apply", "-t", "INFDBA-1", "--env", "dev", "--allow-destructive")
        assert applied.exit_code == 0, applied.output
        assert "waived by --allow-destructive" in applied.output

    def test_policy_show_lists_levels(self, run: Cli) -> None:
        output = run("policy", "show").output
        assert "unclassified-statement" in output
        assert "dev=warning uat=error prod=error" in output

    def test_prod_refuses_a_disallowed_strategy(
        self, governed: Workspace, monkeypatch: pytest.MonkeyPatch, write_migration: MigrationWriter
    ) -> None:
        run = Cli(governed, monkeypatch)
        write_migration(
            "USE app;\nALTER TABLE t ADD COLUMN IF NOT EXISTS c int;\n",
            env=Environment.PROD,
            name="20250101000000__app__alter_table.sql",
        )
        result = run(
            "plan", "-t", "INFDBA-1", "--env", "prod", "--alter-strategy", "direct",
            "--override-gate", "test",
        )  # fmt: skip
        assert result.exit_code == 1
        assert "ERROR alter-strategy" in result.output

    def test_promote_refuses_a_file_edited_after_it_ran(
        self, run: Cli, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL)
        assert run("apply", "-t", "INFDBA-1", "--env", "dev").exit_code == 0
        migration.path.write_text(SQL + "DROP TABLE IF EXISTS t;\n", encoding="utf-8")
        status = run("status", "-t", "INFDBA-1", "--env", "dev")
        assert "Drifted" in status.output
        refused = run("promote", "INFDBA-1", "--to", "uat")
        assert refused.exit_code == 1
        assert "changed after it ran in dev" in refused.output
        assert not run.workspace.store.ticket_dirs(Environment.UAT, "INFDBA-1")


@pytest.fixture
def run(workspace: Workspace, monkeypatch: pytest.MonkeyPatch) -> Cli:
    return Cli(workspace, monkeypatch)
