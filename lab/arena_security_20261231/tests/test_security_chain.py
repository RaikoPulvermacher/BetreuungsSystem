"""Executable negative and positive tests for the experimental security chain."""
from __future__ import annotations

import unittest
from concurrent.futures import ThreadPoolExecutor
from dataclasses import replace

from security_lab.core import AuthorizationError
from security_lab.crypto import SimulatedKey, canonical_json
from security_lab.hardware import ReleaseError, SoftwareUSBKey

from tests.lab_fixture import LabFixture


class SecurityChainTest(unittest.TestCase):
    def setUp(self):
        self.f = LabFixture()

    def test_full_chain_and_isolation(self):
        token = self.f.sessions["guardian"].raw_token
        decision = self.f.auth.authorize(token, "org-f1", "case-f1", "guardianship", "update", "address")
        self.assertTrue(decision.allowed)
        self.assertTrue(decision.requires_write_release)
        self.assertEqual(decision.membership_id, "member-g1")
        for args in (
            ("org-f2", "case-f1", "guardianship", "update", "address"),
            ("org-f1", "case-x1", "guardianship", "update", "address"),
            ("org-f1", "case-f1", "guardianship", "update", "phone"),
            ("org-f1", "case-f1", "unknown", "update", "address"),
        ):
            self.assertFalse(self.f.auth.authorize(token, *args).allowed)
        self.assertFalse(self.f.auth.authorize("not-a-token", "org-f1", "case-f1",
                                                "guardianship", "update", "address").allowed)

    def test_challenge_is_single_use_and_bound(self):
        principal = self.f.client
        key = self.f.keys["client"]
        device = self.f.devices["client"]
        challenge = self.f.auth.begin_challenge(principal.account_id, device.device_id)
        message = canonical_json({
            "purpose": "session-registration", "account_id": principal.account_id,
            "membership_id": principal.membership_id, "device_id": device.device_id,
            "challenge": challenge,
        })
        proof = key.sign(message)
        self.f.auth.create_session(principal.account_id, device.device_id, proof, challenge=challenge)
        with self.assertRaises(AuthorizationError):
            self.f.auth.create_session(principal.account_id, device.device_id, proof, challenge=challenge)

    def test_wrong_account_device_proof_is_rejected(self):
        principal = self.f.other
        challenge = self.f.auth.begin_challenge(principal.account_id, self.f.devices["other"].device_id)
        message = canonical_json({
            "purpose": "session-registration", "account_id": principal.account_id,
            "membership_id": principal.membership_id, "device_id": self.f.devices["other"].device_id,
            "challenge": challenge,
        })
        with self.assertRaises(AuthorizationError):
            self.f.auth.create_session(principal.account_id, self.f.devices["other"].device_id,
                                       self.f.keys["guardian"].sign(message), challenge=challenge)

    def test_session_expiry_and_device_revocation(self):
        token = self.f.sessions["guardian"].raw_token
        self.f.clock.advance(3601)
        self.assertEqual(self.f.auth.authorize(token, "org-f1", "case-f1", "guardianship", "read").reason,
                         "SESSION_EXPIRED")
        self.f.clock.advance(-3601)
        self.f.auth.revoke_device("dev-g1", "fictional loss")
        self.assertEqual(self.f.auth.authorize(token, "org-f1", "case-f1", "guardianship", "read").reason,
                         "SESSION_REVOKED")

    def test_permission_revocation_applies_to_existing_session(self):
        token = self.f.sessions["guardian"].raw_token
        self.f.auth.revoke_permission("org-f1", "case-f1", "member-g1", "case.write")
        self.assertEqual(self.f.auth.authorize(token, "org-f1", "case-f1", "guardianship", "update", "address").reason,
                         "CASE_PERMISSION_DENIED")

    def test_release_consumption_replay_and_stale_revision(self):
        signed = self.f.make_release()
        session = self.f.sessions["guardian"].session
        with self.assertRaises(ReleaseError):
            self.f.releases.verify_and_consume(signed, session_id=session.session_id,
                                                membership_id="member-g1", object_revision="rev-2")
        self.assertTrue(self.f.releases.verify_and_consume(
            signed, session_id=session.session_id, membership_id="member-g1", object_revision="rev-1"))
        with self.assertRaises(ReleaseError):
            self.f.releases.verify_and_consume(signed, session_id=session.session_id,
                                                membership_id="member-g1", object_revision="rev-1")

    def test_release_scope_tampering_and_expiry(self):
        signed = self.f.make_release()
        altered = replace(signed.ticket, scope=replace(signed.ticket.scope, operation="delete"))
        with self.assertRaises(ReleaseError):
            self.f.releases.verify_and_consume(
                replace(signed, ticket=altered), session_id=self.f.sessions["guardian"].session.session_id,
                membership_id="member-g1", object_revision="rev-1")
        expired = self.f.make_release()
        self.f.clock.advance(121)
        with self.assertRaises(ReleaseError):
            self.f.releases.verify_and_consume(
                expired, session_id=self.f.sessions["guardian"].session.session_id,
                membership_id="member-g1", object_revision="rev-1")

    def test_release_requires_pin_and_reason(self):
        session = self.f.sessions["guardian"].session
        ticket = self.f.releases.issue(
            key_id="key-g1", membership_id="member-g1", device_id="dev-g1",
            session_id=session.session_id, case_id="case-f1", module="guardianship",
            operation="update", object_revision="rev-1", field="address")
        with self.assertRaises(ReleaseError):
            self.f.releases.sign(ticket, self.f.hardware, self.f.pin, " ")
        with self.assertRaises(PermissionError):
            self.f.releases.sign(ticket, self.f.hardware, "wrong-test-pin", "fictional-test-reason")

    def test_parallel_release_consumption_has_one_winner(self):
        signed = self.f.make_release()
        session = self.f.sessions["guardian"].session

        def consume():
            try:
                return self.f.releases.verify_and_consume(
                    signed, session_id=session.session_id, membership_id="member-g1",
                    object_revision="rev-1")
            except ReleaseError:
                return False

        with ThreadPoolExecutor(max_workers=2) as pool:
            results = list(pool.map(lambda _: consume(), range(2)))
        self.assertEqual(sum(bool(x) for x in results), 1)

    def test_software_usb_is_not_hardware(self):
        hardware_key = SimulatedKey("hardware-test")
        with self.assertRaises(PermissionError):
            hardware_key.export_private()
        software_key = SimulatedKey("software-test", exportable=True, kind="usb-data")
        first = SoftwareUSBKey(software_key)
        second = SoftwareUSBKey(SimulatedKey("software-test-2", exportable=True, kind="usb-data"))
        first.copy_to(second)
        self.assertEqual(first.export(), second.export())


if __name__ == "__main__":
    unittest.main()
