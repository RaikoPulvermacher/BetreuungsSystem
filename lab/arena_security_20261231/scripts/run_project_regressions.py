#!/usr/bin/env python3
"""Resource-limited, isolated PR #2/#3 regression harness.

Only disposable databases named lab_*_test are dropped. No repository file is
changed. Deep preflight and network snapshot tests are deliberately not run here;
their status is recorded separately in the report.
"""
from __future__ import annotations

import json
import os
import pathlib
import signal
import subprocess
import sys
import time
from datetime import datetime, timezone

import psutil

LAB = pathlib.Path("/home/user/BetreuungsSystem_Sicherheitslabor_20261231")
ROOT = pathlib.Path("/tmp/bs-review-combined")
RESULTS = LAB / "results"
RESULTS.mkdir(parents=True, exist_ok=True)
LOG = RESULTS / "project_regressions.log"
JSONL = RESULTS / "project_regression_results.jsonl"
SUMMARY = RESULTS / "project_regression_summary.json"
MYSQL = "/home/user/.cache/review-mysql/mysql-8.4.13.1-linux-glibc2.28-x86_64-minimal/bin/mysql"
TEST_PYTHON = "/tmp/bs-review-venv/bin/python"
DB = "lab_combined_20261231_test"
HISTORY_DB = "lab_history_20261231_test"
ENV = os.environ.copy()
ENV.update({
    "PATH": "/tmp/bs-full-bin:" + ENV.get("PATH", ""),
    "LD_LIBRARY_PATH": "/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu",
    "MYSQL_HOST": "127.0.0.1", "MYSQL_PORT": "3308", "MYSQL_USER": "root",
})
RECORDS: list[dict] = []


def log(message: str) -> None:
    line = f"{datetime.now(timezone.utc).isoformat()} {message}"
    print(line, flush=True)
    with LOG.open("a", encoding="utf-8") as handle:
        handle.write(line + "\n")


def memory_ok() -> tuple[bool, str]:
    available = psutil.virtual_memory().available / (1024 * 1024)
    mysql_rss = 0.0
    for process in psutil.process_iter(["name", "pid"]):
        try:
            if process.info["name"] == "mysqld":
                mysql_rss = max(mysql_rss, process.memory_info().rss / (1024 * 1024))
        except (psutil.NoSuchProcess, psutil.AccessDenied):
            pass
    # Stop before the previously observed memory exhaustion; this is a lab guard,
    # not a performance guarantee.
    return available >= 250, f"available_mib={available:.1f},mysqld_rss_mib={mysql_rss:.1f}"


def run_command(name: str, command: list[str], *, database: str | None = None,
                input_text: str | None = None, timeout: int = 120,
                category: str = "TEST") -> bool:
    if not memory_ok()[0]:
        record(name, "BLOCKED", 0, timeout, category, "memory guard")
        return False
    env = ENV.copy()
    if database:
        env["MYSQL_DATABASE"] = database
    started = time.monotonic()
    process = subprocess.Popen(command, stdin=subprocess.PIPE if input_text is not None else subprocess.DEVNULL,
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                               text=True, env=env, start_new_session=True, cwd=str(ROOT))
    timed_out = False
    try:
        output, _ = process.communicate(input=input_text, timeout=timeout)
    except subprocess.TimeoutExpired:
        timed_out = True
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        output, _ = process.communicate()
    duration = time.monotonic() - started
    rc = process.returncode if not timed_out else 124
    status = "PASS" if rc == 0 else ("TIMEOUT" if timed_out else "FAIL")
    record(name, status, rc, duration, category, output[-12000:])
    log(f"{status} {name} rc={rc} duration={duration:.2f}s")
    return rc == 0


def record(name: str, status: str, rc: int, duration: float,
           category: str, output: str) -> None:
    item = {
        "id": name, "category": category, "status": status, "returncode": rc,
        "duration_seconds": round(duration, 3),
        "recorded_at": datetime.now(timezone.utc).isoformat(),
        "output_tail": output,
    }
    RECORDS.append(item)
    with JSONL.open("a", encoding="utf-8") as handle:
        handle.write(json.dumps(item, ensure_ascii=False) + "\n")


def sql(statement: str, *, timeout: int = 60) -> bool:
    return run_command(f"SQL {statement.split()[0]}", [MYSQL, "--no-defaults", "-h127.0.0.1",
                "-P3308", "-uroot", "-e", statement], timeout=timeout, category="SETUP")


def apply_migration(number: int, database: str) -> bool:
    files = sorted((ROOT / "database/migrations").glob(f"{number:03d}_*.sql"))
    if len(files) != 1:
        record(f"MIGRATION-{number:03d}", "BLOCKED", 0, 0, "MIGRATION", f"files={files}")
        return False
    name = f"MIGRATION-{number:03d}"
    ok = run_command(name, [MYSQL, "--no-defaults", "--default-character-set=utf8mb4",
                            "-h127.0.0.1", "-P3308", "-uroot", database],
                     input_text=files[0].read_text(encoding="utf-8"), timeout=90,
                     category="MIGRATION")
    return ok


def run_test(name: str, relative: str, database: str, *args: str) -> bool:
    return run_command(name, [TEST_PYTHON, str(ROOT / relative), *args], database=database,
                       timeout=150, category="PROJECT_TEST")


def main() -> int:
    LOG.write_text("", encoding="utf-8")
    JSONL.write_text("", encoding="utf-8")
    log(f"start root={ROOT} db={DB} history_db={HISTORY_DB}")
    if not sql(f"DROP DATABASE IF EXISTS {DB}; DROP DATABASE IF EXISTS {HISTORY_DB}; "
               f"CREATE DATABASE {DB} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; "
               f"CREATE DATABASE {HISTORY_DB} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"):
        log("database setup failed; stopping")
        return 2
    # Fresh history database avoids global-counter interactions.
    for number in (1, 2, 3):
        if not apply_migration(number, HISTORY_DB):
            return 2
    run_test("TEST-HISTORY", "tests/mysql/test_history.py", HISTORY_DB)
    for number in range(1, 16):
        if not apply_migration(number, DB):
            return 2
    native = [
        "test_finance.py", "test_contacts_regions.py", "test_institutions.py",
        "test_guardianship_modules.py", "test_pdf_forms.py", "test_administration_tax.py",
        "test_ba_manifest.py", "test_reusable_facts.py", "test_profile_intake.py",
        "test_privacy_transfer.py", "test_qr_references.py", "test_locales.py",
    ]
    for filename in native:
        run_test(f"TEST-{filename[:-3].upper()}", f"tests/mysql/{filename}", DB)
    run_test("TEST-PRACTICE-SEED", "tests/mysql/test_practice.py", DB, "--seed-upgrade")
    for number in range(16, 24):
        if not apply_migration(number, DB):
            return 2
    run_test("TEST-PRACTICE", "tests/mysql/test_practice.py", DB)
    if apply_migration(24, DB):
        run_test("TEST-SELF-CHECK", "tests/mysql/test_self_check.py", DB)
    if apply_migration(25, DB):
        run_test("TEST-LEGAL-XML-OFFLINE", "tests/test_legal_xml.py", DB)
        run_test("TEST-LEGAL-XML-DB", "tests/mysql/test_legal_xml.py", DB)
        record("TEST-LEGAL-SNAPSHOTS", "NOT_RUN", 0, 0, "PROJECT_TEST",
               "Network/official snapshot test excluded from this resource-limited run; no pass claimed.")
    if apply_migration(26, DB):
        run_test("TEST-SIGNATURE-RELEASE", "tests/mysql/test_signature_release.py", DB)
    if apply_migration(27, DB):
        run_test("TEST-REVIEW-AUDIT-PR2", "tests/mysql/test_review_audit.py", DB)
    run_test("TEST-REVIEW-REGRESSIONS-OFFLINE", "tests/test_review_regressions.py", DB)
    run_test("TEST-SGB-CATALOG-OFFLINE-PR3", "tests/test_sgb_source_catalog.py", DB)
    counts = {status: sum(1 for item in RECORDS if item["status"] == status)
              for status in sorted({item["status"] for item in RECORDS})}
    summary = {"started_by": "isolated lab harness", "database": DB,
               "history_database": HISTORY_DB, "records": RECORDS, "counts": counts,
               "deep_preflight": "not_run_resource_limit",
               "legal_snapshots": "not_run_network_and_resource_limit",
               "production_release": False}
    SUMMARY.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    log(f"finished counts={counts}")
    return 0 if counts.get("FAIL", 0) == 0 and counts.get("TIMEOUT", 0) == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
