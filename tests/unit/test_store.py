from __future__ import annotations

from datetime import UTC, datetime

import pytest

from schema_change_ops.domain.models import ChangeType, Environment
from schema_change_ops.errors import (
    MigrationExistsError,
    MigrationNotFoundError,
    PromotionError,
)
from schema_change_ops.service import Workspace
from schema_change_ops.store.promotion import gate_violations, promote, read_lineage
from schema_change_ops.store.repository import LINEAGE_FILE
from tests.conftest import MigrationWriter

NOW = datetime(2026, 1, 2, 3, 4, 5, tzinfo=UTC)
SQL = (
    "CREATE DATABASE IF NOT EXISTS app_dev;\n"
    "USE app_dev;\n"
    "CREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY);\n"
)


def do_promote(workspace: Workspace, to: Environment, ticket: str = "INFDBA-1") -> None:
    promote(
        workspace.store,
        workspace.settings,
        ticket,
        to,
        promoted_by="alice",
        verification="live",
        reason=None,
        now=NOW,
    )


class TestStore:
    def test_create_scaffolds_a_file_in_the_expected_place(self, workspace: Workspace) -> None:
        migration = workspace.store.create(
            Environment.DEV, "dba-main-db", "INFDBA-7", "app_dev", ChangeType.ALTER_TABLE, NOW
        )
        assert migration.path == (
            workspace.root
            / "migrations/dev/dba-main-db/INFDBA-7/20260102030405__app_dev__alter_table.sql"
        )
        assert migration.schema == "app_dev"
        assert migration.change_type == "alter_table"
        text = migration.read_text()
        assert "CREATE DATABASE IF NOT EXISTS app_dev ;\nUSE app_dev ;\n" in text
        with pytest.raises(MigrationExistsError):
            workspace.store.create(
                Environment.DEV, "dba-main-db", "INFDBA-7", "app_dev", ChangeType.ALTER_TABLE, NOW
            )

    def test_listing_and_finding(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        write_migration(SQL, target="shards", name="20250102000000__app_dev__alter_table.sql")
        write_migration(SQL, ticket="INFDBA-2", name="20250103000000__app_dev__insert_data.sql")
        store = workspace.store
        assert len(store.migrations(Environment.DEV)) == 3
        assert [m.target for m in store.require_ticket(Environment.DEV, "INFDBA-1")] == [
            "dba-main-db",
            "shards",
        ]
        assert store.tickets(Environment.DEV) == [
            ("dba-main-db", "INFDBA-1"),
            ("dba-main-db", "INFDBA-2"),
            ("shards", "INFDBA-1"),
        ]
        found = store.find(Environment.DEV, "20250103000000__app_dev__insert_data.sql")
        assert found.ticket == "INFDBA-2"

    def test_wrong_environment_gives_a_helpful_error(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL)
        with pytest.raises(MigrationNotFoundError, match="wrong environment"):
            workspace.store.find(Environment.UAT, migration.filename)
        with pytest.raises(MigrationNotFoundError, match="wrong environment"):
            workspace.store.require_ticket(Environment.UAT, "INFDBA-1")

    def test_ambiguous_file_name(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        write_migration(SQL, target="shards")
        with pytest.raises(MigrationNotFoundError, match="ambiguous"):
            workspace.store.find(Environment.DEV, "20250101000000__app_dev__create_table.sql")

    def test_delete(self, workspace: Workspace, write_migration: MigrationWriter) -> None:
        first = write_migration(SQL)
        second = write_migration(SQL, name="20250102000000__app_dev__alter_table.sql")
        workspace.store.delete_file(first)
        assert second.path.exists()
        workspace.store.delete_file(second)
        assert not second.path.parent.exists()
        write_migration(SQL)
        workspace.store.delete_ticket(Environment.DEV, "INFDBA-1")
        assert workspace.store.migrations(Environment.DEV) == []
        with pytest.raises(MigrationNotFoundError):
            workspace.store.delete_ticket(Environment.DEV, "INFDBA-1")

    def test_legacy_file_names_have_no_schema(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration("", name="0000000000000000.sql")
        assert migration.schema is None
        assert migration.change_type is None


class TestPromotion:
    def test_dev_to_uat_to_prod_renames_schemas_and_records_lineage(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        source = write_migration(SQL)
        do_promote(workspace, Environment.UAT)
        (uat,) = workspace.store.require_ticket(Environment.UAT, "INFDBA-1")
        assert uat.filename == "20250101000000__app_test__create_table.sql"
        assert "USE app_test;" in uat.read_text()

        lineage = read_lineage(uat.path.parent)
        assert lineage is not None
        assert (lineage.source_environment, lineage.target_environment) == (
            Environment.DEV,
            Environment.UAT,
        )
        assert (lineage.promoted_by, lineage.verification) == ("alice", "live")
        assert lineage.entries[0].source_file == source.filename
        assert lineage.entries[0].source_checksum == source.checksum()
        assert lineage.entries[0].checksum == uat.checksum()

        do_promote(workspace, Environment.PROD)
        (prod,) = workspace.store.require_ticket(Environment.PROD, "INFDBA-1")
        assert prod.filename == "20250101000000__app__create_table.sql"
        assert "CREATE DATABASE IF NOT EXISTS app;\nUSE app;" in prod.read_text()

    def test_cannot_skip_an_environment(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        with pytest.raises(PromotionError) as raised:
            do_promote(workspace, Environment.PROD)
        message = str(raised.value)
        assert "cannot promote INFDBA-1 to prod: it is not in uat yet" in message
        assert "in order: DEV -> UAT -> PROD" in message
        assert "currently exists in: dev." in message
        assert "schema-ops promote INFDBA-1 --to uat" in message

    def test_an_unknown_ticket_is_reported_as_not_found(self, workspace: Workspace) -> None:
        with pytest.raises(MigrationNotFoundError, match="not found in any environment"):
            do_promote(workspace, Environment.PROD, ticket="INFDBA-404")

    def test_a_missing_middle_copy_is_not_sent_back_to_dev(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        do_promote(workspace, Environment.UAT)
        do_promote(workspace, Environment.PROD)
        for directory in workspace.store.ticket_dirs(Environment.UAT, "INFDBA-1"):
            for path in directory.iterdir():
                path.unlink()
            directory.rmdir()
        with pytest.raises(PromotionError) as raised:
            do_promote(workspace, Environment.PROD)
        message = str(raised.value)
        assert "currently exists in: dev, prod." in message
        assert "uat copy is missing" in message
        assert "--to" not in message

    def test_cannot_promote_into_the_first_environment(self, workspace: Workspace) -> None:
        with pytest.raises(PromotionError, match="first environment"):
            do_promote(workspace, Environment.DEV)

    def test_refuses_when_the_target_copy_exists(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        do_promote(workspace, Environment.UAT)
        with pytest.raises(MigrationExistsError, match="already exists"):
            do_promote(workspace, Environment.UAT)

    def test_a_ticket_spanning_targets_is_promoted_whole(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        write_migration(SQL, target="shards")
        do_promote(workspace, Environment.UAT)
        assert [m.target for m in workspace.store.require_ticket(Environment.UAT, "INFDBA-1")] == [
            "dba-main-db",
            "shards",
        ]

    def test_uat_copy_edited_after_promotion_cannot_reach_prod(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        do_promote(workspace, Environment.UAT)
        (uat,) = workspace.store.require_ticket(Environment.UAT, "INFDBA-1")
        uat.path.write_text(uat.read_text() + "DROP TABLE t;\n", encoding="utf-8")
        with pytest.raises(PromotionError, match="edited after it was promoted"):
            do_promote(workspace, Environment.PROD)


class TestGate:
    def test_first_environment_is_always_open(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL)
        assert (
            gate_violations(workspace.store, workspace.settings, Environment.DEV, [migration]) == []
        )

    def test_file_created_directly_in_uat_is_blocked(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL, env=Environment.UAT)
        (violation,) = gate_violations(
            workspace.store, workspace.settings, Environment.UAT, [migration]
        )
        assert "was not promoted from dev" in violation

    def test_promoted_ticket_passes_until_it_is_tampered_with(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        do_promote(workspace, Environment.UAT)
        store, settings = workspace.store, workspace.settings
        migrations = store.require_ticket(Environment.UAT, "INFDBA-1")
        assert gate_violations(store, settings, Environment.UAT, migrations) == []

        extra = migrations[0].path.parent / "20250109000000__app_test__drop_table.sql"
        extra.write_text("DROP TABLE t;", encoding="utf-8")
        migrations = store.require_ticket(Environment.UAT, "INFDBA-1")
        (violation,) = gate_violations(store, settings, Environment.UAT, migrations)
        assert "was added in uat and never ran in dev" in violation

    def test_lineage_from_the_wrong_environment_is_rejected(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        write_migration(SQL)
        do_promote(workspace, Environment.UAT)
        uat_dir = workspace.store.ticket_dirs(Environment.UAT, "INFDBA-1")[0]
        prod_dir = workspace.store.ticket_dir(Environment.PROD, "dba-main-db", "INFDBA-1")
        prod_dir.parent.mkdir(parents=True, exist_ok=True)
        uat_dir.rename(prod_dir)
        migrations = workspace.store.require_ticket(Environment.PROD, "INFDBA-1")
        (violation,) = gate_violations(
            workspace.store, workspace.settings, Environment.PROD, migrations
        )
        assert "promoted from dev to uat, not from uat to prod" in violation

    def test_corrupt_lineage_file(
        self, workspace: Workspace, write_migration: MigrationWriter
    ) -> None:
        migration = write_migration(SQL, env=Environment.UAT)
        (migration.path.parent / LINEAGE_FILE).write_text("ticket: [", encoding="utf-8")
        with pytest.raises(PromotionError, match="not a valid promotion record"):
            read_lineage(migration.path.parent)


def test_without_suffixes_promotion_keeps_schema_names(
    workspace: Workspace, write_migration: MigrationWriter
) -> None:
    settings_file = workspace.root / "config" / "settings.yaml"
    settings_file.write_text(
        settings_file.read_text()
        .replace("schema_suffix: _dev", "")
        .replace("schema_suffix: _test", ""),
        encoding="utf-8",
    )
    sql = (
        "CREATE DATABASE IF NOT EXISTS app;\nUSE app;\n"
        "CREATE TABLE IF NOT EXISTS t (id int PRIMARY KEY);\n"
    )
    source = write_migration(sql, name="20250101000000__app__create_table.sql")
    do_promote(workspace, Environment.UAT)
    do_promote(workspace, Environment.PROD)
    (prod,) = workspace.store.require_ticket(Environment.PROD, "INFDBA-1")
    assert prod.filename == source.filename
    assert prod.read_text() == sql
