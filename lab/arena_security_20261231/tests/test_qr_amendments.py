"""QR, consent and amendment simulations with fictional data only."""
from __future__ import annotations

import unittest
from datetime import timedelta

from security_lab.amendments import AmendmentError
from security_lab.consent import ConsentError
from security_lab.core import AuthorizationError
from security_lab.qr import QRError

from tests.lab_fixture import LabFixture


class QRAndAmendmentTest(unittest.TestCase):
    def setUp(self):
        self.f = LabFixture()

    def test_qr_release_is_bound_single_use_and_minimal(self):
        ticket = self.f.make_qr_grant()
        proof = self.f.qr_proof(ticket)
        result = self.f.qr.redeem(ticket, self.f.sessions["client"].raw_token,
                                  device_key=self.f.keys["client"], device_id="dev-c1", proof=proof)
        self.assertEqual(result.released_fields, frozenset({"address"}))
        self.assertEqual(result.payload, {"fixture": "fictional-only"})
        self.assertNotIn("raw_reference", result.payload)
        with self.assertRaises(QRError):
            self.f.qr.redeem(ticket, self.f.sessions["client"].raw_token,
                             device_key=self.f.keys["client"], device_id="dev-c1", proof=proof)

    def test_qr_forwarding_and_wrong_device_are_rejected(self):
        ticket = self.f.make_qr_grant()
        with self.assertRaises(QRError):
            self.f.qr.redeem(ticket, self.f.sessions["other"].raw_token,
                             device_key=self.f.keys["client"], device_id="dev-c1",
                             proof=self.f.qr_proof(ticket))
        with self.assertRaises(QRError):
            self.f.qr.redeem(ticket, self.f.sessions["client"].raw_token,
                             device_key=self.f.keys["guardian"], device_id="dev-c1",
                             proof=self.f.keys["guardian"].sign(self.f.qr._proof_payload(
                                 ticket, membership_id="member-c1", device_id="dev-c1")))

    def test_qr_expiry_and_revocation(self):
        expired = self.f.make_qr_grant()
        self.f.clock.advance(3601)
        fresh_client_session = self.f.make_session("client", self.f.client)
        with self.assertRaises(QRError):
            self.f.qr.redeem(expired, fresh_client_session.raw_token,
                             device_key=self.f.keys["client"], device_id="dev-c1",
                             proof=self.f.qr_proof(expired))
        # Use a fresh fixture for revocation so the session is not expired.
        fresh = LabFixture()
        ticket = fresh.make_qr_grant()
        fresh.qr.revoke(ticket.grant_id, "fictional revocation")
        with self.assertRaises(QRError):
            fresh.qr.redeem(ticket, fresh.sessions["client"].raw_token,
                            device_key=fresh.keys["client"], device_id="dev-c1",
                            proof=fresh.qr_proof(ticket))

    def test_qr_requires_current_consent(self):
        ticket = self.f.make_qr_grant()
        consent_id = next(iter(self.f.consent.records))
        self.f.consent.revoke(consent_id)
        with self.assertRaises(ConsentError):
            self.f.qr.redeem(ticket, self.f.sessions["client"].raw_token,
                             device_key=self.f.keys["client"], device_id="dev-c1",
                             proof=self.f.qr_proof(ticket))

    def test_qr_login_is_separate_and_challenge_bound(self):
        challenge = self.f.qr_login.begin_login("account-c1", "dev-c1", "browser-f1")
        issue = self.f.qr_login.complete_login(challenge, "browser-f1",
                                                device_key=self.f.keys["client"], device_id="dev-c1")
        self.assertEqual(issue.session.membership_id, "member-c1")
        with self.assertRaises(AuthorizationError):
            self.f.qr_login.complete_login(challenge, "browser-f1",
                                            device_key=self.f.keys["client"], device_id="dev-c1")
        other_challenge = self.f.qr_login.begin_login("account-c1", "dev-c1", "browser-f2")
        with self.assertRaises(QRError):
            self.f.qr_login.complete_login(other_challenge, "wrong-browser",
                                            device_key=self.f.keys["client"], device_id="dev-c1")

    def test_qr_login_expiry(self):
        challenge = self.f.qr_login.begin_login("account-c1", "dev-c1", "browser-f1")
        self.f.clock.advance(301)
        with self.assertRaises(AuthorizationError):
            self.f.qr_login.complete_login(challenge, "browser-f1",
                                            device_key=self.f.keys["client"], device_id="dev-c1")

    def _approved_proposal(self):
        proposal = self.f.amendments.submit(
            self.f.sessions["client"].raw_token, case_id="case-f1", field="address",
            proposed_value="Fiktivweg 2", base_revision="rev-1", reason_code="fictional-client-request",
        )
        self.assertEqual(self.f.amendments.records[("case-f1", "address")].value, "Fiktivstraße 1")
        self.f.amendments.decide(proposal.proposal_id, self.f.sessions["office"].raw_token,
                                 decision="approved", reason_code="fictional-office-decision")
        return proposal

    def test_amendment_requires_hardware_and_creates_revision(self):
        proposal = self._approved_proposal()
        self.assertEqual(proposal.status, "approved_pending_hardware")
        decision = self.f.auth.authorize_write(
            self.f.sessions["guardian"].raw_token, "org-f1", "case-f1",
            "guardianship", "update", "address")
        self.assertFalse(decision.allowed)
        self.assertEqual(decision.reason, "WRITE_RELEASE_REQUIRED")
        signed = self.f.make_release(revision="rev-1", field="address")
        record = self.f.amendments.apply(proposal.proposal_id,
                                          self.f.sessions["guardian"].raw_token, signed)
        self.assertEqual(record.value, "Fiktivweg 2")
        self.assertNotEqual(record.revision, "rev-1")
        self.assertEqual(proposal.status, "applied")
        self.assertEqual(len(self.f.amendments.history), 1)

    def test_amendment_rejects_wrong_release_scope(self):
        proposal = self._approved_proposal()
        signed = self.f.make_release(revision="rev-1", field="address", operation="delete")
        with self.assertRaises(AmendmentError):
            self.f.amendments.apply(proposal.proposal_id,
                                    self.f.sessions["guardian"].raw_token, signed)
        self.assertEqual(self.f.amendments.records[("case-f1", "address")].value, "Fiktivstraße 1")

    def test_seven_day_deadline_does_not_auto_approve_or_delete(self):
        proposal = self.f.amendments.submit(
            self.f.sessions["client"].raw_token, case_id="case-f1", field="address",
            proposed_value="Fiktivweg 3", base_revision="rev-1", reason_code="fictional-client-request",
        )
        self.f.clock.advance(7 * 24 * 3600 + 1)
        fresh_office_session = self.f.make_session("office", self.f.office)
        result = self.f.amendments.decide(proposal.proposal_id, fresh_office_session.raw_token,
                                          decision="approved", reason_code="late-test-decision")
        self.assertEqual(result.status, "pending")
        self.assertTrue(result.review_required)
        self.assertIn(proposal.proposal_id, self.f.amendments.proposals)
        self.assertEqual(self.f.amendments.records[("case-f1", "address")].value, "Fiktivstraße 1")

    def test_stale_base_revision_is_rejected(self):
        proposal = self.f.amendments.submit(
            self.f.sessions["client"].raw_token, case_id="case-f1", field="address",
            proposed_value="Fiktivweg 4", base_revision="rev-1", reason_code="fictional-client-request",
        )
        self.f.amendments.records[("case-f1", "address")].revision = "rev-concurrent"
        with self.assertRaises(AmendmentError):
            self.f.amendments.decide(proposal.proposal_id, self.f.sessions["office"].raw_token,
                                     decision="approved", reason_code="fictional-office-decision")
        self.assertEqual(proposal.status, "pending")


if __name__ == "__main__":
    unittest.main()
