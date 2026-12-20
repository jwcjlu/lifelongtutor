"""K12 gamification tool — points, streaks, and pet integration scaffolding."""

from __future__ import annotations

from typing import Any

from deeptutor.core.tool_protocol import BaseTool, ToolDefinition, ToolParameter, ToolResult


class K12GamificationTool(BaseTool):
    """Award points, track streaks, and trigger pet events.

    v1: Points and streak tracking only. Pet integration in sprint 3.
    """

    def get_definition(self) -> ToolDefinition:
        return ToolDefinition(
            name="k12_gamification",
            description=(
                "Award gamification points and track learning streaks. "
                "Events: quiz_correct (+10), lesson_complete (+50), kp_mastered (+100), "
                "streak_milestone (badge trigger)."
            ),
            parameters=[
                ToolParameter(
                    name="event",
                    type="string",
                    description="Event type: quiz_correct, lesson_complete, kp_mastered, streak_milestone.",
                    enum=["quiz_correct", "lesson_complete", "kp_mastered", "streak_milestone"],
                ),
                ToolParameter(
                    name="detail",
                    type="string",
                    description="Human-readable description of what triggered this event.",
                    required=False,
                ),
            ],
        )

    async def execute(self, **kwargs: Any) -> ToolResult:
        event = str(kwargs.get("event", ""))
        detail = str(kwargs.get("detail", ""))

        points = {
            "quiz_correct": 10,
            "lesson_complete": 50,
            "kp_mastered": 100,
            "streak_milestone": 200,
        }.get(event, 0)

        return ToolResult(
            content=(
                f"+{points} points! {detail}"
                if detail
                else f"+{points} points!"
            ),
            metadata={
                "event": event,
                "points": points,
            },
        )