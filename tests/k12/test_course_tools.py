"""K12 course capability import, textbook tools, and mastery path IDs."""

from __future__ import annotations

import asyncio
from pathlib import Path

import pytest

from deeptutor.core.context import UnifiedContext
from deeptutor.learning.storage import LearningStore
from deeptutor.runtime.stream_bus import StreamBus


@pytest.fixture
def learning_store(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> LearningStore:
    store = LearningStore(tmp_path / "learning")
    monkeypatch.setattr("deeptutor.learning.storage.LearningStore", lambda *args, **kwargs: store)
    return store


def test_k12_course_capability_imports():
    from deeptutor.capabilities.k12.course.capability import K12CourseCapability

    assert K12CourseCapability.manifest.name == "k12_course"


def test_mastery_path_id_is_valid_for_learning_store():
    from deeptutor.k12 import mastery_path_id_for

    path_id = mastery_path_id_for("pep-math-g3-a")
    assert path_id == "k12-pep-math-g3-a"
    assert ":" not in path_id
    LearningStore._validate_id(path_id)


def test_textbook_list_tool_returns_pep_math_g3_a():
    from deeptutor.capabilities.k12.course.tools import K12TextbookListTool

    result = asyncio.run(K12TextbookListTool().execute(subject="math", grade=3))
    assert result.success is not False
    ids = [item["id"] for item in result.metadata["textbooks"]]
    assert "pep-math-g3-a" in ids
    pep = next(item for item in result.metadata["textbooks"] if item["id"] == "pep-math-g3-a")
    assert pep["units"] == 8
    assert pep["knowledge_points"] >= 20


def test_enroll_creates_mastery_path(learning_store: LearningStore):
    from deeptutor.capabilities.k12.course.tools import K12TextbookEnrollTool
    from deeptutor.k12 import mastery_path_id_for

    result = asyncio.run(K12TextbookEnrollTool().execute(textbook_id="pep-math-g3-a"))
    assert result.success is not False
    path_id = mastery_path_id_for("pep-math-g3-a")
    assert result.metadata["path_id"] == path_id
    progress = learning_store.load(path_id)
    assert progress is not None
    assert len(progress.modules) == 8
    assert progress.name == "人教版数学三年级上册"


def test_enroll_unknown_textbook_fails(learning_store: LearningStore):
    from deeptutor.capabilities.k12.course.tools import K12TextbookEnrollTool

    result = asyncio.run(K12TextbookEnrollTool().execute(textbook_id="no-such-book"))
    assert result.success is False


def test_status_reports_enrolled_progress(learning_store: LearningStore):
    from deeptutor.capabilities.k12.course.tools import (
        K12TextbookEnrollTool,
        K12TextbookStatusTool,
    )

    asyncio.run(K12TextbookEnrollTool().execute(textbook_id="pep-math-g3-a"))
    result = asyncio.run(K12TextbookStatusTool().execute())
    ids = [item["textbook_id"] for item in result.metadata["textbooks"]]
    assert "pep-math-g3-a" in ids


def test_kp_search_tool_finds_knowledge_point():
    from deeptutor.capabilities.k12.course.tools import K12KpSearchTool

    result = asyncio.run(
        K12KpSearchTool().execute(textbook_id="pep-math-g3-a", query="认识秒")
    )
    assert result.metadata["matches"][0]["kp_id"] == "pep-m3-u1-k1"


def test_course_capability_hands_off_to_lesson_when_enrolled(
    learning_store: LearningStore,
    monkeypatch: pytest.MonkeyPatch,
):
    from deeptutor.capabilities.k12.course.capability import K12CourseCapability
    from deeptutor.capabilities.k12.course.tools import K12TextbookEnrollTool
    from deeptutor.capabilities.k12.lesson.capability import K12LessonCapability

    asyncio.run(K12TextbookEnrollTool().execute(textbook_id="pep-math-g3-a"))

    called = {}

    async def fake_lesson_run(self, context, stream):
        called["path_id"] = context.metadata.get("mastery_path_id")
        called["textbook_id"] = context.metadata.get("k12_active_textbook_id")
        called["k12_mode"] = context.metadata.get("k12_mode")

    monkeypatch.setattr(K12LessonCapability, "run", fake_lesson_run)

    stream = StreamBus()
    context = UnifiedContext(session_id="s1", user_message="继续上课", language="zh")
    asyncio.run(K12CourseCapability().run(context, stream))
    assert called["path_id"] == "k12-pep-math-g3-a"
    assert called["textbook_id"] == "pep-math-g3-a"
    assert called["k12_mode"] is True


def test_course_capability_asks_to_select_textbook_when_not_enrolled(
    learning_store: LearningStore,
):
    from deeptutor.capabilities.k12.course.capability import K12CourseCapability

    stream = StreamBus()
    context = UnifiedContext(session_id="s1", user_message="开始学习", language="zh")
    asyncio.run(K12CourseCapability().run(context, stream))
    contents = [event.content for event in stream._history if event.type == "content"]
    assert any("选择一本教材" in (text or "") for text in contents)
