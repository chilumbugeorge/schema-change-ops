"""The ``SCHEMA_CHANGELOG`` audit table kept on every cluster.

The table and its unique key on (ticket, file) come from the original tool and existing
rows remain valid. New columns are additive: a checksum to detect edited files, a
statement counter so a failed run can resume, and the error text of a failure.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import StrEnum

from schema_change_ops.db.connection import Database, Row

_CREATE_DATABASE = (
    "CREATE DATABASE IF NOT EXISTS `{db}` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci"
)
_CREATE_CHANGELOG = """
CREATE TABLE IF NOT EXISTS `{db}`.`SCHEMA_CHANGELOG` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `infdba` varchar(32) NOT NULL,
  `database` varchar(64) NOT NULL,
  `executed_by` varchar(32) NOT NULL,
  `status` varchar(16) DEFAULT NULL,
  `command` varchar(128) DEFAULT '',
  `migration_file` varchar(128) NOT NULL DEFAULT '',
  `executed_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unq_version_script` (`infdba`,`migration_file`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
"""
_CREATE_DSNS = """
CREATE TABLE IF NOT EXISTS `{db}`.`dsns` (
  `id` int NOT NULL AUTO_INCREMENT,
  `parent_id` int DEFAULT NULL,
  `dsn` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
"""
_ADDITIVE_COLUMNS = {
    "checksum": "ALTER TABLE `{db}`.`SCHEMA_CHANGELOG` ADD COLUMN `checksum` char(64) NULL",
    "statements_done": (
        "ALTER TABLE `{db}`.`SCHEMA_CHANGELOG` "
        "ADD COLUMN `statements_done` int unsigned NOT NULL DEFAULT 0"
    ),
    "duration_ms": "ALTER TABLE `{db}`.`SCHEMA_CHANGELOG` ADD COLUMN `duration_ms` bigint NULL",
    "error": "ALTER TABLE `{db}`.`SCHEMA_CHANGELOG` ADD COLUMN `error` text NULL",
    "run_id": "ALTER TABLE `{db}`.`SCHEMA_CHANGELOG` ADD COLUMN `run_id` varchar(36) NULL",
}
_COLUMNS = (
    "SELECT COLUMN_NAME AS name FROM information_schema.COLUMNS "
    "WHERE TABLE_SCHEMA = %s AND TABLE_NAME = 'SCHEMA_CHANGELOG'"
)
_SELECT = "SELECT * FROM `{db}`.`SCHEMA_CHANGELOG` WHERE `infdba` = %s AND `migration_file` = %s"
_START = """
INSERT INTO `{db}`.`SCHEMA_CHANGELOG`
  (`infdba`, `database`, `executed_by`, `status`, `command`, `migration_file`, `executed_at`,
   `checksum`, `statements_done`, `duration_ms`, `error`, `run_id`)
VALUES (%s, %s, %s, %s, %s, %s, NOW(), %s, %s, NULL, NULL, %s)
ON DUPLICATE KEY UPDATE
  `database` = VALUES(`database`), `executed_by` = VALUES(`executed_by`),
  `status` = VALUES(`status`), `command` = VALUES(`command`), `executed_at` = NOW(),
  `checksum` = VALUES(`checksum`), `statements_done` = VALUES(`statements_done`),
  `duration_ms` = NULL, `error` = NULL, `run_id` = VALUES(`run_id`)
"""
_PROGRESS = (
    "UPDATE `{db}`.`SCHEMA_CHANGELOG` SET `statements_done` = %s "
    "WHERE `infdba` = %s AND `migration_file` = %s"
)
_FINISH = (
    "UPDATE `{db}`.`SCHEMA_CHANGELOG` SET `status` = %s, `duration_ms` = %s, `error` = %s "
    "WHERE `infdba` = %s AND `migration_file` = %s"
)
_MAX_ERROR_CHARS = 4000


class ChangelogStatus(StrEnum):
    STARTED = "Started"
    EXECUTED = "Executed"  # the value the original tool wrote on success
    FAILED = "Failed"


@dataclass(frozen=True, slots=True)
class ChangelogRecord:
    ticket: str
    migration_file: str
    status: str | None
    checksum: str | None
    statements_done: int
    executed_by: str | None

    @property
    def executed(self) -> bool:
        return self.status == ChangelogStatus.EXECUTED

    @classmethod
    def from_row(cls, row: Row) -> ChangelogRecord:
        return cls(
            ticket=str(row["infdba"]),
            migration_file=str(row["migration_file"]),
            status=row.get("status"),
            checksum=row.get("checksum"),
            statements_done=int(row.get("statements_done") or 0),
            executed_by=row.get("executed_by"),
        )


class Changelog:
    def __init__(self, database: Database, metadata_database: str) -> None:
        self._db = database
        self._name = metadata_database

    def _sql(self, template: str) -> str:
        # The metadata database name is restricted to [A-Za-z0-9_] by Settings.
        return template.replace("{db}", self._name).strip()

    def exists(self) -> bool:
        return bool(self._db.query(_COLUMNS, (self._name,)))

    def bootstrap(self) -> None:
        """Create the metadata schema and tables, and add any missing columns."""
        self._db.execute(self._sql(_CREATE_DATABASE))
        self._db.execute(self._sql(_CREATE_CHANGELOG))
        self._db.execute(self._sql(_CREATE_DSNS))
        present = {str(row["name"]).lower() for row in self._db.query(_COLUMNS, (self._name,))}
        for column, ddl in _ADDITIVE_COLUMNS.items():
            if column not in present:
                self._db.execute(self._sql(ddl))

    def get(self, ticket: str, migration_file: str) -> ChangelogRecord | None:
        rows = self._db.query(self._sql(_SELECT), (ticket, migration_file))
        return ChangelogRecord.from_row(rows[0]) if rows else None

    def start(
        self,
        *,
        ticket: str,
        schema: str,
        executed_by: str,
        command: str,
        migration_file: str,
        checksum: str,
        statements_done: int,
        run_id: str,
    ) -> None:
        params = (
            ticket,
            schema[:64],
            executed_by[:32],
            ChangelogStatus.STARTED.value,
            command[:128],
            migration_file,
            checksum,
            statements_done,
            run_id,
        )
        self._db.execute(self._sql(_START), params)

    def progress(self, ticket: str, migration_file: str, statements_done: int) -> None:
        self._db.execute(self._sql(_PROGRESS), (statements_done, ticket, migration_file))

    def finish(
        self,
        ticket: str,
        migration_file: str,
        status: ChangelogStatus,
        duration_ms: int,
        error: str | None = None,
    ) -> None:
        text = error[:_MAX_ERROR_CHARS] if error else None
        self._db.execute(
            self._sql(_FINISH), (status.value, duration_ms, text, ticket, migration_file)
        )
