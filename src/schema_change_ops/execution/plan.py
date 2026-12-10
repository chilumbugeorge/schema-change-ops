"""Turn a migration file into an ordered list of steps for one database engine."""

from __future__ import annotations

from dataclasses import dataclass
from enum import StrEnum

from schema_change_ops.domain.models import AlterStrategy, Engine, Migration, checksum_text
from schema_change_ops.sql.idempotency import alter_clause_starts
from schema_change_ops.sql.lint import LintReport, lint_sql
from schema_change_ops.sql.statements import Statement, StatementKind

_SESSION_KINDS = {StatementKind.USE, StatementKind.SET}


class StepAction(StrEnum):
    DIRECT = "direct"
    PT_OSC = "pt-osc"
    INSTANT = "instant"  # only reported after execution, never planned
    INSTANT_OR_PT_OSC = "instant-or-pt-osc"


@dataclass(frozen=True, slots=True)
class Step:
    statement: Statement
    action: StepAction
    schema: str | None

    @property
    def is_session_state(self) -> bool:
        """USE and SET must be replayed when a failed run resumes part-way through a file."""
        return self.statement.kind in _SESSION_KINDS


@dataclass(frozen=True, slots=True)
class MigrationPlan:
    migration: Migration
    checksum: str
    lint: LintReport
    steps: tuple[Step, ...]

    @property
    def command(self) -> str:
        """Summary stored in the changelog ``command`` column, e.g. ``create table alter table``."""
        kinds = [] if self.lint.script is None else self.lint.script.kinds
        return " ".join(kind.value for kind in kinds if kind not in _SESSION_KINDS)

    @property
    def schema(self) -> str:
        schemas = [] if self.lint.script is None else self.lint.script.schemas
        return (schemas[0] if schemas else self.migration.schema) or ""


def _renames_table(statement: Statement) -> bool:
    """pt-online-schema-change cannot rename the table it is rebuilding."""
    words = statement.words
    for i in alter_clause_starts(statement):
        following = words[i + 1] if i + 1 < len(words) else ""
        if words[i] == "RENAME" and following not in {"COLUMN", "INDEX", "KEY"}:
            return True
    return False


def requested_algorithm(statement: Statement) -> str | None:
    """The ``ALGORITHM=...`` value the author wrote into an ALTER TABLE, if any."""
    words = statement.words
    for i in alter_clause_starts(statement):
        if words[i] == "ALGORITHM":
            rest = [w for w in words[i + 1 : i + 3] if w not in {"", "="}]
            return rest[0] if rest else ""
    return None


def _alter_action(statement: Statement, strategy: AlterStrategy) -> StepAction:
    online = (
        statement.kind is StatementKind.ALTER_TABLE
        and statement.alter_spec is not None
        and not _renames_table(statement)
    )
    if not online or strategy is AlterStrategy.DIRECT:
        return StepAction.DIRECT
    if strategy is AlterStrategy.AUTO and requested_algorithm(statement) in {None, "INSTANT"}:
        return StepAction.INSTANT_OR_PT_OSC
    return StepAction.PT_OSC


def build_plan(migration: Migration, engine: Engine, strategy: AlterStrategy) -> MigrationPlan:
    text = migration.read_text()
    report = lint_sql(text, engine, migration.schema)
    steps: list[Step] = []
    current_schema = migration.schema
    for statement in report.script.statements if report.script else ():
        if statement.kind is StatementKind.USE and statement.schema:
            current_schema = statement.schema
        steps.append(
            Step(
                statement=statement,
                action=_alter_action(statement, strategy),
                schema=statement.schema or current_schema,
            )
        )
    return MigrationPlan(migration, checksum_text(text), report, tuple(steps))
