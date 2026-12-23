#!/usr/bin/env python3
"""MySQL integration checks / MySQL-Integrationstests.
Requires an empty migrated TEST database and mysql CLI. No production data.
Benötigt eine leere migrierte TEST-Datenbank und den mysql-Client. Keine Echtdaten.
"""
import os
import subprocess
import json

DB = os.environ.get("MYSQL_DATABASE", "betreuung_test")
assert DB.endswith("_test"), "Test database name must end with _test"
ARGS = ["mysql", "--batch", "--skip-column-names", "--host", os.environ.get("MYSQL_HOST", "127.0.0.1"),
        "--port", os.environ.get("MYSQL_PORT", "3306"), "--user", os.environ.get("MYSQL_USER", "root"), DB]
def query(sql, error=None):
    p = subprocess.run(ARGS, input="SET time_zone='+00:00';\n"+sql, text=True, capture_output=True)
    if error is not None:
        assert p.returncode and error in p.stderr, (error, p.returncode, p.stderr, p.stdout)
    else:
        assert p.returncode == 0, p.stderr
    return p.stdout.strip()
def uid(i):
    return f"10000000-0000-0000-0000-{i:012d}"
org,user,member,client,case,app,ref,root,octo,nov,future,other_org,other_client,other_case,other_ref,outsider = map(uid,range(1,17))
base=f"""INSERT INTO organizations VALUES ('{org}','Testbüro / Test office'),('{other_org}','Andere Organisation / Other organization');
INSERT INTO users(user_id,login_name) VALUES ('{user}','fictional-account');
INSERT INTO memberships VALUES ('{org}','{member}','{user}','tester'),('{other_org}','{outsider}','{user}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Fiktive Person / Fictional person'),('{other_org}','{other_client}','Andere Testperson / Other test person');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall / Test case','open'),('{other_org}','{other_case}','{other_client}','Anderer Fall / Other case','open');
INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES ('{org}','{case}','{member}','application.write','2020-01-01');
INSERT INTO case_references VALUES ('{org}','{case}','{ref}','Testbehörde / Test authority','TEST-AZ-1001','2026-01-01',NULL),('{other_org}','{other_case}','{other_ref}','Testbehörde / Test authority','TEST-AZ-OTHER','2026-01-01',NULL);
INSERT INTO applications VALUES ('{org}','{case}','{app}','initial',1,NULL,NULL);"""
query(base)
def hash_of(id_):
    return f"(SELECT snapshot_hash FROM changes WHERE organization_id='{org}' AND case_id='{case}' AND application_id='{app}' AND change_id='{id_}')"
def call(id_, prev, date, cents, actor=member, reference=ref, expected=None, organization=org, case_id=case):
    prev_sql = "NULL" if prev is None else f"'{prev}'"
    expected_sql = "NULL" if prev is None else (hash_of(prev) if expected is None else expected)
    return f"SET @expected_hash={expected_sql}; CALL append_confirmed_change('{organization}','{case_id}','{app}','{id_}',{prev_sql},'{reference}','{date}','{actor}',@expected_hash,JSON_OBJECT('amount_cents',{cents}));"
def amount(date="2026-12-22"):
    return int(query(f"""SELECT JSON_EXTRACT(snapshot,'$.amount_cents') FROM changes
      WHERE organization_id='{org}' AND case_id='{case}' AND application_id='{app}' AND effective_from<='{date}'
      ORDER BY effective_from DESC LIMIT 1;"""))
def count(table):
    assert table in ["changes","application_versions","audit_log"]
    return int(query(f"SELECT COUNT(*) FROM {table};"))
def unchanged(n, expected):
    assert count("changes")==count("application_versions")==count("audit_log")==n
    assert amount()==expected
assert query(call(root,None,"2026-09-01",20000))=="accepted"
unchanged(1,20000)
# November first: pending, no confirmed event. / November zuerst: wartend, kein bestätigtes Ereignis.
query(call(nov,octo,"2026-11-01",20000),"PENDING_PREDECESSOR")
unchanged(1,20000)
assert query(call(octo,root,"2026-10-01",10000))=="accepted"
unchanged(2,10000)
assert query(call(nov,octo,"2026-11-01",20000))=="accepted"
unchanged(3,20000)
assert amount("2026-10-15")==10000
assert query(call(octo,root,"2026-10-01",10000))=="duplicate"
unchanged(3,20000)
query(call(octo,root,"2026-10-01",9000),"EVENT_ID_CONFLICT")
query(call(uid(20),nov,"2026-12-01",9000,reference=other_ref),"REFERENCE_CONFLICT")
query(call(uid(21),nov,"2026-12-01",9000,expected="UNHEX(REPEAT('00',32))"),"PREDECESSOR_CONTENT_CONFLICT")
query(call(uid(22),nov,"2026-10-01",9000),"CHRONOLOGY_OR_BRANCH_CONFLICT")
query(call(uid(23),root,"2026-12-01",9000),"CHRONOLOGY_OR_BRANCH_CONFLICT")
query(call(uid(24),nov,"2026-12-01",9000,actor=outsider),"FORBIDDEN")
query(call(uid(25),nov,"2026-12-01",9000,organization=other_org,case_id=other_case),"UNKNOWN_APPLICATION")
unchanged(3,20000)
assert query(call(future,nov,"2027-01-01",30000))=="accepted"
unchanged(4,20000)
assert amount("2027-01-01")==30000
query(f"UPDATE changes SET effective_from='2026-01-01' WHERE change_id='{root}'","IMMUTABLE_HISTORY")
query(f"DELETE FROM changes WHERE change_id='{root}'","IMMUTABLE_HISTORY")
query(f"UPDATE application_versions SET revision=999 WHERE change_id='{root}'","IMMUTABLE_VERSION")
query(f"INSERT INTO cases VALUES ('{org}','{uid(30)}','{other_client}','cross tenant','open')","foreign key constraint fails")
unchanged(4,20000)
assert query("SELECT COUNT(*) FROM (SELECT domain_code,item_code FROM labels WHERE locale IN ('de','en') GROUP BY domain_code,item_code HAVING COUNT(*)<>2) t;")=="0"
print("PASS: history, duplicate/conflict, reference, predecessor, access, date, atomicity counters, tenant FK, translations / Historie, Konflikte, Rechte, Gültigkeit, Integrität, Übersetzungen")
