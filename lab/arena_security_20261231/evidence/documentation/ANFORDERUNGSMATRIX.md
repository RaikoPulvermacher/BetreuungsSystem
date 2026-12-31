# Anforderungsmatrix zum vollständigen Auftrag

Stand: 2026-12-31. Diese Matrix zeigt den tatsächlichen Stand des Pakets und des Laufs `RUN-02`. Sie behauptet keine vollständige Erledigung aller geforderten Prüfungen.

| Abschnitt | Anforderung | Nachweis und Status |
|---|---|---|
| 1–2 | Repository, Zielsetzung und dokumentarische Grundlage | Projekt-Snapshot und Dokumentation in `source/project/`; Anforderungsmatrix in `tests/SICHERHEITS_UND_BERECHTIGUNGSMATRIX.md`; teilweise abgedeckt |
| 3–5 | Internetrecherche, Quellenprotokoll und Lizenzhinweise | `sources/QUELLENREGISTER.md`; vorhandene Recherche, keine neue vollständige Recherche zu jedem Bereich in RUN-02 |
| 6–7 | Vorrang der Security und zentrale Autorisierung | Labor-Simulation und Tests; produktive Core-/API-Integration offen |
| 8–9 | Dongle-, Verlust-, Ersatz- und Rotationssimulation | Labor-Simulation bestanden; reale Hardware offen |
| 10 | Änderungsantragsverfahren | Labor-Simulation bestanden; produktive Antragstabelle/API offen |
| 11 | QR- und Gerätefreigaben | Labor- und Projekt-Tests; App-/Geräteabnahme offen |
| 12 | Rollen sowie Netzwerk-, Server- und Administrationsebenen | Matrix vorhanden; reale Netzwerk-/Serverabnahme offen |
| 13–14 | Gezielte Sicherheitsprovokation und Instanzzuordnung | SQL-Probe und Labor-Tests; nicht alle geforderten Provokationen ausgeführt |
| 13–14 | Alternative API-/SQL-Wege, KI, Transaktionsabbrüche und Deadlocks | nur teilweise; ausdrücklich offen |
| 15–16 | Büro und typische Geschäftsprozesse | Simulation mit 100 fiktiven Fällen; nicht alle Prozesse vollständig |
| 15–16 | Gerichtliche, finanzielle und behördliche Situationen, Verträge, Dokumente, Termine und Historie | nicht vollständig simuliert |
| 17 | Kontrollierte Belastung mit 10/100/1.000/10.000 Personen | vier synthetische SQL-Stufen bestanden; CPU-, Trigger-, Transaktions-, Datenbankgrößen-, Sperr- und Deadlock-Messungen fehlen |
| 18 | Ausfall, Neustart, Verbindungsabbruch, unterbrochene Transaktion und verschlüsselte Recovery | nur Klartext-Restore; Ausfalltests offen |
| 19 | Experimenteller Variantenvergleich | `implementation/VARIANTENVERGLEICH.md`; keine finale Architekturentscheidung |
| 20 | Entwicklungsprotokoll mit 20 Feldern | `documentation/ENTWICKLUNGSPROTOKOLL.md`; verworfene und unvollständige Versuche ebenfalls vermerkt |
| 21 | Eindeutige Kennungen RES/EXP/SEC/SIM/BUG/RISK/ARCH/TEST/FIX | EXP-, SEC-, RISK- und TEST-Kennungen verwendet; weitere Register müssen konsolidiert werden |
| 21 | Bestehende Repository-Kennungen beibehalten | Projekt-Kennungen bleiben im Snapshot und in der Dokumentation referenziert |
| 22 | Testhistorie mit allen geforderten Feldern | `tests/testhistorie.json` und `.csv`; 125 Einträge; nicht gemessene Einzeldauern sind `null` |
| 21–22 | Verworfene, fehlgeschlagene und unterbrochene Versuche | in `documentation/ENTWICKLUNGSPROTOKOLL.md`, `LOG_KORREKTUREN.md` und der Testhistorie dokumentiert |
| 23 | Kontrollierter kombinierter Testlauf | RUN-02: 53 PASS, 1 NOT_RUN; getrennte Datenbanken und sichtbare Logausgabe |
| 23 | Zeitlimits und blockierte Tests | Harness-Zeitlimits und frühere Ressourcenblockierungen dokumentiert; RUN-02 keine BLOCKED |
| 24 | Separate downloadbare Entwicklungsunterlagen | Paket und ZIP; Quellcode, SQL-Snapshot, Tests, Protokolle, Diagramme, Matrizen und Berichte enthalten |
| 24 | Vollständiger Simulationsquellcode und Reproduktion | Labor-Quellcode und Project-Snapshot enthalten; Anleitung in `REPRODUKTION.md` |
| 24 | Ablaufdiagramme, Matrizen und Leistungs-/Ressourcenmessungen | Diagramme und Matrizen enthalten; vollständige Ressourcenmessungen fehlen |
| 24 | Variantenvergleich, Architekturvorschläge, verworfene Ansätze, additive SQL-Vorschläge und Implementierungsreihenfolge | vorhanden beziehungsweise als offen gekennzeichnet; additive SQL-Implementierung noch nicht erfolgt |
| 24 | Zweisprachiger Abschlussbericht Deutsch/Englisch | `documentation/ABSCHLUSSBERICHT_DE.md` und `ABSCHLUSSBERICHT_EN.md` |
| 25 | Priorisierter Implementierungsplan | `implementation/IMPLEMENTIERUNGSPLAN.md` |
| 26 | Schutz des Repositorys und keine Produktivfreigabe | eingehalten; Hauptrepository clean, kein Push/Merge, keine realen personenbezogenen Daten |

## Verbindliche offene Punkte

Diese Matrix ist eine Statusübersicht, keine Behauptung, dass jede Anforderung abgeschlossen ist. Die vollständige Liste offener Nachweise steht in `documentation/LUECKEN_UND_OFFENE_NACHWEISE.md`.
