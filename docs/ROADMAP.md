# Roadmap – BetreuungsSystem

Stand: 22.12.2026 · Phase 0 abgeschlossen, Phase 1 zur Umsetzung freigegeben; Phase 2: 14 Migrationen, 86 Tabellen, 12 MySQL-Testgruppen bestanden; fachliche Abnahme offen / Phase 1 approved for implementation; Phase 2: 14 migrations, 86 tables, 12 MySQL test groups passed; review pending.

[Verbindliche Statusübersicht / Current project status](PROJEKTSTATUS.md) · [Architektur / Architecture](ARCHITEKTUR.md)

Frühere Zahlen bei einzelnen Features sind historische Meilensteine, nicht der aktuelle Gesamtbestand. / Earlier feature counts are historical milestones, not the current inventory.

Ziel: Die Entwicklung erfolgt schrittweise. Jede Phase besitzt einen überprüfbaren Abschluss. Erst danach wird die nächste Phase begonnen. Fehlgeschlagene Prüfungen führen zurück zur jeweiligen Implementierungsphase. Keine festen Termine, bevor Aufwand und Voraussetzungen geklärt sind.

## Entwicklungsablauf

```mermaid
flowchart TD
    Start([Projektstart]) --> P0["0 · Projektgrundlage und Lizenz – abgeschlossen"]
    P0 --> P1["1 · Fachliches Datenmodell und Datenfluss – freigegeben / approved"]
    P1 --> Q1{"Fall-ID, Antrags-ID, Gültigkeit und Versionen eindeutig?"}
    Q1 -- Nein --> P1
    Q1 -- Ja --> P2["2 · MySQL-Schema und Migrationen – Test bestanden / test passed"]
    P2 --> Q2{"Integrität, Historie und Importkonflikte getestet?"}
    Q2 -- Nein --> P2
    Q2 -- Ja --> P3["3 · Python/FastAPI-Backend"]
    P3 --> Q3{"API, zentraler Datenresolver und Transaktionen getestet?"}
    Q3 -- Nein --> P3
    Q3 -- Ja --> P4["4 · Geschlossener Benutzerkreis, MFA und Fallberechtigungen / Closed enrollment, MFA and case permissions"]
    P4 --> Q4{"Zugriffstrennung nachgewiesen?"}
    Q4 -- Nein --> P4
    Q4 -- Ja --> G{"Adrians Freigabe zur Übernahme vorhanden?"}
    G -- Nein --> W["Freigabe abwarten; unabhängige Entwicklung möglich"]
    W --> P5["5 · Eigenständige HTML-Module / Independent HTML modules"]
    G -- Ja --> P5
    P5 --> P6["6 · Vollständiges PDF-Mapping, Import und Renderer"]
    P6 --> Q6{"PDF-Feldzuordnung, Wiederverwendung und Regressionstests bestanden?"}
    Q6 -- Nein --> P6
    Q6 -- Ja --> P7["7 · Weboberfläche, dynamische Formulare und Betreutenportal"]
    P7 -. Optionales Feature / Optional feature .-> M1["F1 · Installierbare PWA / Installable PWA"]
    M1 --> M2{"Native App erforderlich? / Native app needed?"}
    M2 -- Ja / Yes --> M3["F2 · Android / iOS App"]
    M2 -- Nein / No --> M4["Mobile Sicherheits- und Funktionstests / Mobile security and functional tests"]
    M3 --> M4
    P7 --> F3["F3 · Finanzübersicht und Geldanfrage / Financial overview and funds request"]
    F3 --> F3T["Fachliche und Zugriffstests / Domain and access tests"]
    F3T --> P8
    P3 -. Geplante Schnittstelle / Planned interface .-> F4["F4 · KI-Auskunft / LLM status assistant"]
    F4 --> F4T["Read-only API, Fallback und Sicherheitstests / fallback and security tests"]
    F3T --> P8["8 · Browser-, Sicherheits- und Wiederherstellungstests"]
    P8 --> Q8{"Abnahmekriterien erfüllt?"}
    Q8 -- Nein --> Fix["Fehler beheben und betroffene Phase erneut testen"]
    Fix --> P8
    Q8 -- Ja --> P9["9 · Freigabe und Pilotbetrieb entscheiden"]
    P9 --> End([Pilotbetrieb nach Freigabe])
    classDef done fill:#d1fae5,stroke:#15803d,color:#14532d
    classDef next fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    class P0 done
    class P1 next
```

## Fortschrittsübersicht

- [x] 0 – Repository, Lizenz, Analyse und Projektplanung
- [x] 1 – Fachliches Datenmodell und Datenfluss / Data model and flow
- [ ] 2 – MySQL-Schema und Migrationen (14 Migrationen und 12 Testgruppen bestanden; fachliche Abnahme offen / review pending)
- [ ] 3 – Python/FastAPI-Backend und zentraler Datenresolver / Backend and canonical data resolver
- [ ] 4 – Authentifizierung und Rollenmodell
- [ ] 5 – Eigenständige HTML-Module; Adrians Material nur nach Freigabe / Independent HTML modules; Adrian’s materials only with authorization
- [ ] 6 – Import, vollständige PDF-Feldzuordnung und automatische Befüllung / Import, full field mapping and automated PDF filling
- [ ] 7 – Dynamische Weboberfläche, gemeinsame Dateneingabe, Formularvorschau und Betreutenportal / Dynamic web UI, shared data entry, preview and client portal
- [ ] 8 – System-, Sicherheits- und Wiederherstellungstests
- [ ] 9 – Freigabe und Pilotbetrieb

English phase sequence: 0 project foundation (complete), 1 domain model (approved), 2 MySQL implementation (tested, acceptance pending), 3 backend and data resolver, 4 authentication/authorization, 5 independent HTML modules, 6 complete PDF mapping/rendering, 7 web portal, 8 security/system/restore tests, 9 release and pilot decision. No fixed release dates. Independent development is not blocked by third-party publication consent.

## Optionale Erweiterung: Mobile App / Optional extension: Mobile app

- [ ] F1 – Installierbare Progressive Web App (PWA) für Android und iOS / Installable Progressive Web App for Android and iOS.
- [ ] F2 – Native Android- und iOS-App bei Bedarf / Native Android and iOS app if needed.
- [ ] Mobile Abnahmetests / Mobile acceptance tests.

**Abhängigkeiten / Dependencies:** Phase 3 (API), Phase 4 (Authentifizierung und Fallberechtigungen), Phase 7 (Betreutenportal) sowie ein sicher betriebener Server mit HTTPS. / Phases 3 (API), 4 (authentication and case permissions), 7 (client portal), and a securely operated HTTPS server.

**Funktionsumfang / Scope:** Antragsstatus, sichere Dokumentenübermittlung, Kommunikation, Termine und Fristen, optionale Push-Benachrichtigungen. / Application status, secure document transfer, communication, appointments and deadlines, optional push notifications.

Webportal und mobile Clients nutzen dieselbe API. Kein direkter Zugriff der App auf MySQL; keine vertraulichen Inhalte in Push-Nachrichten oder standardmäßig im Offline-Cache. Mobile Funktionen werden vor ihrer eigenen Freigabe gesondert geprüft. / The web portal and mobile clients share the same API. No direct app access to MySQL; no confidential content in push notifications or default offline cache. Mobile features require separate acceptance testing before release.

Die Erweiterung blockiert nicht den Pilotbetrieb der Webanwendung. / This extension does not block the web application pilot.

## Kernfeature F3 – Finanzübersicht und Geldanfrage / Financial overview and funds request

Betreute mit eingeschränktem oder fehlendem selbstständigem Zugriff auf ihr Konto können über das Portal (später auch über die App) eine für ihren Fall freigegebene Finanzübersicht einsehen und eine Geldanfrage direkt an das zuständige Betreuungsbüro senden. Die Funktion ist auch für andere betreute Personen optional verfügbar, soweit die jeweilige Berechtigung vorliegt.

Clients with limited or no independent access to their bank account can view an authorized financial overview in the portal (and later in the app) and submit a funds request directly to their assigned care office. The feature may also be enabled for other clients where permitted.

- Freigegebener Kontostand bzw. verfügbares Budget mit Zeitpunkt, Quelle und Hinweis auf Aktualität / Authorized balance or available budget with timestamp, source and freshness indicator.
- Anfrage mit Betrag, Währung, Begründung und optional gewünschtem Datum / Request with amount, currency, reason and optional requested date.
- Fallbezogene Weiterleitung an das zuständige Büro / Case-specific routing to the assigned office.
- Statusverlauf: eingereicht, in Prüfung, Rückfrage, genehmigt, abgelehnt, Auszahlung bestätigt oder zurückgezogen / Status history: submitted, under review, inquiry, approved, rejected, payment confirmed or withdrawn.
- Rückmeldung des Büros und optional Benachrichtigung ohne vertraulichen Inhalt / Office response and optional notification without sensitive contents.
- Genehmigung und tatsächliche Auszahlung strikt trennen; keine automatische Überweisung und kein Bankzugriff im ersten Inkrement / Keep approval and actual disbursement strictly separate; no automatic transfer or bank access in the first increment.
- Fallbezogene Lese-/Schreibrechte, keine Einsicht in fremde Konten; Änderungs- und Entscheidungshistorie revisionsfähig protokollieren / Case-specific read/write access, no access to other accounts; traceable change and decision history.

**Voraussetzungen / Dependencies:** Phase 3 (API), Phase 4 (Berechtigungen / authorization), Phase 7 (Portal), ergänzendes Finanzdatenmodell und fachliche Abnahme / extended financial data model and domain review.

**Abnahme / Acceptance:** Fiktive Anfragen werden nur an die zuständige Stelle geleitet; nicht berechtigte Nutzer bleiben ausgeschlossen; Statusänderungen und tatsächliche Auszahlungsbestätigungen werden eindeutig unterschieden. / Fictional requests are routed only to the assigned office; unauthorized users are excluded; status changes and actual disbursement confirmations are distinct.

F3 ist jetzt Bestandteil des Hauptprojekts; Zugriff bleibt fallbezogen freischaltbar. Die [Datenbankmigration und Dokumentation / database migration and documentation](../database/FINANCE.md) sind angelegt; der [Integrationstest](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51054896932) wurde bestanden. / F3 is now a core project feature; access remains case-specific. Database migration and documentation are in place; integration test passed.

## Feature F4 – KI-Auskunft / LLM status assistant

In Phase 3 wird eine autorisierte Auskunfts-API entworfen, mit regelbasiertem Fallback und optionalem LLM-Adapter. Keine automatischen Geldentscheidungen oder externen Übertragungen vertraulicher Daten ohne geklärte Freigabe. / Phase 3 includes an authorized information API with deterministic fallback and optional LLM adapter. No automated funds decisions or external transfers of confidential data without established authorization.

- [KI-API-Dokumentation / LLM API documentation](KI_API.md)
- [OpenAPI-Schnittstellenvertrag / OpenAPI interface contract](../api/openapi.json)

## Kernfeature F5 – Kontakte, Regionen und Behörden / Core feature F5 – contacts, regions and authorities

Phase 2: Datenmodell für mehrere Kontaktwege, Wohnsitzhistorie, Bundesländer und lokale Behörden, ausdrückliche Fall-/Antragszuordnung mit Quellen- und Gültigkeitsangaben. / Phase 2: data model for multiple contact channels, residence history, federal states and local authorities, explicit case/application assignment with source and validity.

Phase 3/4: autorisierte Pflege und Suche; Phase 7: Anzeige und Auswahl durch berechtigte Nutzer. Behördendirectory aus verifizierten offiziellen Quellen gesondert aufbauen. / Phase 3/4: authorized management and search; phase 7: display and selection for authorized users. Build authority directory separately from verified official sources.

[Kontakte und Regionen / Contacts and regions](../database/CONTACTS_REGIONS.md)

## Verbindliche Sicherheit / Mandatory security gate – S1

Keine öffentliche Selbstregistrierung. Nur geprüfte und vom Büro eingeladene Betreute mit aktiver persönlicher Fallzuordnung; separat autorisierte Mitarbeiter. Öffentlich ausschließlich notwendiger HTTPS-Einstieg oder VPN, interne MySQL-/Backend-/Admin-Ports nicht veröffentlichen. Authentifizierung, Fallberechtigungen für jede Operation, MFA, Sitzungswiderruf und reale Netzwerkprüfung sind vor Freigabe Pflicht. / No public self-registration. Only verified office-invited clients with active personal case mapping and separately authorized staff. Expose only necessary HTTPS entry or VPN; keep MySQL/backend/admin ports private. Authentication, per-operation case authorization, MFA, revocation and real network tests are release gates.

[Verbindliches Sicherheitskonzept und SEC-01–SEC-09 / Mandatory security architecture and acceptance tests](SICHERHEIT.md).

## Phase 2 – in Prüfung / Under review

[Datenmodell](DATENMODELL.md) und [Modellprüfung](PHASE1_TESTFAELLE.md) liegen zur gemeinsamen Abnahme vor. Die Umsetzung wurde freigegeben. Die [Datenbankdokumentation / database documentation](../database/README.md) liegt vor; der [MySQL-Integrationstest](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51052677906) wurde bestanden. Fachliche Abnahme offen. / Integration test passed; review pending.

### Aufgaben

1. Entitäten und Beziehungen definieren: Benutzer, Betreute, Fälle, Anträge, Änderungsereignisse, Dokumente, Status.
2. Fallidentität von behördlichen Aktenzeichen trennen.
3. Erfassungs-, Import- und Gültigkeitszeitpunkt getrennt modellieren.
4. Historische Datenstände, Duplikate, Rückdatierungen und Konflikte definieren.
5. Beispieldatensätze mit fiktiven Daten durchspielen.
6. Datenmodell gemeinsam überprüfen und anschließend in Phase 2 umsetzen.

Der eigentliche [Programmablaufplan für die Datenverarbeitung](PAP.md) konkretisiert die gewünschte Laufzeitlogik. Details der Abnahmekriterien stehen im [Entwicklungsplan](ENTWICKLUNGSPLAN.md).

## Kernfeature F6 – Konfigurierbare Institutionen und modulare Erweiterung / Configurable institutions and modular extension

- Phase 2: Migration 005, Typenkatalog, versionierte Felddefinitionen/Auswahlwerte und fall-/antragsgebundene Zusatzwerte. / Type catalog, versioned field definitions/options and case/application-bound values.
- Phase 3: Metadaten-API, autorisierter Konfigurationsdienst, transaktionale Schreiboperationen und kontrollierte Modul-/Adapter-Schnittstellen. / Metadata API, authorized configuration service, transactional writes and controlled module/adapter interfaces.
- Phase 7: Web/App-Formulare aus Metadaten rendern; neue Typen und unterstützte Felder ohne Codeänderung; neue Module über definierte Schnittstellen. / Render Web/app forms from metadata; add supported types/fields without code changes; new modules via defined interfaces.
- Sicherheitsabnahme: keine frei ausführbare Konfiguration; Rechte- und Versionsprüfung, Audit, vertrauliche Daten getrennt von Metadaten. / Security gate: no executable configuration; permission/version validation and audit; confidential values separate from metadata.

[Details / Details](../database/INSTITUTIONS.md).

## Kernfeature F7 – Gerichtliche Aufgabenbereiche und Modulfreigaben / Court duties and module activation

Migration 006: sieben Tabellen, insgesamt 38. 17 Aufgabenkreis-Kategorien, 24 Module; Beschluss, Einwilligungsvorbehalt, praktische Unterstützung sowie Büro-/Portalaktivierung und technische Fallrechte bleiben unabhängig. Neues Modul standardmäßig aus. / Migration 006: seven tables, 38 total. 17 scope categories, 24 modules; court decision, consent reservation, practical support, office/portal activation and technical case grants remain independent. Modules off by default.

[Dokumentation / Documentation](../database/GUARDIANSHIP_MODULES.md). [MySQL test](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51059212210) bestanden / passed.

- Phase 2: Datenbasis und Änderungsverlauf implementiert / Database foundation and history implemented.
- Phase 3/4: authentifizierte, fallbezogene Konfigurations- und Freigabe-API, Berechtigungsmatrix, Audit, strikte Modulprüfung auch für LLM/App / Authenticated case-scoped configuration API, action permission matrix, audit, strict module enforcement including LLM/apps.
- Phase 7: individuell konfigurierbare Modulansicht mit getrennten Schaltern und Aufgabenkreis-/Unterstützungsformularen / Individual module view with independent switches and scope/support forms.
- Phase 8: Modul aus = kein Zugriff über API, UI, App oder KI; Ausnahme gesetzlich erforderliche Auskunftswege separat; keine automatische rechtliche Beschränkung / Off = no module access via API, UI, app or AI; independent legally required access channels; no automatic legal restriction.

## Kernfeature F8 – Amtliche PDF-Formulare / Official PDF forms

Migration 007: sieben Tabellen (45 insgesamt), 18 initiale Formulargruppen und 17 semantische Datenschlüssel. Versionierte PDF-Vorlagen, exakte Dateihashes, Feldmapping, Freigabe/Widerruf je Büro, fallbezogene Eingabeversionen und erzeugte Dokumente. / Seven tables (45 total), 18 initial form families and 17 semantic data keys; versioned templates, exact hashes, field mapping, office-level approval/withdrawal, case-bound input revisions and generated documents.

[Dokumentation / Documentation](../database/PDF_FORMS.md). Keine realen PDF-Dateien importiert, noch keine Feldzuordnungen für Behörden-PDFs verifiziert. / No actual PDFs imported or real PDF mappings verified yet.

- Phase 2: Katalog, Felddefinitionen, Versions- und Freigabemodell / Catalog, mappings, version and approval model.
- Phase 3/6: kontrollierter Import offizieller PDFs, isolierte Format-/Integritätsprüfung, Mapping-Editor, Stammdatenresolver und typisierte/bedingte Validierung, AcroForm-/Overlay-Renderer, visuelle Regressionstests / Controlled official PDF import, isolated integrity and format checks, mapping editor, data resolver and typed conditional validation, rendering and visual regression tests.
- Phase 7: berechtigte Eingabe und Vorschau; keine automatische Unterschrift/Übermittlung / Authorized input and preview; no automatic signature or dispatch.
- Phase 8: Versionswechsel, Zuständigkeit, unberechtigte Eingaben, Überläufe, fehlende Pflichtfelder, Widerruf, Dokumentrechte und sichere Speicherung testen / Test version changes, jurisdiction, unauthorized inputs, overflows, required fields, withdrawal, document rights and storage.

[MySQL 8.4: alle sieben Migrationen und sechs Testgruppen bestanden / all seven migrations and six test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51061403900).

## F9 – Verwaltung, Versicherungen und Steuererklärungen / Administration, insurance and tax returns

Migration 008: sechs zusätzliche Tabellen (51 insgesamt), 43 Institutionentypen, 86 Formulargruppen, 12 Fachbereiche, 27 rechtliche Referenztags, 29 semantische Datenschlüssel und 25 Module. Neue Arten, Rechtsgrundlagen, Formulare und Quellen werden konfiguriert; Rechts-Tags sind keine automatische Anspruchsprüfung. Jahresbezogene Steuerformulare müssen zum Antragsjahr passen. / Six additional tables (51 total), 43 institution types, 86 form families, 12 domains, 27 legal tags, 29 semantic keys and 25 modules. Configure additional types, laws, forms and sources; legal tags do not establish eligibility. Annual tax forms must match the application year.

[Dokumentation / Documentation](../database/ADMINISTRATION_TAX.md). [MySQL 8.4 – alle acht Migrationen und sieben Testgruppen bestanden / all eight migrations and seven test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51062434388).

- Phase 2: offene Fach-, Rechts-, Institutions- und Quellenkataloge, Steuerjahrprüfung / Open domains, legal tags, multi-institution and source catalogs, tax year check.
- Phase 3/6: kontrollierter Import, Formularsuche, feld- und jahresspezifische Validierung, modulare Verwaltungs-/Versicherungsadapter. Steuerunterlagen zunächst nur vorbereiten und prüfen. / Controlled import, form discovery, field/year validation, modular administration and insurance adapters. Tax initially preparation/review only.
- Zukunft: ERiC-Adapter separat nach Herstellerregistrierung, Rechts-/Sicherheitsprüfung, Test und ausdrücklicher Übermittlungsfreigabe. / Future ERiC adapter only after registration, legal/security review, tests and explicit submission authorization.

## Erste echte PDF-Integration / First actual PDF integration (22.12.2026)

Migration 009: 93 Formulargruppen, weiterhin 51 Tabellen. 15 amtliche Jobcenter-PDFs (Stand 10/2026) lokal unverändert heruntergeladen und technisch analysiert; 1.341 tatsächliche PDF-Felder und 64 erste Zuordnungskandidaten. HA/WBA mit je acht fiktiven Feldern ausgefüllt und geprüft. Ein PDF (SV) wegen eingebetteter Datei blockiert. Keine dritte Seite oder Original-PDF-Datei im öffentlichen Repository; privater Originaldatei-Import über Skript. / 93 form families, still 51 tables. 15 original official PDFs downloaded and inspected locally, 1,341 actual fields and 64 initial mapping candidates. HA/WBA tested with eight fictional inputs each; SV blocked due to embedded attachment. Public repo contains no PDF binaries; local import via script.

[Details / Details](../forms/README.md). [MySQL 8.4: neun Migrationen und acht Testgruppen bestanden / nine migrations and eight test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51064264110). Keine produktive Vorlagenfreigabe, vollständige Zuordnung oder Übermittlung. / No production template approvals, complete mapping or submission.

## F10 – Zentraler wiederverwendbarer Datenbestand / Canonical reusable client facts

Migration 010 ergänzt drei Tabellen (54 insgesamt) und geschützte Datenbankroutinen. 29 semantische Datenschlüssel mit expliziter Wiederverwendungsregel, typisierten und versionierten Werten, Herkunft und fachlicher Gültigkeit. Ein Wert kann manuell ohne PDF bestätigt oder aus einer genau zugeordneten Formularrevision übernommen werden. / Three tables (54 total) and guarded routines. 29 semantic keys with explicit reuse policies, typed versioned values, provenance and business validity. Confirm manually without a PDF or transfer from an exact mapped form revision.

[Dokumentation / Documentation](../database/REUSABLE_FACTS.md). Backend/GUI und vollständiger Formular-Resolver ausstehend; keine automatische Übernahme, keine neuen Berechtigungen durch einen Formularwert. / Backend/UI and complete form resolver pending; no automatic reuse or grants from a form value.

- Phase 2: semantische Datenreihen und bestätigte Revisionen, Quelle, Gültigkeit, Kontext und Fallrechte / Semantic series and confirmed revisions, provenance, validity, context and case grants.
- Phase 3/6: authentifizierter Resolver für passende Datenreihen, explizite Bestätigung, aktuelle Kandidaten, Aktualitätsprüfung, keine Schattenstammdaten; typisierte Übernahme in neue Formulare / Authenticated resolver, explicit confirmation, current candidates, freshness checks, no shadow records; typed reuse in new forms.
- Phase 7: wiederverwendbare Stammdaten erfassen, Vorschläge und Herkunft anzeigen, nur fehlende/geänderte Werte abfragen / Capture reusable facts, show suggestions and provenance, ask for missing/changed data only.

[MySQL 8.4: alle zehn Migrationen und neun Testgruppen bestanden / all ten migrations and nine test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066365735).

## Verbindlicher Meilenstein M-PDF-UI – Automatische Datenübernahme und Weboberfläche / Mandatory milestone: automatic data reuse and web UI

**Status (22.12.2026): offen / pending.** Datenbankgrundlage implementiert und getestet: 86 Tabellen, 14 Migrationen, 12 erfolgreiche MySQL-Testgruppen, 29 semantische Wiederverwendungsregeln (27 aktiv). 15 amtliche Jobcenter-PDFs lokal geprüft, 1.341 tatsächliche PDF-Felder und 64 erste Zuordnungskandidaten; noch nicht vollständig gemappt. / Database foundation implemented and tested; full mapping and runtime pending.

### Phase 3 – Backend und Datenresolver / Backend and data resolver
- [ ] Authentifizierte API für zentrale Eingabe, Bestätigung, Änderung und Wiederverwendung von Daten ohne PDF-Zwang. / Authenticated API for independent data entry, confirmation, updates and reuse without PDF creation.
- [ ] Aktuell gültigen Wert je Person, Fall, Institution, Zeitraum und semantischem Schlüssel auflösen; Herkunft, Aktualität, Version und Rechte prüfen. / Resolve latest valid value with matching person, case, institution, period and semantic key; validate provenance, freshness, version and grants.
- [ ] Bereits bestätigte Formularwerte übernehmen, neue Werte explizit bestätigen; keine ungeprüfte Übernahme fremder Daten oder historischer Werte; keine Schattenstammdaten. / Reuse verified prior form values, explicitly confirm new facts, block wrong-person/stale data, avoid redundant master records.

### Phase 6 – Vollständige PDF-Integration / Complete PDF integration
- [ ] Fehlende amtliche Vorlagen priorisiert importieren (insbesondere VÄM, weitere Jobcenter-Anlagen, Sozialamt/SGB XII, Arbeitsagentur, Krankenkassen, Rentenversicherung, Steuerformulare und weitere Institutionen); tatsächliche Quellen, Versionen und Prüfsummen verifizieren. / Prioritize missing official templates and verify sources, versions and hashes.
- [ ] Sämtliche Felder je geprüfter Vorlage klassifizieren: wiederverwendbarer semantischer Schlüssel, antragsspezifische Eingabe, Wiederholungsgruppe/Mehrfachperson, Auswahlfeld, berechnete Angabe, Behördenfeld, Unterschrift oder technisch nicht unterstütztes Feld. / Classify every field in each verified template: shared fact, application-specific input, repeated/multi-person group, choice, calculated value, authority field, signature or unsupported.
- [ ] Unterstützte Antragstellerfelder vollständig und versionsgenau zuordnen; Pflichtfelder, Abhängigkeiten, Auswahlwerte, Datentypen, Formate und Sonderfälle verifizieren. Nicht zuordenbare oder gesperrte Felder eindeutig ausweisen, nicht raten oder automatisch befüllen. / Fully map supported applicant fields per version; verify conditions, choices and formats; explicitly report unmapped/blocked fields instead of guessing.
- [ ] Automatische Befüllung über zentralen Datenresolver und AcroForm-/Overlay-Renderer implementieren; PDF-Vorschau, logische Feldwerte und Druckdarstellung testen. Original-PDF unverändert erhalten. / Implement automatic filling using central resolver and renderer; test data and rendered output; preserve original PDF.

### Phase 7 – Weboberfläche / Web UI
- [ ] Dynamische zweisprachige Formulare aus geprüften Felddefinitionen erzeugen; Daten nur einmal erfassen, vorhandene aktuelle Angaben anzeigen und nur fehlende/geänderte Werte nachfragen. / Render bilingual forms from verified definitions, capture data once, show valid existing values and ask for missing/changed values only.
- [ ] Autorisierte Betreuer- und Betreutenansichten mit Modulfreigabe, Datenherkunft, Konflikthinweisen, Vorschau, Korrektur und ausdrücklicher Bestätigung implementieren. / Authorized guardian and client views with module access, provenance, conflicts, preview, corrections and confirmation.
- [ ] Keine direkte MySQL-Anbindung aus Browser/App; dieselbe geschützte API für Web, App und KI. / No direct browser/app MySQL connection; use same protected API for web, app and AI.

### Verbindliche Abnahme / Mandatory acceptance gate (Phase 8)
- [ ] Für jede zur Nutzung freigegebene PDF-Version: 100 % Feldinventar klassifiziert, sämtliche unterstützten Antragstellerfelder fachlich korrekt zugeordnet oder ausdrücklich mit nachvollziehbarem Grund blockiert; keine stillen Lücken. / For each released PDF version, 100% of inventoried fields classified and every supported applicant field correctly mapped or explicitly blocked with reason; no silent omissions.
- [ ] Einmal bestätigte fiktive Daten im HA erfassen, WBA und mindestens eine weitere institutionsübergreifende Vorlage ohne erneute Eingabe derselben gültigen, berechtigten Fakten befüllen; anschließend Änderung eines Wertes testen: neue Anträge nutzen den neuen gültigen Wert, alte Dokumente und Formularrevisionen bleiben unverändert. / Enter fictional facts once, reuse in HA/WBA and at least one other institution template, test updates and immutable old documents.
- [ ] Fehlende, abgelaufene, widerrufene, widersprüchliche und unberechtigte Daten sowie fremde Personen, falsche Zeiträume, veraltete PDF-Versionen und nicht unterstützte Felder sicher behandeln. / Fail safely for missing, expired, withdrawn, conflicting, unauthorized, wrong-person/period/version and unsupported values.
- [ ] Regressionstest, Browser-/PDF-Ausgabetest, Sicherheitsabnahme und dokumentierte Freigabe mit ausschließlich fiktiven Entwicklungsdaten; keine automatische Unterschrift oder Übermittlung. / Regression, browser/PDF output and security tests, documented release using fictional development data only; no automatic signature or dispatch.

**Abhängigkeit / Dependency:** Phase 9 (Pilotbetrieb) erst nach erfolgreicher Abnahme dieses Meilensteins für den festgelegten Pilot-Formularumfang. Erweiterung des Formularbestands erfolgt anschließend mit derselben Prüfung je neuer Version. / Pilot release requires this milestone for the agreed pilot scope; future forms require the same review per version.


## Erweitertes Profil und Neuaufnahme / Extended profile and onboarding

Migrationen 011–012: 22 zusätzliche Tabellen (76 insgesamt); 16 erweiterbare Aufnahmefragekategorien. Ärzte, Hilfenetz, Einrichtungen, Beschäftigung, Sozialleistungen, GdB/Pflegegrad, Haushalt, Aufgaben, Korrespondenz, Verträge und Buchungen sowie gerichtliche Neuaufnahme und notwendige Empfängerprüfung. / 22 additional tables (76 total): profile, care network, employment, benefits, disability and care grade, household, office workflows, contracts, ledger and court appointment intake.

[Zweisprachige Spezifikation und Aufnahme-PAP / Bilingual specification and intake flow](../database/CLIENT_PROFILE_INTAKE.md).

- [ ] Backend: geprüfte PDF/OCR-Kandidaten, aktuelle Fakten und offene Fragen ermitteln; individuellen PDF-Aufnahmebogen und Portalformular generieren. / Verified PDF/OCR candidates, current facts, missing questions and individual PDF/portal intake forms.
- [ ] Empfängerkandidaten nach gültigem Aufgabenkreis und tatsächlicher Zuständigkeit, Nachweis minimieren, manuell freigeben, sicheren Versand protokollieren; keine pauschale Ausweisweitergabe. / Candidate recipients by effective scope and actual jurisdiction, minimal proof, human approval, secure dispatch evidence.
- [ ] Datenschutz, Lese- und Schreibrechte je Fachbereich, transaktionale Auditierung, Verschlüsselung, Aufbewahrung, Backup und Wiederherstellung testen. / Test privacy, domain access, transactional audit, encryption, retention, backup and recovery.


[MySQL 8.4 – 12 Migrationen angewendet und 10 Testgruppen bestanden / 12 migrations applied and 10 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070138301) (22.12.2026). Ausschließlich fiktive Testdaten; keine Produktions- oder Datenschutzabnahme. / Fictional test data only; no production or privacy acceptance.


## Datenschutz und geprüfte Übernahme / Privacy and checked transfer (Migration 013)

Fünf zusätzliche Tabellen (81 insgesamt). Getrennte Datenschutzhinweise, fallbezogene Einwilligungs-/Schweigepflichtprüfung, Versicherungsvertragsidentität und transaktionale Feldübernahme mit Konfliktbegründung und Ausgabesperre. / Five additional tables (81 total): notice evidence, disclosure review, policy identity and transactional field copy, conflict rationale and output guard. 29 Wiederverwendungsregeln, 27 aktiv; Policen-/Schadennummern generisch deaktiviert, bis der konkrete Vertrags-/Schadenkontext geprüft werden kann. / 29 reuse rules, 27 active; unsafe generic policy/claim keys disabled.

[Zweisprachige Spezifikation, PDF-Anlage und PAP / Bilingual specification, PDF annex and flow](../database/PRIVACY_TRANSFER_CONSISTENCY.md).

- [ ] Rechtlich geprüfte Datenschutzhinweise und separate freiwillige Einwilligungs-/Schweigepflichtentbindung als dynamische PDF-Anlage, Nachweiserfassung und aktuelle Widerrufs-/Geltungsprüfung vor jeder Weitergabe. / Reviewed privacy information, separate optional consent/release PDF annex, evidence and per-disclosure validity/revocation checks.
- [ ] Zielkontext für Versicherungsvertrag, versichertes Objekt, Schadenfall, Behörden und Zeiträume eindeutig binden; Abweichungen anzeigen, Pflichtbegründung erfassen und freigeben, offene Konflikte nicht exportieren. / Bind exact insurance contract, insured object, claim, authority and period; show differences, require rationale, approve and block unresolved output.
- [ ] Vollständige Feld-/Format-/Pflichtfeldprüfungen, UI, Berechtigungs- und Regressionstests mit fiktiven Daten. / Full mapping, format and required field checks, UI, permissions and regression tests with fictional data.


[MySQL 8.4 – 13 Migrationen und 11 Testgruppen erfolgreich / 13 migrations and 11 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51071248690) (22.12.2026). Fiktive Testdaten; kein produktiver Betrieb und keine rechtliche/Datenschutzabnahme. / Fictional test data only; no production or legal/privacy acceptance.


## Logische Datenadressen und QR-Referenzen / Logical data addresses and QR references (Migration 014)

Fünf zusätzliche Tabellen (86 insgesamt): interne Falladressen, typisierte aktuelle oder historische Ziele, empfängergebundene Zufallsreferenzen (nur Hash gespeichert), Widerruf und Einlösungsprotokoll. / Five additional tables (86 total): logical case aliases, typed current/pinned targets, recipient-bound random references (hash only), revocation and redemption history.

[Zweisprachige Spezifikation und PAP / Bilingual specification and flow](../database/QR_REFERENCE_ADDRESSES.md).

- [ ] QR-Symbol nach Standard ISO/IEC 18004 lokal/serverseitig generieren, E-Mail-Link und Kamera/PWA/App anbinden; nur zufällige Referenzen ohne personenbezogene Daten. / Render standard QR locally/server-side, email link and camera/PWA/app integration; opaque random references only.
- [ ] Authentifizierte API-Auflösung, MFA, Rechteprüfung bei jedem Zugriff, Widerruf/Ablauf, Rate-Limit, kein Token-Logging, Updateformular und Konsistenzprüfung. / Authenticated API redemption, MFA, per-request rights, expiry/revocation, rate limits, no token logging, update form and consistency check.
- [ ] Erweiterbare Fachziele, historische Vergleichsansicht, rechtlich geprüfte Aufbewahrungs-/Archiv-/Löschregeln, Backup/Restore, Sicherheitstest. / Extensible domain targets, historical comparison, reviewed retention/archive/deletion rules, backup/recovery, security acceptance.


[MySQL 8.4 – 14 Migrationen und 12 Testgruppen erfolgreich / 14 migrations and 12 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) (22.12.2026). Fiktive Testdaten; noch keine produktive API/App oder Sicherheitsabnahme. / Fictional test data only; no production API/app or security acceptance yet.


## F14 – Geräteübergreifender QR-Login / Cross-device QR sign-in (Security)

**Geplant / Planned** — getrennt von QR-Datenreferenzen; keine Eigenbau-Kryptografie und keine Anmeldung allein per Telefonnummer. / Separate from QR data references; no custom authentication cryptography and no phone-number-only login.

- [ ] Geschlossene Kontoanlage durch das Betreuungsbüro; Identität prüfen, WebAuthn-Passkey registrieren, Wiederherstellungsverfahren und alternative zugängliche Authentifizierung anbieten. / Office-authorized enrollment, identity verification, WebAuthn passkey registration, accessible recovery and alternative authentication.
- [ ] FIDO2/WebAuthn Cross-Device Authentication implementieren: Browser/OS zeigt standardisierten QR-Code, Smartphone nutzt die registrierte Passkey-Anmeldung und lokale Benutzerverifikation (PIN/Biometrie), Browser/Server prüft Challenge, Origin, RP-ID, Signatur und UV; Bluetooth-Nähe nach Plattformstandard. / Browser/OS standard QR, phone passkey and local user verification, server verifies challenge, origin, RP ID, signature and UV; platform proximity checks. Do not copy a proprietary UI; use platform-native authentication.
- [ ] Datenmodell im Authentifizierungs-Backend: Account–Credential-Zuordnung (öffentlicher Schlüssel, Credential-ID, relevante Flags/Status), kurzlebige serverseitige Challenge mit Browsersitzungs- und Zweckbindung, verbraucht/abgelaufen, Sessions (nur gehashte Referenzen sofern zutreffend), Widerruf, Audit. Keine biometrischen Rohdaten, private Schlüssel oder SMS-Codes in der DB. / Account–credential binding, short-lived browser- and purpose-bound challenges, session registry, revocation and security audit. No raw biometrics, private keys or SMS codes stored.
- [ ] QR-Login erst nach expliziter Benutzerverifikation; mit neuen Geräten, verlorenen Geräten, Challenge-Replay, Phishing, fremden Konten, Session-Fixation, Ablauf, parallelen Einlösungen und Widerruf testen. Nach jeder Anmeldung unabhängig Fall- und Modulrechte prüfen. / Verify user, test replay, phishing, wrong accounts, lost devices, session fixation, expiration, concurrent redemption and revocation; re-check case/module privileges independently.
- [ ] Telefonnummer nur Kontakt-/optional verifizierte Registrierungsinformation; SMS höchstens separat risikogeprüfte Alternative, nicht alleinige Konto-Wiederherstellung oder sicherer Identitätsnachweis. / Phone number for contact or optional registration verification, SMS only as separately risk-reviewed fallback, not sole account recovery or identity proof.

```mermaid
flowchart TD
 A[Browser: Anmeldung / Sign in] --> B[WebAuthn Challenge + Plattform QR / platform QR]
 B --> C[Smartphone scannt / scans]
 C --> D{Passkey und lokale Verifikation / Passkey and user verification}
 D -- Nein / No --> E[Ablehnung / Deny]
 D -- Ja / Yes --> F[Signatur und Challenge serverseitig prüfen / Verify assertion]
 F --> G{Korrekt, zugelassen, nicht verbraucht? / Valid, authorized, fresh?}
 G -- Nein / No --> E
 G -- Ja / Yes --> H[Neue sichere Browsersitzung / New secure browser session]
 H --> I[Fall- und Modulrechte pro Request prüfen / Case and module authorization]
```

Quellen / References: [FIDO Alliance – Passkeys and Cross-Device Authentication](https://fidoalliance.org/passkeys-2/), [NIST SP 800-63B-4 – restricted telephone authentication](https://pages.nist.gov/800-63-4/sp800-63b.html).

Status: Planung, keine Authentifizierungsimplementierung in dieser Änderung; 14 SQL-Migrationen und 86 Tabellen bleiben unverändert. / Planning only, no authentication implementation in this change; 14 SQL migrations and 86 tables remain unchanged.


## F15 – Änderungsanträge betreuter Personen / Client amendment requests

**Geplant / Planned.** Ein authentifizierter, berechtigter Klient schlägt eine Änderung geschützter Stammdaten vor; der verbindliche Wert bleibt bis zur ausdrücklichen Entscheidung unverändert. Separate Vorschlagsdaten, Bezug zur bisherigen Revision, Zeitstempel, Benachrichtigung, Begründung und protokollierte Entscheidung; nach Genehmigung neue Faktenrevision. Sieben Tage Bearbeitungsfenster; Ablauf/Eskalation ist fachlich noch festzulegen, keine automatische Übernahme. / An authenticated authorized client proposes changes to protected master data; the canonical value remains unchanged until explicit approval. Separate proposal, base-revision link, timestamps, notification, rationale and logged decision; approval creates a new revision. Seven-day review window; expiry/escalation rules are unresolved, no automatic approval.

## F16 – Hardware-gebundener Betreuerzugang / Hardware-backed guardian access

**Geplant / Planned.** Registrierter kryptografischer Sicherheitsschlüssel, nicht bloß eine kopierbare USB-Datei; getrennte fachliche Verwaltung und technische Systemadministration. Zeitlich begrenzte Sitzung, erneute Authentifizierung für sensible Vorgänge, kontrollierter Widerruf und Wiederherstellung. Hardwarestandard und Intervalle werden vor Umsetzung festgelegt. / Registered cryptographic security key rather than a copyable USB file; separate domain administration from system administration; bounded sessions, step-up for sensitive actions, controlled revocation and recovery. Hardware standard and intervals TBD. Siehe / See [Security](SICHERHEIT.md).

## F17 – Dynamische Mehrsprachigkeit / Dynamic multilingual support

**Geplant / Planned.** Bestehende DE/EN-Kataloge und feste Locale-Werte schrittweise um ein erweiterbares Übersetzungsmodell ergänzen. Technische Schlüssel und fachliche Daten bleiben sprachunabhängig. Neue Sprachen (z. B. Bulgarisch, Türkisch, Arabisch, Ukrainisch und Französisch) benötigen geprüfte Übersetzungen, Fallbacks, Layout- und Eingabetests; kein paralleler personenbezogener Datenbestand. / Extend existing DE/EN catalogs and fixed locale values with an extensible translation model. Machine keys and business records remain language-independent. Additional languages require reviewed translations, fallbacks and layout/input tests; no duplicate personal data stores.
