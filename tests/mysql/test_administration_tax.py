#!/usr/bin/env python3
"""Open catalog and year-specific tax forms. Fictional data only."""
import os,subprocess
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error: assert p.returncode and error in p.stderr,(error,p.stderr)
    else: assert p.returncode==0,p.stderr
    return p.stdout.strip()
def u(i):return f"80000000-0000-0000-0000-{i:012d}"
org,user,actor,client,case,app25,app26,t1,t2,fill=map(u,range(1,11))
assert int(q("SELECT COUNT(*) FROM form_families;"))>=86
assert q("SELECT COUNT(*) FROM form_domains;")=="12"
assert q("SELECT COUNT(*) FROM legal_basis_catalog;")=="27"
assert q("SELECT COUNT(*) FROM form_family_institution_types WHERE form_code='sgb10_file_access';")=="10"
assert q("SELECT COUNT(*) FROM form_families WHERE period_policy='calendar_year' AND institution_type='tax_office';")=="11"
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro');
INSERT INTO users(user_id,login_name) VALUES ('{user}','tax-form-test');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testperson');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall','open');
INSERT INTO applications VALUES ('{org}','{case}','{app25}','tax',1,'2025-01-01','2025-12-31'),('{org}','{case}','{app26}','tax',1,'2026-01-01','2026-12-31');
INSERT INTO institution_types(type_code,label_de,label_en) VALUES ('future_fictional_office','Fiktive neue Stelle','Fictional new office');
INSERT INTO form_domains(domain_code,label_de,label_en) VALUES ('future_domain','Fiktiver Bereich','Fictional domain');
INSERT INTO legal_basis_catalog(law_code,label_de,label_en) VALUES ('fictional_law_tag','Fiktiver Tag','Fictional tag');
INSERT INTO form_families(form_code,institution_type,label_de,label_en) VALUES ('future_form','future_fictional_office','Fiktives Formular','Fictional form');
INSERT INTO form_family_domains VALUES ('future_form','future_domain');
INSERT INTO form_family_legal_bases VALUES ('future_form','fictional_law_tag');
INSERT INTO form_family_institution_types VALUES ('future_form','future_fictional_office'),('future_form','jobcenter');
""")
assert q("SELECT COUNT(*) FROM form_family_institution_types WHERE form_code='future_form';")=="2"
q("INSERT INTO form_family_legal_bases VALUES ('future_form','unknown_law');","foreign key constraint fails")
def template(t,code,year,error=None):
    return q(f"""INSERT INTO form_template_versions(template_id,form_code,version_label,source_pdf_url,pdf_storage_ref,pdf_sha256,fetched_at,page_count,render_mode,reporting_year) VALUES ('{t}','{code}','fictional','https://example.invalid/tax','fictional-file',UNHEX(SHA2('{t}',256)),UTC_TIMESTAMP(),1,'acroform',{year});""",error)
template(t1,"tax_n","NULL","FORM_REPORTING_YEAR_REQUIRED_OR_UNEXPECTED")
template(t1,"tax_n","2025")
template(t2,"sgb2_ha","2025","FORM_REPORTING_YEAR_REQUIRED_OR_UNEXPECTED")
q(f"INSERT INTO form_template_fields(template_id,field_code,render_mode,data_key,data_type,label_de,label_en,pdf_field_name) VALUES ('{t1}','gross','acroform','tax.gross_wage_minor','integer','Fiktives Feld','Fictional field','test_gross');")
q(f"INSERT INTO form_template_approvals(organization_id,template_id,approved_by) VALUES ('{org}','{t1}','{actor}');")
def fill_form(app,error=None):
    return q(f"""INSERT INTO form_fill_revisions(organization_id,case_id,application_id,fill_id,revision,template_id,field_values,recorded_by) VALUES ('{org}','{case}','{app}','{fill}',1,'{t1}','{{"gross":12345}}','{actor}');""",error)
fill_form(app26,"FORM_REPORTING_YEAR_MISMATCH")
fill_form(app25)
q("UPDATE form_families SET period_policy='none' WHERE form_code='tax_n';","FORM_PERIOD_POLICY_IN_USE")
assert q(f"SELECT COUNT(*) FROM client_module_events WHERE organization_id='{org}' AND module_code='tax_preparation';")=="0"
print("PASS: dynamic institution, form, domain and legal tags; multi-institution routing; tax year mismatch rejection and module default-off / Offene Kataloge, Mehrfachzuordnung, Steuerjahr und Modulfreigabe")
