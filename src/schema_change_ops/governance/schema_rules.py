"""Syntax and schema-design rules, read from a real parse of each statement.

The statement splitter in ``sql.statements`` only tokenises. Here sqlglot's MySQL parser
reads ``CREATE TABLE``, ``ALTER TABLE`` and DML into a syntax tree, so rules can look at
column types, keys, engines and character sets. sqlglot does not know every MariaDB form
(``ADD INDEX IF NOT EXISTS``, for example), so a parse failure is only treated as a syntax
error for statements it reads reliably; the rest is caught by a keyword check and, in the
end, by running the migration in DEV first.
"""

from __future__ import annotations

import logging
import re
from collections.abc import Iterator

import sqlglot
from sqlglot import exp
from sqlglot.errors import ParseError, TokenError

from schema_change_ops.governance.hits import Hit
from schema_change_ops.governance.settings import GovernanceSettings
from schema_change_ops.sql.statements import Statement, StatementKind

# sqlglot logs a warning whenever it falls back to an opaque command; that is expected here.
logging.getLogger("sqlglot").setLevel(logging.ERROR)

_VERBS = {
    "ALTER", "ANALYZE", "BEGIN", "CALL", "CHECK", "COMMIT", "CREATE", "DEALLOCATE", "DELETE",
    "DELIMITER", "DESC", "DESCRIBE", "DO", "DROP", "EXECUTE", "EXPLAIN", "FLUSH", "GRANT",
    "HANDLER", "INSERT", "INSTALL", "KILL", "LOAD", "LOCK", "OPTIMIZE", "PREPARE", "RENAME",
    "REPAIR", "REPLACE", "REVOKE", "ROLLBACK", "SAVEPOINT", "SELECT", "SET", "SHOW", "START",
    "TRUNCATE", "UNINSTALL", "UNLOCK", "UPDATE", "USE", "WITH",
}  # fmt: skip
_OBJECTS = {
    "AGGREGATE", "ALGORITHM", "DATABASE", "DEFINER", "EVENT", "FULLTEXT", "FUNCTION", "IF",
    "IGNORE", "INDEX", "LOGFILE", "OFFLINE", "ONLINE", "OR", "PROCEDURE", "ROLE", "SCHEMA",
    "SEQUENCE", "SERVER", "SPATIAL", "SQL", "TABLE", "TABLESPACE", "TEMPORARY", "TRIGGER",
    "UNIQUE", "USER", "VIEW",
}  # fmt: skip
# Statement kinds sqlglot parses reliably for both MySQL and MariaDB.
_STRICT_PARSE = {
    StatementKind.CREATE_TABLE,
    StatementKind.INSERT,
    StatementKind.UPDATE,
    StatementKind.DELETE,
}
_FLOATS = {exp.DataType.Type.FLOAT, exp.DataType.Type.DOUBLE}
_SMALL_INTEGERS = {
    exp.DataType.Type.TINYINT,
    exp.DataType.Type.UTINYINT,
    exp.DataType.Type.SMALLINT,
    exp.DataType.Type.USMALLINT,
    exp.DataType.Type.MEDIUMINT,
    exp.DataType.Type.UMEDIUMINT,
}
_SIGNED = {
    exp.DataType.Type.INT,
    exp.DataType.Type.BIGINT,
}
_TIMESTAMPS = {exp.DataType.Type.TIMESTAMP, exp.DataType.Type.TIMESTAMPTZ}
_VARCHARS = {exp.DataType.Type.VARCHAR, exp.DataType.Type.NVARCHAR}
_ENUMS = {exp.DataType.Type.ENUM, exp.DataType.Type.SET}
_STRINGS = {
    exp.DataType.Type.CHAR,
    exp.DataType.Type.NCHAR,
    exp.DataType.Type.VARCHAR,
    exp.DataType.Type.NVARCHAR,
}
# CHAR(36) holds a formatted UUID, CHAR(32) one without dashes.
_UUID_TEXT_LENGTHS = {32, 36}

# MariaDB and MySQL forms sqlglot does not read. They are rewritten to an equivalent it
# does read, only for parsing; the migration itself is never changed.
_SPATIAL = re.compile(
    r"\b(?:POINT|LINESTRING|POLYGON|MULTIPOINT|MULTILINESTRING|MULTIPOLYGON|"
    r"GEOMETRYCOLLECTION|GEOMCOLLECTION)\b(?!\s*\()",
    re.IGNORECASE,
)
_INET = re.compile(r"\bINET[46]\b", re.IGNORECASE)
_PERSISTENT = re.compile(r"\bPERSISTENT\b", re.IGNORECASE)
_COMPRESSED = re.compile(r"(=\s*)?\bCOMPRESSED\b", re.IGNORECASE)


def _parseable(text: str) -> str:
    text = _SPATIAL.sub("GEOMETRY", text)
    text = _INET.sub("VARBINARY(16)", text)
    text = _PERSISTENT.sub("STORED", text)
    return _COMPRESSED.sub(lambda m: m.group(0) if m.group(1) else "", text)


def syntax_hits(statement: Statement) -> list[Hit]:
    """Statements that cannot be valid SQL: unknown keywords, or an unparseable DDL/DML."""
    words = statement.words
    first = words[0] if words else ""
    if first and first not in _VERBS:
        return [Hit("syntax", f"'{first.lower()}' does not start a SQL statement; is it a typo?")]
    if first in {"CREATE", "ALTER", "DROP"} and len(words) > 1 and words[1] not in _OBJECTS:
        return [
            Hit(
                "syntax",
                f"'{first.lower()} {words[1].lower()}' is not a valid statement; is it a typo?",
            )
        ]
    if statement.kind in _STRICT_PARSE:
        try:
            sqlglot.parse_one(_parseable(statement.text), read="mysql")
        except (ParseError, TokenError) as exc:
            reason = str(exc).splitlines()[0]
            return [Hit("syntax", f"the statement does not parse: {reason}")]
    return []


def parse(statement: Statement) -> exp.Expr | None:
    if statement.kind not in {
        StatementKind.CREATE_TABLE,
        StatementKind.CREATE_DATABASE,
        StatementKind.ALTER_TABLE,
        StatementKind.INSERT,
    }:
        return None
    try:
        tree = sqlglot.parse_one(_parseable(statement.text), read="mysql")
    except (ParseError, TokenError):
        return None
    if tree is None or isinstance(tree, exp.Command):
        return None
    return tree


def schema_hits(statement: Statement, governance: GovernanceSettings) -> list[Hit]:
    tree = parse(statement)
    if tree is None:
        return []
    hits: list[Hit] = []
    if isinstance(tree, exp.Insert):
        if not isinstance(tree.this, exp.Schema):
            hits.append(
                Hit(
                    "insert-column-list",
                    "INSERT without a column list breaks when a column is added; name the columns",
                )
            )
        return hits
    naming = re.compile(governance.naming_pattern)
    if isinstance(tree, exp.Create):
        hits += _create(tree, governance, naming)
    elif isinstance(tree, exp.Alter):
        hits += _alter(tree, governance, naming)
    return hits


def _create(tree: exp.Create, governance: GovernanceSettings, naming: re.Pattern[str]) -> list[Hit]:
    hits: list[Hit] = []
    kind = str(tree.args.get("kind") or "").upper()
    properties = tree.args.get("properties")
    props = list(properties.expressions) if properties else []
    hits += _charset_hits(props, governance, "the schema" if kind != "TABLE" else "the table")
    if kind in {"DATABASE", "SCHEMA"}:
        return hits
    if any(isinstance(p, exp.LikeProperty) for p in props) or tree.args.get("expression"):
        return hits  # CREATE TABLE ... LIKE / AS SELECT: the structure is copied
    schema = tree.this
    if not isinstance(schema, exp.Schema):
        return hits
    table = schema.this.name if isinstance(schema.this, exp.Table) else ""
    if table and not naming.fullmatch(table):
        hits.append(Hit("naming", f"table name '{table}' does not match {naming.pattern}"))
    temporary = any(isinstance(p, exp.TemporaryProperty) for p in props)
    for prop in props:
        if isinstance(prop, exp.EngineProperty):
            engine = prop.name
            allowed = governance.allowed_engines
            if engine.lower() not in {e.lower() for e in allowed}:
                hits.append(
                    Hit(
                        "storage-engine",
                        f"ENGINE={engine}; use {' or '.join(allowed)} for transactions, "
                        "crash safety and online schema changes",
                    )
                )
    columns = [c for c in schema.expressions if isinstance(c, exp.ColumnDef)]
    has_primary_key = any(isinstance(c, exp.PrimaryKey) for c in schema.expressions) or any(
        isinstance(k.args.get("kind"), exp.PrimaryKeyColumnConstraint)
        for c in columns
        for k in c.args.get("constraints") or []
    )
    if not has_primary_key and not temporary:
        hits.append(
            Hit(
                "primary-key",
                f"table '{table}' has no PRIMARY KEY; replication, pt-osc and InnoDB "
                "clustering all need one",
            )
        )
    primary = {
        name.name.lower()
        for key in schema.expressions
        if isinstance(key, exp.PrimaryKey)
        for name in key.expressions
        if isinstance(name, exp.Identifier | exp.Column)
    }
    for column in columns:
        hits += _column_hits(column, governance, naming, adding=False)
        if column.name.lower() in primary:
            hits += _uuid_key_hits(column)
    hits += _key_hits(schema.expressions, naming)
    return hits


def _alter(tree: exp.Alter, governance: GovernanceSettings, naming: re.Pattern[str]) -> list[Hit]:
    hits: list[Hit] = []
    actions = tree.args.get("actions") or []
    for action in actions:
        if isinstance(action, exp.ColumnDef):
            hits += _column_hits(action, governance, naming, adding=True)
    hits += _key_hits(actions, naming)
    return hits


def _constraints(column: exp.ColumnDef) -> Iterator[exp.Expression]:
    for constraint in column.args.get("constraints") or []:
        kind = constraint.args.get("kind")
        if kind is not None:
            yield kind


def _column_hits(
    column: exp.ColumnDef,
    governance: GovernanceSettings,
    naming: re.Pattern[str],
    *,
    adding: bool,
) -> list[Hit]:
    hits: list[Hit] = []
    name = column.name
    if name and not naming.fullmatch(name):
        hits.append(Hit("naming", f"column name '{name}' does not match {naming.pattern}"))
    kind = column.args.get("kind")
    dtype = kind.this if isinstance(kind, exp.DataType) else None
    constraints = list(_constraints(column))
    if dtype in _FLOATS:
        hits.append(
            Hit(
                "float-type",
                f"column '{name}' is {dtype.value}, which rounds; use DECIMAL for money and "
                "other exact values",
            )
        )
    if dtype in _TIMESTAMPS:
        hits.append(
            Hit(
                "timestamp-type",
                f"column '{name}' is TIMESTAMP, which ends in 2038; consider DATETIME",
            )
        )
    hits += _standards_hits(column, governance)
    if any(isinstance(c, exp.AutoIncrementColumnConstraint) for c in constraints) and (
        dtype in _SMALL_INTEGERS or dtype in _SIGNED
    ):
        hits.append(
            Hit(
                "auto-increment-type",
                f"AUTO_INCREMENT column '{name}' is {dtype.value if dtype else '?'}; use BIGINT "
                "UNSIGNED (or INT UNSIGNED) so it does not run out",
            )
        )
    for constraint in constraints:
        if isinstance(constraint, exp.CharacterSetColumnConstraint):
            charset = constraint.name
            if charset.lower() not in governance.allowed_charsets:
                hits.append(
                    Hit(
                        "character-set",
                        f"column '{name}' uses CHARACTER SET {charset}; use "
                        f"{' or '.join(governance.allowed_charsets)}",
                    )
                )
    if not any(isinstance(c, exp.CommentColumnConstraint) for c in constraints):
        hits.append(Hit("column-comment", f"column '{name}' has no COMMENT"))
    not_null = any(
        isinstance(c, exp.NotNullColumnConstraint) and not c.args.get("allow_null")
        for c in constraints
    )
    has_default = any(
        isinstance(c, exp.DefaultColumnConstraint | exp.AutoIncrementColumnConstraint)
        for c in constraints
    )
    if adding and not_null and not has_default:
        hits.append(
            Hit(
                "not-null-default",
                f"column '{name}' is added NOT NULL without a DEFAULT; existing rows silently "
                "get 0 or '' — state the DEFAULT you mean",
            )
        )
    return hits


def _standards_hits(column: exp.ColumnDef, governance: GovernanceSettings) -> list[Hit]:
    """Database standards: column widths and types the DBA team steers away from."""
    hits: list[Hit] = []
    name = column.name
    kind = column.args.get("kind")
    dtype = kind.this if isinstance(kind, exp.DataType) else None
    constraints = list(_constraints(column))
    params = kind.expressions if isinstance(kind, exp.DataType) else []
    length = _length(params[0]) if params else None
    if dtype in _VARCHARS and length is not None and length > governance.max_varchar_length:
        hits.append(
            Hit(
                "wide-varchar",
                f"column '{name}' is VARCHAR({length}); above {governance.max_varchar_length} "
                "it needs a 2-byte length, sorts and temporary tables reserve the full width, "
                "and it may not fit in an index; use a narrower VARCHAR or TEXT",
            )
        )
    if dtype in _ENUMS:
        hits.append(
            Hit(
                "enum-type",
                f"column '{name}' is {dtype.value}; changing its values needs an ALTER (only "
                "appending is instant) and it sorts by position, not text; use a lookup table "
                "or a small integer or VARCHAR",
            )
        )
    if any(isinstance(c, exp.PrimaryKeyColumnConstraint) for c in constraints):
        hits += _uuid_key_hits(column)
    if any(isinstance(c, exp.ComputedColumnConstraint) for c in constraints):
        hits.append(
            Hit(
                "generated-column",
                f"column '{name}' is a generated (virtual or stored) column; adding one rebuilds "
                "the table when STORED, its expression is hard to change later, and pt-osc and "
                "replication have edge cases with it",
            )
        )
    if any(isinstance(c, exp.CheckColumnConstraint) for c in constraints):
        hits.append(Hit("check-constraint", _CHECK_MESSAGE))
    return hits


def _key_hits(expressions: list[exp.Expression], naming: re.Pattern[str]) -> list[Hit]:
    hits: list[Hit] = []
    for node in expressions:
        for key in node.find_all(exp.IndexColumnConstraint, exp.UniqueColumnConstraint):
            if isinstance(key.parent, exp.ColumnConstraint):
                continue  # an inline UNIQUE on a column is named after the column
            target = key.this
            if isinstance(target, exp.Schema):  # UNIQUE KEY name (columns)
                target = target.this
            name = target.name if isinstance(target, exp.Identifier) else ""
            if not name:
                hits.append(Hit("naming", "an index has no name; name every index"))
            elif not naming.fullmatch(name):
                hits.append(Hit("naming", f"index name '{name}' does not match {naming.pattern}"))
        if not isinstance(node, exp.ColumnDef) and node.find(exp.CheckColumnConstraint):
            hits.append(Hit("check-constraint", _CHECK_MESSAGE))
        if node.find(exp.ForeignKey) is not None:
            hits.append(
                Hit(
                    "foreign-key",
                    "FOREIGN KEY constraints lock parent rows, complicate pt-osc and block "
                    "some online changes; enforce the relationship in the application if you can",
                )
            )
    return hits


_CHECK_MESSAGE = (
    "CHECK constraints reject writes at the database with errors the application rarely "
    "handles, and MySQL and MariaDB differ in when they apply them; validate in the application"
)


def _length(param: exp.Expression) -> int | None:
    value = param.this if isinstance(param, exp.DataTypeParam) else param
    text = value.name if isinstance(value, exp.Expression) else str(value)
    return int(text) if text.isdigit() else None


def _uuid_key_hits(column: exp.ColumnDef) -> list[Hit]:
    kind = column.args.get("kind")
    if not isinstance(kind, exp.DataType):
        return []
    dtype = kind.this
    length = _length(kind.expressions[0]) if kind.expressions else None
    uuid_default = any(
        isinstance(c, exp.DefaultColumnConstraint) and c.find(exp.Uuid) is not None
        for c in _constraints(column)
    )
    looks_like_uuid = (
        dtype is exp.DataType.Type.UUID
        or (dtype in _STRINGS and length in _UUID_TEXT_LENGTHS)
        or uuid_default
    )
    if not looks_like_uuid:
        return []
    return [
        Hit(
            "uuid-primary-key",
            f"primary key '{column.name}' looks like a UUID; random keys scatter inserts across "
            "the InnoDB clustered index and every secondary index stores the wide key; use "
            "BIGINT UNSIGNED AUTO_INCREMENT and keep the UUID in a UNIQUE column",
        )
    ]


def _charset_hits(
    props: list[exp.Expression], governance: GovernanceSettings, where: str
) -> list[Hit]:
    hits: list[Hit] = []
    for prop in props:
        value = ""
        if isinstance(prop, exp.CharacterSetProperty):
            value = prop.name
        elif isinstance(prop, exp.CollateProperty):
            value = prop.name.split("_", 1)[0]
        if value and value.lower() not in governance.allowed_charsets:
            hits.append(
                Hit(
                    "character-set",
                    f"{where} uses {prop.sql(dialect='mysql')}; use "
                    f"{' or '.join(governance.allowed_charsets)}",
                )
            )
    return hits
