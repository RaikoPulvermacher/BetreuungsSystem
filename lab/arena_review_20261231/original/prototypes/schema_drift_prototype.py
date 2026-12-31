#!/usr/bin/env python3
"""Reversible schema-drift prototype on a disposable MySQL database.

No repository file is changed. All DDL is applied only to arena_drift_*_test.
The script records actual results and attempts exact cleanup in finally.
"""
from __future__ import annotations
import argparse
import json
import os
import subprocess
import time
from datetime import datetime, timezone
from pathlib import Path

import pymysql


def now():
    return datetime.now(timezone.utc).isoformat()


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--repo", type=Path, required=True)
    p.add_argument("--out", type=Path, required=True)
    p.add_argument("--mysql", required=True)
    p.add_argument("--port", type=int, default=3308)
    args = p.parse_args()
    db = "arena_drift_20261231_test"
    out = args.out
    out.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env["LD_LIBRARY_PATH"] = "/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu"
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    records = []
    root = None

    def connect(database=None):
        return pymysql.connect(host="127.0.0.1", port=args.port, user="root", password="",
                               database=database, autocommit=True,
                               cursorclass=pymysql.cursors.DictCursor,
                               read_timeout=90, write_timeout=90)

    def record(identifier, status, actual, expected, error=None):
        item = {"id": identifier, "recorded_at": now(), "status": status,
                "expected": expected, "actual": actual, "error": error,
                "database": db, "fictional_data_only": True}
        records.append(item)
        (out / "results.jsonl").open("a", encoding="utf-8").write(json.dumps(item, ensure_ascii=False) + "\n")
        print(status, identifier, json.dumps(actual, ensure_ascii=False, default=str), flush=True)

    def self_check(identifier):
        started = time.monotonic()
        try:
            conn = connect(db)
            try:
                with conn.cursor() as cur:
                    cur.execute("CALL db_self_check(FALSE)")
                    sets = []
                    while True:
                        rows = cur.fetchall()
                        sets.append(rows)
                        if not cur.nextset():
                            break
            finally:
                conn.close()
            summary = None
            for rows in reversed(sets):
                if rows and "integrity_status" in rows[0]:
                    summary = rows[0]
                    break
            if summary is None:
                record(identifier, "BLOCKED", {"result_sets": sets}, "self-check summary", "missing summary")
                return None
            is_detection = identifier.endswith("-DETECT")
            expected_self_check = "FAIL" if is_detection else "PASS"
            detected = summary["integrity_status"] == expected_self_check and (not is_detection or summary["error_count"] > 0)
            record(identifier, "PASS" if detected else "FAIL",
                   {"self_check_status": summary["integrity_status"], "error_count": summary["error_count"],
                    "registered_tables": summary["registered_tables"], "registered_fields": summary["registered_fields"],
                    "runtime_seconds": round(time.monotonic() - started, 3)},
                   "self-check FAIL with drift error (expected detection)" if is_detection else "self-check PASS with zero errors")
            return summary
        except Exception as exc:
            record(identifier, "BLOCKED", {}, "self-check completes", repr(exc))
            return None

    def ddl(identifier, statement, cleanup):
        try:
            conn = connect(db)
            try:
                with conn.cursor() as cur:
                    cur.execute(statement)
            finally:
                conn.close()
            record(identifier + "-DDL", "PASS", {"statement": statement}, "DDL succeeds")
            self_check(identifier + "-DETECT")
        except Exception as exc:
            record(identifier + "-DDL", "BLOCKED", {"statement": statement}, "DDL succeeds", repr(exc))
        finally:
            try:
                conn = connect(db)
                try:
                    with conn.cursor() as cur:
                        cur.execute(cleanup)
                finally:
                    conn.close()
                record(identifier + "-CLEANUP", "PASS", {"statement": cleanup}, "cleanup succeeds")
            except Exception as exc:
                record(identifier + "-CLEANUP", "BLOCKED", {"statement": cleanup}, "cleanup succeeds", repr(exc))
            self_check(identifier + "-RESTORED")

    try:
        root = connect()
        with root.cursor() as cur:
            cur.execute(f"DROP DATABASE IF EXISTS `{db}`")
            cur.execute(f"CREATE DATABASE `{db}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
        root.close(); root = None
        for path in sorted((args.repo / "database/migrations").glob("[0-9][0-9][0-9]_*.sql")):
            started = time.monotonic()
            cmd = [args.mysql, "--no-defaults", "--default-character-set=utf8mb4",
                   "-h127.0.0.1", f"-P{args.port}", "-uroot", db]
            proc = subprocess.run(cmd, input=path.read_bytes(), capture_output=True, env=env, timeout=180)
            item = {"id": "DRIFT-MIGRATION-" + path.name[:3], "recorded_at": now(),
                    "status": "PASS" if proc.returncode == 0 else "FAIL",
                    "expected": "migration applies", "actual": {"returncode": proc.returncode,
                    "runtime_seconds": round(time.monotonic() - started, 3)},
                    "error": proc.stderr.decode("utf-8", "replace")[-5000:] if proc.returncode else "",
                    "database": db, "fictional_data_only": True}
            records.append(item)
            (out / "results.jsonl").open("a", encoding="utf-8").write(json.dumps(item, ensure_ascii=False) + "\n")
            print(item["status"], item["id"], flush=True)
            if proc.returncode:
                raise RuntimeError("migration failed: " + path.name)
        self_check("DRIFT-BASELINE")
        ddl("DRIFT-TABLE", "CREATE TABLE arena_drift_table (id INT UNSIGNED PRIMARY KEY) ENGINE=InnoDB",
            "DROP TABLE arena_drift_table")
        ddl("DRIFT-COLUMN", "ALTER TABLE labels ADD COLUMN arena_drift_col VARCHAR(32) NULL",
            "ALTER TABLE labels DROP COLUMN arena_drift_col")
        ddl("DRIFT-TRIGGER", "CREATE TRIGGER arena_drift_trigger BEFORE INSERT ON labels FOR EACH ROW BEGIN SET @arena_drift_trigger = 1; END",
            "DROP TRIGGER arena_drift_trigger")
        ddl("DRIFT-VIEW", "CREATE VIEW arena_drift_view AS SELECT domain_code,item_code FROM labels",
            "DROP VIEW arena_drift_view")
        ddl("DRIFT-PROCEDURE", "CREATE PROCEDURE arena_drift_procedure() SQL SECURITY INVOKER BEGIN SELECT 1 AS arena_drift; END",
            "DROP PROCEDURE arena_drift_procedure")
        ddl("DRIFT-INDEX", "CREATE INDEX arena_drift_idx ON labels(domain_code,item_code)",
            "ALTER TABLE labels DROP INDEX arena_drift_idx")
        ddl("DRIFT-CONSTRAINT", "ALTER TABLE labels ADD CONSTRAINT arena_drift_check CHECK (domain_code <> '')",
            "ALTER TABLE labels DROP CONSTRAINT arena_drift_check")
        self_check("DRIFT-FINAL")
    except Exception as exc:
        record("DRIFT-HARNESS", "BLOCKED", {}, "harness completes", repr(exc))
    finally:
        try:
            if root is None:
                root = connect()
            with root.cursor() as cur:
                cur.execute(f"DROP DATABASE IF EXISTS `{db}`")
            record("DRIFT-DATABASE-CLEANUP", "PASS", {"database": db}, "disposable database removed")
        except Exception as exc:
            record("DRIFT-DATABASE-CLEANUP", "BLOCKED", {"database": db}, "disposable database removed", repr(exc))
        finally:
            if root is not None:
                root.close()
        summary = {"commit": "f2c705133ec91236bcebfe9b233b92056f4669e1", "database": db,
                   "records": records, "production_release": False,
                   "limitations": "Disposable MySQL schema only; DDL implicitly commits; no production data or physical hardware."}
        (out / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return 0 if records and not any(x["status"] in {"BLOCKED"} for x in records) else 1


if __name__ == "__main__":
    raise SystemExit(main())
