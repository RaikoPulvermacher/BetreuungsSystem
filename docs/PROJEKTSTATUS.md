# Projektstatus / Project status

Stand / Snapshot: 22.12.2026 · Datenbankphase 2 / Database phase 2 · Entwickler / Developer: Destiny Rai-Ko Pulvermacher · PORL 1.0.

**Deutsch:** Eigenständiges Bottom-up-Projekt für rechtliche Betreuung. Ziel ist eine zentrale, organisationsbezogene Datenhaltung mit individuellen Fallrechten und verständlicher Beteiligung betreuter Personen. Die Datenbank ist bereits implementiert und integriert getestet; die Anwendung als Ganzes ist noch nicht betriebsfähig. Adrians Original-Testpaket ist nicht Bestandteil dieses Repositorys.

**English:** Independent bottom-up project for legal guardianship. The goal is a canonical, organization-scoped data store with individual case permissions and accessible client participation. The database is implemented and integration-tested; the complete application is not operational yet. Adrian's original test package is not part of this repository.

## Bestandszahlen / Inventory

| Kennzahl / Metric | Stand / Current snapshot |
| --- | ---: |
| SQL-Migrationen / SQL migrations | 14 |
| Tabellen / Tables | 86 |
| Trigger / Triggers | 119 |
| Gespeicherte Prozeduren / Stored procedures | 11 |
| SQL-Funktionen / SQL functions | 2 |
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
| MySQL-Testgruppen im erfolgreichen Integrationslauf / MySQL test groups in successful integration run | 12 |

Referenz / Evidence: [Migrations](../database/migrations), [tests](../tests/mysql), [OpenAPI draft](../api/openapi.json), [PDF manifest](../forms/ba_2026_10_manifest.json), [MySQL 8.4 CI run](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049), tested commit `f0bcc5a22bd99ae89dd57578e8f442258d7ae860`. Die Kennzahlen beziehen sich auf das Schema bis 014, nicht auf einen produktiven Datenbestand. / Counts describe the schema through 014, not a production deployment.

## Historische Testbilanz / Historical test record

Auswertung 23.12.2026 / Review 23 Dec 2026: 103 historische Workflow-Läufe, 93 erfolgreich, 10 fehlgeschlagen; in allen zehn Läufen scheiterte der Migrationsschritt, der Konsistenztest wurde jeweils übersprungen. / 103 historical workflow runs, 93 successful, 10 failed; migration failed in each of the ten runs, consistency tests skipped. Drei Fehlergruppen mit erfolgreichen Nachtests, letzter geprüfter Volllauf [#103](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574). / Three incident groups with successful retests, latest reviewed full run [#103](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574). Details: [Test- und Fehlerhistorie / Test and failure history](TESTHISTORIE.md). Keine neue Testausführung / No new test run.

**Erneuter vollständiger Test – 23.12.2026, 12:07–12:08 MEZ:** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) erfolgreich, MySQL 8.4.13, 14/14 Migrationen und 12/12 Testgruppen bestanden (Original-Joblog geprüft). Der getestete SQL-/Teststand ist identisch mit dem aktuellen Hauptzweig; seit dem geprüften Commit `43afa725` wurden nur Dokumentationsdateien geändert. Alle zehn historischen Fehlermeldungen sind nun direkt aus den Logs bestätigt: MySQL 1064 (42000). Keine neue SQL-Korrektur nötig; die drei bereits vorgenommenen Korrekturen und ihre Vorher-/Nachher-Details sind in der Testhistorie dokumentiert. Keine Aussage über noch nicht implementierte Funktionen oder vollständige Produktionssicherheit.

**Full repeat test – 23 Dec 2026, 11:07–11:08 UTC:** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) succeeded, MySQL 8.4.13, 14/14 migrations and 12/12 test groups passed (original job log reviewed). The tested SQL/test code is identical to the current main branch; only documentation changed since tested commit `43afa725`. All ten historical error messages are now confirmed directly from logs: MySQL 1064 (42000). No new SQL fix was needed; the three earlier fixes and their before/after details are documented in the test history. No claim about unimplemented features or complete production security.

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
| Änderungsanträge betreuter Personen / Client amendment requests | Geplant; sieben Tage als Bearbeitungsfenster, Ablaufregel offen / Planned; seven-day review window, expiry rule unresolved |
| Weitere Sprachen / Additional languages | Technische Schlüssel und DE/EN vorhanden; dynamische Erweiterung noch ausstehend / Machine keys and DE/EN present; dynamic expansion pending |
| Sicherheits-, Datenschutz-, Betriebs- und fachliche Abnahme / Security, privacy, operational and domain acceptance | Offen; keine Produktivfreigabe / Pending; no production release |

## Erledigt und nächste Datenbankphase / Delivered and next database phase

**2A erledigt im dokumentierten Umfang / 2A delivered within documented scope:** SQL 001–014, 86 Tabellen und 12 erfolgreiche Testgruppen. **2B offen / 2B pending:** Datenbankergänzungen und fachliche Abnahme der Arbeitspakete DB-01–DB-09; insbesondere Konto-/Gerätebindung, Kontext, Korrekturen, Änderungsanträge, Sprachmodell, Authentifizierungsmetadaten, Audit/Archiv und weitere QR-/Benachrichtigungsziele. / Database extensions and domain acceptance: account/device binding, context, corrections, amendment proposals, locales, authentication metadata, audit/archive, additional QR/notification targets.

[Anforderungsmatrix / Requirements traceability](ANFORDERUNGEN.md) · [Roadmap mit Arbeitspaketen / Roadmap with work packages](ROADMAP.md). F11–F13 bezeichnen bestehende SQL-Erweiterungen; F14–F20 trennen geplante/teilweise vorhandene Endfunktionen. / F11–F13 are existing SQL increments; F14–F20 distinguish planned or partial end-user functionality.

## Nächste Prüfpunkte / Next review gates

1. **Datenbank / Database:** Akteurbindung, Dienstrollen und objektbezogene Lese-/Schreibrechte präzisieren; Historisierung, konkurrierende und rückwirkende Änderungen, Vertrags-/Kontokontext, vollständige Formularvalidierung sowie Audit und Aufbewahrung prüfen. / Verify actor binding, service roles, object-level authorization, history and concurrent/retroactive corrections, contract/account context, form validation, audit and retention.
2. **Backend / Backend:** realen API-Dienst, zentrale Autorisierung, Resolver und protokollierte Freigaben umsetzen; eindeutige Client-Konto-Zuordnung. / Implement the API service, central authorization, resolver, audited releases and verified client-account binding.
3. **Zugang / Access:** geschlossene Aufnahme, Passkeys und Hardware-Schlüssel, Sitzungs- und Gerätewiderruf, zugängliche Wiederherstellung; QR-Datenfreigabe getrennt vom QR-Login. / Closed enrollment, passkeys and hardware keys, session and device revocation, accessible recovery; separate QR data sharing from QR sign-in.
4. **Anwendung / Application:** vollständiges PDF-Mapping, dynamische barrierearme Weboberfläche, Änderungsanträge, anschließend mobile Erweiterungen und optionale KI. / Complete PDF mapping, accessible dynamic web UI, amendment requests, then mobile extensions and optional AI.
5. **Abnahme / Acceptance:** isolierte Integrationstests, Sicherheitsprüfung am Zielsystem, Wiederherstellung, Datenschutz und fachliche Freigabe mit fiktiven Daten. / Isolated integration tests, target-system security, restore, privacy and domain acceptance using fictional data.

Die dokumentierten Prüfpunkte sind keine bestätigten Laufzeitangriffe und kein Nachweis vollständiger Sicherheit. Erst der nachweisbare Testabschluss der jeweiligen Implementierung ändert ihren Status. / Review gates are neither confirmed runtime exploits nor evidence of complete security. Only demonstrated testing of the actual implementation changes its status.

## Dokumentationspflege / Documentation maintenance

Die einzige Startseite im Repository-Hauptverzeichnis ist [README.md](../README.md). Sie verlinkt die beiden gleichwertigen vollständigen Markdown-Dokumentationen [Deutsch](DOKUMENTATION_DE.md) und [English](DOCUMENTATION_EN.md). Beide Sprachfassungen bei jeder neuen Funktion, Migration oder relevanten Statusänderung gemeinsam im selben Commit aktualisieren und die README-Übersicht nachführen; Kennzahlen, Implementierungsstatus, Testbelege, Gliederung und Links abgleichen. / The single root entry page is README.md. It links to the two equivalent complete German and English Markdown documents. Update both language versions together in the same commit for each new feature, migration or relevant status change, and keep the README summary current; reconcile counts, implementation status, test evidence, structure and links.

Bei jeder neuen Migration oder Funktion im selben Commit Status, betroffene Fachbeschreibung, Datenwörterbuch, Roadmap, PAP und Testnachweis aktualisieren, soweit betroffen. Historische Meilensteine bleiben ausdrücklich als solche gekennzeichnet. / For each new migration or feature, update affected status, domain docs, dictionary, roadmap, flow and test evidence in the same commit. Historical milestones remain explicitly labeled.

Fehlschläge und übersprungene Tests bleiben einschließlich Ursachen, Korrektur-Commits und Nachtests in der [Testhistorie](TESTHISTORIE.md) dauerhaft nachvollziehbar. / Preserve failed and skipped tests, causes, fix commits and retests in the [test history](TESTHISTORIE.md).
