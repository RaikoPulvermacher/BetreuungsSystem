# Roadmap – BetreuungsSystem

**Zweite externe Tiefenprüfung / Second external deep review (31.12.2026):** [EXT-20261231-002](ARENA_TIEFENPRUEFUNG_20261231.md). Arena current-main: 61 PASS; schema drift 58/58; core smoke 32/32; actor and privileged audit DDL findings remain open. Offline countercheck 4/4 + 9/9; archive verified. Phase 2B remains active; no production acceptance. / Phase 2B bleibt offen, keine Produktivfreigabe.

**Historischer Zwischenstand vor PR #5 / Historical snapshot before PR #5 (31.12.2026):** [Projektstatus](PROJEKTSTATUS.md) · [Sicherheitslabor](SICHERHEITSLABOR_20261231.md) · [Parallele Anwendungsentwicklung](ANWENDUNGSMODULE_20261231.md). Phase 2B bleibt offen; PR #2/#3/#4 ungemergte Entwürfe. 29/29 Offline-Labortests lokal und in CI bestanden, keine produktive Sicherheitsabnahme. Frühere Zahlen/Datumsstände unten sind historische Nachweise. / Phase 2B pending; unmerged draft PRs #2/#3/#4. Offline lab tests passed, not production security acceptance. Earlier figures below are historical.

**Parallele Prototypen / Parallel prototypes:** APP-P01–06 gemäß [Modulplan](ANWENDUNGSMODULE_20261231.md) dürfen isoliert mit fiktiven Daten vorbereitet werden. Sicherheit des Cores bleibt höchste Priorität, Phase 2B und SEC-Abnahme bleiben verbindlich. / Isolated synthetic prototype UIs are allowed in parallel; core security and all release gates remain mandatory.

Stand: 27.12.2026, 23:38 MEZ · Phase 2B: 26 Migrationen, 175 Tabellen, 1.870 Feldkennungen; MySQL-Selbstprüfung `PASS 175 1870 0` (27.12.2026 23:33:29 MEZ), [SQL-Testzweig](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432), [Browser-Testzweig](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227). 15 bisherige MySQL-Gruppen, 2 Rechtsdaten-Teststufen und Signaturfreigabe-Tests erfolgreich; 26 migrations, 175 tables, 1,870 stable field codes. DB-10 teilweise umgesetzt; DB-11, produktives Backend, fachliche und Sicherheitsabnahme offen. Kein Produktionsbetrieb.

**Datenbank-Selbstprüfung 024 / Database self-check:** 1.746 eindeutige Feldcodes / 1,746 stable field codes, 17 Fehlerarten / error types, fünf Diagnosetabellen / diagnostic tables, automatische Schreibguards, Vorabprüfung und Schemaabgleich / automatic write guards, candidate preflight and schema checks. [Details](../database/INTEGRITY.md) · [Feldcodes / Field codes](../database/FIELD_CODES.csv) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651). Kein produktiver Rollout / No production deployment.

[Verbindliche Statusübersicht / Current project status](PROJEKTSTATUS.md) · [Entwicklungschronik / Timestamped development history](ENTWICKLUNGSHISTORIE.md) · [Architektur / Architecture](ARCHITEKTUR.md)

**Separate Roadmap 2 / Companion roadmap:** [Betreuungspraxis und Systemintegration](ROADMAP_BETREUUNGSPRAXIS.md) – Ist-Soll-Abgleich und implementierte SQL-Erweiterung 016–023; 19 Bereiche mit vorhandener Datenbasis. / Practice requirements and implemented SQL foundations; see [Datenbank / database](../database/PRACTICE.md).

**Aktueller Entwicklungsschwerpunkt Phase 2B / Current development priority (26.12.2026):** DB-10 – Grundrechte, Normenhierarchie, versionierte Gesetze/Paragraphen und rechtsgrundlagenbezogene Prüfung; DB-11 – reale bundesweite, regionale, kommunale und trägerspezifische Formularfelder samt Norm- und Datenfeldzuordnung. DB-10 teilweise umgesetzt und technisch getestet (025), DB-11 offen. Fachliche Abnahme vor Phase 3; keine automatische Rechtsentscheidung. / DB-10 covers fundamental rights, legal hierarchy, versioned laws/provisions and source-grounded checks; DB-11 covers real national, regional, municipal and provider form fields mapped to norms and data fields. DB-10 is partly implemented and technically tested (025); DB-11 remains pending. Domain acceptance before phase 3. No automated legal determination. [DB-10 / DB-11](#phase-2b--rechtsgrundlagen-und-formularfelder--legal-foundation-and-form-fields).

Frühere Zahlen bei einzelnen Features sind historische Meilensteine, nicht der aktuelle Gesamtbestand. / Earlier feature counts are historical milestones, not the current inventory.

Ziel: Die Entwicklung erfolgt schrittweise. Jede Phase besitzt einen überprüfbaren Abschluss. Erst danach wird die nächste Phase begonnen. Fehlgeschlagene Prüfungen führen zurück zur jeweiligen Implementierungsphase. Keine festen Termine, bevor Aufwand und Voraussetzungen geklärt sind.

## Anforderungsübersicht / Requirements overview

[Anforderungsmatrix / Requirements traceability](ANFORDERUNGEN.md) ordnet alle 28 Sachabschnitte der ausführlichen Projektbeschreibung dem erreichten Stand, den offenen Arbeiten und den Entwicklungsphasen zu. / Maps all 28 substantive sections of the extended project description to delivered work, remaining work and development phases.

Statuskonvention / Status convention: **[x]** bezeichnet nachweislich erledigte Arbeit im genannten Umfang; **[ ]** bezeichnet eine offene Implementierung oder Abnahme. Eine vorhandene SQL-Grundlage ist keine fertige Web-/App-Funktion. / Checked items mean completed for the stated scope; unchecked items mean pending implementation or acceptance. A SQL foundation is not a finished web/app feature.

## Integration der Sozialhilfemanager-Roadmap / Social assistance manager roadmap integration

**Quelle / Source:** Adrian Beer, „Roadmap für Sozialhilfemanager“, Anhang der E-Mail vom 25.12.2026, 23:31:27 MEZ. Die folgende Übersicht übernimmt die fachlichen Vorhaben in eigenen Worten und ordnet sie dem bestehenden BetreuungsSystem zu. Die Original-HTML-Grundfassung 2.0 ist seit der ausdrücklichen GitHub-Veröffentlichungsgenehmigung separat archiviert: [Herkunft und Freigabe](../baseline/sozialhilfe-assistent-2.0/README.md). / This is an attributed summary and traceability review of Adrian's roadmap, not a publication of his entire private correspondence.

**Stand / Baseline:** 15 SQL-Migrationen, 87 Tabellen, 43 Institutionstypen, 25 Module, 93 Formularfamilien, 29 semantische Schlüssel mit 27 aktiven Wiederverwendungsregeln, 15 lokal analysierte BA-PDFs, 1.341 Felder, 64 Mapping-Kandidaten, 13 bestandene MySQL-Testgruppen ([Status](PROJEKTSTATUS.md), [CI #106](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220)). Diese historischen Kennzahlen betreffen die eigenständige Datenbankentwicklung. Eine Katalogdefinition ist keine fertige Antragssoftware, und ein bestandener SQL-Test ist keine fachliche oder UI-Abnahme. / Catalog coverage is not an implemented application or an end-to-end acceptance test.

| ID | Adrians Vorhaben / Adrian's roadmap | Nachweis in BetreuungsSystem / Existing evidence | Noch offen / Remaining work |
| --- | --- | --- | --- |
| SA-01 | SGB XII: Erstantrag, Weiterbewilligung, Veränderung, individuelle PDF, lokale verschlüsselte Speicherung; Fehlerbehebung / initial, renewal, changes, PDF, encrypted local draft | **Datenbankbasis:** 001–002 Antrag, Version, Referenz, Historie; 007–008 `sgb12_basic`, `sgb12_living`, weitere SGB-XII-Familien; 010/013 Fakten/Transfer. **Grundfassung:** unveränderte lokale v2.0 von Adrian vorhanden; nicht in die DB integriert. | Vollständiger SGB-XII-Workflow und Adapter (Erstantrag, WBA, VÄM), Mappings, Nachweise, sichere Ausgabe/Import, drei Fehler in der Grundfassung noch offen; 2.1 in Arbeit bei Adrian |
| SA-02 | SGB II: Erstantrag ohne jobcenter.digital, passende Anlagen, Nachweise und Schreiben / initial application, generated annexes and evidence/letters | **Fortgeschrittene Basis:** 007–009 Hauptantrag, WBA, VÄM und Anlagen; 15 BA-PDFs/Manifest, HA/WBA mit fiktiven Daten lokal geprüft, SV blockiert | Vollständige Frage-/Anlagenregeln, Nachweis- und Schreibenlogik, UI/Renderer; Originalformularrechte vor Weitergabe klären |
| SA-03 | SGB I/X verständlich erklären / plain-language law | **Katalogbasis:** 008 `legal_basis_catalog` (`sgb1`, `sgb10`), `social_information`, Verwaltungsverfahren; 015 Sprachkatalog | Versionierte, fachlich geprüfte Erläuterungen und Beispiele, Quellen/Gültigkeit, zugängliche Oberfläche |
| SA-04 | Bescheidprüfung, insbesondere fehlende Mitwirkung / decision review, missing cooperation | **Basis:** 001 Status/Dokumente; 008 `sgb10_hearing`, `sgb10_review`, `social_objection`; 013 Datenschutz | Dokumentanalyse mit nachvollziehbaren Textstellen, offene Fragen, Nachreichliste, menschliche Prüfung; keine individuelle Rechtsberatung |
| SA-05 | Wohnen/Existenzsicherung: Wohngeld, WBS, Umzug, Kaution, Erstausstattung, Wohnungssicherung / housing and subsistence | **Katalog-/Profilbasis:** 004–006 Regionen, `housing`; 007–008 `housing_benefit`, `housing_renewal`, SGB II Unterkunft; 011 Verträge/Profil | Lebenssituation Umzug, WBS, Kaution/Erstausstattung/Wohnungssicherung mit regionalen Nachweisregeln |
| SA-06 | Gesundheit/Pflege: Zuzahlungsbefreiung, Fahrtkosten, Begutachtung, Pflegebudget/Abrechnung/Restbetrag / health and care | **Katalogbasis:** 007–008 `health_exemption`, `health_cost`, `care_grade`, `care_allowance`, `care_relief`; 003 Finanzen, 011/013 Profil/Versicherungen | Fahrtkosten-, Begutachtungs- und Pflegebudgetlogik mit Zeitraum, Belegen und Restbetrag; keine fertige Budgetberechnung |
| SA-07 | Behinderung/Teilhabe: Eingliederungshilfe, Schwerbehindertenantrag, Nachteilsausgleiche / disability and participation | **Katalogbasis:** 007 `disability`, 008 `sgb9_participation`, Institutionen, 006 Aufgaben/Unterstützung | Fachregeln, Nachteilsausgleiche nach Kontext und Region, geprüfte Formulare |
| SA-08 | Hilfe-/Teilhabeplanung: Gesprächsvorbereitung, Berichtshilfen, ITP Thüringen, BIBay/HEB Bayern / regional support planning | **Allgemeine Basis:** 004 Regionen, 006 Unterstützung/Hilfenetz/Berichte, 011–012 Profil und Aufnahme | Spezifische ITP/BIBay/HEB-Versionen, Leitfragen, Berichtsvorlagen, regionale Zuständigkeiten und Prüfung |
| SA-09 | Arbeit, Ausbildung, Rehabilitation und zuständiger Träger / employment, education and rehabilitation | **Katalogbasis:** 008 `alg1`, `vocational_training`, `employment_support`, `education_grant`, `sgb9_rehab`; 004–005 Behörden | Entscheidungshilfen, Nachweise und Zuständigkeitsregeln; keine automatische Anspruchs-/Trägerentscheidung |
| SA-10 | Familie/Jugend: Kindergeld, Kinderzuschlag, Bildung/Teilhabe, junge Volljährige / family and youth | **Katalogbasis:** 008 `kindergeld`, `kinderzuschlag`, `youth_assistance`; 011 Profil | Spezifische BuT- und Volljährigenhilfen, fachliche Voraussetzungen und Anhänge |
| SA-11 | Regionale Vergünstigungen, Migration, soziale Entschädigung, Pfändungsschutz, Beratungshilfe / other support | **Teilbasis:** 004 Regionen; 008 `residence_permit`, `sgb14_compensation`; 003 Finanzen; allgemeiner Verwaltungs-/Rechtskatalog | Spezifische Vergünstigungs-, Pfändungsschutz- und Beratungshilfedefinitionen, Quellen, Prüfregeln; nicht als fertige Module zählen |
| SA-12 | Bestehende Onlineverfahren (DRV/Rundfunkbeitrag) durch direkte Links und Checklisten ergänzen / support existing online services | **Katalogbasis:** 007–008 `pension_r0100`, `pension_v0100`, `broadcast_exemption`, `form_catalog_sources` | Aktuelle, fachlich geprüfte Links, bedingte Nachweislisten, datensparsame Übergabe; keine automatische Übermittlung |

### Leitlinien und gemeinsame Bausteine / Principles and shared building blocks

- **Lebenssituationen:** z. B. Umzug bündelt potenziell relevante Hilfen über vorhandene Formularfamilien; die Zuordnung und fachliche Prüfung sind offen. / Group potential services by life situation, not yet implemented.
- **Kostenfreier Zugang ohne Pflichtkonto:** Ziel des lokalen Sozialhilfemanagers, kein Zwang zur Registrierung im BetreuungsSystem. Optionaler Zugriff auf öffentliche Fachkataloge ohne Falldaten; die betreuungsbezogene zentrale Anwendung bleibt authentifiziert. / Preserve standalone access and authenticated case operations separately.
- **Lokale Verarbeitung:** Grundfassung arbeitet eigenständig. Kein automatischer Versand oder Datenbankimport; ein optionaler Adapter erfordert ausdrückliche Freigabe und objektbezogene Rechte. / Local first, optional authorized integration.
- **Wiederverwendbare Stammdaten, Nachweise, PDF und Behördenadressen:** 004–005, 007–010, 011–013 liefern bereits wesentliche SQL-Grundlagen. Einheitliche Nachweisregeln, Datenresolver, PDF-Renderer und produktive Verzeichnisse fehlen noch. / Reuse the existing SQL foundation; evidence rules, resolver, output and verified directories pending.
- **Mehrsprachigkeit:** 015 hat DE/EN/RU-Systembegriffe mit Fallback erfolgreich getestet; weitere Fachkataloge/Sprachpakete und vollständige Nutzeroberfläche siehe F17/F17-LP. / Locale pilot verified; full localization pending.
- **Fachliche/rechtliche Prüfung:** Rechte amtlicher Vorlagen, Quellen und Gültigkeit vor Nutzung prüfen. Kein echter Antrag/Bescheid oder personenbezogene Daten auf GitHub. Kein Versprechen individueller Rechtsberatung. / Verify content, sources and redistribution permissions; no real records on GitHub.

**Abgleich-Ergebnis:** Alle zwölf oben abgegrenzten Vorhabengruppen haben bereits mindestens einen Bezug zu vorhandenen SQL-Strukturen/Katalogen (bei SA-08 und SA-11 nur allgemeine/teilweise Grundlage). Das bedeutet **12/12 mit Anknüpfungspunkten, nicht 12/12 fertig**. SGB II ist besonders weit auf der Formular-/Datenebene. Die eigenständige HTML-Grundfassung ist nachweislich vorhanden; eine fertige integrierte Webfunktion ist hier für keine Gruppe nachgewiesen. / All 12 groups have existing database touchpoints, not completed integrated features.

**Nächster Schritt:** [SA-DB-01 bis SA-DB-06](../database/SOCIAL_ASSISTANCE.md) konkretisieren die identifizierten Datenstrukturlücken und den Adapter. Vor weiteren SA-spezifischen fachlichen SQL-Migrationen den noch ausstehenden Anforderungskatalog des Berufsbetreuers nach **hoher (Muss), mittlerer (Soll) und niedriger (Kann) Priorität** abgleichen; die unabhängig davon festgelegten Phase-2B-Grundlagen DB-10/11 sind als aktueller Entwicklungsschwerpunkt zu bearbeiten. Diese Roadmap ist Adrians fachliche Produktplanung, keine vereinbarte Prioritätszuweisung; die drei bekannten Fehler behalten ihre bereits dokumentierte hohe Priorität. / Await the separate practitioner catalog; no invented priorities or release dates.

## Konkretisierung nach dem Fachgespräch (23.12.2026) / Practitioner discussion refinements

Die folgenden Anforderungen ergänzen vorhandene Funktionen; sie ändern weder die Lizenz noch den geprüften SQL-Bestand. Sicherheit hat höchste Priorität. / These requirements refine existing features; neither the license nor the tested SQL baseline changes. Security is the highest priority.

- **R-01 (F16, F15, F4; DB-01/04/06/07):** Verbindliche Fachdaten nur nach hardwaregebundener, konkreter Schreibfreigabe; Haupt- und Ersatzschlüssel, vollständiger Ersatzprozess, kontrollierte lokale KI-Vorarbeit. / Canonical records require hardware-backed, operation-specific write approval; primary and backup keys, complete replacement lifecycle and controlled local AI preparation.
- **R-02 (F13/F14; DB-01/06/08):** Empfänger-, App- und gerätegebundene QR-Datenfreigabe auf Anfrage, ausdrücklich durch das Büro bestätigt, höchstens eine Stunde gültig. QR-Anmeldung des Betreuers getrennt von Datenfreigabe und Schreibbestätigung. / Recipient-, app- and device-bound QR data release on request, explicitly approved by the office, valid for at most one hour. Staff QR sign-in remains separate from data release and write approval.
- **R-03 (F7/F19, DB-01/03):** Unterstützungsbedarf pro Tätigkeit unterscheiden: selbständig, mit Unterstützung bzw. gewünschter Übernahme, umfassendere Hilfe nötig. Fähigkeit, Wunsch und rechtlicher Aufgabenbereich getrennt. / Distinguish support needs per task: independent, assisted or delegated by preference, or requiring more extensive help. Separate capability, preference and legal mandate.
- **R-04 (F12, DB-03/07):** Bereichs- und zweckbezogene Berechtigungsprüfung bei Anträgen, gesonderte Einwilligung bzw. Schweigepflichtentbindung, soweit erforderlich, mit Widerruf und erneuter Prüfung vor Übermittlung. / Scope- and purpose-specific authorization for applications, separate consent/confidentiality release where required, revocation and revalidation before disclosure.
- **R-05 (F15, DB-04):** Sieben Tage Bearbeitungsziel; unbearbeitete Vorschläge bleiben auch bei Abwesenheit getrennt erhalten, Wiedervorlage bei Rückkehr, keine automatische Übernahme oder Löschung. / Seven-day review target; preserve pending proposals during absences for later review, no automatic approval or deletion.
- **R-06:** Fachlicher Anforderungskatalog des Betreuungsbüros angefragt, noch nicht erhalten: hohe Priorität (Muss), mittlere (Soll), niedrige (Kann). Jede Anforderung mit vorhandener SQL-Basis, Tests, offenen Umsetzungsschritten und Abnahmekriterien abgleichen; Sicherheits- und Datenschutzanforderungen bleiben verbindlich. / Practitioner requirements catalog requested, not yet received: high (must), medium (should), low (could). Map each to existing schema, tests, outstanding implementation and acceptance; mandatory security/privacy requirements remain in force.

Details in den jeweiligen Features und [PAP](PAP.md), [Sicherheitskonzept](SICHERHEIT.md), [KI-API](KI_API.md). Neue Anforderungen sind keine bestandenen Tests. / See individual features and linked specifications; new requirements are not passed tests.

## Entwicklungsablauf / Development flow

```mermaid
flowchart TD
    Start([Projektstart / Project start]) --> P0["0 · Grundlage und Lizenz / Foundation and license"]
    P0 --> P1["1 · Fachmodell freigegeben / Domain model approved"]
    P1 --> P2A["2A · SQL 001–014: implementiert und getestet / implemented and tested"]
    P2A --> P2B["2B · Datenbank, Rechtsgrundlagen und Formularfelder vervollständigen / Complete database, legal foundation and form fields"]
    P2B --> Q2{"Integrität, Rechte, Historie, Norm- und Feldabdeckung geprüft? / Integrity, rights, history, legal and field coverage reviewed?"}
    Q2 -- Nein / No --> P2B
    Q2 -- Ja / Yes --> P3["3 · FastAPI, Datenresolver, Modul- und QR-Dienste / Backend and services"]
    P3 --> Q3{"Verträge, Transaktionen und Autorisierung geprüft? / Contracts, transactions and authorization tested?"}
    Q3 -- Nein / No --> P3
    Q3 -- Ja / Yes --> P4["4 · Geschlossene Aufnahme, QR-Login, Hardware-MFA, Sitzungen / Enrollment and auth"]
    P4 --> Q4{"Identität, Fallgrenzen und Widerruf geprüft? / Identity, case boundaries and revocation tested?"}
    Q4 -- Nein / No --> P4
    Q4 -- Ja / Yes --> P5["5 · Eigenständige HTML-Module / Independent HTML modules"]
    P5 --> P6["6 · Amtliche Vorlagen, Mapping, Import, PDF-Ausgabe / Forms and renderer"]
    P6 --> Q6{"Zuordnung, Konflikte und Ausgabe geprüft? / Mapping, conflicts and output tested?"}
    Q6 -- Nein / No --> P6
    Q6 -- Ja / Yes --> P7["7 · Webportal, Büroverwaltung, F3/F15/F17/F19 / Web and client portal"]
    P7 --> P8["8 · Getrennte Server, Netz, Backup, Datenschutz, Systemtests / Deployment and acceptance"]
    P8 --> Q8{"Abnahme erfüllt? / Acceptance passed?"}
    Q8 -- Nein / No --> Fix["Betroffene Phase korrigieren / Fix affected phase"]
    Fix --> P8
    Q8 -- Ja / Yes --> P9["9 · Kontrollierte Pilotfreigabe / Controlled pilot"]
    P9 --> End([Betrieb und Weiterentwicklung / Operation and evolution])
    P7 -. optional .-> M1["F1 · PWA"] --> M2["F2 · Native App bei Bedarf / if needed"]
    M1 --> MT["Mobile Freigabe und Tests / Mobile release and tests"]
    M2 --> MT
    P3 -. optional adapter .-> F4["F4 · KI-Auskunft / Read-only LLM"]
    F4 --> FT["Eigene Datenschutz- und Sicherheitstests / Separate privacy and security gate"]
    classDef done fill:#d1fae5,stroke:#15803d,color:#14532d
    classDef next fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    class P0,P1,P2A done
    class P2B next
```

Adrians ausdrücklich freigegebene HTML-Grundfassung ist seit 26.12.2026 separat dokumentiert; übriges Testpaket bleibt außerhalb. Die eigenständige Entwicklung hängt nicht von der Grundfassung ab. Optionale KI- und App-Freigaben setzen ihre eigenen Abnahmen sowie eine sichere Basis voraus und blockieren nicht den Kernpilot. / Adrian's authorized HTML baseline is documented separately as of 26 Dec 2026; other test material stays outside. Independent development does not depend on the baseline. Optional AI and mobile releases have separate acceptance gates and require a secure foundation, but do not block the core pilot.

## Fortschrittsübersicht

- [x] 0 – Repository, Lizenz, Analyse und Projektplanung
- [x] 1 – Fachliches Datenmodell und Datenfluss / Data model and flow
- [x] 2A – Bestehende MySQL-Migrationen 001–014 implementiert, 86 Tabellen und 12 Testgruppen bestanden / Implemented and tested existing database baseline
- [ ] 2B – Bottom-up-Erweiterungen, Grundrechte/Rechtsgrundlagen, reale Formularfeldanalyse und fachliche Abnahme / Bottom-up extensions, fundamental rights/legal foundations, real form field analysis and domain acceptance
- [ ] 3 – Python/FastAPI-Backend und zentraler Datenresolver / Backend and canonical data resolver
- [ ] 4 – Authentifizierung und Rollenmodell
- [ ] 5 – Eigenständige HTML-Module und geprüfter optionaler Adapter; die genehmigte historische Grundfassung ist separat archiviert / Independent HTML modules and verified optional adapter; authorized historical baseline separately archived
- [ ] 6 – Import, vollständige PDF-Feldzuordnung und automatische Befüllung / Import, full field mapping and automated PDF filling
- [ ] 7 – Dynamische Weboberfläche, gemeinsame Dateneingabe, Formularvorschau und Betreutenportal / Dynamic web UI, shared data entry, preview and client portal
- [ ] 8 – System-, Sicherheits- und Wiederherstellungstests
- [ ] 9 – Freigabe und Pilotbetrieb

English phase sequence: 0 project foundation (complete), 1 domain model (approved), 2A MySQL baseline implemented and tested, 2B database extensions and acceptance pending, 3 backend and data resolver, 4 authentication/authorization, 5 independent HTML modules, 6 complete PDF mapping/rendering, 7 web portal, 8 security/system/restore tests, 9 release and pilot decision. No fixed release dates. Independent development is not blocked by third-party publication consent.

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

## Phase 2A – Erreichte Datenbankbasis / Delivered database baseline

- [x] 001–002: Organisations-, Personen-, Nutzer-, Fall- und Antragsidentitäten, bestätigte Historie, Import- und Statusstrukturen, Dokumente, Kommunikation und Audit. / Identity, confirmed history, import and status structures, documents, communication and audit.
- [x] 003–004: Finanzübersichten, Geldanfragen, Kontaktwege, Regionen und Behördenzuordnung. / Financial snapshots, funds requests, contacts, regions and authority assignments.
- [x] 005–006: Konfigurierbare Institutionen, Zusatzfelder, gerichtliche Aufgabenbereiche und individuelle Modulfunktionen. / Configurable institutions, fields, court duties and module activation.
- [x] 007–009: Formularfamilien, Vorlagen-/Feld-/Freigabestand, Verwaltungs- und Steuerkataloge, BA-Manifest und lokale technische PDF-Prüfung. / Form families, template/field/release model, administration/tax catalogs, BA manifest and local PDF inspection.
- [x] 010: Typisierte und zeitlich gültige wiederverwendbare Fakten. / Typed effective-date reusable facts.
- [x] 011–012: Profil, Hilfenetz, Leistungen, Gesundheit, Verträge, Konten, Aufgaben und gerichtliche Neuaufnahme. / Extended profile, care network, benefits, health, contracts, accounts, tasks and intake.
- [x] 013: Datenschutz-/Schweigepflichtprüfung, Versicherungsvertragskontext und protokollierte Formularübernahme. / Privacy/disclosure review, insurance context, logged checked transfers.
- [x] 014: Logische Falladressen, typisierte QR-Datenziele und empfängergebundene Einlösung mit Widerruf. / Logical case addresses, typed QR data targets, recipient-bound redemption and revocation.
- [x] 12 MySQL-Testgruppen auf MySQL 8.4 erfolgreich; ausschließlich fiktive Daten. / 12 groups passed with fictional data only. [CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049).

**Verbindliche Testtransparenz / Mandatory test transparency:** Fehlschläge und übersprungene Tests bleiben einschließlich Ursachen, Korrektur-Commits und Nachtests in der [Testhistorie](TESTHISTORIE.md) dauerhaft nachvollziehbar. / Preserve failed and skipped tests, causes, fix commits and retests in the [test history](TESTHISTORIE.md). Kein Arbeitspaket gilt als bestanden, wenn dessen Migration oder Tests fehlschlagen bzw. übersprungen werden; Korrektur und Nachtest vor Abnahme. / No package passes if its migration or tests fail or are skipped; fix and retest before acceptance.

**Nachtest Datenbankbasis / Database baseline retest (23.12.2026):** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) bestanden / passed – MySQL 8.4.13, 14/14 Migrationen / migrations, 12/12 Testgruppen / test groups. Alle historischen CI-001–003-Fehler im geprüften Stand bereits korrigiert / all historical CI-001–003 defects already corrected in the tested revision. Phase 2B bleibt offen / remains pending. [Fehler und Änderungen / Defects and code changes](TESTHISTORIE.md).

## Phase 2B – Ressourcen- und Realisierungsgrenze / Resource and implementation boundary (RES-20261231-001)

**DE:** Projektleitung, 31.12.2026: Einzelentwicklung mit KI-Unterstützung, kein verfügbares Projektbudget für eine eigene physische Test-/Produktionsinfrastruktur. Bestehende isolierte MySQL-Tests, Simulationen, Regressionen und Dokumentation fortführen. Reale getrennte Hosts/Netzwerke, physische Token, F18-DP/SEC-19–22, Produktiv-/Recovery-/Lastabnahme und externe Sicherheitsprüfung benötigen geeignete Ressourcen bzw. Zugang, Finanzierung und Fachkompetenz. Diese Abhängigkeit ist keine Architekturfehlerklassifikation, kein PASS und kein Erlass von Anforderungen. Technische Fehler wie LAB-20261231-001/-003 und Definer-/Dienstrollenfragen bleiben offen und sind mit vorhandenen Mitteln soweit möglich weiterzuentwickeln; keine künstliche Verzögerung von Softwarearbeit bis zur Finanzierung. Bei verfügbarer Ausstattung: reale Tests aufsetzen, negative und positive Tests ausführen, Ergebnisse und Nachtests dokumentieren; alle relevanten Abnahmegates in Phase 8 bleiben zwingend. Keine echte Betreutendaten oder Produktion vor Abnahme. [Prüfnachweise](ARENA_TIEFENPRUEFUNG_20261231.md).

**EN:** Project owner's statement, 31 December 2026: AI-assisted solo development, no available project budget for dedicated physical test/production infrastructure. Continue isolated MySQL tests, simulation, regression and documentation. Real separate hosts/network, physical tokens, F18-DP/SEC-19–22, production/recovery/load acceptance and external security assessment depend on suitable resources/access, financing and expertise. This dependency is not an architectural defect classification, PASS, or waiver. Confirmed technical findings, including LAB-20261231-001/-003 and definer/service-role questions, remain open; continue feasible software work without waiting for funding. When equipment becomes available, set up real tests, execute positive and negative controls and document actual outcomes and reruns. All relevant phase 8 acceptance gates remain mandatory; no real client data or production before acceptance.

## Phase 2B – Nächste Bottom-up-Arbeitspakete / Next bottom-up work packages

**Update (26.12.2026):** Betreuungspraxis-Arbeitspakete BP-DB-A–H haben eine implementierte SQL-Basis in 016–023. Bestehende DB-01–DB-09 werden dadurch teilweise unterstützt, aber nicht pauschal als abgeschlossen gewertet. / Practice packages have SQL foundations; existing DB-01–DB-09 still require separate acceptance. [Details](../database/PRACTICE.md) · [CI #111 – SQL 016–023](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004298763).

Keine neue Migrationsnummer vor Detailentwurf und Abnahme der jeweiligen Aufgabe vergeben. / Do not assign new migration numbers before detailed design and review.

| Paket / Package | Aufgabe / Task | Abnahmekriterium / Acceptance criterion |
| --- | --- | --- |
| DB-01 | Konto-Person-, Organisations- und Gerätebindung; getrennte Dienstrollen/Akteurbindung / Account-client, organization and device association; service roles and actor binding | Fremde Konten/Fälle abgelehnt; Rechte nicht aus Clientparametern abgeleitet / Reject foreign accounts/cases; no actor identity from caller parameters |
| DB-02 | Fachliche Zeit, konkurrierende und rückwirkende Korrekturen, Importwiederholung / Business time, concurrent and retroactive corrections, import retry | Kein Überschreiben des aktuell gültigen Stands; Konflikte nachvollziehbar und keine ungeprüfte Zusammenführung / Preserve effective value, explicit conflicts, no unreviewed merges |
| DB-03 | Kontextbezogene Fakten und Dokumentzuordnung für mehrere Konten, Verträge, Versicherer, Leistungszeiträume / Contextual facts for multiple accounts, contracts, insurers and periods | Keine Vermischung unterschiedlicher Objekte; sensible Lese-/Transferrechte und alte Versionen separat prüfen / No mixed object identity; check sensitive/history rights |
| DB-04 | F15: getrennte Änderungsanträge mit Ausgangsrevision, Zuständigkeit, Frist, Entscheidung und Begründung / Separate amendment requests with base revision, assignee, deadline, decision and rationale | Vorschlag ändert nie direkt Stammdaten; Genehmigung erzeugt neue Revision; sieben Tage, danach offen halten / Proposal never directly mutates canonical facts; approval creates revision; seven days, retain pending |
| DB-05 (Pilot 015 bestanden / pilot passed; Rest offen / remainder pending) | F17: erweiterbare Sprachdefinitionen und Fallbacks / Extensible locale definitions and fallbacks | Gleicher technischer Schlüssel und gleiche personenbezogene Daten in mehreren Sprachen; DE/EN erhalten / Same machine key and personal record across languages; preserve DE/EN |
| DB-06 | F14/F16: Authentifizierungsmetadaten, Challenge-/Sitzungslebenszyklus, Geräte- und Hardware-Widerruf (keine privaten Schlüssel) / Authentication metadata, challenge/session lifecycle and device/hardware revocation (no private keys) | Testbare Status- und Widerrufsübergänge; produktive Authentifizierung separat in Phase 4 / Testable transitions; real authentication in phase 4 |
| DB-07 | F20: Audit, Archiv-/Lösch- und Wiederherstellungsvorbereitung, Export- und Freigabeereignisse / Audit, archive/deletion and recovery preparation, export and release events | Protokoll und Historie kontrolliert; Aufbewahrungsregeln fachlich festlegen; keine Produktivdaten / Controlled audit and history; decide retention; no production data |
| DB-08 | F13/F19: weitere typisierte QR-Ziele, Benachrichtigungs-/Statusereignisse und Zugriffsgrenzen nach Bedarf / Additional typed QR targets and notification/status events as needed | Nur freigegebener Ausschnitt, richtige Person/Fall/Objekt/Version; keine generischen ungeprüften Zugriffe / Exact authorized subset and correct person/case/object/version |
| DB-09 | Vollständige Konsistenz-/Berechtigungsprüfung der SQL-Schicht inkl. Parallelität, neue Regressionstests und fachliche Freigabe / Full SQL integrity/authorization checks, concurrency, new regressions and domain acceptance | Alle bestehenden und ergänzten Tests bestehen mit fiktiven Daten; offene Entscheidungen dokumentiert / Existing and additional tests pass with fictional data; decisions recorded |
| DB-10 (hoch / high; offen / pending) | Grundrechte, Rechtsnormen, Fassungen, Geltungsbereich, Normbeziehungen und Quellenbezug aller Fachbereiche / Fundamental rights, legal norms, versions, applicability, relationships and provenance for all domains | Rechtsgrundlagen fachlich geprüft, Änderungen/Normkonflikte mit stabilen Diagnosen erkannt und historische Fassungen erhalten / Reviewed sources, change/conflict diagnostics and reproducible historical versions |
| DB-11 (hoch / high; offen / pending) | Reale Formularfelder aus Bund, 16 Ländern, Bezirken, Kommunen und sozialen/privaten Trägern; Datenschutz- und Normbezug / Real form fields across federal, 16 state, district, municipal and provider levels; privacy and legal links | Quelleninventar mit transparenten Lücken; jede erfasste Feldzuordnung zum kanonischen Modell und ggf. Normbezug nachvollziehbar / Coverage manifest and gaps; traceable mapping to canonical data and applicable provisions |

DB-01 bis DB-11 sind Arbeitspakete, keine reservierten Migrationsnummern. DB-05 wurde mit 015 teilweise umgesetzt; DB-10/11 konkretisieren den neuen, vom Projektauftrag vorgegebenen Schwerpunkt, ohne vorhandene SQL-Grundlagen oder Sicherheitsabnahmen zu ersetzen. Abhängigkeiten prüfen, dann Entwurf → Migration falls nötig → Tests → Dokumentation → Abnahme. / These are work packages, not reserved migration numbers. DB-05 was partially implemented in 015; DB-10/11 define the new priority without replacing existing SQL foundations or security gates. Review dependencies, then design → migration if necessary → tests → documentation → acceptance.

## Phase 2B – Rechtsgrundlagen und Formularfelder / Legal foundation and form fields

**Priorität / Priority:** Hoch, verbindlicher aktueller Entwicklungsschwerpunkt des Projekts (26.12.2026), gemeinsam mit unverändert verbindlicher Sicherheit, Datenschutz, Datenintegrität und fachlicher Abnahme. Geplant, nicht implementiert/getestet. / High, current mandatory development focus, together with existing mandatory security, privacy, integrity and domain acceptance. Planned, not implemented or tested.

### DB-10 – Normenkatalog und Rechtsstand / Norm catalog and legal versions

**27.12.2026 – Technisch geprüfte Migration 025 / Tested migration:** [Rechtsdatenfundament](../database/LEGAL_XML.md) mit 10 additiven Tabellen, 73 zusätzlichen Feldcodes, GiI- und LegalDocML-Parser, versionierten Rohdaten, Norm-/Formular-/Regelverknüpfung, Diagnosejournal und anonymisiertem Notfall-Entwurf. Sieben Original-GiI-XMLs (3.988 Datensätze), echte LegalDocML/LegalDocML.de-Parserproben, initiale Netzwerk-/Formatfehler protokolliert und behandelt. MySQL-CI #116 und #117 einschließlich 3.988 importierter Originaldatensätze und 4 echten Rechtsreferenzen der Notfallvorschau bestanden; fachliche Abnahme offen; DB-10 bleibt teilweise umgesetzt, DB-11 offen. / Additive candidate, seven original XML archives parsed, both MySQL CI #116 and #117 passed including actual-source replay; domain review pending. [Testprotokoll / Verification](../database/LEGAL_XML_TESTLOG.md).

**Bestand / Existing:** Migration 008 enthält 27 Gesetzes-/Rechtsreferenztags (`legal_basis_catalog`, `form_family_legal_bases`); 023 enthält versionierte regionale, zu prüfende Regelpakete (`practice_rule_packages`, `practice_rule_package_reviews`, `practice_rule_items`); 024 liefert stabile SQL-Feldcodes und technische Selbstprüfung. Das ist keine vollständige Paragraphendatenbank, keine Rechtsprüfung und kein Nachweis vollständiger Rechtskonformität. / Existing law tags, reviewed versioned rule packages and technical self-check provide starting points; they are not a complete provision catalog or proof of legal compliance.

**Erforderliche Normordnung / Required legal order:**

- Grundgesetz einschließlich sämtlicher Grundrechte und einschlägiger Verfassungsprinzipien als oberstes innerstaatliches Verfassungsrecht erfassen. [Art. 1 Abs. 3 GG](https://www.gesetze-im-internet.de/gg/art_1.html) und [Art. 20 Abs. 3 GG](https://www.gesetze-im-internet.de/gg/art_20.html) binden staatliche Gewalt beziehungsweise Gesetzgebung. Sozialgesetzbücher (SGB I–XII und XIV), BGB/FamFG, Datenschutz-, Finanz-, Versicherungs-, Verwaltungs- und weitere einschlägige Bundesgesetze dürfen nicht als dem GG übergeordnet modelliert werden. / Record the Basic Law, fundamental rights and constitutional principles as supreme domestic constitutional law; federal social and other statutes are not superior to it.
- Bundes- und Landesrecht mit Gesetzgebungskompetenz, Geltungsbereich und Konfliktbeziehung abbilden ([Art. 31 GG](https://www.gesetze-im-internet.de/gg/art_31.html)); alle 16 Länder einschließlich Landesverfassungen, einschlägiger Landesgesetze und Verordnungen berücksichtigen. EU-Recht, insbesondere Grundrechtecharta und Datenschutzrecht im jeweiligen Anwendungsbereich, sowie einschlägige internationale Verpflichtungen separat mit Anwendungsvorrang/-bereich und fachlicher Kollisionsprüfung modellieren, nicht pauschal in eine nationale Rangzahl pressen. / Record federal/state competence, applicability and conflict relationships; cover all 16 states, and separately model relevant EU law and international obligations with scope and reviewed precedence.
- Bezirks-, Landkreis-, Stadt- und Gemeindesatzungen, Rechtsverordnungen, Verwaltungsvorschriften, Richtlinien, Trägerregelungen und Vertragsbedingungen nach tatsächlicher Rechtsnatur, Ermächtigungsgrundlage, Herausgeber, örtlicher/sachlicher Zuständigkeit und Bindungswirkung unterscheiden. Eine lokale oder private Richtlinie ist nicht allein durch ihre Existenz einem Bundesgesetz gleichrangig oder übergeordnet. Eine Verordnung benötigt ihre jeweilige Rechtsgrundlage (z. B. [Art. 80 GG](https://www.gesetze-im-internet.de/gg/art_80.html)). / Distinguish local bylaws, regulations, administrative guidance, provider policies and contract terms by legal nature, authority, jurisdiction and binding effect; a local/private guideline cannot itself override a federal statute.
- Normbeziehungen relational, typisiert und versioniert führen (Ermächtigung, Konkretisierung, Verweis, Änderung, Aufhebung, spezielle/allgemeine Regel, möglicher Konflikt); keine pauschale mechanische Rangliste, keine automatische Feststellung der Verfassungswidrigkeit oder Unanwendbarkeit. Bei unklarer Kompetenz, Vorrang, Sonderfall oder Kollision fachlich prüfen und ungeprüften automatischen Vorgang blockieren. / Typed, versioned relations rather than a blanket rank score; escalate conflicts, uncertain precedence/competence and exceptions for qualified review; block unreviewed automation.

**Entwicklung / Development (alle offen / all pending):**

- [ ] Offizielle Quellen und Veröffentlichungen je Rechtsraum erfassen (Bundesgesetzblatt, Landesverkündungsblätter, amtliche Gesetzesportale, EUR-Lex, kommunale Satzungs-/Amtsblätter und Originalrichtlinien der jeweiligen Träger). Quelle, Abrufdatum, Prüfsumme, Veröffentlichung, Änderungsnachweis und Verifizierungsstatus speichern; aktuellen konsolidierten Text und verbindliche Verkündungsquelle unterscheiden. Keine erfundenen Paragraphen. / Catalog official publications and original policies, recording source, date, checksum, promulgation, amendments and verification status; distinguish consolidated references from authoritative publications.
- [ ] Stabile Normidentität und strukturierte Gliederung für Gesetz/Artikel/Paragraph/Absatz/Satz/Nummer/Buchstabe/Anlage; mehrere Fassungen mit fachlicher Gültigkeit (einschließlich zukünftiger, rückwirkender, aufgehobener und Übergangsvorschriften) plus Erfassungszeitpunkt; historische Versionen nicht überschreiben. Amtlichen Text getrennt von überprüften Erläuterungen, Übersetzungen und maschinenlesbaren Regeln führen; Quellen-/Nutzungsrechte bei nichtamtlichen Texten klären. / Stable provision identities, granular structure, effective and recorded time, immutable history, official text separate from translations, explanations and reviewed derived rules.
- [ ] Rechtsnormen und -fassungen mehrfach den Formularfamilien, konkreten Formularversionen/Feldern, kanonischen Datenfeldern, Modulen, Vorgangsarten, Nachweisen, Fristen, Datenerhebung/-weitergabe, Berechtigungs- und Freigabeprüfungen zuordnen. Begründung und Quellenstelle der Zuordnung speichern; keine Rechtsgrundlage erfinden, offene Rechtszuordnung kenntlich machen. Bestehende 008/023 wiederverwenden; zusätzliche Tabellen gezielt ergänzen. / Versioned many-to-many links from norms to forms, fields, data, modules, workflows, evidence, deadlines, processing/disclosure and permissions; link rationale and source, flag unresolved mappings; reuse 008/023.
- [ ] Gesetzes-/Richtlinienänderungen mit überprüfbarem, regelmäßigem Quellabgleich, Änderungsdiff und betroffenen Verknüpfungen erkennen; Kandidaten nicht ungeprüft aktivieren. Vor Freigabe/Verarbeitung den maßgeblichen Rechtsstand einschließlich Antragsdatum, Leistungszeitraum, Region und Träger prüfen; Historie eines bereits abgeschlossenen Vorgangs bleibt reproduzierbar. / Detect revisions through scheduled source comparison and impact analysis; no unreviewed activation; determine relevant law version, application/service dates, jurisdiction and provider.
- [ ] Norm- und Regelkonflikte, fehlende/abgelaufene/unbestätigte Quellen, zyklische Normbezüge, falsche Gültigkeitsintervalle und widersprüchliche Feld-/Regelverknüpfungen als prüfbare Status/Diagnosen integrieren. Migration 024 für neue Tabellen und Felder fortführen: stabile Feldcodes, Vorabprüfung und Regressionstests; fachlich-rechtliche Warnungen unterscheiden sich von SQL-Schema-/Integritätsfehlern. / Integrate structured findings and stable field codes with preflight and regression tests; distinguish legal review findings from SQL integrity errors.
- [ ] Keine automatische Leistungsentscheidung, keine eigenmächtige Zahlungsanweisung, kein Datentransfer allein wegen eines Normverweises; gesetzliche Aufgabenbereiche, Wünsche/Willen der betreuten Person, Rechte, erforderliche Freigaben und Datenschutz bleiben gesondert durchzusetzen. Online-Banking, Krankenkassen, Sozialträger, E-Mail, Dokumente, PDF und Portal verwenden denselben überprüften Rechts-/Datenkontext und später nur autorisierte, abgesicherte Schnittstellen. / No autonomous eligibility/payment/disclosure decisions from a legal reference; preserve individual mandate, wishes, permission, review and privacy; all transmission channels share the reviewed context and use authorized secure adapters.

### DB-11 – Reale Formularfeldanalyse / Real form-field analysis

**Nachgewiesener Bestand / Verified baseline:** 15 BA-Originalformulare (1.341 PDF-Felder und 64 erste Zuordnungskandidaten), nicht alle Behördenformulare; weitere Formularfamilien überwiegend Katalogeinträge ([Nachweis](../forms/README.md)). / Only 15 verified BA originals, not all official forms; other families mainly catalog entries.

- [ ] Quellenkataster für Bund, alle 16 Länder, Bezirke, Landkreise, Gemeinden, Kranken-/Pflegekassen, Renten-/Unfallversicherung, soziale Träger (z. B. Wohlfahrtsverbände und ambulante Hilfen), private Leistungserbringer und weitere betreuungsrelevante Stellen anlegen. Pro Herausgeber/Familie/Region den tatsächlichen Erfassungsstand, Download-/Online-/internen Zugang und dokumentierte Lücken erfassen. / Inventory all relevant federal, state, regional, local, insurer, social-care and private-provider sources with actual coverage status and gaps.
- [ ] Reale amtliche und trägerspezifische PDF-Felder, statische Formulare und öffentlich bzw. autorisiert zugängliche Online-Felder auslesen; Typ, Pflichtstatus, Wertebereich, Bedingungen, Wiederholungen, Nachweise, Herkunft und Bezug zu DB-10 erfassen. Identische Originale nur einmal speichern, regionale Gültigkeit als Relation; abweichende Vorlagen und Fassungen separat versionieren. Keine erfundenen Formulare/Felder, kein Umgehen privater Zugangsgrenzen. / Extract real PDF/static/authorized online field requirements and conditions; deduplicate identical bytes while preserving applicability; version distinct variants; never invent forms or circumvent access.
- [ ] Bestehende semantische Schlüssel zuerst wiederverwenden, neue Datenanforderungen additiv modellieren; 024-Feldcodes und Prüfungen synchron halten. PDF-/HTML-/Online-Ausgabe und tatsächliche Übermittlung bleiben spätere Phasen; selbst erzeugte PDF-Darstellungen sind keine amtlichen Originale. / Reuse canonical keys and extend additively; sync diagnostics. Rendering/transmission remain later phases; generated PDFs are not official originals.

### Verbindlicher Übergang zu Phase 3 / Mandatory phase 3 gate

- [ ] DB-10/11: dokumentierten, fachlich begründeten Erfassungsumfang mit vollständiger Abdeckung der darin freizugebenden Bereiche und transparentem Restkatalog festlegen; keine Behauptung, alle je existierenden Gesetze, Richtlinien und lokalen Formulare seien vollständig erfasst. Fortlaufende Erweiterbarkeit bleibt verpflichtend. / Define and meet reviewed release-scope coverage; record outstanding inventory; do not claim universal completeness.
- [ ] Quellen-/Versions-/Gültigkeits-/Zuständigkeits- und Zuordnungstests, Konflikt- und Negativtests (z. B. lokale Richtlinie kollidiert mit Gesetz, Normwechsel, falsche Region/Fassung, fehlende Rechtsgrundlage, widersprüchliche Feldanforderung, historischer Vorgang) mit fiktiven Fällen nachweisen. Rechtskonflikte dienen fachlicher Prüfung, nicht einer automatischen Unwirksamkeitserklärung. / Evidence tests with fictional cases for source/version/time/jurisdiction, conflict, missing basis and historical continuity; flag conflicts for expert review.
- [ ] Alle bisherigen Datenbank-Sicherheits-/Integritäts- und Abnahmekriterien, einschließlich DB-09 und Feldcode-Katalog, unverändert mitprüfen. Freigabestatus erst nach tatsächlichem Test und fachlicher Prüfung ändern; keine neue Migrationsnummer vor Detailentwurf. / Preserve all existing security/integrity gates; require actual tests and domain review before marking complete.

## Phasen 3–9 – Konkreter Aufbau / Concrete development sequence

| Phase | Arbeitspakete / Deliverables | Abschluss / Exit gate |
| --- | --- | --- |
| 3 | FastAPI, zentrale Authentifizierungs-/Autorisierungsgrenze, Metadaten-/Faktenresolver, Finanz-/Fall-/Modul-/Intake-/QR-/Änderungsdienste, minimierte Antworten; OpenAPI anhand realer Implementierung ergänzen / FastAPI, central authorization boundary, metadata/fact resolver, finance/case/module/intake/QR/amendment services, minimized responses, reconcile OpenAPI | API-Verträge, falsche Fallgrenzen, Transaktionen, Konflikte und Fehlerpfade getestet / Test contracts, case boundaries, transactions, errors |
| 4 | Geschlossene Kontoanlage, geprüfte Gerätebindung, Passkey/QR-Anmeldung, Hardware-Schlüssel, Sitzungen, Wiederherstellung und Widerruf / Closed enrollment, device binding, passkey/QR login, hardware key, sessions, recovery, revocation | Kein Fremdlogin durch Selbstregistrierung; Geräteverlust, Replay und Rollen-/Fallgrenzen geprüft / Test no self-registration, loss, replay, role/case boundaries |
| 5 | Eigenständige HTML/CSS/JS-Module, gemeinsame UI-Bausteine, API-Anbindung, barrierearme Interaktion / Independent HTML/CSS/JS modules, reusable UI, API access, accessible interaction | Keine direkte DB-Verbindung; nachvollziehbare Interaktion mit Testdaten / No direct DB access, tested interaction |
| 6 | Amtliche Quellen/Vorlagen, vollständige Mapping-Klassifizierung, Import, PDF-Renderer, Konsistenz-/Pflichtfelder, Vorschau und explizite Freigabe / Official sources/templates, classification, import, rendering, consistency/required fields, preview and explicit approval | Zuordnung und sichtbare Ausgabe geprüft; B-001–B-003 als Regressionen; kein erfundener Versand / Mapping/output tested, regressions, no fictitious claims of submission |
| 7 | Büro- und Betreutenportal, Finanzen/Geldanfragen, Fallstatus, Termine, Dokumente, Nachrichten, Änderungsanträge, QR-Freigaben, individuelle Modul- und Sprachwahl, Benachrichtigungen / Office and client portals, money requests, status, appointments, documents, messages, amendments, QR sharing, module/locale selection, notifications | Arbeitsabläufe als Betreuer und betreute Person mit fiktiven Fällen prüfen / Verify office and client journeys |
| 8 | Physisch getrennte Server, interne API/DB-Kommunikation, Firewall, gesicherte Schlüssel, Backup-/Restore, Aufbewahrung, Last-, Zugänglichkeits-, Datenschutz- und Sicherheitsprüfungen / Physically separate hosts, internal communication, firewall, keys, restore, retention, load, accessibility, privacy/security testing | Sicherheits- und Betriebsabnahme tatsächlich nachgewiesen; kritische Befunde behoben, [F18-DP / SEC-19–22](DATENTRAEGERSCHUTZ_20261231.md) bestanden / Evidence of security/operational acceptance; critical findings resolved, physical storage tests passed |
| 9 | Kontrollierter Pilot und Freigabeentscheidung; Support, Wartung und Rückfallplan; optionale App/KI separat freigeben / Controlled pilot and release decision, support, maintenance, rollback; separate mobile/AI release | Fachliche, organisatorische, technische und Datenschutzfreigabe / Domain, organizational, technical and privacy acceptance |

[Programmablaufplan / Program flowcharts](PAP.md) · [Entwicklungsplan / Development plan](ENTWICKLUNGSPLAN.md).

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


## F11 – Erweitertes Profil und Neuaufnahme / Extended profile and onboarding

Migrationen 011–012: 22 zusätzliche Tabellen (76 insgesamt); 16 erweiterbare Aufnahmefragekategorien. Ärzte, Hilfenetz, Einrichtungen, Beschäftigung, Sozialleistungen, GdB/Pflegegrad, Haushalt, Aufgaben, Korrespondenz, Verträge und Buchungen sowie gerichtliche Neuaufnahme und notwendige Empfängerprüfung. / 22 additional tables (76 total): profile, care network, employment, benefits, disability and care grade, household, office workflows, contracts, ledger and court appointment intake.

[Zweisprachige Spezifikation und Aufnahme-PAP / Bilingual specification and intake flow](../database/CLIENT_PROFILE_INTAKE.md).

- [ ] Backend: geprüfte PDF/OCR-Kandidaten, aktuelle Fakten und offene Fragen ermitteln; individuellen PDF-Aufnahmebogen und Portalformular generieren. / Verified PDF/OCR candidates, current facts, missing questions and individual PDF/portal intake forms.
- [ ] Empfängerkandidaten nach gültigem Aufgabenkreis und tatsächlicher Zuständigkeit, Nachweis minimieren, manuell freigeben, sicheren Versand protokollieren; keine pauschale Ausweisweitergabe. / Candidate recipients by effective scope and actual jurisdiction, minimal proof, human approval, secure dispatch evidence.
- [ ] Datenschutz, Lese- und Schreibrechte je Fachbereich, transaktionale Auditierung, Verschlüsselung, Aufbewahrung, Backup und Wiederherstellung testen. / Test privacy, domain access, transactional audit, encryption, retention, backup and recovery.


[MySQL 8.4 – 12 Migrationen angewendet und 10 Testgruppen bestanden / 12 migrations applied and 10 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070138301) (22.12.2026). Ausschließlich fiktive Testdaten; keine Produktions- oder Datenschutzabnahme. / Fictional test data only; no production or privacy acceptance.


## F12 – Datenschutz und geprüfte Übernahme / Privacy and checked transfer (Migration 013)

Fünf zusätzliche Tabellen (81 insgesamt). Getrennte Datenschutzhinweise, fallbezogene Einwilligungs-/Schweigepflichtprüfung, Versicherungsvertragsidentität und transaktionale Feldübernahme mit Konfliktbegründung und Ausgabesperre. / Five additional tables (81 total): notice evidence, disclosure review, policy identity and transactional field copy, conflict rationale and output guard. 29 Wiederverwendungsregeln, 27 aktiv; Policen-/Schadennummern generisch deaktiviert, bis der konkrete Vertrags-/Schadenkontext geprüft werden kann. / 29 reuse rules, 27 active; unsafe generic policy/claim keys disabled.

[Zweisprachige Spezifikation, PDF-Anlage und PAP / Bilingual specification, PDF annex and flow](../database/PRIVACY_TRANSFER_CONSISTENCY.md).

- [ ] Rechtlich geprüfte Datenschutzhinweise und separate freiwillige Einwilligungs-/Schweigepflichtentbindung als dynamische PDF-Anlage, Nachweiserfassung und aktuelle Widerrufs-/Geltungsprüfung vor jeder Weitergabe. / Reviewed privacy information, separate optional consent/release PDF annex, evidence and per-disclosure validity/revocation checks.
- [ ] Zielkontext für Versicherungsvertrag, versichertes Objekt, Schadenfall, Behörden und Zeiträume eindeutig binden; Abweichungen anzeigen, Pflichtbegründung erfassen und freigeben, offene Konflikte nicht exportieren. / Bind exact insurance contract, insured object, claim, authority and period; show differences, require rationale, approve and block unresolved output.
- [ ] Vollständige Feld-/Format-/Pflichtfeldprüfungen, UI, Berechtigungs- und Regressionstests mit fiktiven Daten. / Full mapping, format and required field checks, UI, permissions and regression tests with fictional data.


[MySQL 8.4 – 13 Migrationen und 11 Testgruppen erfolgreich / 13 migrations and 11 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51071248690) (22.12.2026). Fiktive Testdaten; kein produktiver Betrieb und keine rechtliche/Datenschutzabnahme. / Fictional test data only; no production or legal/privacy acceptance.


**R-04 – Konkretisierter Ablauf / Refined workflow (geplant / planned):** Auch bei vorhandenen Behörden- oder Vermögensaufgaben kann für eine konkrete Antragstellung eine Gesundheitsinformation nötig sein, ohne dass ein Gesundheitsaufgabenbereich besteht. Vor Weitergabe rechtliche Grundlage, tatsächlichen Aufgabenumfang, Zweck, Empfänger, Datenkategorien und erforderliche gesonderte Einwilligung bzw. Schweigepflichtentbindung prüfen; keine pauschale Berechtigung aus einem anderen Bereich ableiten. Datenschutzhinweis ist nicht gleich Einwilligung. Nachweis, Gültigkeit, Verweigerung und Widerruf von Einwilligungen dokumentieren; fehlende oder widerrufene Freigabe sperrt die darauf gestützte Übermittlung. Nur erforderliche Daten weitergeben. SQL-Grundlage 013 vorhanden; PDF-Dialog, API-Durchsetzung und fachliche/rechtliche Abnahme offen. / An authority or finance mandate may require a health fact for an application without a health mandate. Before disclosure review lawful basis, actual mandate, purpose, recipient, categories and any required separate consent or confidentiality release; do not infer blanket authority from another domain. Privacy notice is not consent. Record evidence, validity, refusal and revocation; block disclosure relying on missing or revoked consent. Minimize data. SQL foundation 013 exists; PDF dialog, API enforcement and domain/legal acceptance pending.

## F13 – Logische Datenadressen und QR-Referenzen / Logical data addresses and QR references (Migration 014)

Fünf zusätzliche Tabellen (86 insgesamt): interne Falladressen, typisierte aktuelle oder historische Ziele, empfängergebundene Zufallsreferenzen (nur Hash gespeichert), Widerruf und Einlösungsprotokoll. / Five additional tables (86 total): logical case aliases, typed current/pinned targets, recipient-bound random references (hash only), revocation and redemption history.

[Zweisprachige Spezifikation und PAP / Bilingual specification and flow](../database/QR_REFERENCE_ADDRESSES.md).

- [ ] QR-Symbol nach Standard ISO/IEC 18004 lokal/serverseitig generieren, E-Mail-Link und Kamera/PWA/App anbinden; nur zufällige Referenzen ohne personenbezogene Daten. / Render standard QR locally/server-side, email link and camera/PWA/app integration; opaque random references only.
- [ ] Authentifizierte API-Auflösung, MFA, Rechteprüfung bei jedem Zugriff, Widerruf/Ablauf, Rate-Limit, kein Token-Logging, Updateformular und Konsistenzprüfung. / Authenticated API redemption, MFA, per-request rights, expiry/revocation, rate limits, no token logging, update form and consistency check.
- [ ] Erweiterbare Fachziele, historische Vergleichsansicht, rechtlich geprüfte Aufbewahrungs-/Archiv-/Löschregeln, Backup/Restore, Sicherheitstest. / Extensible domain targets, historical comparison, reviewed retention/archive/deletion rules, backup/recovery, security acceptance.


[MySQL 8.4 – 14 Migrationen und 12 Testgruppen erfolgreich / 14 migrations and 12 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) (22.12.2026). Fiktive Testdaten; noch keine produktive API/App oder Sicherheitsabnahme. / Fictional test data only; no production API/app or security acceptance yet.


**R-02 – App-gebundene Einzelfreigabe / App-bound individual release (geplant / planned):** Klient fragt über registrierte App an; bei Anfrage und Einlösung aktive Konto-, Fall-, App-/Geräteregistrierung, kryptografischen Gerätenachweis, hinterlegte bestätigte Telefonnummer als Kontaktmerkmal und aktuelle Rechte prüfen. Büro genehmigt den konkreten Datenausschnitt. QR enthält ausschließlich eine opake Referenz; maximal 60 Minuten ab Ausgabe, bei Ablauf neue Anfrage; Einmalnutzung bei Einzelabruf, Widerruf und Audit. Kein Zugriff durch Weiterleitung des Codes, keine sensible Nutzlast; Registrierung bleibt geschlossen. 014 liefert Referenz-/Ablauf-/Widerrufsgrundlagen; App-Bindung, Genehmigungsdialog und Durchsetzung der 60-Minuten-Grenze sind neu zu implementieren/testen. / Client requests through the enrolled app; at request and redemption check active account, case, app/device enrollment, cryptographic device proof, confirmed contact number and current grants. Office approves exact subset. QR contains only an opaque reference, valid at most 60 minutes from issue; request anew on expiry, single use for individual retrieval, revocation and audit. Forwarding alone grants no access, no sensitive payload, no public enrollment. Migration 014 supplies references, expiry and revocation; app binding, approval UI and the 60-minute policy require implementation/tests.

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


**Betreuer-QR-Anmeldung / Staff QR sign-in (R-02):** Registrierte Betreuer dürfen den separat geprüften QR-Login ebenfalls nutzen; eine Browsersitzung ersetzt niemals die konkrete Hardware-Schreibfreigabe (F16). Die 60-Minuten-Grenze gilt für F13-Datenfreigaben, nicht für Login-Challenges, deren kürzerer Lebenszyklus separat zu spezifizieren ist. / Enrolled staff may also use separately verified QR sign-in; a browser session never substitutes for hardware-backed write approval (F16). The 60-minute cap applies to F13 data releases, not login challenges, whose shorter lifecycle is specified separately.

## F15 – Änderungsanträge betreuter Personen / Client amendment requests

**Geplant / Planned.** Ein authentifizierter, berechtigter Klient schlägt eine Änderung geschützter Stammdaten vor; der verbindliche Wert bleibt bis zur ausdrücklichen Entscheidung unverändert. Separate Vorschlagsdaten, Bezug zur bisherigen Revision, Zeitstempel, Benachrichtigung, Begründung und protokollierte Entscheidung; nach Genehmigung neue Faktenrevision. Sieben Tage Bearbeitungsziel; danach offen halten und bei Rückkehr/Wiedervorlage zur Bearbeitung vorlegen, keine automatische Übernahme oder Löschung. Erinnerungs- und Eskalationsintervalle bleiben offen. / An authenticated authorized client proposes changes to protected master data; the canonical value remains unchanged until explicit approval. Separate proposal, base-revision link, timestamps, notification, rationale and logged decision; approval creates a new revision. Seven-day review target; keep pending for later review after absences, no automatic approval or deletion. Reminder/escalation intervals remain open.

**R-05 – Prüfung mit lokaler KI / Review with local AI (planned):** Vorhandene und vorgeschlagene Werte vergleichen, Unstimmigkeiten anzeigen, Rückfrage an den Klienten ermöglichen, Ausgangsrevision bei Entscheidung erneut prüfen. KI darf Vorschläge formulieren und über eine begrenzte Schnittstelle zur Prüfung einstellen lassen, aber keine verbindlichen Daten ändern oder freigeben. Nur eine zuständige Person darf nach F16 die konkrete Änderung bestätigen oder selbst eingeben. / Compare confirmed and proposed values, flag inconsistencies, support clarification with clients, recheck base revision on decision. AI may prepare suggestions and submit them through constrained staging, but may not modify or approve canonical records. Only authorized staff may approve or enter the exact change using F16.

## F16 – Hardware-gebundener Betreuerzugang / Hardware-backed guardian access

**Geplant / Planned.** Registrierter kryptografischer Sicherheitsschlüssel, nicht bloß eine kopierbare USB-Datei; getrennte fachliche Verwaltung und technische Systemadministration. Zeitlich begrenzte Sitzung, erneute Authentifizierung für sensible Vorgänge, kontrollierter Widerruf und Wiederherstellung. Hardwarestandard und Intervalle werden vor Umsetzung festgelegt. / Registered cryptographic security key rather than a copyable USB file; separate domain administration from system administration; bounded sessions, step-up for sensitive actions, controlled revocation and recovery. Hardware standard and intervals TBD. Siehe / See [Security](SICHERHEIT.md).

**R-01 – Hardware-Schreibfreigabe und Schlüsselrotation / Hardware write approval and key rotation (geplant / planned):**

- [ ] Bei regulärem Betrieb ohne Haupt-Dongle nur berechtigte Lesezugriffe auf verbindliche Fachdaten; Vorschläge, Nachrichten und Sicherheitsprotokolle dürfen über getrennte eng begrenzte Dienstrollen geschrieben werden. Lokales LLM erhält nur notwendige freigegebene Lesedaten über API, keine direkten SQL-Zugangsdaten oder Freigaberechte. / Without the primary key, normal canonical access is authorized reading only; separate narrowly scoped service roles may write proposals, messages and audit events. Local AI receives necessary authorized read data through API, never SQL credentials or approval rights.
- [ ] Haupt-Dongle wird persönlich mitgeführt; jede geschützte Änderung erfordert eine verifizierte, kurzlebige, einmalige Bestätigung für genau die Operation und geprüfte Revision. Kein globaler Schreibmodus, kein bloßes Einstecken, keine dauerhafte Freigabe an KI. Ausführung über begrenzten serverseitigen Schreibdienst, transaktional, mit erneutem Rechte-/Versionscheck. / Staff carry the primary key; each protected change requires verified short-lived single-use approval tied to the exact operation and revision. No global write mode, mere insertion or standing AI permission. Restricted server write service, atomic execution and fresh rights/version checks.
- [ ] Separat verwahrter Ersatz-Dongle mit eigener kryptografischer Identität, zusätzlichem Passwort/PIN und Pflichtgrund; Zugriff und Grund auf DB-Server protokollieren, keine Geheimnisse. / Separately stored backup key with distinct cryptographic identity, additional password/PIN and mandatory reason; log use and reason on DB host, never secrets.
- [ ] Verlust Haupt-Dongle: sofort widerrufen, betroffene Sitzungen sperren; Ersatzschlüssel kontrolliert für Wiederherstellung nutzen; neuen Haupt- und neuen Ersatzschlüssel samt neuem Ersatzpasswort registrieren und verifizieren; alten Ersatzschlüssel und Wiederherstellungssitzungen abschließend widerrufen. Kein Passwort-allein-Notzugang; Verlust beider Schlüssel benötigt getrennt geprüftes Wiederherstellungsverfahren. / Loss of primary: revoke immediately and invalidate affected sessions; controlled backup recovery; enroll and verify new primary and backup credentials plus new backup password; revoke old backup and recovery sessions. No password-only bypass; separately verified recovery if both keys are lost.
- [ ] Audit: Akteur, Zeitpunkt, Schlüsselkennung, Vorgang, Ziel/Revision, Ergebnis und ggf. Pflichtgrund; keine Schlüssel, Passwörter oder unnötigen sensiblen Inhalte; gewöhnliche Rollen dürfen Audit nicht ändern/löschen. / Audit actor, time, credential ID, operation, target/revision, result and reason where required; avoid secrets and unnecessary sensitive content; ordinary roles cannot alter/delete audit.
- [ ] Negativtests: fehlender/verlorener Schlüssel, manipulierte Operation, abgelaufene/wiederholte Freigaben, parallele Revisionen, falsches Ersatzpasswort, fehlender Grund, beide Alt-Schlüssel nach Rotation, KI-Schreibversuch und direkte API-/SQL-Umgehung. / Negative tests for absent/lost key, altered operation, expired/replayed approval, concurrent revision, wrong backup password, missing reason, both old keys after rotation, AI writes and API/SQL bypass.

Ziel ist eine durchgesetzte Anwendungsschreibsperre, kein physischer Nur-Lesezustand des gesamten MySQL-Servers. DB-Dienstrollen, Sicherheitsgrenze, Hardwarestandard, Ausnahmen und Wiederherstellung im Detail entwerfen und testen. / The target is enforced application write authorization, not a physical read-only MySQL server. Design and test service roles, trust boundary, hardware standard, exceptions and recovery.

## F17 – Dynamische Mehrsprachigkeit / Dynamic multilingual support

**Teilweise umgesetzt / Partially implemented (015).** Migration 015 ist ein geprüfter DB-05-Teilschritt: `supported_locales` (eine neue Tabelle), Locale-Fremdschlüssel statt DE/EN-ENUM in `labels` und `users.preferred_locale`, View `localized_labels` mit deutschem Fallback. 35 russische Systembegriffe ergänzen die bisherigen je 35 deutschen und englischen Werte (105 Übersetzungsdatensätze). Der technische Schlüssel und der fiktive Fall bleiben unverändert. Bulgarisch wurde rein als temporärer Datensatz im Test hinzugefügt und zurückgerollt. Weitere zweisprachige Fachkataloge, vollständige UI/API-Lokalisierung und fachlich geprüfte Übersetzungen bleiben offen. [Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

Migration 015 is a tested partial DB-05 increment: `supported_locales` (one new table), locale foreign keys replacing DE/EN ENUMs in `labels` and `users.preferred_locale`, and the `localized_labels` view with German fallback. 35 Russian system labels extend the existing 35 German and 35 English entries (105 translations). The machine key and fictional case remain unchanged. Bulgarian was added as a temporary test record and rolled back. Remaining bilingual domain catalogs, full UI/API localization and professionally reviewed translations are pending. [Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

Weitere bestehende DE/EN-Fachkataloge schrittweise um ein erweiterbares Übersetzungsmodell ergänzen. Technische Schlüssel und fachliche Daten bleiben sprachunabhängig. Neue Sprachen (z. B. Bulgarisch, Türkisch, Arabisch, Ukrainisch und Französisch) benötigen geprüfte Übersetzungen, Fallbacks, Layout- und Eingabetests; kein paralleler personenbezogener Datenbestand. / Extend existing DE/EN catalogs and fixed locale values with an extensible translation model. Machine keys and business records remain language-independent. Additional languages require reviewed translations, fallbacks and layout/input tests; no duplicate personal data stores.


## F17-LP – Separates GitHub-Projekt für Sprachpakete / Separate GitHub project for language packs

**Geplant / Planned.** Separates Repository als zukünftiges Teilprojekt, vorgeschlagener Name: `BetreuungsSystem-LanguagePacks`. Noch nicht angelegt; dies ist eine Roadmap-Erweiterung, kein vorhandenes Paket-Repository. / A separate future subproject, proposed repository name: `BetreuungsSystem-LanguagePacks`. Not created yet; this is a roadmap extension, not an existing package repository.

### Ziel / Goal

DE: Deutsch und Englisch sind die verbindlichen technischen Referenz- und Dokumentationssprachen des Kernprojekts. Weitere Sprachen sind separat installierbare Übersetzungspakete für Anwender, nicht eigenständige Anwendungen oder Datenbanken. Eine Sprache ist nicht mit einem nationalen Rechtsraum gleichzusetzen. Das Sprachpaket verändert keine Personen-, Fall-, Behörden-, Rechts- oder Finanzdaten und erzeugt keine Kopien davon. Die russische Pilotübersetzung bleibt im Kernbestand.

EN: German and English are the core project's technical reference and documentation languages. Additional languages are independently installable user-facing translation packs, not separate applications or databases. A language does not imply a national legal jurisdiction. Packages do not modify or duplicate person, case, authority, legal or financial records. The Russian pilot remains in the core baseline.

### Vorgesehene Sprachpakete / Planned language packs

| Sprachkennung / Locale | Sprache / Language | Status |
| --- | --- | --- |
| ar | Arabisch / Arabic | Geplant / Planned; RTL |
| fr | Französisch / French | Geplant / Planned |
| da | Dänisch / Danish | Geplant / Planned |
| nl | Niederländisch / Dutch | Geplant / Planned |
| ru | Russisch / Russian | 35 Systembegriffe in 015 getestet; später separates Paket möglich / 35 system labels tested in 015; future separate pack possible |
| bg | Bulgarisch / Bulgarian | Technischer INSERT-/Fallback-Test zurückgerollt; dauerhaftes Paket geplant / temporary INSERT/fallback test rolled back; permanent pack planned |
| pl | Polnisch / Polish | Geplant / Planned |
| uk | Ukrainisch / Ukrainian | Geplant / Planned |
| cs | Tschechisch / Czech | Geplant / Planned |

Weitere einzelne Sprachen und Schriftvarianten sind ergänzbar. Slawische Sprachen sind keine gemeinsame Sprachkennung. / Additional languages and scripts may be added individually; Slavic languages do not share one locale code.

### Aufbau und Import / Package structure and import

- Ein Paket pro Sprachkennung bzw. definierter Sprachvariante; standardisierte Sprachkennungen, UTF-8/utf8mb4, Paketversion, benötigte Datenbank-/Katalogversion, Herkunft, Lizenz und Übersetzungsstatus. / One pack per locale or defined language variant; standard locale identifiers, UTF-8/utf8mb4, package version, compatible schema/catalog version, provenance, license and translation status.
- Maschinenlesbare Übersetzungsdaten (z. B. JSON/CSV) referenzieren bestehende Schlüssel; ein kontrollierter Import registriert die Sprache und ergänzt Übersetzungszeilen in `supported_locales`, `labels` sowie künftig dynamisierten Fachkatalogen. Kein beliebiger SQL-/Code-Import. / Machine-readable translations (e.g. JSON/CSV) reference existing keys; a controlled importer registers locale and inserts translations in `supported_locales`, `labels` and future dynamic domain catalogs. No arbitrary SQL/code import.
- Fehlende Übersetzungen nutzen den bereits vorhandenen deutschen Fallback; Englisch bleibt technische Referenz. Paketaktualisierung und Rücknahme müssen nachvollziehbar sein; bestehende DE/EN-Werte und andere Sprachpakete bleiben geschützt. / Missing translations use the existing German fallback; English remains a technical reference. Updates and rollback must be traceable and protect DE/EN and other packages.
- Sprachpakete können unabhängig vom Kernrepository versioniert, geprüft und veröffentlicht werden. Geänderte technische Schlüssel erfordern eine Kompatibilitätsprüfung vor dem Import. / Packs may be versioned, checked and released independently from core; changed machine keys require a compatibility check before import.
- Arabisch: Schreibrichtung RTL, bidirektionale Texte, Zahlen-/Datumsformatierung und barrierearme Oberflächen separat testen. Amtliche Formulare und fachliche/rechtliche Texte benötigen eigene Übersetzungsprüfung; keine automatische Rechtsraumanpassung. / Arabic requires RTL, bidirectional text, number/date formatting and accessibility tests. Official forms and domain/legal text require separate translation review; no automatic jurisdiction adaptation.

### Abnahmeschritte / Acceptance steps

- [ ] DB-05 vollständig dynamisieren: bisher feste Fachkatalogfelder in ein kompatibles Übersetzungsmodell überführen. / Complete dynamic localization of remaining fixed domain fields.
- [ ] Separates GitHub-Repository mit Paketformat, Schema, Versionsregeln und DE/EN-Dokumentation anlegen. / Create independent GitHub repository with package format, schema, versioning and DE/EN documentation.
- [ ] Kontrollierten Import mit Kompatibilitäts-, Schlüssel-, Duplikat- und Integritätsprüfung implementieren; ungültige Pakete ablehnen. / Implement controlled import with compatibility, key, duplication and integrity checks; reject invalid packs.
- [ ] Paketinstallation, Update, Rücknahme, Fallback und unveränderte Personen-/Fallidentitäten mit fiktiven Daten testen. / Test installation, update, rollback, fallback and unchanged person/case identities using fictional data.
- [ ] Freiwillig installierbare, geprüfte Pakete veröffentlichen; keine Pflicht zur Installation aller Sprachen. / Publish optional reviewed packs; installing every language is not required.
- [ ] API-/UI-Integration, barrierearme Sprachwahl, RTL und Formatierung prüfen. / Verify API/UI integration, accessible locale selection, RTL and formatting.

### F17-LP – Zusatzabnahme aus externer Codeprüfung EXT-001 / Additional acceptance from external code review

[DeepSeek-Prüfbericht / DeepSeek review record](TESTHISTORIE.md#ext-001--externe-ki-codeprüfung-deepseek-23122026--external-ai-static-review-deepseek-23-dec-2026). Geplant; keine zusätzliche Migration vor Detailentwurf. / Planned; no additional migration before detailed design.

- [ ] Manifest: `locale_code`, `pack_version`, `target_schema_version`, `direction` (ltr/rtl), `label_count`, `generated_at`, `license_doi`, `core_doi` (nur tatsächlich zugewiesene DOI, ansonsten klar als ausstehend kennzeichnen); Schlüssel-/Katalogkompatibilität prüfen und bei Abweichung abbrechen. / Manifest with declared locale, version, target schema, direction, count, date and actual assigned DOIs (otherwise explicitly pending); reject incompatible schema/catalog or keys.
- [ ] Vollständigkeit gegen unabhängigen technischen Schlüsselkatalog prüfen: fehlende DE-Basislabels als Fehler melden, da die View diese Schlüssel sonst ausblendet; fehlende Übersetzungen und Fallback-Quote je Sprache anzeigen. / Check against independent machine-key inventory; missing DE base labels fail rather than silently disappear; report missing translations and fallback coverage.
- [ ] Persistente Installation in isolierter fiktiver Test-DB mit COMMIT und erneuter Verbindung; idempotente Wiederholung, Upsert, Teilupdate, Versionswechsel, Fehler-Rollback, Schutz anderer Sprachen und unveränderter Personen-/Fallidentitäten prüfen. / Persistent install in isolated fictional DB with commit and reconnect; verify idempotence, upsert, partial update, upgrade, failure rollback, other locales and unchanged case/client IDs.
- [ ] Deinstallation/Löschsperre: referenzierende Nutzer und Labels prüfen; genutzte Sprache nicht ungeprüft entfernen, nachvollziehbare Umstellung mit bestätigter Ersatzsprache und kontrollierte Entfernung der Paketlabels spezifizieren; keine Veränderung/Löschung von Personen. / Uninstall checks referencing users and labels; block unsafe removal, specify confirmed locale reassignment and controlled removal of pack labels, no person deletion or mutation.
- [ ] Contract-Test im künftigen Sprachpaket-Repo gegen deklarierte Kern-/Schema- und Katalogversion; CI und nachvollziehbare Release-/Lizenzreferenzen (Related Works mit tatsächlichen DOI, soweit vorhanden). / Contract tests in future pack repo against declared core schema and catalog version; CI, traceable releases and license references, related works with actual DOIs when available.
- [ ] RTL-Metadaten zunächst im Paketmanifest vorsehen, API/UI-Auswertung später spezifizieren; arabische/hebräische Schreibrichtung, gemischte Texte und Formatierung prüfen. / Plan direction metadata in manifest; specify later API/UI consumption; test Arabic/Hebrew direction, mixed text and formats.
- [ ] View unter wachsender Anzahl Schlüssel/Sprachen messen; erst bei nachgewiesenem Bedarf optimieren. Juristische/fachliche Begriffe von sprachlich und fachlich kompetenten Personen prüfen. / Measure view as keys/locales grow; optimize only on demonstrated need; review legal/domain terms with language and domain experts.

Der bestandene transaktionale Bulgarisch-Test ist kein Nachweis der dauerhaften Paketinstallation. Bestehende DE/EN/RU-Basis bleibt unverändert. / Passed transactional Bulgarian test is not proof of persistent pack installation; existing DE/EN/RU baseline unchanged.

## F18 – Getrennte Server und Betriebsarchitektur / Separate hosts and operational architecture

**Geplant / Planned.** Physisch separater MySQL-Server ohne öffentliche Datenbank-, Web- oder Root-Manager-Schnittstelle; Webserver austauschbar ohne Kopie der Stammdaten. API-Platzierung noch offen. Öffentlicher Anwendungseinstieg HTTPS 443; Datenbank/API intern, SSH nicht öffentlich; notwendige Dienste, Firewall IPv4/IPv6, interne verschlüsselte authentifizierte Kommunikation und private Administration anhand Zielinstallation prüfen. / Physically separate MySQL host, no public DB/web/root-manager interface; replaceable web host without master-data copy. API placement TBD. Public application entry HTTPS 443; DB/API private, SSH not public. Verify required services, IPv4/IPv6 firewall, encrypted authenticated internal links and private administration on target deployment. [Sicherheit / Security](SICHERHEIT.md).

### F18-DP – Physischer Datenträgerschutz (31.12.2026) / Physical storage protection

**Geplant / Planned.** DEC-20261231-DP-001: standardisierte Datenträgerverschlüsselung, separate Server-/Recovery-Schlüssel (nicht Betreuer-Dongles), vollständige Abdeckung sensibler Speicherpfade und verschlüsselte Backups. Phase 2B: Entwurf/isolierte Laborplanung; Phase 8: reale Abnahme SEC-19–22 (alle NOT_RUN). Vertraulichkeit ruhender Daten getrennt von Integrität und Schutz im laufenden Betrieb. [Detailroadmap und Abnahmekriterien / Detailed roadmap and acceptance criteria](DATENTRAEGERSCHUTZ_20261231.md).

## F19 – Transparenz, Beteiligung und Büroverwaltung / Transparency, participation and office administration

**Teilweise SQL-Basis vorhanden / Partial SQL foundation.** Freigegebener Antragsstatus, Finanzstände mit Quelle/Aktualität, Geldanfragen ohne automatische Auszahlung, Aufgaben/Termine, Nachrichten, Behördenkontakte und Dokumente. Büro legt Konten an, registriert Geräte, prüft gerichtliche Aufgabenbereiche, aktiviert Module und entscheidet über Änderungs-/Freigabeanträge. Gezielte QR-Informationsfreigabe um ausdrücklich definierte Finanz-, Dokument-, Termin- und weitere Objektziele ergänzen. Benachrichtigungen ohne vertraulichen Inhalt, zugängliche Ansichten und alternative Kommunikationswege. / Released statuses, financial balance with freshness/source, funds requests without automatic payout, tasks/appointments, messages, authority contacts and documents. Office provisions accounts, enrolls devices, records reviewed duties, activates modules and decides on amendments/releases. Extend QR sharing with explicitly defined financial, document, appointment and other targets. Notifications without confidential payloads, accessible views and alternative channels. Keine produktive UI vorhanden / No production UI yet.

**R-03 – Individueller Unterstützungsbedarf / Individual support needs (planned refinement):** Vorhandene fallbezogene Unterstützungsprofile und Aufgaben-/Modulrechte als Basis nutzen. Je Tätigkeit unterscheiden: (1) selbständig und möchte selbst erledigen, (2) grundsätzlich möglich, aber Unterstützung oder freiwillige Übernahme gewünscht, (3) umfassendere Unterstützung erforderlich. Fähigkeit und Wunsch separat erfassen, zeitlich überprüfbar und individuell begründet; keine pauschale Einstufung einer Person oder automatische Ableitung aus einer einzelnen erfolgreichen Handlung. Gerichtlicher Aufgabenumfang, Einwilligungsvorbehalt, freiwillige Unterstützung und technische Rechte bleiben getrennt. / Build on case support profiles and duty/module grants. Per task distinguish (1) independent and wishes to act, (2) capable but prefers help/delegation, (3) needs more extensive assistance. Record ability and preference separately, review over time with individual rationale; no blanket rating or inference from a single successful action. Legal mandate, consent reservation, voluntary support and technical access remain distinct. SQL-Basis vorhanden; genaue Werte/Workflows und Abnahme offen. / SQL foundation exists; exact values/workflows and acceptance pending.

## F20 – Archivierung, Datenschutz und Betriebskontinuität / Archiving, privacy and operational continuity

**Teilweise SQL-Basis vorhanden / Partial SQL foundation.** Versionshistorie, QR-Widerruf, Auditstrukturen und Datenschutzprüfungen vorhanden; ein vollständiges produktives Aufbewahrungs-, Lösch- und Backupkonzept fehlt. Fachlich begründete Fristen je Datentyp und Zweck, Zugriff auf historische Versionen, kontrollierte Exporte, minimale Protokolle/Cache-Inhalte, verschlüsselte Sicherungen und getrennte Schlüsselverwaltung, Wiederherstellungstest und dokumentierte Verantwortlichkeiten. Historische Vorjahresdaten vergleichbar machen, soweit zulässig; zwei bis fünf Jahre nicht pauschal als Aufbewahrungspflicht festlegen. / Version history, QR revocation, audit structures and privacy reviews exist; complete production retention, deletion and backup policy is pending. Purpose/type-specific periods, historical access, controlled exports, minimal logs/caches, encrypted backups and separate keys, restore tests and documented responsibilities. Enable authorized year-to-year comparisons where permitted; do not make two to five years a universal retention obligation.

## Erweiterungsregel / Extension rule

Neue Institutionen, Formularfamilien, Module, Sprachen und Adapter möglichst über kontrollierte Kataloge und versionierte Definitionen einführen. Neue fachliche Logik bekommt bei Bedarf eine eigene geprüfte Migration oder einen Adapter; keine Zusage beliebiger Funktionen ohne Programmänderung. / Introduce new institutions, form families, modules, locales and adapters through controlled catalogs and versioned definitions where feasible. New domain logic may require a tested migration or adapter; arbitrary future features cannot be guaranteed without code changes.


### 026 – Unterschriftsfreigabe / Signature release (Phase 2B)

- [x] Additive Datenbasis: persönliche freiwillige Hinterlegung mit verifizierter Identitätszuordnung, Grafikreferenz und Hash; zweck-, empfänger- und dokumentgebundene Einzelfreigabe durch die betreute Person; Ablehnung/Widerruf, Ablauf, einmalige Verwendung und unveränderliche Historie. Kein Umbau vorhandener Migrationen.
- [x] SQL-Negativtests (22 absichtlich abgelehnte Operationen plus konkurrierender Doppelverbrauch) und echter Browser-Test in separatem, vergänglichem MySQL-Schema.
- [ ] Produktive Identitätsprüfung und Rollen, verschlüsselter Signaturspeicher/KMS, geschützter Benachrichtigungskanal, vertrauenswürdiger PDF-Signaturdienst, rechtliche Prüfung der jeweiligen Signaturform, Widerruf/Löschung, Sicherheits- und fachliche Abnahme. Keine frei verwendbare Bilddatei oder pauschale Bankvollmacht; keine automatische Übermittlung.
- [ ] Praxistest und Rückmeldung aus der Betreuung; Testzweig nicht Phase 3.

**27.12.2026 · Phase 2B – persönliche Hinterlegung und zweckgebundene Unterschriftsfreigabe:** Architektur: Destiny Rai-Ko Pulvermacher; Programmierung, Tests und Dokumentation: ChatGPT. Additive Migration 026: 5 Tabellen, 51 Feldkennungen, 15 Schreibguards. 23:33:29 MEZ MySQL-Tiefenprüfung ohne Befund; 23:38:02 MEZ echte Browser-/MySQL-Signaturtests einschließlich PDF-Testbild; 23:38:05 MEZ gesamter HTML-Test bestanden, 34.782 Hilfetextkombinationen, 17 reale Testszenarien; 23:38:07 MEZ temporäre Datenbank entfernt (`remaining_test_database=0`). Nur fiktive Grafik und simulierte Rollen; keine echte Signatur, E-Mail, Bankverbindung oder produktive UI. / Additive signature-release foundation; isolated browser test passed, production security and legal acceptance pending. [SQL CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432) · [Browser CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227) · [separater Testzweig](https://github.com/RaikoPulvermacher/BetreuungsSystem/tree/test/signature-release-20261227/tests/ui_phase2b).
[Datenmodell / Data model](../database/SIGNATURE_RELEASE.md).


## Sicherheitslabor 31.12.2026 – Phase 2B / Security laboratory

**Experimenteller Vorlauf, kein Phasenabschluss / Experimental preparation, not phase completion.** [Separater Laborstand und Gegenprüfung](SICHERHEITSLABOR_20261231.md) — DB-04, DB-06 und DB-07 verfügen über neue Python-Prototypen und 29 unabhängig reproduzierte Offline-Tests; produktive Akteurs-/Sitzungsbindung, SQL-Dienstrechte, Hardware-Schreibfreigabe und Audit-Erweiterung bleiben offen. DB-10 teilweise, DB-11 Quellenprüfung/Feldzuordnung offen. Phase 3/4 vorbereitet, nicht freigegeben. Keine Produktionsfreigabe. / New prototypes for DB-04/06/07, 29 independently reproduced offline tests; real actor/session binding, service grants, hardware approval and audit remain pending. DB-10 partial, DB-11 pending; phases 3/4 prepared but not released.


### EXT-20261231-002 – Nachweisbasierte Arbeitspakete / Evidence-based work packages (31.12.2026)

- DB-06/07: ARENA2-20261231-001 kontrolliertes Definer-/Dienstrollen-Deployment; LAB-001 Actor-/Sitzungsbindung, LAB-003 privilegierte Audit-Ebene bleiben offen. / Controlled definer deployment, trusted actor binding and privileged audit retention remain pending.
- DB-07: ARENA2-20261231-002 fachliche Entscheidung zur Statushistorie; ARENA2-20261231-003 semantische Triggerprüfung; keine pauschalen Fehlerbehauptungen. / Decide status history and complete semantic trigger audit.
- F4/F18/Phase 8: ARENA2-20261231-004 Browser/PDF/Krypto, physische Hardware, Vollcore-Last, Recovery weiterhin NOT_RUN. / Runtime acceptance remains NOT_RUN.
- ARENA2-20261231-005: SETUP/Harness-Nachlauf PASS; kein Core-Fix notwendig nach derzeitiger Evidenz. / Harness rerun passed, no proven core fault.

[Originale Nachweise, Prototypen und Gegenprüfung](ARENA_TIEFENPRUEFUNG_20261231.md). Keine Änderung der Abnahmegrenzen.


## 31.12.2026 – APP-TPL-20261231 / Application template

**31.12.2026 – APP-TPL-20261231:** Ausführbare gemeinsame [Anwendungsschablone](ANWENDUNGSSCHABLONE_20261231.md): lokaler Aufruf ohne HTTP oder Loopback-HTTP; KI aus, Offline-Regeln, lokales Modell oder optional OpenAI. 12/12 neue Tests und 29/29 Original-Labortests bestanden; keine SQL-, Hardware- oder Produktivabnahme. Beide Arena-App-Archive unverändert erhalten.

**31 Dec 2026 – APP-TPL-20261231:** Executable common [application template](ANWENDUNGSSCHABLONE_20261231.md): direct local calls or loopback HTTP; AI off, offline rules, local model or optional OpenAI. 12/12 new and 29/29 original lab tests passed; no SQL, hardware or production acceptance. Both original Arena app archives preserved.

Nächster Schritt / Next step: SQL-Adapter mit Actor-Bindung und atomarer Freigabe; reale Provider und Hardware NOT_RUN. / SQL adapter with actor binding and atomic release; live providers and physical hardware NOT_RUN.


## 31.12.2026 – APP-V2-20261231 / Parallel experimental integration

**31.12.2026 – APP-V2-20261231:** Phase 2B läuft; Phasen 3 und 4 sowie erste Teile von Phase 5 werden parallel experimentell umgesetzt. [Eigenständige Übergabe](UEBERGABE_20261231.md) mit Startanleitung, Schnittstellenvertrag, Modulstatus und Abnahmekriterien. Arena v2 byteidentisch archiviert; QR-Lesefreigabe, Büro-/Finanz-/Formularmetadaten in gemeinsamer Schablone integriert. 19/19 Schablonentests PASS. SQL-Spiegel bewusst nicht aktiviert; echte SQL-Atomarität, Hardware und QR-Geräteabnahme offen.

**31 Dec 2026 – APP-V2-20261231:** Phase 2B remains open; phases 3, 4 and initial parts of phase 5 proceed experimentally in parallel. [Standalone handover](UEBERGABE_20261231.md) with setup, interface contract, module status and acceptance gates. Arena v2 archive preserved byte-for-byte; QR read release, office/finance/form metadata integrated in the shared template. 19/19 template tests PASS. Unsafe SQL mirror excluded; SQL atomicity, actual hardware and QR device acceptance remain open.

APP-V2-001: revoked registration defect reproduced; no register route in shared lab. APP-V2-002: SQL failure/memory inconsistency reproduced; unsafe mirror excluded, SQL fix OPEN. APP-V2-003: one grant per request selected, replay/revocation tested. APP-V2-004: preview-only login kept out of shared service. Independent original checks 9/9 HTTP, 7/7 offline E2E + 1 NOT_RUN, 29/29 lab; integrated 19/19. Separate evidence, not summed. Historical migrations, baseline and original archives unchanged.
