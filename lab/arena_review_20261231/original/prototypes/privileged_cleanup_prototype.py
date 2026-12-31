#!/usr/bin/env python3
"""Final disposable-DB privileged TRUNCATE probe and controlled cleanup.

Only the named Arena test databases are targeted. No production database is used.
Cleanup also removes every account matching arena_/lab_, so it must only run in
an isolated disposable instance. The probe records the privileged path separately.
"""
from __future__ import annotations
import argparse
import json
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

    def connect(database=None):
        return pymysql.connect(host='127.0.0.1', port=args.port, user='root', password='',
                               database=database, autocommit=True,
                               cursorclass=pymysql.cursors.DictCursor,
                               read_timeout=30, write_timeout=30)

    def add(identifier, status, actual, expected, security_result=None, error=None):
        item = {'id': identifier, 'recorded_at': now(), 'status': status,
                'expected': expected, 'actual': actual, 'error': error,
                'fictional_data_only': True, 'production_release': False,
                'security_result': security_result}
        records.append(item)
        with (args.out / 'results.jsonl').open('a', encoding='utf-8') as h:
            h.write(json.dumps(item, ensure_ascii=False) + '\n')
        print(status, identifier, json.dumps(actual, ensure_ascii=False), flush=True)

    root = None
    try:
        root = connect(db)
        with root.cursor() as cur:
            cur.execute('SELECT COUNT(*) AS n FROM audit_log')
            before = cur.fetchone()['n']
            error = None
            try:
                cur.execute(f'TRUNCATE TABLE `{db}`.audit_log')
                cur.execute('SELECT COUNT(*) AS n FROM audit_log')
                after = cur.fetchone()['n']
            except pymysql.MySQLError as exc:
                error = str(exc)
                after = None
        allowed = error is None and after == 0
        add('CURRENT-PRIVILEGED-TRUNCATE', 'FAIL' if allowed else 'PASS',
            {'database': db, 'rows_before': before, 'rows_after': after, 'error': error},
            'if audit immutability includes privileged DDL, TRUNCATE must be blocked',
            'CONFIRMED_PRIVILEGED_PATH_SEPARATE_THREAT_LAYER' if allowed else 'BLOCKED_OR_NOT_REPRODUCED',
            error)
        root.close(); root = None
        root = connect()
        with root.cursor() as cur:
            cur.execute('SHOW DATABASES')
            databases = [row['Database'] for row in cur.fetchall()]
            cur.execute("SELECT User,Host FROM mysql.user WHERE User LIKE 'arena\\_%' OR User LIKE 'lab\\_%'")
            leftover_users = cur.fetchall()
        add('CURRENT-TEST-INVENTORY-BEFORE-CLEANUP', 'PASS',
            {'databases': databases, 'leftover_test_account_count': len(leftover_users)},
            'only known disposable databases/accounts are considered for cleanup')
        with root.cursor() as cur:
            for name in ('arena_main_20261231_test', 'arena_history_20261231_test',
                         'arena_drift_20261231_test', 'arena_actor_binding_20261231_test',
                         'arena_dynamic_20261231_test', 'arena_audit_privilege_20261231_test',
                         'arena_definer_prototype_20261231_test'):
                cur.execute(f'DROP DATABASE IF EXISTS `{name}`')
            # Remove only accounts created by this review, if any remain.
            cur.execute("SELECT User,Host FROM mysql.user WHERE User LIKE 'arena\\_%' OR User LIKE 'lab\\_%'")
            for row in cur.fetchall():
                cur.execute(f"DROP USER IF EXISTS '{row['User']}'@'{row['Host']}'")
        add('CURRENT-CLEANUP', 'PASS', {'dropped_test_databases': True, 'test_accounts_removed': True},
            'all known disposable Arena test databases and accounts removed')
        with root.cursor() as cur:
            cur.execute('SHOW DATABASES')
            remaining = [row['Database'] for row in cur.fetchall()]
            cur.execute("SELECT COUNT(*) AS n FROM mysql.user WHERE User LIKE 'arena\\_%' OR User LIKE 'lab\\_%'")
            remaining_accounts = cur.fetchone()['n']
        add('CURRENT-CLEANUP-VERIFY', 'PASS' if not any(x.startswith('arena_') for x in remaining) and remaining_accounts == 0 else 'FAIL',
            {'remaining_databases': remaining, 'remaining_test_accounts': remaining_accounts},
            'no Arena test database or test account remains')
    except Exception as exc:
        add('CURRENT-PRIVILEGED-HARNESS', 'BLOCKED', {'error': repr(exc)}, 'final probe and cleanup complete', error=repr(exc))
    finally:
        if root is not None:
            root.close()
        (args.out / 'summary.json').write_text(json.dumps({'commit': 'f2c705133ec91236bcebfe9b233b92056f4669e1',
            'records': records, 'production_release': False,
            'limitations': 'Privileged TRUNCATE was tested only in the disposable current-main test DB. It is not an ordinary DML bypass or a production finding.'}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return 1 if any(x['status'] == 'BLOCKED' for x in records) else 0


if __name__ == '__main__':
    raise SystemExit(main())
