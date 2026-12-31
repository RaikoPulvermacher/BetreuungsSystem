# Datenbank / Database – Phase 2

**31.12.2026 / Aktueller Stand:** physischer Inhalt dieses Zweigs weiterhin 26 Migrationen; PR #2 enthält separat 027; im kombinierten Arena-Review 27 Migrationen und 846 Trigger. PR #3 Quellenkandidaten, PR #4 isoliertes Python-Sicherheitslabor; keine neuen SQL-Migrationen in PR #4. [Status](../docs/PROJEKTSTATUS.md) · [Labor](../docs/SICHERHEITSLABOR_20261231.md) · [Anwendungsplanung](../docs/ANWENDUNGSMODULE_20261231.md). / This branch retains 26 migrations; unmerged PR #2 adds 027. PR #3 candidates and PR #4 separate lab do not modify SQL. Historical counts below preserved.

**Stand / Status:** 27.12.2026, 23:38 MEZ · 26 Migrationen, 175 Tabellen, 1.870 Feldkennungen; MySQL-Selbstprüfung `PASS 175 1870 0` (27.12.2026 23:33:29 MEZ), [SQL-Testzweig](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432), [Browser-Testzweig](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227). 15 bisherige MySQL-Gruppen, 2 Rechtsdaten-Teststufen und Signaturfreigabe-Tests erfolgreich; 26 migrations, 175 tables, 1,870 stable field codes. DB-10 teilweise umgesetzt; DB-11, produktives Backend, fachliche und Sicherheitsabnahme offen. Kein Produktionsbetrieb.

**Datenbank-Selbstprüfung 024–026 / Database self-check:** 1.870 eindeutige Feldcodes / 1,870 stable field codes (024: 1.746 / 1,746), 17 Fehlerarten / error types, fünf Diagnosetabellen / diagnostic tables, automatische Schreibguards, Vorabprüfung und Schemaabgleich / automatic write guards, candidate preflight and schema checks. [Details](INTEGRITY.md) · [Feldcodes / Field codes](FIELD_CODES.csv) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651). Kein produktiver Rollout / No production deployment.

**27.12.2026 · Phase 2B – persönliche Hinterlegung und zweckgebundene Unterschriftsfreigabe:** Architektur: Destiny Rai-Ko Pulvermacher; Programmierung, Tests und Dokumentation: ChatGPT. Additive Migration 026: 5 Tabellen, 51 Feldkennungen, 15 Schreibguards. 23:33:29 MEZ MySQL-Tiefenprüfung ohne Befund; 23:38:02 MEZ echte Browser-/MySQL-Signaturtests einschließlich PDF-Testbild; 23:38:05 MEZ gesamter HTML-Test bestanden, 34.782 Hilfetextkombinationen, 17 reale Testszenarien; 23:38:07 MEZ temporäre Datenbank entfernt (`remaining_test_database=0`). Nur fiktive Grafik und simulierte Rollen; keine echte Signatur, E-Mail, Bankverbindung oder produktive UI. / Additive signature-release foundation; isolated browser test passed, production security and legal acceptance pending. [SQL CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432) · [Browser CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227) · [separater Testzweig](https://github.com/RaikoPulvermacher/BetreuungsSystem/tree/test/signature-release-20261227/tests/ui_phase2b). [026](SIGNATURE_RELEASE.md).

**Migration 025 (technisch getestet / tested, 27.12.2026):** [Rechtsdatenfundament und XML-Import](LEGAL_XML.md); additiv 10 Tabellen, 73 Feldcodes (170 Tabellen/1.819 Codes), lokaler Parser-/Notfalltest, 7 Originalquellen (3.988 Datensätze) und MySQL-CI #116 erfolgreich (Live-Quellenabrufe fehlgeschlagen und protokolliert); #117 und #119 inklusive tatsächlichem Originaldaten-Replay erfolgreich; DB-10 teilweise umgesetzt, DB-11 und fachliche Abnahme offen. / Tested legal-source foundation; prior verified 024 baseline remains unchanged.

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md) · [Entwicklungschronik / Timestamped development history](../docs/ENTWICKLUNGSHISTORIE.md) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651)

Neue SQL-Erweiterung: [Betreuungspraxis 016–023](PRACTICE.md) · [CI #111 – SQL 016–023](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004298763). Upgrade nach 015 in aufsteigender Reihenfolge. Die Abschnitte zu einzelnen Migrationen beschreiben historische Ausbaustufen. / Sections about individual migrations describe historical increments.

## Deutsch

### Aufbau

- Zielsystem: MySQL 8.4, InnoDB, UTF-8 (utf8mb4), Zeitstempel in UTC.
- Migration 001 erstellt 17 Tabellen für Organisationen, Benutzer, Berechtigungen, Fälle, Anträge, unveränderliche Historie, Import, Status, Dokumente, Kommunikation, Audit und Übersetzungen.
- Migration 002 erstellt eine transaktionale Schreibprozedur, unveränderliche Historie/Versionen per Trigger und dokumentiert die stichtagsbezogene Abfrage.
- Stabile technische Bezeichner in Englisch. Die Tabelle `labels` enthält DE/EN/RU-Systembegriffe; der dynamische Katalog erlaubt Zusatzsprachen per Datensatz. Weitere Fachkataloge verwenden weiterhin zweisprachige Felder. Benutzer wählen `preferred_locale`. Personen-, Dokument- und Antragsinhalte werden nicht künstlich verdoppelt oder automatisch übersetzt.
- Zusammengesetzte Schlüssel und Fremdschlüssel binden jede fachliche Referenz an Organisation, Fall und Antrag. Einzigartige Vorgängerschlüssel verhindern zweite Wurzeln und Verzweigungen in der bestätigten Historie.
- Vollständige JSON-Snapshots sind die gewählte erste Darstellung der bestätigten Antragsstände. Geldbeträge in den Testbeispielen sind Ganzzahlen in Cent. Das konkrete Fachschema für alle Antragsfelder folgt später.

### Transaktionsablauf

```mermaid
flowchart TD
    A([Schreibvorgang / Write]) --> L["Antrag sperren / Lock application"]
    L --> B{"Fallrecht und Referenz gültig? / Authorized and reference valid?"}
    B -- Nein / No --> R[Rollback]
    B -- Ja / Yes --> C{"Ereignis-ID vorhanden? / Event ID exists?"}
    C -- Ja, identisch / Yes, identical --> D["Duplikat / Duplicate"]
    C -- Ja, abweichend / Yes, different --> R
    C -- Nein / No --> E{"Vorgänger bekannt und gültig? / Valid predecessor?"}
    E -- Nein / No --> R
    E -- Ja / Yes --> F["Snapshot und Version speichern / Insert snapshot and version"]
    F --> G["Audit schreiben / Write audit"]
    G --> H{Commit}
    H -- Fehler / Error --> R
    H -- Erfolg / Success --> I([Angenommen / Accepted])
```

Die Prozedur `append_confirmed_change` sperrt den Antrag mit `SELECT ... FOR UPDATE`, prüft fallbezogene Schreibrechte, behördliche Referenz-ID, Ereignis-ID, Vorgängerhash und Datum. Snapshot, Versionszeile und Audit-Eintrag werden gemeinsam bestätigt oder zurückgerollt. Ein fehlender Vorgänger führt zu `PENDING_PREDECESSOR`, nicht zu einer bestätigten Änderung. Der künftige Backend-Import muss wartende Elemente in `import_items` verwalten und erneut prüfen, sobald der Vorgänger vorhanden ist. Die Datenbank verhindert das stille Überschreiben bereits bestätigter Daten; sie führt keine automatische fachliche Konfliktlösung durch.

Die SHA-256-Prüfsumme der MySQL-JSON-Darstellung ist für die interne Snapshot-Prüfung gedacht. Eine interoperable kanonische Ereignissignatur, Verifikation des Quelldokuments und zuverlässige Altwert-Validierung gehören in das Backend. Die Prozedur überprüft die vom aufrufenden Dienst übergebene Vorgängerprüfsumme; sie kann ohne authentifizierte Quelle nicht wissen, ob ein neuer Wert fachlich richtig ist.

### Installation nur in einer frischen Testdatenbank

MySQL-Server 8.4 und mysql-Kommandozeilenclient bereitstellen. Eine leere Datenbank `betreuung_test` anlegen und einen Testbenutzer konfigurieren. Zugangsdaten ausschließlich lokal setzen, nie produktive Daten verwenden.
```sh
mysql -h 127.0.0.1 -u root -p -e 'CREATE DATABASE betreuung_test CHARACTER SET utf8mb4;'
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/001_initial_schema.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/002_confirmed_history.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/003_financial_requests.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/004_contacts_regions_authorities.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/005_configurable_institutions.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/006_guardianship_modules.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/007_official_pdf_forms.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/008_open_administration_tax.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/009_ba_form_families.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/010_reusable_client_facts.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/011_client_profile_operations.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/012_guardianship_intake.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/013_privacy_and_transfer_consistency.sql
mysql -h 127.0.0.1 -u root -p betreuung_test < database/migrations/014_qr_reference_addresses.sql
# MYSQL_PWD nur in isolierter Testumgebung setzen / only set in isolated tests
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_history.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_finance.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_contacts_regions.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_institutions.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_guardianship_modules.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_pdf_forms.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_administration_tax.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_ba_manifest.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_reusable_facts.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_profile_intake.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_privacy_transfer.py
MYSQL_DATABASE=betreuung_test python3 tests/mysql/test_qr_references.py
```
Die Tests benötigen passende lokale MySQL-Umgebungsvariablen (siehe Testdatei). Nicht erneut gegen eine bereits befüllte Testdatenbank ausführen. Nicht gegen eine produktive Datenbank ausführen.

### Abnahmegrenzen

Der erste Integrationslauf betraf Migrationen 001–002. Der letzte dokumentierte [GitHub-Actions-Integrationslauf](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) hat alle 14 Migrationen und zwölf Testgruppen auf MySQL 8.4 erfolgreich ausgeführt. Phase 2 wartet noch auf die fachliche Abnahme. Kein produktiver Einsatz. Datenbankrollen, echte Authentifizierung, Geheimnisverwaltung, Zugriffskontrolle für Leseoperationen und Aufbewahrungs-/Löschkonzept sind noch offen. Trigger schützen vor gewöhnlichen Änderungen/Löschungen, nicht vor Administratoren oder DDL. Anwendungskonten dürfen später keine unbeschränkten Schreibrechte auf die Historie erhalten. Gleichzeitige Feldänderungen und rückwirkende Korrekturen sind bewusst nicht automatisch umgesetzt.

## English

### Structure

- Target: MySQL 8.4, InnoDB, UTF-8 (utf8mb4), UTC timestamps.
- Migration 001 creates 17 tables for organizations, users, permissions, cases, applications, immutable history, imports, status, documents, communication, audit and translations.
- Migration 002 creates a transactional write procedure, immutable-history/version triggers, and documents the as-of-date query.
- Stable English machine identifiers; `labels` contains DE/EN/RU system terms; the dynamic registry permits languages by record insertion. Additional domain catalogs still use bilingual columns. Users select `preferred_locale`. Personal, document and application contents are not duplicated or automatically translated.
- Composite keys and foreign keys bind each business reference to its organization, case and application. Unique predecessor keys prevent multiple roots and branches in confirmed history.
- Full JSON snapshots are the initial representation of confirmed application states. Money in the test fixtures is represented as integer cents. The complete application field schema will be defined later.

### Transaction

`append_confirmed_change` locks the application with `SELECT ... FOR UPDATE`, checks case-specific write permission, authority reference ID, event ID, predecessor hash and date. Snapshot, version and audit record commit together or roll back. Missing predecessors yield `PENDING_PREDECESSOR`, not a confirmed change. The future backend import service must keep pending items in `import_items` and retry after the predecessor arrives. The database prevents silent overwrites of confirmed states but does not automatically resolve business conflicts.

The SHA-256 hash of MySQL's JSON representation is for internal snapshot integrity. Interoperable canonical event signatures, source verification and reliable prior-value validation belong to the backend. The procedure checks the caller-supplied predecessor hash; without an authenticated source it cannot determine whether a new value is factually correct.

### Installation and tests

Use the commands in the German section above with MySQL 8.4 and a fresh, empty test database. Set local test credentials via the environment (see the test script); do not use production data or rerun against a populated database. The MySQL test script checks chronological order, duplicates, reference and content conflicts, permissions, future-effective values, immutable history, cross-organization foreign keys and bilingual labels.

### Acceptance limitations

The initial run covered migrations 001–002. The last documented [GitHub Actions integration run](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) successfully applied all 14 migrations and ran twelve test groups on MySQL 8.4. Phase 2 awaits review. Not for production use. Database grants, actual authentication, secret management, read authorization and retention/deletion policy remain to be implemented. Triggers guard against ordinary updates/deletions, not administrators or DDL. Application accounts must not have unrestricted history-write privileges. Concurrent independent fields and retroactive corrections are deliberately not auto-merged.

## Erweiterung F3 / F3 extension

Migration 003 ergänzt drei Tabellen und zwei transaktionale Schreibprozeduren für Geldanfragen, Finanzübersichten und Statushistorie. Damit sind 20 Tabellen vorgesehen. / Migration 003 adds three tables and two transactional write procedures for funds requests, financial snapshots and status history, bringing the schema to 20 tables.

Siehe / See [FINANCE.md](FINANCE.md). Der erweiterte [MySQL-Integrationstest](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51054896932) mit Migration 003 und Finanztests wurde bestanden. / The extended MySQL integration test including migration 003 and finance tests passed.

## Erweiterung F5 / F5 extension

Migration 004 ergänzt sieben Tabellen für Kontakte, Wohnsitzhistorie, Regionen und Behördenzuordnung. Damit 27 Tabellen insgesamt; alle 16 Bundesländer sind eingetragen. Keine realen lokalen Behördenadressen importiert. / Migration 004 adds seven tables for contacts, residence history, regions and authorities. 27 tables in total; all 16 federal states seeded. No real local authority addresses imported.

[Dokumentation / Documentation](CONTACTS_REGIONS.md). [Erweiterter Integrationstest / Extended integration test](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51055970244) bestanden / passed.

## Erweiterung F6 / F6 extension

Migration 005 ergänzt vier Tabellen; 31 insgesamt. Der konfigurierbare Typenkatalog ersetzt das ENUM in `authorities.authority_type`. Versionierte, typisierte Zusatzfelder für Fälle und Anträge schaffen eine Datenbankgrundlage für dynamische Formulare. / Migration 005 adds four tables (31 total). The configurable type catalog replaces the ENUM in `authorities.authority_type`. Versioned typed case/application fields provide the database foundation for dynamic forms.

```bash
mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" "$MYSQL_DATABASE" < database/migrations/005_configurable_institutions.sql
python3 tests/mysql/test_institutions.py
```

[Institutionen und Erweiterungspunkte / Institutions and extension points](INSTITUTIONS.md). Backend und generischer Renderer ausstehend / Backend and generic renderer pending.

[MySQL 8.4: alle fünf Migrationen und vier Testgruppen bestanden / all five migrations and four test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51058167531).

## Erweiterung F7 / F7 extension

Migration 006 ergänzt sieben Tabellen (38 insgesamt): Aufgabenkreis-Katalog, Modulkatalog, Beschlussrevisionen, Beschlussaufgaben, Verifikation, Unterstützung und Modulereignisse. / Migration 006 adds seven tables (38 total): scope catalog, module catalog, order revisions, scopes, verification, support profiles and module events.

[Dokumentation / Documentation](GUARDIANSHIP_MODULES.md). [Alle sechs Migrationen und fünf Testgruppen / All six migrations and five test groups](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51059212210) bestanden / passed. Runtime/API and UI pending / Laufzeit-API und Oberfläche ausstehend.

## Kernfeature F8 – Amtliche PDF-Formulare / Official PDF forms

Migration 007: sieben Tabellen (45 insgesamt), 18 initiale Formulargruppen und 17 semantische Datenschlüssel. Versionierte PDF-Vorlagen, exakte Dateihashes, Feldmapping, Freigabe/Widerruf je Büro, fallbezogene Eingabeversionen und erzeugte Dokumente. / Seven tables (45 total), 18 initial form families and 17 semantic data keys; versioned templates, exact hashes, field mapping, office-level approval/withdrawal, case-bound input revisions and generated documents.

[Dokumentation / Documentation](PDF_FORMS.md). Keine realen PDF-Dateien importiert, noch keine Feldzuordnungen für Behörden-PDFs verifiziert. / No actual PDFs imported or real PDF mappings verified yet.

[MySQL 8.4: alle sieben Migrationen und sechs Testgruppen bestanden / all seven migrations and six test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51061403900).

## F9 – Verwaltung, Versicherungen und Steuererklärungen / Administration, insurance and tax returns

Migration 008: sechs zusätzliche Tabellen (51 insgesamt), 43 Institutionentypen, 86 Formulargruppen, 12 Fachbereiche, 27 rechtliche Referenztags, 29 semantische Datenschlüssel und 25 Module. Neue Arten, Rechtsgrundlagen, Formulare und Quellen werden konfiguriert; Rechts-Tags sind keine automatische Anspruchsprüfung. Jahresbezogene Steuerformulare müssen zum Antragsjahr passen. / Six additional tables (51 total), 43 institution types, 86 form families, 12 domains, 27 legal tags, 29 semantic keys and 25 modules. Configure additional types, laws, forms and sources; legal tags do not establish eligibility. Annual tax forms must match the application year.

[Dokumentation / Documentation](ADMINISTRATION_TAX.md). [MySQL 8.4 – alle acht Migrationen und sieben Testgruppen bestanden / all eight migrations and seven test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51062434388). Keine echten amtlichen PDFs, Steuerberechnung, ELSTER-Übermittlung oder externe Kontozugriffe implementiert. / No actual PDFs imported, tax calculation, ELSTER transmission or external account access implemented.

## Erste echte PDF-Integration / First actual PDF integration (22.12.2026)

Migration 009: 93 Formulargruppen, weiterhin 51 Tabellen. 15 amtliche Jobcenter-PDFs (Stand 10/2026) lokal unverändert heruntergeladen und technisch analysiert; 1.341 tatsächliche PDF-Felder und 64 erste Zuordnungskandidaten. HA/WBA mit je acht fiktiven Feldern ausgefüllt und geprüft. Ein PDF (SV) wegen eingebetteter Datei blockiert. Keine dritte Seite oder Original-PDF-Datei im öffentlichen Repository; privater Originaldatei-Import über Skript. / 93 form families, still 51 tables. 15 original official PDFs downloaded and inspected locally, 1,341 actual fields and 64 initial mapping candidates. HA/WBA tested with eight fictional inputs each; SV blocked due to embedded attachment. Public repo contains no PDF binaries; local import via script.

[Details / Details](../forms/README.md). [MySQL 8.4: neun Migrationen und acht Testgruppen bestanden / nine migrations and eight test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51064264110). Keine produktive Vorlagenfreigabe, vollständige Zuordnung oder Übermittlung. / No production template approvals, complete mapping or submission.

## F10 – Zentraler wiederverwendbarer Datenbestand / Canonical reusable client facts

Migration 010 ergänzt drei Tabellen (54 insgesamt) und geschützte Datenbankroutinen. 29 semantische Datenschlüssel mit expliziter Wiederverwendungsregel, typisierten und versionierten Werten, Herkunft und fachlicher Gültigkeit. Ein Wert kann manuell ohne PDF bestätigt oder aus einer genau zugeordneten Formularrevision übernommen werden. / Three tables (54 total) and guarded routines. 29 semantic keys with explicit reuse policies, typed versioned values, provenance and business validity. Confirm manually without a PDF or transfer from an exact mapped form revision.

[Dokumentation / Documentation](REUSABLE_FACTS.md). Backend/GUI und vollständiger Formular-Resolver ausstehend; keine automatische Übernahme, keine neuen Berechtigungen durch einen Formularwert. / Backend/UI and complete form resolver pending; no automatic reuse or grants from a form value.

[MySQL 8.4: alle zehn Migrationen und neun Testgruppen bestanden / all ten migrations and nine test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066365735).


## Erweitertes Profil und Neuaufnahme / Extended profile and onboarding

Migrationen 011–012: 22 zusätzliche Tabellen (76 insgesamt); 16 erweiterbare Aufnahmefragekategorien. Ärzte, Hilfenetz, Einrichtungen, Beschäftigung, Sozialleistungen, GdB/Pflegegrad, Haushalt, Aufgaben, Korrespondenz, Verträge und Buchungen sowie gerichtliche Neuaufnahme und notwendige Empfängerprüfung. / 22 additional tables (76 total): profile, care network, employment, benefits, disability and care grade, household, office workflows, contracts, ledger and court appointment intake.

[Zweisprachige Spezifikation und Aufnahme-PAP / Bilingual specification and intake flow](CLIENT_PROFILE_INTAKE.md).

- [ ] Backend: geprüfte PDF/OCR-Kandidaten, aktuelle Fakten und offene Fragen ermitteln; individuellen PDF-Aufnahmebogen und Portalformular generieren. / Verified PDF/OCR candidates, current facts, missing questions and individual PDF/portal intake forms.
- [ ] Empfängerkandidaten nach gültigem Aufgabenkreis und tatsächlicher Zuständigkeit, Nachweis minimieren, manuell freigeben, sicheren Versand protokollieren; keine pauschale Ausweisweitergabe. / Candidate recipients by effective scope and actual jurisdiction, minimal proof, human approval, secure dispatch evidence.
- [ ] Datenschutz, Lese- und Schreibrechte je Fachbereich, transaktionale Auditierung, Verschlüsselung, Aufbewahrung, Backup und Wiederherstellung testen. / Test privacy, domain access, transactional audit, encryption, retention, backup and recovery.


[MySQL 8.4 – 12 Migrationen angewendet und 10 Testgruppen bestanden / 12 migrations applied and 10 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070138301) (22.12.2026). Ausschließlich fiktive Testdaten; keine Produktions- oder Datenschutzabnahme. / Fictional test data only; no production or privacy acceptance.


## Datenschutz und geprüfte Übernahme / Privacy and checked transfer (Migration 013)

Fünf zusätzliche Tabellen (81 insgesamt). Getrennte Datenschutzhinweise, fallbezogene Einwilligungs-/Schweigepflichtprüfung, Versicherungsvertragsidentität und transaktionale Feldübernahme mit Konfliktbegründung und Ausgabesperre. / Five additional tables (81 total): notice evidence, disclosure review, policy identity and transactional field copy, conflict rationale and output guard. 29 Wiederverwendungsregeln, 27 aktiv; Policen-/Schadennummern generisch deaktiviert, bis der konkrete Vertrags-/Schadenkontext geprüft werden kann. / 29 reuse rules, 27 active; unsafe generic policy/claim keys disabled.

[Zweisprachige Spezifikation, PDF-Anlage und PAP / Bilingual specification, PDF annex and flow](PRIVACY_TRANSFER_CONSISTENCY.md).

- [ ] Rechtlich geprüfte Datenschutzhinweise und separate freiwillige Einwilligungs-/Schweigepflichtentbindung als dynamische PDF-Anlage, Nachweiserfassung und aktuelle Widerrufs-/Geltungsprüfung vor jeder Weitergabe. / Reviewed privacy information, separate optional consent/release PDF annex, evidence and per-disclosure validity/revocation checks.
- [ ] Zielkontext für Versicherungsvertrag, versichertes Objekt, Schadenfall, Behörden und Zeiträume eindeutig binden; Abweichungen anzeigen, Pflichtbegründung erfassen und freigeben, offene Konflikte nicht exportieren. / Bind exact insurance contract, insured object, claim, authority and period; show differences, require rationale, approve and block unresolved output.
- [ ] Vollständige Feld-/Format-/Pflichtfeldprüfungen, UI, Berechtigungs- und Regressionstests mit fiktiven Daten. / Full mapping, format and required field checks, UI, permissions and regression tests with fictional data.


[MySQL 8.4 – 13 Migrationen und 11 Testgruppen erfolgreich / 13 migrations and 11 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51071248690) (22.12.2026). Fiktive Testdaten; kein produktiver Betrieb und keine rechtliche/Datenschutzabnahme. / Fictional test data only; no production or legal/privacy acceptance.


## Logische Datenadressen und QR-Referenzen / Logical data addresses and QR references (Migration 014)

Fünf zusätzliche Tabellen (86 insgesamt): interne Falladressen, typisierte aktuelle oder historische Ziele, empfängergebundene Zufallsreferenzen (nur Hash gespeichert), Widerruf und Einlösungsprotokoll. / Five additional tables (86 total): logical case aliases, typed current/pinned targets, recipient-bound random references (hash only), revocation and redemption history.

[Zweisprachige Spezifikation und PAP / Bilingual specification and flow](QR_REFERENCE_ADDRESSES.md).

- [ ] QR-Symbol nach Standard ISO/IEC 18004 lokal/serverseitig generieren, E-Mail-Link und Kamera/PWA/App anbinden; nur zufällige Referenzen ohne personenbezogene Daten. / Render standard QR locally/server-side, email link and camera/PWA/app integration; opaque random references only.
- [ ] Authentifizierte API-Auflösung, MFA, Rechteprüfung bei jedem Zugriff, Widerruf/Ablauf, Rate-Limit, kein Token-Logging, Updateformular und Konsistenzprüfung. / Authenticated API redemption, MFA, per-request rights, expiry/revocation, rate limits, no token logging, update form and consistency check.
- [ ] Erweiterbare Fachziele, historische Vergleichsansicht, rechtlich geprüfte Aufbewahrungs-/Archiv-/Löschregeln, Backup/Restore, Sicherheitstest. / Extensible domain targets, historical comparison, reviewed retention/archive/deletion rules, backup/recovery, security acceptance.


[MySQL 8.4 – 14 Migrationen und 12 Testgruppen erfolgreich / 14 migrations and 12 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) (22.12.2026). Fiktive Testdaten; noch keine produktive API/App oder Sicherheitsabnahme. / Fictional test data only; no production API/app or security acceptance yet.

## Migration 015 – Sprachkatalog / Locale registry

[Details / Details](LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856). Eine neue Tabelle, eine View; 87 Tabellen insgesamt, 15 Migrationen, 13 Testgruppen. / One new table, one view; 87 tables total, 15 migrations, 13 test groups.

## Sozialhilfemanager / Social assistance manager (26.12.2026)

[Abgleich und Datenmodell-Arbeitspakete SA-DB-01–06](SOCIAL_ASSISTANCE.md) · [Grundfassung und Freigabe](../baseline/sozialhilfe-assistent-2.0/README.md) · [Problembeschreibung](../docs/PROBLEMBESCHREIBUNG.md). Neue Repository-Struktur; 15 SQL-Migrationen und 87 Tabellen bleiben unverändert. / Repository structure updated; 15 migrations and 87 tables remain unchanged.
