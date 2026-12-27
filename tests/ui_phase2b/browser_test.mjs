import assert from "node:assert/strict";
import {spawn,execFileSync} from "node:child_process";
import {mkdtempSync,writeFileSync,rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
const profile=mkdtempSync(join(tmpdir(),"ui-phase2b-browser-"));
const chrome=spawn(process.env.CHROME_BIN||"google-chrome",["--headless","--no-sandbox","--disable-dev-shm-usage","--remote-debugging-port=9222","--remote-debugging-address=127.0.0.1","--user-data-dir="+profile,"--no-first-run","about:blank"],{stdio:"ignore"});
const delay=ms=>new Promise(r=>setTimeout(r,ms));
let socket, seq=0, callbacks=new Map();
async function until(fn,timeout=90000){const t=Date.now();while(Date.now()-t<timeout){try{let v=await fn();if(v)return v}catch{}await delay(200)}throw Error("Timed out waiting for condition")}
const log=(event,data={})=>console.log(JSON.stringify({utc:new Date().toISOString(),event,...data}));
async function cdp(method,params={}){const id=++seq;const promise=new Promise((resolve,reject)=>callbacks.set(id,{resolve,reject}));socket.send(JSON.stringify({id,method,params}));return promise}
async function evaluate(expression){const r=await cdp("Runtime.evaluate",{expression,returnByValue:true,awaitPromise:true});if(r.exceptionDetails)throw Error(JSON.stringify(r.exceptionDetails));return r.result.value}
const click=id=>evaluate('document.getElementById('+JSON.stringify(id)+').click()');
const text=id=>evaluate('document.getElementById('+JSON.stringify(id)+').innerText');
async function nav(page){await cdp("Page.navigate",{url:"http://127.0.0.1:8765/"+page+".html"});await until(()=>evaluate("document.body?.dataset.page==="+JSON.stringify(page)+" && document.body?.dataset.ready==='true'"));log("browser-page",{page})}
async function set(id,value){await evaluate("document.getElementById("+JSON.stringify(id)+").value="+JSON.stringify(value))}
async function api(url){return evaluate("fetch("+JSON.stringify(url)+").then(r=>r.json())")}
async function helpContains(code){
 await until(()=>evaluate("document.getElementById('help').open"));
 const actual=await text("help-content");assert(actual.includes(code),actual);assert(actual.includes("Originalkennung:"),actual);
 assert(actual.length>code.length+50,actual);await click("close-help");log("popup",{code,actual})
}
async function testPdf(id,expected){
 await click(id);await until(()=>evaluate("!document.getElementById('download').hidden"));
 const data=await evaluate("(async()=>{const r=await fetch(document.getElementById('download').href);const a=new Uint8Array(await r.arrayBuffer());return btoa(String.fromCharCode(...a))})()");
 const pdf=Buffer.from(data,"base64"),raw=pdf.toString("latin1");
 assert(raw.startsWith("%PDF-1.4"));assert(raw.includes("/AcroForm"));assert(raw.includes("/T ("+id+"_person_given_name) /V ("+expected+")"));assert(raw.includes("/T ("+id+"_person_family_name) /V (Muster)"));assert(raw.includes("/T ("+id+"_address_postal_code) /V (12345)"));assert(raw.includes("/T ("+id+"_address_street) /V (Teststraße)"));assert(raw.includes("NICHT AMTLICH"));
 const file=join(profile,id+".pdf");writeFileSync(file,pdf);
 let pdftotext=true;try{execFileSync("sh",["-c","command -v pdftotext >/dev/null"])}catch{pdftotext=false}
 if(pdftotext){
  const visible=execFileSync("pdftotext",[file,"-"],{encoding:"utf8"});assert(visible.includes(expected),visible);assert(visible.includes("Musterort"),visible);
  log("pdf-visible-text",{id,expected});
 }else log("pdftotext-not-installed",{id})
 log("pdf-acroform-values",{id,expected,bytes:pdf.length});
}
try{
 const tabs=await until(async()=>{let r=await fetch("http://127.0.0.1:9222/json/list");return await r.json()});
 socket=new WebSocket(tabs.find(t=>t.type==="page").webSocketDebuggerUrl);
 await new Promise((resolve,reject)=>{socket.onopen=resolve;socket.onerror=reject});
 socket.onmessage=ev=>{const m=JSON.parse(ev.data);if(m.id&&callbacks.has(m.id)){const c=callbacks.get(m.id);callbacks.delete(m.id);m.error?c.reject(Error(JSON.stringify(m.error))):c.resolve(m.result)}};
 await cdp("Page.enable");await cdp("Runtime.enable");
 await nav("inspector");
 const state=await api("/api/state");const catalog=await api("/api/catalog");
 assert(state.coverage.fields===1819&&state.coverage.tables===170&&state.coverage.error_types===17);
 assert(state.coverage.renderable_combinations===(1819+170+1)*17);
 const fields=Object.keys(catalog.fields);assert(fields.length===1819);
 for(const code of Object.keys(catalog.errors)){await set("field",fields[0]);await set("error-type",code);await click("preview-help");await helpContains(fields[0]+"-"+code)}
 const scenarios={required:"E003",null:"E004",type:"E005",long:"E006",unknown:"E002",duplicate:"E010",reference:"E009",range:"E007",date:"E008",check:"E011",guard:"E001",permission:"E012",conflict:"E009",partial:"E014",generated:"E015",drift:"E013",unclassified:"E016"};
 for(const [name,type] of Object.entries(scenarios)){
  await evaluate("document.getElementById('scenario-result').replaceChildren()");
  await set("scenario",name);await click("run-scenario");
  await until(async()=> (await text("scenario-result")).includes(type));
  const code=await evaluate("Array.from(document.querySelectorAll('#scenario-result .diagnostic code')).map(x=>x.textContent).find(x=>x.endsWith("+JSON.stringify(type)+"))");assert(code,name);
  await evaluate("Array.from(document.querySelectorAll('#scenario-result .diagnostic')).find(x=>x.innerText.includes("+JSON.stringify(code)+")).querySelector('button').click()");
  if(name==="conflict"){await until(()=>evaluate("document.getElementById('help').open"));assert((await text("help-content")).includes("Weitere Felder derselben Regel"))}
  await helpContains(code);
 }
 await click("check");await until(async()=> (await text("check-result")).includes("PASS"));
 await click("legal");await until(async()=> (await text("legal-result")).includes("sealed_candidates"));
 assert((await text("legal-result")).includes("Kein automatischer Versand"));
 await nav("pdf");await testPdf("ha","Alex");
 await nav("entry");await set("given-name","x".repeat(220));await evaluate("document.getElementById('proposal').requestSubmit()");
 await until(async()=> (await text("proposal-result")).includes("E006"));
 await evaluate("document.querySelector('#proposal-result .diagnostic button').click()");await helpContains("BS-M001-T004-V003-E006");
 await set("given-name","Nora Alex");await evaluate("document.getElementById('proposal').requestSubmit()");
 await until(async()=> (await text("pending")).includes("Nora Alex"));
 let s=await api("/api/state");assert(s.current["person.given_name"].value==="Alex"&&s.pending.new==="Nora Alex");assert(s.current["address.street"].value==="Teststraße");
 await nav("pdf");await click("wba");await until(async()=> (await text("pdf-result")).includes("gesperrt"));
 await nav("entry");await click("approve");await until(async()=> (await text("approval-result")).includes("bestätigt"));
 s=await api("/api/state");assert(s.current["person.given_name"].value==="Nora Alex"&&s.current["person.given_name"].rev===2);assert(s.old["person.given_name"].value==="Alex");assert(s.current["address.street"].value==="Teststraße");assert(!s.pending);
 await nav("pdf");await testPdf("ha","Nora Alex");await nav("pdf");await testPdf("wba","Nora Alex");
 await nav("inspector");await click("check");await until(async()=> (await text("check-result")).includes("PASS"));
 log("PASS",{helpCombinations:s.coverage.renderable_combinations,realScenarios:Object.keys(scenarios).length,previewTypes:Object.keys(catalog.errors).length,pdfForms:2,historicalRevision:1,newRevision:2});
}finally{socket?.close();chrome.kill();await delay(500);rmSync(profile,{recursive:true,force:true})}
