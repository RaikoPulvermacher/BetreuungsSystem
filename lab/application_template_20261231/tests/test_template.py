import json
import sys
import threading
import unittest
import urllib.error
import urllib.request
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from run import LabFixture, MasterService, Assistant, LocalAdapter, make_server
from bs_template.assistant import ProviderError

class HttpAdapter:
    def __init__(self,url,role,code):
        self.url=url; self.token=''
        self.token=self.post('/api/login',{'role':role,'code':code})['token']
    def post(self,path,data):
        r=urllib.request.Request(self.url+path,json.dumps(data).encode(),{'Content-Type':'application/json','Authorization':'Bearer '+self.token})
        try:
            with urllib.request.urlopen(r,timeout=3) as response: return json.load(response)
        except urllib.error.HTTPError as e:
            if e.code==403: raise PermissionError() from None
            if e.code==400: raise ValueError() from None
            if e.code==503: raise ProviderError() from None
            raise
    def call(self,action,**data): return self.post('/api/action',{'action':action,'data':data})

class TemplateTests(unittest.TestCase):
    def setUp(self):
        self.s=MasterService(LabFixture())
    def local(self,role): return LocalAdapter(self.s,role,self.s.lab_code)
    def flow(self,make):
        g,c,o,x=[make(role) for role in ('guardian','client','office','other')]
        r=g.call('read',case_id='case-f1',field='address')
        with self.assertRaises(PermissionError): x.call('read',case_id='case-f1',field='address')
        with self.assertRaises(PermissionError): g.call('read',case_id='case-f1',field='address',actor='member-x1')
        p=c.call('propose',case_id='case-f1',field='address',value='Fiktivstraße 2',revision=r['revision'])['proposal_id']
        with self.assertRaises(PermissionError): g.call('issue',proposal_id=p,key_id='key-g1')
        with self.assertRaises(PermissionError): c.call('decide',proposal_id=p,decision='approved')
        o.call('decide',proposal_id=p,decision='approved')
        t=g.call('issue',proposal_id=p,key_id='key-g1')['release_id']
        apply=dict(proposal_id=p,release_id=t,reason='test')
        with self.assertRaises(PermissionError): g.call('apply',**apply)
        with self.assertRaises(PermissionError): make('guardian').call('apply',**apply,confirm='SIMULATED_HARDWARE_CONFIRM')
        self.assertEqual(g.call('read',case_id='case-f1',field='address')['revision'],r['revision'])
        out=g.call('apply',**apply,confirm='SIMULATED_HARDWARE_CONFIRM')
        self.assertEqual(out['value'],'Fiktivstraße 2')
        self.assertFalse(out['sql_written'])
        with self.assertRaises(PermissionError): g.call('apply',**apply,confirm='SIMULATED_HARDWARE_CONFIRM')
        self.assertEqual(len(self.s.amendments.history),1)
        self.assertTrue(g.call('audit_status')['chain_valid'])
    def test_local_complete_flow(self): self.flow(self.local)
    def test_http_complete_flow(self):
        server=make_server(self.s)
        thread=threading.Thread(target=server.serve_forever,daemon=True);thread.start()
        self.addCleanup(server.server_close);self.addCleanup(thread.join,3);self.addCleanup(server.shutdown)
        url=f'http://127.0.0.1:{server.server_port}'
        self.flow(lambda role:HttpAdapter(url,role,self.s.lab_code))
        with urllib.request.urlopen(url+'/',timeout=2) as res: self.assertIn(b'Anwendungslabor',res.read())
        r=urllib.request.Request(url+'/health',headers={'Host':'evil.example'})
        with self.assertRaises(urllib.error.HTTPError) as err: urllib.request.urlopen(r,timeout=2)
        self.assertEqual(err.exception.code,403)
        with self.assertRaises(PermissionError): HttpAdapter(url,'guardian','wrong')
    def test_lab_code(self):
        with self.assertRaises(PermissionError): self.s.login('guardian','wrong')
    def test_key_loss_cannot_reactivate(self):
        g=self.local('guardian')
        self.assertEqual(g.call('key_status',key_id='key-g1')['status'],'active')
        self.assertEqual(g.call('key_loss',key_id='key-g1',reason='fictional loss')['status'],'revoked')
        self.assertEqual(self.s.releases.registry.get('key-g1').status,'revoked')
        with self.assertRaises(PermissionError): self.local('guardian')
        with self.assertRaises(PermissionError): g.call('key_status',key_id='key-g1')
    def test_drafts_isolated(self):
        g=self.local('guardian');x=self.local('other')
        g.call('save_draft',text='Fiction only')
        self.assertEqual(x.call('list_drafts')['drafts'],[])
        self.assertFalse(g.call('list_drafts')['database_written'])
    def test_assistant_no_case_payload(self):
        g=self.local('guardian')
        with self.assertRaises(ValueError): g.call('assistant',topic='finance',case_id='case-f1')
        with self.assertRaises(PermissionError): self.local('client').call('assistant',topic='finance')
        self.assertEqual(g.call('assistant',topic='finance')['mode'],'rules')
        self.assertEqual(len(self.s.amendments.history),0)
    def test_no_ai(self):
        self.s.assistant=Assistant('off')
        g=self.local('guardian')
        with self.assertRaises(ProviderError): g.call('assistant',topic='finance')
        self.assertEqual(g.call('read',case_id='case-f1',field='address')['revision'],'rev-1')
    def test_provider_opt_in(self):
        for kwargs in ({'mode':'openai','model':'demo','api_key':'test'},{'mode':'openai','model':'demo','allow_network':True},{'mode':'local','model':'demo','allow_network':True,'local_url':'http://example.org:11434/v1'}):
            with self.assertRaises(ValueError): Assistant(**kwargs)
    def test_openai_contract_fake(self):
        def fake(url,payload,headers):
            self.assertEqual(url,'https://api.openai.com/v1/responses')
            self.assertFalse(payload['store'])
            self.assertNotIn('tools',payload)
            self.assertNotIn('case-f1',str(payload))
            return {'output':[{'type':'message','content':[{'type':'output_text','text':'fictional advice'}]}]}
        self.s.assistant=Assistant('openai',model='test',api_key='fake',allow_network=True,transport=fake)
        out=self.local('guardian').call('assistant',topic='finance')
        self.assertFalse(out['database_written'])
        self.assertEqual(out['advisory_text'],'fictional advice')
    def test_local_ai_contract_fake(self):
        def fake(url,payload,headers):
            self.assertEqual(url,'http://127.0.0.1:1234/v1/chat/completions')
            self.assertNotIn('Fiktivstraße',str(payload))
            return {'choices':[{'message':{'content':'fictional local advice'}}]}
        a=Assistant('local',model='test',allow_network=True,local_url='http://localhost:1234/v1',transport=fake)
        self.assertEqual(a.answer('key_loss')['mode'],'local')
    def test_provider_failure_no_fallback(self):
        def fail(*args): raise ProviderError('offline')
        a=Assistant('local',model='test',allow_network=True,transport=fail)
        with self.assertRaises(ProviderError): a.answer('finance')
    def test_expired_release_denied(self):
        g,c,o=[self.local(x) for x in ('guardian','client','office')]
        p=c.call('propose',case_id='case-f1',field='address',value='Fiktivstraße 2',revision='rev-1')['proposal_id']
        o.call('decide',proposal_id=p,decision='approved')
        t=g.call('issue',proposal_id=p,key_id='key-g1')['release_id']
        self.s.fixture.clock.advance(seconds=121)
        with self.assertRaises(PermissionError): g.call('apply',proposal_id=p,release_id=t,confirm='SIMULATED_HARDWARE_CONFIRM',reason='test')
        self.assertEqual(len(self.s.amendments.history),0)

if __name__=='__main__': unittest.main()
