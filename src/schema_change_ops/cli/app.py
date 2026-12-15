"""The ``schema-ops`` command line interface."""

from __future__ import annotations

import functools
import getpass
import json
import os
import shlex
import subprocess  # nosec B404
import sys
from collections.abc import Callable
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path
from typing import Annotated, Any

import typer

from schema_change_ops import __version__
from schema_change_ops.config.credentials import CredentialProvider, EnvironmentCredentialProvider
from schema_change_ops.config.inventory import Selection
from schema_change_ops.config.settings import Settings
from schema_change_ops.db.connection import Connector, PyMySQLConnector
from schema_change_ops.domain.models import AlterStrategy, ChangeType, Environment, Migration
from schema_change_ops.errors import InvalidInputError, PromotionError, SchemaOpsError
from schema_change_ops.execution.migrator import ClusterResult
from schema_change_ops.fleet.runner import FleetReport
from schema_change_ops.governance.policy import (
    PolicyFinding,
    checkout_state,
    describe_rules,
    script_findings,
)
from schema_change_ops.observability.logging import configure_logging
from schema_change_ops.service import (
    MigrationService,
    Workspace,
    environment_from_nomad,
    write_report,
)
from schema_change_ops.sql.idempotency import make_idempotent
from schema_change_ops.sql.lint import Severity, lint_sql
from schema_change_ops.sql.statements import parse_script
from schema_change_ops.store.promotion import promote as promote_ticket
from schema_change_ops.store.promotion import promotion_source, read_lineage, require_promotable
from schema_change_ops.summary import locate, summarize, to_markdown, to_text

app = typer.Typer(
    help="Safe, auditable schema migrations for fleets of MySQL and MariaDB clusters.",
    no_args_is_help=True,
    add_completion=False,
)
inventory_app = typer.Typer(
    help="Inspect and validate the cluster inventory.", no_args_is_help=True
)
app.add_typer(inventory_app, name="inventory")
policy_app = typer.Typer(
    help="Central governance rules: see them, and check migration files against them.",
    no_args_is_help=True,
)
app.add_typer(policy_app, name="policy")


@dataclass
class State:
    workspace: Workspace


def make_connector(credentials: CredentialProvider, settings: Settings) -> Connector:
    """Seam for tests, which replace this with an in-memory database."""
    return PyMySQLConnector(credentials, settings.connect_timeout_seconds)


def is_interactive() -> bool:
    return sys.stdin.isatty()


def handle_errors[**P, R](command: Callable[P, R]) -> Callable[P, R]:
    """Turn expected failures into a clean message and exit code 1."""

    @functools.wraps(command)
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        try:
            return command(*args, **kwargs)
        except SchemaOpsError as exc:
            typer.secho(f"Error: {exc}", err=True, fg=typer.colors.RED)
            raise typer.Exit(1) from exc

    return wrapper


# --------------------------------------------------------------------------- options

EnvOption = Annotated[
    Environment | None,
    typer.Option("--env", "-e", help="Environment. Detected from Nomad when omitted."),
]
TicketOption = Annotated[
    str, typer.Option("--ticket", "-t", help="Jira ticket, e.g. INFDBA-1234 (see ticket_prefix).")
]
ClusterFilter = Annotated[
    list[str] | None, typer.Option("--cluster", "-c", help="Only these clusters. Repeatable.")
]
GroupFilter = Annotated[
    list[str] | None, typer.Option("--group", "-g", help="Only clusters in these groups.")
]
LabelFilter = Annotated[
    list[str] | None, typer.Option("--label", "-l", help="Only clusters with label key=value.")
]
JsonOption = Annotated[bool, typer.Option("--json", help="Print machine-readable JSON.")]
StrategyOption = Annotated[
    AlterStrategy | None,
    typer.Option("--alter-strategy", help="auto (INSTANT, else pt-osc), direct or pt-osc."),
]


def _state(ctx: typer.Context) -> State:
    state = ctx.obj
    assert isinstance(state, State)  # noqa: S101  # nosec B101
    return state


def _resolve_env(env: Environment | None, settings: Settings) -> Environment:
    if env is not None:
        return env
    detected = environment_from_nomad(os.environ)
    if detected is not None:
        typer.echo(f"Environment auto-detected: {detected.value.upper()}")
        return detected
    if is_interactive():
        choices = "/".join(e.value for e in settings.promotion_order)
        return Environment(typer.prompt(f"Environment ({choices})").strip().lower())
    raise InvalidInputError("no environment given; pass --env dev, uat or prod")


def _selection(
    clusters: list[str] | None, groups: list[str] | None, labels: list[str] | None
) -> Selection:
    pairs = []
    for label in labels or []:
        key, separator, value = label.partition("=")
        if not separator or not key:
            raise InvalidInputError(f"label filter '{label}' must look like key=value")
        pairs.append((key, value))
    return Selection(tuple(clusters or ()), tuple(groups or ()), tuple(pairs))


def _prompt_credentials(label: str, secret: bool) -> str:
    return str(typer.prompt(label, hide_input=secret)) if is_interactive() else ""


def _service(state: State) -> MigrationService:
    credentials = EnvironmentCredentialProvider(prompt=_prompt_credentials)
    connector = make_connector(credentials, state.workspace.settings)
    return MigrationService(state.workspace, connector, credentials)


def _open_editor(path: Path) -> None:
    editor = shlex.split(os.environ.get("EDITOR") or "vi")
    subprocess.run([*editor, str(path)], check=False)  # noqa: S603  # nosec B603


def _print_cluster(result: ClusterResult) -> None:
    colour = typer.colors.RED if result.failed else typer.colors.GREEN
    host = f" ({result.host})" if result.host else ""
    typer.secho(f"{result.cluster}{host}: {result.status.value}", fg=colour)
    for check in result.checks:
        if check.warning:
            typer.secho(f"  check {check.name}: WARNING - {check.detail}", fg=typer.colors.YELLOW)
            continue
        typer.echo(f"  check {check.name}: {'ok' if check.passed else 'FAILED'} - {check.detail}")
    for item in result.files:
        detail = f" - {item.detail}" if item.detail else ""
        typer.echo(f"  {item.outcome.value}: {item.file}{detail}")
        for step in item.steps:
            typer.echo(f"      {step}")
    if result.error:
        typer.secho(f"  error: {result.error}", fg=typer.colors.RED)


def _print_summary(report: FleetReport) -> None:
    counts = ", ".join(f"{count} {status}" for status, count in sorted(report.counts().items()))
    typer.echo(f"\nRun {report.run_id}: {counts}")
    if report.aborted_reason:
        typer.secho(f"Rollout stopped: {report.aborted_reason}", fg=typer.colors.RED)


def _confirm_environment(settings: Settings, env: Environment, confirm: str | None) -> None:
    """Production changes need the operator to name the environment explicitly."""
    if not settings.environment(env).confirm_by_typing_name or confirm == env.value:
        return
    if is_interactive():
        typed = typer.prompt(f"You are about to change {env.value.upper()}. Type '{env.value}'")
        if typed.strip() == env.value:
            return
    raise InvalidInputError(
        f"{env.value} changes must be confirmed; pass --confirm {env.value} to proceed"
    )


# --------------------------------------------------------------------------- root


def _version(value: bool) -> None:
    if value:
        typer.echo(__version__)
        raise typer.Exit


@app.callback()
def root(
    ctx: typer.Context,
    root_dir: Annotated[
        Path,
        typer.Option(
            "--root",
            envvar="SCHEMA_OPS_ROOT",
            help="Repository checkout holding config/ and migrations/.",
        ),
    ] = Path(),
    verbose: Annotated[bool, typer.Option("--verbose", "-v", help="Log progress.")] = False,
    json_logs: Annotated[bool, typer.Option("--json-logs", help="Log as JSON lines.")] = False,
    version: Annotated[
        bool, typer.Option("--version", callback=_version, is_eager=True, help="Show version.")
    ] = False,
) -> None:
    configure_logging(json_logs=json_logs, verbose=verbose)
    ctx.obj = State(Workspace(root_dir.resolve()))


# --------------------------------------------------------------------------- authoring


@app.command()
@handle_errors
def new(
    ctx: typer.Context,
    cluster: Annotated[
        str | None, typer.Option("--cluster", "-c", help="Target cluster or cluster group.")
    ] = None,
    ticket: Annotated[str | None, typer.Option("--ticket", "-t")] = None,
    schema: Annotated[str | None, typer.Option("--schema", "-s", help="DB schema name.")] = None,
    change_type: Annotated[ChangeType | None, typer.Option("--change-type")] = None,
    edit: Annotated[bool | None, typer.Option("--edit/--no-edit")] = None,
    create_schema: Annotated[
        bool | None,
        typer.Option(
            "--create-schema/--no-create-schema",
            help="Start the file with CREATE DATABASE IF NOT EXISTS. By default the tool checks "
            "DEV and asks when the schema does not exist there.",
        ),
    ] = None,
) -> None:
    """Create a migration. Migrations always start in the first environment (DEV)."""
    workspace = _state(ctx).workspace
    settings = workspace.settings
    env = settings.first_environment
    interactive = is_interactive()

    def ask(value: str | None, label: str) -> str:
        if value:
            return value
        if not interactive:
            raise InvalidInputError(f"missing option: {label}")
        return str(typer.prompt(label)).strip()

    target = ask(cluster, "DB cluster or group")
    workspace.inventory.resolve_target(target)
    ticket = settings.validate_ticket(
        ask(
            ticket,
            f"{settings.ticket_prefix} ticket for this migration e.g., {settings.ticket_example}",
        )
    )
    schema = settings.validate_schema(ask(schema, "DB schema name e.g. company_trade"))
    if change_type is None:
        choices = ", ".join(c.value for c in ChangeType)
        change_type = ChangeType(ask(None, f"Schema change action ({choices})"))

    suffix = settings.environment(env).schema_suffix
    if suffix and not schema.endswith(suffix):
        typer.secho(
            f"Warning: {env.value} schemas normally end in '{suffix}'; promotion renames "
            "only schemas that carry that suffix",
            fg=typer.colors.YELLOW,
        )

    if change_type is ChangeType.CREATE_DATABASE:
        create_schema = True
    elif create_schema is None:
        create_schema = decide_create_schema(_state(ctx), target, schema)

    migration = workspace.store.create(
        env, target, ticket, schema, change_type, datetime.now(), create_schema=create_schema
    )
    if edit if edit is not None else interactive:
        _open_editor(migration.path)
    engine = workspace.target_engine(target)
    migration.path.write_text(
        make_idempotent(parse_script(migration.read_text()), engine), encoding="utf-8"
    )

    typer.echo(f"Migration has been created. {migration.filename}")
    typer.echo("****************************************")
    typer.echo("MIGRATION SUMMARY")
    typer.echo("****************************************")
    typer.echo(to_text(summarize(workspace, migration), settings.ticket_prefix))
    typer.echo(
        "\nCI posts this summary to your pull request when you push. Without that CI job, "
        "run 'schema-ops summary' and paste its output."
    )
    order = " -> ".join(e.value.upper() for e in settings.promotion_order)
    typer.echo(f"\nPromotion order: {order}. Use 'schema-ops promote' to move it up.")


def decide_create_schema(state: State, target: str, schema: str) -> bool:
    """Whether a new migration should create its schema, after checking DEV for it.

    Raises when the schema is missing and the user does not want it created, so a typo in
    the schema name never silently becomes a new, empty database.
    """
    env = state.workspace.settings.first_environment
    where = f"in {env.value.upper()}"
    presence = _service(state).schema_presence(env, target, schema)
    missing = [name for name, found in presence.items() if found is False]
    unknown = {name: found for name, found in presence.items() if isinstance(found, str)}
    for name, reason in unknown.items():
        typer.secho(
            f"Warning: could not check whether schema '{schema}' exists on {name} {where}: "
            f"{reason}",
            fg=typer.colors.YELLOW,
        )
    interactive = is_interactive()
    if missing:
        typer.secho(
            f"Schema '{schema}' does not exist on {', '.join(missing)} {where}.",
            fg=typer.colors.YELLOW,
        )
        if not interactive:
            raise InvalidInputError(
                f"schema '{schema}' does not exist {where}; check the name, or pass "
                "--create-schema to create it in this migration"
            )
        if typer.confirm(f"Create schema '{schema}' as part of this migration?", default=False):
            return True
        raise InvalidInputError(
            f"schema '{schema}' will not be created; enter the name of an existing schema"
        )
    if unknown:
        if not interactive:
            raise InvalidInputError(
                f"could not check whether schema '{schema}' exists {where}; pass "
                "--create-schema or --no-create-schema"
            )
        return typer.confirm(
            f"Add CREATE DATABASE IF NOT EXISTS {schema} to this migration?", default=False
        )
    typer.echo(f"Schema '{schema}' exists {where}; the migration will use it.")
    return False


@app.command("summary")
@handle_errors
def summary_command(
    ctx: typer.Context,
    paths: Annotated[
        list[str] | None,
        typer.Argument(help="Migration files. Default: every file of --ticket in --env."),
    ] = None,
    ticket: Annotated[str | None, typer.Option("--ticket", "-t")] = None,
    env: EnvOption = None,
    markdown: Annotated[
        bool, typer.Option("--markdown", help="Print the pull request comment CI posts.")
    ] = False,
) -> None:
    """Describe migration files for a reviewer: where they run, the schema, and lint results."""
    workspace = _state(ctx).workspace
    settings = workspace.settings
    if paths:
        migrations = [locate(workspace, path) for path in paths]
    elif ticket:
        environment = _resolve_env(env, settings)
        migrations = workspace.store.require_ticket(environment, settings.validate_ticket(ticket))
    else:
        raise InvalidInputError("give migration file paths, or --ticket")
    summaries = [summarize(workspace, migration) for migration in migrations]
    if markdown:
        typer.echo(to_markdown(summaries, settings.ticket_prefix), nl=False)
        return
    typer.echo("\n\n".join(to_text(s, settings.ticket_prefix) for s in summaries))


@app.command("check-promotions")
@handle_errors
def check_promotions(
    ctx: typer.Context,
    paths: Annotated[
        list[str] | None,
        typer.Argument(
            help="Added, changed or deleted files; only their tickets are checked. "
            "Default: every ticket."
        ),
    ] = None,
) -> None:
    """Fail if a migration above DEV was not promoted from the environment below. Offline."""
    workspace = _state(ctx).workspace
    order = " -> ".join(e.value.upper() for e in workspace.settings.promotion_order)
    problems = workspace.promotion_problems(paths or None)
    for folder, reasons in problems.items():
        typer.secho(folder, fg=typer.colors.RED)
        for reason in reasons:
            typer.echo(f"  - {reason}")
    if problems:
        raise InvalidInputError(
            f"migrations must go through {order} in sequence. Create the migration in "
            f"{workspace.settings.first_environment.value.upper()} with 'schema-ops new', "
            "apply it there, then use 'schema-ops promote'"
        )
    typer.echo(f"OK: promotion order {order} was followed")


@app.command("list")
@handle_errors
def list_migrations(
    ctx: typer.Context,
    env: EnvOption = None,
    ticket: Annotated[str | None, typer.Option("--ticket", "-t")] = None,
) -> None:
    """List migrations in an environment, optionally for one ticket."""
    workspace = _state(ctx).workspace
    environment = _resolve_env(env, workspace.settings)
    if ticket:
        ticket = workspace.settings.validate_ticket(ticket)
        migrations = workspace.store.require_ticket(environment, ticket)
    else:
        migrations = workspace.store.migrations(environment)
    if not migrations:
        typer.echo(f"No migrations found in {environment.value}")
    for migration in migrations:
        typer.echo(f"{migration.target}/{migration.ticket}/{migration.filename}")


@app.command()
@handle_errors
def show(ctx: typer.Context, filename: str, env: EnvOption = None) -> None:
    """Print a migration file."""
    workspace = _state(ctx).workspace
    environment = _resolve_env(env, workspace.settings)
    typer.echo(workspace.store.find(environment, filename).read_text(), nl=False)


@app.command()
@handle_errors
def edit(ctx: typer.Context, filename: str, env: EnvOption = None) -> None:
    """Open a migration file in $EDITOR. Only files in the first environment are editable."""
    workspace = _state(ctx).workspace
    environment = _resolve_env(env, workspace.settings)
    migration = workspace.store.find(environment, filename)
    if read_lineage(migration.path.parent) is not None:
        raise PromotionError(
            f"{filename} was promoted into {environment.value}; edit it in "
            f"{workspace.settings.first_environment.value} and promote again"
        )
    _open_editor(migration.path)


@app.command()
@handle_errors
def delete(
    ctx: typer.Context,
    env: EnvOption = None,
    ticket: Annotated[
        str | None, typer.Option("--ticket", "-t", help="Delete every file of this ticket.")
    ] = None,
    filename: Annotated[str | None, typer.Option("--file", "-f", help="Delete one file.")] = None,
    force: Annotated[
        bool, typer.Option("--force", help="Delete even if it was promoted further.")
    ] = False,
    yes: Annotated[bool, typer.Option("--yes", "-y", help="Do not ask for confirmation.")] = False,
) -> None:
    """Delete a migration file or a whole ticket from one environment."""
    workspace = _state(ctx).workspace
    settings = workspace.settings
    environment = _resolve_env(env, settings)
    if (ticket is None) == (filename is None):
        raise InvalidInputError("pass exactly one of --ticket or --file")
    if ticket is not None:
        ticket = settings.validate_ticket(ticket)
    target_ticket = ticket or workspace.store.find(environment, filename or "").ticket

    following = settings.following(environment)
    if following and workspace.store.ticket_dirs(following, target_ticket) and not force:
        raise PromotionError(
            f"{target_ticket} was already promoted to {following.value}; deleting it from "
            f"{environment.value} would orphan that copy. Use --force if you are sure"
        )
    what = f"all migrations of {ticket}" if ticket else f"migration file {filename}"
    if not yes:
        if not is_interactive():
            raise InvalidInputError("refusing to delete without --yes")
        typer.confirm(f"Remove {what} in {environment.value}?", abort=True)
    if ticket:
        workspace.store.delete_ticket(environment, ticket)
        typer.echo(f"Migration dir {ticket} has been deleted together with all its migrations")
    else:
        workspace.store.delete_file(workspace.store.find(environment, filename or ""))
        typer.echo(f"Migration file {filename} has been deleted")


@app.command()
@handle_errors
def lint(
    ctx: typer.Context,
    ticket: TicketOption,
    env: EnvOption = None,
    fix: Annotated[
        bool, typer.Option("--fix", help="Insert missing IF EXISTS / IF NOT EXISTS guards.")
    ] = False,
) -> None:
    """Check a ticket's files: syntax, one schema per file, idempotency, destructive changes."""
    workspace = _state(ctx).workspace
    environment = _resolve_env(env, workspace.settings)
    ticket = workspace.settings.validate_ticket(ticket)
    failed = False
    for migration in workspace.store.require_ticket(environment, ticket):
        engine = workspace.target_engine(migration.target)
        report = lint_sql(migration.read_text(), engine, migration.schema)
        if fix and report.fixable and report.script is not None:
            if read_lineage(migration.path.parent) is not None:
                raise PromotionError(
                    f"{migration.filename} was promoted; fix it in "
                    f"{workspace.settings.first_environment.value} and promote again"
                )
            migration.path.write_text(make_idempotent(report.script, engine), encoding="utf-8")
            report = lint_sql(migration.read_text(), engine, migration.schema)
            typer.echo(f"fixed {migration.filename}")
        policy = script_findings(report.script, environment, workspace.settings.governance)
        typer.echo(f"{migration.target}/{migration.ticket}/{migration.filename} [{engine.value}]")
        for finding in report.findings:
            typer.echo(f"  {finding}")
        for policy_finding in policy:
            typer.echo(f"  {policy_finding}")
        if not report.findings and not policy:
            typer.echo("  ok")
        failed = (
            failed
            or any(f.severity is Severity.ERROR for f in report.findings)
            or any(f.blocks_review for f in policy)
        )
    if failed:
        raise typer.Exit(1)


# --------------------------------------------------------------------------- running


@app.command()
@handle_errors
def status(
    ctx: typer.Context,
    ticket: TicketOption,
    env: EnvOption = None,
    cluster: ClusterFilter = None,
    group: GroupFilter = None,
    label: LabelFilter = None,
    as_json: JsonOption = False,
) -> None:
    """Show which files of a ticket are executed and which are pending, per cluster."""
    state = _state(ctx)
    environment = _resolve_env(env, state.workspace.settings)
    ticket = state.workspace.settings.validate_ticket(ticket)
    work = state.workspace.resolve_work(environment, ticket, _selection(cluster, group, label))
    results = _service(state).status(environment, work)
    if as_json:
        typer.echo(json.dumps([_result_dict(r) for r in results], indent=2))
    else:
        for result in results:
            host = f" ({result.host})" if result.host else ""
            typer.echo(f"{result.cluster}{host}")
            if result.error:
                typer.secho(f"  error: {result.error}", fg=typer.colors.RED)
            for item in result.files:
                label_text = (
                    "EXECUTED"
                    if item.outcome.value == "already-executed"
                    else (item.outcome.value.capitalize())
                )
                typer.echo(f"  {label_text}: {item.file}")
    if any(result.error for result in results):
        raise typer.Exit(1)


def _result_dict(result: ClusterResult) -> dict[str, Any]:
    from dataclasses import asdict  # noqa: PLC0415

    return asdict(result)


def _run(
    ctx: typer.Context,
    *,
    dry_run: bool,
    ticket: str,
    env: Environment | None,
    filename: str | None,
    selection: Selection,
    strategy: AlterStrategy | None,
    allow_destructive: bool,
    override_gate: str | None,
    confirm: str | None,
    concurrency: int | None,
    max_failures: int | None,
    as_json: bool,
) -> None:
    state = _state(ctx)
    workspace = state.workspace
    settings = workspace.settings
    environment = _resolve_env(env, settings)
    ticket = settings.validate_ticket(ticket)
    work = workspace.resolve_work(environment, ticket, selection, filename)
    service = _service(state)

    overridden = service.check_gate(environment, work, override_gate)
    for violation in overridden:
        typer.secho(f"GATE OVERRIDDEN ({override_gate}): {violation}", fg=typer.colors.YELLOW)
    if not dry_run and strategy is None and is_interactive() and _has_alter(work):
        configured = settings.environment(environment).alter_strategy
        allowed = settings.governance.environment(environment).allowed_alter_strategies
        typer.echo(
            "How should ALTER TABLE run? auto = ALGORITHM=INSTANT when the server allows it,"
            " otherwise pt-osc; direct = plain ALTER; pt-osc = always pt-osc"
        )
        strategy = _ask_strategy(configured, allowed)
    controls = settings.governance.environment(environment)
    checkout = checkout_state(workspace.root, settings.governance)
    policy = service.run_policy(
        environment,
        work,
        strategy=strategy,
        allow_destructive=allow_destructive,
        checkout=checkout if controls.require_clean_checkout else None,
    )
    if not as_json:
        for finding in policy:
            colour = typer.colors.YELLOW if finding.waived else None
            typer.secho(f"governance: {finding}", fg=colour)
    problems = service.validate(
        environment, work, strategy=strategy, allow_destructive=allow_destructive
    )
    if problems:
        raise InvalidInputError(
            "migration files failed validation; nothing was changed:\n  - "
            + "\n  - ".join(problems)
        )
    if not dry_run:
        _confirm_environment(settings, environment, confirm)

    if not as_json:
        names = ", ".join(cluster.name for cluster, _ in work)
        verb = "Planning" if dry_run else "Applying"
        typer.echo(
            f"{verb} {ticket} in {environment.value.upper()} on {len(work)} cluster(s): {names}"
        )
    report = service.run(
        environment,
        ticket,
        work,
        dry_run=dry_run,
        allow_destructive=allow_destructive,
        strategy=strategy,
        concurrency=concurrency,
        max_failures=max_failures,
        gate_override=override_gate if overridden else None,
        listener=None if as_json else _print_cluster,
        operator=_operator(),
        git_sha=checkout.sha,
        findings=policy,
    )
    if as_json:
        typer.echo(json.dumps(report.to_dict(), indent=2, default=str))
    else:
        _print_summary(report)
    if not dry_run:
        path = write_report(report, workspace.reports_dir)
        if not as_json:
            typer.echo(f"Run report: {path.relative_to(workspace.root)}")
    if not report.ok:
        raise typer.Exit(1)


def _operator() -> str:
    """The person behind a run: SCHEMA_OPS_OPERATOR in CI, else the login name."""
    return os.environ.get("SCHEMA_OPS_OPERATOR") or getpass.getuser()


def _ask_strategy(default: AlterStrategy, allowed: tuple[AlterStrategy, ...] = ()) -> AlterStrategy:
    options = allowed or tuple(AlterStrategy)
    choices = "/".join(strategy.value for strategy in options)
    suggested = default if default in options else options[0]
    while True:
        answer = str(typer.prompt(f"ALTER strategy ({choices})", default=suggested.value))
        try:
            chosen = AlterStrategy(answer.strip().lower())
        except ValueError:
            chosen = None
        if chosen in options:
            return chosen
        typer.secho(f"Error: '{answer}' is not one of {choices}", fg=typer.colors.RED)


def _has_alter(work: list[tuple[Any, list[Migration]]]) -> bool:
    return any(
        "alter table" in migration.read_text().lower()
        for _, migrations in work
        for migration in migrations
    )


FileOption = Annotated[
    str | None, typer.Option("--file", "-f", help="Run only this file of the ticket.")
]
DestructiveOption = Annotated[
    bool,
    typer.Option("--allow-destructive", help="Permit DROP, TRUNCATE and unfiltered DELETE/UPDATE."),
]
OverrideOption = Annotated[
    str | None,
    typer.Option(
        "--override-gate",
        metavar="REASON",
        help="Emergency only: run without proof of the lower environment. Recorded in the report.",
    ),
]
ConcurrencyOption = Annotated[
    int | None, typer.Option("--concurrency", min=1, help="Clusters migrated at the same time.")
]
MaxFailuresOption = Annotated[
    int | None, typer.Option("--max-failures", min=0, help="Failures tolerated before stopping.")
]


@app.command()
@handle_errors
def plan(
    ctx: typer.Context,
    ticket: TicketOption,
    env: EnvOption = None,
    filename: FileOption = None,
    cluster: ClusterFilter = None,
    group: GroupFilter = None,
    label: LabelFilter = None,
    alter_strategy: StrategyOption = None,
    allow_destructive: DestructiveOption = False,
    override_gate: OverrideOption = None,
    concurrency: ConcurrencyOption = None,
    as_json: JsonOption = False,
) -> None:
    """Dry run: run every safety check and show what apply would execute. Changes nothing."""
    _run(
        ctx,
        dry_run=True,
        ticket=ticket,
        env=env,
        filename=filename,
        selection=_selection(cluster, group, label),
        strategy=alter_strategy,
        allow_destructive=allow_destructive,
        override_gate=override_gate,
        confirm=None,
        concurrency=concurrency,
        max_failures=None,
        as_json=as_json,
    )


@app.command()
@handle_errors
def apply(
    ctx: typer.Context,
    ticket: TicketOption,
    env: EnvOption = None,
    filename: FileOption = None,
    cluster: ClusterFilter = None,
    group: GroupFilter = None,
    label: LabelFilter = None,
    alter_strategy: StrategyOption = None,
    allow_destructive: DestructiveOption = False,
    override_gate: OverrideOption = None,
    confirm: Annotated[
        str | None,
        typer.Option(
            "--confirm", metavar="ENV", help="Name the environment to confirm, e.g. prod."
        ),
    ] = None,
    concurrency: ConcurrencyOption = None,
    max_failures: MaxFailuresOption = None,
    as_json: JsonOption = False,
) -> None:
    """Execute a ticket's pending migrations on its clusters [DBA]."""
    _run(
        ctx,
        dry_run=False,
        ticket=ticket,
        env=env,
        filename=filename,
        selection=_selection(cluster, group, label),
        strategy=alter_strategy,
        allow_destructive=allow_destructive,
        override_gate=override_gate,
        confirm=confirm,
        concurrency=concurrency,
        max_failures=max_failures,
        as_json=as_json,
    )


@app.command()
@handle_errors
def promote(
    ctx: typer.Context,
    ticket: Annotated[str, typer.Argument(help="Jira ticket to promote, e.g. INFDBA-1234.")],
    to: Annotated[Environment, typer.Option("--to", help="Environment to promote into.")],
    attest: Annotated[
        str | None,
        typer.Option(
            "--attest",
            metavar="REASON",
            help="Skip the live check of the lower environment and record this reason instead.",
        ),
    ] = None,
) -> None:
    """Copy a ticket to the next environment once it has run in the one below."""
    state = _state(ctx)
    workspace = state.workspace
    settings = workspace.settings
    source = promotion_source(settings, to)
    ticket = settings.validate_ticket(ticket)
    require_promotable(workspace.store, settings, ticket, to)
    if attest is None:
        work = workspace.resolve_work(source, ticket, Selection())
        missing = _service(state).unapplied(source, work)
        if missing:
            raise PromotionError(
                f"{ticket} has not been fully executed in {source.value}:\n  - "
                + "\n  - ".join(missing)
                + f"\nApply it in {source.value} first. If {source.value} cannot be reached "
                "from here, pass --attest with a reason"
            )
    result = promote_ticket(
        workspace.store,
        settings,
        ticket,
        to,
        promoted_by=getpass.getuser(),
        verification="live" if attest is None else "attested",
        reason=attest,
        now=datetime.now().astimezone(),
    )
    for directory in result.directories:
        typer.echo(f"New {to.value} copy: {directory.relative_to(workspace.root)}")
        for path in sorted(directory.iterdir()):
            typer.echo(f"  {path.name}")
    for schema in result.untouched_schemas:
        suffix = settings.environment(source).schema_suffix
        typer.secho(
            f"Warning: schema '{schema}' does not end in '{suffix}' and was not renamed",
            fg=typer.colors.YELLOW,
        )
    typer.echo("Commit the new folder to the merge request for this ticket.")


# --------------------------------------------------------------------------- governance


@policy_app.command("show")
@handle_errors
def policy_show(ctx: typer.Context) -> None:
    """List every governance rule and its severity in each environment."""
    settings = _state(ctx).workspace.settings
    governance = settings.governance
    for line in describe_rules(governance, settings.promotion_order):
        typer.echo(line)
    typer.echo("")
    for env in settings.promotion_order:
        controls = governance.environment(env)
        allowed = ", ".join(s.value for s in controls.allowed_alter_strategies) or "any"
        clean = "required" if controls.require_clean_checkout else "not required"
        typer.echo(
            f"{env.value}: ALTER strategies {allowed}; clean checkout of "
            f"{governance.remote}/{governance.release_branch} {clean}"
        )


@policy_app.command("check")
@handle_errors
def policy_check(
    ctx: typer.Context,
    paths: Annotated[
        list[str] | None,
        typer.Argument(
            help="Changed files; files outside migrations/ and deleted files are skipped. "
            "Default: every migration file."
        ),
    ] = None,
) -> None:
    """Fail on lint errors and governance errors in migration files. Offline; for CI."""
    workspace = _state(ctx).workspace
    settings = workspace.settings
    migrations: list[Migration] = []
    if paths:
        for path in paths:
            if not path.endswith(".sql") or not (workspace.root / path).is_file():
                continue
            if not (workspace.root / path).resolve().is_relative_to(workspace.store.root.resolve()):
                continue
            migrations.append(locate(workspace, path))
    else:
        for env in settings.promotion_order:
            migrations += workspace.store.migrations(env)
    blocked = 0
    for migration in migrations:
        engine = workspace.target_engine(migration.target)
        report = lint_sql(migration.read_text(), engine, migration.schema)
        policy: list[PolicyFinding] = script_findings(
            report.script, migration.environment, settings.governance
        )
        errors = [str(f) for f in report.errors] + [str(f) for f in policy if f.blocks_review]
        notes = [str(f) for f in report.findings if f.severity is not Severity.ERROR] + [
            str(f) for f in policy if not f.blocks_review
        ]
        name = (
            f"{migration.environment.value}/{migration.target}/{migration.ticket}/"
            f"{migration.filename}"
        )
        typer.secho(name, fg=typer.colors.RED if errors else None)
        for line in errors + notes:
            typer.echo(f"  {line}")
        blocked += bool(errors)
    if blocked:
        raise InvalidInputError(f"{blocked} migration file(s) break lint or governance rules")
    typer.echo(f"OK: {len(migrations)} migration file(s) pass lint and governance rules")


# --------------------------------------------------------------------------- inventory


@inventory_app.command("list")
@handle_errors
def inventory_list(ctx: typer.Context) -> None:
    """List clusters and groups."""
    inventory = _state(ctx).workspace.inventory
    for item in inventory.clusters:
        labels = " ".join(f"{k}={v}" for k, v in sorted(item.labels.items()))
        typer.echo(f"{item.name}\t{item.engine.value}\t{labels}".rstrip())
    for name, members in inventory.groups.items():
        typer.echo(f"group {name}: {', '.join(members)}")


@inventory_app.command("validate")
@handle_errors
def inventory_validate(ctx: typer.Context) -> None:
    """Validate settings and inventory, and check that every migration folder is known."""
    workspace = _state(ctx).workspace
    settings, inventory = workspace.settings, workspace.inventory
    problems = workspace.inventory_problems()
    for problem in problems:
        typer.secho(problem, fg=typer.colors.RED)
    if problems:
        raise typer.Exit(1)
    order = " -> ".join(e.value for e in settings.promotion_order)
    typer.echo(
        f"OK: {len(inventory.clusters)} clusters, {len(inventory.groups)} groups, "
        f"promotion order {order}"
    )
