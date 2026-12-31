"""Single service boundary for local calls and HTTP; reuse reviewed lab policy.

Only synthetic in-memory records are supported. No SQL write adapter is enabled.
"""
from __future__ import annotations
import secrets
import threading
from security_lab.audit import AuditLog
from security_lab.lifecycle import KeyLifecycleService, CredentialState
from .assistant import Assistant
from .modules import Modules, MODULE_ACTIONS

class Denied(PermissionError):
    pass

class MasterService:
    def __init__(self, fixture, assistant=None, *, lab_code=None):
        self.fixture = fixture
        self.auth = fixture.auth
        self.amendments = fixture.amendments
        self.releases = fixture.releases
        self.assistant = assistant or Assistant()
        self.audit = AuditLog(fixture.clock)
        self.lifecycle = KeyLifecycleService(self.auth,self.releases,fixture.clock,self.audit)
        for k, identity in self.releases.registry.identities.items():
            self.lifecycle.credentials[k] = CredentialState(identity,'primary')
        self.lab_code = lab_code or secrets.token_urlsafe(18)
        self.lock = threading.RLock()
        self.handles = {}
        self.tickets = {}
        self.drafts = {}
        self.modules = Modules(self)

    @staticmethod
    def _text(data,key,limit=300):
        v = data.get(key)
        if not isinstance(v,str) or not v.strip() or len(v)>limit:
            raise ValueError('INVALID_'+key.upper())
        return v.strip()

    def login(self, role, code):
        # Role-select is a test harness, NOT an identity provider.
        if not isinstance(code,str) or not secrets.compare_digest(code,self.lab_code):
            raise Denied('LAB_ACCESS_DENIED')
        if not isinstance(role,str) or role not in self.fixture.sessions:
            raise Denied('UNKNOWN_LAB_ROLE')
        raw = self.fixture.sessions[role].raw_token
        session = self.auth.session_from_token(raw)
        principal,_ = self.auth.require_active_session(session)
        with self.lock:
            handle=secrets.token_urlsafe(32)
            self.handles[handle]=raw
        return {'token':handle,'role':principal.role,'membership_id':session.membership_id,'synthetic':True}

    def _ctx(self, handle):
        raw = self.handles.get(handle)
        if not raw: raise Denied('SESSION_REQUIRED')
        session=self.auth.session_from_token(raw)
        principal,_=self.auth.require_active_session(session)
        return raw,session,principal

    def _require(self, raw, case, module, op, field=None):
        c=self.auth.cases.get(case)
        if not c: raise Denied('UNKNOWN_CASE')
        return self.auth.require(raw,c.org_id,case,module,op,field)

    @staticmethod
    def _proposal(p):
        return {'proposal_id':p.proposal_id,'case_id':p.case_id,'field':p.field,'status':p.status,
                'base_revision':p.base_revision,'proposed_value':p.proposed_value,'membership_id':p.membership_id}

    def _audit(self, session, action, result='accepted'):
        self.audit.append(event='template.action', actor_id=session.membership_id,
                          operation=action,result=result)

    def act(self, handle, action, data=None):
        if not isinstance(data if data is not None else {},dict): raise ValueError('INVALID_DATA')
        data=data or {}
        # APP-TPL-002: caller identity must originate from server-side session.
        # Actor/session/role spoof fields are never accepted as authorization input.
        if any(k in data for k in ('actor','membership_id','actor_membership_id','role','session_id','token')):
            raise Denied('CALLER_IDENTITY_NOT_ACCEPTED')
        if action=='assistant':
            with self.lock:
                raw,session,principal=self._ctx(handle)
                if principal.role!='guardian': raise Denied('ROLE_DENIED')
                topic=self._text(data,'topic',50)
                if set(data)!={'topic'}: raise ValueError('ONLY_GENERIC_TOPIC_ALLOWED')
            # No case data or write capability is provided to a model. No paid fallback.
            result=self.assistant.answer(topic)
            with self.lock:
                _,current,_=self._ctx(handle)
                self._audit(current,action)
            return result
        with self.lock:
            raw,session,principal=self._ctx(handle)
            try:
                result=self._dispatch(raw,session,principal,handle,action,data)
            except (PermissionError,ValueError,KeyError):
                self._audit(session, action if action in ACTIONS else 'unknown', 'denied')
                raise
            self._audit(session,action)
            return result

    def _dispatch(self, raw, s, principal, handle, action, d):
        if action not in ACTIONS: raise ValueError('UNKNOWN_ACTION')
        if action in MODULE_ACTIONS:
            return self.modules.dispatch(raw,s,principal,action,d)
        if action=='logout':
            self.handles.pop(handle,None); return {'logged_out':True}
        if action=='read':
            case=self._text(d,'case_id'); field=self._text(d,'field')
            self._require(raw,case,'guardianship','read',field)
            r=self.amendments.records.get((case,field))
            if not r: raise Denied('UNKNOWN_RECORD')
            return {'case_id':r.case_id,'field':r.field,'value':r.value,'revision':r.revision,'synthetic':True}
        if action=='propose':
            if principal.role!='client': raise Denied('ROLE_DENIED')
            p=self.amendments.submit(raw,case_id=self._text(d,'case_id'),field=self._text(d,'field'),
                 proposed_value=self._text(d,'value',500),base_revision=self._text(d,'revision'),
                 reason_code='synthetic-template-proposal')
            return self._proposal(p)
        if action in {'decide','issue','apply'}:
            p=self.amendments.proposals.get(self._text(d,'proposal_id'))
            if not p: raise Denied('UNKNOWN_PROPOSAL')
            if action=='decide':
                if principal.role!='office': raise Denied('ROLE_DENIED')
                self._require(raw,p.case_id,'office','decide')
                if p.status!='pending': raise Denied('PROPOSAL_NOT_PENDING')
                return self._proposal(self.amendments.decide(p.proposal_id,raw,
                    decision=self._text(d,'decision'),reason_code='synthetic-template-review'))
            if principal.role!='guardian': raise Denied('ROLE_DENIED')
            self._require(raw,p.case_id,'guardianship','update',p.field)
            if p.status!='approved_pending_hardware': raise Denied('PROPOSAL_NOT_APPROVED')
            if action=='issue':
                key=self._text(d,'key_id'); identity=self.releases.registry.get(key)
                if identity.status!='active' or identity.membership_id!=s.membership_id or identity.device_id!=s.device_id:
                    raise Denied('KEY_NOT_ACTIVE_OR_BOUND')
                ticket=self.releases.issue(key_id=key,membership_id=s.membership_id,device_id=s.device_id,
                    session_id=s.session_id,case_id=p.case_id,module='guardianship',operation='update',
                    object_revision=p.base_revision,field=p.field)
                self.tickets[ticket.grant_id]=(handle,p.proposal_id,p.proposed_value,ticket)
                return {'release_id':ticket.grant_id,'proposal_id':p.proposal_id,'simulated':True,
                        'physical_hardware_tested':False,'requires_separate_confirmation':True}
            # Explicit second step in the demo; never implicit in issue or model output.
            release_id=self._text(d,'release_id'); entry=self.tickets.get(release_id)
            if not entry or entry[:3]!=(handle,p.proposal_id,p.proposed_value): raise Denied('RELEASE_BINDING_MISMATCH')
            if d.get('confirm')!='SIMULATED_HARDWARE_CONFIRM': raise Denied('EXPLICIT_CONFIRMATION_REQUIRED')
            ticket=entry[3]
            # The *fixture* signs on this simulated client device. A real device must
            # provide its own independently signed proof; this route is NOT production.
            signature=self.releases.sign(ticket,self.fixture.hardware,self.fixture.pin,
                                         self._text(d,'reason'))
            # APP-V2-002: no SQL mirror; do not enable persistence until the
            # release, revision and audit can commit atomically in one transaction.
            r=self.amendments.apply(p.proposal_id,raw,signature)
            self.tickets.pop(release_id,None)
            return {'case_id':r.case_id,'revision':r.revision,'value':r.value,'status':'applied',
                    'actor_membership_id':s.membership_id,'synthetic':True,'sql_written':False}
        if action in {'key_status','key_loss'}:
            key=self._text(d,'key_id'); identity=self.releases.registry.get(key)
            if principal.role!='guardian' or identity.membership_id!=s.membership_id:
                raise Denied('KEY_OWNER_REQUIRED')
            if action=='key_loss':
                self.lifecycle.report_loss(raw,key,self._text(d,'reason'))
                identity=self.releases.registry.get(key)
            # APP-TPL-001: revoked identity must never be reported as newly active.
            # Read authoritative registry, never manufacture a replacement active identity.
            return {'key_id':key,'status':identity.status,'simulated':True}
        if action in {'save_draft','list_drafts'}:
            if principal.role!='guardian': raise Denied('ROLE_DENIED')
            notes=self.drafts.setdefault(s.membership_id,[])
            if action=='save_draft':
                notes.append({'text':self._text(d,'text',2000),'canonical':False})
                return {'stored':True,'database_written':False}
            return {'drafts':[dict(n) for n in notes],'database_written':False}
        if action=='audit_status':
            if principal.role!='guardian': raise Denied('ROLE_DENIED')
            # No cross-case event content or global counts exposed to users.
            return {'chain_valid':self.audit.verify_chain(),'scope':'in_memory_lab_only'}
        raise ValueError('UNKNOWN_ACTION')

ACTIONS=MODULE_ACTIONS | {'logout','read','propose','decide','issue','apply','key_status','key_loss','save_draft','list_drafts','audit_status'}
