# Institutionen und Erweiterungspunkte / Institutions and extension points

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

## Deutsch

Migration 005 ersetzt die feste Behördenart durch den konfigurierbaren Typenkatalog `institution_types`. Bestehende IDs und Zuordnungen bleiben bestehen. Die 28 Startkategorien umfassen Ämter, Gerichte, Krankenkassen, Pflegekassen, Rentenversicherung, medizinische Einrichtungen, Banken, Vermieter, Versicherungen und Beratungsstellen. Neue Kategorien werden als Datensätze ergänzt, nicht als SQL-ENUM. Die fünf alten Typen bleiben gültig; `institution_types` ist ab Migration 005 die führende Übersetzungsquelle für Institutionentypen.

**Erweiterungsmodell:** `institution_field_definitions` beschreibt zweisprachige Felder mit Typ, Geltungsbereich (Fall oder Antrag), Hilfetext, Reihenfolge, Versionsnummer, Pflicht- und Sensitivitätsmerkmal. `institution_field_options` enthält die Auswahlwerte. `institution_field_values` speichert typisierte, versionierte Werte. Fremdschlüssel binden die Werte an eine konkrete Organisation, einen Fall, eine bestätigte Institutionenzuordnung und bei Antragsfeldern an die konkrete Antragszuordnung. Historische Werte können nicht unmittelbar überschrieben oder gelöscht werden.

Unterstützte Feldarten: Text, Ganzzahl, Datum, Ja/Nein und Auswahlliste. Beispiel: Ein berechtigter Konfigurationsverwalter ergänzt eine neue Institutionenart und dazu ein Feld mit deutschen und englischen Bezeichnungen; nach Implementierung des generischen Formular-Renderers kann die Oberfläche dieses Feld aus der API-Metadatenbeschreibung anzeigen, ohne Änderung am Programmcode. Die eigentliche Pflegeoberfläche existiert noch nicht. Keine frei ausführbaren Skripte oder SQL-Ausdrücke in Konfigurationsdaten.

### Ablauf und Erweiterungspunkte
1. Autorisierte Administration legt Institutionentyp und versionierte Felddefinitionen an.
2. API liefert aktive Typen und zulässige Felder (keine personenbezogenen Feldwerte in Metadaten).
3. Web/App erzeugt geeignete Eingabeelemente nach Feldtyp und Sprache.
4. Backend prüft Identität, Fallrechte, Zuordnung, Feldtyp, Pflichtfelder, erlaubte Auswahlwerte und aktive Version.
5. Schreiboperation transaktional versionieren und protokollieren; historisches Lesen anhand der gespeicherten Definitionsrevision.
6. Ergänzungen über Konfiguration; neue Feldarten, fachliche Entscheidungsregeln oder externe Schnittstellen über klar abgegrenzte Module.

Geplante Erweiterungspunkte für Phase 3/7: generischer Formular-Renderer, kontrollierter Konfigurationsdienst mit Freigabe und Audit, Registry für Berechtigungs-geprüfte Module, Adapter für Institutionenkommunikation (manuell, sichere Nachricht, offizielle API, falls vorhanden), Ereignisschnittstelle für Benachrichtigungen, Export und App. Neue Module dürfen erst nach Sicherheitsprüfung aktiviert werden. Kein genereller Zugriff auf fremde Behörden- oder Krankenkassensysteme durch diese Migration.

### Grenzen und Sicherheitsanforderungen

Die Migration legt nur die Datenbankbasis und die Typ-/Zuordnungsprüfung an; Pflichtfeldprüfung, Versionserhöhung bei konkurrierendem Schreiben, Aktivierung/Deaktivierung, Konfigurationsrechte, Audit, Datenfreigabe, Lösch-/Aufbewahrungskonzept und verschlüsselte Übertragung bleiben Backend-/Betriebsaufgaben. Alte Definitionen/Optionen nicht semantisch verändern; bei Änderungen neue Revision anlegen, alte deaktivieren. Metadaten-Flags sind keine Zugriffsrechte. Keine öffentlichen Anmeldungen, keine direkte DB-Verbindung aus Browser/App, keine echten Testdaten.

## English

Migration 005 replaces the fixed authority category with a configurable institution type catalog. Existing IDs and mappings remain valid. The 28 initial categories cover public offices, courts, health and care insurers, pension insurance, medical providers, banks, housing providers, insurance and counseling. Add categories as records instead of editing an SQL ENUM. The original five types remain valid; `institution_types` is the authoritative translation source.

Field definitions specify bilingual labels/help, scope (case or application), data type, display order, revision, required and sensitivity flags. Options list valid choices. Typed versioned field values reference the organization, case, explicit institution assignment and, where applicable, the application assignment. Direct updates and deletes of historical values are rejected.

Supported kinds: text, integer, date, boolean, choice. After implementation of the generic form renderer, authorized configuration changes can add a category or field without application code changes. No configuration UI exists yet. Configuration must not contain executable scripts or SQL.

### Flow and extension points
1. Authorized administrator configures types and versioned definitions.
2. API serves active types and allowed fields; metadata contains no personal field values.
3. Web/app renders localized inputs based on field kinds.
4. Backend validates identity, case grants, assignments, types, required fields, options and active definition revision.
5. Transactionally append and audit writes; historical reads reference the stored definition revision.
6. Add supported fields by configuration; add new kinds, business rules and external interfaces through isolated modules.

Planned Phase 3/7 seams: generic renderer, controlled audited configuration service, permission-checked module registry, institution communication adapters (manual, secure messages, official API if available), event interface for alerts, export and apps. Security review before module activation. No direct access to external institutions' systems is provided by this migration.

### Limitations and security

Database base and type/assignment checks only. Required-field validation, concurrent revision allocation, activation control, configuration authorization, audit, data release, retention/deletion policy and transport security remain backend/operations tasks. Preserve old definitions/options; create a new revision for semantic changes and deactivate old ones. Metadata flags are not permissions. No public registration, direct browser/app database connection or real test data.
