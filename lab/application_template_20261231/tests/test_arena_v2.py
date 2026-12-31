"""Regression and parity tests for the unified Arena v2 integration."""
import sys
import threading
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from run import LabFixture, MasterService, LocalAdapter, make_server
from test_template import HttpAdapter

class ArenaV2Tests(unittest.TestCase):
    def setUp(self):
        self.s=MasterService(LabFixture())
    def local(self,role):
        return LocalAdapter(self.s,role,self.s.lab_code)
    def request(self,c,**kwargs):
        return c.call('qr_request',case_id='case-f1',fields=['address'],
                      confirm='SIMULATED_DISCLOSURE_CONSENT',**kwargs)
    def flow(self,make):
        c,o,g,x=[make(role) for role in ('client','office','guardian','other')]
        for action in ('finance','forms'):
            self.assertEqual(len(g.call(action,case_id='case-f1')['entries']),1)
            self.assertEqual(len(o.call(action,case_id='case-f1')['entries']),1)
            for actor in (c,x):
                with self.assertRaises(PermissionError): actor.call(action,case_id='case-f1')
        self.assertEqual(o.call('office_overview',case_id='case-f1')['case_id'],'case-f1')
        with self.assertRaises(PermissionError): g.call('office_overview',case_id='case-f1')
        with self.assertRaises(PermissionError): c.call('qr_request',case_id='case-f1',fields=['address'])
        with self.assertRaises(PermissionError): g.call('qr_request',case_id='case-f1',fields=['address'],confirm='SIMULATED_DISCLOSURE_CONSENT')
        r=self.request(c); rid=r['request_id']
        with self.assertRaises(PermissionError): c.call('qr_approve',request_id=rid)
        t=o.call('qr_approve',request_id=rid)
        with self.assertRaises(PermissionError): o.call('qr_approve',request_id=rid)
        with self.assertRaises(PermissionError): g.call('qr_redeem',grant_id=t['grant_id'],raw_reference=t['raw_reference'])
        with self.assertRaises(PermissionError): c.call('qr_redeem',grant_id=t['grant_id'],raw_reference='wrong')
        out=c.call('qr_redeem',grant_id=t['grant_id'],raw_reference=t['raw_reference'])
        self.assertEqual(out['fields'],['address'])
        self.assertEqual(out['payload'],{'fixture':'fictional-only'})
        self.assertFalse(out['sql_written'])
        with self.assertRaises(PermissionError): c.call('qr_redeem',grant_id=t['grant_id'],raw_reference=t['raw_reference'])
        self.assertEqual(len(self.s.amendments.history),0)
    def test_local_module_and_qr_flow(self): self.flow(self.local)
    def test_http_module_and_qr_flow(self):
        server=make_server(self.s)
        thread=threading.Thread(target=server.serve_forever,daemon=True);thread.start()
        self.addCleanup(server.server_close);self.addCleanup(thread.join,3);self.addCleanup(server.shutdown)
        url=f'http://127.0.0.1:{server.server_port}'
        self.flow(lambda role:HttpAdapter(url,role,self.s.lab_code))
    def test_qr_consent_revocation_with_other_consent(self):
        c,o=self.local('client'),self.local('office')
        r1=self.request(c);r2=self.request(c)
        t1=o.call('qr_approve',request_id=r1['request_id'])
        t2=o.call('qr_approve',request_id=r2['request_id'])
        c.call('qr_revoke',request_id=r1['request_id'])
        with self.assertRaises(PermissionError): c.call('qr_redeem',grant_id=t1['grant_id'],raw_reference=t1['raw_reference'])
        self.assertEqual(c.call('qr_redeem',grant_id=t2['grant_id'],raw_reference=t2['raw_reference'])['fields'],['address'])
    def test_qr_scope_rejected_before_consent(self):
        c=self.local('client')
        for data in ({'case_id':'case-x1','fields':['address']},{'case_id':'case-f1','fields':['password']}):
            with self.assertRaises((ValueError,PermissionError)):
                c.call('qr_request',**data,confirm='SIMULATED_DISCLOSURE_CONSENT')
        self.assertFalse(self.s.fixture.consent.records)
    def test_qr_revoked_before_approval(self):
        c,o=self.local('client'),self.local('office')
        r=self.request(c)
        c.call('qr_revoke',request_id=r['request_id'])
        with self.assertRaises(PermissionError): o.call('qr_approve',request_id=r['request_id'])
    def test_register_route_not_exposed(self):
        g=self.local('guardian')
        with self.assertRaises(ValueError): g.call('key_register',key_id='key-g1')
        g.call('key_loss',key_id='key-g1',reason='fictional loss')
        with self.assertRaises(PermissionError): g.call('key_register',key_id='key-g1')
        self.assertEqual(self.s.releases.registry.get('key-g1').status,'revoked')
    def test_no_sql_action(self):
        g=self.local('guardian')
        with self.assertRaises(ValueError):g.call('sql_write',case_id='case-f1')
        self.assertFalse(g.call('finance',case_id='case-f1')['sql_written'])
        self.assertEqual(len(self.s.amendments.history),0)
