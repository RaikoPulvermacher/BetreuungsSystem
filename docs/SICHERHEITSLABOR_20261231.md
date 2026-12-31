# Sicherheitslabor – Integration und unabhängige Gegenprüfung / Security lab integration and independent verification

**31.12.2026 · Phase 2B · experimentell / experimental.** Architektur/Anforderungen: Destiny Rai-Ko Pulvermacher; Prototypen, Recherche und ursprüngliche Tests: Arena.ai; Archivprüfung, Offline-Gegenprüfung und separate GitHub-Integration: ChatGPT. Kein Produktivbetrieb, keine Hardware-/Rechts-/Sicherheitsabnahme.

## Deutsch

### Herkunft und unveränderte Grenzen

Original `BetreuungsSystem_Entwicklungsunterlagen_20261231.zip`, SHA-256 `820450456061e6beef30ad19c16cb4036109b41bc86a395a3ac49489a46d39cd`. ZIP CRC fehlerfrei, 217/217 inventarisierte Dateien anhand SHA-256 und Größe bestätigt; Inventardatei selbst ist die 218. Datei. [Importmanifest](../lab/arena_security_20261231/IMPORT_MANIFEST.json) erfasst jede übernommene Datei. Das Paket wird als getrenntes Labor unter `lab/arena_security_20261231/` integriert, nicht als Bestandteil der produktiven API/SQL. 96 ausgewählte Originaldateien (inkl. Python-Labor, Skripte, Berichte, Testhistorie, RUN-01/02-Resultate, Quellen und Diagramme) unverändert übernommen; das duplizierte Projekt-Snapshot und vier fiktive SQL-Recovery-Dumps bleiben im Originalarchiv. Historische Migrationen und Adrians Baseline bleiben unverändert. PR #2 und #3 bleiben getrennt. Das Labor basiert auf `main` fc092442; das ursprüngliche Arena-Labor prüfte eine lokale Kombination der PRs. Kein gemeinsamer neuer SQL-Integrationslauf in diesem PR.

### Tatsächliche Gegenprüfung

| Nachweis | Ergebnis | Aussagegrenze |
|---|---|---|
| Archivprüfung | 217/217 Hashes, ZIP CRC OK | Integrität, nicht Herkunftsauthentifizierung |
| Python-Labor, erster eigener Offline-Lauf | 29/29 PASS, 2,004 s | In-memory-Simulation, keine Hardware/API/SQL-Abnahme |
| Python-Labor, erneuter Lauf aus Importstruktur | 29/29 PASS, 2,156 s | Python 3.12.16 / cryptography 50.0.0, kein Netzwerk/DB |
| Arena RUN-02 kombinierter Projektlauf | 53 PASS, 1 NOT_RUN laut Original-JSON | 30 Migrations-, 22 Projekt-Test- und 1 Setup-Eintrag, einschließlich separater Historienbasismigrationen; nicht 53 Anwendungstests; externe Legal-Snapshots nicht ausgeführt |
| Arena RUN-02 Nachlauf | 33 PASS laut Original-JSON | Überschneidende Nachweise, nicht addieren |
| Arena Büro-Simulation | 5 Betreuer, 3 Mitarbeiter, 100 fiktive Fälle (Simulation) | Kein produktives Workflow-/API-System |
| Arena Last | 10/100/1.000/10.000, 34/334/3.336/33.336 SQL-Operationen, keine Worker-Fehler | Vier synthetische Tabellen ohne vollständigen Core/846 Trigger; kein produktiver Benchmark |
| Arena Recovery | Fiktive Klartext-Dumps wiederhergestellt | Kein verschlüsseltes Backup/Server-Ausfallnachweis |

Die 29 Unit-Tests werden künftig separat in GitHub Actions erneut ausgeführt; das Originalpaket enthält 125 Testhistorieneinträge über unterschiedliche Läufe und Versuche. [Originalberichte und Messwerte](../lab/arena_security_20261231/evidence/documentation/ABSCHLUSSBERICHT_DE.md), [RUN-02 JSON](../lab/arena_security_20261231/evidence/results/run_02/final_summary.json), [Testhistorie](../lab/arena_security_20261231/evidence/tests/testhistorie.json). Alte Protokollkopierfehler bleiben dokumentiert. Die neuen MySQL-Ergebnisse wurden von ChatGPT nicht erneut ausgeführt; Deep-Preflight und externe Legal-Snapshots im Labor nicht bestanden behaupten. Originalskripte mit absoluten Pfaden und privilegierter Wegwerf-DB-Bereinigung nicht automatisch ausführen.

### Befunde, Maßnahmen und Roadmap

| ID | Befund | Einordnung / nächste Maßnahme |
|---|---|---|
| LAB-20261231-001 | Vom Aufrufer übergebenes `p_actor` kann in einer EXECUTE-only-Probe als fremder Akteur protokolliert werden | Reproduziert von Arena.ai, Quellcode gegengeprüft; offener Sicherheitsbefund, **nicht behoben**. Entwurf DB-06/Phase 3: vertrauenswürdige Sitzungs-/Actorbindung, minimale Dienstrechte und Negativtests über alle Schreibwege. Keine direkte SQL-Endnutzerverbindung. |
| LAB-20261231-002 | Globale Zähler in `test_history.py` hängen von vorherigen Tests ab | Testisolationsfehler; frische DB bestand laut Arena. Produktiven Test nicht geändert; später isolierte Fixtures bzw. scoped Zähler prüfen. |
| LAB-20261231-003 | Audit-UPDATE/DELETE in 027 gesperrt; privilegiertes TRUNCATE möglich | Bekannte dokumentierte DDL-Grenze; DB-07 Metadaten, Retention/Archiv, Rechte und administrative Bedrohung getrennt prüfen. Kein gewöhnlicher DML-Bypass. |
| LAB-20261231-004 | QR 30 Tage vs. 60 Minuten | Kein Widerspruch der Spezifikationen: allgemeine QR-Referenz und app-gebundene Einzelfreigabe sind getrennte Anforderungen F13/R-02. Letztere noch nicht produktiv implementiert. |
| LAB-20261231-005 | F15/F16/Schlüssel-/Geräte-/Sitzungslogik nur in Python-Simulation | Prototypen als Entwurfsgrundlage DB-04, DB-06, DB-07; die In-memory-Prüfung ist nicht verbindlich für bestehende SQL-Prozeduren. Erst additive Schema-/API-Implementierung, anschließend Tests gegen echte MySQL-Transaktionen und Hardware. |
| LAB-20261231-006 | Testprotokoll früherer Läufe teilweise überkopiert, absolute Laborpfade, lokale Root-Annahmen | Originalkorrektur dokumentiert, direkte RUN-02 JSON/Logs maßgeblich; SQL-Harness separat portabel und sicher machen. |

Der formale Entwicklungsstand bleibt **Phase 2B**: DB-04 (Änderungsanträge), DB-06 (Identität/Sitzung/Schlüssel), DB-07 (Audit/Recovery) haben neue Prototyp- und Testgrundlagen, sind aber nicht abgeschlossen. DB-10 (Rechtsgrundlagen) bleibt teilweise umgesetzt, DB-11 (Formularfelder) offen; PR #3 ist ein noch nicht freigegebener Quellenkatalog. Phase 3 (zentrale API/Resolver) und Phase 4 (Authentifizierung/Autorisation) sind experimentell vorbereitet, nicht freigegeben. Phase 5–7 Anwendungen/PDF/Portal und Phase 8–9 Sicherheits-/Produktivabnahme bleiben offen. Priorität nach Nutzeranforderung: Sicherheitsfundament und zentrale, modulübergreifende Regeln; keine Änderung der formalen Abnahmegrenze.

Nächste Umsetzung: 1) Actor-/Sitzungsbindung sowie minimale DB-Dienstrechte entwerfen; 2) atomare, revisionsgebundene Freigabe und Audit-Metadaten additiv entwerfen; 3) F15/F16 und QR/Consent integrieren; 4) SQL-Regressions- und Umgehungstests ausführen; 5) API/Hardware/Netzwerk/Recovery und vollständige Geschäftsprozess-/Lasttests separat abnehmen. Die gewöhnlichen USB-Sticks gegenüber nicht exportierenden Hardware-Schlüsseln bleiben eine explizite Entscheidung; keine Gleichwertigkeit angenommen. Die ursprüngliche Labor-Lizenz wurde nicht separat ausgewiesen; vor Veröffentlichung/Produktivübernahme prüfen. Keine historisch eingeführte Migration ändern. Kein Merge vor Prüfung.

## English

The owner supplied the original Arena.ai experimental security lab on 2026-12-31. The archive SHA-256 and 217/217 file checksums were verified; the 218th file is the inventory. 96 original files were imported unchanged into a separate laboratory (the redundant project snapshot and fictional SQL recovery dumps remain in the original ZIP). Existing migrations, Adrian's baseline, main and both earlier draft PRs remain untouched. The previous combined project run is external evidence, not a new combined SQL run here.

Independent ChatGPT offline reproduction: 29/29 tests passed in 2.004 s, then 29/29 in 2.156 s from the imported structure (Python 3.12.16, cryptography 50.0.0). Arena RUN-02 records 53 passing entries (30 migrations including the separate history baseline, 22 project test entries, one setup) and one NOT_RUN (external legal snapshots); followup 33 overlapping entries. Office simulation, synthetic load and plain-text fictional restore are not production benchmarks. The load script creates four synthetic tables, not the complete trigger-bearing Core. No new MySQL rerun, deep preflight, real hardware, API, network or production acceptance here.

LAB-20261231-001 is the real caller-supplied actor weakness, still open; LAB-002 test isolation issue; LAB-003 privileged audit DDL boundary; LAB-004 distinct QR policies (no specification conflict); LAB-005 experimental-only F15/F16/identity/QR; LAB-006 harness/log limitations. Formal phase remains 2B. DB-04/06/07 gained prototypes, DB-10 partial and DB-11 pending. Phases 3/4 prepared experimentally, not delivered. Preserve historical files and separate review branches; no merge. Next: trusted actor/session and least privilege, atomic operation/revision-bound releases and audit, then F15/F16 and QR/consent, real SQL/API/hardware/restore and security gates. Hardware standard and separate lab licensing require review. No production security claims.


## CI-Nachtrag / CI evidence update 31.12.2026

[GitHub Actions 52937644009](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52937644009), Commit `e4cacba70fe6f6f667b849cdc007a92b928b441d`, abgeschlossen 10:13:46 MEZ: **success**, Offline-Labor mit 29/29 Tests, keine SQL-/Hardwareprüfung. [PR #4](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/4) bleibt Draft. [APP-P01–06](ANWENDUNGSMODULE_20261231.md) planen parallele getrennte Testanwendungen, keine Produktivfreigabe. / Dedicated offline lab CI passed; no SQL/hardware testing, no merge. Independent sandbox application prototypes planned.


## Originalnachweise – Arena.ai / Original evidence – Arena.ai (31.12.2026)

Die nachfolgenden Dateien sind unveränderte Originale aus dem bereitgestellten ZIP, nicht nachträglich als eigene ChatGPT-Ergebnisse ausgegeben. / The files below are unchanged originals supplied by Arena.ai via the owner, not represented as ChatGPT test results.

| Nachweis / Evidence | Originaldatei / Original file |
|---|---|
| Lokale Testumgebung und Reproduktion / Local environment and reproduction | [REPRODUKTION.md](../lab/arena_security_20261231/evidence/REPRODUKTION.md) |
| Sicherheitsspezifische Entwicklung mit EXP-Kennungen / Security development with experiment IDs | [ENTWICKLUNGSPROTOKOLL.md](../lab/arena_security_20261231/evidence/documentation/ENTWICKLUNGSPROTOKOLL.md) |
| Externe Recherche mit Quellenkennungen, URLs, Abrufdatum, Version und Grenzen / External research register | [QUELLENREGISTER.md](../lab/arena_security_20261231/evidence/sources/QUELLENREGISTER.md) |
| Variantenvergleich / Design alternatives | [VARIANTENVERGLEICH.md](../lab/arena_security_20261231/evidence/implementation/VARIANTENVERGLEICH.md) |
| Additive Weiterentwicklung / Additive implementation plan | [IMPLEMENTIERUNGSPLAN.md](../lab/arena_security_20261231/evidence/implementation/IMPLEMENTIERUNGSPLAN.md) |
| Tests, Historie, Status / Tests, history, status | [Testhistorie](../lab/arena_security_20261231/evidence/tests/testhistorie.json) · [Laufmanifest](../lab/arena_security_20261231/evidence/tests/laufmanifest.json) · [RUN-02 Rohprotokoll](../lab/arena_security_20261231/evidence/results/run_02/final_summary.json) |
| SQL-Sicherheitsprüfung / SQL security probe | [Originalskript](../lab/arena_security_20261231/scripts/sql_security_probe.py) · [RUN-02 Ergebnisse](../lab/arena_security_20261231/evidence/results/run_02/sql_security_results.json) |
| Python-Sicherheitsprototypen / Python security prototypes | [Quellcode](../lab/arena_security_20261231/src/security_lab/) · [Tests](../lab/arena_security_20261231/tests/) |
| Ablaufdiagramme / Flow diagrams | [ABLAUFDIAGRAMME.md](../lab/arena_security_20261231/evidence/diagrams/ABLAUFDIAGRAMME.md) |
| Grenzen und Korrekturen / Limitations and corrections | [Lücken](../lab/arena_security_20261231/evidence/documentation/LUECKEN_UND_OFFENE_NACHWEISE.md) · [Log-Korrekturen](../lab/arena_security_20261231/evidence/documentation/LOG_KORREKTUREN.md) |
| Herkunft und Datei-Integrität / Provenance and checksums | [IMPORT_MANIFEST.json](../lab/arena_security_20261231/IMPORT_MANIFEST.json) |

**Lokales Arena-MySQL-Labor (Originalangaben):** MySQL 8.4.13, localhost Port 3308, isolierte Wegwerfdatenbanken, 2 CPUs ca. 1,9 GiB RAM (Umgebungsangaben aus dem Review), nur fiktive Daten; ursprüngliche temporäre Python-Umgebungen und Pfade sind im Reproduktionsdokument vermerkt. Instanz nach den Läufen gestoppt. Das Labor wird getrennt vom Projekt betrieben; die produktive Serverinstallation ist nicht abgenommen.

**Forschungs- und Entwicklungshistorie:** EXP-AUTH-001, EXP-HW-002, EXP-AMEND-003, EXP-QR-004, EXP-SQL-005, EXP-OFFICE-006, EXP-LOAD-007, EXP-REC-008, EXP-PROJ-009. Die Quellenverweise SRC-001–012 im Originalregister umfassen NIST, W3C, FIDO Alliance, MySQL, OWASP, BSI, Ubuntu, EU-Rechtsquelle und OASIS PKCS #11. Das Archiv dokumentiert Arena.ais Quellenrecherche vom 31.12.2026 einschließlich Grenzen und Status, keine vollständige unabhängige Verifizierung aller externen URLs, Versions- oder Lizenzangaben durch ChatGPT.

**English:** Arena.ai reports a local MySQL 8.4.13 instance on port 3308, disposable databases, 2 CPUs and about 1.9 GiB RAM, synthetic data only. It stopped the instance after the runs. Reproduction paths, experiment IDs EXP-AUTH-001 through EXP-PROJ-009 and external source IDs SRC-001–012 remain directly linked above. The original source register includes URLs, access date, versions and limitations. ChatGPT verified the archive and offline tests, not every external source URL or claim, nor a real production deployment.

## Externe Quellengegenprüfung – 31.12.2026 / External source review

[QUELLENGEGENPRUEFUNG_20261231.md](QUELLENGEGENPRUEFUNG_20261231.md) ergänzt das unveränderte Arena-Originalregister: alle 12 Quellenkennungen und 15 Original-URLs geprüft, 13 direkt verwertbar, BSI über offizielles PDF bestätigt, EUR-Lex nur über offiziellen Suchindex. PKCS #11 3.2 ergänzt; FIDO 2.3 bleibt Review Draft; CURRENT_USER() im DEFINER-Kontext präzisiert. Keine Konformitäts- oder Produktivfreigabe. MySQL-CI [52938641120](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52938641120) für separaten PR-4-Zweig (Commit 859c736e) abgeschlossen: success, kein kombinierter neuer SQL-Lauf. / Independent register review completed with the two access limits, updated PKCS #11 reference, draft-status and MySQL identity clarification. Separate prior MySQL CI passed; no new combined test or production acceptance.
