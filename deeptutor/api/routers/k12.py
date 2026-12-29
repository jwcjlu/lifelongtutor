"""K12 student-facing REST API: textbooks, profile, and teacher presets."""

from __future__ import annotations

import base64
from dataclasses import asdict, is_dataclass
from enum import Enum
from typing import Any

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from deeptutor.capabilities.k12.course.tools import K12TextbookEnrollTool
from deeptutor.capabilities.k12.exam.error_store import get_error_store
from deeptutor.capabilities.k12.exam.practice_plan import get_practice_plan_store
from deeptutor.capabilities.k12.exam.question_bank import get_question_bank_store
from deeptutor.capabilities.k12.language.models import PracticeMode
from deeptutor.capabilities.k12.language.store import get_word_store, word_to_dict
from deeptutor.capabilities.k12.lesson.gamification_store import get_gamification_store
from deeptutor.capabilities.k12.pet.store import (
    collection_to_dict,
    get_pet_store,
    pet_to_dict,
)
from deeptutor.capabilities.k12.teacher.presets import list_teacher_presets, load_teacher_persona
from deeptutor.k12 import Textbook, list_textbooks, textbook_modules
from deeptutor.k12.archive import LearningArchive
from deeptutor.k12.auth import AuthError, get_auth_store
from deeptutor.k12.profile import current_student_id, get_student_profile_store

router = APIRouter()


class ProfileUpdateRequest(BaseModel):
    nickname: str = Field(..., min_length=1, max_length=32)
    grade: int = Field(..., ge=1, le=6)


class PetAdoptRequest(BaseModel):
    subject: str = Field(..., min_length=1, max_length=32)
    species: str = Field(..., min_length=1, max_length=32)
    name: str = Field(..., min_length=1, max_length=16)


class WordAddRequest(BaseModel):
    textbook_id: str = Field(..., min_length=1)
    lesson: str = Field(..., min_length=1)
    subject: str = Field(..., min_length=1)
    words: list[str] = Field(..., min_length=1)


class WordPracticeRequest(BaseModel):
    mode: str = Field(..., min_length=1)
    result: str = Field(..., min_length=1)
    detail: str = ""


class ExamItemRequest(BaseModel):
    question_id: str = ""
    question_text: str = ""
    student_answer: str = ""
    correct_answer: str = ""
    kp_hint: str = ""


class ErrorRecordRequest(BaseModel):
    question_id: str = Field(..., min_length=1)
    question_preview: str = ""
    subject: str = ""
    kp_id: str = ""
    student_answer: str = ""
    correct_answer: str = ""
    error_type: str = ""


class ErrorAdvanceRequest(BaseModel):
    event: str = Field(..., min_length=1)


class ErrorVariantRequest(BaseModel):
    answer: str = Field(..., min_length=1)


class VoiceTtsRequest(BaseModel):
    text: str = Field(..., min_length=1)
    persona_id: str = Field(..., min_length=1)


class VoiceSttRequest(BaseModel):
    audio_base64: str = ""
    mime_type: str = "audio/webm"


class AuthSendCodeRequest(BaseModel):
    account: str = Field(..., min_length=1, max_length=64)
    channel: str = Field(default="phone", min_length=1, max_length=16)


class AuthLoginRequest(BaseModel):
    account: str = Field(..., min_length=1, max_length=64)
    code: str = Field(..., min_length=1, max_length=8)


async def synthesize_k12_speech(
    text: str, voice: str | None = None, **kwargs: Any
) -> tuple[bytes, str]:
    from deeptutor.services.voice import synthesize_speech

    return await synthesize_speech(text, voice=voice)


async def transcribe_k12_speech(audio: bytes, **kwargs: Any) -> str:
    from deeptutor.services.voice import transcribe_audio

    return await transcribe_audio(
        audio,
        filename=str(kwargs.get("filename") or "audio.webm"),
        content_type=str(kwargs.get("content_type") or "application/octet-stream"),
        language=kwargs.get("language"),
    )


class ExamDiagnoseRequest(BaseModel):
    textbook_id: str = Field(..., min_length=1)
    exam_title: str = Field(..., min_length=1)
    exam_date: str = Field(..., min_length=1)
    items: list[ExamItemRequest] = Field(..., min_length=1)


class ExamParseRequest(BaseModel):
    text: str = ""
    file_base64: str = ""
    mime_type: str = ""


class QuestionAddRequest(BaseModel):
    question_text: str = Field(..., min_length=1)
    correct_answer: str = ""
    tags: list[str] = Field(default_factory=list)
    source: str = "manual"


class QuestionImportRequest(BaseModel):
    text: str = ""
    file_base64: str = ""
    mime_type: str = ""
    tags: list[str] = Field(default_factory=list)


class PracticePlanCreateRequest(BaseModel):
    title: str = Field(..., min_length=1)
    kind: str = "knowledge"
    question_ids: list[str] = Field(default_factory=list)


class ErrorTagsRequest(BaseModel):
    tags: list[str] = Field(default_factory=list)


class ErrorExportRequest(BaseModel):
    question_ids: list[str] = Field(default_factory=list)


def _jsonable(value: Any) -> Any:
    if isinstance(value, Enum):
        return value.value
    if is_dataclass(value):
        return {key: _jsonable(item) for key, item in asdict(value).items()}
    if isinstance(value, dict):
        return {key: _jsonable(item) for key, item in value.items()}
    if isinstance(value, list):
        return [_jsonable(item) for item in value]
    return value


def _textbook_summary(textbook_id: str) -> dict[str, object] | None:
    textbook = Textbook.load(textbook_id)
    if textbook is None:
        return None
    modules = textbook_modules(textbook_id)
    return {
        "id": textbook.id,
        "name": textbook.name,
        "subject": textbook.subject,
        "grade": textbook.grade,
        "semester": textbook.semester,
        "publisher": textbook.publisher,
        "description": textbook.description,
        "units": len(modules),
        "knowledge_points": sum(len(mod.knowledge_points) for mod in modules),
    }


@router.post("/auth/send-code")
async def send_k12_auth_code(payload: AuthSendCodeRequest) -> dict[str, object]:
    try:
        return get_auth_store().send_code(payload.account, payload.channel)
    except AuthError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/auth/login")
async def login_k12_student(payload: AuthLoginRequest) -> dict[str, object]:
    try:
        return get_auth_store().login(payload.account, payload.code)
    except AuthError as exc:
        raise HTTPException(status_code=401, detail=str(exc)) from exc


@router.get("/textbooks")
async def list_k12_textbooks(
    grade: int | None = None,
    subject: str | None = None,
) -> dict[str, list[dict[str, object]]]:
    items = []
    for textbook in list_textbooks(subject=subject, grade=grade):
        summary = _textbook_summary(textbook.id)
        if summary is not None:
            items.append(summary)
    return {"textbooks": items}


@router.get("/textbooks/{textbook_id}")
async def get_k12_textbook(textbook_id: str) -> dict[str, object]:
    summary = _textbook_summary(textbook_id)
    if summary is None:
        raise HTTPException(status_code=404, detail=f"Unknown textbook: {textbook_id}")
    modules = [
        {
            "id": mod.id,
            "name": mod.name,
            "order": mod.order,
            "source_pages": mod.source_pages,
            "knowledge_points": mod.knowledge_points,
        }
        for mod in textbook_modules(textbook_id)
    ]
    return {**summary, "modules": modules}


@router.post("/textbooks/{textbook_id}/enroll")
async def enroll_k12_textbook(textbook_id: str) -> dict[str, object]:
    result = await K12TextbookEnrollTool().execute(textbook_id=textbook_id)
    if result.success is False:
        raise HTTPException(status_code=404, detail=result.content)
    return {
        "path_id": result.metadata.get("path_id"),
        "textbook_id": textbook_id,
        "status": result.metadata.get("status", "enrolled"),
        "message": result.content,
    }


@router.get("/profile")
async def get_k12_profile() -> dict[str, object]:
    store = get_student_profile_store()
    student_id = current_student_id()
    profile = store.load(student_id)
    if profile is None:
        profile = store.upsert(user_id=student_id, nickname="同学", grade=3)
    return profile.to_dict()


@router.put("/profile")
async def update_k12_profile(payload: ProfileUpdateRequest) -> dict[str, object]:
    store = get_student_profile_store()
    profile = store.upsert(
        user_id=current_student_id(),
        nickname=payload.nickname,
        grade=payload.grade,
    )
    return profile.to_dict()


@router.get("/personas/presets")
async def list_k12_persona_presets(
    grade: int | None = None,
    subject: str | None = None,
) -> dict[str, list[dict[str, object]]]:
    """The teachers the student can pick from.

    This is DeepTutor's own persona list (``/api/personas``) — the same
    personas the Web UI's picker shows: admin presets plus the user's own,
    created in the Web UI. There is no separate K12 teacher list; the persona
    name is the id, so picking one sets the turn's ``persona`` and DeepTutor's
    persona engine supplies the prompt (``load_visible_for_context``).
    """
    presets: list[dict[str, object]] = []
    try:
        from deeptutor.services.persona import get_persona_service

        from deeptutor.api.routers.personas import _persona_presets

        service = get_persona_service()
        own = [info.to_dict() for info in service.list_personas()]
        own_names = {str(item["name"]) for item in own}
        merged = list(own)
        preset_service = _persona_presets(service)
        if preset_service is not None:
            for preset in preset_service.list_personas():
                if preset.name in own_names:
                    continue
                entry = preset.to_dict()
                entry.update({"source": "admin", "read_only": True})
                merged.append(entry)
        for persona in merged:
            presets.append(
                {
                    "id": str(persona["name"]),
                    "name": str(persona["name"]),
                    "description": str(persona.get("description") or ""),
                    "subjects": [],
                    "grade_range": [1, 6],
                    "tone": "",
                    "voice_id": "",
                    "avatar_preset": "",
                    "source": str(persona.get("source") or "user"),
                    "read_only": bool(persona.get("read_only")),
                }
            )
    except Exception:
        pass
    return {"presets": presets}


@router.get("/pets")
async def list_k12_pets() -> dict[str, object]:
    collection = get_pet_store().load(current_student_id())
    return collection_to_dict(collection)


@router.post("/pets/adopt")
async def adopt_k12_pet(payload: PetAdoptRequest) -> dict[str, object]:
    pet = get_pet_store().adopt(
        student_id=current_student_id(),
        subject=payload.subject,
        species=payload.species,
        name=payload.name,
    )
    return pet_to_dict(pet)


@router.post("/pets/{subject}/feed")
async def feed_k12_pet(subject: str) -> dict[str, object]:
    try:
        pet = get_pet_store().feed(current_student_id(), subject)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    return pet_to_dict(pet)


@router.get("/words")
async def list_k12_words() -> dict[str, object]:
    words = get_word_store().list_words(current_student_id())
    return {"words": [word_to_dict(item) for item in words]}


@router.post("/words")
async def add_k12_words(payload: WordAddRequest) -> dict[str, object]:
    result = get_word_store().add_textbook_words(
        student_id=current_student_id(),
        textbook_id=payload.textbook_id,
        lesson=payload.lesson,
        subject=payload.subject,
        words=payload.words,
    )
    return {
        "created": result.created,
        "existing": result.existing,
        "total": result.total,
    }


@router.post("/words/{word_id}/practice")
async def practice_k12_word(word_id: str, payload: WordPracticeRequest) -> dict[str, object]:
    try:
        mode = PracticeMode(payload.mode)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=f"Unknown practice mode: {payload.mode}") from exc
    try:
        entry = get_word_store().record_practice(
            student_id=current_student_id(),
            word_id=word_id,
            mode=mode,
            result=payload.result,
            detail=payload.detail,
        )
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=f"Unknown word: {word_id}") from exc
    return word_to_dict(entry)


def _archive_rows(student_id: str) -> list[dict[str, object]]:
    from deeptutor.learning.policy import display_mastery
    from deeptutor.learning.storage import LearningStore

    profile = get_student_profile_store().load(student_id)
    if profile is None:
        return []
    store = LearningStore()
    rows: list[dict[str, object]] = []
    for enrolled in profile.enrolled_textbooks:
        progress = store.load(enrolled.mastery_path_id)
        if progress is None:
            continue
        for module in progress.modules:
            for kp in module.knowledge_points:
                rows.append(
                    {
                        "textbook_id": enrolled.textbook_id,
                        "kp_id": kp.id,
                        "mastery": float(display_mastery(progress, kp)),
                    }
                )
    return rows


@router.get("/archive")
async def get_k12_archive() -> dict[str, object]:
    rows = _archive_rows(current_student_id())
    archive = LearningArchive()
    return {
        "summary": archive.summarize_progress(rows),
        "heatmap": archive.weakness_heatmap(rows),
    }


@router.post("/exams/parse")
async def parse_k12_exam(payload: ExamParseRequest) -> dict[str, object]:
    from deeptutor.capabilities.k12.exam.parser import parse_exam_upload

    try:
        return await parse_exam_upload(payload.model_dump())
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/exams/diagnose")
async def diagnose_k12_exam(payload: ExamDiagnoseRequest) -> dict[str, object]:
    from deeptutor.capabilities.k12.exam.diagnoser import diagnose_exam
    from deeptutor.capabilities.k12.exam.planner import build_consolidation_plan

    report = diagnose_exam(
        student_id=current_student_id(),
        textbook_id=payload.textbook_id,
        exam_title=payload.exam_title,
        exam_date=payload.exam_date,
        items=[item.model_dump() for item in payload.items],
    )
    plan = build_consolidation_plan(report)
    get_pet_store().add_food(current_student_id(), 3)
    textbook = next(
        (item for item in list_textbooks() if item.id == payload.textbook_id),
        None,
    )
    subject = textbook.subject if textbook is not None else "math"
    store = get_error_store()
    student_id = current_student_id()
    for kp in report.kp_breakdown:
        for error in kp.errors:
            if not error.question_id:
                continue
            store.record(
                student_id=student_id,
                question_id=error.question_id,
                question_preview=error.question_preview,
                subject=subject,
                kp_id=kp.kp_id,
                student_answer=error.student_answer,
                correct_answer=error.correct_answer,
                error_type=error.error_type.value
                if hasattr(error.error_type, "value")
                else str(error.error_type),
            )
    report_payload = _jsonable(report)
    report_payload["accuracy_rate"] = report.accuracy_rate
    report_payload["mastered_count"] = report.mastered_count
    report_payload["weak_kp_count"] = report.weak_kp_count
    report_payload["critical_kp_count"] = report.critical_kp_count
    for kp_payload, kp in zip(report_payload["kp_breakdown"], report.kp_breakdown, strict=True):
        kp_payload["accuracy"] = kp.accuracy
        kp_payload["weakness_level"] = kp.weakness_level
    return {"report": report_payload, "plan": _jsonable(plan)}


@router.get("/gamification")
async def get_k12_gamification() -> dict[str, object]:
    return get_gamification_store().load(current_student_id()).to_dict()


@router.post("/gamification/check-in")
async def check_in_k12_gamification() -> dict[str, object]:
    student_id = current_student_id()
    store = get_gamification_store()
    before = store.load(student_id)
    state = store.record_study_day(student_id)
    if before.last_study_day != state.last_study_day:
        get_pet_store().add_food(student_id, 1)
    return state.to_dict()


@router.get("/questions")
async def list_k12_questions() -> dict[str, object]:
    items = get_question_bank_store().list_questions(current_student_id())
    return {"questions": [item.to_dict() for item in items]}


@router.post("/questions")
async def add_k12_question(payload: QuestionAddRequest) -> dict[str, object]:
    item = get_question_bank_store().add(
        student_id=current_student_id(),
        question_text=payload.question_text,
        correct_answer=payload.correct_answer,
        tags=payload.tags,
        source=payload.source,
    )
    return item.to_dict()


@router.post("/questions/import")
async def import_k12_questions(payload: QuestionImportRequest) -> dict[str, object]:
    from deeptutor.capabilities.k12.exam.parser import parse_exam_upload

    try:
        parsed = await parse_exam_upload(payload.model_dump())
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    store = get_question_bank_store()
    created = []
    for item in parsed["items"]:
        created.append(
            store.add(
                student_id=current_student_id(),
                question_text=str(item.get("question_text") or ""),
                correct_answer=str(item.get("correct_answer") or ""),
                tags=payload.tags,
                source="import",
            ).to_dict()
        )
    return {"created": len(created), "questions": created}


@router.get("/plans")
async def list_k12_plans() -> dict[str, object]:
    items = get_practice_plan_store().list_plans(current_student_id())
    return {"plans": [item.to_dict() for item in items]}


@router.post("/plans")
async def create_k12_plan(payload: PracticePlanCreateRequest) -> dict[str, object]:
    plan = get_practice_plan_store().create(
        student_id=current_student_id(),
        title=payload.title,
        kind=payload.kind,
        question_ids=payload.question_ids,
    )
    return plan.to_dict()


@router.post("/errors/export-pdf")
async def export_k12_errors_pdf(payload: ErrorExportRequest) -> dict[str, object]:
    from deeptutor.capabilities.k12.exam.export_pdf import export_errors_pdf

    store = get_error_store()
    student_id = current_student_id()
    items = []
    for question_id in payload.question_ids:
        try:
            items.append(store.get_error(student_id, question_id))
        except KeyError as exc:
            raise HTTPException(status_code=404, detail=f"Unknown error: {question_id}") from exc
    if not items:
        items = store.list_errors(student_id)
    pdf = export_errors_pdf(items)
    return {"pdf_base64": base64.b64encode(pdf).decode("ascii")}


@router.post("/errors/{question_id}/tags")
async def update_k12_error_tags(
    question_id: str, payload: ErrorTagsRequest
) -> dict[str, object]:
    try:
        item = get_error_store().set_tags(
            current_student_id(),
            question_id,
            payload.tags,
        )
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=f"Unknown error: {question_id}") from exc
    return item.to_dict()


@router.get("/errors")
async def list_k12_errors() -> dict[str, object]:
    items = get_error_store().list_errors(current_student_id())
    return {"errors": [item.to_dict() for item in items]}


@router.post("/errors")
async def record_k12_error(payload: ErrorRecordRequest) -> dict[str, object]:
    item = get_error_store().record(
        student_id=current_student_id(),
        question_id=payload.question_id,
        question_preview=payload.question_preview,
        subject=payload.subject,
        kp_id=payload.kp_id,
        student_answer=payload.student_answer,
        correct_answer=payload.correct_answer,
        error_type=payload.error_type,
    )
    return item.to_dict()


@router.post("/errors/{question_id}/advance")
async def advance_k12_error(question_id: str, payload: ErrorAdvanceRequest) -> dict[str, object]:
    try:
        item = get_error_store().advance(
            current_student_id(),
            question_id,
            event=payload.event,
        )
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=f"Unknown error: {question_id}") from exc
    return item.to_dict()


@router.post("/errors/{question_id}/lecture")
async def lecture_k12_error(question_id: str) -> dict[str, object]:
    from deeptutor.capabilities.k12.exam.lecture import build_error_lecture

    store = get_error_store()
    student_id = current_student_id()
    try:
        item = store.get_error(student_id, question_id)
        item = store.advance(student_id, question_id, event="opened_lecture")
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=f"Unknown error: {question_id}") from exc
    lecture = build_error_lecture(
        subject=item.subject,
        question_preview=item.question_preview,
        student_answer=item.student_answer,
        correct_answer=item.correct_answer,
        error_type=item.error_type,
        kp_id=item.kp_id,
    )
    return {
        "question_id": item.question_id,
        "status": item.status,
        "lecture": lecture,
    }


@router.post("/errors/{question_id}/variant")
async def grade_k12_error_variant(
    question_id: str, payload: ErrorVariantRequest
) -> dict[str, object]:
    from deeptutor.capabilities.k12.exam.lecture import build_variant_practice

    store = get_error_store()
    student_id = current_student_id()
    try:
        item = store.get_error(student_id, question_id)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail=f"Unknown error: {question_id}") from exc
    variant = build_variant_practice(
        question_preview=item.question_preview,
        correct_answer=item.correct_answer,
        subject=item.subject or "math",
    )
    correct = payload.answer.strip() == variant["expected_answer"].strip()
    previous_status = item.status
    if correct:
        item = store.advance(student_id, question_id, event="variant_correct")
        if previous_status in {"pending", "reviewing"} and item.status == "consolidated":
            get_pet_store().add_food(student_id, 2)
    return {
        "question_id": item.question_id,
        "correct": correct,
        "status": item.status,
        "expected_answer": variant["expected_answer"],
        "prompt": variant["prompt"],
    }


def _resolve_persona_name(persona_id: str) -> str:
    """Whether ``persona_id`` names a visible DeepTutor persona (own or admin preset)."""
    from deeptutor.api.routers.personas import _persona_presets
    from deeptutor.services.persona import (
        InvalidPersonaNameError,
        PersonaNotFoundError,
        get_persona_service,
    )

    name = str(persona_id or "").strip()
    if not name:
        return ""
    try:
        get_persona_service().get_detail(name)
        return name
    except (PersonaNotFoundError, InvalidPersonaNameError):
        pass
    presets = _persona_presets(get_persona_service())
    if presets is not None:
        try:
            presets.get_detail(name)
            return name
        except (PersonaNotFoundError, InvalidPersonaNameError):
            pass
    return ""


@router.post("/voice/tts")
async def k12_voice_tts(payload: VoiceTtsRequest) -> dict[str, object]:
    persona = load_teacher_persona(payload.persona_id)
    if persona is not None:
        voice_id = persona.voice.voice_id
        audio, content_type = await synthesize_k12_speech(payload.text, voice=voice_id)
    else:
        # The teacher picker lists DeepTutor's own personas (peer / teacher /
        # research-assistant and user-authored ones), not only the five K12
        # teacher presets. They carry no voice of their own, so speak them with
        # the configured default TTS voice instead of refusing the request.
        persona_name = _resolve_persona_name(payload.persona_id)
        if not persona_name:
            raise HTTPException(status_code=404, detail=f"Unknown teacher: {payload.persona_id}")
        voice_id = ""
        audio, content_type = await synthesize_k12_speech(payload.text)
    return {
        "voice_id": voice_id,
        "content_type": content_type,
        "audio_base64": base64.b64encode(audio).decode("ascii"),
    }


@router.post("/voice/stt")
async def k12_voice_stt(payload: VoiceSttRequest) -> dict[str, object]:
    if not payload.audio_base64.strip():
        raise HTTPException(status_code=400, detail="Empty audio upload.")
    try:
        audio = base64.b64decode(payload.audio_base64)
    except Exception as exc:
        raise HTTPException(status_code=400, detail="Invalid audio payload.") from exc
    if not audio:
        raise HTTPException(status_code=400, detail="Empty audio upload.")
    text = await transcribe_k12_speech(
        audio,
        content_type=payload.mime_type,
        filename="audio.webm",
    )
    return {"text": text}
