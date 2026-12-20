"""K12 course tools — textbook listing, enrollment, status, and knowledge-point search."""

from __future__ import annotations

import asyncio
from functools import partial
from typing import Any

from deeptutor.core.tool_protocol import BaseTool, ToolDefinition, ToolParameter, ToolResult
from deeptutor.k12 import (
    list_textbooks,
    mastery_path_id_for,
    search_kp,
    textbook_modules,
)


class K12TextbookListTool(BaseTool):
    def get_definition(self) -> ToolDefinition:
        return ToolDefinition(
            name="k12_textbook_list",
            description=(
                "List available K12 textbooks, optionally filtered by subject and grade. "
                "Returns id, name, publisher, unit count, and knowledge point count for each."
            ),
            parameters=[
                ToolParameter(
                    name="subject",
                    type="string",
                    description="Filter by subject: math, chinese, english, science.",
                    required=False,
                ),
                ToolParameter(
                    name="grade",
                    type="integer",
                    description="Filter by grade: 1-6.",
                    required=False,
                ),
            ],
        )

    async def execute(self, **kwargs: Any) -> ToolResult:
        subject = kwargs.get("subject")
        grade = kwargs.get("grade")
        if isinstance(grade, float):
            grade = int(grade)

        textbooks = list_textbooks(subject=subject, grade=grade)
        if not textbooks:
            return ToolResult(
                content="No textbooks found for the given filters.",
                metadata={"textbooks": []},
            )

        items = []
        for tb in textbooks:
            modules = textbook_modules(tb.id)
            kp_count = sum(len(m.knowledge_points) for m in modules)
            items.append(
                {
                    "id": tb.id,
                    "name": tb.name,
                    "subject": tb.subject,
                    "grade": tb.grade,
                    "semester": tb.semester,
                    "publisher": tb.publisher,
                    "description": tb.description,
                    "units": len(modules),
                    "knowledge_points": kp_count,
                }
            )

        text_lines = [f"Found {len(items)} textbook(s):"]
        for item in items:
            text_lines.append(
                f"- [{item['id']}] {item['name']} ({item['publisher']}) "
                f"— {item['units']} units, {item['knowledge_points']} knowledge points"
            )

        return ToolResult(
            content="\n".join(text_lines),
            metadata={"textbooks": items},
        )


class K12TextbookEnrollTool(BaseTool):
    def get_definition(self) -> ToolDefinition:
        return ToolDefinition(
            name="k12_textbook_enroll",
            description=(
                "Enroll a student in a textbook, creating a mastery path for tracking "
                "their learning progress through its knowledge points."
            ),
            parameters=[
                ToolParameter(
                    name="textbook_id",
                    type="string",
                    description="The textbook id from k12_textbook_list.",
                ),
            ],
        )

    async def execute(self, **kwargs: Any) -> ToolResult:
        textbook_id = str(kwargs.get("textbook_id", ""))
        if not textbook_id:
            return ToolResult(content="textbook_id is required.", success=False)

        from deeptutor.k12 import Textbook

        tb = Textbook.load(textbook_id)
        if tb is None:
            return ToolResult(
                content=f"Unknown textbook: {textbook_id}",
                success=False,
            )

        from deeptutor.learning.storage import LearningStore
        from deeptutor.learning.models import KnowledgePoint, KnowledgeType, LearningModule

        store = LearningStore()
        modules = textbook_modules(textbook_id)
        path_id = mastery_path_id_for(textbook_id)

        existing = store.load(path_id)
        if existing is not None and existing.modules:
            return ToolResult(
                content=f"This textbook ({tb.name}) already has a learning path ({path_id}). "
                f"Use k12_textbook_status to check progress.",
                metadata={"path_id": path_id, "status": "existing"},
            )

        # Seed the learning path with the YAML curriculum structure.
        # The LLM can later refine it with mastery_build / mastery_revise
        # during the actual teaching session (精通之路 workflow).
        def build(tx):
            tx.progress.name = tb.name
            tx.progress.book_id = path_id
            for mod in modules:
                kps = [
                    KnowledgePoint(
                        id=kp["kp_id"],
                        name=kp["name"],
                        type=KnowledgeType(kp.get("type", "concept")),
                        module_id=mod.id,
                        prerequisite_ids=kp.get("prerequisite_ids", []),
                    )
                    for kp in mod.knowledge_points
                ]
                tx.progress.modules.append(
                    LearningModule(
                        id=mod.id,
                        name=mod.name,
                        order=mod.order,
                        knowledge_points=kps,
                    )
                )
            tx.emit("path.created", {})

        # Build the path metadata as a MasteryTopic so the mastery
        # engine recognizes it as a goal-driven path.
        from deeptutor.learning.models import MasteryTopic, TopicMetadata, TopicSource, TopicSourceKind

        topic = MasteryTopic(
            metadata=TopicMetadata(
                path_id=path_id,
                goal=f"学完《{tb.name}》的全部知识点",
                description=tb.description,
                created_at=time(),
                updated_at=time(),
            ),
            sources=[
                TopicSource(
                    id=f"curriculum:{tb.id}",
                    kind=TopicSourceKind.CURRICULUM,
                    source_id=tb.id,
                    label=tb.name,
                    excerpt=f"年级：{tb.grade}年级 · 学科：{tb.subject} · 出版社：{tb.publisher} · 共{len(modules)}个单元",
                    position=0,
                    available=True,
                )
            ],
        )

        await asyncio.to_thread(store.mutate, path_id, build)
        await asyncio.to_thread(store.upsert_topic, topic)

        await asyncio.to_thread(partial(store.mutate, path_id, build, create=True))

        from deeptutor.k12.profile import current_student_id, get_student_profile_store

        profile_store = get_student_profile_store()
        student_id = current_student_id()
        if profile_store.load(student_id) is None:
            profile_store.upsert(user_id=student_id, nickname="", grade=tb.grade)
        profile_store.enroll(student_id, textbook_id)

        kp_total = sum(len(m.knowledge_points) for m in modules)
        return ToolResult(
            content=(
                f"Enrolled in {tb.name} ({path_id}). "
                f"{len(modules)} units, {kp_total} knowledge points ready."
            ),
            metadata={
                "path_id": path_id,
                "textbook_id": tb.id,
                "textbook_name": tb.name,
                "units": len(modules),
                "total_knowledge_points": kp_total,
            },
        )


class K12TextbookStatusTool(BaseTool):
    def get_definition(self) -> ToolDefinition:
        return ToolDefinition(
            name="k12_textbook_status",
            description="View a student's progress across all enrolled textbooks.",
            parameters=[],
        )

    async def execute(self, **kwargs: Any) -> ToolResult:
        from deeptutor.learning.storage import LearningStore
        from deeptutor.learning.policy import map_summary

        store = LearningStore()
        results = []
        for tb in list_textbooks():
            path_id = mastery_path_id_for(tb.id)
            progress = store.load(path_id)
            if progress is None or not progress.modules:
                continue
            summary = map_summary(progress)
            mastered = summary.get("mastered_knowledge_points", 0)
            total = summary.get("total_knowledge_points", 0)
            results.append(
                {
                    "textbook_id": tb.id,
                    "textbook_name": tb.name,
                    "subject": tb.subject,
                    "grade": tb.grade,
                    "path_id": path_id,
                    "mastery_pct": round(mastered / total * 100) if total else 0,
                    "mastered": mastered,
                    "total": total,
                }
            )

        if not results:
            return ToolResult(
                content="Not enrolled in any textbooks yet. Use k12_textbook_list and k12_textbook_enroll.",
                metadata={"textbooks": []},
            )

        lines = ["Enrolled textbooks:"]
        for r in results:
            lines.append(
                f"- {r['textbook_name']}: {r['mastered']}/{r['total']} mastered ({r['mastery_pct']}%)"
            )
        return ToolResult(
            content="\n".join(lines),
            metadata={"textbooks": results},
        )


class K12KpSearchTool(BaseTool):
    def get_definition(self) -> ToolDefinition:
        return ToolDefinition(
            name="k12_kp_search",
            description=(
                "Search knowledge points within a textbook by name. "
                "Returns matching knowledge point IDs and their module context."
            ),
            parameters=[
                ToolParameter(
                    name="textbook_id",
                    type="string",
                    description="The textbook to search within.",
                ),
                ToolParameter(
                    name="query",
                    type="string",
                    description="Search term to match against knowledge point names.",
                ),
            ],
        )

    async def execute(self, **kwargs: Any) -> ToolResult:
        textbook_id = str(kwargs.get("textbook_id", ""))
        query = str(kwargs.get("query", ""))

        if not textbook_id or not query:
            return ToolResult(
                content="Both textbook_id and query are required.",
                success=False,
            )

        results = search_kp(textbook_id, query)
        if not results:
            return ToolResult(
                content=f"No knowledge points matching '{query}' in textbook {textbook_id}.",
                metadata={"matches": []},
            )

        lines = [f"Found {len(results)} matching knowledge point(s):"]
        for kp in results:
            lines.append(
                f"- [{kp['kp_id']}] {kp['name']} "
                f"(type={kp['type']}, unit={kp['module_name']})"
            )

        return ToolResult(
            content="\n".join(lines),
            metadata={"matches": results},
        )