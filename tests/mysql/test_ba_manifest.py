#!/usr/bin/env python3
"""Verify actual downloaded manifest metadata against MySQL schema; no PDF bytes or personal data in CI."""
import json, os, subprocess, uuid
from pathlib import Path
DB=os.environ.get("MYSQL_DATABASE","betreuung_test")
assert DB.endswith("_test")
args=["mysql","--batch","--skip-column-names","--host",os.environ.get("MYSQL_HOST","127.0.0.1"),"--port",os.environ.get("MYSQL_PORT","3306"),"--user",os.environ.get("MYSQL_USER","root"),DB]
def q(sql):
    p=subprocess.run(args,input="SET time_zone='+00:00';\n"+sql,text=True,capture_output=True)
    assert p.returncode==0,p.stderr
    return p.stdout.strip()
def s(x):return "CONVERT(UNHEX('%s') USING utf8mb4)"%str(x).encode().hex()
manifest=json.loads(Path("forms/ba_2026_10_manifest.json").read_text())
entries=manifest["templates"]
assert len(entries)==15
assert sum(e["field_count"] for e in entries)==1341
assert sum(len(e["mappings"]) for e in entries)==64
for e in entries:
    tid=str(uuid.uuid5(uuid.NAMESPACE_URL,e["source_pdf_url"]+"#"+e["sha256"]+":mapping1"))
    vals=[tid,e["form_code"],e["version_label"],e["source_pdf_url"],"fictional-test-reference/"+e["filename"]]
    q("INSERT INTO form_template_versions(template_id,form_code,version_label,source_pdf_url,pdf_storage_ref,pdf_sha256,fetched_at,page_count,render_mode) VALUES ("+",".join(map(s,vals))+f",UNHEX('{e['sha256']}'),UTC_TIMESTAMP(6),{e['page_count']},"+s(e["render_mode"])+");")
    for idx,m in enumerate(e["mappings"],1):
        vals=[tid,f"f{idx:03d}","acroform",m["data_key"],m["data_type"],m["label_de"],m["label_en"],"applicant",m["pdf_field_name"]]
        q("INSERT INTO form_template_fields(template_id,field_code,render_mode,data_key,data_type,label_de,label_en,field_owner,pdf_field_name) VALUES ("+",".join(map(s,vals))+");")
    assert q(f"SELECT COUNT(*) FROM form_template_approvals WHERE template_id='{tid}';")=="0"
assert q("SELECT COUNT(*) FROM form_families WHERE form_code IN ('sgb2_eks','sgb2_uh1','sgb2_uh2','sgb2_uh3','sgb2_bb','sgb2_sv','sgb2_ve');")=="7"
print("PASS: 15 actual PDF manifest records, 64 candidate field mappings, zero approvals / 15 echte Vorlagen-Metadaten, 64 Feldzuordnungen, keine Freigaben")
