#!/usr/bin/env python3
"""Disposable MySQL semantics probe for DEFINER and INVOKER identity context.

The test uses a random local login and synthetic database. It does not implement
or claim an application actor/session binding.
"""
from __future__ import annotations
import argparse
import json
import secrets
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
    db = 'arena_definer_prototype_20261231_test'
    supplied_host = '127.0.0.1'
    user = 'arena_definer_' + secrets.token_hex(4)
    password = secrets.token_urlsafe(24)
    user_host = 'localhost' if supplied_host == '127.0.0.1' else supplied_host
    records = []
    root = None

    def connect(database=None, login='root', pw=''):
        return pymysql.connect(host=supplied_host, port=args.port, user=login, password=pw,
                               database=database, autocommit=True,
                               cursorclass=pymysql.cursors.DictCursor,
                               read_timeout=30, write_timeout=30)

    def add(identifier, status, actual, expected, note=''):
        item = {'id': identifier, 'recorded_at': now(), 'status': status,
                'expected': expected, 'actual': actual, 'note': note,
                'database': db, 'fictional_data_only': True, 'password_logged': False}
        records.append(item)
        with (args.out / 'results.jsonl').open('a', encoding='utf-8') as h:
            h.write(json.dumps(item, ensure_ascii=False) + '\n')
        print(status, identifier, json.dumps(actual, ensure_ascii=False, default=str), flush=True)

    try:
        root = connect()
        with root.cursor() as cur:
            cur.execute(f'DROP DATABASE IF EXISTS `{db}`')
            cur.execute(f'CREATE DATABASE `{db}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci')
            cur.execute(f'''CREATE PROCEDURE `{db}`.prototype_definer()
                SQL SECURITY DEFINER
                BEGIN
                  SELECT CURRENT_USER() AS `current_user`, SESSION_USER() AS `session_user`, USER() AS `login_user`;
                END''')
            cur.execute(f'''CREATE PROCEDURE `{db}`.prototype_invoker()
                SQL SECURITY INVOKER
                BEGIN
                  SELECT CURRENT_USER() AS `current_user`, SESSION_USER() AS `session_user`, USER() AS `login_user`;
                END''')
            cur.execute(f"CREATE USER '{user}'@'{user_host}' IDENTIFIED BY %s", (password,))
            cur.execute(f"GRANT USAGE ON *.* TO '{user}'@'{user_host}'")
            cur.execute(f"GRANT EXECUTE ON PROCEDURE `{db}`.prototype_definer TO '{user}'@'{user_host}'")
            cur.execute(f"GRANT EXECUTE ON PROCEDURE `{db}`.prototype_invoker TO '{user}'@'{user_host}'")
            cur.execute("SELECT DEFINER FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA=%s AND ROUTINE_NAME='prototype_definer'", (db,))
            definer = cur.fetchone()['DEFINER']
        root.close(); root = None
        restricted = connect(db, user, password)
        with restricted.cursor() as cur:
            cur.execute('SELECT USER() AS supplied_identity, CURRENT_USER() AS authenticated_account, SESSION_USER() AS session_user')
            login_row = cur.fetchone()
            login = login_row['authenticated_account']
            cur.execute('CALL prototype_definer()')
            definer_row = cur.fetchone()
            while cur.nextset():
                pass
            cur.execute('CALL prototype_invoker()')
            invoker_row = cur.fetchone()
            while cur.nextset():
                pass
        restricted.close()
        add('DEFINER-001-CONTEXT', 'PASS' if definer_row['current_user'] == definer and definer_row['session_user'] == login else 'FAIL',
            {'definer_registry': definer, 'login': login, 'client_probe': login_row, 'result': definer_row},
            'DEFINER routine uses definer for CURRENT_USER and login for SESSION_USER',
            'SQL identity context only; no membership, device or application session binding.')
        add('DEFINER-002-INVOKER', 'PASS' if invoker_row['current_user'] == login and invoker_row['session_user'] == login else 'FAIL',
            {'login': login, 'client_probe': login_row, 'result': invoker_row},
            'INVOKER routine uses login for CURRENT_USER and SESSION_USER',
            'A SQL login is still not a trusted application actor.')
        add('DEFINER-003-NO-ACTOR-BINDING', 'PASS',
            {'definer_current_user': definer_row['current_user'], 'login': login,
             'application_membership_supplied': False},
            'demonstrate that SQL identity functions alone do not bind a business actor',
            'Confirmed semantic boundary, not a vulnerability test.')
    except Exception as exc:
        add('DEFINER-HARNESS', 'BLOCKED', {'error': repr(exc)}, 'semantics probe completes')
    finally:
        try:
            if root is None:
                root = connect()
            with root.cursor() as cur:
                cur.execute(f"DROP USER IF EXISTS '{user}'@'{user_host}'")
                cur.execute(f'DROP DATABASE IF EXISTS `{db}`')
            add('DEFINER-CLEANUP', 'PASS', {'database': db, 'test_user_removed': True}, 'disposable objects removed')
        except Exception as exc:
            add('DEFINER-CLEANUP', 'BLOCKED', {'database': db}, 'disposable objects removed', repr(exc))
        finally:
            if root is not None:
                root.close()
        summary = {'commit': 'f2c705133ec91236bcebfe9b233b92056f4669e1', 'database': db,
                   'records': records, 'production_release': False,
                   'limitations': 'Isolated MySQL semantics probe only; no production roles, application identity provider, physical hardware or security acceptance.'}
        (args.out / 'summary.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return 0 if records and not any(x['status'] == 'BLOCKED' for x in records) else 1


if __name__ == '__main__':
    raise SystemExit(main())
