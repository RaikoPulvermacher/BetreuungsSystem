# Architektur und Datenmodell – Entwurf

## Zielarchitektur

```mermaid
flowchart TD
    B[Betreuerportal] --> F[HTML / CSS / JavaScript]
    K[Betreutenportal] --> F
    F --> A[Python / FastAPI]
    A --> R[Authentifizierung und Fallberechtigungen]
    R --> S[Antrags- und Versionslogik]
    S --> D[(MySQL)]
    S --> P[PDF und Dokumente]
```

Die bestehende Offline-Anwendung bleibt als Ausgangspunkt erhalten; die genaue Synchronisation lokaler und zentraler Daten wird gesondert spezifiziert. Diese Architektur ist ein Entwurf, noch keine funktionsfähige Implementierung.

## Datenmodell – geplante Entitäten

| Entität | Aufgabe |
| --- | --- |
| users | Benutzerkonten |
| roles | Rollen und Berechtigungen |
| clients | Betreute Personen |
| assignments | Fallbezogene Zugriffszuordnung |
| cases | Eindeutige unveränderliche Fall-ID, behördliches Aktenzeichen als separates Attribut |
| applications | Anträge je Fall |
| application_versions | Historische Versionen mit Gültigkeit und Herkunft |
| changes | Eindeutige Änderungs-ID, Inhalt und Importstatus |
| documents | Dokumentmetadaten und geschützte Ablage-Referenzen |
| messages | Fallbezogene Kommunikation |
| audit_log | Nachvollziehbare Änderungen und Zugriffe |

## Zeit und Konsistenz

Erfassungszeitpunkt, Importzeitpunkt und fachlicher Gültigkeitszeitpunkt werden getrennt gespeichert. Die fachliche Zeit kann auch rückwirkend sein. Der Importzeitpunkt bestimmt niemals allein den gültigen Datenstand.

- Neue Ereignisse historisch speichern statt Altstände zu überschreiben.
- Unveränderliche Fall-ID, Antrags-ID und Änderungs-ID prüfen.
- Identische Ereignisse idempotent behandeln; widersprüchliche Ereignisse ausdrücklich als Konflikte markieren.
- Gültigen Stand nach fachlicher Gültigkeit und dokumentierten Korrekturregeln ermitteln.
- Änderungen an mehreren Feldern atomar in Transaktionen speichern.
- Prüfsumme über eine fest definierte kanonische Darstellung zur Integritätsprüfung verwenden; Prüfsummen allein beweisen weder Reihenfolge noch Authentizität.
- Datenbankschlüssel, Fremdschlüssel und Eindeutigkeitsregeln sichern referenzielle Integrität. MySQL allein ersetzt keine fachlichen Validierungsregeln.

## Fiktives Beispiel

| Version | Fachlich gültig ab | Betrag |
| --- | --- | --- |
| 1 | September | 200 EUR |
| 2 | Oktober | 100 EUR |
| 3 | November | 200 EUR |

Ein verspäteter Import der Oktoberänderung bleibt historisch nachvollziehbar. Der gültige Stand ab November bleibt 200 EUR, sofern kein neuer fachlicher Korrekturvorgang vorliegt.

## Schutzbedarf

Serverseitige Zugriffskontrolle für jeden Fall und jede Aktion, gesicherte Kommunikation, Passwort-Hashing, sichere Dokumentablage, Datensicherung und Wiederherstellung sowie Test- und Produktionsumgebungen strikt trennen. Keine produktiven Daten im öffentlichen Repository.
