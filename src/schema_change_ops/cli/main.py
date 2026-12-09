"""Entry point: assembles the commands, including the guided mode."""

from __future__ import annotations

from schema_change_ops.cli import guide  # noqa: F401  (registers the guide command)
from schema_change_ops.cli.app import app

__all__ = ["app", "main"]


def main() -> None:
    app()
