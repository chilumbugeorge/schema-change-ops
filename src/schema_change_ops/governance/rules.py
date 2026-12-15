"""The rule catalogue and the checks that read a migration file.

Each rule is defined once, with a severity per environment. ``governance.policy`` runs
the same rules for ``lint``, for the pull request check and again right before ``apply``.
"""

from __future__ import annotations

from collections.abc import Mapping
from dataclasses import dataclass, field

from sqlglot.tokenizer_core import Token, TokenType

from schema_change_ops.domain.models import Environment
from schema_change_ops.governance.hits import Hit
from schema_change_ops.governance.schema_rules import schema_hits, syntax_hits
from schema_change_ops.governance.settings import GovernanceSettings, Level
from schema_change_ops.sql.idempotency import alter_clause_starts
from schema_change_ops.sql.lint import is_destructive
from schema_change_ops.sql.statements import Statement, StatementKind, word

ALLOW_DESTRUCTIVE = "--allow-destructive"


@dataclass(frozen=True, slots=True)
class Rule:
    id: str
    summary: str
    default: Level
    per_environment: Mapping[Environment, Level] = field(default_factory=dict)
    # A flag of `apply` that accepts the risk for one run. Such a rule never fails lint or
    # CI on its own: it only makes sure nobody applies the change by accident.
    waived_by: str | None = None

    def level(self, env: Environment) -> Level:
        return self.per_environment.get(env, self.default)


_STRICT_ABOVE_DEV = {Environment.DEV: Level.WARNING}

RULES: dict[str, Rule] = {
    rule.id: rule
    for rule in (
        Rule("set-global", "SET GLOBAL / PERSIST changes the whole server", Level.ERROR),
        Rule(
            "binlog-disabled",
            "sql_log_bin is changed; replicas would silently miss changes",
            Level.ERROR,
        ),
        Rule(
            "session-variable",
            "SET changes a session variable outside allowed_session_variables",
            Level.WARNING,
        ),
        Rule(
            "literal-password",
            "a plaintext password is committed to the repository",
            Level.ERROR,
        ),
        Rule(
            "account-change",
            "users, roles or privileges change; a DBA should review it",
            Level.WARNING,
        ),
        Rule(
            "destructive",
            "data or objects are removed or renamed",
            Level.ERROR,
            waived_by=ALLOW_DESTRUCTIVE,
        ),
        Rule(
            "unclassified-statement",
            "a statement the tool does not recognise, outside allowed_other_statements",
            Level.ERROR,
            _STRICT_ABOVE_DEV,
        ),
        Rule(
            "blocking-alter",
            "ALGORITHM=COPY or LOCK=SHARED/EXCLUSIVE blocks writes for the whole ALTER",
            Level.ERROR,
            _STRICT_ABOVE_DEV,
        ),
        Rule(
            "column-type-change",
            "MODIFY/CHANGE COLUMN rebuilds the table and can truncate data",
            Level.WARNING,
        ),
        Rule(
            "syntax", "the statement is not valid SQL (a typo, or it does not parse)", Level.ERROR
        ),
        Rule("primary-key", "a new table has no PRIMARY KEY", Level.ERROR),
        Rule("storage-engine", "a table uses an engine outside allowed_engines", Level.ERROR),
        Rule(
            "character-set",
            "a schema, table or column uses a charset outside allowed_charsets",
            Level.ERROR,
            _STRICT_ABOVE_DEV,
        ),
        Rule("naming", "a table, column or index name breaks naming_pattern", Level.WARNING),
        Rule("float-type", "FLOAT/DOUBLE columns round; use DECIMAL for money", Level.WARNING),
        Rule("timestamp-type", "TIMESTAMP columns end in 2038", Level.INFO),
        Rule(
            "auto-increment-type",
            "AUTO_INCREMENT on a signed or small integer can run out",
            Level.WARNING,
        ),
        Rule("foreign-key", "FOREIGN KEY constraints complicate online changes", Level.WARNING),
        Rule(
            "check-constraint",
            "CHECK constraints reject writes at the database; validate in the application",
            Level.WARNING,
        ),
        Rule("wide-varchar", "a VARCHAR is wider than max_varchar_length", Level.WARNING),
        Rule("enum-type", "ENUM/SET columns need an ALTER to change their values", Level.WARNING),
        Rule(
            "uuid-primary-key",
            "a UUID primary key fragments InnoDB and widens every index",
            Level.WARNING,
        ),
        Rule(
            "generated-column",
            "generated (virtual or stored) columns are hard to change and to copy online",
            Level.WARNING,
        ),
        Rule(
            "stored-program",
            "a trigger, function, procedure or event hides logic in the database and clashes "
            "with pt-osc triggers",
            Level.ERROR,
            _STRICT_ABOVE_DEV,
        ),
        Rule(
            "view", "a view is created or changed; check its DEFINER and ALGORITHM", Level.WARNING
        ),
        Rule("column-comment", "a new column has no COMMENT", Level.OFF),
        Rule(
            "not-null-default",
            "a column is added NOT NULL without an explicit DEFAULT",
            Level.WARNING,
        ),
        Rule(
            "insert-column-list",
            "INSERT without a column list breaks when columns change",
            Level.WARNING,
        ),
        Rule(
            "alter-strategy",
            "the chosen ALTER strategy is not allowed in this environment",
            Level.ERROR,
        ),
        Rule(
            "clean-checkout",
            "apply must run from a clean checkout of the release branch",
            Level.ERROR,
        ),
    )
}

STATEMENT_RULES = (
    "syntax",
    "set-global",
    "binlog-disabled",
    "session-variable",
    "literal-password",
    "account-change",
    "destructive",
    "unclassified-statement",
    "blocking-alter",
    "column-type-change",
    "primary-key",
    "storage-engine",
    "character-set",
    "naming",
    "float-type",
    "timestamp-type",
    "auto-increment-type",
    "foreign-key",
    "check-constraint",
    "wide-varchar",
    "enum-type",
    "uuid-primary-key",
    "generated-column",
    "stored-program",
    "view",
    "column-comment",
    "not-null-default",
    "insert-column-list",
)

_GLOBAL_SCOPES = {"GLOBAL", "PERSIST", "PERSIST_ONLY"}
_SESSION_SCOPES = {"SESSION", "LOCAL"}
_SET_EXEMPT = {"NAMES", "CHARACTER", "CHARSET", "TRANSACTION", "ROLE"}
_ACCOUNT_OBJECTS = {"USER", "ROLE"}


def check_statement(statement: Statement, governance: GovernanceSettings) -> list[Hit]:
    """Every rule this one statement breaks, before severities are applied."""
    syntax = syntax_hits(statement)
    if syntax:
        return syntax  # nothing else can be judged about a statement that is not SQL
    hits: list[Hit] = schema_hits(statement, governance)
    if statement.kind is StatementKind.SET:
        hits += _check_set(statement, governance)
    if _is_account_change(statement):
        hits.append(Hit("account-change", _first_words(statement, 3)))
    if _has_literal_password(statement):
        hits.append(
            Hit(
                "literal-password",
                "use a password hash (IDENTIFIED BY PASSWORD '*...' or IDENTIFIED WITH ... AS "
                "'...') or set the password outside the migration",
            )
        )
    reason = destructive_reason(statement)
    if reason is not None:
        hits.append(Hit("destructive", reason))
    program = database_object(statement)
    if program == "VIEW":
        hits.append(
            Hit(
                "view",
                f"'{_first_words(statement, 3)}': views run as their DEFINER, can fall back to "
                "slow temporary tables and break silently when a table changes",
            )
        )
    elif program is not None:
        hits.append(
            Hit(
                "stored-program",
                f"CREATE/ALTER {program}: logic in the database is hard to test, version and "
                "debug; triggers clash with the triggers pt-online-schema-change creates",
            )
        )
    elif statement.kind is StatementKind.OTHER and not _allowed_other(statement, governance):
        hits.append(
            Hit(
                "unclassified-statement",
                f"'{_first_words(statement, 3)}' is not a recognised migration statement; "
                "add its prefix to governance.allowed_other_statements if it is intended",
            )
        )
    hits += [Hit("blocking-alter", m) for m in _blocking_options(statement)]
    if statement.kind is StatementKind.ALTER_TABLE:
        words = statement.words
        for i in alter_clause_starts(statement):
            if words[i] in {"MODIFY", "CHANGE"}:
                hits.append(
                    Hit(
                        "column-type-change",
                        f"{words[i]} COLUMN rebuilds the table; check the new type does not "
                        "narrow existing data",
                    )
                )
                break
    return hits


def destructive_reason(statement: Statement) -> str | None:
    """``lint.is_destructive``, plus account and rename changes that lose access or names."""
    reason = is_destructive(statement)
    if reason is not None:
        return reason
    words = statement.words
    first = words[0] if words else ""
    second = words[1] if len(words) > 1 else ""
    if first == "DROP" and second in _ACCOUNT_OBJECTS:
        return f"drop {second.lower()}"
    if first == "REVOKE":
        return "revoke"
    if statement.kind is StatementKind.RENAME_TABLE:
        return "rename table"
    if statement.kind is StatementKind.ALTER_TABLE:
        for i in alter_clause_starts(statement):
            following = words[i + 1] if i + 1 < len(words) else ""
            if words[i] == "RENAME" and following not in {"COLUMN", "INDEX", "KEY"}:
                return "alter table rename"
    return None


def _assignments(tokens: tuple[Token, ...]) -> list[list[Token]]:
    """The comma-separated assignments of a SET statement, without the SET keyword."""
    parts: list[list[Token]] = [[]]
    depth = 0
    for token in tokens[1:]:
        if token.token_type is TokenType.L_PAREN:
            depth += 1
        elif token.token_type is TokenType.R_PAREN:
            depth -= 1
        if token.token_type is TokenType.COMMA and depth == 0:
            parts.append([])
        else:
            parts[-1].append(token)
    return [part for part in parts if part]


def _check_set(statement: Statement, governance: GovernanceSettings) -> list[Hit]:
    hits: list[Hit] = []
    scope = "session"
    for part in _assignments(statement.tokens):
        tokens = list(part)
        head = word(tokens[0])
        if head in _SET_EXEMPT or head in {"PASSWORD", "DEFAULT"}:
            continue
        if head in _GLOBAL_SCOPES:
            scope, tokens = "global", tokens[1:]
        elif head in _SESSION_SCOPES:
            scope, tokens = "session", tokens[1:]
        if tokens and tokens[0].token_type is TokenType.PARAMETER:
            continue  # a user variable such as @x
        if tokens and tokens[0].token_type is TokenType.SESSION_PARAMETER:
            tokens = tokens[1:]
            if len(tokens) > 1 and tokens[1].token_type is TokenType.DOT:
                prefix = tokens[0].text.upper()
                scope = "global" if prefix in _GLOBAL_SCOPES else "session"
                tokens = tokens[2:]
        if not tokens or word(tokens[0]) in _SET_EXEMPT:
            continue
        name = tokens[0].text.lower()
        if scope == "global":
            hits.append(Hit("set-global", f"SET GLOBAL {name}"))
        elif name == "sql_log_bin":
            hits.append(Hit("binlog-disabled", "SET sql_log_bin"))
        elif name not in governance.allowed_session_variables:
            hits.append(Hit("session-variable", f"SET {name}"))
    return hits


def _is_account_change(statement: Statement) -> bool:
    words = statement.words
    first = words[0] if words else ""
    second = words[1] if len(words) > 1 else ""
    if first in {"GRANT", "REVOKE"}:
        return True
    if first in {"CREATE", "ALTER", "DROP", "RENAME"} and second in _ACCOUNT_OBJECTS:
        return True
    return first == "SET" and second in {"PASSWORD", "DEFAULT"}


def _has_literal_password(statement: Statement) -> bool:
    """A quoted string after ``IDENTIFIED [WITH plugin] BY`` or inside ``PASSWORD(...)``."""
    tokens = statement.tokens
    words = statement.words
    for i, token in enumerate(tokens):
        if token.token_type is not TokenType.STRING or i == 0:
            continue
        before = words[i - 1]
        if before == "BY" and "IDENTIFIED" in words[:i]:
            return True
        if before == "(" and i > 1 and words[i - 2] == "PASSWORD":
            return True
        if words[0] == "SET" and len(words) > 1 and words[1] == "PASSWORD" and before == "=":
            return True
    return False


_PROGRAMS = {"VIEW", "TRIGGER", "FUNCTION", "PROCEDURE", "EVENT"}
_PROGRAM_PREFIX = {"OR", "REPLACE", "ALGORITHM", "DEFINER", "SQL", "SECURITY", "AGGREGATE", "IF"}


def database_object(statement: Statement) -> str | None:
    """VIEW, TRIGGER, FUNCTION, PROCEDURE or EVENT for a CREATE or ALTER of one, else None."""
    words = statement.words
    if len(words) < 2 or words[0] not in {"CREATE", "ALTER"}:
        return None
    if words[1] not in _PROGRAMS | _PROGRAM_PREFIX:
        return None
    for current in words[1:]:
        if current in _PROGRAMS:
            return current
        if current in {"TABLE", "INDEX", "DATABASE", "SCHEMA", "USER", "ROLE", "AS", "ON"}:
            return None
    return None


def _allowed_other(statement: Statement, governance: GovernanceSettings) -> bool:
    text = " ".join(statement.text.upper().split())
    return any(
        text == prefix or text.startswith(f"{prefix} ")
        for prefix in governance.allowed_other_statements
    )


def _blocking_options(statement: Statement) -> list[str]:
    if statement.kind not in {
        StatementKind.ALTER_TABLE,
        StatementKind.CREATE_INDEX,
        StatementKind.DROP_INDEX,
    }:
        return []
    found = []
    words = [w for w in statement.words if w not in {"", "="}]
    for i, value in enumerate(words[:-1]):
        option = words[i + 1]
        if value == "ALGORITHM" and option == "COPY":
            found.append("ALGORITHM=COPY")
        if value == "LOCK" and option in {"SHARED", "EXCLUSIVE"}:
            found.append(f"LOCK={option}")
    return found


def _first_words(statement: Statement, count: int) -> str:
    return " ".join(statement.text.split()[:count])
