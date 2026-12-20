"""Parse exam text or uploaded files into diagnosable question items."""

from __future__ import annotations

import base64
import re
from typing import Any

_QUESTION = re.compile(r"^\s*(\d+)[\.、\)]\s*(.+)$")
_STUDENT = re.compile(r"学生答案[:：]\s*(.+)$")
_CORRECT = re.compile(r"正确答案[:：]\s*(.+)$")


def parse_exam_text(text: str) -> list[dict[str, str]]:
    items: list[dict[str, str]] = []
    current: dict[str, str] | None = None
    for raw in text.splitlines():
        line = raw.strip()
        if not line:
            continue
        question = _QUESTION.match(line)
        if question:
            if current is not None:
                items.append(current)
            current = {
                "question_id": f"q{question.group(1)}",
                "question_text": question.group(2).strip(),
                "student_answer": "",
                "correct_answer": "",
                "kp_hint": "",
            }
            continue
        if current is None:
            continue
        student = _STUDENT.search(line)
        if student:
            current["student_answer"] = student.group(1).strip()
            continue
        correct = _CORRECT.search(line)
        if correct:
            current["correct_answer"] = correct.group(1).strip()
    if current is not None:
        items.append(current)
    return items


async def extract_exam_text(
    *,
    text: str = "",
    file_base64: str = "",
    mime_type: str = "",
) -> str:
    if text.strip():
        return text
    if not file_base64.strip():
        raise ValueError("请上传试卷文字或文件")
    data = base64.b64decode(file_base64)
    mime = (mime_type or "").lower()
    if mime.startswith("text/") or mime in {"", "application/octet-stream"}:
        try:
            decoded = data.decode("utf-8")
        except UnicodeDecodeError:
            decoded = ""
        if decoded.strip():
            return decoded
    if "pdf" in mime:
        return await _extract_pdf_text(data)
    if mime.startswith("image/"):
        return await ocr_exam_image(data, mime)
    raise ValueError("暂不支持这种试卷文件")


async def ocr_exam_image(data: bytes, mime_type: str) -> str:
    try:
        from PIL import Image
        import io

        image = Image.open(io.BytesIO(data))
        image.load()
    except Exception as exc:
        raise ValueError("试卷图片无法读取") from exc
    try:
        import pytesseract

        text = pytesseract.image_to_string(image, lang="chi_sim+eng")
        if str(text).strip():
            return str(text)
    except Exception:
        pass
    raise ValueError("当前环境无法识别图片文字，请改用可复制的试卷文本")


async def _extract_pdf_text(data: bytes) -> str:
    try:
        import fitz

        doc = fitz.open(stream=data, filetype="pdf")
        pages = [page.get_text() for page in doc]
        text = "\n".join(pages).strip()
        if text:
            return text
    except Exception:
        pass
    raise ValueError("PDF 试卷无法提取文字")


async def parse_exam_upload(payload: dict[str, Any]) -> dict[str, Any]:
    raw = await extract_exam_text(
        text=str(payload.get("text") or ""),
        file_base64=str(payload.get("file_base64") or ""),
        mime_type=str(payload.get("mime_type") or ""),
    )
    items = parse_exam_text(raw)
    if not items:
        raise ValueError("没有识别到题目，请确认试卷格式")
    return {"raw_text": raw, "items": items}
