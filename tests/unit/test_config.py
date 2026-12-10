from __future__ import annotations

from pathlib import Path

import pytest

from schema_change_ops.config.credentials import EnvironmentCredentialProvider
from schema_change_ops.config.inventory import (
    ResolvedEndpoint,
    Selection,
    load_inventory,
    resolve_endpoint,
)
from schema_change_ops.config.settings import Settings, load_settings
from schema_change_ops.domain.models import AlterStrategy, Engine, Environment
from schema_change_ops.errors import ConfigError, InvalidInputError, PromotionError
from schema_change_ops.service import Workspace, environment_from_nomad

REPO_ROOT = Path(__file__).resolve().parents[2]


def test_shipped_configuration_is_valid() -> None:
    workspace = Workspace(REPO_ROOT)
    assert workspace.settings.promotion_order == (
        Environment.DEV,
        Environment.UAT,
        Environment.PROD,
    )
    assert [c.name for c in workspace.inventory.clusters] == [
        "db-shared-db",
        "dba-accounts-db",
        "dba-notifications-db",
    ]
    # The CI lint job runs `inventory validate` on the committed migrations folders.


def test_shipped_schema_names_are_the_same_in_every_environment() -> None:
    settings = Workspace(REPO_ROOT).settings
    assert {settings.environment(env).schema_suffix for env in settings.promotion_order} == {""}


def test_shipped_alter_strategies() -> None:
    settings = Workspace(REPO_ROOT).settings
    strategies = {env: settings.environment(env).alter_strategy for env in settings.promotion_order}
    assert strategies == {
        Environment.DEV: AlterStrategy.DIRECT,
        Environment.UAT: AlterStrategy.AUTO,
        Environment.PROD: AlterStrategy.AUTO,
    }
    assert settings.environment(Environment.PROD).instant_lock_wait_timeout_seconds == 3


def test_shipped_hosts() -> None:
    workspace = Workspace(REPO_ROOT)
    settings = workspace.settings
    shared = workspace.inventory.cluster("db-shared-db")
    accounts = workspace.inventory.cluster("dba-accounts-db")
    assert resolve_endpoint(shared, Environment.PROD, settings.environment(Environment.PROD)) == (
        ResolvedEndpoint(
            "master.mariadb-proxy-shared-dba-proxies-db.service.consul",
            "slave.mariadb-proxy-shared-dba-proxies-db.service.consul",
            3306,
        )
    )
    dev = resolve_endpoint(accounts, Environment.DEV, settings.environment(Environment.DEV))
    assert dev.primary == "master.mariadb-proxy-accounts-dba-proxies-db.service.consul-dev"


def test_shipped_pt_osc_limits_match_the_original_script() -> None:
    policy = Workspace(REPO_ROOT).settings.pt_osc
    assert policy.max_load == policy.critical_load == "Threads_running=1500"
    assert (policy.lock_wait_timeout, policy.max_lag_seconds) == (1, 3)
    assert not policy.drop_old_table


def test_promotion_neighbours(workspace: Workspace) -> None:
    settings = workspace.settings
    assert settings.first_environment is Environment.DEV
    assert settings.previous(Environment.DEV) is None
    assert settings.previous(Environment.PROD) is Environment.UAT
    assert settings.following(Environment.DEV) is Environment.UAT
    assert settings.following(Environment.PROD) is None


def test_ticket_and_schema_validation(workspace: Workspace) -> None:
    settings = workspace.settings
    assert settings.validate_ticket("INFDBA-1234") == "INFDBA-1234"
    for bad in ("1234", "JIRA-1", "INFDBA-", "INFDBA-1/../x"):
        with pytest.raises(InvalidInputError):
            settings.validate_ticket(bad)
    with pytest.raises(InvalidInputError):
        settings.validate_schema("bad name; drop")
    with pytest.raises(InvalidInputError):
        settings.validate_schema("a__b")


def _settings(**overrides: object) -> dict[str, object]:
    env = {"primary_host_template": "p.{cluster}"}
    return {"environments": {"dev": env, "uat": env, "prod": env}, **overrides}


@pytest.mark.parametrize(
    "raw",
    [
        _settings(promotion_order=["dev", "dev", "prod"]),
        _settings(promotion_order=[]),
        {"environments": {"dev": {"primary_host_template": "p.{cluster}"}}},
        {"environments": {"dev": {"primary_host_template": "no-placeholder"}}},
        _settings(metadata_database="percona`; DROP"),
        _settings(ticket_pattern="("),
        _settings(unknown_key=1),
    ],
)
def test_invalid_settings_are_rejected(raw: dict[str, object]) -> None:
    with pytest.raises(ValueError):
        Settings.model_validate(raw)


def test_environment_not_in_order_is_rejected() -> None:
    settings = Settings.model_validate(_settings(promotion_order=["dev", "prod"]))
    with pytest.raises(PromotionError):
        settings.previous(Environment.UAT)


def test_missing_or_broken_settings_file(tmp_path: Path) -> None:
    with pytest.raises(ConfigError, match="not found"):
        load_settings(tmp_path / "missing.yaml")
    broken = tmp_path / "settings.yaml"
    broken.write_text("environments: [", encoding="utf-8")
    with pytest.raises(ConfigError, match="not valid YAML"):
        load_settings(broken)
    broken.write_text("environments: {}", encoding="utf-8")
    with pytest.raises(ConfigError, match="invalid"):
        load_settings(broken)


class TestInventory:
    def test_targets_resolve_to_clusters(self, workspace: Workspace) -> None:
        inventory = workspace.inventory
        assert [c.name for c in inventory.resolve_target("dba-main-db")] == ["dba-main-db"]
        assert [c.name for c in inventory.resolve_target("shards")] == [
            "dba-shard-a-db",
            "dba-shard-b-db",
        ]
        with pytest.raises(InvalidInputError):
            inventory.resolve_target("nope")

    def test_selection_filters(self, workspace: Workspace) -> None:
        inventory = workspace.inventory

        def names(selection: Selection) -> list[str]:
            return [c.name for c in inventory.clusters if inventory.matches(c, selection)]

        assert len(names(Selection())) == 4
        assert names(Selection(clusters=("dba-main-db",))) == ["dba-main-db"]
        assert names(Selection(groups=("shards",))) == ["dba-shard-a-db", "dba-shard-b-db"]
        assert names(Selection(labels=(("tier", "critical"),))) == ["dba-main-db"]
        assert names(Selection(groups=("shards",), labels=(("tier", "critical"),))) == []
        with pytest.raises(InvalidInputError):
            inventory.validate_selection(Selection(clusters=("ghost",)))
        with pytest.raises(InvalidInputError):
            inventory.validate_selection(Selection(groups=("ghost",)))

    def test_engine_of_a_target(self, workspace: Workspace) -> None:
        assert workspace.target_engine("dba-main-db") is Engine.MARIADB
        assert workspace.target_engine("dba-mysql-db") is Engine.MYSQL

    def test_hosts_come_from_templates_including_multi_word_clusters(
        self, workspace: Workspace
    ) -> None:
        # The Bash pattern dba-[^-]*-db could not match names like dba-shard-a-db at all.
        cluster = workspace.inventory.cluster("dba-shard-a-db")
        endpoint = resolve_endpoint(
            cluster, Environment.UAT, workspace.settings.environment(Environment.UAT)
        )
        assert (endpoint.primary, endpoint.replica, endpoint.port) == (
            "primary.shard-a.uat",
            "replica.shard-a.uat",
            3306,
        )

    def test_endpoint_overrides_and_environment_membership(self, tmp_path: Path) -> None:
        (tmp_path / "a.yaml").write_text(
            "clusters:\n"
            "  - name: dba-x-db\n"
            "    proxy_name: legacy\n"
            "    environments: [dev, prod]\n"
            "    endpoints:\n"
            "      prod: {primary: db1.example, replica: db2.example, port: 3307}\n",
            encoding="utf-8",
        )
        cluster = load_inventory(tmp_path).cluster("dba-x-db")
        settings = Settings.model_validate(_settings())
        prod = resolve_endpoint(cluster, Environment.PROD, settings.environment(Environment.PROD))
        assert (prod.primary, prod.replica, prod.port) == ("db1.example", "db2.example", 3307)
        dev = resolve_endpoint(cluster, Environment.DEV, settings.environment(Environment.DEV))
        assert (dev.primary, dev.replica) == ("p.legacy", None)
        with pytest.raises(InvalidInputError, match="does not exist in uat"):
            resolve_endpoint(cluster, Environment.UAT, settings.environment(Environment.UAT))

    @pytest.mark.parametrize(
        "content",
        [
            "clusters: [{name: a}, {name: a}]",
            "clusters: [{name: a}]\ngroups: {a: [a]}",
            "clusters: [{name: a}]\ngroups: {g: [missing]}",
            "clusters: [{name: a}]\ngroups: {g: []}",
            "clusters: [{name: 'Bad Name'}]",
            "clusters: [",
        ],
    )
    def test_invalid_inventory_is_rejected(self, tmp_path: Path, content: str) -> None:
        (tmp_path / "a.yaml").write_text(content, encoding="utf-8")
        with pytest.raises(ConfigError):
            load_inventory(tmp_path)

    def test_missing_directory_and_duplicate_groups(self, tmp_path: Path) -> None:
        with pytest.raises(ConfigError):
            load_inventory(tmp_path / "missing")
        (tmp_path / "a.yaml").write_text("clusters: [{name: a}]\ngroups: {g: [a]}", "utf-8")
        (tmp_path / "b.yaml").write_text("groups: {g: [a]}", "utf-8")
        with pytest.raises(ConfigError, match="more than once"):
            load_inventory(tmp_path)

    def test_unknown_migration_folder_is_reported(self, workspace: Workspace) -> None:
        (workspace.root / "migrations" / "uat" / "dba-ghost-db" / "INFDBA-9").mkdir(parents=True)
        assert workspace.inventory_problems() == [
            "migrations/uat/dba-ghost-db is not a cluster or group in the inventory"
        ]


class TestCredentials:
    def test_scoped_variables_win_over_unscoped(self) -> None:
        provider = EnvironmentCredentialProvider(
            {
                "SCHEMA_MIGRATE_USER": "generic",
                "SCHEMA_MIGRATE_PASSWORD": "generic-pw",
                "SCHEMA_MIGRATE_PROD_USER": "prod-dba",
            }
        )
        prod = provider.credentials(Environment.PROD)
        assert (prod.user, prod.password) == ("prod-dba", "generic-pw")
        assert provider.credentials(Environment.DEV).user == "generic"
        assert "generic-pw" not in repr(prod)

    def test_prompt_is_used_once_then_cached(self) -> None:
        asked: list[tuple[str, bool]] = []

        def prompt(label: str, secret: bool) -> str:
            asked.append((label, secret))
            return "typed"

        provider = EnvironmentCredentialProvider({}, prompt)
        provider.credentials(Environment.UAT)
        provider.credentials(Environment.UAT)
        assert [secret for _, secret in asked] == [False, True]

    def test_missing_credentials_name_the_variables(self) -> None:
        with pytest.raises(ConfigError, match="SCHEMA_MIGRATE_DEV_USER"):
            EnvironmentCredentialProvider({}).credentials(Environment.DEV)


@pytest.mark.parametrize(
    ("environ", "expected"),
    [
        ({"NOMAD_NAMESPACE": "dba-tools-db", "NOMAD_META_ENVIRONMENT": "dba-uat"}, Environment.UAT),
        (
            {"NOMAD_NAMESPACE": "dba-tools-db", "NOMAD_META_ENVIRONMENT": "dba-PROD"},
            Environment.PROD,
        ),
        ({"NOMAD_NAMESPACE": "dba-tools-db", "NOMAD_META_ENVIRONMENT": "dba-staging"}, None),
        ({"NOMAD_NAMESPACE": "dba-tools-db", "NOMAD_META_ENVIRONMENT": "uat"}, None),
        ({"NOMAD_NAMESPACE": "other", "NOMAD_META_ENVIRONMENT": "dba-uat"}, None),
        ({}, None),
    ],
)
def test_environment_detection_from_nomad(
    environ: dict[str, str], expected: Environment | None
) -> None:
    assert environment_from_nomad(environ) is expected


class TestTicketPrefix:
    def test_default_prefix_is_infdba(self) -> None:
        settings = Settings.model_validate(_settings())
        assert settings.ticket_prefix == "INFDBA"
        assert settings.ticket_example == "INFDBA-1234"
        assert settings.validate_ticket("INFDBA-1234") == "INFDBA-1234"

    def test_ticket_is_normalised_to_upper_case(self) -> None:
        assert Settings.model_validate(_settings()).validate_ticket(" infdba-77 ") == "INFDBA-77"

    def test_another_teams_jira_key(self) -> None:
        settings = Settings.model_validate(_settings(ticket_prefix="DBAOPS"))
        assert settings.validate_ticket("DBAOPS-9") == "DBAOPS-9"
        with pytest.raises(InvalidInputError, match="like DBAOPS-1234"):
            settings.validate_ticket("INFDBA-9")

    @pytest.mark.parametrize("prefix", ["dbaops", "1DBA", "DBA-OPS", "", "A" * 33])
    def test_prefix_must_look_like_a_jira_key(self, prefix: str) -> None:
        with pytest.raises(ValueError):
            Settings.model_validate(_settings(ticket_prefix=prefix))

    def test_full_pattern_override(self) -> None:
        settings = Settings.model_validate(_settings(ticket_pattern="^(INFDBA|OPS)-[0-9]+$"))
        assert settings.validate_ticket("OPS-1") == "OPS-1"
        assert settings.validate_ticket("INFDBA-2") == "INFDBA-2"

    @pytest.mark.parametrize("ticket", ["OPS-1/../x", "OPS-*", "OPS 1", "OPS-1.sql"])
    def test_tickets_stay_safe_folder_names_even_with_a_loose_pattern(self, ticket: str) -> None:
        settings = Settings.model_validate(_settings(ticket_pattern=".+"))
        with pytest.raises(InvalidInputError):
            settings.validate_ticket(ticket)
