"""Optional sympy answer checker for Socratic math validation.

CLI: python math_check.py --expected '5' --actual 'sqrt(9+16)' [--label AB]
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from dataclasses import dataclass
from typing import Any

_FLOAT_TOL = 1e-9

try:
    import sympy as _sympy  # type: ignore
except ImportError:
    _sympy = None  # type: ignore


@dataclass
class CheckResult:
    ok: bool
    status: str  # "used" | "skipped"
    reason: str | None = None
    label: str | None = None


def _floats_close(a: float, b: float, tol: float = _FLOAT_TOL) -> bool:
    return math.isclose(a, b, rel_tol=0.0, abs_tol=tol)


def _expressions_equal(expected: str, actual: str) -> bool:
    sympy = _sympy
    assert sympy is not None
    exp = sympy.sympify(expected)
    act = sympy.sympify(actual)
    if sympy.simplify(exp - act) == 0:
        return True
    try:
        ef = float(exp.evalf())
        af = float(act.evalf())
        return _floats_close(ef, af)
    except (TypeError, ValueError):
        return False


def check_answer(expected: str, actual: str, label: str | None = None) -> CheckResult:
    if _sympy is None:
        return CheckResult(
            ok=True,
            status="skipped",
            reason="sympy_not_installed",
            label=label,
        )
    try:
        ok = _expressions_equal(expected, actual)
    except Exception:
        ok = False
    return CheckResult(ok=ok, status="used", label=label)


def _result_to_json(r: CheckResult) -> dict[str, Any]:
    out: dict[str, Any] = {"ok": r.ok, "status": r.status}
    if r.label is not None:
        out["label"] = r.label
    if r.reason is not None:
        out["reason"] = r.reason
    return out


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Compare expected vs actual math expressions.")
    parser.add_argument("--expected", required=True)
    parser.add_argument("--actual", required=True)
    parser.add_argument("--label", default=None)
    try:
        args = parser.parse_args(argv)
    except SystemExit:
        return 1

    r = check_answer(args.expected, args.actual, label=args.label)
    print(json.dumps(_result_to_json(r), ensure_ascii=False))
    if r.status == "skipped":
        return 0
    if r.ok:
        return 0
    return 2


if __name__ == "__main__":
    sys.exit(main())