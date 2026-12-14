"""Static checks that run before a migration is reviewed, planned or applied."""

from __future__ import annotations

from dataclasses import dataclass, field
from enum import StrEnum

from schema_change_ops.domain.models import Engine
from schema_change_ops.errors import SqlSyntaxError
from schema_change_ops.sql.idempotency import alter_clause_starts, guard_sites
from schema_change_ops.sql.statements import Script, Statement, StatementKind, parse_script

# The tokenizer joins PRIMARY KEY and FOREIGN KEY into single tokens.
_NON_DATA_DROPS = {"INDEX", "KEY", "PRIMARY KEY", "FOREIGN KEY", "CONSTRAINT", "CHECK"}


class Severity(StrEnum):
    ERROR = "error"
    WARNING = "warning"
    INFO = "info"


@dataclass(frozen=True, slots=True)
class Finding:
    code: str
    severity: Severity
    message: str
    statement: int | None = None

    def __str__(self) -> str:
        where = f" (statement {self.statement + 1})" if self.statement is not None else ""
        return f"{self.severity.value.upper()} {self.code}{where}: {self.message}"


@dataclass(slots=True)
class LintReport:
    findings: list[Finding] = field(default_factory=list)
    destructive: list[str] = field(default_factory=list)
    script: Script | None = None

    @property
    def errors(self) -> list[Finding]:
        return [f for f in self.findings if f.severity is Severity.ERROR]

    @property
    def fixable(self) -> bool:
        return any(f.code == "W101" for f in self.findings)


def is_destructive(statement: Statement) -> str | None:
    """Explain why a statement destroys data, or return None."""
    kind = statement.kind
    if kind in {StatementKind.DROP_TABLE, StatementKind.DROP_DATABASE, StatementKind.TRUNCATE}:
        return kind.value
    if kind in {StatementKind.DELETE, StatementKind.UPDATE}:
        if not statement.has_where:
            return f"{kind.value} without WHERE"
        if _always_true_where(statement):
            return f"{kind.value} with an always-true WHERE"
    if kind is StatementKind.ALTER_TABLE:
        words = statement.words
        for i in alter_clause_starts(statement):
            following = words[i + 1] if i + 1 < len(words) else ""
            if words[i] == "DROP" and following not in _NON_DATA_DROPS:
                return (
                    "alter table drop partition"
                    if following == "PARTITION"
                    else ("alter table drop column")
                )
    return None


_ALWAYS_TRUE = (("1",), ("TRUE",), ("1", "=", "1"), ("'1'", "=", "'1'"))


def _always_true_where(statement: Statement) -> bool:
    """``WHERE 1``, ``WHERE TRUE`` or ``WHERE 1=1``, optionally followed by LIMIT/ORDER BY."""
    texts = [token.text.upper() for token in statement.tokens]
    start = texts.index("WHERE") + 1
    rest: list[str] = []
    for text in texts[start:]:
        if text in {"LIMIT", "ORDER"}:
            break
        rest.append(text)
    return tuple(rest) in _ALWAYS_TRUE


def lint_sql(source: str, engine: Engine, expected_schema: str | None = None) -> LintReport:
    report = LintReport()
    try:
        script = parse_script(source)
    except SqlSyntaxError as exc:
        report.findings.append(Finding("E001", Severity.ERROR, str(exc)))
        return report
    report.script = script
    if not script.statements:
        report.findings.append(Finding("E002", Severity.ERROR, "the file contains no SQL"))
        return report

    schemas = script.schemas
    if len(schemas) > 1:
        report.findings.append(
            Finding(
                "E003",
                Severity.ERROR,
                "a migration file must change a single schema, but this one names "
                f"{', '.join(schemas)}; create one file per schema",
            )
        )
    elif expected_schema and schemas and schemas[0] != expected_schema:
        report.findings.append(
            Finding(
                "E004",
                Severity.ERROR,
                f"the file name says schema '{expected_schema}' but the SQL uses '{schemas[0]}'",
            )
        )

    for statement in script.statements:
        _lint_statement(statement, engine, report)
    return report


def _lint_statement(statement: Statement, engine: Engine, report: LintReport) -> None:
    index = statement.index
    if statement.kind is StatementKind.DELIMITER:
        report.findings.append(
            Finding(
                "E005",
                Severity.ERROR,
                "DELIMITER and stored routines are not supported in migration files",
                index,
            )
        )
        return
    for site in guard_sites(statement):
        label = site.clause or statement.kind.value.upper()
        if site.present and not site.usable_on(engine):
            report.findings.append(
                Finding(
                    "E006",
                    Severity.ERROR,
                    f"'{label} {site.guard}' is MariaDB syntax and fails on MySQL",
                    index,
                )
            )
        elif not site.present and site.usable_on(engine):
            report.findings.append(
                Finding(
                    "W101",
                    Severity.WARNING,
                    f"'{label}' has no {site.guard} guard; run lint --fix to add it",
                    index,
                )
            )
        elif not site.present:
            report.findings.append(
                Finding(
                    "I201",
                    Severity.INFO,
                    f"'{label}' cannot be guarded on MySQL; a failed run resumes from the "
                    "statement that failed instead of repeating it",
                    index,
                )
            )
    reason = is_destructive(statement)
    if reason is not None:
        report.destructive.append(f"statement {index + 1}: {reason}")
