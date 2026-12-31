"""Experimental key loss, replacement and rotation state machine.

This is not a recovery implementation for a real identity provider. It uses
only public server-side identities and transient client key objects. Both keys
lost requires a separately verified procedure and is intentionally not bypassed.
"""
from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime

from .audit import AuditLog
from .core import AuthorizationService, Clock, Device
from .crypto import (
    PublicKeyIdentity, SimulatedKey, canonical_json, token_hash,
)
from .hardware import ReleaseError, WriteReleaseService


class LifecycleError(PermissionError):
    pass


@dataclass
class CredentialState:
    identity: PublicKeyIdentity
    role: str
    loss_reported: bool = False
    revoked_at: datetime | None = None
    reason_code: str | None = None


class KeyLifecycleService:
    def __init__(self, auth: AuthorizationService, releases: WriteReleaseService,
                 clock: Clock | None = None, audit: AuditLog | None = None) -> None:
        self.auth = auth
        self.releases = releases
        self.clock = clock or auth.clock
        self.audit = audit or AuditLog(self.clock)
        self.credentials: dict[str, CredentialState] = {}

    def register(self, identity: PublicKeyIdentity, role: str = "backup") -> None:
        if role not in {"primary", "backup"}:
            raise ValueError("CREDENTIAL_ROLE_INVALID")
        self.releases.register(identity)
        self.credentials[identity.key_id] = CredentialState(identity, role)

    def _actor(self, raw_token: str):
        session = self.auth.session_from_token(raw_token)
        principal, _ = self.auth.require_active_session(session)
        return session, principal

    def _revoke_public(self, key_id: str, reason_code: str) -> None:
        state = self.credentials[key_id]
        self.releases.registry.revoke(key_id, reason_code, self.clock.now())
        state.identity = self.releases.registry.get(key_id)
        state.revoked_at = self.clock.now()
        state.reason_code = reason_code
        for record in self.releases.records.values():
            if record.scope.key_id == key_id and record.used_at is None and record.revoked_at is None:
                self.releases.revoke(record.grant_id, reason_code)

    def _revoke_membership_sessions(self, membership_id: str, reason_code: str) -> None:
        for device in self.auth.devices.values():
            if device.membership_id == membership_id and device.active:
                self.auth.revoke_device(device.device_id, reason_code)
        for session in self.auth.sessions.values():
            if session.membership_id == membership_id and session.revoked_at is None:
                self.auth.revoke_session(session.session_id, reason_code)

    def report_loss(self, raw_token: str, key_id: str, reason_code: str) -> None:
        if not reason_code.strip():
            raise LifecycleError("LOSS_REASON_REQUIRED")
        session, principal = self._actor(raw_token)
        state = self.credentials.get(key_id)
        if not state:
            raise LifecycleError("UNKNOWN_CREDENTIAL")
        if (principal.role != "office" and state.identity.membership_id != session.membership_id):
            raise LifecycleError("LOSS_REPORT_NOT_AUTHORIZED")
        if principal.role == "office":
            actor = self.auth.memberships[session.membership_id]
            if actor.org_id != self.auth.memberships[state.identity.membership_id].org_id:
                raise LifecycleError("LOSS_REPORT_ORG_MISMATCH")
        state.loss_reported = True
        self._revoke_public(key_id, reason_code.strip())
        # Only sessions bound to the lost device are invalidated here. A separately
        # enrolled backup device may remain available for controlled recovery.
        self.auth.revoke_device(state.identity.device_id, reason_code.strip())
        self.audit.append(event="key.loss_reported", actor_id=session.membership_id,
                          key_id=key_id, operation="revoke", result="revoked",
                          reason_code=reason_code.strip())

    def _new_identity(self, key: SimulatedKey, membership_id: str,
                      device_id: str, role: str) -> PublicKeyIdentity:
        if key.key_id in self.credentials:
            raise LifecycleError("NEW_KEY_ID_ALREADY_USED")
        if key.public_key_hash in self.releases.registry.public_hashes:
            raise LifecycleError("NEW_PUBLIC_KEY_ALREADY_USED")
        return PublicKeyIdentity(key.key_id, membership_id, device_id,
                                 key.public_key_bytes, key.public_key_hash,
                                 status="active", generation=1)

    def _replace(self, *, actor_token: str, office_token: str,
                 old_primary_id: str, current_primary: SimulatedKey | None,
                 current_pin: str | None, backup_key: SimulatedKey, backup_pin: str,
                 reason_code: str, new_primary: SimulatedKey, new_backup: SimulatedKey,
                 new_backup_pin: str, new_primary_device_id: str,
                 new_backup_device_id: str, lost: bool) -> dict[str, str]:
        if not reason_code.strip():
            raise LifecycleError("REPLACEMENT_REASON_REQUIRED")
        actor_session, actor = self._actor(actor_token)
        office_session, office = self._actor(office_token)
        if office.role != "office" or office.org_id != actor.org_id:
            raise LifecycleError("OFFICE_APPROVAL_REQUIRED")
        old = self.credentials.get(old_primary_id)
        backup = self.credentials.get(backup_key.key_id)
        if not old or not backup:
            raise LifecycleError("UNKNOWN_CREDENTIAL")
        if old.identity.membership_id != backup.identity.membership_id:
            raise LifecycleError("BACKUP_MEMBERSHIP_MISMATCH")
        if actor.role != "office" and old.identity.membership_id != actor_session.membership_id:
            raise LifecycleError("REPLACEMENT_NOT_AUTHORIZED")
        if office.org_id != self.auth.memberships[old.identity.membership_id].org_id:
            raise LifecycleError("REPLACEMENT_ORG_MISMATCH")
        if lost:
            if not old.loss_reported or old.identity.status != "revoked":
                raise LifecycleError("LOSS_MUST_BE_REPORTED_FIRST")
        elif old.identity.status != "active":
            raise LifecycleError("OLD_PRIMARY_NOT_ACTIVE")
        if backup.identity.status != "active":
            raise LifecycleError("BACKUP_NOT_AVAILABLE")
        if backup_key.public_key_bytes != backup.identity.public_key_bytes:
            raise LifecycleError("BACKUP_KEY_MISMATCH")
        if new_primary.key_id == new_backup.key_id or new_primary.public_key_hash == new_backup.public_key_hash:
            raise LifecycleError("NEW_KEYS_MUST_BE_DISTINCT")
        if new_primary_device_id == new_backup_device_id:
            raise LifecycleError("NEW_DEVICES_MUST_BE_DISTINCT")
        now = self.clock.now()
        payload = canonical_json({
            "purpose": "key-recovery" if lost else "key-rotation",
            "old_primary_id": old_primary_id, "old_backup_id": backup_key.key_id,
            "new_primary_hash": new_primary.public_key_hash,
            "new_backup_hash": new_backup.public_key_hash,
            "reason_code": reason_code.strip(),
        })
        # Backup possession plus PIN is mandatory; a password alone is not enough.
        backup_key.unlock_backup(backup_pin, reason_code, now)
        backup_signature = backup_key.sign(payload)
        if not backup.identity.verify(payload, backup_signature):
            raise LifecycleError("BACKUP_PROOF_INVALID")
        if not lost:
            if current_primary is None or current_pin is None:
                raise LifecycleError("CURRENT_PRIMARY_PROOF_REQUIRED")
            if current_primary.public_key_bytes != old.identity.public_key_bytes:
                raise LifecycleError("CURRENT_PRIMARY_MISMATCH")
            current_primary.unlock_backup(current_pin, reason_code, now)
            if not old.identity.verify(payload, current_primary.sign(payload)):
                raise LifecycleError("CURRENT_PRIMARY_PROOF_INVALID")
        # Enroll the new backup PIN only in the transient client object. The
        # server receives public identities, never the PIN or private key.
        new_backup.enroll_backup_pin(new_backup_pin)
        new_primary_identity = self._new_identity(
            new_primary, old.identity.membership_id, new_primary_device_id, "primary")
        new_backup_identity = self._new_identity(
            new_backup, old.identity.membership_id, new_backup_device_id, "backup")
        # Revoke both old identities and all affected sessions before activation.
        self._revoke_public(old_primary_id, reason_code.strip())
        self._revoke_public(backup_key.key_id, reason_code.strip())
        self._revoke_membership_sessions(old.identity.membership_id, reason_code.strip())
        self.auth.register_device(Device(new_primary_device_id, old.identity.membership_id,
                                         new_primary.public_key_bytes))
        self.auth.register_device(Device(new_backup_device_id, old.identity.membership_id,
                                         new_backup.public_key_bytes))
        self.register(new_primary_identity, "primary")
        self.register(new_backup_identity, "backup")
        self.audit.append(event="key.recovered" if lost else "key.rotated",
                          actor_id=office_session.membership_id,
                          key_id=new_primary_identity.key_id, operation="replace",
                          target_revision="fictional-generation-1", result="active",
                          reason_code=reason_code.strip())
        return {"old_primary": old_primary_id, "old_backup": backup_key.key_id,
                "new_primary": new_primary_identity.key_id,
                "new_backup": new_backup_identity.key_id}

    def recover(self, *, actor_token: str, office_token: str, old_primary_id: str,
                backup_key: SimulatedKey, backup_pin: str, reason_code: str,
                new_primary: SimulatedKey, new_backup: SimulatedKey,
                new_backup_pin: str, new_primary_device_id: str,
                new_backup_device_id: str) -> dict[str, str]:
        return self._replace(
            actor_token=actor_token, office_token=office_token,
            old_primary_id=old_primary_id, current_primary=None, current_pin=None,
            backup_key=backup_key, backup_pin=backup_pin, reason_code=reason_code,
            new_primary=new_primary, new_backup=new_backup, new_backup_pin=new_backup_pin,
            new_primary_device_id=new_primary_device_id,
            new_backup_device_id=new_backup_device_id, lost=True,
        )

    def rotate(self, *, actor_token: str, office_token: str, old_primary_id: str,
               current_primary: SimulatedKey, current_pin: str,
               backup_key: SimulatedKey, backup_pin: str, reason_code: str,
               new_primary: SimulatedKey, new_backup: SimulatedKey,
               new_backup_pin: str, new_primary_device_id: str,
               new_backup_device_id: str) -> dict[str, str]:
        return self._replace(
            actor_token=actor_token, office_token=office_token,
            old_primary_id=old_primary_id, current_primary=current_primary,
            current_pin=current_pin, backup_key=backup_key, backup_pin=backup_pin,
            reason_code=reason_code, new_primary=new_primary, new_backup=new_backup,
            new_backup_pin=new_backup_pin, new_primary_device_id=new_primary_device_id,
            new_backup_device_id=new_backup_device_id, lost=False,
        )
