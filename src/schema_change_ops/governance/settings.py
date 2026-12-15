"""The ``governance`` block of ``config/settings.yaml``.

Every rule has a built-in severity per environment. A team overrides it here, for every
environment or for one, without touching code. The rule catalogue itself lives in
``governance.rules``.
"""

from __future__ import annotations

import re
from enum import StrEnum
from typing import Self

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from schema_change_ops.domain.models import AlterStrategy, Environment


class _Model(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")


class Level(StrEnum):
    """How a rule violation is treated. Only ``error`` stops lint, CI or apply."""

    ERROR = "error"
    WARNING = "warning"
    INFO = "info"
    OFF = "off"


class RuleOverride(_Model):
    """Override a rule's severity everywhere (``severity``) or per environment."""

    severity: Level | None = None
    environments: dict[Environment, Level] = {}


class EnvironmentGovernance(_Model):
    """Run-time controls for one environment."""

    # ALTER strategies an operator may choose here. Empty means any strategy is allowed.
    allowed_alter_strategies: tuple[AlterStrategy, ...] = ()
    # Apply only from a clean checkout whose HEAD is already on the release branch.
    require_clean_checkout: bool = False


DEFAULT_SESSION_VARIABLES = (
    "names",
    "character_set_client",
    "character_set_connection",
    "character_set_results",
    "collation_connection",
    "time_zone",
    "sql_mode",
    "lock_wait_timeout",
    "innodb_lock_wait_timeout",
    "max_statement_time",
    "max_execution_time",
    "transaction_isolation",
    "tx_isolation",
    "group_concat_max_len",
)

# Views, triggers and routines have their own rules (view, stored-program).
DEFAULT_OTHER_STATEMENTS = ("ANALYZE TABLE",)


class GovernanceSettings(_Model):
    # The branch every UAT and PROD apply must come from, and the remote that holds it.
    release_branch: str = "main"
    remote: str = "origin"
    # SET statements may change only these session variables without a warning.
    allowed_session_variables: tuple[str, ...] = DEFAULT_SESSION_VARIABLES
    # Statements the tool does not classify, allowed when they start with one of these.
    allowed_other_statements: tuple[str, ...] = DEFAULT_OTHER_STATEMENTS
    # Names of tables, columns and indexes must match this (default: lower snake case).
    naming_pattern: str = r"^[a-z][a-z0-9_]*$"
    allowed_engines: tuple[str, ...] = ("InnoDB",)
    allowed_charsets: tuple[str, ...] = ("utf8mb4",)
    # VARCHAR columns wider than this many characters are reported by wide-varchar.
    max_varchar_length: int = Field(default=255, ge=1)
    rules: dict[str, RuleOverride] = {}
    environments: dict[Environment, EnvironmentGovernance] = {}

    @field_validator("allowed_session_variables")
    @classmethod
    def _lower(cls, value: tuple[str, ...]) -> tuple[str, ...]:
        return tuple(name.lower() for name in value)

    @field_validator("allowed_charsets")
    @classmethod
    def _lower_charsets(cls, value: tuple[str, ...]) -> tuple[str, ...]:
        return tuple(name.lower() for name in value)

    @field_validator("naming_pattern")
    @classmethod
    def _valid_pattern(cls, value: str) -> str:
        try:
            re.compile(value)
        except re.error as exc:
            raise ValueError(f"invalid naming_pattern: {exc}") from exc
        return value

    @field_validator("allowed_other_statements")
    @classmethod
    def _upper(cls, value: tuple[str, ...]) -> tuple[str, ...]:
        return tuple(" ".join(prefix.upper().split()) for prefix in value)

    @model_validator(mode="after")
    def _known_rules(self) -> Self:
        from schema_change_ops.governance.rules import RULES  # noqa: PLC0415

        unknown = sorted(set(self.rules) - set(RULES))
        if unknown:
            raise ValueError(
                f"unknown governance rule(s): {', '.join(unknown)}; "
                f"known rules: {', '.join(sorted(RULES))}"
            )
        return self

    def environment(self, env: Environment) -> EnvironmentGovernance:
        return self.environments.get(env, EnvironmentGovernance())

    def level(self, rule_id: str, env: Environment) -> Level:
        from schema_change_ops.governance.rules import RULES  # noqa: PLC0415

        override = self.rules.get(rule_id)
        if override is not None:
            if env in override.environments:
                return override.environments[env]
            if override.severity is not None:
                return override.severity
        return RULES[rule_id].level(env)
