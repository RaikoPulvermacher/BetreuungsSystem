#!/usr/bin/env python3
"""Replay verified original federal XML snapshots offline in MySQL CI, without network."""
from pathlib import Path
import json
import os
import subprocess
import sys
import argparse

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/"scripts"))
from import_legal_xml import read_document, unwrap, digest, checked_url
from legal_emergency_preview import propose, source_lookup

SNAPSHOTS = ROOT/"database/legal_sources/2026-12-27"
EXPECTED = {"gg":"Art 1", "sgb1":"§ 42", "sgb2":"§ 41a", "sgb10":"§ 37",
            "sgg":"§ 86b", "sgb12":"§ 41", "bgb":"§ 1821"}

def verify():
    rows = json.loads((SNAPSHOTS/"manifest.json").read_text())
    assert set(r["law_code"] for r in rows) == set(EXPECTED) and len(rows)==len(EXPECTED)
    for r in rows:
        law=r["law_code"]
        assert r["file"]==law+".zip"
        checked_url("gii",r["source_url"])
        blob=(SNAPSHOTS/r["file"]).read_bytes()
        raw=unwrap(blob)
        d=read_document(raw,"gii")
        assert digest(blob)==r["archive_sha256"] and digest(raw)==r["xml_sha256"]
        assert d["external_id"]==r["external_id"] and d["source_version"]==r["source_version"]
        assert len(d["nodes"])==r["nodes"]
        found=[n for n in d["nodes"] if n["citation_label"]==EXPECTED[law]]
        assert len(found)==1,(law,EXPECTED[law])
        docid=digest("gii\0"+d["external_id"])
        r["version_id"]=digest(docid+"\0"+r["xml_sha256"])
        r["node_key"]=digest(docid+"\0"+found[0]["source_node_id"])
        print("PASS verified official source", law, r["nodes"], EXPECTED[law], r["xml_sha256"],flush=True)
    assert sum(r["nodes"] for r in rows)==3988
    return rows

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check-only",action="store_true")
    parser.add_argument("--log",type=Path,default=Path("legal-ci-logs/official-offline.jsonl"))
    args=parser.parse_args()
    rows=verify()
    if args.check_only:
        sys.exit(0)
    db=os.environ.get("MYSQL_DATABASE","betreuung_test")
    assert db.endswith("_test")
    args.log.parent.mkdir(parents=True,exist_ok=True)
    for r in rows:
        proc=subprocess.run([sys.executable,str(ROOT/"scripts/import_legal_xml.py"),
            "--source","gii","--source-url",r["source_url"],"--law-code",r["law_code"],"--file",str(SNAPSHOTS/r["file"]),
            "--apply","--database",db,"--log",str(args.log)],text=True,capture_output=True)
        print(proc.stdout, end="",flush=True);print(proc.stderr,end="",file=sys.stderr,flush=True)
        assert proc.returncode==0,(r["law_code"],proc.stderr)
        assert "new XML version sealed" in proc.stdout
    lookup=source_lookup(db)
    for r in rows:
        hits=lookup(r["law_code"],EXPECTED[r["law_code"]])
        assert any(h["version_id"]==r["version_id"] and h["node_key"]==r["node_key"] and h["source_code"]=="gii" for h in hits),r["law_code"]
    facts={"application_pending":True,"communication_gap":True,"payment_missing":True,
           "basic_needs_at_risk":True,"benefit_sgb2":True}
    result=propose(facts,lookup)
    for task in result["tasks"]:
        if "source" in task:
            assert task["source"]["snapshot_status"]=="sealed_candidates",task["key"]
            assert all(x["source_code"]=="gii" for x in task["source"]["candidate_snapshots"])
            assert task["source"]["applicability_review_required"]
    assert result["priority"]=="urgent" and not result["automatic_submission"]
    print("PASS: seven original law archives, 3988 real source nodes, four actual norm references resolved to sealed MySQL records")
    print("ANONYMIZED_ORIGINAL_SOURCE_PREVIEW",json.dumps(result,ensure_ascii=False))
