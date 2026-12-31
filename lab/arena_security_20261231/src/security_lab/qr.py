"""Separate experimental QR data-release and QR-login models.

A QR reference is opaque and contains no personal data. These are in-memory
simulations, not a WebAuthn implementation, a QR renderer, or a production API.
"""
from __future__ import annotations

import threading
from dataclasses import dataclass
from datetime import datetime, timedelta
from typing import Callable, Iterable

from .consent import ConsentService
from .core import (
    AuthorizationError, AuthorizationService, Clock, SessionIssue,
)
from .crypto import (
    SimulatedKey, canonical_json, new_nonce, random_id, token_hash, verify_ed25519,
)


class QRError(PermissionError):
    pass


@dataclass(frozen=True)
class QRRequest:
    request_id: str
    membership_id: str
    device_id: str
    org_id: str
    case_id: str
    purpose: str
    recipient: str
    fields: frozenset[str]
    created_at: datetime


@dataclass
class QRGrant:
    """Server-side grant metadata; the raw reference is not stored here."""

    grant_id: str
    reference_hash: str
    request: QRRequest
    created_at: datetime
    expires_at: datetime
    used_at: datetime | None = None
    revoked_at: datetime | None = None
    revocation_reason: str | None = None


@dataclass
class QRTicket:
    """Client-held opaque reference, returned once by office approval."""

    grant_id: str
    raw_reference: str
    request: QRRequest


@dataclass
class QRRedemption:
    grant_id: str
    case_id: str
    purpose: str
    recipient: str
    released_fields: frozenset[str]
    payload: dict


class QRDataReleaseService:
    def __init__(self, auth: AuthorizationService, consent: ConsentService,
                 clock: Clock | None = None, ttl_seconds: int = 3600,
                 data_provider: Callable[[str, frozenset[str]], dict] | None = None) -> None:
        self.auth = auth
        self.consent = consent
        self.clock = clock or auth.clock
        self.ttl_seconds = ttl_seconds
        if self.ttl_seconds > 3600:
            raise ValueError("QR_TTL_CANNOT_EXCEED_60_MINUTES")
        self.data_provider = data_provider
        self.requests: dict[str, QRRequest] = {}
        self.grants: dict[str, QRGrant] = {}
        self._lock = threading.RLock()

    def create_request(self, raw_token: str, *, org_id: str, case_id: str,
                       purpose: str, recipient: str,
                       fields: Iterable[str]) -> QRRequest:
        requested = frozenset(fields)
        if not requested or not purpose.strip() or not recipient.strip():
            raise QRError("QR_REQUEST_SCOPE_REQUIRED")
        session = self.auth.session_from_token(raw_token)
        self.auth.require_active_session(session)
        # Live case and field checks happen at request and again at redemption.
        for field in requested:
            decision = self.auth.authorize(raw_token, org_id, case_id, "qr", "read", field)
            if not decision.allowed:
                raise QRError(f"QR_REQUEST_DENIED:{decision.reason}")
        request = QRRequest(
            request_id=random_id("qr-request"), membership_id=session.membership_id,
            device_id=session.device_id, org_id=org_id, case_id=case_id,
            purpose=purpose, recipient=recipient, fields=requested,
            created_at=self.clock.now(),
        )
        self.requests[request.request_id] = request
        return request

    def office_approve(self, request_id: str, raw_token: str, *, reason_code: str) -> QRTicket:
        if not reason_code.strip():
            raise QRError("OFFICE_APPROVAL_REASON_REQUIRED")
        request = self.requests[request_id]
        decision = self.auth.authorize(raw_token, request.org_id, request.case_id,
                                       "office", "approve")
        if not decision.allowed:
            raise QRError(f"OFFICE_APPROVAL_DENIED:{decision.reason}")
        session = self.auth.session_from_token(raw_token)
        if session.membership_id == request.membership_id:
            raise QRError("SELF_APPROVAL_NOT_ALLOWED")
        now = self.clock.now()
        raw_reference = new_nonce()
        grant = QRGrant(
            grant_id=random_id("qr-grant"), reference_hash=token_hash(raw_reference),
            request=request, created_at=now,
            expires_at=now + timedelta(seconds=self.ttl_seconds),
        )
        self.grants[grant.grant_id] = grant
        self.auth.record("qr.office_approved", grant_id=grant.grant_id,
                         case_id=request.case_id, reason_code=reason_code.strip())
        return QRTicket(grant.grant_id, raw_reference, request)

    def _proof_payload(self, ticket: QRTicket, *, membership_id: str,
                       device_id: str) -> bytes:
        request = ticket.request
        return canonical_json({
            "purpose": "qr-data-redemption", "grant_id": ticket.grant_id,
            "reference_hash": token_hash(ticket.raw_reference),
            "membership_id": membership_id, "device_id": device_id,
            "case_id": request.case_id, "purpose": request.purpose,
            "recipient": request.recipient, "fields": sorted(request.fields),
        })

    def redeem(self, ticket: QRTicket, raw_token: str, *,
               device_key: SimulatedKey, device_id: str, proof: bytes) -> QRRedemption:
        grant = self.grants.get(ticket.grant_id)
        if not grant or grant.reference_hash != token_hash(ticket.raw_reference):
            raise QRError("QR_REFERENCE_UNKNOWN_OR_ALTERED")
        request = grant.request
        if ticket.request != request:
            raise QRError("QR_REQUEST_ALTERED")
        session = self.auth.session_from_token(raw_token)
        principal, device = self.auth.require_active_session(session)
        if (session.membership_id != request.membership_id or
                session.device_id != request.device_id or device_id != request.device_id):
            raise QRError("QR_RECIPIENT_OR_DEVICE_MISMATCH")
        if device_key.public_key_bytes != device.public_key_bytes:
            raise QRError("QR_DEVICE_KEY_MISMATCH")
        if not verify_ed25519(device.public_key_bytes,
                              self._proof_payload(ticket, membership_id=session.membership_id,
                                                  device_id=device_id), proof):
            raise QRError("QR_PROOF_INVALID")
        now = self.clock.now()
        if grant.used_at is not None or grant.revoked_at is not None or grant.expires_at <= now:
            raise QRError("QR_EXPIRED_USED_OR_REVOKED")
        self.consent.require(org_id=request.org_id, case_id=request.case_id,
                             purpose=request.purpose, recipient=request.recipient,
                             fields=request.fields)
        for field in request.fields:
            decision = self.auth.authorize(raw_token, request.org_id, request.case_id,
                                           "qr", "read", field)
            if not decision.allowed:
                raise QRError(f"QR_LIVE_RIGHTS_DENIED:{decision.reason}")
        with self._lock:
            if grant.used_at is not None or grant.revoked_at is not None or grant.expires_at <= now:
                raise QRError("QR_EXPIRED_USED_OR_REVOKED")
            grant.used_at = now
        payload = self.data_provider(request.case_id, request.fields) if self.data_provider else {}
        self.auth.record("qr.redeemed", grant_id=grant.grant_id, case_id=request.case_id,
                         recipient=request.recipient, purpose=request.purpose)
        return QRRedemption(grant.grant_id, request.case_id, request.purpose,
                            request.recipient, request.fields, payload)

    def revoke(self, grant_id: str, reason: str) -> None:
        if not reason.strip():
            raise ValueError("REVOCATION_REASON_REQUIRED")
        grant = self.grants[grant_id]
        grant.revoked_at = self.clock.now()
        grant.revocation_reason = reason.strip()


class QRLoginService:
    """QR sign-in only; it never returns a hardware write release."""

    def __init__(self, auth: AuthorizationService) -> None:
        self.auth = auth
        self.browser_by_challenge: dict[str, str] = {}

    def begin_login(self, account_id: str, device_id: str, browser_id: str) -> str:
        if not browser_id.strip():
            raise QRError("BROWSER_BINDING_REQUIRED")
        challenge = self.auth.begin_challenge(account_id, device_id, ttl_seconds=300)
        self.browser_by_challenge[token_hash(challenge)] = browser_id
        return challenge

    def complete_login(self, challenge: str, browser_id: str, *,
                       device_key: SimulatedKey, device_id: str) -> SessionIssue:
        saved_browser = self.browser_by_challenge.get(token_hash(challenge))
        if not saved_browser or saved_browser != browser_id:
            raise QRError("QR_LOGIN_BROWSER_MISMATCH")
        saved = self.auth.challenges.get(token_hash(challenge))
        if not saved:
            raise QRError("QR_LOGIN_CHALLENGE_UNKNOWN")
        principal = self.auth.principals.get(saved.account_id)
        if not principal:
            raise QRError("QR_LOGIN_ACCOUNT_UNKNOWN")
        message = canonical_json({
            "purpose": "session-registration", "account_id": principal.account_id,
            "membership_id": principal.membership_id, "device_id": device_id,
            "challenge": challenge,
        })
        return self.auth.create_session(principal.account_id, device_id,
                                        device_key.sign(message), challenge=challenge)
