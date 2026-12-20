"""K12 exam diagnosis — error classification, weakness analysis, and reports.

Core data models for the k12_exam_analysis capability.
Extends DeepTutor's existing ErrorType with K12-specific error subtypes.
"""

from __future__ import annotations

from dataclasses import dataclass, field

from deeptutor.learning.models import ErrorType


def compute_kp_accuracy(*, total: int, correct: int) -> float:
    """Compute accuracy rate for a knowledge point, rounded to 3 decimal places."""
    if total <= 0:
        return 0.0
    return round(correct / total, 3)


def classify_weakness_level(accuracy: float) -> str:
    """Map accuracy rate to a weakness level.

    critical  = < 50%
    moderate  = 50-79%
    mild      = 80-99%
    mastered  = 100%
    """
    if accuracy < 0.5:
        return "critical"
    if accuracy < 0.8:
        return "moderate"
    if accuracy < 1.0:
        return "mild"
    return "mastered"


@dataclass
class DiagnosedError:
    """One diagnosed wrong answer on an exam question."""

    question_id: str
    question_preview: str
    student_answer: str
    correct_answer: str
    error_type: ErrorType = ErrorType.APPLICATION_ERROR
    error_subtype: str = ""
    related_kps: list[str] = field(default_factory=list)
    suggested_fix: str = ""


@dataclass
class KpDiagnosis:
    """Per-knowledge-point breakdown of exam performance."""

    kp_id: str
    kp_name: str
    total_questions: int
    correct: int
    errors: list[DiagnosedError] = field(default_factory=list)

    @property
    def accuracy(self) -> float:
        return compute_kp_accuracy(total=self.total_questions, correct=self.correct)

    @property
    def weakness_level(self) -> str:
        return classify_weakness_level(self.accuracy)


@dataclass
class ExamDiagnosisReport:
    """Full exam analysis report."""

    student_id: str
    textbook_id: str
    exam_title: str
    exam_date: str
    total_score: int
    student_score: int
    kp_breakdown: list[KpDiagnosis] = field(default_factory=list)

    @property
    def accuracy_rate(self) -> float:
        if self.total_score <= 0:
            return 0.0
        return round(self.student_score / self.total_score, 3)

    @property
    def mastered_count(self) -> int:
        return sum(1 for kp in self.kp_breakdown if kp.weakness_level == "mastered")

    @property
    def weak_kp_count(self) -> int:
        return sum(1 for kp in self.kp_breakdown if kp.weakness_level in ("moderate", "mild"))

    @property
    def critical_kp_count(self) -> int:
        return sum(1 for kp in self.kp_breakdown if kp.weakness_level == "critical")