"""Roll a change across many clusters: canary first, then bounded, batched concurrency."""

from __future__ import annotations

from collections.abc import Callable, Sequence
from concurrent.futures import ThreadPoolExecutor
from dataclasses import asdict, dataclass, field
from datetime import UTC, datetime
from itertools import batched
from typing import Any

from schema_change_ops.config.inventory import Cluster
from schema_change_ops.config.settings import FleetPolicy
from schema_change_ops.execution.migrator import ClusterResult, ClusterStatus

Work = Callable[[Cluster], ClusterResult]
Listener = Callable[[ClusterResult], None]


@dataclass(slots=True)
class FleetReport:
    run_id: str
    environment: str
    ticket: str
    dry_run: bool
    started_at: datetime
    finished_at: datetime | None = None
    aborted_reason: str | None = None
    gate_override: str | None = None
    # Who ran it and from which commit, and the governance warnings and waivers it carried.
    operator: str | None = None
    git_sha: str | None = None
    policy: list[str] = field(default_factory=list)
    results: list[ClusterResult] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return self.aborted_reason is None and not any(r.failed for r in self.results)

    def counts(self) -> dict[str, int]:
        totals: dict[str, int] = {}
        for result in self.results:
            totals[result.status.value] = totals.get(result.status.value, 0) + 1
        return totals

    def to_dict(self) -> dict[str, Any]:
        data = asdict(self)
        data["started_at"] = self.started_at.isoformat()
        data["finished_at"] = self.finished_at.isoformat() if self.finished_at else None
        data["ok"] = self.ok
        data["counts"] = self.counts()
        return data


class FleetRunner:
    def __init__(self, policy: FleetPolicy, work: Work, listener: Listener | None = None) -> None:
        self._policy = policy
        self._work = work
        self._listener = listener

    def run(self, clusters: Sequence[Cluster]) -> tuple[list[ClusterResult], str | None]:
        """Run the work on every cluster. Returns results and why the rollout stopped early."""
        results: list[ClusterResult] = []
        canaries = list(clusters[: self._policy.canary])
        rest = list(clusters[self._policy.canary :])

        for position, cluster in enumerate(canaries):
            result = self._one(cluster)
            results.append(result)
            if result.failed:
                reason = f"canary cluster {cluster.name} failed"
                return self._abort(results, canaries[position + 1 :] + rest, reason)

        failures = 0
        batches = list(batched(rest, self._policy.batch_size))
        with ThreadPoolExecutor(max_workers=self._policy.concurrency) as pool:
            for number, batch in enumerate(batches):
                batch_results = list(pool.map(self._one, batch))
                results.extend(batch_results)
                failures += sum(1 for r in batch_results if r.failed)
                if failures > self._policy.max_failures:
                    remaining = [c for later in batches[number + 1 :] for c in later]
                    reason = (
                        f"{failures} cluster(s) failed, above the limit of "
                        f"{self._policy.max_failures}"
                    )
                    return self._abort(results, remaining, reason)
        return results, None

    def _one(self, cluster: Cluster) -> ClusterResult:
        try:
            result = self._work(cluster)
        except Exception as exc:
            result = ClusterResult(
                cluster.name, ClusterStatus.FAILED, error=f"{type(exc).__name__}: {exc}"
            )
        if self._listener is not None:
            self._listener(result)
        return result

    def _abort(
        self, results: list[ClusterResult], remaining: Sequence[Cluster], reason: str
    ) -> tuple[list[ClusterResult], str]:
        for cluster in remaining:
            result = ClusterResult(
                cluster.name, ClusterStatus.ABORTED, error=f"not attempted: {reason}"
            )
            results.append(result)
            if self._listener is not None:
                self._listener(result)
        return results, reason


def utc_now() -> datetime:
    return datetime.now(UTC)
