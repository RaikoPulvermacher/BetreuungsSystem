# Kontakt- und Behördenmodul / Contacts and authority module

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

**Status:** Phase 2, Schema-Erweiterung / Phase 2 schema extension. Keine Produktivdaten / No production data. Integrationstest separat / Separate integration test.

## Deutsch

Dieses Modul bildet die Kontaktdaten betreuter Personen und die regionalen Behördenzuständigkeiten ab. Alle 16 deutschen Bundesländer sind als Regionsstammdaten hinterlegt, mit deutschen und englischen Namen; die Regionenhierarchie kann um Landkreise, kreisfreie Städte und Gemeinden erweitert werden.

| Tabelle | Funktion |
|---|---|
| regions | Verwaltungsregionen und Hierarchie |
| client_contacts | Optionale Handynummern, Festnetznummern und E-Mail-Adressen; mehrere pro Person |
| client_addresses | Wohnanschrift und Region mit Gültigkeitszeitraum |
| authorities | Behördendirectory mit Typ, Anschrift, Telefon, E-Mail, Website, Quellen-URL und Prüfdatum |
| authority_regions | Gültigkeitsbezogenes regionales Zuständigkeitsverzeichnis |
| case_authorities | Ausdrücklich bestätigte fallbezogene Behördenzuordnung, optional mit Aktenzeichenreferenz |
| application_authorities | Konkrete Zuordnung einer Antragsart bzw. eines Antrags zu einer fallbezogenen Behörde |

```mermaid
flowchart TD
    C["Betreute Person / Client"] --> K["Kontaktwege / Contacts"]
    C --> W["Wohnsitzhistorie / Residences"]
    W --> R["Regionenhierarchie / Regions"]
    R --> V["Behördenverzeichnis / Authority directory"]
    C --> F["Fall / Case"]
    F --> Z["Bestätigte Zuständigkeit / Confirmed assignment"]
    V --> Z
    F --> A["Antrag / Application"]
    Z --> A
```

Der Wohnort ist lediglich ein Suchkriterium. Ein Umzug ändert nicht automatisch eine bestehende Behördenzuordnung. Eine zuständige Stelle wird je Vorgang ausdrücklich geprüft. Das Schema gestattet mehrere Behörden pro Fall und eine gesonderte Zuordnung je Antrag. Eine PLZ allein entscheidet nicht über die Zuständigkeit.

Keine realen lokalen Behördenanschriften wurden importiert; sie müssen später anhand nachvollziehbarer, aktueller offizieller Quellen aufgebaut und überprüft werden. Die deutsche und englische Bezeichnung beziehen sich auf Systemtexte und Regionen; Eigennamen von Behörden bleiben im Original. Telefonnummern/E-Mails sind optionale personenbezogene Kontaktdaten, keine Passwörter und keine automatische Freigabe zur Kontaktaufnahme. Das Backend muss Kontaktvalidierung, Zugriffsrechte, verifizierte Kontaktwege, zeitliche Konflikte, Mehrfachzuständigkeiten und Aktualität handhaben. Keine automatische Übermittlung an eine Behörde oder einen LLM-Dienst.

## English

The module supports client contact details and regional authority routing. All 16 German federal states are seeded with German/English names. The hierarchy can be extended with districts, independent cities and municipalities.

| Table | Function |
|---|---|
| regions | Administrative regions and hierarchy |
| client_contacts | Optional mobile phones, landlines and email addresses, multiple per client |
| client_addresses | Residential address and region with validity period |
| authorities | Authority type, address, phone, email, website, source URL and verification date |
| authority_regions | Time-bound regional directory of jurisdiction |
| case_authorities | Explicitly confirmed case-specific authority assignment, optional file reference |
| application_authorities | Application-specific target authority linked to a confirmed case assignment |

Residence is a search criterion, not automatic jurisdiction. Moving does not silently change an existing authority assignment. Each assignment is verified for its individual administrative matter. Multiple authorities per case and application-specific links are supported. Postal code alone does not establish jurisdiction.

No real local authority addresses have been imported; the directory must later be populated from traceable current official sources and verified. German and English names are used for system labels and regions; official authority names retain their original form. Phone/email details are optional personal contact data, not passwords or automatic permission to contact. Backend validation, authorization, verified contacts, overlapping periods, multiple jurisdictions and freshness remain to be implemented. No automatic transfer to authorities or LLM services.

## Migration / Tests

`database/migrations/004_contacts_regions_authorities.sql` nach / after 001–003; `tests/mysql/test_contacts_regions.py` mit / with fictional data only. / Nur fiktive Daten.

**Testergebnis / Test result:** [GitHub MySQL-Integration 51055970244](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51055970244) bestanden / passed. Migration 004, Kontakte, 16 Bundesländer, Zuordnung und Falltrennung erfolgreich geprüft / migration 004, contacts, 16 states, assignment and tenant isolation tested successfully.
