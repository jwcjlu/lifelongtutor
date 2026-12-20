"""Build subject-styled error lecture cards for K12 review."""

from __future__ import annotations

import re
from typing import Any

from deeptutor.capabilities.k12.exam.subject_style import get_subject_style

_ADDITION = re.compile(r"(\d+)\s*\+\s*(\d+)")


def build_variant_practice(
    *,
    question_preview: str,
    correct_answer: str,
    subject: str,
) -> dict[str, str]:
    match = _ADDITION.search(question_preview)
    if match:
        left = int(match.group(1)) + 1
        right = int(match.group(2))
        return {
            "prompt": f"{left} + {right} = ?",
            "expected_answer": str(left + right),
        }
    return {
        "prompt": f"请独立完成一道与「{question_preview}」同类的{subject}题。",
        "expected_answer": correct_answer,
    }


def _step_content(
    *,
    step_type: str,
    instruction: str,
    question_preview: str,
    student_answer: str,
    correct_answer: str,
    error_type: str,
    kp_id: str,
    subject: str,
) -> str:
    if step_type == "error_location":
        return (
            f"这道题是「{question_preview}」。你的答案是 {student_answer}，"
            f"正确答案是 {correct_answer}。{instruction}。"
        )
    if step_type in {"knowledge_recall", "context_expand"}:
        return f"这道题对应知识点 {kp_id or '当前单元'}。{instruction}。"
    if step_type == "principle_explain":
        return f"错误类型是 {error_type or '待分析'}。{instruction}。"
    if step_type == "worked_example":
        return f"正确做法要从 {correct_answer} 出发完整演示。{instruction}。"
    if step_type == "common_pitfall":
        return f"同类题里容易再犯「{error_type or '同类错误'}」。{instruction}。"
    if step_type == "self_check_hint":
        return f"做完后用 {correct_answer} 对照检查。{instruction}。"
    if step_type == "variant_practice":
        return f"请独立完成一道与「{question_preview}」同类的{subject}题。{instruction}。"
    return f"{instruction}。题目：{question_preview}。"


def build_error_lecture(
    *,
    subject: str,
    question_preview: str,
    student_answer: str,
    correct_answer: str,
    error_type: str,
    kp_id: str = "",
) -> dict[str, Any]:
    style = get_subject_style(subject)
    steps = []
    for step in style.explanation_structure:
        steps.append(
            {
                "order": step.order,
                "step_type": step.step_type,
                "instruction": step.instruction,
                "content": _step_content(
                    step_type=step.step_type,
                    instruction=step.instruction,
                    question_preview=question_preview,
                    student_answer=student_answer,
                    correct_answer=correct_answer,
                    error_type=error_type,
                    kp_id=kp_id,
                    subject=style.subject,
                ),
            }
        )
    return {
        "subject": style.subject,
        "strategy": style.explanation_strategy,
        "question_preview": question_preview,
        "student_answer": student_answer,
        "correct_answer": correct_answer,
        "error_type": error_type,
        "kp_id": kp_id,
        "steps": steps,
        "variant": build_variant_practice(
            question_preview=question_preview,
            correct_answer=correct_answer,
            subject=style.subject,
        ),
    }
