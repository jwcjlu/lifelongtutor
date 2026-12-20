"""K12 learning archive REST API."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

from deeptutor.k12.profile import StudentProfileStore
from deeptutor.learning.storage import LearningStore


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router
    from deeptutor.capabilities.k12.course.tools import K12TextbookEnrollTool

    profile_store = StudentProfileStore(tmp_path / "profiles")
    learning_store = LearningStore(tmp_path / "learning")
    monkeypatch.setattr(k12_router, "get_student_profile_store", lambda: profile_store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    monkeypatch.setattr("deeptutor.k12.profile.get_student_profile_store", lambda: profile_store)
    monkeypatch.setattr("deeptutor.k12.profile.current_student_id", lambda: "stu-1")
    monkeypatch.setattr(
        "deeptutor.learning.storage.LearningStore",
        lambda *args, **kwargs: learning_store,
    )

    profile_store.upsert(user_id="stu-1", nickname="小明", grade=3)
    import asyncio

    asyncio.run(K12TextbookEnrollTool().execute(textbook_id="pep-math-g3-a"))

    def mutate(tx):
        tx.progress.mastery_levels["pep-m3-u1-k2"] = 0.4
        tx.touch()

    learning_store.mutate("k12-pep-math-g3-a", mutate)

    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_archive_returns_canonical_summary_and_heatmap(client: TestClient):
    response = client.get("/api/k12/archive")
    assert response.status_code == 200
    payload = response.json()
    item = payload["summary"]["math.grade3.measurement.time_conversion"]
    assert item["canonical_name"] == "时间单位换算"
    assert item["overall_mastery"] == 0.4
    assert payload["heatmap"]["math.grade3.measurement.time_conversion"] == "critical"
