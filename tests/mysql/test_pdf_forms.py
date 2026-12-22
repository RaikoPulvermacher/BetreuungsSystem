#!/usr/bin/env python3
"""Official PDF form registry tests, no real PDFs or personal data."""
import os,subprocess
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error: assert p.returncode and error in p.stderr,(error,p.stderr)
    else: assert p.returncode==0,p.stderr
    return p.stdout.strip()
def u(i):return f"70000000-0000-0000-0000-{i:012d}"
org,user,actor,client,case,app,t1,t2,t3,fill,doc,org2,user2,actor2,client2,case2,app2,doc2=map(u,range(1,19))
assert int(q("SELECT COUNT(*) FROM form_families;"))>=18
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro'),('{org2}','Fremdbüro');
INSERT INTO users(user_id,login_name) VALUES ('{user}','form-test'),('{user2}','form-test-other');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester'),('{org2}','{actor2}','{user2}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testperson'),('{org2}','{client2}','Andere Testperson');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall','open'),('{org2}','{case2}','{client2}','Fremdfall','open');
INSERT INTO applications VALUES ('{org}','{case}','{app}','initial',1,NULL,NULL),('{org2}','{case2}','{app2}','initial',1,NULL,NULL);
INSERT INTO documents(organization_id,case_id,document_id,storage_ref) VALUES ('{org}','{case}','{doc}','fictional-output'),('{org2}','{case2}','{doc2}','other-output');
INSERT INTO form_template_versions(template_id,form_code,version_label,source_pdf_url,pdf_storage_ref,pdf_sha256,fetched_at,page_count,render_mode)
VALUES ('{t1}','sgb2_wba','TEST-v1','https://example.invalid/form1','fictional-template',UNHEX(SHA2('fictional v1',256)),UTC_TIMESTAMP(),2,'acroform'),
('{t2}','sgb2_wba','TEST-v2','https://example.invalid/form2','fictional-template-2',UNHEX(SHA2('fictional v2',256)),UTC_TIMESTAMP(),2,'overlay'),
('{t3}','sgb2_wba','TEST-v3','https://example.invalid/form3','fictional-template-3',UNHEX(SHA2('fictional v3',256)),UTC_TIMESTAMP(),2,'unsupported');
""")
def approve(t,error=None):
    return q(f"INSERT INTO form_template_approvals(organization_id,template_id,approved_by) VALUES ('{org}','{t}','{actor}');",error)
approve(t1,"FORM_TEMPLATE_UNREADY")
approve(t3,"FORM_TEMPLATE_UNREADY")
q(f"""INSERT INTO form_template_fields(template_id,field_code,render_mode,data_key,data_type,label_de,label_en,field_owner,required_flag,pdf_field_name) VALUES
('{t1}','given','acroform','person.given_name','text','Vorname','Given name','applicant',1,'test_given'),
('{t1}','alone','acroform','housing.lives_alone','boolean','Allein','Alone','applicant',0,'test_alone'),
('{t1}','office','acroform',NULL,'text','Nur Amt','Office only','authority',0,'test_office'),
('{t1}','signature','acroform',NULL,'text','Unterschrift','Signature','signature',0,'test_signature');
""")
q(f"INSERT INTO form_template_fields(template_id,field_code,render_mode,data_key,data_type,label_de,label_en,pdf_field_name) VALUES ('{t1}','bad','acroform','person.given_name','date','Test','Test','test');","foreign key constraint fails")
q(f"INSERT INTO form_template_fields(template_id,field_code,render_mode,data_type,label_de,label_en,page_no,x_pt,y_pt,width_pt,height_pt) VALUES ('{t2}','overlay','overlay','text','Test','Test',3,10,10,20,20);","FORM_PAGE_OUT_OF_RANGE")
q(f"INSERT INTO form_template_fields(template_id,field_code,render_mode,data_type,label_de,label_en,page_no,x_pt,y_pt,width_pt,height_pt) VALUES ('{t2}','overlay','overlay','text','Test','Test',2,10,10,20,20);")
approve(t1)
q(f"INSERT INTO form_template_fields(template_id,field_code,render_mode,data_type,label_de,label_en,pdf_field_name) VALUES ('{t1}','extra','acroform','text','Test','Test','extra');","FORM_MAPPING_SEALED")
def insert(rev,values,t=t1,organization=org,case_id=case,application=app,who=actor,error=None):
    return q(f"""INSERT INTO form_fill_revisions(organization_id,case_id,application_id,fill_id,revision,template_id,field_values,recorded_by) VALUES ('{organization}','{case_id}','{application}','{fill}',{rev},'{t}','{values}','{who}');""",error)
insert(1,'{"given":"Testperson","alone":true}')
insert(2,'{"given":"Testperson","alone":"true"}',error="FORM_FIELD_INVALID")
insert(2,'{"office":"Test"}',error="FORM_FIELD_INVALID")
insert(2,'{"signature":"Test"}',error="FORM_FIELD_INVALID")
insert(2,'{"unknown":"Test"}',error="FORM_FIELD_INVALID")
insert(2,'{"overlay":"Test"}',t=t2,error="FORM_NOT_APPROVED")
insert(2,'{"given":"Test"}',organization=org2,case_id=case2,application=app2,who=actor2,error="FORM_NOT_APPROVED")
q(f"INSERT INTO form_outputs(organization_id,case_id,application_id,fill_id,revision,document_id,pdf_sha256,generated_by) VALUES ('{org}','{case}','{app}','{fill}',1,'{doc}',UNHEX(SHA2('fictional output',256)),'{actor}');")
q(f"INSERT INTO form_outputs(organization_id,case_id,application_id,fill_id,revision,document_id,pdf_sha256,generated_by) VALUES ('{org}','{case}','{app}','{fill}',1,'{doc2}',UNHEX(SHA2('fictional output',256)),'{actor}');","foreign key constraint fails")
q(f"UPDATE form_template_approvals SET withdrawn_at=UTC_TIMESTAMP(6) WHERE organization_id='{org}' AND template_id='{t1}';")
insert(2,'{"given":"Test"}',error="FORM_NOT_APPROVED")
q(f"UPDATE form_fill_revisions SET field_values='{{}}' WHERE fill_id='{fill}';","IMMUTABLE_FORM_HISTORY")
assert q(f"SELECT COUNT(*) FROM form_outputs WHERE document_id='{doc}';")=="1"
approve(t2)
insert(3,'{"overlay":"Test"}',t=t2)
print("PASS: official form catalog, version/hash, approved mappings, field owner and type, office/case separation, withdrawal and immutable outputs / Formularversionen, Felder, Freigaben, Falltrennung, Widerruf, Historie")
