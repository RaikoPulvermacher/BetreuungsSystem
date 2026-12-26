# Sozialhilfemanager – Datenstruktur / Social assistance manager – data structure

Stand: 26.12.2026 · Ergänzung zur [Roadmap](../docs/ROADMAP.md#integration-der-sozialhilfemanager-roadmap--social-assistance-manager-roadmap-integration) und zur [Problembeschreibung](../docs/PROBLEMBESCHREIBUNG.md).

## Bestehende gemeinsame Datenbasis / Existing shared foundation

| Datenbereich / Domain | Bereits vorhandene Struktur / Existing structure | Migration |
| --- | --- | --- |
| Identität, Antrag, Status, Zuordnung / identity, application, status, matching | `clients`, `cases`, `case_references`, `applications`, `changes`, `application_versions`, `imports`, `import_items`, `status_events`, `documents` | 001–002 |
| Institutionen, Zuständigkeit nach Region / institutions, regional jurisdiction | Behörden- und Kontaktstrukturen, konfigurierbare `institution_types` | 004–005 |
| Freischaltung / module activation | `module_catalog`, `client_module_events`, gerichtliche Aufgaben und Unterstützung separat | 006 |
| Leistungsarten, Quellen und Vorlagen / benefit types, sources and templates | `form_families`, `form_domains`, `legal_basis_catalog`, `form_family_domains`, `form_family_legal_bases`, `form_catalog_sources`, `form_template_versions`, `form_template_fields`, `form_fill_revisions`, `form_outputs` | 007–009 |
| Wiederverwendung / reuse | `form_data_fields`, `form_reuse_policies`, `client_fact_series`, `client_fact_revisions`; Profil und Neuaufnahme | 007, 010–012 |
| Datenschutz und kontrollierte Übertragung / privacy and checked transfer | `privacy_notice_records`, `disclosure_review_versions`, `form_transfer_events`; logische Referenzen | 013–014 |
| Sprachen / locale registry | `supported_locales`, `labels`, `localized_labels` | 001, 015 |

## Datenmodell-Ergänzungen als fachliche Arbeitspakete / Domain data model extension backlog

Keine zweite Klienten- oder Behördendatenbank anlegen. Diese Erweiterungen werden nach Prüfung der Fachanforderungen auf den vorhandenen Katalogen/Schlüsseln aufgebaut; sie sind keine bereits implementierten Tabellen oder abschließend festgelegten Migrationen. / Do not create a second client or authority store. Build these extensions on existing catalogs after domain review; the following is not an implemented schema or finalized migration.

1. **SA-DB-01 – Lebenssituationen / Life situations:** Viele-zu-viele-Zuordnung einer versionierten, übersetzbaren Lebenssituation (z. B. Umzug) zu bestehenden `form_families` und möglichen Hilfen, mit regionalem Geltungsbereich und Quellennachweis; keine automatische Anspruchsentscheidung.
2. **SA-DB-02 – Fragen & Nachweise / Questions and evidence:** Versionierte Frage-/Abhängigkeitsdefinitionen und bedingte Nachweislisten pro Leistungs-/Antragsversion; wiederverwendbare `form_data_fields`, geprüfte Zuordnung zu `documents` und konkretem Antrag. Kein mehrfaches Speichern desselben kanonischen Fakts.
3. **SA-DB-03 – Verständliche Rechtsinformation / Accessible legal information:** Versionierte Abschnitte, Quelle, Stand/Gültigkeit, Übersetzung und fachlicher Freigabestatus auf Basis von `legal_basis_catalog`. Kein Rechtsrat, keine ungeprüfte automatische Entscheidung.
4. **SA-DB-04 – Bescheide / Decisions:** Dokumentbezogene, nachvollziehbare Markierungen, offene Nachweise und Aufgaben mit Quellenstelle, Bearbeitungsstatus und menschlicher Prüfung; vorhandene Dokumente, Antragsstatus und Audit nutzen.
5. **SA-DB-05 – Fachmodule / Domain modules:** Regional abhängige Teilhabeplanung (ITP, BIBay, HEB), WBS/Umzug, Fahrtkosten, Pflegebudgets inkl. Zeitraum, Buchung, Korrektur und Restbetrag sowie weitere in der Roadmap aufgeführte Lücken fachlich spezifizieren. Ein allgemeines Finanzmodul ist noch kein Pflegebudgetmanager.
6. **SA-DB-06 – Adapter / Adapter:** Versionierte Zuordnung des lokalen Dateiformats zum Fall, Antrag, Referenz, bestätigter Faktenrevision und Importereignis. Vor jedem Write eindeutige Fall-/Referenzprüfung, Vorgänger und effektives Datum, Konfliktbehandlung, Berechtigung und Freigabe; keine automatische Übernahme unbekannter Felder. Ein optionaler Katalogexport enthält ausschließlich öffentliche Fachinformationen; der eigenständige Assistent benötigt keinen Account. 

**Abnahmeregel / Acceptance gate:** SQL-Erweiterungen erst nach geklärter Fachsemantik als additive Migration mit Fremdschlüsseln, Versionsregeln, Negativtests und CI. Keine reale Klientendatenübernahme, keine externen Übertragungen ohne Freigabe. Die Veröffentlichungsgenehmigung für die HTML-Grundfassung verändert keine Datenbankrechte. / Add migrations only after domain semantics are clarified, with foreign keys, version rules, negative tests and CI; no real client-data import or unauthorized disclosure. Publication permission grants no SQL rights.

**Stand dieser Änderung / Status of this change:** neue Repository-Struktur und Datenmodell-/Integrationsplanung, keine Änderung der bisherigen SQL-Migrationen, Datenbankkennzahlen, API-Verträge oder Testnachweise. / Repository structure and data-model integration plan only; existing SQL, metrics, API contracts and test evidence remain unchanged.
