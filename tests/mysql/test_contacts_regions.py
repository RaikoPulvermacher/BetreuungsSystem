#!/usr/bin/env python3
"""Region/contact integration / Regionen-Kontakt-Integration. Fictional data only."""
import os
import subprocess
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error: assert p.returncode and error in p.stderr,(error,p.stderr)
    else: assert p.returncode==0,p.stderr
    return p.stdout.strip()
def u(i):return f"30000000-0000-0000-0000-{i:012d}"
org,user,actor,client,case,app,ref,phone,mail,old_address,new_address,office,assignment,other_org,other_client,other_case,other_ref=map(u,range(1,18))
assert q("SELECT COUNT(*) FROM regions WHERE region_type='state';")=="16"
by=q("SELECT region_id FROM regions WHERE region_code='DE-BY';")
he=q("SELECT region_id FROM regions WHERE region_code='DE-HE';")
q(f"""INSERT INTO organizations VALUES ('{org}','Testbüro / Test office'),('{other_org}','Fremdbüro / Other office');
INSERT INTO users(user_id,login_name) VALUES ('{user}','contact-test');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testperson'),('{other_org}','{other_client}','Andere Testperson');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall','open'),('{other_org}','{other_case}','{other_client}','Fremdfall','open');
INSERT INTO case_references VALUES ('{org}','{case}','{ref}','Fiktives Amt','TEST-AZ','2026-01-01',NULL),('{other_org}','{other_case}','{other_ref}','Fremdes Amt','TEST-OTHER','2026-01-01',NULL);
INSERT INTO applications VALUES ('{org}','{case}','{app}','initial',1,NULL,NULL);
INSERT INTO client_contacts(organization_id,client_id,contact_id,channel,contact_value,valid_from) VALUES
('{org}','{client}','{phone}','mobile','+4915000000000','2026-01-01'),('{org}','{client}','{mail}','email','test@example.invalid','2026-01-01');
INSERT INTO client_addresses(organization_id,client_id,address_id,region_id,locality,valid_from,valid_until) VALUES
('{org}','{client}','{old_address}','{by}','Fiktivort A','2026-01-01','2026-09-30'),
('{org}','{client}','{new_address}','{he}','Fiktivort B','2026-10-01',NULL);
INSERT INTO authorities(authority_id,authority_type,official_name,source_url,checked_at) VALUES
('{office}','jobcenter','Fiktives Jobcenter / Fictional jobcenter','https://example.invalid/test-authority',UTC_TIMESTAMP());
INSERT INTO authority_regions VALUES ('{office}','{by}','2026-01-01',NULL,'https://example.invalid/test-authority');
INSERT INTO case_authorities(organization_id,case_id,assignment_id,authority_id,reference_id,purpose_code,valid_from,confirmed_by)
VALUES ('{org}','{case}','{assignment}','{office}','{ref}','benefit_application','2026-01-01','{actor}');
INSERT INTO application_authorities VALUES ('{org}','{case}','{app}','{assignment}','2026-01-01',NULL);
""")
assert q(f"SELECT COUNT(*) FROM client_contacts WHERE client_id='{client}';")=="2"
q(f"INSERT INTO client_contacts(organization_id,client_id,contact_id,channel,contact_value,valid_from) VALUES ('{org}','{other_client}','{u(40)}','email','test@example.invalid','2026-01-01');","foreign key constraint fails")
q(f"INSERT INTO client_addresses(organization_id,client_id,address_id,valid_from,valid_until) VALUES ('{org}','{client}','{u(41)}','2026-01-01','2025-01-01');","Check constraint")
q(f"INSERT INTO case_authorities(organization_id,case_id,assignment_id,authority_id,reference_id,purpose_code,valid_from,confirmed_by) VALUES ('{org}','{case}','{u(42)}','{office}','{other_ref}','benefit_application','2026-01-01','{actor}');","foreign key constraint fails")
q(f"INSERT INTO application_authorities VALUES ('{org}','{case}','{u(90)}','{assignment}','2026-01-01',NULL);","foreign key constraint fails")
assert q(f"SELECT r.region_code FROM client_addresses a JOIN regions r ON r.region_id=a.region_id WHERE a.organization_id='{org}' AND a.client_id='{client}' AND a.valid_from<='2026-12-22' AND (a.valid_until IS NULL OR a.valid_until>='2026-12-22');")=="DE-HE"
# Moving does not silently change the explicitly stored destination / Umzug ändert die Zuordnung nicht automatisch.
assert q(f"SELECT authority_id FROM case_authorities WHERE organization_id='{org}' AND case_id='{case}';")==office
assert q("SELECT COUNT(*) FROM (SELECT domain_code,item_code FROM labels WHERE domain_code IN ('contact_channel','region_type','authority_type') AND locale IN ('de','en') GROUP BY domain_code,item_code HAVING COUNT(*)<>2) t;")=="0"
print("PASS: 16 states, multiple contacts, tenant FK, date interval, reference and application FK, residence vs authority, bilingual labels / 16 Länder, Kontakte, Falltrennung, Zeiträume, Zuordnung, Übersetzungen")
