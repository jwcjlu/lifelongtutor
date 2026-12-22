import json
from pathlib import Path
from scripts.validate_session import validate_session, ValidationResult

FIX = Path(__file__).resolve().parent / "fixtures"

def _load(name):
    return json.loads((FIX / name).read_text(encoding="utf-8"))

def test_minimal_valid_passes():
    r = validate_session(_load("session_minimal_valid.json"))
    assert r.ok, r.errors

def test_rejects_unknown_action():
    r = validate_session(_load("session_bad_action.json"))
    assert not r.ok
    assert any("action" in e.lower() for e in r.errors)

def test_rejects_unknown_tag():
    r = validate_session(_load("session_bad_tag.json"))
    assert not r.ok

def test_rejects_illegal_status():
    r = validate_session(_load("session_bad_status.json"))
    assert not r.ok
    assert any("status" in e.lower() for e in r.errors)

def test_rejects_missing_required_field():
    """session_missing_field.json omits top-level `checkpoints` (and optionally a turn.prompt)."""
    r = validate_session(_load("session_missing_field.json"))
    assert not r.ok
    assert any("checkpoint" in e.lower() or "required" in e.lower() or "missing" in e.lower() for e in r.errors)

def test_clarify_probe_does_not_require_checkpoint_advance():
    r = validate_session(_load("session_clarify_ok.json"))
    assert r.ok, r.errors

def test_completed_requires_all_checkpoints_done_and_final_correct():
    sess = _load("session_minimal_valid.json")
    sess["status"] = "completed"
    sess["outcome"] = {
        "final_correct": True,
        "scaffold_counts": {"probe": 1, "hint": 0, "explain": 0},
        "explanation_fragments": [],
    }
    r = validate_session(sess)
    assert not r.ok

def test_clarification_followed_by_non_probe_rejected():
    sess = _load("session_clarify_ok.json")
    sess["turns"][1]["action"] = "hint"
    assert not validate_session(sess).ok

def test_clarification_followed_by_checkpoint_change_rejected():
    sess = _load("session_clarify_ok.json")
    sess["turns"][1]["checkpoint_updates"] = [{"id": "cp_hypotenuse", "status": "mastered"}]
    assert not validate_session(sess).ok

def test_other_misconception_requires_note():
    sess = _load("session_clarify_ok.json")
    sess["turns"][1]["diagnosis_delta"] = {"tags": ["other_misconception"]}
    assert not validate_session(sess).ok

def test_capped_requires_max_turns_or_summarize():
    sess = _load("session_minimal_valid.json")
    sess["status"] = "capped"
    assert not validate_session(sess).ok

def test_empty_figure_rejected():
    sess = _load("session_minimal_valid.json")
    sess["turns"] = [{
        "action": "probe",
        "prompt": "看图",
        "accepts_text": True,
        "figure": {},
    }]
    r = validate_session(sess)
    assert not r.ok
    assert any("figure" in e.lower() for e in r.errors)

def test_figure_with_caption_ok():
    sess = _load("session_minimal_valid.json")
    sess["turns"] = [{
        "action": "probe",
        "prompt": "看图",
        "accepts_text": True,
        "figure": {"kind": "sketch", "caption": "A+B=C+D", "highlight": ["eq"]},
    }]
    assert validate_session(sess).ok, validate_session(sess).errors
