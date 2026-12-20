"""Learning events should grant pet food."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

from deeptutor.capabilities.k12.exam.error_store import ErrorStore
from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore
from deeptutor.capabilities.k12.pet.store import PetStore


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    pet_store = PetStore(tmp_path / "pets")
    error_store = ErrorStore(tmp_path / "errors")
    game_store = GamificationStore(tmp_path / "gamification")
    monkeypatch.setattr(k12_router, "get_pet_store", lambda: pet_store)
    monkeypatch.setattr(k12_router, "get_error_store", lambda: error_store)
    monkeypatch.setattr(k12_router, "get_gamification_store", lambda: game_store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_check_in_grants_one_pet_food(client: TestClient):
    before = client.get("/api/k12/pets").json()["pet_food"]
    client.post("/api/k12/gamification/check-in")
    after = client.get("/api/k12/pets").json()["pet_food"]
    assert after == before + 1


def test_exam_diagnose_grants_three_pet_food(client: TestClient):
    before = client.get("/api/k12/pets").json()["pet_food"]
    diagnosed = client.post(
        "/api/k12/exams/diagnose",
        json={
            "textbook_id": "pep-math-g3-a",
            "exam_title": "三年级数学期中考试",
            "exam_date": "2026-12-15",
            "items": [
                {
                    "question_id": "q1",
                    "question_text": "秒针走一圈是多少秒？",
                    "student_answer": "60",
                    "correct_answer": "60",
                    "kp_hint": "认识秒",
                }
            ],
        },
    )
    assert diagnosed.status_code == 200
    after = client.get("/api/k12/pets").json()["pet_food"]
    assert after == before + 3


def test_variant_correct_grants_two_pet_food(client: TestClient):
    client.post(
        "/api/k12/errors",
        json={
            "question_id": "q1",
            "question_preview": "368 + 257 = ?",
            "subject": "math",
            "kp_id": "pep-m3-u4-k2",
            "student_answer": "615",
            "correct_answer": "625",
        },
    )
    lecture = client.post("/api/k12/errors/q1/lecture").json()["lecture"]
    before = client.get("/api/k12/pets").json()["pet_food"]
    graded = client.post(
        "/api/k12/errors/q1/variant",
        json={"answer": lecture["variant"]["expected_answer"]},
    )
    assert graded.json()["correct"] is True
    after = client.get("/api/k12/pets").json()["pet_food"]
    assert after == before + 2
