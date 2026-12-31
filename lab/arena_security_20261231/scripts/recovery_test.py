#!/usr/bin/env python3
"""Point-in-time backup/restore simulation in disposable MySQL databases only."""
from __future__ import annotations

import hashlib
import json
import os
import subprocess
import time
from datetime import datetime, timezone
from pathlib import Path

import psutil
import pymysql

LAB = Path("/home/user/BetreuungsSystem_Sicherheitslabor_20261231")
RESULTS = LAB / "results"
RESULTS.mkdir(parents=True, exist_ok=True)
MYSQL_BASE = "/home/user/.cache/review-mysql/mysql-8.4.13.1-linux-glibc2.28-x86_64-minimal/bin"
SOURCE = "lab_recovery_source_test"
RESTORE = "lab_recovery_restore_test"
LATEST = "lab_recovery_latest_test"
ENV = os.environ.copy()
ENV["LD_LIBRARY_PATH"] = "/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu"


def db_connect(database: str | None = None):
    return pymysql.connect(host="127.0.0.1", port=3308, user="root", password="",
                           database=database, autocommit=False,
                           cursorclass=pymysql.cursors.DictCursor)


def run_cli(arguments: list[str], *, input_path: Path | None = None,
            output_path: Path | None = None, timeout: int = 90) -> None:
    stdin = input_path.open("rb") if input_path else subprocess.DEVNULL
    stdout = output_path.open("wb") if output_path else subprocess.PIPE
    try:
        completed = subprocess.run(arguments, stdin=stdin, stdout=stdout,
                                   stderr=subprocess.PIPE, env=ENV, timeout=timeout)
        if completed.returncode:
            raise RuntimeError(completed.stderr.decode("utf-8", "replace")[:1500])
    finally:
        if hasattr(stdin, "close"):
            stdin.close()
        if hasattr(stdout, "close"):
            stdout.close()


def dump(database: str, destination: Path) -> None:
    run_cli([f"{MYSQL_BASE}/mysqldump", "--no-defaults", "--single-transaction",
             "--skip-comments", "--no-tablespaces", "--default-character-set=utf8mb4",
             "-h127.0.0.1", "-P3308", "-uroot", database], output_path=destination)


def restore(database: str, source_dump: Path) -> None:
    run_cli([f"{MYSQL_BASE}/mysql", "--no-defaults", "--default-character-set=utf8mb4",
             "-h127.0.0.1", "-P3308", "-uroot", database], input_path=source_dump)


def recreate(connection, database: str) -> None:
    with connection.cursor() as cur:
        cur.execute(f"DROP DATABASE IF EXISTS `{database}`")
        cur.execute(f"CREATE DATABASE `{database}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
    connection.commit()


def snapshot(database: str) -> dict:
    connection = db_connect(database)
    try:
        with connection.cursor() as cur:
            cur.execute("SELECT COUNT(*) AS persons FROM persons")
            persons = cur.fetchone()["persons"]
            cur.execute("SELECT COUNT(*) AS cases FROM cases")
            cases = cur.fetchone()["cases"]
            cur.execute("SELECT fictional_label FROM persons WHERE person_id='person-00000'")
            marker = cur.fetchone()["fictional_label"]
            cur.execute("SELECT COUNT(*) AS audits FROM audit_events")
            audits = cur.fetchone()["audits"]
        return {"persons": persons, "cases": cases, "audits": audits, "marker": marker}
    finally:
        connection.close()


def main() -> int:
    started = time.perf_counter()
    old_dump = RESULTS / "recovery_dump_old.sql"
    new_dump = RESULTS / "recovery_dump_latest.sql"
    result = {
        "status": "RUNNING", "real_personal_data": False,
        "databases": [SOURCE, RESTORE, LATEST],
        "limitations": "Plaintext fictional dump; no encryption, crash/power-loss, physical backup or production recovery guarantee.",
    }
    connection = None
    try:
        if psutil.virtual_memory().available < 250 * 1024 * 1024:
            result.update(status="BLOCKED", reason="memory guard below 250 MiB available")
            return 2
        connection = db_connect()
        for database in (SOURCE, RESTORE, LATEST):
            recreate(connection, database)
        with connection.cursor() as cur:
            cur.execute(f"""CREATE TABLE `{SOURCE}`.`persons` (
                person_id VARCHAR(32) PRIMARY KEY, fictional_label VARCHAR(100) NOT NULL) ENGINE=InnoDB""")
            cur.execute(f"""CREATE TABLE `{SOURCE}`.`cases` (
                case_id VARCHAR(32) PRIMARY KEY, person_id VARCHAR(32) NOT NULL) ENGINE=InnoDB""")
            cur.execute(f"""CREATE TABLE `{SOURCE}`.`audit_events` (
                event_id BIGINT AUTO_INCREMENT PRIMARY KEY, operation VARCHAR(64) NOT NULL) ENGINE=InnoDB""")
            cur.executemany(f"INSERT INTO `{SOURCE}`.`persons` VALUES (%s,%s)",
                            [(f"person-{i:05d}", f"Fiktiv Person {i:05d}") for i in range(100)])
            cur.execute(f"INSERT INTO `{SOURCE}`.`persons` VALUES ('person-00000','Fiktivstraße 1') "
                        "ON DUPLICATE KEY UPDATE fictional_label=VALUES(fictional_label)")
            cur.executemany(f"INSERT INTO `{SOURCE}`.`cases` VALUES (%s,%s)",
                            [(f"case-{i:05d}", f"person-{i:05d}") for i in range(100)])
            cur.execute(f"INSERT INTO `{SOURCE}`.`audit_events`(operation) VALUES ('fictional_old')")
        connection.commit()
        dump(SOURCE, old_dump)
        recreate(connection, RESTORE)
        restore(RESTORE, old_dump)
        old_snapshot = snapshot(RESTORE)
        # Change the source after the old dump, then create a second point-in-time dump.
        with connection.cursor() as cur:
            cur.execute(f"UPDATE `{SOURCE}`.`persons` SET fictional_label='Fiktivstraße 2' WHERE person_id='person-00000'")
            cur.execute(f"INSERT INTO `{SOURCE}`.`audit_events`(operation) VALUES ('fictional_new')")
        connection.commit()
        dump(SOURCE, new_dump)
        recreate(connection, LATEST)
        restore(LATEST, new_dump)
        new_snapshot = snapshot(LATEST)
        # Restore the old dump once more into a fresh disposable DB to demonstrate
        # that the older point in time is reproducible, not just the latest state.
        recreate(connection, RESTORE)
        restore(RESTORE, old_dump)
        old_snapshot_repeat = snapshot(RESTORE)
        result.update(
            status="PASS_SIMULATION_ONLY" if (
                old_snapshot["marker"] == "Fiktivstraße 1" and
                new_snapshot["marker"] == "Fiktivstraße 2" and
                old_snapshot_repeat == old_snapshot and
                old_snapshot["persons"] == 100 and new_snapshot["persons"] == 100
            ) else "FAIL",
            old_restore=old_snapshot, latest_restore=new_snapshot,
            old_restore_repeat=old_snapshot_repeat,
            dump_files={str(old_dump): {"bytes": old_dump.stat().st_size,
                                         "sha256": hashlib.sha256(old_dump.read_bytes()).hexdigest()},
                        str(new_dump): {"bytes": new_dump.stat().st_size,
                                         "sha256": hashlib.sha256(new_dump.read_bytes()).hexdigest()}},
            duration_seconds=round(time.perf_counter() - started, 3),
            memory_after={"process_rss_mib": round(psutil.Process().memory_info().rss / 1024 / 1024, 2),
                          "available_mib": round(psutil.virtual_memory().available / 1024 / 1024, 2)},
        )
        (RESULTS / "recovery_results.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0 if result["status"] == "PASS_SIMULATION_ONLY" else 1
    except Exception as exc:
        result.update(status="FAIL", error=str(exc)[:1500])
        (RESULTS / "recovery_results.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 1
    finally:
        if connection is not None:
            try:
                with connection.cursor() as cur:
                    for database in (SOURCE, RESTORE, LATEST):
                        cur.execute(f"DROP DATABASE IF EXISTS `{database}`")
                connection.commit()
                connection.close()
            except Exception as cleanup_exc:
                print("CLEANUP_WARNING", str(cleanup_exc)[:1000])


if __name__ == "__main__":
    raise SystemExit(main())
