# Zwischenstand: aktuelle Repo-Prüfung

**Datum:** 31.12.2026  
**Prüfgegenstand:** Remote-`main` `f2c705133ec91236bcebfe9b233b92056f4669e1`  
**Arbeitskopie:** `/home/user/BetreuungsSystem_Current_Review_20261231`  
**Status:** fortgesetzte technische Teilprüfung; **keine vollständige fachliche Einzelbewertung, kein Abschlussbericht, kein Score und keine Produktivfreigabe**

## 1. Geänderte Einordnung gegenüber dem bisherigen Arbeitsstand

Der bisherige Nachweis `PASS 175 1870 0` ist nur ein Ergebnis des Deep-Preflights. Er darf nicht als vollständige Objektabdeckung oder Gesamtfreigabe gelesen werden.

Die Live-Abfrage am 31.12.2026 ergab in der isolierten Testdatenbank:

| Objektart | Live-Zahl |
|---|---:|
| Basistabellen | 175 |
| Views | 10 |
| Prozeduren | 23 |
| Funktionen | 4 |
| Trigger | 846 |
| Constraints | 999 |
| Schlüsselspalten | 2.282 |
| Indexspalten | 1.872 |
| Registrierte `db_integrity_objects` | 6.358 |

Damit weicht die zuvor im Arbeitsstand genannte reine Regex-Zählung „24 Procedures, 1 View“ von der tatsächlich migrierten Datenbank ab. Die Live-Metadaten, nicht die Regex-Zählung, sind für diese Bestandsaufnahme maßgeblich. Die exakten Exporte liegen unter `analysis/live_objects/`; das Skript ist `analysis/live_inventory.py`.

Zusätzlich trug im Test **jede der 27 Routinen, aller 846 Trigger und aller 10 Views** den Definer `root@localhost`. **26 Routinen** verwenden `SQL SECURITY DEFINER`; eine Prozedur verwendet `SQL SECURITY INVOKER`. Von den Views verwenden neun `INVOKER` und `localized_labels` `DEFINER`. Die Migrationen enthalten keine expliziten `DEFINER=<Benutzer@Host>`-Klauseln; die 26 Vorkommen von `DEFINER` sind `SQL SECURITY DEFINER`. Das ist ein konkreter Rechte-, Portabilitäts- und Deploymentbefund; er ist keine Aussage über einen produktiven Angriff.

## 2. Tatsächlich nachgewiesene Ergebnisse

- Inventar: **223 Dateien / 5.188.326 Bytes**, einschließlich 27 SQL-Migrationen 001–027. SHA-256 und Dateiliste: `inventory/`.
- Migrations- und Projekt-Nachweise: Migrationen 001–026 im ersten Lauf und 027 in der Fortsetzung bestanden; unter anderem `TEST-HISTORY-FRESH`, `TEST-SELF-CHECK`, `TEST-LEGAL-XML-DB`, `TEST-LEGAL-SNAPSHOTS-OFFLINE`, `TEST-SIGNATURE-RELEASE`, `TEST-REVIEW-AUDIT`, `TEST-REVIEW-REGRESSIONS-OFFLINE`, `TEST-SGB-CATALOG-OFFLINE` und `TEST-SECURITY-LAB-UNIT-OFFLINE`.
- Deep-Preflight: `PREFLIGHT-DEEP-027` **PASS**, Laufzeit 5,721 s, Ausgabe `PASS 175 1870 0`.
- `PREFLIGHT-SHALLOW-026` bleibt **BLOCKED**. Deshalb kein vollständiger Gesamt-PASS.
- Statischer Audit: 47 Python-AST-Prüfungen, 27 SQL-Dateien, 37 JSON/JSONL-Dateien, 3 YAML-Dateien, 2 CSV-Dateien und 7 ZIPs geprüft; 889 lokale Markdown-Links ohne gefundenen Broken Link.
- Die 70 rohen statischen Security-Kandidaten sind **keine bestätigten zusätzlichen Schwachstellen**. Kommentare, Seeddaten und Strings wurden von tatsächliche Berechtigungsanweisungen zu trennen.
- Historische Zählungen RUN-02 **53 PASS/1 NOT_RUN**, Nachlauf **33 PASS** und Unit-Tests **29/29** sind getrennte Nachweise und werden nicht addiert. Sie sind keine neue Evidenz für den aktuellen `main`.

## 3. Aktuelle Sicherheitsproben im isolierten MySQL-Testschema

Verwendet wurden ausschließlich synthetische Daten in `reeval_main_20261231_test` auf lokalem MySQL 8.4.13. Es war keine Produktiv-API, kein Remote-Exploit, keine reale Hardware und keine absolute Sicherheitsaussage Teil der Probe.

| Probe | Ergebnis | Einordnung |
|---|---|---|
| `SEC-ACTOR-BINDING` | **FAIL** | Mit nur `EXECUTE`-Recht konnte ein beliebiger gültiger `p_actor` übergeben und als `recorded_by` protokolliert werden: Outcome `accepted`. Befund: fehlende durchgehende Actor-/Sitzungsbindung in der isolierten Prozedur. |
| `SEC-DIRECT-DML` | **PASS** | Direktes `UPDATE audit_log` mit MySQL-Fehler 1142 blockiert. |
| `SEC-ORDINARY-AUDIT-DML` | **PASS** | Gewöhnliches UPDATE und DELETE wurden mit Fehler 1644 blockiert; `APPEND_ONLY_DML_VERIFIED`. |
| `SEC-PRIVILEGED-TRUNCATE` | **FAIL** | Privilegiertes Root-`TRUNCATE` veränderte die Testdaten von 44 auf 0 Zeilen. Dies ist eine separate administrative/privilegierte Threat-Ebene, kein normaler DML-Bypass. |

Diese Ergebnisse bestätigen zwei offene Befunde: Actor-Bindung und privilegierten `TRUNCATE`-Pfad. Sie sind keine Produktivfreigabe und kein Beweis eines produktiven Remote-Angriffs.

## 4. Anwendung und Sicherheitslabor: was tatsächlich vorhanden ist

- `api/openapi.json` ist ein **OpenAPI-3.1-Entwurf `0.1.0-draft`, ausdrücklich „not implemented“**. Er enthält 24 Pfade und 31 Schemas sowie eine geplante Bearer-Authentifizierung; es ist kein Nachweis eines laufenden FastAPI-Backends.
- `lab/arena_security_20261231/src/security_lab/` enthält In-Memory-Simulationen für Autorisierung, Schlüssel, Sitzungen, QR, Amendments und Audit. `SimulatedKey`, `SimulatedHardwareDevice` und `SoftwareUSBKey` beweisen **keine physische Nicht-Exportierbarkeit, Manipulationssicherheit, Zertifizierung, WebAuthn- oder Hardwareabnahme**. Die 29 bestandenen Offline-Tests sind Prototyp-Nachweise.
- `database/SIGNATURE_RELEASE.md` beschreibt synthetische SQL- und Renderer-Tests mit künstlicher Markierung. Das ist **keine echte elektronische Signatur, kein physischer Signaturnachweis und keine Produktivabnahme**.
- `scripts/legal_emergency_preview.py` erzeugt nur einen Prüfentwurf. Er nimmt keine automatische Rechtsentscheidung, Übermittlung oder Genehmigung vor.
- `scripts/import_legal_xml.py` enthält unter anderem Host-Allowlist, Redirect-Prüfung, Entity-/DTD-Grenzen, Größenlimits, optionalen Hash-Pin und transaktionalen Schreibzugriff nur für isolierte `*_test`-Datenbanken. Ein optionaler Hash-Pin ist kein Authenticity-Nachweis, solange keine vertrauenswürdige Referenz hinterlegt ist.
- `scripts/import_official_pdfs.py` prüft Hashes und aktive Inhalte heuristisch; es ist ausdrücklich **kein PDF-Sanitizer und keine fachliche Formularabnahme**.

## 5. Offen und nicht als bestanden zu werten

- Die angekündigte **reversible Driftprobe** für neue Spalte, Trigger, View, Prozedur, Index und Constraint wurde **nicht ausgeführt**. Es liegt kein neuer Testnachweis vor.
- Die zuvor genannte Signatur-/Renderer-Grenze wurde dokumentarisch geprüft, aber **kein neuer Signatur- oder Renderer-Test ausgeführt**. `TEST-SIGNATURE-RELEASE` bleibt auf seinen bisherigen isolierten SQL-/Offline-Nachweis beschränkt.
- Es fehlen weiterhin durchgehende serverseitige Actor-/Sitzungsbindung, minimale produktive SQL-Rollen, kontrolliertes Definer-/Deploymentkonzept und Schutz-/Retentionkonzept für privilegiertes DDL und `TRUNCATE`.
- Der Zielablauf „Änderungsantrag → ausdrückliche Betreuerfreigabe → operations-/revisionsgebundene Hardware-Schreibfreigabe“ ist in der aktuellen SQL-Schicht nicht durchgehend implementiert. Das Labor simuliert diesen Ablauf nur.
- Produktive App-, QR-, Browser-, Telefon-, WebAuthn-, Hardware- und Renderer-Abnahmen bleiben offen.
- Die statische Triage der 70 Kandidaten ist in `analysis/SECURITY_CANDIDATE_TRIAGE.md` und `analysis/security_candidate_triage.json` dokumentiert. Sieben Baseline-HTML-Kandidaten bleiben manuelle Prüfpunkte; sie sind nicht automatisch als Schwachstellen bestätigt.
- Vollständige Quellen-, Formular-, Rechts- und Landes-/Kommunenabdeckung ist nicht nachgewiesen. Die historischen 15 BA-PDFs und die vorhandenen Rechts-XMLs sind Teilmengen, keine Gesamtabdeckung.
- `docs/DATENTRAEGERSCHUTZ_20261231.md` bezeichnet F18-DP/SEC-19–22 weiterhin als Planung mit `NOT_RUN`.

## 6. Durchgeführte Bereinigung und weiter offener Prüfraum

- MySQL wurde am 31.12.2026 um 11:39:14 UTC kontrolliert mit `mysqladmin` heruntergefahren (`mysqladmin_exit=0`). Danach waren weder die früheren `mysqld`-Prozesse noch TCP-Port 3308 oder der Socket vorhanden.
- `/tmp/bs-current-mysql-data`, `/tmp/bs-current-bin`, `/tmp/bs-current-venv`, Socket, Lock und PID-Datei wurden entfernt. Die Nachweise liegen in `tests/mysql_shutdown.log` und `tests/mysql_cleanup.log`; die Live-Metadaten und Probe-Ergebnisse bleiben im Workspace erhalten.
- Der Prüfungsklon steht weiterhin auf `f2c705133ec91236bcebfe9b233b92056f4669e1`; `git status --porcelain` ist leer. Es wurde kein Merge und kein Push durchgeführt.
- Weiter offen bleiben die nicht ausgeführten Drift-, Definer- und Signatur-/Renderer-Prüfungen sowie die oben genannten Sicherheits- und Quellenpunkte. Für einen erneuten SQL-Lauf wäre die temporäre Umgebung neu aufzubauen.

Es werden keine neuen Scores, Abschlussberichte oder Produktivfreigabebehauptungen erzeugt.

**Kein Merge, kein Push, keine Repository-Änderung am Prüfungsklon und keine Produktivfreigabe.**
