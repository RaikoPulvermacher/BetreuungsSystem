# Test- und Fehlerhistorie / Test and failure history

**Historischer Zwischenstand vor PR #5 / Historical snapshot before PR #5 (31.12.2026):** [Projektstatus](PROJEKTSTATUS.md) · [Sicherheitslabor](SICHERHEITSLABOR_20261231.md) · [Parallele Anwendungsentwicklung](ANWENDUNGSMODULE_20261231.md). Phase 2B bleibt offen; PR #2/#3/#4 ungemergte Entwürfe. 29/29 Offline-Labortests lokal und in CI bestanden, keine produktive Sicherheitsabnahme. Frühere Zahlen/Datumsstände unten sind historische Nachweise. / Phase 2B pending; unmerged draft PRs #2/#3/#4. Offline lab tests passed, not production security acceptance. Earlier figures below are historical.

Stand der Auswertung / Review snapshot: **23.12.2026**. Erfasster Zeitraum / Recorded period: 22.12.2026. Entwickler / Developer: Destiny Rai-Ko Pulvermacher.

**Ergänzende aktuelle Zeitübersicht / Updated timestamped index (27.12.2026, 18:30:27 MEZ):** [Entwicklungschronik](ENTWICKLUNGSHISTORIE.md) – alle 119 Run-IDs mit Zeit der Erstellung, Start des letzten Versuchs, letzter Aktualisierung, Ergebnis und Nachweis. 106 erfolgreich, 13 fehlgeschlagen (letzter Versuch); historische Auswertung unten unverändert erhalten. / 119 unique run IDs, 106 successful and 13 failed latest attempts. Historical snapshot preserved below.

## Gesamtübersicht / Overview

| Kennzahl / Metric | Anzahl / Count |
| --- | ---: |
| GitHub Actions Workflow-Ausführungen / Workflow runs | 103 |
| Erfolgreiche Ausführungen / Successful runs | 93 |
| Fehlgeschlagene Ausführungen / Failed runs | 10 |
| Fehlgeschlagene Migrationsschritte / Failed migration steps in failed runs | 10 |
| Übersprungene Konsistenztest-Schritte / Skipped consistency test steps in failed runs | 10 |

**DE:** Diese Zahlen sind eine historische Momentaufnahme der 103 vom GitHub-API zurückgegebenen Workflow-Ausführungen. Ein Workflow-Erfolg ist nicht mit einem einzelnen Testfall gleichzusetzen. Der Umfang entwickelte sich über die Migrationen hinweg. In allen zehn fehlgeschlagenen Läufen scheiterte die Migration; der nachgelagerte Konsistenztest wurde nicht ausgeführt. Die letzte geprüfte erfolgreiche Ausführung ist [#103](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574) (22.12.2026, 18:25–18:26 Uhr MEZ; Commit [`43afa725`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/43afa7259041880f13a0aa12644e693d2877c4cc)). Sie umfasst Migrationen 001–014 und 12 Testgruppen. Die drei nachfolgenden Commits bis zum geprüften Ausgangsstand `c6243c85` änderten ausschließlich Dokumentation. Bei dieser historischen Auswertung wurde kein neuer MySQL-Test gestartet.

**EN:** These counts are a historical snapshot of 103 workflow runs returned by the GitHub API. A successful workflow is not an individual test case; scope evolved across migrations. In all ten failed runs, migration failed and the subsequent consistency tests were skipped. The latest reviewed successful run is [#103](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574) (22 Dec 2026, 17:25–17:26 UTC; commit [`43afa725`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/43afa7259041880f13a0aa12644e693d2877c4cc)), covering migrations 001–014 and 12 test groups. The three subsequent commits up to reviewed baseline `c6243c85` changed documentation only. No new MySQL run was launched for this historical review.

## Einzelne Fehlschläge / Individual failures

Datum aller Läufe / Date of all runs: 22.12.2026. Zeiten in UTC (MEZ = UTC+1). / Times in UTC (CET = UTC+1).

| Workflow-Lauf / Run | UTC | Commit | Fehlergruppe / Incident | Migration | Konsistenztest / Consistency test |
| --- | --- | --- | --- | --- | --- |
| [#36](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51061103535) | 12:46:41 | [`22499357`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/22499357a66ec471c87ec1171014a9ea5c85bf71) | CI-001 | failure | skipped |
| [#37](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51061321877) | 12:47:47 | [`d33f0b75`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/d33f0b75415dc7dc6f97723c676df4f5995c5e8d) | CI-001 | failure | skipped |
| [#62](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066089714) | 13:11:42 | [`55c1e78c`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/55c1e78c4f9d0617e5b603bd1a4219357b9de273) | CI-002 | failure | skipped |
| [#63](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066118943) | 13:11:51 | [`5da3d3e6`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/5da3d3e603e70d671b5d0d6b62b2ef0be10f5654) | CI-002 | failure | skipped |
| [#64](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066284312) | 13:12:39 | [`8f099308`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/8f0993089285e1381aee0ef525dbc41a8b56169e) | CI-002 | failure | skipped |
| [#74](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51069726037) | 13:29:22 | [`c36d2b53`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/c36d2b5353cf8e0b7c37b258dba395ab62a439c0) | CI-003 | failure | skipped |
| [#75](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51069765524) | 13:29:34 | [`8b7352e2`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/8b7352e29de67e823010bfba9d995351ad9fa0e0) | CI-003 | failure | skipped |
| [#76](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070055781) | 13:30:55 | [`e5948e3f`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/e5948e3f338ce798832ba3714cf5988d72a61d5d) | CI-003 | failure | skipped |
| [#77](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070067949) | 13:30:58 | [`ad6c9950`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/ad6c99509001adbb7fa4b0b215f27e4c110a5292) | CI-003 | failure | skipped |
| [#78](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070080463) | 13:31:01 | [`fadc6b29`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/fadc6b294a3123fd18d445eb853271e52e968c28) | CI-003 | failure | skipped |

## CI-001 – PDF-Formularvalidierung / PDF form validation (Migration 007)

- **Befund / Finding:** [#36](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51061103535), [#37](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51061321877): Migration fehlgeschlagen, Tests übersprungen. / Migration failed; tests skipped.
- **Technische Ursache / Technical cause:** Im Trigger zur Prüfung von Formularfeldern in `database/migrations/007_official_pdf_forms.sql` war das JSON_TABLE-Pfadliteral nach `PATH '` beschädigt. Der Diff zeigt, dass nach dem geöffneten Literal ein zusätzlicher Block mit nachfolgenden Triggerdefinitionen und DELIMITER eingefügt war. Dadurch war die SQL-Anweisung nicht mehr gültig. / The JSON_TABLE path literal in the form-field validation trigger was corrupted: a duplicated block of subsequent trigger definitions and DELIMITER appeared after the opening literal, breaking the SQL statement.
- **Korrektur / Correction:** Commit [`21793ab3`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/21793ab3ba66563ecb09ce4c352b1d124ae0466c) entfernte den versehentlich eingeschobenen Block und stellte das vollständige Literal `PATH '$' ERROR ON ERROR` wieder her. / Removed the inserted block and restored the complete path literal.
- **Nachtest / Retest:** [#38](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51061403900) – Migration und Konsistenztest-Schritt erfolgreich. / Migration and consistency test step succeeded.

## CI-002 – Datumsvalidierung wiederverwendbarer Fakten / Date validation for reusable facts (Migration 010)

- **Befund / Finding:** [#62](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066089714), [#63](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066118943), [#64](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066284312): Migration fehlgeschlagen, Tests übersprungen. / Migration failed; tests skipped.
- **Technische Ursache / Technical cause:** In `database/migrations/010_reusable_client_facts.sql` war der reguläre Ausdruck der Datumsprüfung in `append_client_fact` vor dem Ende des Literals abgeschnitten. Ein Teil der Prozedur stand zusätzlich hinter dem abschließenden DELIMITER. Damit war die SQL-Prozedur syntaktisch beschädigt. / The date-validation regular expression in the append procedure was truncated before the end of the literal, and a duplicate procedure segment appeared after the closing delimiter, corrupting SQL syntax.
- **Korrektur / Correction:** Commit [`dd6895a2`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/dd6895a25b67c10177ccbc04ccaf4a759bb499ed) stellte den vollständigen Ausdruck `^[0-9]{4}-[0-9]{2}-[0-9]{2}$` und die Datumsumwandlungs-/Rückvergleichsprüfung wieder her und entfernte den duplizierten SQL-Abschnitt. / Restored the complete regex and date conversion/round-trip validation and removed the duplicate SQL.
- **Nachtest / Retest:** [#65](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066365735) – Migration und Konsistenztest-Schritt erfolgreich. / Migration and consistency test step succeeded.

**Gemeinsame tieferliegende Ursache CI-001/002 / Shared deeper cause:** Beide Diffs zeigen eine auffällige Beschädigung an einem Dollarzeichen direkt vor einem einfachen Anführungszeichen. Dies ist mit einer fehlerhaften Textsubstitution bei der Bearbeitung vereinbar (beispielsweise Sonderbehandlung von Dollarzeichen in Ersetzungsstrings). Der konkrete Entstehungsvorgang, das verwendete Bearbeitungswerkzeug und dessen Verantwortlichkeit sind anhand der verfügbaren Git-Daten nicht nachgewiesen. / Both diffs show corruption at a dollar sign immediately followed by a single quote. This is consistent with faulty text substitution during editing (for example, special treatment of dollar signs in replacement strings). The exact editing operation, tool and responsibility are not proven by the available Git evidence.

## CI-003 – Gerichtliche Neuaufnahme / Guardianship intake (Migration 012)

- **Befund / Finding:** [#74](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51069726037), [#75](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51069765524), [#76](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070055781), [#77](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070067949), [#78](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070080463): Migration fehlgeschlagen, Tests übersprungen. / Migration failed; tests skipped.
- **Technische Ursache / Technical cause:** Die Spalte `sensitive` in `intake_question_catalog` kollidierte nach dem Korrektur-Commit mit einem reservierten MySQL-Schlüsselwort. Das unquotierte Bezeichnerproblem betraf sowohl Tabellendefinition als auch INSERT und Trigger-Abfrage. / According to the corrective commit, the column named `sensitive` collided with a reserved MySQL keyword. The unquoted identifier was used in the table definition, INSERT and trigger query.
- **Korrektur / Correction:** Commit [`c85f33c9`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/c85f33c937c54102cdf03ff949a01cfb5aa64c0d) benannte die Spalte konsistent in `health_sensitive` um; die INSERT-Spaltenliste und die Prüfung `SELECT health_sensitive INTO s` wurden angepasst. / Renamed the column consistently and updated the seed INSERT and trigger SELECT.
- **Nachtest / Retest:** [#79](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070138301) – Migration und Konsistenztest-Schritt erfolgreich. / Migration and consistency test step succeeded.

## Beleggrenzen / Evidence limitations

DE: Quelle sind GitHub-Actions-Run- und Jobmetadaten sowie die historischen SQL-Diffs der drei Korrektur-Commits. Die konkreten beschädigten Codezeilen sind dort sichtbar; vollständige ursprüngliche CI-Konsolenlogs waren bei der ersten Auswertung noch nicht abrufbar. Die nachträgliche Auswertung unten ergänzt nun die belegten Fehlernummern. Die Gruppierung beruht auf Fehlerphase, zeitlicher Abfolge und Korrektur-Diffs. Alle drei Gruppen sind im historischen CI-Nachtest behoben, nicht als produktiv sicher abgenommen. Die Fehler betreffen die eigenständige SQL-Entwicklung, nicht die separat unter [Bestandsanalyse](BESTANDSANALYSE.md) dokumentierten Befunde B-001–B-003 des Vorgängerprogramms. Eine API-Fehlermeldung außerhalb dieser Workflow-Historie wäre separat zu erfassen.

EN: Evidence consists of GitHub Actions run/job metadata and historical SQL diffs from the three corrective commits. The damaged code is visible. Complete historical console logs were not available during the initial review. The follow-up below adds the verified error codes. Grouping is based on failure stage, sequence and corrective diffs. The three groups were corrected in historical CI retests; this is not production security acceptance. They concern the independent SQL development, not predecessor findings B-001–B-003 in the separate [analysis](BESTANDSANALYSE.md). API failures outside this workflow history must be recorded separately.

## Nachprüfung am 23.12.2026 / Repeat verification on 23 Dec 2026

**Erneuter vollständiger Test – 23.12.2026, 12:07–12:08 MEZ:** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) erfolgreich, MySQL 8.4.13, 14/14 Migrationen und 12/12 Testgruppen bestanden (Original-Joblog geprüft). Der getestete SQL-/Teststand ist identisch mit dem aktuellen Hauptzweig; seit dem geprüften Commit `43afa725` wurden nur Dokumentationsdateien geändert. Alle zehn historischen Fehlermeldungen sind nun direkt aus den Logs bestätigt: MySQL 1064 (42000). Keine neue SQL-Korrektur nötig; die drei bereits vorgenommenen Korrekturen und ihre Vorher-/Nachher-Details sind in der Testhistorie dokumentiert. Keine Aussage über noch nicht implementierte Funktionen oder vollständige Produktionssicherheit.

**Full repeat test – 23 Dec 2026, 11:07–11:08 UTC:** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) succeeded, MySQL 8.4.13, 14/14 migrations and 12/12 test groups passed (original job log reviewed). The tested SQL/test code is identical to the current main branch; only documentation changed since tested commit `43afa725`. All ten historical error messages are now confirmed directly from logs: MySQL 1064 (42000). No new SQL fix was needed; the three earlier fixes and their before/after details are documented in the test history. No claim about unimplemented features or complete production security.

**Originalprotokolle / Original logs:** Nach der ersten historischen Auswertung wurden alle zehn Original-Joblogs über den GitHub-Joblog-Endpunkt abgerufen. Sie enthalten übereinstimmend `ERROR 1064 (42000)` (SQL-Syntaxfehler), der Migrationsprozess endet mit Exit-Code 1. / After the initial historical review, all ten original job logs were retrieved through the GitHub job-log endpoint. Each contains MySQL error 1064 (42000), a syntax error; the migration process exited with code 1.

| Fehlergruppe / Incident | Gemeldete SQL-Zeile / Reported SQL line | Log-Kontext / Log context |
| --- | ---: | --- |
| CI-001 (007) | 186 | `45000` / `FORM_NOT_APPROVED` |
| CI-002 (010) | 143 | `45000` / `FACT_INVALID_DATE` |
| CI-003 (012) | 6 | `sensitive BOOLEAN NOT NULL DEFAULT TRUE` |

Die gemeldete Syntaxfehlerposition ist nicht notwendigerweise der Ursprung der beschädigten Anweisung. / The reported syntax-error position is not necessarily the origin of the corrupted statement.

### Konkrete Codeänderungen (historisch) / Exact historical code changes

| Migration | Vorher / Before | Nachher / After |
| --- | --- | --- |
| 007 – `form_fill`-Validierung / validation | JSON_TABLE-Pfadliteral geöffnet, nachfolgende Triggerdefinitionen versehentlich darin eingefügt / opened path literal with subsequent trigger code inserted | `PATH '$' ERROR ON ERROR`; duplizierter Block entfernt / duplicated block removed |
| 010 – `append_client_fact` | Datums-Regex nach `[0-9]{2}` verstümmelt; zusätzlicher SQL-Abschnitt nach DELIMITER / truncated regex and additional SQL after delimiter | `^[0-9]{4}-[0-9]{2}-[0-9]{2}$` wieder vollständig, Datumsumwandlungs-Rückvergleich wiederhergestellt, Duplikat entfernt / full regex and date round-trip restored, duplicate removed |
| 012 – `intake_question_catalog` | Unquotierte Spalte `sensitive` in Tabellendefinition, INSERT und Trigger-SELECT / unquoted identifier in all three statements | In allen drei Stellen durch `health_sensitive` ersetzt / consistently replaced in all three locations |

Diese Änderungen wurden bereits am 22.12. in den oben verlinkten Korrektur-Commits durchgeführt. Am 23.12. wurden die korrigierten SQL-Dateien lediglich erneut geprüft; kein SQL-Code, keine Testdateien, keine Datenbankstruktur geändert und keine Migration 015 angelegt. Diese Dokumentation ergänzt die Originalfehlercodes, Vorher-/Nachher-Beschreibung und den neuen Testbeleg. / These changes were already made on 22 Dec in the corrective commits linked above. On 23 Dec, the corrected SQL files were rechecked; no SQL, test file or database structure changed and migration 015 was not created. This documentation adds original error codes, before/after descriptions and new test evidence.

### Wiederholungstest – Testgruppen / Repeat test – test groups

| Testprogramm / Test program | Ergebnis / Result |
| --- | --- |
| `test_history.py` | PASS |
| `test_finance.py` | PASS |
| `test_contacts_regions.py` | PASS |
| `test_institutions.py` | PASS |
| `test_guardianship_modules.py` | PASS |
| `test_pdf_forms.py` | PASS |
| `test_administration_tax.py` | PASS |
| `test_ba_manifest.py` | PASS |
| `test_reusable_facts.py` | PASS |
| `test_profile_intake.py` | PASS |
| `test_privacy_transfer.py` | PASS |
| `test_qr_references.py` | PASS |

**Zählweise / Counting:** Versuch 2 ist ein zusätzlicher Testversuch desselben Workflow-Laufs #103, kein neuer Workflow mit neuer Run-Nummer. Die vorherige Bilanz von 103 Runs (93 success, 10 failure) bleibt daher als historische Momentaufnahme erhalten. / Attempt 2 is an additional attempt of workflow run #103, not a new numbered run. The earlier 103-run inventory remains a historical snapshot.


## Verbindlicher Ablauf für neue Fehlschläge / Mandatory future failure workflow

1. Fehlschlag dokumentieren: ID, Datum, Commit, Testumgebung, Testumfang, fehlerhafter Schritt, Ergebnis (failure/skipped/cancelled), reproduzierbare Fehlermeldung ohne sensible Daten. / Record ID, date, commit, test environment, scope, failing step, outcome and reproducible sanitized error.
2. Symptom, nachgewiesene technische Ursache und vermutete tieferliegende Ursache ausdrücklich unterscheiden. / Distinguish symptom, verified technical cause and hypothesized deeper cause.
3. Korrektur-Commit, betroffene Dateien und Präventionsmaßnahme nachvollziehbar verlinken; keine negativen Resultate löschen. / Link fix commit, affected files and preventive measures; preserve negative results.
4. Bei SQL-Änderungen vollständigen Migrationslauf auf leerer fiktiver Testdatenbank und relevante Regressionstests durchführen. Bei produktionsnahen Migrationen zusätzlich Upgrade-/Rollback-/Wiederherstellungsweg gesondert prüfen. / Rerun all migrations on an empty fictional test database and relevant regression tests; separately verify upgrade/rollback/recovery before production-like deployment.
5. Status nur bei dokumentiertem Nachtest auf behoben setzen; übersprungene Tests gelten nie als bestanden. / Mark corrected only after evidenced retest; skipped tests never count as passed.
6. Bei SQL-Textbearbeitung insbesondere Dollarzeichen, Anführungszeichen, reguläre Ausdrücke, DELIMITER, reservierte Schlüsselwörter und unbeabsichtigte Duplikate im Diff prüfen. / Review dollar signs, quotes, regexes, delimiters, reserved keywords and unintended duplication in SQL diffs.
7. Testhistorie, Projektstatus, Roadmap sowie deutsche und englische Dokumentation im selben Arbeitspaket aktualisieren. / Maintain history, status, roadmap and both language documents in the same work package.

Ausschließlich fiktive Testdaten; keine echten personenbezogenen Daten oder Zugangsdaten veröffentlichen. / Fictional test data only; never publish real personal data or credentials.

## CI-004 – Russischer Sprachpilot / Russian locale pilot (23.12.2026)

- [CI #104](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318289716) (f205608e): 15 Migrationen erfolgreich und DE/EN bytegleich, alle 12 bisherigen Testgruppen bestanden; neuer Sprachtest gescheitert. / 15 migrations passed, DE/EN byte-identical, all 12 prior test groups passed; new locale test failed.
- Originalfehler / Original error: MySQL 1136 (21S01), column count does not match value count at line 5 in the fictional fixture INSERT. Der Fall-Datensatz enthielt vier Werte für fünf Spalten; die Personenkennung fehlte. / Fictional case fixture supplied four values for five columns; client ID was missing.
- Änderung / Fix: [2dac10af](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/2dac10af9c0913d9b084804eda61a231a855ee0a) ergänzt `client_id` und explizite Spaltenliste im INSERT in `tests/mysql/test_locales.py`. Keine Änderung an 015 erforderlich. / Added client ID and explicit column list to test fixture; no change to migration 015 required.
- Nachtest / Retest: [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856) erfolgreich / passed – 15 Migrationen, 13 Testgruppen; Russisch, Fallback und dynamisches Bulgarisch ohne DDL geprüft / Russian, fallback, dynamic Bulgarian without DDL verified.
- Historische Bilanz erweitert / Expanded historical count: bis einschließlich #105 / through #105: 105 nummerierte Runs, 94 erfolgreich, 11 fehlgeschlagen (zusätzlicher Fehler im Testdatensatz, nicht in der Migration). / 105 numbered runs, 94 successful, 11 failed (additional fixture failure, not migration).

**Hauptzweig / Main branch (23.12.2026):** [CI #106 – main](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220/job/158537268412) – 15/15 Migrationen / migrations, 13/13 Testgruppen / test groups bestanden / passed; DE/EN bytegleich / byte-identical; Russisch und temporärer Bulgarisch-Test erfolgreich / Russian and temporary Bulgarian test passed.

Aktualisierte historische Bilanz bis #106 / Updated historical count through #106: 106 numbered runs, 95 successful, 11 failed; earlier failed runs retained. / 106 nummerierte Läufe, 95 erfolgreich, 11 fehlgeschlagen; frühere Fehlschläge bleiben erhalten.


## EXT-001 – Externe KI-Codeprüfung: DeepSeek (23.12.2026) / External AI static review: DeepSeek (23 Dec 2026)

Quelle / Source: von Destiny Rai-Ko Pulvermacher übermittelter Bericht; ursprüngliche Absenderangabe im übermittelten Text nach ihrer Klarstellung auf DeepSeek korrigiert / Report supplied by Destiny Rai-Ko Pulvermacher; original sender label in the supplied text corrected to DeepSeek following her clarification. Methode / Method: statische Prüfung von Migration 015, `tests/mysql/test_locales.py` und CI-Dokumentation. Keine eigene MySQL-Ausführung, keine Repo-Änderung durch DeepSeek. / Static review of migration, tests and CI documentation; no independent MySQL execution or repository modification by DeepSeek.

**Urteil / Verdict:** Der Mechanismus für dynamische zusätzliche Sprachen mittels Katalog, Fremdschlüsseln, Fallback-View und INSERT ist tragfähig. Dauerhafte paketbasierte Installation, Upgrade, Deinstallation und UI sind noch nicht nachgewiesen. / The registry/FK/fallback/INSERT mechanism is sound; persistent package installation, upgrades, uninstallation and UI remain unproven.

| Befund / Finding | Evidenz / Evidence |
| --- | --- |
| ENUM durch Katalog und FK ersetzt / ENUM replaced by catalog and FKs | Statischer Code / Static code |
| 35 RU-Begriffe, gleiche Fall-/Personen-ID und Statuscode DE/EN/RU; kyrillischer Roundtrip / 35 RU labels, same case/client ID and status, Cyrillic roundtrip | Testcode und bisheriger CI-Nachweis / Test code and prior CI evidence |
| Bulgarisch per INSERT und Fallback, ROLLBACK / Bulgarian INSERT and fallback, rolled back | Mechanismus geprüft, keine Dauerinstallation / Mechanism tested, no persistent install |
| Nicht registrierte Sprachen abgelehnt / Unregistered locales rejected | Erwartete FK-Negativtests, kein Defekt / Expected FK negative tests, not defects |
| Upgrade-Pfad und Paketbetrieb / Upgrade and package lifecycle | Nicht ausgeführt / Not executed |
| UI/RTL | Nicht implementiert oder geprüft / Not implemented or tested |

**Abgleich durch ChatGPT / ChatGPT cross-check:** Migration 015 und Testcode auf main gelesen; GitHub-API für [CI #106](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220) erneut abgefragt: completed/success, Head `3b845c3e5030d70f8b0079dfbc73724d2e76d011`; Job-Schritte Migrationen und Konsistenztests jeweils success. Keine neue MySQL-Ausführung durch diese Dokumentationsänderung. / Read migration and test source on main; queried GitHub API again: run completed successfully, migration and consistency steps succeeded. No new MySQL execution in this documentation change.

**Historische Korrektur / Historical clarification:** DeepSeek sah keinen echten Defekt in der sichtbaren Testlogik. Der bereits protokollierte echte Fehlschlag CI #104 (fehlende client_id im Testdatensatz; MySQL 1136) bleibt bestehen und wurde durch #105/#106 nach Korrektur nachgetestet. Erwartete FK-Ablehnungen sind davon getrennt. / DeepSeek saw no defect in the visible corrected test logic; earlier recorded CI #104 fixture failure remains and was retested successfully in #105/#106. Expected FK denials are separate.

**Offene Risiken / Pending risks:** Fehlendes DE-Basislabel lässt einen Schlüssel in der View vollständig verschwinden; CROSS JOIN wächst mit Basislabelzahl × Locales; RTL und Fachübersetzungen offen; Paket-/Schemadrift, persistente Installation und FK-Löschsperren bei Nutzern *und Labels* prüfen; Governance und Contract-Tests fehlen. / Missing DE base label hides key from view; cross join grows with base labels × locales; RTL and domain translation pending; review package/schema drift, persistent installation and FK deletion constraints from both users and labels; package governance/contract tests pending.

DeepSeek empfiehlt Manifest, Vollständigkeits-/Fallback-Quote, RTL-Metadaten, persistente Installations-/Update-/Deinstallationstests, Contract-CI, Messung vor Performanceoptimierung, fachliche Übersetzungsprüfung und Dokumentation von Fehlermodi. Diese Punkte sind in [F17-LP](ROADMAP.md) eingeordnet. / DeepSeek recommends manifest, completeness/fallback metrics, direction metadata, persistent lifecycle tests, contract CI, measurement before optimization, domain translation review and failure-mode documentation; tracked under F17-LP.

**Evidenzgrenze / Evidence boundary:** Externe KI-Codeprüfung, kein unabhängiger Laufzeit-Test oder Sicherheitsnachweis; keine neue Testgruppe und keine Änderung der bisherigen CI-Bilanz. / External AI static review, not independent runtime testing or security certification; no additional test group or revised CI count.


## Betreuungspraxis – Integration 016–023 (26.12.2026)

- [CI #110](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004006837) (20:27 UTC / 21:27 MEZ, Commit `67346778008598b0ec97de3a6ed2ad994b75e2d5`): alle 23 Migrationen angewendet, 13 bisherige Testgruppen bestanden. Neue Testgruppe bis einschließlich Bürofinanzen erfolgreich. Abbruch beim privaten Entwurfslesetest: `UnicodeDecodeError: 'utf-8' codec can't decode byte 0xa9 in position 59: invalid start byte`, da der binäre SHA-256-Hash direkt in der textuellen Ausgabe zurückgegeben wurde. Kein Migrations-/DDL-Fehler.
- Korrektur 022: `HEX(v.content_hash) AS content_hash_hex` statt binärer Ausgabe; Test prüft den vollständigen Hex-SHA-256. Speicherformat weiterhin unverändert BINARY(32). Die bisherigen Migrationen 001–015 bleiben unverändert.
- [CI #111 – SQL 016–023](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004298763) (20:29–20:30 UTC / 21:29–21:30 MEZ, Commit `97739d6b5bf5e7e689717c6fc4be6a7fcf0b5a01`): vollständiger Nachtest erfolgreich, MySQL 8.4.13; 23/23 Migrationen, 14/14 Testgruppen, 155 Basistabellen geprüft. Originale DE/EN-Labels bytegleich und vor Migration 016 eingefügte fiktive Bestandsdaten nach 023 erhalten. Die acht neuen Szenariobereiche decken Maßnahmen, historische Referenzen, Eingänge/Aufgaben, Zeitachsen, Klientenrechnungslegung, getrennte Bürovergütung inklusive Korrektur, private Freigaben/Widerruf und Regelpakete ab. Keine produktiven Daten verwendet.

English: #110 applied all migrations and passed the previous 13 groups, but the new private-draft read emitted raw binary SHA-256 to a UTF-8 test process. Migration 022 now returns a hexadecimal digest; test #111 passed every migration and group, including the upgrade sentinel and 155 base-table assertion. This is SQL integration evidence, not full production approval.


## Selbstprüfung und Feldcodes – Integration 024 (26.12.2026)

- [CI #113](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52005990183) (21:43–21:44 MEZ): Migrationen 001–023 und alle 14 bisherigen Testgruppen erfolgreich, 024 DDL angewendet. Fehler in neuer Selbstprüfroutine: MySQL 1137 (`Can't reopen table 'bs_integrity_findings'`). MySQL erlaubt hier keine doppelte Referenz auf dieselbe temporäre Tabelle in einer Abfrage. / Previous migrations and tests passed; the new diagnostic check failed on two references to one temporary table.
- Korrektur / Fix: Ergebnissumme mit nur einer Referenz auf die temporäre Tabelle berechnen; zusätzliche vollständige CHECK-Vorabprüfung und Operator-CLI. / Single reference for the summary, complete CHECK preflight and operator CLI.
- [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651) (21:46–21:48 MEZ, Commit `ce837f1608307ab158c360346f5d84192d4a91ab`): **successful**. 24 Migrationen, 15 Testgruppen, 160 Tabellen, 1.746 Feldcodes. Originallog bestätigt: tiefer Fremdschlüsselscan, Feldcodes und Vorabfehler, Session-Guards, native Fehlerzuordnung sowie absichtlich erzeugte und wieder behobene Schemaabweichung. Abschließender Status `PASS 160 1746 0`. Ausschließlich fiktive Daten; kein produktiver Rollout. / All tests passed, including deliberate schema drift and recovery; synthetic data only.

## Kontrolllauf nach Merge / Main-branch retest – 27.12.2026

- 18:26:01 MEZ: Merge der Rechtsdatenmigration 025 in `main` (`6c612eb20009f45444151301251211d37e03caf9`).
- [CI #119](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52144855603) 18:26:04–18:29:20 MEZ (GitHub-Workflow-Metadaten); **18:29:16 MEZ** tatsächliche abschließende Ausgabe `PASS 170 1819 0`. Alle erforderlichen Stufen einschließlich Originaldaten-Replay erfolgreich; Live-Netzwerkprobe absichtlich übersprungen (nicht als bestanden gewertet). / Main original source replay and all required stages passed; live network probe skipped.
- [CI #118](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52144808559) 18:25:40–18:30:27 MEZ ebenfalls erfolgreich (letzte Aktualisierung). / Also successful.
- Einzelheiten, erwartete Negativfehler und frühere Quellenfehlschläge: [LEGAL_XML_TESTLOG.md](../database/LEGAL_XML_TESTLOG.md). Vollständige zeitliche Zuordnung: [ENTWICKLUNGSHISTORIE.md](ENTWICKLUNGSHISTORIE.md).

## Dokumentations- und Leistungstests / Documentation and performance tests (27.12.2026)

- 19:43:21 MEZ: neun Dokumentationsdateien samt Rollen und Chronik in main aktualisiert. [Commit 26b09e91](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/26b09e916cdf6d4b4f48f0785ed1ad2562c472da). [CI #120](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52154331692) 19:43:28–19:46:49 MEZ, success.
- 27.12.2026, 20:21:57–20:23:29 MEZ: [Trigger-Leistungstest #1](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52159025369) auf separatem Benchmark-Zweig, success. 829 Trigger gegen 0, gleiche native Constraints, sieben Messrunden; absichtliche Sicherheitsablehnungen und tatsächliche Laufzeitdaten dokumentiert in [TRIGGER_BENCHMARK.md](TRIGGER_BENCHMARK.md). 20:23:26 MEZ Abschluss `PASS 170 1819 0` für geschütztes Schema. Keine produktive Änderung oder äquivalente alternative Sicherheitsarchitektur gemessen.

## 31.12.2026 – Arena.ai Gegenprüfung / counter-review (REV-20261231)

Vorher / before: 10 vorbereitete Tests auf dem unveränderten Ausgangscode: 3 PASS, 2 FAIL, 5 ERROR (einschließlich fehlender neuer Methoden). Konkrete Reproduktion: `check` und `candidate` IndexError, Notfall-Priorität normal trotz gemeldeter Versorgungslücke. / Baseline failures reproduced: check/candidate IndexError; emergency priority normal despite declared need. Nachher / after: **11/11** neue Regressionstests und **5/5** bestehende XML-Tests bestanden. Python 3.12.16, pypdf 6.21.4; synthetische PDF-Dokumente; Python-Kompilierung und YAML-Parse erfolgreich. Kein lokaler MySQL-Server. 027-Integrationstest zur CI hinzugefügt, Ergebnis ausstehend. / No local MySQL server; 027 test added to CI, result pending. [Details](REVIEW_ARENA_20261231.md).

## CI-Nachtrag / CI follow-up – 31.12.2026

**Workflow #123: SUCCESS** — [Run 52914130139](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52914130139) · [Original-Joblog 163818380594](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52914130139/job/163818380594) · getesteter Commit / tested commit [c34b71e](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/c34b71e484c53a75382e46a73b9edbd52314e560). MySQL 8.4.13; pypdf 6.21.4 in CI installiert / installed in CI. Zeiten / timestamps: Europe/Berlin (MEZ/CET, UTC+01:00).

| Zeit / Time MEZ | Nachweis / Evidence | Ergebnis / Result |
| --- | --- | --- |
| 07:13:54 | 11 Review-Regressionstests / review regressions | PASS |
| 07:14:00–07:14:56 | SQL 001–024, Konsistenz und Diagnostik / consistency and diagnostics; 5 XML-Tests | PASS |
| 07:16:18 | Migration 025 und MySQL-Rechtsdaten-Tests / legal foundation | PASS |
| 07:17:46 | Archivierte amtliche Originalquellen / archived originals replay | PASS |
| 07:18:16 | Migration 026 und Signaturtests / signature tests | PASS |
| 07:18:37 | REV-20261231-003: INSERT akzeptiert; UPDATE/DELETE abgelehnt; ursprünglicher Datensatz und registriertes Schema intakt / insert accepted; update/delete rejected; old record and registered schema intact | PASS |
| 07:18:41 | Abschließende Tiefenprüfung / final deep check: `PASS 175 1870 0` | PASS |
| 07:18:43 | Workflow beendet / job completed | SUCCESS |

Der Live-Netzwerkprobe-Schritt wurde planmäßig übersprungen (nur bei workflow_dispatch); keine neue Browser- oder Produktivabnahme. / Live-network probe was intentionally skipped (workflow_dispatch only); no new browser or production acceptance. Die vorher dokumentierten offenen CI-Status sind historische Zwischenstände, jetzt durch diesen Nachweis ersetzt. / Prior pending CI statuses are historical intermediate states now superseded by this evidence. Historische Migrationen 001–026 und beide Baseline-Dateien wurden anhand der Git-Blob-IDs byteidentisch verifiziert; main bleibt unverändert. / Historical migrations and both baseline files verified byte-identical by Git blob IDs; main remains unchanged. Dieser Nachtrag ändert ausschließlich Dokumentation. / This follow-up changes documentation only.



## Nachtrag 31.12.2026 – Review, Quellen und Labor / Review, sources and lab

| Nachweis / Evidence | Ergebnis / Result | Grenze / Limit |
|---|---|---|
| [PR #2 CI #123](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52914130139) | success; 07:18:45 MEZ, Code `c34b71e` | getrennt; Head `a24d081` Doku |
| [PR #3 Katalog-CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52916520321) | success; 07:32:36 MEZ; 8/8 Katalogtests | keine Freigabe der Quellen |
| [PR #3 MySQL #124](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52916520154) | success; 07:35:59 MEZ | getrennt, kein Nachweis 027 |
| Arena RUN-02 | 53 PASS-Einträge, 1 NOT_RUN; 33 überschneidende Nachlauf-Einträge | Originalbericht, nicht addieren; Deep-Preflight/Legal-Snapshots offen; Last nur 4 synthetische Tabellen |
| ChatGPT Offline-Labortests | 29/29 (2,004 s), 29/29 (2,156 s) | zwei Wiederholungsläufe, nicht 58 unterschiedliche Tests |
| [PR #4 Lab-CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52937644009) | success; 10:13:46 MEZ; `e4cacba` | reine Python-Simulation; keine MySQL-/Hardwareabnahme |

[LAB-20261231-001–006 und Originalnachweise](SICHERHEITSLABOR_20261231.md). Actorbindung, Testisolierung, privilegierte DDL-Grenze und Harness-Portabilität bleiben explizit dokumentiert; keine Fehlerkorrektur durch diesen Dokumentationsnachtrag. Die 30-Tage- und 60-Minuten-QR-Verfahren sind unterschiedliche Anforderungen. Alle PRs Entwürfe; kein Merge. Englisch/English: historical evidence unchanged; completed timestamps CET from GitHub. Simulations and test counts are not production acceptance; new app prototypes require separate test IDs, real integration and negative tests.

## 31.12.2026 – EXT-20261231-002 / Zweite Arena-Tiefenprüfung

**Zweite externe Tiefenprüfung / Second external deep review (31.12.2026):** [EXT-20261231-002](ARENA_TIEFENPRUEFUNG_20261231.md). Arena current-main: 61 PASS; schema drift 58/58; core smoke 32/32; actor and privileged audit DDL findings remain open. Offline countercheck 4/4 + 9/9; archive verified. Phase 2B remains active; no production acceptance. / Phase 2B bleibt offen, keine Produktivfreigabe.

Arena cleanup 13:01:25 MEZ; eigene Offline-Nachtests 16:02:33–16:02:34 MEZ, 4/4 und 9/9 PASS. 378/378 Manifest- und 139/139 Spiegelprüfungen, 34/34 Referenzdateien exakt; früherer BLOCKED Shallow-Preflight im Arena-Nachlauf PASS. Historische und neue Läufe nicht addieren; zwei SQL-Sicherheitsbefunde offen. / Historical and new runs not added; the earlier blocked shallow preflight passed in Arena's rerun; both SQL security findings remain open. No own MySQL rerun.

**Integrations-/CI-Nachtrag 31.12.2026, 16:10:10 MEZ / Integration and CI update 16:10:10 CET:** [PR #9](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/9) · [Vormerge-CI / Pre-merge CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52987827826) · [Hauptzweig-Nachtest / Main retest](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52987944584). Vormerge-Commit `fd4168ba96e55c2fd704d448191ad72bfcb02d6f` (16:09:23 MEZ fünf Prüfgruppen PASS); Merge `22fe7a4d9fc9d3fbe766eb21037c778fe7b501bc`; Hauptzweig-Nachtest 16:10:07 MEZ fünf Prüfgruppen PASS, abgeschlossen 16:10:10 MEZ. 128/128 geschützte Git-Blobs (Migrationen, Baseline, bisheriges Labor), 139/139 Spiegel und ZIP unverändert. / Both CI runs passed all five read-only evidence groups; merged tree matches PR tree exactly, protected blobs and original archive unchanged. No new SQL, hardware or production acceptance.


## 31.12.2026 – APP-TPL-20261231 / Application template

**31.12.2026 – APP-TPL-20261231:** Ausführbare gemeinsame [Anwendungsschablone](ANWENDUNGSSCHABLONE_20261231.md): lokaler Aufruf ohne HTTP oder Loopback-HTTP; KI aus, Offline-Regeln, lokales Modell oder optional OpenAI. 12/12 neue Tests und 29/29 Original-Labortests bestanden; keine SQL-, Hardware- oder Produktivabnahme. Beide Arena-App-Archive unverändert erhalten.

**31 Dec 2026 – APP-TPL-20261231:** Executable common [application template](ANWENDUNGSSCHABLONE_20261231.md): direct local calls or loopback HTTP; AI off, offline rules, local model or optional OpenAI. 12/12 new and 29/29 original lab tests passed; no SQL, hardware or production acceptance. Both original Arena app archives preserved.

Nächster Schritt / Next step: SQL-Adapter mit Actor-Bindung und atomarer Freigabe; reale Provider und Hardware NOT_RUN. / SQL adapter with actor binding and atomic release; live providers and physical hardware NOT_RUN.


### CI-Nachtrag / CI follow-up (31.12.2026)

[Actions 53000016071](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53000016071), Commit `33c5095291c8e0b9ecd917977bdc7c6a9dedadaf`: **SUCCESS**. Job template: Abhängigkeiten installiert, 12 neue Tests, lokaler Demoaufruf und beide Archiv-SHA-256-Prüfungen erfolgreich (Schritte 4–7). 128 geschützte Git-Blobs unverändert. / Dependency setup, 12 tests, demo and both archive hash checks successful; 128 protected Git blobs unchanged. Documentation-only follow-up; no new SQL, hardware, provider or production test, draft PR #12 remains unmerged.


### 31.12.2026 – Integration in main / Main integration (APP-TPL-20261231)

[Pull Request #12](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/12) nach zwei erfolgreichen CI-Läufen zusammengeführt: [53000016071](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53000016071) und [53000125830](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53000125830). Geprüfter Head `8d8a39c08bb68a2a3d043491166e312183a3b2fe`, Merge `8eb3a3bc518f7c929218df4c5c08fb2bc9938aa5`. Git-Tree des Merge-Commits exakt identisch zum geprüften Head; 128/128 geschützte Dateien und beide Arena-ZIP-Blobs unverändert. CI-Nachweis: 12 neue Tests, lokaler Demoaufruf und Archiv-Hashprüfung erfolgreich. Kein separater Push-Testlauf auf diesem Merge-Commit beobachtet. Dieser Nachtrag ändert ausschließlich Dokumentation. SQL-Anbindung, echte Hardware und produktive Abnahme weiterhin NOT_RUN.

Merged after both successful CI runs; exact merge tree equals tested PR head, 128/128 protected files and both Arena ZIP blobs unchanged. The 12 new tests, local demo and archive hash checks passed. No separate post-merge push test observed. This follow-up changes documentation only; SQL adapter, physical hardware and production acceptance remain NOT_RUN.


## 31.12.2026 – APP-V2-20261231 / Parallel experimental integration

**31.12.2026 – APP-V2-20261231:** Phase 2B läuft; Phasen 3 und 4 sowie erste Teile von Phase 5 werden parallel experimentell umgesetzt. [Eigenständige Übergabe](UEBERGABE_20261231.md) mit Startanleitung, Schnittstellenvertrag, Modulstatus und Abnahmekriterien. Arena v2 byteidentisch archiviert; QR-Lesefreigabe, Büro-/Finanz-/Formularmetadaten in gemeinsamer Schablone integriert. 19/19 Schablonentests PASS. SQL-Spiegel bewusst nicht aktiviert; echte SQL-Atomarität, Hardware und QR-Geräteabnahme offen.

**31 Dec 2026 – APP-V2-20261231:** Phase 2B remains open; phases 3, 4 and initial parts of phase 5 proceed experimentally in parallel. [Standalone handover](UEBERGABE_20261231.md) with setup, interface contract, module status and acceptance gates. Arena v2 archive preserved byte-for-byte; QR read release, office/finance/form metadata integrated in the shared template. 19/19 template tests PASS. Unsafe SQL mirror excluded; SQL atomicity, actual hardware and QR device acceptance remain open.

APP-V2-001: revoked registration defect reproduced; no register route in shared lab. APP-V2-002: SQL failure/memory inconsistency reproduced; unsafe mirror excluded, SQL fix OPEN. APP-V2-003: one grant per request selected, replay/revocation tested. APP-V2-004: preview-only login kept out of shared service. Independent original checks 9/9 HTTP, 7/7 offline E2E + 1 NOT_RUN, 29/29 lab; integrated 19/19. Separate evidence, not summed. Historical migrations, baseline and original archives unchanged.


### 31.12.2026 – Integration und unabhängiger Nachtest / Main integration and retest

[PR #13](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/13) nach CI [53007256537](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53007256537) SUCCESS zusammengeführt. Geprüfter Head `b43636fb3a2c2ee86408b74f62dc58dc61bb3491`, Merge `8fbabc4dc33a82191f97f28585437a682a758ebb`. Main-Nachtest [53007379509](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53007379509) SUCCESS. Merge-Tree exakt identisch mit geprüftem PR-Tree. 130/130 bisher geschützte Dateien und Originalarchive unverändert; neues Arena-v2-ZIP als Git-Blob `702c5add629b2ea40def1382aec0ecaa831b1f6b` identisch mit Upload. Beide CI-Läufe: 19 Schablonentests, Demo, Archivprüfung und Original-Gegenproben erfolgreich. Dieser Nachtrag ist reine Dokumentation. Keine neue MySQL-, Hardware-, Live-KI- oder Produktivabnahme.

Merged after successful PR CI and repeated successful main push CI. Exact tested tree, 130 protected blobs unchanged, new archive byte-identical. Both runs passed template tests, demo, archive verification and original counterchecks. Documentation-only follow-up; no new SQL, hardware, live AI or production acceptance.

## 31.12.2026 – PORL 1.1 / License transition verification

| Kontrolle / Check | Ergebnis / Result |
|---|---|
| Offizieller PORL-1.1-Freigabetext aus main des PORL-Repositorys erneut gelesen und mit vorbereitetem Text verglichen / official release text re-fetched and compared | PASS – exakte Zeichenfolge / exact match |
| Historische PORL 1.0 im offiziellen Volltext / historical 1.0 embedded in official full text | PASS – exakte Zeichenfolge / exact match |
| Punkte 7–16 je einmal Deutsch/Englisch, unverändert seit Entwurf / clauses 7–16 once per language, unchanged since candidate | PASS |
| MySQL-, API-, Hardware- und Produktivtests für reine Lizenz-/Dokumentationsänderung / runtime tests for license-only change | NOT_RUN – kein Funktionscode geändert / no runtime code changed |
| Anwaltliche Endprüfung / professional legal sign-off | NOT_RUN – durch Rechteinhaberin abgelehnt / declined by rights holder |

Siehe [Lizenzzuordnung](../LICENSE-SCOPE.md) und [offizielles Freigabeprotokoll](https://github.com/RaikoPulvermacher/PORL/blob/7e1662018e62ffa392f266c872e9c18d92cfa788/PORL-1.1-RELEASE-20261231.md). Keine Produktivfreigabe. / No production acceptance.

## 31.12.2026 – PORL 1.1.1 / hierarchy verification

- PASS: Offizielle Revision nach Merge in PORL-main erneut gelesen; exakte Übereinstimmung mit vorbereitetem Text. Vorherige Fassung 1.1 und historische 1.0 geprüft (exakte Original-Blobs).
- PASS: Rangfolgekette 2–16 in beiden Sprachen in offizieller Revision geprüft; gegenläufige Vorrangformel entfernt.
- NOT_RUN: MySQL-, API- und Hardwaretests (Lizenz-/Dokumentationsänderung, kein Funktionscode); anwaltliche Endprüfung (verzichtet), DOI/Zenodo ausstehend.

PASS: official revision re-fetched after merge and exactly matched; prior 1.1 and original 1.0 checked; explicit hierarchy 2–16 both languages, contrary clause removed. NOT_RUN runtime tests and professional legal review. No production acceptance. [Revisionsprotokoll / revision record](https://github.com/RaikoPulvermacher/PORL/blob/8d0d2918998d57ef42e0f660d774ad013da6b241/PORL-1.1.1-REVISION-20261231.md).
