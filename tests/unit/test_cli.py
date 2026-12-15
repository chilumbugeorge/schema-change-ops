from __future__ import annotations

import json
from pathlib import Path

import pytest
from typer.testing import CliRunner, Result

from schema_change_ops.cli import app as cli
from schema_change_ops.cli.main import app
from schema_change_ops.domain.models import Environment
from schema_change_ops.service import Workspace
from schema_change_ops.store.promotion import read_lineage
from tests.conftest import MigrationWriter
from tests.unit.fakes import FakeConnector, FakeServer

SQL = (
    "CREATE DATABASE IF NOT EXISTS app_dev;\n"
    "USE app_dev;\n"
    "CREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY);\n"
)
HOSTS = [
    f"{role}.{cluster}.{env}"
    for role in ("primary", "replica")
    for cluster in ("main", "shard-a", "shard-b", "mysql")
    for env in ("dev", "uat", "prod")
]


class Cli:
    def __init__(self, workspace: Workspace, monkeypatch: pytest.MonkeyPatch) -> None:
        self.workspace = workspace
        self.servers = {host: FakeServer() for host in HOSTS}
        for host in HOSTS:
            if ".mysql." in host:
                self.servers[host].version = "8.4.3"
        self._runner = CliRunner()
        monkeypatch.setattr(cli, "make_connector", lambda *_: FakeConnector(self.servers))
        monkeypatch.setenv("SCHEMA_OPS_USER", "dba")
        monkeypatch.setenv("SCHEMA_OPS_PASSWORD", "not-a-real-secret")
        monkeypatch.delenv("NOMAD_NAMESPACE", raising=False)

    def __call__(self, *args: str, input: str | None = None) -> Result:
        return self._runner.invoke(app, ["--root", str(self.workspace.root), *args], input=input)

    def executed(self, host: str) -> list[str]:
        return self.servers[host].executed


@pytest.fixture
def run(workspace: Workspace, monkeypatch: pytest.MonkeyPatch) -> Cli:
    return Cli(workspace, monkeypatch)


def test_version_and_help(run: Cli) -> None:
    assert run("--version").output.strip() == "2.0.0"
    output = run("--help").output
    for command in ("new", "lint", "status", "plan", "apply", "promote", "inventory", "guide"):
        assert command in output


def test_new_creates_in_dev_and_makes_the_file_idempotent(
    run: Cli, monkeypatch: pytest.MonkeyPatch
) -> None:
    def fake_editor(path: Path) -> None:
        path.write_text(
            path.read_text() + "create table orders (id int PRIMARY KEY);\n", encoding="utf-8"
        )

    monkeypatch.setattr(cli, "_open_editor", fake_editor)
    result = run(
        "new", "-c", "dba-main-db", "-t", "INFDBA-42", "-s", "shop_dev",
        "--change-type", "create_table", "--edit", "--create-schema",
    )  # fmt: skip
    assert result.exit_code == 0, result.output
    assert "Environment: dev" in result.output
    assert "DB Cluster: dba-main-db" in result.output
    assert "Promotion order: DEV -> UAT -> PROD" in result.output
    (migration,) = run.workspace.store.require_ticket(Environment.DEV, "INFDBA-42")
    assert migration.filename.endswith("__shop_dev__create_table.sql")
    assert "create table IF NOT EXISTS orders (id int PRIMARY KEY);" in migration.read_text()


@pytest.mark.parametrize(
    ("args", "message"),
    [
        (["-c", "nope", "-t", "INFDBA-1", "-s", "a_dev"], "neither a cluster nor a group"),
        (["-c", "dba-main-db", "-t", "JIRA-1", "-s", "a_dev"], "not a valid ticket"),
        (["-c", "dba-main-db", "-t", "INFDBA-1", "-s", "bad name"], "not a valid schema name"),
        (["-c", "dba-main-db", "-t", "INFDBA-1"], "missing option"),
    ],
)
def test_new_validates_input(run: Cli, args: list[str], message: str) -> None:
    result = run("new", *args, "--change-type", "create_table", "--no-edit")
    assert result.exit_code == 1
    assert message in result.output


def test_new_warns_when_the_schema_lacks_the_dev_suffix(run: Cli) -> None:
    result = run(
        "new", "-c", "dba-main-db", "-t", "INFDBA-1", "-s", "shop",
        "--change-type", "create_table", "--no-edit", "--no-create-schema",
    )  # fmt: skip
    assert result.exit_code == 0
    assert "normally end in '_dev'" in result.output


def test_list_show_and_delete(run: Cli, write_migration: MigrationWriter) -> None:
    migration = write_migration(SQL)
    assert run("list", "--env", "dev").output.strip() == (
        f"dba-main-db/INFDBA-1/{migration.filename}"
    )
    assert run("list", "--env", "uat").output.strip() == "No migrations found in uat"
    assert run("list", "--env", "uat", "-t", "INFDBA-1").exit_code == 1
    assert run("show", migration.filename, "--env", "dev").output == SQL
    assert run("show", migration.filename, "--env", "prod").exit_code == 1

    assert run("delete", "--env", "dev").exit_code == 1
    refused = run("delete", "--env", "dev", "--file", migration.filename)
    assert refused.exit_code == 1
    assert "without --yes" in refused.output
    assert run("delete", "--env", "dev", "--file", migration.filename, "--yes").exit_code == 0
    assert not migration.path.exists()


def test_delete_refuses_to_orphan_a_promoted_copy(
    run: Cli, write_migration: MigrationWriter
) -> None:
    write_migration(SQL)
    assert run("promote", "INFDBA-1", "--to", "uat", "--attest", "test").exit_code == 0
    refused = run("delete", "--env", "dev", "--ticket", "INFDBA-1", "--yes")
    assert refused.exit_code == 1
    assert "already promoted to uat" in refused.output
    assert run("delete", "--env", "dev", "--ticket", "INFDBA-1", "--yes", "--force").exit_code == 0


def test_edit_is_refused_for_promoted_files(
    run: Cli, write_migration: MigrationWriter, monkeypatch: pytest.MonkeyPatch
) -> None:
    opened: list[Path] = []
    monkeypatch.setattr(cli, "_open_editor", opened.append)
    migration = write_migration(SQL)
    assert run("edit", migration.filename, "--env", "dev").exit_code == 0
    assert opened == [migration.path]
    run("promote", "INFDBA-1", "--to", "uat", "--attest", "test")
    (uat,) = run.workspace.store.require_ticket(Environment.UAT, "INFDBA-1")
    refused = run("edit", uat.filename, "--env", "uat")
    assert refused.exit_code == 1
    assert "edit it in dev and promote again" in refused.output


def test_lint_reports_and_fixes(run: Cli, write_migration: MigrationWriter) -> None:
    migration = write_migration("USE app_dev;\nCREATE TABLE t (id int PRIMARY KEY);\n")
    result = run("lint", "-t", "INFDBA-1", "--env", "dev")
    assert result.exit_code == 0
    assert "WARNING W101" in result.output
    fixed = run("lint", "-t", "INFDBA-1", "--env", "dev", "--fix")
    assert "fixed" in fixed.output
    assert "  ok" in fixed.output
    assert (
        migration.read_text()
        == "USE app_dev;\nCREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY);\n"
    )

    migration.path.write_text("USE a; SELECT 1; USE b; SELECT 2;", encoding="utf-8")
    broken = run("lint", "-t", "INFDBA-1", "--env", "dev")
    assert broken.exit_code == 1
    assert "ERROR E003" in broken.output


def test_plan_then_apply_then_status_in_dev(run: Cli, write_migration: MigrationWriter) -> None:
    migration = write_migration(SQL)
    planned = run("plan", "-t", "INFDBA-1", "--env", "dev")
    assert planned.exit_code == 0, planned.output
    assert "Planning INFDBA-1 in DEV on 1 cluster(s): dba-main-db" in planned.output
    assert "[direct] CREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY)" in planned.output
    assert run.executed("primary.main.dev") == []
    assert "Pending" in run("status", "-t", "INFDBA-1", "--env", "dev").output

    applied = run("apply", "-t", "INFDBA-1", "--env", "dev")
    assert applied.exit_code == 0, applied.output
    assert "dba-main-db (primary.main.dev): succeeded" in applied.output
    assert len(run.executed("primary.main.dev")) == 3
    reports = list((run.workspace.root / "reports").glob("*.json"))
    assert len(reports) == 1
    assert json.loads(reports[0].read_text())["ok"] is True

    status = run("status", "-t", "INFDBA-1", "--env", "dev")
    assert f"EXECUTED: {migration.filename}" in status.output
    again = run("apply", "-t", "INFDBA-1", "--env", "dev", "--json")
    assert json.loads(again.output)["counts"] == {"up-to-date": 1}


def test_plan_shows_the_auto_path(run: Cli, write_migration: MigrationWriter) -> None:
    write_migration(SQL + "ALTER TABLE t ADD COLUMN IF NOT EXISTS c int;\n")
    planned = run("plan", "-t", "INFDBA-1", "--env", "dev", "--alter-strategy", "auto")
    assert planned.exit_code == 0, planned.output
    assert "[instant-or-pt-osc] ALTER TABLE t ADD COLUMN IF NOT EXISTS c int" in planned.output


def test_full_promotion_flow_dev_uat_prod(run: Cli, write_migration: MigrationWriter) -> None:
    write_migration(SQL)

    early = run("promote", "INFDBA-1", "--to", "uat")
    assert early.exit_code == 1
    assert "has not been fully executed in dev" in early.output
    skipping = run("promote", "INFDBA-1", "--to", "prod")
    assert skipping.exit_code == 1
    assert "in order: DEV -> UAT -> PROD" in skipping.output
    assert "schema-ops promote INFDBA-1 --to uat" in skipping.output

    assert run("apply", "-t", "INFDBA-1", "--env", "dev").exit_code == 0
    promoted = run("promote", "INFDBA-1", "--to", "uat")
    assert promoted.exit_code == 0, promoted.output
    assert "New uat copy: migrations/uat/dba-main-db/INFDBA-1" in promoted.output
    uat_dir = run.workspace.store.ticket_dirs(Environment.UAT, "INFDBA-1")[0]
    lineage = read_lineage(uat_dir)
    assert lineage is not None
    assert lineage.verification == "live"

    assert run("promote", "INFDBA-1", "--to", "prod").exit_code == 1
    assert run("apply", "-t", "INFDBA-1", "--env", "uat").exit_code == 0
    assert "USE app_test" in run.executed("primary.main.uat")
    assert run("promote", "INFDBA-1", "--to", "prod").exit_code == 0

    unconfirmed = run("apply", "-t", "INFDBA-1", "--env", "prod")
    assert unconfirmed.exit_code == 1
    assert "--confirm prod" in unconfirmed.output
    assert run.executed("primary.main.prod") == []
    assert run("plan", "-t", "INFDBA-1", "--env", "prod").exit_code == 0
    confirmed = run("apply", "-t", "INFDBA-1", "--env", "prod", "--confirm", "prod")
    assert confirmed.exit_code == 0, confirmed.output
    assert run.executed("primary.main.prod") == [
        "CREATE DATABASE IF NOT EXISTS app",
        "USE app",
        "CREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY)",
    ]


def test_gate_blocks_files_that_skipped_dev_unless_overridden(
    run: Cli, write_migration: MigrationWriter
) -> None:
    write_migration(SQL, env=Environment.UAT)
    blocked = run("apply", "-t", "INFDBA-1", "--env", "uat")
    assert blocked.exit_code == 1
    assert "did not come through dev" in blocked.output
    assert run.executed("primary.main.uat") == []
    assert run("plan", "-t", "INFDBA-1", "--env", "uat").exit_code == 1

    forced = run("apply", "-t", "INFDBA-1", "--env", "uat", "--override-gate", "P1 incident 77")
    assert forced.exit_code == 0, forced.output
    assert "GATE OVERRIDDEN (P1 incident 77)" in forced.output
    report = json.loads(next((run.workspace.root / "reports").glob("*.json")).read_text())
    assert report["gate_override"] == "P1 incident 77"


def test_attested_promotion_records_the_reason(run: Cli, write_migration: MigrationWriter) -> None:
    write_migration(SQL)
    result = run("promote", "INFDBA-1", "--to", "uat", "--attest", "dev not reachable from here")
    assert result.exit_code == 0
    lineage = read_lineage(run.workspace.store.ticket_dirs(Environment.UAT, "INFDBA-1")[0])
    assert lineage is not None
    assert (lineage.verification, lineage.reason) == ("attested", "dev not reachable from here")


def test_group_rollout_with_filters_and_failure_handling(
    run: Cli, write_migration: MigrationWriter
) -> None:
    write_migration(SQL, target="shards")
    only_a = run("apply", "-t", "INFDBA-1", "--env", "dev", "-c", "dba-shard-a-db")
    assert only_a.exit_code == 0
    assert run.executed("primary.shard-b.dev") == []

    run.servers["primary.shard-b.dev"].read_only = "ON"
    failed = run("apply", "-t", "INFDBA-1", "--env", "dev", "--group", "shards")
    assert failed.exit_code == 1
    assert "dba-shard-a-db (primary.shard-a.dev): up-to-date" in failed.output
    assert "dba-shard-b-db (primary.shard-b.dev): failed" in failed.output

    run.servers["primary.shard-b.dev"].read_only = "OFF"
    assert run("apply", "-t", "INFDBA-1", "--env", "dev", "-l", "tier=low").exit_code == 0
    assert len(run.executed("primary.shard-b.dev")) == 3
    assert run("apply", "-t", "INFDBA-1", "--env", "dev", "-c", "dba-main-db").exit_code == 1
    assert run("apply", "-t", "INFDBA-1", "--env", "dev", "-l", "broken").exit_code == 1


def test_validation_covers_every_engine_before_any_cluster_is_touched(
    run: Cli, write_migration: MigrationWriter
) -> None:
    write_migration(
        "USE app_dev; ALTER TABLE t ADD COLUMN IF NOT EXISTS c int;", target="dba-mysql-db"
    )
    result = run("apply", "-t", "INFDBA-1", "--env", "dev")
    assert result.exit_code == 1
    assert "MariaDB syntax and fails on MySQL" in result.output
    assert run.servers["primary.mysql.dev"].connections == 0


def test_destructive_change_needs_the_flag(run: Cli, write_migration: MigrationWriter) -> None:
    write_migration("USE app_dev; DROP TABLE IF EXISTS t;")
    assert "--allow-destructive" in run("apply", "-t", "INFDBA-1", "--env", "dev").output
    assert run("apply", "-t", "INFDBA-1", "--env", "dev", "--allow-destructive").exit_code == 0


def test_environment_is_detected_from_nomad(
    run: Cli, write_migration: MigrationWriter, monkeypatch: pytest.MonkeyPatch
) -> None:
    write_migration(SQL)
    monkeypatch.setenv("NOMAD_NAMESPACE", "dba-tools-db")
    monkeypatch.setenv("NOMAD_META_ENVIRONMENT", "dba-dev")
    result = run("list")
    assert "Environment auto-detected: DEV" in result.output
    monkeypatch.delenv("NOMAD_NAMESPACE")
    missing = run("list")
    assert missing.exit_code == 1
    assert "no environment given" in missing.output


def test_inventory_commands(run: Cli) -> None:
    listed = run("inventory", "list").output
    assert "dba-mysql-db\tmysql" in listed
    assert "group shards: dba-shard-a-db, dba-shard-b-db" in listed
    assert "OK: 4 clusters, 1 groups" in run("inventory", "validate").output
    (run.workspace.root / "migrations" / "dev" / "ghost" / "INFDBA-1").mkdir(parents=True)
    assert run("inventory", "validate").exit_code == 1


def test_guide_walks_the_menu(
    run: Cli, write_migration: MigrationWriter, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(cli, "is_interactive", lambda: True)
    migration = write_migration(SQL)
    result = run(
        "guide",
        input=f"dev\n2\nINFDBA-1\ny\ndev\n4\n{migration.filename}\nn\n",
    )
    assert result.exit_code == 0, result.output
    assert "Please choose a migration action" in result.output
    assert f"dba-main-db/INFDBA-1/{migration.filename}" in result.output
    assert "CREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY);" in result.output
    assert "Error" not in result.output
    assert result.output.rstrip().endswith("Good bye")


def test_guide_asks_the_same_prompt_again_after_a_bad_entry(
    run: Cli, write_migration: MigrationWriter, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(cli, "is_interactive", lambda: True)
    migration = write_migration(SQL)
    answers = [
        "qa",
        "dev",  # unknown environment, then a valid one
        "2",
        "aaaa",
        "INFDBA-404",
        "INFDBA-1",  # bad key, missing ticket, then a real one
        "y",
        "dev",
        "4",
        "nope.sql",
        migration.filename,  # missing file, then a real one
        "n",
    ]
    result = run("guide", input="\n".join(answers) + "\n")
    assert result.exit_code == 0, result.output
    output = result.output
    assert "'qa' is not an environment" in output
    assert "'aaaa' is not a valid ticket" in output
    assert "ticket INFDBA-404 not found in dev" in output
    assert "migration file nope.sql not found in dev" in output
    assert output.count("Do you want to perform another transaction?") == 2
    assert output.count("Enter INFDBA for this migration") == 3
    assert f"dba-main-db/INFDBA-1/{migration.filename}" in output
    assert "CREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY);" in output


def test_guide_create_re_asks_ticket_and_schema(run: Cli, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(cli, "is_interactive", lambda: True)
    monkeypatch.setattr(cli, "_open_editor", lambda path: None)
    run.servers["primary.main.dev"].schemas = {"company_trade"}
    answers = [
        "dev", "1", "1", "bad", "INFDBA-7", "2",
        "bad schema!",  # invalid name
        "company_trdae", "n",  # a typo: the tool says it does not exist, and we decline
        "company_trade",  # exists, so no question
        "n",
    ]  # fmt: skip
    result = run("guide", input="\n".join(answers) + "\n")
    assert result.exit_code == 0, result.output
    output = result.output
    assert "'bad' is not a valid ticket" in output
    assert "'bad schema!' is not a valid schema name" in output
    assert "Schema 'company_trdae' does not exist on dba-main-db in DEV." in output
    assert "Schema 'company_trade' exists in DEV" in output
    assert "Migration has been created." in output
    assert output.count("Do you want to perform another transaction?") == 1
    (migration,) = run.workspace.store.require_ticket(Environment.DEV, "INFDBA-7")
    assert migration.filename.endswith("__company_trade__create_table.sql")
    assert "CREATE DATABASE" not in migration.read_text()
    assert "USE company_trade ;" in migration.read_text()


def test_guide_creates_a_missing_schema_only_when_confirmed(
    run: Cli, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(cli, "is_interactive", lambda: True)
    monkeypatch.setattr(cli, "_open_editor", lambda path: None)
    answers = ["dev", "1", "1", "INFDBA-8", "2", "employee", "y", "n"]
    result = run("guide", input="\n".join(answers) + "\n")
    assert result.exit_code == 0, result.output
    assert "Create schema 'employee' as part of this migration?" in result.output
    (migration,) = run.workspace.store.require_ticket(Environment.DEV, "INFDBA-8")
    assert "CREATE DATABASE IF NOT EXISTS employee ;" in migration.read_text()


def test_new_refuses_a_missing_schema_unless_told_to_create_it(run: Cli) -> None:
    args = ["new", "-c", "dba-main-db", "-t", "INFDBA-9", "-s", "employee",
            "--change-type", "create_table", "--no-edit"]  # fmt: skip
    refused = run(*args)
    assert refused.exit_code == 1
    assert "pass --create-schema to create it" in refused.output
    assert not run.workspace.store.ticket_dirs(Environment.DEV, "INFDBA-9")

    run.servers["primary.main.dev"].schemas = {"employee"}
    existing = run(*args)
    assert existing.exit_code == 0, existing.output
    (migration,) = run.workspace.store.require_ticket(Environment.DEV, "INFDBA-9")
    assert "CREATE DATABASE" not in migration.read_text()


def test_new_needs_a_decision_when_dev_cannot_be_checked(run: Cli) -> None:
    del run.servers["primary.main.dev"]
    args = ["new", "-c", "dba-main-db", "-t", "INFDBA-9", "-s", "employee",
            "--change-type", "create_table", "--no-edit"]  # fmt: skip
    refused = run(*args)
    assert refused.exit_code == 1
    assert "could not check whether schema 'employee' exists" in refused.output
    assert run(*args, "--no-create-schema").exit_code == 0


def test_create_database_migrations_always_create_the_schema(run: Cli) -> None:
    result = run(
        "new", "-c", "dba-main-db", "-t", "INFDBA-3", "-s", "employee",
        "--change-type", "create_database", "--no-edit",
    )  # fmt: skip
    assert result.exit_code == 0, result.output
    (migration,) = run.workspace.store.require_ticket(Environment.DEV, "INFDBA-3")
    assert "CREATE DATABASE IF NOT EXISTS employee ;" in migration.read_text()


def test_ticket_prefix_comes_from_settings(run: Cli) -> None:
    settings_file = run.workspace.root / "config" / "settings.yaml"
    settings_file.write_text(settings_file.read_text() + "ticket_prefix: DBAOPS\n", "utf-8")
    created = run(
        "new", "-c", "dba-main-db", "-t", "dbaops-5", "-s", "shop_dev",
        "--change-type", "create_table", "--no-edit", "--create-schema",
    )  # fmt: skip
    assert created.exit_code == 0, created.output
    assert "DBAOPS : DBAOPS-5" in created.output
    assert run.workspace.store.ticket_dirs(Environment.DEV, "DBAOPS-5")

    refused = run("plan", "-t", "INFDBA-5", "--env", "dev")
    assert refused.exit_code == 1
    assert "expected a Jira key like DBAOPS-1234" in refused.output
    assert run("list", "--env", "dev", "-t", "dbaops-5").exit_code == 0


def test_glob_characters_in_a_ticket_are_refused(
    run: Cli, write_migration: MigrationWriter
) -> None:
    write_migration(SQL)
    result = run("apply", "-t", "INFDBA-*", "--env", "dev")
    assert result.exit_code == 1
    assert "not a valid ticket" in result.output
    assert run.executed("primary.main.dev") == []


def test_summary_describes_files_for_a_pull_request(
    run: Cli, write_migration: MigrationWriter
) -> None:
    created = write_migration(SQL)
    dropped = write_migration(
        "USE app_dev;\nDROP TABLE IF EXISTS old ;\n-- a ``` fence inside the SQL\n",
        name="20250102000000__app_dev__drop_table.sql",
    )
    paths = [str(m.path.relative_to(run.workspace.root)) for m in (created, dropped)]

    text = run("summary", *paths)
    assert text.exit_code == 0, text.output
    assert "DB Cluster: dba-main-db" in text.output
    assert "DB Schema : app_dev (created by this migration)" in text.output
    assert f"Path: {paths[1]}" in text.output

    comment = run("summary", "--markdown", *paths).output
    assert comment.startswith("<!-- schema-ops-summary -->\n")
    assert (
        f"| DEV | dba-main-db | `app_dev` (new) | INFDBA-1 | `{created.filename}` | ✅ |" in comment
    )
    assert f"`{dropped.filename}` | ⚠️ destructive |" in comment
    assert "- Destructive: statement 2: drop table (needs `--allow-destructive`)" in comment
    assert "````sql\nUSE app_dev;" in comment  # the fence is longer than any run inside

    by_ticket = run("summary", "-t", "INFDBA-1", "--env", "dev")
    assert by_ticket.output == text.output


@pytest.mark.parametrize(
    ("path", "message"),
    [
        ("README.md", "not inside the migrations folder"),
        ("migrations/dev/x.sql", "is not migrations/<env>/<cluster>/<ticket>/<file>.sql"),
        ("migrations/qa/c/T-1/f.sql", "'qa' is not an environment"),
        ("migrations/dev/c/T-1/missing.sql", "does not exist"),
    ],
)
def test_summary_refuses_paths_outside_migrations(run: Cli, path: str, message: str) -> None:
    result = run("summary", path)
    assert result.exit_code == 1
    assert message in result.output


def _promote_to_uat(run: Cli, ticket: str = "INFDBA-1") -> Path:
    assert run("apply", "-t", ticket, "--env", "dev").exit_code == 0
    assert run("promote", ticket, "--to", "uat").exit_code == 0
    (directory,) = run.workspace.store.ticket_dirs(Environment.UAT, ticket)
    return directory


def test_check_promotions_accepts_dev_and_promoted_files(
    run: Cli, write_migration: MigrationWriter
) -> None:
    write_migration(SQL)
    assert run("check-promotions").exit_code == 0
    _promote_to_uat(run)
    result = run("check-promotions")
    assert result.exit_code == 0, result.output
    assert "OK: promotion order DEV -> UAT -> PROD was followed" in result.output


@pytest.mark.parametrize(("env", "below"), [(Environment.UAT, "dev"), (Environment.PROD, "uat")])
def test_check_promotions_fails_a_migration_that_skipped_a_step(
    run: Cli, write_migration: MigrationWriter, env: Environment, below: str
) -> None:
    write_migration(SQL)  # being in DEV is not enough: it has to be promoted from there
    skipped = write_migration(SQL, env=env)
    result = run("check-promotions")
    assert result.exit_code == 1
    assert f"it was not promoted from {below}" in result.output
    assert "must go through DEV -> UAT -> PROD in sequence" in result.output
    comment = run("summary", "--markdown", str(skipped.path)).output
    assert "❌" in comment
    assert f"it was not promoted from {below}" in comment


def test_check_promotions_looks_only_at_the_tickets_of_the_given_files(
    run: Cli, write_migration: MigrationWriter
) -> None:
    write_migration(SQL, env=Environment.UAT, ticket="INFDBA-9")  # already merged, not ours
    write_migration(SQL)
    uat = _promote_to_uat(run)
    paths = [
        "migrations/dev/.gitkeep",
        "migrations/dev/dba-main-db/INFDBA-1/20250101000000__app_dev__create_table.sql",
        "migrations/uat/dba-main-db/INFDBA-1/promotion.yaml",
    ]
    assert run("check-promotions", *paths).exit_code == 0
    assert run("check-promotions", "migrations/dev/.gitkeep").exit_code == 0
    assert run("check-promotions").exit_code == 1
    assert run("check-promotions", "README.md").exit_code == 1

    # Deleting only the promotion record is caught through the deleted path.
    (uat / "promotion.yaml").unlink()
    assert "has no promotion.yaml" in run("check-promotions", paths[2]).output


def test_check_promotions_compares_with_the_environment_below(
    run: Cli, write_migration: MigrationWriter
) -> None:
    source = write_migration(SQL)
    uat = _promote_to_uat(run)
    changed = f"migrations/dev/dba-main-db/INFDBA-1/{source.filename}"
    source.path.write_text(SQL + "DROP TABLE IF EXISTS t;\n", encoding="utf-8")
    assert "changed after it was promoted" in run("check-promotions", changed).output
    source.path.unlink()
    assert f"{source.filename} does not exist" in run("check-promotions", changed).output

    (uat / "promotion.yaml").write_text("ticket: [", encoding="utf-8")
    broken = run("check-promotions", changed)
    assert broken.exit_code == 1
    assert "not a valid promotion record" in broken.output


def test_apply_records_audit_fields(run: Cli, write_migration: MigrationWriter) -> None:
    migration = write_migration(
        "USE app;\nDROP TABLE IF EXISTS old_t;\n",
        env=Environment.UAT,
        name="20250101000000__app__drop_table.sql",
    )
    result = run(
        "apply", "-t", "INFDBA-1", "--env", "uat", "--cluster", "dba-main-db",
        "--allow-destructive", "--override-gate", "hotfix INFDBA-9",
    )  # fmt: skip
    assert result.exit_code == 0, result.output
    server = run.servers["primary.main.uat"]
    row = server.rows[("INFDBA-1", migration.filename)]
    assert row["override_reason"] == "hotfix INFDBA-9"
    assert row["waived_rules"] == "destructive"
    (attempt,) = server.history
    assert attempt["status"] == "Executed"
    assert attempt["executed_by"] == "dba"
    assert attempt["override_reason"] == "hotfix INFDBA-9"


def test_table_size_warning_is_printed_as_a_warning(capsys: pytest.CaptureFixture[str]) -> None:
    from schema_change_ops.execution.migrator import ClusterResult, ClusterStatus  # noqa: PLC0415
    from schema_change_ops.safety.checks import CheckResult  # noqa: PLC0415

    result = ClusterResult(
        "dba-main-db",
        ClusterStatus.PLANNED,
        checks=[
            CheckResult("engine", True, "mariadb 10.11"),
            CheckResult("table-size", True, "pt-osc may rebuild app.t 42.0 GiB", warning=True),
        ],
    )
    cli._print_cluster(result)
    out = capsys.readouterr().out
    assert "check engine: ok - mariadb 10.11" in out
    assert "check table-size: WARNING - pt-osc may rebuild app.t 42.0 GiB" in out
