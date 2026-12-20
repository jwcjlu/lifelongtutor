"""K12 teacher persona presets, loading, and prompt assembly."""

from __future__ import annotations

from deeptutor.core.context import UnifiedContext


def test_lists_five_preset_teachers():
    from deeptutor.capabilities.k12.teacher.presets import list_teacher_presets

    presets = list_teacher_presets()
    assert len(presets) == 5
    ids = {item.id for item in presets}
    assert "teacher-li" in ids
    assert all(item.is_preset for item in presets)


def test_filter_presets_by_grade_and_subject():
    from deeptutor.capabilities.k12.teacher.presets import list_teacher_presets

    math_g3 = list_teacher_presets(grade=3, subject="math")
    assert math_g3
    assert all(3 >= item.grade_range[0] and 3 <= item.grade_range[1] for item in math_g3)
    assert all("math" in item.subjects for item in math_g3)

    english = list_teacher_presets(subject="english")
    assert english
    assert all("english" in item.subjects for item in english)


def test_load_teacher_li_has_style_and_voice():
    from deeptutor.capabilities.k12.teacher.presets import load_teacher_persona

    persona = load_teacher_persona("teacher-li")
    assert persona is not None
    assert persona.name == "李老师"
    assert persona.style.tone == "encouraging"
    assert persona.voice.voice_id
    assert persona.grade_range == (1, 6)


def test_unknown_persona_returns_none():
    from deeptutor.capabilities.k12.teacher.presets import load_teacher_persona

    assert load_teacher_persona("no-such-teacher") is None


def test_assemble_persona_prompt_includes_name_tone_and_grade():
    from deeptutor.capabilities.k12.teacher.presets import (
        assemble_persona_prompt,
        load_teacher_persona,
    )

    persona = load_teacher_persona("teacher-li")
    assert persona is not None
    prompt = assemble_persona_prompt(persona, grade=3)
    assert "李老师" in prompt
    assert "鼓励" in prompt or "encouraging" in prompt
    assert "3" in prompt


def test_lesson_loop_loads_persona_from_metadata():
    from deeptutor.capabilities.k12.lesson.loop import _resolve_teacher_persona

    context = UnifiedContext(
        session_id="s1",
        user_message="上课",
        language="zh",
        metadata={"k12_teacher_persona_id": "teacher-wang", "k12_grade": 3},
    )
    prompt = _resolve_teacher_persona(context)
    assert "王老师" in prompt
    assert "李老师" not in prompt


def test_lesson_loop_loads_preset_id_from_persona_context():
    from deeptutor.capabilities.k12.lesson.loop import _resolve_teacher_persona

    context = UnifiedContext(
        session_id="s1",
        user_message="上课",
        language="zh",
        persona_context="teacher-wang",
        metadata={"k12_grade": 3},
    )
    prompt = _resolve_teacher_persona(context)
    assert "王老师" in prompt
    assert "teacher-wang" not in prompt
