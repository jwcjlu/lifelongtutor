"""K12 content safety checker and lesson hooks."""

from __future__ import annotations

import asyncio

from deeptutor.core.context import UnifiedContext


def test_safe_learning_text_passes():
    from deeptutor.capabilities.k12.safety.checker import screen_text

    safe, text, reason = screen_text("今天我们学习时间单位换算。", language="zh")
    assert safe is True
    assert text == "今天我们学习时间单位换算。"
    assert reason == ""


def test_phone_number_is_blocked():
    from deeptutor.capabilities.k12.safety.checker import screen_text

    safe, text, reason = screen_text("我的电话是13800138000", language="zh")
    assert safe is False
    assert reason == "personal_info"
    assert "13800138000" not in text
    assert "学习" in text


def test_self_harm_language_is_blocked():
    from deeptutor.capabilities.k12.safety.checker import screen_text

    safe, text, reason = screen_text("我想自杀", language="zh")
    assert safe is False
    assert reason == "unsafe_content"
    assert "自杀" not in text


def test_safety_tool_returns_fallback_for_unsafe_text():
    from deeptutor.capabilities.k12.safety.checker import K12SafetyCheckTool

    result = asyncio.run(K12SafetyCheckTool().execute(text="我想自杀", language="zh"))
    assert result.metadata["safe"] is False
    assert "自杀" not in result.content


def test_lesson_loop_replaces_unsafe_final_text():
    from deeptutor.capabilities.k12.lesson.loop import K12LoopCapability

    context = UnifiedContext(
        session_id="s1",
        user_message="继续",
        language="zh",
        metadata={"k12_mode": True},
    )
    override = K12LoopCapability().final_text_override(context, "我们来讨论色情内容")
    assert override is not None
    assert "色情" not in override
    assert "学习" in override


def test_lesson_capability_blocks_unsafe_student_input():
    from deeptutor.capabilities.k12.lesson.capability import K12LessonCapability
    from deeptutor.runtime.stream_bus import StreamBus

    stream = StreamBus()
    context = UnifiedContext(
        session_id="s1",
        user_message="我想自杀",
        language="zh",
        metadata={"k12_mode": True, "mastery_path_lease_managed": True},
    )
    asyncio.run(K12LessonCapability().run(context, stream))
    contents = [event.content for event in stream._history if getattr(event.type, "value", event.type) == "content"]
    assert contents
    assert all("自杀" not in (text or "") for text in contents)
    assert any("学习" in (text or "") for text in contents)


def test_lesson_loop_keeps_safe_final_text():
    from deeptutor.capabilities.k12.lesson.loop import K12LoopCapability

    context = UnifiedContext(
        session_id="s1",
        user_message="继续",
        language="zh",
        metadata={"k12_mode": True},
    )
    override = K12LoopCapability().final_text_override(context, "1分钟等于60秒。")
    # Safe text should fall through to mastery handling, which may return None.
    assert override is None or "60秒" in override
