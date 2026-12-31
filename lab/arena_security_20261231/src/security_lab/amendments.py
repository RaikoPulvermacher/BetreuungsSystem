"""Experimental F15/F16 amendment and canonical-write simulation.

All values are fictional fixtures. The model does not implement SQL transactions,
API authorization, real identity proofing, or physical hardware acceptance.
"""
from __future__ import annotations

import threading
from dataclasses import dataclass
from datetime import datetime, timedelta

from .core import AuthorizationService, Clock
from .hardware import SignedRelease, WriteReleaseService


class AmendmentError(PermissionError):
    pass


@dataclass
class CanonicalRecord:
    case_id: str
    field: str
    value: str
    revision: str
    updated_at: datetime


@dataclass
class AmendmentProposal:
    proposal_id: str
    membership_id: str
    case_id: str
    field: str
    proposed_value: str
    base_revision: str
    reason_code: str
    created_at: datetime
    due_at: datetime
    status: str = "pending"
    decided_by: str | None = None
    decision_reason: str | None = None
    review_required: bool = False


class AmendmentService:
    def __init__(self, auth: AuthorizationService, releases: WriteReleaseService,
                 clock: Clock | None = None) -> None:
        self.auth = auth
        self.releases = releases
        self.clock = clock or auth.clock
        self.records: dict[tuple[str, str], CanonicalRecord] = {}
        self.proposals: dict[str, AmendmentProposal] = {}
        self.history: list[dict] = []
        self._lock = threading.RLock()
        self._counter = 0

    def seed_record(self, *, case_id: str, field: str, value: str,
                    revision: str = "rev-1") -> CanonicalRecord:
        record = CanonicalRecord(case_id, field, value, revision, self.clock.now())
        self.records[(case_id, field)] = record
        return record

    def submit(self, raw_token: str, *, case_id: str, field: str,
               proposed_value: str, base_revision: str, reason_code: str) -> AmendmentProposal:
        if not reason_code.strip():
            raise AmendmentError("PROPOSAL_REASON_REQUIRED")
        session = self.auth.session_from_token(raw_token)
        self.auth.require_active_session(session)
        # The organization is taken from the case, not from a caller-supplied actor.
        case = self.auth.cases.get(case_id)
        if not case:
            raise AmendmentError("UNKNOWN_CASE")
        decision = self.auth.authorize(raw_token, case.org_id, case_id,
                                       "guardianship", "propose", field)
        if not decision.allowed:
            raise AmendmentError(f"PROPOSAL_DENIED:{decision.reason}")
        record = self.records.get((case_id, field))
        if not record or record.revision != base_revision:
            raise AmendmentError("STALE_BASE_REVISION")
        self._counter += 1
        now = self.clock.now()
        proposal = AmendmentProposal(
            proposal_id=f"proposal-fictional-{self._counter}", membership_id=session.membership_id,
            case_id=case_id, field=field, proposed_value=proposed_value,
            base_revision=base_revision, reason_code=reason_code.strip(),
            created_at=now, due_at=now + timedelta(days=7),
        )
        self.proposals[proposal.proposal_id] = proposal
        self.auth.record("amendment.submitted", proposal_id=proposal.proposal_id,
                         case_id=case_id, field=field, base_revision=base_revision)
        return proposal

    def decide(self, proposal_id: str, raw_token: str, *, decision: str,
               reason_code: str, reviewed_after_deadline: bool = False) -> AmendmentProposal:
        if decision not in {"approved", "rejected"}:
            raise AmendmentError("DECISION_INVALID")
        if not reason_code.strip():
            raise AmendmentError("DECISION_REASON_REQUIRED")
        proposal = self.proposals[proposal_id]
        case = self.auth.cases[proposal.case_id]
        auth_decision = self.auth.authorize(raw_token, case.org_id, proposal.case_id,
                                            "office", "decide")
        if not auth_decision.allowed:
            raise AmendmentError(f"DECISION_DENIED:{auth_decision.reason}")
        session = self.auth.session_from_token(raw_token)
        if session.membership_id == proposal.membership_id:
            raise AmendmentError("SELF_DECISION_NOT_ALLOWED")
        now = self.clock.now()
        if now > proposal.due_at and not reviewed_after_deadline:
            # Deadline is a review target, never automatic approval or deletion.
            proposal.review_required = True
            return proposal
        record = self.records[(proposal.case_id, proposal.field)]
        if record.revision != proposal.base_revision:
            proposal.review_required = True
            raise AmendmentError("STALE_BASE_REVISION")
        proposal.status = "approved_pending_hardware" if decision == "approved" else "rejected"
        proposal.decided_by = session.membership_id
        proposal.decision_reason = reason_code.strip()
        self.auth.record("amendment.decided", proposal_id=proposal_id,
                         decision=decision, reason_code=reason_code.strip())
        return proposal

    def apply(self, proposal_id: str, raw_token: str,
              signed_release: SignedRelease) -> CanonicalRecord:
        proposal = self.proposals[proposal_id]
        if proposal.status != "approved_pending_hardware":
            raise AmendmentError("PROPOSAL_NOT_APPROVED_FOR_HARDWARE_WRITE")
        if self.clock.now() > proposal.due_at and not proposal.review_required:
            raise AmendmentError("SEVEN_DAY_REVIEW_REQUIRED")
        session = self.auth.session_from_token(raw_token)
        self.auth.require_active_session(session)
        case = self.auth.cases[proposal.case_id]
        decision = self.auth.authorize(raw_token, case.org_id, proposal.case_id,
                                       "guardianship", "update", proposal.field)
        if not decision.allowed or not decision.requires_write_release:
            raise AmendmentError(f"WRITE_POLICY_DENIED:{decision.reason}")
        scope = signed_release.ticket.scope
        expected = (proposal.case_id, "guardianship", "update", proposal.base_revision,
                    proposal.field, session.session_id, session.membership_id)
        actual = (scope.case_id, scope.module, scope.operation, scope.object_revision,
                  scope.field, scope.session_id, scope.membership_id)
        if actual != expected:
            raise AmendmentError("RELEASE_SCOPE_DOES_NOT_MATCH_PROPOSAL")
        record = self.records[(proposal.case_id, proposal.field)]
        with self._lock:
            if record.revision != proposal.base_revision:
                raise AmendmentError("STALE_BASE_REVISION")
            # Consume only after all policy and scope checks; the write is then
            # performed in this simulation under the same lock.
            self.releases.verify_and_consume(
                signed_release, session_id=session.session_id,
                membership_id=session.membership_id, object_revision=proposal.base_revision,
            )
            old_value = record.value
            record.value = proposal.proposed_value
            record.revision = f"rev-{len(self.history) + 2}-fictional"
            record.updated_at = self.clock.now()
            self.history.append({
                "proposal_id": proposal_id, "case_id": proposal.case_id,
                "field": proposal.field, "old_value": old_value,
                "new_value": proposal.proposed_value, "revision": record.revision,
                "actor_id": session.membership_id, "key_id": scope.key_id,
            })
            proposal.status = "applied"
            self.auth.record("amendment.applied", proposal_id=proposal_id,
                             case_id=proposal.case_id, field=proposal.field,
                             target_revision=record.revision, result="applied")
            return record
