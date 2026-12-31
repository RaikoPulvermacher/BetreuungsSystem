#!/usr/bin/env python3
"""Bounded dynamic core probe on a fresh disposable full-schema MySQL database.

Synthetic data only. Includes a 40-application/4-worker smoke load and observes
status_events DML without assuming whether status history must be immutable.
No production API, real hardware, remote target or production acceptance.
"""
from __future__ import annotations
import argparse
import json
import os
import secrets
import subprocess
import time
import uuid
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path
import psutil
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
    db = 'arena_dynamic_20261231_test'
    load_login = 'arena_load_' + secrets.token_hex(4)
    dml_login = 'arena_dml_' + secrets.token_hex(4)
    load_pw = secrets.token_urlsafe(24)
    dml_pw = secrets.token_urlsafe(24)
    records = []
    root = None

    def connect(database=None, user='root', pw=''):
        return pymysql.connect(host='127.0.0.1', port=args.port, user=user, password=pw,
                               database=database, autocommit=True,
                               cursorclass=pymysql.cursors.DictCursor,
                               read_timeout=90, write_timeout=90)

    def add(identifier, status, actual, expected, security_result=None, error=None):
        item = {'id': identifier, 'recorded_at': now(), 'status': status,
                'expected': expected, 'actual': actual, 'error': error,
                'database': db, 'fictional_data_only': True, 'password_logged': False,
                'security_result': security_result,
                'resources': {'available_mib': round(psutil.virtual_memory().available / 1024 / 1024, 1),
                              'mysqld_rss_mib': round(max((x.memory_info().rss for x in psutil.process_iter(['name']) if x.info['name'] == 'mysqld'), default=0) / 1024 / 1024, 1)}}
        records.append(item)
        with (args.out / 'results.jsonl').open('a', encoding='utf-8') as h:
            h.write(json.dumps(item, ensure_ascii=False, default=str) + '\n')
        print(status, identifier, json.dumps(actual, ensure_ascii=False, default=str)[:1800], flush=True)

    def call(ids, change_id, login, pw):
        conn = connect(db, login, pw)
        started = time.perf_counter()
        try:
            with conn.cursor() as cur:
                cur.execute('CALL append_confirmed_change(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)',
                            (ids['org'], ids['case'], ids['application'], change_id, None,
                             ids['reference'], '2026-12-31', ids['member'], None,
                             json.dumps({'fictional_amount_cents': 100})))
                row = cur.fetchone()
                return {'outcome': row.get('outcome') if row else None, 'error': None,
                        'latency_seconds': round(time.perf_counter() - started, 6)}
        except pymysql.MySQLError as exc:
            return {'outcome': None, 'error': str(exc),
                    'error_number': exc.args[0] if exc.args else None,
                    'latency_seconds': round(time.perf_counter() - started, 6)}
        finally:
            conn.close()

    try:
        if psutil.virtual_memory().available < 300 * 1024 * 1024:
            add('DYNAMIC-RESOURCE-GUARD', 'BLOCKED', {'available_mib': psutil.virtual_memory().available / 1024 / 1024},
                'at least 300 MiB available', error='memory guard')
            raise RuntimeError('memory guard')
        env = os.environ.copy()
        env['LD_LIBRARY_PATH'] = '/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu'
        root = connect()
        with root.cursor() as cur:
            cur.execute(f'DROP DATABASE IF EXISTS `{db}`')
            cur.execute(f'CREATE DATABASE `{db}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci')
        root.close(); root = None
        migrations = sorted((args.repo / 'database/migrations').glob('[0-9][0-9][0-9]_*.sql'))
        for path in migrations:
            started = time.monotonic()
            proc = subprocess.run([str(args.mysql), '--no-defaults', '--default-character-set=utf8mb4',
                                   '-h127.0.0.1', f'-P{args.port}', '-uroot', db],
                                  input=path.read_bytes(), capture_output=True, env=env, timeout=180)
            add('DYNAMIC-MIGRATION-' + path.name[:3], 'PASS' if proc.returncode == 0 else 'FAIL',
                {'returncode': proc.returncode, 'migration': path.name,
                 'runtime_seconds': round(time.monotonic() - started, 3)}, 'migration applies',
                error=None if proc.returncode == 0 else proc.stderr.decode('utf-8', 'replace')[-3000:])
            if proc.returncode:
                raise RuntimeError('migration failed: ' + path.name)

        root = connect(db)
        ids = {k: str(uuid.uuid4()) for k in ('org', 'user', 'member', 'client')}
        with root.cursor() as cur:
            cur.execute('INSERT INTO organizations(organization_id,name) VALUES (%s,%s)', (ids['org'], 'Fiktives Dynamiklabor'))
            cur.execute('INSERT INTO users(user_id,login_name) VALUES (%s,%s)', (ids['user'], 'fictional-dynamic-' + ids['user']))
            cur.execute('INSERT INTO memberships(organization_id,membership_id,user_id,role_code) VALUES (%s,%s,%s,%s)', (ids['org'], ids['member'], ids['user'], 'tester'))
            cur.execute('INSERT INTO clients(organization_id,client_id,display_name) VALUES (%s,%s,%s)', (ids['org'], ids['client'], 'Fiktive Testperson'))
            fixtures = []
            for i in range(40):
                case, reference, application = str(uuid.uuid4()), str(uuid.uuid4()), str(uuid.uuid4())
                fixtures.append({'case': case, 'reference': reference, 'application': application})
                cur.execute('INSERT INTO cases(organization_id,case_id,client_id,title,case_status) VALUES (%s,%s,%s,%s,%s)', (ids['org'], case, ids['client'], 'Fiktiver Testfall ' + str(i), 'open'))
                cur.execute('INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES (%s,%s,%s,%s,%s)', (ids['org'], case, ids['member'], 'application.write', '2020-01-01'))
                cur.execute('INSERT INTO case_references(organization_id,case_id,reference_id,authority,file_reference,valid_from) VALUES (%s,%s,%s,%s,%s,%s)', (ids['org'], case, reference, 'Fiktive Behörde', 'FICTIVE-DYNAMIC-' + str(i), '2020-01-01'))
                cur.execute('INSERT INTO applications(organization_id,case_id,application_id,application_type,schema_version) VALUES (%s,%s,%s,%s,%s)', (ids['org'], case, application, 'initial', 1))
            cur.execute(f"CREATE USER '{load_login}'@'localhost' IDENTIFIED BY %s", (load_pw,))
            cur.execute(f"GRANT USAGE ON *.* TO '{load_login}'@'localhost'")
            cur.execute(f"GRANT EXECUTE ON PROCEDURE `{db}`.append_confirmed_change TO '{load_login}'@'localhost'")
            cur.execute(f"CREATE USER '{dml_login}'@'localhost' IDENTIFIED BY %s", (dml_pw,))
            cur.execute(f"GRANT SELECT,UPDATE,DELETE ON `{db}`.status_events TO '{dml_login}'@'localhost'")
            cur.execute(f"GRANT SELECT,UPDATE,DELETE ON `{db}`.changes TO '{dml_login}'@'localhost'")
        add('DYNAMIC-FIXTURE', 'PASS', {'synthetic_applications': len(fixtures)}, '40 synthetic independent applications created')

        def load_one(item):
            local = dict(ids)
            local.update(item)
            return call(local, str(uuid.uuid4()), load_login, load_pw)
        started = time.perf_counter()
        with ThreadPoolExecutor(max_workers=4) as pool:
            outcomes = list(pool.map(load_one, fixtures))
        elapsed = round(time.perf_counter() - started, 3)
        accepted = sum(x['outcome'] == 'accepted' for x in outcomes)
        errors = [x for x in outcomes if x['error']]
        with root.cursor() as cur:
            cur.execute('SELECT COUNT(*) AS n FROM changes WHERE organization_id=%s', (ids['org'],))
            change_count = cur.fetchone()['n']
            cur.execute('SELECT COUNT(*) AS n FROM application_versions WHERE organization_id=%s', (ids['org'],))
            version_count = cur.fetchone()['n']
            cur.execute("SELECT COUNT(*) AS n FROM audit_log WHERE organization_id=%s AND action_code='application.append'", (ids['org'],))
            audit_count = cur.fetchone()['n']
            cur.execute('SELECT change_id,recorded_by FROM changes WHERE organization_id=%s ORDER BY change_id LIMIT 1', (ids['org'],))
            first_change = cur.fetchone()
        load_ok = accepted == 40 and not errors and change_count == 40 and version_count == 40 and audit_count == 40
        add('DYNAMIC-LOAD-40x4', 'PASS' if load_ok else 'FAIL',
            {'workers': 4, 'applications': 40, 'accepted': accepted, 'errors': errors,
             'elapsed_seconds': elapsed, 'counts': {'changes': change_count, 'versions': version_count, 'audit_append': audit_count},
             'latencies_seconds': {'min': min(x['latency_seconds'] for x in outcomes), 'max': max(x['latency_seconds'] for x in outcomes)}},
            '40/40 accepted with one change/version/audit row each',
            'BOUNDED_SYNTHETIC_SMOKE_NOT_PRODUCTION_LOAD' if load_ok else 'LOAD_SMOKE_FAILED')

        # Observe status_events behavior without declaring immutability as an established requirement.
        status_ids = [str(uuid.uuid4()), str(uuid.uuid4())]
        status_case = fixtures[0]
        with root.cursor() as cur:
            for i, status_id in enumerate(status_ids):
                cur.execute('INSERT INTO status_events(organization_id,case_id,application_id,status_event_id,status_code) VALUES (%s,%s,%s,%s,%s)',
                            (ids['org'], status_case['case'], status_case['application'], status_id, 'fictional.initial.' + str(i)))
        dml = connect(db, dml_login, dml_pw)
        status_results = {}
        for operation, status_id in (('UPDATE', status_ids[0]), ('DELETE', status_ids[1])):
            try:
                with dml.cursor() as cur:
                    if operation == 'UPDATE':
                        cur.execute('UPDATE status_events SET status_code=%s WHERE status_event_id=%s', ('fictional.changed', status_id))
                    else:
                        cur.execute('DELETE FROM status_events WHERE status_event_id=%s', (status_id,))
                status_results[operation] = {'outcome': 'allowed', 'error': None}
            except pymysql.MySQLError as exc:
                status_results[operation] = {'outcome': 'blocked', 'error': str(exc),
                                             'error_number': exc.args[0] if exc.args else None}
        dml.close()
        with root.cursor() as cur:
            cur.execute('SELECT status_event_id,status_code FROM status_events WHERE organization_id=%s', (ids['org'],))
            status_rows = cur.fetchall()
        add('DYNAMIC-STATUS-EVENTS-DML', 'PASS', {'results': status_results, 'rows_after': status_rows},
            'observe UPDATE/DELETE behavior; immutability is an open architecture decision',
            'OBSERVED_ALLOWED_ARCHITECTURE_DECISION_OPEN' if any(x['outcome'] == 'allowed' for x in status_results.values()) else 'OBSERVED_BLOCKED')

        # Positive control: the confirmed-history table has explicit immutability triggers.
        if first_change:
            dml = connect(db, dml_login, dml_pw)
            change_results = {}
            for operation in ('UPDATE', 'DELETE'):
                try:
                    with dml.cursor() as cur:
                        if operation == 'UPDATE':
                            cur.execute('UPDATE changes SET recorded_by=recorded_by WHERE change_id=%s', (first_change['change_id'],))
                        else:
                            cur.execute('DELETE FROM changes WHERE change_id=%s', (first_change['change_id'],))
                    change_results[operation] = {'outcome': 'allowed', 'error': None}
                except pymysql.MySQLError as exc:
                    change_results[operation] = {'outcome': 'blocked', 'error': str(exc),
                                                 'error_number': exc.args[0] if exc.args else None}
            dml.close()
            blocked = all(x['outcome'] == 'blocked' and x.get('error_number') == 1644 for x in change_results.values())
            add('DYNAMIC-CHANGES-IMMUTABILITY', 'PASS' if blocked else 'FAIL', {'results': change_results},
                'UPDATE and DELETE on changes are rejected with error 1644',
                'APPEND_ONLY_DML_VERIFIED' if blocked else 'IMMUTABILITY_NOT_VERIFIED')
    except Exception as exc:
        add('DYNAMIC-HARNESS', 'BLOCKED', {'error': repr(exc)}, 'dynamic probe completes', error=repr(exc))
    finally:
        try:
            if root is None:
                root = connect()
            if root is not None:
                root.close(); root = None
            root = connect()
            with root.cursor() as cur:
                cur.execute(f"DROP USER IF EXISTS '{load_login}'@'localhost'")
                cur.execute(f"DROP USER IF EXISTS '{dml_login}'@'localhost'")
                cur.execute(f'DROP DATABASE IF EXISTS `{db}`')
            add('DYNAMIC-CLEANUP', 'PASS', {'database': db, 'test_users_removed': True}, 'disposable objects removed')
        except Exception as exc:
            add('DYNAMIC-CLEANUP', 'BLOCKED', {'database': db}, 'disposable objects removed', error=repr(exc))
        finally:
            if root is not None:
                root.close()
        summary = {'commit': 'f2c705133ec91236bcebfe9b233b92056f4669e1', 'database': db,
                   'records': records, 'production_release': False,
                   'scope': 'Fresh disposable full schema; 40 synthetic applications and four workers; no production load, API, hardware or security acceptance.',
                   'limitations': 'Bounded smoke test only. status_events DML is reported as an observation and architecture decision, not automatically as a confirmed vulnerability.'}
        (args.out / 'summary.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2, default=str) + '\n', encoding='utf-8')
    return 1 if any(x['status'] == 'BLOCKED' for x in records) else 0


if __name__ == '__main__':
    raise SystemExit(main())
