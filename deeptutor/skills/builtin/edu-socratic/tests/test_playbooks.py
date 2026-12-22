import json
from pathlib import Path

import pytest

from scripts.validate_session import validate_session

FIX = Path(__file__).resolve().parent / "fixtures"
NAMES = [
    "playbook_all_correct.json",
    "playbook_two_misconceptions.json",
    "playbook_capped.json",
]


def _load(name):
    return json.loads((FIX / name).read_text(encoding="utf-8"))


def _actions(sess):
    return [t["action"] for t in sess["turns"]]


def _tags(sess):
    return {t for h in sess["diagnosis"]["history"] for t in h.get("tags", [])}


@pytest.mark.parametrize("name", NAMES)
def test_playbooks_validate(name):
    r = validate_session(_load(name))
    assert r.ok, r.errors


def test_all_correct_only_probe_and_check():
    s = _load("playbook_all_correct.json")
    assert s["status"] == "completed"
    acts = _actions(s)
    assert not {"hint", "explain"} & set(acts)
    assert set(acts) <= {"probe", "check"}


def test_two_misconceptions_uses_scaffolds_and_tags():
    s = _load("playbook_two_misconceptions.json")
    assert s["status"] == "completed"
    acts = set(_actions(s))
    assert {"hint", "explain"} & acts
    assert _tags(s) & {"missed_condition", "wrong_formula"}
    assert {"missed_condition", "wrong_formula"} <= _tags(s)


def test_capped_playbook():
    s = _load("playbook_capped.json")
    assert s["status"] == "capped"
    assert len(s["turns"]) >= s["max_turns"]
    assert s["turns"][-1]["action"] == "summarize"
    assert s["outcome"]
