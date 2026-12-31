"""Experimental disclosure-consent policy; not a legal determination."""
from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime
from typing import Iterable

from .core import Clock


class ConsentError(PermissionError):
    pass


@dataclass(frozen=True)
class ConsentRecord:
    consent_id: str
    org_id: str
    case_id: str
    purpose: str
    recipient: str
    fields: frozenset[str]
    valid_from: datetime
    valid_until: datetime | None = None
    revoked_at: datetime | None = None


class ConsentService:
    """Require exact purpose, recipient, case, fields and current validity."""

    def __init__(self, clock: Clock | None = None) -> None:
        self.clock = clock or Clock()
        self.records: dict[str, ConsentRecord] = {}

    def grant(self, record: ConsentRecord) -> None:
        if not record.fields:
            raise ValueError("CONSENT_FIELDS_REQUIRED")
        if record.valid_until is not None and record.valid_until <= record.valid_from:
            raise ValueError("CONSENT_VALIDITY_INVALID")
        self.records[record.consent_id] = record

    def revoke(self, consent_id: str) -> None:
        old = self.records[consent_id]
        self.records[consent_id] = ConsentRecord(
            consent_id=old.consent_id, org_id=old.org_id, case_id=old.case_id,
            purpose=old.purpose, recipient=old.recipient, fields=old.fields,
            valid_from=old.valid_from, valid_until=old.valid_until,
            revoked_at=self.clock.now(),
        )

    def authorize(self, *, org_id: str, case_id: str, purpose: str,
                  recipient: str, fields: Iterable[str]) -> str:
        requested = frozenset(fields)
        now = self.clock.now()
        for record in self.records.values():
            if (record.org_id == org_id and record.case_id == case_id and
                    record.purpose == purpose and record.recipient == recipient and
                    requested <= record.fields and record.revoked_at is None and
                    record.valid_from <= now and
                    (record.valid_until is None or record.valid_until > now)):
                return "ALLOW"
        return "CONSENT_MISSING_REVOKED_EXPIRED_OR_SCOPE_MISMATCH"

    def require(self, **kwargs) -> None:
        result = self.authorize(**kwargs)
        if result != "ALLOW":
            raise ConsentError(result)
