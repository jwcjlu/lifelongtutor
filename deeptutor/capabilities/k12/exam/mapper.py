"""Map exam questions onto textbook knowledge points."""

from __future__ import annotations

from deeptutor.k12 import search_kp, textbook_modules


def _score_kp(question_text: str, hint: str, kp: dict) -> float:
    haystack = f"{question_text} {hint}".lower()
    score = 0.0
    name = str(kp.get("name") or "")
    if hint and hint in name:
        score += 0.8
    if name and name in haystack:
        score += 0.6
    for token in name:
        if token.strip() and token in haystack:
            score += 0.02
    for template in kp.get("quiz_templates") or []:
        template_text = str(template)
        if template_text and (template_text in question_text or question_text in template_text):
            score += 0.9
        overlap = sum(1 for ch in set(question_text) if ch in template_text)
        if question_text and overlap / max(len(set(question_text)), 1) >= 0.6:
            score += 0.3
    return min(score, 1.0)


def map_question_to_kp(
    *,
    textbook_id: str,
    question_text: str,
    hint: str = "",
) -> dict | None:
    """Return the best knowledge-point match, or None if confidence is low."""
    candidates: list[tuple[float, dict]] = []
    if hint:
        for match in search_kp(textbook_id, hint):
            candidates.append((0.85, match))

    for module in textbook_modules(textbook_id):
        for kp in module.knowledge_points:
            scored = dict(kp)
            scored["module_id"] = module.id
            scored["module_name"] = module.name
            candidates.append((_score_kp(question_text, hint, scored), scored))

    if not candidates:
        return None
    confidence, best = max(candidates, key=lambda item: item[0])
    if confidence < 0.5:
        return None
    return {
        "kp_id": best["kp_id"],
        "kp_name": best["name"],
        "module_id": best.get("module_id", ""),
        "confidence": round(confidence, 3),
    }
