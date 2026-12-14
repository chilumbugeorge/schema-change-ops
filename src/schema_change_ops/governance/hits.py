"""A rule broken by one statement, before its severity is looked up."""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class Hit:
    rule: str
    message: str
