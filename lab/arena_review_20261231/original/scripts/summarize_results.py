#!/usr/bin/env python3
"""Build an auditable run register and test matrix without adding overlapping runs."""
from __future__ import annotations
import csv
import json
from collections import Counter
from pathlib import Path

ROOT = Path('/home/user/BetreuungsSystem_Arena_Review_20261231')
COMMIT = 'f2c705133ec91236bcebfe9b233b92056f4669e1'

# The raw result directories are evidence, not automatically final test results.
# Keep the old runs for auditability, but label them so they cannot be mistaken
# for additional passing current-main runs.
RUN_CLASSES = {
    'actor_binding': ('current_final', 'Final offline in-memory actor/session run; not SQL integration.'),
    'actor_binding_sandbox_path': ('previous_path_run', 'Earlier path-specific offline run; retained for audit, not an additional final run.'),
    'audit_privilege': ('current_final', 'Final isolated MySQL least-privilege run.'),
    'definer_identity': ('current_final', 'Final isolated DEFINER/INVOKER semantics run.'),
    'definer_identity_host_mismatch': ('harness_attempt', 'Earlier harness host-comparison failure; not a project result.'),
    'definer_identity_initial': ('harness_attempt', 'Earlier SQL-alias harness failure; not a project result.'),
    'hardware_chain': ('current_final', 'Final offline in-memory hardware-release simulation; physical hardware NOT_RUN.'),
    'hardware_chain_sandbox_path': ('previous_path_run', 'Earlier path-specific offline run; retained for audit, not an additional final run.'),
    'privileged_cleanup': ('current_final_security_probe', 'Final destructive disposable-DB probe; security FAIL is a finding, not a passing test.'),
    'schema_drift': ('current_final', 'Final reversible schema-drift run.'),
    'schema_drift_initial': ('harness_attempt', 'Earlier drift harness attempt with trigger/detection errors; not a project result.'),
    'schema_drift_pre_table': ('intermediate_run', 'Intermediate drift run before the final table case; not an additional final run.'),
    'sql_actor_binding': ('current_final_security_probe', 'Final isolated SQL actor probe; security FAIL is a finding, not a harness error.'),
    'sql_concurrency': ('current_final', 'Final limited concurrency smoke run.'),
    'sql_dynamic_core': ('current_final', 'Final bounded full-schema dynamic smoke run.'),
    'sql_dynamic_core_initial': ('harness_attempt', 'Earlier dynamic-harness privilege error; not a project result.'),
}


def counts(rows):
    c = Counter(row.get('status', 'UNKNOWN') for row in rows)
    return {k: c.get(k, 0) for k in ('PASS', 'FAIL', 'BLOCKED', 'NOT_RUN')}


def read_jsonl(path):
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text(encoding='utf-8').splitlines() if line.strip()]


def main():
    runs = []
    current = ROOT / 'tests/current_run'
    summary_path = current / 'summary.json'
    if summary_path.exists():
        summary = json.loads(summary_path.read_text(encoding='utf-8'))
        runs.append({'run_id': 'CURRENT-MAIN-DEEP-FINAL', 'path': 'tests/current_run',
                     'run_class': 'current_final', 'final_evidence': True,
                     'counts': summary['counts'], 'record_count': len(summary.get('records', [])),
                     'interpretation': 'Isolated current-main harness; not a security or production acceptance.'})
    for directory in sorted((ROOT / 'results/prototypes').iterdir()):
        if not directory.is_dir():
            continue
        rows = read_jsonl(directory / 'results.jsonl')
        if not rows:
            continue
        run_class, interpretation = RUN_CLASSES.get(
            directory.name, ('unclassified', 'Review this run before using it as final evidence.'))
        runs.append({'run_id': directory.name, 'path': str(directory.relative_to(ROOT)),
                     'run_class': run_class, 'final_evidence': run_class.startswith('current_final'),
                     'counts': counts(rows), 'record_count': len(rows),
                     'interpretation': interpretation + ' Overlapping runs are not added.'})
    # Historical probe is retained as its own evidence set.
    historical = ROOT / 'test_history/previous_review/tests/current_run/security_probe_results.json'
    if historical.exists():
        data = json.loads(historical.read_text(encoding='utf-8'))
        rows = data.get('records', [])
        runs.append({'run_id': 'HISTORICAL-CURRENT-COMMIT-SECURITY-PROBE', 'path': str(historical.relative_to(ROOT)),
                     'run_class': 'historical', 'final_evidence': False,
                     'counts': counts(rows), 'record_count': len(rows),
                     'interpretation': 'Previous isolated DB on same commit; not a new run and not added to current results.'})
    register = {'commit': COMMIT, 'aggregation': 'SEPARATE_RUNS_DO_NOT_ADD',
                'final_run_ids': [r['run_id'] for r in runs if r.get('final_evidence')],
                'non_final_run_ids': [r['run_id'] for r in runs if not r.get('final_evidence')],
                'runs': runs}
    (ROOT / 'results/run_register.json').write_text(json.dumps(register, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')

    matrix = [
        ('CURRENT-MAIN-DEEP-FINAL', 'current-main harness', 'PASS', 'tests/current_run/summary.json', '61 isolated records; 0 FAIL/BLOCKED/NOT_RUN in this harness', 'DB-04/06/07; phases 2B/8'),
        ('MIGRATIONS-001-027', 'current-main migrations', 'PASS', 'tests/current_run/results.jsonl; results/prototypes/schema_drift/results.jsonl', '27/27 in the final drift run; separate runs not added', 'DB-04/DB-10'),
        ('PREFLIGHT-SHALLOW-026', 'current-main preflight', 'PASS', 'tests/current_run/results.jsonl', 'Historical BLOCKED entry remains historical; this run passed', 'DB-07'),
        ('PREFLIGHT-DEEP-027', 'current-main deep preflight', 'PASS', 'tests/current_run/results.jsonl', 'Resource-limited isolated scan; not full semantic verification', 'DB-07'),
        ('STATIC-TRIGGER-ANALYSIS', 'offline trigger metadata analysis', 'PASS', 'analysis/integrity/trigger_analysis.json', '846 triggers; heuristic candidates are not a vulnerability list', 'DB-07'),
        ('BASELINE-HTML-STATIC', 'seven static HTML checks', 'PASS', 'analysis/security/baseline_html_review.json', '7/7 static evidence checks; runtime tests NOT_RUN', 'F4/F18; phase 5/6'),
        ('DRIFT-FINAL', 'reversible schema drift prototype', 'PASS', 'results/prototypes/schema_drift/results.jsonl', '58/58 records; table, column, trigger, view, procedure, index, constraint and cleanup', 'DB-07'),
        ('ACTOR-PROTO-OFFLINE', 'actor/session in-memory prototype', 'PASS', 'results/prototypes/actor_binding/results.jsonl', '4/4; not SQL integration', 'DB-06; R-01'),
        ('HW-CHAIN-OFFLINE', 'hardware write-release simulation', 'PASS', 'results/prototypes/hardware_chain/results.jsonl', '9/9; physical hardware NOT_RUN', 'DB-04/DB-06; R-01/F16'),
        ('AUDIT-PRIVILEGE-PROTO', 'least-privilege audit writer prototype', 'PASS', 'results/prototypes/audit_privilege/results.jsonl', '6/6; isolated MySQL role prototype', 'DB-06/DB-07; requirement 16'),
        ('DEFINER-IDENTITY-PROTO', 'DEFINER/INVOKER semantics prototype', 'PASS', 'results/prototypes/definer_identity/results.jsonl', '4/4; semantics only, no application actor binding', 'DB-06; requirement 16'),
        ('SQL-CONCURRENCY-SMOKE', 'transaction/concurrency smoke', 'PASS', 'results/prototypes/sql_concurrency/results.jsonl', '3/3; limited four-client scenarios', 'DB-04/DB-07; requirement 11'),
        ('SQL-ACTOR-BINDING-PROBE', 'isolated SQL actor binding probe', 'FAIL', 'results/prototypes/sql_actor_binding/results.jsonl', 'Confirmed isolated actor-binding gap; no remote exploit claim', 'DB-06; LAB-20261231-001; requirement 16'),
        ('DYNAMIC-CORE-SMOKE', 'bounded full-schema core smoke', 'PASS', 'results/prototypes/sql_dynamic_core/results.jsonl', '32/32; 40 applications/4 workers; not full load', 'DB-04/DB-07; requirement 28'),
        ('DYNAMIC-STATUS-EVENTS-DML', 'status_events DML observation', 'PASS', 'results/prototypes/sql_dynamic_core/results.jsonl', 'UPDATE/DELETE observed allowed; immutability decision remains open', 'DB-07; architecture decision'),
        ('DYNAMIC-CHANGES-IMMUTABILITY', 'confirmed history DML control', 'PASS', 'results/prototypes/sql_dynamic_core/results.jsonl', 'UPDATE/DELETE blocked with 1644 IMMUTABLE_HISTORY', 'DB-07'),
        ('CURRENT-PRIVILEGED-TRUNCATE', 'privileged audit DDL probe', 'FAIL', 'results/prototypes/privileged_cleanup/results.jsonl', 'Disposable current-main DB: 44 -> 0 rows; separate privileged threat layer', 'DB-07; LAB-20261231-003'),
        ('HISTORICAL-ORDINARY-AUDIT-DML', 'ordinary audit DML control', 'PASS', 'test_history/previous_review/tests/current_run/security_probe_results.json', 'Historical same-commit isolated probe; UPDATE/DELETE blocked with 1644', 'DB-07'),
        ('BROWSER-RENDERER-CRYPTO', 'browser/PDF/XSS/crypto runtime tests', 'NOT_RUN', 'analysis/security/BASELINE_HTML_REVIEW.md', 'No browser/renderer/crypto acceptance', 'F4/F18; phases 5/6/8'),
        ('PHYSICAL-HARDWARE', 'physical token/non-exportability/tamper tests', 'NOT_RUN', 'prototypes/hardware_chain_simulation.py', 'In-memory simulation only', 'DB-06; R-01/F16/SEC-19–22'),
        ('FULL-LOAD-SOAK', 'realistic full-core load/soak/failover', 'NOT_RUN', 'results/test_matrix.csv', 'Only bounded smoke tests; no production benchmark', 'DB-07; requirement 28/phase 8'),
        ('PRODUCTION-ROLES-DEPLOYMENT', 'production roles/deployment/network', 'NOT_RUN', 'analysis/live_objects/', 'No production rights or deployment acceptance', 'S1/F18; phases 3–4/8'),
        ('CRASH-POWER-ENCRYPTED-RECOVERY', 'crash/power/encrypted backup recovery', 'NOT_RUN', 'test_history/historical_lab/results/recovery_results.json', 'Historical plain-text simulation is not this test', 'DB-07; SEC-19–22/phase 8'),
        ('LIVE-LEGAL-NETWORK', 'live external legal-source retrieval', 'NOT_RUN', 'tests/current_run/official-offline.jsonl', 'Offline snapshots passed; live network import not run', 'DB-10/DB-11'),
        ('ALL-846-TRIGGERS-SEMANTIC', 'full semantic verification of all triggers', 'NOT_RUN', 'analysis/integrity/trigger_analysis.md', 'Static heuristic only; no complete semantic proof', 'DB-07'),
    ]
    with (ROOT / 'results/test_matrix.csv').open('w', encoding='utf-8', newline='') as h:
        writer = csv.writer(h)
        writer.writerow(['id', 'category', 'status', 'evidence', 'scope_or_limitation', 'roadmap'])
        writer.writerows(matrix)
    open_items = [row for row in matrix if row[2] in ('NOT_RUN', 'FAIL')]
    (ROOT / 'results/open_items.json').write_text(json.dumps({'commit': COMMIT,
        'items': [{'id': x[0], 'status': x[2], 'category': x[1], 'evidence': x[3],
                   'scope_or_limitation': x[4], 'roadmap': x[5]} for x in open_items]}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({'runs': len(runs), 'matrix_rows': len(matrix), 'open_items': len(open_items)}, ensure_ascii=False), flush=True)


if __name__ == '__main__':
    main()
