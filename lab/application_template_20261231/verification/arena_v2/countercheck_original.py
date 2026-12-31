"""Reproduce the original Arena v2 defects without a SQL driver or server.

Run only with the verified supplied reference archive. This is intentionally
separate from the corrected template and never executes the SQL setup scripts.
"""
import hashlib
from pathlib import Path
import sys
import tempfile
import zipfile

ROOT=Path(__file__).resolve().parents[2]
ARCHIVE=ROOT/'original'/'BetreuungsSystem_App_Prototypes_API_20261231(2).zip'
SHA='da52bfc46b3ffe20ffc98690abe7743e59fe65e0b4852ca5d7c9c23e8e295b04'

def main(archive):
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==SHA
    with tempfile.TemporaryDirectory(prefix='arena-v2-countercheck-') as name:
        temp=Path(name)
        with zipfile.ZipFile(archive) as z:
            for path in z.namelist():
                if path.startswith(('src/app_prototypes/','security_lab/src/','security_lab/tests/')) and path.endswith('.py'):
                    z.extract(path,temp)
        (temp/'pymysql.py').write_text('def connect(*args, **kwargs):\n    raise RuntimeError("SQL DISABLED")\n')
        sys.path[:0]=[str(temp),str(temp/'src'),str(temp/'security_lab'),str(temp/'security_lab/src')]
        from tests.lab_fixture import LabFixture
        from app_prototypes.gateway import ApplicationGateway
        from app_prototypes.applications import KeyManagementApp,ClientApp,OfficeAdministrationApp,GuardianPortalApp
        class Mirror:
            def __init__(self):self.status={};self.calls=[]
            def register_key(self,identity):self.status[identity.key_id]=identity.status;self.calls.append('register')
            def set_key_status(self,key,status):self.status[key]=status;self.calls.append('status')
            def record_amendment(self,*args,**kwargs):self.calls.append('amendment')
            def append_confirmed_change(self,**kwargs):self.calls.append('append');raise RuntimeError('synthetic SQL failure')
            def record_event(self,**kwargs):self.calls.append('event')
        f=LabFixture();m=Mirror();g=ApplicationGateway(f,m,strict_guardian_only=True);k=KeyManagementApp(g)
        k.register_simulated_key();k.report_loss('guardian','key-g1','fictional loss',simulated_dongle=True)
        assert f.releases.registry.get('key-g1').status==m.status['key-g1']=='revoked'
        r=k.register_simulated_key()
        assert r['status']==m.status['key-g1']=='active' and f.releases.registry.get('key-g1').status=='revoked'
        print('APP-V2-001 REPRODUCED: response/mock mirror active, original registry revoked')
        f=LabFixture();m=Mirror();g=ApplicationGateway(f,m,strict_guardian_only=True)
        c,o,a=ClientApp(g),OfficeAdministrationApp(g),GuardianPortalApp(g)
        p=c.submit_amendment(proposed_value='Fiktiv 2',base_revision='rev-1');o.decide_amendment(p)
        assert m.calls==[]
        print('STRICT POLICY CONTROL PASS: client/office no mock SQL writes')
        s=a.create_write_release(revision=p.base_revision,field=p.field)
        try:a.apply_amendment(p,s)
        except RuntimeError as err: assert str(err)=='synthetic SQL failure'
        else:raise AssertionError('mock error not propagated')
        assert p.status=='applied' and len(f.amendments.history)==1
        print('APP-V2-002 REPRODUCED: simulated SQL failure, memory proposal applied')
        f=LabFixture();g=ApplicationGateway(f,None,strict_guardian_only=True)
        c,o=ClientApp(g),OfficeAdministrationApp(g)
        q=c.create_qr_request();a=o.approve_qr(q);b=o.approve_qr(q)
        assert a.grant_id!=b.grant_id and c.redeem_qr(a) and c.redeem_qr(b)
        print('APP-V2-003 REPRODUCED: one request, two separately redeemed grants')
        print('Expected original behaviors reproduced; no actual MySQL or remote connection.')

if __name__=='__main__':main(Path(sys.argv[1]) if len(sys.argv)>1 else ARCHIVE)
