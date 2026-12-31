#!/usr/bin/env python3
"""Isolated SQL prototype for actor/session binding in append_confirmed_change.

Fresh disposable DB with migrations 001 and 002 only. A restricted SQL login can
call the DEFINER procedure but has no direct table DML. All fixtures are synthetic.
"""
from __future__ import annotations
import argparse
import json
import os
import secrets
import subprocess
import uuid
from datetime import datetime, timezone
from pathlib import Path
import pymysql


def now():
    return datetime.now(timezone.utc).isoformat()


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument('--repo', type=Path, required=True)
    p.add_argument('--out', type=Path, required=True)
    p.add_argument('--mysql', type=Path, required=True)
    p.add_argument('--port', type=int, default=3308)
    args = p.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    db = 'arena_actor_binding_20261231_test'
    login = 'arena_actor_' + secrets.token_hex(4)
    password = secrets.token_urlsafe(24)
    records = []
    root = None
    restricted = None

    def connect(database=None, user='root', pw=''):
        return pymysql.connect(host='127.0.0.1', port=args.port, user=user, password=pw,
                               database=database, autocommit=True,
                               cursorclass=pymysql.cursors.DictCursor,
                               read_timeout=30, write_timeout=30)

    def add(identifier, status, actual, expected, security_result=None, error=None):
        item = {'id': identifier, 'recorded_at': now(), 'status': status,
                'expected': expected, 'actual': actual, 'error': error, 'database': db,
                'fictional_data_only': True, 'password_logged': False,
                'security_result': security_result,
                'scope': 'fresh disposable DB with migrations 001 and 002; not production API'}
        records.append(item)
        with (args.out / 'results.jsonl').open('a', encoding='utf-8') as h:
            h.write(json.dumps(item, ensure_ascii=False) + '\n')
        print(status, identifier, json.dumps(actual, ensure_ascii=False, default=str), flush=True)

    def call(cur, ids, actor, change_id):
        try:
            cur.execute('CALL append_confirmed_change(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)',
                        (ids['org'], ids['case'], ids['application'], change_id, None,
                         ids['reference'], '2026-12-31', actor, None,
                         json.dumps({'fictional_amount_cents': 100})))
            row = cur.fetchone()
            return {'outcome': row.get('outcome') if row else None, 'error': None}
        except pymysql.MySQLError as exc:
            return {'outcome': None, 'error': str(exc),
                    'error_number': exc.args[0] if exc.args else None}

    try:
        # Apply only the two prerequisite migrations to a fresh disposable schema.
        env = os.environ.copy()
        env['LD_LIBRARY_PATH'] = '/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu'
        root = connect()
        with root.cursor() as cur:
            cur.execute(f'DROP DATABASE IF EXISTS `{db}`')
            cur.execute(f'CREATE DATABASE `{db}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci')
        root.close(); root = None
        for number in (1, 2):
            path = next((args.repo / 'database/migrations').glob(f'{number:03d}_*.sql'))
            proc = subprocess.run([str(args.mysql), '--no-defaults', '-h127.0.0.1', f'-P{args.port}',
                                   '-uroot', db], input=path.read_bytes(),
                                  stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env, timeout=90)
            add(f'SQL-ACTOR-MIGRATION-{number:03d}', 'PASS' if proc.returncode == 0 else 'FAIL',
                {'returncode': proc.returncode, 'migration': path.name},
                'migration applies', error=None if proc.returncode == 0 else proc.stderr.decode('utf-8', 'replace'))
            if proc.returncode != 0:
                raise RuntimeError(f'migration {number} failed')

        ids = {k: str(uuid.uuid4()) for k in
               ('org', 'victim_user', 'caller_user', 'victim_member', 'caller_member',
                'client', 'case', 'reference', 'application')}
        root = connect(db)
        with root.cursor() as cur:
            cur.execute('INSERT INTO organizations(organization_id,name) VALUES (%s,%s)', (ids['org'], 'Fiktives Akteurlabor'))
            for key, label in (('victim_user', 'victim'), ('caller_user', 'caller')):
                cur.execute('INSERT INTO users(user_id,login_name) VALUES (%s,%s)', (ids[key], 'fictional-' + label + '-' + ids[key]))
            cur.execute('INSERT INTO memberships(organization_id,membership_id,user_id,role_code) VALUES (%s,%s,%s,%s)', (ids['org'], ids['victim_member'], ids['victim_user'], 'tester'))
            cur.execute('INSERT INTO memberships(organization_id,membership_id,user_id,role_code) VALUES (%s,%s,%s,%s)', (ids['org'], ids['caller_member'], ids['caller_user'], 'tester'))
            cur.execute('INSERT INTO clients(organization_id,client_id,display_name) VALUES (%s,%s,%s)', (ids['org'], ids['client'], 'Fiktive Testperson'))
            cur.execute('INSERT INTO cases(organization_id,case_id,client_id,title,case_status) VALUES (%s,%s,%s,%s,%s)', (ids['org'], ids['case'], ids['client'], 'Fiktiver Testfall', 'open'))
            # Only the victim has the business permission; the SQL login is not a business identity.
            cur.execute('INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES (%s,%s,%s,%s,%s)', (ids['org'], ids['case'], ids['victim_member'], 'application.write', '2020-01-01'))
            cur.execute('INSERT INTO case_references(organization_id,case_id,reference_id,authority,file_reference,valid_from) VALUES (%s,%s,%s,%s,%s,%s)', (ids['org'], ids['case'], ids['reference'], 'Fiktive Behörde', 'FICTIVE-ACTOR-001', '2020-01-01'))
            cur.execute('INSERT INTO applications(organization_id,case_id,application_id,application_type,schema_version) VALUES (%s,%s,%s,%s,%s)', (ids['org'], ids['case'], ids['application'], 'initial', 1))
            cur.execute(f"CREATE USER '{login}'@'localhost' IDENTIFIED BY %s", (password,))
            cur.execute(f"GRANT USAGE ON *.* TO '{login}'@'localhost'")
            cur.execute(f"GRANT EXECUTE ON PROCEDURE `{db}`.append_confirmed_change TO '{login}'@'localhost'")
        root.close(); root = None
        restricted = connect(db, login, password)
        with restricted.cursor() as cur:
            cur.execute('SELECT CURRENT_USER() AS authenticated_account, USER() AS supplied_identity')
            identity = cur.fetchone()
            denied = call(cur, ids, ids['caller_member'], str(uuid.uuid4()))
            foreign = call(cur, ids, ids['victim_member'], str(uuid.uuid4()))
        restricted.close(); restricted = None
        add('SQL-ACTOR-001-OWN-ACTOR-NEGATIVE', 'PASS' if denied.get('error_number') == 1644 and 'FORBIDDEN' in (denied.get('error') or '') else 'FAIL',
            {'identity': identity, 'outcome': denied}, 'caller membership without permission is rejected')
        # Query through root to inspect the persisted actor after the restricted call.
        root = connect(db)
        with root.cursor() as cur:
            cur.execute('SELECT change_id,recorded_by FROM changes WHERE organization_id=%s AND case_id=%s', (ids['org'], ids['case']))
            rows = cur.fetchall()
            cur.execute('SELECT actor_membership_id,action_code FROM audit_log WHERE organization_id=%s AND case_id=%s', (ids['org'], ids['case']))
            audit_rows = cur.fetchall()
        accepted_foreign = foreign.get('outcome') == 'accepted' and any(r['recorded_by'] == ids['victim_member'] for r in rows)
        add('SQL-ACTOR-002-FOREIGN-ACTOR', 'FAIL' if accepted_foreign else 'PASS',
            {'identity': identity, 'supplied_p_actor': ids['victim_member'], 'outcome': foreign,
             'changes': rows, 'audit': audit_rows, 'victim_membership': ids['victim_member']},
            'foreign p_actor must be rejected or bound to authenticated application actor',
            'CONFIRMED_ISOLATED_ACTOR_BINDING_GAP' if accepted_foreign else 'NOT_REPRODUCED')
        # Direct DML negative control for the same EXECUTE-only login.
        restricted = connect(db, login, password)
        direct_error = None
        try:
            with restricted.cursor() as cur:
                cur.execute('UPDATE audit_log SET action_code=%s WHERE organization_id=%s', ('fictional.tampered', ids['org']))
        except pymysql.MySQLError as exc:
            direct_error = exc.args[0] if exc.args else None
        finally:
            restricted.close(); restricted = None
        add('SQL-ACTOR-003-DIRECT-DML', 'PASS' if direct_error == 1142 else 'FAIL',
            {'error_number': direct_error}, 'EXECUTE-only login cannot directly update audit_log',
            'BLOCKED_AS_EXPECTED' if direct_error == 1142 else 'UNEXPECTEDLY_ALLOWED')
    except Exception as exc:
        add('SQL-ACTOR-HARNESS', 'BLOCKED', {'error': repr(exc)}, 'isolated actor probe completes')
    finally:
        try:
            if root is None:
                root = connect()
            with root.cursor() as cur:
                cur.execute(f"DROP USER IF EXISTS '{login}'@'localhost'")
                cur.execute(f'DROP DATABASE IF EXISTS `{db}`')
            add('SQL-ACTOR-CLEANUP', 'PASS', {'database': db, 'test_user_removed': True}, 'disposable objects removed')
        except Exception as exc:
            add('SQL-ACTOR-CLEANUP', 'BLOCKED', {'database': db}, 'disposable objects removed', repr(exc))
        finally:
            if root is not None:
                root.close()
        summary = {'commit': 'f2c705133ec91236bcebfe9b233b92056f4669e1', 'database': db,
                   'records': records, 'production_release': False,
                   'limitations': 'Fresh disposable DB with migrations 001/002 and synthetic data only. No production API, remote exploit, physical hardware, or comprehensive role test.'}
        (args.out / 'summary.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    # A confirmed security FAIL is a completed probe, not a harness error.
    return 1 if any(x['status'] == 'BLOCKED' for x in records) else 0


if __name__ == '__main__':
    raise SystemExit(main())
