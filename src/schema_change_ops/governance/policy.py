"""Apply the rule catalogue: to migration files, and to a run before it changes anything."""

from __future__ import annotations

import os

# git is an external program, always run from an argument list.
import subprocess  # nosec B404
from dataclasses import dataclass, field
from pathlib import Path

from schema_change_ops.domain.models import AlterStrategy, Environment
from schema_change_ops.governance.rules import RULES, STATEMENT_RULES, check_statement
from schema_change_ops.governance.settings import GovernanceSettings, Level
from schema_change_ops.sql.statements import Script, StatementKind

# Set by the image build in CI, where the image has no .git folder: the commit it was built
# from. Images are only pushed from the release branch, so it stands in for the git checks.
BUILD_SHA_VARIABLE = "SCHEMA_MIGRATE_BUILD_SHA"
_GIT_TIMEOUT_SECONDS = 30


@dataclass(frozen=True, slots=True)
class PolicyFinding:
    rule: str
    level: Level
    message: str
    statement: int | None = None
    waived: bool = False

    @property
    def waived_by(self) -> str | None:
        return RULES[self.rule].waived_by

    @property
    def blocks_review(self) -> bool:
        """Fails lint and the pull request check: an error nobody can waive at apply time."""
        return self.level is Level.ERROR and self.waived_by is None

    @property
    def blocks_apply(self) -> bool:
        return self.level is Level.ERROR and not self.waived

    def __str__(self) -> str:
        where = f" (statement {self.statement + 1})" if self.statement is not None else ""
        if self.waived:
            note = f" [waived by {self.waived_by}]"
        elif self.level is Level.ERROR and self.waived_by:
            note = f"; apply needs {self.waived_by}"
        else:
            note = ""
        return f"{self.level.value.upper()} {self.rule}{where}: {self.message}{note}"


def script_findings(
    script: Script | None,
    env: Environment,
    governance: GovernanceSettings,
    *,
    allow_destructive: bool = False,
) -> list[PolicyFinding]:
    """Rule violations in one migration file, at the severities that apply in ``env``."""
    if script is None:
        return []
    findings: list[PolicyFinding] = []
    for statement in script.statements:
        for hit in check_statement(statement, governance):
            level = governance.level(hit.rule, env)
            if level is Level.OFF:
                continue
            waived = (
                level is Level.ERROR and RULES[hit.rule].waived_by is not None and allow_destructive
            )
            findings.append(PolicyFinding(hit.rule, level, hit.message, statement.index, waived))
    return findings


@dataclass(slots=True)
class CheckoutState:
    """What the git checkout a run comes from looks like."""

    sha: str | None = None
    dirty: list[str] = field(default_factory=list)
    on_release_branch: bool | None = None
    problem: str | None = None


def _git(root: Path, *args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(  # noqa: S603  # nosec B603 B607
        ["git", "-C", str(root), *args],  # noqa: S607
        capture_output=True,
        text=True,
        timeout=_GIT_TIMEOUT_SECONDS,
        check=False,
    )


def checkout_state(root: Path, governance: GovernanceSettings) -> CheckoutState:
    state = CheckoutState()
    try:
        head = _git(root, "rev-parse", "HEAD")
    except (FileNotFoundError, subprocess.TimeoutExpired) as exc:
        head = None
        state.problem = f"git is not usable here: {exc}"
    if head is None or head.returncode != 0:
        build_sha = os.environ.get(BUILD_SHA_VARIABLE, "").strip()
        if build_sha:
            return CheckoutState(sha=build_sha, on_release_branch=True)
        state.problem = state.problem or (
            f"{root} is not a git checkout and {BUILD_SHA_VARIABLE} is not set"
        )
        return state
    state.sha = head.stdout.strip()
    status = _git(root, "status", "--porcelain", "--", "migrations", "config")
    state.dirty = [line[3:] for line in status.stdout.splitlines() if line.strip()]
    ref = f"{governance.remote}/{governance.release_branch}"
    ancestor = _git(root, "merge-base", "--is-ancestor", "HEAD", ref)
    if ancestor.returncode == 0:
        state.on_release_branch = True
    elif ancestor.returncode == 1:
        state.on_release_branch = False
    else:
        state.problem = f"cannot compare HEAD with {ref}: {ancestor.stderr.strip()}"
    return state


def run_findings(
    env: Environment,
    governance: GovernanceSettings,
    *,
    strategy: AlterStrategy,
    has_alter: bool,
    checkout: CheckoutState | None,
) -> list[PolicyFinding]:
    """Rules about how a run is made, checked before any cluster is touched."""
    controls = governance.environment(env)
    found: list[tuple[str, str]] = []
    allowed = controls.allowed_alter_strategies
    if has_alter and allowed and strategy not in allowed:
        found.append(
            (
                "alter-strategy",
                f"'{strategy.value}' is not allowed in {env.value}; allowed: "
                + ", ".join(s.value for s in allowed),
            )
        )
    if controls.require_clean_checkout and checkout is not None:
        ref = f"{governance.remote}/{governance.release_branch}"
        if checkout.problem:
            found.append(("clean-checkout", checkout.problem))
        if checkout.dirty:
            found.append(
                (
                    "clean-checkout",
                    "uncommitted changes under migrations/ or config/: "
                    + ", ".join(checkout.dirty[:5])
                    + (" ..." if len(checkout.dirty) > 5 else ""),
                )
            )
        if checkout.on_release_branch is False:
            short = (checkout.sha or "HEAD")[:12]
            found.append(
                (
                    "clean-checkout",
                    f"{short} is not on {ref}; merge the pull request, then "
                    f"'git fetch' and check out {governance.release_branch}",
                )
            )
    findings = []
    for rule, message in found:
        level = governance.level(rule, env)
        if level is not Level.OFF:
            findings.append(PolicyFinding(rule, level, message))
    return findings


def plans_alter(script: Script | None) -> bool:
    if script is None:
        return False
    kinds = {StatementKind.ALTER_TABLE, StatementKind.CREATE_INDEX, StatementKind.DROP_INDEX}
    return any(statement.kind in kinds for statement in script.statements)


def describe_rules(governance: GovernanceSettings, order: tuple[Environment, ...]) -> list[str]:
    """One line per rule with its effective severity in each environment."""
    lines = []
    for rule_id in [*STATEMENT_RULES, *(r for r in RULES if r not in STATEMENT_RULES)]:
        rule = RULES[rule_id]
        levels = " ".join(f"{env.value}={governance.level(rule_id, env).value}" for env in order)
        waiver = f" (waived by {rule.waived_by})" if rule.waived_by else ""
        lines.append(f"{rule_id:<24} {levels:<40} {rule.summary}{waiver}")
    return lines
