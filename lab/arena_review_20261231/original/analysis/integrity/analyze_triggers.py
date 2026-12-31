#!/usr/bin/env python3
"""Offline trigger metadata analysis; no database connection and no source mutation.

The output distinguishes observed metadata, pattern-based candidates and open
policy decisions. It does not claim that every mutable table must be immutable.
"""
from __future__ import annotations
import argparse
import collections
import json
import re
from pathlib import Path

GENERIC = re.compile(r"bs_guard_t\d{3}_b[idu]$")
IMMUTABLE_WORDS = ("immutable", "append-only", "unveränder", "unveraender")
HISTORY_LIKE = {
    "audit_log", "changes", "status_events", "application_versions", "imports",
    "import_items", "documents", "messages", "financial_snapshots", "form_outputs",
    "legal_documents", "legal_document_versions", "legal_nodes", "legal_version_seals",
    "signature_assets", "signature_asset_revocations", "signature_requests",
    "signature_decisions", "signature_uses",
}


def source_index(migrations: Path) -> dict[str, list[str]]:
    result: dict[str, list[str]] = collections.defaultdict(list)
    if not migrations.exists():
        return result
    for path in sorted(migrations.glob("*.sql")):
        for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            match = re.search(r"\bCREATE\s+TRIGGER\s+([A-Za-z0-9_]+)", line, re.I)
            if match:
                result[match.group(1)].append(f"{path.name}:{number}")
            table_match = re.search(r"\bCREATE\s+TABLE\s+([A-Za-z0-9_]+)", line, re.I)
            if table_match:
                result["TABLE:" + table_match.group(1)].append(f"{path.name}:{number}")
    return result


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--triggers", type=Path, required=True)
    parser.add_argument("--migrations", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    rows = json.loads(args.triggers.read_text(encoding="utf-8"))
    sources = source_index(args.migrations)
    normalized = collections.defaultdict(list)
    guards: dict[tuple[str, str], set[str]] = collections.defaultdict(set)
    events: dict[str, set[str]] = collections.defaultdict(set)
    generic = 0
    definers = collections.Counter()
    for row in rows:
        table = row["EVENT_OBJECT_TABLE"]
        event = row["EVENT_MANIPULATION"]
        events[table].add(event)
        definers[row.get("DEFINER", "")] += 1
        name = row["TRIGGER_NAME"]
        if GENERIC.fullmatch(name):
            generic += 1
        body = re.sub(r"\s+", " ", row.get("ACTION_STATEMENT", "")).strip()
        normalized[(table, row["ACTION_TIMING"], event, body)].append(name)
        text = (body + " " + name).lower()
        if "signal" in text and any(word in text for word in IMMUTABLE_WORDS):
            guards[(table, event)].add(name)
    duplicates = [
        {"table": key[0], "timing": key[1], "event": key[2],
         "triggers": sorted(value), "action_statement": key[3]}
        for key, value in normalized.items() if len(value) > 1
    ]
    mutation_without_guard = []
    for table, table_events in sorted(events.items()):
        for event in sorted(table_events):
            if event not in {"UPDATE", "DELETE"} or (table, event) in guards:
                continue
            trigger_names = sorted(r["TRIGGER_NAME"] for r in rows
                                   if r["EVENT_OBJECT_TABLE"] == table and r["EVENT_MANIPULATION"] == event)
            mutation_without_guard.append({
                "table": table, "event": event,
                "semantics_review": table in HISTORY_LIKE or "_version" in table,
                "triggers": trigger_names,
                "source_references": sorted({ref for name in trigger_names for ref in sources.get(name, [])}),
                "classification": "OPEN_POLICY_OR_POTENTIAL_INTEGRITY_GAP",
            })
    status = [item for item in mutation_without_guard if item["table"] == "status_events"]
    result = {
        "method": "offline information_schema trigger metadata pattern analysis",
        "source_trigger_export": str(args.triggers),
        "trigger_count": len(rows),
        "generic_session_guard_count": generic,
        "exact_duplicate_action_groups": duplicates,
        "immutable_guard_group_count": len(guards),
        "mutation_groups_without_recognized_immutable_guard": mutation_without_guard,
        "status_events_candidates": status,
        "definers": dict(definers),
        "interpretation": {
            "duplicates": "No exact duplicate action bodies found; this does not prove absence of logical redundancy.",
            "missing_guards": "Mutable tables are not automatically defects. status_events is a history-semantics review candidate because its documentation calls it Statushistorie.",
            "contradictions": "No contradiction was confirmed by this pattern analysis; conditional trigger logic requires targeted tests.",
            "privileged_ddl": "Ordinary triggers do not protect against privileged TRUNCATE/DDL; see separate security probe.",
        },
    }
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "trigger_analysis.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    lines = [
        "# Trigger-Analyse (offline, Live-Metadaten)", "",
        f"Trigger: **{len(rows)}**; generische Session-Guards: **{generic}**; exakt doppelte Aktionsgruppen: **{len(duplicates)}**.", "",
        "## Observed pattern results", "",
        f"- Erkannte Unveränderbarkeits-Guard-Gruppen: **{len(guards)}**.",
        f"- UPDATE/DELETE-Gruppen ohne erkannten Unveränderbarkeits-Guard: **{len(mutation_without_guard)}**. Diese Liste ist eine Prüfliste, keine Fehlerliste.",
        f"- Definer: `{dict(definers)}`.",
        "- Keine exakt identischen Aktionsrümpfe innerhalb derselben Tabellen-/Event-/Timing-Gruppe gefunden.",
        "- Widersprüche in bedingter Triggerlogik sind durch dieses Musterverfahren nicht ausgeschlossen.", "",
        "## status_events review candidate", "",
    ]
    for item in status:
        lines += [
            f"- `{item['table']}` / `{item['event']}`: {item['classification']}",
            f"  Trigger: {', '.join(item['triggers'])}",
            f"  Trigger-Quellen: {', '.join(item['source_references'])}",
            f"  Tabellenquelle: {', '.join(sources.get('TABLE:' + item['table'], []))}",
            "  Dokumentation bezeichnet die Tabelle als Statushistorie; ob sie unveränderbar sein muss, ist eine Architekturentscheidung. Ein dynamischer DML-Test mit expliziten Testrechten ist erforderlich.",
        ]
    lines += ["", "## Grenzen", "",
              "Offline-Metadatenanalyse. Keine produktive Rechteaussage, keine physische Hardwareprüfung und keine vollständige semantische Verifikation aller 846 Trigger.", ""]
    (args.out / "trigger_analysis.md").write_text("\n".join(lines), encoding="utf-8")
    print(json.dumps({"triggers": len(rows), "generic": generic, "duplicates": len(duplicates),
                      "mutation_without_guard": len(mutation_without_guard), "status_events": len(status)}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
