#!/usr/bin/env python3
"""Financial workflow integration / Finanz-Ablaufintegration. Fictional data only."""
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
def u(i):return f"20000000-0000-0000-0000-{i:012d}"
org,c,client,usr,office_user,req_actor,office,req,foreign_org,foreign_client,foreign_case=map(u,range(1,12))
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktives Büro / Fictional office'),('{foreign_org}','Fremdes Büro / Other office');
INSERT INTO users(user_id,login_name) VALUES ('{usr}','finance-test-client'),('{office_user}','finance-test-office');
INSERT INTO memberships VALUES ('{org}','{req_actor}','{usr}','client'),('{org}','{office}','{office_user}','caseworker');
INSERT INTO clients VALUES ('{org}','{client}','Testperson'),('{foreign_org}','{foreign_client}','Andere Testperson');
INSERT INTO cases VALUES ('{org}','{c}','{client}','Testfall Finanz','open'),('{foreign_org}','{foreign_case}','{foreign_client}','Fremdfall','open');
INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES
('{org}','{c}','{req_actor}','finance.request','2020-01-01'),('{org}','{c}','{office}','finance.decide','2020-01-01');""")
def request(id_,amount=5000,actor=req_actor,case=c):
    return f"CALL submit_funds_request('{org}','{case}','{id_}','{actor}',{amount},'Testbedarf / Test expense',NULL);"
def transition(seq,status,actor=office,note="'Testhinweis / Test note'",id_=req):
    return f"CALL transition_funds_request('{org}','{c}','{id_}','{actor}',{seq},'{status}',{note});"
def state(id_=req):
    return q(f"SELECT status_code FROM funds_request_events WHERE organization_id='{org}' AND case_id='{c}' AND request_id='{id_}' ORDER BY sequence_no DESC LIMIT 1;")
q(request(u(20),0),"INVALID_FUNDS_REQUEST")
q(request(u(20),actor=office),"FORBIDDEN")
q(request(u(20),case=foreign_case),"FORBIDDEN")
q(request(req))
assert state()=="submitted"
q(transition(1,"payment_confirmed"),"INVALID_STATUS_TRANSITION")
q(transition(1,"under_review",actor=req_actor),"FORBIDDEN")
assert state()=="submitted"
q(transition(1,"under_review"))
q(transition(1,"approved"),"STATUS_CONFLICT")
q(transition(2,"inquiry"))
q(transition(3,"under_review"))
q(transition(4,"approved"))
assert state()=="approved"
q(transition(5,"payment_confirmed",note="NULL"),"REASON_REQUIRED")
assert state()=="approved"
q(transition(5,"payment_confirmed"))
assert state()=="payment_confirmed"
q(transition(6,"withdrawn",actor=req_actor),"INVALID_STATUS_TRANSITION")
q(request(u(21)))
q(transition(1,"withdrawn",actor=req_actor,id_=u(21)))
assert state(u(21))=="withdrawn"
q(f"UPDATE funds_request_events SET status_code='approved' WHERE request_id='{req}'","IMMUTABLE_FUNDS_HISTORY")
assert q("SELECT COUNT(*) FROM (SELECT item_code FROM labels WHERE domain_code='funds_status' AND locale IN ('de','en') GROUP BY item_code HAVING COUNT(*)<>2) t;")=="0"
print("PASS: finance request, permissions, statuses, conflict, confirmation, withdrawal, translations / Geldanfrage, Rechte, Status, Konflikt, Bestätigung, Rücknahme, Übersetzungen")
