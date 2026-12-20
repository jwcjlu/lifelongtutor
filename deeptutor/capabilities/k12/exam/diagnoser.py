"""Build an exam diagnosis report from graded question items."""

from __future__ import annotations

from collections import defaultdict

from deeptutor.capabilities.k12.exam.diagnosis import (
    DiagnosedError,
    ExamDiagnosisReport,
    KpDiagnosis,
)
from deeptutor.capabilities.k12.exam.mapper import map_question_to_kp
from deeptutor.learning.models import ErrorType


def diagnose_exam(
    *,
    student_id: str,
    textbook_id: str,
    exam_title: str,
    exam_date: str,
    items: list[dict],
) -> ExamDiagnosisReport:
    grouped: dict[str, dict] = defaultdict(
        lambda: {"kp_name": "", "total": 0, "correct": 0, "errors": []}
    )
    correct_count = 0
    for item in items:
        mapped = map_question_to_kp(
            textbook_id=textbook_id,
            question_text=str(item.get("question_text") or ""),
            hint=str(item.get("kp_hint") or ""),
        )
        kp_id = mapped["kp_id"] if mapped else "unmapped"
        kp_name = mapped["kp_name"] if mapped else "未映射知识点"
        bucket = grouped[kp_id]
        bucket["kp_name"] = kp_name
        bucket["total"] += 1
        student_answer = str(item.get("student_answer") or "").strip()
        correct_answer = str(item.get("correct_answer") or "").strip()
        if student_answer == correct_answer:
            bucket["correct"] += 1
            correct_count += 1
            continue
        bucket["errors"].append(
            DiagnosedError(
                question_id=str(item.get("question_id") or ""),
                question_preview=str(item.get("question_text") or "")[:80],
                student_answer=student_answer,
                correct_answer=correct_answer,
                error_type=ErrorType.APPLICATION_ERROR,
            )
        )

    breakdown = [
        KpDiagnosis(
            kp_id=kp_id,
            kp_name=data["kp_name"],
            total_questions=data["total"],
            correct=data["correct"],
            errors=data["errors"],
        )
        for kp_id, data in grouped.items()
    ]
    return ExamDiagnosisReport(
        student_id=student_id,
        textbook_id=textbook_id,
        exam_title=exam_title,
        exam_date=exam_date,
        total_score=len(items),
        student_score=correct_count,
        kp_breakdown=breakdown,
    )
