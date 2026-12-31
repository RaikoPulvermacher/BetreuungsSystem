"""Shared fictional fixture for the experimental laboratory tests."""
from __future__ import annotations

import secrets
from datetime import timedelta

from security_lab.amendments import AmendmentService
from security_lab.consent import ConsentRecord, ConsentService
from security_lab.core import (
    AuthorizationService, Case, CasePermission, Clock, Device,
    OperationGrant, Principal,
)
from security_lab.crypto import PublicKeyIdentity, SimulatedKey, canonical_json
from security_lab.hardware import SimulatedHardwareDevice, WriteReleaseService
from security_lab.qr import QRDataReleaseService, QRLoginService


class LabFixture:
    def __init__(self):
        self.clock = Clock()
        self.auth = AuthorizationService(self.clock)
        self.pin = secrets.token_urlsafe(18)  # random test fixture, never logged
        self.guardian = Principal("person-g1", "account-g1", "member-g1", "org-f1", "guardian")
        self.office = Principal("person-o1", "account-o1", "member-o1", "org-f1", "office")
        self.client = Principal("person-c1", "account-c1", "member-c1", "org-f1", "client")
        self.other = Principal("person-x1", "account-x1", "member-x1", "org-f2", "guardian")
        for principal in (self.guardian, self.office, self.client, self.other):
            self.auth.register_principal(principal)
        self.auth.register_case(Case("case-f1", "org-f1", "person-c1"))
        self.auth.register_case(Case("case-x1", "org-f2", "person-x1"))
        self.keys = {
            "guardian": SimulatedKey("key-g1"),
            "office": SimulatedKey("key-o1"),
            "client": SimulatedKey("key-c1"),
            "other": SimulatedKey("key-x1"),
        }
        self.keys["guardian"].enroll_backup_pin(self.pin)
        self.devices = {
            "guardian": Device("dev-g1", "member-g1", self.keys["guardian"].public_key_bytes),
            "office": Device("dev-o1", "member-o1", self.keys["office"].public_key_bytes),
            "client": Device("dev-c1", "member-c1", self.keys["client"].public_key_bytes),
            "other": Device("dev-x1", "member-x1", self.keys["other"].public_key_bytes),
        }
        for device in self.devices.values():
            self.auth.register_device(device)
        now = self.clock.now() - timedelta(minutes=1)
        for membership, case, permissions in (
            ("member-g1", "case-f1", ("case.read", "case.write", "case.propose", "history.read")),
            ("member-o1", "case-f1", ("case.read", "case.approve", "case.decide", "history.read")),
            ("member-c1", "case-f1", ("case.read", "case.propose", "history.read")),
            ("member-x1", "case-x1", ("case.read", "case.write", "history.read")),
        ):
            org = "org-f2" if case == "case-x1" else "org-f1"
            for permission in permissions:
                self.auth.grant_case_permission(CasePermission(org, case, membership, permission, now))
        operations = (
            OperationGrant("guardianship", "read", "case.read", frozenset({"guardian", "office", "client"}), field_permission="case.read"),
            OperationGrant("guardianship", "propose", "case.propose", frozenset({"guardian", "client"}), field_permission="case.propose"),
            OperationGrant("guardianship", "update", "case.write", frozenset({"guardian"}), requires_write_release=True, field_permission="case.write"),
            OperationGrant("office", "approve", "case.approve", frozenset({"office"})),
            OperationGrant("office", "decide", "case.decide", frozenset({"office"})),
            OperationGrant("qr", "read", "case.read", frozenset({"guardian", "office", "client"}), field_permission="case.read"),
        )
        for operation in operations:
            self.auth.register_operation(operation)
        for membership, case in (("member-g1", "case-f1"), ("member-o1", "case-f1"), ("member-c1", "case-f1")):
            for field in ("address", "phone"):
                self.auth.grant_field_permission(membership, case, field, "case.read")
                self.auth.grant_field_permission(membership, case, field, "case.propose")
        self.auth.grant_field_permission("member-g1", "case-f1", "address", "case.write")
        self.sessions = {}
        for name, principal in (("guardian", self.guardian), ("office", self.office),
                                ("client", self.client), ("other", self.other)):
            self.sessions[name] = self.make_session(name, principal)
        self.releases = WriteReleaseService(self.clock, ttl_seconds=120, auth=self.auth)
        self.releases.register(PublicKeyIdentity(
            "key-g1", "member-g1", "dev-g1", self.keys["guardian"].public_key_bytes,
            self.keys["guardian"].public_key_hash,
        ))
        self.hardware = SimulatedHardwareDevice(self.keys["guardian"])
        self.amendments = AmendmentService(self.auth, self.releases, self.clock)
        self.amendments.seed_record(case_id="case-f1", field="address", value="Fiktivstraße 1")
        self.consent = ConsentService(self.clock)
        self.qr = QRDataReleaseService(self.auth, self.consent, self.clock,
                                       data_provider=lambda case, fields: {"fixture": "fictional-only"})
        self.qr_login = QRLoginService(self.auth)

    def make_session(self, name: str, principal: Principal):
        key = self.keys[name]
        device = self.devices[name]
        challenge = self.auth.begin_challenge(principal.account_id, device.device_id)
        message = canonical_json({
            "purpose": "session-registration", "account_id": principal.account_id,
            "membership_id": principal.membership_id, "device_id": device.device_id,
            "challenge": challenge,
        })
        return self.auth.create_session(principal.account_id, device.device_id,
                                        key.sign(message), challenge=challenge)

    def make_release(self, session_name: str = "guardian", *, revision: str = "rev-1",
                     field: str = "address", operation: str = "update"):
        session = self.sessions[session_name]
        ticket = self.releases.issue(
            key_id="key-g1", membership_id="member-g1", device_id="dev-g1",
            session_id=session.session.session_id, case_id="case-f1",
            module="guardianship", operation=operation, object_revision=revision, field=field,
        )
        return self.releases.sign(ticket, self.hardware, self.pin, "fictional-test-reason")

    def make_qr_grant(self, *, fields=("address",), purpose="fictional-authority-request",
                      recipient="fictional-authority"):
        self.consent.grant(ConsentRecord(
            consent_id=f"consent-{len(self.consent.records) + 1}", org_id="org-f1",
            case_id="case-f1", purpose=purpose, recipient=recipient,
            fields=frozenset(fields), valid_from=self.clock.now() - timedelta(minutes=1),
        ))
        request = self.qr.create_request(
            self.sessions["client"].raw_token, org_id="org-f1", case_id="case-f1",
            purpose=purpose, recipient=recipient, fields=fields,
        )
        return self.qr.office_approve(request.request_id, self.sessions["office"].raw_token,
                                      reason_code="fictional-office-review")

    def qr_proof(self, ticket, *, membership="member-c1", device="dev-c1"):
        return self.keys["client"].sign(self.qr._proof_payload(
            ticket, membership_id=membership, device_id=device,
        ))
