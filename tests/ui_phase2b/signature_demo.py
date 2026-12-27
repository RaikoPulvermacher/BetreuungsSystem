"""Loopback-only test harness. No real signatures, real mail or real bank access."""
import hashlib,uuid,zlib,struct
from pdf_fixture import render
def digest(b):return hashlib.sha256(b).hexdigest()
def png_chunk(tag,b):return struct.pack(">I",len(b))+tag+b+struct.pack(">I",zlib.crc32(tag+b)&0xffffffff)
W,H=96,24
RGB=bytes(c for y in range(H) for x in range(W) for c in ((172,62,38) if ((x+y)//8)%2 else (245,226,210)))
PNG=b"\x89PNG\r\n\x1a\n"+png_chunk(b"IHDR",struct.pack(">IIBBBBB",W,H,8,2,0,0,0))+png_chunk(b"IDAT",zlib.compress(b"".join(b"\0"+RGB[y*W*3:(y+1)*W*3] for y in range(H))))+png_chunk(b"IEND",b"")
PURPOSE={"power_of_attorney":("Test-Vollmacht","Fiktive Bank","Einmalige Anfrage; keine echte Kontovollmacht."),
         "privacy_consent":("Test-Datenschutzfreigabe","Fiktive Stelle","Einmalige Zustimmung für die angezeigte Datenweitergabe."),
         "application":("Test-Antrag","Fiktives Amt","Einmalige Zustimmung zum dargestellten Testantrag.")}
HELP={
 "only verified client may register asset":"Nur die identifizierte betreute Person darf die Testgrafik hinterlegen.",
 "only verified client may decide":"Nur die bestätigte betreute Person darf diese Freigabe erteilen, verweigern oder widerrufen.",
 "no active client approval":"Die Freigabe fehlt, wurde abgelehnt oder widerrufen. Kein Dokument mit Testmarkierung erzeugen.",
 "document changed; new approval required":"Die Dokumentversion wurde verändert. Erstellen Sie eine neue Freigabe für genau diese Version.",
 "document version changed":"Die angezeigte Dokumentversion stimmt nicht mit der Anfrage überein.",
 "purpose differs from release":"Der neue Verwendungszweck weicht ab. Neue Freigabe erforderlich.",
 "recipient differs from release":"Der Empfänger stimmt nicht mit der Freigabe überein.",
 "release expired":"Die Freigabe ist abgelaufen. Fordern Sie eine neue Freigabe an.",
 "release already used":"Diese Freigabe wurde bereits einmal verwendet. Eine erneute Verwendung ist gesperrt.",
 "graphical signature not authorized for form":"Dieses Dokument benötigt eine andere oder noch ungeklärte Signaturform. Keine Bildmarkierung zulässig.",
 "signature asset revoked or missing":"Die hinterlegte Testgrafik ist gesperrt oder fehlt.",
 "signature asset unavailable":"Es steht keine aktive hinterlegte Testgrafik zur Verfügung.",
 "only assigned authorized guardian may use release":"Dieser Betreuer darf die Freigabe nicht verwenden.",
}
class SignatureDemo:
 def __init__(self,q,rows,literal,native,log,org,case,person,staff,client_actor):
  self.q=q;self.rows=rows;self.lit=literal;self.native=native;self.log=log
  self.org=org;self.case=case;self.person=person;self.staff=staff;self.client_actor=client_actor
  self.asset=str(uuid.uuid4());self.evidence=str(uuid.uuid4());self.policy=str(uuid.uuid4());self.ctx=",".join(map(literal,[org,case,person]))
  self.docs={};self.outputs={};self.last=None
 def v(self,*args):return ",".join(self.lit(x) if x is not None else "NULL" for x in args)
 def docsql(self,doc,ref):return f"INSERT INTO documents(organization_id,case_id,document_id,storage_ref) VALUES ({self.v(self.org,self.case,doc,ref)});"
 def seed(self):
  p=[] 
  for who,permission in [(self.staff,"identity.bind"),(self.staff,"signature.request"),(self.staff,"signature.review"),(self.staff,"signature.apply"),(self.client_actor,"signature.asset"),(self.client_actor,"signature.decide")]:
   p.append(f"({self.v(self.org,self.case,who,permission,'2020-01-01')})")
  self.q("INSERT INTO case_permissions(organization_id,case_id,membership_id,permission_code,valid_from) VALUES "+",".join(p)+";"+
     f"INSERT INTO practice_client_identity_versions(organization_id,case_id,client_id,client_membership_id,binding_state,reason,recorded_by,revision) VALUES ({self.ctx},{self.v(self.client_actor,'confirmed','Fiktive persönliche Identitätsprüfung',self.staff)},1);"+
     self.docsql(self.evidence,"fixture:personal-enrolment-consent")+self.docsql(self.policy,"fixture:reviewed-demo-policy"))
 def diag(self,p,table):
  d=self.native(p,table)
  for a in d:
   for raw,help in HELP.items():
    if raw in p.stderr:a["action"]=help;break
  return {"ok":False,"diagnostics":d}
 def capture(self):
  p=self.q(f"INSERT INTO signature_assets(organization_id,case_id,client_id,asset_id,protected_storage_ref,asset_sha256,capture_evidence_document_id,recorded_by) VALUES ({self.ctx},{self.v(self.asset,'fixture:private-test-marker')},UNHEX('{digest(PNG)}'),{self.v(self.evidence,self.client_actor)});",True)
  return self.diag(p,"signature_assets") if p.returncode else {"ok":True,"message":"Fiktive Testgrafik hinterlegt. Keine echte Unterschrift."}
 def state(self):
  a=self.rows(f"SELECT COUNT(*) FROM signature_assets WHERE organization_id={self.lit(self.org)} AND asset_id={self.lit(self.asset)}")[0][0]
  r=None
  if self.last:
   raw=self.rows(f"SELECT r.purpose,r.recipient_label,r.purpose_detail,HEX(r.document_sha256),r.expires_at,r.signature_method,COALESCE((SELECT d.decision FROM signature_decisions d WHERE d.organization_id=r.organization_id AND d.case_id=r.case_id AND d.client_id=r.client_id AND d.request_id=r.request_id ORDER BY revision DESC LIMIT 1),'pending'),EXISTS(SELECT 1 FROM signature_uses s WHERE s.organization_id=r.organization_id AND s.case_id=r.case_id AND s.client_id=r.client_id AND s.request_id=r.request_id),r.expires_at<=UTC_TIMESTAMP(6) FROM signature_requests r WHERE r.organization_id={self.lit(self.org)} AND r.request_id={self.lit(self.last)}")[0]
   r=dict(zip(["purpose","recipient","reason","hash","expiry","method","decision","used","expired"],raw));r["id"]=self.last;r["used"]=r["used"]=="1";r["expired"]=r["expired"]=="1"
  return {"asset":a=="1","request":r}
 def request(self,purpose,method="graphical"):
  if purpose not in PURPOSE or method not in ("graphical","qualified","unassessed"):return {"ok":False,"error":"Ungültige Testauswahl."}
  label,recipient,reason=PURPOSE[purpose]
  rid,doc=str(uuid.uuid4()),str(uuid.uuid4())
  mapping=[("person","person","Betreute Testperson",""),("purpose","purpose","Zweck",""),("recipient","recipient","Empfänger",""),("details","details","Begrenzung","")]
  values={"person":"Alex Muster (fiktiv)","purpose":label,"recipient":recipient,"details":reason}
  unsigned=render(label,mapping,values)
  sql="START TRANSACTION;"+self.docsql(doc,"fixture:unsigned:"+rid)+f"INSERT INTO signature_requests(organization_id,case_id,client_id,request_id,asset_id,document_id,document_sha256,purpose,recipient_label,purpose_detail,signature_method,policy_evidence_document_id,expires_at,requested_by) VALUES ({self.ctx},{self.v(rid,self.asset,doc)},UNHEX('{digest(unsigned)}'),{self.v(purpose,recipient,reason,method,self.policy if method=='graphical' else None)},TIMESTAMPADD(MINUTE,15,UTC_TIMESTAMP(6)),{self.lit(self.staff)}); COMMIT;"
  p=self.q(sql,True)
  if p.returncode:return self.diag(p,"signature_requests")
  self.docs[rid]=(label,mapping,values,unsigned,purpose,recipient);self.last=rid
  self.log("signature-request",id=rid,hash=digest(unsigned),purpose=purpose,recipient=recipient,delivery="simulated, no mail")
  return {"ok":True,"message":"Freigabe angefordert. E-Mail-Hinweis nur simuliert."}
 def decide(self,decision,hashval,wrong_actor=False):
  if not self.last or decision not in ("approved","declined","revoked") or not isinstance(hashval,str) or len(hashval)!=64 or any(c not in "0123456789abcdefABCDEF" for c in hashval):return {"ok":False,"error":"Keine gültige Anfrage."}
  p=self.q(f"INSERT INTO signature_decisions(organization_id,case_id,client_id,request_id,revision,decision,document_sha256,decided_by) VALUES ({self.ctx},{self.lit(self.last)},{2 if decision=='revoked' else 1},{self.lit(decision)},UNHEX('{hashval}'),{self.lit(self.staff if wrong_actor else self.client_actor)});",True)
  if p.returncode:return self.diag(p,"signature_decisions")
  self.log("signature-decision",id=self.last,decision=decision);return {"ok":True,"message":{"approved":"Freigabe erteilt.","declined":"Freigabe verweigert.","revoked":"Freigabe widerrufen."}[decision]}
 def apply(self,change=False,purpose_change=False,recipient_change=False):
  if not self.last:return {"ok":False,"error":"Keine Anfrage."}
  title,mapping,values,unsigned,purpose,recipient=self.docs[self.last]
  if change:unsigned=unsigned+b"\n% modified fixture"
  if purpose_change:purpose="privacy_consent" if purpose!="privacy_consent" else "application"
  if recipient_change:recipient="Andere fiktive Stelle"
  # Candidate output never leaves process memory before the DB commits its sole use.
  # The renderer has access only to the non-signature test PNG; verify its catalog hash.
  stored=self.rows(f"SELECT HEX(asset_sha256) FROM signature_assets WHERE organization_id={self.lit(self.org)} AND asset_id={self.lit(self.asset)}")
  if not stored or stored[0][0].lower()!=digest(PNG):return {"ok":False,"error":"Testgrafik fehlt oder Hash stimmt nicht."}
  signed=render(title,mapping,values,marker=(W,H,RGB));doc=str(uuid.uuid4())
  p=self.q("START TRANSACTION;"+self.docsql(doc,"fixture:signed:"+self.last)+f"INSERT INTO signature_uses(organization_id,case_id,client_id,request_id,actual_document_sha256,purpose,recipient_label,output_document_id,output_sha256,used_by) VALUES ({self.ctx},{self.lit(self.last)},UNHEX('{digest(unsigned)}'),{self.v(purpose,recipient,doc)},UNHEX('{digest(signed)}'),{self.lit(self.staff)}); COMMIT;",True)
  if p.returncode:return self.diag(p,"signature_uses")
  self.outputs[self.last]=signed;self.log("signature-used",id=self.last,output_sha256=digest(signed))
  return {"ok":True,"message":"Einmalig freigegebenes Test-PDF erzeugt. Kein Versand, keine echte Unterschrift."}
