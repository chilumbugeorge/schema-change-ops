from __future__ import annotations

import pytest

from schema_change_ops.domain.models import Engine
from schema_change_ops.errors import SqlSyntaxError
from schema_change_ops.sql.idempotency import make_idempotent
from schema_change_ops.sql.lint import lint_sql
from schema_change_ops.sql.rename import rename_schema_name, rename_schemas
from schema_change_ops.sql.statements import StatementKind, parse_script


def codes(sql: str, engine: Engine = Engine.MARIADB, schema: str | None = None) -> list[str]:
    return [finding.code for finding in lint_sql(sql, engine, schema).findings]


class TestParse:
    def test_splits_on_semicolons_outside_strings_and_comments(self) -> None:
        script = parse_script(
            "-- a comment; with a semicolon\n"
            "INSERT INTO t VALUES ('a;b');\n"
            "/* block; */ UPDATE t SET c = 1 WHERE id = 2"
        )
        assert [s.kind for s in script.statements] == [StatementKind.INSERT, StatementKind.UPDATE]
        assert script.statements[0].text == "INSERT INTO t VALUES ('a;b')"

    @pytest.mark.parametrize(
        ("sql", "kind"),
        [
            ("USE app", StatementKind.USE),
            ("SET foreign_key_checks = 0", StatementKind.SET),
            ("create database app", StatementKind.CREATE_DATABASE),
            ("DROP SCHEMA IF EXISTS app", StatementKind.DROP_DATABASE),
            ("CREATE TABLE IF NOT EXISTS t (id int)", StatementKind.CREATE_TABLE),
            ("CREATE TEMPORARY TABLE t (id int)", StatementKind.CREATE_TABLE),
            ("DROP TABLE t", StatementKind.DROP_TABLE),
            ("ALTER TABLE t ADD COLUMN c int", StatementKind.ALTER_TABLE),
            ("RENAME TABLE a TO b", StatementKind.RENAME_TABLE),
            ("TRUNCATE TABLE t", StatementKind.TRUNCATE),
            ("CREATE UNIQUE INDEX i ON t (c)", StatementKind.CREATE_INDEX),
            ("DROP INDEX i ON t", StatementKind.DROP_INDEX),
            ("REPLACE INTO t VALUES (1)", StatementKind.INSERT),
            ("DELETE FROM t", StatementKind.DELETE),
            ("CREATE USER 'a'@'%' IDENTIFIED BY 'x'", StatementKind.CREATE_USER),
            ("GRANT SELECT ON *.* TO 'a'@'%'", StatementKind.GRANT),
            ("DELIMITER $$", StatementKind.DELIMITER),
            ("CREATE VIEW v AS SELECT 1", StatementKind.OTHER),
            ("ANALYZE TABLE t", StatementKind.OTHER),
        ],
    )
    def test_classifies(self, sql: str, kind: StatementKind) -> None:
        assert parse_script(sql).statements[0].kind is kind

    def test_alter_exposes_schema_table_and_specification(self) -> None:
        statement = parse_script(
            "ALTER TABLE `app`.`orders`\n  ADD COLUMN note varchar(10),\n  ADD INDEX i (note);"
        ).statements[0]
        assert statement.schema == "app"
        assert statement.table == "orders"
        assert statement.alter_spec == "ADD COLUMN note varchar(10),\n  ADD INDEX i (note)"

    def test_schemas_are_listed_once_in_order(self) -> None:
        script = parse_script("CREATE DATABASE IF NOT EXISTS a; USE a; ALTER TABLE b.t ADD c int")
        assert script.schemas == ["a", "b"]

    def test_unterminated_string_is_a_syntax_error(self) -> None:
        with pytest.raises(SqlSyntaxError):
            parse_script("INSERT INTO t VALUES ('oops)")


class TestIdempotency:
    def fix(self, sql: str, engine: Engine = Engine.MARIADB) -> str:
        return make_idempotent(parse_script(sql), engine)

    def test_guards_every_statement_independently(self) -> None:
        # The Bash tool skipped the whole file when any statement was already guarded.
        sql = "CREATE TABLE IF NOT EXISTS a (id int);\ncreate table b (id int);"
        assert self.fix(sql) == (
            "CREATE TABLE IF NOT EXISTS a (id int);\ncreate table IF NOT EXISTS b (id int);"
        )

    def test_guards_database_table_and_index_statements(self) -> None:
        assert self.fix("create database app; drop table t; DROP DATABASE old") == (
            "create database IF NOT EXISTS app; drop table IF EXISTS t; DROP DATABASE IF EXISTS old"
        )
        assert self.fix("CREATE UNIQUE INDEX i ON t (c); DROP INDEX i ON t") == (
            "CREATE UNIQUE INDEX IF NOT EXISTS i ON t (c); DROP INDEX IF EXISTS i ON t"
        )

    def test_guards_each_alter_clause_on_mariadb(self) -> None:
        sql = (
            "ALTER TABLE t ADD COLUMN a int DEFAULT 'add column', DROP COLUMN b, "
            "MODIFY COLUMN c int, CHANGE COLUMN d e int, ADD UNIQUE INDEX i (a), DROP KEY k, "
            "ADD PRIMARY KEY (a), DROP PRIMARY KEY"
        )
        assert self.fix(sql) == (
            "ALTER TABLE t ADD COLUMN IF NOT EXISTS a int DEFAULT 'add column', "
            "DROP COLUMN IF EXISTS b, MODIFY COLUMN IF EXISTS c int, "
            "CHANGE COLUMN IF EXISTS d e int, ADD UNIQUE INDEX IF NOT EXISTS i (a), "
            "DROP KEY IF EXISTS k, ADD PRIMARY KEY (a), DROP PRIMARY KEY"
        )

    def test_mysql_only_gets_guards_it_understands(self) -> None:
        sql = "CREATE TABLE t (id int); ALTER TABLE t ADD COLUMN a int; CREATE INDEX i ON t (a)"
        assert self.fix(sql, Engine.MYSQL) == (
            "CREATE TABLE IF NOT EXISTS t (id int); ALTER TABLE t ADD COLUMN a int; "
            "CREATE INDEX i ON t (a)"
        )

    def test_is_stable_when_applied_twice(self) -> None:
        once = self.fix("ALTER TABLE t ADD COLUMN a int; DROP TABLE x")
        assert self.fix(once) == once


class TestLint:
    def test_clean_file_has_no_findings(self) -> None:
        sql = "CREATE DATABASE IF NOT EXISTS app_dev; USE app_dev; INSERT INTO t VALUES (1)"
        assert codes(sql, schema="app_dev") == []

    def test_empty_file_is_an_error(self) -> None:
        assert codes("-- nothing here\n") == ["E002"]

    def test_syntax_error_is_reported(self) -> None:
        assert codes("SELECT 'unterminated") == ["E001"]

    def test_one_schema_per_file(self) -> None:
        assert "E003" in codes("USE a; INSERT INTO t VALUES (1); USE b; INSERT INTO t VALUES (1)")

    def test_schema_must_match_file_name(self) -> None:
        assert codes("USE other; INSERT INTO t VALUES (1)", schema="app_dev") == ["E004"]

    def test_delimiter_is_rejected(self) -> None:
        assert "E005" in codes("DELIMITER $$")

    def test_mariadb_only_guard_is_an_error_on_mysql(self) -> None:
        sql = "ALTER TABLE t ADD COLUMN IF NOT EXISTS a int"
        assert codes(sql, Engine.MYSQL) == ["E006"]
        assert codes(sql, Engine.MARIADB) == []

    def test_missing_guard_is_fixable_warning_or_info_by_engine(self) -> None:
        sql = "ALTER TABLE t ADD COLUMN a int"
        assert codes(sql, Engine.MARIADB) == ["W101"]
        assert codes(sql, Engine.MYSQL) == ["I201"]
        assert lint_sql(sql, Engine.MARIADB).fixable

    @pytest.mark.parametrize(
        "sql",
        [
            "DROP TABLE IF EXISTS t",
            "DROP DATABASE IF EXISTS d",
            "TRUNCATE TABLE t",
            "DELETE FROM t",
            "UPDATE t SET a = 1",
            "ALTER TABLE t DROP COLUMN IF EXISTS a",
            "ALTER TABLE t ADD COLUMN IF NOT EXISTS b int, DROP a",
            "ALTER TABLE t DROP PARTITION p0",
            "DELETE FROM t WHERE 1=1",
            "UPDATE t SET a = 1 WHERE TRUE LIMIT 10",
        ],
    )
    def test_destructive_statements_are_flagged(self, sql: str) -> None:
        # The governance rule 'destructive' reports these; lint only records them.
        assert lint_sql(sql, Engine.MARIADB).destructive

    @pytest.mark.parametrize(
        "sql",
        [
            "DELETE FROM t WHERE id = 1",
            "UPDATE t SET a = 1 WHERE id = 2",
            "ALTER TABLE t DROP INDEX IF EXISTS i",
            "ALTER TABLE t DROP PRIMARY KEY",
            "ALTER TABLE t DROP FOREIGN KEY fk",
        ],
    )
    def test_safe_statements_are_not_destructive(self, sql: str) -> None:
        assert not lint_sql(sql, Engine.MARIADB).destructive


class TestRename:
    def test_suffix_swap(self) -> None:
        assert rename_schema_name("app_dev", "_dev", "_test") == "app_test"
        assert rename_schema_name("app_test", "_test", "") == "app"
        assert rename_schema_name("percona", "_test", "") is None

    def test_only_schema_identifiers_change(self) -> None:
        # The Bash tool removed every "_test" substring, corrupting names like these.
        sql = (
            "CREATE DATABASE IF NOT EXISTS `shop_test`;\n"
            "USE shop_test;\n"
            "CREATE TABLE user_testimonials (latest_test_score int, note varchar(20) "
            "DEFAULT 'shop_test');\n"
            "ALTER TABLE shop_test.orders ADD COLUMN ab_test_group int;\n"
        )
        renamed, skipped = rename_schemas(parse_script(sql), "_test", "")
        assert skipped == []
        assert renamed == (
            "CREATE DATABASE IF NOT EXISTS `shop`;\n"
            "USE shop;\n"
            "CREATE TABLE user_testimonials (latest_test_score int, note varchar(20) "
            "DEFAULT 'shop_test');\n"
            "ALTER TABLE shop.orders ADD COLUMN ab_test_group int;\n"
        )

    def test_dev_to_uat(self) -> None:
        renamed, _ = rename_schemas(
            parse_script("USE app_dev; INSERT INTO t VALUES (1)"), "_dev", "_test"
        )
        assert renamed == "USE app_test; INSERT INTO t VALUES (1)"

    def test_schema_without_the_suffix_is_reported_and_left_alone(self) -> None:
        renamed, skipped = rename_schemas(parse_script("USE shared; SELECT 1"), "_dev", "_test")
        assert renamed == "USE shared; SELECT 1"
        assert skipped == ["shared"]
