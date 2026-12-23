# PAP – Programmablaufplan / Program flowcharts

Stand / Snapshot: 22.12.2026. Die Abläufe zeigen den Zielzustand der Gesamtanwendung; SQL-Teilabläufe sind bis 014 implementiert, API/UI noch offen. / The diagrams describe target application flows; SQL subflows are implemented through 014, API/UI remain pending. [Status](PROJEKTSTATUS.md) · [Roadmap](ROADMAP.md).

## Hauptablauf

```mermaid
flowchart TD
    Start([Start]) --> Login[/Benutzer anmelden/]
    Login --> Auth{"Authentifizierung gültig?"}
    Auth -- Nein --> Denied["Kein Zugriff; sichere Fehlermeldung"]
    Denied --> End([Ende])
    Auth -- Ja --> Case[/Fall und Aktion auswählen/]
    Case --> Rights{"Berechtigung für Fall und Aktion?"}
    Rights -- Nein --> Denied
    Rights -- Ja --> Action{"Aktion?"}
    Action -- Anzeigen --> Read["Gültigen Datenstand und Status lesen"]
    Read --> View[/Daten anzeigen/]
    View --> Case
    Action -- Neuantrag oder Änderung --> Input[/Fachdaten mit Gültigkeitsdatum erfassen/]
    Action -- Import --> Import[/Datei lokal oder geschützt einlesen/]
    Import --> Format{"Format und Integrität gültig?"}
    Format -- Nein --> Reject["Ohne Änderung ablehnen"]
    Format -- Ja --> Input
    Input --> Valid{"Fall-ID, Antrags-ID und Fachdaten gültig?"}
    Valid -- Nein --> Reject
    Valid -- Ja --> Tx["Transaktion starten; betroffenen Vorgang sperren"]
    Tx --> Compare{"Ereignis-ID und Versionskonflikte prüfen"}
    Compare -- Identisches Duplikat --> Roll["Transaktion ohne Änderung beenden"]
    Compare -- Konflikt --> Roll2["Rollback; Konflikt zur Klärung anzeigen"]
    Compare -- Neu und konsistent --> Hist["Ereignis mit Gültigkeits- und Importzeit speichern"]
    Hist --> Calc["Gültigen Datenstand nach fachlichen Regeln neu bestimmen"]
    Calc --> Audit["Änderung protokollieren"]
    Audit --> Commit{"Transaktion erfolgreich?"}
    Commit -- Nein --> Roll2
    Commit -- Ja --> OK[/Aktuellen Status und Historie anzeigen/]
    OK --> PDF{"PDF benötigt?"}
    PDF -- Ja --> Preview["PDF aus freigegebenem Datenstand erzeugen und prüfen"]
    Preview --> Download[/PDF bereitstellen/]
    Download --> Case
    PDF -- Nein --> Case
    Reject --> Case
    Roll --> Case
    Roll2 --> Case
    Action -- Abmelden --> End
```

## Verbindliche Prüfpunkte für den Entwurf

- Fall-ID und Zugriffskontrolle vor jeder Lese- und Schreiboperation prüfen.
- Prüfsumme dient Integritätsprüfung, nicht Identifikation oder chronologischer Sortierung. Ein geeigneter Herkunfts- bzw. Authentizitätsnachweis ist separat zu definieren.
- Ältere konsistente Ereignisse dürfen die Historie ergänzen, aber nicht kraft ihres Importzeitpunkts den neuesten gültigen Zustand überschreiben.
- Bei widersprüchlichen Fachinformationen keinen Zustand stillschweigend ändern.
- Fehlerhafte oder nicht autorisierte Vorgänge dürfen keine fachlichen Daten verändern.
- Externe Suche darf keine personenbezogenen Daten aus Formularen übertragen.
- Nur fiktive Daten für Entwicklung und Tests.

## Beispiel: verspäteter Import

```mermaid
flowchart TD
    S([Aktuell ab November: 200 EUR]) --> I[/Oktoberänderung erneut importieren: 100 EUR/]
    I --> D{"Schon gespeichert?"}
    D -- Ja --> U["Keine zweite Speicherung"]
    D -- Nein --> C{"Fachlich konsistent?"}
    C -- Ja --> H["Historie ergänzen"]
    C -- Nein --> K["Konflikt anzeigen, nicht übernehmen"]
    U --> E([Gültiger Novemberstand bleibt 200 EUR])
    H --> E
    K --> E
```

Der Beispielablauf beschreibt den Zielzustand. Die bestätigte Antragskette erlaubt keine automatische rückwirkende Einfügung; wiederverwendbare Fakten haben eine separate fachlich datierte Historie. / This example describes the intended outcome. The confirmed application chain does not auto-insert retroactive events; reusable facts have independent effective-date history.

## F6 – Konfigurierbare Formulare / Configurable forms (Zielentwurf / Target design)

```mermaid
flowchart TD
  A([Anmeldung / Sign-in]) --> B{Fallrecht / Case permission?}
  B -- Nein / No --> X[Kein Zugriff / Deny]
  B -- Ja / Yes --> C[Institution und Zuordnung / Institution and assignment]
  C --> D[Versionierte Felddefinitionen laden / Load versioned metadata]
  D --> E[Formular generieren / Render form]
  E --> F{Eingaben und Rechte gültig / Valid inputs and grants?}
  F -- Nein / No --> E
  F -- Ja / Yes --> G[Transaktion und Versionsprüfung / Transaction and revision check]
  G --> H{Erfolgreich / Success?}
  H -- Nein / No --> I[Rollback und Konflikt / Rollback and conflict]
  H -- Ja / Yes --> J[Neuen Wert und Audit speichern / Append value and audit]
```

[Metadaten und Erweiterungspunkte / Metadata and extension points](../database/INSTITUTIONS.md). Datenbankbasis implementiert; Ausführung im Backend und UI ausstehend. / Database base implemented; backend and UI runtime pending.

## F7 – Individuelle Modulfreigabe / Individual module activation (Zielentwurf / Target design)

```mermaid
flowchart TD
  A([Betreuer anmelden / Guardian sign-in]) --> B{Fallrecht zur Konfiguration / Configure grant?}
  B -- Nein / No --> X[Kein Zugriff / Deny]
  B -- Ja / Yes --> C[Person und Fall / Client and case]
  C --> D[Modulkatalog und Verlauf / Catalog and history]
  D --> E[Schalter Büro und Portal / Office and portal toggles]
  E --> F{Zulässig und Version aktuell / Eligible and revision valid?}
  F -- Nein / No --> X
  F -- Ja / Yes --> G[Neue Revision und Audit / Append revision and audit]
  G --> H{Aufruf durch Portal / Portal request?}
  H -- Ja / Yes --> I{Modul aktiv UND separate Rechte / Active AND separate grants?}
  I -- Nein / No --> X
  I -- Ja / Yes --> J[Autorisierte Funktion / Authorized function]
  H -- Nein / No --> K[Bürorechte prüfen / Check office grants]
```

Gerichtlicher Beschluss und Unterstützungsvereinbarung getrennt erfassen; Modulschalter ändert keines von beiden. / Record court decisions and practical support separately; module toggles change neither.

## F8 – Amtliche PDF-Formulare / Official PDF workflow (Zielentwurf / Target design)

```mermaid
flowchart TD
  A[Fall und Antrag / Case and application] --> B{Fallrechte und Module / Case rights and modules?}
  B -- Nein / No --> X[Kein Zugriff / Deny]
  B -- Ja / Yes --> C[Zuständige aktuelle geprüfte Vorlage / Applicable approved template]
  C --> D[Erlaubte Werte laden / Load authorized values]
  D --> E[Angaben ergänzen / Complete inputs]
  E --> F{Pflichtfelder und Format gültig / Required fields and format valid?}
  F -- Nein / No --> E
  F -- Ja / Yes --> G[Revision speichern / Store revision]
  G --> H[PDF-Kopie rendern / Render PDF copy]
  H --> I{Visuelle Prüfung / Visual review?}
  I -- Nein / No --> E
  I -- Ja / Yes --> J[Dokument bereitstellen / Release document]
```

Keine Veränderung der Originalvorlage; keine automatische Unterschrift oder Übermittlung. / Preserve original template; no automatic signature or submission.

## F10 – Werte wiederverwenden / Reuse confirmed data (Zielentwurf / Target design)

```mermaid
flowchart TD
  A[Fall und Antrag / Case and application] --> B[Semantische Feldkennung / Semantic field key]
  B --> C{Passende Person, Rechte, Zeitraum, Institution / Matching context and rights?}
  C -- Nein / No --> D[Wert neu erfassen / Capture value]
  C -- Ja / Yes --> E[Letzten gültigen bestätigten Wert laden / Load latest effective fact]
  E --> F{Gültig und überprüft / Current and reviewed?}
  F -- Nein / No --> D
  F -- Ja / Yes --> G[Wert vorschlagen / Propose value]
  D --> H[Bei Freigabe neue Faktenrevision / Confirm new fact revision]
  H --> G
  G --> I[Neue Formularversion speichern / Save independent form revision]
  I --> J[Alte Anträge bleiben unverändert / Historical forms unchanged]
```

[Details / Details](../database/REUSABLE_FACTS.md).


## F12 – Geprüfte Datenübernahme / Checked field transfer

SQL-Teil implementiert (Migration 013); vollständiger Resolver und UI offen. / SQL subflow implemented; complete resolver and UI pending.

```mermaid
flowchart TD
  A[Fall, Formular und Quellfakt / Case, form and source fact] --> B{Rechte, Mapping und Kontext geprüft? / Authorization, mapping and context checked?}
  B -- Nein / No --> X[Ablehnen oder manuell prüfen / Deny or review manually]
  B -- Ja / Yes --> C{Zielwert gleich oder leer? / Target equal or empty?}
  C -- Ja / Yes --> D[Geprüfte Übernahme / Checked transfer]
  C -- Nein / No --> E[Abweichung protokollieren / Record conflict]
  E --> F{Entscheidung und Pflichtbegründung / Decision and required rationale?}
  F -- Nein / No --> Y[Ausgabe bleibt gesperrt / Output stays blocked]
  F -- Ja / Yes --> G[Entscheidung protokollieren / Record decision]
  D --> H[Revision und Übernahmeprotokoll / Revision and transfer log]
  G --> H
  H --> I[Weitere Pflichtfeld-, Ausgabe- und Freigabeprüfung / Further validation and release review]
```

[Details](../database/PRIVACY_TRANSFER_CONSISTENCY.md). Keine generische automatische Übernahme kontextgebundener Policen-, Konto- oder sonstiger Fachdaten ohne geprüfte Zuordnung. / No generic automatic reuse of contextual data without validated mapping.

## F13 – QR-Datenreferenzen / QR data references (014)

```mermaid
flowchart TD
  A[Autorisierte Freigabe / Authorized release] --> B[Typisiertes aktuelles oder festes Ziel / Typed current or pinned target]
  B --> C[Zufallsreferenz erzeugen, Hash speichern / Issue random reference, store hash]
  C --> D[Empfänger öffnet / Recipient opens]
  D --> E{Identität, Rechte, Ablauf, Widerruf, Nutzung gültig? / Identity, grants, expiry, revocation, use valid?}
  E -- Nein / No --> X[Ablehnen / Deny]
  E -- Ja / Yes --> F[Einlösung transaktional protokollieren / Log redemption transactionally]
  F --> G[Geplante autorisierte Ausgabe / Planned authorized display]
```

Datenbankroutinen implementiert; QR-Darstellung, API und tatsächliche Ausgabe ausstehend. / DB routines implemented; QR rendering, API and actual disclosure pending. [Details](../database/QR_REFERENCE_ADDRESSES.md).

## F14 – QR-Anmeldung / QR sign-in (planned)

```mermaid
flowchart TD
  A[Browser startet Anmeldung / Browser begins sign-in] --> B[WebAuthn Challenge und Plattform-QR / Challenge and platform QR]
  B --> C[Registriertes Gerät: lokale Verifikation / Enrolled device: local verification]
  C --> D{Server prüft Assertion und Konto / Server verifies assertion and account?}
  D -- Nein / No --> X[Ablehnen / Deny]
  D -- Ja / Yes --> E[Zeitlich begrenzte Sitzung / Bounded session]
  E --> F[Fall- und Aktionsrechte je Anfrage / Case and action rights per request]
```

QR-Login ist nicht QR-Datenfreigabe. / QR sign-in is not QR data sharing.

## F15 – Änderungsantrag / Client amendment request (planned)

```mermaid
flowchart TD
  A[Autorisierte Person meldet Änderung / Authorized client proposes change] --> B[Vorschlag mit Bezugsrevision speichern / Save proposal with base revision]
  B --> C[Büro informieren / Notify office]
  C --> D{Prüfung und Entscheidung binnen 7 Tagen? / Review and decision within 7 days?}
  D -- Offen / Pending --> X[Ablaufregel noch offen; keine automatische Übernahme / Expiry TBD; no automatic approval]
  D -- Abgelehnt / Rejected --> Y[Begründung protokollieren / Log rationale]
  D -- Genehmigt / Approved --> E[Konflikt und aktuelle Revision prüfen / Check conflict and current revision]
  E --> F{Konsistent / Consistent?}
  F -- Nein / No --> C
  F -- Ja / Yes --> G[Neue bestätigte Revision und Audit / New confirmed revision and audit]
```

English summary of the original flow: authenticate, authorize each requested case/action, validate input, check event identity and predecessor, perform atomic write, handle duplicates and conflicts without changing confirmed data, render only reviewed PDFs. External search must not include personal data. Only fictional test data are used. F6–F10 and the additional flows distinguish SQL implementation from pending application behavior.


## PAP – Entwicklung je Erweiterung / Development flow for each extension

```mermaid
flowchart TD
  A[Anforderung und Ziel / Requirement and goal] --> B[Bestehende Tabellen und Rechte prüfen / Review existing schema and grants]
  B --> C{Schemaerweiterung nötig? / Schema change needed?}
  C -- Ja / Yes --> D[Versionierte SQL-Migration und fiktive Tests / SQL migration and fictional tests]
  C -- Nein / No --> E[Bestehende Datenbasis nutzen / Reuse current schema]
  D --> F{Tests und fachliche Prüfung bestanden? / Tests and domain review passed?}
  E --> F
  F -- Nein / No --> K[Fehlschlag, Ursache und Belege dokumentieren / Record failure, cause and evidence]
  K --> L[Korrektur versionieren / Version the fix]
  L --> B
  F -- Ja / Yes --> G[Status, Datenwörterbuch und Roadmap aktualisieren / Update status, dictionary and roadmap]
  G --> H[Abnahme des Arbeitspakets / Package acceptance]
  H --> I[Nach Abhängigkeit API und Oberfläche entwickeln / Build API and UI by dependency]
  I --> J[System- und Sicherheitsprüfung / System and security testing]
```

Dieser Entwicklungs-PAP ist von Laufzeit-PAPs getrennt. Die Matrix [ANFORDERUNGEN.md](ANFORDERUNGEN.md) und die [Roadmap](ROADMAP.md) weisen jede Anforderung einem nachprüfbaren Stand und den nächsten Arbeitspaketen zu. / This development flow is separate from application runtime flows. The matrix and roadmap tie requirements to evidence and next work packages.

Fehlgeschlagene oder übersprungene Prüfungen sind keine Abnahme. Der Fehlschlag, die Ursache, der Korrektur-Commit und der Nachtest werden in der [Testhistorie](TESTHISTORIE.md) erfasst. / Failed or skipped checks are not acceptance. Record the failure, cause, fix commit and retest in the [test history](TESTHISTORIE.md).

## DB-05 – Sprachauflösung / Locale resolution (015)

```mermaid
flowchart TD
  A[Benutzersprache / User locale] --> B[Technischer Schlüssel / Machine key]
  B --> C{Übersetzung vorhanden? / Translation available?}
  C -- Ja / Yes --> D[Übersetzter Systembegriff / Translated label]
  C -- Nein / No --> E[Deutscher Standardbegriff / German fallback]
  D --> F[Unveränderte Fallidentität / Same case identity]
  E --> F
```

[Details / Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).