# Entwicklungsplan / Development plan

**Aktualisierung / Update 31.12.2026:** [Projektstatus](PROJEKTSTATUS.md) · [Sicherheitslabor](SICHERHEITSLABOR_20261231.md) · [Parallele Anwendungsentwicklung](ANWENDUNGSMODULE_20261231.md). Phase 2B bleibt offen; PR #2/#3/#4 ungemergte Entwürfe. 29/29 Offline-Labortests lokal und in CI bestanden, keine produktive Sicherheitsabnahme. Frühere Zahlen/Datumsstände unten sind historische Nachweise. / Phase 2B pending; unmerged draft PRs #2/#3/#4. Offline lab tests passed, not production security acceptance. Earlier figures below are historical.

Stand / Snapshot: 22.12.2026 · Phase 2 implemented and tested; fachliche Abnahme / domain acceptance pending.

[Aktueller Stand / Current status](PROJEKTSTATUS.md). Die früheren Featurezahlen sind historische Ausbaustufen. / Earlier feature counts are historical milestones.

Grundsatz: Schritte getrennt umsetzen, testen und erst danach zum nächsten Schritt übergehen. Keine automatische Komplettumstellung der vorhandenen Anwendung.

| Schritt | Aufgabe | Abnahmekriterium |
| --- | --- | --- |
| 0 | Projektgrundlage, PORL, Herkunft, Bestandsanalyse dokumentieren | Dokumentation überprüfbar; keine ungeklärten Fremddateien veröffentlicht |
| 1 | Fachliches Datenmodell und Datenfluss verbindlich definieren | Fall-ID, Antrags-ID, Version, Gültigkeit und Importregeln sind eindeutig |
| 2 | MySQL-Schema und Migrationen mit fiktiven Datensätzen entwickeln | Fremdschlüssel, Eindeutigkeit, Konflikte und Historie automatisiert getestet |
| 3 | Python/FastAPI-Backend implementieren | Fallbezogene API mit serverseitiger Validierung und Transaktionen |
| 4 | Geschlossene Benutzerregistrierung, Einladung, Authentifizierung, MFA und Rollenmodell / Closed enrollment, invitation, authentication, MFA and roles | Nur vom Büro geprüfte aktive Konten; Fallzugriff und Widerruf geprüft / Office-verified active accounts only; case access and revocation tested |
| 5 | Eigenständige HTML-Module; fremde Dateien nur nach Freigabe / Independent HTML modules; third-party files only with authorization | Eigene Funktionen nachvollziehbar und getestet / Own functionality traceable and tested |
| 6 | VÄM/WBA-Import und PDF-Erstellung integrieren | Fehler B-001 bis B-003 durch Regressionstests abgedeckt |
| 7 | Betreutenportal und Statusverfolgung umsetzen | Fachlich korrekter, nachvollziehbarer Bearbeitungsstand |
| 8 | Browser-, Sicherheits-, Netzwerk- und Wiederherstellungstests / Browser, security, network and recovery tests | SEC-01 bis SEC-09 auf Zielsystem geprüft / SEC-01 through SEC-09 checked on target deployment |
| 9 | Freigabe und Pilotbetrieb entscheiden | Fachliche und organisatorische Freigaben geklärt |

## Optionale Features / Optional features

| Feature | Aufgabe / Task | Abnahmekriterium / Acceptance criterion |
| --- | --- | --- |
| F1 | Installierbare PWA nach Phase 7 / Installable PWA after phase 7 | Android- und iOS-Browsertests, sichere Anmeldung, fallbezogene Zugriffsprüfung / Android and iOS browser tests, secure sign-in, case-specific authorization |
| F2 | Eigenständige Android-/iOS-App bei Bedarf / Dedicated Android/iOS app if needed | Dieselbe abgesicherte API und separate mobile Sicherheitstests / Same secured API and separate mobile security tests |

| F4 | KI-Auskunft per API / LLM status assistant via API | Autorisierte Statusdaten, regelbasierter Fallback, kein KI-Schreibzugriff / Authorized status data, deterministic fallback, no AI write access |

Die Funktionen sind optional und setzen eine abgesicherte Serverbereitstellung voraus. / Features are optional and require secure server deployment.

## Kernfeature F3 / Core feature F3

Finanzübersicht und Geldanfragen gehören zum Hauptportal. Datenbank bereits in Phase 2 erweitert; fallbezogene Lese-/Schreib-API in Phase 3/4, Oberfläche in Phase 7. / Financial overview and funds requests belong to the core portal. Database extended in phase 2; case-authorized API in phase 3/4 and portal UI in phase 7.

Details zu F3: [Roadmap – Finanzübersicht und Geldanfrage / Financial overview and funds request](ROADMAP.md#feature-f3--finanzübersicht-und-geldanfrage--financial-overview-and-funds-request).

[KI-API / LLM API](KI_API.md) und [OpenAPI-Vertrag / OpenAPI contract](../api/openapi.json) für Phase 3.

## Nächster Schritt / Next step

Phase 1 ist abgeschlossen; Phase 2 umfasst 15 Migrationen, 87 Tabellen und 13 erfolgreiche MySQL-Testgruppen. Vor der produktiven Anwendung stehen fachliche Prüfung der DB-Regeln, zentrale API-Autorisierung, explizite Kontobindung, Dienstberechtigungen und vollständige Daten-/PDF-Resolver an. / Phase 1 is complete; phase 2 includes 15 migrations, 87 tables and 13 successful MySQL test groups. Before production, review database rules and implement central API authorization, explicit account binding, service grants and complete data/PDF resolvers.

Adrians ausdrücklich genehmigte HTML-Grundfassung ist [separat archiviert](../baseline/sozialhilfe-assistent-2.0/README.md); das übrige Testpaket bleibt privat. Eigenentwicklung und lokale Grundfassung bleiben unabhängig. / Authorized HTML baseline is separately archived; other test material remains private; local baseline and independent development stay separate.

## Kernfeature F5 / Core feature F5

Kontaktwege, Wohnort/Region, lokales Behördenverzeichnis und bestätigte Fall-/Antragszuständigkeit; Schema Phase 2, API und Rechte Phase 3/4, Portal Phase 7. / Contact channels, residence/region, local authority directory and confirmed case/application jurisdiction; schema phase 2, API and access phase 3/4, portal phase 7.

[Dokumentation / Documentation](../database/CONTACTS_REGIONS.md).

Verbindliches Sicherheitskonzept / Mandatory security architecture: [SICHERHEIT.md](SICHERHEIT.md).

## Kernfeature F6 / Core feature F6

Konfigurierbare Institutionentypen und versionierte Zusatzfelder in Phase 2 (Migration 005). Phase 3: generische Metadaten-API, kontrollierter Konfigurationsdienst, validierte Schreiboperationen und Modulschnittstellen. Phase 7: dynamische Formulare. Abnahme: neue unterstützte Kategorie und Feld ohne Änderung am Web-/Backendcode; Rechte, historische Werte und Audit bleiben intakt. / Configurable institution types and versioned custom fields in Phase 2 (migration 005). Phase 3: generic metadata API, controlled configuration service, validated writes and module interfaces. Phase 7: dynamic forms. Acceptance: add a supported category and field without web/backend code changes; permissions, history and audit remain intact.

[Dokumentation / Documentation](../database/INSTITUTIONS.md). [MySQL-Integration / MySQL integration](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51058167531) bestanden / passed.

## Kernfeature F7 – Gerichtliche Aufgabenbereiche und Modulfreigaben / Court duties and module activation

Migration 006: sieben Tabellen, insgesamt 38. 17 Aufgabenkreis-Kategorien, 24 Module; Beschluss, Einwilligungsvorbehalt, praktische Unterstützung sowie Büro-/Portalaktivierung und technische Fallrechte bleiben unabhängig. Neues Modul standardmäßig aus. / Migration 006: seven tables, 38 total. 17 scope categories, 24 modules; court decision, consent reservation, practical support, office/portal activation and technical case grants remain independent. Modules off by default.

[Dokumentation / Documentation](../database/GUARDIANSHIP_MODULES.md). [MySQL test](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51059212210) bestanden / passed. Abnahme: Gerichtsbeschluss mit Beleg und Verifikation, Supportmodus separat; zwei Schalter pro Modul, Fallrecht und Audit; keine automatische Rechtsänderung; neue Module über Katalog und überprüfte Adapter. / Acceptance: source-backed verified court order, separate support mode, two module toggles, case grant and audit; no automatic legal changes; new modules via catalog and reviewed adapters.

## Kernfeature F8 – Amtliche PDF-Formulare / Official PDF forms

Migration 007: sieben Tabellen (45 insgesamt), 18 initiale Formulargruppen und 17 semantische Datenschlüssel. Versionierte PDF-Vorlagen, exakte Dateihashes, Feldmapping, Freigabe/Widerruf je Büro, fallbezogene Eingabeversionen und erzeugte Dokumente. / Seven tables (45 total), 18 initial form families and 17 semantic data keys; versioned templates, exact hashes, field mapping, office-level approval/withdrawal, case-bound input revisions and generated documents.

[Dokumentation / Documentation](../database/PDF_FORMS.md). Historischer Stand 007. Seit 009 wurden 15 offizielle BA-PDFs lokal untersucht; 64 Zuordnungskandidaten, keine vollständige produktive Feldfreigabe. / Historical status 007. Since 009, 15 official BA PDFs have been examined locally; 64 mapping candidates, no complete production mapping.

Abnahme in Phase 6: zunächst echte HA/WBA-Dateien aus offizieller Quelle mit ausschließlich fiktiven Daten prüfen, danach VÄM/Anlagen sowie lokale SGB-XII- und andere Formulare. Neues kompatibles Formular durch geprüfte Konfiguration statt Codeänderung. / Phase 6 acceptance: verify actual official HA/WBA files with fictional inputs only, then VÄM, annexes, local SGB XII and other forms; compatible new forms via verified configuration rather than code changes.

## F9 – Verwaltung, Versicherungen und Steuererklärungen / Administration, insurance and tax returns

Migration 008: sechs zusätzliche Tabellen (51 insgesamt), 43 Institutionentypen, 86 Formulargruppen, 12 Fachbereiche, 27 rechtliche Referenztags, 29 semantische Datenschlüssel und 25 Module. Neue Arten, Rechtsgrundlagen, Formulare und Quellen werden konfiguriert; Rechts-Tags sind keine automatische Anspruchsprüfung. Jahresbezogene Steuerformulare müssen zum Antragsjahr passen. / Six additional tables (51 total), 43 institution types, 86 form families, 12 domains, 27 legal tags, 29 semantic keys and 25 modules. Configure additional types, laws, forms and sources; legal tags do not establish eligibility. Annual tax forms must match the application year.

[Dokumentation / Documentation](../database/ADMINISTRATION_TAX.md). [MySQL 8.4 – alle acht Migrationen und sieben Testgruppen bestanden / all eight migrations and seven test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51062434388). Historischer Stand 008; BA-PDF-Analyse folgte mit 009. Keine Steuerberechnung, ELSTER-Übermittlung oder externe Kontozugriffe. / Historical status 008; BA PDF analysis followed with 009. No tax calculation, ELSTER transmission or external account access.

Abnahme: neue Behördenart und Formular per Konfiguration ohne Schemaänderung; mehrere Institutionstypen, Fachbereiche und Rechtsgrundlagen frei zuordenbar; Steuerjahrkonflikt abgelehnt. Neue elektronische Funktionen erst nach Implementierung und Sicherheitsabnahme freigeben. / Acceptance: add a new category and form by configuration; flexible many-to-many tags; reject tax year mismatches. Enable new electronic functions only after implementation and review.

## F10 – Zentraler wiederverwendbarer Datenbestand / Canonical reusable client facts

Migration 010 ergänzt drei Tabellen (54 insgesamt) und geschützte Datenbankroutinen. 29 semantische Datenschlüssel mit expliziter Wiederverwendungsregel, typisierten und versionierten Werten, Herkunft und fachlicher Gültigkeit. Ein Wert kann manuell ohne PDF bestätigt oder aus einer genau zugeordneten Formularrevision übernommen werden. / Three tables (54 total) and guarded routines. 29 semantic keys with explicit reuse policies, typed versioned values, provenance and business validity. Confirm manually without a PDF or transfer from an exact mapped form revision.

[Dokumentation / Documentation](../database/REUSABLE_FACTS.md). Abnahme: gleicher Klient, nur passende Berechtigung und Kontext; verspätete ältere Daten verdrängen keinen aktuelleren gültigen Stand; unveränderte historische Formulare. / Acceptance: same client, matching rights and context; late older input cannot displace a newer effective value; historical forms unchanged. Backend/GUI und vollständiger Formular-Resolver ausstehend; keine automatische Übernahme, keine neuen Berechtigungen durch einen Formularwert. / Backend/UI and complete form resolver pending; no automatic reuse or grants from a form value.


## Erweiterungen 011–014 / Extensions 011–014

- 011–012: Profil, Hilfenetz, Leistungen, Gesundheit, Verträge, Konten, Aufgaben und gerichtliche Neuaufnahme; 76 Tabellen. / Profile, care network, benefits, health, contracts, accounts, tasks and intake; 76 tables. [Details](../database/CLIENT_PROFILE_INTAKE.md).
- 013: Datenschutz-/Schweigepflichtprüfungen, Vertragsidentität, geprüfte Formularübernahme und Konfliktbegründung; 81 Tabellen. / Privacy and disclosure reviews, contract identity, checked form transfer and conflict rationale; 81 tables. [Details](../database/PRIVACY_TRANSFER_CONSISTENCY.md).
- 014: Logische Falladressen, typisierte QR-Ziele, empfängergebundene Token-Hashes, Widerruf und Ereignisse; 86 Tabellen. / Logical case addresses, typed QR targets, recipient-bound token hashes, revocation and events; 86 tables. [Details](../database/QR_REFERENCE_ADDRESSES.md).

[MySQL 8.4: 14 migrations, 12 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049). Keine produktive API oder Sicherheitsabnahme / No production API or security acceptance.

## Geplante Folgeschritte / Planned follow-up

F14 QR-Anmeldung, F15 betreutenseitige Änderungsanträge (7 Tage, keine automatische Übernahme), F16 Hardware-Schlüssel und F17 dynamische Sprachverwaltung: siehe [Roadmap](ROADMAP.md). Physisch separater Datenbankserver, geschlossene Registrierung, Geräte-/Sitzungsverwaltung, Weboberfläche und mobile App bleiben Zielarchitektur. / Cross-device sign-in, client amendment requests (seven days, no auto-approval), hardware keys and dynamic locales: see roadmap. Separate physical database host, closed enrollment, device/session management, web UI and mobile app remain target architecture.


## English phase overview

0. Establish project, license, origin and baseline analysis (complete).
1. Define logical identity, relationships, time validity and import rules (approved for implementation).
2. Implement and test MySQL migrations with fictional records (15 migrations and 13 test groups passed; domain acceptance pending).
3. Implement FastAPI, transactional services and canonical data resolver.
4. Implement office-controlled enrollment, account/client association, authentication, sessions, MFA and per-case rights.
5. Implement independent HTML modules; third-party source only after explicit release.
6. Complete import, field mapping, PDF generation, validation and regression coverage for B-001–B-003.
7. Deliver accessible portal, status tracking, dynamic forms, review and amendment workflows.
8. Test browser, backend, database rights, network, security and restore at the actual target deployment.
9. Decide pilot/production release only after domain, technical, operational and privacy acceptance.


## Verbindlicher nächster Arbeitsabschnitt / Next work stage

Die bisherige Datenbankbasis wird als Phase 2A geführt (001–014, 86 Tabellen, 12 erfolgreiche Testgruppen). Phase 2B enthält DB-01–DB-09 mit noch offenen Datenbankerweiterungen und fachlicher Abnahme. Diese Unterteilung konkretisiert die bisherige Phase 2; sie ändert weder SQL noch bestehende Phasennummern. / Existing database baseline is phase 2A. Phase 2B contains open database extensions and domain acceptance in DB-01–DB-09. This subdivision clarifies phase 2 without changing SQL or existing phase numbers.

Reihenfolge / Order: DB-01–DB-09 nach Abhängigkeiten einzeln bearbeiten → Phase 3 API/Resolver → Phase 4 geschlossener Zugang → Phase 5 UI-Bausteine → Phase 6 PDF → Phase 7 Portal → Phase 8 getrennte Server/Sicherheit/Abnahme → Phase 9 Pilot. / Work through database packages by dependency, then API/resolver, access, UI components, PDF, portal, deployment/acceptance, pilot.

Neue Featurebezeichnungen / New or clarified feature IDs: F11 profile/intake (SQL 011–012), F12 privacy/checked transfer (SQL 013), F13 QR references (SQL 014), F14 QR sign-in, F15 amendment requests, F16 hardware authentication, F17 multilingual support, F18 deployment, F19 transparency/office workflows, F20 archive and operational continuity. See [requirements matrix](ANFORDERUNGEN.md) and [roadmap](ROADMAP.md). Keine neue Funktion gilt durch Dokumentation als implementiert. / Documentation alone does not implement a feature.

## Testtransparenz / Test transparency

Fehlschläge und übersprungene Tests bleiben einschließlich Ursachen, Korrektur-Commits und Nachtests in der [Testhistorie](TESTHISTORIE.md) dauerhaft nachvollziehbar. / Preserve failed and skipped tests, causes, fix commits and retests in the [test history](TESTHISTORIE.md).
Bei einem Fehlschlag zuerst Ursache eingrenzen, Korrektur versionieren und vollständigen relevanten Nachtest ausführen; bis dahin keine Abnahme. / On failure, isolate the cause, version the fix and rerun the relevant full test suite before acceptance.

## DB-05 – Sprachpilot / Locale pilot

Migration 015 ist ein geprüfter DB-05-Teilschritt: `supported_locales` (eine neue Tabelle), Locale-Fremdschlüssel statt DE/EN-ENUM in `labels` und `users.preferred_locale`, View `localized_labels` mit deutschem Fallback. 35 russische Systembegriffe ergänzen die bisherigen je 35 deutschen und englischen Werte (105 Übersetzungsdatensätze). Der technische Schlüssel und der fiktive Fall bleiben unverändert. Bulgarisch wurde rein als temporärer Datensatz im Test hinzugefügt und zurückgerollt. Weitere zweisprachige Fachkataloge, vollständige UI/API-Lokalisierung und fachlich geprüfte Übersetzungen bleiben offen. [Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

Migration 015 is a tested partial DB-05 increment: `supported_locales` (one new table), locale foreign keys replacing DE/EN ENUMs in `labels` and `users.preferred_locale`, and the `localized_labels` view with German fallback. 35 Russian system labels extend the existing 35 German and 35 English entries (105 translations). The machine key and fictional case remain unchanged. Bulgarian was added as a temporary test record and rolled back. Remaining bilingual domain catalogs, full UI/API localization and professionally reviewed translations are pending. [Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

**Nachtrag 26.12.2026 / Update:** [SA-DB-01–06](../database/SOCIAL_ASSISTANCE.md) vor SQL-Fachmigrationen mit dem Berufsbetreuer abstimmen. Optionaler Import-/Exportadapter in Phase 3/5/6, fachliche Module und UI nach verifizierter Datenbasis. / Clarify domain requirements before SQL changes; optional adapter in phases 3/5/6, modules/UI after validated data foundation.


## 31.12.2026 – Sicherheitsorientierter paralleler Entwicklungsplan / Security-first parallel plan

Zuerst verbindliche Actor-/Sitzungsbindung und minimale Rechte, anschließend revisionsgebundene Hardwarefreigaben, Audit, F15/F16, QR und API. Parallel isolierte Anwendungsprototypen APP-P01–06 nach [separatem Plan](ANWENDUNGSMODULE_20261231.md). Kein Phasenabschluss, keine Produktivfreigabe. / Prioritize actor/session binding, least privilege, operation/revision-bound releases, audit, F15/F16 and QR/API. Independent synthetic prototypes may proceed in parallel; no stage completion claimed.
