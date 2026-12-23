#!/usr/bin/env python3
"""Dynamic multilingual MySQL pilot / Dynamischer Sprachtest. Fictional data only."""
import os
import subprocess

DB = os.environ.get("MYSQL_DATABASE", "betreuung_test")
assert DB.endswith("_test")
ARGS = ["mysql", "--default-character-set=utf8mb4", "--batch", "--skip-column-names",
        "--host", os.environ.get("MYSQL_HOST", "127.0.0.1"),
        "--port", os.environ.get("MYSQL_PORT", "3306"),
        "--user", os.environ.get("MYSQL_USER", "root"), DB]

def q(sql, error=None):
    p = subprocess.run(ARGS, input="SET NAMES utf8mb4;\n"+sql,
                       encoding="utf-8", capture_output=True)
    if error:
        assert p.returncode and error in p.stderr, (error, p.stderr)
    else:
        assert p.returncode == 0, p.stderr
    return p.stdout.strip()

assert q("SELECT locale_code FROM supported_locales ORDER BY locale_code;") == "de\nen\nru"
assert q("SELECT COUNT(*) FROM labels WHERE locale='ru';") == "35"
assert q("SELECT COUNT(*) FROM (SELECT domain_code,item_code FROM labels GROUP BY domain_code,item_code HAVING COUNT(*)<>3) t;") == "0"
assert q("SELECT COUNT(*) FROM localized_labels WHERE requested_locale='ru' AND resolved_locale='ru';") == "35"
assert q("SELECT native_name FROM supported_locales WHERE locale_code='ru';") == "Русский"

uid = "15000000-0000-0000-0000-000000000001"
oid = "15000000-0000-0000-0000-000000000002"
cid = "15000000-0000-0000-0000-000000000003"
case = "15000000-0000-0000-0000-000000000004"
q(f"""INSERT INTO users(user_id,login_name) VALUES ('{uid}','locale-test-fictional');
INSERT INTO organizations VALUES ('{oid}','Fictional locale office');
INSERT INTO clients VALUES ('{oid}','{cid}','Вымышленная персона');
INSERT INTO cases(organization_id,case_id,client_id,title,case_status) VALUES ('{oid}','{case}','{cid}','Fictional case','open');""")
def displayed():
    return q(f"""SELECT c.case_id,c.client_id,c.case_status,l.label
       FROM cases c JOIN users u ON u.user_id='{uid}'
       JOIN localized_labels l ON l.domain_code='case_status'
        AND l.item_code=c.case_status AND l.requested_locale=u.preferred_locale
       WHERE c.organization_id='{oid}' AND c.case_id='{case}';""")
prefix=f"{case}\t{cid}\topen\t"
assert displayed() == prefix+"Offen"
q(f"UPDATE users SET preferred_locale='en' WHERE user_id='{uid}';")
assert displayed() == prefix+"Open"
q(f"UPDATE users SET preferred_locale='ru' WHERE user_id='{uid}';")
assert displayed() == prefix+"Открыто"
assert q(f"SELECT display_name FROM clients WHERE client_id='{cid}';") == "Вымышленная персона"
assert q(f"SELECT COUNT(*) FROM clients WHERE client_id='{cid}';") == "1"
q(f"UPDATE users SET preferred_locale='xx-unregistered' WHERE user_id='{uid}';","foreign key constraint fails")
q("INSERT INTO labels VALUES ('case_status','open','xx-unregistered','Invalid');","foreign key constraint fails")
assert displayed() == prefix+"Открыто"

# Bulgarian is test-only and rolled back. Adding a language takes INSERT, not ALTER.
# Bulgarian here demonstrates missing translation fallback and then live lookup.
result = q("""START TRANSACTION;
INSERT INTO supported_locales VALUES ('bg','Български');
SELECT resolved_locale,label FROM localized_labels
 WHERE domain_code='case_status' AND item_code='open' AND requested_locale='bg';
INSERT INTO labels VALUES ('case_status','open','bg','Отворено');
SELECT resolved_locale,label FROM localized_labels
 WHERE domain_code='case_status' AND item_code='open' AND requested_locale='bg';
ROLLBACK;""")
assert result == "de\tOffen\nbg\tОтворено"
assert q("SELECT COUNT(*) FROM supported_locales WHERE locale_code='bg';") == "0"
assert q("SELECT COUNT(*) FROM labels WHERE locale='bg';") == "0"
print("PASS: dynamic locales, 35 Russian labels, same case/person/status in DE/EN/RU, Cyrillic data round-trip, unknown locale rejected, Bulgarian INSERT and German fallback rolled back")
print("DE: Offen | EN: Open | RU: Открыто")
