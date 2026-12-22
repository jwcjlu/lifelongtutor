# skills/edu-socratic/tests/test_schema_shape.py
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = ROOT / "schema"
FIX = ROOT / "tests" / "fixtures"

def test_schemas_are_json():
    for name in ("session.schema.json", "turn.schema.json", "figure.schema.json"):
        data = json.loads((SCHEMA / name).read_text(encoding="utf-8"))
        assert data.get("$schema")
        assert data.get("type") == "object"

def test_minimal_fixture_has_required_keys():
    sess = json.loads((FIX / "session_minimal_valid.json").read_text(encoding="utf-8"))
    for k in ("id", "subject", "status", "checkpoints", "diagnosis", "turns", "validators"):
        assert k in sess