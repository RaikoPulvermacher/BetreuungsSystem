# Projektstatus / Project status

**RES-20261231-001 – Ressourcenlage / Resource boundary (31.12.2026):** Eigenständig geführte KI-unterstützte Einzelentwicklung ohne verfügbares Projektbudget für eine eigene physische Test-/Produktionsinfrastruktur, nach Angabe der Projektleitung. Praktische SQL-Nachweise und Simulationen sind vorhanden; reale Hardware-, Netz-, Datenträger-, Betriebs- und unabhängige Sicherheitsabnahmen bleiben ressourcenabhängig und offen. Die Bewertung muss implementiert/getestet, simuliert, geplant, FAIL und NOT_RUN getrennt halten. Keine Herabsetzung der Sicherheitsanforderungen; Phase 2B bleibt aktiv. / Independently led AI-assisted solo development without an available dedicated infrastructure budget, as stated by the project owner. Practical SQL evidence and simulations exist; physical hardware, networking, storage, operations and independent acceptance remain resource-dependent and pending. Distinguish implemented/tested, simulated, planned, FAIL and NOT_RUN. All safety gates remain mandatory. [Roadmap](ROADMAP.md).

**Zweite externe Tiefenprüfung / Second external deep review (31.12.2026):** [EXT-20261231-002](ARENA_TIEFENPRUEFUNG_20261231.md). Arena current-main: 61 PASS; schema drift 58/58; core smoke 32/32; actor and privileged audit DDL findings remain open. Offline countercheck 4/4 + 9/9; archive verified. Phase 2B remains active; no production acceptance. / Phase 2B bleibt offen, keine Produktivfreigabe.

## Gemeinsamer Entwicklungsstand / Combined development state – 31.12.2026

PRs #2–#4 sind in diesem Integrationsstand zusammengeführt; 27 Migrationen, Quellenkandidaten weiterhin nicht freigegeben, Labor experimentell. [Integrationsprotokoll und CI-Nachweise](INTEGRATION_ARENA_20261231.md). / This snapshot combines PRs #2–#4; see integration record for CI and merge evidence. No production acceptance.

**Planungsnachtrag 31.12.2026:** [F18-DP / DEC-20261231-DP-001](DATENTRAEGERSCHUTZ_20261231.md): eigenständiger physischer Datenträger- und Backupschutz, separate Server-/Recovery-Schlüssel, SEC-19–22 geplant (NOT_RUN). Phase 2B Entwurf, Phase 8 Abnahme. / Additional physical storage and backup protection; planned only, no code, hardware or production acceptance.

## Historische Einzelzweige vor Integration / Historical separate branch snapshots before integration – 31.12.2026

| Teilstand / State | Nachweis / Evidence | Grenze / Boundary |
|---|---|---|
| Main / Hauptzweig | `fc092442` · 26 Migrationen, 175 Tabellen, 1.870 Feldkennungen; historische CI #122 bestanden | unverändert, keine Produktion |
| [PR #2](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/2) | `a24d081` · 27 Migrationen einschließlich Audit-Schutz; [CI #123](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52914130139) erfolgreich für Code-Commit `c34b71e`; nur Doku danach | Entwurf, nicht gemergt |
| [PR #3](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/3) | `d821b61` · 38 Formular- und 8 XML-Quellenkandidaten; 8/8 Katalogtests; [Katalog-CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52916520321), [MySQL #124](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52916520154) bestanden | Kandidaten, 0 Freigaben, nicht gemergt |
| [PR #4](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/4) | `e4cacba` · 96 Original-Labordateien, 29/29 Python-Simulationstests lokal und [CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52937644009) bestanden | Getrenntes experimentelles Labor, keine SQL-/Hardware-/Produktivfreigabe |
| Arena kombinierter Review | 27 Migrationen, 846 Trigger, unabhängige gezielte MySQL-Prüfungen; RUN-02 53 PASS-Einträge inkl. Migrationen/Setup, 1 NOT_RUN | Keine vollständige gemeinsame GitHub-CI/Deep-Preflight/Legal-Snapshot-Abnahme; synthetische Vier-Tabellen-Last nicht Vollcore |

**Planung:** weiter Phase 2B (DB-04/06/07 Prototypgrundlagen, DB-10 teilweise, DB-11 Quellenprüfung/Feldzuordnung offen). Parallel sind getrennte Anwendungsprototypen mit fiktiven Daten zulässig, siehe [APP-P01–06](ANWENDUNGSMODULE_20261231.md). Phase 3/4 experimentell vorbereitet, Phase 5–7 prototypisch planbar, Phase 8/9 zwingende Abnahme; keine produktive Freigabe. Prioritäten: Akteur/Sitzung, minimale SQL-Dienstrechte, atomare revisionsgebundene Freigabe, Audit, Geräte-/Schlüsselrotation; anschließend Modul-API-Integration und reale Abnahmen.

**English:** The table records separate snapshots, not a merged release. Main is unchanged; all three PRs remain open drafts. Phase 2B is still active, DB-04/06/07 gained prototypes, DB-10 partial, DB-11 pending. Separate synthetic application prototyping may proceed without waiving real API/SQL, authorization, hardware, network, recovery and domain/privacy gates. Actor/session binding, service grants and operation-bound approval remain open. No production release. Prior dated material below is historical evidence. [Originalnachweise zu lokaler MySQL-Umgebung, Experimenten, Recherche und Reproduktion / Original environment, experiment and source index](SICHERHEITSLABOR_20261231.md#originalnachweise--arenaai--original-evidence--arenaai-31122026).

Stand / Snapshot: 27.12.2026, 23:45:13 MEZ (CET) · Datenbankphase 2B / Database phase 2B · Entwickler / Developer: Destiny Rai-Ko Pulvermacher · PORL 1.0.

**Hauptzweig-Nachtest / Main-branch retest, 27.12.2026:** Migration 026 in Hauptzweig `3c928ed2a8d1ef3eacccf8b1959c6759e2f7ea4e` integriert. 23:45:09 MEZ: `PASS 175 1870 0`, 23:45:13 MEZ Workflow erfolgreich abgeschlossen ([CI #122](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52182635384)); sämtliche bisherigen Testgruppen, Rechtsdaten-Replay und Signaturfreigabe-Tests einschließlich konkurrierender Verwendung bestanden. [Originalprotokolle](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52182635384/artifacts/18003619279). Keine produktive Abnahme. / All integration stages passed on main; no production acceptance.

**27.12.2026 · Phase 2B – persönliche Hinterlegung und zweckgebundene Unterschriftsfreigabe:** Architektur: Destiny Rai-Ko Pulvermacher; Programmierung, Tests und Dokumentation: ChatGPT. Additive Migration 026: 5 Tabellen, 51 Feldkennungen, 15 Schreibguards. 23:33:29 MEZ MySQL-Tiefenprüfung ohne Befund; 23:38:02 MEZ echte Browser-/MySQL-Signaturtests einschließlich PDF-Testbild; 23:38:05 MEZ gesamter HTML-Test bestanden, 34.782 Hilfetextkombinationen, 17 reale Testszenarien; 23:38:07 MEZ temporäre Datenbank entfernt (`remaining_test_database=0`). Nur fiktive Grafik und simulierte Rollen; keine echte Signatur, E-Mail, Bankverbindung oder produktive UI. / Additive signature-release foundation; isolated browser test passed, production security and legal acceptance pending. [SQL CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432) · [Browser CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227) · [separater Testzweig](https://github.com/RaikoPulvermacher/BetreuungsSystem/tree/test/signature-release-20261227/tests/ui_phase2b). [Migration 026](../database/SIGNATURE_RELEASE.md).

**Deutsch:** Eigenständiges Bottom-up-Projekt für rechtliche Betreuung. Ziel ist eine zentrale, organisationsbezogene Datenhaltung mit individuellen Fallrechten und verständlicher Beteiligung betreuter Personen. Die Datenbank ist bereits implementiert und integriert getestet; die Anwendung als Ganzes ist noch nicht betriebsfähig. Nur die freigegebene HTML-Grundfassung 2.0 ist seit dem 26.12.2026 separat archiviert; übriges Testpaket bleibt privat. [Freigabe](../baseline/sozialhilfe-assistent-2.0/README.md).

**English:** Independent bottom-up project for legal guardianship. The goal is a canonical, organization-scoped data store with individual case permissions and accessible client participation. The database is implemented and integration-tested; the complete application is not operational yet. Only the authorized unchanged 2.0 HTML baseline is separately archived as of 26 Dec 2026; the remaining test package stays private. [Permission](../baseline/sozialhilfe-assistent-2.0/README.md).

**Update 26.12.2026:** [Adrians Roadmap](ROADMAP.md#integration-der-sozialhilfemanager-roadmap--social-assistance-manager-roadmap-integration) mit 12 Vorhabengruppen abgeglichen; alle weisen mindestens vorhandene Katalog-/Datenstrukturbezüge auf, keine als fertige integrierte Anwendung abgenommen. [Problembeschreibung](PROBLEMBESCHREIBUNG.md) · [SA-DB-Datenmodellplanung](../database/SOCIAL_ASSISTANCE.md). Repository-Struktur und Dokumentation geändert, SQL unverändert, letzter CI-Nachweis #106 erfolgreich, kein neuer MySQL-Lauf behauptet. / 12 roadmap groups mapped to existing catalog/database touchpoints; no integrated end-user workflow accepted. Repository structure and documentation updated; SQL unchanged, existing CI #106 successful, no new MySQL run claimed. Der separate Muss/Soll/Kann-Anforderungskatalog bleibt offen. / Separate practitioner priority catalog pending.

**Update Betreuungspraxis (26.12.2026):** Acht additive SQL-Migrationen 016–023, 68 neue Tabellen, 200 Trigger, zwei Prozeduren und zwei SQL-Funktionen; Bestandsdaten und ursprüngliche Migrationen bleiben erhalten. SQL-Grundlage aller 19 BP-Anforderungsbereiche vorhanden. [CI #111 – SQL 016–023](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004298763). Keine neue produktive Anwendung, API oder fachliche/Sicherheitsabnahme. / Eight additive migrations; database foundations for 19 practice requirement areas, no application or domain/security acceptance. [Roadmap 2](ROADMAP_BETREUUNGSPRAXIS.md) · [Datenmodell](../database/PRACTICE.md).

**Datenbank-Selbstprüfung 024 / Database self-check:** 1.746 eindeutige Feldcodes / 1,746 stable field codes, 17 Fehlerarten / error types, fünf Diagnosetabellen / diagnostic tables, automatische Schreibguards, Vorabprüfung und Schemaabgleich / automatic write guards, candidate preflight and schema checks. [Details](../database/INTEGRITY.md) · [Feldcodes / Field codes](../database/FIELD_CODES.csv) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651). Kein produktiver Rollout / No production deployment.

**Aktueller Entwicklungsschwerpunkt Phase 2B / Current development priority (26.12.2026):** DB-10 – Grundrechte, Normenhierarchie, versionierte Gesetze/Paragraphen und rechtsgrundlagenbezogene Prüfung; DB-11 – reale bundesweite, regionale, kommunale und trägerspezifische Formularfelder samt Norm- und Datenfeldzuordnung. DB-10 ist mit 025 teilweise technisch umgesetzt und getestet; DB-11 bleibt offen. Beide bedürfen der fachlichen und technischen Abnahme im definierten Umfang vor Phase 3. Keine automatische Rechtsentscheidung. / DB-10 covers fundamental rights, legal hierarchy, versioned laws/provisions and source-grounded checks; DB-11 covers real national, regional, municipal and provider form fields mapped to norms and data fields. DB-10 has a tested partial technical implementation (025); DB-11 remains pending. Both require defined-scope domain and technical acceptance before phase 3. No automated legal determination. [DB-10 / DB-11](ROADMAP.md#phase-2b--rechtsgrundlagen-und-formularfelder--legal-foundation-and-form-fields).

**Architektur und Entwicklung / Architecture and development:** Destiny Rai-Ko Pulvermacher – Initiatorin, Architekturentscheidungen und Anforderungen; **ChatGPT – als KI-Programmierer eingesetzt** für technische Umsetzung, Codeerstellung, Tests, Fehleranalyse, Korrekturen und Dokumentation. / Destiny Rai-Ko Pulvermacher – initiator, architectural decisions and requirements; **ChatGPT – used as an AI programmer** for implementation, code generation, testing, error analysis, fixes and documentation. Keine unabhängige Abnahme / No independent acceptance.

**Update 27.12.2026 / 27 December 2026:** Migration 025 um 18:08:29 MEZ committed, 18:26:01 in main integriert; 18:29:16 MEZ erfolgreicher Hauptzweig-Selbsttest (`PASS 170 1819 0`), [CI #119](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52144855603). Sieben Original-XML-Archive, 3.988 Norm-/Gliederungsdatensätze, vier echte Normreferenzen für die regelbasierte Notfallvorschau. / Seven actual XML archives, 3,988 norm/structure records, four actual source references for the rule-based draft. Automatische Aktualisierung, fachliche Rechtsprüfung und DB-11 offen. / Live synchronization, domain legal review and DB-11 pending. [Rechtsdaten](../database/LEGAL_XML.md) · [Fehlerlog](../database/LEGAL_XML_TESTLOG.md) · [Chronik / timestamped history](ENTWICKLUNGSHISTORIE.md).

## Bestandszahlen / Inventory

| Kennzahl / Metric | Stand / Current snapshot |
| --- | ---: |
| SQL-Migrationen / SQL migrations | 26 |
| Tabellen / Tables | 175 |
| Trigger / Triggers (SQL-Objektinventar / SQL inventory) | 844 |
| Gespeicherte Prozeduren / Stored procedures | 23 |
| SQL-Funktionen / SQL functions | 4 |
| Views / Views | 10 |
| Stabile Feldcodes / Stable field codes | 1,870 |
| Fehlerarten / Error kinds | 17 |
| Rechtsoriginale / Original legal archives | 7 |
| Norm-/Gliederungsdatensätze / Norm and structure nodes | 3,988 |
| Institutionstypen / Institution types | 43 |
| Gerichtliche Aufgabenkategorien / Court duty categories | 17 |
| Module im Katalog / Catalog modules | 25 |
| Formularfamilien / Form families | 93 |
| Semantische Schlüssel mit Wiederverwendungsregeln / Semantic keys with reuse policies | 29 |
| Aktive Wiederverwendungsregeln / Active reuse policies | 27 |
| Lokal untersuchte BA-PDFs / BA PDFs inspected locally | 15 |
| Erfasste PDF-Felder / PDF fields recorded | 1,341 |
| Erste Mapping-Kandidaten / Initial mapping candidates | 64 |
| OpenAPI-Pfade / OpenAPI paths (draft) | 24 |
| OpenAPI-Operationen / OpenAPI operations (draft) | 26 |
| Bisherige MySQL-Testgruppen + Rechtsdaten-Teststufen + Signaturtests / Prior groups + legal stages + signature tests | 15 + 2 + 1 |
| Sprachvarianten im Systemkatalog / System catalog locales | 3 |
| Systembegriffe pro Sprache / System labels per locale | 35 |

Referenz / Evidence: [Migrations](../database/migrations), [tests](../tests/mysql), [OpenAPI draft](../api/openapi.json), [PDF manifest](../forms/ba_2026_10_manifest.json), [MySQL 8.4 CI run](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049), tested commit `f0bcc5a22bd99ae89dd57578e8f442258d7ae860`. Historischer Nachweis bis 014; aktueller Nachweis bis 015: [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856). Historischer Hauptzweig-Nachweis bis 025: [CI #119](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52144855603). Aktueller Testzweig-Nachweis: [SQL CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432) – 26 Migrationen, 175 Tabellen, 1.870 Feldcodes. Objektzahlen: 844 Trigger (829 + 15), 23 Prozeduren, 4 Funktionen, 10 Views; statische Auswertung 001–026. Kein produktiver Datenbestand / no production deployment.

## Historische Testbilanz / Historical test record

Stand 27.12.2026, 18:30:27 MEZ: 119 Workflow-Run-IDs, 106 erfolgreich, 13 fehlgeschlagen (jeweils letzter Versuch). Vollständige Zeitliste und Korrekturen: [Entwicklungschronik](ENTWICKLUNGSHISTORIE.md). Historische Auswertungen darunter bleiben erhalten. / 119 unique run IDs, 106 successful and 13 failed on their latest attempts; earlier snapshots retained below.

Siehe [neue Testhistorie](TESTHISTORIE.md) für Lauf #110 und den korrigierten Nachtest. / See test history for failed first practice run and corrected repeat.

Auswertung 23.12.2026 / Review 23 Dec 2026: 103 historische Workflow-Läufe, 93 erfolgreich, 10 fehlgeschlagen; in allen zehn Läufen scheiterte der Migrationsschritt, der Konsistenztest wurde jeweils übersprungen. / 103 historical workflow runs, 93 successful, 10 failed; migration failed in each of the ten runs, consistency tests skipped. Drei Fehlergruppen mit erfolgreichen Nachtests, letzter geprüfter Volllauf [#103](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574). / Three incident groups with successful retests, latest reviewed full run [#103](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574). Details: [Test- und Fehlerhistorie / Test and failure history](TESTHISTORIE.md). Keine neue Testausführung / No new test run.

**Erneuter vollständiger Test – 23.12.2026, 12:07–12:08 MEZ:** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) erfolgreich, MySQL 8.4.13, 14/14 Migrationen und 12/12 Testgruppen bestanden (Original-Joblog geprüft). Der damalige SQL-/Teststand war bis Migration 015 identisch mit dem Hauptzweig; seit dem geprüften Commit `43afa725` wurden nur Dokumentationsdateien geändert. Alle zehn historischen Fehlermeldungen sind nun direkt aus den Logs bestätigt: MySQL 1064 (42000). Keine neue SQL-Korrektur nötig; die drei bereits vorgenommenen Korrekturen und ihre Vorher-/Nachher-Details sind in der Testhistorie dokumentiert. Keine Aussage über noch nicht implementierte Funktionen oder vollständige Produktionssicherheit.

**Full repeat test – 23 Dec 2026, 11:07–11:08 UTC:** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) succeeded, MySQL 8.4.13, 14/14 migrations and 12/12 test groups passed (original job log reviewed). The tested SQL/test code matched main until migration 015; only documentation changed since tested commit `43afa725`. All ten historical error messages are now confirmed directly from logs: MySQL 1064 (42000). No new SQL fix was needed; the three earlier fixes and their before/after details are documented in the test history. No claim about unimplemented features or complete production security.

**DB-05 Pilot (23.12.2026):** Migration 015 ist ein geprüfter DB-05-Teilschritt: `supported_locales` (eine neue Tabelle), Locale-Fremdschlüssel statt DE/EN-ENUM in `labels` und `users.preferred_locale`, View `localized_labels` mit deutschem Fallback. 35 russische Systembegriffe ergänzen die bisherigen je 35 deutschen und englischen Werte (105 Übersetzungsdatensätze). Der technische Schlüssel und der fiktive Fall bleiben unverändert. Bulgarisch wurde rein als temporärer Datensatz im Test hinzugefügt und zurückgerollt. Weitere zweisprachige Fachkataloge, vollständige UI/API-Lokalisierung und fachlich geprüfte Übersetzungen bleiben offen. [Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

Migration 015 is a tested partial DB-05 increment: `supported_locales` (one new table), locale foreign keys replacing DE/EN ENUMs in `labels` and `users.preferred_locale`, and the `localized_labels` view with German fallback. 35 Russian system labels extend the existing 35 German and 35 English entries (105 translations). The machine key and fictional case remain unchanged. Bulgarian was added as a temporary test record and rolled back. Remaining bilingual domain catalogs, full UI/API localization and professionally reviewed translations are pending. [Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

**Hauptzweig / Main branch (23.12.2026):** [CI #106 – main](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220/job/158537268412) – 15/15 Migrationen / migrations, 13/13 Testgruppen / test groups bestanden / passed; DE/EN bytegleich / byte-identical; Russisch und temporärer Bulgarisch-Test erfolgreich / Russian and temporary Bulgarian test passed.

## Implementierte Datenbankbereiche / Implemented database domains

| Migration | Bereich / Domain | Tabellen kumulativ / Tables cumulative | Dokumentation / Documentation |
| --- | --- | ---: | --- |
| 001–002 | Organisationen, Nutzer, Fälle und Anträge; bestätigte Historie / Organizations, users, cases, applications, confirmed history | 17 | [Database](../database/README.md) |
| 003 | Finanzübersicht und Geldanfragen / Financial snapshots and funds requests | 20 | [Finance](../database/FINANCE.md) |
| 004 | Kontakte, Wohnregionen, Behörden / Contacts, regions, authorities | 27 | [Contacts](../database/CONTACTS_REGIONS.md) |
| 005 | Konfigurierbare Typen und Felder / Configurable institution types and fields | 31 | [Institutions](../database/INSTITUTIONS.md) |
| 006 | Gerichtliche Aufgabenbereiche, Unterstützung, Module / Court duties, support, modules | 38 | [Modules](../database/GUARDIANSHIP_MODULES.md) |
| 007–009 | PDF- und Verwaltungskataloge, BA-Formularfamilien / PDF and administration catalogs, BA families | 51 | [Forms](../database/PDF_FORMS.md), [Administration](../database/ADMINISTRATION_TAX.md), [BA](../forms/README.md) |
| 010 | Typisierte Fakten und fachliche Gültigkeit / Typed facts and business validity | 54 | [Facts](../database/REUSABLE_FACTS.md) |
| 011–012 | Profil, Hilfenetz, Verträge, Finanzdaten, Neuaufnahme / Profile, care network, contracts, finances, onboarding | 76 | [Profile and intake](../database/CLIENT_PROFILE_INTAKE.md) |
| 013 | Datenschutzprüfungen, Versicherungsverträge, geprüfte Übernahme / Privacy reviews, insurance contracts, checked transfers | 81 | [Privacy and consistency](../database/PRIVACY_TRANSFER_CONSISTENCY.md) |
| 014 | Logische Falladressen und QR-Referenzen / Logical case addresses and QR references | 86 | [QR references](../database/QR_REFERENCE_ADDRESSES.md) |
| 015 | Dynamische Sprachkataloge DE/EN/RU / Dynamic locale catalog DE/EN/RU | 87 | [Locales](../database/LOCALES.md) |
| 16 | Maßnahmenkern / Initiative core | 95 | [Practice](../database/PRACTICE.md) |
| 17 | Typisierte Maßnahmenverknüpfungen / Typed links | 104 | [Practice](../database/PRACTICE.md) |
| 18 | Büroqueue, Aufgaben, Workflow / Inbox and workflows | 115 | [Practice](../database/PRACTICE.md) |
| 19 | Profile und Zeitachsen / Profile and timelines | 122 | [Practice](../database/PRACTICE.md) |
| 20 | Klientenrechnungslegung / Client accounting | 128 | [Practice](../database/PRACTICE.md) |
| 21 | Bürovergütung / Office remuneration | 133 | [Practice](../database/PRACTICE.md) |
| 22 | Beteiligung und Dokumentation / Participation and documentation | 144 | [Practice](../database/PRACTICE.md) |
| 23 | Regelpakete und Integrationen / Rule packages and integrations | 155 | [Practice](../database/PRACTICE.md) |

## Umsetzung und Abnahme / Implementation and acceptance

| Bereich / Area | Status |
| --- | --- |
| SQL-Schema und Datenbankroutinen / SQL schema and routines | Implementiert; letzte dokumentierte CI erfolgreich / Implemented; last documented CI passed |
| PDF-Analyse / PDF analysis | Lokal durchgeführt; HA/WBA mit je acht fiktiven Eingaben geprüft, SV blockiert; keine Original-PDFs öffentlich / Performed locally; HA/WBA checked with eight fictional inputs each, SV blocked; no original PDF binaries public |
| OpenAPI | Schnittstellenentwurf; keine laufende Implementierung / Contract draft; no running implementation |
| FastAPI, vollständiger Datenresolver, PDF-Renderer, vollständiges Mapping / FastAPI, complete resolver, PDF renderer and mapping | Offen / Pending |
| Webportal, PWA, native App, KI-Auskunft / Portal, PWA, native app, LLM assistant | Geplant / Planned |
| Geschlossene Registrierung, Gerätebindung, QR-Login, Hardware-Schlüssel und Sitzungen / Closed enrollment, device binding, QR sign-in, hardware keys and sessions | Zielarchitektur; nicht produktiv implementiert / Target architecture; not implemented for production |
| Physisch getrennter Datenbankserver, internes Netz, Firewall / Physically separate DB server, private network, firewall | Zielarchitektur; keine geprüfte Installation / Target architecture; no verified deployment |
| Änderungsanträge betreuter Personen / Client amendment requests | Geplant; sieben Tage Bearbeitungsziel, danach offen halten / Planned; seven-day review target, retain pending thereafter |
| Weitere Sprachen / Additional languages | DB-05-Pilot DE/EN/RU und Fallback getestet; weitere Fachkataloge/GUI offen / DE/EN/RU pilot and fallback tested; remaining domain catalogs/UI pending |
| Sicherheits-, Datenschutz-, Betriebs- und fachliche Abnahme / Security, privacy, operational and domain acceptance | Offen; keine Produktivfreigabe / Pending; no production release |

## Erledigt und nächste Datenbankphase / Delivered and next database phase

**2A erledigt im dokumentierten Umfang / 2A delivered within documented scope:** SQL 001–014, 86 Tabellen und 12 erfolgreiche Testgruppen. **2B offen / 2B pending:** Datenbankergänzungen und fachliche Abnahme der Arbeitspakete DB-01–DB-09; insbesondere Konto-/Gerätebindung, Kontext, Korrekturen, Änderungsanträge, Sprachmodell, Authentifizierungsmetadaten, Audit/Archiv und weitere QR-/Benachrichtigungsziele. / Database extensions and domain acceptance: account/device binding, context, corrections, amendment proposals, locales, authentication metadata, audit/archive, additional QR/notification targets.

[Anforderungsmatrix / Requirements traceability](ANFORDERUNGEN.md) · [Roadmap mit Arbeitspaketen / Roadmap with work packages](ROADMAP.md). F11–F13 bezeichnen bestehende SQL-Erweiterungen; F14–F20 trennen geplante/teilweise vorhandene Endfunktionen. / F11–F13 are existing SQL increments; F14–F20 distinguish planned or partial end-user functionality.

### Geplantes Teilprojekt / Planned subproject: F17-LP

Geplante Erweiterung F17-LP: ein eigenständiges GitHub-Projekt für installierbare Sprachpakete (vorgeschlagener Name `BetreuungsSystem-LanguagePacks`). Deutsch und Englisch bleiben die Referenzsprachen des Kernprojekts, technische Schlüssel bleiben sprachunabhängig. Sprachpakete enthalten Sprachkennung, Übersetzungen und Versions-/Kompatibilitätsangaben, werden in die bestehende zentrale MySQL-Datenbank importiert und erzeugen keine separate personenbezogene Datenbank. Weitere Sprachen können unabhängig vom Kernprojekt entwickelt und veröffentlicht werden. Beispielpakete: Arabisch (ar), Französisch (fr), Dänisch (da), Niederländisch (nl) sowie einzelne slawische Sprachen wie Russisch (ru), Bulgarisch (bg), Polnisch (pl), Ukrainisch (uk) und Tschechisch (cs). Das separate Repository und der Paketimport sind noch nicht umgesetzt. Sie ergänzen den getesteten DB-05-Piloten, ersetzen ihn nicht. [Roadmap](ROADMAP.md#f17-lp--separates-github-projekt-für-sprachpakete--separate-github-project-for-language-packs).

Planned extension F17-LP: a separate GitHub project for installable language packs (proposed name `BetreuungsSystem-LanguagePacks`). German and English remain the core project's reference languages; machine keys remain language-independent. Packs contain locale identifiers, translations and version/compatibility metadata, import into the existing canonical MySQL database and do not create a separate personal-data store. Additional languages can be developed and released independently from the core project. Example packs: Arabic (ar), French (fr), Danish (da), Dutch (nl), and individual Slavic languages such as Russian (ru), Bulgarian (bg), Polish (pl), Ukrainian (uk) and Czech (cs). The separate repository and package importer are not implemented yet; they extend the tested DB-05 pilot rather than replacing it. [Roadmap](ROADMAP.md#f17-lp--separates-github-projekt-für-sprachpakete--separate-github-project-for-language-packs).

### Konkretisierungen / Refinements (23.12.2026)

R-01–R-06 in [Roadmap](ROADMAP.md): Hardware-Schreibfreigabe inkl. Ersatz/Rollover, App-gebundene QR-Freigabe (max. 60 Minuten), individueller Unterstützungsbedarf je Tätigkeit, fall-/zweckbezogene Einwilligung/Widerruf, offene Vorschläge nach sieben Tagen und noch ausstehender Anforderungskatalog. / Hardware write approval including backup/rotation, app-bound QR release (max. 60 minutes), task-specific support, case/purpose-bound consent/revocation, pending proposals after seven days, practitioner catalog outstanding. Bestehende Grundlagen 006/013/014 weiterverwenden. Neue Anforderungen sind spezifiziert, nicht implementiert oder getestet. Nur Dokumentation geändert: 15 Migrationen, 87 Tabellen, zuvor 13 bestandene Testgruppen bleiben unverändert. / Reuse existing foundations 006/013/014. New requirements specified, not implemented or tested. Documentation only; 15 migrations, 87 tables and previously passed 13 test groups unchanged.

**Externe Prüfung EXT-001 (23.12.2026):** DeepSeek bestätigt den Sprachmechanismus anhand Code und Testlogik, ohne eigene MySQL-Ausführung. CI #106 erneut über GitHub geprüft (success). Persistente Sprachpaket-Installation, Updates, Contract-CI, Vollständigkeit, RTL und Fachübersetzungen als offene F17-LP-Abnahmepunkte dokumentiert. Keine Änderung der Kennzahlen oder produktiven Sicherheit. / DeepSeek confirms locale mechanism by static code/test review, no independent MySQL run. GitHub CI #106 reverified successful. Persistent install/update, contract CI, completeness, RTL and domain translation remain F17-LP acceptance work. No change to metrics or production security. [Testhistorie / Test history](TESTHISTORIE.md).

## Nächste Prüfpunkte / Next review gates

1. **Datenbank / Database:** DB-10/11 (Grundrechte, Rechtsnormen/Fassungen, Geltungsbereich, Formularfelder, Prüfabdeckung / fundamental rights, provision versions, applicability, form fields and verification coverage) als aktueller Schwerpunkt vor Phase 3; zusätzlich / in addition: Akteurbindung, Dienstrollen und objektbezogene Lese-/Schreibrechte präzisieren; Historisierung, konkurrierende und rückwirkende Änderungen, Vertrags-/Kontokontext, vollständige Formularvalidierung sowie Audit und Aufbewahrung prüfen. / Verify actor binding, service roles, object-level authorization, history and concurrent/retroactive corrections, contract/account context, form validation, audit and retention.
2. **Backend / Backend:** realen API-Dienst, zentrale Autorisierung, Resolver und protokollierte Freigaben umsetzen; eindeutige Client-Konto-Zuordnung. / Implement the API service, central authorization, resolver, audited releases and verified client-account binding.
3. **Zugang / Access:** geschlossene Aufnahme, Passkeys und Hardware-Schlüssel, Sitzungs- und Gerätewiderruf, zugängliche Wiederherstellung; QR-Datenfreigabe getrennt vom QR-Login. / Closed enrollment, passkeys and hardware keys, session and device revocation, accessible recovery; separate QR data sharing from QR sign-in.
4. **Anwendung / Application:** vollständiges PDF-Mapping, dynamische barrierearme Weboberfläche, Änderungsanträge, anschließend mobile Erweiterungen und optionale KI. / Complete PDF mapping, accessible dynamic web UI, amendment requests, then mobile extensions and optional AI.
5. **Abnahme / Acceptance:** isolierte Integrationstests, Sicherheitsprüfung am Zielsystem, Wiederherstellung, Datenschutz und fachliche Freigabe mit fiktiven Daten. / Isolated integration tests, target-system security, restore, privacy and domain acceptance using fictional data.

Die dokumentierten Prüfpunkte sind keine bestätigten Laufzeitangriffe und kein Nachweis vollständiger Sicherheit. Erst der nachweisbare Testabschluss der jeweiligen Implementierung ändert ihren Status. / Review gates are neither confirmed runtime exploits nor evidence of complete security. Only demonstrated testing of the actual implementation changes its status.

## Dokumentationspflege / Documentation maintenance

Die einzige Startseite im Repository-Hauptverzeichnis ist [README.md](../README.md). Sie verlinkt die beiden gleichwertigen vollständigen Markdown-Dokumentationen [Deutsch](DOKUMENTATION_DE.md) und [English](DOCUMENTATION_EN.md). Beide Sprachfassungen bei jeder neuen Funktion, Migration oder relevanten Statusänderung gemeinsam im selben Commit aktualisieren und die README-Übersicht nachführen; Kennzahlen, Implementierungsstatus, Testbelege, Gliederung und Links abgleichen. / The single root entry page is README.md. It links to the two equivalent complete German and English Markdown documents. Update both language versions together in the same commit for each new feature, migration or relevant status change, and keep the README summary current; reconcile counts, implementation status, test evidence, structure and links.

Bei jeder neuen Migration oder Funktion im selben Commit Status, betroffene Fachbeschreibung, Datenwörterbuch, Roadmap, PAP und Testnachweis aktualisieren, soweit betroffen. Historische Meilensteine bleiben ausdrücklich als solche gekennzeichnet. / For each new migration or feature, update affected status, domain docs, dictionary, roadmap, flow and test evidence in the same commit. Historical milestones remain explicitly labeled.

Fehlschläge und übersprungene Tests bleiben einschließlich Ursachen, Korrektur-Commits und Nachtests in der [Testhistorie](TESTHISTORIE.md) dauerhaft nachvollziehbar. / Preserve failed and skipped tests, causes, fix commits and retests in the [test history](TESTHISTORIE.md).


## 31.12.2026 – APP-TPL-20261231 / Application template

**31.12.2026 – APP-TPL-20261231:** Ausführbare gemeinsame [Anwendungsschablone](ANWENDUNGSSCHABLONE_20261231.md): lokaler Aufruf ohne HTTP oder Loopback-HTTP; KI aus, Offline-Regeln, lokales Modell oder optional OpenAI. 12/12 neue Tests und 29/29 Original-Labortests bestanden; keine SQL-, Hardware- oder Produktivabnahme. Beide Arena-App-Archive unverändert erhalten.

**31 Dec 2026 – APP-TPL-20261231:** Executable common [application template](ANWENDUNGSSCHABLONE_20261231.md): direct local calls or loopback HTTP; AI off, offline rules, local model or optional OpenAI. 12/12 new and 29/29 original lab tests passed; no SQL, hardware or production acceptance. Both original Arena app archives preserved.

Nächster Schritt / Next step: SQL-Adapter mit Actor-Bindung und atomarer Freigabe; reale Provider und Hardware NOT_RUN. / SQL adapter with actor binding and atomic release; live providers and physical hardware NOT_RUN.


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
