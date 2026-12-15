"""Validated tool settings, loaded from ``config/settings.yaml``."""

from __future__ import annotations

import re
from pathlib import Path
from typing import Self

import yaml
from pydantic import BaseModel, ConfigDict, Field, ValidationError, field_validator, model_validator

from schema_change_ops.domain.models import AlterStrategy, Environment
from schema_change_ops.errors import ConfigError, InvalidInputError, PromotionError
from schema_change_ops.governance.settings import GovernanceSettings


class _Model(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")


class EnvironmentSettings(_Model):
    """Everything that differs between DEV, UAT and PROD."""

    schema_suffix: str = ""
    primary_host_template: str
    replica_host_template: str | None = None
    port: int = Field(default=3306, ge=1, le=65535)
    alter_strategy: AlterStrategy = AlterStrategy.AUTO
    # How long an ALGORITHM=INSTANT attempt may wait for the table's metadata lock. While it
    # waits, new queries on the table queue behind it, so keep this short.
    instant_lock_wait_timeout_seconds: int = Field(default=3, ge=1, le=60)
    # How long any DDL may wait for a table's metadata lock before it gives up.
    ddl_lock_wait_timeout_seconds: int = Field(default=10, ge=1, le=3600)
    confirm_by_typing_name: bool = False
    check_replica_lag: bool = True
    max_replica_lag_seconds: int = Field(default=3, ge=0)

    @field_validator("primary_host_template", "replica_host_template")
    @classmethod
    def _needs_placeholder(cls, value: str | None) -> str | None:
        if value is not None and "{cluster}" not in value:
            raise ValueError("host template must contain the {cluster} placeholder")
        return value


class PtOscPolicy(_Model):
    """Limits passed to pt-online-schema-change. Defaults match the original Bash tool."""

    executable: str = "pt-online-schema-change"
    max_load: str = "Threads_running=1500"
    critical_load: str = "Threads_running=1500"
    lock_wait_timeout: int = Field(default=1, ge=1)
    max_lag_seconds: int = Field(default=3, ge=0)
    drop_old_table: bool = False
    analyze_before_swap: bool = False
    check_replication_filters: bool = False
    version_check: bool = False
    timeout_seconds: int | None = Field(default=None, ge=1)
    extra_args: tuple[str, ...] = ()
    # Before a run that may use pt-osc, the tool reports each table's size and warns when
    # one is at least this many GiB. null turns the size check off. It never blocks a run.
    table_size_warning_gb: float | None = Field(default=10.0, ge=0)
    # Free disk to ask for, as a multiple of the table size: the copy plus its binlog rows.
    free_space_factor: float = Field(default=2.0, ge=1.0)


class FleetPolicy(_Model):
    """How a rollout walks through many clusters."""

    canary: int = Field(default=1, ge=0)
    concurrency: int = Field(default=5, ge=1)
    batch_size: int = Field(default=10, ge=1)
    max_failures: int = Field(default=0, ge=0)


class Settings(_Model):
    promotion_order: tuple[Environment, ...] = (
        Environment.DEV,
        Environment.UAT,
        Environment.PROD,
    )
    environments: dict[Environment, EnvironmentSettings]
    # Jira project key of the team that owns the migrations; tickets look like INFDBA-1234.
    ticket_prefix: str = Field(default="INFDBA", pattern=r"^[A-Z][A-Z0-9_]{0,31}$")
    # Optional full regular expression, for ticket formats that are not <PREFIX>-<number>.
    ticket_pattern: str | None = None
    schema_pattern: str = r"^[A-Za-z0-9_$]+$"
    metadata_database: str = "percona"
    lock_name: str = "schema_ops"
    connect_timeout_seconds: int = Field(default=10, ge=1)
    pt_osc: PtOscPolicy = PtOscPolicy()
    fleet: FleetPolicy = FleetPolicy()
    governance: GovernanceSettings = GovernanceSettings()

    @field_validator("ticket_pattern", "schema_pattern")
    @classmethod
    def _valid_regex(cls, value: str | None) -> str | None:
        if value is None:
            return value
        try:
            re.compile(value)
        except re.error as exc:
            raise ValueError(f"invalid regular expression: {exc}") from exc
        return value

    @field_validator("metadata_database")
    @classmethod
    def _plain_identifier(cls, value: str) -> str:
        if not re.fullmatch(r"[A-Za-z0-9_]+", value):
            raise ValueError("metadata_database must be a plain identifier")
        return value

    @model_validator(mode="after")
    def _order_is_consistent(self) -> Self:
        if not self.promotion_order:
            raise ValueError("promotion_order must list at least one environment")
        if len(set(self.promotion_order)) != len(self.promotion_order):
            raise ValueError("promotion_order lists an environment twice")
        missing = [env.value for env in self.promotion_order if env not in self.environments]
        if missing:
            raise ValueError(f"environments missing settings: {', '.join(missing)}")
        return self

    @property
    def first_environment(self) -> Environment:
        return self.promotion_order[0]

    def environment(self, env: Environment) -> EnvironmentSettings:
        try:
            return self.environments[env]
        except KeyError as exc:
            raise ConfigError(f"environment '{env.value}' is not configured") from exc

    def previous(self, env: Environment) -> Environment | None:
        """The environment a migration must pass through before ``env``."""
        index = self._index(env)
        return self.promotion_order[index - 1] if index > 0 else None

    def following(self, env: Environment) -> Environment | None:
        index = self._index(env)
        return self.promotion_order[index + 1] if index + 1 < len(self.promotion_order) else None

    def _index(self, env: Environment) -> int:
        try:
            return self.promotion_order.index(env)
        except ValueError as exc:
            raise PromotionError(
                f"environment '{env.value}' is not in the promotion order"
            ) from exc

    @property
    def ticket_regex(self) -> str:
        return self.ticket_pattern or rf"^{re.escape(self.ticket_prefix)}-[0-9]+$"

    @property
    def ticket_example(self) -> str:
        return f"{self.ticket_prefix}-1234"

    def validate_ticket(self, ticket: str) -> str:
        """Check a ticket key and return it in canonical upper case.

        Tickets become folder names, so whatever the pattern allows, only letters, digits,
        underscores and hyphens are accepted.
        """
        candidate = ticket.strip().upper()
        if not re.fullmatch(r"[A-Z0-9_-]+", candidate) or not re.fullmatch(
            self.ticket_regex, candidate
        ):
            raise InvalidInputError(
                f"'{ticket}' is not a valid ticket; expected a Jira key like "
                f"{self.ticket_example} (pattern {self.ticket_regex})"
            )
        return candidate

    def validate_schema(self, schema: str) -> str:
        if not re.fullmatch(self.schema_pattern, schema) or "__" in schema:
            raise InvalidInputError(f"'{schema}' is not a valid schema name")
        return schema


def load_settings(path: Path) -> Settings:
    try:
        raw = yaml.safe_load(path.read_text(encoding="utf-8"))
    except FileNotFoundError as exc:
        raise ConfigError(f"settings file not found: {path}") from exc
    except yaml.YAMLError as exc:
        raise ConfigError(f"settings file {path} is not valid YAML: {exc}") from exc
    try:
        return Settings.model_validate(raw or {})
    except ValidationError as exc:
        raise ConfigError(f"settings file {path} is invalid:\n{exc}") from exc
