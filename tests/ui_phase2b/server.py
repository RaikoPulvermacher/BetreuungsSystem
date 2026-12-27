#!/usr/bin/env python3
"""Disposable localhost-only browser integration harness; no real records or external delivery."""
from pathlib import Path
import tempfile, hashlib, subprocess, sys, os, re, json, threading, uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs
from datetime import datetime, timezone
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/"scripts"))
from db_preflight import mysql, literal
from legal_emergency_preview import source_lookup, propose
from help_catalog import make_catalog, explain, PATTERN
from pdf_fixture import render
from signature_demo import SignatureDemo
DB=os.environ.get("MYSQL_DATABASE","")
CONTAINER=os.environ.get("UI_PHASE2B_CONTAINER")=="1"
assert DB=="ui_phase2b_test" and os.environ.get("MYSQL_HOST")==("db" if CONTAINER else "127.0.0.1"), "Only the isolated UI test DB is accepted"
LOCK=threading.RLock()
pending=None
def log(event, **data):
    print(json.dumps({"utc":datetime.now(timezone.utc).isoformat(),"event":event,**data},ensure_ascii=False),flush=True)
def u(i):return f"85000000-0000-0000-0000-{i:012d}"
ORG,USER,ACTOR,CLIENT,CASE,USER2,READER,APP1,APP2=map(u,range(1,10))
NOW="2026-12-27"; BEFORE="2026-01-01"
KEYS={"person.given_name":"Alex","person.family_name":"Muster","person.birth_date":"1990-01-01",
      "address.street":"Teststraße","address.house_number":"7","address.postal_code":"12345","address.locality":"Musterort"}
SERIES={k:u(i+20) for i,k in enumerate(KEYS)}
FORM={"ha":(u(40),APP1,"sgb2_ha","Test-Hauptantrag"),"wba":(u(41),APP2,"sgb2_wba","Test-Weiterbewilligung")}
def q(sql, allow_error=False):
    p=mysql(DB,sql)
    if p.returncode and not allow_error:
        log("sql-error",returncode=p.returncode,diagnostic=p.stderr.strip())
        raise RuntimeError(p.stderr.strip() or "MySQL failed")
    return p
def rows(sql):
    return [line.split("\t") for line in q(sql).stdout.strip().splitlines() if line]
def call(proc, vals, allow_error=False):
    return q("CALL "+proc+"("+",".join(literal(str(v)) if v is not None else "NULL" for v in vals)+");",allow_error)
def append(key,value,rev,actor=ACTOR,date=NOW,allow_error=False):
    return call("append_client_fact",[ORG,CLIENT,SERIES[key],rev,actor,date,None,"confirmed",json.dumps(value,ensure_ascii=False),CASE,None,None,None,None],allow_error)
def facts(date=NOW,app=APP1,actor=ACTOR):
    out={}
    for key,s in SERIES.items():
        p=call("get_client_fact_as_of",[ORG,CLIENT,s,actor,CASE,app,None,None,None,date])
        r=p.stdout.strip().split("\t")
        assert r[0]=="CANDIDATE",r
        out[key]={"value":json.loads(r[2]),"rev":int(r[1])}
    return out
def mappings(t):
    return rows(f"SELECT field_code,pdf_field_name,label_de,data_key FROM form_template_fields WHERE template_id='{t}' ORDER BY display_order")
def seed():
    q(f"""INSERT INTO organizations VALUES ('{ORG}','Fiktivbüro UI');
    INSERT INTO users(user_id,login_name) VALUES ('{USER}','ui-fixture-staff'),('{USER2}','ui-fixture-reader');
    INSERT INTO memberships VALUES ('{ORG}','{ACTOR}','{USER}','tester'),('{ORG}','{READER}','{USER2}','tester');
    INSERT INTO clients VALUES ('{ORG}','{CLIENT}','Alex Muster');
    INSERT INTO cases VALUES ('{ORG}','{CASE}','{CLIENT}','Testfall ohne Echtdaten','open');
    INSERT INTO applications VALUES ('{ORG}','{CASE}','{APP1}','initial',1,NULL,NULL),('{ORG}','{CASE}','{APP2}','renewal',1,NULL,NULL);
    INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES
    ('{ORG}','{CASE}','{ACTOR}','facts.confirm','2020-01-01'),('{ORG}','{CASE}','{ACTOR}','facts.share','2020-01-01'),('{ORG}','{CASE}','{ACTOR}','facts.read','2020-01-01'),
    ('{ORG}','{CASE}','{READER}','facts.read','2020-01-01');""")
    for key,value in KEYS.items():
        call("create_client_fact_series",[ORG,CLIENT,SERIES[key],key,ACTOR,CASE,None,None,None,None,None])
        assert append(key,value,0,date=BEFORE).stdout.strip()=="1"
    for form,(t,app,family,title) in FORM.items():
        labels=rows("SELECT data_key,data_type,label_de,label_en FROM form_data_fields WHERE data_key IN ("+",".join(map(literal,KEYS))+")")
        ordered=[next(l for l in labels if l[0]==key) for key in KEYS]
        m=[(f"f{i}",form+"_"+key.replace(".","_"),de,key) for i,(key,typ,de,en) in enumerate(ordered)]
        digest=hashlib.sha256(render(title,m,{})).hexdigest()
        q(f"INSERT INTO form_template_versions(template_id,form_code,version_label,source_pdf_url,pdf_storage_ref,pdf_sha256,fetched_at,page_count,render_mode) VALUES ('{t}','{family}','UI-FIKTIV','https://example.invalid/{form}','fixture:{form}',UNHEX('{digest}'),UTC_TIMESTAMP(),1,'acroform');")
        for i,((code,pdf_name,de,key),(_,typ,_,en)) in enumerate(zip(m,ordered)):
            q("INSERT INTO form_template_fields(template_id,field_code,render_mode,data_key,data_type,label_de,label_en,field_owner,required_flag,pdf_field_name,display_order) VALUES ("+
              ",".join(map(literal,[t,code,"acroform",key,typ,de,en,"applicant","1",pdf_name,str(i)]))+");")
        q(f"INSERT INTO form_template_approvals(organization_id,template_id,approved_by) VALUES ('{ORG}','{t}','{ACTOR}');")
        assert mappings(t)==[list(v) for v in m]
    log("seeded",data="exclusive fictional data",forms=list(FORM))

def candidate(table,operation,values):
    # Real existing Python operator/preflight script, including strict session guard.
    with tempfile.TemporaryDirectory() as d:
        path=Path(d)/"candidate.json"; path.write_text(json.dumps(values,ensure_ascii=False),encoding="utf-8")
        p=subprocess.run([sys.executable,str(ROOT/"scripts/db_preflight.py"),"candidate",table,operation,str(path)],text=True,capture_output=True)
    diagnostics=[]
    for line in p.stdout.splitlines():
        bits=line.split("\t")
        if len(bits)>=5 and PATTERN.fullmatch(bits[1]):
            kind=bits[1].rsplit("-",1)[1]
            constraint=bits[4].split(":",1)[0]
            associated=CATALOG["constraints"].get(bits[2],{}).get(constraint,[]) if kind in {"E009","E010","E011","E014"} else []
            diagnostics.append(explain(bits[1],CATALOG,detail=bits[4],severity=bits[0],
                                       related=[c+"-"+kind for c in associated]))
    for code in PATTERN.findall(p.stderr):
        diagnostics.append(explain(code,CATALOG,detail=p.stderr.strip()))
    if p.returncode and not diagnostics: raise RuntimeError(p.stderr or p.stdout or "candidate failed without diagnosis")
    log("preflight",table=table,operation=operation,returncode=p.returncode,diagnostics=diagnostics,output=p.stdout.strip(),stderr=p.stderr.strip())
    return {"ok":p.returncode==0,"diagnostics":diagnostics}
def native(p,table,column=None,constraint=None):
    raw=p.stderr.strip(); codes=PATTERN.findall(raw)
    if not codes:
        match=re.search(r"ERROR (\d+)",raw)
        if match:
            resolved=call("db_resolve_error",[table,column,constraint,match.group(1)])
            codes=[r.split("\t")[0] for r in resolved.stdout.splitlines()]
    result=[explain(c,CATALOG,detail=raw,related=codes if constraint else ()) for c in codes]
    if not result: result=[explain("MYSQL_UNMAPPED",CATALOG,detail=raw)]
    log("rejected-write",original=raw,diagnostics=result)
    return result
def check():
    p=subprocess.run([sys.executable,str(ROOT/"scripts/db_preflight.py"),"check","--deep"],text=True,capture_output=True)
    diagnostics=[explain(c,CATALOG,detail=line) for line in (p.stdout+"\n"+p.stderr).splitlines() for c in PATTERN.findall(line)]
    log("deep-check",returncode=p.returncode,stdout=p.stdout.strip(),stderr=p.stderr.strip())
    return {"ok":p.returncode==0,"output":p.stdout.strip(),"diagnostics":diagnostics}
def scenarios(name):
    if name=="required":return candidate("organizations","insert",{"organization_id":u(98)})
    if name=="null":return candidate("organizations","insert",{"organization_id":u(98),"name":None})
    if name=="type":return candidate("organizations","insert",{"organization_id":u(98),"name":123})
    if name=="long":return candidate("organizations","insert",{"organization_id":u(98),"name":"x"*201})
    if name=="unknown":return candidate("organizations","insert",{"organization_id":u(98),"name":"Test","undefined_field":1})
    if name=="duplicate":return candidate("organizations","insert",{"organization_id":ORG,"name":"Duplikat"})
    if name=="reference":return candidate("clients","insert",{"organization_id":u(98),"client_id":u(99),"display_name":"Test"})
    if name in ("range","date","check"):
        data={"organization_id":ORG,"case_id":CASE,"application_id":u(99),"application_type":"initial","schema_version":1}
        if name=="range":data["schema_version"]=-1
        if name=="date":data["period_from"]="2026-02-31"
        if name=="check":data["schema_version"]=0
        return candidate("applications","insert",data)
    if name=="partial":
        return candidate("cases","update",{"client_id":CLIENT})
    if name=="generated":
        return candidate("client_fact_series","update",{"case_key":CASE})
    if name=="drift":
        # Reversible DDL only inside the disposable test DB: prove schema drift
        # is reported, then restore and check before letting any domain writes run.
        q("ALTER TABLE organizations ADD COLUMN bs_ui_unregistered INT NULL")
        try:
            result=check()
            assert not result["ok"] and any(d["code"].endswith("-E013") for d in result["diagnostics"])
        finally:
            q("ALTER TABLE organizations DROP COLUMN bs_ui_unregistered")
        assert check()["ok"]
        return result
    if name=="unclassified":
        p=q("SELECT bs_ui_nonexistent FROM organizations",True)
        assert p.returncode
        return {"ok":False,"diagnostics":native(p,"organizations")}
    if name=="guard":
        p=q(f"SET FOREIGN_KEY_CHECKS=0; INSERT INTO organizations VALUES ('{u(99)}','MUST NOT WRITE');",True)
        assert p.returncode
        return {"ok":False,"diagnostics":native(p,"organizations")}
    if name=="permission":
        p=append("person.given_name","Unbefugt",facts()["person.given_name"]["rev"],READER,allow_error=True)
        assert p.returncode and "FACT_FORBIDDEN" in p.stderr
        return {"ok":False,"diagnostics":native(p,"client_fact_revisions")}
    if name=="conflict":
        # Actual composite FK rejection, with known constraint from the operation.
        # Resolve using its exact metadata from the SQL error, not arbitrary fields.
        p=q(f"INSERT INTO cases VALUES ('{ORG}','{u(99)}','{u(98)}','MUST NOT WRITE','open');",True)
        assert p.returncode
        mat=re.search(r"CONSTRAINT `([^`]+)`",p.stderr)
        if not mat: raise RuntimeError("No constraint in actual MySQL error: "+p.stderr)
        return {"ok":False,"diagnostics":native(p,"cases",constraint=mat.group(1))}
    raise ValueError("Unbekannter Testfall")
def make_pdf(form):
    t,app,family,title=FORM[form]
    confirmed=facts(app=app)
    m=mappings(t)
    values={code:confirmed[key]["value"] for code,_,_,key in m}
    pdf=render(title,m,values); fill=str(uuid.uuid4()); doc=str(uuid.uuid4())
    digest=hashlib.sha256(pdf).hexdigest()
    q(f"START TRANSACTION; INSERT INTO form_fill_revisions(organization_id,case_id,application_id,fill_id,revision,template_id,field_values,recorded_by) VALUES ('{ORG}','{CASE}','{app}','{fill}',1,'{t}',{literal(json.dumps(values,ensure_ascii=False))},'{ACTOR}');"
      f"INSERT INTO documents(organization_id,case_id,document_id,storage_ref) VALUES ('{ORG}','{CASE}','{doc}','temporary:{doc}');"
      f"INSERT INTO form_outputs(organization_id,case_id,application_id,fill_id,revision,document_id,pdf_sha256,generated_by) VALUES ('{ORG}','{CASE}','{app}','{fill}',1,'{doc}',UNHEX('{digest}'),'{ACTOR}'); COMMIT;")
    assert rows(f"SELECT HEX(pdf_sha256) FROM form_outputs WHERE document_id='{doc}'")[0][0].lower()==digest
    log("pdf-generated",form=form,sha256=digest,values=values,confirmation_revisions={k:v["rev"] for k,v in confirmed.items()})
    return pdf
def coverage():
    field_codes=list(CATALOG["fields"]); table_codes=[c+"-V000" for c in CATALOG["tables"]]+["BS-M024-T000-V000"]
    count=0
    for p in field_codes+table_codes:
        for e in CATALOG["errors"]:
            d=explain(p+"-"+e,CATALOG)
            assert d["verified"] and d["action"] and d["title"]
            count+=1
    assert not explain("BS-M999-T999-V999-E999",CATALOG)["verified"]
    return {"fields":len(field_codes),"tables":len(CATALOG["tables"]),"error_types":len(CATALOG["errors"]),"renderable_combinations":count,"friendly_labels":sum(f["label_kind"]=="friendly" for f in CATALOG["fields"].values()),"derived_labels":sum(f["label_kind"]=="derived" for f in CATALOG["fields"].values()),"technical_labels":sum(f["label_kind"]=="technical" for f in CATALOG["fields"].values())}
class Handler(BaseHTTPRequestHandler):
    def send(self,data,status=200,typ="application/json; charset=utf-8"):
        if not isinstance(data,bytes):data=json.dumps(data,ensure_ascii=False).encode()
        self.send_response(status);self.send_header("Content-Type",typ);self.send_header("Content-Length",str(len(data)));self.send_header("Cache-Control","no-store");self.end_headers();self.wfile.write(data)
    def do_GET(self):self.handle_route(False)
    def do_POST(self):self.handle_route(True)
    def handle_route(self,post):
        global pending
        path=urlparse(self.path); args=parse_qs(path.query)
        try:
            if post:
                if self.headers.get("Origin")!="http://127.0.0.1:8765":return self.send({"error":"Nur lokale Testoberfläche"},403)
                n=int(self.headers.get("Content-Length","0")); assert 0<n<65536
                data=json.loads(self.rfile.read(n))
            with LOCK:
                if path.path=="/api/signature/state" and not post:return self.send(SIG.state())
                if path.path=="/api/signature/capture" and post:return self.send(SIG.capture())
                if path.path=="/api/signature/request" and post:return self.send(SIG.request(data["purpose"],data.get("method","graphical")))
                if path.path=="/api/signature/decide" and post:return self.send(SIG.decide(data["decision"],data["hash"],bool(data.get("wrong_actor"))))
                if path.path=="/api/signature/apply" and post:return self.send(SIG.apply(bool(data.get("change")),bool(data.get("purpose_change")),bool(data.get("recipient_change"))))
                if path.path=="/api/signature/preview" and not post:
                    rid=args.get("id",[""])[0]
                    if rid in SIG.docs:return self.send(SIG.docs[rid][3],typ="application/pdf")
                    return self.send({"error":"Kein Testdokument."},404)
                if path.path=="/api/signature/output" and not post:
                    rid=args.get("id",[""])[0]
                    if rid in SIG.outputs:return self.send(SIG.outputs[rid],typ="application/pdf")
                    return self.send({"error":"Keine dokumentierte Verwendung."},403)
                if path.path=="/api/state" and not post:
                    return self.send({"current":facts(),"old":facts(BEFORE),"pending":pending,"coverage":COVERAGE})
                if path.path=="/api/catalog" and not post:return self.send(CATALOG)
                if path.path=="/api/help" and not post:
                    return self.send(explain(args.get("code",[""])[0],CATALOG,severity="PREVIEW"))
                if path.path=="/api/check" and post:return self.send(check())
                if path.path=="/api/scenario" and post:return self.send(scenarios(data["name"]))
                if path.path=="/api/propose" and post:
                    if pending:return self.send({"error":"Es besteht bereits ein offener Testantrag."},409)
                    value=data["given_name"]
                    if not isinstance(value,str) or not value.strip():return self.send({"error":"Vorname darf nicht leer sein."},400)
                    current=facts(); prev=current["person.given_name"]
                    result=candidate("clients","update",{"display_name":value+" "+current["person.family_name"]["value"]})
                    if not result["ok"]:return self.send(result,422)
                    if value==prev["value"]:return self.send({"ok":True,"message":"Keine Änderung."})
                    pending={"old":prev["value"],"new":value,"base_revision":prev["rev"],"status":"pending","notice":"Fiktiver Hinweis an Betreuer: Namensänderung prüfen. Kein Versand."}
                    log("proposal-only",proposal=pending)
                    return self.send({"ok":True,"pending":pending,"message":"Änderung vorgeschlagen, Stammdaten bleiben bestätigt."})
                if path.path=="/api/approve" and post:
                    if not pending:return self.send({"error":"Kein offener Testantrag."},409)
                    p=append("person.given_name",pending["new"],pending["base_revision"],allow_error=True)
                    if p.returncode:return self.send({"ok":False,"diagnostics":native(p,"client_fact_revisions")},409)
                    log("approved",new_revision=p.stdout.strip(),proposal=pending)
                    pending=None;return self.send({"ok":True,"message":"Änderung bestätigt. Alte Revision bleibt bestehen."})
                if path.path=="/api/pdf" and not post:
                    if pending:return self.send({"error":"Offene Namensänderung: Test-PDF bis zur Prüfung gesperrt."},409)
                    return self.send(make_pdf(args["form"][0]),typ="application/pdf")
                if path.path=="/api/legal" and post:
                    result=propose({"application_pending":True,"communication_gap":True,"payment_missing":True,"basic_needs_at_risk":True,"benefit_sgb2":True},source_lookup(DB))
                    log("legal-preview",priority=result["priority"],automatic_submission=result["automatic_submission"],tasks=len(result["tasks"]))
                    return self.send(result)
                if not post:
                    filename={"/":"inspector.html","/inspector.html":"inspector.html","/entry.html":"entry.html","/pdf.html":"pdf.html","/signature.html":"signature.html","/app.js":"app.js","/style.css":"style.css"}.get(path.path)
                    if filename:
                        f=Path(__file__).parent/"static"/filename
                        return self.send(f.read_bytes(),typ={"html":"text/html; charset=utf-8","js":"application/javascript; charset=utf-8","css":"text/css; charset=utf-8"}[filename.rsplit(".",1)[-1]])
                return self.send({"error":"Unbekannte Route"},404)
        except Exception as exc:
            log("route-error",path=path.path,error=str(exc));return self.send({"error":"Testfehler: "+str(exc)},500)
if __name__=="__main__":
    CATALOG=make_catalog(rows)
    COVERAGE=coverage();log("help-coverage",**COVERAGE)
    assert check()["ok"]
    seed()
    SIG=SignatureDemo(q,rows,literal,native,log,ORG,CASE,CLIENT,ACTOR,READER)
    SIG.seed()
    ThreadingHTTPServer(("0.0.0.0" if CONTAINER else "127.0.0.1",8765),Handler).serve_forever()
