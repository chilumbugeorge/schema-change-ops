"""The reviewer-facing summary of migration files, as plain text or a pull request comment."""

from __future__ import annotations

import html
import re
from dataclasses import dataclass, field
from pathlib import Path

from schema_change_ops.domain.models import Environment, Migration
from schema_change_ops.errors import InvalidInputError, SchemaOpsError
from schema_change_ops.governance.policy import script_findings
from schema_change_ops.governance.settings import Level
from schema_change_ops.service import Workspace
from schema_change_ops.sql.lint import Severity, lint_sql
from schema_change_ops.sql.statements import StatementKind
from schema_change_ops.store.promotion import promotion_problems

# Marks the comment CI keeps up to date, so each push edits it instead of adding another.
COMMENT_MARKER = "<!-- schema-migrate-summary -->"
# GitHub refuses comments over 65,536 characters; long SQL is cut well before that.
_MAX_SQL_CHARS = 6000
_MAX_COMMENT_CHARS = 60000


@dataclass(slots=True)
class MigrationSummary:
    migration: Migration
    path: str
    creates_schema: bool = False
    errors: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    destructive: list[str] = field(default_factory=list)

    @property
    def environment(self) -> str:
        return self.migration.environment.value

    @property
    def schema(self) -> str:
        return self.migration.schema or "?"


def locate(workspace: Workspace, path: str | Path) -> Migration:
    """The migration at ``path``, which must be ``migrations/<env>/<target>/<ticket>/<file>``."""
    candidate = Path(path)
    absolute = candidate if candidate.is_absolute() else workspace.root / candidate
    try:
        parts = absolute.resolve().relative_to(workspace.store.root.resolve()).parts
    except ValueError:
        raise InvalidInputError(f"{path} is not inside the migrations folder") from None
    if len(parts) != 4 or not parts[3].endswith(".sql"):
        raise InvalidInputError(f"{path} is not migrations/<env>/<cluster>/<ticket>/<file>.sql")
    try:
        env = Environment(parts[0])
    except ValueError:
        raise InvalidInputError(f"{path}: '{parts[0]}' is not an environment") from None
    if not absolute.is_file():
        raise InvalidInputError(f"{path} does not exist")
    return Migration(env, parts[1], parts[2], absolute)


def summarize(workspace: Workspace, migration: Migration) -> MigrationSummary:
    summary = MigrationSummary(migration, str(migration.path.relative_to(workspace.root)))
    summary.errors += promotion_problems(
        workspace.store, workspace.settings, migration.environment, [migration]
    )
    try:
        engine = workspace.target_engine(migration.target)
    except SchemaOpsError as exc:
        summary.errors.append(str(exc))
        return summary
    report = lint_sql(migration.read_text(), engine, migration.schema)
    summary.errors += [str(f) for f in report.findings if f.severity is Severity.ERROR]
    summary.warnings += [str(f) for f in report.findings if f.severity is Severity.WARNING]
    for finding in script_findings(
        report.script, migration.environment, workspace.settings.governance
    ):
        if finding.blocks_review:
            summary.errors.append(str(finding))
        elif finding.rule == "destructive" and finding.level is Level.ERROR:
            where = f"statement {finding.statement + 1}: " if finding.statement is not None else ""
            summary.destructive.append(f"{where}{finding.message}")
        elif finding.level is not Level.INFO:
            summary.warnings.append(str(finding))
    if report.script is not None:
        summary.creates_schema = StatementKind.CREATE_DATABASE in report.script.kinds
    return summary


def to_text(summary: MigrationSummary, ticket_label: str) -> str:
    migration = summary.migration
    return "\n".join(
        [
            f"Environment: {summary.environment}",
            f"DB Cluster: {migration.target}",
            f"DB Schema : {summary.schema}"
            + (" (created by this migration)" if summary.creates_schema else ""),
            f"{ticket_label} : {migration.ticket}",
            f"Migration file: {migration.filename}",
            f"Path: {summary.path}",
        ]
    )


def _cell(value: str) -> str:
    return value.replace("|", "\\|").replace("\n", " ")


def _fenced(text: str) -> str:
    longest = max((len(run) for run in re.findall(r"`+", text)), default=0)
    fence = "`" * max(3, longest + 1)
    return f"{fence}sql\n{text.rstrip()}\n{fence}"


def to_markdown(summaries: list[MigrationSummary], ticket_label: str) -> str:
    """One pull request comment describing every migration file the change adds or edits."""
    lines = [
        COMMENT_MARKER,
        "### Schema migrations in this change",
        "",
        f"| Environment | DB cluster | DB schema | {ticket_label} | Migration file | Checks |",
        "|---|---|---|---|---|---|",
    ]
    for s in summaries:
        schema = f"`{_cell(s.schema)}`" + (" (new)" if s.creates_schema else "")
        if s.errors:
            checks = f"❌ {len(s.errors)} error(s)"
        elif s.destructive:
            checks = "⚠️ destructive"
        elif s.warnings:
            checks = f"⚠️ {len(s.warnings)} warning(s)"
        else:
            checks = "✅"
        lines.append(
            f"| {s.environment.upper()} | {_cell(s.migration.target)} | {schema} "
            f"| {_cell(s.migration.ticket)} | `{_cell(s.migration.filename)}` | {checks} |"
        )
    lines.append("")
    for s in summaries:
        path = html.escape(s.path)
        details = [f"<details><summary><code>{path}</code></summary>", ""]
        details += [f"- {finding}" for finding in s.errors + s.warnings]
        details += [f"- Destructive: {d} (needs `--allow-destructive`)" for d in s.destructive]
        sql = s.migration.read_text()
        if len(sql) > _MAX_SQL_CHARS:
            sql = sql[:_MAX_SQL_CHARS] + "\n-- ... cut here; see the file in the diff"
        details += ["", _fenced(sql), "", "</details>", ""]
        block = "\n".join(details)
        if sum(len(line) + 1 for line in lines) + len(block) > _MAX_COMMENT_CHARS:
            lines.append("_More files changed than fit in one comment; see the diff._")
            break
        lines.append(block)
    lines.append("_Updated automatically by `schema-migrate summary` on every push._")
    return "\n".join(lines) + "\n"
