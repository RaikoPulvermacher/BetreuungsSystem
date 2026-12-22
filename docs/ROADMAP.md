# Roadmap – BetreuungsSystem

Stand: 22.12.2026 · Phase 0 abgeschlossen, Phase 1 zur Umsetzung freigegeben; Phase 2: MySQL-Integrationstest bestanden, Abnahme offen / Phase 1 approved for implementation; Phase 2 integration test passed, review pending.

Ziel: Die Entwicklung erfolgt schrittweise. Jede Phase besitzt einen überprüfbaren Abschluss. Erst danach wird die nächste Phase begonnen. Fehlgeschlagene Prüfungen führen zurück zur jeweiligen Implementierungsphase. Keine festen Termine, bevor Aufwand und Voraussetzungen geklärt sind.

## Entwicklungsablauf

```mermaid
flowchart TD
    Start([Projektstart]) --> P0["0 · Projektgrundlage und Lizenz – abgeschlossen"]
    P0 --> P1["1 · Fachliches Datenmodell und Datenfluss – freigegeben / approved"]
    P1 --> Q1{"Fall-ID, Antrags-ID, Gültigkeit und Versionen eindeutig?"}
    Q1 -- Nein --> P1
    Q1 -- Ja --> P2["2 · MySQL-Schema und Migrationen – Test bestanden / test passed"]
    P2 --> Q2{"Integrität, Historie und Importkonflikte getestet?"}
    Q2 -- Nein --> P2
    Q2 -- Ja --> P3["3 · Python/FastAPI-Backend"]
    P3 --> Q3{"API und Transaktionen getestet?"}
    Q3 -- Nein --> P3
    Q3 -- Ja --> P4["4 · Benutzerkonten und Fallberechtigungen"]
    P4 --> Q4{"Zugriffstrennung nachgewiesen?"}
    Q4 -- Nein --> P4
    Q4 -- Ja --> G{"Adrians Freigabe zur Übernahme vorhanden?"}
    G -- Nein --> W["Freigabe abwarten; unabhängige Entwicklung möglich"]
    W --> G
    G -- Ja --> P5["5 · Vorhandenes HTML modularisieren"]
    P5 --> P6["6 · VÄM/WBA-Import und PDF integrieren"]
    P6 --> Q6{"Regressionstests B-001 bis B-003 bestanden?"}
    Q6 -- Nein --> P6
    Q6 -- Ja --> P7["7 · Betreutenportal und Statusverfolgung"]
    P7 --> P8["8 · Browser-, Sicherheits- und Wiederherstellungstests"]
    P8 --> Q8{"Abnahmekriterien erfüllt?"}
    Q8 -- Nein --> Fix["Fehler beheben und betroffene Phase erneut testen"]
    Fix --> P8
    Q8 -- Ja --> P9["9 · Freigabe und Pilotbetrieb entscheiden"]
    P9 --> End([Pilotbetrieb nach Freigabe])
    classDef done fill:#d1fae5,stroke:#15803d,color:#14532d
    classDef next fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    class P0 done
    class P1 next
```

## Fortschrittsübersicht

- [x] 0 – Repository, Lizenz, Analyse und Projektplanung
- [x] 1 – Fachliches Datenmodell und Datenfluss / Data model and flow
- [ ] 2 – MySQL-Schema und Migrationen
- [ ] 3 – Python/FastAPI-Backend
- [ ] 4 – Authentifizierung und Rollenmodell
- [ ] 5 – HTML-Modularisierung nach Freigabe
- [ ] 6 – Import und PDF-Integration
- [ ] 7 – Betreutenportal
- [ ] 8 – System-, Sicherheits- und Wiederherstellungstests
- [ ] 9 – Freigabe und Pilotbetrieb

## Phase 2 – in Prüfung / Under review

[Datenmodell](DATENMODELL.md) und [Modellprüfung](PHASE1_TESTFAELLE.md) liegen zur gemeinsamen Abnahme vor. Die Umsetzung wurde freigegeben. Die [Datenbankdokumentation / database documentation](../database/README.md) liegt vor; der [MySQL-Integrationstest](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51052677906) wurde bestanden. Fachliche Abnahme offen. / Integration test passed; review pending.

### Aufgaben

1. Entitäten und Beziehungen definieren: Benutzer, Betreute, Fälle, Anträge, Änderungsereignisse, Dokumente, Status.
2. Fallidentität von behördlichen Aktenzeichen trennen.
3. Erfassungs-, Import- und Gültigkeitszeitpunkt getrennt modellieren.
4. Historische Datenstände, Duplikate, Rückdatierungen und Konflikte definieren.
5. Beispieldatensätze mit fiktiven Daten durchspielen.
6. Datenmodell gemeinsam überprüfen und anschließend in Phase 2 umsetzen.

Der eigentliche [Programmablaufplan für die Datenverarbeitung](PAP.md) konkretisiert die gewünschte Laufzeitlogik. Details der Abnahmekriterien stehen im [Entwicklungsplan](ENTWICKLUNGSPLAN.md).
