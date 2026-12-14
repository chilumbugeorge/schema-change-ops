"""The ``SCHEMA_CHANGELOG`` audit table kept on every cluster.

The table and its unique key on (ticket, file) come from the original tool and existing
rows remain valid. New columns are additive: a checksum to detect edited files, a
statement counter so a failed run can resume, the error text of a failure, and the audit
fields (git commit, gate override reason, waived governance rules).

The changelog keeps one row per file: a retry overwrites it. ``SCHEMA_CHANGELOG_HISTORY``
is append-only, with one row per attempt, so failed attempts and exceptions stay on
record. Each environment has its own ``percona`` schema, so neither table names the
environment, and ``executed_by`` is the DBA's own database login.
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
_CREATE_HISTORY = """
CREATE TABLE IF NOT EXISTS `{db}`.`SCHEMA_CHANGELOG_HISTORY` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `run_id` varchar(36) NOT NULL,
  `infdba` varchar(32) NOT NULL,
  `migration_file` varchar(128) NOT NULL,
  `database` varchar(64) NOT NULL,
  `executed_by` varchar(32) NOT NULL,
  `status` varchar(16) NOT NULL,
  `command` varchar(128) DEFAULT '',
  `checksum` char(64) NULL,
  `git_sha` varchar(64) NULL,
  `override_reason` text NULL,
  `waived_rules` varchar(255) NULL,
  `resumed_at_statement` int unsigned NOT NULL DEFAULT 0,
  `statements_done` int unsigned NULL,
  `duration_ms` bigint NULL,
  `error` text NULL,
  `started_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `finished_at` datetime NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ticket_file` (`infdba`, `migration_file`),
  KEY `idx_run` (`run_id`)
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
    "git_sha": "ALTER TABLE `{db}`.`SCHEMA_CHANGELOG` ADD COLUMN `git_sha` varchar(64) NULL",
    "override_reason": (
        "ALTER TABLE `{db}`.`SCHEMA_CHANGELOG` ADD COLUMN `override_reason` text NULL"
    ),
    "waived_rules": (
        "ALTER TABLE `{db}`.`SCHEMA_CHANGELOG` ADD COLUMN `waived_rules` varchar(255) NULL"
    ),
}
_COLUMNS = (
    "SELECT COLUMN_NAME AS name FROM information_schema.COLUMNS "
    "WHERE TABLE_SCHEMA = %s AND TABLE_NAME = 'SCHEMA_CHANGELOG'"
)
_SELECT = "SELECT * FROM `{db}`.`SCHEMA_CHANGELOG` WHERE `infdba` = %s AND `migration_file` = %s"
_START = """
INSERT INTO `{db}`.`SCHEMA_CHANGELOG`
  (`infdba`, `database`, `executed_by`, `status`, `command`, `migration_file`, `executed_at`,
   `checksum`, `statements_done`, `duration_ms`, `error`, `run_id`, `git_sha`,
   `override_reason`, `waived_rules`)
VALUES (%s, %s, %s, %s, %s, %s, NOW(), %s, %s, NULL, NULL, %s, %s, %s, %s)
ON DUPLICATE KEY UPDATE
  `database` = VALUES(`database`), `executed_by` = VALUES(`executed_by`),
  `status` = VALUES(`status`), `command` = VALUES(`command`), `executed_at` = NOW(),
  `checksum` = VALUES(`checksum`), `statements_done` = VALUES(`statements_done`),
  `duration_ms` = NULL, `error` = NULL, `run_id` = VALUES(`run_id`),
  `git_sha` = VALUES(`git_sha`), `override_reason` = VALUES(`override_reason`),
  `waived_rules` = VALUES(`waived_rules`)
"""
_HISTORY_START = """
INSERT INTO `{db}`.`SCHEMA_CHANGELOG_HISTORY`
  (`run_id`, `infdba`, `migration_file`, `database`, `executed_by`, `status`, `command`,
   `checksum`, `git_sha`, `override_reason`, `waived_rules`, `resumed_at_statement`,
   `started_at`)
VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, NOW())
"""
_PROGRESS = (
    "UPDATE `{db}`.`SCHEMA_CHANGELOG` SET `statements_done` = %s "
    "WHERE `infdba` = %s AND `migration_file` = %s"
)
_FINISH = (
    "UPDATE `{db}`.`SCHEMA_CHANGELOG` SET `status` = %s, `duration_ms` = %s, `error` = %s "
    "WHERE `infdba` = %s AND `migration_file` = %s"
)
_HISTORY_FINISH = (
    "UPDATE `{db}`.`SCHEMA_CHANGELOG_HISTORY` SET `status` = %s, `statements_done` = %s, "
    "`duration_ms` = %s, `error` = %s, `finished_at` = NOW() "
    "WHERE `run_id` = %s AND `infdba` = %s AND `migration_file` = %s AND `finished_at` IS NULL"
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


@dataclass(frozen=True, slots=True)
class Audit:
    """What a run records beside each file: the commit, and any exception it was granted."""

    git_sha: str | None = None
    override_reason: str | None = None
    waived_rules: tuple[str, ...] = ()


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
        self._db.execute(self._sql(_CREATE_HISTORY))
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
        audit: Audit | None = None,
    ) -> None:
        """Mark a file as started, and open a history row for this attempt."""
        audit = audit or Audit()
        reason = audit.override_reason[:_MAX_ERROR_CHARS] if audit.override_reason else None
        waived = ",".join(audit.waived_rules)[:255] or None
        common = (schema[:64], executed_by[:32], ChangelogStatus.STARTED.value, command[:128])
        self._db.execute(
            self._sql(_START),
            (
                ticket,
                *common,
                migration_file,
                checksum,
                statements_done,
                run_id,
                audit.git_sha,
                reason,
                waived,
            ),
        )
        self._db.execute(
            self._sql(_HISTORY_START),
            (
                run_id,
                ticket,
                migration_file,
                *common,
                checksum,
                audit.git_sha,
                reason,
                waived,
                statements_done,
            ),
        )

    def progress(self, ticket: str, migration_file: str, statements_done: int) -> None:
        self._db.execute(self._sql(_PROGRESS), (statements_done, ticket, migration_file))

    def finish(
        self,
        ticket: str,
        migration_file: str,
        status: ChangelogStatus,
        duration_ms: int,
        error: str | None = None,
        *,
        run_id: str,
        statements_done: int,
    ) -> None:
        text = error[:_MAX_ERROR_CHARS] if error else None
        self._db.execute(
            self._sql(_FINISH), (status.value, duration_ms, text, ticket, migration_file)
        )
        self._db.execute(
            self._sql(_HISTORY_FINISH),
            (status.value, statements_done, duration_ms, text, run_id, ticket, migration_file),
        )
