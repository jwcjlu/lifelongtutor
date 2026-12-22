"""K12 REST API for textbooks, student profile, and teacher presets."""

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

    profile_store = StudentProfileStore(tmp_path / "profiles")
    learning_store = LearningStore(tmp_path / "learning")
    monkeypatch.setattr(k12_router, "get_student_profile_store", lambda: profile_store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    monkeypatch.setattr(
        "deeptutor.k12.profile.get_student_profile_store",
        lambda: profile_store,
    )
    monkeypatch.setattr("deeptutor.k12.profile.current_student_id", lambda: "stu-1")
    monkeypatch.setattr(
        "deeptutor.learning.storage.LearningStore",
        lambda *args, **kwargs: learning_store,
    )

    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_list_textbooks(client: TestClient):
    response = client.get("/api/k12/textbooks", params={"grade": 3, "subject": "math"})
    assert response.status_code == 200
    payload = response.json()
    ids = [item["id"] for item in payload["textbooks"]]
    assert "pep-math-g3-a" in ids


def test_get_textbook_detail(client: TestClient):
    response = client.get("/api/k12/textbooks/pep-math-g3-a")
    assert response.status_code == 200
    payload = response.json()
    assert payload["id"] == "pep-math-g3-a"
    assert len(payload["modules"]) == 8


def test_unknown_textbook_returns_404(client: TestClient):
    response = client.get("/api/k12/textbooks/missing-book")
    assert response.status_code == 404


def test_upsert_profile_and_enroll(client: TestClient):
    created = client.put(
        "/api/k12/profile",
        json={"nickname": "小明", "grade": 3},
    )
    assert created.status_code == 200
    assert created.json()["nickname"] == "小明"

    enrolled = client.post("/api/k12/textbooks/pep-math-g3-a/enroll")
    assert enrolled.status_code == 200
    assert enrolled.json()["path_id"] == "k12-pep-math-g3-a"

    profile = client.get("/api/k12/profile")
    assert profile.status_code == 200
    body = profile.json()
    assert body["active_textbook_id"] == "pep-math-g3-a"
    assert body["enrolled_textbooks"][0]["textbook_id"] == "pep-math-g3-a"


def test_list_teacher_presets(client: TestClient):
    response = client.get(
        "/api/k12/personas/presets",
        params={"grade": 3, "subject": "math"},
    )
    assert response.status_code == 200
    presets = response.json()["presets"]
    ids = [item["id"] for item in presets]
    # The teacher list is DeepTutor's own persona list (the same personas the
    # Web UI shows) — built-in personas plus any user-authored ones.
    assert {"peer", "teacher", "research-assistant"} & set(ids)
    assert all(item["id"] == item["name"] for item in presets)
    assert all(isinstance(item.get("description", ""), str) for item in presets)
