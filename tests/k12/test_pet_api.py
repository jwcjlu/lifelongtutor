"""K12 pet REST API: list, adopt, and feed."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

from deeptutor.capabilities.k12.pet.store import PetStore


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    pet_store = PetStore(tmp_path / "pets")
    monkeypatch.setattr(k12_router, "get_pet_store", lambda: pet_store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")

    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_adopt_and_list_pets(client: TestClient):
    adopted = client.post(
        "/api/k12/pets/adopt",
        json={"subject": "math", "species": "dragon", "name": "小火"},
    )
    assert adopted.status_code == 200
    assert adopted.json()["name"] == "小火"
    assert adopted.json()["subject"] == "math"

    listed = client.get("/api/k12/pets")
    assert listed.status_code == 200
    payload = listed.json()
    assert payload["pets"]["math"]["name"] == "小火"
    assert payload["pet_food"] == 0


def test_feed_requires_food_then_succeeds(client: TestClient, tmp_path: Path, monkeypatch: pytest.MonkeyPatch):
    from deeptutor.api.routers import k12 as k12_router

    client.post(
        "/api/k12/pets/adopt",
        json={"subject": "math", "species": "dragon", "name": "小火"},
    )
    denied = client.post("/api/k12/pets/math/feed")
    assert denied.status_code == 400

    store = k12_router.get_pet_store()
    store.add_food("stu-1", 1)
    fed = client.post("/api/k12/pets/math/feed")
    assert fed.status_code == 200
    assert fed.json()["happiness"] > 50
    listed = client.get("/api/k12/pets")
    assert listed.json()["pet_food"] == 0
