# Architektur und Datenmodell / Architecture and data model

**Aktualisierung / Update 31.12.2026:** [Projektstatus](PROJEKTSTATUS.md) · [Sicherheitslabor](SICHERHEITSLABOR_20261231.md) · [Parallele Anwendungsentwicklung](ANWENDUNGSMODULE_20261231.md). Phase 2B bleibt offen; PR #2/#3/#4 ungemergte Entwürfe. 29/29 Offline-Labortests lokal und in CI bestanden, keine produktive Sicherheitsabnahme. Frühere Zahlen/Datumsstände unten sind historische Nachweise. / Phase 2B pending; unmerged draft PRs #2/#3/#4. Offline lab tests passed, not production security acceptance. Earlier figures below are historical.

Stand / Snapshot: 22.12.2026. [Aktueller Stand / Current status](PROJEKTSTATUS.md) · [Datenbank / Database](../database/README.md) · [Sicherheit / Security](SICHERHEIT.md).

## Entwicklungsmethodik / Development methodology

**Deutsch:** Bottom-up: Identität, Datenstrukturen, Relationen, Integrität, Historie, Berechtigungen und Erweiterbarkeit bilden das Fundament. Danach folgen API, Anwendung und Oberfläche. Eine Person besitzt innerhalb einer Organisation eine stabile Identität; Fall, Benutzerkonto, Antrag, Vertrag und externe Aktenzeichen sind getrennte Objekte. Neue Module beziehen Daten über kontrollierte Relationen statt unabhängige Stammdatenkopien zu erzeugen. Die Datenbank ist der verbindliche operative Bestand, nicht ein öffentliches Dateisystem. Die Entwicklung erfolgt eigenständig und ohne Abhängigkeit von Adrians nun separat archivierter, zur Veröffentlichung freigegebener HTML-Grundfassung.

**English:** Bottom-up: identity, data structures, relationships, integrity, history, permissions and extensibility form the foundation, followed by API, application and UI. A person has a stable identity within an organization; case, account, application, contract and external file references are separate objects. New modules use controlled relations rather than independent copies of master data. The database is the authoritative operational store, not a public filesystem. Development is independent of Adrian's separately archived, publication-authorized HTML baseline.

## Zielarchitektur / Target architecture

```mermaid
flowchart TD
    G["Betreuer / Guardian<br/>registrierter Hardware-Schlüssel / hardware key"] --> W
    C["Betreute Person / Client<br/>registriertes Gerät / enrolled device"] --> W
    M["PWA / native App (planned)"] --> W
    subgraph PUBLIC["Öffentlicher Zugang / Public access"]
      W["HTTPS 443 / Web UI and reverse proxy"]
    end
    subgraph PRIVATE["Privates Netz / Private network"]
      A["Python / FastAPI (planned)"]
      R["Identität, Fall, Modul, Aktion / Identity, case, module, action"]
      S["Fachdienste / Domain services and data resolver"]
      A --> R --> S
      F["Firewall / restricted service identity"]
      S --> F
      F --> D[("Separater MySQL-Server / Separate database server")]
      S --> P["Geschützte Dokumentablage / Protected document storage"]
    end
    W --> A
    S -. optional, minimal .-> L["KI-Auskunft / LLM read-only adapter"]
```

**Status:** SQL-Schicht bis Migration 014 implementiert und mit fiktiven Daten getestet. Web/API, produktive Authentifizierung, separater physischer Server, TLS/Firewall, sichere Dokumentablage und Apps sind Zielarchitektur, keine bereits nachgewiesene Installation. Die API kann intern auf dem Webserver oder einem separaten Host laufen; diese Betriebsentscheidung ist offen. / SQL layer through migration 014 implemented and tested with fictional data. Web/API, production authentication, separate physical server, TLS/firewall, protected document store and apps are target architecture, not a verified deployment. API placement remains undecided.

## Datenmodell / Data model

| Schicht / Layer | Implementierte Beispiele / Implemented examples |
| --- | --- |
| Identität und Zugriff / Identity and access | organizations, users, memberships, clients, cases, case_permissions |
| Anträge und Historie / Applications and history | applications, changes, application_versions, imports, import_items, status_events |
| Institutionen / Institutions | authorities, institution_types, institution_field_definitions, institution_field_values |
| Gericht und Module / Court and modules | court_order_revisions, court_order_scopes, client_support_profiles, module_catalog, client_module_events |
| Formulare / Forms | form_families, form_template_versions, form_template_fields, form_fill_revisions, form_outputs |
| Wiederverwendung / Reuse | form_reuse_policies, client_fact_series, client_fact_revisions |
| Profil und Finanzen / Profile and finances | client_network_versions, client_contract_versions, client_financial_accounts, client_ledger_entries, funds_requests |
| Neuaufnahme und Datenschutz / Intake and privacy | court_extraction_candidates, case_intake_question_versions, disclosure_review_versions, form_transfer_events |
| QR-Referenzen / QR references | case_logical_addresses, qr_data_targets, qr_access_links, qr_link_revocations, qr_access_events |
| Kommunikation / Communication | documents, messages, audit_log |

Alle 86 Tabellen und ihre Migrationen sind über das [Datenwörterbuch / data dictionary](../database/DATA_DICTIONARY.md) und die [SQL-Definitionen / SQL definitions](../database/migrations) nachvollziehbar. / The dictionary and SQL definitions describe the schema.

## Zeit, Gültigkeit und Konsistenz / Time, validity and consistency

- Erfassung, Import, fachliche Gültigkeit und Version sind getrennt. / Recording, import, business validity and revision are separate.
- Die bestätigte Antragshistorie verwendet eine lineare Vorgängerkette; fehlende Vorgänger bleiben unbestätigt, konkurrierende oder rückwirkende Änderungen werden nicht automatisch zusammengeführt. / Confirmed application history uses a linear predecessor chain; missing predecessors stay unconfirmed, competing or retroactive changes are not auto-merged.
- Wiederverwendbare Fakten haben eine eigene zeitliche Historie: ältere fachliche Werte können später erfasst werden, ohne einen neueren gültigen Wert zu verdrängen. / Reusable facts have independent effective-date history; later-recorded older values do not displace a newer valid value.
- Prüfsummen unterstützen Integritätsprüfung, ersetzen weder Herkunftsprüfung noch fachliche Reihenfolge und Berechtigung. / Hashes support integrity, not origin verification, business ordering or authorization.
- Geprüfte Formularübernahme protokolliert Abweichungen und Begründungen. Kontextgebundene automatische Zuordnung und vollständige Pflichtfeld-/Rendererprüfung bleiben offen. / Checked transfer records discrepancies and reasons. Context-bound auto-mapping and complete required-field/render validation remain pending.

Beispiel / Example (fiktiv / fictional): Oktober 100 EUR, November 200 EUR. Ein später erfasster Oktober-Fakt ändert nicht den gültigen Novemberwert. Bei Antragsereignissen muss die bestätigte Vorgängerkette eingehalten werden. / A late October fact does not alter the valid November amount. Application events must respect the confirmed predecessor chain.

## Berechtigungen und Konfigurierbarkeit / Authorization and configurability

Gerichtliche Aufgabenbereiche, Einwilligungsvorbehalte, praktische Unterstützung, Modulaktivierung und technische Rechte sind getrennt. Die Oberfläche soll dynamisch Metadaten verwenden; die Serverlogik prüft Rechte, Typen und Kontext unabhängig davon. Die aktuelle Sprachebene ist DE/EN: technische Schlüssel bleiben sprachunabhängig, weitere Sprachen benötigen noch die Erweiterung von Schema/Metadaten und Oberfläche.

Court duties, consent reservations, practical support, module activation and technical permissions are distinct. Dynamic UI metadata is planned; server logic independently validates rights, types and context. Current language support is DE/EN: machine keys remain language-independent, while additional languages still need schema/metadata and UI extensions.

## Kommunikation und Datenreferenzen / Communication and data references

QR-Datenreferenzen aus Migration 014 enthalten keine Klartext-Stammdaten; sie verweisen auf eng definierte Ziele, sind widerrufbar und empfängergebunden. QR-Login ist ein separater geplanter Authentifizierungsprozess. Ein QR-Code ist kein Datenbankzugang. Kontozugänge werden durch das Büro angelegt, nicht öffentlich registriert. Die produktive Konto-/Gerätebindung und Sitzungsverwaltung fehlen noch.

Migration 014 QR references contain no plaintext master data; they point to narrowly defined targets, are recipient-bound and revocable. QR sign-in is a separate planned authentication process. A QR code is not database access. Accounts are provisioned by the office, not publicly registered. Production account/device binding and sessions are still pending.

## Abgrenzung / Boundary

Keine Produktivdaten, keine ungeklärten Fremddateien. Die Architektur erfordert noch API-Autorisierung, dienstbezogene DB-Rechte, vollständige Auditierung, Aufbewahrung, Backup/Wiederherstellung und Systemtests. / No production data or unreleased third-party files. API authorization, database service grants, comprehensive auditing, retention, backup/restore and system tests remain required.

[Roadmap](ROADMAP.md) · [PAP / Flowcharts](PAP.md) · [OpenAPI contract (draft)](../api/openapi.json).

## Sozialhilfemanager – getrennte Systeme / Separate systems (26.12.2026)

[Original-Grundfassung und Freigabe](../baseline/sozialhilfe-assistent-2.0/README.md) · [Problembeschreibung](PROBLEMBESCHREIBUNG.md) · [Datenstruktur](../database/SOCIAL_ASSISTANCE.md). Das eigenständige lokale HTML bleibt unverändert; es nutzt nicht automatisch die MySQL-Datenbank. Ein optionaler, autorisierter Adapter ist ein zukünftiges Arbeitspaket. Öffentliche Fachkataloge und personenbezogene Falldaten strikt trennen. / Local HTML remains unchanged and independent; no automatic SQL access. A future adapter must be explicitly authorized; separate public catalogs and private case data.


## 31.12.2026 – Modularer Anwendungsaufbau / Modular application structure

[APP-P01–06 und Schnittstellenprinzipien](ANWENDUNGSMODULE_20261231.md). Die zentrale Sicherheitslogik ist eine gemeinsam genutzte, serverseitig verbindliche Schicht; einzelne Oberflächen dürfen parallel in isolierten Testumgebungen entwickelt werden. Kein direkter SQL-Zugriff, keine simulierte Freigabe am Produktiv-Core. / Shared authorization must be enforced centrally on the server; separate sandbox application prototypes may proceed in parallel. No direct SQL or production use of simulated releases.
