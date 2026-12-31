"""REV-20261231-003: new append-only audit guards after migration 027."""
import os
import pathlib
import sys
import uuid
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2] / "scripts"))
from db_preflight import mysql

db = os.environ.get("MYSQL_DATABASE", "")
assert db.endswith("_test")
def q(sql, error=None):
    result = mysql(db, sql)
    if error:
        assert result.returncode != 0 and error in result.stderr, result.stderr
    else:
        assert result.returncode == 0, result.stderr
    return result.stdout.strip()

org, user, actor, client, case = [str(uuid.uuid4()) for _ in range(5)]
q(f"""INSERT INTO organizations VALUES ('{org}','Review fixture');
INSERT INTO users(user_id,login_name) VALUES ('{user}','review-{user}');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Review fixture');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Audit review','open');
INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code)
VALUES ('{org}','{case}','{actor}','review.before','accepted');""")
target = f"organization_id='{org}' AND case_id='{case}'"
code = "BS-M001-T016-V000-E012"
q(f"UPDATE audit_log SET action_code='review.tampered' WHERE {target}", code)
q(f"DELETE FROM audit_log WHERE {target}", code)
assert q(f"SELECT action_code FROM audit_log WHERE {target}") == "review.before"
assert q("SELECT COUNT(*) FROM db_integrity_objects WHERE object_kind='TRIGGER' AND object_scope='audit_log' AND object_name IN ('audit_log_no_update','audit_log_no_delete')") == "2"
q("CALL db_assert_integrity(TRUE)")
print("PASS REV-20261231-003: insert accepted; update/delete rejected; old record and registered schema intact")
