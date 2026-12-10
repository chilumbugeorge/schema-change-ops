"""Real MySQL and MariaDB servers, started with Testcontainers.

Run with ``uv run pytest -m integration``. Docker must be running. The image matrix can
be narrowed with SCHEMA_MIGRATE_TEST_IMAGES, e.g. ``mariadb:11.4,mysql:8.4``.
"""

from __future__ import annotations

import os
from collections.abc import Iterator
from dataclasses import dataclass
from pathlib import Path

import pymysql
import pymysql.cursors
import pytest
from testcontainers.community.mysql import MySqlContainer

from schema_change_ops.config.credentials import Credentials
from schema_change_ops.db.connection import PyMySQLConnector
from schema_change_ops.domain.models import AlterStrategy, Engine, Environment, Migration
from schema_change_ops.execution.migrator import ApplyOptions, ClusterMigrator, ClusterResult
from schema_change_ops.execution.ptosc import PtOscExecutor
from schema_change_ops.service import Workspace

DEFAULT_IMAGES = "mysql:8.0,mysql:8.4,mariadb:10.11,mariadb:11.4"
IMAGES = os.environ.get("SCHEMA_MIGRATE_TEST_IMAGES", DEFAULT_IMAGES).split(",")
ROOT_PASSWORD = "integration-root-pw"
CLUSTER = "dba-it-db"

SETTINGS = """
environments:
  dev: {primary_host_template: "unused.{cluster}", alter_strategy: direct, check_replica_lag: false}
  uat: {primary_host_template: "unused.{cluster}"}
  prod: {primary_host_template: "unused.{cluster}"}
"""


class StaticCredentials:
    def credentials(self, env: Environment) -> Credentials:
        return Credentials("root", ROOT_PASSWORD)


@dataclass
class Server:
    image: str
    host: str
    port: int

    @property
    def engine(self) -> Engine:
        return Engine.MARIADB if self.image.startswith("mariadb") else Engine.MYSQL

    def connect(self) -> pymysql.connections.Connection[pymysql.cursors.DictCursor]:
        return pymysql.connect(
            host=self.host,
            port=self.port,
            user="root",
            password=ROOT_PASSWORD,
            autocommit=True,
            cursorclass=pymysql.cursors.DictCursor,
        )

    def sql(self, statement: str) -> list[dict[str, object]]:
        connection = self.connect()
        try:
            with connection.cursor() as cursor:
                cursor.execute(statement)
                return list(cursor.fetchall())
        finally:
            connection.close()


@pytest.fixture(scope="session", params=IMAGES)
def server(request: pytest.FixtureRequest) -> Iterator[Server]:
    image = str(request.param)
    with MySqlContainer(image, root_password=ROOT_PASSWORD) as container:
        host = container.get_container_host_ip()
        # pt-osc (Perl DBI) treats "localhost" as a Unix socket, so use the TCP address.
        host = "127.0.0.1" if host == "localhost" else host
        yield Server(image, host, int(container.get_exposed_port(3306)))


@dataclass
class Rig:
    server: Server
    workspace: Workspace
    migrator: ClusterMigrator
    ticket: str

    def write(self, name: str, sql: str) -> Migration:
        directory = self.workspace.store.ticket_dir(Environment.DEV, CLUSTER, self.ticket)
        directory.mkdir(parents=True, exist_ok=True)
        path = directory / name
        path.write_text(sql, encoding="utf-8")
        return Migration(Environment.DEV, CLUSTER, self.ticket, path)

    def apply(
        self, *, dry_run: bool = False, strategy: AlterStrategy | None = None
    ) -> ClusterResult:
        return self.migrator.run(
            self.workspace.inventory.cluster(CLUSTER),
            Environment.DEV,
            self.workspace.store.migrations(Environment.DEV),
            ApplyOptions(run_id="integration", dry_run=dry_run, strategy=strategy),
        )

    def changelog(self, filename: str) -> dict[str, object]:
        rows = self.server.sql(
            "SELECT * FROM percona.SCHEMA_CHANGELOG "
            f"WHERE infdba = '{self.ticket}' AND migration_file = '{filename}'"
        )
        assert len(rows) == 1
        return rows[0]


@pytest.fixture
def rig(server: Server, tmp_path: Path, request: pytest.FixtureRequest) -> Iterator[Rig]:
    (tmp_path / "config" / "inventory").mkdir(parents=True)
    (tmp_path / "config" / "settings.yaml").write_text(SETTINGS, encoding="utf-8")
    (tmp_path / "config" / "inventory" / "it.yaml").write_text(
        f"clusters:\n  - name: {CLUSTER}\n    engine: {server.engine.value}\n"
        f"    endpoints:\n      dev: {{primary: '{server.host}', port: {server.port}}}\n",
        encoding="utf-8",
    )
    workspace = Workspace(tmp_path)
    settings = workspace.settings
    credentials = StaticCredentials()
    migrator = ClusterMigrator(
        settings,
        PyMySQLConnector(credentials),
        credentials,
        PtOscExecutor(settings.pt_osc, settings.metadata_database),
    )
    # A ticket per test keeps changelog rows apart on the shared server.
    ticket = f"INFDBA-{abs(hash(request.node.nodeid)) % 10**9}"
    server.sql("DROP DATABASE IF EXISTS it_dev")
    yield Rig(server, workspace, migrator, ticket)
    server.sql("SET GLOBAL read_only = OFF")
