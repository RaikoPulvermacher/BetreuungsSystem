# BetreuungsSystem

**Ausführliche Projektdokumentation / Detailed project documentation:** [🇩🇪 Deutsch](docs/DOKUMENTATION_DE.md) · [🇬🇧 English](docs/DOCUMENTATION_EN.md)

Modulare, datenbankgestützte Software zur Unterstützung der rechtlichen Betreuung: Antragsverwaltung, Fallverwaltung, Dokumente, Bearbeitungsstände und Kommunikation zwischen Betreuern und betreuten Personen.

**Status / Status (27.12.2026):** Phase 2B: 25 Migrationen, 170 Tabellen, 1.819 Feldkennungen; bestehende 15 MySQL-Testgruppen und 2 neue Rechtsdaten-Teststufen bestanden ([CI #117](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52143887366)). DB-10 teilweise umgesetzt; DB-11, Backend, fachliche Abnahme, Portal und produktive Sicherheit offen. / Phase 2B: 25 migrations, 170 tables, 1,819 field codes; existing 15 MySQL groups and 2 legal-data stages passed. No production deployment.

**Datenbank-Selbstprüfung 024 / Database self-check:** 1.746 eindeutige Feldcodes / 1,746 stable field codes, 17 Fehlerarten / error types, fünf Diagnosetabellen / diagnostic tables, automatische Schreibguards, Vorabprüfung und Schemaabgleich / automatic write guards, candidate preflight and schema checks. [Details](database/INTEGRITY.md) · [Feldcodes / Field codes](database/FIELD_CODES.csv) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651). Kein produktiver Rollout / No production deployment.

**Migration 025 (technisch getestet / tested, 27.12.2026):** [Rechtsdatenfundament und XML-Import](database/LEGAL_XML.md); additiv 10 Tabellen, 73 Feldcodes; 7 Originalquellen (3.988 Datensätze) tatsächlich in isolierter MySQL-8.4-CI importiert, Notfallentwurf mit 4 tatsächlichen Normreferenzen getestet. Fachliche Abnahme und DB-10/11 offen. / Source-grounded tested foundation; prior 024 baseline remains unchanged.

**Aktueller Entwicklungsschwerpunkt Phase 2B / Current development priority (26.12.2026):** DB-10 – Grundrechte, Normenhierarchie, versionierte Gesetze/Paragraphen und rechtsgrundlagenbezogene Prüfung; DB-11 – reale bundesweite, regionale, kommunale und trägerspezifische Formularfelder samt Norm- und Datenfeldzuordnung. DB-10 teilweise umgesetzt (025), DB-11 offen; vor Phase 3 fachlich und technisch im definierten Umfang abzunehmen. Keine automatische Rechtsentscheidung. / DB-10 covers fundamental rights, legal hierarchy, versioned laws/provisions and source-grounded checks; DB-11 covers real national, regional, municipal and provider form fields mapped to norms and data fields. DB-10 is partly implemented and technically tested (025); DB-11 remains pending. Domain acceptance before phase 3. No automated legal determination. [DB-10 / DB-11](docs/ROADMAP.md#phase-2b--rechtsgrundlagen-und-formularfelder--legal-foundation-and-form-fields).

[Aktueller Entwicklungsstand / Current development status](docs/PROJEKTSTATUS.md) · [MySQL 8.4 CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049)

**Test- und Fehlerhistorie / Test and failure history (Auswertung / review 23.12.2026):** 103 historische CI-Läufe / historical CI runs, 93 erfolgreich / successful, 10 fehlgeschlagen / failed (Konsistenztests übersprungen / consistency tests skipped). [Ursachen, Korrekturen und Nachtests / Causes, fixes and retests](docs/TESTHISTORIE.md).

**Historischer Nachtest der Phase 2A / Historical phase 2A retest (23.12.2026):** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) – 14/14 Migrationen / migrations und 12/12 Testgruppen / test groups bestanden / passed, MySQL 8.4.13. Historische Ursachen und konkrete Codekorrekturen / Historical causes and exact code changes: [Testhistorie](docs/TESTHISTORIE.md).

**DB-05 / Russischer Sprachpilot / Russian locale pilot:** 35 russische Systembegriffe / Russian system labels, DE/EN unverändert / unchanged, Erweiterung per Datensatz getestet / record-only extension tested. [Dokumentation / Documentation](database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

**Hauptzweig / Main branch (23.12.2026):** [CI #106 – main](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220/job/158537268412) – 15/15 Migrationen / migrations, 13/13 Testgruppen / test groups bestanden / passed; DE/EN bytegleich / byte-identical; Russisch und temporärer Bulgarisch-Test erfolgreich / Russian and temporary Bulgarian test passed.

**Geplant / Planned – F17-LP:** Eigenständiges GitHub-Teilprojekt für optionale Sprachpakete, z. B. Arabisch, Französisch, Dänisch, Niederländisch und einzelne slawische Sprachen, importierbar in die vorhandene MySQL-Datenbank. / Separate GitHub subproject for optional language packs, e.g. Arabic, French, Danish, Dutch and individual Slavic languages, importable into the existing MySQL database. DE/EN bleiben Referenzsprachen / remain reference languages. [Roadmap](docs/ROADMAP.md#f17-lp--separates-github-projekt-für-sprachpakete--separate-github-project-for-language-packs).

**Externe Sprachprüfung / External locale review EXT-001 (23.12.2026):** DeepSeek bestätigt den Mechanismus statisch; keine eigene MySQL-Ausführung. CI #106 erneut als erfolgreich verifiziert; dauerhafte Sprachpaketinstallation und Upgrade bleiben geplant. / DeepSeek confirms the mechanism by static review, not independent MySQL execution. CI #106 reverified successful; persistent pack installation and upgrade remain planned. [Testhistorie / Test history](docs/TESTHISTORIE.md).

**Neu / New (26.12.2026):** Adrians unveränderte [SGB-XII-Grundfassung 2.0 mit dokumentierter E-Mail-Freigabe](baseline/sozialhilfe-assistent-2.0/README.md) · [Problembeschreibung / Problem statement](docs/PROBLEMBESCHREIBUNG.md) · [Roadmap-Abgleich / Roadmap alignment](docs/ROADMAP.md#integration-der-sozialhilfemanager-roadmap--social-assistance-manager-roadmap-integration) · [Datenstruktur / Data structure](database/SOCIAL_ASSISTANCE.md). SQL-Bestand unverändert / SQL baseline unchanged.

## Ausgangspunkt und Beteiligte

- Destiny Rai-Ko Pulvermacher – Initiatorin dieses Repositorys, technische Konzeption und Weiterentwicklung.
- Adrian Beer – Entwickler des bestehenden Sozialhilfe-Assistenten 2.0 und fachlicher Ausgangspunkt des Projekts. Eine mögliche gemeinsame Weiterentwicklung ist besprochen; am 25.12.2026, 23:31:27 MEZ genehmigte er per E-Mail die öffentliche GitHub-Veröffentlichung seines damaligen SGB-XII-Assistenten.

Der Sozialhilfe-Assistent 2.0 (Stand 22.12.2026) wurde auf Funktionsebene anhand eines separat bereitgestellten, fiktiven Testpakets untersucht. Nur die genehmigte unveränderte HTML-Grundfassung liegt separat unter [baseline/sozialhilfe-assistent-2.0](baseline/sozialhilfe-assistent-2.0/README.md); das übrige Testpaket bleibt privat. Es wird keine Mitautorenschaft an seinem bisherigen Quellcode beansprucht.

## Ziele

- Eigenständige Bottom-up-Entwicklung: zentrale organisationsbezogene Personenidentität, Fallbeziehungen, Datenintegrität, Historie und modulare Erweiterbarkeit zuerst; fremde Originaldateien nur nach ausdrücklicher Freigabe separat berücksichtigen.
- Frontend (HTML, CSS, JavaScript), Backend (Python/FastAPI) und MySQL-Datenhaltung trennen.
- Geschlossener Benutzerkreis: ausschließlich durch das Betreuungsbüro geprüfte, eingeladene Konten; jede Falloperation autorisieren, nur notwendige öffentliche Netzwerkports.
- Benutzer, Berechtigungen und Fälle eindeutig zuordnen.
- Kontaktwege, Wohnregionen und ausdrücklich bestätigte Zuständigkeiten lokaler Jobcenter, Sozialämter und weiterer Stellen verwalten.
- Daten historisch erhalten; Gültigkeit unabhängig von der Importreihenfolge bestimmen.
- Bearbeitungsstände für betreute Personen zugänglich machen.
- Optional: installierbare PWA und später Android-/iOS-App über dieselbe abgesicherte Server-API.
- Kernfunktion: freigegebene Finanzübersicht und nachvollziehbare Geldanfragen direkt an das zuständige Betreuungsbüro, ohne automatische Auszahlung.
- Reproduzierbare Tests ausschließlich mit erfundenen Daten durchführen.

## Aktueller Funktionsumfang und Zielbild / Current scope and target

Die SQL-Basis umfasst inzwischen auch Gesundheits-/Hilfenetzdaten, Beschäftigung, Sozialleistungen, Verträge, Konten, gerichtliche Neuaufnahme, kontrollierte Formularübernahmen und logische QR-Datenreferenzen. Die geplante Gesamtanwendung trennt physisch Web- und Datenbankserver; der Zugriff erfolgt ausschließlich über die autorisierte API. Geschlossene Kontenanlage, gerätegebundener QR-Login, kryptografische Hardware-Schlüssel für Betreuer, Änderungsanträge mit siebentägigem Bearbeitungsfenster, dynamische Sprachen und mobile Apps sind noch nicht produktiv implementiert.

The SQL foundation also covers health/care networks, employment, benefits, contracts, bank accounts, court intake, checked form transfers and logical QR data references. The target application separates web and database hosts physically and uses an authorized API for access. Closed enrollment, device-bound QR login, cryptographic staff hardware keys, amendment requests with a seven-day review window, dynamic languages and mobile apps are not yet production implementations.

**Konkretisierungen vom 23.12.2026 / Refinements of 23 December 2026:** Hardware-Schreibfreigabe mit Haupt-/Ersatzschlüssel und Rotation, einstündige App-gebundene QR-Datenfreigabe, differenzierte Unterstützung, zweckgebundene Einwilligungen und offene Änderungsanträge nach sieben Tagen; Fachkatalog angefragt. / Hardware write approval with primary/backup key and rotation, one-hour app-bound QR sharing, individual support, purpose-bound consent and pending amendments after seven days; practitioner catalog requested. Vorhandene SQL-Basis wird genutzt; neue Anforderungen noch nicht implementiert/getestet. / Reuse existing SQL foundations; new requirements not implemented/tested. [Roadmap](docs/ROADMAP.md).

## Dokumentation / Documentation

- [Aktueller Entwicklungsstand / Current development status](docs/PROJEKTSTATUS.md)

- [Bestandsanalyse](docs/BESTANDSANALYSE.md)
- [Architektur und Datenmodell](docs/ARCHITEKTUR.md)
- [Phase 1 – Fachliches Datenmodell](docs/DATENMODELL.md)
- [Phase 1 – Modellprüfung](docs/PHASE1_TESTFAELLE.md)
- [Schrittweiser Entwicklungsplan](docs/ENTWICKLUNGSPLAN.md)
- [Roadmap – grafischer Entwicklungsablauf](docs/ROADMAP.md)
- [Roadmap 2 – Betreuungspraxis und Systemintegration / Practice and system integration](docs/ROADMAP_BETREUUNGSPRAXIS.md)
- [Programmablaufplan (PAP) – Antrags- und Änderungsverarbeitung](docs/PAP.md)

## Lizenz

Die neu erstellten Projektinhalte stehen unter der [Pulvermacher Open Research License (PORL), Version 1.0](LICENSE), unverändert aus dem [PORL-Repository](https://github.com/RaikoPulvermacher/PORL). Fremdmaterial und insbesondere Adrians bestehender Quellcode werden dadurch nicht neu lizenziert. Die PORL ist ursprünglich auf Forschungsinhalte ausgerichtet; die ausdrückliche Ausgestaltung für Software wird vor einer späteren Freigabe gemeinsam geklärt.

Keine echten Sozial-, Gesundheits- oder Kontodaten, keine Zugangsdaten und keine produktiven Datenbankdateien veröffentlichen.

## Datenbank / Database (Phase 2)

- [Dokumentation / Documentation](database/README.md)
- [Datenwörterbuch / Data dictionary](database/DATA_DICTIONARY.md)
- [Betreuungspraxis / Practice SQL (016–023)](database/PRACTICE.md) · [CI #111 – SQL 016–023](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004298763)
- [Migrationen / Migrations](database/migrations)
- [MySQL-Tests / MySQL tests](tests/mysql)

## English project overview

BetreuungsSystem is an independent, bottom-up legal guardianship application developed by Destiny Rai-Ko Pulvermacher under PORL 1.0. Adrian Beer's Sozialhilfe-Assistent 2.0 inspired the project; his unchanged HTML baseline is separately archived following explicit email permission on 25 Dec 2026 at 23:31:27 CET; the remaining test package stays private. See [permission and provenance](baseline/sozialhilfe-assistent-2.0/README.md) and [problem statement](docs/PROBLEMBESCHREIBUNG.md). The goal is to support care-office administration and increase transparency for clients themselves.

The central MySQL data model separates organization, person, user account, case, application and external references. It includes versioned facts, financial snapshots and funds requests, contacts and regions, configurable institutions, court duties, individually activated modules, official form catalogs, care profiles, intake, checked data transfers and recipient-bound QR references. The current schema contains 160 tables in 24 migrations; the latest documented MySQL 8.4 run passed 15 test groups. Migrations 016–023 add initiative links, office intake, workflow, accounting, private participation, rule packages and integration metadata. There are 93 form families, 43 institution types, 25 modules and 29 semantic reuse policies (27 active). The BA PDF manifest records 15 locally examined original forms and 1,341 fields; 64 are initial mapping candidates, not approved full mappings. Original PDF binaries are not public.

Planned architecture: Python/FastAPI, HTML/CSS/JavaScript, a physically separate private MySQL host and restricted API access. Closed enrollment, hardware-backed staff authentication, separately planned cross-device QR sign-in, client amendment requests, responsive multilingual portal, PWA/native app and optional read-only LLM assistant remain planned, not operational. No production data. See the [current status](docs/PROJEKTSTATUS.md), [architecture](docs/ARCHITEKTUR.md), [roadmap](docs/ROADMAP.md) and [security requirements](docs/SICHERHEIT.md).

## Finanzmodul und KI-API / Financial module and LLM API

- [Finanzmodul / Financial module](database/FINANCE.md)
- [KI-Auskunft / LLM status assistant](docs/KI_API.md)
- [OpenAPI-Vertrag / OpenAPI contract](api/openapi.json)

Finanzdatenbank implementiert; API-Vertrag ist ein Entwurf, noch kein laufender Endpunkt. / Financial database implemented; API contract is a draft, not a running endpoint.

- [Kontakte, Regionen und Behörden / Contacts, regions and authorities](database/CONTACTS_REGIONS.md)

## Sicherheit / Security

[Verbindliche Sicherheitsarchitektur / Mandatory security architecture](docs/SICHERHEIT.md). Keine öffentliche Selbstregistrierung; intern betriebene Datenbank; Zugriff nur für geprüfte berechtigte Konten; Sicherheitsabnahme vor Pilotbetrieb. / No public self-registration; private database; access only for verified authorized accounts; security acceptance before pilot. Deployment/authentication are not yet implemented.

## Erweiterbare Institutionen / Extensible institutions

[Konfigurierbare Typen, Zusatzfelder und Erweiterungspunkte / Configurable types, custom fields and extension points](database/INSTITUTIONS.md). Migration 005 erweitert das Schema auf 31 Tabellen und 28 initiale Institutionentypen. Neue Kategorien und unterstützte Eingabefelder sollen nach Umsetzung der generischen API/Formulare ohne Codeänderung konfigurierbar sein. / Migration 005 expands the schema to 31 tables and 28 initial institution types. New categories and supported fields can be configured without code changes once the generic API/forms are implemented.

## Kernfeature F7 – Gerichtliche Aufgabenbereiche und Modulfreigaben / Court duties and module activation

Migration 006: sieben Tabellen, insgesamt 38. 17 Aufgabenkreis-Kategorien, 24 Module; Beschluss, Einwilligungsvorbehalt, praktische Unterstützung sowie Büro-/Portalaktivierung und technische Fallrechte bleiben unabhängig. Neues Modul standardmäßig aus. / Migration 006: seven tables, 38 total. 17 scope categories, 24 modules; court decision, consent reservation, practical support, office/portal activation and technical case grants remain independent. Modules off by default.

[Dokumentation / Documentation](database/GUARDIANSHIP_MODULES.md). [Integrationstest / Integration test](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51059212210) bestanden / passed. Keine produktive Rechtefreigabe oder Benutzeroberfläche bisher / No production authorization or UI yet.

## Kernfeature F8 – Amtliche PDF-Formulare / Official PDF forms

Migration 007: sieben Tabellen (45 insgesamt), 18 initiale Formulargruppen und 17 semantische Datenschlüssel. Versionierte PDF-Vorlagen, exakte Dateihashes, Feldmapping, Freigabe/Widerruf je Büro, fallbezogene Eingabeversionen und erzeugte Dokumente. / Seven tables (45 total), 18 initial form families and 17 semantic data keys; versioned templates, exact hashes, field mapping, office-level approval/withdrawal, case-bound input revisions and generated documents.

[Dokumentation / Documentation](database/PDF_FORMS.md). Historischer Stand 007; die lokale PDF-Analyse folgte mit 009. Vollständige Feldzuordnung bleibt offen. / Historical migration 007 status; local PDF analysis followed with 009. Complete mapping remains pending.

## F9 – Verwaltung, Versicherungen und Steuererklärungen / Administration, insurance and tax returns

Migration 008: sechs zusätzliche Tabellen (51 insgesamt), 43 Institutionentypen, 86 Formulargruppen, 12 Fachbereiche, 27 rechtliche Referenztags, 29 semantische Datenschlüssel und 25 Module. Neue Arten, Rechtsgrundlagen, Formulare und Quellen werden konfiguriert; Rechts-Tags sind keine automatische Anspruchsprüfung. Jahresbezogene Steuerformulare müssen zum Antragsjahr passen. / Six additional tables (51 total), 43 institution types, 86 form families, 12 domains, 27 legal tags, 29 semantic keys and 25 modules. Configure additional types, laws, forms and sources; legal tags do not establish eligibility. Annual tax forms must match the application year.

[Dokumentation / Documentation](database/ADMINISTRATION_TAX.md). [MySQL 8.4 – alle acht Migrationen und sieben Testgruppen bestanden / all eight migrations and seven test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51062434388). Historischer Stand von Migration 008; lokale BA-PDF-Analyse folgte mit 009. Steuerberechnung, ELSTER-Übermittlung und externe Kontozugriffe bleiben offen. / Historical migration 008 snapshot; local BA PDF inspection followed with 009. Tax calculation, ELSTER transmission and external account access remain pending.

## Erste echte PDF-Integration / First actual PDF integration (22.12.2026)

Migration 009: 93 Formulargruppen, weiterhin 51 Tabellen. 15 amtliche Jobcenter-PDFs (Stand 10/2026) lokal unverändert heruntergeladen und technisch analysiert; 1.341 tatsächliche PDF-Felder und 64 erste Zuordnungskandidaten. HA/WBA mit je acht fiktiven Feldern ausgefüllt und geprüft. Ein PDF (SV) wegen eingebetteter Datei blockiert. Keine dritte Seite oder Original-PDF-Datei im öffentlichen Repository; privater Originaldatei-Import über Skript. / 93 form families, still 51 tables. 15 original official PDFs downloaded and inspected locally, 1,341 actual fields and 64 initial mapping candidates. HA/WBA tested with eight fictional inputs each; SV blocked due to embedded attachment. Public repo contains no PDF binaries; local import via script.

[Details / Details](forms/README.md). [MySQL 8.4: neun Migrationen und acht Testgruppen bestanden / nine migrations and eight test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51064264110). Keine produktive Vorlagenfreigabe, vollständige Zuordnung oder Übermittlung. / No production template approvals, complete mapping or submission.

## F10 – Zentraler wiederverwendbarer Datenbestand / Canonical reusable client facts

Migration 010 ergänzt drei Tabellen (54 insgesamt) und geschützte Datenbankroutinen. 29 semantische Datenschlüssel mit expliziter Wiederverwendungsregel, typisierten und versionierten Werten, Herkunft und fachlicher Gültigkeit. Ein Wert kann manuell ohne PDF bestätigt oder aus einer genau zugeordneten Formularrevision übernommen werden. / Three tables (54 total) and guarded routines. 29 semantic keys with explicit reuse policies, typed versioned values, provenance and business validity. Confirm manually without a PDF or transfer from an exact mapped form revision.

[Dokumentation / Documentation](database/REUSABLE_FACTS.md). Backend/GUI und vollständiger Formular-Resolver ausstehend; keine automatische Übernahme, keine neuen Berechtigungen durch einen Formularwert. / Backend/UI and complete form resolver pending; no automatic reuse or grants from a form value.


## Erweitertes Profil und Neuaufnahme / Extended profile and onboarding

Migrationen 011–012: 22 zusätzliche Tabellen (76 insgesamt); 16 erweiterbare Aufnahmefragekategorien. Ärzte, Hilfenetz, Einrichtungen, Beschäftigung, Sozialleistungen, GdB/Pflegegrad, Haushalt, Aufgaben, Korrespondenz, Verträge und Buchungen sowie gerichtliche Neuaufnahme und notwendige Empfängerprüfung. / 22 additional tables (76 total): profile, care network, employment, benefits, disability and care grade, household, office workflows, contracts, ledger and court appointment intake.

[Zweisprachige Spezifikation und Aufnahme-PAP / Bilingual specification and intake flow](database/CLIENT_PROFILE_INTAKE.md).

- [ ] Backend: geprüfte PDF/OCR-Kandidaten, aktuelle Fakten und offene Fragen ermitteln; individuellen PDF-Aufnahmebogen und Portalformular generieren. / Verified PDF/OCR candidates, current facts, missing questions and individual PDF/portal intake forms.
- [ ] Empfängerkandidaten nach gültigem Aufgabenkreis und tatsächlicher Zuständigkeit, Nachweis minimieren, manuell freigeben, sicheren Versand protokollieren; keine pauschale Ausweisweitergabe. / Candidate recipients by effective scope and actual jurisdiction, minimal proof, human approval, secure dispatch evidence.
- [ ] Datenschutz, Lese- und Schreibrechte je Fachbereich, transaktionale Auditierung, Verschlüsselung, Aufbewahrung, Backup und Wiederherstellung testen. / Test privacy, domain access, transactional audit, encryption, retention, backup and recovery.


[MySQL 8.4 – 12 Migrationen angewendet und 10 Testgruppen bestanden / 12 migrations applied and 10 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070138301) (22.12.2026). Ausschließlich fiktive Testdaten; keine Produktions- oder Datenschutzabnahme. / Fictional test data only; no production or privacy acceptance.


## Datenschutz und geprüfte Übernahme / Privacy and checked transfer (Migration 013)

Fünf zusätzliche Tabellen (81 insgesamt). Getrennte Datenschutzhinweise, fallbezogene Einwilligungs-/Schweigepflichtprüfung, Versicherungsvertragsidentität und transaktionale Feldübernahme mit Konfliktbegründung und Ausgabesperre. / Five additional tables (81 total): notice evidence, disclosure review, policy identity and transactional field copy, conflict rationale and output guard. 29 Wiederverwendungsregeln, 27 aktiv; Policen-/Schadennummern generisch deaktiviert, bis der konkrete Vertrags-/Schadenkontext geprüft werden kann. / 29 reuse rules, 27 active; unsafe generic policy/claim keys disabled.

[Zweisprachige Spezifikation, PDF-Anlage und PAP / Bilingual specification, PDF annex and flow](database/PRIVACY_TRANSFER_CONSISTENCY.md).

- [ ] Rechtlich geprüfte Datenschutzhinweise und separate freiwillige Einwilligungs-/Schweigepflichtentbindung als dynamische PDF-Anlage, Nachweiserfassung und aktuelle Widerrufs-/Geltungsprüfung vor jeder Weitergabe. / Reviewed privacy information, separate optional consent/release PDF annex, evidence and per-disclosure validity/revocation checks.
- [ ] Zielkontext für Versicherungsvertrag, versichertes Objekt, Schadenfall, Behörden und Zeiträume eindeutig binden; Abweichungen anzeigen, Pflichtbegründung erfassen und freigeben, offene Konflikte nicht exportieren. / Bind exact insurance contract, insured object, claim, authority and period; show differences, require rationale, approve and block unresolved output.
- [ ] Vollständige Feld-/Format-/Pflichtfeldprüfungen, UI, Berechtigungs- und Regressionstests mit fiktiven Daten. / Full mapping, format and required field checks, UI, permissions and regression tests with fictional data.


[MySQL 8.4 – 13 Migrationen und 11 Testgruppen erfolgreich / 13 migrations and 11 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51071248690) (22.12.2026). Fiktive Testdaten; kein produktiver Betrieb und keine rechtliche/Datenschutzabnahme. / Fictional test data only; no production or legal/privacy acceptance.


## Logische Datenadressen und QR-Referenzen / Logical data addresses and QR references (Migration 014)

Fünf zusätzliche Tabellen (86 insgesamt): interne Falladressen, typisierte aktuelle oder historische Ziele, empfängergebundene Zufallsreferenzen (nur Hash gespeichert), Widerruf und Einlösungsprotokoll. / Five additional tables (86 total): logical case aliases, typed current/pinned targets, recipient-bound random references (hash only), revocation and redemption history.

[Zweisprachige Spezifikation und PAP / Bilingual specification and flow](database/QR_REFERENCE_ADDRESSES.md).

- [ ] QR-Symbol nach Standard ISO/IEC 18004 lokal/serverseitig generieren, E-Mail-Link und Kamera/PWA/App anbinden; nur zufällige Referenzen ohne personenbezogene Daten. / Render standard QR locally/server-side, email link and camera/PWA/app integration; opaque random references only.
- [ ] Authentifizierte API-Auflösung, MFA, Rechteprüfung bei jedem Zugriff, Widerruf/Ablauf, Rate-Limit, kein Token-Logging, Updateformular und Konsistenzprüfung. / Authenticated API redemption, MFA, per-request rights, expiry/revocation, rate limits, no token logging, update form and consistency check.
- [ ] Erweiterbare Fachziele, historische Vergleichsansicht, rechtlich geprüfte Aufbewahrungs-/Archiv-/Löschregeln, Backup/Restore, Sicherheitstest. / Extensible domain targets, historical comparison, reviewed retention/archive/deletion rules, backup/recovery, security acceptance.


[MySQL 8.4 – 14 Migrationen und 12 Testgruppen erfolgreich / 14 migrations and 12 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) (22.12.2026). Fiktive Testdaten; noch keine produktive API/App oder Sicherheitsabnahme. / Fictional test data only; no production API/app or security acceptance yet.
