"""Migration files on disk: ``migrations/<env>/<target>/<ticket>/<file>.sql``."""

from __future__ import annotations

import shutil
from datetime import datetime
from pathlib import Path

from schema_change_ops.domain.models import ChangeType, Environment, Migration, migration_filename
from schema_change_ops.errors import MigrationExistsError, MigrationNotFoundError

LINEAGE_FILE = "promotion.yaml"

_HEADER = (
    "-- Add your migration sql commands below. Make sure all table migrations below belong "
    "to the same DB schema\n"
    "-- DO NOT include database names e.g, company_accounts.deposits when making table "
    "changes. Table name is enough\n"
)


class MigrationStore:
    def __init__(self, root: Path) -> None:
        self.root = root

    def env_dir(self, env: Environment) -> Path:
        return self.root / env.value

    def ticket_dir(self, env: Environment, target: str, ticket: str) -> Path:
        return self.env_dir(env) / target / ticket

    def ticket_dirs(self, env: Environment, ticket: str) -> list[Path]:
        """Every folder for a ticket in an environment, one per target it touches."""
        return sorted(path for path in self.env_dir(env).glob(f"*/{ticket}") if path.is_dir())

    def tickets(self, env: Environment) -> list[tuple[str, str]]:
        """All (target, ticket) pairs present in an environment."""
        pairs = [
            (path.parent.name, path.name) for path in self.env_dir(env).glob("*/*") if path.is_dir()
        ]
        return sorted(pairs)

    def migrations(
        self, env: Environment, ticket: str | None = None, target: str | None = None
    ) -> list[Migration]:
        pattern = f"{target or '*'}/{ticket or '*'}/*.sql"
        found = [
            Migration(env, path.parent.parent.name, path.parent.name, path)
            for path in self.env_dir(env).glob(pattern)
            if path.is_file()
        ]
        return sorted(found, key=lambda m: (m.target, m.ticket, m.filename))

    def require_ticket(self, env: Environment, ticket: str) -> list[Migration]:
        if not self.ticket_dirs(env, ticket):
            raise MigrationNotFoundError(
                f"ticket {ticket} not found in {env.value}. Either the migration does not "
                "exist at all, or you are in the wrong environment"
            )
        found = self.migrations(env, ticket)
        if not found:
            raise MigrationNotFoundError(f"no migrations found for {ticket} in {env.value}")
        return found

    def find(self, env: Environment, filename: str) -> Migration:
        matches = [m for m in self.migrations(env) if m.filename == filename]
        if not matches:
            raise MigrationNotFoundError(
                f"migration file {filename} not found in {env.value}. Either the migration "
                "does not exist at all, or you are in the wrong environment"
            )
        if len(matches) > 1:
            places = ", ".join(f"{m.target}/{m.ticket}" for m in matches)
            raise MigrationNotFoundError(
                f"migration file {filename} is ambiguous in {env.value}: {places}"
            )
        return matches[0]

    def create(
        self,
        env: Environment,
        target: str,
        ticket: str,
        schema: str,
        change_type: ChangeType,
        now: datetime,
        *,
        create_schema: bool = True,
    ) -> Migration:
        directory = self.ticket_dir(env, target, ticket)
        path = directory / migration_filename(f"{now:%Y%m%d%H%M%S}", schema, change_type.value)
        if path.exists():
            raise MigrationExistsError(f"{path} already exists")
        directory.mkdir(parents=True, exist_ok=True)
        create = f"CREATE DATABASE IF NOT EXISTS {schema} ;\n" if create_schema else ""
        path.write_text(f"{_HEADER}{create}USE {schema} ;\n", encoding="utf-8")
        return Migration(env, target, ticket, path)

    def delete_file(self, migration: Migration) -> None:
        migration.path.unlink()
        remaining = [p for p in migration.path.parent.iterdir() if p.name != LINEAGE_FILE]
        if not remaining:
            shutil.rmtree(migration.path.parent)

    def delete_ticket(self, env: Environment, ticket: str) -> list[Path]:
        directories = self.ticket_dirs(env, ticket)
        if not directories:
            raise MigrationNotFoundError(f"ticket {ticket} not found in {env.value}")
        for directory in directories:
            shutil.rmtree(directory)
        return directories
