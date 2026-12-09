"""Preflight checks. Each one answers a single question before anything is changed."""

from __future__ import annotations

from collections.abc import Iterator
from contextlib import contextmanager
from dataclasses import dataclass

from schema_change_ops.config.inventory import ResolvedEndpoint
from schema_change_ops.db.connection import Connector, Database
from schema_change_ops.domain.models import Engine, Environment
from schema_change_ops.errors import PreflightError

_ON_VALUES = {"1", "ON", "TRUE"}


@dataclass(frozen=True, slots=True)
class CheckResult:
    name: str
    passed: bool
    detail: str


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
