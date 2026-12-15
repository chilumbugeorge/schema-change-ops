"""In-memory stand-ins for a MySQL server, used to test orchestration without Docker."""

from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass, field
from typing import Any

import pymysql

from schema_change_ops.config.credentials import Credentials
from schema_change_ops.domain.models import Environment
from schema_change_ops.errors import ExecutionError, PreflightError

BASE_COLUMNS = ["id", "infdba", "database", "executed_by", "status", "command", "migration_file"]


@dataclass
class FakeServer:
    version: str = "10.11.6-MariaDB"
    read_only: str = "OFF"
    super_read_only: str = "OFF"
    locked: bool = False
    fail_on: str | None = None
    columns: list[str] = field(default_factory=list)
    rows: dict[tuple[str, str], dict[str, Any]] = field(default_factory=dict)
    executed: list[str] = field(default_factory=list)
    replica_status: list[dict[str, Any]] = field(default_factory=list)
    connections: int = 0
    closed: int = 0
    lock_wait_timeout: int = 31536000
    lock_wait_timeouts: list[int] = field(default_factory=list)
    instant_error: tuple[int, str] | None = None
    schemas: set[str] = field(default_factory=set)
    history: list[dict[str, Any]] = field(default_factory=list)
    # (schema, table) -> data + index bytes, as information_schema.TABLES reports it.
    table_sizes: dict[tuple[str, str], int] = field(default_factory=dict)
    stats_expiry_disabled: bool = False


class FakeDatabase:
    def __init__(self, server: FakeServer) -> None:
        self.server = server

    def query(self, sql: str, params: Sequence[object] = ()) -> list[dict[str, Any]]:  # noqa: PLR0911
        server = self.server
        if "VERSION()" in sql:
            return [{"version": server.version}]
        if "super_read_only" in sql:
            return [{"value": server.super_read_only}]
        if "read_only" in sql:
            return [{"value": server.read_only}]
        if "information_schema.SCHEMATA" in sql:
            return [{"name": params[0]}] if params[0] in server.schemas else []
        if "@@SESSION.lock_wait_timeout" in sql:
            return [{"value": server.lock_wait_timeout}]
        if "GET_LOCK" in sql:
            return [{"acquired": 0 if server.locked else 1}]
        if "RELEASE_LOCK" in sql:
            return [{"released": 1}]
        if "information_schema.TABLES" in sql:
            wanted = set(zip(params[::2], params[1::2], strict=True))
            return [
                {"table_schema": schema, "table_name": table, "size": size}
                for (schema, table), size in server.table_sizes.items()
                if (schema, table) in wanted
            ]
        if "information_schema.COLUMNS" in sql:
            return [{"name": name} for name in server.columns]
        if sql.startswith("SELECT * FROM `percona`.`SCHEMA_CHANGELOG`"):
            row = server.rows.get((str(params[0]), str(params[1])))
            return [row] if row else []
        if sql.startswith("SHOW"):
            return server.replica_status
        raise AssertionError(f"unexpected query: {sql}")

    def execute(self, sql: str, params: Sequence[object] = ()) -> int:
        server = self.server
        if "`percona`" in sql:
            self._metadata(sql, params)
            return 1
        if sql.startswith("SET SESSION information_schema_stats_expiry"):
            server.stats_expiry_disabled = True
            return 0
        if sql.startswith("SET SESSION lock_wait_timeout"):
            server.lock_wait_timeout = int(str(params[0]))
            server.lock_wait_timeouts.append(server.lock_wait_timeout)
            return 0
        if server.instant_error and "ALGORITHM=INSTANT" in sql:
            raise pymysql.err.OperationalError(*server.instant_error)
        if server.fail_on and server.fail_on in sql:
            raise ExecutionError(f"simulated failure on: {sql}")
        server.executed.append(sql)
        return 0

    def _metadata(self, sql: str, params: Sequence[object]) -> None:
        server = self.server
        if "SCHEMA_CHANGELOG_HISTORY" in sql:
            self._history(sql, params)
        elif sql.startswith("CREATE TABLE IF NOT EXISTS `percona`.`SCHEMA_CHANGELOG`"):
            server.columns = server.columns or list(BASE_COLUMNS)
        elif sql.startswith("ALTER TABLE `percona`.`SCHEMA_CHANGELOG` ADD COLUMN"):
            server.columns.append(sql.split("ADD COLUMN `")[1].split("`", maxsplit=1)[0])
        elif sql.startswith("INSERT INTO `percona`.`SCHEMA_CHANGELOG`"):
            (ticket, schema, user, status, command, filename, checksum, done, run_id,
             git_sha, reason, waived) = params  # fmt: skip
            server.rows[(str(ticket), str(filename))] = {
                "infdba": ticket,
                "database": schema,
                "executed_by": user,
                "status": status,
                "command": command,
                "migration_file": filename,
                "checksum": checksum,
                "statements_done": done,
                "error": None,
                "run_id": run_id,
                "git_sha": git_sha,
                "override_reason": reason,
                "waived_rules": waived,
            }
        elif "SET `statements_done`" in sql:
            done, ticket, filename = params
            server.rows[(str(ticket), str(filename))]["statements_done"] = done
        elif "SET `status`" in sql:
            status, duration, error, ticket, filename = params
            server.rows[(str(ticket), str(filename))].update(
                status=status, duration_ms=duration, error=error
            )

    def _history(self, sql: str, params: Sequence[object]) -> None:
        history = self.server.history
        if sql.startswith("INSERT INTO"):
            keys = (
                "run_id", "infdba", "migration_file", "database", "executed_by", "status",
                "command", "checksum", "git_sha", "override_reason", "waived_rules",
                "resumed_at_statement",
            )  # fmt: skip
            history.append({**dict(zip(keys, params, strict=True)), "finished": False})
        elif sql.startswith("UPDATE"):
            status, done, duration, error, run_id, ticket, filename = params
            for row in history:
                if (row["run_id"], row["infdba"], row["migration_file"]) == (
                    run_id,
                    ticket,
                    filename,
                ) and not row["finished"]:
                    row.update(
                        status=status,
                        statements_done=done,
                        duration_ms=duration,
                        error=error,
                        finished=True,
                    )

    def close(self) -> None:
        self.server.closed += 1


class FakeConnector:
    def __init__(self, servers: dict[str, FakeServer]) -> None:
        self.servers = servers

    def connect(self, host: str, port: int, env: Environment) -> FakeDatabase:
        if host not in self.servers:
            raise PreflightError(f"failed to connect to {host}:{port}")
        self.servers[host].connections += 1
        return FakeDatabase(self.servers[host])


class FakeCredentials:
    def credentials(self, env: Environment) -> Credentials:
        return Credentials(user=f"dba_{env.value}", password="not-a-real-secret")


@dataclass
class FakeCompleted:
    returncode: int = 0
    stdout: str = ""
    stderr: str = ""


class RecordingRunner:
    """Captures pt-osc invocations, and the defaults file content while it still exists."""

    def __init__(self, returncode: int = 0, stderr: str = "") -> None:
        self.commands: list[list[str]] = []
        self.defaults: list[str] = []
        self._returncode = returncode
        self._stderr = stderr

    def __call__(self, command: Sequence[str], timeout: int | None) -> FakeCompleted:
        self.commands.append(list(command))
        path = command[1].removeprefix("--defaults-file=")
        with open(path, encoding="utf-8") as stream:  # noqa: PTH123
            self.defaults.append(stream.read())
        return FakeCompleted(self._returncode, "", self._stderr)
