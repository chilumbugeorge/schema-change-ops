"""Find and insert ``IF EXISTS`` / ``IF NOT EXISTS`` guards.

The Bash tool rewrote files with a global search and replace, skipped the whole file when
one statement was already guarded, and emitted MariaDB-only syntax for every server. Here
each statement is examined on its own, and guards that MySQL does not understand are only
written for MariaDB.
"""

from __future__ import annotations

from dataclasses import dataclass

from sqlglot.tokenizer_core import TokenType

from schema_change_ops.domain.models import Engine
from schema_change_ops.sql.statements import Script, Statement, StatementKind

_IF_NOT_EXISTS = "IF NOT EXISTS"
_IF_EXISTS = "IF EXISTS"
_INDEX_MODIFIERS = {"UNIQUE", "FULLTEXT", "SPATIAL"}
_COLUMN_CLAUSES = {
    "ADD": _IF_NOT_EXISTS,
    "DROP": _IF_EXISTS,
    "MODIFY": _IF_EXISTS,
    "CHANGE": _IF_EXISTS,
}


@dataclass(frozen=True, slots=True)
class GuardSite:
    """A place where a guard belongs, directly after the token at ``token_index``."""

    statement: Statement
    token_index: int
    guard: str
    clause: str
    mariadb_only: bool

    @property
    def present(self) -> bool:
        words = self.statement.words
        return self.token_index + 1 < len(words) and words[self.token_index + 1] == "IF"

    def usable_on(self, engine: Engine) -> bool:
        return engine is Engine.MARIADB or not self.mariadb_only


def guard_sites(statement: Statement) -> list[GuardSite]:
    words = statement.words
    kind = statement.kind

    def site(token_index: int, guard: str, *, mariadb_only: bool) -> GuardSite:
        clause = " ".join(words[: token_index + 1]) if kind is not StatementKind.ALTER_TABLE else ""
        return GuardSite(statement, token_index, guard, clause, mariadb_only)

    if kind in {StatementKind.CREATE_DATABASE, StatementKind.DROP_DATABASE}:
        guard = _IF_NOT_EXISTS if kind is StatementKind.CREATE_DATABASE else _IF_EXISTS
        return [site(1, guard, mariadb_only=False)]
    if kind in {StatementKind.CREATE_TABLE, StatementKind.DROP_TABLE}:
        guard = _IF_NOT_EXISTS if kind is StatementKind.CREATE_TABLE else _IF_EXISTS
        return [site(words.index("TABLE"), guard, mariadb_only=False)]
    if kind in {StatementKind.CREATE_INDEX, StatementKind.DROP_INDEX}:
        guard = _IF_NOT_EXISTS if kind is StatementKind.CREATE_INDEX else _IF_EXISTS
        return [site(words.index("INDEX"), guard, mariadb_only=True)]
    if kind is StatementKind.ALTER_TABLE:
        sites = []
        for i in alter_clause_starts(statement):
            found = _clause_guard(words, i)
            if found is not None:
                at, guard = found
                clause = " ".join(words[i : at + 1])
                sites.append(GuardSite(statement, at, guard, clause, mariadb_only=True))
        return sites
    return []


def alter_clause_starts(statement: Statement) -> list[int]:
    """Token indexes where each top-level clause of an ALTER TABLE specification begins."""
    if statement.spec_index is None:
        return []
    tokens = statement.tokens
    starts: list[int] = []
    depth = 0
    clause_start = True
    for i in range(statement.spec_index, len(tokens)):
        token_type = tokens[i].token_type
        if token_type is TokenType.COMMA and depth == 0:
            clause_start = True
            continue
        if clause_start and depth == 0:
            starts.append(i)
        clause_start = False
        if token_type is TokenType.L_PAREN:
            depth += 1
        elif token_type is TokenType.R_PAREN:
            depth -= 1
    return starts


def _clause_guard(words: tuple[str, ...], i: int) -> tuple[int, str] | None:
    verb = words[i]
    following = words[i + 1] if i + 1 < len(words) else ""
    if verb in _COLUMN_CLAUSES and following == "COLUMN":
        return i + 1, _COLUMN_CLAUSES[verb]
    if verb == "DROP" and following in {"INDEX", "KEY"}:
        return i + 1, _IF_EXISTS
    if verb == "ADD":
        at = i + 2 if following in _INDEX_MODIFIERS else i + 1
        if at < len(words) and words[at] in {"INDEX", "KEY"}:
            return at, _IF_NOT_EXISTS
    return None


def make_idempotent(script: Script, engine: Engine) -> str:
    """Return the script source with every guard the engine supports inserted."""
    insertions: list[tuple[int, str]] = []
    for statement in script.statements:
        for site in guard_sites(statement):
            if not site.present and site.usable_on(engine):
                offset = statement.tokens[site.token_index].end + 1
                insertions.append((offset, f" {site.guard}"))
    source = script.source
    for offset, text in sorted(insertions, reverse=True):
        source = source[:offset] + text + source[offset:]
    return source
