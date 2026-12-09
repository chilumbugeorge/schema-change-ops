"""The guided, menu-driven mode that mirrors the original interactive script."""

from __future__ import annotations

from collections.abc import Callable

import typer

from schema_change_ops.cli import app as cli
from schema_change_ops.domain.models import ChangeType, Environment
from schema_change_ops.errors import SchemaOpsError

_MENU = (
    "create new migration [**Devs**]",
    "list existing migrations",
    "edit existing migration",
    "view existing migration",
    "delete existing migration",
    "list pending migrations",
    "plan a migration (dry run) [DBA]",
    "execute existing migration [DBA]",
    "promote migration to the next environment",
)
_CHANGE_LABELS = (
    "create database(s)",
    "create table(s)",
    "alter table(s)",
    "drop table(s)",
    "rename table(s)",
    "insert data",
    "update data",
    "delete data",
    "create user(s)",
    "combination of above (some or all)",
)


def _choose(title: str, options: tuple[str, ...] | list[str]) -> int:
    typer.echo(title)
    for number, option in enumerate(options, start=1):
        typer.echo(f"\t{number}\t {option}")
    while True:
        choice: int = typer.prompt(f"Enter your choice [1-{len(options)}]", type=int)
        if 1 <= choice <= len(options):
            return choice - 1
        typer.echo(f"Invalid choice. Enter your choice [1-{len(options)}]")


def _ticket(ctx: typer.Context) -> str:
    settings = cli._state(ctx).workspace.settings
    label = f"Enter {settings.ticket_prefix} for this migration e.g., {settings.ticket_example}"
    return str(typer.prompt(label)).strip()


def _file() -> str:
    return str(typer.prompt("Copy and enter the *.sql migration file")).strip()


def _create(ctx: typer.Context, _env: Environment) -> None:
    workspace = cli._state(ctx).workspace
    targets = [c.name for c in workspace.inventory.clusters] + list(workspace.inventory.groups)
    target = targets[_choose("Please choose a DB Cluster: ", targets)]
    change = list(ChangeType)[
        _choose("Please choose desired schema change action : ", _CHANGE_LABELS)
    ]
    typer.echo("\n====================================================================")
    typer.echo(" Make sure all ddl in a *.sql migration file belong to the same database.")
    prefix = workspace.settings.ticket_prefix
    typer.echo(
        f" Otherwise create separate migration files if {prefix} includes multiple databases"
    )
    typer.echo("====================================================================\n")
    ctx.invoke(cli.new, ctx=ctx, cluster=target, change_type=change)


def _promote(ctx: typer.Context, env: Environment) -> None:
    following = cli._state(ctx).workspace.settings.following(env)
    if following is None:
        typer.echo(f"{env.value.upper()} is the last environment; there is nowhere to promote to")
        return
    ctx.invoke(cli.promote, ctx=ctx, ticket=_ticket(ctx), to=following)


_ACTIONS: tuple[Callable[[typer.Context, Environment], None], ...] = (
    _create,
    lambda ctx, env: ctx.invoke(cli.list_migrations, ctx=ctx, env=env, ticket=_ticket(ctx)),
    lambda ctx, env: ctx.invoke(cli.edit, ctx=ctx, filename=_file(), env=env),
    lambda ctx, env: ctx.invoke(cli.show, ctx=ctx, filename=_file(), env=env),
    lambda ctx, env: ctx.invoke(cli.delete, ctx=ctx, env=env, filename=_file()),
    lambda ctx, env: ctx.invoke(cli.status, ctx=ctx, ticket=_ticket(ctx), env=env),
    lambda ctx, env: ctx.invoke(cli.plan, ctx=ctx, ticket=_ticket(ctx), env=env),
    lambda ctx, env: ctx.invoke(cli.apply, ctx=ctx, ticket=_ticket(ctx), env=env),
    _promote,
)


@cli.app.command()
def guide(ctx: typer.Context) -> None:
    """Walk through the tool with numbered menus, like the original script."""
    typer.echo("\n====================================================================")
    typer.echo("Thanks for using the db migration tool.")
    typer.echo("To serve you better, please take time to enter the following prompts.")
    typer.echo("====================================================================\n")
    settings = cli._state(ctx).workspace.settings
    while True:
        try:
            env = cli._resolve_env(None, settings)
            typer.echo(f"ENVIRONMENT = {env.value}")
            _ACTIONS[_choose("Please choose a migration action : ", _MENU)](ctx, env)
        except (typer.Exit, typer.Abort):
            pass
        except (SchemaOpsError, ValueError) as exc:
            typer.secho(f"Error: {exc}", fg=typer.colors.RED)
        typer.echo("")
        if not typer.confirm("Do you want to perform another transaction?", default=False):
            typer.echo("Good bye")
            return
