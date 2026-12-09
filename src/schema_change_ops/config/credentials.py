"""Database credentials. Secrets never appear on a command line or in a log."""

from __future__ import annotations

import os
from collections.abc import Callable, Mapping
from dataclasses import dataclass, field
from typing import Protocol

from schema_change_ops.domain.models import Environment
from schema_change_ops.errors import ConfigError

ENV_PREFIX = "SCHEMA_MIGRATE"


@dataclass(frozen=True, slots=True)
class Credentials:
    user: str
    password: str = field(repr=False)


class CredentialProvider(Protocol):
    def credentials(self, env: Environment) -> Credentials: ...


class EnvironmentCredentialProvider:
    """Reads ``SCHEMA_MIGRATE_<ENV>_USER`` / ``_PASSWORD``, then the unscoped variables.

    Anything still missing is asked for through ``prompt`` when one is supplied, which is
    how interactive use keeps the original "enter username, enter password" experience.
    """

    def __init__(
        self,
        environ: Mapping[str, str] | None = None,
        prompt: Callable[[str, bool], str] | None = None,
    ) -> None:
        self._environ = os.environ if environ is None else environ
        self._prompt = prompt
        self._cache: dict[Environment, Credentials] = {}

    def credentials(self, env: Environment) -> Credentials:
        if env not in self._cache:
            user = self._lookup(env, "USER", f"Enter dba {env.value} username", secret=False)
            password = self._lookup(env, "PASSWORD", f"Enter {env.value} DB password", secret=True)
            self._cache[env] = Credentials(user=user, password=password)
        return self._cache[env]

    def _lookup(self, env: Environment, key: str, label: str, *, secret: bool) -> str:
        scoped = f"{ENV_PREFIX}_{env.value.upper()}_{key}"
        unscoped = f"{ENV_PREFIX}_{key}"
        value = self._environ.get(scoped) or self._environ.get(unscoped)
        if value:
            return value
        if self._prompt is not None:
            value = self._prompt(label, secret)
            if value:
                return value
        raise ConfigError(f"no database {key.lower()} for {env.value}: set {scoped} or {unscoped}")
