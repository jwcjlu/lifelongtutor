"""K12 teacher TTS REST API."""

from __future__ import annotations

import base64

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient


@pytest.fixture
def client(monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    async def fake_synthesize(text: str, voice: str | None = None, **kwargs):
        assert text
        assert voice == "zh-CN-XiaoxiaoNeural"
        return b"RIFF-fake-wav", "audio/wav"

    monkeypatch.setattr(k12_router, "synthesize_k12_speech", fake_synthesize)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_tts_uses_teacher_voice(client: TestClient):
    response = client.post(
        "/api/k12/voice/tts",
        json={"text": "你好，我们开始上课吧", "persona_id": "teacher-li"},
    )
    assert response.status_code == 200
    payload = response.json()
    assert payload["voice_id"] == "zh-CN-XiaoxiaoNeural"
    assert payload["content_type"] == "audio/wav"
    assert base64.b64decode(payload["audio_base64"]) == b"RIFF-fake-wav"


def test_tts_unknown_persona_returns_404(client: TestClient):
    response = client.post(
        "/api/k12/voice/tts",
        json={"text": "你好", "persona_id": "teacher-missing"},
    )
    assert response.status_code == 404
