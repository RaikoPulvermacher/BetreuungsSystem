#!/usr/bin/env python3
"""025 upgrade and actual MySQL XML import tests; fixture data only, isolated DB."""
import csv
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/"scripts"))
sys.path.insert(0,str(ROOT/"tests"))
from import_legal_xml import read_document, apply_document, digest, ImportFailure, literal
from test_legal_xml import GII_FIXTURE, AKN_FIXTURE, JUDGMENT_FIXTURE
from legal_emergency_preview import propose, source_lookup

DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
ARGS=["mysql","--default-character-set=utf8mb4","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql,error=None):
    r=subprocess.run(ARGS,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    if error:
        assert r.returncode and error in r.stderr,(error,r.stderr)
        print("EXPECTED_NEGATIVE",r.stderr.strip())
    else:
        assert r.returncode==0,r.stderr
    return r.stdout.strip()

assert q("SELECT COUNT(*) FROM db_integrity_tables")=="170"
assert q("SELECT COUNT(*) FROM db_integrity_fields")=="1819"
assert q("SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND TRIGGER_NAME LIKE 'bs_guard_t%'")=="510"
assert "PASS\t170\t1819\t0" in q("CALL db_self_check(TRUE)")
assert q("SELECT COUNT(*) FROM legal_document_versions")=="0"
with (ROOT/"database/FIELD_CODES.csv").open(newline="",encoding="utf-8") as f:
    rows=[r for r in csv.DictReader(f) if int(r['field_migration'])<=25]
assert len(rows)==1819 and len({r["field_code"] for r in rows})==1819
registered=q("SELECT field_code FROM db_integrity_fields ORDER BY field_code").splitlines()
assert sorted(r["field_code"] for r in rows)==registered
assert q("SELECT COUNT(*) FROM legal_basis_catalog WHERE law_code='gg'")=="1"

# Fixture has fake content by design, restricted to integration test DB; never production law.
url="https://fixture.invalid/test.xml"
q("INSERT INTO legal_sources VALUES ('gii_test_fixture','gii_xml','https://fixture.invalid/','TEST','other',TRUE)")
doc=read_document(GII_FIXTURE,"gii")
doc_id,sha,detail=apply_document(DB,"gii_test_fixture",url,"local_file",GII_FIXTURE,doc,"sgb1")
version=digest(doc_id+"\0"+sha)
key=digest(doc_id+"\0TEST-42")
assert detail=="new XML version sealed"
assert q("SELECT node_count FROM legal_version_seals WHERE version_id="+literal(version))=="2"
assert q("SELECT COUNT(*) FROM legal_nodes WHERE version_id="+literal(version))=="2"
assert apply_document(DB,"gii_test_fixture",url,"local_file",GII_FIXTURE,doc,"sgb1")[2].startswith("identical")
assert q("SELECT COUNT(*) FROM legal_document_versions")=="1"
raw2=GII_FIXTURE.replace(b"Fixture only.",b"Fixture changed.")
doc2=read_document(raw2,"gii")
_,sha2,_=apply_document(DB,"gii_test_fixture",url,"local_file",raw2,doc2,"sgb1")
version2=digest(doc_id+"\0"+sha2)
assert q("SELECT COUNT(*) FROM legal_document_versions")== "2"
assert q("SELECT COUNT(*) FROM legal_nodes WHERE node_key="+literal(key))=="2"
assert q("SELECT text_content FROM legal_nodes WHERE version_id="+literal(version)+" AND node_key="+literal(key))=="Fixture only."
print("PASS: intact old manifest, new 73 field codes, isolated transaction, stable XML identities, immutable versions and repeat import")
# NeuRIS real source is intentionally disabled for writing; test the same normalized model
# from explicitly synthetic test-only source, not a purported official court decision.
q("INSERT INTO legal_sources VALUES ('akn_test_fixture','legaldocml','https://fixture.invalid/','TEST','other',TRUE)")
for format_source,raw in [("neuris_norm",AKN_FIXTURE),("neuris_case",JUDGMENT_FIXTURE.replace(b'/test/work',b'/test/judgment'))]:
    parsed=read_document(raw,format_source)
    try:
        apply_document(DB,format_source,"https://testphase.rechtsinformationen.bund.de/v1/fixture.xml","local_file",raw,parsed,None)
        raise AssertionError("disabled NeuRIS source must not import")
    except ImportFailure as exc:
        assert exc.code=="BS-M025-T162-V002-E012",exc.code
        print("EXPECTED_NEGATIVE",exc.code,str(exc))
    aid,ash,_=apply_document(DB,"akn_test_fixture","https://fixture.invalid/test.xml","local_file",raw,parsed,None)
    av=digest(aid+"\0"+ash)
    assert q("SELECT COUNT(*) FROM legal_nodes WHERE version_id="+literal(av)+" AND parent_node_key IS NOT NULL")=="1"


q("UPDATE legal_document_versions SET title='must not change' WHERE version_id="+literal(version),"BS-M025-T163-V001-E012")
q("SET FOREIGN_KEY_CHECKS=0; DELETE FROM legal_nodes WHERE version_id="+literal(version),"BS-M025-T164-V000-E001")
q("INSERT INTO legal_nodes(version_id,node_key,source_node_id,ordinal_no,node_kind,text_content) VALUES ("+
  ",".join([literal(version),literal(digest("extra")),"'EXTRA'","3","'norm'","'blocked'"])+")","BS-M025-T164-V001-E012")
q("INSERT INTO legal_document_versions(version_id,document_id,source_url,source_sha256,title,retrieval_method,original_xml) VALUES ("+
  ",".join([literal(digest("bad")),literal(doc_id),literal(url),"UNHEX(REPEAT('00',32))","'bad'","'local_file'","'bad'"])+")","BS-M025-T163-V004-E012")
q("INSERT INTO legal_form_norm_links(link_id,version_id,node_key,form_code,evidence_note) VALUES ("+
  ",".join([literal(digest("badlink")),literal(version),literal(key),"'unknown_form'","'fixture'"])+")","fk_legal_form_family")
assert "BS-M025-T168-V004-E009" in q("CALL db_resolve_error('legal_form_norm_links',NULL,'fk_legal_form_family',1452)")
q("INSERT INTO legal_form_norm_links(link_id,version_id,node_key,form_code,data_key,evidence_note) VALUES ("+
  ",".join([literal(digest("goodlink")),literal(version),literal(key),"'sgb2_wba'","'person.given_name'","'test mapping only'"])+")")
for v,num in [(version,1),(version2,2)]:
    q("INSERT INTO legal_norm_validity_claims(claim_id,version_id,node_key,valid_from,valid_until,evidence_url,evidence_note) VALUES ("+
      ",".join([literal(digest("claim"+str(num))),literal(v),literal(key),"'2026-01-01'","NULL",literal(url),"'test only'"])+")")
assert "BS-M025-T166-V004-E014" in q("SELECT error_code FROM legal_integrity_findings")
q("CALL legal_assert_integrity()") # ambiguous legal candidates do not masquerade as structural failure
q("ALTER TABLE legal_nodes ADD COLUMN bs_025_unregistered INT NULL")
try:
    q("CALL db_assert_integrity(FALSE)","BS-M025-T164-V000-E013")
finally:
    q("ALTER TABLE legal_nodes DROP COLUMN bs_025_unregistered")
q("CALL db_assert_integrity(TRUE)")
# Preview obtains a linked version/node only from sealed records, but still requires review.
result=propose({"application_pending":True,"communication_gap":True,"payment_missing":True,
                "basic_needs_at_risk":True,"benefit_sgb2":True},source_lookup(DB,include_test_sources=True))
assert not result["automatic_submission"] and result["priority"]=="urgent"
advance=next(t for t in result["tasks"] if t["key"]=="advance")
assert advance["source"]["snapshot_status"]=="sealed_candidates"
assert advance["source"]["applicability_review_required"]
assert source_lookup(DB)("sgb1","§ 42")==[]
print("ANONYMIZED_MYSQL_PREVIEW",json.dumps(result,ensure_ascii=False))
# Failure is persisted independently in JSONL and in DB if available.
with tempfile.TemporaryDirectory() as temp:
    bad=Path(temp)/"bad.xml"; bad.write_text("<broken>",encoding="utf-8")
    log=Path(temp)/"events.jsonl"
    run=subprocess.run([sys.executable,str(ROOT/"scripts/import_legal_xml.py"),"--source","gii","--source-url","https://www.gesetze-im-internet.de/sgb_1/xml.zip",
                        "--law-code","sgb1","--file",str(bad),"--apply","--database",DB,"--log",str(log)],
                       text=True,capture_output=True)
    assert run.returncode==2 and "BS-M025-T163-V009-E008" in run.stderr,run.stderr
    assert json.loads(log.read_text().splitlines()[-1])["code"]=="BS-M025-T163-V009-E008"
assert q("SELECT COUNT(*) FROM legal_import_events WHERE error_code='BS-M025-T163-V009-E008'")=="1"
print("PASS: source-linked emergency draft, expected SQL/semantic errors, error journal, legal conflict warnings and schema-drift abort")
