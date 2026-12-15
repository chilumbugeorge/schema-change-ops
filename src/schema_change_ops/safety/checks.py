"""Preflight checks. Each one answers a single question before anything is changed."""

from __future__ import annotations

from collections.abc import Iterator, Sequence
from contextlib import contextmanager, suppress
from dataclasses import dataclass

from schema_change_ops.config.inventory import ResolvedEndpoint
from schema_change_ops.db.connection import Connector, Database
from schema_change_ops.domain.models import Engine, Environment
from schema_change_ops.errors import PreflightError

_ON_VALUES = {"1", "ON", "TRUE"}


_GIB = 1024**3


@dataclass(frozen=True, slots=True)
class CheckResult:
    name: str
    passed: bool
    detail: str
    # Advisory only: shown to the operator, never stops the run.
    warning: bool = False


def _is_on(value: object) -> bool:
    return str(value).upper() in _ON_VALUES


def check_engine(db: Database, expected: Engine) -> CheckResult:
    """The inventory decides which SQL dialect rules apply, so it must match the server."""
    version = str(db.query("SELECT VERSION() AS version")[0]["version"])
    actual = Engine.MARIADB if "mariadb" in version.lower() else Engine.MYSQL
    if actual is not expected:
        return CheckResult(
            "engine",
            False,
            f"inventory says {expected.value} but the server reports {actual.value} {version}",
        )
    return CheckResult("engine", True, f"{actual.value} {version}")


def check_writable_primary(db: Database, engine: Engine) -> CheckResult:
    """Migrations run on the primary only; a read-only node is refused."""
    read_only = _is_on(db.query("SELECT @@global.read_only AS value")[0]["value"])
    if not read_only and engine is Engine.MYSQL:
        read_only = _is_on(db.query("SELECT @@global.super_read_only AS value")[0]["value"])
    if read_only:
        return CheckResult(
            "writable-primary",
            False,
            "the node is in read_only (RO) status, migration cannot be performed. "
            "Make sure to run all migrations on the master node",
        )
    return CheckResult("writable-primary", True, "read_only is OFF")


def check_replica_lag(
    connector: Connector, endpoint: ResolvedEndpoint, env: Environment, max_lag_seconds: int
) -> CheckResult:
    name = "replica-lag"
    if endpoint.replica is None:
        return CheckResult(name, True, "no replica configured")
    try:
        replica = connector.connect(endpoint.replica, endpoint.port, env)
    except PreflightError as exc:
        return CheckResult(name, False, f"cannot reach replica {endpoint.replica}: {exc}")
    try:
        rows = _replica_status(replica)
    finally:
        replica.close()
    if not rows:
        return CheckResult(name, True, f"{endpoint.replica} is not replicating from anything")
    row = rows[0]
    lag = row.get("Seconds_Behind_Source", row.get("Seconds_Behind_Master"))
    if lag is None:
        return CheckResult(name, False, f"replication is not running on {endpoint.replica}")
    if int(str(lag)) > max_lag_seconds:
        return CheckResult(
            name, False, f"{endpoint.replica} is {lag}s behind (limit {max_lag_seconds}s)"
        )
    return CheckResult(name, True, f"{endpoint.replica} is {lag}s behind")


def _gib(size: int) -> str:
    return f"{size / _GIB:.1f} GiB"


def table_sizes(
    db: Database, engine: Engine, tables: Sequence[tuple[str, str]]
) -> dict[tuple[str, str], int]:
    """Data plus index size, in bytes, of each table that exists, keyed by (schema, table)."""
    if not tables:
        return {}
    if engine is Engine.MYSQL:
        # MySQL 8 caches information_schema.TABLES sizes for up to a day by default.
        # MySQL 5.7 has no such cache and no such variable.
        with suppress(Exception):
            db.execute("SET SESSION information_schema_stats_expiry = 0")
    # Only placeholders are joined into the text; the names travel as parameters.
    where = " OR ".join("(TABLE_SCHEMA = %s AND TABLE_NAME = %s)" for _ in tables)
    sql = (
        "SELECT TABLE_SCHEMA AS table_schema, TABLE_NAME AS table_name, "  # noqa: S608
        "COALESCE(DATA_LENGTH, 0) + COALESCE(INDEX_LENGTH, 0) AS size "
        f"FROM information_schema.TABLES WHERE {where}"  # nosec B608
    )
    rows = db.query(sql, [part for pair in tables for part in pair])
    return {
        (str(row["table_schema"]), str(row["table_name"])): int(str(row["size"])) for row in rows
    }


def check_table_size(
    db: Database,
    engine: Engine,
    tables: Sequence[tuple[str, str]],
    *,
    warn_bytes: int,
    space_factor: float,
) -> CheckResult:
    """Tell the operator how much free disk pt-osc needs for the tables it may rebuild.

    pt-osc writes a full copy of the table, and with row-based binary logging every copied
    row goes to the binlog as well, on the primary and on each replica. The tool cannot read
    a server's free disk over SQL, so it reports the size and warns above ``warn_bytes``.
    """
    name = "table-size"
    sizes = table_sizes(db, engine, tables)
    if not sizes:
        return CheckResult(name, True, "no existing table will be rebuilt by pt-osc")
    parts = []
    large = []
    for (schema, table), size in sorted(sizes.items(), key=lambda item: -item[1]):
        needed = int(size * space_factor)
        parts.append(f"{schema}.{table} {_gib(size)} (needs ~{_gib(needed)} free)")
        if size >= warn_bytes:
            large.append(f"{schema}.{table}")
    detail = "pt-osc may rebuild " + ", ".join(parts)
    if large:
        detail += (
            f". {', '.join(large)} is at or above the {_gib(warn_bytes)} warning size: make sure"
            f" the primary and every replica have at least {space_factor:g}x the table size"
            " free on the data and binlog disks before you apply"
        )
    return CheckResult(name, True, detail, warning=bool(large))


def _replica_status(replica: Database) -> list[dict[str, object]]:
    try:
        return replica.query("SHOW REPLICA STATUS")
    except Exception:
        # Servers older than MySQL 8.0.22 and MariaDB 10.5 only know the legacy spelling.
        return replica.query("SHOW SLAVE STATUS")


@contextmanager
def advisory_lock(db: Database, name: str) -> Iterator[None]:
    """Stop two runs from migrating the same cluster at the same time."""
    acquired = db.query("SELECT GET_LOCK(%s, 0) AS acquired", (name,))[0]["acquired"]
    if acquired != 1:
        raise PreflightError(
            f"another schema migration holds the '{name}' lock on this cluster; try again later"
        )
    try:
        yield
    finally:
        db.query("SELECT RELEASE_LOCK(%s) AS released", (name,))
