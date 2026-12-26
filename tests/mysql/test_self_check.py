#!/usr/bin/env python3
"""SQL self-test, persistent field codes, preflight and write guards; test DB only."""
import os
import subprocess
import json

DB = os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--default-character-set=utf8mb4","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error:
        assert p.returncode and error in p.stderr, (error,p.stderr,sql)
    else:
        assert p.returncode==0,(p.stderr,sql)
    return p.stdout.strip()
def u(i):return f"97000000-0000-0000-0000-{i:012d}"
def literal(v):
    if v is None:return "NULL"
    return "CONVERT(UNHEX('"+v.encode().hex()+"') USING utf8mb4)"
def candidate(table,operation,values,assertive=False,err=None,tail=""):
    fn="db_assert_candidate" if assertive else "db_validate_candidate"
    return q(f"CALL {fn}({literal(table)},{literal(operation)},{literal(json.dumps(values,ensure_ascii=False))});"+tail,err)
def field(table,col):
    return q(f"SELECT f.field_code FROM db_integrity_fields f JOIN db_integrity_tables t USING(table_id) WHERE t.table_name={literal(table)} AND f.column_name={literal(col)}")
def table_code(name):
    return q(f"SELECT table_code FROM db_integrity_tables WHERE table_name={literal(name)}")

assert q("SELECT COUNT(*) FROM db_integrity_tables")=="160"
assert q("SELECT COUNT(*) FROM db_integrity_fields")=="1746"
assert q("SELECT COUNT(DISTINCT field_code) FROM db_integrity_fields")=="1746"
assert field("organizations","organization_id").startswith("BS-M001-")
assert field("form_families","period_policy").startswith("BS-M008-")
assert field("form_template_versions","reporting_year").startswith("BS-M008-")
assert field("initiative_revisions","title").startswith("BS-M016-")
assert field("db_integrity_fields","field_code").startswith("BS-M024-")
assert q("SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND TRIGGER_NAME LIKE 'bs_guard_t%'")=="480"
assert "PASS\t160\t1746\t0" in q("CALL db_self_check(FALSE)")
q("CALL db_assert_integrity(TRUE)")
print("PASS: fixed 160-table / 1746-variable manifest and deep foreign-key scan")

org,client,case=u(1),u(2),u(3)
n=field("organizations","name")
rid=field("organizations","organization_id")
ct=table_code("organizations")
assert n+"-E003" in candidate("organizations","insert",{"organization_id":org})
assert n+"-E004" in candidate("organizations","insert",{"organization_id":org,"name":None})
assert n+"-E005" in candidate("organizations","insert",{"organization_id":org,"name":123})
assert n+"-E006" in candidate("organizations","insert",{"organization_id":org,"name":"x"*201})
assert ct+"-V000-E002" in candidate("organizations","insert",{"organization_id":org,"name":"fictional","undefined_field":1})
assert candidate("organizations","insert",{"organization_id":org,"name":"Fictional guarded data"}).endswith("PASS")
candidate("organizations","insert",{"organization_id":org},True,n+"-E003",f"INSERT INTO organizations VALUES ('{org}','MUST NOT RUN');")
assert q(f"SELECT COUNT(*) FROM organizations WHERE organization_id='{org}'")=="0"
q(f"INSERT INTO organizations VALUES ('{org}','Fictional guarded data')")
assert rid+"-E010" in candidate("organizations","insert",{"organization_id":org,"name":"Duplicate"})
fk_code=field("clients","organization_id")
assert fk_code+"-E009" in candidate("clients","insert",{"organization_id":u(9),"client_id":client,"display_name":"fictional"})
q(f"INSERT INTO clients VALUES ('{org}','{client}','fictional')")
assert candidate("cases","insert",{"organization_id":org,"case_id":case,"client_id":client,"title":"fixture"}).endswith("PASS")
q(f"INSERT INTO cases VALUES ('{org}','{case}','{client}','fixture','open')")
assert field("applications","schema_version")+"-E011" in candidate("applications","insert",{"organization_id":org,"case_id":case,"application_id":u(4),"application_type":"initial","schema_version":0})
assert field("applications","schema_version")+"-E007" in candidate("applications","insert",{"organization_id":org,"case_id":case,"application_id":u(4),"application_type":"initial","schema_version":-1})
assert field("applications","period_from")+"-E008" in candidate("applications","insert",{"organization_id":org,"case_id":case,"application_id":u(4),"application_type":"initial","schema_version":1,"period_from":"2026-02-31"})
print("PASS: field codes and preflight errors before write, native FK and duplicate checking")

q(f"SET FOREIGN_KEY_CHECKS=0; INSERT INTO organizations VALUES ('{u(11)}','blocked');",ct+"-V000-E001")
q(f"SET UNIQUE_CHECKS=0; UPDATE organizations SET name='blocked' WHERE organization_id='{org}';",ct+"-V000-E001")
q(f"SET FOREIGN_KEY_CHECKS=0; DELETE FROM organizations WHERE organization_id='{org}';",ct+"-V000-E001")
assert q(f"SELECT name FROM organizations WHERE organization_id='{org}'")=="Fictional guarded data"
assert q(f"CALL db_resolve_error('organizations','name',NULL,1406)").startswith(n+"-E006")
constraint=q("SELECT CONSTRAINT_NAME FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='cases' AND REFERENCED_TABLE_NAME='clients' LIMIT 1")
resolved=q(f"CALL db_resolve_error('cases',NULL,{literal(constraint)},1452)")
assert field("cases","organization_id")+"-E009" in resolved and field("cases","client_id")+"-E009" in resolved
print("PASS: database auto-abort on unsafe session and native error mapping")

# Demonstrate drift detection using reversible DDL in the isolated test DB.
q("ALTER TABLE organizations ADD COLUMN bs_test_unregistered INT NULL")
try:
    result=q("CALL db_self_check(FALSE)")
    assert ct+"-V000-E013" in result and "bs_test_unregistered" in result and "FAIL" in result,result
    q("CALL db_assert_integrity(FALSE)", "E013")
finally:
    q("ALTER TABLE organizations DROP COLUMN bs_test_unregistered")
assert "PASS\t160\t1746\t0" in q("CALL db_self_check(FALSE)")
q("CALL db_assert_integrity(TRUE)")
assert q("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND table_type='BASE TABLE'")=="160"
print("PASS: schema drift detected and blocked; restored manifest passes")
print("DB self-test and stable error-code tests passed / DB-Selbstprüfung und Fehlercodes geprüft (024)")
