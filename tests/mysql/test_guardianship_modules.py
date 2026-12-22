#!/usr/bin/env python3
"""Court scopes, client wishes and module activation. Fictional data only."""
import os, subprocess
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error: assert p.returncode and error in p.stderr,(error,p.stderr)
    else: assert p.returncode==0,p.stderr
    return p.stdout.strip()
def u(i):return f"60000000-0000-0000-0000-{i:012d}"
org,user,actor,client,case,court,doc,order,other,othercase,otheruser,otheractor=map(u,range(1,13))
assert q("SELECT COUNT(*) FROM guardianship_scope_types;")=="17"
assert q("SELECT COUNT(*) FROM guardianship_scope_types WHERE express_order_required=1;")=="6"
assert int(q("SELECT COUNT(*) FROM module_catalog;"))>=24
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro');
INSERT INTO users(user_id,login_name) VALUES ('{user}','guardian-test'),('{otheruser}','unauthorized-test');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester'),('{org}','{otheractor}','{otheruser}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testperson'),('{org}','{other}','Andere Testperson');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall','open'),('{org}','{othercase}','{other}','Anderer Fall','open');
INSERT INTO authorities(authority_id,authority_type,official_name,source_url,checked_at) VALUES ('{court}','guardianship_court','Fiktivgericht','https://example.invalid',UTC_TIMESTAMP());
INSERT INTO documents(organization_id,case_id,document_id,storage_ref) VALUES ('{org}','{case}','{doc}','fictional-order');
INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES ('{org}','{case}','{actor}','guardianship.verify','2020-01-01'),('{org}','{case}','{actor}','module.configure','2020-01-01');
INSERT INTO court_order_revisions(organization_id,client_id,case_id,order_id,revision,guardian_membership_id,court_authority_id,source_document_id,court_reference,decision_kind,decision_date,effective_from,recorded_by) VALUES ('{org}','{client}','{case}','{order}',1,'{actor}','{court}','{doc}','TEST-AZ','appointment','2026-01-01','2026-01-01','{actor}');
""")
def verify(who,error=None):
    return q(f"INSERT INTO court_order_verifications(organization_id,client_id,order_id,revision,verified_by) VALUES ('{org}','{client}','{order}',1,'{who}');",error)
verify(actor,"ORDER_INCOMPLETE")
def scope(code,consent="not_ordered",wording="NULL",error=None):
    return q(f"INSERT INTO court_order_scopes VALUES ('{org}','{client}','{order}',1,'{code}','Fiktiver Umfang','{consent}',{wording});",error)
scope("banking")
scope("assets","ordered",error="Check constraint")
scope("assets","ordered","'Nur fiktiver Testumfang'")
verify(otheractor,"ORDER_VERIFY_FORBIDDEN")
verify(actor)
scope("health",error="ORDER_SCOPE_CLOSED")
q(f"UPDATE court_order_scopes SET ordered_wording='changed' WHERE order_id='{order}';","IMMUTABLE_GUARDIANSHIP_HISTORY")
q(f"""INSERT INTO client_support_profiles(organization_id,client_id,case_id,scope_code,revision,support_mode,client_wishes,effective_from,recorded_by) VALUES ('{org}','{client}','{case}','banking',1,'self_managed','Eigenständig / independent','2026-01-01','{actor}');""")
q(f"""INSERT INTO client_support_profiles(organization_id,client_id,case_id,scope_code,revision,support_mode,effective_from,recorded_by) VALUES ('{org}','{other}','{case}','banking',1,'assisted','2026-01-01','{actor}');""","foreign key constraint fails")
assert q(f"SELECT support_mode FROM client_support_profiles WHERE client_id='{client}';")=="self_managed"
def module(code,rev,office,portal,who=actor,person=client,error=None):
    return q(f"INSERT INTO client_module_events(organization_id,client_id,case_id,module_code,revision,office_enabled,portal_enabled,reason,recorded_by) VALUES ('{org}','{person}','{case}','{code}',{rev},{office},{portal},'Fiktiver Test','{who}');",error)
assert q(f"SELECT COUNT(*) FROM client_module_events WHERE client_id='{client}';")=="0"
module("funds_requests",1,1,1,who=otheractor,error="MODULE_CONFIGURE_FORBIDDEN")
module("remuneration",1,1,1,error="MODULE_NOT_AVAILABLE")
module("funds_requests",1,0,1,error="Check constraint")
module("funds_requests",1,1,1,person=other,error="foreign key constraint fails")
module("funds_requests",1,1,1)
assert q(f"SELECT COUNT(*) FROM case_permissions WHERE case_id='{case}' AND permission_code='finance.request';")=="0"
module("funds_requests",2,0,0)
assert q(f"SELECT portal_enabled FROM client_module_events WHERE client_id='{client}' AND module_code='funds_requests' ORDER BY revision DESC LIMIT 1;")=="0"
q(f"DELETE FROM client_module_events WHERE client_id='{client}';","IMMUTABLE_GUARDIANSHIP_HISTORY")
q(f"UPDATE case_permissions SET revoked_at=UTC_TIMESTAMP() WHERE case_id='{case}' AND permission_code='module.configure';")
module("funds_requests",3,1,1,error="MODULE_CONFIGURE_FORBIDDEN")
print("PASS: verified court scope, separate consent reservation and practical support, default-off modules, authorized activation/revocation, no automatic grants, immutable history / Gericht, Unterstützung, Modulfreigabe, Rechte und Historie")
