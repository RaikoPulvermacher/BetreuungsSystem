# PAP – Programmablaufplan für Antrags- und Änderungsdaten

Stand: 22.12.2026. Zielentwurf, nicht implementiert. Die Entscheidung über Details erfolgt in Phase 1 der [Roadmap](ROADMAP.md).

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

Der vollständige fachliche Entscheidungsbaum wird gemeinsam ausgearbeitet; dieser PAP setzt eine erste, überprüfbare Struktur.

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
