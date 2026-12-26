# Fachliches Datenmodell und Datenfluss / Domain data model and flow

Stand / Snapshot: 22.12.2026 · Historischer Phase-1-Entwurf, ergänzt um den SQL-Stand bis 014 / Historical phase 1 design with current SQL status through 014.

[Aktueller Stand / Current status](PROJEKTSTATUS.md). Die nachstehenden ursprünglichen Entitäten sind ein logisches Kernmodell; das tatsächliche SQL umfasst inzwischen 86 Tabellen. / The original entities below are a logical core model; actual SQL now contains 86 tables.

## 1. Grundprinzip

Eine Person ist nicht identisch mit ihrem Benutzerkonto, ein Betreuungsfall ist nicht identisch mit einem Antrag, und ein behördliches Aktenzeichen ist keine interne Fall-ID. Änderungen sind eigenständige Ereignisse. Ihr Importzeitpunkt entscheidet nicht über ihre fachliche Gültigkeit.

Die folgenden Tabellen sind ein logisches Modell, keine SQL-Implementierung. Die Bezeichnungen sind Arbeitsnamen.

## 2. Entitäten und Beziehungen

```mermaid
erDiagram
    ORGANIZATIONS ||--o{ MEMBERSHIPS : has
    USERS ||--o{ MEMBERSHIPS : has
    ORGANIZATIONS ||--o{ CLIENTS : manages
    CLIENTS ||--o{ CASES : has
    CASES ||--o{ CASE_PERMISSIONS : grants
    MEMBERSHIPS ||--o{ CASE_PERMISSIONS : receives
    CASES ||--o{ CASE_REFERENCES : records
    CASES ||--o{ APPLICATIONS : contains
    APPLICATIONS ||--o{ CHANGES : receives
    APPLICATIONS ||--o{ APPLICATION_VERSIONS : has
    APPLICATIONS ||--o{ STATUS_EVENTS : has
    CASES ||--o{ DOCUMENTS : contains
    CASES ||--o{ MESSAGES : contains
    CASES ||--o{ AUDIT_LOG : tracks
    IMPORTS ||--o{ IMPORT_ITEMS : contains
    CHANGES o|--o{ IMPORT_ITEMS : referenced_by
```

| Entität | Identität und wesentliche Attribute | Zweck |
| --- | --- | --- |
| organizations | organization_id, Name | Trennung mehrerer Betreuungsbüros |
| users | user_id, Login-Kennung, Kontostatus | Technische Identität; Authentifizierung separat |
| memberships | membership_id, user_id, organization_id, Rolle | Organisationszugehörigkeit, kein automatisches Fallrecht |
| clients | client_id, organization_id, Stammdaten | Betreute Person, auch ohne Portalzugang |
| cases | case_id, organization_id, client_id, Bezeichnung, Fallstatus | Eindeutiger Vorgang |
| case_permissions | case_id, membership_id, Umfang, von/bis, Widerruf | Explizite fallbezogene Rechte für berechtigte Personen |
| case_references | reference_id, case_id, Behörde, Aktenzeichen, Gültigkeit | Behördliche Referenzen, historisch nachvollziehbar |
| applications | application_id, case_id, Antragsart, Bezugszeitraum, Schemaversion | Eigenständiger Antrag |
| changes | change_id, application_id, effective_from, recorded_at, predecessor_id, Prüfsumme, fachliche Änderungsdaten | Unveränderliches Änderungsereignis, gegebenenfalls mehrere Felder |
| application_versions | version_id, application_id, Revisionsnummer, Stand/Quellen, created_at | Reproduzierbare gespeicherte Sicht auf die Ereignisse |
| imports | import_id, organization_id, eingelesen_am, Quelle, Dateiprüfsumme | Importvorgang und Herkunft |
| import_items | import_item_id, import_id, change_id (optional), Ergebnis, Grund | Auch abgelehnte/noch nicht zuordenbare Inputs nachvollziehen |
| status_events | status_event_id, application_id, Status, Zeitpunkt, Quelle | Statushistorie, getrennt von Fachwerten |
| documents | document_id, case_id, application_id optional, Version, Storage-Referenz, Freigabe | Dokumente separat und geschützt speichern |
| messages | message_id, case_id, Sender, Zeitpunkt, Inhalt, Sichtbarkeit | Fallkommunikation |
| audit_log | audit_id, case_id, Akteur, Aktion, Zeit, Ergebnis | Zugriffs- und Änderungshistorie ohne unnötige sensible Inhalte |

Alle IDs sind interne stabile Kennungen, vorzugsweise UUIDs. Jede fallbezogene Verknüpfung muss dieselbe Organisation und denselben Fall bezeichnen. Ein Portalbenutzer erhält Fallzugriff nur über eine explizit geprüfte Zuordnung.

## 3. Darstellung der Zeit

| Attribut | Bedeutung |
| --- | --- |
| effective_from | Ab wann ist die Angabe fachlich gültig? Als Datum (ISO 8601) für tagesgenaue Änderungen. |
| recorded_at | Wann wurde das Ereignis serverseitig unveränderlich erfasst? UTC-Zeitstempel. |
| imported_at | Wann wurde die betreffende Datei bzw. Meldung eingelesen? UTC-Zeitstempel des Importvorgangs. |
| predecessor_id | Auf welches vorausgehende fachliche Ereignis stützt sich die Änderung? |
| version_id / revision | Welche rekonstruierbare Sicht wurde wann erzeugt? Revisionsnummer ist keine Gültigkeitsreihenfolge. |

Für jedes Feld wird der gültige Wert am Stichtag aus seiner fachlichen Historie bestimmt. Eine Änderung mehrerer Felder ist atomar; ein fehlender oder widersprüchlicher Vorgänger verhindert die teilweise Übernahme. Änderungen können künftig gültig sein: Sie dürfen gespeichert werden, werden aber erst zum Gültigkeitsdatum als aktuell angezeigt.

Gleiche Gültigkeitstage mit unterschiedlichen Werten desselben Feldes ohne geklärte Reihenfolge erzeugen einen Konflikt. Rückwirkende Korrekturen werden nicht durch Überschreiben umgesetzt, sondern durch ein explizit referenziertes Korrekturereignis. Regeln für Korrekturereignisse und unabhängige parallele Änderungen müssen vor deren Implementierung präzisiert werden; keine automatische Zusammenführung im ersten Datenmodell.

## 4. Importregeln (erste fachliche Spezifikation)

1. Authentifizierung und Berechtigung für Organisation, Fall und Aktion prüfen.
2. Format/Schemaversion, Pflichtfelder, Typen und Integritätsprüfung kontrollieren. Fehlende interne IDs in Altformaten verlangen manuelle, berechtigte Zuordnung; Namensgleichheit genügt nicht.
3. Fall-ID und Antrag eindeutig verbinden; bekannte widersprüchliche behördliche Referenzen nicht automatisch übernehmen.
4. Eine kanonische Repräsentation des fachlichen Ereignisses hashen. Transport-/Importzeit ist nicht Teil der stabilen Ereignisidentität. Prüfsumme erkennt ungewollte Inhaltsänderungen, ist ohne authentifizierte Quelle kein Authentizitätsnachweis.
5. Bereits vorhandene Ereignis-ID mit identischem Inhalt: Duplikat, keine zweite fachliche Änderung. Dieselbe ID mit anderem Inhalt: Konflikt.
6. Fehlender Vorgänger: Ereignis als wartend behandeln, ohne gültigen Stand zu ändern. Widerspruch zu einem bekannten Vorgänger oder konkurrierende Änderung ohne eindeutige Auflösung: Konflikt, kein Überschreiben.
7. Eindeutige zusammenhängende Ereigniskette nach Gültigkeitsdatum prüfen. Der erwartete Altwert muss zum fachlichen Vorgänger passen. Ein verspätet eingetroffener konsistenter Vorgänger kann ein wartendes Ereignis freigeben.
8. Alle betroffenen Daten, Versionssicht und Erfolgsprotokoll in einer Transaktion verarbeiten. Bei Fehler keine teilweise fachliche Änderung.
9. Gültigen Stand am vorgesehenen Stichtag aus der bestätigten Historie lesen, nicht aus der Reihenfolge der Imports.
10. Ergebnis eindeutig anzeigen: angenommen, Duplikat, wartend, Konflikt oder abgelehnt. Konflikt- und Importmetadaten getrennt vom gültigen fachlichen Zustand protokollieren.

## 5. Status und Dokumente

Bearbeitungsstatus des Antrags ist ein eigener Verlauf (z.B. Entwurf, bereit zur Prüfung, freigegeben, versandt, Rückfrage offen, abgeschlossen). Kein Versand wird behauptet, solange keine bestätigte Versandaktion vorliegt. Dokumentversionen werden mit der konkreten Antragsversion verknüpft. Betreute sehen ausschließlich ausdrücklich freigegebene Inhalte ihrer Fälle. Statusbezeichnungen und Sichtbarkeiten sind vor Implementierung fachlich abzustimmen.

## 6. Prüfszenario

Siehe [fiktive Testvektoren](../tests/fixtures/phase1_import_cases.json) und [Abnahmeszenarien](PHASE1_TESTFAELLE.md). Die Prüfung in Phase 1 ist eine Modellprüfung, keine Prüfung einer MySQL- oder Backend-Implementierung.

## 7. Offene Abnahmeentscheidungen

- Mehrere Büros und mehrere zugeordnete Betreuer je Fall sind als erweiterbare Struktur vorgesehen, nicht als sofort zwingende Oberfläche.
- Im ersten Inkrement wird eine eindeutige Vorgängerkette je Antrag vorausgesetzt. Änderungen aus Altdateien werden nicht automatisch anhand gleicher Werte verknüpft.
- Regeln für unabhängige parallele Feldänderungen und rückwirkende Korrekturen, Dokumentaufbewahrung, konkrete Rollen und Statussichtbarkeit mit dem fachlichen Auftraggeber klären.
- Historischer Abnahmepunkt: MySQL-Schema nach Prüfung erstellen; inzwischen Migrationen 001–014 vorhanden.

Adrians unveränderte genehmigte HTML-Grundfassung ist seit 26.12.2026 separat archiviert ([Freigabe](../baseline/sozialhilfe-assistent-2.0/README.md)); sie ist keine SQL-Komponente. Übriges Testpaket bleibt privat. [Fachliche Datenmodellplanung](../database/SOCIAL_ASSISTANCE.md).


## 8. English core model and current additions

The original design separates person, user account, organization membership, case, application, change event, version, import, status, document, message and audit record. See the ER diagram above. A case is not an application and an external reference is not an internal ID. Organization-scoped identities and explicit case permissions protect relations; membership alone grants no case access. Internal identifiers remain stable. The SQL definitions contain the definitive constraints.

Recording time, import time, effective date and revision are distinct. A confirmed application event has a stable event identity and a predecessor; identical replays are idempotent and conflicting replays are rejected. An absent predecessor remains pending; the future backend import workflow must manage retry and source validation. The confirmed application chain does not automatically merge independent changes or insert retroactive corrections. Reusable facts (010) instead carry business dates and may be recorded late without displacing more recent effective facts. A hash checks content consistency; neither identity nor authenticity is established by a hash alone.

Current domains: finance (003), contact/region/authority relations (004), configurable institution fields (005), court duties and module history (006), versioned form metadata and official form catalogs (007–009), reusable facts (010), extended profile and intake (011–012), privacy/disclosure review and checked transfers (013), and QR data references (014). See [full inventory](PROJEKTSTATUS.md) and [data dictionary](../database/DATA_DICTIONARY.md). A form reference or module switch does not establish legal or technical authority. Only approved, contextualized facts may be reused; recorded differences require a reason and review.

Status/document visibility, identity-to-account mapping, DB service privileges and complete UI/API authorization, context resolution, retention and corrections need remaining implementation and acceptance. The initial Phase-1 tests are historical model tests, not evidence of full production behavior. No real data are included; only Adrian's explicitly authorized unchanged HTML baseline is archived separately, not part of the SQL model.
