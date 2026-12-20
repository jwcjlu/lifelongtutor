"""Tests for K12 exam diagnosis — error classification and weakness analysis.

Sprint 2: k12_exam_analysis capability data models.
"""

from __future__ import annotations

import pytest

from deeptutor.capabilities.k12.exam.diagnosis import (
    DiagnosedError,
    ExamDiagnosisReport,
    KpDiagnosis,
    classify_weakness_level,
    compute_kp_accuracy,
)
from deeptutor.learning.models import ErrorType


class TestKpAccuracy:
    """Knowledge-point accuracy computation from exam question results."""

    def test_empty_questions_returns_zero(self):
        """An empty question set has zero accuracy."""
        assert compute_kp_accuracy(total=0, correct=0) == 0.0

    def test_all_correct_returns_one(self):
        """All questions correct = 1.0 accuracy."""
        assert compute_kp_accuracy(total=5, correct=5) == pytest.approx(1.0)

    def test_half_correct_returns_half(self):
        """Half correct = 0.5."""
        assert compute_kp_accuracy(total=4, correct=2) == pytest.approx(0.5)

    def test_rounds_to_three_decimals(self):
        """Accuracy rounds to 3 decimal places."""
        assert compute_kp_accuracy(total=3, correct=1) == pytest.approx(0.333, abs=0.001)


class TestWeaknessClassification:
    """Weakness level classification from accuracy."""

    @pytest.mark.parametrize(
        "accuracy,expected",
        [
            (0.0, "critical"),
            (0.3, "critical"),
            (0.49, "critical"),
            (0.5, "moderate"),
            (0.65, "moderate"),
            (0.79, "moderate"),
            (0.8, "mild"),
            (0.95, "mild"),
            (0.99, "mild"),
            (1.0, "mastered"),
        ],
    )
    def test_classifies_correctly(self, accuracy, expected):
        assert classify_weakness_level(accuracy) == expected


class TestDiagnosedError:
    """Single diagnosed exam question."""

    def test_creates_with_required_fields(self):
        error = DiagnosedError(
            question_id="q1",
            question_preview="计算：368 + 257 = ?",
            student_answer="615",
            correct_answer="625",
            error_type=ErrorType.APPLICATION_ERROR,
        )
        assert error.question_id == "q1"
        assert error.student_answer == "615"
        assert error.correct_answer == "625"
        assert error.error_type == ErrorType.APPLICATION_ERROR
        assert error.error_subtype == ""  # default

    def test_structural_error_with_subtype(self):
        """A structural error can carry a K12 subtype like 'careless'."""
        error = DiagnosedError(
            question_id="q1",
            question_preview="口算: 34 + 25 = ?",
            student_answer="58",
            correct_answer="59",
            error_type=ErrorType.KNOWLEDGE_STRUCTURAL,
            error_subtype="careless",
            related_kps=["kp_add_basic"],
        )
        assert error.error_subtype == "careless"
        assert "kp_add_basic" in error.related_kps

    def test_default_related_kps_is_empty(self):
        error = DiagnosedError(
            question_id="q1",
            question_preview="...",
            student_answer="...",
            correct_answer="...",
            error_type=ErrorType.UNDERSTANDING_DEVIATION,
        )
        assert error.related_kps == []


class TestKpDiagnosis:
    """Per-knowledge-point diagnosis aggregation."""

    def test_creates_from_questions(self):
        errors = [
            DiagnosedError(
                question_id="q1",
                question_preview="Q1",
                student_answer="A1",
                correct_answer="C1",
                error_type=ErrorType.APPLICATION_ERROR,
            ),
            DiagnosedError(
                question_id="q2",
                question_preview="Q2",
                student_answer="A2",
                correct_answer="C2",
                error_type=ErrorType.KNOWLEDGE_STRUCTURAL,
            ),
        ]
        kp_diag = KpDiagnosis(
            kp_id="kp_add_carry",
            kp_name="进位加法",
            total_questions=5,
            correct=3,
            errors=errors,
        )
        assert kp_diag.kp_id == "kp_add_carry"
        assert kp_diag.accuracy == pytest.approx(0.6)
        assert kp_diag.weakness_level == "moderate"
        assert len(kp_diag.errors) == 2

    def test_critical_when_accuracy_low(self):
        errors = [
            DiagnosedError(
                question_id="q1",
                question_preview="Q1",
                student_answer="A1",
                correct_answer="C1",
                error_type=ErrorType.KNOWLEDGE_STRUCTURAL,
            ),
        ]
        kp_diag = KpDiagnosis(
            kp_id="kp_x",
            kp_name="弱知识点",
            total_questions=3,
            correct=0,
            errors=errors,
        )
        assert kp_diag.weakness_level == "critical"
        assert kp_diag.accuracy == pytest.approx(0.0)


class TestExamDiagnosisReport:
    """Full exam diagnosis report."""

    def test_builds_report_with_kp_breakdown(self):
        kp_breakdown = [
            KpDiagnosis(
                kp_id="kp_time",
                kp_name="时间换算",
                total_questions=4,
                correct=4,
                errors=[],
            ),
            KpDiagnosis(
                kp_id="kp_add",
                kp_name="进位加法",
                total_questions=6,
                correct=2,
                errors=[
                    DiagnosedError(
                        question_id="q10",
                        question_preview="368+257",
                        student_answer="615",
                        correct_answer="625",
                        error_type=ErrorType.APPLICATION_ERROR,
                    ),
                ],
            ),
        ]

        report = ExamDiagnosisReport(
            student_id="student_001",
            textbook_id="pep-math-g3-a",
            exam_title="三年级数学期中考试",
            exam_date="2026-12-15",
            total_score=100,
            student_score=83,
            kp_breakdown=kp_breakdown,
        )

        assert report.accuracy_rate == pytest.approx(0.83)
        assert report.mastered_count == 1  # kp_time is mastered
        assert report.weak_kp_count == 1  # kp_add is moderate
        assert report.critical_kp_count == 0

    def test_counts_critical_kps(self):
        kp_breakdown = [
            KpDiagnosis(
                kp_id="kp_x",
                kp_name="很难的知识点",
                total_questions=5,
                correct=1,  # 0.2 = critical
                errors=[
                    DiagnosedError(
                        question_id="q1", question_preview="Q1",
                        student_answer="A", correct_answer="C",
                        error_type=ErrorType.KNOWLEDGE_STRUCTURAL,
                    ),
                ],
            ),
        ]
        report = ExamDiagnosisReport(
            student_id="s1",
            textbook_id="tb1",
            exam_title="考试",
            exam_date="2026-01-01",
            total_score=100,
            student_score=60,
            kp_breakdown=kp_breakdown,
        )
        assert report.critical_kp_count == 1
        assert report.mastered_count == 0