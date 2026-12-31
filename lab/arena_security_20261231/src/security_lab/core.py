"""Experimental central authorization chain using fictional identities only.

This module simulates policy decisions. It is not the project's API, an identity
provider, a SQL session binder, or a production security control.
"""
from __future__ import annotations

import threading
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from typing import Callable

from .crypto import (
    canonical_json, new_token, random_id, sha256_hex, token_hash, verify_ed25519,
)


class AuthorizationError(PermissionError):
    pass


@dataclass
class Clock:
    """Injectable clock; tests can advance time without sleeping."""

    offset_seconds: float = 0.0

    def now(self) -> datetime:
        return datetime.now(timezone.utc) + timedelta(seconds=self.offset_seconds)

    def advance(self, seconds: float) -> "Clock":
        self.offset_seconds += seconds
        return self


@dataclass
class Principal:
    person_id: str
    account_id: str
    membership_id: str
    org_id: str
    role: str
    active: bool = True


@dataclass
class Case:
    case_id: str
    org_id: str
    person_id: str
    active: bool = True


@dataclass
class Device:
    device_id: str
    membership_id: str
    public_key_bytes: bytes
    active: bool = True
    revoked_at: datetime | None = None

    @property
    def public_key_hash(self) -> str:
        return sha256_hex(self.public_key_bytes)


@dataclass
class Session:
    session_id: str
    connection_id: int
    membership_id: str
    device_id: str
    token_hash: str
    created_at: datetime
    expires_at: datetime
    last_activity_at: datetime
    revoked_at: datetime | None = None
    revocation_reason: str | None = None


@dataclass(frozen=True)
class CasePermission:
    org_id: str
    case_id: str
    membership_id: str
    permission: str
    valid_from: datetime
    valid_until: datetime | None = None
    revoked_at: datetime | None = None
    revocation_reason: str | None = None


@dataclass(frozen=True)
class OperationGrant:
    module: str
    operation: str
    permission: str
    roles: frozenset[str]
    requires_write_release: bool = False
    field_permission: str | None = None


@dataclass
class AuthDecision:
    allowed: bool
    reason: str
    session_id: str | None = None
    membership_id: str | None = None
    requires_write_release: bool = False


@dataclass
class SessionIssue:
    session: Session
    raw_token: str
    challenge: str


@dataclass
class Challenge:
    challenge_hash: str
    account_id: str
    membership_id: str
    device_id: str
    expires_at: datetime
    consumed_at: datetime | None = None


class AuthorizationService:
    """RBAC plus object, field, time and session attributes.

    The actor is always read from the server-side session. A caller cannot pass
    a membership ID to ``authorize``. Challenge and token raw values are returned
    once to the simulated client; the service stores their hashes.
    """

    def __init__(self, clock: Clock | None = None) -> None:
        self.clock = clock or Clock()
        self.principals: dict[str, Principal] = {}
        self.memberships: dict[str, Principal] = {}
        self.cases: dict[str, Case] = {}
        self.devices: dict[str, Device] = {}
        self.sessions: dict[str, Session] = {}
        self.session_tokens: dict[str, str] = {}
        self.challenges: dict[str, Challenge] = {}
        self.permissions: dict[tuple[str, str, str, str], CasePermission] = {}
        self.operation_grants: dict[tuple[str, str], OperationGrant] = {}
        self.field_permissions: set[tuple[str, str, str, str]] = set()
        self.audit: list[dict] = []
        self._lock = threading.RLock()
        self._connection_counter = 1000

    def register_principal(self, principal: Principal) -> None:
        if (principal.account_id in self.principals or
                principal.membership_id in self.memberships):
            raise ValueError("DUPLICATE_PRINCIPAL")
        self.principals[principal.account_id] = principal
        self.memberships[principal.membership_id] = principal

    def register_case(self, case: Case) -> None:
        if case.case_id in self.cases:
            raise ValueError("DUPLICATE_CASE")
        if case.org_id not in {p.org_id for p in self.principals.values()}:
            raise ValueError("UNKNOWN_ORGANIZATION")
        self.cases[case.case_id] = case

    def register_operation(self, grant: OperationGrant) -> None:
        self.operation_grants[(grant.module, grant.operation)] = grant

    def grant_case_permission(self, permission: CasePermission) -> None:
        case = self.cases.get(permission.case_id)
        if not case or case.org_id != permission.org_id or not case.active:
            raise AuthorizationError("UNKNOWN_OR_INACTIVE_CASE")
        key = (permission.org_id, permission.case_id,
               permission.membership_id, permission.permission)
        self.permissions[key] = permission

    def grant_field_permission(self, membership_id: str, case_id: str,
                               field: str, permission: str) -> None:
        self.field_permissions.add((membership_id, case_id, field, permission))

    def register_device(self, device: Device) -> None:
        if device.device_id in self.devices:
            raise ValueError("DUPLICATE_DEVICE")
        if device.membership_id not in self.memberships:
            raise AuthorizationError("UNKNOWN_ACCOUNT")
        self.devices[device.device_id] = device

    def _active_device(self, device_id: str, membership_id: str) -> Device:
        device = self.devices.get(device_id)
        if not device or not device.active or device.revoked_at is not None:
            raise AuthorizationError("DEVICE_INACTIVE_OR_REVOKED")
        if device.membership_id != membership_id:
            raise AuthorizationError("DEVICE_ACCOUNT_MISMATCH")
        return device

    def begin_challenge(self, account_id: str, device_id: str, *,
                        ttl_seconds: int = 300) -> str:
        """Create a fresh, short-lived, account/device-bound challenge."""
        principal = self.principals.get(account_id)
        if not principal or not principal.active:
            raise AuthorizationError("ACCOUNT_INACTIVE")
        self._active_device(device_id, principal.membership_id)
        raw = new_token()
        challenge = Challenge(
            challenge_hash=token_hash(raw), account_id=account_id,
            membership_id=principal.membership_id, device_id=device_id,
            expires_at=self.clock.now() + timedelta(seconds=ttl_seconds),
        )
        self.challenges[challenge.challenge_hash] = challenge
        return raw

    def create_session(self, account_id: str, device_id: str, proof: bytes,
                       *, challenge: str, ttl_seconds: int = 3600) -> SessionIssue:
        """Consume a registered challenge after a valid device-key proof."""
        principal = self.principals.get(account_id)
        if not principal or not principal.active:
            raise AuthorizationError("ACCOUNT_INACTIVE")
        self._active_device(device_id, principal.membership_id)
        challenge_hash = token_hash(challenge)
        saved = self.challenges.get(challenge_hash)
        now = self.clock.now()
        if (not saved or saved.consumed_at is not None or saved.expires_at <= now or
                saved.account_id != account_id or saved.device_id != device_id or
                saved.membership_id != principal.membership_id):
            raise AuthorizationError("CHALLENGE_INVALID_EXPIRED_OR_USED")
        message = canonical_json({
            "purpose": "session-registration", "account_id": account_id,
            "membership_id": principal.membership_id, "device_id": device_id,
            "challenge": challenge,
        })
        device = self.devices[device_id]
        if not verify_ed25519(device.public_key_bytes, message, proof):
            raise AuthorizationError("DEVICE_PROOF_INVALID")
        with self._lock:
            # Re-check while holding the lock so parallel redemption cannot both win.
            if saved.consumed_at is not None:
                raise AuthorizationError("CHALLENGE_INVALID_EXPIRED_OR_USED")
            saved.consumed_at = now
            self._connection_counter += 1
            session_id = random_id("session")
            raw_token = new_token()
            session = Session(
                session_id=session_id, connection_id=self._connection_counter,
                membership_id=principal.membership_id, device_id=device_id,
                token_hash=token_hash(raw_token), created_at=now,
                expires_at=now + timedelta(seconds=ttl_seconds), last_activity_at=now,
            )
            self.sessions[session_id] = session
            self.session_tokens[session.token_hash] = session_id
            return SessionIssue(session, raw_token, challenge)

    def session_from_token(self, raw_token: str) -> Session:
        session_id = self.session_tokens.get(token_hash(raw_token))
        if not session_id:
            raise AuthorizationError("INVALID_SESSION")
        return self.sessions[session_id]

    def require_active_session(self, session: Session) -> tuple[Principal, Device]:
        now = self.clock.now()
        if session.revoked_at is not None:
            raise AuthorizationError("SESSION_REVOKED")
        if session.expires_at <= now or session.last_activity_at + timedelta(hours=1) <= now:
            raise AuthorizationError("SESSION_EXPIRED")
        principal = self.memberships.get(session.membership_id)
        if not principal or not principal.active:
            raise AuthorizationError("ACCOUNT_INACTIVE")
        device = self._active_device(session.device_id, session.membership_id)
        session.last_activity_at = now
        return principal, device

    def revoke_session(self, session_id: str, reason: str) -> None:
        if not reason.strip():
            raise ValueError("REASON_REQUIRED")
        session = self.sessions[session_id]
        session.revoked_at = self.clock.now()
        session.revocation_reason = reason.strip()

    def revoke_device(self, device_id: str, reason: str) -> None:
        if not reason.strip():
            raise ValueError("REASON_REQUIRED")
        device = self.devices[device_id]
        device.active = False
        device.revoked_at = self.clock.now()
        for session in self.sessions.values():
            if session.device_id == device_id and session.revoked_at is None:
                self.revoke_session(session.session_id, reason)

    def revoke_permission(self, org_id: str, case_id: str, membership_id: str,
                          permission: str, reason: str = "test revocation") -> None:
        key = (org_id, case_id, membership_id, permission)
        if key not in self.permissions:
            raise KeyError(key)
        old = self.permissions[key]
        self.permissions[key] = CasePermission(
            org_id=org_id, case_id=case_id, membership_id=membership_id,
            permission=permission, valid_from=old.valid_from,
            valid_until=old.valid_until, revoked_at=self.clock.now(),
            revocation_reason=reason.strip() or "test revocation",
        )

    def _permission_active(self, permission: CasePermission | None, now: datetime) -> bool:
        return bool(
            permission and permission.revoked_at is None and
            permission.valid_from <= now and
            (permission.valid_until is None or permission.valid_until > now)
        )

    def authorize(self, raw_token: str, org_id: str, case_id: str, module: str,
                  operation: str, field: str | None = None, *,
                  history: bool = False) -> AuthDecision:
        """Evaluate all attributes at decision time; no caller-supplied actor."""
        session: Session | None = None
        try:
            session = self.session_from_token(raw_token)
            principal, _ = self.require_active_session(session)
            case = self.cases.get(case_id)
            if not case or not case.active or case.org_id != org_id:
                return AuthDecision(False, "CASE_ISOLATION", session.session_id, session.membership_id)
            if principal.org_id != org_id:
                return AuthDecision(False, "ORG_ISOLATION", session.session_id, session.membership_id)
            grant = self.operation_grants.get((module, operation))
            if not grant:
                return AuthDecision(False, "OPERATION_NOT_REGISTERED", session.session_id, session.membership_id)
            if principal.role not in grant.roles:
                return AuthDecision(False, "ROLE_DENIED", session.session_id, session.membership_id)
            now = self.clock.now()
            permission = self.permissions.get(
                (org_id, case_id, session.membership_id, grant.permission)
            )
            if not self._permission_active(permission, now):
                return AuthDecision(False, "CASE_PERMISSION_DENIED", session.session_id, session.membership_id)
            if history:
                hp = self.permissions.get((org_id, case_id, session.membership_id, "history.read"))
                if not self._permission_active(hp, now):
                    return AuthDecision(False, "HISTORY_PERMISSION_DENIED", session.session_id, session.membership_id)
            if field is not None and grant.field_permission:
                if (session.membership_id, case_id, field, grant.field_permission) not in self.field_permissions:
                    return AuthDecision(False, "FIELD_PERMISSION_DENIED", session.session_id, session.membership_id)
            return AuthDecision(True, "ALLOW", session.session_id, session.membership_id,
                                grant.requires_write_release)
        except AuthorizationError as exc:
            return AuthDecision(False, str(exc),
                                session.session_id if session else None,
                                session.membership_id if session else None)

    def authorize_write(self, raw_token: str, org_id: str, case_id: str,
                        module: str, operation: str, field: str | None = None,
                        release_validator: Callable[[], bool] | None = None) -> AuthDecision:
        """Require a fresh release in addition to the policy precheck."""
        decision = self.authorize(raw_token, org_id, case_id, module, operation, field)
        if not decision.allowed:
            return decision
        if decision.requires_write_release:
            try:
                valid = bool(release_validator and release_validator())
            except Exception:
                valid = False
            if not valid:
                return AuthDecision(False, "WRITE_RELEASE_REQUIRED", decision.session_id,
                                    decision.membership_id, True)
        return decision

    def require(self, raw_token: str, org_id: str, case_id: str, module: str,
                operation: str, field: str | None = None, *, history: bool = False) -> AuthDecision:
        decision = self.authorize(raw_token, org_id, case_id, module, operation, field, history=history)
        if not decision.allowed:
            raise AuthorizationError(decision.reason)
        return decision

    def record(self, event: str, **fields) -> None:
        """Append a sanitized simulation event; secret-like fields are omitted."""
        blocked = ("token", "pin", "secret", "private", "signature", "password")
        safe = {k: v for k, v in fields.items()
                if not any(word in k.lower() for word in blocked)}
        self.audit.append({"event": event, "at": self.clock.now().isoformat(), **safe})
