"""Experimental hardware/USB key and bound one-time write-release models.

No cryptographic algorithm is implemented here: Ed25519 comes from the
`cryptography` package. A software USB key is exportable and is not a hardware
security key. The hardware API is only a stand-in and cannot prove physical
non-exportability, tamper resistance, or device certification.
"""
from __future__ import annotations

import threading
from dataclasses import dataclass
from datetime import datetime, timedelta

from .core import AuthorizationService, Clock
from .crypto import (
    KeyRegistry, PublicKeyIdentity, SimulatedKey, canonical_json,
    new_nonce, random_id, token_hash,
)


class ReleaseError(PermissionError):
    pass


@dataclass(frozen=True)
class ReleaseScope:
    key_id: str
    membership_id: str
    device_id: str
    session_id: str
    case_id: str
    module: str
    operation: str
    object_revision: str
    field: str | None = None
    purpose: str = "canonical-write"


@dataclass
class ReleaseTicket:
    """Client-held ticket; the raw nonce is returned only here."""

    grant_id: str
    scope: ReleaseScope
    nonce: str
    created_at: datetime
    expires_at: datetime


@dataclass
class ReleaseRecord:
    """Server-side metadata; only a nonce hash, never the raw nonce."""

    grant_id: str
    scope: ReleaseScope
    nonce_hash: str
    created_at: datetime
    expires_at: datetime
    used_at: datetime | None = None
    revoked_at: datetime | None = None
    revocation_reason: str | None = None
    approval_reason: str | None = None
    signed_at: datetime | None = None


@dataclass
class SignedRelease:
    ticket: ReleaseTicket
    signature: bytes
    approval_reason: str


class SimulatedHardwareDevice:
    """Client-side non-exporting API simulation, not a physical device."""

    def __init__(self, key: SimulatedKey) -> None:
        self.key = key

    def sign_release(self, payload: bytes, now: datetime, pin: str, reason: str) -> bytes:
        if self.key.status != "active":
            raise ReleaseError("KEY_NOT_ACTIVE")
        self.key.unlock_backup(pin, reason, now)
        if self.key.unlocked_until is None or now >= self.key.unlocked_until:
            raise ReleaseError("BACKUP_LOCK_EXPIRED")
        return self.key.sign(payload)


class SoftwareUSBKey:
    """Ordinary exportable data carrier; explicitly not a cryptographic token."""

    def __init__(self, key: SimulatedKey) -> None:
        if not key.exportable:
            raise ValueError("USE_EXPORTABLE_KEY_FOR_SOFTWARE_USB_MODEL")
        self.key = key

    def export(self) -> bytes:
        return self.key.export_private()

    def copy_to(self, other: "SoftwareUSBKey") -> None:
        # Deliberately demonstrates why a copied data carrier is not a hardware key.
        other.key = self.key


def release_payload(ticket: ReleaseTicket, approval_reason: str) -> bytes:
    scope = ticket.scope
    return canonical_json({
        "purpose": "hardware-write-release", "grant_id": ticket.grant_id,
        "nonce": ticket.nonce,
        "scope": {
            "key_id": scope.key_id, "membership_id": scope.membership_id,
            "device_id": scope.device_id, "session_id": scope.session_id,
            "case_id": scope.case_id, "module": scope.module,
            "operation": scope.operation, "object_revision": scope.object_revision,
            "field": scope.field,
        },
        "issued_at": ticket.created_at.isoformat(),
        "expires_at": ticket.expires_at.isoformat(),
        "approval_reason": approval_reason,
    })


class WriteReleaseService:
    """Issue, sign, verify and atomically consume operation-bound releases.

    The service registry contains public keys only. The client supplies a
    ``SimulatedHardwareDevice`` for signing. A grant is valid only for its exact
    key/account/device/session/case/module/operation/revision/field scope and is
    consumed at most once.
    """

    def __init__(self, clock: Clock | None = None, ttl_seconds: int = 120,
                 auth: AuthorizationService | None = None) -> None:
        self.clock = clock or Clock()
        self.ttl_seconds = ttl_seconds
        self.auth = auth
        self.registry = KeyRegistry()
        self.records: dict[str, ReleaseRecord] = {}
        self.events: list[dict] = []
        self._lock = threading.RLock()

    def register(self, identity: PublicKeyIdentity) -> None:
        self.registry.register(identity)

    def _active_identity(self, key_id: str, membership_id: str, device_id: str) -> PublicKeyIdentity:
        try:
            identity = self.registry.get(key_id)
        except PermissionError as exc:
            raise ReleaseError("KEY_NOT_REGISTERED") from exc
        if (identity.status != "active" or identity.membership_id != membership_id or
                identity.device_id != device_id):
            raise ReleaseError("KEY_ACCOUNT_OR_DEVICE_MISMATCH")
        return identity

    def issue(self, *, key_id: str, membership_id: str, device_id: str,
              session_id: str, case_id: str, module: str, operation: str,
              object_revision: str, field: str | None = None) -> ReleaseTicket:
        self._active_identity(key_id, membership_id, device_id)
        if self.auth is not None:
            session = self.auth.sessions.get(session_id)
            if not session or session.membership_id != membership_id:
                raise ReleaseError("RELEASE_SESSION_NOT_FOUND")
            self.auth.require_active_session(session)
        now = self.clock.now()
        scope = ReleaseScope(key_id, membership_id, device_id, session_id, case_id,
                             module, operation, object_revision, field)
        grant_id = random_id("release")
        nonce = new_nonce()
        ticket = ReleaseTicket(grant_id, scope, nonce, now,
                               now + timedelta(seconds=self.ttl_seconds))
        self.records[grant_id] = ReleaseRecord(
            grant_id, scope, token_hash(nonce), now, ticket.expires_at
        )
        return ticket

    def sign(self, ticket: ReleaseTicket, device: SimulatedHardwareDevice,
             pin: str, reason: str) -> SignedRelease:
        if not reason.strip():
            raise ReleaseError("APPROVAL_REASON_REQUIRED")
        record = self.records.get(ticket.grant_id)
        if not record or record.scope != ticket.scope:
            raise ReleaseError("UNKNOWN_OR_ALTERED_RELEASE")
        if token_hash(ticket.nonce) != record.nonce_hash:
            raise ReleaseError("RELEASE_NONCE_MISMATCH")
        if record.used_at is not None or record.revoked_at is not None:
            raise ReleaseError("RELEASE_REPLAY_OR_REVOKED")
        if record.signed_at is not None:
            raise ReleaseError("RELEASE_ALREADY_SIGNED")
        now = self.clock.now()
        if now < ticket.created_at or now >= ticket.expires_at:
            raise ReleaseError("RELEASE_EXPIRED_OR_NOT_YET_VALID")
        identity = self._active_identity(ticket.scope.key_id, ticket.scope.membership_id,
                                         ticket.scope.device_id)
        if (device.key.key_id != ticket.scope.key_id or
                device.key.public_key_hash != identity.public_key_hash):
            raise ReleaseError("SIGNING_KEY_MISMATCH")
        signature = device.sign_release(release_payload(ticket, reason.strip()), now, pin, reason)
        record.approval_reason = reason.strip()
        record.signed_at = now
        self.events.append({"event": "release.signed", "grant_id": ticket.grant_id})
        return SignedRelease(ticket, signature, reason.strip())

    def verify_and_consume(self, signed: SignedRelease, *, session_id: str,
                           membership_id: str, object_revision: str) -> bool:
        ticket = signed.ticket
        record = self.records.get(ticket.grant_id)
        if not record or record.scope != ticket.scope:
            raise ReleaseError("UNKNOWN_OR_ALTERED_RELEASE")
        if token_hash(ticket.nonce) != record.nonce_hash:
            raise ReleaseError("RELEASE_NONCE_MISMATCH")
        scope = ticket.scope
        if scope.session_id != session_id or scope.membership_id != membership_id:
            raise ReleaseError("RELEASE_SESSION_OR_ACCOUNT_MISMATCH")
        if object_revision != scope.object_revision:
            raise ReleaseError("STALE_OBJECT_REVISION")
        now = self.clock.now()
        if now < record.created_at or now >= record.expires_at:
            raise ReleaseError("RELEASE_EXPIRED_OR_NOT_YET_VALID")
        if (record.signed_at is None or not signed.approval_reason.strip() or
                signed.approval_reason != record.approval_reason):
            raise ReleaseError("RELEASE_APPROVAL_REASON_MISMATCH")
        identity = self._active_identity(scope.key_id, scope.membership_id, scope.device_id)
        if not identity.verify(release_payload(ticket, signed.approval_reason), signed.signature):
            raise ReleaseError("RELEASE_SIGNATURE_INVALID")
        with self._lock:
            # The second check is the atomic single-use boundary in this model.
            if record.used_at is not None or record.revoked_at is not None:
                raise ReleaseError("RELEASE_REPLAY_OR_REVOKED")
            record.used_at = now
            self.events.append({"event": "release.consumed", "grant_id": ticket.grant_id})
            return True

    def revoke(self, grant_id: str, reason: str) -> None:
        if not reason.strip():
            raise ValueError("REVOCATION_REASON_REQUIRED")
        record = self.records[grant_id]
        record.revoked_at = self.clock.now()
        record.revocation_reason = reason.strip()
        self.events.append({"event": "release.revoked", "grant_id": grant_id})
