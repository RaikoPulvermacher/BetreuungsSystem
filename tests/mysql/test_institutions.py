#!/usr/bin/env python3
"""Configurable institutions / Konfigurierbare Institutionen. Fictional data only."""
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
def u(i):return f"50000000-0000-0000-0000-{i:012d}"
org,user,actor,client,case,app,office,assignment,other_case,other_client,other_app,new_office=map(u,range(1,13))
assert int(q("SELECT COUNT(*) FROM institution_types;"))>=28
assert q("SELECT COUNT(*) FROM institution_types WHERE type_code IN ('jobcenter','health_insurer','pension_insurance');")=="3"
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro / Fictional office');
INSERT INTO users(user_id,login_name) VALUES ('{user}','institution-test');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testperson'),('{org}','{other_client}','Andere Testperson');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall','open'),('{org}','{other_case}','{other_client}','Fremdfall','open');
INSERT INTO applications VALUES ('{org}','{case}','{app}','initial',1,NULL,NULL),('{org}','{other_case}','{other_app}','initial',1,NULL,NULL);
INSERT INTO institution_types(type_code,label_de,label_en) VALUES ('fictional_provider','Fiktiver Träger','Fictional provider');
INSERT INTO authorities(authority_id,authority_type,official_name,source_url,checked_at) VALUES
('{office}','health_insurer','Fiktive Kasse','https://example.invalid/kasse',UTC_TIMESTAMP()),
('{new_office}','fictional_provider','Fiktiver Anbieter','https://example.invalid/anbieter',UTC_TIMESTAMP());
INSERT INTO case_authorities(organization_id,case_id,assignment_id,authority_id,purpose_code,valid_from,confirmed_by)
VALUES ('{org}','{case}','{assignment}','{office}','test','2026-01-01','{actor}');
INSERT INTO application_authorities VALUES ('{org}','{case}','{app}','{assignment}','2026-01-01',NULL);
INSERT INTO institution_field_definitions(type_code,field_code,definition_revision,field_scope,value_type,label_de,label_en)
VALUES ('fictional_provider','custom_value',1,'case','integer','Testzahl','Test number'),
('health_insurer','custom_flag',1,'case','boolean','Testmerkmal','Test flag');
""")
assert q("SELECT COUNT(*) FROM institution_field_definitions WHERE field_code='custom_value';")=="1"
q(f"INSERT INTO authorities(authority_id,authority_type,official_name,source_url,checked_at) VALUES ('{u(40)}','unknown_type','Test','https://example.invalid',UTC_TIMESTAMP());","foreign key constraint fails")
def insert(field,scope,kind,rev,cols,vals,application="NULL",linked="NULL",case_id=case,authority=office,type_code="health_insurer",error=None):
    return q(f"""INSERT INTO institution_field_values(organization_id,case_id,assignment_id,authority_id,type_code,field_code,definition_revision,field_scope,value_type,application_id,app_linked_from,value_revision,recorded_by,{cols})
VALUES ('{org}','{case_id}','{assignment}','{authority}','{type_code}','{field}',1,'{scope}','{kind}',{application},{linked},{rev},'{actor}',{vals});""",error)
insert("insurance_reference","case","text",1,"text_value","'TEST-001'")
insert("insurance_reference","case","text",2,"text_value","'TEST-002'")
insert("insurance_reference","case","text",2,"text_value","'TEST-003'",error="Duplicate entry")
insert("insurance_reference","case","integer",3,"integer_value","1",error="foreign key constraint fails")
insert("insurance_reference","case","text",3,"integer_value","1",error="Check constraint")
insert("insurance_reference","case","text",3,"text_value","'TEST-003'",case_id=other_case,error="foreign key constraint fails")
insert("insurance_reference","case","text",3,"text_value","'TEST-003'",authority=new_office,error="foreign key constraint fails")
insert("custom_flag","case","boolean",1,"boolean_value","2",error="Check constraint")
insert("custom_flag","case","boolean",1,"boolean_value","1")
insert("request_category","application","choice",1,"choice_value","'cost_coverage'",f"'{app}'","'2026-01-01'")
insert("request_category","application","choice",2,"choice_value","'unknown'",f"'{app}'","'2026-01-01'",error="foreign key constraint fails")
insert("request_category","application","choice",2,"choice_value","'reimbursement'",f"'{other_app}'","'2026-01-01'",error="foreign key constraint fails")
assert q(f"SELECT text_value FROM institution_field_values WHERE field_code='insurance_reference' AND case_id='{case}' ORDER BY value_revision DESC LIMIT 1;")=="TEST-002"
q(f"UPDATE institution_field_values SET text_value='changed' WHERE case_id='{case}';","IMMUTABLE_FIELD_VALUE")
q(f"DELETE FROM institution_field_values WHERE case_id='{case}';","IMMUTABLE_FIELD_VALUE")
print("PASS: configurable institution types, typed fields, choices, case/application isolation, append-only values / Konfigurierbare Institutionen, typisierte Felder, Auswahlwerte, Fall-/Antragsbindung, Historie")
