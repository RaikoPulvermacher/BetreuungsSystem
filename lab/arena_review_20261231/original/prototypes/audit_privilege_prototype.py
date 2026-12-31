#!/usr/bin/env python3
"""Disposable MySQL prototype for least-privilege audit writer separation.

Only synthetic data and a random local test account are used. Passwords are never
written to results. This is not a production role design or a privileged-admin test.
"""
from __future__ import annotations
import argparse
import json
import secrets
import time
from datetime import datetime, timezone
from pathlib import Path

import pymysql


def now():
    return datetime.now(timezone.utc).isoformat()


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--out", type=Path, required=True)
    p.add_argument("--port", type=int, default=3308)
    args = p.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    db = "arena_audit_privilege_20261231_test"
    user = "arena_audit_" + secrets.token_hex(4)
    password = secrets.token_urlsafe(24)
    records = []
    root = None

    def connect(database=None, login="root", pw=""):
        return pymysql.connect(host="127.0.0.1", port=args.port, user=login, password=pw,
                               database=database, autocommit=True,
                               cursorclass=pymysql.cursors.DictCursor,
                               read_timeout=30, write_timeout=30)

    def record(identifier, status, actual, expected, error=None, security_result=None):
        item = {"id": identifier, "recorded_at": now(), "status": status,
                "expected": expected, "actual": actual, "error": error,
                "security_result": security_result, "database": db,
                "fictional_data_only": True, "password_logged": False}
        records.append(item)
        with (args.out / "results.jsonl").open("a", encoding="utf-8") as h:
            h.write(json.dumps(item, ensure_ascii=False) + "\n")
        print(status, identifier, json.dumps(actual, ensure_ascii=False, default=str), flush=True)

    def attempt(conn, identifier, statement, expected_error=None):
        try:
            with conn.cursor() as cur:
                cur.execute(statement)
            record(identifier, "PASS" if expected_error is None else "FAIL",
                   {"statement": statement, "outcome": "allowed"},
                   "operation allowed" if expected_error is None else f"expected error {expected_error}",
                   security_result="UNEXPECTEDLY_ALLOWED" if expected_error is not None else None)
            return None
        except pymysql.MySQLError as exc:
            errno = exc.args[0] if exc.args else None
            blocked = expected_error is not None and (expected_error is True or errno == expected_error)
            record(identifier, "PASS" if blocked else "FAIL",
                   {"statement": statement, "outcome": "blocked", "error_number": errno},
                   "operation blocked" if expected_error is not None else "operation allowed",
                   str(exc), "BLOCKED_AS_EXPECTED" if blocked else "UNEXPECTED_ERROR")
            return errno

    try:
        root = connect()
        with root.cursor() as cur:
            cur.execute(f"DROP DATABASE IF EXISTS `{db}`")
            cur.execute(f"CREATE DATABASE `{db}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
            cur.execute(f"CREATE TABLE `{db}`.audit_events (id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, action_code VARCHAR(64) NOT NULL, payload JSON NULL) ENGINE=InnoDB")
            cur.execute(f"CREATE USER '{user}'@'127.0.0.1' IDENTIFIED BY %s", (password,))
            cur.execute(f"GRANT SELECT,INSERT ON `{db}`.* TO '{user}'@'127.0.0.1'")
        root.close(); root = None
        restricted = connect(db, user, password)
        attempt(restricted, "AUDIT-PROTO-INSERT", "INSERT INTO audit_events(action_code,payload) VALUES ('synthetic.insert',JSON_OBJECT('fictional',1))")
        attempt(restricted, "AUDIT-PROTO-UPDATE", "UPDATE audit_events SET action_code='synthetic.tampered'", 1142)
        attempt(restricted, "AUDIT-PROTO-DELETE", "DELETE FROM audit_events", 1142)
        attempt(restricted, "AUDIT-PROTO-TRUNCATE", "TRUNCATE TABLE audit_events", 1142)
        with restricted.cursor() as cur:
            cur.execute("SELECT COUNT(*) AS n FROM audit_events")
            count = cur.fetchone()["n"]
        record("AUDIT-PROTO-ROW-PRESERVED", "PASS" if count == 1 else "FAIL", {"rows": count},
               "one synthetic row remains", security_result="LEAST_PRIVILEGE_VERIFIED" if count == 1 else "ROW_LOST")
        restricted.close()
        # Deliberately do not run root TRUNCATE here. The separate current-main
        # security probe already records that privileged boundary as FAIL.
    except Exception as exc:
        record("AUDIT-PROTO-HARNESS", "BLOCKED", {}, "prototype harness completes", repr(exc))
    finally:
        try:
            if root is None:
                root = connect()
            with root.cursor() as cur:
                cur.execute(f"DROP USER IF EXISTS '{user}'@'127.0.0.1'")
                cur.execute(f"DROP DATABASE IF EXISTS `{db}`")
            record("AUDIT-PROTO-CLEANUP", "PASS", {"database": db, "test_user_removed": True},
                   "disposable objects removed")
        except Exception as exc:
            record("AUDIT-PROTO-CLEANUP", "BLOCKED", {"database": db}, "disposable objects removed", repr(exc))
        finally:
            if root is not None:
                root.close()
        summary = {"commit": "f2c705133ec91236bcebfe9b233b92056f4669e1", "database": db,
                   "records": records, "production_release": False,
                   "limitations": "Isolated synthetic MySQL privilege test only. Root/DDL remains a separate threat layer; no physical hardware or production acceptance."}
        (args.out / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return 0 if records and not any(x["status"] == "BLOCKED" for x in records) else 1


if __name__ == "__main__":
    raise SystemExit(main())
