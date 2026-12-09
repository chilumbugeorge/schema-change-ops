"""Online ALTER TABLE through Percona's pt-online-schema-change.

The limits are the ones the Bash tool passed, now held in a validated policy. The command
is an argument list, never a shell string, and the password reaches pt-osc through a
private defaults file rather than the process list.
"""

from __future__ import annotations

import os
import re

# pt-osc is an external program. It is always run from an argument list, never a shell.
import subprocess  # nosec B404
import tempfile
from collections.abc import Callable, Sequence
from contextlib import suppress
from pathlib import Path
from typing import Protocol

from schema_change_ops.config.credentials import Credentials
from schema_change_ops.config.inventory import ResolvedEndpoint
from schema_change_ops.config.settings import PtOscPolicy
from schema_change_ops.errors import ExecutionError

_PLAIN_IDENTIFIER = re.compile(r"^[A-Za-z0-9_$]+$")
_OUTPUT_TAIL_CHARS = 2000


class CompletedCommand(Protocol):
    returncode: int
    stdout: str
    stderr: str


CommandRunner = Callable[[Sequence[str], int | None], CompletedCommand]


def _run(command: Sequence[str], timeout: int | None) -> CompletedCommand:
    return subprocess.run(  # noqa: S603  # nosec B603
        list(command), capture_output=True, text=True, timeout=timeout, check=False
    )


def _flag(name: str, enabled: bool) -> str:
    return f"--{name}" if enabled else f"--no-{name}"


def build_command(
    policy: PtOscPolicy,
    *,
    defaults_file: Path,
    endpoint: ResolvedEndpoint,
    metadata_database: str,
    schema: str,
    table: str,
    alter: str,
) -> list[str]:
    for label, value in (("schema", schema), ("table", table)):
        if not _PLAIN_IDENTIFIER.fullmatch(value):
            raise ExecutionError(
                f"pt-osc cannot address {label} '{value}'; use a direct ALTER for this table"
            )
    command = [
        policy.executable,
        f"--defaults-file={defaults_file}",  # must be the first option
        "--max-load",
        policy.max_load,
        "--critical-load",
        policy.critical_load,
        "--set-vars",
        f"lock_wait_timeout={policy.lock_wait_timeout}",
        _flag("version-check", policy.version_check),
        _flag("analyze-before-swap", policy.analyze_before_swap),
        _flag("drop-old-table", policy.drop_old_table),
        _flag("check-replication-filters", policy.check_replication_filters),
        "--alter",
        alter,
        f"--recursion-method=dsn=h={endpoint.primary},P={endpoint.port},"
        f"D={metadata_database},t=dsns",
        "--max-lag",
        f"{policy.max_lag_seconds}s",
    ]
    if endpoint.replica:
        command += ["--check-slave-lag", f"h={endpoint.replica},P={endpoint.port}"]
    # Host and port go in the DSN itself: pt-osc does not apply --port to the table DSN.
    target = f"h={endpoint.primary},P={endpoint.port},D={schema},t={table}"
    command += [*policy.extra_args, target, "--execute"]
    return command


def _option_value(value: str) -> str:
    escaped = value.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{escaped}"'


def write_defaults_file(credentials: Credentials) -> Path:
    """Write a client option file readable only by the current user."""
    handle, name = tempfile.mkstemp(prefix="schema-migrate-", suffix=".cnf")
    with os.fdopen(handle, "w", encoding="utf-8") as stream:
        stream.write(
            "[client]\n"
            f"user={_option_value(credentials.user)}\n"
            f"password={_option_value(credentials.password)}\n"
        )
    return Path(name)


class PtOscExecutor:
    def __init__(
        self, policy: PtOscPolicy, metadata_database: str, runner: CommandRunner = _run
    ) -> None:
        self._policy = policy
        self._metadata_database = metadata_database
        self._runner = runner

    def alter(
        self,
        credentials: Credentials,
        endpoint: ResolvedEndpoint,
        schema: str,
        table: str,
        alter: str,
    ) -> None:
        defaults_file = write_defaults_file(credentials)
        try:
            command = build_command(
                self._policy,
                defaults_file=defaults_file,
                endpoint=endpoint,
                metadata_database=self._metadata_database,
                schema=schema,
                table=table,
                alter=alter,
            )
            try:
                completed = self._runner(command, self._policy.timeout_seconds)
            except FileNotFoundError as exc:
                raise ExecutionError(
                    f"{self._policy.executable} is not installed or not on PATH"
                ) from exc
            except subprocess.TimeoutExpired as exc:
                raise ExecutionError(
                    f"pt-osc on {schema}.{table} exceeded {self._policy.timeout_seconds}s"
                ) from exc
        finally:
            with suppress(FileNotFoundError):
                defaults_file.unlink()
        if completed.returncode != 0:
            output = (completed.stderr or completed.stdout or "").strip()[-_OUTPUT_TAIL_CHARS:]
            raise ExecutionError(
                f"pt-osc failed on {schema}.{table} (exit {completed.returncode}): {output}"
            )
