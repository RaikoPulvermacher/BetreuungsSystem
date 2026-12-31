"""Experimental closed-enrollment and login-throttling models.

Identity verification is represented by an explicit test fixture, not by a real
identity check. No password authentication is implemented here.
"""
from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta

from .core import AuthorizationError, AuthorizationService, Clock, Device, Principal
from .crypto import (
    SimulatedKey, canonical_json, new_token, random_id, token_hash, verify_ed25519,
)


class IdentityError(PermissionError):
    pass


@dataclass(frozen=True)
class IdentityVerification:
    verification_id: str
    person_id: str
    account_id: str
    verified_by: str
    verified_at: datetime


@dataclass
class Invitation:
    invitation_id: str
    token_hash: str
    person_id: str
    account_id: str
    membership_id: str
    org_id: str
    role: str
    created_at: datetime
    expires_at: datetime
    used_at: datetime | None = None
    revoked_at: datetime | None = None


class InvitationService:
    """Office-provisioned invitations; there is no public self-registration API."""

    def __init__(self, clock: Clock | None = None, ttl_seconds: int = 900) -> None:
        self.clock = clock or Clock()
        self.ttl_seconds = ttl_seconds
        self.invitations: dict[str, Invitation] = {}

    def create_invitation(self, auth: AuthorizationService, *,
                          verification: IdentityVerification, device: Device,
                          membership_id: str, org_id: str, role: str = "client") -> str:
        if not all((verification.verification_id, verification.person_id,
                    verification.account_id, verification.verified_by)):
            raise IdentityError("IDENTITY_FIXTURE_INVALID")
        if verification.verified_at > self.clock.now():
            raise IdentityError("IDENTITY_VERIFICATION_IN_FUTURE")
        if device.membership_id != membership_id:
            raise IdentityError("DEVICE_MEMBERSHIP_MISMATCH")
        # The account starts inactive; only a valid invitation/device proof activates it.
        auth.register_principal(Principal(
            person_id=verification.person_id, account_id=verification.account_id,
            membership_id=membership_id, org_id=org_id, role=role, active=False,
        ))
        auth.register_device(device)
        raw = new_token()
        invitation = Invitation(
            invitation_id=random_id("invitation"), token_hash=token_hash(raw),
            person_id=verification.person_id, account_id=verification.account_id,
            membership_id=membership_id, org_id=org_id, role=role,
            created_at=self.clock.now(),
            expires_at=self.clock.now() + timedelta(seconds=self.ttl_seconds),
        )
        self.invitations[invitation.invitation_id] = invitation
        # The raw token is returned only to the simulated office/client channel.
        return raw

    def accept_invitation(self, raw_token: str, auth: AuthorizationService, *,
                          device_key: SimulatedKey, device_id: str) -> str:
        invitation = next((x for x in self.invitations.values()
                           if x.token_hash == token_hash(raw_token)), None)
        if (not invitation or invitation.used_at is not None or
                invitation.revoked_at is not None or invitation.expires_at <= self.clock.now()):
            raise IdentityError("INVITATION_INVALID_EXPIRED_USED_OR_REVOKED")
        principal = auth.principals.get(invitation.account_id)
        device = auth.devices.get(device_id)
        if (not principal or principal.active or not device or
                device.membership_id != invitation.membership_id):
            raise IdentityError("INVITATION_ACCOUNT_OR_DEVICE_MISMATCH")
        if device_key.public_key_bytes != device.public_key_bytes:
            raise IdentityError("INVITATION_DEVICE_KEY_MISMATCH")
        payload = canonical_json({
            "purpose": "invitation-acceptance", "invitation_id": invitation.invitation_id,
            "account_id": invitation.account_id, "membership_id": invitation.membership_id,
            "device_id": device_id, "token_hash": invitation.token_hash,
        })
        if not verify_ed25519(device.public_key_bytes, payload, device_key.sign(payload)):
            raise IdentityError("INVITATION_PROOF_INVALID")
        invitation.used_at = self.clock.now()
        principal.active = True
        auth.record("invitation.accepted", invitation_id=invitation.invitation_id,
                    account_id=invitation.account_id)
        return invitation.account_id

    def revoke(self, invitation_id: str, reason: str) -> None:
        if not reason.strip():
            raise ValueError("REVOCATION_REASON_REQUIRED")
        self.invitations[invitation_id].revoked_at = self.clock.now()


class LoginGuard:
    """Small fictional-account throttle model; not a password verifier."""

    def __init__(self, clock: Clock | None = None, failures_before_lock: int = 5,
                 lock_seconds: int = 900) -> None:
        self.clock = clock or Clock()
        self.failures_before_lock = failures_before_lock
        self.lock_seconds = lock_seconds
        self.failures: dict[str, int] = {}
        self.locked_until: dict[str, datetime] = {}

    def check(self, account_id: str) -> None:
        until = self.locked_until.get(account_id)
        if until and until > self.clock.now():
            raise IdentityError("LOGIN_THROTTLED")
        if until and until <= self.clock.now():
            self.locked_until.pop(account_id, None)
            self.failures.pop(account_id, None)

    def record_failure(self, account_id: str) -> None:
        self.check(account_id)
        count = self.failures.get(account_id, 0) + 1
        self.failures[account_id] = count
        if count >= self.failures_before_lock:
            self.locked_until[account_id] = self.clock.now() + timedelta(seconds=self.lock_seconds)

    def record_success(self, account_id: str) -> None:
        self.check(account_id)
        self.failures.pop(account_id, None)
        self.locked_until.pop(account_id, None)
