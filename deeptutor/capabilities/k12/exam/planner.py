"""Generate a consolidation plan from an exam diagnosis report."""

from __future__ import annotations

from dataclasses import dataclass, field

from deeptutor.capabilities.k12.exam.diagnosis import ExamDiagnosisReport

_PRIORITY = {"critical": 1, "moderate": 2, "mild": 3}
_ACTION = {"critical": "relearn", "moderate": "practice", "mild": "retest"}
_MINUTES = {"critical": 25, "moderate": 20, "mild": 15}
_QUIZ_COUNT = {"critical": 5, "moderate": 4, "mild": 3}


@dataclass
class StudyAction:
    action_type: str
    kp_id: str
    kp_name: str
    priority: int
    description: str
    suggested_minutes: int
    quiz_count: int


@dataclass
class ConsolidationPlan:
    diagnosis_id: str
    immediate_actions: list[StudyAction] = field(default_factory=list)
    review_schedule: list[dict] = field(default_factory=list)
    target_complete_date: str = ""


def build_consolidation_plan(report: ExamDiagnosisReport) -> ConsolidationPlan:
    actions: list[StudyAction] = []
    for kp in report.kp_breakdown:
        level = kp.weakness_level
        if level == "mastered":
            continue
        actions.append(
            StudyAction(
                action_type=_ACTION[level],
                kp_id=kp.kp_id,
                kp_name=kp.kp_name,
                priority=_PRIORITY[level],
                description=f"巩固薄弱知识点：{kp.kp_name}",
                suggested_minutes=_MINUTES[level],
                quiz_count=_QUIZ_COUNT[level],
            )
        )
    actions.sort(key=lambda item: (item.priority, item.kp_id))
    return ConsolidationPlan(
        diagnosis_id=f"{report.student_id}:{report.textbook_id}:{report.exam_date}",
        immediate_actions=actions,
        target_complete_date=report.exam_date,
    )
