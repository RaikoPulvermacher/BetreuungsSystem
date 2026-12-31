"""Experimental sanitized, append-only audit model.

The hash chain is only a test aid. It does not replace database privileges,
separate log storage, retention rules, or protection against privileged admins.
"""
from __future__ import annotations

import hashlib
import threading
from dataclasses import dataclass

from .core import Clock
from .crypto import canonical_json


class AuditError(PermissionError):
    pass


@dataclass(frozen=True)
class AuditEvent:
    sequence: int
    timestamp: str
    event: str
    actor_id: str | None
    key_id: str | None
    operation: str
    target_revision: str | None
    result: str
    reason_code: str | None
    previous_hash: str
    event_hash: str


class AuditLog:
    def __init__(self, clock: Clock | None = None) -> None:
        self.clock = clock or Clock()
        self.events: list[AuditEvent] = []
        self._lock = threading.Lock()

    def append(self, *, event: str, actor_id: str | None = None,
               key_id: str | None = None, operation: str, target_revision: str | None = None,
               result: str, reason_code: str | None = None, **fields) -> AuditEvent:
        blocked = ("token", "pin", "secret", "private", "signature", "password")
        if any(any(word in key.lower() for word in blocked) for key in fields):
            raise AuditError("SECRET_FIELD_REFUSED")
        # Free-form values are deliberately not accepted into this test log.
        if fields:
            raise AuditError("UNAPPROVED_AUDIT_FIELDS")
        with self._lock:
            previous = self.events[-1].event_hash if self.events else "0" * 64
            body = {
                "sequence": len(self.events) + 1, "timestamp": self.clock.now().isoformat(),
                "event": event, "actor_id": actor_id, "key_id": key_id,
                "operation": operation, "target_revision": target_revision,
                "result": result, "reason_code": reason_code, "previous_hash": previous,
            }
            digest = hashlib.sha256(canonical_json(body)).hexdigest()
            saved = AuditEvent(**body, event_hash=digest)
            self.events.append(saved)
            return saved

    def update(self, sequence: int, **fields) -> None:
        raise AuditError("AUDIT_UPDATE_BLOCKED_IN_MODEL")

    def delete(self, sequence: int) -> None:
        raise AuditError("AUDIT_DELETE_BLOCKED_IN_MODEL")

    def truncate(self) -> None:
        raise AuditError("AUDIT_TRUNCATE_BLOCKED_IN_MODEL")

    def verify_chain(self) -> bool:
        previous = "0" * 64
        for event in self.events:
            body = {
                "sequence": event.sequence, "timestamp": event.timestamp,
                "event": event.event, "actor_id": event.actor_id, "key_id": event.key_id,
                "operation": event.operation, "target_revision": event.target_revision,
                "result": event.result, "reason_code": event.reason_code,
                "previous_hash": previous,
            }
            if event.previous_hash != previous:
                return False
            if hashlib.sha256(canonical_json(body)).hexdigest() != event.event_hash:
                return False
            previous = event.event_hash
        return True
