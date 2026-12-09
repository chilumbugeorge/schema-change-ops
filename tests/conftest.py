from __future__ import annotations

from collections.abc import Callable
from pathlib import Path

import pytest

from schema_change_ops.domain.models import Environment, Migration
from schema_change_ops.service import Workspace

SETTINGS = """
promotion_order: [dev, uat, prod]
environments:
  dev:
    schema_suffix: _dev
    primary_host_template: "primary.{cluster}.dev"
    alter_strategy: direct
    check_replica_lag: false
  uat:
    schema_suffix: _test
    primary_host_template: "primary.{cluster}.uat"
    replica_host_template: "replica.{cluster}.uat"
    alter_strategy: pt-osc
  prod:
    primary_host_template: "primary.{cluster}.prod"
    replica_host_template: "replica.{cluster}.prod"
    alter_strategy: pt-osc
    confirm_by_typing_name: true
fleet:
  canary: 1
  concurrency: 2
  batch_size: 2
  max_failures: 0
"""

INVENTORY = """
clusters:
  - name: dba-main-db
    labels: {tier: critical}
  - name: dba-shard-a-db
    labels: {tier: low}
  - name: dba-shard-b-db
    labels: {tier: low}
  - name: dba-mysql-db
    engine: mysql
groups:
  shards: [dba-shard-a-db, dba-shard-b-db]
"""

MigrationWriter = Callable[..., Migration]


@pytest.fixture
def workspace(tmp_path: Path) -> Workspace:
    (tmp_path / "config" / "inventory").mkdir(parents=True)
    (tmp_path / "config" / "settings.yaml").write_text(SETTINGS, encoding="utf-8")
    (tmp_path / "config" / "inventory" / "clusters.yaml").write_text(INVENTORY, encoding="utf-8")
    for env in Environment:
        (tmp_path / "migrations" / env.value).mkdir(parents=True)
    return Workspace(tmp_path)


@pytest.fixture
def write_migration(workspace: Workspace) -> MigrationWriter:
    def write(
        sql: str,
        *,
        env: Environment = Environment.DEV,
        target: str = "dba-main-db",
        ticket: str = "INFDBA-1",
        name: str = "20250101000000__app_dev__create_table.sql",
    ) -> Migration:
        directory = workspace.store.ticket_dir(env, target, ticket)
        directory.mkdir(parents=True, exist_ok=True)
        path = directory / name
        path.write_text(sql, encoding="utf-8")
        return Migration(env, target, ticket, path)

    return write
