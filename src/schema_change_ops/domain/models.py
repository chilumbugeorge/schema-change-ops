"""Core value objects shared by every layer."""

from __future__ import annotations

import hashlib
import re
from dataclasses import dataclass
from enum import StrEnum
from pathlib import Path

FILENAME_RE = re.compile(
    r"^(?P<timestamp>\d{14})__(?P<schema>[A-Za-z0-9_$]+?)__(?P<change>[a-z_]+)\.sql$"
)


class Environment(StrEnum):
    DEV = "dev"
    UAT = "uat"
    PROD = "prod"


class Engine(StrEnum):
    MYSQL = "mysql"
    MARIADB = "mariadb"


class AlterStrategy(StrEnum):
    """How ALTER TABLE statements are executed."""

    DIRECT = "direct"
    PT_OSC = "pt-osc"
    AUTO = "auto"  # ALGORITHM=INSTANT when the server allows it, otherwise pt-osc


class ChangeType(StrEnum):
    """The kinds of change a developer can declare when creating a migration."""

    CREATE_DATABASE = "create_database"
    CREATE_TABLE = "create_table"
    ALTER_TABLE = "alter_table"
    DROP_TABLE = "drop_table"
    RENAME_TABLE = "rename_table"
    INSERT_DATA = "insert_data"
    UPDATE_DATA = "update_data"
    DELETE_DATA = "delete_data"
    CREATE_USER = "create_user"
    MULTIPLE_CHANGES = "multiple_changes"


def migration_filename(timestamp: str, schema: str, change: str) -> str:
    return f"{timestamp}__{schema}__{change}.sql"


@dataclass(frozen=True, slots=True)
class Migration:
    """One SQL file, located by environment, target (cluster or group) and ticket."""

    environment: Environment
    target: str
    ticket: str
    path: Path

    @property
    def filename(self) -> str:
        return self.path.name

    @property
    def schema(self) -> str | None:
        match = FILENAME_RE.match(self.filename)
        return match.group("schema") if match else None

    @property
    def change_type(self) -> str | None:
        match = FILENAME_RE.match(self.filename)
        return match.group("change") if match else None

    def read_text(self) -> str:
        return self.path.read_text(encoding="utf-8")

    def checksum(self) -> str:
        return hashlib.sha256(self.path.read_bytes()).hexdigest()


def checksum_text(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()
