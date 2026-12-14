"""Turn a migration file into an ordered list of steps for one database engine."""

from __future__ import annotations

from dataclasses import dataclass, replace
from enum import StrEnum

from sqlglot.tokenizer_core import TokenType

from schema_change_ops.domain.models import AlterStrategy, Engine, Migration, checksum_text
from schema_change_ops.sql.idempotency import alter_clause_starts
from schema_change_ops.sql.lint import LintReport, lint_sql
from schema_change_ops.sql.statements import Statement, StatementKind, parse_script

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
    # The statement as written, when ``statement`` is a rewrite of it (CREATE INDEX).
    original: Statement | None = None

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


_INDEX_OPTIONS = {"ALGORITHM", "LOCK"}
_NO_ONLINE_INDEX = {"FULLTEXT", "SPATIAL"}


def as_alter_table(statement: Statement) -> Statement | None:
    """``CREATE INDEX`` / ``DROP INDEX`` as the equivalent ``ALTER TABLE``, or None.

    Both forms do the same work in MySQL and MariaDB. Rewriting the index form means one
    code path, one strategy and one set of safety rules for every index change.
    """
    if statement.kind not in {StatementKind.CREATE_INDEX, StatementKind.DROP_INDEX}:
        return None
    if statement.table is None:
        return None
    tokens = statement.tokens
    words = statement.words
    base = tokens[0].start
    index_at = words.index("INDEX")
    on_at = words.index("ON", index_at)

    def source(first: int, last: int) -> str:
        if first > last:
            return ""
        return statement.text[tokens[first].start - base : tokens[last].end - base + 1]

    after_table = on_at + 2 + (2 if statement.schema_token is not None else 0)
    table_ref = source(on_at + 1, after_table - 1)
    if statement.kind is StatementKind.DROP_INDEX:
        clauses = [f"DROP INDEX {source(index_at + 1, on_at - 1)}"]
        trailing_from = after_table
    else:
        modifiers = source(1, index_at - 1)
        head = f"ADD {modifiers} INDEX" if modifiers else "ADD INDEX"
        name_part = source(index_at + 1, on_at - 1)
        depth, end = 0, len(tokens)
        for i in range(after_table, len(tokens)):
            kind = tokens[i].token_type
            if kind is TokenType.L_PAREN:
                depth += 1
            elif kind is TokenType.R_PAREN:
                depth -= 1
            elif depth == 0 and words[i] in _INDEX_OPTIONS:
                end = i
                break
        clauses = [f"{head} {name_part} {source(after_table, end - 1)}".rstrip()]
        trailing_from = end
    options = _option_clauses(statement, trailing_from)
    text = f"ALTER TABLE {table_ref} " + ", ".join(clauses + options)
    rewritten = parse_script(text).statements[0]
    return replace(rewritten, index=statement.index)


def _option_clauses(statement: Statement, start: int) -> list[str]:
    """``ALGORITHM=x`` and ``LOCK=y`` written after an index statement, as ALTER clauses."""
    words = [w for w in statement.words[start:] if w not in {"", "="}]
    clauses = []
    for i, value in enumerate(words[:-1]):
        if value in _INDEX_OPTIONS:
            clauses.append(f"{value}={words[i + 1]}")
    return clauses


def requested_lock(statement: Statement) -> str | None:
    words = statement.words
    for i in alter_clause_starts(statement):
        if words[i] == "LOCK":
            rest = [w for w in words[i + 1 : i + 3] if w not in {"", "="}]
            return rest[0] if rest else ""
    return None


def is_index_only(statement: Statement) -> bool:
    """An ALTER TABLE that only adds or drops secondary indexes."""
    if statement.kind is not StatementKind.ALTER_TABLE:
        return False
    words = statement.words
    starts = alter_clause_starts(statement)
    changes = 0
    for i in starts:
        verb = words[i]
        following = list(words[i + 1 : i + 3])
        if verb in _INDEX_OPTIONS:
            continue
        if (
            verb == "ADD"
            and (
                following[:1] in (["INDEX"], ["KEY"])
                or (following[:1] in (["UNIQUE"], ["FULLTEXT"], ["SPATIAL"]))
            )
        ) or (verb == "DROP" and following[:1] in (["INDEX"], ["KEY"])):
            changes += 1
        else:
            return False
    return changes > 0


def online_index_sql(statement: Statement, original: Statement) -> str:
    """A direct index change that fails fast instead of silently blocking writes."""
    if any(word in _NO_ONLINE_INDEX for word in original.words):
        return statement.text
    extra = []
    if requested_algorithm(statement) is None:
        extra.append("ALGORITHM=INPLACE")
    if requested_lock(statement) is None:
        extra.append("LOCK=NONE")
    return ", ".join([statement.text, *extra])


def pt_osc_spec(statement: Statement) -> str:
    """The ALTER specification for pt-osc, without ALGORITHM/LOCK clauses it cannot honour."""
    spec = statement.alter_spec or ""
    starts = alter_clause_starts(statement)
    if not starts:
        return spec
    tokens = statement.tokens
    words = statement.words
    base = tokens[0].start
    kept = []
    for position, first in enumerate(starts):
        last = starts[position + 1] - 2 if position + 1 < len(starts) else len(tokens) - 1
        if words[first] in _INDEX_OPTIONS:
            continue
        kept.append(statement.text[tokens[first].start - base : tokens[last].end - base + 1])
    return ", ".join(kept) if kept else spec


def build_plan(migration: Migration, engine: Engine, strategy: AlterStrategy) -> MigrationPlan:
    text = migration.read_text()
    report = lint_sql(text, engine, migration.schema)
    steps: list[Step] = []
    current_schema = migration.schema
    for statement in report.script.statements if report.script else ():
        if statement.kind is StatementKind.USE and statement.schema:
            current_schema = statement.schema
        rewritten = as_alter_table(statement)
        steps.append(
            Step(
                statement=rewritten or statement,
                action=_alter_action(rewritten or statement, strategy),
                schema=statement.schema or current_schema,
                original=statement if rewritten is not None else None,
            )
        )
    return MigrationPlan(migration, checksum_text(text), report, tuple(steps))
