"""Subject-specific error lecture styles for K12 tutoring."""

from __future__ import annotations

from dataclasses import dataclass, field


@dataclass(frozen=True, slots=True)
class ExplanationStep:
    order: int
    step_type: str
    instruction: str


@dataclass(frozen=True, slots=True)
class SubjectTeachingStyle:
    subject: str
    error_analysis_focus: list[str] = field(default_factory=list)
    explanation_strategy: str = "step_decompose"
    explanation_structure: list[ExplanationStep] = field(default_factory=list)


MATH_STYLE = SubjectTeachingStyle(
    subject="math",
    error_analysis_focus=[
        "calculation_step",
        "concept_misunderstanding",
        "wrong_formula",
        "careless",
        "strategy_error",
    ],
    explanation_strategy="step_decompose",
    explanation_structure=[
        ExplanationStep(1, "error_location", "指出具体哪一步错了，为什么这步是关键"),
        ExplanationStep(2, "knowledge_recall", "回顾这道题涉及的公式/定理/概念"),
        ExplanationStep(3, "principle_explain", "从原理层面讲清楚正确做法"),
        ExplanationStep(4, "worked_example", "完整演示一遍正确解法，标注每一步的依据"),
        ExplanationStep(5, "variant_practice", "给一道条件稍有不同的同类题让学生立即练习"),
        ExplanationStep(6, "self_check_hint", "教学生做完后怎么自己检查"),
    ],
)

CHINESE_STYLE = SubjectTeachingStyle(
    subject="chinese",
    error_analysis_focus=[
        "comprehension_gap",
        "expression_error",
        "context_misread",
        "key_detail_missed",
        "structure_weak",
    ],
    explanation_strategy="context_expand",
    explanation_structure=[
        ExplanationStep(1, "error_location", "指出理解偏差出现在文章的哪个位置"),
        ExplanationStep(2, "context_expand", "回到原文，扩大上下文范围重新解读"),
        ExplanationStep(3, "principle_explain", "讲解这类题型的答题思路"),
        ExplanationStep(4, "worked_example", "给出一个完整的正确答案并标注得分点"),
        ExplanationStep(5, "common_pitfall", "指出同类题型常见的理解误区"),
        ExplanationStep(6, "variant_practice", "给一段同类文本，练习同样的题型"),
    ],
)

ENGLISH_STYLE = SubjectTeachingStyle(
    subject="english",
    error_analysis_focus=[
        "grammar_rule",
        "vocabulary_gap",
        "tense_error",
        "word_order",
        "reading_comprehension",
        "spelling",
    ],
    explanation_strategy="rule_exemplify",
    explanation_structure=[
        ExplanationStep(1, "error_location", "指出哪个词或哪个结构错了"),
        ExplanationStep(2, "principle_explain", "用一两句话讲清语法规则"),
        ExplanationStep(3, "worked_example", "给出正确句子和一个结构相同的正例"),
        ExplanationStep(4, "common_pitfall", "给出一个典型错句让学生辨别"),
        ExplanationStep(5, "variant_practice", "给一个类似语境的填空或改错题"),
    ],
)

SCIENCE_STYLE = SubjectTeachingStyle(
    subject="science",
    error_analysis_focus=[
        "causal_reasoning",
        "observation_miss",
        "variable_confusion",
        "conclusion_jump",
        "terminology_error",
    ],
    explanation_strategy="inquiry_guided",
    explanation_structure=[
        ExplanationStep(1, "error_location", "指出推理的哪个环节出了问题"),
        ExplanationStep(2, "knowledge_recall", "回顾相关的科学概念或定律"),
        ExplanationStep(3, "principle_explain", "按观察、假设、验证、结论的顺序讲解"),
        ExplanationStep(4, "worked_example", "用另一个类似现象演示正确推理"),
        ExplanationStep(5, "self_check_hint", "提醒学生检查结论能否解释全部现象"),
        ExplanationStep(6, "variant_practice", "给一个新现象，让学生独立完成推理"),
    ],
)

_STYLES = {
    "math": MATH_STYLE,
    "chinese": CHINESE_STYLE,
    "english": ENGLISH_STYLE,
    "science": SCIENCE_STYLE,
}


def get_subject_style(subject: str) -> SubjectTeachingStyle:
    return _STYLES.get(subject, MATH_STYLE)


def build_lecture_outline(
    *,
    subject: str,
    question_preview: str,
    student_answer: str,
    correct_answer: str,
    error_type: str,
) -> dict:
    style = get_subject_style(subject)
    return {
        "subject": style.subject,
        "strategy": style.explanation_strategy,
        "question_preview": question_preview,
        "student_answer": student_answer,
        "correct_answer": correct_answer,
        "error_type": error_type,
        "steps": [
            {
                "order": step.order,
                "step_type": step.step_type,
                "instruction": step.instruction,
            }
            for step in style.explanation_structure
        ],
    }
