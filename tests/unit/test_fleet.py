from __future__ import annotations

import threading
import time
from collections.abc import Callable

from schema_change_ops.config.inventory import Cluster
from schema_change_ops.config.settings import FleetPolicy
from schema_change_ops.execution.migrator import ClusterResult, ClusterStatus
from schema_change_ops.fleet.runner import FleetReport, FleetRunner, utc_now


def clusters(count: int) -> list[Cluster]:
    return [Cluster(name=f"c{index:02d}") for index in range(count)]


def worker(failing: set[str], seen: list[str] | None = None) -> Callable[[Cluster], ClusterResult]:
    def work(cluster: Cluster) -> ClusterResult:
        if seen is not None:
            seen.append(cluster.name)
        status = ClusterStatus.FAILED if cluster.name in failing else ClusterStatus.SUCCEEDED
        return ClusterResult(cluster.name, status)

    return work


def statuses(results: list[ClusterResult]) -> dict[str, str]:
    return {result.cluster: result.status.value for result in results}


def test_everything_succeeds_in_inventory_order() -> None:
    results, reason = FleetRunner(FleetPolicy(batch_size=3), worker(set())).run(clusters(8))
    assert reason is None
    assert [r.cluster for r in results] == [f"c{i:02d}" for i in range(8)]
    assert all(r.status is ClusterStatus.SUCCEEDED for r in results)


def test_failed_canary_stops_the_rollout_before_anything_else_runs() -> None:
    seen: list[str] = []
    results, reason = FleetRunner(FleetPolicy(canary=1), worker({"c00"}, seen)).run(clusters(5))
    assert seen == ["c00"]
    assert reason == "canary cluster c00 failed"
    assert list(statuses(results).values()) == [
        "failed",
        "aborted",
        "aborted",
        "aborted",
        "aborted",
    ]


def test_failures_above_the_limit_stop_after_the_current_batch() -> None:
    policy = FleetPolicy(canary=1, batch_size=2, concurrency=2, max_failures=0)
    results, reason = FleetRunner(policy, worker({"c02"})).run(clusters(7))
    assert reason is not None
    assert "above the limit of 0" in reason
    assert statuses(results) == {
        "c00": "succeeded",
        "c01": "succeeded",
        "c02": "failed",
        "c03": "aborted",
        "c04": "aborted",
        "c05": "aborted",
        "c06": "aborted",
    }


def test_tolerated_failures_let_the_rollout_finish() -> None:
    policy = FleetPolicy(canary=0, batch_size=2, max_failures=1)
    results, reason = FleetRunner(policy, worker({"c01"})).run(clusters(5))
    assert reason is None
    assert list(statuses(results).values()).count("succeeded") == 4


def test_concurrency_is_bounded() -> None:
    active = 0
    peak = 0
    lock = threading.Lock()

    def work(cluster: Cluster) -> ClusterResult:
        nonlocal active, peak
        with lock:
            active += 1
            peak = max(peak, active)
        time.sleep(0.02)
        with lock:
            active -= 1
        return ClusterResult(cluster.name, ClusterStatus.SUCCEEDED)

    policy = FleetPolicy(canary=0, concurrency=3, batch_size=12)
    FleetRunner(policy, work).run(clusters(12))
    assert 1 < peak <= 3


def test_unexpected_exception_becomes_a_failed_result_and_listener_sees_all() -> None:
    def work(cluster: Cluster) -> ClusterResult:
        raise RuntimeError("boom")

    heard: list[str] = []
    runner = FleetRunner(FleetPolicy(canary=1), work, lambda result: heard.append(result.cluster))
    results, _ = runner.run(clusters(3))
    assert results[0].error == "RuntimeError: boom"
    assert heard == ["c00", "c01", "c02"]


def test_report_serialises() -> None:
    report = FleetReport("run", "uat", "INFDBA-1", False, utc_now())
    report.results = [
        ClusterResult("a", ClusterStatus.SUCCEEDED),
        ClusterResult("b", ClusterStatus.UP_TO_DATE),
    ]
    report.finished_at = utc_now()
    data = report.to_dict()
    assert data["ok"] is True
    assert data["counts"] == {"succeeded": 1, "up-to-date": 1}
    report.aborted_reason = "stopped"
    assert report.ok is False
