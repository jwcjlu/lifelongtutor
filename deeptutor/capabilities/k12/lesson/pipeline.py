"""K12 Lesson pipeline — extends MasteryLoopPipeline with persona-aware prompting.

The K12 loop uses the same agent loop engine as mastery, but opens the
system prompt with the teacher persona and K12 safety guardrails instead
of the mastery tutor protocol.

What is deliberately reused:
- The full mastery tool surface (status/quiz/grade/build/...)
- The AgentLoop execution engine
- Lesson preparation and evidence delivery
- Deferred tool management

What is changed:
- Foundation blocks come from the K12 prompt pack
- Teacher persona is front-loaded in the system prompt
- Age-appropriate guardrails are stated once, at the top
"""

from __future__ import annotations

from deeptutor.capabilities.k12.lesson.loop import (
    _age_guardrails,
    _resolve_teacher_persona,
)
from deeptutor.capabilities.mastery.pipeline import (
    MasteryLoopPipeline,
    MasteryPromptAssembler,
)
from deeptutor.core.context import UnifiedContext
from deeptutor.agents.loop.prompt_blocks import PromptBlock


class K12PromptAssembler(MasteryPromptAssembler):
    """Replace the mastery tutor blocks with K12 persona-driven ones."""

    def foundation_blocks(self, context: UnifiedContext) -> list[PromptBlock]:
        persona = _resolve_teacher_persona(context)
        guardrails = _age_guardrails(context)

        return [
            PromptBlock("k12_persona", persona),
            PromptBlock("k12_guardrails", guardrails),
            PromptBlock("k12_runtime", self._runtime_context_block()),
            PromptBlock("k12_playbook", self._t("playbook")),
        ]


class K12LoopPipeline(MasteryLoopPipeline):
    """A mastery tutoring turn with K12 persona and safety hooks.

    Same engine, same tool surface, different system prompt.
    """

    prompt_module = "k12"
    prompt_agent = "k12_lesson"
    prompt_base_module = "k12"
    prompt_base_agent = "k12_lesson"
    prompt_assembler_class = K12PromptAssembler

    def _compose_enabled_tools(self, context):
        """Include mastery_build and mastery_revise for outline generation."""
        tools = super()._compose_enabled_tools(context)
        # K12 lessons need mastery_build and mastery_revise for
        # the mastery path outline (精通之路) workflow.
        # The LLM uses these tools to build the knowledge tree
        # automatically from textbook materials.
        return tools

    def _build_system_prompt(self, enabled_tools, context, *, include_tool_manifest=True):
        prompt = super()._build_system_prompt(
            enabled_tools, context, include_tool_manifest=include_tool_manifest
        )
        return prompt