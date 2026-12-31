#!/usr/bin/env python3
"""Import pinned, unmodified official PDFs locally; produce unapproved SQL and private inventory.
No network access, no template approvals, no patient records, no overwrite of existing PDFs.
Run after migration 009. Only use blank templates acquired from official sources.
"""
import argparse, hashlib, io, json, os, re, uuid
from pathlib import Path
from pypdf import PdfReader
from pypdf.generic import ArrayObject, DictionaryObject, IndirectObject

def sqlstr(s):
    # Hex expression avoids SQL mode-dependent quoting and untrusted text injection.
    if s is None:
        return "NULL"
    return "CONVERT(UNHEX('%s') USING utf8mb4)" % str(s).encode("utf-8").hex()

# REV-20261231-005: walk reachable object dictionaries, not only top-level annotations.
# This is a conservative screening step, NOT a PDF sanitizer or approval.
def has_blocked_content(root):
    stack = [root]
    seen_refs = set()
    seen_objects = set()
    forbidden_keys = {"/AA", "/OpenAction", "/JS", "/JavaScript", "/EmbeddedFiles",
                      "/EF", "/AF", "/XFA", "/RichMediaContent", "/RichMediaSettings",
                      "/Movie", "/Sound", "/3D", "/Launch"}
    dangerous_actions = {"/JavaScript", "/Launch", "/SubmitForm", "/ImportData", "/GoToR",
                         "/GoToE", "/Rendition", "/Movie", "/Sound", "/RichMediaExecute",
                         "/SetOCGState", "/Hide", "/ResetForm", "/Named", "/Thread"}
    while stack:
        obj = stack.pop()
        if isinstance(obj, IndirectObject):
            token = (obj.idnum, obj.generation)
            if token in seen_refs:
                continue
            seen_refs.add(token)
            obj = obj.get_object()
        if not isinstance(obj, (DictionaryObject, ArrayObject)):
            continue
        if id(obj) in seen_objects:
            continue
        seen_objects.add(id(obj))
        if len(seen_objects) > 100_000:
            raise ValueError("PDF object screening limit exceeded")
        if isinstance(obj, DictionaryObject):
            if forbidden_keys.intersection(obj.keys()) or str(obj.get("/S")) in dangerous_actions:
                return True
            if str(obj.get("/Subtype")) in {"/FileAttachment", "/RichMedia", "/3D", "/Screen", "/Movie", "/Sound"}:
                return True
            stack.extend(obj.values())
        else:
            stack.extend(obj)
    return False


def inspect_pdf(path, entry, *, blob=None):
    if blob is None:
        blob=path.read_bytes()
    if len(blob)!=entry["bytes"] or hashlib.sha256(blob).hexdigest()!=entry["sha256"]:
        raise ValueError(f"{path.name}: official bytes changed; inspect and version a new manifest first")
    if not blob.startswith(b"%PDF-"):
        raise ValueError(f"{path.name}: not PDF")
    r=PdfReader(io.BytesIO(blob),strict=False)
    if r.is_encrypted:
        raise ValueError("encrypted PDF")
    fields=r.get_fields() or {}
    root=r.trailer["/Root"]
    blocked=has_blocked_content(root)
    widgets={}
    count=0
    for page_no,page in enumerate(r.pages,1):
        if page.get("/AA"):
            blocked=True
        for ref in (page.get("/Annots").get_object() if page.get("/Annots") else []):
            obj=ref.get_object()
            a=obj.get("/A")
            if obj.get("/AA") or (a and str(a.get_object().get("/S"))!="/URI"):
                blocked=True
            if str(obj.get("/Subtype"))!="/Widget":
                continue
            count+=1
            hierarchy=[]
            cur=obj
            seen=set()
            while cur:
                if cur.get("/T"):
                    hierarchy.append(str(cur["/T"]))
                parent=cur.get("/Parent")
                if not parent:
                    break
                token=(getattr(parent,"idnum",None),getattr(parent,"generation",None))
                if token in seen:
                    raise ValueError("cyclic widget parent")
                seen.add(token)
                cur=parent.get_object()
            key=".".join(reversed(hierarchy))
            widgets.setdefault(key,[]).append(page_no)
    if len(r.pages)!=entry["page_count"] or len(fields)!=entry["field_count"] or count!=entry["widget_count"]:
        raise ValueError("PDF structure changed")
    if blocked!=(entry["render_mode"]=="unsupported"):
        raise ValueError("active-content/attachment status changed; review")
    for m in entry["mappings"]:
        key=m["pdf_field_name"]
        if blocked or key not in fields or key not in widgets or str(fields[key].get("/FT"))!="/Tx":
            raise ValueError(f"unverified field: {key}")
    inventory=[{"name":k,"pdf_type":str(v.get("/FT","")),"pages":widgets.get(k,[]),"flags":int(v.get("/Ff",0))} for k,v in fields.items()]
    return inventory

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest",type=Path,required=True)
    parser.add_argument("--input-dir",type=Path,required=True)
    parser.add_argument("--private-store",type=Path,required=True,help="New private directory, not public web root or repository")
    args=parser.parse_args()
    manifest=json.loads(args.manifest.read_text())
    target=args.private_store.resolve()
    repo=Path(__file__).resolve().parents[1]
    if target==repo or repo in target.parents:
        raise ValueError("private store must be outside the repository")
    if target.exists():
        raise ValueError("use a new private store; never overwrite")
    entries=manifest["templates"]
    reports=[]
    statements=["-- Run once as authorized migration/import administrator after migration 009.",
                "-- No approvals. Blank originals stay in the private storage directory.",
                "SET NAMES utf8mb4;","START TRANSACTION;"]
    verified=[]
    for e in entries:
        fn=e["filename"]
        if Path(fn).name!=fn or not re.fullmatch(r"[A-Za-z0-9_-]+\.pdf",fn):
            raise ValueError("unsafe filename")
        src=args.input_dir/fn
        blob=src.read_bytes()
        inventory=inspect_pdf(src,e,blob=blob)
        template_id=str(uuid.uuid5(uuid.NAMESPACE_URL,e["source_pdf_url"]+"#"+e["sha256"]+":mapping1"))
        dest=target/"templates"/fn
        values=[template_id,e["form_code"],e["version_label"],e["source_pdf_url"],str(dest)]
        statements.append("INSERT INTO form_template_versions(template_id,form_code,version_label,source_pdf_url,pdf_storage_ref,pdf_sha256,fetched_at,page_count,render_mode) VALUES ("+",".join(map(sqlstr,values))+f",UNHEX('{e['sha256']}'),UTC_TIMESTAMP(6),{e['page_count']},"+sqlstr(e["render_mode"])+");")
        for idx,m in enumerate(e["mappings"],1):
            # Mapping names are exact verified AcroForm field names; no guessed fields.
            vals=[template_id,f"f{idx:03d}","acroform",m["data_key"],m["data_type"],m["label_de"],m["label_en"],"applicant",m["pdf_field_name"]]
            statements.append("INSERT INTO form_template_fields(template_id,field_code,render_mode,data_key,data_type,label_de,label_en,field_owner,pdf_field_name) VALUES ("+",".join(map(sqlstr,vals))+");")
        reports.append({"template_id":template_id,"form_code":e["form_code"],"sha256":e["sha256"],"blocked":e["render_mode"]=="unsupported","all_fields":inventory,"candidate_mappings":e["mappings"],"approved":False})
        verified.append((blob,dest))
    statements.append("COMMIT;")
    target.mkdir(mode=0o700,parents=True,exist_ok=False)
    (target/"templates").mkdir(mode=0o700)
    for blob,dest in verified:
        # REV-20261231-005: persist exactly the bytes inspected and hashed.
        with dest.open("xb") as output:
            output.write(blob)
        os.chmod(dest,0o600)
    (target/"import.sql").write_text("\n".join(statements)+"\n",encoding="utf-8")
    (target/"inventory.json").write_text(json.dumps(reports,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    for name in ("import.sql","inventory.json"):
        os.chmod(target/name,0o600)
    print(f"PASS: {len(reports)} pinned originals, {sum(len(x['all_fields']) for x in reports)} fields, {sum(len(x['candidate_mappings']) for x in reports)} candidate mappings, zero approvals")
if __name__=="__main__":
    main()
