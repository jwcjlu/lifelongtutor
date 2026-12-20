"""Persistent per-student pet collections."""

from __future__ import annotations

from dataclasses import asdict, dataclass, field
import json
from pathlib import Path
from typing import Any
import uuid

from deeptutor.capabilities.k12.pet.models import Pet, PetAppearance, PetStage

FEED_EXPERIENCE = 20
FEED_HAPPINESS = 8


@dataclass
class PetCollection:
    student_id: str
    pets: dict[str, Pet] = field(default_factory=dict)
    pet_food: int = 0
    pet_toys: list[str] = field(default_factory=list)


def _pet_to_dict(pet: Pet) -> dict[str, Any]:
    payload = asdict(pet)
    payload["stage"] = pet.stage.value
    return payload


def _pet_from_dict(data: dict[str, Any]) -> Pet:
    appearance = PetAppearance(**(data.get("appearance") or {}))
    return Pet(
        id=data["id"],
        student_id=data["student_id"],
        subject=data["subject"],
        species=data["species"],
        name=data["name"],
        level=int(data.get("level") or 0),
        experience=int(data.get("experience") or 0),
        stage=PetStage(data.get("stage") or PetStage.EGG),
        appearance=appearance,
        happiness=int(data.get("happiness") or 50),
        fed_at=float(data.get("fed_at") or 0.0),
        evolved_at=dict(data.get("evolved_at") or {}),
        unlocked_skins=list(data.get("unlocked_skins") or []),
    )


class PetStore:
    def __init__(self, root: Path) -> None:
        self._root = Path(root)
        self._root.mkdir(parents=True, exist_ok=True)

    def _path(self, student_id: str) -> Path:
        safe = "".join(ch for ch in student_id if ch.isalnum() or ch in {"-", "_"})
        if not safe:
            raise ValueError(f"Invalid student_id: {student_id!r}")
        return self._root / f"{safe}.json"

    def load(self, student_id: str) -> PetCollection:
        path = self._path(student_id)
        if not path.exists():
            return PetCollection(student_id=student_id)
        raw = json.loads(path.read_text(encoding="utf-8"))
        pets = {
            subject: _pet_from_dict(item)
            for subject, item in (raw.get("pets") or {}).items()
        }
        return PetCollection(
            student_id=student_id,
            pets=pets,
            pet_food=int(raw.get("pet_food") or 0),
            pet_toys=list(raw.get("pet_toys") or []),
        )

    def save(self, collection: PetCollection) -> PetCollection:
        payload = {
            "student_id": collection.student_id,
            "pet_food": collection.pet_food,
            "pet_toys": collection.pet_toys,
            "pets": {subject: _pet_to_dict(pet) for subject, pet in collection.pets.items()},
        }
        self._path(collection.student_id).write_text(
            json.dumps(payload, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        return collection

    def adopt(self, *, student_id: str, subject: str, species: str, name: str) -> Pet:
        collection = self.load(student_id)
        existing = collection.pets.get(subject)
        if existing is not None:
            return existing
        pet = Pet(
            id=f"pet_{uuid.uuid4().hex[:8]}",
            student_id=student_id,
            subject=subject,
            species=species,
            name=name,
        )
        collection.pets[subject] = pet
        self.save(collection)
        return pet

    def add_food(self, student_id: str, amount: int) -> PetCollection:
        collection = self.load(student_id)
        collection.pet_food += max(amount, 0)
        return self.save(collection)

    def feed(self, student_id: str, subject: str) -> Pet:
        collection = self.load(student_id)
        if collection.pet_food <= 0:
            raise ValueError("No pet food left")
        pet = collection.pets.get(subject)
        if pet is None:
            raise ValueError(f"No pet for subject: {subject}")
        collection.pet_food -= 1
        pet.add_experience(FEED_EXPERIENCE)
        pet.boost_happiness(FEED_HAPPINESS)
        collection.pets[subject] = pet
        self.save(collection)
        return pet


def pet_to_dict(pet: Pet) -> dict[str, Any]:
    return _pet_to_dict(pet)


def collection_to_dict(collection: PetCollection) -> dict[str, Any]:
    return {
        "student_id": collection.student_id,
        "pet_food": collection.pet_food,
        "pet_toys": list(collection.pet_toys),
        "pets": {subject: pet_to_dict(pet) for subject, pet in collection.pets.items()},
    }


def get_pet_store() -> PetStore:
    from deeptutor.services.path_service import get_path_service

    root = get_path_service().get_workspace_dir() / "k12" / "pets"
    return PetStore(root)
