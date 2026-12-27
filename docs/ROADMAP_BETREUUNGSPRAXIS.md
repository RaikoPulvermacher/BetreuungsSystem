# Roadmap 2 – Betreuungspraxis und Systemintegration / Guardianship practice and system integration

**Stand / Snapshot:** 26.12.2026 · Technischer Anforderungskatalog (Entwurf) / Draft technical requirements.  
**Geprüfter Repository-Stand / Reviewed baseline:** [`ec34c0ce6a527204915176f6522cf996c21094f8`](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/ec34c0ce6a527204915176f6522cf996c21094f8).

Diese zweite Roadmap ergänzt die [Hauptroadmap](ROADMAP.md) und deren Sozialhilfemanager-Abgleich. Sie übersetzt fachliche Anforderungen aus der Betreuungspraxis vom 26.12.2026 in eigenständige technische Arbeitspakete. Interne Unterlagen, Korrespondenz, konkrete Fallbeispiele und personenbezogene Daten werden nicht veröffentlicht. Die technische Priorisierung ist ein Vorschlag nach Abhängigkeiten, nicht eine fachlich bestätigte Muss/Soll/Kann-Bewertung.

This second roadmap supplements the [main roadmap](ROADMAP.md) and its social assistance manager mapping. It translates practice needs into independent engineering work packages. Internal source materials, correspondence, real-world case examples and personal data are not included. Priorities are proposed engineering dependencies, not practitioner-approved priorities.

**Aktueller Entwicklungsschwerpunkt Phase 2B / Current development priority (26.12.2026):** DB-10 – Grundrechte, Normenhierarchie, versionierte Gesetze/Paragraphen und rechtsgrundlagenbezogene Prüfung; DB-11 – reale bundesweite, regionale, kommunale und trägerspezifische Formularfelder samt Norm- und Datenfeldzuordnung. Beide sind offen und vor Phase 3 im definierten Umfang fachlich und technisch abzunehmen. Keine automatische Rechtsentscheidung, kein neuer SQL-Bestand. / DB-10 covers fundamental rights, legal hierarchy, versioned laws/provisions and source-grounded checks; DB-11 covers real national, regional, municipal and provider form fields mapped to norms and data fields. Both remain pending, requiring defined-scope domain and technical acceptance before phase 3. No automated legal determination or new SQL implementation. [DB-10 / DB-11](ROADMAP.md#phase-2b--rechtsgrundlagen-und-formularfelder--legal-foundation-and-form-fields).

Für BP-03/11/12/18 (Regelpakete, Fachfragen, Berichte, KI-Auskunft) müssen Rechtsnormen und konkrete Fassungen als überprüfbare Quellen referenzierbar sein; für BP-04/13/16/19 (Schriftverkehr, Finanzen, Adapter, Austausch) gelten die gleichen Rechte-, Gültigkeits- und Freigabeprüfungen. Keine der 19 vorhandenen SQL-Grundlagen wird dadurch als fachlich vollständig abgenommen. / Rule packages, questionnaires, reports and AI references must be linked to reviewed provision versions; correspondence, finance, adapters and exchange use the same permission, validity and review gates. No blanket domain acceptance of the 19 existing foundations.

## Aktueller Umsetzungsstand / Current implementation (016–023)

**SQL-Datenbasis für BP-01 bis BP-19 vorhanden.** Acht additive Migrationen mit 68 zusätzlichen Tabellen sind implementiert; insgesamt 23 Migrationen und 155 Basistabellen. [Datenmodell und SQL-Index](../database/PRACTICE.md) · [CI #111 – SQL 016–023](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004298763). Die vorstehende Klassifikation B/T/N in Abschnitt 2 ist der historische Ist-Soll-Abgleich vor der Erweiterung; die folgende Tabelle ist der aktuelle Datenbankstand. / The former fit-gap matrix is historical; the following is the current implemented SQL foundation, not feature acceptance.

**Ergänzung nach 023 / Extension after 023:** Die 155 Tabellen sind der Stand der Praxis-Erweiterung. Migration 024 ergänzt bereichsübergreifende Selbstprüfung auf 160 Tabellen mit 1.746 stabilen Feldcodes. [Details](../database/INTEGRITY.md) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651).

| ID | Aktuelle SQL-Grundlage / Current SQL foundation | Migration |
| --- | --- | --- |
| BP-01 | Vorhanden – Büroqueue, geprüfte Fall-/Dokumentzuordnung, Versionsstatus / Office queue and reviewed assignment | 018 |
| BP-02 | Vorhanden – Priorität, Teilaufgaben, Fristen, Nachweise und Dokumentlinks / Priority and evidence | 018 |
| BP-03 | Vorhanden – Regelversionen, deduplizierte Ereignisse, Vorschläge und Entscheidungen / Workflow proposals | 018, 023 |
| BP-04 | Vorhanden – Schriftverkehrskontext, Antwortbezug und Versandmetadaten / Correspondence metadata | 018 |
| BP-05 | Vorhanden – bestehendes Fallprofil, Notfallkontaktbezug, zusätzliche Daten / Profile | 001, 004, 010–012, 019 |
| BP-06 | Vorhanden – Beschluss-/Ersatzbetreuungsbezug, Berichtspflichten, Ereignis-/Workflowbasis / Appointment lifecycle basis | 006, 012, 018–019 |
| BP-07 | Vorhanden – Medikations- und Hilfsmittelrevisionen zusätzlich zum Gesundheitsprofil / Health profile extension | 011, 019 |
| BP-08 | Vorhanden – getrennte Kalender- und Zeitachsen-Views / Distinct read projections | 019 |
| BP-09 | Vorhanden – Besuchsregeln, geplante/bestätigte Besuche und Routenmetadaten / Visit models | 019, 023 |
| BP-10 | Vorhanden – Maßnahmenidentität, Revisionen, typisierte N:M-Beziehungen und Zuständigkeitshistorie / Initiative core | 016–017 |
| BP-11 | Vorhanden – konfigurierbare Typen, versionierte Felder und deklarative Regelpakete / Configurable types | 016, 023 |
| BP-12 | Vorhanden – Bedarf-/Folgeantragssession mit Form-/Maßnahmenbezug und geprüften Fragekandidaten / Assistance sessions | 023 |
| BP-13 | Vorhanden – Kontoverwaltung, Abgleichperioden, Belegstatus und Inventar / Client accounting | 020 |
| BP-14 | Vorhanden – separate Bürokonten/-buchungen, Vergütungsansprüche und geprüfte Allokation / Office finances | 021 |
| BP-15 | Vorhanden – private Entwürfe, überprüfte Identitätsbindung, Freigaben/Widerruf und Ziele / Participation | 022 |
| BP-16 | Vorhanden – Connector-, Synchronisations- und Routenmetadaten / Adapter metadata; external services pending | 023 |
| BP-17 | Vorhanden – temporäre Verarbeitung, Notizrevision und Prüfung / Note storage and review | 022 |
| BP-18 | Vorhanden – Berichtsrevisionen, Quellbeziehungen und prüfbare Regelpakete / Reports and AI-rule data | 022–023 |
| BP-19 | Vorhanden – Austauschjobs/Manifest/Dateireferenzen, Bestehendes Audit und Freigaben / Exchange and data control | 001–002, 013–014, 023 |

**Abgrenzung:** Vorhanden bedeutet hier vorhandenes SQL-Schema und implementierte Kernprüfungen, nicht alle fachlichen Regeln, Read-/Write-APIs, externe Dienste, Auswertung, vollständige Rechnungslegung oder Endnutzeroberflächen. Ausstehende Arbeiten, z. B. As-of-Resolver, vollständige Autorisierung, sichere Speicheradapter, transaktionale Paketversiegelung, fachliche Priorisierung und Produktionsabnahme, bleiben verbindlich offen. / Database foundations implemented; business logic, complete authorization, application, integrations and production acceptance pending.

## 1. Historischer Bestand vor 016 / Historical baseline before 016

- **15 Migrationen, 87 Tabellen, 13 bestandene MySQL-Testgruppen** laut [Projektstatus](PROJEKTSTATUS.md). [CI #106](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220), Commit `3b845c3e5030d70f8b0079dfbc73724d2e76d011`, erfolgreich; sämtliche 29 geprüften Dateien unter `database/migrations/`, `tests/mysql/` und die MySQL-Workflowdatei stimmen per Git-Blob-SHA mit dem geprüften Stand überein. Kein neuer Testlauf für diese Dokumentationsänderung.
- Die SQL-Basis ist tatsächlich vorhanden. Die 24 Pfade im [OpenAPI-Entwurf](../api/openapi.json) dokumentieren Schnittstellen, beweisen aber kein laufendes Backend. Die getrennte HTML-Grundfassung ist nicht in die DB integriert. Portal, vollständige Antragsverarbeitung, Versand, produktive Authentifizierung und Sicherheitsabnahme bleiben offen.
- **Kein Neuaufbau der Datenbank.** Erhalt der bisherigen Migrationen und stabilen Schlüssel. Gezielte additive Erweiterungen: eine fallbezogene Maßnahmenebene, typisierte Verknüpfungen, organisierter Posteingang vor Fallzuordnung, Prozess- und Finanzabgleich sowie zusätzliche Rechte- und Zeitmodelle. Bestehende Datensätze nicht umdeuten oder kopieren.
- 15 migrations, 87 tables and 13 successful test groups are the documented baseline. Existing SQL is real; API contracts and application features are not deployed. Preserve all existing migrations and identifiers; extend the relational model, rather than replace it. This describes the earlier baseline; implementation is recorded above.

**Klassifikation / Status:** B = SQL-Basis vorhanden / existing SQL foundation; T = Teilbasis, zusätzliche Tabellen/Relationen nötig / partial foundation, more schema needed; N = neue Datenstruktur oder neuer Dienst / new structure or service. Keiner dieser Einträge bestätigt eine fertige Endnutzerfunktion. / None is an end-to-end feature acceptance.

**Prioritäten / Priorities:** H = hoch (fundamentale Daten- und Sicherheitsabhängigkeiten); M = mittel (Arbeitsprozesse auf dieser Grundlage); L = niedrig (optionale Integrationen/Assistenz nach Basisabnahme). / H = foundational; M = operational workflows; L = optional integrations after baseline acceptance.

## 2. Historischer Ist-Soll-Abgleich vor 016 / Historical requirements traceability

| ID | Ziel / Target | Status, Priorität | Vorhanden (SQL-Nachweis) / Existing evidence | Noch erforderlich / Gap |
| --- | --- | --- | --- | --- |
| BP-01 | Fallübergreifende Eingangsqueue / Office intake queue | T · H | 001 `documents`, `messages`; 011 `case_correspondence_versions` | Alle drei sind fallgebunden. Organisationsweite Quarantäne für nicht zugeordnete Eingänge, Herkunft, Kanal, Deduplizierung, geprüfte Zuordnung und Verarbeitungsstatus; keine fiktiven Fälle. / Unassigned intake and reviewed allocation. |
| BP-02 | Aufgaben, Dringlichkeit, Fristen, Zuständigkeit / Task triage | T · H | 011 `case_work_item_versions`: Aufgabe/Termin/Frist/Wiedervorlage, Status, Bearbeiter, Beginn/Fälligkeit | Dringlichkeit unabhängig vom Fristdatum, Blockaden, Teilaufgaben, mehrere benötigte Nachweise, Übergaben, Wiederholung und Regelversion. / Priority, dependencies, evidence and recurrence. |
| BP-03 | Ereignisbasierte Arbeitsabläufe / Event-driven workflows | T · M | Profil-/Adresshistorie 004/011; 012 Aufnahmefragen | Versionierte Trigger-/Workflowdefinitionen und Vorschlagsinstanzen mit Auswahl, Idempotenz, Wiederanlauf; keine ungeprüften automatischen Aktionen. / Reviewed workflow suggestions. |
| BP-04 | Korrespondenz, kanalübergreifende Antwort und Freigabe / Linked correspondence | T · M | 001 Dokumente/Nachrichten; 011 Korrespondenz; 007 Formularversionen; 012 Mitteilungen; 013 Offenbarungsprüfung | Antwortbezug, Gesprächsfaden, Vorlagen, Anlagen-/Empfängerverknüpfung, Versandauftrag und Zustellnachweis; eBO/Chat/Mail als Adapter. / Threads, reply links and dispatch state; no fabricated delivery. |
| BP-05 | Fallübersicht, Stammdaten, Kontakte / Case overview | B · H | 001 `clients`, `cases`, `case_references`; 004 Kontakte/Adressen; 010 kanonische Fakten; 011 Netzwerk; 012 Aufnahme | Leseresolver, bestätigter Überblick, fehlend/unbekannt separat, zusätzliche Notfallkontaktkennung sowie eindeutige fachliche Quellen; nicht doppelt speichern. / Authorized read model and missing-data indicators. |
| BP-06 | Gericht, Bestellung, Wechsel/Ende, Berichtszeiträume / Appointment lifecycle | T · H | 006 `court_order_revisions`, `court_order_scopes`, Verifikationen und Unterstützungsprofile; 012 Extraktionskandidaten/Checkliste | Ersatzbetreuung, Übernahme-/Abschlussabläufe, Berichtspflichten/-perioden, aktuelle und historische Berechtigungen prüfen; Status nicht aus Dokumentanalyse ableiten. / Substitution, handover and reporting periods. |
| BP-07 | Gesundheitsprofil / Health profile | T · H | 011 `client_network_versions`, `client_health_condition_versions`, GdB/Merkzeichen/Pflegegrad; geschützte Routine `get_case_health_profile`; 013 Datenschutz | Strukturierte Medikations- und Hilfsmitteldaten mit Zeit/Quelle, getrennte Rechte; kein automatischer medizinischer Schluss. / Versioned medicines and assistive devices with restricted access. |
| BP-08 | Bürokalender, fallbezogene Zeitachse / Calendar and timeline | B · M | 011 `case_work_item_versions`, Leistungs-/Vertragszeiträume; 001 Antragszeiträume; 006 Beschlusszeiträume | Fallübergreifende autorisierte Terminsicht und separater Zeitachsenresolver (keine doppelte Speicherung), Berichtslaufzeiten ergänzen. Zweiweg-Synchronisation getrennt (BP-16). / Read projections; separate interval and event views. |
| BP-09 | Besuche und Kontaktintervalle / Visit planning | T · M | 011 Termine, persönliche Korrespondenz, Kontakt-/Netzwerkdaten | Nachweis tatsächlich erfolgter persönlicher Besuche, individuelle Erinnerungsintervalle, bestätigte Besuche von geplanten Terminen trennen. / Visit history and review reminders. |
| BP-10 | Dauerhaftes Betreuungsanliegen („Maßnahme“) / Long-lived case initiative | T · H | 001 Fälle/Anträge/Dokumente; 004 `case_authorities` und `application_authorities`; 005 Institutionstypen; 011 Leistungen, Verträge, Aufgaben, Korrespondenz | Gemeinsame Maßnahmen-ID plus Versionen, Typ/Kontext, Verlauf, Abhängigkeiten und N:M-Verknüpfungen; Leistungsträger und -erbringer unabhängig und historisch. / Stable initiative identity, links and historical role assignments. |
| BP-11 | Konfigurierbare Maßnahmentypen / Configurable initiative types | T · H | 005 `institution_field_definitions`/Optionen/Werte; 006 Module; 007–010 Form-/Faktenkatalog; 015 Sprachen | Eigenständige typisierte, versionierte Maßnahmendefinition und Regeln mit Übersetzungen/Gültigkeit; sichere Metadaten statt ausführbarem Fremdcode. / Type-specific schema and reviewed rules. |
| BP-12 | Sozialhilfe: Bedarfsermittlung und Folgeanträge / Needs and renewal workflows | T · M | 001–002 Antrag/Historie; 007–009 Formularfamilien, 010 Fakten; 011 Leistungsfälle; 012 Aufnahme; 013 geprüfte Feldübernahme | [SA-DB-01 bis SA-DB-06](../database/SOCIAL_ASSISTANCE.md) wiederverwenden: Bedarfspfad, Frage-/Nachweisregeln, Fall/Antrag/Maßnahme-Kontext, Folgeaufgaben und Adapter; keine automatisierte Anspruchsentscheidung. / Reuse the existing SA backlog rather than duplicate it. |
| BP-13 | Klientenvermögen und Rechnungslegung / Client accounting | T · H/M | 003 `financial_snapshots`, `funds_requests`; 011 `client_financial_accounts`, `client_ledger_entries`, `client_financial_position_versions` | Kontoverwaltungsrolle mit Historie, Abgleichperioden, Kontoauszüge, Salden, N:M-Belege und Belegstatus, Buchungszuordnung und Freigabe; Sachwertinventar mit Standort/Wertverlauf. / Reconciliation, accounting dossier and asset details. |
| BP-14 | Bürovergütung und Geschäftskonto / Office remuneration | N · H/M | 001 Organisations-/Fallbindung; 006 gerichtliche Bestellung als Fallbezug | Eigenes organisationsbezogenes Büro-Finanzmodul: Ansprüche/Anträge/Bescheide, Geschäftskonto/Buchungen, Teil- und Sammelzahlungsallokation, Freigabe/Audit. Kein Eintrag im Klientenvermögen. / Separate office ledger; link only through authorized case reference. |
| BP-15 | Beteiligung, biografische Angaben und Ziele / Client participation | T · H/M | 006 `client_support_profiles` mit Wünschen; 011 Netzwerk/Haushalt; 012 freiwillige Aufnahmefragen; 013 Datenschutz; 014 QR; F15/F19 | Freiwillige, private Entwürfe mit separatem Zugriff, strukturierte Ziele/Überprüfungen, begründete zeitgebundene Freigaben, persongebundene Portalidentität (DB-01/04). / Private-by-default drafts, goal history and controlled sharing. |
| BP-16 | Externe Kalender, Routing, optionale Messenger / Integrations | N · L | 004 Adressen; 011 Termine/Korrespondenz; 013 Offenbarungsprüfung | Provider- und Gerätebindung, externe IDs, Konflikt-/Sync-Protokoll, Widerruf, minimaler Datentransfer; Route/Kommunikation nur mit zulässiger Anbindung. / Optional adapters; no provider assumed available. |
| BP-17 | Diktat und geprüfte Falldokumentation / Dictation and reviewed notes | T · M/L | 001 Dokumente; 011 Korrespondenz; 012 Text-/OCR-Kandidaten; KI-Architekturentwurf | Separate Notizrevision und Quellverweise, vorübergehende Audio-/Textverarbeitung, menschliche Bestätigung; Rohmaterial nur zweckgebunden und nach dokumentiertem Löschkonzept. / Reviewed notes and transient input handling. |
| BP-18 | Berichte und lokal gepflegte KI-Regeln / Reports and local AI rules | T · M/L | 001/002 Verlauf und Audit; 006 Unterstützung; 011 Profil; 010/013 Quellen und Prüfung; [KI-Entwurf](KI_API.md) | Berichtsentwürfe je Periode mit konkreten Quellenrevisionen, menschliche Freigabe; versionierte Regeldefinition, Test/Vorschau/Deaktivierung; lokale Modelle als optionale Adapter, keine direkte Schreibbefugnis. / Source-grounded reports and editable reviewed rules. |
| BP-19 | Datenhoheit, Audit, Import und Export / Data control | T · H | 001 Import/Dateihash, Audit/Dokumente; 002 bestätigte Historie; 013 Datenschutz; 014 Freigaben/Widerruf; F20/DB-07 | Sichere Originaldateiverwaltung plus manifestbasierter Einzel-/Sammelimport und -export, Prüfung von Integrität, Aufbewahrung, Wiederherstellung und Zugriff auf Altdaten. / Controlled import/export and recovery. |

## 3. Ursprünglicher Datenbankentwurf / Original initiative layer design

### 3.1 Grenzen und Verantwortlichkeiten / Boundaries

```mermaid
erDiagram
    CLIENTS ||--o{ CASES : has
    CASES ||--o{ INITIATIVES_PROPOSED : groups
    INITIATIVES_PROPOSED ||--o{ INITIATIVE_REVISIONS_PROPOSED : versions
    INITIATIVES_PROPOSED ||--o{ INITIATIVE_ASSIGNMENTS_PROPOSED : assigns
    INITIATIVES_PROPOSED ||--o{ INITIATIVE_APPLICATION_LINKS_PROPOSED : links
    APPLICATIONS ||--o{ INITIATIVE_APPLICATION_LINKS_PROPOSED : reused
    INITIATIVES_PROPOSED ||--o{ INITIATIVE_DOCUMENT_LINKS_PROPOSED : links
    DOCUMENTS ||--o{ INITIATIVE_DOCUMENT_LINKS_PROPOSED : reused
    INITIATIVES_PROPOSED ||--o{ INITIATIVE_WORK_ITEM_LINKS_PROPOSED : links
    CASE_WORK_ITEM_VERSIONS ||--o{ INITIATIVE_WORK_ITEM_LINKS_PROPOSED : reused
```

Der Fall bleibt Mandats- und Berechtigungsgrenze; die Maßnahme gruppiert ein langlebiges Anliegen innerhalb eines Falls. Ein Antrag oder Dokument darf mehrere Maßnahmen desselben Falls betreffen. Art, Rolle, Gültigkeit und Provenienz einer Verknüpfung sind ausdrücklich festzulegen. Verknüpfungen zu versionierten Objekten referenzieren deren stabile Identität **und** bei historischen Nachweisen den konkreten Revisionsschlüssel. Keine polymorphen Freitext-IDs ohne überprüfbare Fremdschlüssel. / A case remains the authorization boundary; initiative is a domain grouping within it. Many-to-many links need enforceable same-case keys, relation roles, validity and provenance, and explicit revision references for historical evidence.

### 3.2 Historische Arbeitsnamen vor Implementierung / Original candidate structures

Historische Arbeitsnamen; die tatsächlich implementierten Tabellen stehen im [Datenwörterbuch](../database/PRACTICE.md). / Original illustrative names; actual tables in the data dictionary.

| Paket / Package | Additiv oder Wiederverwendung / Proposed treatment |
| --- | --- |
| BP-DB-A – Maßnahmenkern (H) | `initiatives`, `initiative_revisions`, `initiative_types`, `initiative_type_versions`, typisierte Feld-/Regeldefinitionen, `initiative_dependencies`. Fall-/Organisationsschlüssel, stabiler Identifikator, Beginn, Ende, Status, Version, Quelle und Akteur. Keine Kopie von Klient, Antrag, Behörde, Vertrag oder Leistungsbetrag. |
| BP-DB-B – Beziehungen und Zeit (H) | Separate Zuordnungstabellen für Anträge, Dokumente, Aufgaben, Korrespondenz, Leistungsfälle, Verträge, ggf. Finanzbezüge. `initiative_party_assignments` verbindet Rollen mit bestehenden Institutionen/Kontakten bzw. bestätigten `case_authorities`-Zuordnungen. Rollen für Finanzierung, Leistungserbringung und Ansprechpartner unabhängig; Gültigkeitsintervall und Erfassungszeit trennen, Korrekturen revisionieren. Bestehenden historischen Schriftverkehr nicht umhängen. |
| BP-DB-C – Eingänge und Workflow (H/M) | `office_intake_items`, Zuordnungs-/Prüfereignisse und sichere Speicherreferenzen vor Fallzuordnung; nach Bestätigung kanonisches `documents`-/Korrespondenzobjekt verknüpfen. Bürorecht, Quarantäne und Löschkonzept für nicht zuordenbare Eingänge; keine Ausweitung aller bestehenden Fallrechte. Prozess-/Aufgaben-/Nachweisrelationen, wiederkehrende Regeldefinitionen, idempotente Ereignisse und Prioritätsbegründung; bestehende `case_work_item_versions` weiterverwenden. |
| BP-DB-D – Fallprofil und Zeit (H/M) | Ergänzende versionierte Felder/Tabellen für Notfallkontakte, Ersatzbetreuung, Berichtsperioden, Medikamente, Hilfsmittel, Besuchsnachweise, freiwillige Ziele/Verläufe. Termine und Intervalle aus vorhandenen Quellen projizieren; keine zweite Kalender- oder Klientenstammdatenbank. |
| BP-DB-E – Rechnungslegung (H/M) | `account_management_versions`, `accounting_periods`, `reconciliation_events`, N:M-Belegbeziehungen, Belegprüfstatus, sachwertbezogene Inventardetails und Wertrevisionen; vorhandene Ledger-Einträge/Finanzpositionen referenzieren. Betrag und Währung exakt; keine automatische Auszahlung oder Buchung durch KI. |
| BP-DB-F – Bürofinanzen (H/M) | `office_accounts`, `office_ledger_entries`, `remuneration_claims`, Anspruchsrevisionen/Statusereignisse und `remuneration_payment_allocations`; separate Organisationsrechte, kein Zugriff über Klientenrechte. Fall-ID nur für fachlichen Bezug. Teil-/Sammelzahlungen nachvollziehbar und über Zuweisungssummen abgleichen. |
| BP-DB-G – Freigabe und Dokumentation (H/M) | DB-01/04/07/08 und 013/014 für Identität, Änderungsanträge, Datenschutz und Freigaben nutzen; private Entwürfe, geteilte Ausschnitte, Notiz-/Berichtsrevisionen und überprüfbare Quellstellen ergänzen; Rohmedien nicht in den dauerhaften Faktenbestand übernehmen. |
| BP-DB-H – Integration und Regelkatalog (M/L) | SA-DB-01 bis -06 vervollständigen. Connector-Konfiguration, Zustell-/Sync-Ereignisse und geprüfte Regelversionen nach Detailprüfung ergänzen. Tokens/Schlüssel getrennt im Secret Store; keine beliebigen SQL-/JS-Ausdrücke aus Regeldateien. |

**Wichtige Modellentscheidung / Important modeling decision:** Die aktuellen `documents.application_id`, `case_correspondence_versions.authority_id` und `client_benefit_versions.authority_id` bleiben im bisherigen Anwendungskontext aussagekräftig. Neue N:M-Verknüpfungen und zeitabhängige Rollen ergänzen diese Felder; keine stillschweigende Überschreibung oder automatische Zusammenführung. Bestehende Dokumente/Anträge nach fachlicher Zuordnungsprüfung migrieren, nicht nach ähnlich klingenden Namen. / Keep existing contextual references; add reviewed links and effective-dated role assignments. Backfill with confirmed mappings only.

### 3.3 Fachliche und technische Zeit / Business and system time

- Bestehendes Zeit-/Revisionsmodell (002, 004, 006, 010, 011) weiterverwenden; DB-02/03 zuerst präzisieren. Effektiver Zeitraum `valid_from`/`valid_until` (Intervallkonvention festlegen) und Erfassungszeit `recorded_at` separat. / Separate effective validity from recording time.
- Ein rückwirkender Zuständigkeitswechsel ist eine neue, nachvollziehbare Korrektur, kein Überschreiben des bekannten alten Stands. Bei exklusiven Rollen Überlappungen transaktional prüfen; mehrere gleichzeitig zuständige Beteiligte nur gemäß Rollendefinition. Aktuelle und historische Sicht durch Resolver, alte Dokumente behalten ihren nachgewiesenen Kontext. / Corrections preserve old knowledge; validate overlap and reconstruct both historical views.
- Alle neuen Relationen inklusive Backfill mit zusammengesetzten Organisations-/Fall-FKs, Akteurbindung, fachlichen Rechten, konkurrierenden Updates und Audit testen. / Composite keys and negative authorization tests.

## 4. JSON-Regeln und fachliche Zusammenarbeit / JSON rule packages

Fachliche Fallregeln dürfen als JSON-Pakete geliefert werden; JSON ersetzt nicht das zentrale relationale Datenmodell. Nur synthetische Beispiele und zur Veröffentlichung freigegebene allgemeine Fachregeln gehören in GitHub. Personenbezogene produktive Importdateien ausschließlich in der geschützten Umgebung.

Pro Paket vorschlagen: `schema_version`, stabile `package_id` und Regel-ID, `version`, Typ, Gültigkeitszeitraum/Region, fachliche Quelle, geprüfte Referenzen auf Formularfamilie/semantischen Schlüssel/Maßnahmentyp, deklarative Bedingungen, Vorschlag für Aufgaben/Nachweise, Sprache, Freigabestatus, Prüfer und Hash. Diese Liste ist ein Entwurf, kein bestehender Importvertrag.

Import: Schema-/Referenzprüfung → kontrollierter Kandidat → Vorschau/Diff und Konfliktprüfung → fachliche Freigabe → transaktionale Übernahme → Audit. Idempotenter Wiederimport, explizite Rücknahme; kein Code-Ausführen, keine direkte Datenübernahme aus unbestätigten Fällen, keine automatische Rechtevergabe. Regelwerk liefert Vorschläge, keine rechtsverbindlichen Entscheidungen. Bestehende `imports`/`import_items`, Kataloge und [SA-DB-06](../database/SOCIAL_ASSISTANCE.md) prüfen und wiederverwenden, falls ihre Semantik passt; getrennte Regelpaketimporte nur bei Bedarf.

English: Validate versioned declarative JSON against schemas, reference catalogs and sources, stage a candidate, review diff/conflicts, approve and apply transactionally with audit. Reimports must be idempotent and rollback documented. Never execute arbitrary expressions or automatically grant permissions; real client files stay private.

## 5. Umsetzungsreihenfolge (Plan vor 016) / Original delivery sequence

| Reihenfolge | Arbeitspaket / Deliverable | Abnahme / Gate |
| --- | --- | --- |
| 1 (H) | Fachliche Begriffe und Prioritäten klären; bestehende DB-01–03/07 mit BP-DB-A–C, E/F und G verknüpfen; Maßnahmen-ID, Zuständigkeit, Fristtyp, Büro-/Fallgrenze und Buchungssemantik entscheiden. | Fachliches Datenmodell und Rechte-/Zeitmatrix abgestimmt; keine zweite Stammdatenquelle. |
| 2 (H) | Detailentwurf und additive Migrationen in Phase 2B, zuerst Maßnahmenkern, typisierte Beziehungen, historische Zuordnung und sichere Eingangsqueue; danach notwendige Profil-/Finanz-/Freigabeerweiterungen. | Upgrade aus unverändertem 015-Stand, Neuinstallation, Datenabgleich und bestehende 13 plus neue Testgruppen erfolgreich. Keine Migration vor Review nummerieren. |
| 3 (M) | Phase 3/4: autorisierter FastAPI-Resolver, fachliche Schreibtransaktionen, Queue-/Verknüpfungs- und Abgleichdienste, Regelimport, OpenAPI nach realem Backend erweitern. | Keine direkte DB-Verbindung aus UI; Organisation/Fall/Akteur korrekt; Prüfung von Parallelität, Fehlpfaden, Widerruf und Wiederanlauf. |
| 4 (M) | Phasen 5–7: Arbeitsliste, Fall- und Maßnahmenansicht, Termine/Zeitachse, Rechnungslegung, getrennte Vergütungsverwaltung, gemeinsame Betreuung und Formularintegration. | Fachliche Falltests einschließlich Alternativabläufen; barrierearme, autorisierte Portalansicht. |
| 5 (L) | Externe Kanal-/Kalender-/Routenadapter, lokale KI, Diktat, Berichtshilfen und optionale Erweiterungen. | Anbieter- und Datenschutzprüfung, Test von Synchronisationskonflikten, Löschung und menschlicher Freigabe; Basissystem ohne diese Dienste nutzbar. |
| 6 (H vor Produktion) | Phasen 8–9: Sicherheit, Datenschutz, Backup/Restore, Aufbewahrung, Pilot und Freigabe. | Nachgewiesene fachliche, technische und organisatorische Abnahme; keine echten Falldaten vor Freigabe. |

## 6. Abnahmeszenarien und weiterer Testumfang / Acceptance cases and remaining test scope

Die SQL-Testgruppe 016–023 prüft ausgewählte positive/negative Szenarien; die folgenden vollständigen fachlichen und End-to-End-Abnahmekriterien bleiben separat zu bestätigen. / SQL tests cover selected cases, not full acceptance.

- [ ] Unzugeordneter Eingang bleibt in der richtigen Büroqueue; nach geprüfter Fallzuordnung nur autorisierte Fallmitglieder. Fremdorganisation und doppelte Zuordnung werden abgelehnt. / Unassigned item and tenant isolation.
- [ ] Ein Dokument ist mit mehreren Maßnahmen desselben Falls verknüpft; Fremdfall-/Fremdorganisationslink scheitert. Zwei parallele Anträge behalten ihre jeweilige Revision. / Many-to-many same-case links.
- [ ] Zwei unabhängige Zuständigkeitsrollen wechseln an unterschiedlichen Tagen; rückwirkende Korrektur erhält alte Quellen und Rekonstruktion der damaligen Sicht. / Independent effective-dated assignments.
- [ ] Eine Aufgabe mit hohem Risiko ohne Frist kann priorisiert werden; Abschluss eines Teilnachweises ändert nicht automatisch die übergeordnete Frist. Wiederholte Ereignisse erzeugen keine Duplikate. / Independent urgency and evidence completeness.
- [ ] Zeitachse zeigt Intervalle und Kalender nur Termine; Storno, Zeitzone, geänderter Zeitraum und widerrufenes Portalrecht korrekt. / Timeline and calendar semantics.
- [ ] Mehrere Buchungen teilen einen Beleg bzw. eine Buchung mehrere Belege; fehlende Belege bleiben offen. Teil- und Sammelzahlungen im Büro sind keinem Klientenkonto als Vermögen zugerechnet; Korrektur erhält Historie. / Reconciliation and office/client separation.
- [ ] Private Angaben werden erst nach ausdrücklicher, kontextbezogener Freigabe geteilt; Entzug und Ablauf sperren API, Portal, Export und KI. / Access revocation across channels.
- [ ] Unbekanntes JSON-Feld, manipulierte Referenz, doppelte Datei, veraltete Regelversion und konkurrierende Freigabe werden kontrolliert behandelt; kein ungeprüfter Write. / Rule import robustness.
- [ ] Berichtsvorschläge verweisen auf bestätigte Daten und nennen Unsicherheiten; freie KI-Ausgabe kann keine Stammdaten oder Rechte verändern. Lösch-/Archivierungs- und Wiederherstellungstest für Rohmaterial und Originale. / Evidence-based drafting and retention.

## 7. Offene Entscheidungen / Open decisions

- Fachliche Definition einer Maßnahme gegenüber Fall, Antrag, Vertrag, Leistungsfall und Einzeltätigkeit; wann eine Maßnahme geschlossen oder wieder geöffnet wird.
- Welche Rollen, Zuordnungen, Fristen, Berichtstypen und Teilaufgaben sind obligatorisch? Welche Rechte dürfen Mitarbeitende/Betreute tatsächlich je Bereich erhalten?
- Was wird im Büro als Dringlichkeit, erfüllter Nachweis, abgeschlossener Abgleich oder bestätigter Besuch gezählt? Vergütungslogik, Abrechnungsformen, Belegregeln und Perioden fachlich festlegen.
- Gewünschte Muss/Soll/Kann-Prioritäten fachlich bestätigen; technische Reihenfolge ist nicht automatisch die Büropriorität. Externe Schnittstellen und lokale KI nur nach Prüfung der konkreten Voraussetzungen.
- Agree scope boundaries, mandatory fields and permissions, workflow/financial semantics, practitioner priorities and integration feasibility before migrations.

**Ergebnis / Conclusion:** Das MySQL-Fundament bleibt erhalten. Eine gezielte **Erweiterung der relationalen Verknüpfungs- und Historienebene** ist notwendig, nicht eine komplette Umstrukturierung. Büroeingang und Bürofinanzen brauchen neue organisationsbezogene Bereiche; bestehende fallbezogene Tabellen behalten ihre Schutzgrenze. Die Migrationen 016–023 setzen die additive Datenbasis nun um; die API-Verträge und fachliche Abnahme bleiben offen.

Weitere Nachweise / References: [Projektstatus](PROJEKTSTATUS.md) · [Datenbankmigrationen](../database/migrations) · [Profil und Neuaufnahme](../database/CLIENT_PROFILE_INTAKE.md) · [Finanzen](../database/FINANCE.md) · [Wiederverwendbare Fakten](../database/REUSABLE_FACTS.md) · [Datenschutz](../database/PRIVACY_TRANSFER_CONSISTENCY.md) · [MySQL-Tests](../tests/mysql).


### 026 – Unterschriftsfreigabe / Signature release (Phase 2B)

- [x] Additive Datenbasis: persönliche freiwillige Hinterlegung mit verifizierter Identitätszuordnung, Grafikreferenz und Hash; zweck-, empfänger- und dokumentgebundene Einzelfreigabe durch die betreute Person; Ablehnung/Widerruf, Ablauf, einmalige Verwendung und unveränderliche Historie. Kein Umbau vorhandener Migrationen.
- [x] SQL-Negativtests (22 absichtlich abgelehnte Operationen plus konkurrierender Doppelverbrauch) und echter Browser-Test in separatem, vergänglichem MySQL-Schema.
- [ ] Produktive Identitätsprüfung und Rollen, verschlüsselter Signaturspeicher/KMS, geschützter Benachrichtigungskanal, vertrauenswürdiger PDF-Signaturdienst, rechtliche Prüfung der jeweiligen Signaturform, Widerruf/Löschung, Sicherheits- und fachliche Abnahme. Keine frei verwendbare Bilddatei oder pauschale Bankvollmacht; keine automatische Übermittlung.
- [ ] Praxistest und Rückmeldung aus der Betreuung; Testzweig nicht Phase 3.

**27.12.2026 · Phase 2B – persönliche Hinterlegung und zweckgebundene Unterschriftsfreigabe:** Architektur: Destiny Rai-Ko Pulvermacher; Programmierung, Tests und Dokumentation: ChatGPT. Additive Migration 026: 5 Tabellen, 51 Feldkennungen, 15 Schreibguards. 23:33:29 MEZ MySQL-Tiefenprüfung ohne Befund; 23:38:02 MEZ echte Browser-/MySQL-Signaturtests einschließlich PDF-Testbild; 23:38:05 MEZ gesamter HTML-Test bestanden, 34.782 Hilfetextkombinationen, 17 reale Testszenarien; 23:38:07 MEZ temporäre Datenbank entfernt (`remaining_test_database=0`). Nur fiktive Grafik und simulierte Rollen; keine echte Signatur, E-Mail, Bankverbindung oder produktive UI. / Additive signature-release foundation; isolated browser test passed, production security and legal acceptance pending. [SQL CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432) · [Browser CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227) · [separater Testzweig](https://github.com/RaikoPulvermacher/BetreuungsSystem/tree/test/signature-release-20261227/tests/ui_phase2b).
[Datenmodell / Data model](../database/SIGNATURE_RELEASE.md).
