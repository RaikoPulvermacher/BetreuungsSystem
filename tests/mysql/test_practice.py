#!/usr/bin/env python3
"""Practice migrations 016–023; synthetic data only. No end-user SQL access."""
import os
import subprocess
import sys
import json
import hashlib

DB = os.environ.get("MYSQL_DATABASE", "betreuung_test")
assert DB.endswith("_test")
ARGS = ["mysql", "--batch", "--skip-column-names", "--host", os.environ.get("MYSQL_HOST", "127.0.0.1"), "--port", os.environ.get("MYSQL_PORT", "3306"), "--user", os.environ.get("MYSQL_USER", "root"), DB]

def q(sql, error=None):
    p = subprocess.run(ARGS, input="SET time_zone='+00:00';\n"+sql, text=True, capture_output=True)
    if error:
        assert p.returncode and error.lower() in p.stderr.lower(), (error, p.stderr, sql)
    else:
        assert p.returncode == 0, (p.stderr, sql)
    return p.stdout.strip()

class Raw(str): pass
def val(v):
    if isinstance(v, Raw): return v
    if v is None: return "NULL"
    if isinstance(v, (int, float)): return str(v)
    return "'" + str(v).replace("'", "''") + "'"
def ins(table, data, error=None):
    return q("INSERT INTO "+table+"("+",".join(data)+") VALUES ("+",".join(map(val,data.values()))+");", error)
def u(i): return "96000000-0000-0000-0000-"+f"{i:012d}"
org, actor, user, client, case, doc, other_client, other_case, other_doc, member2, user2, foreign, foreign_user, foreign_actor = map(u, range(1,15))
base = dict(organization_id=org, case_id=case, client_id=client)
other = dict(organization_id=org, case_id=other_case, client_id=other_client)
office = dict(organization_id=org)
actor_dict = dict(recorded_by=actor)
stamp = Raw("UTC_TIMESTAMP(6)")
future = Raw("DATE_ADD(UTC_TIMESTAMP(6),INTERVAL 1 DAY)")
digest = Raw("UNHEX(SHA2('fictional-test',256))")
def case_ins(table, data, error=None, scope=base, who=actor):
    return ins(table,{**scope, **data, "recorded_by":who},error)
def office_ins(table,data,error=None,who=actor):
    return ins(table,{**office,**data,"recorded_by":who},error)
def rev(n=1, dated=True, **extra):
    return dict(revision=n,predecessor_revision=None if n==1 else n-1,**({"valid_from":"2026-01-01"} if dated else {}),**extra)
def grant(scope, member, perm):
    ins("case_permissions",{"organization_id":scope["organization_id"],"case_id":scope["case_id"],"membership_id":member,"permission_code":perm,"valid_from":"2020-01-01"})
def old_fixture():
    ins("organizations",dict(organization_id=org,name="Fictional practice upgrade sentinel"))
    for us,mem in [(user,actor),(user2,member2)]:
        ins("users",dict(user_id=us,login_name="practice-"+us[-2:]))
        ins("memberships",{**office,"membership_id":mem,"user_id":us,"role_code":"tester"})
    ins("organizations",dict(organization_id=foreign,name="Foreign practice"))
    ins("users",dict(user_id=foreign_user,login_name="practice-foreign"))
    ins("memberships",dict(organization_id=foreign,membership_id=foreign_actor,user_id=foreign_user,role_code="tester"))
    for b,d in [(base,doc),(other,other_doc)]:
        ins("clients",dict(organization_id=org,client_id=b["client_id"],display_name="Fictional person"))
        ins("cases",{**b,"title":"Fictional retained case"})
        ins("documents",dict(organization_id=org,case_id=b["case_id"],document_id=d,storage_ref="fictional-document-"+d[-2:]))
    for p in ("initiative.write","workflow.write","correspondence.write","correspondence.dispatch","benefits.write","contracts.write","finance.ledger.write","profile.write","health.write","guardianship.verify","remuneration.write","identity.bind","portal.share","notes.write","notes.review","reports.write","reports.review","exchange.write","exchange.approve"):
        grant(base,actor,p)
        grant(other,actor,p)
    for p in ("private.read","private.write","private.share"): grant(base,member2,p)
    grant(base,actor,"private.read.shared")
    print("PASS: synthetic pre-016 upgrade fixture created")

if "--seed-upgrade" in sys.argv:
    old_fixture()
    sys.exit(0)

assert q(f"SELECT title FROM cases WHERE organization_id='{org}' AND case_id='{case}'")=="Fictional retained case"
assert q(f"SELECT storage_ref FROM documents WHERE organization_id='{org}' AND case_id='{case}' AND document_id='{doc}'")=="fictional-document-"+doc[-2:]

# 016: explicit office permissions, configurable initiative, typed value, contiguous revision.
permissions = ("initiative.configure","intake.write","workflow.configure","office.finance.write","rules.write","rules.approve","connector.configure","connector.use","route.write")
for i,p in enumerate(permissions,100):
    office_ins("practice_office_permissions",dict(grant_id=u(i),membership_id=actor,permission_code=p,valid_from="2020-01-01"))
typ, fld, init, init2 = map(u,range(200,204))
office_ins("initiative_types",dict(type_id=typ,type_code="fictional"),"PRACTICE_OFFICE_FORBIDDEN",who=member2)
office_ins("initiative_types",dict(type_id=typ,type_code="fictional"))
office_ins("initiative_type_versions",dict(type_id=typ,**rev(),label_de="Fiktiv",label_en="Fictional"))
office_ins("initiative_field_definitions",dict(type_id=typ,type_revision=1,field_id=fld,field_key="number",field_type="integer",label_de="Zahl",label_en="Number"))
for initiative in (init,init2):
    case_ins("initiatives",dict(initiative_id=initiative,type_id=typ,type_revision=1))
    case_ins("initiative_revisions",dict(initiative_id=initiative,**rev(),title="Fictional initiative",initiative_status="open"))
case_ins("initiative_revisions",dict(initiative_id=init,**rev(3),title="Gap",initiative_status="active"),"foreign key constraint fails")
case_ins("initiative_revisions",dict(initiative_id=init,**rev(2),title="Revision two",initiative_status="active"))
assert q(f"SELECT revision FROM initiative_latest WHERE organization_id='{org}' AND initiative_id='{init}'")=="2"
fv=dict(initiative_id=init,type_id=typ,type_revision=1,initiative_revision=2,field_id=fld)
case_ins("initiative_field_values",{**fv,"value_json":json.dumps("wrong")},"PRACTICE_FIELD_TYPE")
case_ins("initiative_field_values",{**fv,"value_json":"42"})
q(f"UPDATE initiative_revisions SET title='overwrite' WHERE organization_id='{org}'","IMMUTABLE_PRACTICE_HISTORY")
print("PASS: initiative versions, rights and field type")

# 017: same case many-to-many; historical assignment and source retained.
for i,initiative in enumerate((init,init2),210):
    case_ins("initiative_document_links",dict(initiative_id=initiative,link_id=u(i),**rev(),document_id=doc,relation_state="linked",relation_code="evidence"))
case_ins("initiative_document_links",dict(initiative_id=init,link_id=u(212),**rev(),document_id=other_doc,relation_state="linked",relation_code="evidence"),"foreign key constraint fails")
case_ins("initiative_document_links",dict(initiative_id=init,link_id=u(213),**rev(),document_id=doc,relation_state="linked",relation_code="evidence"),"PRACTICE_CASE_FORBIDDEN",who=member2)
assert q(f"SELECT COUNT(*) FROM initiative_document_links WHERE organization_id='{org}' AND document_id='{doc}'")=="2"
authority1,authority2,assign1,assign2=map(u,range(214,218))
for authority, assignment in [(authority1,assign1),(authority2,assign2)]:
    ins("authorities",dict(authority_id=authority,authority_type="other",official_name="Fictional provider",source_url="https://example.invalid",checked_at=stamp))
    ins("case_authorities",dict(organization_id=org,case_id=case,assignment_id=assignment,authority_id=authority,purpose_code="fictional",valid_from="2024-01-01",confirmed_by=actor))
case_ins("initiative_party_assignments",dict(initiative_id=init,assignment_id=u(218),**rev(),party_role="funding",case_authority_assignment_id=assign1))
case_ins("initiative_party_assignments",dict(initiative_id=init,assignment_id=u(219),**rev(),party_role="provider",case_authority_assignment_id=assign2))
case_ins("initiative_party_assignments",dict(initiative_id=init,assignment_id=u(218),**rev(2),party_role="funding",case_authority_assignment_id=assign2,assignment_state="corrected"))
assert q(f"SELECT COUNT(*) FROM initiative_party_assignments WHERE organization_id='{org}' AND initiative_id='{init}'")=="3"
print("PASS: initiative links and preserved role history")

# 018: intake quarantine, denied assignment, prioritization without due date and dedup.
item,work,requirement,wf,event,suggestion=map(u,range(220,226))
office_ins("office_intake_items",dict(intake_id=item,channel_code="email",source_system="fixture",external_ref="msg1",received_at=stamp,payload_hash=digest,protected_storage_ref="fictional-inbox"))
office_ins("office_intake_events",dict(intake_id=item,**rev(dated=False),intake_state="unassigned",reason="new"))
office_ins("office_intake_events",dict(intake_id=item,**rev(2,dated=False),intake_state="assigned",case_id=case,document_id=other_doc,reason="wrong"),"foreign key constraint fails")
office_ins("office_intake_events",dict(intake_id=item,**rev(2,dated=False),intake_state="assigned",case_id=case,document_id=doc,reason="reviewed"))
assert q(f"SELECT intake_state FROM office_intake_latest WHERE organization_id='{org}' AND intake_id='{item}'")=="assigned"
case_ins("case_work_item_versions",dict(record_id=work,revision=1,item_kind="task",title="Fictional urgent task",item_status="open",valid_from="2026-01-01"))
case_ins("practice_work_item_details",dict(record_id=work,**rev(),work_item_revision=1,priority_code="critical",priority_reason="Fictional priority"))
case_ins("practice_evidence_requirements",dict(requirement_id=requirement,**rev(),work_record_id=work,work_revision=1,label="Fictional proof",evidence_status="required",due_at="2027-01-01"))
case_ins("practice_evidence_document_links",dict(link_id=u(226),**rev(),requirement_id=requirement,requirement_revision=1,document_id=doc,link_status="linked"))
office_ins("practice_workflow_versions",dict(workflow_id=wf,**rev(),trigger_code="move",label_de="Fiktiv",label_en="Fictional",rule_json="{}",review_state="approved"))
ev=dict(event_id=event,event_code="move",idempotency_key="test-event",occurred_at=stamp)
case_ins("practice_case_events",ev)
case_ins("practice_case_events",{**ev,"event_id":u(227)},"duplicate entry")
case_ins("practice_workflow_suggestions",dict(suggestion_id=suggestion,event_id=event,workflow_id=wf,workflow_revision=1,step_key="task1",suggested_title="Fictional suggestion"))
print("PASS: inbox, task triage and idempotent workflow")

# 019: health access and separate calendar/timeline.
period,visit,appointment=map(u,range(230,233))
med=dict(record_id=u(233),**rev(),medication_label="Fictional medicine",evidence_kind="unknown",medication_status="unknown")
case_ins("practice_medication_versions",med,"PRACTICE_CASE_FORBIDDEN",who=member2)
case_ins("practice_medication_versions",med)
case_ins("practice_aid_versions",dict(record_id=u(234),**rev(),aid_label="Fictional aid",aid_status="unknown"))
case_ins("practice_report_periods",dict(period_id=period,**rev(),report_kind="annual",period_from="2026-01-01",period_until="2026-12-31",period_status="open"))
case_ins("case_work_item_versions",dict(record_id=appointment,revision=1,item_kind="appointment",title="Fictional visit",item_status="open",start_at="2026-12-30 12:00:00",valid_from="2026-01-01"))
case_ins("practice_visit_events",dict(visit_id=visit,**rev(),visit_status="planned",starts_at="2026-12-30 12:00:00",work_record_id=appointment,work_revision=1))
assert q(f"SELECT COUNT(*) FROM practice_calendar_latest WHERE organization_id='{org}' AND record_id='{appointment}'")=="1"
assert q(f"SELECT COUNT(*) FROM practice_timeline_latest WHERE organization_id='{org}' AND item_id='{period}' AND item_kind='report'")=="1"
print("PASS: health permission and distinct timeline/calendar")

# 020: accounting context and multiple document links without changing ledger.
account,entry,account_period,position=map(u,range(240,244))
case_ins("client_financial_accounts",dict(account_id=account,account_label="Fictional client account",valid_from="2026-01-01"))
case_ins("client_ledger_entries",dict(account_id=account,entry_id=entry,booked_on="2026-06-01",amount_minor=1000))
case_ins("practice_account_management",dict(record_id=u(244),**rev(),account_id=account,management_mode="shared"))
case_ins("practice_accounting_periods",dict(period_id=account_period,**rev(),account_id=account,period_from="2026-01-01",period_until="2026-12-31",accounting_mode="full",period_status="open"))
case_ins("practice_ledger_reconciliations",dict(reconciliation_id=u(245),**rev(),period_id=account_period,period_revision=1,account_id=account,entry_id=entry,reconciliation_status="matched"))
case_ins("practice_ledger_evidence_links",dict(link_id=u(246),**rev(),account_id=account,entry_id=entry,document_id=doc,link_status="linked"))
case_ins("practice_ledger_evidence_links",dict(link_id=u(247),**rev(),account_id=account,entry_id=entry,document_id=other_doc,link_status="linked"),"foreign key constraint fails")
case_ins("practice_ledger_evidence_status",dict(record_id=u(248),**rev(),account_id=account,entry_id=entry,evidence_status="requested"))
case_ins("client_financial_position_versions",dict(record_id=position,revision=1,valid_from="2026-01-01",position_kind="asset",position_label="Fixture inventory",amount_minor=1000,valued_on="2026-01-01"))
case_ins("practice_inventory_details",dict(record_id=position,**rev(),position_revision=1,inventory_state="held"))
assert q(f"SELECT amount_minor FROM client_ledger_entries WHERE organization_id='{org}' AND entry_id='{entry}'")=="1000"
print("PASS: accounting, evidence, inventory and client ledger preserved")

# 021: office-only ledger with an allocated and reversed payment.
office_account,payment,claim=map(u,range(250,253))
office_ins("practice_office_accounts",dict(account_id=office_account,account_label="Fictional office account"))
office_ins("practice_office_ledger_entries",dict(account_id=office_account,entry_id=payment,booked_on="2026-06-01",amount_minor=10000))
case_ins("practice_remuneration_claims",dict(claim_id=claim,period_from="2026-01-01",period_until="2026-06-01"))
office_ins("practice_remuneration_revisions",dict(claim_id=claim,case_id=case,client_id=client,**rev(),claim_status="assessed",claimed_minor=8000,assessed_minor=8000))
def alloc(i, amount, reverse=None, error=None, who=actor):
    return q("CALL practice_allocate_remuneration("+",".join(map(val,[org,u(i),claim,office_account,payment,amount,"EUR",reverse,who]))+");",error)
alloc(253,6000,who=member2,error="PRACTICE_OFFICE_FORBIDDEN")
alloc(253,6000)
alloc(254,3000,error="PRACTICE_ALLOCATION_AMOUNT")
alloc(255,-6000,u(253))
assert q(f"SELECT allocated_minor,open_minor FROM practice_remuneration_balances WHERE organization_id='{org}' AND claim_id='{claim}'")=="0\t8000"
assert q(f"SELECT COUNT(*) FROM client_ledger_entries WHERE organization_id='{org}' AND account_id='{office_account}'")=="0"
print("PASS: office ledger, allocation limit, reversal and separation")

# 022: owner-bound private draft, controlled share/revocation and reviewed report source.
draft,share,note,report=map(u,range(260,264))
case_ins("practice_client_identity_versions",dict(**rev(dated=False),client_membership_id=member2,binding_state="confirmed",reason="fixture"))
case_ins("practice_private_drafts",dict(draft_id=draft,owner_membership_id=actor,draft_kind="biography"),"PRACTICE_PRIVATE_OWNER_REQUIRED")
case_ins("practice_private_drafts",dict(draft_id=draft,owner_membership_id=member2,draft_kind="biography"),who=member2)
case_ins("practice_private_draft_versions",dict(draft_id=draft,**rev(dated=False),protected_storage_ref="fixture-private-ref",content_hash=digest,draft_state="draft"),who=member2)
def read_private(who,error=None):
    return q("CALL practice_get_private_draft("+",".join(map(val,[org,case,client,draft,1,who]))+");",error)
owner_read=read_private(member2)
assert "fixture-private-ref" in owner_read and hashlib.sha256(b"fictional-test").hexdigest().upper() in owner_read
read_private(actor,"PRACTICE_PRIVATE_READ_FORBIDDEN")
sv=dict(share_id=share,draft_id=draft,draft_revision=1,recipient_membership_id=actor,purpose="fixture")
case_ins("practice_private_share_versions",{**sv,**rev(dated=False), "share_state":"released","expires_at":future},who=member2)
assert "fixture-private-ref" in read_private(actor)
case_ins("practice_private_share_versions",{**sv,**rev(2,dated=False),"share_state":"revoked"},who=member2)
read_private(actor,"PRACTICE_PRIVATE_READ_FORBIDDEN")
case_ins("practice_note_versions",dict(note_id=note,**rev(),note_kind="case",note_state="draft",note_text="Fictional note"))
case_ins("practice_report_versions",dict(report_id=report,**rev(),period_id=period,period_revision=1,report_state="draft",report_text="Fictional report"))
case_ins("practice_report_note_sources",dict(report_id=report,report_revision=1,note_id=note,note_revision=1),"PRACTICE_UNREVIEWED_NOTE")
case_ins("practice_note_versions",dict(note_id=note,**rev(2),note_kind="case",note_state="reviewed",note_text="Reviewed fixture",reviewed_at=stamp))
case_ins("practice_report_note_sources",dict(report_id=report,report_revision=1,note_id=note,note_revision=2))
print("PASS: private draft release/revocation and reviewed report source")

# 023: staged rule package, sealed review, assistance and integration metadata.
pkg,session,connector=map(u,range(270,273))
office_ins("practice_rule_packages",dict(package_id=pkg,**rev(),schema_version="1",package_code="fictional",source_reference="synthetic",package_hash=digest,protected_storage_ref="fixture-json"))
rule=dict(package_id=pkg,package_revision=1,rule_key="q1",rule_kind="question",declarative_rule='{"kind":"question"}')
office_ins("practice_rule_items",rule)
case_ins("practice_assistance_sessions",dict(session_id=session,**rev(),entry_mode="needs",session_state="draft"))
answer=dict(answer_id=u(273),**rev(),session_id=session,session_revision=1,package_id=pkg,package_revision=1,rule_key="q1",answer_state="answered",candidate_value=json.dumps("fictional"))
case_ins("practice_assistance_answers",answer,"PRACTICE_RULE_NOT_APPROVED")
office_ins("practice_rule_package_reviews",dict(package_id=pkg,package_revision=1,**rev(dated=False),review_state="approved",reason="synthetic reviewed"))
office_ins("practice_rule_items",{**rule,"rule_key":"late"},"PRACTICE_RULE_PACKAGE_SEALED")
case_ins("practice_assistance_answers",answer)
office_ins("practice_rule_package_reviews",dict(package_id=pkg,package_revision=1,**rev(2,dated=False),review_state="revoked",reason="synthetic revocation"))
case_ins("practice_assistance_answers",{**answer,"answer_id":u(274)},"PRACTICE_RULE_NOT_APPROVED")
office_ins("practice_connector_versions",dict(connector_id=connector,**rev(),connector_kind="calendar",provider_code="fixture",connector_state="configured",configuration_json="{}"))
case_ins("practice_calendar_sync_events",dict(sync_id=u(275),**rev(dated=False),connector_id=connector,connector_revision=1,work_record_id=appointment,work_revision=1,external_event_ref="fixture",sync_state="pending",sync_at=stamp))
case_ins("practice_exchange_jobs",dict(job_id=u(276),**rev(dated=False),exchange_kind="export",job_state="candidate",purpose="fixture"))
case_ins("practice_exchange_documents",dict(job_id=u(276),job_revision=1,document_id=doc,content_hash=digest))
assert int(q("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE() AND table_type='BASE TABLE'"))==155
print("PASS: 155 base tables, checked rule lifecycle, integration and exchange")
print("Practice migration integration tests passed / Betreuungspraxis SQL geprüft (016–023)")
