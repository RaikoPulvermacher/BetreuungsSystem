#!/usr/bin/env python3
"""Fictitious privacy evidence, insurance identity and atomic field transfer."""
import os,subprocess
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error: assert p.returncode and error in p.stderr,(error,p.stderr,sql)
    else: assert p.returncode==0,(p.stderr,sql)
    return p.stdout.strip()
def u(i):return f"92000000-0000-0000-0000-{i:012d}"
org,user,actor,client,case,app,template,fill,series,doc,doctor,insurer,otherinsurer,court,order,review,policy1,policy2,policy3,otherclient,othercase,otheruser,otheractor=map(u,range(1,24))
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro Datenschutz');
INSERT INTO users(user_id,login_name) VALUES ('{user}','privacy-test'),('{otheruser}','privacy-denied');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester'),('{org}','{otheractor}','{otheruser}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testprofil'),('{org}','{otherclient}','Fremdprofil');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall','open'),('{org}','{othercase}','{otherclient}','Fremdfall','open');
INSERT INTO applications VALUES ('{org}','{case}','{app}','initial',1,NULL,NULL);
INSERT INTO documents(organization_id,case_id,document_id,storage_ref) VALUES ('{org}','{case}','{doc}','fictional-privacy-evidence');
INSERT INTO authorities(authority_id,authority_type,official_name,source_url,checked_at) VALUES ('{doctor}','medical_practice','Fiktive Arztpraxis','https://example.invalid',UTC_TIMESTAMP()),('{insurer}','insurance_other','Fiktiver Versicherer A','https://example.invalid',UTC_TIMESTAMP()),('{otherinsurer}','insurance_other','Fiktiver Versicherer B','https://example.invalid',UTC_TIMESTAMP()),('{court}','guardianship_court','Fiktives Gericht','https://example.invalid',UTC_TIMESTAMP());
INSERT INTO form_template_versions(template_id,form_code,version_label,source_pdf_url,pdf_storage_ref,pdf_sha256,fetched_at,page_count,render_mode) VALUES ('{template}','sgb2_ha','Fiktiv','https://example.invalid/form','fictional-transfer-template',UNHEX(SHA2('fictional transfer source',256)),UTC_TIMESTAMP(),1,'acroform');
INSERT INTO form_template_fields(template_id,field_code,render_mode,data_key,data_type,label_de,label_en,pdf_field_name) VALUES ('{template}','given','acroform','person.given_name','text','Vorname','Given name','given'),('{template}','surname','acroform','person.family_name','text','Nachname','Surname','surname');
INSERT INTO form_template_approvals(organization_id,template_id,approved_by) VALUES ('{org}','{template}','{actor}');
INSERT INTO form_fill_revisions(organization_id,case_id,application_id,fill_id,revision,template_id,field_values,recorded_by) VALUES ('{org}','{case}','{app}','{fill}',1,'{template}','{{"surname":"Bleibt"}}','{actor}');
""")
for perm in ['privacy.record','privacy.review','health.write','contracts.write','facts.confirm','facts.share','facts.read','forms.transfer','forms.sensitive.transfer','forms.transfer.resolve','guardianship.verify']:
    q(f"INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES ('{org}','{case}','{actor}','{perm}','2020-01-01')")
q(f"CALL create_client_fact_series('{org}','{client}','{series}','person.given_name','{actor}','{case}',NULL,NULL,NULL,NULL,NULL)")
def append(rev,value):
    q(f"""CALL append_client_fact('{org}','{client}','{series}',{rev},'{actor}','2025-01-01',NULL,'confirmed','"{value}"','{case}',NULL,NULL,NULL,NULL)""")
append(0,'Muster')
def transfer(event,trev,srev,action='auto',reason=None,field='given',who=actor,error=None):
    rs='NULL' if reason is None else "'"+reason+"'"
    return q(f"CALL transfer_verified_form_field('{org}','{case}','{client}','{app}','{fill}',{trev},'{series}',{srev},'{field}','2026-01-01','{who}','{u(event)}','{action}',{rs})",error)
assert transfer(30,1,1)=='copied\t2'
assert q(f"SELECT JSON_UNQUOTE(JSON_EXTRACT(field_values,'$.given')) FROM form_fill_revisions WHERE fill_id='{fill}' AND revision=2")=='Muster'
assert q(f"SELECT JSON_UNQUOTE(JSON_EXTRACT(field_values,'$.surname')) FROM form_fill_revisions WHERE fill_id='{fill}' AND revision=2")=='Bleibt'
assert transfer(31,2,1)=='matched\tNULL'
transfer(32,1,1,error='TRANSFER_TARGET_STALE')
transfer(32,2,1,field='surname',error='TRANSFER_CONTEXT_MISMATCH')
transfer(32,2,1,who=otheractor,error='TRANSFER_FORBIDDEN')
append(1,'Neu')
transfer(32,2,1,error='TRANSFER_SOURCE_STALE')
assert transfer(32,2,2)=='conflict_pending\tNULL'
q(f"INSERT INTO form_outputs(organization_id,case_id,application_id,fill_id,revision,document_id,pdf_sha256,generated_by) VALUES ('{org}','{case}','{app}','{fill}',2,'{doc}',UNHEX(SHA2('fictional output',256)),'{actor}')",'FORM_TRANSFER_CONFLICT_OPEN')
transfer(33,2,2,'keep_target',error='TRANSFER_REASON_REQUIRED')
transfer(33,2,2,'keep_target','   ',error='TRANSFER_REASON_REQUIRED')
assert transfer(33,2,2,'keep_target','Fiktiver Nachweis fuer bisherige Angabe')=='kept_target\tNULL'
transfer(34,2,2,'use_source','Fiktiv',error='TRANSFER_CONFLICT_NOT_OPEN')
append(2,'Neuer')
assert transfer(34,2,3)=='conflict_pending\tNULL'
assert transfer(35,2,3,'use_source','Fiktiver neuer Nachweis geprueft')=='used_source\t3'
assert q(f"SELECT JSON_UNQUOTE(JSON_EXTRACT(field_values,'$.given')) FROM form_fill_revisions WHERE fill_id='{fill}' AND revision=3")=='Neuer'
assert q(f"SELECT JSON_UNQUOTE(JSON_EXTRACT(field_values,'$.given')) FROM form_fill_revisions WHERE fill_id='{fill}' AND revision=2")=='Muster'
assert q(f"SELECT COUNT(*) FROM form_fill_revisions WHERE fill_id='{fill}'")== '3'
q(f"UPDATE form_transfer_events SET reason='Manipuliert' WHERE event_id='{u(33)}'",'IMMUTABLE_REVIEW_HISTORY')
assert q("SELECT COUNT(*) FROM form_reuse_policies WHERE data_key IN ('insurance.policy_number','insurance.claim_number') AND active=1")=='0'
for pol,provider,kind,subject in [(policy1,insurer,'pet_owner_liability','Fiktiver Hund 1'),(policy2,insurer,'personal_liability','Fiktive Person'),(policy3,otherinsurer,'pet_owner_liability','Fiktiver Hund 2')]:
    q(f"""INSERT INTO client_contract_versions(organization_id,case_id,client_id,record_id,revision,contract_kind,contract_label,authority_id,contract_reference,contract_status,valid_from,recorded_by) VALUES ('{org}','{case}','{client}','{pol}',1,'insurance','Testpolice','{provider}','TEST-{pol[-2:]}','active','2025-01-01','{actor}');
    INSERT INTO insurance_contract_details(organization_id,case_id,client_id,record_id,revision,insurance_code,insured_subject_kind,insured_subject_ref,recorded_by) VALUES ('{org}','{case}','{client}','{pol}',1,'{kind}','{'animal' if kind=='pet_owner_liability' else 'person'}','{subject}','{actor}');""")
assert q(f"SELECT COUNT(*) FROM insurance_contract_details WHERE organization_id='{org}'")== '3'
assert q(f"SELECT COUNT(DISTINCT c.authority_id) FROM insurance_contract_details i JOIN client_contract_versions c USING(organization_id,case_id,client_id,record_id,revision) WHERE i.organization_id='{org}' AND i.insurance_code='pet_owner_liability'")== '2'
q(f"INSERT INTO privacy_notice_records(organization_id,case_id,client_id,notice_id,notice_document_id,version_label,delivered_at,delivery_method,acknowledgement,recorded_by) VALUES ('{org}','{case}','{client}','{u(40)}','{doc}','Testversion',UTC_TIMESTAMP(),'paper','declined','{actor}')")
def disclosure(rec,rev,status,maker,cap,secrecy,withorder=False,withdoc=True,reason='Fiktiver Pruefvermerk',error=None):
    ordercols=",order_id,order_revision,scope_code,capacity_evidence" if withorder else ""
    ordervals=f",'{order}',1,'health','Fiktive Einzelfallfeststellung'" if withorder else ""
    evidence="'"+doc+"'" if withdoc else "NULL"
    return q(f"""INSERT INTO disclosure_review_versions(organization_id,case_id,client_id,review_id,revision,source_authority_id,purpose,data_categories,legal_basis_art6,legal_basis_art9,secrecy_basis,decision_maker,decision_capacity,evidence_document_id,validity_from,status,review_reason,recorded_by{ordercols}) VALUES ('{org}','{case}','{client}','{rec}',{rev},'{doctor}','fiktiver Zweck','fiktive Befundkategorie','Art 6(1)a','Art 9(2)a','{secrecy}','{maker}','{cap}',{evidence},'2025-01-01','{status}','{reason}','{actor}'{ordervals})""",error)
disclosure(review,1,'reviewed','client','capable','patient_release',withdoc=False,error='Check constraint')
disclosure(review,1,'reviewed','client','capable','patient_release')
disclosure(review,2,'revoked','client','capable','patient_release')
disclosure(review,3,'reviewed','client','capable','patient_release',error='PRIVACY_REVIEW_CONTEXT_CHANGED')
q(f"""INSERT INTO court_order_revisions(organization_id,client_id,case_id,order_id,revision,guardian_membership_id,court_authority_id,source_document_id,court_reference,decision_kind,decision_date,effective_from,recorded_by) VALUES ('{org}','{client}','{case}','{order}',1,'{actor}','{court}','{doc}','fictional','appointment','2024-01-01','2024-01-01','{actor}');
INSERT INTO court_order_scopes(organization_id,client_id,order_id,revision,scope_code,ordered_wording) VALUES ('{org}','{client}','{order}',1,'health','Fiktive Gesundheitssorge');""")
disclosure(u(41),1,'reviewed','guardian','not_capable_for_this_decision','representative_release',withorder=True,error='PRIVACY_SCOPE_UNVERIFIED')
q(f"INSERT INTO court_order_verifications(organization_id,client_id,order_id,revision,verified_by) VALUES ('{org}','{client}','{order}',1,'{actor}')")
disclosure(u(41),1,'reviewed','guardian','capable','representative_release',withorder=True,error='Check constraint')
disclosure(u(41),1,'reviewed','guardian','not_capable_for_this_decision','representative_release',withorder=True)
print('PASS: privacy evidence, separate insurance contracts, atomic transfer and mandatory conflict rationale / Datenschutz, Versicherungen und Konfliktprüfung')
