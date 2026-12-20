"""K12 Lesson capability — persona-driven adaptive tutoring.

Wraps the K12LoopPipeline with path-resolution and lease management,
mirroring how MasteryPathCapability wraps MasteryLoopPipeline.
"""

from __future__ import annotations

import asyncio
import contextlib
from typing import cast
import uuid

from deeptutor.capabilities.k12.lesson.pipeline import K12LoopPipeline
from deeptutor.capabilities.mastery.capability import resolve_mastery_path_id
from deeptutor.core.capability_protocol import (
    StreamBusProtocol,
    TurnCapability,
)
from deeptutor.core.context import UnifiedContext
from deeptutor.learning.identity import resolve_mastery_path_binding
from deeptutor.runtime.bootstrap.builtin_capabilities import builtin_capability_manifest
from deeptutor.runtime.stream_bus import StreamBus


class K12LessonCapability(TurnCapability):
    manifest = builtin_capability_manifest("k12_lesson")

    async def run(self, context: UnifiedContext, stream: StreamBusProtocol) -> None:
        from deeptutor.capabilities.k12.safety.checker import screen_text

        language = "zh" if str(context.language or "zh").startswith("zh") else "en"
        is_safe, safe_text, reason = screen_text(context.user_message or "", language=language)
        if not is_safe:
            concrete_stream = cast(StreamBus, stream)
            await concrete_stream.content(
                safe_text,
                source="k12_lesson",
                metadata={"safe": False, "reason": reason},
            )
            return

        binding = resolve_mastery_path_binding(
            configured_path_id=str(context.metadata.get("mastery_path_id") or ""),
            book_references=(context.metadata or {}).get("book_references", []),
            session_id=str(context.session_id or ""),
        )
        context.metadata["k12_mode"] = True
        context.metadata["mastery_mode"] = True
        context.metadata["mastery_path_id"] = binding.path_id

        pipeline = K12LoopPipeline(language=context.language)
        concrete_stream = cast(StreamBus, stream)
        if context.metadata.get("mastery_path_lease_managed"):
            await pipeline.run(context, concrete_stream)
            return

        from deeptutor.learning.storage import LearningStore

        store = LearningStore()
        turn_id = str(context.metadata.get("turn_id") or f"k12-{uuid.uuid4().hex}")
        context.metadata["turn_id"] = turn_id
        await asyncio.to_thread(
            store.bind_session,
            binding.path_id,
            str(context.session_id or "direct"),
            owns_path=binding.owned_by_session,
        )
        await asyncio.to_thread(
            store.acquire_path_lease,
            binding.path_id,
            str(context.session_id or "direct"),
            turn_id,
        )
        try:
            await pipeline.run(context, concrete_stream)
        finally:
            with contextlib.suppress(Exception):
                await asyncio.shield(asyncio.to_thread(store.release_leases_for_turn, turn_id))


__all__ = ["K12LessonCapability"]