"""Variant practice after error lecture consolidates a wrong question."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

from deeptutor.capabilities.k12.exam.error_store import ErrorStore


def test_math_lecture_includes_variant_question():
    from deeptutor.capabilities.k12.exam.lecture import build_error_lecture

    lecture = build_error_lecture(
        subject="math",
        question_preview="368 + 257 = ?",
        student_answer="615",
        correct_answer="625",
        error_type="calculation_step",
        kp_id="pep-m3-u4-k2",
    )
    variant = lecture["variant"]
    assert variant["prompt"]
    assert variant["expected_answer"]
    assert variant["prompt"] != "368 + 257 = ?"


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    store = ErrorStore(tmp_path / "errors")
    monkeypatch.setattr(k12_router, "get_error_store", lambda: store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def _record_math_error(client: TestClient) -> None:
    created = client.post(
        "/api/k12/errors",
        json={
            "question_id": "q1",
            "question_preview": "368 + 257 = ?",
            "subject": "math",
            "kp_id": "pep-m3-u4-k2",
            "student_answer": "615",
            "correct_answer": "625",
            "error_type": "calculation_step",
        },
    )
    assert created.status_code == 200
    lecture = client.post("/api/k12/errors/q1/lecture")
    assert lecture.status_code == 200
    assert lecture.json()["status"] == "reviewing"


def test_correct_variant_consolidates_error(client: TestClient):
    _record_math_error(client)
    lecture = client.post("/api/k12/errors/q1/lecture").json()["lecture"]
    expected = lecture["variant"]["expected_answer"]

    graded = client.post(
        "/api/k12/errors/q1/variant",
        json={"answer": expected},
    )
    assert graded.status_code == 200
    payload = graded.json()
    assert payload["correct"] is True
    assert payload["status"] == "consolidated"


def test_incorrect_variant_keeps_reviewing(client: TestClient):
    _record_math_error(client)
    graded = client.post(
        "/api/k12/errors/q1/variant",
        json={"answer": "0"},
    )
    assert graded.status_code == 200
    payload = graded.json()
    assert payload["correct"] is False
    assert payload["status"] == "reviewing"


def test_variant_missing_error_returns_404(client: TestClient):
    missing = client.post(
        "/api/k12/errors/missing/variant",
        json={"answer": "1"},
    )
    assert missing.status_code == 404
