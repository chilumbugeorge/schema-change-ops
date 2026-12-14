"""Split a migration file into classified statements.

Only the tokenizer of sqlglot is used. Tokenising is robust against comments, quoted
identifiers and semicolons inside string literals, which is everything the original
line-by-line ``grep`` approach got wrong, while not requiring the full MySQL and MariaDB
grammars to parse.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import StrEnum

from sqlglot.dialects.mysql import MySQL
from sqlglot.errors import TokenError
from sqlglot.tokenizer_core import Token, TokenType

from schema_change_ops.errors import SqlSyntaxError

_QUOTED = {TokenType.IDENTIFIER, TokenType.STRING}
_INDEX_MODIFIERS = {"UNIQUE", "FULLTEXT", "SPATIAL"}


class StatementKind(StrEnum):
    USE = "use"
    SET = "set"
    CREATE_DATABASE = "create database"
    DROP_DATABASE = "drop database"
    CREATE_TABLE = "create table"
    ALTER_TABLE = "alter table"
    DROP_TABLE = "drop table"
    RENAME_TABLE = "rename table"
    TRUNCATE = "truncate table"
    CREATE_INDEX = "create index"
    DROP_INDEX = "drop index"
    INSERT = "insert"
    UPDATE = "update"
    DELETE = "delete"
    CREATE_USER = "create user"
    GRANT = "grant"
    DELIMITER = "delimiter"
    OTHER = "other"


@dataclass(frozen=True, slots=True)
class Statement:
    """One statement. Token offsets index into the script's source text."""

    index: int
    text: str
    kind: StatementKind
    tokens: tuple[Token, ...]
    schema_token: Token | None = None
    table: str | None = None
    alter_spec: str | None = None
    spec_index: int | None = None

    @property
    def schema(self) -> str | None:
        return self.schema_token.text if self.schema_token is not None else None

    @property
    def words(self) -> tuple[str, ...]:
        return tuple(word(token) for token in self.tokens)

    @property
    def has_where(self) -> bool:
        return "WHERE" in self.words

    @property
    def summary(self) -> str:
        collapsed = " ".join(self.text.split())
        return collapsed if len(collapsed) <= 120 else f"{collapsed[:117]}..."


@dataclass(frozen=True, slots=True)
class Script:
    source: str
    statements: tuple[Statement, ...]

    @property
    def schemas(self) -> list[str]:
        """Distinct schemas the script names, in order of first appearance."""
        return list(dict.fromkeys(s.schema for s in self.statements if s.schema))

    @property
    def kinds(self) -> list[StatementKind]:
        return list(dict.fromkeys(s.kind for s in self.statements))


def word(token: Token) -> str:
    """Upper-cased keyword text, or an empty string for quoted identifiers and literals."""
    return "" if token.token_type in _QUOTED else token.text.upper()


def parse_script(source: str) -> Script:
    try:
        tokens = MySQL().tokenize(source)
    except TokenError as exc:
        raise SqlSyntaxError(f"cannot read SQL: {exc}") from exc
    statements: list[Statement] = []
    current: list[Token] = []
    for token in tokens:
        if token.token_type is TokenType.SEMICOLON:
            if current:
                statements.append(_classify(len(statements), source, current))
                current = []
        else:
            current.append(token)
    if current:
        statements.append(_classify(len(statements), source, current))
    return Script(source=source, statements=tuple(statements))


def _skip_if_exists(words: list[str], index: int) -> int:
    """Step over ``IF EXISTS`` or ``IF NOT EXISTS`` starting at ``index``."""
    if index < len(words) and words[index] == "IF":
        index += 1
        if index < len(words) and words[index] == "NOT":
            index += 1
        if index < len(words) and words[index] == "EXISTS":
            index += 1
    return index


def _qualified_name(tokens: list[Token], index: int) -> tuple[Token | None, str | None, int]:
    """Read ``[schema.]name`` at ``index``. Returns (schema token, name, next index)."""
    if index >= len(tokens):
        return None, None, index
    if index + 2 < len(tokens) and tokens[index + 1].token_type is TokenType.DOT:
        return tokens[index], tokens[index + 2].text, index + 3
    return None, tokens[index].text, index + 1


def _classify(index: int, source: str, tokens: list[Token]) -> Statement:  # noqa: PLR0911, PLR0912
    words = [word(token) for token in tokens]
    text = source[tokens[0].start : tokens[-1].end + 1]
    first = words[0]
    second = words[1] if len(words) > 1 else ""

    def make(
        kind: StatementKind,
        schema_token: Token | None = None,
        table: str | None = None,
        alter_spec: str | None = None,
        spec_index: int | None = None,
    ) -> Statement:
        return Statement(
            index, text, kind, tuple(tokens), schema_token, table, alter_spec, spec_index
        )

    if first == "DELIMITER":
        return make(StatementKind.DELIMITER)
    if first == "USE":
        return make(StatementKind.USE, tokens[1] if len(tokens) > 1 else None)
    if first == "SET":
        return make(StatementKind.SET)
    if first in {"CREATE", "DROP"} and second in {"DATABASE", "SCHEMA"}:
        name_at = _skip_if_exists(words, 2)
        kind = StatementKind.CREATE_DATABASE if first == "CREATE" else StatementKind.DROP_DATABASE
        return make(kind, tokens[name_at] if name_at < len(tokens) else None)
    if first in {"CREATE", "DROP"}:
        position = 2 if second == "TEMPORARY" else 1
        if position < len(words) and words[position] == "TABLE":
            schema_token, table, _ = _qualified_name(tokens, _skip_if_exists(words, position + 1))
            kind = StatementKind.CREATE_TABLE if first == "CREATE" else StatementKind.DROP_TABLE
            return make(kind, schema_token, table)
        if first == "CREATE" and second == "USER":
            return make(StatementKind.CREATE_USER)
        index_at = 2 if second in _INDEX_MODIFIERS else 1
        if index_at < len(words) and words[index_at] == "INDEX":
            kind = StatementKind.CREATE_INDEX if first == "CREATE" else StatementKind.DROP_INDEX
            on_at = next((i for i in range(index_at + 1, len(words)) if words[i] == "ON"), None)
            if on_at is None:
                return make(kind)
            schema_token, table, _ = _qualified_name(tokens, on_at + 1)
            return make(kind, schema_token, table)
        return make(StatementKind.OTHER)
    if first == "ALTER" and second == "TABLE":
        schema_token, table, spec_at = _qualified_name(tokens, _skip_if_exists(words, 2))
        if spec_at < len(tokens):
            spec = source[tokens[spec_at].start : tokens[-1].end + 1]
            return make(StatementKind.ALTER_TABLE, schema_token, table, spec, spec_at)
        return make(StatementKind.ALTER_TABLE, schema_token, table)
    if first == "RENAME" and text.upper().split()[1:2] == ["TABLE"]:
        # The tokenizer hands back the remainder of a RENAME statement as one opaque token.
        return make(StatementKind.RENAME_TABLE)
    if first == "TRUNCATE":
        return make(StatementKind.TRUNCATE)
    if first in {"INSERT", "REPLACE"}:
        return make(StatementKind.INSERT)
    if first == "UPDATE":
        return make(StatementKind.UPDATE)
    if first == "DELETE":
        return make(StatementKind.DELETE)
    if first in {"GRANT", "REVOKE"}:
        return make(StatementKind.GRANT)
    return make(StatementKind.OTHER)
