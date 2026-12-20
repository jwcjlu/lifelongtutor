"""K12 speech-to-text REST API."""

from __future__ import annotations

import base64

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient


@pytest.fixture
def client(monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    async def fake_transcribe(audio: bytes, **kwargs):
        assert audio == b"fake-audio"
        return "我想继续学时间换算"

    monkeypatch.setattr(k12_router, "transcribe_k12_speech", fake_transcribe)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_stt_returns_transcript(client: TestClient):
    response = client.post(
        "/api/k12/voice/stt",
        json={
            "audio_base64": base64.b64encode(b"fake-audio").decode("ascii"),
            "mime_type": "audio/webm",
        },
    )
    assert response.status_code == 200
    assert response.json()["text"] == "我想继续学时间换算"


def test_stt_rejects_empty_audio(client: TestClient):
    response = client.post(
        "/api/k12/voice/stt",
        json={"audio_base64": "", "mime_type": "audio/webm"},
    )
    assert response.status_code == 400
