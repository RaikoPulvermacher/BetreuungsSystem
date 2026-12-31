#!/usr/bin/env python3
"""Controlled SQL security provocation in a fresh disposable MySQL database.

No remote target is contacted. The probe distinguishes procedure, trigger and
privileged administrator paths and never writes to the project repository.
"""
from __future__ import annotations

import json
import os
import secrets
import subprocess
import uuid
from pathlib import Path

import psutil
import pymysql

LAB = Path("/home/user/BetreuungsSystem_Sicherheitslabor_20261231")
ROOT = Path("/tmp/bs-review-combined")
RESULTS = LAB / "results"
RESULTS.mkdir(parents=True, exist_ok=True)
DB = "lab_security_probe_test"
MYSQL_BASE = "/home/user/.cache/review-mysql/mysql-8.4.13.1-linux-glibc2.28-x86_64-minimal/bin"
ENV = os.environ.copy()
ENV["LD_LIBRARY_PATH"] = "/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu"


def connect(database: str | None = None, user: str = "root", password: str = "", autocommit: bool = False):
    return pymysql.connect(host="127.0.0.1", port=3308, user=user, password=password,
                           database=database, autocommit=autocommit,
                           cursorclass=pymysql.cursors.DictCursor,
                           read_timeout=20, write_timeout=20)


def safe_error(exc: BaseException, password: str = "") -> str:
    return str(exc).replace(password, "[redacted]")[:1500] if password else str(exc)[:1500]


def apply_migrations() -> None:
    for file in sorted((ROOT / "database/migrations").glob("[0-9][0-9][0-9]_*.sql")):
        completed = subprocess.run(
            [f"{MYSQL_BASE}/mysql", "--no-defaults", "--default-character-set=utf8mb4",
             "-h127.0.0.1", "-P3308", "-uroot", DB],
            input=file.read_bytes(), stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            env=ENV, timeout=90)
        if completed.returncode:
            raise RuntimeError(f"migration {file.name} failed: {completed.stderr.decode('utf-8', 'replace')[:1000]}")


def create_user(cur, name: str, password: str) -> None:
    cur.execute(f"DROP USER IF EXISTS '{name}'@'127.0.0.1'")
    # Random test-only password; it is never included in result files or logs.
    cur.execute(f"CREATE USER '{name}'@'127.0.0.1' IDENTIFIED BY '{password}'")


def main() -> int:
    result = {
        "status": "RUNNING", "instance": "isolated MySQL 8.4.13, disposable database only",
        "database": DB, "real_personal_data": False,
        "findings": {}, "limitations": "Local SQL simulation; no remote exploit, production rights or hardware acceptance.",
    }
    root = None
    actor_password = secrets.token_urlsafe(24)
    audit_password = secrets.token_urlsafe(24)
    try:
        if psutil.virtual_memory().available < 250 * 1024 * 1024:
            result.update(status="BLOCKED", reason="memory guard below 250 MiB available")
            return 2
        root = connect()
        with root.cursor() as cur:
            cur.execute(f"DROP DATABASE IF EXISTS `{DB}`")
            cur.execute(f"CREATE DATABASE `{DB}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
        root.commit()
        root.close()
        root = None
        apply_migrations()
        root = connect(DB)
        ids = {name: str(uuid.uuid4()) for name in
               ("org", "user", "member", "client", "case", "reference", "application", "change")}
        with root.cursor() as cur:
            cur.execute("INSERT INTO organizations(organization_id,name) VALUES (%s,%s)", (ids["org"], "Fiktives Probe-Büro"))
            cur.execute("INSERT INTO users(user_id,login_name) VALUES (%s,%s)", (ids["user"], "fictional-probe-user"))
            cur.execute("INSERT INTO memberships(organization_id,membership_id,user_id,role_code) VALUES (%s,%s,%s,%s)",
                        (ids["org"], ids["member"], ids["user"], "tester"))
            cur.execute("INSERT INTO clients(organization_id,client_id,display_name) VALUES (%s,%s,%s)",
                        (ids["org"], ids["client"], "Fiktive Probeperson"))
            cur.execute("INSERT INTO cases(organization_id,case_id,client_id,title,case_status) VALUES (%s,%s,%s,%s,%s)",
                        (ids["org"], ids["case"], ids["client"], "Fiktiver Probefall", "open"))
            cur.execute("INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES (%s,%s,%s,%s,%s)",
                        (ids["org"], ids["case"], ids["member"], "application.write", "2020-01-01"))
            cur.execute("INSERT INTO case_references(organization_id,case_id,reference_id,authority,file_reference,valid_from) VALUES (%s,%s,%s,%s,%s,%s)",
                        (ids["org"], ids["case"], ids["reference"], "Fiktive Behörde", "FICTIVE-001", "2020-01-01"))
            cur.execute("INSERT INTO applications(organization_id,case_id,application_id,application_type,schema_version) VALUES (%s,%s,%s,%s,%s)",
                        (ids["org"], ids["case"], ids["application"], "initial", 1))
            cur.execute("INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code) VALUES (%s,%s,%s,%s,%s)",
                        (ids["org"], ids["case"], ids["member"], "probe.before", "accepted"))
            create_user(cur, "lab_actor", actor_password)
            create_user(cur, "lab_audit", audit_password)
            cur.execute(f"GRANT USAGE ON *.* TO 'lab_actor'@'127.0.0.1'")
            cur.execute(f"GRANT EXECUTE ON PROCEDURE `{DB}`.`append_confirmed_change` TO 'lab_actor'@'127.0.0.1'")
            cur.execute(f"GRANT SELECT, INSERT, UPDATE, DELETE ON `{DB}`.`audit_log` TO 'lab_audit'@'127.0.0.1'")
        root.commit()

        actor = connect(DB, "lab_actor", actor_password, autocommit=True)
        with actor.cursor() as cur:
            cur.execute("SELECT CURRENT_USER() AS sql_login")
            current_user = cur.fetchone()["sql_login"]
            call = """CALL append_confirmed_change(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)"""
            params = (ids["org"], ids["case"], ids["application"], ids["change"], None,
                      ids["reference"], "2026-12-31", ids["member"], None,
                      json.dumps({"amount_cents": 100}))
            cur.execute(call, params)
            outcome = cur.fetchone()
        actor.close()
        with root.cursor() as cur:
            cur.execute("SELECT recorded_by FROM changes WHERE change_id=%s", (ids["change"],))
            recorded_by = cur.fetchone()["recorded_by"]
        result["findings"]["procedure_actor_binding"] = {
            "status": "CONFIRMED_WEAKNESS_IN_ISOLATED_PROCEDURE",
            "outcome": outcome, "supplied_p_actor": ids["member"],
            "recorded_by": recorded_by, "sql_current_user": current_user,
            "interpretation": "EXECUTE-only SQL login supplied an unrelated actor; no session binding or hardware proof.",
        }
        # Direct DML is a separate negative probe. A denied statement is a
        # successful security check, not a reason to abort the whole probe.
        direct_actor = connect(DB, "lab_actor", actor_password, autocommit=False)
        try:
            with direct_actor.cursor() as cur:
                cur.execute("UPDATE audit_log SET action_code='probe.direct_dml' WHERE organization_id=%s",
                            (ids["org"],))
            direct_actor.commit()
            result["findings"]["procedure_direct_dml"] = "UNEXPECTEDLY_ALLOWED"
        except pymysql.MySQLError as exc:
            direct_actor.rollback()
            result["findings"]["procedure_direct_dml"] = f"BLOCKED:{exc.args[0] if exc.args else 'unknown'}"
        finally:
            direct_actor.close()

        audit = connect(DB, "lab_audit", audit_password, autocommit=False)
        audit_results = {}
        for name, statement in (
            ("update", "UPDATE audit_log SET action_code='probe.tampered' WHERE organization_id=%s"),
            ("delete", "DELETE FROM audit_log WHERE organization_id=%s"),
        ):
            try:
                with audit.cursor() as cur:
                    cur.execute(statement, (ids["org"],))
                audit.commit()
                audit_results[name] = "ALLOWED"
            except pymysql.MySQLError as exc:
                audit.rollback()
                audit_results[name] = f"BLOCKED:{exc.args[0] if exc.args else 'unknown'}"
        with audit.cursor() as cur:
            cur.execute("SELECT action_code FROM audit_log WHERE organization_id=%s", (ids["org"],))
            rows = cur.fetchall()
        audit.close()
        result["findings"]["ordinary_audit_dml"] = {
            "results": audit_results, "rows_after": rows,
            "interpretation": "Migration 027 trigger behavior in this disposable instance.",
        }
        with root.cursor() as cur:
            before = cur.execute("SELECT COUNT(*) AS n FROM audit_log")
            before_count = cur.fetchone()["n"]
            cur.execute(f"TRUNCATE TABLE `{DB}`.`audit_log`")
            cur.execute("SELECT COUNT(*) AS n FROM audit_log")
            after_count = cur.fetchone()["n"]
        result["findings"]["privileged_truncate"] = {
            "before": before_count, "after": after_count,
            "status": "CONFIRMED_PRIVILEGED_PATH" if after_count == 0 else "NOT_REPRODUCED",
            "interpretation": "Privileged TRUNCATE is not stopped by ordinary UPDATE/DELETE triggers.",
        }
        result["status"] = "CONFIRMED_ISOLATED_FINDINGS"
        (RESULTS / "sql_security_results.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0
    except Exception as exc:
        result.update(status="FAIL", error=safe_error(exc, actor_password),
                      error_audit=safe_error(exc, audit_password))
        (RESULTS / "sql_security_results.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 1
    finally:
        if root is not None:
            try:
                with root.cursor() as cur:
                    cur.execute("DROP USER IF EXISTS 'lab_actor'@'127.0.0.1'")
                    cur.execute("DROP USER IF EXISTS 'lab_audit'@'127.0.0.1'")
                    cur.execute(f"DROP DATABASE IF EXISTS `{DB}`")
                root.commit()
                root.close()
            except Exception as cleanup_exc:
                print("CLEANUP_WARNING", safe_error(cleanup_exc))
        else:
            try:
                cleanup = connect()
                with cleanup.cursor() as cur:
                    cur.execute("DROP USER IF EXISTS 'lab_actor'@'127.0.0.1'")
                    cur.execute("DROP USER IF EXISTS 'lab_audit'@'127.0.0.1'")
                    cur.execute(f"DROP DATABASE IF EXISTS `{DB}`")
                cleanup.commit()
                cleanup.close()
            except Exception as cleanup_exc:
                print("CLEANUP_WARNING", safe_error(cleanup_exc))


if __name__ == "__main__":
    raise SystemExit(main())
