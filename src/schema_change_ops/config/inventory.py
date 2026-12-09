"""The cluster inventory: which clusters exist, how to reach them, how they are grouped."""

from __future__ import annotations

from collections.abc import Iterable, Mapping, Sequence
from dataclasses import dataclass
from pathlib import Path

import yaml
from pydantic import BaseModel, ConfigDict, Field, ValidationError

from schema_change_ops.config.settings import EnvironmentSettings
from schema_change_ops.domain.models import Engine, Environment
from schema_change_ops.errors import ConfigError, InvalidInputError


class _Model(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")


class Endpoint(_Model):
    """Explicit hosts for one cluster in one environment, overriding the host templates."""

    primary: str
    replica: str | None = None
    port: int | None = Field(default=None, ge=1, le=65535)


class Cluster(_Model):
    name: str = Field(pattern=r"^[a-z0-9][a-z0-9-]*$")
    engine: Engine = Engine.MARIADB
    version: str | None = None
    proxy_name: str | None = None
    labels: dict[str, str] = {}
    environments: tuple[Environment, ...] | None = None
    endpoints: dict[Environment, Endpoint] = {}

    @property
    def proxy(self) -> str:
        """Name used in host templates: ``dba-main-db`` becomes ``main``."""
        if self.proxy_name:
            return self.proxy_name
        return self.name.removeprefix("dba-").removesuffix("-db")

    def exists_in(self, env: Environment) -> bool:
        return self.environments is None or env in self.environments


class _InventoryFile(_Model):
    clusters: tuple[Cluster, ...] = ()
    groups: dict[str, tuple[str, ...]] = {}


@dataclass(frozen=True, slots=True)
class ResolvedEndpoint:
    primary: str
    replica: str | None
    port: int


@dataclass(frozen=True, slots=True)
class Selection:
    """Operator filters narrowing which clusters a command touches."""

    clusters: tuple[str, ...] = ()
    groups: tuple[str, ...] = ()
    labels: tuple[tuple[str, str], ...] = ()

    @property
    def is_empty(self) -> bool:
        return not (self.clusters or self.groups or self.labels)


class Inventory:
    def __init__(self, clusters: Iterable[Cluster], groups: Mapping[str, Sequence[str]]) -> None:
        self._clusters: dict[str, Cluster] = {}
        for cluster in clusters:
            if cluster.name in self._clusters:
                raise ConfigError(f"cluster '{cluster.name}' is defined more than once")
            self._clusters[cluster.name] = cluster
        self._groups: dict[str, tuple[str, ...]] = {}
        for name, members in groups.items():
            if name in self._clusters:
                raise ConfigError(f"group '{name}' has the same name as a cluster")
            unknown = [member for member in members if member not in self._clusters]
            if unknown:
                raise ConfigError(f"group '{name}' lists unknown clusters: {', '.join(unknown)}")
            if not members:
                raise ConfigError(f"group '{name}' has no members")
            self._groups[name] = tuple(dict.fromkeys(members))

    @property
    def clusters(self) -> list[Cluster]:
        return [self._clusters[name] for name in sorted(self._clusters)]

    @property
    def groups(self) -> dict[str, tuple[str, ...]]:
        return dict(sorted(self._groups.items()))

    def is_target(self, name: str) -> bool:
        return name in self._clusters or name in self._groups

    def cluster(self, name: str) -> Cluster:
        try:
            return self._clusters[name]
        except KeyError as exc:
            raise InvalidInputError(f"cluster '{name}' is not in the inventory") from exc

    def resolve_target(self, name: str) -> list[Cluster]:
        """A migration folder names either one cluster or a group of clusters."""
        if name in self._clusters:
            return [self._clusters[name]]
        if name in self._groups:
            return [self._clusters[member] for member in self._groups[name]]
        raise InvalidInputError(
            f"'{name}' is neither a cluster nor a group in the inventory; "
            "add it under config/inventory/ first"
        )

    def matches(self, cluster: Cluster, selection: Selection) -> bool:
        if selection.is_empty:
            return True
        if selection.clusters or selection.groups:
            in_group = any(cluster.name in self._group(group) for group in selection.groups)
            if cluster.name not in selection.clusters and not in_group:
                return False
        return all(cluster.labels.get(key) == value for key, value in selection.labels)

    def validate_selection(self, selection: Selection) -> None:
        for name in selection.clusters:
            self.cluster(name)
        for group in selection.groups:
            self._group(group)

    def _group(self, name: str) -> tuple[str, ...]:
        try:
            return self._groups[name]
        except KeyError as exc:
            raise InvalidInputError(f"group '{name}' is not in the inventory") from exc


def load_inventory(directory: Path) -> Inventory:
    """Merge every ``*.yaml`` file in ``directory`` into one inventory."""
    if not directory.is_dir():
        raise ConfigError(f"inventory directory not found: {directory}")
    clusters: list[Cluster] = []
    groups: dict[str, tuple[str, ...]] = {}
    for path in sorted(directory.glob("*.yaml")):
        try:
            parsed = _InventoryFile.model_validate(
                yaml.safe_load(path.read_text(encoding="utf-8")) or {}
            )
        except yaml.YAMLError as exc:
            raise ConfigError(f"inventory file {path} is not valid YAML: {exc}") from exc
        except ValidationError as exc:
            raise ConfigError(f"inventory file {path} is invalid:\n{exc}") from exc
        clusters.extend(parsed.clusters)
        for name, members in parsed.groups.items():
            if name in groups:
                raise ConfigError(f"group '{name}' is defined more than once")
            groups[name] = members
    return Inventory(clusters, groups)


def resolve_endpoint(
    cluster: Cluster, env: Environment, env_settings: EnvironmentSettings
) -> ResolvedEndpoint:
    """Work out the primary and replica hosts for a cluster in an environment."""
    if not cluster.exists_in(env):
        raise InvalidInputError(f"cluster '{cluster.name}' does not exist in {env.value}")
    override = cluster.endpoints.get(env)
    if override is not None:
        return ResolvedEndpoint(
            primary=override.primary,
            replica=override.replica,
            port=override.port or env_settings.port,
        )
    replica_template = env_settings.replica_host_template
    return ResolvedEndpoint(
        primary=env_settings.primary_host_template.format(cluster=cluster.proxy),
        replica=replica_template.format(cluster=cluster.proxy) if replica_template else None,
        port=env_settings.port,
    )
