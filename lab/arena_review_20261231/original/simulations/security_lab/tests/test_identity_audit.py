"""Closed-enrollment, throttle, consent and audit model tests."""
from __future__ import annotations

import unittest
from datetime import timedelta

from security_lab.audit import AuditError, AuditLog
from security_lab.consent import ConsentError, ConsentRecord, ConsentService
from security_lab.core import Device, Principal
from security_lab.crypto import SimulatedKey
from security_lab.identity import IdentityError, IdentityVerification, InvitationService, LoginGuard

from tests.lab_fixture import LabFixture


class IdentityAuditTest(unittest.TestCase):
    def setUp(self):
        self.f = LabFixture()

    def test_invitation_activates_only_intended_account_once(self):
        key = SimulatedKey("key-new")
        device = Device("dev-new", "member-new", key.public_key_bytes)
        verification = IdentityVerification(
            "verification-f1", "person-new", "account-new", "office-f1", self.f.clock.now())
        invitations = InvitationService(self.f.clock)
        raw = invitations.create_invitation(
            self.f.auth, verification=verification, device=device,
            membership_id="member-new", org_id="org-f1", role="client")
        self.assertEqual(invitations.accept_invitation(
            raw, self.f.auth, device_key=key, device_id="dev-new"), "account-new")
        self.assertTrue(self.f.auth.principals["account-new"].active)
        with self.assertRaises(IdentityError):
            invitations.accept_invitation(raw, self.f.auth, device_key=key, device_id="dev-new")

    def test_expired_invitation_and_throttle(self):
        key = SimulatedKey("key-expired")
        device = Device("dev-expired", "member-expired", key.public_key_bytes)
        verification = IdentityVerification(
            "verification-f2", "person-expired", "account-expired", "office-f1", self.f.clock.now())
        invitations = InvitationService(self.f.clock, ttl_seconds=10)
        raw = invitations.create_invitation(
            self.f.auth, verification=verification, device=device,
            membership_id="member-expired", org_id="org-f1")
        self.f.clock.advance(11)
        with self.assertRaises(IdentityError):
            invitations.accept_invitation(raw, self.f.auth, device_key=key, device_id="dev-expired")
        guard = LoginGuard(self.f.clock, failures_before_lock=3, lock_seconds=30)
        for _ in range(3):
            guard.record_failure("account-throttle")
        with self.assertRaises(IdentityError):
            guard.check("account-throttle")
        self.f.clock.advance(31)
        guard.check("account-throttle")

    def test_consent_exact_scope_and_revocation(self):
        consent = ConsentService(self.f.clock)
        consent.grant(ConsentRecord(
            "consent-test", "org-f1", "case-f1", "purpose-a", "recipient-a",
            frozenset({"address"}), self.f.clock.now() - timedelta(minutes=1)))
        self.assertEqual(consent.authorize(org_id="org-f1", case_id="case-f1", purpose="purpose-a",
                                           recipient="recipient-a", fields={"address"}), "ALLOW")
        self.assertNotEqual(consent.authorize(org_id="org-f1", case_id="case-f1", purpose="purpose-b",
                                              recipient="recipient-a", fields={"address"}), "ALLOW")
        consent.revoke("consent-test")
        with self.assertRaises(ConsentError):
            consent.require(org_id="org-f1", case_id="case-f1", purpose="purpose-a",
                            recipient="recipient-a", fields={"address"})

    def test_audit_is_sanitized_append_only_and_chain_consistent(self):
        log = AuditLog(self.f.clock)
        log.append(event="fictional.test", actor_id="member-g1", key_id="key-g1",
                   operation="update", target_revision="rev-1", result="allowed",
                   reason_code="fictional-test")
        self.assertTrue(log.verify_chain())
        for operation in (lambda: log.update(1), lambda: log.delete(1), log.truncate):
            with self.assertRaises(AuditError):
                operation()
        with self.assertRaises(AuditError):
            log.append(event="bad", operation="update", result="denied", raw_token="do-not-store")
        self.f.auth.record("fictional.event", raw_token="do-not-store", pin="do-not-store",
                           safe_value="fictional")
        self.assertNotIn("raw_token", self.f.auth.audit[-1])
        self.assertNotIn("pin", self.f.auth.audit[-1])


if __name__ == "__main__":
    unittest.main()
