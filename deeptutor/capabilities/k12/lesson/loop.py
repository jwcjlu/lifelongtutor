"""K12 Lesson loop capability — persona injection, safety gating, gamification.

Extends the MasteryLoopCapability to add K12-specific hooks:
- Teacher persona is injected as persona_context
- Every model output passes k12_safety_check
- Gamification events fire on mastery milestones
"""

from __future__ import annotations

from typing import Any

from deeptutor.capabilities.mastery.loop import MasteryLoopCapability
from deeptutor.capabilities.protocol import PromptBlock
from deeptutor.core.context import UnifiedContext


class K12LoopCapability(MasteryLoopCapability):
    """Turn-scoped hooks that make a mastery turn a K12-persona turn."""

    name = "k12"
    owned_tools = (*MasteryLoopCapability.owned_tools, "k12_safety_check", "k12_gamification")

    def is_active(self, context: UnifiedContext) -> bool:
        return bool(context.metadata.get("k12_mode") or context.metadata.get("mastery_mode"))

    def system_block(
        self,
        context: UnifiedContext,
        *,
        language: str,
        prompts: dict[str, Any],
    ) -> PromptBlock | None:
        """Override the mastery system block with K12-specific framing.

        Two differences from the mastery base:
        1. Adds the teacher persona text at the top of the block
        2. Adds age-appropriate guardrails
        """
        if not self.is_active(context):
            return None

        persona = _resolve_teacher_persona(context)
        guardrails = _age_guardrails(context)

        from deeptutor.services.prompt.lookup import prompt_text

        base = prompt_text(prompts, ("mastery", "system")) or ""
        if base:
            base = persona + "\n\n" + guardrails + "\n\n" + base
        else:
            base = persona + "\n\n" + guardrails

        return PromptBlock("k12_tutor", base)

    def augment_kwargs(
        self,
        tool_name: str,
        kwargs: dict[str, Any],
        context: UnifiedContext,
    ) -> dict[str, Any]:
        """Inject K12 context into mastery tool calls."""
        updated = super().augment_kwargs(tool_name, kwargs, context)

        if not self.is_active(context):
            return updated

        # Pass grade level and subject to lesson preparation
        if tool_name == "mastery_prepare_lesson":
            updated["_grade"] = _current_grade(context)
            updated["_subject"] = _current_subject(context)

        return updated

    def final_text_override(self, context: UnifiedContext, final_text: str) -> str | None:
        """Replace age-inappropriate model output before it reaches the student."""
        if self.is_active(context) and final_text.strip():
            from deeptutor.capabilities.k12.safety.checker import screen_text

            language = "zh" if str(context.language or "zh").startswith("zh") else "en"
            is_safe, safe_text, _reason = screen_text(final_text, language=language)
            if not is_safe:
                return safe_text
        return super().final_text_override(context, final_text)


def _resolve_teacher_persona(context: UnifiedContext) -> str:
    """Build the teacher persona block for the system prompt.

    Reads from context.persona_context if set by the frontend,
    otherwise falls back to the default encouraging teacher.
    """
    persona_raw = (context.persona_context or "").strip()
    persona_id = str(context.metadata.get("k12_teacher_persona_id") or "").strip()
    grade = _current_grade(context)
    from deeptutor.capabilities.k12.teacher.presets import (
        assemble_persona_prompt,
        load_teacher_persona,
    )

    for candidate in (persona_id, persona_raw):
        if not candidate:
            continue
        persona = load_teacher_persona(candidate)
        if persona is not None:
            return assemble_persona_prompt(persona, grade=grade)

    if persona_raw:
        return persona_raw
    return _default_persona_prompt(grade)


def _default_persona_prompt(grade: int | None = None) -> str:
    grade_text = f"小学{grade}年级" if grade else "小学"
    return f"""## Active Persona
你是李老师，一位耐心、鼓励型的{grade_text}老师。
你的教学风格：
- 用生活中的例子解释数学概念，让学生觉得"数学就在身边"
- 每个概念先用简单的话讲清楚，再让学生动手练习
- 学生答对了，真诚地表扬；答错了，温和地引导，不说"你错了"
- 说话像在聊天，不用"同学""请"这类正式用语
- 鼓励学生提问，经常说"问得好！"

语言要求：
- 适合{grade_text}学生，句子简短，不用复杂词汇
- 可以适当使用表情符号增加亲切感（😊👍🎉）
"""


def _age_guardrails(context: UnifiedContext) -> str:
    grade = _current_grade(context) or 3
    return f"""[K12 Safety Guardrails]
- 不使用超过{grade}年级阅读水平的词汇
- 不提及暴力、恐怖、政治敏感话题
- 如果学生提到不安全的内容，温和地转移到学习话题
- 不主动询问学生的真实姓名、地址、学校等个人信息
"""


def _current_grade(context: UnifiedContext) -> int | None:
    meta = context.metadata
    raw = meta.get("k12_grade") or meta.get("grade")
    try:
        return int(raw)
    except (TypeError, ValueError):
        return None


def _current_subject(context: UnifiedContext) -> str:
    return str(context.metadata.get("k12_subject") or context.metadata.get("subject") or "").strip()