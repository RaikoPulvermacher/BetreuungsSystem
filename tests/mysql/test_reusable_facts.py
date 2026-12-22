#!/usr/bin/env python3
"""Reusable facts: fictional data and isolated test database only."""
import os,subprocess
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error: assert p.returncode and error in p.stderr,(error,p.stderr)
    else: assert p.returncode==0,p.stderr
    return p.stdout.strip()
def u(i):return f"90000000-0000-0000-0000-{i:012d}"
org,user,actor,client,case1,case2,other_client,case3,otheruser,otheractor,app1,app2,series,inc,casefact,template,fill,authority,otherorg,otherclient,othercase=map(u,range(1,22))
assert q("SELECT COUNT(*) FROM form_reuse_policies;")=="29"
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro'),('{otherorg}','Fremdbüro');
INSERT INTO users(user_id,login_name) VALUES ('{user}','facts-test'),('{otheruser}','facts-test-restricted');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester'),('{org}','{otheractor}','{otheruser}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testperson'),('{org}','{other_client}','Andere Testperson'),('{otherorg}','{otherclient}','Fremdperson');
INSERT INTO cases VALUES ('{org}','{case1}','{client}','Fall eins','open'),('{org}','{case2}','{client}','Fall zwei','open'),('{org}','{case3}','{other_client}','Anderer Klient','open'),('{otherorg}','{othercase}','{otherclient}','Fremdfall','open');
INSERT INTO applications VALUES ('{org}','{case1}','{app1}','initial',1,NULL,NULL),('{org}','{case2}','{app2}','renewal',1,NULL,NULL);
INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES
('{org}','{case1}','{actor}','facts.confirm','2020-01-01'),('{org}','{case1}','{actor}','facts.share','2020-01-01'),('{org}','{case1}','{actor}','facts.read','2020-01-01'),
('{org}','{case2}','{actor}','facts.read','2020-01-01'),('{org}','{case2}','{otheractor}','facts.read','2020-01-01'),('{org}','{case3}','{actor}','facts.read','2020-01-01');
INSERT INTO authorities(authority_id,authority_type,official_name,source_url,checked_at) VALUES ('{authority}','jobcenter','Fiktives Amt','https://example.invalid',UTC_TIMESTAMP());
INSERT INTO form_template_versions(template_id,form_code,version_label,source_pdf_url,pdf_storage_ref,pdf_sha256,fetched_at,page_count,render_mode) VALUES ('{template}','sgb2_ha','Fiktiv','https://example.invalid/form','fictional-template',UNHEX(SHA2('fictional facts source',256)),UTC_TIMESTAMP(),1,'acroform');
INSERT INTO form_template_fields(template_id,field_code,render_mode,data_key,data_type,label_de,label_en,pdf_field_name) VALUES ('{template}','given','acroform','person.given_name','text','Vorname','Given name','test_given');
INSERT INTO form_template_approvals(organization_id,template_id,approved_by) VALUES ('{org}','{template}','{actor}');
INSERT INTO form_fill_revisions(organization_id,case_id,application_id,fill_id,revision,template_id,field_values,recorded_by) VALUES ('{org}','{case1}','{app1}','{fill}',1,'{template}','{{"given":"Muster"}}','{actor}');
""")
def st(s):return "NULL" if s is None else "'"+str(s)+"'"
def create(s,key,sc=None,ap=None,auth=None,pf=None,pu=None,who=actor,source=case1,error=None):
    vals=[org,client,s,key,who,source,sc,ap,auth,pf,pu]
    return q("CALL create_client_fact_series("+",".join(map(st,vals))+");",error)
def append(s,rev,eff,value,until=None,status="confirmed",source=case1,who=actor,sourceapp=None,sourcefill=None,sourcerev=None,sourcefield=None,error=None):
    vals=[org,client,s,rev,who,eff,until,status,value,source,sourceapp,sourcefill,sourcerev,sourcefield]
    return q("CALL append_client_fact("+",".join(map(st,vals))+");",error)
def read(s,asof,case=case2,person=client,who=actor,app=None,auth=None,pf=None,pu=None,error=None):
    vals=[org,person,s,who,case,app,auth,pf,pu,asof]
    return q("CALL get_client_fact_as_of("+",".join(map(st,vals))+");",error)
create(series,"person.given_name")
append(series,0,"2026-01-01",'"Falsch"',sourceapp=app1,sourcefill=fill,sourcerev=1,sourcefield="given",error="FACT_SOURCE_INVALID")
assert append(series,0,"2026-01-01",'"Muster"',sourceapp=app1,sourcefill=fill,sourcerev=1,sourcefield="given")=="1"
assert '"Muster"' in read(series,"2026-03-01",app=app2)
read(series,"2026-03-01",who=otheractor,error="FACT_SOURCE_FORBIDDEN")
read(series,"2026-03-01",app=app1,error="FACT_FORBIDDEN")
create(u(30),"person.birth_date",who=otheractor,source=case2,error="FACT_FORBIDDEN")
create(u(30),"person.birth_date")
append(u(30),0,"2026-01-01",'"kein Datum"',error="FACT_INVALID_DATE")
append(u(30),0,"2026-01-01",'"1990-01-01"')
assert '"1990-01-01"' in read(u(30),"2026-03-01")
read(series,"2026-03-01",case=case3,person=other_client,error="FACT_CONTEXT_MISMATCH")
read(series,"2026-03-01",case=case3,error="FACT_FORBIDDEN")
append(series,0,"2026-02-01",'"Neu"',error="FACT_REVISION_CONFLICT")
append(series,1,"2026-11-01",'"Neu"')
append(series,2,"2026-03-01",'"Altimport"')
assert '"Neu"' in read(series,"2026-12-01")
assert '"Muster"' in read(series,"2026-02-01")
assert '"Altimport"' in read(series,"2026-06-01")
append(series,3,"2027-01-01",None,status="withdrawn")
assert read(series,"2027-01-01")=="NO_CURRENT_VALUE"
append(series,4,"2027-02-01",'"Zeitwert"',until="2027-02-28")
assert read(series,"2027-03-01")=="NO_CURRENT_VALUE"
create(inc,"finance.income_minor",sc=case1,pf="2026-11-01",pu="2026-11-30")
append(inc,0,"2026-11-01",'"12345"',error="FACT_INVALID_VALUE")
append(inc,0,"2026-11-01","12345")
assert "12345" in read(inc,"2026-12-01",case=case1,pf="2026-11-01",pu="2026-11-30")
read(inc,"2026-12-01",case=case1,pf="2026-12-01",pu="2026-12-31",error="FACT_CONTEXT_MISMATCH")
read(inc,"2026-12-01",case=case2,pf="2026-11-01",pu="2026-11-30",error="FACT_CONTEXT_MISMATCH")
create(casefact,"benefit.bg_number",sc=case1,auth=authority)
append(casefact,0,"2026-01-01",'"TEST-BG"')
assert "TEST-BG" in read(casefact,"2026-12-01",case=case1,auth=authority)
read(casefact,"2026-12-01",case=case1,error="FACT_CONTEXT_MISMATCH")
q(f"UPDATE client_fact_revisions SET value_json='1' WHERE series_id='{series}';","IMMUTABLE_FACT_HISTORY")
assert q(f"SELECT JSON_UNQUOTE(JSON_EXTRACT(field_values,'$.given')) FROM form_fill_revisions WHERE fill_id='{fill}';")=="Muster"
print("PASS: verified form-to-fact reuse, same client across cases, source/target grants, time/context and types, withdrawal, conflict and immutable original / Wiederverwendung, Fallrechte, Gültigkeit, Kontext und Historie")
