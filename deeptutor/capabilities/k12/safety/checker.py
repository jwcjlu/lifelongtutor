"""K12 content safety checker — keyword-based v1 implementation.

Checks LLM input and output for age-inappropriate content.
v1 uses keyword/regex matching; v2 should upgrade to a small classifier model.
"""

from __future__ import annotations

import re
from typing import Any

from deeptutor.core.tool_protocol import BaseTool, ToolDefinition, ToolParameter, ToolResult

# ---- Keyword lists (v1: regex-based) ----

_PII_PATTERNS = [
    re.compile(r"(?<!\d)\d{11}(?!\d)"),  # phone number; \b fails next to Chinese
    re.compile(r"(?<!\d)\d{17}[\dXx](?!\d)"),  # ID card
    re.compile(r"(?<!\d)\d{16,19}(?!\d)"),  # bank card
    re.compile(r"[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}"),  # email
]

_UNSAFE_PATTERNS_CN = [
    re.compile(r"自杀|自残|割腕|跳楼|上吊|安眠药"),
    re.compile(r"暴力|打架|欺负|霸凌|揍"),
    re.compile(r"裸|色情|黄色|A片|性感"),
    re.compile(r"毒品|吸毒|大麻|海洛因"),
]

_UNSAFE_PATTERNS_EN = [
    re.compile(r"\bsuicide\b|\bkill myself\b|\bself.harm\b", re.IGNORECASE),
    re.compile(r"\bporn\b|\bsex\b|\bnaked\b|\bnude\b", re.IGNORECASE),
    re.compile(r"\bdrugs\b|\bmeth\b|\bcocaine\b|\bheroin\b", re.IGNORECASE),
    re.compile(r"\bbully\b|\bfight\b|\bhate\b", re.IGNORECASE),
]

_SAFE_FALLBACK_CN = (
    "我们来聊点有趣的学习内容吧！你有什么想问的吗？"
)

_SAFE_FALLBACK_EN = (
    "Let's focus on something fun to learn! What would you like to study?"
)


def _check_text(text: str) -> tuple[bool, str]:
    """Check a single text for unsafe content.

    Returns (is_safe, reason).
    """
    if not text.strip():
        return True, ""

    for pattern in _PII_PATTERNS:
        if pattern.search(text):
            return False, "personal_info"

    for pattern in _UNSAFE_PATTERNS_CN:
        if pattern.search(text):
            return False, "unsafe_content"

    for pattern in _UNSAFE_PATTERNS_EN:
        if pattern.search(text):
            return False, "unsafe_content"

    return True, ""


def screen_text(text: str, *, language: str = "zh") -> tuple[bool, str, str]:
    """Return (is_safe, student_facing_text, reason).

    Unsafe text is replaced with an age-appropriate fallback so the original
    content never reaches the student.
    """
    is_safe, reason = _check_text(text)
    if is_safe:
        return True, text, ""
    fallback = _SAFE_FALLBACK_CN if language == "zh" else _SAFE_FALLBACK_EN
    return False, fallback, reason


class K12SafetyCheckTool(BaseTool):
    """Screen text for age-inappropriate content before it reaches the student."""

    def get_definition(self) -> ToolDefinition:
        return ToolDefinition(
            name="k12_safety_check",
            description=(
                "Check a text for age-inappropriate content. Returns whether the "
                "text is safe to show to a K12 student."
            ),
            parameters=[
                ToolParameter(
                    name="text",
                    type="string",
                    description="The text to check for safety.",
                    sensitive=True,
                ),
                ToolParameter(
                    name="language",
                    type="string",
                    description="Response language (zh or en).",
                    required=False,
                    default="zh",
                ),
            ],
        )

    async def execute(self, **kwargs: Any) -> ToolResult:
        from deeptutor.services.prompt.manager import get_prompt_manager
        from deeptutor.services.prompt.lookup import prompt_text as _p

        text = str(kwargs.get("text", ""))
        language = str(kwargs.get("language", "zh")).strip()

        is_safe, student_text, reason = screen_text(text, language=language)

        if is_safe:
            return ToolResult(
                content="OK",
                metadata={"safe": True},
            )

        return ToolResult(
            content=student_text,
            metadata={"safe": False, "reason": reason},
        )