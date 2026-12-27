# DB-10 / 025 – tatsächliches Test- und Fehlerprotokoll / Actual test and error log

27.12.2026. Abgrenzung: lokale Tests sind keine MySQL-Laufzeitprüfung. Separate GitHub-CI erforderlich. Keine realen Klientendaten. Synthetic XML is used exclusively in isolated tests; no fabricated law seeded.

## Lokale Ergebnisse / Local results

- PASS: 5 Python-Testfälle (GiI, LegalDocML, fehlerhafte XML/ZIP/XXE, Größen-/Quellenprüfung, anonymisierte Notfallvorschau); automatischer Entwurf mit Prüfstatus und Quellenlinks. Keine automatische Versendung.
- PASS: statischer SQL-/CSV-Abgleich: 10 Tabellen, 73 neue Feldcodes, 30 Guards, 1.819 eindeutige Gesamtcodes; kein ALTER/DROP TABLE in 025.
- PASS: tatsächliches Original-XML des Grundgesetzes von https://www.gesetze-im-internet.de/gg/xml.zip direkt abgerufen und verarbeitet. 220 identifizierte Norm-/Gliederungsdatensätze; SHA-256 der ausgepackten XML: `68b3a55f7d63d0315d5f6e41a6236088c1129c356b32235ba63baeb3b10ad42c`. Erfassung 27.12.2026 17:02:14 UTC. Keine MySQL-Schreibprüfung aus dieser lokalen Vorschau.
- FAIL (Quellenzugriff, kein Parserfehler): SGB I, II, X, XII, SGG und BGB bei separaten Abrufversuchen: `BS-M025-T163-V003-E014` – `Official source unavailable: URLError: <urlopen error timed out>`. Keine Inhalte ersetzt oder als erfolgreich importiert bezeichnet. CI versucht GG und die vier Quellen des Notfalltests erneut.
- BLOCKED lokal: kein mysql/mysqld/docker im Executor; Laufzeitprüfung via GitHub Actions mit MySQL 8.4.
- Werkzeugzugriff: Git-Mirror meldete `SSL certificate problem: self-signed certificate in certificate chain`, nach CA-Verwendung `could not read Username ... No such device or address`. GitHub-Connector verwendet. Beim lokalen Herunterladen einer großen SQL-Datei `Argument list too long (os error 7)`; Datei erfolgreich stückweise übertragen. Diese Toolfehler sind keine Datenbankfehler.

## Erwartete Negativtests (lokal beobachtet) / Expected negative tests (locally observed)

| Code | Tatsächliche Meldung / observed message |
| --- | --- |
| BS-M025-T163-V009-E008 | Unmatched document kind and source |
| BS-M025-T163-V009-E008 | Unreadable ZIP: BadZipFile |
| BS-M025-T163-V009-E006 | Empty input or input exceeds 8 MiB |
| BS-M025-T163-V009-E008 | Unapproved DTD or internal subset rejected |
| BS-M025-T163-V009-E008 | Malformed XML: no element found: line 7, column 0 |
| BS-M025-T164-V003-E010 | Duplicate XML node identity |
| BS-M025-T163-V009-E008 | Expected GiI dokumente root |
| BS-M025-T163-V003-E008 | Only the configured HTTPS host without query, credentials or fragment is allowed |

These errors were intentionally induced and rejected correctly, not unexpected runtime failures. CI logs include further MySQL negative tests, actual SQL failures, per-source download records and anonymized proposal. Link actual run after execution; no fabricated CI success.
