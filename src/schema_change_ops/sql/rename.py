"""Rename schema identifiers when a migration moves between environments.

UAT schemas end in ``_test`` and PROD schemas have no suffix. The Bash tool removed every
``_test`` substring from the file, which also rewrote unrelated column and table names.
Only tokens that name a schema are touched here.
"""

from __future__ import annotations

from sqlglot.tokenizer_core import Token, TokenType

from schema_change_ops.sql.statements import Script


def rename_schema_name(name: str, source_suffix: str, target_suffix: str) -> str | None:
    """Swap the environment suffix of a schema name. None means the name does not fit."""
    if source_suffix:
        if not name.endswith(source_suffix):
            return None
        name = name[: -len(source_suffix)]
    return f"{name}{target_suffix}"


def rename_schemas(
    script: Script, source_suffix: str, target_suffix: str, extra_schemas: tuple[str, ...] = ()
) -> tuple[str, list[str]]:
    """Return the rewritten source and the schema names that were left untouched."""
    known = set(script.schemas) | set(extra_schemas)
    targets: dict[int, Token] = {}
    for statement in script.statements:
        if statement.schema_token is not None:
            targets[statement.schema_token.start] = statement.schema_token
        tokens = statement.tokens
        for i, token in enumerate(tokens[:-1]):
            if tokens[i + 1].token_type is TokenType.DOT and token.text in known:
                targets[token.start] = token

    source = script.source
    skipped: list[str] = []
    for start in sorted(targets, reverse=True):
        token = targets[start]
        renamed = rename_schema_name(token.text, source_suffix, target_suffix)
        if renamed is None:
            if token.text not in skipped:
                skipped.append(token.text)
            continue
        original = source[token.start : token.end + 1]
        replacement = f"`{renamed}`" if original.startswith("`") else renamed
        source = source[: token.start] + replacement + source[token.end + 1 :]
    return source, sorted(skipped)
