"""Subject-specific error lecture styles."""

from __future__ import annotations


def test_math_style_uses_step_decompose():
    from deeptutor.capabilities.k12.exam.subject_style import get_subject_style

    style = get_subject_style("math")
    assert style.subject == "math"
    assert style.explanation_strategy == "step_decompose"
    assert style.explanation_structure[0].step_type == "error_location"
    assert any(step.step_type == "variant_practice" for step in style.explanation_structure)


def test_chinese_style_starts_from_context():
    from deeptutor.capabilities.k12.exam.subject_style import get_subject_style

    style = get_subject_style("chinese")
    assert style.explanation_strategy == "context_expand"
    assert "comprehension_gap" in style.error_analysis_focus


def test_english_and_science_styles_exist():
    from deeptutor.capabilities.k12.exam.subject_style import get_subject_style

    english = get_subject_style("english")
    science = get_subject_style("science")
    assert english.explanation_strategy == "rule_exemplify"
    assert science.explanation_strategy == "inquiry_guided"


def test_unknown_subject_falls_back_to_math():
    from deeptutor.capabilities.k12.exam.subject_style import get_subject_style

    style = get_subject_style("history")
    assert style.subject == "math"


def test_lecture_outline_follows_subject_steps():
    from deeptutor.capabilities.k12.exam.subject_style import build_lecture_outline

    outline = build_lecture_outline(
        subject="math",
        question_preview="368 + 257 = ?",
        student_answer="615",
        correct_answer="625",
        error_type="application",
    )
    assert outline["subject"] == "math"
    assert outline["steps"][0]["step_type"] == "error_location"
    assert outline["student_answer"] == "615"
    assert outline["correct_answer"] == "625"
    assert outline["steps"][-1]["step_type"] in {"variant_practice", "self_check_hint"}
