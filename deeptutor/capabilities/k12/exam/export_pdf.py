"""Export selected wrong questions as a printable PDF."""

from __future__ import annotations

from deeptutor.capabilities.k12.exam.error_store import ErrorRecord


def export_errors_pdf(items: list[ErrorRecord]) -> bytes:
    import fitz

    doc = fitz.open()
    page = doc.new_page()
    y = 72
    page.insert_text((72, y), "K12 错题练习卷", fontsize=16, fontname="china-s")
    y += 28
    for index, item in enumerate(items, start=1):
        lines = [
            f"{index}. {item.question_preview}",
            f"学生答案：{item.student_answer}",
            f"正确答案：{item.correct_answer}",
        ]
        for line in lines:
            if y > 760:
                page = doc.new_page()
                y = 72
            page.insert_text((72, y), line, fontsize=12, fontname="china-s")
            y += 20
        y += 8
    pdf = doc.tobytes()
    doc.close()
    return pdf
