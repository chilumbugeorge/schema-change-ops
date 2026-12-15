"""Moving a ticket up the promotion order, and proving that it was moved properly.

Promotion copies a ticket from one environment to the next and writes ``promotion.yaml``
beside the copied files. That lineage file records where every file came from, the
checksums on both sides, who promoted it and how the lower environment was verified. The
apply gate reads it back, so an environment only runs SQL that came through the one below.
"""

from __future__ import annotations

from datetime import datetime
from pathlib import Path
from typing import Literal

import yaml
from pydantic import BaseModel, ConfigDict, ValidationError

from schema_change_ops.config.settings import Settings
from schema_change_ops.domain.models import (
    FILENAME_RE,
    Environment,
    Migration,
    checksum_text,
    migration_filename,
)
from schema_change_ops.errors import (
    MigrationExistsError,
    MigrationNotFoundError,
    PromotionError,
)
from schema_change_ops.sql.rename import rename_schema_name, rename_schemas
from schema_change_ops.sql.statements import parse_script
from schema_change_ops.store.repository import LINEAGE_FILE, MigrationStore

Verification = Literal["live", "attested"]


class LineageEntry(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")

    file: str
    checksum: str
    source_file: str
    source_checksum: str


class Lineage(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")

    ticket: str
    source_environment: Environment
    target_environment: Environment
    promoted_by: str
    promoted_at: datetime
    verification: Verification
    reason: str | None = None
    entries: tuple[LineageEntry, ...]


class PromotionResult(BaseModel):
    model_config = ConfigDict(frozen=True)

    directories: tuple[Path, ...]
    untouched_schemas: tuple[str, ...]


def read_lineage(directory: Path) -> Lineage | None:
    path = directory / LINEAGE_FILE
    if not path.is_file():
        return None
    try:
        return Lineage.model_validate(yaml.safe_load(path.read_text(encoding="utf-8")))
    except (yaml.YAMLError, ValidationError) as exc:
        raise PromotionError(f"{path} is not a valid promotion record: {exc}") from exc


def promotion_source(settings: Settings, target: Environment) -> Environment:
    source = settings.previous(target)
    if source is None:
        raise PromotionError(
            f"{target.value} is the first environment; migrations are created there, not promoted"
        )
    return source


def require_promotable(
    store: MigrationStore, settings: Settings, ticket: str, target: Environment
) -> list[Migration]:
    """The source migrations for promoting ``ticket`` into ``target``.

    When the ticket is missing from the environment just below ``target``, the error says
    where the ticket is now and which promotion comes next, because the usual cause is an
    attempt to skip a step (DEV straight to PROD) rather than a typo in the ticket.
    """
    source = promotion_source(settings, target)
    if store.ticket_dirs(source, ticket):
        return store.require_ticket(source, ticket)

    order = " -> ".join(env.value.upper() for env in settings.promotion_order)
    found_in = [env for env in settings.promotion_order if store.ticket_dirs(env, ticket)]
    if not found_in:
        names = ", ".join(env.value for env in settings.promotion_order)
        first = settings.first_environment.value
        raise MigrationNotFoundError(
            f"ticket {ticket} was not found in any environment ({names}). Check the ticket "
            f"number, or create the migration in {first} first with 'schema-ops new'"
        )
    lines = [
        f"cannot promote {ticket} to {target.value}: it is not in {source.value} yet.",
        f"Promotions must go one step at a time, in order: {order}.",
        f"{ticket} currently exists in: {', '.join(env.value for env in found_in)}.",
    ]
    highest = found_in[-1]
    following = settings.following(highest)
    below_source = settings.promotion_order.index(highest) < settings.promotion_order.index(source)
    if below_source and following is not None:
        lines.append(
            f"Promote it to {following.value} next: "
            f"schema-ops promote {ticket} --to {following.value}"
        )
    else:
        lines.append(
            f"Its {source.value} copy is missing even though it is in {highest.value}; "
            f"restore {source.value} before promoting to {target.value}"
        )
    raise PromotionError("\n".join(lines))


def promote(
    store: MigrationStore,
    settings: Settings,
    ticket: str,
    target: Environment,
    *,
    promoted_by: str,
    verification: Verification,
    reason: str | None,
    now: datetime,
) -> PromotionResult:
    """Copy a ticket one step up the promotion order."""
    source = promotion_source(settings, target)
    migrations = require_promotable(store, settings, ticket, target)
    violations = gate_violations(store, settings, source, migrations)
    if violations:
        raise PromotionError(f"{ticket} cannot leave {source.value}: " + "; ".join(violations))
    source_suffix = settings.environment(source).schema_suffix
    target_suffix = settings.environment(target).schema_suffix

    by_target: dict[str, list[Migration]] = {}
    for migration in migrations:
        by_target.setdefault(migration.target, []).append(migration)
    for name in by_target:
        destination = store.ticket_dir(target, name, ticket)
        if destination.exists():
            raise MigrationExistsError(
                f"{target.value.upper()} copy of this migration folder already exists: "
                f"{destination}"
            )

    directories: list[Path] = []
    untouched: set[str] = set()
    for name, files in by_target.items():
        destination = store.ticket_dir(target, name, ticket)
        destination.mkdir(parents=True)
        entries: list[LineageEntry] = []
        for migration in files:
            text = migration.read_text()
            extra = (migration.schema,) if migration.schema else ()
            renamed, skipped = rename_schemas(
                parse_script(text), source_suffix, target_suffix, extra
            )
            untouched.update(skipped)
            new_name = _promoted_filename(migration.filename, source_suffix, target_suffix)
            (destination / new_name).write_text(renamed, encoding="utf-8")
            entries.append(
                LineageEntry(
                    file=new_name,
                    checksum=checksum_text(renamed),
                    source_file=migration.filename,
                    source_checksum=migration.checksum(),
                )
            )
        lineage = Lineage(
            ticket=ticket,
            source_environment=source,
            target_environment=target,
            promoted_by=promoted_by,
            promoted_at=now,
            verification=verification,
            reason=reason,
            entries=tuple(entries),
        )
        (destination / LINEAGE_FILE).write_text(
            yaml.safe_dump(lineage.model_dump(mode="json"), sort_keys=False), encoding="utf-8"
        )
        directories.append(destination)
    return PromotionResult(
        directories=tuple(directories), untouched_schemas=tuple(sorted(untouched))
    )


def _promoted_filename(filename: str, source_suffix: str, target_suffix: str) -> str:
    match = FILENAME_RE.match(filename)
    if not match:
        return filename
    schema = rename_schema_name(match.group("schema"), source_suffix, target_suffix)
    if schema is None:
        return filename
    return migration_filename(match.group("timestamp"), schema, match.group("change"))


def gate_violations(
    store: MigrationStore, settings: Settings, env: Environment, migrations: list[Migration]
) -> list[str]:
    """Reasons these migrations may not run in ``env``. Empty means the gate is open."""
    required_source = settings.previous(env)
    if required_source is None:
        return []
    violations: list[str] = []
    lineages: dict[Path, Lineage | None] = {}
    for migration in migrations:
        directory = migration.path.parent
        if directory not in lineages:
            lineages[directory] = read_lineage(directory)
            lineage = lineages[directory]
            if lineage is None:
                violations.append(
                    f"{migration.target}/{migration.ticket} has no {LINEAGE_FILE}; it was not "
                    f"promoted from {required_source.value}"
                )
            elif (
                lineage.source_environment is not required_source
                or lineage.target_environment is not env
            ):
                violations.append(
                    f"{migration.target}/{migration.ticket} was promoted from "
                    f"{lineage.source_environment.value} to {lineage.target_environment.value}, "
                    f"not from {required_source.value} to {env.value}"
                )
        lineage = lineages[directory]
        if lineage is None:
            continue
        entry = next((e for e in lineage.entries if e.file == migration.filename), None)
        if entry is None:
            violations.append(
                f"{migration.filename} was added in {env.value} and never ran in "
                f"{required_source.value}"
            )
        elif entry.checksum != migration.checksum():
            violations.append(
                f"{migration.filename} was edited after it was promoted from "
                f"{required_source.value}"
            )
    return violations


def promotion_problems(
    store: MigrationStore, settings: Settings, env: Environment, migrations: list[Migration]
) -> list[str]:
    """What a pull request check can prove about promotion from the files alone.

    This is the apply gate, plus a check that the file each copy was promoted from is still
    in the environment below and unchanged. Whether it was executed there needs a database,
    so ``promote`` checks that.
    """
    source = settings.previous(env)
    if source is None:
        return []
    by_directory: dict[Path, list[Migration]] = {}
    for migration in migrations:
        by_directory.setdefault(migration.path.parent, []).append(migration)
    problems: list[str] = []
    for directory, files in by_directory.items():
        try:
            violations = gate_violations(store, settings, env, files)
            lineage = read_lineage(directory)
        except PromotionError as exc:
            problems.append(str(exc))
            continue
        problems += violations
        if violations or lineage is None:
            continue
        entries = {entry.file: entry for entry in lineage.entries}
        for migration in files:
            entry = entries[migration.filename]
            folder = store.ticket_dir(source, migration.target, migration.ticket)
            below = Migration(
                source, migration.target, migration.ticket, folder / entry.source_file
            )
            where = f"{source.value}/{migration.target}/{migration.ticket}/{entry.source_file}"
            if not below.path.is_file():
                problems.append(f"{migration.filename}: its source {where} does not exist")
            elif below.checksum() != entry.source_checksum:
                problems.append(
                    f"{migration.filename}: its source {where} changed after it was promoted"
                )
    return problems
