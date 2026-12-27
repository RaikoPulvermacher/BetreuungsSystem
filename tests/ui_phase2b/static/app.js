"use strict";
const $=id=>document.getElementById(id);
const h=(tag,value,cls)=>{let n=document.createElement(tag);if(value!==undefined)n.textContent=value;if(cls)n.className=cls;return n};
const labels={"person.given_name":"Vorname","person.family_name":"Nachname","person.birth_date":"Geburtsdatum","address.street":"Straße","address.house_number":"Hausnummer","address.postal_code":"PLZ","address.locality":"Wohnort"};
let state, catalog, pdfUrl;
async function api(url,data){const options=data===undefined?{}:{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify(data)};const r=await fetch(url,options);return {status:r.status,...await r.json()}}
function message(target,text,ok){target.replaceChildren(h("div",text,"status "+(ok?"ok":"error")))}
function showHelp(d){
 const target=$("help-content");target.replaceChildren(h("h2",d.title),h("p",d.action),h("p","Originalkennung: "+d.code,"meta"));
 if(d.field){if(d.field.label_kind!=="friendly")target.append(h("p","Automatisch abgeleitete Feldbezeichnung; fachliche Benennung noch zu bestätigen.","muted"));target.append(h("p", "Tabelle: "+d.field.table+" · Feld: "+d.field.column+" · Typ: "+d.field.type,"meta"))}
 if(d.severity==="PREVIEW")target.append(h("div","Katalogvorschau – kein tatsächlich aufgetretener Fehler.","status"));
 if(d.related?.length){target.append(h("h3","Weitere Felder derselben Regel"));let ul=h("ul");for(const x of d.related)ul.append(h("li",x.field.label+" ("+x.code+")"));target.append(ul)}
 if(d.detail){let details=h("details");details.append(h("summary","Technische Originaldiagnose"),h("pre",d.detail));target.append(details)}
 $("help").showModal();
}
function diagnostics(target,result){
 target.replaceChildren();if(result.error){message(target,result.error,false);return}
 target.append(h("div",result.ok?"Prüfung ohne blockierenden Fehler.":"Prüfung hat den Vorgang gestoppt.","status "+(result.ok?"ok":"error")));
 for(const d of result.diagnostics||[]){const item=h("div",undefined,"diagnostic"),b=h("button","Hilfe anzeigen","secondary");b.type="button";b.onclick=()=>showHelp(d);item.append(h("strong",d.title),h("code",d.code),b);target.append(item)}
 if(result.output)target.append(h("pre",result.output));
}
function facts(target,values){target.replaceChildren();for(const [key,x] of Object.entries(values)){target.append(h("dt",labels[key]||key),h("dd",x.value+" · Rev. "+x.rev))}}
async function refresh(){state=await api("/api/state");if(state.error)throw Error(state.error);return state}
function guarded(button,target,fn){button.addEventListener("click",async()=>{button.disabled=true;try{await fn()}catch(e){message(target,"Testfehler: "+e.message,false)}finally{button.disabled=false}})}
async function inspector(){
 await refresh();catalog=await api("/api/catalog");
 const c=state.coverage;$("metrics").replaceChildren();
 for(const [number,label] of [[c.tables,"Tabellen"],[c.fields,"Feldkennungen"],[c.error_types,"Fehlerarten"],[c.renderable_combinations.toLocaleString("de-DE"),"Hilfetext-Kombinationen"]]){let box=h("div");box.append(h("div",number,"metric"),h("small",label));$("metrics").append(box)}
 facts($("current"),state.current);facts($("history"),state.old)
 for(const [code,f] of Object.entries(catalog.fields))$("field").append(new Option(f.table+" · "+f.label+" ("+code+")",code))
 for(const [code,t] of Object.entries(catalog.tables))$("field").append(new Option(t+" · Tabellenkontext",code+"-V000"))
 $("field").append(new Option("Datenbanksystem · Systemkontext","BS-M024-T000-V000"))
 for(const [code,e] of Object.entries(catalog.errors))$("error-type").append(new Option(code+" · "+e.de,code))
 guarded($("preview-help"),$("metrics"),async()=>showHelp(await api("/api/help?code="+encodeURIComponent($("field").value+"-"+$("error-type").value))))
 guarded($("check"),$("check-result"),async()=>diagnostics($("check-result"),await api("/api/check",{})))
 guarded($("run-scenario"),$("scenario-result"),async()=>diagnostics($("scenario-result"),await api("/api/scenario",{name:$("scenario").value})))
 guarded($("legal"),$("legal-result"),async()=>{const r=await api("/api/legal",{});if(r.error)throw Error(r.error);const out=$("legal-result");out.replaceChildren(h("p","Priorität: "+r.priority+" · Kein automatischer Versand","status"));for(const t of r.tasks){const p=h("p",t.text);if(t.source){const a=h("a",t.source.citation+" – "+t.source.snapshot_status);a.href=t.source.url;a.target="_blank";a.rel="noopener noreferrer";p.append(h("br"),a)}out.append(p)}})
}
async function entry(){
 async function update(){await refresh();$("given-name").value=state.current["person.given_name"].value;const read=$("readonly-fields");read.replaceChildren();for(const [k,v] of Object.entries(state.current)){if(k==="person.given_name")continue;let label=h("label",labels[k]),i=h("input");i.value=v.value;i.readOnly=true;read.append(label,i)}
  $("pending").replaceChildren(h("div",state.pending?state.pending.old+" → "+state.pending.new+"\n"+state.pending.notice:"Kein offener Änderungsantrag","status "+(!state.pending?"ok":"")));$("approve").disabled=!state.pending}
 await update();$("proposal").onsubmit=async e=>{e.preventDefault();const target=$("proposal-result");try{const r=await api("/api/propose",{given_name:$("given-name").value});if(r.diagnostics)diagnostics(target,r);else message(target,r.message||r.error,r.ok);if(r.ok)await update()}catch(e){message(target,e.message,false)}}
 $("approve").onclick=async()=>{const target=$("approval-result");$("approve").disabled=true;try{const r=await api("/api/approve",{});if(r.diagnostics)diagnostics(target,r);else message(target,r.message||r.error,r.ok);await update()}catch(e){message(target,e.message,false)}}
}
async function pdf(){
 for(const id of ["ha","wba"])guarded($(id),$("pdf-result"),async()=>{
  const r=await fetch("/api/pdf?form="+id);if(!r.ok){const p=await r.json();message($("pdf-result"),p.error,false);$("pdf-frame").hidden=true;$("download").hidden=true;return}
  if(pdfUrl)URL.revokeObjectURL(pdfUrl);pdfUrl=URL.createObjectURL(await r.blob());$("pdf-frame").src=pdfUrl;$("pdf-frame").hidden=false;$("download").href=pdfUrl;$("download").hidden=false;message($("pdf-result"),"PDF aus bestätigten Daten erzeugt und in MySQL protokolliert.",true)
 })
}
async function signature(){
 let current=null;
 async function update(){
  const s=await api("/api/signature/state");if(s.error)throw Error(s.error);current=s.request;
  $("sig-asset").replaceChildren(h("p",s.asset?"Testgrafik hinterlegt (nicht abrufbar).":"Noch keine Testgrafik.","status "+(s.asset?"ok":"")));
  $("sig-capture").disabled=s.asset;
  $("sig-state").replaceChildren(h("p",current?current.recipient+" · "+current.reason+"\nStatus: "+(current.used?"verwendet":current.expired?"abgelaufen":current.decision):"Keine Anfrage.","status"));
  $("sig-preview").hidden=!current;$("sig-download").hidden=!current?.used;
  if(current){$("sig-state").append(h("code","Dokument-SHA256: "+current.hash));$("sig-preview").href="/api/signature/preview?id="+current.id;$("sig-download").href="/api/signature/output?id="+current.id}
 }
 async function action(target,url,data){const r=await api(url,data);if(r.diagnostics)diagnostics(target,r);else message(target,r.message||r.error,r.ok);await update();return r}
 await update();
 guarded($("sig-capture"),$("sig-asset"),async()=>action($("sig-asset"),"/api/signature/capture",{}));
 guarded($("sig-request"),$("sig-request-result"),async()=>{const r=await action($("sig-request-result"),"/api/signature/request",{purpose:$("sig-purpose").value,method:$("sig-method").value});if(r.ok){$("sig-reviewed").checked=false;$("sig-decision-result").replaceChildren();$("sig-use-result").replaceChildren()}});
 for(const [id,decision,wrong] of [["sig-approve","approved",false],["sig-decline","declined",false],["sig-revoke","revoked",false],["sig-wrong-actor","approved",true]])guarded($(id),$("sig-decision-result"),async()=>{
  if(!current){message($("sig-decision-result"),"Keine Anfrage.",false);return}
  if(decision==="approved"&&!wrong&&!$("sig-reviewed").checked){message($("sig-decision-result"),"Bitte zuerst die konkrete Dokumentversion prüfen.",false);return}
  await action($("sig-decision-result"),"/api/signature/decide",{decision,hash:current.hash,wrong_actor:wrong})
 });
 for(const [id,data] of [["sig-apply",{}],["sig-change",{change:true}],["sig-purpose-change",{purpose_change:true}],["sig-recipient-change",{recipient_change:true}]])guarded($(id),$("sig-use-result"),async()=>action($("sig-use-result"),"/api/signature/apply",data));
}

document.addEventListener("DOMContentLoaded",async()=>{try{const page=document.body.dataset.page;document.querySelector("nav a[href='/"+page+".html']").setAttribute("aria-current","page");await ({inspector,entry,pdf,signature})[page]();document.body.dataset.ready="true"}catch(e){document.body.prepend(h("p","Initialisierung fehlgeschlagen: "+e.message,"status error"));document.body.dataset.ready="error"}})
