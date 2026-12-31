#!/usr/bin/env python3
"""Fictional office workflow simulation: 5 guardians, 3 office staff, 100 people.

This is an in-memory simulation, not a UI, API, production database or hardware
acceptance test. No real names or personal data are used.
"""
from __future__ import annotations

import argparse
import json
import secrets
import time
from datetime import timedelta
from pathlib import Path

import psutil

from security_lab.amendments import AmendmentService
from security_lab.audit import AuditLog
from security_lab.consent import ConsentRecord, ConsentService
from security_lab.core import (
    AuthorizationService, Case, CasePermission, Clock, Device,
    OperationGrant, Principal,
)
from security_lab.crypto import PublicKeyIdentity, SimulatedKey, canonical_json
from security_lab.hardware import SimulatedHardwareDevice, WriteReleaseService
from security_lab.qr import QRDataReleaseService

LAB = Path("/home/user/BetreuungsSystem_Sicherheitslabor_20261231")
RESULTS = LAB / "results"
RESULTS.mkdir(parents=True, exist_ok=True)


def main(persons: int = 100) -> int:
    if persons != 100:
        raise ValueError("The office acceptance fixture requires exactly 100 fictional persons")
    started = time.perf_counter()
    clock = Clock()
    auth = AuthorizationService(clock)
    org = "org-fictional"
    guardians = [Principal(f"person-g{i}", f"account-g{i}", f"member-g{i}", org, "guardian")
                 for i in range(5)]
    office = [Principal(f"person-o{i}", f"account-o{i}", f"member-o{i}", org, "office")
              for i in range(3)]
    clients = [Principal(f"person-c{i:03d}", f"account-c{i:03d}", f"member-c{i:03d}", org, "client")
               for i in range(persons)]
    for principal in guardians + office + clients:
        auth.register_principal(principal)
    keys = {p.account_id: SimulatedKey(f"key-{p.membership_id}") for p in guardians + office + clients}
    devices = {p.account_id: Device(f"dev-{p.membership_id}", p.membership_id,
                                    keys[p.account_id].public_key_bytes)
               for p in guardians + office + clients}
    for device in devices.values():
        auth.register_device(device)
    guardian_pins = {p.account_id: secrets.token_urlsafe(18) for p in guardians}
    for key_id in guardian_pins:
        keys[key_id].enroll_backup_pin(guardian_pins[key_id])
    cases = [Case(f"case-fictional-{i:03d}", org, clients[i].person_id) for i in range(persons)]
    for case in cases:
        auth.register_case(case)
    for operation in (
        OperationGrant("guardianship", "read", "case.read", frozenset({"guardian", "office", "client"}), field_permission="case.read"),
        OperationGrant("guardianship", "propose", "case.propose", frozenset({"guardian", "client"}), field_permission="case.propose"),
        OperationGrant("guardianship", "update", "case.write", frozenset({"guardian"}), requires_write_release=True, field_permission="case.write"),
        OperationGrant("office", "approve", "case.approve", frozenset({"office"})),
        OperationGrant("office", "decide", "case.decide", frozenset({"office"})),
        OperationGrant("qr", "read", "case.read", frozenset({"guardian", "office", "client"}), field_permission="case.read"),
    ):
        auth.register_operation(operation)
    valid_from = clock.now() - timedelta(minutes=1)
    for i, case in enumerate(cases):
        guardian = guardians[i % 5]
        office_principal = office[i % 3]
        client = clients[i]
        for principal, permissions in (
            (guardian, ("case.read", "case.write", "case.propose", "history.read")),
            (office_principal, ("case.read", "case.approve", "case.decide", "history.read")),
            (client, ("case.read", "case.propose", "history.read")),
        ):
            for permission in permissions:
                auth.grant_case_permission(CasePermission(org, case.case_id,
                                                          principal.membership_id, permission, valid_from))
        for principal in (guardian, office_principal, client):
            auth.grant_field_permission(principal.membership_id, case.case_id, "address", "case.read")
            auth.grant_field_permission(principal.membership_id, case.case_id, "address", "case.propose")
        auth.grant_field_permission(guardian.membership_id, case.case_id, "address", "case.write")

    def make_session(principal: Principal):
        key = keys[principal.account_id]
        device = devices[principal.account_id]
        challenge = auth.begin_challenge(principal.account_id, device.device_id)
        message = canonical_json({
            "purpose": "session-registration", "account_id": principal.account_id,
            "membership_id": principal.membership_id, "device_id": device.device_id,
            "challenge": challenge,
        })
        return auth.create_session(principal.account_id, device.device_id,
                                   key.sign(message), challenge=challenge)

    guardian_sessions = {p.account_id: make_session(p) for p in guardians}
    office_sessions = {p.account_id: make_session(p) for p in office}
    client_sessions = {p.account_id: make_session(p) for p in clients}
    releases = WriteReleaseService(clock, auth=auth)
    for principal in guardians:
        key = keys[principal.account_id]
        releases.register(PublicKeyIdentity(key.key_id, principal.membership_id,
                                            devices[principal.account_id].device_id,
                                            key.public_key_bytes, key.public_key_hash))
    amendments = AmendmentService(auth, releases, clock)
    for case in cases:
        amendments.seed_record(case_id=case.case_id, field="address", value="Fiktivstraße 1")
    consent = ConsentService(clock)
    qr = QRDataReleaseService(auth, consent, clock,
                              data_provider=lambda case_id, fields: {"fixture": "fictional-only"})
    audit = AuditLog(clock)
    measurements: dict[str, dict] = {}

    def measure(name: str, function) -> None:
        begin = time.perf_counter()
        function()
        measurements[name] = {"operations": 1, "duration_seconds": round(time.perf_counter() - begin, 6)}

    # Aggregate timings are measured around the complete workflow groups.
    group_times = {name: 0.0 for name in ("read", "proposal", "office_decision", "qr_release")}
    group_counts = {name: 0 for name in group_times}
    applied = 0
    for i, case in enumerate(cases):
        guardian = guardians[i % 5]
        office_principal = office[i % 3]
        client = clients[i]
        gtoken = guardian_sessions[guardian.account_id].raw_token
        otoken = office_sessions[office_principal.account_id].raw_token
        ctoken = client_sessions[client.account_id].raw_token
        begin = time.perf_counter()
        decision = auth.authorize(gtoken, org, case.case_id, "guardianship", "read", "address")
        assert decision.allowed, decision.reason
        group_times["read"] += time.perf_counter() - begin
        group_counts["read"] += 1
        begin = time.perf_counter()
        proposal = amendments.submit(ctoken, case_id=case.case_id, field="address",
                                     proposed_value=f"Fiktiver Wert {i:03d}", base_revision="rev-1",
                                     reason_code="fictional-client-request")
        group_times["proposal"] += time.perf_counter() - begin
        group_counts["proposal"] += 1
        begin = time.perf_counter()
        amendments.decide(proposal.proposal_id, otoken, decision="approved",
                          reason_code="fictional-office-decision")
        group_times["office_decision"] += time.perf_counter() - begin
        group_counts["office_decision"] += 1
        begin = time.perf_counter()
        consent.grant(ConsentRecord(
            f"consent-{i:03d}", org, case.case_id, "fictional-authority-request",
            "fictional-authority", frozenset({"address"}), valid_from))
        request = qr.create_request(ctoken, org_id=org, case_id=case.case_id,
                                    purpose="fictional-authority-request",
                                    recipient="fictional-authority", fields={"address"})
        ticket = qr.office_approve(request.request_id, otoken, reason_code="fictional-office-review")
        proof = keys[client.account_id].sign(qr._proof_payload(
            ticket, membership_id=client.membership_id, device_id=devices[client.account_id].device_id))
        qr.redeem(ticket, ctoken, device_key=keys[client.account_id],
                  device_id=devices[client.account_id].device_id, proof=proof)
        group_times["qr_release"] += time.perf_counter() - begin
        group_counts["qr_release"] += 1
        audit.append(event="office.workflow", actor_id=office_principal.membership_id,
                     operation="fictional-workflow", target_revision="rev-1",
                     result="simulated", reason_code="fictional-test")
        if i == 0:
            # One representative write; all other approved proposals remain without
            # a canonical write until their own hardware release exists.
            key = keys[guardian.account_id]
            session = guardian_sessions[guardian.account_id].session
            ticket_write = releases.issue(
                key_id=key.key_id, membership_id=guardian.membership_id,
                device_id=devices[guardian.account_id].device_id,
                session_id=session.session_id, case_id=case.case_id,
                module="guardianship", operation="update", object_revision="rev-1", field="address")
            signed = releases.sign(ticket_write, SimulatedHardwareDevice(key),
                                   guardian_pins[guardian.account_id], "fictional-hardware-test")
            amendments.apply(proposal.proposal_id, gtoken, signed)
            applied += 1
    for name in group_times:
        measurements[name] = {
            "operations": group_counts[name],
            "duration_seconds": round(group_times[name], 6),
            "operations_per_second": round(group_counts[name] / group_times[name], 3) if group_times[name] else None,
        }
    # Negative provenance/isolation checks at the end of the workflow.
    foreign_case = cases[1].case_id
    negative = {}
    negative["cross_case_read"] = not auth.authorize(
        guardian_sessions[guardians[0].account_id].raw_token, org, foreign_case,
        "guardianship", "read", "address").allowed
    negative["client_cannot_decide"] = not auth.authorize(
        client_sessions[clients[0].account_id].raw_token, org, cases[0].case_id,
        "office", "decide").allowed
    negative["write_without_release"] = not auth.authorize_write(
        guardian_sessions[guardians[1].account_id].raw_token, org, cases[1].case_id,
        "guardianship", "update", "address").allowed
    # Deadline behavior is tested without advancing the shared session clock.
    late = amendments.submit(client_sessions[clients[1].account_id].raw_token,
                             case_id=cases[1].case_id, field="address",
                             proposed_value="Fiktiver später Wert", base_revision="rev-1",
                             reason_code="fictional-late-request")
    late.due_at = clock.now() - timedelta(seconds=1)
    late_result = amendments.decide(late.proposal_id,
                                    office_sessions[office[1].account_id].raw_token,
                                    decision="approved", reason_code="fictional-late-decision")
    negative["deadline_remains_pending"] = late_result.status == "pending" and late_result.review_required
    assert all(negative.values()), negative
    result = {
        "status": "PASS_SIMULATION_ONLY",
        "fixture": {"guardians": 5, "office_staff": 3, "fictional_persons": persons,
                    "fictional_cases": len(cases), "real_personal_data": False},
        "workflow": measurements,
        "representative_hardware_write_simulations": applied,
        "approved_but_not_written": sum(1 for p in amendments.proposals.values()
                                         if p.status == "approved_pending_hardware"),
        "negative_checks": negative,
        "audit_events": len(audit.events),
        "audit_chain_valid": audit.verify_chain(),
        "duration_seconds": round(time.perf_counter() - started, 6),
        "memory": {"process_rss_mib": round(psutil.Process().memory_info().rss / 1024 / 1024, 2),
                   "available_mib": round(psutil.virtual_memory().available / 1024 / 1024, 2)},
        "limitations": "In-memory test model only; no API, SQL, physical hardware, production security or scalability guarantee.",
    }
    (RESULTS / "office_simulation_results.json").write_text(
        json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--persons", type=int, default=100)
    args = parser.parse_args()
    raise SystemExit(main(args.persons))
