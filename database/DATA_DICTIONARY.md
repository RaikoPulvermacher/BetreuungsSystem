# Datenwörterbuch / Data dictionary

Stand / Snapshot: 26.12.2026 · 160 Tabellen / tables, 24 Migrationen / migrations. [Aktueller Stand / Current status](../docs/PROJEKTSTATUS.md). Historische Zahlen in einzelnen Abschnitten beschreiben die jeweilige Migration. / Historical counts in individual sections describe the corresponding migration.

**Aktueller Nachtrag / Current supplement (27.12.2026):** 26 Migrationen, 175 Tabellen, 1.870 Feldkennungen. [025](LEGAL_XML.md) · [026](SIGNATURE_RELEASE.md).

Technische Namen bleiben sprachneutral verwendbare, stabile englische Bezeichner. Deutsche und englische Anzeigenamen sind getrennt von Fachwerten.
Technical names are stable English identifiers. German and English display labels are separate from business values.

## Tabellen / Tables

| SQL | Deutsch | English |
|---|---|---|
| organizations | Betreuungsbüros | Care organizations |
| users | Benutzerkonten | User accounts |
| memberships | Organisationszuordnungen | Organization memberships |
| clients | Betreute Personen | Clients |
| cases | Betreuungsfälle | Cases |
| case_permissions | Fallberechtigungen | Case permissions |
| case_references | Behördliche Aktenzeichen | Authority references |
| applications | Anträge | Applications |
| changes | Bestätigte Änderungsereignisse | Confirmed change events |
| application_versions | Antragsversionen | Application versions |
| imports | Importvorgänge | Import operations |
| import_items | Importpositionen | Import items |
| status_events | Statusereignisse | Status events |
| documents | Dokumente | Documents |
| messages | Nachrichten | Messages |
| audit_log | Prüfprotokoll | Audit log |
| labels | Sprachbezeichnungen | Language labels |

## Zentrale Felder / Core fields

| SQL | Deutsch | English |
|---|---|---|
| organization_id | Organisationskennung | Organization ID |
| user_id | Benutzerkennung | User ID |
| membership_id | Mitgliedschaftskennung | Membership ID |
| preferred_locale | Bevorzugte Sprache | Preferred language |
| client_id | Personenkennung | Client ID |
| case_id | Fallkennung | Case ID |
| reference_id | Referenzkennung | Reference ID |
| file_reference | Aktenzeichen | File reference |
| application_id | Antragskennung | Application ID |
| application_type | Antragsart | Application type |
| schema_version | Schemaversion | Schema version |
| change_id | Änderungskennung | Change ID |
| predecessor_id | Vorgängerkennung | Predecessor ID |
| effective_from | Fachlich gültig ab | Effective from |
| recorded_at | Erfasst am (UTC) | Recorded at (UTC) |
| imported_at | Importiert am (UTC) | Imported at (UTC) |
| snapshot | Vollständiger Datenstand | Full data snapshot |
| snapshot_hash | Interne Prüfsumme | Internal snapshot hash |
| revision | Revisionsnummer | Revision number |
| outcome | Importergebnis | Import outcome |
| reason_code | Begründungscode | Reason code |
| permission_code | Berechtigungscode | Permission code |
| status_code | Bearbeitungsstatus | Processing status |
| storage_ref | Geschützte Ablagereferenz | Protected storage reference |
| visibility | Sichtbarkeit | Visibility |
| locale | Sprache | Locale |
| label | Anzeigename | Display label |

## Fehlercodes der Prozedur / Procedure error codes

| Code | Deutsch | English |
|---|---|---|
| UNKNOWN_APPLICATION | Antrag unbekannt oder falscher Fall | Unknown application or incorrect case |
| FORBIDDEN | Schreibrecht fehlt | Write permission missing |
| REFERENCE_CONFLICT | Aktenzeichen-/Referenzkonflikt | Authority reference conflict |
| INVALID_INPUT | Ungültige Eingabe | Invalid input |
| EVENT_ID_CONFLICT | Änderungs-ID mit abweichenden Daten | Event ID with different data |
| ROOT_CONFLICT | Ausgangsstand bereits vorhanden oder widersprüchlich | Existing or conflicting initial state |
| PENDING_PREDECESSOR | Vorgänger fehlt, Änderung wartet | Missing predecessor, change pending |
| PREDECESSOR_CONTENT_CONFLICT | Abweichender Vorgängerstand | Predecessor content conflict |
| CHRONOLOGY_OR_BRANCH_CONFLICT | Zeitlicher Konflikt oder Verzweigung | Chronology or branch conflict |
| IMMUTABLE_HISTORY | Bestätigte Historie unveränderlich | Confirmed history is immutable |
| IMMUTABLE_VERSION | Bestätigte Version unveränderlich | Confirmed version is immutable |

## Abgrenzung / Boundary

Deutsch: Das Backend lokalisiert die Ausgabe anhand des Sprachcodes; SQL-Bezeichner und fachliche Werte bleiben unverändert. Erweiterungen der unterstützten Sprachen erfolgen über kontrollierte Migrationen. Dieses Wörterbuch ist eine Dokumentation, keine vollständige Übersetzung sämtlicher späterer Formulare.

English: The backend localizes output using the locale code; SQL identifiers and business values remain unchanged. Supported languages are extended through controlled migrations. This dictionary documents the current model, not a complete translation of all future forms.

## Finanzmodul / Financial module (F3)

| SQL | Deutsch | English |
|---|---|---|
| financial_snapshots | Freigegebene Finanzübersichten | Released financial snapshots |
| funds_requests | Geldanfragen | Funds requests |
| funds_request_events | Bearbeitungsverlauf der Geldanfragen | Funds request history |
| balance_minor | Kontostand in Cent (EUR) | Balance in cents (EUR) |
| available_minor | Verfügbarer Betrag in Cent (EUR) | Available amount in cents (EUR) |
| amount_minor | Angefragter Betrag in Cent (EUR) | Requested amount in cents (EUR) |
| as_of | Stand der Information | As-of timestamp |
| source_label | Informationsquelle | Information source |
| released_at | Freigegeben am | Released at |
| reason | Begründung | Reason |
| requested_for | Gewünschtes Datum | Requested date |
| sequence_no | Statusfolgenummer | Status sequence number |
| note | Rückmeldung / Entscheidungsnotiz | Response / decision note |
| finance.request | Geldanfrage stellen / zurückziehen | Submit / withdraw own request |
| finance.decide | Bearbeitungsstatus entscheiden | Decide request status |
| finance.read | Freigegebene Finanzdaten lesen (API-Recht geplant) | Read released financial data (planned API permission) |

Die sieben Statuswerte sind in `labels` auf Deutsch und Englisch hinterlegt. / All seven status values are in `labels` in German and English.

## Kontakte, Regionen und Behörden / Contacts, regions and authorities (F5)

| SQL | Deutsch | English |
|---|---|---|
| regions | Regionen | Regions |
| parent_region_id | Übergeordnete Region | Parent region |
| region_code | Regionskennung | Region code |
| name_de / name_en | Bezeichnung Deutsch / Englisch | German / English name |
| client_contacts | Kontaktwege | Client contacts |
| contact_value | Kontaktangabe | Contact value |
| channel | Kontaktart | Contact channel |
| preferred | Bevorzugt | Preferred |
| verified_at | Verifiziert am | Verified at |
| client_addresses | Wohnsitzhistorie | Residence history |
| postal_code | Postleitzahl | Postal code |
| authorities | Behördenverzeichnis | Authority directory |
| authority_type | Behördenart | Authority type |
| official_name | Offizieller Name | Official name |
| source_url | Quellen-URL | Source URL |
| checked_at | Geprüft am | Checked at |
| authority_regions | Regionale Zuständigkeiten | Authority regions |
| case_authorities | Bestätigte Fallzuständigkeiten | Confirmed case authority assignments |
| application_authorities | Antragsbezogene Behörden | Application authority links |
| confirmed_by | Bestätigt durch | Confirmed by |

## Konfigurierbare Institutionen / Configurable institutions (F6)

| SQL | Deutsch | English |
|---|---|---|
| institution_types | Typenkatalog für Institutionen | Institution type catalog |
| institution_field_definitions | Versionierte Zusatzfelddefinitionen | Versioned field definitions |
| institution_field_options | Auswahlwerte | Choice options |
| institution_field_values | Historische typisierte Zusatzwerte | Historical typed custom values |
| type_code | Institutionstyp | Institution type |
| field_code | Feldkennung | Field identifier |
| definition_revision | Definitionsversion | Definition revision |
| field_scope | Fall- oder Antragsbereich | Case or application scope |
| value_type | Feldart | Field kind |
| required_flag | Pflichtfeld (Backend-Prüfung) | Required field (backend validation) |
| sensitive_flag | Sensitivitätsmerkmal (kein Zugriffsrecht) | Sensitivity flag (not a permission) |
| display_order | Anzeigereihenfolge | Display order |
| value_revision | Wertversion | Value revision |
| IMMUTABLE_FIELD_VALUE | Historischer Feldwert unveränderlich | Historical field value immutable |

Ab Migration 005: `authorities` ist das allgemeine Institutionenverzeichnis; Typen und Übersetzungen stammen aus `institution_types`. / From migration 005: `authorities` is the general institution directory; its types and translations come from `institution_types`.

## Gerichtliche Aufgaben und Module / Court duties and modules (F7)

| SQL | Deutsch | English |
|---|---|---|
| guardianship_scope_types | Aufgabenkreis-Katalog | Court duty catalog |
| module_catalog | Modulkatalog | Module catalog |
| court_order_revisions | Versionierte Gerichtsbeschlüsse | Versioned court orders |
| court_order_scopes | Angeordnete Aufgabenbereiche und Wortlaut | Court-ordered duties and wording |
| court_order_verifications | Beschlussverifikation | Order verification |
| client_support_profiles | Praktische Unterstützungsvereinbarungen | Practical support arrangements |
| client_module_events | Historie individueller Modulaktivierung | Client module activation history |
| consent_reservation | Gerichtlicher Einwilligungsvorbehalt | Court-ordered consent reservation |
| support_mode | Unterstützungsmodus | Support mode |
| office_enabled / portal_enabled | Büro-/Portalaktivierung | Office/portal activation |
| portal_eligible | Portal grundsätzlich zulässig | Portal eligible |
| guardianship.verify | Beschlussverifikation (Fallrecht) | Verify order (case grant) |
| module.configure | Modulkonfiguration (Fallrecht) | Configure module (case grant) |

Die Einstellungen sind keine automatische Vertretungsbefugnis oder Änderung der Geschäftsfähigkeit und erzeugen keine technischen Fallrechte. / Settings do not automatically grant legal representation, alter legal capacity or create technical case grants.

## Amtliche PDF-Formulare / Official PDF forms (F8)

| SQL | Deutsch | English |
|---|---|---|
| form_families | Formulargruppen | Form families |
| form_data_fields | Semantische Datenschlüssel | Semantic data keys |
| form_template_versions | Versionierte PDF-Vorlagen | Versioned PDF templates |
| form_template_fields | Zugeordnete PDF-Felder | Mapped PDF fields |
| form_template_approvals | Bürobezogene Vorlagenfreigabe | Office-level template approval |
| form_fill_revisions | Versionierte Formulareingaben | Versioned form inputs |
| form_outputs | Verknüpfte PDF-Ausgaben | Linked PDF output documents |
| mapping_revision | Zuordnungsversion | Mapping revision |
| pdf_sha256 | Prüfsumme der PDF-Datei | PDF file checksum |
| render_mode | AcroForm, Koordinaten oder nicht unterstützt | AcroForm, coordinates or unsupported |
| field_owner | Antragsteller, Behörde, Unterschrift | Applicant, authority, signature |
| FORM_FIELD_INVALID | Unbekanntes, reserviertes oder falsch typisiertes Feld | Unknown, reserved or wrongly typed field |
| FORM_NOT_APPROVED | Vorlagenfreigabe fehlt oder widerrufen | Missing or withdrawn approval |

## Offene Verwaltungs- und Steuerkataloge / Open administration and tax catalogs (F9)

| SQL | Deutsch | English |
|---|---|---|
| form_domains | Fachbereiche | Business domains |
| legal_basis_catalog | Rechtsgrundlagen-Tags | Legal reference tags |
| form_family_domains | Formular-Fachbereich-Zuordnung | Form-domain relation |
| form_family_legal_bases | Formular-Rechtsgrundlagen-Zuordnung | Form-law relation |
| form_family_institution_types | Formular-Institutionstyp-Zuordnung | Form-institution type relation |
| form_catalog_sources | Einstiegsquellen | Discovery sources |
| period_policy | Periodenregel | Period policy |
| reporting_year | Berichts-/Veranlagungsjahr | Reporting/assessment year |
| tax_preparation | Steuerunterlagen vorbereiten | Tax record preparation |
| FORM_REPORTING_YEAR_MISMATCH | Abweichendes Veranlagungsjahr | Assessment year mismatch |

## Wiederverwendbare Daten / Reusable facts (F10)

| SQL | Deutsch | English |
|---|---|---|
| form_reuse_policies | Wiederverwendungsregeln | Reuse policies |
| client_fact_series | Person-/Kontext-Datenreihe | Client/context fact series |
| client_fact_revisions | Historisierte bestätigte Werte | Versioned confirmed facts |
| reuse_scope | Personen-, Fall- oder Antragskontext | Client, case or application scope |
| context_kind | Ohne Zusatzkontext, Zeitraum oder Institution | None, period or institution |
| facts.confirm | Wert bestätigen | Confirm value |
| facts.share | Personenweite Freigabe bestätigen | Confirm client-level sharing |
| facts.read | Wert lesen (Quelle und Ziel) | Read value (source and destination) |
| FACT_CONTEXT_MISMATCH | Unpassender Kontext | Context mismatch |
| FACT_REVISION_CONFLICT | Versionskonflikt | Revision conflict |
| NO_CURRENT_VALUE | Kein gültiger Wert | No current value |


## Erweitertes Profil und Neuaufnahme / Extended profile and onboarding

Migrationen 011–012: 22 zusätzliche Tabellen (76 insgesamt); 16 erweiterbare Aufnahmefragekategorien. Ärzte, Hilfenetz, Einrichtungen, Beschäftigung, Sozialleistungen, GdB/Pflegegrad, Haushalt, Aufgaben, Korrespondenz, Verträge und Buchungen sowie gerichtliche Neuaufnahme und notwendige Empfängerprüfung. / 22 additional tables (76 total): profile, care network, employment, benefits, disability and care grade, household, office workflows, contracts, ledger and court appointment intake.

[Zweisprachige Spezifikation und Aufnahme-PAP / Bilingual specification and intake flow](CLIENT_PROFILE_INTAKE.md).

- [ ] Backend: geprüfte PDF/OCR-Kandidaten, aktuelle Fakten und offene Fragen ermitteln; individuellen PDF-Aufnahmebogen und Portalformular generieren. / Verified PDF/OCR candidates, current facts, missing questions and individual PDF/portal intake forms.
- [ ] Empfängerkandidaten nach gültigem Aufgabenkreis und tatsächlicher Zuständigkeit, Nachweis minimieren, manuell freigeben, sicheren Versand protokollieren; keine pauschale Ausweisweitergabe. / Candidate recipients by effective scope and actual jurisdiction, minimal proof, human approval, secure dispatch evidence.
- [ ] Datenschutz, Lese- und Schreibrechte je Fachbereich, transaktionale Auditierung, Verschlüsselung, Aufbewahrung, Backup und Wiederherstellung testen. / Test privacy, domain access, transactional audit, encryption, retention, backup and recovery.


## Datenschutz und geprüfte Übernahme / Privacy and checked transfer (Migration 013)

Fünf zusätzliche Tabellen (81 insgesamt). Getrennte Datenschutzhinweise, fallbezogene Einwilligungs-/Schweigepflichtprüfung, Versicherungsvertragsidentität und transaktionale Feldübernahme mit Konfliktbegründung und Ausgabesperre. / Five additional tables (81 total): notice evidence, disclosure review, policy identity and transactional field copy, conflict rationale and output guard. 29 Wiederverwendungsregeln, 27 aktiv; Policen-/Schadennummern generisch deaktiviert, bis der konkrete Vertrags-/Schadenkontext geprüft werden kann. / 29 reuse rules, 27 active; unsafe generic policy/claim keys disabled.

[Zweisprachige Spezifikation, PDF-Anlage und PAP / Bilingual specification, PDF annex and flow](PRIVACY_TRANSFER_CONSISTENCY.md).

- [ ] Rechtlich geprüfte Datenschutzhinweise und separate freiwillige Einwilligungs-/Schweigepflichtentbindung als dynamische PDF-Anlage, Nachweiserfassung und aktuelle Widerrufs-/Geltungsprüfung vor jeder Weitergabe. / Reviewed privacy information, separate optional consent/release PDF annex, evidence and per-disclosure validity/revocation checks.
- [ ] Zielkontext für Versicherungsvertrag, versichertes Objekt, Schadenfall, Behörden und Zeiträume eindeutig binden; Abweichungen anzeigen, Pflichtbegründung erfassen und freigeben, offene Konflikte nicht exportieren. / Bind exact insurance contract, insured object, claim, authority and period; show differences, require rationale, approve and block unresolved output.
- [ ] Vollständige Feld-/Format-/Pflichtfeldprüfungen, UI, Berechtigungs- und Regressionstests mit fiktiven Daten. / Full mapping, format and required field checks, UI, permissions and regression tests with fictional data.


## Logische Datenadressen und QR-Referenzen / Logical data addresses and QR references (Migration 014)

Fünf zusätzliche Tabellen (86 insgesamt): interne Falladressen, typisierte aktuelle oder historische Ziele, empfängergebundene Zufallsreferenzen (nur Hash gespeichert), Widerruf und Einlösungsprotokoll. / Five additional tables (86 total): logical case aliases, typed current/pinned targets, recipient-bound random references (hash only), revocation and redemption history.

[Zweisprachige Spezifikation und PAP / Bilingual specification and flow](QR_REFERENCE_ADDRESSES.md).

- [ ] QR-Symbol nach Standard ISO/IEC 18004 lokal/serverseitig generieren, E-Mail-Link und Kamera/PWA/App anbinden; nur zufällige Referenzen ohne personenbezogene Daten. / Render standard QR locally/server-side, email link and camera/PWA/app integration; opaque random references only.
- [ ] Authentifizierte API-Auflösung, MFA, Rechteprüfung bei jedem Zugriff, Widerruf/Ablauf, Rate-Limit, kein Token-Logging, Updateformular und Konsistenzprüfung. / Authenticated API redemption, MFA, per-request rights, expiry/revocation, rate limits, no token logging, update form and consistency check.
- [ ] Erweiterbare Fachziele, historische Vergleichsansicht, rechtlich geprüfte Aufbewahrungs-/Archiv-/Löschregeln, Backup/Restore, Sicherheitstest. / Extensible domain targets, historical comparison, reviewed retention/archive/deletion rules, backup/recovery, security acceptance.


## Vollständiger Tabellenindex / Complete table index

Alle 87 CREATE-TABLE-Definitionen nach Migration. Die vorstehenden fachlichen Abschnitte erklären die jeweiligen Begriffe; das SQL ist für Spalten, Typen und Constraints maßgeblich. / All 87 CREATE TABLE definitions by migration. SQL is authoritative for columns, types and constraints.

| Tabelle / Table | Migration |
| --- | --- |
| `organizations` | [001](migrations/001_initial_schema.sql) |
| `users` | [001](migrations/001_initial_schema.sql) |
| `memberships` | [001](migrations/001_initial_schema.sql) |
| `clients` | [001](migrations/001_initial_schema.sql) |
| `cases` | [001](migrations/001_initial_schema.sql) |
| `case_permissions` | [001](migrations/001_initial_schema.sql) |
| `case_references` | [001](migrations/001_initial_schema.sql) |
| `applications` | [001](migrations/001_initial_schema.sql) |
| `changes` | [001](migrations/001_initial_schema.sql) |
| `application_versions` | [001](migrations/001_initial_schema.sql) |
| `imports` | [001](migrations/001_initial_schema.sql) |
| `import_items` | [001](migrations/001_initial_schema.sql) |
| `status_events` | [001](migrations/001_initial_schema.sql) |
| `documents` | [001](migrations/001_initial_schema.sql) |
| `messages` | [001](migrations/001_initial_schema.sql) |
| `audit_log` | [001](migrations/001_initial_schema.sql) |
| `labels` | [001](migrations/001_initial_schema.sql) |
| `financial_snapshots` | [003](migrations/003_financial_requests.sql) |
| `funds_requests` | [003](migrations/003_financial_requests.sql) |
| `funds_request_events` | [003](migrations/003_financial_requests.sql) |
| `regions` | [004](migrations/004_contacts_regions_authorities.sql) |
| `client_contacts` | [004](migrations/004_contacts_regions_authorities.sql) |
| `client_addresses` | [004](migrations/004_contacts_regions_authorities.sql) |
| `authorities` | [004](migrations/004_contacts_regions_authorities.sql) |
| `authority_regions` | [004](migrations/004_contacts_regions_authorities.sql) |
| `case_authorities` | [004](migrations/004_contacts_regions_authorities.sql) |
| `application_authorities` | [004](migrations/004_contacts_regions_authorities.sql) |
| `institution_types` | [005](migrations/005_configurable_institutions.sql) |
| `institution_field_definitions` | [005](migrations/005_configurable_institutions.sql) |
| `institution_field_options` | [005](migrations/005_configurable_institutions.sql) |
| `institution_field_values` | [005](migrations/005_configurable_institutions.sql) |
| `guardianship_scope_types` | [006](migrations/006_guardianship_modules.sql) |
| `module_catalog` | [006](migrations/006_guardianship_modules.sql) |
| `court_order_revisions` | [006](migrations/006_guardianship_modules.sql) |
| `court_order_scopes` | [006](migrations/006_guardianship_modules.sql) |
| `court_order_verifications` | [006](migrations/006_guardianship_modules.sql) |
| `client_support_profiles` | [006](migrations/006_guardianship_modules.sql) |
| `client_module_events` | [006](migrations/006_guardianship_modules.sql) |
| `form_families` | [007](migrations/007_official_pdf_forms.sql) |
| `form_data_fields` | [007](migrations/007_official_pdf_forms.sql) |
| `form_template_versions` | [007](migrations/007_official_pdf_forms.sql) |
| `form_template_fields` | [007](migrations/007_official_pdf_forms.sql) |
| `form_template_approvals` | [007](migrations/007_official_pdf_forms.sql) |
| `form_fill_revisions` | [007](migrations/007_official_pdf_forms.sql) |
| `form_outputs` | [007](migrations/007_official_pdf_forms.sql) |
| `form_domains` | [008](migrations/008_open_administration_tax.sql) |
| `legal_basis_catalog` | [008](migrations/008_open_administration_tax.sql) |
| `form_family_domains` | [008](migrations/008_open_administration_tax.sql) |
| `form_family_legal_bases` | [008](migrations/008_open_administration_tax.sql) |
| `form_family_institution_types` | [008](migrations/008_open_administration_tax.sql) |
| `form_catalog_sources` | [008](migrations/008_open_administration_tax.sql) |
| `form_reuse_policies` | [010](migrations/010_reusable_client_facts.sql) |
| `client_fact_series` | [010](migrations/010_reusable_client_facts.sql) |
| `client_fact_revisions` | [010](migrations/010_reusable_client_facts.sql) |
| `client_network_role_types` | [011](migrations/011_client_profile_operations.sql) |
| `employment_status_types` | [011](migrations/011_client_profile_operations.sql) |
| `benefit_programs` | [011](migrations/011_client_profile_operations.sql) |
| `disability_mark_types` | [011](migrations/011_client_profile_operations.sql) |
| `client_network_versions` | [011](migrations/011_client_profile_operations.sql) |
| `client_employment_versions` | [011](migrations/011_client_profile_operations.sql) |
| `client_benefit_versions` | [011](migrations/011_client_profile_operations.sql) |
| `client_health_condition_versions` | [011](migrations/011_client_profile_operations.sql) |
| `client_disability_decision_versions` | [011](migrations/011_client_profile_operations.sql) |
| `client_disability_decision_marks` | [011](migrations/011_client_profile_operations.sql) |
| `client_care_grade_versions` | [011](migrations/011_client_profile_operations.sql) |
| `client_household_member_versions` | [011](migrations/011_client_profile_operations.sql) |
| `case_work_item_versions` | [011](migrations/011_client_profile_operations.sql) |
| `case_correspondence_versions` | [011](migrations/011_client_profile_operations.sql) |
| `client_contract_versions` | [011](migrations/011_client_profile_operations.sql) |
| `client_financial_accounts` | [011](migrations/011_client_profile_operations.sql) |
| `client_ledger_entries` | [011](migrations/011_client_profile_operations.sql) |
| `client_financial_position_versions` | [011](migrations/011_client_profile_operations.sql) |
| `intake_question_catalog` | [012](migrations/012_guardianship_intake.sql) |
| `court_extraction_candidates` | [012](migrations/012_guardianship_intake.sql) |
| `case_intake_question_versions` | [012](migrations/012_guardianship_intake.sql) |
| `case_guardian_notice_versions` | [012](migrations/012_guardianship_intake.sql) |
| `privacy_notice_records` | [013](migrations/013_privacy_and_transfer_consistency.sql) |
| `disclosure_review_versions` | [013](migrations/013_privacy_and_transfer_consistency.sql) |
| `insurance_type_catalog` | [013](migrations/013_privacy_and_transfer_consistency.sql) |
| `insurance_contract_details` | [013](migrations/013_privacy_and_transfer_consistency.sql) |
| `form_transfer_events` | [013](migrations/013_privacy_and_transfer_consistency.sql) |
| `case_logical_addresses` | [014](migrations/014_qr_reference_addresses.sql) |
| `qr_data_targets` | [014](migrations/014_qr_reference_addresses.sql) |
| `qr_access_links` | [014](migrations/014_qr_reference_addresses.sql) |
| `qr_link_revocations` | [014](migrations/014_qr_reference_addresses.sql) |
| `qr_access_events` | [014](migrations/014_qr_reference_addresses.sql) |
| `supported_locales` | [015](migrations/015_dynamic_locales.sql) |
| `practice_office_permissions` | [016](migrations/016_practice_initiatives.sql) |
| `practice_office_permission_revocations` | [016](migrations/016_practice_initiatives.sql) |
| `initiative_types` | [016](migrations/016_practice_initiatives.sql) |
| `initiative_type_versions` | [016](migrations/016_practice_initiatives.sql) |
| `initiative_field_definitions` | [016](migrations/016_practice_initiatives.sql) |
| `initiatives` | [016](migrations/016_practice_initiatives.sql) |
| `initiative_revisions` | [016](migrations/016_practice_initiatives.sql) |
| `initiative_field_values` | [016](migrations/016_practice_initiatives.sql) |
| `initiative_party_assignments` | [017](migrations/017_practice_initiative_links.sql) |
| `initiative_application_links` | [017](migrations/017_practice_initiative_links.sql) |
| `initiative_document_links` | [017](migrations/017_practice_initiative_links.sql) |
| `initiative_work_item_links` | [017](migrations/017_practice_initiative_links.sql) |
| `initiative_correspondence_links` | [017](migrations/017_practice_initiative_links.sql) |
| `initiative_benefit_links` | [017](migrations/017_practice_initiative_links.sql) |
| `initiative_contract_links` | [017](migrations/017_practice_initiative_links.sql) |
| `initiative_position_links` | [017](migrations/017_practice_initiative_links.sql) |
| `initiative_dependencies` | [017](migrations/017_practice_initiative_links.sql) |
| `office_intake_items` | [018](migrations/018_practice_inbox_workflows.sql) |
| `office_intake_events` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_work_item_details` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_evidence_requirements` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_evidence_document_links` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_workflow_versions` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_case_events` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_workflow_suggestions` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_suggestion_decisions` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_correspondence_context` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_dispatch_events` | [018](migrations/018_practice_inbox_workflows.sql) |
| `practice_emergency_contacts` | [019](migrations/019_practice_profile_timeline.sql) |
| `practice_guardian_substitutions` | [019](migrations/019_practice_profile_timeline.sql) |
| `practice_report_periods` | [019](migrations/019_practice_profile_timeline.sql) |
| `practice_medication_versions` | [019](migrations/019_practice_profile_timeline.sql) |
| `practice_aid_versions` | [019](migrations/019_practice_profile_timeline.sql) |
| `practice_visit_policies` | [019](migrations/019_practice_profile_timeline.sql) |
| `practice_visit_events` | [019](migrations/019_practice_profile_timeline.sql) |
| `practice_account_management` | [020](migrations/020_practice_client_accounting.sql) |
| `practice_accounting_periods` | [020](migrations/020_practice_client_accounting.sql) |
| `practice_ledger_reconciliations` | [020](migrations/020_practice_client_accounting.sql) |
| `practice_ledger_evidence_links` | [020](migrations/020_practice_client_accounting.sql) |
| `practice_ledger_evidence_status` | [020](migrations/020_practice_client_accounting.sql) |
| `practice_inventory_details` | [020](migrations/020_practice_client_accounting.sql) |
| `practice_office_accounts` | [021](migrations/021_practice_office_remuneration.sql) |
| `practice_office_ledger_entries` | [021](migrations/021_practice_office_remuneration.sql) |
| `practice_remuneration_claims` | [021](migrations/021_practice_office_remuneration.sql) |
| `practice_remuneration_revisions` | [021](migrations/021_practice_office_remuneration.sql) |
| `practice_remuneration_allocations` | [021](migrations/021_practice_office_remuneration.sql) |
| `practice_client_identity_versions` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_private_drafts` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_private_draft_versions` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_private_share_versions` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_client_goal_versions` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_case_sharing_versions` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_transient_media_jobs` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_note_versions` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_report_versions` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_report_note_sources` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_report_document_sources` | [022](migrations/022_practice_participation_documentation.sql) |
| `practice_rule_packages` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_rule_package_reviews` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_rule_items` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_assistance_sessions` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_assistance_answers` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_connector_versions` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_calendar_sync_events` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_route_plans` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_route_stops` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_exchange_jobs` | [023](migrations/023_practice_rules_integrations.sql) |
| `practice_exchange_documents` | [023](migrations/023_practice_rules_integrations.sql) |

## Sprachkatalog / Locale catalog (015)

| Objekt / Object | Bedeutung / Meaning |
| --- | --- |
| `supported_locales.locale_code` | Sprachkennung / Locale code; dynamischer Primärschlüssel / dynamic primary key |
| `supported_locales.native_name` | Sprachname in eigener Sprache / native name, utf8mb4 |
| `labels.locale` | VARCHAR(35), FK zum Sprachkatalog / FK to locale registry |
| `users.preferred_locale` | VARCHAR(35), FK, Standard de / default de |
| `localized_labels` | View: angefragte und tatsächlich gelieferte Sprache, deutscher Fallback / requested and resolved locale, German fallback |

[Details / Details](LOCALES.md).

## Betreuungspraxis / Practice (016–023)

[68 zusätzliche Tabellen, Rechte, Relationen und Abgrenzungen / 68 additional tables, permissions, relations and limitations](PRACTICE.md).


## Datenbankdiagnostik / Integrity diagnostics (024)

| SQL | Deutsch | English |
|---|---|---|
| db_integrity_tables | Fester Tabellenkatalog | Stable table catalog |
| db_integrity_fields | Eindeutige Feldcodes | Stable field catalog |
| db_integrity_error_types | Zweisprachiger Fehlerartenkatalog | Bilingual error kind catalog |
| db_integrity_objects | Soll-Signaturen der Schemaobjekte | Expected schema object signatures |
| db_integrity_constraint_fields | Schlüssel- und Constraint-Feldzuordnung | Constraint-field mapping |

[Alle 1.746 Feldcodes / All 1,746 field codes](FIELD_CODES.csv) · [Selbstprüfung / Self-check](INTEGRITY.md).


## Migration 026 – Signature release

| SQL | Deutsch | English |
|---|---|---|
| signature_assets | Referenz, Hash und Nachweis der persönlichen Hinterlegung | Asset reference, hash and enrollment evidence |
| signature_asset_revocations | Widerruf der hinterlegten Grafik | Asset revocations |
| signature_requests | Zweck-/Empfänger-/Dokumentgebundene Einzelfreigabeanfragen | Purpose-, recipient- and document-bound requests |
| signature_decisions | Zustimmungen, Ablehnungen und Widerrufe | Approvals, refusals and revocations |
| signature_uses | Einmalige, unveränderliche Verwendungsnachweise | Single-use immutable records |

[Vollständige Feldkennungen](FIELD_CODES.csv) · [026](SIGNATURE_RELEASE.md).
