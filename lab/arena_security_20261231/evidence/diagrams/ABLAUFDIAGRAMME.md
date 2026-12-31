# Ablaufdiagramme

Die Diagramme beschreiben ausschließlich die experimentellen Simulationen. Sie sind keine Produktivarchitekturfreigabe.

## 1. Zentrale Sicherheitskette

```text
Authentifizierte Person
        |
        v
Konto -> registriertes Gerät -> gültige Sitzung
        |
        v
Rolle -> Organisation -> Betreuungsfall -> Modul
        |
        v
konkrete Operation -> zentrale Autorisierung
        |
        +-- lesen: aktuelle Rechte prüfen
        +-- schreiben: zusaetzlich operationsgebundene Hardware-Freigabe
        |
        v
Audit ohne Geheimnisse; Widerruf applies to existing sessions
```

## 2. Hardware-Schreibfreigabe

```text
Betreuer + gueltige Sitzung
        |
        v
Antrag/direkte Eingabe +Basisrevision +Fall +Objekt +Operation
        |
        v
Zentrale Rechte- und Revisionspruefung
        |
        v
Haupt-/Ersatz-Dongle: Signatur über Freigabe-Ticket
        |
        v
Prüfung: Identität, Rechte, Operation, Fall, Revision, Gültigkeit, Einmalnutzung
        |
        +-- ungültig: ablehnen, kein Schreiben
        +-- gültig: neue Datenrevision + Audit
```

## 3. Änderungsantrag

```text
Betreute Person -> Änderungsantrag (getrennt von Stammdaten)
        |
        v
Basisrevision + Vorschlag + Grund
        |
        v
Betreuer: prüfen / Rückfrage / genehmigen / verweigern
        |
        v
Genehmigung allein erzeugt KEINE verbindliche Änderung
        |
        v
Betreuer-Dongle bestätigt konkrete Schreiboperation
        |
        v
erneute Rechte-/Revisionsprüfung -> neue Revision -> Audit
```

Frist: sieben Tage. Überschreitung führt weder zur Auto-Genehmigung noch zur Löschung.

## 4. QR-Datenfreigabe und separates Login

```text
 registriertes Gerät/Konto
        |
        v
Büro prüft konkreten Datenausschnitt, Zweck, Empfänger, Fall
        |
        v
opake QR-Referenz, max. 60 Minuten, einmalige Einlösung
        |
        v
Geräte-Nachweis + aktuelle Rechte + Consent
        |
        +-- fremder Empfänger/weitergeleitet/abgelaufen/replay -> ablehnen
        +-- gültig -> minimaler Datenabruf + Audit

Separater QR-Login:
Challenge + Gerät + Identität -> Sitzung; ersetzt niemals Hardware-Schreibfreigabe.
```

## 5. Schlüsselverlust und Rotation

```text
Verlust Haupt-Dongle gemeldet
        |
        v
Haupt-Schlüssel sperren; betroffene Sitzungen/Freigaben ungültig
        |
        v
separat registrierter Ersatz-Dongle + Ersatz-PIN + dokumentierter Grund
        |
        v
kontrollierte Recovery -> neuer Haupt- und Ersatzschlüssel + neues Ersatzpasswort
        |
        v
alte Schlüsselidentitäten und alte Recovery-Sitzungen endgültig widerrufen
        |
        v
negative Tests mit alten Schlüsseln; Audit ohne Secrets
```

Verlust beider Schlüssel: kein Passwort-allein-Notzugang; kontrollierte Recovery nur nach separatem Prüfverfahren.

## 6. SQL-Ebenen und Admin-Grenze

```text
Anwendung -> eingeschränkter Dienstaccount -> stored procedure
                                             |
                                             +-- p_actor nicht automatisch sitzungsgebunden (Befund)
Trigger: audit_log UPDATE/DELETE -> blockiert ( Migration 027 )
Root-Administrator -> TRUNCATE -> row-trigger umgangen (isolierter Befund)
```

## 7. Testisolation

```text
PR #2 + PR #3 + Core
        |
        v
/tmp/bs-review-combined (Snapshot, keine Repository-Änderung)
        |
        v
frische Wegwerf-MySQL-Datenbanken
        |
        +-- Migrationen 001–027
        +-- Projekt- und Labor-Tests
        +-- negative Security-Proben
        |
        v
JSON/JSONL-Logs -> Drop der Testdatenbanken -> MySQL beenden
```

Die SVG-Dateien `zentrale_sicherheitskette.svg` und `hardware_schreibfreigabe.svg` enthalten dieselben Kernabläufe als eigenständig darstellbare Grafiken.
