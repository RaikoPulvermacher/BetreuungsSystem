#!/usr/bin/env python3
"""Operator preflight for BetreuungsSystem; no credentials on command line.
Domain writes remain the backend's responsibility. apply-test is restricted to *_test.
"""
import argparse
import json
import os
import pathlib
import re
import subprocess
import sys

def literal(value):
    if value is None:
        return "NULL"
    return "CONVERT(UNHEX('" + value.encode("utf-8").hex() + "') USING utf8mb4)"

def mysql(database, sql):
    cmd = ["mysql", "--default-character-set=utf8mb4", "--batch", "--skip-column-names",
           "--host", os.environ.get("MYSQL_HOST", "127.0.0.1"),
           "--port", os.environ.get("MYSQL_PORT", "3306"),
           "--user", os.environ.get("MYSQL_USER", "root"), database]
    return subprocess.run(cmd, input="SET time_zone='+00:00';\n"+sql,
                          text=True, capture_output=True)

def show(result):
    if result.stdout:
        print(result.stdout, end="")
    if result.stderr:
        print(result.stderr, end="", file=sys.stderr)
    return result.returncode

# REV-20261231-001: successful CLI transport is not proof of a result.
def diagnostic_result(result, *, schema_check=False):
    rc = show(result)
    if rc:
        return rc
    lines = result.stdout.strip().splitlines()
    if not lines:
        print("BS-M024-T000-V000-E016: missing diagnostic result", file=sys.stderr)
        return 2
    passed = lines[-1].startswith("PASS\t") if schema_check else lines[-1] == "PASS"
    return 0 if passed else 2


def preflight_session(database):
    r = mysql(database, "SELECT @@SESSION.foreign_key_checks,@@SESSION.unique_checks,@@SESSION.sql_mode;")
    if r.returncode:
        return show(r)
    columns = r.stdout.rstrip("\n").split("\t")
    if len(columns) != 3 or columns[:2] != ["1","1"] or not (
        {"STRICT_TRANS_TABLES","STRICT_ALL_TABLES"} & set(columns[2].split(","))
    ):
        print("BS-M024-T000-V000-E001: unsafe SQL session (FK/unique/strict mode)",file=sys.stderr)
        return 2
    return 0

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--database", default=os.environ.get("MYSQL_DATABASE"), required=not os.environ.get("MYSQL_DATABASE"))
    sub = parser.add_subparsers(dest="action",required=True)
    check = sub.add_parser("check",help="verify registered schema; optional full existing FK scan")
    check.add_argument("--deep",action="store_true")
    candidate = sub.add_parser("candidate",help="validate JSON proposal without executing a domain write")
    candidate.add_argument("table")
    candidate.add_argument("operation", choices=["insert","update"])
    candidate.add_argument("json_file",type=pathlib.Path)
    resolve = sub.add_parser("resolve",help="map MySQL error + known operation context to field codes")
    resolve.add_argument("table")
    resolve.add_argument("errno",type=int)
    resolve.add_argument("--column")
    resolve.add_argument("--constraint")
    apply = sub.add_parser("apply-test",help="pre-/post-check a reviewed future migration on a disposable test DB only")
    apply.add_argument("migration",type=pathlib.Path)
    args = parser.parse_args()
    if not re.fullmatch(r"[A-Za-z0-9_]+",args.database):
        parser.error("invalid database identifier")
    if args.action != "resolve":
        rc=preflight_session(args.database)
        if rc:return rc
    if args.action=="check":
        result=mysql(args.database,f"CALL db_self_check({int(args.deep)});")
        return diagnostic_result(result, schema_check=True)
    if args.action=="candidate":
        try:
            values=json.loads(args.json_file.read_text(encoding="utf-8"))
            if not isinstance(values,dict):raise ValueError("JSON object required")
            encoded=json.dumps(values,ensure_ascii=False,allow_nan=False)
        except (OSError,ValueError) as exc:
            print("BS-M024-T000-V000-E002: invalid JSON file or root type",file=sys.stderr)
            return 2
        # A schema check in the same SQL session precedes validation. No domain write.
        result=mysql(args.database,f"CALL db_assert_integrity(FALSE); CALL db_validate_candidate({literal(args.table)},{literal(args.operation)},{literal(encoded)});")
        return diagnostic_result(result)
    if args.action=="resolve":
        return show(mysql(args.database,f"CALL db_resolve_error({literal(args.table)},{literal(args.column)},{literal(args.constraint)},{args.errno});"))
    if args.action=="apply-test":
        if not args.database.endswith("_test"):
            parser.error("apply-test requires a disposable database name ending in _test")
        root=pathlib.Path(__file__).resolve().parents[1]/"database"/"migrations"
        path=args.migration.resolve()
        match=re.fullmatch(r"(\d{3})_[a-z0-9_]+\.sql",path.name)
        if path.parent!=root.resolve() or not match or int(match.group(1))<=24:
            parser.error("only repository migrations 025+ may use the post-024 wrapper")
        # No --force: first failing assertion stops the batch before migration DDL.
        # DDL commits implicitly. A post-check failure requires test DB recreation.
        sql="SET SESSION sql_mode=CONCAT_WS(',',NULLIF(@@SESSION.sql_mode,''),'STRICT_ALL_TABLES');\nCALL db_assert_integrity(TRUE);\n"+path.read_text(encoding="utf-8")+"\nDELIMITER ;\nCALL db_assert_integrity(TRUE);\n"
        return show(mysql(args.database,sql))
    return 2

if __name__=="__main__":
    sys.exit(main())
