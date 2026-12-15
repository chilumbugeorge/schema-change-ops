from __future__ import annotations

import shutil

import pytest

from schema_change_ops.domain.models import AlterStrategy, Engine, Environment
from schema_change_ops.execution.migrator import ApplyOptions, ClusterStatus, FileOutcome
from tests.integration.conftest import CLUSTER, Rig

pytestmark = pytest.mark.integration

CREATE = (
    "CREATE DATABASE IF NOT EXISTS it_dev;\n"
    "USE it_dev;\n"
    "CREATE TABLE IF NOT EXISTS orders (id int NOT NULL PRIMARY KEY, note varchar(20));\n"
    "INSERT INTO orders VALUES (1, 'a;b -- not a comment');\n"
)
FIRST = "20250101000000__it_dev__create_table.sql"
SECOND = "20250102000000__it_dev__alter_table.sql"


def test_apply_records_and_is_idempotent(rig: Rig) -> None:
    rig.write(FIRST, CREATE)
    assert rig.apply(dry_run=True).status is ClusterStatus.PLANNED
    assert rig.server.sql("SHOW DATABASES LIKE 'it_dev'") == []

    result = rig.apply()
    assert result.status is ClusterStatus.SUCCEEDED, result.error
    assert [check.passed for check in result.checks] == [True, True]
    assert rig.server.sql("SELECT note FROM it_dev.orders") == [{"note": "a;b -- not a comment"}]
    row = rig.changelog(FIRST)
    assert (row["status"], row["database"], row["executed_by"]) == ("Executed", "it_dev", "root")
    assert row["command"] == "create database create table insert"
    assert row["statements_done"] == 4

    again = rig.apply()
    assert again.status is ClusterStatus.UP_TO_DATE
    assert rig.server.sql("SELECT COUNT(*) AS n FROM it_dev.orders") == [{"n": 1}]


def test_failure_is_recorded_and_resumes_without_repeating_statements(rig: Rig) -> None:
    rig.write(
        FIRST,
        CREATE + "INSERT INTO missing_table VALUES (1);\nINSERT INTO orders VALUES (2, 'x');\n",
    )
    failed = rig.apply()
    assert failed.status is ClusterStatus.FAILED
    assert failed.files[0].outcome is FileOutcome.FAILED
    row = rig.changelog(FIRST)
    assert (row["status"], row["statements_done"]) == ("Failed", 4)
    assert "missing_table" in str(row["error"])

    rig.server.sql("CREATE TABLE it_dev.missing_table (id int PRIMARY KEY)")
    resumed = rig.apply()
    assert resumed.status is ClusterStatus.SUCCEEDED, resumed.error
    # Statement 4 (the first INSERT) ran once only, even though it has no guard.
    assert rig.server.sql("SELECT id FROM it_dev.orders ORDER BY id") == [{"id": 1}, {"id": 2}]
    assert rig.changelog(FIRST)["status"] == "Executed"


def test_edited_file_is_refused_after_execution(rig: Rig) -> None:
    migration = rig.write(FIRST, CREATE)
    assert rig.apply().status is ClusterStatus.SUCCEEDED
    migration.path.write_text(CREATE + "INSERT INTO orders VALUES (9, 'late');\n", encoding="utf-8")
    result = rig.apply()
    assert result.status is ClusterStatus.FAILED
    assert "drifted" in (result.error or "")
    assert rig.server.sql("SELECT COUNT(*) AS n FROM it_dev.orders") == [{"n": 1}]


def test_read_only_server_is_refused(rig: Rig) -> None:
    rig.write(FIRST, CREATE)
    rig.server.sql("SET GLOBAL read_only = ON")
    result = rig.apply()
    assert result.status is ClusterStatus.FAILED
    assert "read_only" in (result.error or "")
    assert rig.server.sql("SHOW DATABASES LIKE 'it_dev'") == []


def test_second_run_is_locked_out_while_one_is_in_progress(rig: Rig) -> None:
    rig.write(FIRST, CREATE)
    holder = rig.server.connect()
    try:
        with holder.cursor() as cursor:
            cursor.execute("SELECT GET_LOCK('schema_ops', 0)")
        result = rig.apply()
    finally:
        holder.close()
    assert result.status is ClusterStatus.FAILED
    assert "another schema migration" in (result.error or "")
    assert rig.apply().status is ClusterStatus.SUCCEEDED


def test_changelog_written_by_the_bash_tool_is_upgraded_in_place(rig: Rig) -> None:
    rig.server.sql("DROP DATABASE IF EXISTS percona")
    rig.server.sql("CREATE DATABASE percona")
    rig.server.sql(
        "CREATE TABLE percona.SCHEMA_CHANGELOG ("
        " `id` int unsigned NOT NULL AUTO_INCREMENT, `infdba` varchar(32) NOT NULL,"
        " `database` varchar(64) NOT NULL, `executed_by` varchar(32) NOT NULL,"
        " `status` varchar(16) DEFAULT NULL, `command` varchar(128) DEFAULT '',"
        " `migration_file` varchar(128) NOT NULL DEFAULT '',"
        " `executed_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY (`id`),"
        " UNIQUE KEY `unq_version_script` (`infdba`,`migration_file`))"
    )
    rig.server.sql(
        "INSERT INTO percona.SCHEMA_CHANGELOG VALUES "
        f"(null,'{rig.ticket}','it_dev','olddba','Executed','create table','{FIRST}',NOW())"
    )
    rig.write(FIRST, CREATE)
    rig.write(
        SECOND,
        "CREATE DATABASE IF NOT EXISTS it_dev;\nUSE it_dev;\n"
        "CREATE TABLE IF NOT EXISTS extra (id int PRIMARY KEY);\n",
    )
    result = rig.apply()
    assert result.status is ClusterStatus.SUCCEEDED, result.error
    assert [f.outcome for f in result.files] == [FileOutcome.ALREADY_EXECUTED, FileOutcome.APPLIED]
    assert rig.changelog(FIRST)["executed_by"] == "olddba"
    assert rig.changelog(SECOND)["checksum"] is not None
    rig.server.sql("DROP DATABASE percona")


def test_guarded_alter_is_engine_specific(rig: Rig) -> None:
    rig.write(FIRST, CREATE)
    rig.write(SECOND, "USE it_dev;\nALTER TABLE orders ADD COLUMN IF NOT EXISTS qty int;\n")
    result = rig.apply()
    if rig.server.engine is Engine.MYSQL:
        assert result.status is ClusterStatus.FAILED
        assert "MariaDB syntax" in result.files[0].detail
        assert rig.server.sql("SHOW DATABASES LIKE 'it_dev'") == []
    else:
        assert result.status is ClusterStatus.SUCCEEDED, result.error
        columns = rig.server.sql("SHOW COLUMNS FROM it_dev.orders")
        assert [column["Field"] for column in columns] == ["id", "note", "qty"]


@pytest.mark.skipif(
    shutil.which("pt-online-schema-change") is None, reason="pt-online-schema-change not installed"
)
def test_online_alter_through_pt_osc(rig: Rig) -> None:
    rig.write(FIRST, CREATE)
    rig.write(SECOND, "USE it_dev;\nALTER TABLE orders ADD COLUMN qty int NOT NULL DEFAULT 0;\n")
    result = rig.migrator.run(
        rig.workspace.inventory.cluster(CLUSTER),
        Environment.DEV,
        rig.workspace.store.migrations(Environment.DEV),
        ApplyOptions(run_id="integration", strategy=AlterStrategy.PT_OSC),
    )
    assert result.status is ClusterStatus.SUCCEEDED, result.error
    assert "[pt-osc]" in result.files[1].steps[1]
    assert rig.server.sql("SELECT qty FROM it_dev.orders") == [{"qty": 0}]
    # --no-drop-old-table keeps the previous copy for manual clean-up, as the Bash tool did.
    assert rig.server.sql("SHOW TABLES FROM it_dev LIKE '\\_orders\\_old'")


def test_auto_runs_instant_changes_without_pt_osc(rig: Rig) -> None:
    rig.write(FIRST, CREATE)
    rig.write(SECOND, "USE it_dev;\nALTER TABLE orders ADD COLUMN qty int NOT NULL DEFAULT 0;\n")
    result = rig.apply(strategy=AlterStrategy.AUTO)
    assert result.status is ClusterStatus.SUCCEEDED, result.error
    assert result.files[1].steps[1].startswith("[instant] ALTER TABLE orders")
    assert rig.server.sql("SELECT qty FROM it_dev.orders") == [{"qty": 0}]
    # pt-osc never ran, so there is no leftover copy of the table.
    assert rig.server.sql("SHOW TABLES FROM it_dev LIKE '\\_orders\\_old'") == []


@pytest.mark.skipif(
    shutil.which("pt-online-schema-change") is None, reason="pt-online-schema-change not installed"
)
def test_auto_falls_back_to_pt_osc_when_instant_is_refused(rig: Rig) -> None:
    rig.write(FIRST, CREATE)
    # Building a secondary index is never INSTANT on MySQL or MariaDB.
    rig.write(SECOND, "USE it_dev;\nALTER TABLE orders ADD INDEX ix_note (note);\n")
    result = rig.apply(strategy=AlterStrategy.AUTO)
    assert result.status is ClusterStatus.SUCCEEDED, result.error
    step = result.files[1].steps[1]
    assert step.startswith("[pt-osc] ALTER TABLE orders"), step
    assert "INSTANT refused: 184" in step
    indexes = rig.server.sql("SHOW INDEX FROM it_dev.orders WHERE Key_name = 'ix_note'")
    assert len(indexes) == 1
    assert rig.server.sql("SHOW TABLES FROM it_dev LIKE '\\_orders\\_old'")


def test_plan_reports_the_size_of_tables_pt_osc_may_rebuild(rig: Rig) -> None:
    rig.write(FIRST, CREATE)
    assert rig.apply().status is ClusterStatus.SUCCEEDED
    rig.write(SECOND, "USE it_dev;\nALTER TABLE orders ADD INDEX ix_note (note);\n")
    result = rig.apply(dry_run=True, strategy=AlterStrategy.AUTO)
    assert result.status is ClusterStatus.PLANNED, result.error
    (size,) = [check for check in result.checks if check.name == "table-size"]
    assert size.passed
    assert not size.warning
    assert size.detail.startswith("pt-osc may rebuild it_dev.orders 0.0 GiB")
