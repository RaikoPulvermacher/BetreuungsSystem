#!/usr/bin/env python3
"""One bounded synthetic MySQL load stage; disposable database only.

The database and its random test account are removed in `finally`. No real data,
productive credentials, or repository objects are used.
"""
from __future__ import annotations

import argparse
import json
import re
import secrets
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timedelta, timezone
from pathlib import Path

import psutil
import pymysql

LAB = Path("/home/user/BetreuungsSystem_Sicherheitslabor_20261231")
RESULTS = LAB / "results"
RESULTS.mkdir(parents=True, exist_ok=True)
HOST, PORT, ROOT_USER = "127.0.0.1", 3308, "root"
USER = "lab_load"


def connect(database: str | None = None, password: str | None = None, user: str = ROOT_USER):
    return pymysql.connect(host=HOST, port=PORT, user=user, password=password or "",
                           database=database, autocommit=False,
                           cursorclass=pymysql.cursors.DictCursor,
                           read_timeout=15, write_timeout=15)


def safe_error(exc: BaseException, password: str = "") -> str:
    text = str(exc).replace(password, "[redacted]") if password else str(exc)
    return text[:1500]


def percentile(values: list[float], fraction: float) -> float | None:
    if not values:
        return None
    ordered = sorted(values)
    index = min(len(ordered) - 1, max(0, int(len(ordered) * fraction)))
    return round(ordered[index], 6)


def main(persons: int, workers: int) -> int:
    if persons not in {10, 100, 1000, 10000}:
        raise ValueError("persons must be one of 10, 100, 1000, 10000")
    if not 1 <= workers <= 4:
        raise ValueError("workers must be between 1 and 4")
    db = f"lab_load_{persons}_test"
    if not re.fullmatch(r"lab_load_[0-9]+_test", db):
        raise ValueError("unsafe database name")
    password = secrets.token_urlsafe(24)
    result = {
        "status": "RUNNING", "target_persons": persons, "workers": workers,
        "database": db, "real_personal_data": False,
        "resource_guard": {"available_mib": round(psutil.virtual_memory().available / 1024 / 1024, 2)},
        "privilege_checks": {},
        "limitations": "Synthetic SQL load only; not a production benchmark or security acceptance.",
    }
    root = None
    app = None
    started = time.perf_counter()
    try:
        if psutil.virtual_memory().available < 250 * 1024 * 1024:
            result.update(status="BLOCKED", reason="memory guard below 250 MiB available")
            (RESULTS / f"load_{persons}.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
            return 2
        root = connect()
        with root.cursor() as cur:
            cur.execute(f"DROP DATABASE IF EXISTS `{db}`")
            cur.execute(f"CREATE DATABASE `{db}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
            cur.execute("DROP USER IF EXISTS 'lab_load'@'127.0.0.1'")
            # Random test credential: never written to a result or log file.
            cur.execute(f"CREATE USER 'lab_load'@'127.0.0.1' IDENTIFIED BY '{password}'")
            cur.execute(f"GRANT SELECT, INSERT, UPDATE ON `{db}`.* TO 'lab_load'@'127.0.0.1'")
            statements = (
                f"""CREATE TABLE `{db}`.`persons` (
                    person_id VARCHAR(32) PRIMARY KEY, fictional_label VARCHAR(100) NOT NULL,
                    guardian_id VARCHAR(32) NOT NULL, active TINYINT NOT NULL) ENGINE=InnoDB""",
                f"""CREATE TABLE `{db}`.`cases` (
                    case_id VARCHAR(32) PRIMARY KEY, person_id VARCHAR(32) NOT NULL,
                    org_id VARCHAR(32) NOT NULL, status VARCHAR(20) NOT NULL,
                    INDEX idx_cases_person (person_id)) ENGINE=InnoDB""",
                f"""CREATE TABLE `{db}`.`amendments` (
                    proposal_id VARCHAR(32) PRIMARY KEY, case_id VARCHAR(32) NOT NULL,
                    field_name VARCHAR(32) NOT NULL, base_revision VARCHAR(32) NOT NULL,
                    status VARCHAR(30) NOT NULL, created_at DATETIME NOT NULL, due_at DATETIME NOT NULL,
                    INDEX idx_amendments_case_status (case_id, status)) ENGINE=InnoDB""",
                f"""CREATE TABLE `{db}`.`audit_events` (
                    event_id BIGINT AUTO_INCREMENT PRIMARY KEY, actor_id VARCHAR(32) NOT NULL,
                    operation VARCHAR(64) NOT NULL, result VARCHAR(30) NOT NULL,
                    created_at DATETIME NOT NULL, INDEX idx_audit_actor_time (actor_id, created_at)) ENGINE=InnoDB""",
            )
            for statement in statements:
                cur.execute(statement)
        root.commit()
        root.close()
        root = None
        app = connect(db, password, USER)
        now = datetime.now(timezone.utc).replace(tzinfo=None)
        due = now + timedelta(days=7)
        with app.cursor() as cur:
            for begin in range(0, persons, 500):
                end = min(persons, begin + 500)
                cur.executemany("INSERT INTO persons VALUES (%s,%s,%s,%s)",
                                [(f"person-{i:05d}", f"Fiktiv Person {i:05d}",
                                  f"guardian-{i % 5}", 1) for i in range(begin, end)])
                cur.executemany("INSERT INTO cases VALUES (%s,%s,%s,%s)",
                                [(f"case-{i:05d}", f"person-{i:05d}",
                                  "org-fictional", "open") for i in range(begin, end)])
                cur.executemany("INSERT INTO amendments VALUES (%s,%s,%s,%s,%s,%s,%s)",
                                [(f"proposal-{i:05d}", f"case-{i:05d}", "address", "rev-1",
                                  "pending", now, due) for i in range(begin, end)])
            cur.executemany("INSERT INTO audit_events(actor_id,operation,result,created_at) VALUES (%s,%s,%s,%s)",
                            [(f"guardian-{i % 5}", "fictional_seed", "ok", now)
                             for i in range(0, persons, 10)])
        app.commit()
        with app.cursor() as cur:
            cur.execute("SELECT (SELECT COUNT(*) FROM persons) AS persons, "
                        "(SELECT COUNT(*) FROM cases) AS cases, "
                        "(SELECT COUNT(*) FROM amendments) AS amendments")
            counts = cur.fetchone()
        result["seed"] = counts
        # Alternative paths must be denied for this restricted application account.
        for name, statement in (
            ("delete", "DELETE FROM persons WHERE person_id='not-present'"),
            ("truncate", "TRUNCATE TABLE persons"),
            ("drop", "DROP TABLE persons"),
            ("create", "CREATE TABLE forbidden_table (id INT)"),
            ("grant", "GRANT SELECT ON persons TO 'lab_load'@'127.0.0.1'"),
        ):
            try:
                with app.cursor() as cur:
                    cur.execute(statement)
                app.commit()
                result["privilege_checks"][name] = "UNEXPECTEDLY_ALLOWED"
            except pymysql.MySQLError:
                app.rollback()
                result["privilege_checks"][name] = "BLOCKED"
        if any(value != "BLOCKED" for value in result["privilege_checks"].values()):
            raise RuntimeError("restricted account privilege check failed")
        app.close()
        app = None

        def worker(worker_id: int) -> dict:
            connection = connect(db, password, USER)
            latencies: list[float] = []
            processed_ids: list[int] = []
            operations = 0
            try:
                with connection.cursor() as cur:
                    cur.execute("SET SESSION MAX_EXECUTION_TIME=5000")
                    cur.execute("SET SESSION innodb_lock_wait_timeout=10")
                # Round-robin assignment covers every synthetic person exactly once.
                per_worker = max(5, (persons + workers - 1) // workers)
                for j in range(per_worker):
                    i = worker_id + j * workers
                    if i >= persons:
                        break
                    processed_ids.append(i)
                    for statement, params in (
                        ("SELECT c.case_id FROM cases c JOIN persons p ON p.person_id=c.person_id "
                         "WHERE c.person_id=%s", (f"person-{i:05d}",)),
                        ("SELECT proposal_id FROM amendments WHERE case_id=%s AND status='pending'",
                         (f"case-{i:05d}",)),
                    ):
                        begin = time.perf_counter()
                        with connection.cursor() as cur:
                            cur.execute(statement, params)
                            row = cur.fetchone()
                        if row is None:
                            raise RuntimeError("missing synthetic row")
                        latencies.append(time.perf_counter() - begin)
                        operations += 1
                    if j % 3 == 0:
                        begin = time.perf_counter()
                        with connection.cursor() as cur:
                            cur.execute("UPDATE amendments SET status='under_review' "
                                        "WHERE proposal_id=%s AND status='pending'",
                                        (f"proposal-{i:05d}",))
                        latencies.append(time.perf_counter() - begin)
                        operations += 1
                    with connection.cursor() as cur:
                        cur.execute("INSERT INTO audit_events(actor_id,operation,result,created_at) "
                                    "VALUES (%s,%s,%s,%s)",
                                    (f"guardian-{i % 5}", "fictional_load", "ok", now))
                    operations += 1
                    if j % 10 == 9:
                        connection.commit()
                connection.commit()
                return {"worker": worker_id, "operations": operations, "latencies": latencies,
                        "processed_ids": processed_ids, "error": None}
            except Exception as exc:
                connection.rollback()
                return {"worker": worker_id, "operations": operations, "latencies": latencies,
                        "processed_ids": processed_ids, "error": safe_error(exc, password)}
            finally:
                connection.close()

        workload_start = time.perf_counter()
        worker_results = []
        with ThreadPoolExecutor(max_workers=workers) as pool:
            futures = [pool.submit(worker, i) for i in range(workers)]
            for future in as_completed(futures):
                worker_results.append(future.result())
        workload_duration = time.perf_counter() - workload_start
        all_latencies = [x for worker in worker_results for x in worker["latencies"]]
        errors = [worker["error"] for worker in worker_results if worker["error"]]
        processed_ids = [i for worker in worker_results for i in worker["processed_ids"]]
        coverage_ok = len(processed_ids) == persons and len(set(processed_ids)) == persons
        if not coverage_ok:
            errors.append(f"workload coverage expected {persons} unique IDs, got {len(set(processed_ids))}")
        result.update(
            status="PASS" if not errors else "FAIL",
            workload_coverage={"expected_persons": persons, "processed_operations": len(processed_ids),
                               "unique_person_ids": len(set(processed_ids)), "all_once": coverage_ok},
            setup_duration_seconds=round(workload_start - started, 3),
            workload_duration_seconds=round(workload_duration, 3),
            operations=sum(worker["operations"] for worker in worker_results),
            latency_seconds={"p50": percentile(all_latencies, .50),
                             "p95": percentile(all_latencies, .95),
                             "max": round(max(all_latencies), 6) if all_latencies else None},
            worker_errors=errors,
            total_duration_seconds=round(time.perf_counter() - started, 3),
            memory_after={"process_rss_mib": round(psutil.Process().memory_info().rss / 1024 / 1024, 2),
                          "available_mib": round(psutil.virtual_memory().available / 1024 / 1024, 2)},
        )
        (RESULTS / f"load_{persons}.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0 if not errors else 1
    except Exception as exc:
        result.update(status="FAIL", error=safe_error(exc, password),
                      total_duration_seconds=round(time.perf_counter() - started, 3))
        (RESULTS / f"load_{persons}.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 1
    finally:
        if app is not None:
            try:
                app.close()
            except Exception:
                pass
        try:
            cleanup = connect()
            with cleanup.cursor() as cur:
                cur.execute("DROP USER IF EXISTS 'lab_load'@'127.0.0.1'")
                cur.execute(f"DROP DATABASE IF EXISTS `{db}`")
            cleanup.commit()
            cleanup.close()
        except Exception as cleanup_exc:
            print("CLEANUP_WARNING", safe_error(cleanup_exc, password))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--persons", type=int, required=True)
    parser.add_argument("--workers", type=int, default=2)
    args = parser.parse_args()
    raise SystemExit(main(args.persons, args.workers))
