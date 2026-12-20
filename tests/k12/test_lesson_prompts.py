"""K12 lesson prompt pack must load from the capability prompt directory."""

from __future__ import annotations

from deeptutor.services.prompt.manager import get_prompt_manager


def test_k12_lesson_prompt_pack_loads_playbook():
    pack = get_prompt_manager().load_prompts("k12", "k12_lesson", "zh")
    assert pack
    playbook = pack.get("playbook") or ""
    assert "mastery_quiz" in playbook
    assert "一次教一个点" in playbook
