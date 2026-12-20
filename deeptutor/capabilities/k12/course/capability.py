"""K12 Course capability — textbook-based curriculum navigation.

Senses the student's grade, subject, and progress. Recommends the next
lesson and hands off to k12_lesson for teaching.

Extends the course_study pattern from DeepTutor core.
"""

from __future__ import annotations

from deeptutor.core.capability_protocol import TurnCapability
from deeptutor.core.context import UnifiedContext
from deeptutor.core.stream import StreamEvent
from deeptutor.runtime.bootstrap.builtin_capabilities import builtin_capability_manifest
from deeptutor.runtime.stream_bus import StreamBus


class K12CourseCapability(TurnCapability):
    """K12 curriculum-aware course navigation.

    Differs from course_study:
    - Data source is grade-level textbook knowledge trees
    - Supports multi-textbook enrollment per student
    - Hands off to k12_lesson for persona-driven teaching
    """

    manifest = builtin_capability_manifest("k12_course")

    async def run(self, context: UnifiedContext, stream: StreamBus) -> None:
        """Sense state, recommend next action, hand off to k12_lesson."""
        async with stream.stage("sensing", source="k12_course"):
            await stream.emit(
                StreamEvent(
                    type="progress",
                    source="k12_course",
                    stage="sensing",
                    content="正在查看你的学习情况...",
                )
            )

        # Check what textbooks the student is enrolled in
        from deeptutor.k12.curriculum_model import list_textbooks, mastery_path_id_for
        from deeptutor.learning.storage import LearningStore
        from deeptutor.learning.policy import map_summary

        store = LearningStore()
        enrolled = []
        for tb in list_textbooks():
            path_id = mastery_path_id_for(tb.id)
            progress = store.load(path_id)
            if progress is not None and progress.modules:
                summary = map_summary(progress)
                enrolled.append(
                    {
                        "id": tb.id,
                        "name": tb.name,
                        "subject": tb.subject,
                        "grade": tb.grade,
                        "path_id": path_id,
                        "mastered": summary.get("mastered_knowledge_points", 0),
                        "total": summary.get("total_knowledge_points", 0),
                    }
                )

        grade = context.metadata.get("k12_grade") or context.metadata.get("grade")
        subject = context.metadata.get("k12_subject") or context.metadata.get("subject")

        async with stream.stage("recommending", source="k12_course"):
            if not enrolled:
                # No enrollment: recommend textbook selection
                await stream.emit(
                    StreamEvent(
                        type="content",
                        source="k12_course",
                        stage="recommending",
                        content=(
                            "你还没有开始学习任何教材呢！\n"
                            "请先选择一本教材开始学习。"
                        ),
                        metadata={
                            "action": "select_textbook",
                            "available_textbooks": [
                                {"id": tb.id, "name": tb.name, "subject": tb.subject, "grade": tb.grade}
                                for tb in list_textbooks(subject=subject, grade=grade)
                            ],
                        },
                    )
                )
                return

            # Hand off to the active textbook's k12_lesson
            active_id = str(
                context.metadata.get("k12_active_textbook_id")
                or context.metadata.get("mastery_path_id")
                or ""
            ).strip()

            # Find matching enrolled textbook
            active = None
            for e in enrolled:
                if active_id and (e["id"] == active_id or e["path_id"] == active_id):
                    active = e
                    break
            if active is None and enrolled:
                active = enrolled[0]

            if active:
                context.metadata["mastery_path_id"] = active["path_id"]
                context.metadata["k12_mode"] = True
                context.metadata["k12_active_textbook_id"] = active["id"]

        async with stream.stage("handing_off", source="k12_course"):
            if active:
                await stream.emit(
                    StreamEvent(
                        type="content",
                        source="k12_course",
                        stage="handing_off",
                        content=(
                            f"继续学习《{active['name']}》！"
                            f"已掌握 {active['mastered']}/{active['total']} 个知识点。"
                        ),
                        metadata={
                            "action": "k12_lesson",
                            "mastery_path_id": active["path_id"],
                            "textbook_id": active["id"],
                            "enrolled_textbooks": enrolled,
                        },
                    )
                )
                from deeptutor.capabilities.k12.lesson.capability import K12LessonCapability

                await K12LessonCapability().run(context, stream)


__all__ = ["K12CourseCapability"]