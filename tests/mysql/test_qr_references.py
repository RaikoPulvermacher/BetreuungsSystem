#!/usr/bin/env python3
"""Authenticated QR references using only fictional subjects and isolated test DB."""
import os,subprocess,re,hashlib,time
from concurrent.futures import ThreadPoolExecutor
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    p=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error: assert p.returncode and error in p.stderr,(error,p.stderr,sql)
    else: assert p.returncode==0,(p.stderr,sql)
    return p.stdout.strip()
def u(i):return f"93000000-0000-0000-0000-{i:012d}"
org,user,actor,recipient_user,recipient,otheruser,otheractor,client,case,otherclient,othercase,otherorg,otherorg_member,otherorg_client,otherorg_case,contract,current,pinned,overview,fact,ftarget,app,ref,app_target,change=map(u,range(1,26))
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro QR'),('{otherorg}','Fremdbüro QR');
INSERT INTO users(user_id,login_name) VALUES ('{user}','qr-issuer'),('{recipient_user}','qr-recipient'),('{otheruser}','qr-outsider');
INSERT INTO memberships VALUES ('{org}','{actor}','{user}','tester'),('{org}','{recipient}','{recipient_user}','tester'),('{org}','{otheractor}','{otheruser}','tester'),('{otherorg}','{otherorg_member}','{otheruser}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Testprofil QR'),('{org}','{otherclient}','Fremdprofil QR'),('{otherorg}','{otherorg_client}','Andere Organisation');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Testfall','open'),('{org}','{othercase}','{otherclient}','Fremdfall','open'),('{otherorg}','{otherorg_case}','{otherorg_client}','Fremdorg','open');
INSERT INTO applications VALUES ('{org}','{case}','{app}','initial',1,NULL,NULL);
INSERT INTO case_references VALUES ('{org}','{case}','{ref}','Testbehörde','Fiktiv-AZ','2025-01-01',NULL);
""")
for who,perms in [(actor,['qr.target.manage','qr.issue','qr.revoke','qr.history.read','qr.sensitive.read','contracts.write','contracts.read','profile.read','facts.read','facts.confirm','facts.share','application.write','application.read']),(recipient,['qr.use','qr.history.read','qr.sensitive.read','contracts.read','profile.read','facts.read','application.read']),(otheractor,['qr.use','contracts.read'])]:
    for perm in perms:
        q(f"INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES ('{org}','{case}','{who}','{perm}','2020-01-01')")
q(f"INSERT INTO case_logical_addresses(organization_id,case_id,client_id,case_number,recorded_by) VALUES ('{org}','{case}','{client}','10001','{actor}')")
q(f"INSERT INTO case_logical_addresses(organization_id,case_id,client_id,case_number,recorded_by) VALUES ('{org}','{case}','{otherclient}','20002','{actor}')",'foreign key constraint fails')
def addcontract(rev,date,label):
    q(f"INSERT INTO client_contract_versions(organization_id,case_id,client_id,record_id,revision,contract_kind,contract_label,contract_status,valid_from,recorded_by) VALUES ('{org}','{case}','{client}','{contract}',{rev},'other','{label}','active','{date}','{actor}')")
addcontract(1,'2024-01-01','Fiktiver Vertrag')
def target(t,path,kind,mode,cols='',vals='',error=None):
    q(f"INSERT INTO qr_data_targets(organization_id,case_id,client_id,target_id,address_path,target_kind,revision_mode,recorded_by{cols}) VALUES ('{org}','{case}','{client}','{t}','{path}','{kind}','{mode}','{actor}'{vals})",error)
target(current,'02.03','contract','current',',contract_id',f",'{contract}'")
target(pinned,'02.03.0001','contract','pinned',',contract_id,pinned_contract_revision',f",'{contract}',1")
target(overview,'00','case_overview','current')
target(u(26),'00','case_overview','current',error='Duplicate entry')
target(u(26),'02.04','contract','current',',contract_id',f",'{u(99)}'",error='QR_TARGET_INVALID')
q(f"CALL create_client_fact_series('{org}','{client}','{fact}','person.given_name','{actor}','{case}',NULL,NULL,NULL,NULL,NULL)")
q(f"""CALL append_client_fact('{org}','{client}','{fact}',0,'{actor}','2025-01-01',NULL,'confirmed','"FIKTIV"','{case}',NULL,NULL,NULL,NULL)""")
target(ftarget,'01.01','fact','current',',fact_series_id',f",'{fact}'")
q(f"CALL append_confirmed_change('{org}','{case}','{app}','{change}',NULL,'{ref}','2025-01-01','{actor}',NULL,JSON_OBJECT('test',1))")
target(app_target,'03.01','application','current',',application_id',f",'{app}'")
def issue(n,t=current,who=recipient,issuer=actor,limit=5,purpose='view',expires='UTC_TIMESTAMP(6)+INTERVAL 1 DAY',error=None):
    token=q(f"CALL issue_qr_reference('{org}','{case}','{client}','{t}','{u(n)}','{issuer}','{who}','{purpose}',{expires},{limit})",error)
    if error:return
    assert re.fullmatch('[0-9A-F]{64}',token),token
    assert q(f"SELECT HEX(token_sha256) FROM qr_access_links WHERE link_id='{u(n)}'")==hashlib.sha256(bytes.fromhex(token)).hexdigest().upper()
    return token
def redeem(token,who=recipient,tenant=org):
    return q(f"CALL redeem_qr_reference('{tenant}','{who}','{token}')")
def resolved(result,rev,purpose='view'):
    assert result.startswith('RESOLVED\t') and result.endswith(f'\t{purpose}\t{rev}'),result
token=issue(30,purpose='request_update')
assert redeem(token,otheractor)=='DENIED'
assert redeem(token,otherorg_member,otherorg)=='DENIED'
assert redeem('bad')=='DENIED'
assert redeem('0'*64)=='DENIED'
resolved(redeem(token),1,'request_update')
history=issue(31,pinned)
resolved(redeem(history),1)
addcontract(2,'2025-01-01','Geaenderter fiktiver Vertrag')
resolved(redeem(token),2,'request_update')
resolved(redeem(history),1)
issue(32,pinned,purpose='request_update',error='QR_ISSUE_FORBIDDEN')
issue(32,who=otheractor,issuer=otheractor,error='QR_ISSUE_FORBIDDEN')
issue(32,expires='UTC_TIMESTAMP(6)+INTERVAL 31 DAY',error='QR_ISSUE_FORBIDDEN')
issue(32,expires='UTC_TIMESTAMP(6)-INTERVAL 1 DAY',error='QR_ISSUE_FORBIDDEN')
one=issue(32,overview,limit=1)
with ThreadPoolExecutor(max_workers=2) as pool:
    results=list(pool.map(redeem,[one,one]))
assert sum(x.startswith('RESOLVED') for x in results)==1 and results.count('DENIED')==1,results
assert redeem(one)=='DENIED'
expired=issue(33,expires='UTC_TIMESTAMP(6)+INTERVAL 2 SECOND')
time.sleep(2.2)
assert redeem(expired)=='DENIED'
f=issue(34,ftarget)
resolved(redeem(f),1)
a=issue(35,app_target)
resolved(redeem(a),1)
q(f"CALL revoke_qr_reference('{org}','{case}','{client}','{u(30)}','{otheractor}','Fiktiv')",'QR_REVOKE_FORBIDDEN')
q(f"CALL revoke_qr_reference('{org}','{case}','{client}','{u(30)}','{actor}','Fiktiver Widerruf')")
assert redeem(token)=='DENIED'
q(f"UPDATE case_permissions SET revoked_at=UTC_TIMESTAMP(6) WHERE organization_id='{org}' AND case_id='{case}' AND membership_id='{recipient}' AND permission_code='contracts.read'")
assert redeem(history)=='DENIED'
q(f"UPDATE case_permissions SET revoked_at=UTC_TIMESTAMP(6) WHERE organization_id='{org}' AND case_id='{case}' AND membership_id='{actor}' AND permission_code='qr.issue'")
assert redeem(a)=='DENIED'
q(f"UPDATE qr_access_links SET max_redemptions=99 WHERE link_id='{u(30)}'",'IMMUTABLE_QR_HISTORY')
assert q(f"SELECT COUNT(*) FROM qr_access_events WHERE link_id='{u(32)}' AND outcome='redeemed'")=='1'
assert q(f"SELECT COUNT(*) FROM qr_access_events WHERE link_id='{u(30)}' AND outcome='redeemed'")=='2'
print('PASS: logical targets, random hashed QR tokens, recipient/tenant isolation, current/pinned revisions, one-use concurrency, expiry, revocation and permissions / QR-Falladressierung und Zugriffsschutz')
