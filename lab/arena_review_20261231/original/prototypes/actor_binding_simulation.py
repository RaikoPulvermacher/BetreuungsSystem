#!/usr/bin/env python3
"""In-memory prototype for server-side actor/session binding.

The writer derives the actor from the authenticated session and rejects a
caller-supplied mismatch. It is not a SQL CURRENT_USER() implementation.
"""
from __future__ import annotations
import argparse
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

LAB = Path(os.environ.get('BS_SECURITY_LAB', '/home/user/BetreuungsSystem_Current_Review_20261231/lab/arena_security_20261231'))
sys.path.insert(0, str(LAB))
sys.path.insert(0, str(LAB / 'src'))

from security_lab.core import AuthorizationError
from tests.lab_fixture import LabFixture


class ActorBindingError(PermissionError):
    pass


class SessionBoundWriter:
    def __init__(self, auth):
        self.auth = auth
        self.events = []

    def append(self, raw_token, org_id, case_id, requested_actor):
        session = self.auth.session_from_token(raw_token)
        self.auth.require_active_session(session)
        decision = self.auth.authorize(raw_token, org_id, case_id, 'guardianship', 'read')
        if not decision.allowed:
            raise ActorBindingError(decision.reason)
        # The session, not the caller's claimed actor, is authoritative.
        if requested_actor != session.membership_id:
            raise ActorBindingError('ACTOR_SESSION_MISMATCH')
        event = {'recorded_by': session.membership_id, 'device_id': session.device_id,
                 'session_id': session.session_id, 'action': 'simulated.audit.append'}
        self.events.append(event)
        return event


def now():
    return datetime.now(timezone.utc).isoformat()


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument('--out', type=Path, required=True)
    args = p.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    records = []

    def add(identifier, status, actual, expected):
        item = {'id': identifier, 'recorded_at': now(), 'status': status,
                'expected': expected, 'actual': actual, 'fictional_data_only': True,
                'sql_integration_test': 'NOT_RUN', 'physical_hardware_test': 'NOT_RUN'}
        records.append(item)
        with (args.out / 'results.jsonl').open('a', encoding='utf-8') as h:
            h.write(json.dumps(item, ensure_ascii=False) + '\n')
        print(status, identifier, json.dumps(actual, ensure_ascii=False), flush=True)

    try:
        f = LabFixture(); writer = SessionBoundWriter(f.auth)
        token = f.sessions['guardian'].raw_token
        try:
            writer.append(token, 'org-f1', 'case-f1', 'member-c1')
            add('ACTOR-PROTO-001-SPOOF', 'FAIL', {'outcome': 'accepted', 'events': len(writer.events)}, 'foreign actor rejected')
        except ActorBindingError as exc:
            add('ACTOR-PROTO-001-SPOOF', 'PASS', {'outcome': 'rejected', 'reason': str(exc), 'events': len(writer.events)}, 'foreign actor rejected')
        try:
            event = writer.append(token, 'org-f1', 'case-f1', 'member-g1')
            add('ACTOR-PROTO-002-VALID', 'PASS' if event['recorded_by'] == 'member-g1' else 'FAIL',
                {'recorded_by': event['recorded_by'], 'device_id': event['device_id']}, 'session actor recorded')
        except Exception as exc:
            add('ACTOR-PROTO-002-VALID', 'FAIL', {'error': repr(exc)}, 'session actor recorded')
        f.auth.revoke_device('dev-g1', 'fictional loss')
        try:
            writer.append(token, 'org-f1', 'case-f1', 'member-g1')
            add('ACTOR-PROTO-003-REVOKED', 'FAIL', {'outcome': 'accepted'}, 'revoked session rejected')
        except AuthorizationError as exc:
            add('ACTOR-PROTO-003-REVOKED', 'PASS', {'outcome': 'rejected', 'reason': str(exc)}, 'revoked session rejected')
        try:
            writer.append('not-a-valid-token', 'org-f1', 'case-f1', 'member-g1')
            add('ACTOR-PROTO-004-INVALID-TOKEN', 'FAIL', {'outcome': 'accepted'}, 'invalid token rejected')
        except AuthorizationError as exc:
            add('ACTOR-PROTO-004-INVALID-TOKEN', 'PASS', {'outcome': 'rejected', 'reason': str(exc)}, 'invalid token rejected')
    except Exception as exc:
        add('ACTOR-PROTO-HARNESS', 'BLOCKED', {'error': repr(exc)}, 'simulation completes')
    summary = {'commit': 'f2c705133ec91236bcebfe9b233b92056f4669e1', 'records': records,
               'production_release': False, 'sql_integration_test': 'NOT_RUN',
               'limitations': 'In-memory session simulation only. A production SQL implementation needs a trusted backend, service roles and explicit actor propagation; CURRENT_USER() in a DEFINER routine is not an application actor binding.'}
    (args.out / 'summary.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return 0 if records and not any(x['status'] in {'FAIL', 'BLOCKED'} for x in records) else 1


if __name__ == '__main__':
    raise SystemExit(main())
