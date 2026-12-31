# Anforderungen und Umsetzungsnachweis / Requirements and implementation traceability

**Aktualisierung / Update 31.12.2026:** [Projektstatus](PROJEKTSTATUS.md) · [Sicherheitslabor](SICHERHEITSLABOR_20261231.md) · [Parallele Anwendungsentwicklung](ANWENDUNGSMODULE_20261231.md). Phase 2B bleibt offen; PR #2/#3/#4 ungemergte Entwürfe. 29/29 Offline-Labortests lokal und in CI bestanden, keine produktive Sicherheitsabnahme. Frühere Zahlen/Datumsstände unten sind historische Nachweise. / Phase 2B pending; unmerged draft PRs #2/#3/#4. Offline lab tests passed, not production security acceptance. Earlier figures below are historical.

Stand / Snapshot: 22.12.2026 · Grundlage: ausführliche Projektbeschreibung und unabhängige Bewertungsaufgaben von Destiny Rai-Ko Pulvermacher. / Source: the developer's extended project description and assessment brief.

Diese Matrix erfasst die Anforderungen der Abschnitte 1–28 der Projektbeschreibung. Bewertungsfragen 29–30 sind keine zusätzlichen Funktionen, sondern Prüfkriterien. Keine neue Implementierung oder rechtliche/Sicherheitsabnahme wird behauptet. / This matrix covers project-description sections 1–28. Assessment questions 29–30 are evaluation criteria, not additional functionality. No new implementation or legal/security acceptance is claimed.

**Status / Legend:** DB = SQL-Grundlage implementiert / implemented SQL foundation; TEST = dokumentierte Prüfung des bezeichneten Umfangs / documented test of stated scope; TEIL/PART = Teilimplementation / partial; PLAN = dokumentiertes Ziel / planned; OFFEN/OPEN = Entscheidung oder Prüfung ausstehend / decision or validation pending.

Basisnachweis / Baseline evidence: [14 SQL migrations](../database/migrations), [12 MySQL test groups](../tests/mysql), [successful MySQL 8.4 CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049), [current inventory](PROJEKTSTATUS.md). SQL-Tests sind keine vollständigen Anwendungstests. / SQL tests are not full application tests.

## Anforderungen aus der Projektbeschreibung / Requirements from the project description

| Abschnitt / Section | Anforderung / Requirement | Bereits erreicht / Delivered | Noch offen / Remaining work | Roadmap |
| --- | --- | --- | --- | --- |
| 1 | Eigenständige Entwicklung, getrennt von Adrians Projekt / Independent development | Dokumentation, PORL 1.0, getrennte Herkunft / documented origin and license | HTML-Grundfassung ausdrücklich per E-Mail freigegeben und separat archiviert; übriges Paket privat / HTML baseline explicitly authorized by email and separately archived; other test material private ([Nachweis / evidence](../baseline/sozialhilfe-assistent-2.0/README.md)) | 0, 5 |
| 2 | Bottom-up | 001–014, Fachmodell, Tests / DB and tests | Phasenweise Abnahme und Dokumentationspflege / phased acceptance and documentation | 2–9 |
| 3 | Zentraler Datenbestand, stabile Identität / Canonical data, stable identity | DB: organizations, clients, cases, users, memberships | Eindeutige geprüfte Konto-Person-Bindung, keine unkontrollierten Kopien / verified account-client binding, no uncontrolled copies | 2B, 3, 4 |
| 4 | Redundanz und Synchronisationsfehler reduzieren / Reduce duplication and sync errors | DB: Relationen, Fakten und Historie / relations, facts and history | Resolver, Kontextprüfungen, Regression und echte Importlogik / resolver, context checks, import regression | 2B, 3, 6 |
| 5 | Verifizierbarer Entwicklungsstand / Verifiable status | 87 Tabellen, 15 Migrationen, 13 erfolgreiche Testgruppen / 87 tables, 15 migrations, 13 successful groups | Messwerte und Tests bei Änderungen nachführen / maintain evidence | Alle / all |
| 6 | MySQL, Python/FastAPI, Web, PWA/App | DB + OpenAPI-Entwurf / DB + contract draft | Backend, Web, mobile Anwendungen, Systemtests / backend, web, mobile, system tests | 3–9, F1–F2 |
| 7 | Konfigurierbare Institutionen und Zusatzfelder / Configurable institutions and fields | DB: 005, 008; 43 Arten, versionierte Felddefinitionen / types and versioned definitions | Metadaten-API, Options-/Pflichtfeldprüfung, dynamische Eingabemaske / metadata API, validation, dynamic UI | F5–F6, 3, 7 |
| 8 | Modulare Freigaben / Modular activation | DB: 006/008; 25 Module, fallbezogene Ereignisse / 25 modules, case events | Modulkonfiguration und Durchsetzung pro API/App/LLM; neue Adapter / configuration, enforcement and adapters | F7, 3, 7, 8 |
| 9 | Gerichtliche Aufgabenbereiche getrennt von Rechten / Court duties separate from permissions | DB: 006/012; 17 Kategorien, Beschluss, Unterstützung / 17 categories, court orders and support | Verifizierter Beschluss- und Freigabeablauf, keine technische Ableitung zusätzlicher Rechtsmacht / verified workflow, no automatic legal authority | F7, 3, 7 |
| 10 | Bestätigte Fakten wiederverwenden / Reuse verified facts | DB: 010/013; 29 Regeln, 27 aktiv / policies | Feld-, Zeit-, Quellen-, Konto-/Vertragskontext und sensible Lese-/Transferrechte vervollständigen / complete context and authorization | F10, 2B, 3, 6 |
| 11 | Gültigkeit unabhängig von Importzeit / Effective time independent of import | DB/TEST: lineare Antragshistorie, separate Faktenrevisionen / linear application chain, separate fact revisions | Rückwirkende Korrekturen und Parallelkonflikte mit expliziter Entscheidung; Retry wartender Importe / correction and concurrency decisions, pending import retries | 2B, 3, 6 |
| 12 | Formular-/Antragsverwaltung / Forms and applications | DB/TEST: 007–010/013; 93 Familien, 15 lokale BA-PDFs, 1,341 Felder, 64 Kandidaten / families, inspected PDFs, fields, candidates | Vollständige geprüfte Zuordnung, Pflichtfelder, Renderer, Vorschau, Freigabe, Versand nur mit bestätigter Aktion / complete mapping, validation, output, release and verified submission | F8–F10, 6–7 |
| 13 | Mehrsprachigkeit / Multilingual support | TEIL: DE/EN/RU, dynamischer Systemsprachkatalog 015, technische Schlüssel / dynamic system locale registry and machine keys | Erweiterbare Sprachkataloge, Fallbacks, Übersetzungen, separates Sprachpaket-Repository, Rechtsraum separat / extensible catalogs, fallbacks, translations, separate language-pack repository, jurisdiction separate | F17/F17-LP, 2B, 3, 7 |
| 14 | Transparenz für betreute Personen / Client transparency | DB: Anträge, Status, Dokumente, Nachrichten, Finanzübersicht, Aufgaben / applications, status, documents, messages, finance, tasks | Autorisierte Ansichten, Kontakte, Benachrichtigungen, Aktualitätsanzeige, zugängliche Oberfläche / authorized views, notices, freshness, accessible UI | F3, F19, 3, 7 |
| 15 | Änderungsanträge / Amendment requests | PLAN: F15; noch keine allgemeine Vorschlagstabelle / no general proposal table | Baseline-Revision, sieben Tage, Benachrichtigung, Konfliktprüfung, Entscheidung, keine Autoübernahme; nach sieben Tagen offen halten / base revision, seven-day window, notification, conflict review, decision, no auto-approval, retain pending after seven days | F15, 2B, 3, 7 |
| 16 | Minimale öffentliche Angriffsfläche / Minimal public exposure | PLAN: Sicherheitskonzept; einzelne DB-Rechteprüfungen / security design, some DB permission checks | Dienstkonten, Berechtigungsprüfung, abgesicherte Schnittstellen und Exporte / service accounts, authorization, secure interfaces/exports | S1, 2B–4, 8 |
| 17 | Physische Servertrennung / Physical server separation | PLAN | Separater MySQL-Host, geschützte Dokumentablage, API-Host noch zu entscheiden, Webserver austauschbar / separate DB host, protected documents, API placement TBD, replaceable web host | F18, 8 |
| 18 | Netzwerk / Network | PLAN: öffentlicher HTTPS-Einstieg, internes DB-/API-Netz / public HTTPS, private DB/API | Testinstallation, Firewall für IPv4/IPv6, interne TLS-/Dienstidentität, private Administration; kein öffentliches SQL/SSH / deployment, firewall, authenticated encrypted internal links, private admin | F18, S1, 8 |
| 19 | Geschlossene Benutzerregistrierung / Closed enrollment | TEIL: Benutzer-/Fall- und Mitgliedschaftsschema; keine produktive Provisionierung / account/case membership schema, no production provisioning | Geprüfte Identität, Konto-/Gerätebindung, Einladung, Widerruf, Alternative ohne Smartphone / verified identity, account/device binding, invite, revocation, accessible fallback | 2B, 4, F14 |
| 20 | QR-Login / QR sign-in | PLAN: F14 | Standardbasierte Challenge und Geräte-/Benutzerverifikation, Sitzung, Replay-/Phishing-Tests; unabhängig von QR-Referenzen / standard challenge, verification, session, tests; separate from data references | F14, 4, 8 |
| 21 | Logische QR-Datenreferenzen / Logical QR data references | DB/TEST: 014, fünf Tabellen, 256-Bit-Token mit Hash, Empfängerbindung, Nutzungsgrenzen, Widerruf, Ereignisse / five tables, hashed token, recipient, limits, revocation, events | API und Darstellung; eindeutige aktuelle/feste historische Ziele, fall- und objektbezogene Rechte / API, display, current/pinned targets, case-object rights | F13, 3, 7, 8 |
| 22 | Gezielte QR-Informationsfreigabe / Targeted QR information sharing | TEIL: 014 unterstützt Fall, Antrag, Fakt, Vertrag / supports case, application, fact, contract | Spezifische Finanz-, Termin-, Dokument- und weitere Zieladapter; keine umfassenden Datenbankrechte, keine sensiblen Daten im QR / target adapters; no broad access or sensitive QR payload | F13, 3, 7, 8 |
| 23 | Smartphone-App | PLAN: F1–F2 | Registrierte Nutzer, QR, Status, Nachrichten, Änderungsanträge, Sprache, Benachrichtigung und Geräteverwaltung; keine dauerhafte Schattenkopie / enrolled users, QR, statuses, messages, proposals, locale, notifications, devices; no shadow copy | F1–F2, 4, 7–8 |
| 24 | Hardwaregebundene Betreuer-Authentifizierung / Hardware-backed guardian authentication | PLAN: F16 | Kryptografischer Schlüssel, Registrierung, sensible Aktionen erneut bestätigen, Widerruf, Wiederherstellung; Intervalle offen / key enrollment, step-up, revocation, recovery; timing TBD | F16, 4, 8 |
| 25 | Fachliche Administration / Domain administration | TEIL: Rollen, Fallrechte, Module / roles, case grants, modules | Büroverwaltung für Personen, Geräte, Rollen, gerichtliche Aufgaben, Vorschläge und QR-Freigaben; kein öffentliches OS-/SQL-Root / office controls; no public OS/SQL root | 3–4, 7, F18–F19 |
| 26 | Datenschutz, zentrale Datenhaltung und Archiv / Privacy, canonical data and archive | TEIL: 013, Historie, Auditstrukturen; 014 Widerruf / privacy review, history, audit structures, revocation | Schlüsselschutz, Zugriffskontrolle, minimierte Antworten/Logs/Caches, geprüfte Backups, Aufbewahrung, Löschung und Export / key protection, authorization, minimized responses/logs/caches, restores, retention, deletion, export | F20, 2B, 8 |
| 27 | Web/API/DB-Gesamtarchitektur / Complete system architecture | TEIL: Schema, OpenAPI; Zielarchitektur dokumentiert / schema, contract, architecture docs | Durchgängige Anwendung, getrennte Dienste, sichere Betriebsinstallation / end-to-end app, separate services, secure deployment | 3–9 |
| 28 | Zentral, modular, erweiterbar, individuell und nachvollziehbar / Central, modular, extensible, individualized, accountable | TEIL: relationale Grundlage, Kataloge, Historie, Fallrechte / relational base, catalogs, history, grants | Fachliche Akzeptanz, Wartungs-/Lasttests, Nutzerbeteiligung, Produktionsfreigabe / acceptance, maintenance/load tests, user participation, release | 2B–9 |

## Fachgespräch: zusätzliche Abnahmekriterien / Practitioner discussion: additional acceptance (23.12.2026)

| ID | Grundlage / Foundation | Offen / Pending |
| --- | --- | --- |
| R-01 | PLAN F16, F4, F15 | Konkrete Hardware-Schreibfreigabe; Haupt-/Ersatzschlüssel inklusive Passwort, Pflichtgrund, Audit, Rotation und Widerruf; getrennte Dienstrollen und lokale KI ohne Freigaberecht / Operation-specific hardware approval; primary/backup keys, password, reason, audit, rotation and revocation; service roles and local AI without approval right |
| R-02 | TEIL 014; PLAN F14 | App-/Gerätebindung, Bürofreigabe, maximal 60 min, QR-Login für Betreuer separat / App/device binding, office approval, max 60 min, separate staff QR sign-in |
| R-03 | TEIL Unterstützungsprofile, F7/F19 / support profiles | Fähigkeit und Wunsch je Tätigkeit differenzieren; rechtliche und technische Rechte getrennt / Task-specific ability and preference; legal and technical rights separate |
| R-04 | TEIL 013 F12 | Konkrete Zweck-/Bereichsprüfung und ggf. Einwilligungsnachweis inkl. Widerruf; PDF/API-Abnahme / Purpose/scope review and consent evidence where required, revocation; PDF/API acceptance |
| R-05 | PLAN F15/F4 | Sieben Tage Bearbeitungsziel; offen halten, klären, hardwaregebunden entscheiden / Seven-day review target, retain pending, clarify, hardware-backed decision |
| R-06 | PLAN | Anforderungskatalog Muss/Soll/Kann ausstehend, danach Abgleich mit Schema, Tests und Roadmap / Must/should/could catalog pending, then map to schema, tests and roadmap |

[Details und Abnahmekriterien / Details and acceptance](ROADMAP.md).

## Entscheidungspunkte / Decision points

- **D01:** Sieben-Tage-Bearbeitungsziel: Vorschläge bleiben offen, Erinnerungs-/Eskalationsintervalle noch festlegen. Keine automatische Genehmigung oder Löschung. / Seven-day review target: proposals remain pending, reminder/escalation intervals TBD. No automatic approval or deletion.
- **D02:** API-Host auf Webserver oder separates System; tatsächliche Netz- und Dienstkonfiguration. / API host placement and actual network/service configuration.
- **D03:** Hardwarestandard, Reauthentifizierungsintervalle und sichere Wiederherstellung; Alternativen für Personen ohne kompatibles Gerät. / Hardware standard, reauthentication intervals, secure recovery and accessible alternatives.
- **D04:** Fachliche Korrekturregeln für lineare Antragsversionen, Mehrfachkonten, Vertrags-/Zeitraumkontexte und widersprüchliche Informationen. / Correction rules, multiple accounts, contract/period context and conflicts.
- **D05:** Zweckbezogene Speicher-/Archiv- und Löschfristen; zwei bis fünf Jahre nur als frühere Zielvorstellung, keine pauschale Dauer. / Purpose-based retention and deletion; two to five years only a prior design idea, not a universal retention period.
- **D06:** Sprachprioritäten und geprüfte Übersetzung amtlicher/fachlicher Inhalte; zusätzliche Rechtssysteme separat. / Language priorities and reviewed domain translations; additional jurisdictions separate.
- **D07:** Bedarfsabhängige native App, externe Behörden-/Bank-/Steueranbindungen und optionale KI: keine Zusage ohne geprüfte Schnittstelle und Freigabe. / Native app, authority/bank/tax integrations and optional AI require verified interfaces and authorization.

[Roadmap und Phasen / Roadmap and phases](ROADMAP.md) · [PAP / Flowcharts](PAP.md) · [Projektstatus / Project status](PROJEKTSTATUS.md).

## SA – Abgleich der fachlichen Sozialhilfemanager-Roadmap / Social assistance manager roadmap traceability

SA-01–SA-12 in der [Roadmap](ROADMAP.md#integration-der-sozialhilfemanager-roadmap--social-assistance-manager-roadmap-integration) und SA-DB-01–06 in der [Datenstrukturplanung](../database/SOCIAL_ASSISTANCE.md) ergänzen die bestehende Matrix ohne Umnummerierung. Die priorisierten Muss/Soll/Kann-Anforderungen des Betreuers sind noch nicht eingegangen. / Adds domain traceability without renumbering existing requirements. Practitioner priorities remain pending.


## Ergänzung 26.12.2026 – Rechtsgrundlagen und Formularfeldabdeckung / Legal foundation and form field coverage

| Anforderung / Requirement | Bereits erreicht / Delivered | Noch offen / Remaining work | Roadmap |
| --- | --- | --- | --- |
| Grundrechte, versionierte Normen, Geltungsbereich und Normbeziehungen / Fundamental rights, versioned provisions, applicability and legal relationships | 008 Rechtsverweise, 023 Regelpakete, 024 technische Diagnostik / Law references, rule packages and technical diagnostics | Normtexte/Paragraphen, überprüfte Rechtsstände und Konfliktprüfung, keine automatische Rechtsentscheidung / Provision text, reviewed legal versions and conflict review, no autonomous legal determination | DB-10 (PLAN) |
| Reale Behörden-/Trägerformularfelder, Norm- und Feldzuordnung / Real authority and provider form fields, provision and field mapping | 007–010 Formularbasis; 15 BA-Originale, 64 Kandidaten / Form foundation, 15 BA originals, 64 candidates | Abdeckungsinventar, weitere Formulare/Online-Felder, Rechtsverknüpfung, additive DB-Felder und Selbstprüfungen / Coverage inventory, further forms/online fields, legal links, additive fields and self-checks | DB-11 (PLAN) |

[DB-10 / DB-11](ROADMAP.md#phase-2b--rechtsgrundlagen-und-formularfelder--legal-foundation-and-form-fields) sind priorisierte offene Arbeitspakete in Phase 2B. / These are prioritized pending phase 2B work packages; existing numbering is unchanged.


## 31.12.2026 – APP-P01–06 (Planung / planned)

[Modulare Anwendungsprototypen](ANWENDUNGSMODULE_20261231.md): eigenständige Oberflächen bei gemeinsamer verbindlicher Autorisierung. Neue Schnittstellen und UI-Prototypen sind getrennt zu testen; keine F15/F16-, DB-04/06/07- oder SEC-Anforderung als vollständig erfüllt betrachten. / Separate applications may be developed in sandbox mode, central authorization and all acceptance requirements remain mandatory.
