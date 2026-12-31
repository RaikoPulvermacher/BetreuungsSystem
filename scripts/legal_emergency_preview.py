#!/usr/bin/env python3
"""Read-only, deterministic proposal for a suspected social-benefit communication failure.
Not a legal determination, submission, automatic approval or production case-management feature.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import sys
from db_preflight import mysql, literal

REFERENCES = {
    "notice": ("sgb10", "§ 37", "https://www.gesetze-im-internet.de/sgb_10/__37.html"),
    "advance": ("sgb1", "§ 42", "https://www.gesetze-im-internet.de/sgb_1/__42.html"),
    "provisional": ("sgb2", "§ 41a", "https://www.gesetze-im-internet.de/sgb_2/__41a.html"),
    "urgent_court": ("sgg", "§ 86b", "https://www.gesetze-im-internet.de/sgg/__86b.html"),
}
FACTS = {
    "application_pending", "communication_gap", "payment_missing", "basic_needs_at_risk",
    "administrative_act", "benefit_entitlement_in_principle", "amount_determination_delayed",
    "benefit_sgb2", "uncertain_eligibility_or_amount", "responsible_for_delay",
}


def source_lookup(database, *, include_test_sources=False):
    """Look up sealed source snapshots, not legal applicability or an approved rule."""
    if not re.fullmatch(r"[A-Za-z0-9_]+_test", database):
        raise ValueError("Phase 2B preview only supports an isolated *_test database")
    def lookup(law, label):
        sql = ("CALL db_assert_integrity(FALSE); CALL legal_assert_integrity(); "
               "SELECT v.version_id,n.node_key,v.retrieval_method,v.source_url,d.source_code FROM legal_documents d "
               "JOIN legal_document_versions v USING(document_id) JOIN legal_version_seals s USING(version_id) "
               "JOIN legal_nodes n USING(version_id) WHERE d.law_code=" + literal(law)
               + " AND n.citation_label=" + literal(label)
               + ("" if include_test_sources else " AND d.source_code IN ('gii','neuris_norm','neuris_case')")
               + " ORDER BY v.recorded_at DESC,v.version_id,n.node_key")
        r = mysql(database, sql)
        if r.returncode:
            raise RuntimeError("Read-only legal source lookup failed: " + r.stderr.strip()[:300])
        return [dict(zip(("version_id", "node_key", "retrieval_method", "source_url", "source_code"), row.split("\t"))) for row in r.stdout.splitlines() if row]
    return lookup


def propose(facts, lookup=lambda law, label: []):
    if not isinstance(facts, dict) or set(facts) - FACTS or any(v is not None and type(v) is not bool for v in facts.values()):
        raise ValueError("Only documented Boolean/unknown facts are accepted; no personal identifiers")
    f = lambda key: facts.get(key)
    out = {"mode": "review_required", "automatic_submission": False,
           "legal_determination": False, "priority": "normal", "tasks": [], "draft": None,
           "assessment_incomplete": any(f(k) is None for k in ("application_pending", "communication_gap", "payment_missing", "basic_needs_at_risk"))}
    # REV-20261231-002: missing case context must not suppress a reported emergency.
    emergency = f("payment_missing") is True and f("basic_needs_at_risk") is True
    potential_emergency = (f("payment_missing") is not False and
                           f("basic_needs_at_risk") is not False and
                           (f("payment_missing") is True or f("basic_needs_at_risk") is True))
    if not (f("application_pending") is True and f("communication_gap") is True):
        if emergency or potential_emergency:
            out["priority"] = "urgent" if emergency else "high"
            out["tasks"].append({"key": "verify_emergency_context", "status": "conditions_unknown",
                "text": "Versorgungslücke und Dringlichkeit unverzüglich menschlich prüfen; Antragsstatus und Kommunikationslage klären. Keine automatische Rechtsfolgerung."})
        elif out["assessment_incomplete"]:
            out["tasks"].append({"key": "verify_missing_facts", "status": "conditions_unknown",
                "text": "Fehlende Angaben zur Dringlichkeit und zum Antragsstatus prüfen; normale Priorität ist keine Entwarnung."})
        return out
    out["priority"] = "urgent" if emergency else "high"
    out["tasks"].append({"key": "verify_application", "text":
        "Antragseingang, Aktenstand, Empfänger, Übermittlungsnachweis und offene Unterlagen prüfen; betreute Person und zuständige Vertretung einbeziehen."})
    def add(key, status, message):
        law, label, url = REFERENCES[key]
        snapshots = lookup(law, label)
        out["tasks"].append({"key": key, "status": status, "text": message,
            "source": {"law_code": law, "citation": label, "url": url,
                       "snapshot_status": "sealed_candidates" if snapshots else "not_imported_or_not_matched",
                       "candidate_snapshots": snapshots, "applicability_review_required": True}})
    if f("administrative_act") is not False:
        add("notice", "check", "Falls ein Verwaltungsakt vorliegt: Zugang und Zeitpunkt der Bekanntgabe, Zuständigkeit und mögliche Fristen nach § 37 SGB X prüfen. Eine bloße Behauptung des Versands ist bei streitigem Zugang nicht gleichbedeutend mit nachgewiesenem Zugang.")
    if emergency:
        if f("benefit_entitlement_in_principle") is not False and f("amount_determination_delayed") is not False:
            confirmed = f("benefit_entitlement_in_principle") is True and f("amount_determination_delayed") is True
            add("advance", "candidate" if confirmed else "conditions_unknown",
                "Vorschuss nach § 42 SGB I prüfen: Anspruch auf Geldleistung dem Grunde nach und voraussichtlich längere Feststellung der Höhe; Antrag und Dringlichkeit dokumentieren. Keine Zusage einer sofortigen Zahlung.")
        if f("benefit_sgb2") is True and f("uncertain_eligibility_or_amount") is not False and f("responsible_for_delay") is not True:
            add("provisional", "conditions_unknown",
                "Bei SGB II vorläufige Entscheidung nach § 41a SGB II prüfen, insbesondere die hierfür erforderlichen Anspruchsvoraussetzungen und mögliche zu vertretende Verzögerung.")
        add("urgent_court", "check", "Falls die akute Notlage nicht rechtzeitig abgewendet werden kann: Voraussetzungen einer einstweiligen Anordnung nach § 86b Abs. 2 SGG prüfen lassen.")
        out["draft"] = ("Betreff: Dringende Klärung eines offenen Leistungsantrags und Sicherung des Lebensunterhalts\n\n"
                        "Nach dem vorliegenden Sachstand ist ein Leistungsantrag noch nicht abschließend bearbeitet. "
                        "Es besteht eine ungeklärte Kommunikationslücke und eine akute Versorgungslücke. "
                        "Bitte bestätigen Sie den Antragseingang, teilen Sie den Bearbeitungsstand und etwa noch erforderliche Unterlagen mit "
                        "und prüfen Sie kurzfristig die Sicherung des Lebensunterhalts.")
        if any(t["key"] == "advance" for t in out["tasks"]):
            out["draft"] += " Soweit die gesetzlichen Voraussetzungen vorliegen, beantrage ich einen Vorschuss nach § 42 SGB I."
        if any(t["key"] == "provisional" for t in out["tasks"]):
            out["draft"] += " Hilfsweise bitte ich um Prüfung einer vorläufigen Entscheidung nach § 41a SGB II."
        out["draft"] += "\n\nBitte um kurzfristige schriftliche Rückmeldung.\n\n[Vor Versand: Sachverhalt, Zuständigkeit, Nachweise, Rechtsstand und Vertretungsbefugnis prüfen.]"
    return out


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("facts_json", type=Path)
    p.add_argument("--database")
    args = p.parse_args()
    try:
        facts = json.loads(args.facts_json.read_text(encoding="utf-8"))
        print(json.dumps(propose(facts, source_lookup(args.database) if args.database else lambda l, n: []),
                         ensure_ascii=False, indent=2))
    except (OSError, ValueError, RuntimeError) as exc:
        print("BS-M025-T168-V002-E014: " + str(exc), file=sys.stderr)
        sys.exit(2)
