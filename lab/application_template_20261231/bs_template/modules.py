"""Arena v2 functional adapters, integrated into the single MasterService.

Synthetic read-only finance/form metadata plus request-scoped QR authorization.
No SQL connection, actual QR renderer, or physical device proof is implemented.
"""
from datetime import timedelta
import secrets
from security_lab.consent import ConsentRecord
from security_lab.core import OperationGrant
from security_lab.qr import QRTicket

MODULE_ACTIONS = {'finance','forms','office_overview','qr_request','qr_approve','qr_redeem','qr_revoke'}
PURPOSE = 'fictional-authority-request'
RECIPIENT = 'fictional-authority'

class Modules:
    def __init__(self, service):
        self.s = service
        self.fixture = service.fixture
        for module in ('finance','forms'):
            service.auth.register_operation(OperationGrant(
                module,'read','case.read',frozenset({'guardian','office'})))
        self.requests = {}
        self.approved = {}
        self.grants = {}

    def dispatch(self,raw,session,principal,action,data):
        from .service import Denied
        s=self.s
        if action in {'finance','forms','office_overview'}:
            case=s._text(data,'case_id')
            if action=='office_overview':
                if principal.role!='office': raise Denied('ROLE_DENIED')
                s._require(raw,case,'guardianship','read','address')
                return {'case_id':case,'modules':['guardianship','finance','forms'],
                        'synthetic':True,'sql_written':False}
            s._require(raw,case,action,'read')
            entries=[]
            if case=='case-f1':
                entries=([{'entry_id':'finance-f1','case_id':case,'amount_cents':12345,
                           'currency':'EUR','source_label':'Fiktiver Kontoauszug'}] if action=='finance'
                         else [{'form_family':'sgb12_basic','schema_version':1,
                                'source':'Fiktive Normquelle','fields':['address']}])
            return {'case_id':case,'entries':entries,'synthetic':True,'sql_written':False}
        if action=='qr_request':
            if principal.role!='client': raise Denied('ROLE_DENIED')
            case=s._text(data,'case_id')
            fields=data.get('fields')
            if (not isinstance(fields,list) or not fields or
                not all(isinstance(field,str) for field in fields) or
                not set(fields)<={'address','phone'}):
                raise ValueError('QR_FIELDS_INVALID')
            if data.get('confirm')!='SIMULATED_DISCLOSURE_CONSENT':
                raise Denied('EXPLICIT_SYNTHETIC_CONSENT_REQUIRED')
            # Authorize before creating even a synthetic consent record.
            for field in fields: s._require(raw,case,'qr','read',field)
            org=s.auth.cases[case].org_id
            request=self.fixture.qr.create_request(raw,org_id=org,case_id=case,
                        purpose=PURPOSE,recipient=RECIPIENT,fields=fields)
            cid='template-consent-'+secrets.token_urlsafe(16)
            now=self.fixture.clock.now()
            self.fixture.consent.grant(ConsentRecord(cid,org,case,PURPOSE,RECIPIENT,
                                                    frozenset(fields),now,now+timedelta(hours=1)))
            self.requests[request.request_id]=cid
            return {'request_id':request.request_id,'fields':sorted(request.fields),
                    'case_id':case,'synthetic':True,'sql_written':False}
        if action in {'qr_approve','qr_revoke'}:
            rid=s._text(data,'request_id')
            request=self.fixture.qr.requests.get(rid)
            if not request or rid not in self.requests: raise Denied('UNKNOWN_QR_REQUEST')
            consent=self.fixture.consent.records[self.requests[rid]]
            if action=='qr_revoke':
                if principal.role!='client' or session.membership_id!=request.membership_id:
                    raise Denied('QR_OWNER_REQUIRED')
                self.fixture.consent.revoke(consent.consent_id)
                if rid in self.approved:
                    self.fixture.qr.revoke(self.approved[rid],'synthetic consent withdrawn')
                return {'request_id':rid,'revoked':True,'synthetic':True,'sql_written':False}
            if principal.role!='office': raise Denied('ROLE_DENIED')
            s._require(raw,request.case_id,'office','approve')
            self._current_consent(consent)
            # APP-V2-003: one grant per request, independent of redemption.
            # MasterService holds its lock over all local and HTTP actions.
            if rid in self.approved: raise Denied('QR_REQUEST_ALREADY_APPROVED')
            ticket=self.fixture.qr.office_approve(rid,raw,reason_code='synthetic-office-review')
            self.approved[rid]=ticket.grant_id
            self.grants[ticket.grant_id]=rid
            grant=self.fixture.qr.grants[ticket.grant_id]
            return {'request_id':rid,'grant_id':ticket.grant_id,'raw_reference':ticket.raw_reference,
                    'fields':sorted(request.fields),'expires_at':grant.expires_at.isoformat(),
                    'synthetic':True,'qr_image':'NOT_PROVIDED','sql_written':False}
        if action=='qr_redeem':
            if principal.role!='client': raise Denied('ROLE_DENIED')
            gid=s._text(data,'grant_id')
            grant=self.fixture.qr.grants.get(gid)
            if not grant or gid not in self.grants: raise Denied('UNKNOWN_QR_GRANT')
            request=grant.request
            if (session.membership_id!=request.membership_id or session.device_id!=request.device_id):
                raise Denied('QR_OWNER_OR_DEVICE_MISMATCH')
            self._current_consent(self.fixture.consent.records[self.requests[self.grants[gid]]])
            ticket=QRTicket(gid,s._text(data,'raw_reference',500),request)
            # Actual QR device proof is a lab fixture generated on the server,
            # not evidence of possession of a real client hardware key.
            device=self.fixture.keys['client']
            proof=device.sign(self.fixture.qr._proof_payload(ticket,membership_id=session.membership_id,
                                                             device_id=session.device_id))
            redemption=self.fixture.qr.redeem(ticket,raw,device_key=device,device_id=session.device_id,proof=proof)
            return {'grant_id':gid,'fields':sorted(redemption.released_fields),
                    'payload':redemption.payload,'synthetic':True,'sql_written':False,
                    'physical_device_tested':False}
        raise ValueError('UNKNOWN_MODULE_ACTION')

    def _current_consent(self, record):
        from .service import Denied
        now=self.fixture.clock.now()
        if record.revoked_at is not None or record.valid_from>now or (
                record.valid_until is not None and record.valid_until<=now):
            raise Denied('REQUEST_CONSENT_REVOKED_OR_EXPIRED')
