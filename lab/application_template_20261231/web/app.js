'use strict';
const el=id=>document.getElementById(id);
const val=id=>el(id).value;
let token='';
const show=body=>{el('result').textContent=JSON.stringify(body,null,2);};
async function request(path,data){
  try{
    const response=await fetch(path,{method:'POST',headers:{'Content-Type':'application/json',...(token?{'Authorization':'Bearer '+token}:{})},body:JSON.stringify(data)});
    const body=await response.json();
    if(!response.ok){show(body);return null;}return body;
  }catch{show({error:'Verbindung nicht verfügbar'});return null;}
}
async function call(action,data={}){
  const body=await request('/api/action',{action,data});
  if(body){show(body); if(body.revision)el('revision').value=body.revision;if(body.proposal_id)el('proposal').value=body.proposal_id;if(body.release_id)el('release').value=body.release_id;}return body;
}
el('login').onclick=async()=>{if(token)await call('logout');token='';el('session').textContent='Nicht angemeldet';const body=await request('/api/login',{role:val('role'),code:val('code')});if(body){token=body.token;el('session').textContent='Testsitzung: '+body.role;show({role:body.role,synthetic:true});}el('code').value='';};
el('logout').onclick=async()=>{await call('logout');token='';el('session').textContent='Nicht angemeldet';};
const field=()=>({case_id:val('case'),field:val('field')});
const prop=()=>({proposal_id:val('proposal')});
el('read').onclick=()=>call('read',field());
el('propose').onclick=()=>call('propose',{...field(),value:val('value'),revision:val('revision')});
el('approve').onclick=()=>call('decide',{...prop(),decision:'approved'});
el('reject').onclick=()=>call('decide',{...prop(),decision:'rejected'});
el('issue').onclick=()=>call('issue',{...prop(),key_id:val('key')});
el('apply').onclick=()=>{if(confirm('Fiktive Schreibfreigabe bestätigen?'))call('apply',{...prop(),release_id:val('release'),confirm:'SIMULATED_HARDWARE_CONFIRM',reason:'fictional browser test'});};
el('status').onclick=()=>call('key_status',{key_id:val('key')});
el('loss').onclick=()=>{if(confirm('Verlust simulieren und Testsitzung sperren?'))call('key_loss',{key_id:val('key'),reason:'fictional browser test'});};
el('audit').onclick=()=>call('audit_status');
el('assistant').onclick=()=>call('assistant',{topic:val('topic')});
