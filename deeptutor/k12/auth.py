"""Local parent login codes for the K12 student app."""

from __future__ import annotations

import hashlib
import json
import re
import secrets
import time
from pathlib import Path
from typing import Any

_PHONE = re.compile(r"^1\d{10}$")
_EMAIL = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
_CODE_TTL = 300


class AuthError(ValueError):
    """Raised when an account or verification code is invalid."""


class AuthStore:
    def __init__(self, root: Path) -> None:
        self.root = Path(root)
        self.root.mkdir(parents=True, exist_ok=True)

    def send_code(self, account: str, channel: str) -> dict[str, Any]:
        account = account.strip()
        channel = channel.strip() or "phone"
        self._validate_account(account, channel)
        code = f"{secrets.randbelow(1_000_000):06d}"
        payload = {
            "account": account,
            "channel": channel,
            "code_hash": _hash_code(account, code),
            "expires_at": time.time() + _CODE_TTL,
        }
        self._write(account, payload)
        return {
            "sent": True,
            "expires_in": _CODE_TTL,
            "preview_code": code,
        }

    def login(self, account: str, code: str) -> dict[str, Any]:
        account = account.strip()
        code = code.strip()
        record = self._read(account)
        if record is None:
            raise AuthError("请先获取验证码")
        if float(record.get("expires_at") or 0) < time.time():
            raise AuthError("验证码已过期")
        if record.get("code_hash") != _hash_code(account, code):
            raise AuthError("验证码不正确")
        student_id = "stu-" + hashlib.sha256(account.encode("utf-8")).hexdigest()[:12]
        token = secrets.token_hex(16)
        session = {
            "account": account,
            "student_id": student_id,
            "token": token,
        }
        self._session_path(token).write_text(
            json.dumps(session, ensure_ascii=False),
            encoding="utf-8",
        )
        return session

    def _validate_account(self, account: str, channel: str) -> None:
        if channel == "email":
            if not _EMAIL.match(account):
                raise AuthError("请输入有效的家长邮箱")
            return
        if not _PHONE.match(account):
            raise AuthError("请输入有效的家长手机号")

    def _path(self, account: str) -> Path:
        digest = hashlib.sha256(account.encode("utf-8")).hexdigest()
        return self.root / f"{digest}.json"

    def _session_path(self, token: str) -> Path:
        return self.root / f"session-{token}.json"

    def _write(self, account: str, payload: dict[str, Any]) -> None:
        self._path(account).write_text(
            json.dumps(payload, ensure_ascii=False),
            encoding="utf-8",
        )

    def _read(self, account: str) -> dict[str, Any] | None:
        path = self._path(account)
        if not path.exists():
            return None
        return json.loads(path.read_text(encoding="utf-8"))


def _hash_code(account: str, code: str) -> str:
    return hashlib.sha256(f"{account}:{code}".encode("utf-8")).hexdigest()


_STORE: AuthStore | None = None


def get_auth_store() -> AuthStore:
    global _STORE
    if _STORE is None:
        from deeptutor.services.path_service import get_path_service

        root = get_path_service().get_workspace_dir() / "k12" / "auth"
        _STORE = AuthStore(root)
    return _STORE
