"""Key loss, backup recovery and rotation simulations."""
from __future__ import annotations

import secrets
import unittest

from security_lab.core import Device
from security_lab.crypto import PublicKeyIdentity, SimulatedKey, canonical_json
from security_lab.hardware import WriteReleaseService
from security_lab.lifecycle import KeyLifecycleService, LifecycleError

from tests.lab_fixture import LabFixture


class LifecycleTest(unittest.TestCase):
    def setUp(self):
        self.f = LabFixture()
        self.releases = WriteReleaseService(self.f.clock, auth=self.f.auth)
        self.lifecycle = KeyLifecycleService(self.f.auth, self.releases, self.f.clock)
        self.backup = SimulatedKey("key-backup")
        self.backup_pin = secrets.token_urlsafe(18)
        self.backup.enroll_backup_pin(self.backup_pin)
        self.backup_device = Device("dev-backup", "member-g1", self.backup.public_key_bytes)
        self.f.auth.register_device(self.backup_device)
        self.lifecycle.register(PublicKeyIdentity(
            "key-g1", "member-g1", "dev-g1", self.f.keys["guardian"].public_key_bytes,
            self.f.keys["guardian"].public_key_hash), "primary")
        self.lifecycle.register(PublicKeyIdentity(
            "key-backup", "member-g1", "dev-backup", self.backup.public_key_bytes,
            self.backup.public_key_hash), "backup")
        self.backup_session = self._session_for_backup()

    def _session_for_backup(self):
        challenge = self.f.auth.begin_challenge("account-g1", "dev-backup")
        message = canonical_json({
            "purpose": "session-registration", "account_id": "account-g1",
            "membership_id": "member-g1", "device_id": "dev-backup", "challenge": challenge,
        })
        return self.f.auth.create_session("account-g1", "dev-backup",
                                          self.backup.sign(message), challenge=challenge)

    def _new_keys(self):
        return (SimulatedKey("key-new-primary"), SimulatedKey("key-new-backup"),
                secrets.token_urlsafe(18))

    def _recover_kwargs(self, new_primary, new_backup, new_pin):
        return dict(
            actor_token=self.backup_session.raw_token,
            office_token=self.f.sessions["office"].raw_token,
            old_primary_id="key-g1", backup_key=self.backup, backup_pin=self.backup_pin,
            reason_code="fictional-loss-recovery", new_primary=new_primary,
            new_backup=new_backup, new_backup_pin=new_pin,
            new_primary_device_id="dev-new-primary", new_backup_device_id="dev-new-backup",
        )

    def test_loss_preserves_backup_then_recovery_revokes_old_identities(self):
        self.lifecycle.report_loss(self.f.sessions["guardian"].raw_token,
                                   "key-g1", "fictional-loss")
        self.assertEqual(self.f.auth.authorize(self.f.sessions["guardian"].raw_token,
                                                "org-f1", "case-f1", "guardianship", "read").reason,
                         "SESSION_REVOKED")
        self.assertIsNone(self.backup_session.session.revoked_at)
        new_primary, new_backup, new_pin = self._new_keys()
        result = self.lifecycle.recover(**self._recover_kwargs(new_primary, new_backup, new_pin))
        self.assertEqual(result["new_primary"], "key-new-primary")
        self.assertEqual(self.releases.registry.get("key-g1").status, "revoked")
        self.assertEqual(self.releases.registry.get("key-backup").status, "revoked")
        self.assertEqual(self.releases.registry.get("key-new-primary").status, "active")
        self.assertEqual(self.releases.registry.get("key-new-backup").status, "active")
        self.assertIsNotNone(self.backup_session.session.revoked_at)
        # The new primary public identity can establish a fresh session.
        challenge = self.f.auth.begin_challenge("account-g1", "dev-new-primary")
        message = canonical_json({
            "purpose": "session-registration", "account_id": "account-g1",
            "membership_id": "member-g1", "device_id": "dev-new-primary", "challenge": challenge,
        })
        issue = self.f.auth.create_session("account-g1", "dev-new-primary",
                                            new_primary.sign(message), challenge=challenge)
        self.assertEqual(issue.session.membership_id, "member-g1")

    def test_wrong_backup_pin_does_not_rotate(self):
        self.lifecycle.report_loss(self.f.sessions["guardian"].raw_token,
                                   "key-g1", "fictional-loss")
        new_primary, new_backup, new_pin = self._new_keys()
        kwargs = self._recover_kwargs(new_primary, new_backup, new_pin)
        kwargs["backup_pin"] = "wrong-test-pin"
        with self.assertRaises(PermissionError):
            self.lifecycle.recover(**kwargs)
        self.assertEqual(self.releases.registry.get("key-backup").status, "active")
        self.assertNotIn("key-new-primary", self.releases.registry.identities)

    def test_reason_is_mandatory(self):
        self.lifecycle.report_loss(self.f.sessions["guardian"].raw_token,
                                   "key-g1", "fictional-loss")
        new_primary, new_backup, new_pin = self._new_keys()
        kwargs = self._recover_kwargs(new_primary, new_backup, new_pin)
        kwargs["reason_code"] = " "
        with self.assertRaises(LifecycleError):
            self.lifecycle.recover(**kwargs)

    def test_rotation_revokes_both_old_identities(self):
        new_primary, new_backup, new_pin = self._new_keys()
        result = self.lifecycle.rotate(
            actor_token=self.f.sessions["guardian"].raw_token,
            office_token=self.f.sessions["office"].raw_token,
            old_primary_id="key-g1", current_primary=self.f.keys["guardian"],
            current_pin=self.f.pin, backup_key=self.backup, backup_pin=self.backup_pin,
            reason_code="fictional-rotation", new_primary=new_primary,
            new_backup=new_backup, new_backup_pin=new_pin,
            new_primary_device_id="dev-new-primary", new_backup_device_id="dev-new-backup",
        )
        self.assertEqual(result["new_primary"], "key-new-primary")
        self.assertEqual(self.releases.registry.get("key-g1").status, "revoked")
        self.assertEqual(self.releases.registry.get("key-backup").status, "revoked")
        self.assertEqual(self.releases.registry.get("key-new-primary").status, "active")
        self.assertEqual(self.releases.registry.get("key-new-backup").status, "active")
        self.assertIsNotNone(self.f.sessions["guardian"].session.revoked_at)
        self.assertIsNotNone(self.backup_session.session.revoked_at)

    def test_both_keys_lost_is_not_bypassed(self):
        self.lifecycle.report_loss(self.f.sessions["guardian"].raw_token,
                                   "key-g1", "fictional-loss")
        self.lifecycle.report_loss(self.f.sessions["office"].raw_token,
                                   "key-backup", "fictional-backup-loss")
        new_primary, new_backup, new_pin = self._new_keys()
        kwargs = self._recover_kwargs(new_primary, new_backup, new_pin)
        kwargs["actor_token"] = self.f.sessions["office"].raw_token
        with self.assertRaises(LifecycleError):
            self.lifecycle.recover(**kwargs)


if __name__ == "__main__":
    unittest.main()
