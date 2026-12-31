#!/usr/bin/env python3
"""End-to-end in-memory hardware write-release simulation with fictional fixtures.

This reuses the isolated security_lab modules. It does not test a physical token,
WebAuthn, a SQL service role, a browser or a production API.
"""
from __future__ import annotations
import argparse
import json
import os
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path
import sys

LAB = Path(os.environ.get('BS_SECURITY_LAB', '/home/user/BetreuungsSystem_Current_Review_20261231/lab/arena_security_20261231'))
sys.path.insert(0, str(LAB))
sys.path.insert(0, str(LAB / 'src'))

from security_lab.amendments import AmendmentError
from security_lab.hardware import ReleaseError
from tests.lab_fixture import LabFixture


def now():
    return datetime.now(timezone.utc).isoformat()


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument('--out', type=Path, required=True)
    args = p.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    records = []

    def add_record(identifier, status, actual, expected):
        item = {'id': identifier, 'recorded_at': now(), 'status': status,
                'expected': expected, 'actual': actual, 'fictional_data_only': True,
                'physical_hardware_test': 'NOT_RUN', 'production_api_test': 'NOT_RUN'}
        records.append(item)
        with (args.out / 'results.jsonl').open('a', encoding='utf-8') as h:
            h.write(json.dumps(item, ensure_ascii=False) + '\n')
        print(status, identifier, json.dumps(actual, ensure_ascii=False), flush=True)

    def approved(fixture):
        proposal = fixture.amendments.submit(
            fixture.sessions['client'].raw_token, case_id='case-f1', field='address',
            proposed_value='Fiktivweg 2', base_revision='rev-1', reason_code='fictional-client-request')
        decision = fixture.amendments.decide(
            proposal.proposal_id, fixture.sessions['office'].raw_token,
            decision='approved', reason_code='fictional-office-decision')
        return proposal, decision

    try:
        f = LabFixture()
        proposal = f.amendments.submit(f.sessions['client'].raw_token, case_id='case-f1', field='address',
                                       proposed_value='Fiktivweg 2', base_revision='rev-1',
                                       reason_code='fictional-client-request')
        add_record('HW-CHAIN-001-SUBMIT', 'PASS' if proposal.status == 'pending' else 'FAIL',
               {'status': proposal.status, 'base_revision': proposal.base_revision}, 'pending proposal')
        decision = f.auth.authorize_write(f.sessions['guardian'].raw_token, 'org-f1', 'case-f1',
                                          'guardianship', 'update', 'address')
        add_record('HW-CHAIN-002-NO-RELEASE', 'PASS' if not decision.allowed and decision.reason == 'WRITE_RELEASE_REQUIRED' else 'FAIL',
               {'allowed': decision.allowed, 'reason': decision.reason}, 'write requires release')
        decided = f.amendments.decide(proposal.proposal_id, f.sessions['office'].raw_token,
                                      decision='approved', reason_code='fictional-office-decision')
        add_record('HW-CHAIN-003-OFFICE-DECISION', 'PASS' if decided.status == 'approved_pending_hardware' else 'FAIL',
               {'status': decided.status}, 'approved pending hardware')
        signed = f.make_release(revision='rev-1', field='address')
        applied = None
        try:
            applied = f.amendments.apply(proposal.proposal_id, f.sessions['guardian'].raw_token, signed)
            add_record('HW-CHAIN-004-APPLY', 'PASS' if applied.value == 'Fiktivweg 2' and applied.revision != 'rev-1' else 'FAIL',
                   {'value': applied.value, 'revision': applied.revision}, 'revisioned write applied')
        except Exception as exc:
            add_record('HW-CHAIN-004-APPLY', 'FAIL', {'error': repr(exc)}, 'revisioned write applied')
        try:
            f.releases.verify_and_consume(signed, session_id=f.sessions['guardian'].session.session_id,
                                          membership_id='member-g1', object_revision='rev-1')
            add_record('HW-CHAIN-005-REPLAY', 'FAIL', {'outcome': 'allowed'}, 'replay rejected')
        except ReleaseError as exc:
            add_record('HW-CHAIN-005-REPLAY', 'PASS', {'outcome': 'rejected', 'reason': str(exc)}, 'replay rejected')

        f = LabFixture(); proposal, _ = approved(f)
        wrong = f.make_release(revision='rev-1', field='address', operation='delete')
        try:
            f.amendments.apply(proposal.proposal_id, f.sessions['guardian'].raw_token, wrong)
            add_record('HW-CHAIN-006-SCOPE', 'FAIL', {'outcome': 'allowed'}, 'wrong operation scope rejected')
        except AmendmentError as exc:
            add_record('HW-CHAIN-006-SCOPE', 'PASS', {'outcome': 'rejected', 'reason': str(exc)}, 'wrong operation scope rejected')

        f = LabFixture(); proposal, _ = approved(f)
        stale = f.make_release(revision='rev-1', field='address')
        f.amendments.records[('case-f1', 'address')].revision = 'rev-concurrent'
        try:
            f.amendments.apply(proposal.proposal_id, f.sessions['guardian'].raw_token, stale)
            add_record('HW-CHAIN-007-STALE', 'FAIL', {'outcome': 'allowed'}, 'stale revision rejected')
        except AmendmentError as exc:
            add_record('HW-CHAIN-007-STALE', 'PASS', {'outcome': 'rejected', 'reason': str(exc)}, 'stale revision rejected')

        f = LabFixture(); parallel = f.make_release(revision='rev-1', field='address')
        session = f.sessions['guardian'].session
        def consume(_):
            try:
                return f.releases.verify_and_consume(parallel, session_id=session.session_id,
                                                     membership_id='member-g1', object_revision='rev-1')
            except ReleaseError:
                return False
        with ThreadPoolExecutor(max_workers=2) as pool:
            outcomes = list(pool.map(consume, range(2)))
        add_record('HW-CHAIN-008-PARALLEL', 'PASS' if sum(bool(x) for x in outcomes) == 1 else 'FAIL',
               {'outcomes': outcomes, 'winners': sum(bool(x) for x in outcomes)}, 'exactly one winner')

        f = LabFixture(); f.auth.revoke_device('dev-g1', 'fictional loss')
        denied = f.auth.authorize(f.sessions['guardian'].raw_token, 'org-f1', 'case-f1',
                                  'guardianship', 'update', 'address')
        add_record('HW-CHAIN-009-REVOKED-SESSION', 'PASS' if not denied.allowed and denied.reason == 'SESSION_REVOKED' else 'FAIL',
               {'allowed': denied.allowed, 'reason': denied.reason}, 'revoked device/session denied')
    except Exception as exc:
        add_record('HW-CHAIN-HARNESS', 'BLOCKED', {'error': repr(exc)}, 'simulation completes')
    summary = {'commit': 'f2c705133ec91236bcebfe9b233b92056f4669e1', 'records': records,
               'physical_hardware_test': 'NOT_RUN', 'production_api_test': 'NOT_RUN',
               'sql_service_role_test': 'NOT_RUN', 'production_release': False,
               'limitations': 'In-memory simulation using the repository security_lab; no physical non-exportability, tamper resistance, WebAuthn, SQL role or production acceptance.'}
    (args.out / 'summary.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return 0 if records and not any(x['status'] in {'FAIL', 'BLOCKED'} for x in records) else 1


if __name__ == '__main__':
    raise SystemExit(main())
