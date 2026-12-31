#!/usr/bin/env python3
"""Isolated current-main review harness; derived from the prior review harness.
Writes only disposable test DBs/logs and the separate Arena handoff output.

The project checkout is never modified. All SQL and Python test data are synthetic.
Each invocation is recorded independently; no old result is imported as a new pass.
"""
from __future__ import annotations
import argparse
import json
import os
import pathlib
import shutil
import signal
import subprocess
import sys
import time
from datetime import datetime, timezone

import psutil

ROOT = pathlib.Path('/home/user/BetreuungsSystem_Arena_TestCheckout_20261231')
OUT = pathlib.Path('/home/user/BetreuungsSystem_Arena_Review_20261231/tests/current_run')
MAIN_DB = 'arena_main_20261231_test'
HISTORY_DB = 'arena_history_20261231_test'
COMMIT = 'f2c705133ec91236bcebfe9b233b92056f4669e1'
MYSQL_HOME = pathlib.Path('/home/user/.cache/review-mysql/mysql-8.4.13.1-linux-glibc2.28-x86_64-minimal')
MYSQL = str(MYSQL_HOME / 'bin/mysql')
PYTHON = '/tmp/bs-arena-venv/bin/python'
ENV = os.environ.copy()
ENV.update({
    'PATH': '/tmp/bs-arena-bin:' + ENV.get('PATH', ''),
    'LD_LIBRARY_PATH': '/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu',
    'MYSQL_HOST': '127.0.0.1', 'MYSQL_PORT': '3308', 'MYSQL_USER': 'root',
    'MYSQL_DATABASE': MAIN_DB,
    'PYTHONUNBUFFERED': '1',
    'PYTHONDONTWRITEBYTECODE': '1',
})
OUT.mkdir(parents=True, exist_ok=True)
JSONL = OUT / 'results.jsonl'
SUMMARY = OUT / 'summary.json'
RECORDS: list[dict] = []


def now() -> str:
    return datetime.now(timezone.utc).isoformat()


def available_mib() -> float:
    return psutil.virtual_memory().available / (1024 * 1024)


def mysql_rss_mib() -> float:
    values = []
    for p in psutil.process_iter(['name', 'pid']):
        try:
            if p.info['name'] == 'mysqld':
                values.append(p.memory_info().rss / (1024 * 1024))
        except (psutil.NoSuchProcess, psutil.AccessDenied):
            pass
    return max(values, default=0)


def record(identifier: str, category: str, target: str, method: str,
           expectation: str, status: str, started: float, command: list[str] | None = None,
           output: str = '', error: str = '', actual: str = '', limitations: str = '') -> None:
    item = {
        'commit': COMMIT, 'id': identifier, 'category': category, 'target': target,
        'environment': {'mysql': '8.4.13', 'python': sys.version.split()[0],
                        'host': '127.0.0.1', 'port': 3308, 'database': MAIN_DB,
                        'history_database': HISTORY_DB, 'fictional_data_only': True,
                        'available_mib_at_record': round(available_mib(), 1),
                        'mysqld_rss_mib_at_record': round(mysql_rss_mib(), 1)},
        'method': method, 'expectation': expectation, 'actual': actual,
        'status': status, 'runtime_seconds': round(time.monotonic() - started, 3),
        'recorded_at': now(), 'command': command, 'output': output[-30000:],
        'error': error[-10000:], 'limitations': limitations,
    }
    RECORDS.append(item)
    with JSONL.open('a', encoding='utf-8') as h:
        h.write(json.dumps(item, ensure_ascii=False) + '\n')
    print(f"{status} {identifier} {item['runtime_seconds']}s", flush=True)


def run(identifier: str, category: str, target: str, command: list[str], *,
        method: str = 'command exit status', expectation: str = 'exit code 0',
        database: str | None = None, input_data: str | bytes | None = None,
        timeout: int = 150, limitations: str = '', cwd: pathlib.Path = ROOT,
        env: dict | None = None, actual_on_success: str = 'command completed') -> bool:
    started = time.monotonic()
    e = ENV.copy()
    if database:
        e['MYSQL_DATABASE'] = database
    if env:
        e.update(env)
    if available_mib() < 180:
        record(identifier, category, target, method, expectation, 'BLOCKED', started,
               command, error=f'memory guard: available={available_mib():.1f} MiB', limitations=limitations)
        return False
    try:
        p = subprocess.run(command, input=input_data, text=isinstance(input_data, str),
                           capture_output=True, timeout=timeout, cwd=str(cwd), env=e)
        stdout = p.stdout or (b'' if isinstance(input_data, bytes) else '')
        stderr = p.stderr or (b'' if isinstance(input_data, bytes) else '')
        if isinstance(stdout, bytes):
            stdout = stdout.decode('utf-8', 'replace')
        if isinstance(stderr, bytes):
            stderr = stderr.decode('utf-8', 'replace')
        output = stdout + stderr
        status = 'PASS' if p.returncode == 0 else 'FAIL'
        error = '' if p.returncode == 0 else output[-10000:]
        actual = f'exit_code={p.returncode}; {actual_on_success}' if p.returncode == 0 else output[-3000:]
        record(identifier, category, target, method, expectation, status, started,
               command, output=output, error=error, actual=actual, limitations=limitations)
        return p.returncode == 0
    except subprocess.TimeoutExpired as exc:
        output = ''
        for part in (exc.stdout, exc.stderr):
            if part:
                output += part.decode('utf-8', 'replace') if isinstance(part, bytes) else part
        record(identifier, category, target, method, expectation, 'BLOCKED', started,
               command, output=output, error=f'timeout after {timeout}s', actual='timeout',
               limitations=limitations + ' Process terminated by harness timeout.')
        return False
    except Exception as exc:
        record(identifier, category, target, method, expectation, 'BLOCKED', started,
               command, error=repr(exc), actual='harness error', limitations=limitations)
        return False


def sql(statement: str, database: str | None = None, identifier: str = 'SQL-SETUP',
        timeout: int = 60) -> bool:
    target = database or 'MySQL server (database creation)'
    cmd = [MYSQL, '--no-defaults', '--default-character-set=utf8mb4', '-h127.0.0.1',
           '-P3308', '-uroot']
    if database:
        cmd.append(database)
    cmd += ['-e', statement]
    return run(identifier, 'SETUP', target, cmd, input_data=None, timeout=timeout,
               method='mysql CLI -e', expectation='SQL statement succeeds')


def apply_migration(number: int, database: str = MAIN_DB) -> bool:
    files = sorted((ROOT / 'database/migrations').glob(f'{number:03d}_*.sql'))
    if len(files) != 1:
        record(f'MIGRATION-{number:03d}', 'MIGRATION', database, 'inventory lookup',
               'exactly one migration file', 'BLOCKED', time.monotonic(), error=f'found {len(files)}')
        return False
    path = files[0]
    cmd = [MYSQL, '--no-defaults', '--default-character-set=utf8mb4', '-h127.0.0.1',
           '-P3308', '-uroot', database]
    return run(f'MIGRATION-{number:03d}', 'MIGRATION', str(path.relative_to(ROOT)), cmd,
               input_data=path.read_bytes(), timeout=180,
               method='mysql CLI stdin; fresh disposable database; no --force',
               expectation='DDL and seed data apply successfully',
               limitations='MySQL DDL implicit commits; failure leaves partial schema and requires fresh DB recreation.')


def run_test(identifier: str, relative: str, database: str = MAIN_DB, *args: str,
             timeout: int = 180, limitations: str = '') -> bool:
    path = ROOT / relative
    cmd = [PYTHON, str(path), *args]
    return run(identifier, 'PROJECT_TEST', relative, cmd, database=database, timeout=timeout,
               method='isolated Python test process against current checkout',
               expectation='all assertions/tests in file pass', limitations=limitations)


def preflight(identifier: str, deep: bool, database: str = MAIN_DB) -> bool:
    cmd = [PYTHON, str(ROOT / 'scripts/db_preflight.py'), 'check']
    if deep:
        cmd.append('--deep')
    return run(identifier, 'DIAGNOSTIC', 'scripts/db_preflight.py check' + (' --deep' if deep else ''), cmd,
               database=database, timeout=240 if deep else 90,
               method='operator preflight CLI; separate process; diagnostic result checked',
               expectation='PASS diagnostic result and exit code 0',
               limitations='Deep mode executes one orphaned-row query per registered FK; resource-limited lab only.' if deep else 'Shallow manifest/object check only; no deep FK scan.')


def label_check() -> None:
    # Byte-for-byte comparison of the original DE/EN labels around migration 015.
    before = OUT / 'labels_before_015.tsv'
    after = OUT / 'labels_after_015.tsv'
    query = "SELECT domain_code,item_code,locale,label FROM labels WHERE locale IN ('de','en') ORDER BY domain_code,item_code,locale"
    base = [MYSQL, '--no-defaults', '--default-character-set=utf8mb4', '--batch', '--skip-column-names',
            '-h127.0.0.1', '-P3308', '-uroot', MAIN_DB, '-e', query]
    started = time.monotonic()
    p1 = subprocess.run(base, capture_output=True, env=ENV)
    if p1.returncode:
        record('MIGRATION-015-LABELS', 'MIGRATION', 'labels before/after 015', 'mysql TSV snapshot',
               'snapshot succeeds', 'BLOCKED', started, base, error=p1.stderr.decode('utf-8', 'replace'))
        return
    before.write_bytes(p1.stdout)
    ok = apply_migration(15)
    p2 = subprocess.run(base, capture_output=True, env=ENV)
    if p2.returncode:
        record('MIGRATION-015-LABELS', 'MIGRATION', 'labels before/after 015', 'mysql TSV snapshot',
               'after snapshot succeeds', 'BLOCKED', started, base, error=p2.stderr.decode('utf-8', 'replace'))
        return
    after.write_bytes(p2.stdout)
    same = p1.stdout == p2.stdout
    record('MIGRATION-015-LABELS', 'MIGRATION', 'labels before/after 015', 'byte comparison of ordered mysql TSV snapshots',
           'DE/EN labels unchanged', 'PASS' if same else 'FAIL', started, base,
           output=f'before_bytes={len(p1.stdout)} after_bytes={len(p2.stdout)}',
           actual='byte-identical' if same else 'different', error='' if same else 'label diff detected')


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument('--deep-final', action='store_true', help='run one resource-limited deep check at end')
    parser.add_argument('--skip-db', action='store_true', help='offline tests only; not used for SQL evidence')
    args = parser.parse_args()
    JSONL.write_text('', encoding='utf-8')
    started_all = time.monotonic()
    print(f'START {now()} commit={COMMIT} available_mib={available_mib():.1f}', flush=True)
    if not args.skip_db:
        # Fresh databases are explicitly disposable and named *_test.
        setup = f'DROP DATABASE IF EXISTS `{MAIN_DB}`; DROP DATABASE IF EXISTS `{HISTORY_DB}`; CREATE DATABASE `{MAIN_DB}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; CREATE DATABASE `{HISTORY_DB}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;'
        if not sql(setup, database=None, identifier='SETUP-FRESH-DATABASES'):
            return 2
        # Independent history DB avoids the known global-counter coupling.
        for n in (1, 2, 3):
            if not apply_migration(n, HISTORY_DB):
                return 2
        run_test('TEST-HISTORY-FRESH', 'tests/mysql/test_history.py', HISTORY_DB,
                 limitations='Fresh history DB; does not prove independence after other tests in the same DB.')
        for n in range(1, 15):
            if not apply_migration(n):
                return 2
        # label_check snapshots DE/EN labels, applies 015, and compares again.
        label_check()
        native = ['test_finance.py', 'test_contacts_regions.py', 'test_institutions.py',
                  'test_guardianship_modules.py', 'test_pdf_forms.py', 'test_administration_tax.py',
                  'test_ba_manifest.py', 'test_reusable_facts.py', 'test_profile_intake.py',
                  'test_privacy_transfer.py', 'test_qr_references.py', 'test_locales.py']
        for filename in native:
            run_test('TEST-' + filename[:-3].upper(), 'tests/mysql/' + filename)
        run_test('TEST-PRACTICE-SEED-UPGRADE', 'tests/mysql/test_practice.py', MAIN_DB, '--seed-upgrade')
        for n in range(16, 24):
            if not apply_migration(n):
                return 2
        run_test('TEST-PRACTICE', 'tests/mysql/test_practice.py')
        if not apply_migration(24):
            return 2
        run_test('TEST-SELF-CHECK', 'tests/mysql/test_self_check.py', timeout=240)
        preflight('PREFLIGHT-SHALLOW-024', False)
        run_test('TEST-LEGAL-PARSER-OFFLINE', 'tests/test_legal_xml.py')
        if not apply_migration(25):
            return 2
        run_test('TEST-LEGAL-XML-DB', 'tests/mysql/test_legal_xml.py')
        preflight('PREFLIGHT-SHALLOW-025', False)
        run_test('TEST-LEGAL-SNAPSHOTS-OFFLINE', 'tests/mysql/test_legal_snapshots.py', MAIN_DB,
                 '--log', str(OUT / 'official-offline.jsonl'), timeout=240,
                 limitations='Seven archived official ZIPs replayed offline; not a live network import or legal approval.')
        if not apply_migration(26):
            return 2
        run_test('TEST-SIGNATURE-RELEASE', 'tests/mysql/test_signature_release.py', timeout=240,
                 limitations='Synthetic roles/assets/PDF hashes; no real signature, identity provider, Vault, bank or submission.')
        preflight('PREFLIGHT-SHALLOW-026', False)
        if not apply_migration(27):
            return 2
        run_test('TEST-REVIEW-AUDIT', 'tests/mysql/test_review_audit.py')
        preflight('PREFLIGHT-SHALLOW-027', False)
        if args.deep_final:
            preflight('PREFLIGHT-DEEP-027', True)
    # Offline regressions and independent lab unit tests.
    run_test('TEST-REVIEW-REGRESSIONS-OFFLINE', 'tests/test_review_regressions.py')
    run_test('TEST-SGB-CATALOG-OFFLINE', 'tests/test_sgb_source_catalog.py')
    lab_root = ROOT / 'lab/arena_security_20261231'
    lab_cmd = [PYTHON, '-m', 'unittest', 'discover', '-s', 'tests', '-t', '.', '-v']
    run('TEST-SECURITY-LAB-UNIT-OFFLINE', 'LAB_TEST', 'lab/arena_security_20261231/tests', lab_cmd,
        method='unittest discovery with repository lab source; no SQL/network/hardware',
        expectation='all lab unit tests pass', timeout=180, cwd=lab_root,
        env={'PYTHONPATH': 'src:.'},
        limitations='In-memory simulations only; not SQL integration, physical hardware, API or production acceptance.')
    counts = {s: sum(1 for r in RECORDS if r['status'] == s) for s in ('PASS', 'FAIL', 'BLOCKED', 'NOT_RUN')}
    summary = {'commit': COMMIT, 'started_at': now(), 'runtime_seconds': round(time.monotonic() - started_all, 3),
               'counts': counts, 'records': RECORDS,
               'persistent_test_databases': [MAIN_DB, HISTORY_DB],
               'deleted_test_databases': [], 'stopped_instances': [],
               'production_release': False,
               'limitations': 'Isolated local MySQL and synthetic data only; no production, real hardware, network or legal acceptance.'}
    SUMMARY.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding='utf-8')
    print('SUMMARY ' + json.dumps(counts), flush=True)
    return 0 if counts['FAIL'] == 0 and counts['BLOCKED'] == 0 else 1


if __name__ == '__main__':
    raise SystemExit(main())
