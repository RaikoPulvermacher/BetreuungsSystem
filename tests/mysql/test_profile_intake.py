#!/usr/bin/env python3
"""Extended profile and intake; exclusively fictitious fixtures."""
import os,subprocess
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error: assert p.returncode and error in p.stderr,(error,p.stderr,sql)
    else: assert p.returncode==0,(p.stderr,sql)
    return p.stdout.strip()
def u(i):return f"91000000-0000-0000-0000-{i:012d}"
org,user,actor,otheruser,otheractor,client,case,otherclient,othercase,doc,otherdoc,authority,court,order,record,notice,account,entry,question,extract=map(u,range(1,21))
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro Profil');
INSERT INTO users(user_id,login_name) VALUES ('{user}','profile-test'),('{otheruser}','profile-denied');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester'),('{org}','{otheractor}','{otheruser}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testprofil'),('{org}','{otherclient}','Fremdprofil');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall','open'),('{org}','{othercase}','{otherclient}','Fremdfall','open');
INSERT INTO documents(organization_id,case_id,document_id,storage_ref) VALUES ('{org}','{case}','{doc}','fictional-profile-source'),('{org}','{othercase}','{otherdoc}','fictional-other-source');
INSERT INTO authorities(authority_id,authority_type,official_name,source_url,checked_at) VALUES ('{authority}','jobcenter','Fiktives Amt Profil','https://example.invalid',UTC_TIMESTAMP()),('{court}','guardianship_court','Fiktives Gericht Profil','https://example.invalid',UTC_TIMESTAMP());
""")
for perm in ['health.write','health.read','profile.write','benefits.write','household.write','workflow.write','correspondence.write','contracts.write','finance.ledger.write','guardianship.verify','guardianship.intake.write','guardianship.notice.approve']:
    q(f"INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES ('{org}','{case}','{actor}','{perm}','2020-01-01')")
def version(table,cols,values,rev=1,who=actor,date='2024-01-01',source=None,error=None,rec=record):
    source_sql="NULL" if source is None else "'"+source+"'"
    return q(f"INSERT INTO {table}(organization_id,case_id,client_id,record_id,revision,valid_from,recorded_by,source_document_id,{cols}) VALUES ('{org}','{case}','{client}','{rec}',{rev},'{date}','{who}',{source_sql},{values})",error)
version('client_network_versions','role_code,contact_name',"'psychiatrist','Fiktive Praxis'",who=otheractor,error='PROFILE_WRITE_FORBIDDEN')
version('client_network_versions','role_code,contact_name',"'psychiatrist','Fiktive Praxis'")
version('client_network_versions','role_code,contact_name',"'psychologist','Andere Praxis'",rev=2,date='2025-01-01')
version('client_network_versions','role_code,contact_name',"'psychologist','Alter Import'",rev=3,date='2024-02-01')
version('client_health_condition_versions','condition_kind,condition_label,evidence_status,condition_status',"'impairment','Fiktive Einschränkung','self_reported','current'")
version('client_health_condition_versions','condition_kind,condition_label,evidence_status,condition_status',"'diagnosis','Fiktiv','clinical_document','current'",rev=2,source=otherdoc,error='foreign key constraint fails')
version('client_disability_decision_versions','decision_state,gdb,decision_date,authority_id',f"'recognized',40,'2024-01-01','{authority}'",source=doc)
version('client_disability_decision_versions','decision_state,gdb,decision_date,authority_id',f"'recognized',45,'2024-01-01','{authority}'",rev=2,source=doc,error='Check constraint')
version('client_disability_decision_versions','decision_state,gdb,decision_date,authority_id',f"'recognized',40,'2024-01-01','{authority}'",rev=2,error='Check constraint')
q(f"INSERT INTO client_disability_decision_marks(organization_id,case_id,client_id,record_id,revision,mark_code,recorded_by) VALUES ('{org}','{case}','{client}','{record}',1,'G','{actor}')")
version('client_care_grade_versions','decision_state,care_grade,decision_date,authority_id',f"'recognized',2,'2024-01-01','{authority}'",source=doc)
version('client_employment_versions','status_code',"'not_employed'")
version('client_benefit_versions','program_code,benefit_status,authority_id',f"'sgb12_basic','granted','{authority}'",source=doc)
version('client_benefit_versions','program_code,benefit_status',"'sgb11_care','pending'",rec=u(21))
out=q(f"CALL get_case_health_profile('{org}','{case}','{actor}','2025-06-01')")
assert 'Andere Praxis' in out and 'Alter Import' not in out and 'Fiktive Einschränkung' in out and '\tG\t' in out,out
q(f"CALL get_case_health_profile('{org}','{case}','{otheractor}','2025-06-01')",'HEALTH_READ_FORBIDDEN')
q(f"UPDATE client_network_versions SET contact_name='Changed' WHERE organization_id='{org}'",'IMMUTABLE_PROFILE_HISTORY')
q(f"""INSERT INTO client_financial_accounts(organization_id,case_id,client_id,account_id,account_label,valid_from,recorded_by) VALUES ('{org}','{case}','{client}','{account}','Fiktivkonto','2024-01-01','{actor}');
INSERT INTO client_ledger_entries(organization_id,case_id,client_id,account_id,entry_id,booked_on,amount_minor,external_reference,recorded_by) VALUES ('{org}','{case}','{client}','{account}','{entry}','2024-01-01',100,'test-ref','{actor}');
""")
q(f"INSERT INTO client_ledger_entries(organization_id,case_id,client_id,account_id,entry_id,booked_on,amount_minor,reverses_entry_id,recorded_by) VALUES ('{org}','{case}','{client}','{account}','{u(22)}','2024-01-02',-99,'{entry}','{actor}')",'LEDGER_REVERSAL_INVALID')
q(f"INSERT INTO client_ledger_entries(organization_id,case_id,client_id,account_id,entry_id,booked_on,amount_minor,reverses_entry_id,recorded_by) VALUES ('{org}','{case}','{client}','{account}','{u(22)}','2024-01-02',-100,'{entry}','{actor}')")
q(f"""INSERT INTO court_order_revisions(organization_id,client_id,case_id,order_id,revision,guardian_membership_id,court_authority_id,source_document_id,court_reference,decision_kind,decision_date,effective_from,recorded_by) VALUES ('{org}','{client}','{case}','{order}',1,'{actor}','{court}','{doc}','fictional','appointment','2024-01-01','2024-01-01','{actor}');
INSERT INTO court_order_scopes(organization_id,client_id,order_id,revision,scope_code,ordered_wording) VALUES ('{org}','{client}','{order}',1,'authorities','Fiktive Behördenangelegenheiten');
INSERT INTO court_extraction_candidates(organization_id,case_id,client_id,candidate_id,revision,source_document_id,document_kind,extraction_method,candidate_fields,status,recorded_by) VALUES ('{org}','{case}','{client}','{extract}',1,'{doc}','order','ocr','{{"court_reference":"fictional"}}','pending','{actor}');
INSERT INTO case_intake_question_versions(organization_id,case_id,client_id,item_id,revision,question_code,status,collection_channel,reason,recorded_by) VALUES ('{org}','{case}','{client}','{question}',1,'health_network','missing','private_pdf','Fiktive Nachfrage','{actor}');
""")
def notify(rev,status,error=None,sent=False):
    delivery=",transmission_reference,sent_at" if sent else ""
    delivery_vals=",'test-only',UTC_TIMESTAMP()" if sent else ""
    return q(f"INSERT INTO case_guardian_notice_versions(organization_id,case_id,client_id,notice_id,revision,authority_id,order_id,order_revision,scope_code,purpose,necessity_reason,data_minimization_reviewed,status,recorded_by{delivery}) VALUES ('{org}','{case}','{client}','{notice}',{rev},'{authority}','{order}',1,'authorities','Fiktiver Nachweis','Fiktive Notwendigkeit',1,'{status}','{actor}'{delivery_vals})",error)
notify(1,'proposed')
notify(2,'approved','NOTICE_APPROVAL_FORBIDDEN')
q(f"INSERT INTO court_order_verifications(organization_id,client_id,order_id,revision,verified_by) VALUES ('{org}','{client}','{order}',1,'{actor}')")
notify(2,'sent','NOTICE_PRIOR_APPROVAL_REQUIRED',True)
notify(2,'approved')
notify(3,'sent',sent=True)
print('Profile and intake consistency tests passed / Profil und Aufnahme geprüft')
