"""K12 exam analysis pipeline: KP mapping, diagnosis, and consolidation plan."""

from __future__ import annotations


def test_map_question_to_textbook_knowledge_point():
    from deeptutor.capabilities.k12.exam.mapper import map_question_to_kp

    mapped = map_question_to_kp(
        textbook_id="pep-math-g3-a",
        question_text="2分 = （ ）秒",
        hint="时间单位的换算",
    )
    assert mapped is not None
    assert mapped["kp_id"] == "pep-m3-u1-k2"
    assert mapped["confidence"] >= 0.5


def test_map_unknown_question_returns_none():
    from deeptutor.capabilities.k12.exam.mapper import map_question_to_kp

    mapped = map_question_to_kp(
        textbook_id="pep-math-g3-a",
        question_text="这是一道完全无关的题目xyz",
    )
    assert mapped is None


def test_diagnose_exam_builds_weakness_heatmap():
    from deeptutor.capabilities.k12.exam.diagnoser import diagnose_exam

    report = diagnose_exam(
        student_id="stu-1",
        textbook_id="pep-math-g3-a",
        exam_title="三年级数学期中考试",
        exam_date="2026-12-15",
        items=[
            {
                "question_id": "q1",
                "question_text": "秒针走一圈是多少秒？",
                "student_answer": "60",
                "correct_answer": "60",
                "kp_hint": "认识秒",
            },
            {
                "question_id": "q2",
                "question_text": "2分 = （ ）秒",
                "student_answer": "100",
                "correct_answer": "120",
                "kp_hint": "时间单位的换算",
            },
            {
                "question_id": "q3",
                "question_text": "1分30秒 = （ ）秒",
                "student_answer": "80",
                "correct_answer": "90",
                "kp_hint": "时间单位的换算",
            },
        ],
    )
    assert report.student_score == 1
    assert report.total_score == 3
    by_id = {kp.kp_id: kp for kp in report.kp_breakdown}
    assert by_id["pep-m3-u1-k1"].weakness_level == "mastered"
    assert by_id["pep-m3-u1-k2"].weakness_level == "critical"
    assert report.critical_kp_count == 1


def test_consolidation_plan_prioritizes_critical_kps():
    from deeptutor.capabilities.k12.exam.diagnoser import diagnose_exam
    from deeptutor.capabilities.k12.exam.planner import build_consolidation_plan

    report = diagnose_exam(
        student_id="stu-1",
        textbook_id="pep-math-g3-a",
        exam_title="单元练习",
        exam_date="2026-12-15",
        items=[
            {
                "question_id": "q1",
                "question_text": "2分 = （ ）秒",
                "student_answer": "100",
                "correct_answer": "120",
                "kp_hint": "时间单位的换算",
            },
            {
                "question_id": "q2",
                "question_text": "秒针走一圈是多少秒？",
                "student_answer": "60",
                "correct_answer": "60",
                "kp_hint": "认识秒",
            },
        ],
    )
    plan = build_consolidation_plan(report)
    assert plan.immediate_actions
    assert plan.immediate_actions[0].kp_id == "pep-m3-u1-k2"
    assert plan.immediate_actions[0].priority == 1
    assert plan.immediate_actions[0].action_type in {"relearn", "practice", "retest"}
    mastered_ids = {action.kp_id for action in plan.immediate_actions}
    assert "pep-m3-u1-k1" not in mastered_ids
