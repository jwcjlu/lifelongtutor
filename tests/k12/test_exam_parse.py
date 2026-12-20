"""Parse uploaded exam text or files into diagnosable items."""

from __future__ import annotations

import base64

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

SAMPLE = """
1. 秒针走一圈是多少秒？
学生答案：60
正确答案：60

2. 2分 = （ ）秒
学生答案：100
正确答案：120
""".strip()


def test_parse_exam_text_extracts_answers():
    from deeptutor.capabilities.k12.exam.parser import parse_exam_text

    items = parse_exam_text(SAMPLE)
    assert len(items) == 2
    assert items[0]["question_text"] == "秒针走一圈是多少秒？"
    assert items[0]["student_answer"] == "60"
    assert items[1]["correct_answer"] == "120"


@pytest.fixture
def client(monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_parse_and_diagnose_from_uploaded_text(client: TestClient):
    parsed = client.post("/api/k12/exams/parse", json={"text": SAMPLE})
    assert parsed.status_code == 200
    items = parsed.json()["items"]
    assert len(items) == 2

    diagnosed = client.post(
        "/api/k12/exams/diagnose",
        json={
            "textbook_id": "pep-math-g3-a",
            "exam_title": "三年级数学期中考试",
            "exam_date": "2026-12-15",
            "items": items,
        },
    )
    assert diagnosed.status_code == 200
    report = diagnosed.json()["report"]
    assert report["total_score"] == 2
    assert report["student_score"] == 1


def test_parse_plain_text_file(client: TestClient):
    encoded = base64.b64encode(SAMPLE.encode("utf-8")).decode("ascii")
    response = client.post(
        "/api/k12/exams/parse",
        json={"file_base64": encoded, "mime_type": "text/plain"},
    )
    assert response.status_code == 200
    assert len(response.json()["items"]) == 2
