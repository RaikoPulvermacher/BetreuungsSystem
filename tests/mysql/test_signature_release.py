#!/usr/bin/env python3
"""Real MySQL tests, isolated database and fictitious data only."""
import os,subprocess,time,uuid,concurrent.futures,csv
from pathlib import Path
DB=os.environ["MYSQL_DATABASE"];assert DB.endswith("_test")
ARGS=["mysql","--default-character-set=utf8mb4","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def run(sql):return subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
def q(sql,error=None):
 p=run(sql)
 if error:
  assert p.returncode and error in p.stderr,(error,p.stderr,sql)
  print("EXPECTED REJECTION:",p.stderr.strip(),flush=True)
 else:assert p.returncode==0,(p.stderr,sql)
 return p.stdout.strip()
def u(i):return f"86000000-0000-0000-0000-{i:012d}"
org,client,case,staff,person,other,staffuser,personuser,otheruser,asset,doc,evidence=map(u,range(1,13))
ctx=f"'{org}','{case}','{client}'"
h="UNHEX(SHA2('unsigned-test-document',256))"; wrong="UNHEX(SHA2('changed-test-document',256))"; out="UNHEX(SHA2('signed-fixture',256))"
assert q("SELECT COUNT(*) FROM db_integrity_tables")=="175"
assert q("SELECT COUNT(*) FROM db_integrity_fields")=="1870"
with (Path(__file__).resolve().parents[2]/"database/FIELD_CODES.csv").open(newline="",encoding="utf-8") as f: fields=list(csv.DictReader(f))
assert len(fields)==1870 and sorted(r["field_code"] for r in fields)==q("SELECT field_code FROM db_integrity_fields ORDER BY field_code").splitlines()
q(f"""INSERT INTO organizations VALUES ('{org}','Fiktivbüro Signatur');
INSERT INTO users(user_id,login_name) VALUES ('{staffuser}','sig-staff'),('{personuser}','sig-client'),('{otheruser}','sig-other');
INSERT INTO memberships VALUES ('{org}','{staff}','{staffuser}','tester'),('{org}','{person}','{personuser}','tester'),('{org}','{other}','{otheruser}','tester');
INSERT INTO clients VALUES ('{org}','{client}','Fiktivperson');
INSERT INTO cases VALUES ('{org}','{case}','{client}','Test Signatur','open');
INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES
('{org}','{case}','{staff}','identity.bind','2020-01-01'),('{org}','{case}','{staff}','signature.request','2020-01-01'),
('{org}','{case}','{staff}','signature.review','2020-01-01'),('{org}','{case}','{staff}','signature.apply','2020-01-01'),
('{org}','{case}','{person}','signature.asset','2020-01-01'),('{org}','{case}','{person}','signature.decide','2020-01-01'),
('{org}','{case}','{other}','signature.apply','2020-01-01'),('{org}','{case}','{other}','signature.decide','2020-01-01');
INSERT INTO practice_client_identity_versions(organization_id,case_id,client_id,client_membership_id,binding_state,reason,recorded_by,revision) VALUES ({ctx},'{person}','confirmed','fictional verified identity in person','{staff}',1);
INSERT INTO documents(organization_id,case_id,document_id,storage_ref) VALUES ('{org}','{case}','{doc}','fictional:unsigned'),('{org}','{case}','{evidence}','fictional:policy-review');
""")
def add_asset(a=asset,actor=person,error=None):
 q(f"INSERT INTO signature_assets(organization_id,case_id,client_id,asset_id,protected_storage_ref,asset_sha256,capture_evidence_document_id,recorded_by) VALUES ({ctx},'{a}','protected-fixture:{a}',UNHEX(SHA2('synthetic marker',256)),'{evidence}','{actor}');",error)
def request(r,method="graphical",actor=staff,a=asset,expiry="TIMESTAMPADD(MINUTE,10,UTC_TIMESTAMP(6))",policy=evidence,purpose="power_of_attorney",error=None):
 p=f"'{policy}'" if policy else "NULL"
 q(f"INSERT INTO signature_requests(organization_id,case_id,client_id,request_id,asset_id,document_id,document_sha256,purpose,recipient_label,purpose_detail,signature_method,policy_evidence_document_id,expires_at,requested_by) VALUES ({ctx},'{r}','{a}','{doc}',{h},'{purpose}','Fiktive Bank','Nur Test','{method}',{p},{expiry},'{actor}');",error)
def decide(r,d="approved",rev=1,actor=person,hashval=h,error=None):
 q(f"INSERT INTO signature_decisions(organization_id,case_id,client_id,request_id,revision,decision,document_sha256,decided_by) VALUES ({ctx},'{r}',{rev},'{d}',{hashval},'{actor}');",error)
def use_sql(r,actor=staff,hashval=h,purpose="power_of_attorney",recipient="Fiktive Bank"):
 output=str(uuid.uuid4())
 return f"START TRANSACTION; INSERT INTO documents(organization_id,case_id,document_id,storage_ref) VALUES ('{org}','{case}','{output}','fictional:output'); INSERT INTO signature_uses(organization_id,case_id,client_id,request_id,actual_document_sha256,purpose,recipient_label,output_document_id,output_sha256,used_by) VALUES ({ctx},'{r}',{hashval},'{purpose}','{recipient}','{output}',{out},'{actor}'); COMMIT;"
def use(r,error=None,**kw):q(use_sql(r,**kw),error)
add_asset(u(98),staff,error="BS-M026-T171-V008-E012");add_asset()
request(u(99),actor=other,error="BS-M026-T173-V014-E012")
request(u(99),policy=None,error="BS-M026-T173-V011-E012")
request(u(99),expiry="UTC_TIMESTAMP(6)",error="BS-M026-T173-V013-E008")
r=u(20);request(r);use(r,error="no active client approval")
decide(r,actor=staff,error="BS-M026-T174-V008-E012");decide(r,actor=other,error="BS-M026-T174-V008-E012");decide(r,hashval=wrong,error="BS-M026-T174-V007-E012");decide(r)
use(r,actor=other,error="BS-M026-T175-V010-E012");use(r,hashval=wrong,error="BS-M026-T175-V005-E012")
use(r,purpose="privacy_consent",error="BS-M026-T175-V006-E012");use(r,recipient="Andere Bank",error="BS-M026-T175-V007-E012")
use(r);use(r,error="release already used")
r=u(21);request(r);decide(r,"declined");use(r,error="no active client approval");decide(r,"approved",2,error="decision is not permitted")
r=u(22);request(r);decide(r);decide(r,"revoked",2);use(r,error="no active client approval")
r=u(23);request(r,method="qualified",policy=None);decide(r);use(r,error="graphical signature not authorized")
r=u(24);request(r,expiry="TIMESTAMPADD(SECOND,4,UTC_TIMESTAMP(6))");decide(r);time.sleep(4.2);use(r,error="release expired")
r=u(25);request(r);decide(r)
with concurrent.futures.ThreadPoolExecutor(2) as pool:
 results=list(pool.map(run,[use_sql(r),use_sql(r)]))
assert sum(p.returncode==0 for p in results)==1,[(p.returncode,p.stderr) for p in results]
print("PASS: parallel consumption exactly one succeeds; other:",next(p.stderr.strip() for p in results if p.returncode),flush=True)
r=u(26);request(r);decide(r)
q(f"INSERT INTO signature_asset_revocations(organization_id,case_id,client_id,asset_id,revoked_by,reason) VALUES ({ctx},'{asset}','{person}','client revocation');")
use(r,error="signature asset revoked or missing");request(u(27),error="signature asset unavailable")
q(f"UPDATE signature_requests SET recipient_label='changed' WHERE organization_id='{org}' AND request_id='{r}';","immutable signature history")
q(f"DELETE FROM signature_decisions WHERE organization_id='{org}' AND request_id='{r}';","immutable signature history")
assert q(f"SELECT COUNT(*) FROM signature_uses WHERE organization_id='{org}'")=="2"
q("CALL db_assert_integrity(TRUE)")
print("PASS: signature protection, purpose, recipient, actual document hash, client-only approval, expiry, refusal, revocation, one-use concurrency and immutable history")
