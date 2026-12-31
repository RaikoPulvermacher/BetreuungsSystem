"""Run a synthetic local demo or loopback web application."""
from pathlib import Path
import argparse
import json
import os
import sys
ROOT=Path(__file__).resolve().parent
LAB=Path(os.environ.get('BS_SECURITY_LAB',ROOT.parent/'arena_security_20261231'))
sys.path[:0]=[str(LAB/'src'),str(LAB/'tests')]
from lab_fixture import LabFixture
from bs_template.assistant import Assistant
from bs_template.service import MasterService
from bs_template.transport import LocalAdapter, make_server

def demo():
    s=MasterService(LabFixture())
    g,c,o=[LocalAdapter(s,x,s.lab_code) for x in ('guardian','client','office')]
    r=g.call('read',case_id='case-f1',field='address')
    p=c.call('propose',case_id='case-f1',field='address',value='Fiktivstraße 2',revision=r['revision'])
    o.call('decide',proposal_id=p['proposal_id'],decision='approved')
    t=g.call('issue',proposal_id=p['proposal_id'],key_id='key-g1')
    applied=g.call('apply',proposal_id=p['proposal_id'],release_id=t['release_id'],confirm='SIMULATED_HARDWARE_CONFIRM',reason='fictional demo')
    qr=c.call('qr_request',case_id='case-f1',fields=['address'],confirm='SIMULATED_DISCLOSURE_CONSENT')
    grant=o.call('qr_approve',request_id=qr['request_id'])
    redeemed=c.call('qr_redeem',grant_id=grant['grant_id'],raw_reference=grant['raw_reference'])
    print(json.dumps({'before':r,'after':applied,'qr':{'fields':redeemed['fields'],'synthetic':True},
                      'finance':g.call('finance',case_id='case-f1'),
                      'forms':g.call('forms',case_id='case-f1'),
                      'office':o.call('office_overview',case_id='case-f1'),
                      'assistant':g.call('assistant',topic='amendment'),'audit':g.call('audit_status')},ensure_ascii=False,indent=2))

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode',choices=['demo','serve','local'])
    parser.add_argument('--port',type=int,default=8765)
    parser.add_argument('--topic',choices=['amendment','finance','key_loss'])
    args=parser.parse_args()
    if args.mode=='demo' or (args.mode=='local' and args.topic is None): return demo()
    s=MasterService(LabFixture(),Assistant.from_env())
    if args.mode=='local':
        print(json.dumps(LocalAdapter(s,'guardian',s.lab_code).call('assistant',topic=args.topic),indent=2))
        return
    server=make_server(s,args.port)
    print(f'Synthetic lab only: http://127.0.0.1:{server.server_port}/\nLocal lab access code: {s.lab_code}',flush=True)
    try: server.serve_forever()
    except KeyboardInterrupt: pass
    finally: server.server_close()
if __name__=='__main__': main()
