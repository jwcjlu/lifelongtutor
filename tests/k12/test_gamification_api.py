"""K12 gamification REST API."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    store = GamificationStore(tmp_path / "gamification")
    monkeypatch.setattr(k12_router, "get_gamification_store", lambda: store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    client = TestClient(app)
    client.store = store  # type: ignore[attr-defined]
    return client


def test_get_gamification_defaults(client: TestClient):
    response = client.get("/api/k12/gamification")
    assert response.status_code == 200
    payload = response.json()
    assert payload["points"] == 0
    assert payload["streak_days"] == 0


def test_check_in_starts_streak(client: TestClient):
    response = client.post("/api/k12/gamification/check-in")
    assert response.status_code == 200
    payload = response.json()
    assert payload["streak_days"] == 1
    again = client.get("/api/k12/gamification")
    assert again.json()["streak_days"] == 1
