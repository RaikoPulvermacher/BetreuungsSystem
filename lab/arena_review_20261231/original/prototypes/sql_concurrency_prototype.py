#!/usr/bin/env python3
"""Limited disposable-MySQL concurrency and transaction smoke tests.

Uses only synthetic fixtures and the unmodified current-main stored procedure.
This is not a full database-core load test or a production performance benchmark.
"""
from __future__ import annotations
import argparse
import json
import uuid
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path
import pymysql


def now():
    return datetime.now(timezone.utc).isoformat()


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument('--out', type=Path, required=True)
    p.add_argument('--port', type=int, default=3308)
    args = p.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    db = 'arena_main_20261231_test'
    records = []

    def connect():
        return pymysql.connect(host='127.0.0.1', port=args.port, user='root', password='',
                               database=db, autocommit=True,
                               cursorclass=pymysql.cursors.DictCursor,
                               read_timeout=60, write_timeout=60)

    def add(identifier, status, actual, expected):
        item = {'id': identifier, 'recorded_at': now(), 'status': status,
                'expected': expected, 'actual': actual, 'database': db,
                'fictional_data_only': True, 'load_test_scope': 'LIMITED_CONCURRENCY_SMOKE_NOT_FULL_LOAD'}
        records.append(item)
        with (args.out / 'results.jsonl').open('a', encoding='utf-8') as h:
            h.write(json.dumps(item, ensure_ascii=False) + '\n')
        print(status, identifier, json.dumps(actual, ensure_ascii=False, default=str), flush=True)

    def fixture(prefix):
        ids = {k: str(uuid.uuid4()) for k in ('org', 'user', 'member', 'client', 'case', 'reference', 'application')}
        conn = connect()
        with conn.cursor() as cur:
            cur.execute('INSERT INTO organizations(organization_id,name) VALUES (%s,%s)', (ids['org'], 'Fiktives Parallelitätslabor'))
            cur.execute('INSERT INTO users(user_id,login_name) VALUES (%s,%s)', (ids['user'], 'fictional-' + prefix))
            cur.execute('INSERT INTO memberships(organization_id,membership_id,user_id,role_code) VALUES (%s,%s,%s,%s)', (ids['org'], ids['member'], ids['user'], 'tester'))
            cur.execute('INSERT INTO clients(organization_id,client_id,display_name) VALUES (%s,%s,%s)', (ids['org'], ids['client'], 'Fiktive Testperson'))
            cur.execute('INSERT INTO cases(organization_id,case_id,client_id,title,case_status) VALUES (%s,%s,%s,%s,%s)', (ids['org'], ids['case'], ids['client'], 'Fiktiver Testfall', 'open'))
            cur.execute('INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES (%s,%s,%s,%s,%s)', (ids['org'], ids['case'], ids['member'], 'application.write', '2020-01-01'))
            cur.execute('INSERT INTO case_references(organization_id,case_id,reference_id,authority,file_reference,valid_from) VALUES (%s,%s,%s,%s,%s,%s)', (ids['org'], ids['case'], ids['reference'], 'Fiktive Behörde', 'FICTIVE-' + prefix, '2020-01-01'))
            cur.execute('INSERT INTO applications(organization_id,case_id,application_id,application_type,schema_version) VALUES (%s,%s,%s,%s,%s)', (ids['org'], ids['case'], ids['application'], 'initial', 1))
        conn.close()
        return ids

    def call(ids, change_id, snapshot):
        conn = connect()
        try:
            with conn.cursor() as cur:
                cur.execute('CALL append_confirmed_change(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)',
                            (ids['org'], ids['case'], ids['application'], change_id, None,
                             ids['reference'], '2026-12-31', ids['member'], None, snapshot))
                row = cur.fetchone()
                return {'outcome': row.get('outcome') if row else None, 'error': None}
        except pymysql.MySQLError as exc:
            return {'outcome': None, 'error': str(exc), 'error_number': exc.args[0] if exc.args else None}
        finally:
            conn.close()

    def counts(ids):
        conn = connect()
        with conn.cursor() as cur:
            result = {}
            for table in ('changes', 'application_versions'):
                cur.execute(f'SELECT COUNT(*) AS n FROM {table} WHERE organization_id=%s AND case_id=%s AND application_id=%s', (ids['org'], ids['case'], ids['application']))
                result[table] = cur.fetchone()['n']
            cur.execute("SELECT COUNT(*) AS n FROM audit_log WHERE organization_id=%s AND case_id=%s AND action_code='application.append'", (ids['org'], ids['case']))
            result['audit_append'] = cur.fetchone()['n']
        conn.close()
        return result

    try:
        # Identical concurrent calls: row lock should serialize and duplicates should not duplicate rows.
        ids = fixture('duplicate')
        change_id = str(uuid.uuid4())
        snapshot = json.dumps({'fictional_amount_cents': 100})
        with ThreadPoolExecutor(max_workers=4) as pool:
            outcomes = list(pool.map(lambda _: call(ids, change_id, snapshot), range(4)))
        accepted = sum(x['outcome'] == 'accepted' for x in outcomes)
        duplicates = sum(x['outcome'] == 'duplicate' for x in outcomes)
        final = counts(ids)
        add('SQL-CONCURRENCY-001-DUPLICATE-RACE', 'PASS' if accepted == 1 and duplicates == 3 and final == {'changes': 1, 'application_versions': 1, 'audit_append': 1} else 'FAIL',
            {'outcomes': outcomes, 'counts': final}, 'one accepted, three duplicates, one row/version/audit event')

        # Same ID with different content: exactly one writer may win; losers must not partially write.
        ids = fixture('conflict')
        change_id = str(uuid.uuid4())
        snapshots = [json.dumps({'fictional_amount_cents': 100 + i}) for i in range(4)]
        with ThreadPoolExecutor(max_workers=4) as pool:
            outcomes = list(pool.map(lambda i: call(ids, change_id, snapshots[i]), range(4)))
        accepted = sum(x['outcome'] == 'accepted' for x in outcomes)
        conflicts = sum(x.get('error_number') == 1644 and 'EVENT_ID_CONFLICT' in (x.get('error') or '') for x in outcomes)
        final = counts(ids)
        add('SQL-CONCURRENCY-002-CONFLICT-RACE', 'PASS' if accepted == 1 and conflicts == 3 and final == {'changes': 1, 'application_versions': 1, 'audit_append': 1} else 'FAIL',
            {'outcomes': outcomes, 'counts': final}, 'one accepted, three EVENT_ID_CONFLICT, one row/version/audit event')

        # Invalid JSON shape must roll back the procedure's own transaction.
        ids = fixture('rollback')
        outcome = call(ids, str(uuid.uuid4()), '[]')
        final = counts(ids)
        rollback_ok = outcome.get('error_number') == 1644 and 'INVALID_INPUT' in (outcome.get('error') or '') and final == {'changes': 0, 'application_versions': 0, 'audit_append': 0}
        add('SQL-CONCURRENCY-003-ROLLBACK', 'PASS' if rollback_ok else 'FAIL', {'outcome': outcome, 'counts': final},
            'INVALID_INPUT and zero changes/versions/audit rows')
    except Exception as exc:
        add('SQL-CONCURRENCY-HARNESS', 'BLOCKED', {'error': repr(exc)}, 'concurrency harness completes')
    summary = {'commit': 'f2c705133ec91236bcebfe9b233b92056f4669e1', 'database': db,
               'records': records, 'production_release': False,
               'limitations': 'Four-client limited concurrency smoke test on disposable synthetic data. Not a full-core load, soak, failover or production performance test.'}
    (args.out / 'summary.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return 0 if records and not any(x['status'] in {'FAIL', 'BLOCKED'} for x in records) else 1


if __name__ == '__main__':
    raise SystemExit(main())
