"""Standard-library helpers and test-only Ed25519 key objects.

The private key objects in this module belong to the simulated client/device.
Server registries contain public keys only.  No key material is written to the
workspace by the tests.  This is not a hardware security module.
"""
from __future__ import annotations

import base64
import hashlib
import hmac
import json
import os
import secrets
import uuid
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from typing import Any

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import ed25519


def utc_now() -> datetime:
    return datetime.now(timezone.utc)


def canonical_json(value: Any) -> bytes:
    """Return deterministic UTF-8 JSON for a signature payload."""
    return json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")


def sha256_bytes(value: bytes) -> bytes:
    return hashlib.sha256(value).digest()


def sha256_hex(value: bytes) -> str:
    return hashlib.sha256(value).hexdigest()


def random_id(prefix: str) -> str:
    return f"{prefix}-{uuid.uuid4().hex}"


def b64(value: bytes) -> str:
    return base64.urlsafe_b64encode(value).rstrip(b"=").decode("ascii")


def unb64(value: str) -> bytes:
    return base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))


def new_nonce() -> str:
    return b64(secrets.token_bytes(32))


def new_token() -> str:
    return secrets.token_urlsafe(32)


def token_hash(token: str) -> str:
    return sha256_hex(token.encode("ascii"))


def verify_ed25519(public_key_bytes: bytes, message: bytes, signature: bytes) -> bool:
    try:
        ed25519.Ed25519PublicKey.from_public_bytes(public_key_bytes).verify(signature, message)
        return True
    except Exception:
        return False


class SimulatedKey:
    """A client-side key with an explicit exportability model.

    ``exportable=True`` represents an ordinary software/USB data carrier.
    ``exportable=False`` only models a non-exporting API boundary; it does not
    establish physical non-exportability, tamper resistance or certification.
    """

    def __init__(self, key_id: str | None = None, *, exportable: bool = False,
                 kind: str = "hardware") -> None:
        self.key_id = key_id or random_id("key")
        self.kind = kind
        self.exportable = exportable
        self.status = "active"
        self.revoked_at: datetime | None = None
        self.revocation_reason: str | None = None
        self._private = ed25519.Ed25519PrivateKey.generate()
        self.public_key = self._private.public_key()
        self.public_key_bytes = self.public_key.public_bytes(
            serialization.Encoding.Raw, serialization.PublicFormat.Raw
        )
        self.public_key_hash = sha256_hex(self.public_key_bytes)
        self._pin_salt: bytes | None = None
        self._pin_hash: bytes | None = None
        self.unlocked_until: datetime | None = None
        self.last_backup_reason: str | None = None

    def sign(self, message: bytes) -> bytes:
        if self.status != "active":
            raise PermissionError("KEY_NOT_ACTIVE")
        return self._private.sign(message)

    def export_private(self) -> bytes:
        if not self.exportable:
            raise PermissionError("PRIVATE_KEY_NON_EXPORTABLE_MODEL")
        # Test-only software USB model. Never call this for a hardware model.
        return self._private.private_bytes(
            serialization.Encoding.Raw, serialization.PrivateFormat.Raw,
            serialization.NoEncryption(),
        )

    def enroll_backup_pin(self, pin: str) -> None:
        if len(pin) < 8:
            raise ValueError("TEST_PIN_TOO_SHORT")
        self._pin_salt = os.urandom(16)
        self._pin_hash = hashlib.pbkdf2_hmac(
            "sha256", pin.encode("utf-8"), self._pin_salt, 200_000
        )

    def unlock_backup(self, pin: str, reason: str, now: datetime) -> None:
        if self.status != "active":
            raise PermissionError("KEY_NOT_ACTIVE")
        if not reason.strip():
            raise PermissionError("BACKUP_REASON_REQUIRED")
        if not self._pin_salt or not self._pin_hash:
            raise PermissionError("BACKUP_PIN_NOT_ENROLLED")
        candidate = hashlib.pbkdf2_hmac(
            "sha256", pin.encode("utf-8"), self._pin_salt, 200_000
        )
        if not hmac.compare_digest(candidate, self._pin_hash):
            raise PermissionError("BACKUP_PIN_INVALID")
        self.unlocked_until = now + timedelta(minutes=5)
        self.last_backup_reason = reason.strip()

    def revoke(self, reason: str, now: datetime) -> None:
        if not reason.strip():
            raise ValueError("REVOCATION_REASON_REQUIRED")
        self.status = "revoked"
        self.revoked_at = now
        self.revocation_reason = reason.strip()
        self.unlocked_until = None


@dataclass(frozen=True)
class PublicKeyIdentity:
    """Public identity stored by the simulated server; no private key member."""

    key_id: str
    membership_id: str
    device_id: str
    public_key_bytes: bytes
    public_key_hash: str
    status: str = "active"
    generation: int = 0

    def verify(self, message: bytes, signature: bytes) -> bool:
        if self.status != "active":
            return False
        try:
            ed25519.Ed25519PublicKey.from_public_bytes(self.public_key_bytes).verify(
                signature, message
            )
            return True
        except Exception:
            return False


class KeyRegistry:
    """Public-key registry; private keys cannot be stored through this API."""

    def __init__(self) -> None:
        self.identities: dict[str, PublicKeyIdentity] = {}
        self.public_hashes: dict[str, str] = {}

    def register(self, identity: PublicKeyIdentity) -> None:
        if identity.key_id in self.identities or identity.public_key_hash in self.public_hashes:
            raise ValueError("DUPLICATE_KEY_IDENTITY")
        self.identities[identity.key_id] = identity
        self.public_hashes[identity.public_key_hash] = identity.key_id

    def get(self, key_id: str) -> PublicKeyIdentity:
        try:
            return self.identities[key_id]
        except KeyError as exc:
            raise PermissionError("UNKNOWN_KEY") from exc

    def revoke(self, key_id: str, reason: str, now: datetime) -> None:
        if not reason.strip():
            raise ValueError("REVOCATION_REASON_REQUIRED")
        old = self.identities[key_id]
        self.identities[key_id] = PublicKeyIdentity(
            key_id=old.key_id, membership_id=old.membership_id,
            device_id=old.device_id, public_key_bytes=old.public_key_bytes,
            public_key_hash=old.public_key_hash, status="revoked",
            generation=old.generation,
        )
