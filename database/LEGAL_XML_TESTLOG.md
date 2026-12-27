# DB-10 / 025 – tatsächliches Test- und Fehlerprotokoll / Actual test and error log

27.12.2026. Abgrenzung: lokale Tests sind keine MySQL-Laufzeitprüfung. Separate GitHub-CI erforderlich. Keine realen Klientendaten. Synthetic XML is used exclusively in isolated tests; no fabricated law seeded.

## Lokale Ergebnisse / Local results

- PASS: 5 Python-Testfälle (GiI, LegalDocML, fehlerhafte XML/ZIP/XXE, Größen-/Quellenprüfung, anonymisierte Notfallvorschau); automatischer Entwurf mit Prüfstatus und Quellenlinks. Keine automatische Versendung.
- PASS: statischer SQL-/CSV-Abgleich: 10 Tabellen, 73 neue Feldcodes, 30 Guards, 1.819 eindeutige Gesamtcodes; kein ALTER/DROP TABLE in 025.
- PASS: tatsächliches Original-XML des Grundgesetzes von https://www.gesetze-im-internet.de/gg/xml.zip direkt abgerufen und verarbeitet. 220 identifizierte Norm-/Gliederungsdatensätze; SHA-256 der ausgepackten XML: `68b3a55f7d63d0315d5f6e41a6236088c1129c356b32235ba63baeb3b10ad42c`. Erfassung 27.12.2026 17:02:14 UTC. Keine MySQL-Schreibprüfung aus dieser lokalen Vorschau.
- FAIL (Quellenzugriff, kein Parserfehler): SGB I, II, X, XII, SGG und BGB bei separaten Abrufversuchen: `BS-M025-T163-V003-E014` – `Official source unavailable: URLError: <urlopen error timed out>`. Keine Inhalte ersetzt. Beim späteren sequenziellen Einzelabruf wurden alle sechs erfolgreich verarbeitet; siehe Wiederholungsnachweis unten.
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

## Wiederholung der Originalquellen / Sequential source retry

Alle sechs zunächst fehlgeschlagenen Originalabrufe waren bei der Wiederholung erfolgreich. Zusammen mit GG: **3.988 identifizierte Norm-/Gliederungsdatensätze** in sieben Original-XML-Dateien. Lokal parse-only; kein produktiver Datenbankimport. Initiale Fehler bleiben erhalten.

| Gesetz / Act | Original-XML | Knoten / Nodes | SHA-256 XML | Zeit UTC |
| --- | --- | ---: | --- | --- |
| SGB I | [Quelle](https://www.gesetze-im-internet.de/sgb_1/xml.zip) | 94 | `e06bfe9ffbab424a9683c7aedb7d6d058f2630dda50da7f9c382df6d145f3931` | 2026-12-27T17:10:54.891695+00:00 |
| SGB II | [Quelle](https://www.gesetze-im-internet.de/sgb_2/xml.zip) | 179 | `700e63bc57ce7ffa5ca7cec1fe651fd70456bb66bb37cb26151ffd94bb839695` | 2026-12-27T17:11:09.539438+00:00 |
| SGB X | [Quelle](https://www.gesetze-im-internet.de/sgb_10/xml.zip) | 163 | `4313200955faada52202101ef0a1d0f0b317ac7016598c7cccd32565620faf67` | 2026-12-27T17:11:12.864456+00:00 |
| SGG | [Quelle](https://www.gesetze-im-internet.de/sgg/xml.zip) | 252 | `62b61ccdb07cb692fdc741660184ea65e252383e0de5c6e2e7fb5187d3757463` | 2026-12-27T17:11:16.283179+00:00 |
| SGB XII | [Quelle](https://www.gesetze-im-internet.de/sgb_12/xml.zip) | 241 | `29a223deedd48ecbc11d04435afac287825ec1791c336440a514c4c92ed0c212` | 2026-12-27T17:11:19.633377+00:00 |
| BGB | [Quelle](https://www.gesetze-im-internet.de/bgb/xml.zip) | 2839 | `3ad14cc923e726f594dec554a0429c3226ec3c8bd6e21111626f72559be6ad20` | 2026-12-27T17:11:23.081399+00:00 |


## GitHub CI #116 – geprüfter SQL-Stand / verified SQL baseline

[Run 52142659938](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52142659938), commit `5980de34d189002add59d335f938781c73ce5dff`: **success**. Bestehende 001–024 inklusive 15 Testgruppen, Parser, Migration 025 und vollständige MySQL-Diagnostik bestanden; `PASS 170 1819 0`. Geprüft: Import und unveränderliche Fassungen, identische Wiederholung, Form-/Feld-/Regelverknüpfungen, Schema-Drift, Konfliktwarnung und Fehlerjournal. SQL-tests used isolated synthetic fixtures; no real client data.

Weitere erwartete Negativeinträge aus dem tatsächlichen Lauf (SQLSTATE):
- `BS-M025-T162-V002-E012`: source not enabled (NeuRIS preview-only; twice).
- `ERROR 1644 (45000): BS-M025-T163-V001-E012: immutable legal history`.
- `ERROR 1644 (45000): BS-M025-T164-V000-E001: integrity checks disabled`.
- `ERROR 1644 (45000): BS-M025-T164-V001-E012: sealed document version`.
- `ERROR 1644 (45000): BS-M025-T163-V004-E012: XML checksum mismatch`.
- `ERROR 1452 (23000)`: foreign key `fk_legal_form_family` rejects nonexistent form; mapped to `BS-M025-T168-V004-E009`.
- `ERROR 1644 (45000): BS-M025-T164-V000-E013: Unregistered field`.
- Malformed XML persisted in DB event and JSONL with `BS-M025-T163-V009-E008`.

**Actual failure in CI source probes:** all five external ZIP requests (GG, SGB I, II, X, SGG) timed out, `BS-M025-T163-V003-E014`. Job deliberately kept that network probe separate from the SQL test; green CI does not imply online import success. Artifact `legal-xml-diagnostics` retained; GitHub also warned that checkout@v4 and upload-artifact@v4 target deprecated Node.js 20. Fetching live job logs before completion returned 404 BlobNotFound; finished logs retrieved successfully.

## Original-XML replay / Offline source replay

Verified public GiI ZIPs are now stored unchanged in [legal_sources/2026-12-27](legal_sources/2026-12-27/README.md) with manifest hashes and source IDs. Local check-only replay passed for all seven: 3,988 identified nodes including Art 1 GG, § 42 SGB I, § 41a SGB II, § 37 SGB X, § 86b SGG, § 41 SGB XII and § 1821 BGB. CI replay runs the actual importer against these originals without a live network dependency. This second CI passed (see result below); synthetic sources are isolated from actual source lookup.

## NeuRIS – observed API mismatch and adaptation

1. Two documented example XML endpoints returned `HTTP Error 404: Not Found` → `BS-M025-T163-V003-E014`.
2. Queried the actual API result metadata and used the returned `contentUrl`. The real decision path includes document number twice, rather than only once. The real German statute XML has namespace `http://rechtsinformationen.bund.de/schema/norm/0.1`; the initial parser rejected it with `BS-M025-T163-V009-E008: Expected a LegalDocML akomaNtoso root in the official namespace`.
3. Adapted explicit case URL allowlist and German source-specific namespace, kept XML protections. Retest against actual live endpoints (parse-only) successful:
   - [Court decision](https://testphase.rechtsinformationen.bund.de/v1/rechtsprechung/KORE313282026/KORE313282026.xml): document number KORE313282026, ECLI from metadata ECLI:DE:BGH:2026:171226UIZR5.26.0, 130 identified nodes, XML SHA-256 `e3d54150b3924c0036c80aada227568422470dbe51237d30a2360e584ce9e753`.
   - [LegalDocML.de norm](https://testphase.rechtsinformationen.bund.de/v1/legislation/eli/bund/bgbl-1/2026/409-6/2026-12-21/1/deu/2026-12-22/regelungstext-1.xml): 19 identified nodes, XML SHA-256 `43f1f8ed173da1dbdbaad078c450cebb3e9cc0fb6cd845494abab525b9ada383`.
   - No real NeuRIS database writing or republication authorized here; the sources remain disabled, until reuse/format review completes. Local parser regression suite passed again. These examples verify real formats, not automated interpretation or complete court coverage.


## GitHub CI #117 — vollständig bestanden / passed

[Run 52143887366](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52143887366), commit `44ac309996ebe95cec523bbfa82d56ba4f8ebe30`. Existing SQL migration and regression tests, 025, parser and original-source replay completed successfully. All seven original ZIPs imported into the isolated MySQL 8.4 database, each with `new XML version sealed`. 3,988 authentic portal-source norm/structure records; all source hashes agree.

- Art. 1 GG, § 42 SGB I, § 41a SGB II, § 37 SGB X, § 86b SGG, § 41 SGB XII and § 1821 BGB were matched to their sealed versions. The four emergency-draft references resolved exclusively to actual GiI snapshots, never the synthetic test source.
- Emergency preview automatic draft generated with priority urgent, authority review required, no submission and no finding of entitlement.
- Expected negative errors from run #116 were reproducibly rejected; additionally the source-specific namespace and invalid mismatching case-law file URL are tested. Full actual logs (including expected negative errors) in the run and its [legal-xml-diagnostics artifact](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52143887366/artifacts/17989961167).
- Final MySQL deep integrity: `PASS\t170\t1819\t0` (0 errors). No production data. Live network probe intentionally skipped for push; historical initial failures remain above, offline replay now successful. GitHub repeated the Node.js 20 deprecation warning for checkout@v4 and upload-artifact@v4; no product failure.

**Result:** DB-10 legal-source SQL/XML technical baseline is tested. Subject-matter review, law coverage, legal version validity, real inbox-to-workflow automation, further sources and permissions are still open; DB-11 remains open. No source marked as automatically applicable.

## Hauptzweig-Kontrolllauf / Main-branch retest #119 (27.12.2026)

- 18:26:01 MEZ (17:26:01 UTC): Merge `6c612eb20009f45444151301251211d37e03caf9`, vorherige Migrationen 001–024 bytegleich.
- [CI #119](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52144855603) startete 18:26:04 MEZ; GitHub-Status `completed/success`, letzte Aktualisierung 18:29:20 MEZ. Original-Joblog `161241968282` geprüft.
- 18:29:14 MEZ: sieben echte unveränderte Rechtsoriginalarchive erneut erfolgreich in MySQL importiert; 3.988 Norm-/Gliederungsdatensätze, vier echte Normreferenzen zu versiegelten Datensätzen aufgelöst. Anonymisierte regelbasierte Notfallvorschau ohne Versand oder Anspruchsfeststellung.
- 18:29:16 MEZ: abschließender tiefgehender Selbsttest `PASS 170 1819 0`. Frühere Negativtests weiterhin dokumentiert. Live-Quellenprobe in diesem Push-Lauf absichtlich übersprungen; automatische Online-Synchronisation nicht nachgewiesen.
- [CI #118](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52144808559) ebenfalls erfolgreich, letzte Aktualisierung 18:30:27 MEZ.

English: Main merge, successful CI with original archive replay and final deep integrity check verified at the listed CET times; live probe intentionally skipped. Not a production or legal applicability acceptance. [Development history](../docs/ENTWICKLUNGSHISTORIE.md).
