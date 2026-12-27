# Rechtsdaten / Legal XML foundation — DB-10, Migration 025

**Stand / Status:** 27.12.2026 · Phase 2B. Additive Implementierung; Parser, MySQL-CI #116 und #117 inklusive 7 Originalquellen/3.988 Datensätzen bestanden. Fachliche Abnahme offen. Keine produktive Rechtsentscheidung. / Additive implementation; MySQL CI #116 and #117 including 7 original sources/3,988 records passed. Domain acceptance pending. No production decision. [CI #117](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52143887366).

## Architektur / Architecture

001–024 bleiben unverändert. 025 ergänzt 10 Tabellen (T161–T170), 73 Feldcodes (1.819 insgesamt), 30 Schreibguards (510 Guard-Trigger insgesamt), eine Diagnose-View und eine Prüfprozedur. Keine vorhandene Tabellenstruktur oder Feld-ID ändern. Die bestehende Referenz `legal_basis_catalog.law_code` (008) erhält lediglich die zusätzliche Katalogzeile GG; `form_family_legal_bases` und `benefit_programs` bleiben unverändert.

| Tabelle / Table | Zweck / Purpose |
| --- | --- |
| legal_sources | Quellenformat, Herausgeber-/Rechtsraumkennung, Importfreigabe / source registry |
| legal_documents | Stabile, quellbezogene Dokumentidentität; FK zum bestehenden law_code / source-specific identity |
| legal_document_versions | SHA-256, Quell-URL, Erfassung, Original-XML bytegenau / immutable source snapshots |
| legal_nodes | Strukturierte Norm-/Entscheidungsabschnitte, Elternrelation, Quellkennung / structured nodes |
| legal_version_seals | Abschluss eines vollständigen Imports und Anzahl Knoten / atomic sealing |
| legal_norm_validity_claims | Belegte, noch zu prüfende Gültigkeitsangaben; keine automatische Geltungsfeststellung / unreviewed effective-date claims |
| legal_norm_relations | Typisierte Normbezüge und mögliche Konflikte / candidate relations |
| legal_form_norm_links | Zuordnung zu bestehenden Formularfamilien und kanonischen Datenschlüsseln / form-field mapping candidates |
| legal_rule_norm_links | Bezug zu exakt versionierten Regelpaketen aus 023; Schreibberechtigung und Prüfung beachten / rule evidence candidates |
| legal_import_events | Protokoll einschließlich Feldfehlercode; lokale JSONL-Ausweichspur / diagnostics journal |

XML-Quell-IDs und Datenbankfeldcodes sind verschiedene Ebenen. Eine Gesetzesänderung erzeugt einen neuen Datensatz, keine Migration. Originalfassung und alter Text bleiben erhalten. GiI liefert einen konsolidierten Text, nicht die verbindliche Verkündungsquelle oder eine lückenlose Fassungszeitachse; sein builddate ist keine juristische Geltungsangabe. Keine erfundenen Wirksamkeitsdaten. Rechtsquellen und fachliche Regeln werden ausdrücklich getrennt. Ungeprüfte Verknüpfungen und Gültigkeitsangaben sind Kandidaten, keine Freigaben.

The new schema keeps the 024 manifest intact, adds explicit identifiers, foreign keys, immutable history, bounded source import and checksums. Existing review/permission mechanisms are not bypassed. Sources are public legal information, not personal case data.

## Quellen und Grenzen / Sources and limits

- [Gesetze im Internet](https://www.gesetze-im-internet.de/hinweise.html): offizieller XML-Katalog und DTD, konsolidierte Bundesgesetze. Implementierter GiI-Parser; externe DTD wird niemals geladen, interne DTD-Subsets/Entitäten sind gesperrt. GiI-`norm` ist die erste Granularität; Absatz-/Satz-/Nummerngliederung und explizite historische Normidentität sind noch auszuarbeiten.
- [NeuRIS API](https://docs.rechtsinformationen.bund.de/standards/): LegalDocML.de für Normen, LegalDocML für Rechtsprechung. Der Parser verarbeitet die real beobachteten unterschiedlichen XML-Namensräume von LegalDocML und LegalDocML.de, identifizierbare Elemente und FRBR-IDs. Ein Original je Format erfolgreich gelesen; komplexe Mehrdateigesetze, Anhänge, vollständige ELI/ECLI-Abbildung und schema-spezifische Validierung sind offen. Testphase, unvollständiges Angebot, Nutzungsbedingungen noch in Klärung; diese Quellen sind standardmäßig **nicht** für DB-Import freigegeben. Keine Behauptung, alle Dokumente seien kompatibel.
- [EUR-Lex](https://eur-lex.europa.eu/content/help/data-reuse/reuse-contents-eurlex-details.html?locale=de): Formex als weiterer Adapter vorgemerkt, nicht implementiert.
- Landes-, kommunale und Trägervorschriften, Gerichtsentscheidungen aus weiteren Quellen, kontrollierte Versionszuordnung, echte fachliche Normbeziehungen, vollständiger Konflikt-/Zyklusabgleich, regelmäßiger Quellabgleich und Rechtsprüfung bleiben DB-10 offen. DB-11 ist separat offen.

## Originalquellen: offline reproduzierbar / Reproducible originals

[Sieben amtlich bereitgestellte XML-ZIP-Originale und Hashmanifest](legal_sources/2026-12-27/README.md) (GG, SGB I/II/X/XII, SGG, BGB; 3.988 Norm-/Gliederungsdatensätze) wurden unverändert gesichert. Der Offline-CI-Test prüft Archiv- und XML-Hash einzeln, importiert reale Quellen in die isolierte Testdatenbank und löst die Rechtsnormen der Notfallvorschau aus versiegelten Datensätzen auf. Synthetische Testquellen werden vom tatsächlichen Quell-Lookup ausgeschlossen. Live-Abfragen bleiben als bewusster Workflow-Dispatch-Test verfügbar, damit temporär nicht erreichbare Quellen die Offline-Reproduzierbarkeit nicht beeinflussen.

## Bedienung / Operator usage

```bash
# Parse only: actual source, no DB write.
python3 scripts/import_legal_xml.py --source gii --source-url https://www.gesetze-im-internet.de/gg/xml.zip --law-code gg --download --log legal-import-events.jsonl

# Isolated test DB only, after 001–024:
python3 scripts/db_preflight.py apply-test database/migrations/025_legal_xml_foundation.sql
python3 scripts/import_legal_xml.py --source gii --source-url https://www.gesetze-im-internet.de/gg/xml.zip --law-code gg --download --apply --log legal-import-events.jsonl
# On an existing test environment or in CI:
python3 scripts/db_preflight.py check --deep
mysql "$MYSQL_DATABASE" -e 'CALL legal_assert_integrity(); SELECT * FROM legal_integrity_findings;'
```

Local files supported via `--file` instead of `--download`; the declared URL and hash are recorded, not authenticity-certified. A changed input produces a new version, an identical sealed input is idempotent. Batch writes are transactional; DDL is not atomically rollbackable. Source download failures are visible; no substitution. 8 MiB XML limit, one XML per ZIP, bounded nesting; attachments and oversized legal documents must get reviewed adapters. No automated background job or production writer installed.

## Anonymisierter Notfalltest / Anonymized emergency case

`scripts/legal_emergency_preview.py` is a deterministic read-only demonstrator: confirmed or unknown Boolean facts only; no personal case data, AI classification, outgoing message or autonomous application.
It detects an unresolved application + communication gap; marks an acute livelihood risk urgent, suggests checking receipt and deadlines, conditionally prepares a draft requesting a § 42 SGB I advance or § 41a SGB II provisional decision, and suggests reviewing § 86b(2) SGG urgent relief. § 37 SGB X only applies to administrative acts; disputed access does not automatically settle the legal question. 
[§ 42 SGB I](https://www.gesetze-im-internet.de/sgb_1/__42.html) · [§ 41a SGB II](https://www.gesetze-im-internet.de/sgb_2/__41a.html) · [§ 37 SGB X](https://www.gesetze-im-internet.de/sgb_10/__37.html) · [§ 86b SGG](https://www.gesetze-im-internet.de/sgg/__86b.html).
If no sealed matching source exists, output explicitly marks it missing; sources and applicability must be verified. Sealed source snapshots are candidates, not an assurance of a claim. The text is drafted, not sent.

Future backend binding: 018 already provides `office_intake_items`, `practice_case_events`, `practice_workflow_versions`, `practice_workflow_suggestions`, `practice_suggestion_decisions`. After reviewed fact extraction and approved workflow definition, route output through those objects; do not bypass their permissions, review or mandate. Current preview is NOT an event-triggered production implementation.

## Fehlerdiagnostik / Error diagnostics

Existing 17 error types reused, no renumbering. Every new SQL field has its specific migration/table/field code in FIELD_CODES.csv. Examples: `BS-M025-T163-V009-E008` malformed or unapproved XML, `BS-M025-T164-V003-E010` duplicate node ID, `BS-M025-T163-V003-E014` source access failed, `BS-M025-T163-V004-E012` hash mismatch, `BS-M025-T165-V002-E012` seal count mismatch. Native errors are mapped via 024 resolver when statement/column context is known; otherwise E016 rather than guessed location. All errors logged to JSONL and, with working test DB, to `legal_import_events`; failure of logging itself gets reported. Schema drift aborts via 024, missing seals/checksums are errors via legal_assert_integrity, overlapping evidence claims/potential legal conflict warnings require review. No automatic repair. CI saves logs, including expected negative tests and actual integration errors.
See [verification / Testprotokoll](LEGAL_XML_TESTLOG.md).
