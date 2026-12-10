"""Database access behind a small protocol, so orchestration can be tested without MySQL."""

from __future__ import annotations

from collections.abc import Sequence
from typing import Any, Protocol

import pymysql
import pymysql.cursors

from schema_change_ops.config.credentials import CredentialProvider
from schema_change_ops.domain.models import Environment
from schema_change_ops.errors import PreflightError

Row = dict[str, Any]


class Database(Protocol):
    def query(self, sql: str, params: Sequence[object] = ()) -> list[Row]: ...

    def execute(self, sql: str, params: Sequence[object] = ()) -> int: ...

    def close(self) -> None: ...


class Connector(Protocol):
    def connect(self, host: str, port: int, env: Environment) -> Database: ...


def error_code(exc: BaseException) -> int | None:
    """The MySQL/MariaDB error number carried by a driver exception, if there is one."""
    if isinstance(exc, pymysql.MySQLError) and exc.args and isinstance(exc.args[0], int):
        return exc.args[0]
    return None


class PyMySQLDatabase:
    def __init__(self, connection: pymysql.connections.Connection[pymysql.cursors.DictCursor]):
        self._connection = connection

    def query(self, sql: str, params: Sequence[object] = ()) -> list[Row]:
        with self._connection.cursor() as cursor:
            cursor.execute(sql, tuple(params) if params else None)
            return list(cursor.fetchall())

    def execute(self, sql: str, params: Sequence[object] = ()) -> int:
        # Without parameters the text is sent untouched, so a literal % in a migration is safe.
        with self._connection.cursor() as cursor:
            return int(cursor.execute(sql, tuple(params) if params else None))

    def close(self) -> None:
        self._connection.close()


class PyMySQLConnector:
    """Opens autocommit connections that work with both MySQL and MariaDB."""

    def __init__(self, credentials: CredentialProvider, connect_timeout: int = 10) -> None:
        self._credentials = credentials
        self._connect_timeout = connect_timeout

    def connect(self, host: str, port: int, env: Environment) -> Database:
        credentials = self._credentials.credentials(env)
        try:
            connection = pymysql.connect(
                host=host,
                port=port,
                user=credentials.user,
                password=credentials.password,
                autocommit=True,
                charset="utf8mb4",
                connect_timeout=self._connect_timeout,
                cursorclass=pymysql.cursors.DictCursor,
            )
        except pymysql.MySQLError as exc:
            raise PreflightError(
                f"failed to connect to {host}:{port}. Check that the server is running and "
                f"that the user, password and host are correct ({exc.args[0] if exc.args else exc})"
            ) from exc
        return PyMySQLDatabase(connection)
