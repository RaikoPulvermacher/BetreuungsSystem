#!/usr/bin/env python3
"""Run the previously memory-blocked PR #2/#3 checks in one disposable DB."""
from __future__ import annotations

import json
import os
import subprocess
import time
from datetime import datetime, timezone
from pathlib import Path

import psutil

LAB = Path("/home/user/BetreuungsSystem_Sicherheitslabor_20261231")
ROOT = Path("/tmp/bs-review-combined")
RESULTS = LAB / "results"
DB = "lab_pr_remaining_test"
MYSQL = "/home/user/.cache/review-mysql/mysql-8.4.13.1-linux-glibc2.28-x86_64-minimal/bin/mysql"
TEST_PYTHON = "/tmp/bs-review-venv/bin/python"
ENV = os.environ.copy()
ENV.update({
    "PATH": "/tmp/bs-full-bin:" + ENV.get("PATH", ""),
    "LD_LIBRARY_PATH": "/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu",
    "MYSQL_HOST": "127.0.0.1", "MYSQL_PORT": "3308", "MYSQL_USER": "root",
    "MYSQL_DATABASE": DB,
})
records: list[dict] = []


def run(name: str, command: list[str], *, input_bytes: bytes | None = None,
        timeout: int = 180, database: bool = False) -> bool:
    if psutil.virtual_memory().available < 200 * 1024 * 1024:
        record(name, "BLOCKED", 0, 0, "memory guard")
        return False
    env = ENV.copy()
    if not database:
        env.pop("MYSQL_DATABASE", None)
    started = time.monotonic()
    try:
        completed = subprocess.run(command, input=input_bytes, stdout=subprocess.PIPE,
                                   stderr=subprocess.STDOUT, env=env, cwd=ROOT,
                                   timeout=timeout)
        rc = completed.returncode
        output = completed.stdout
    except subprocess.TimeoutExpired as exc:
        rc = 124
        output = (exc.stdout or b"") + b"\nTIMEOUT"
    duration = time.monotonic() - started
    status = "PASS" if rc == 0 else ("TIMEOUT" if rc == 124 else "FAIL")
    record(name, status, rc, duration, output[-12000:].decode("utf-8", "replace"))
    return rc == 0


def record(name: str, status: str, rc: int, duration: float, output: str) -> None:
    item = {"id": name, "status": status, "returncode": rc,
            "duration_seconds": round(duration, 3),
            "recorded_at": datetime.now(timezone.utc).isoformat(), "output_tail": output}
    records.append(item)
    with (RESULTS / "remaining_regression_results.jsonl").open("a", encoding="utf-8") as handle:
        handle.write(json.dumps(item, ensure_ascii=False) + "\n")


def sql(statement: str) -> bool:
    return run("SQL SETUP", [MYSQL, "--no-defaults", "-h127.0.0.1", "-P3308", "-uroot",
                            "-e", statement], timeout=90)


def main() -> int:
    (RESULTS / "remaining_regression_results.jsonl").write_text("", encoding="utf-8")
    (RESULTS / "remaining_regressions.log").write_text("", encoding="utf-8")
    if not sql(f"DROP DATABASE IF EXISTS `{DB}`; CREATE DATABASE `{DB}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"):
        return 2
    try:
        for number in range(1, 28):
            files = sorted((ROOT / "database/migrations").glob(f"{number:03d}_*.sql"))
            if len(files) != 1:
                record(f"MIGRATION-{number:03d}", "BLOCKED", 0, 0, f"files={files}")
                return 2
            if not run(f"MIGRATION-{number:03d}",
                       [MYSQL, "--no-defaults", "--default-character-set=utf8mb4",
                        "-h127.0.0.1", "-P3308", "-uroot", DB],
                       input_bytes=files[0].read_bytes(), timeout=180, database=True):
                return 1
        tests = [
            ("TEST-SIGNATURE-RELEASE", "tests/mysql/test_signature_release.py"),
            ("TEST-REVIEW-AUDIT-PR2", "tests/mysql/test_review_audit.py"),
            ("TEST-REVIEW-REGRESSIONS-OFFLINE", "tests/test_review_regressions.py"),
            ("TEST-SGB-CATALOG-OFFLINE-PR3", "tests/test_sgb_source_catalog.py"),
        ]
        for name, relative in tests:
            run(name, [TEST_PYTHON, str(ROOT / relative)], timeout=240, database=True)
    finally:
        sql(f"DROP DATABASE IF EXISTS `{DB}`")
    counts = {status: sum(item["status"] == status for item in records)
              for status in sorted({item["status"] for item in records})}
    summary = {"database": DB, "records": records, "counts": counts,
               "scope": "remaining PR #2/#3 checks only; prior 47 PASS and exclusions remain separate",
               "production_release": False}
    (RESULTS / "remaining_regression_summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"counts": counts, "records": [{k: v for k, v in item.items() if k != "output_tail"}
                                                    for item in records]}, ensure_ascii=False, indent=2))
    return 0 if counts.get("FAIL", 0) == 0 and counts.get("TIMEOUT", 0) == 0 and counts.get("BLOCKED", 0) == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
