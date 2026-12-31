# BetreuungsSystem – Entwicklungsunterlagen 2026-12-31

Dieses Paket ist eine separate, downloadbare Sammlung für die unabhängige Gegenprüfung. Es enthält keine Produktivfreigabe und keine reale Hardwareabnahme.

## Schnellstart

1. `documentation/ABSCHLUSSBERICHT_DE.md` und `documentation/ABSCHLUSSBERICHT_EN.md` lesen.
2. `documentation/LUECKEN_UND_OFFENE_NACHWEISE.md` prüfen: nicht ausgeführte Tests sind ausdrücklich offen.
3. `tests/testhistorie.csv` oder `tests/testhistorie.json` für die einzelne Testhistorie verwenden.
4. `implementation/IMPLEMENTIERUNGSPLAN.md` für die additive Weiterentwicklung nutzen.
5. `REPRODUKTION.md` für Commands, Umgebung und Limits.

## Ordner

- `source/lab/`: vollständige Labor-Simulation, Tests und Skripte.
- `source/project/`: Projekt-Snapshot mit Migrationen, Tests und Dokumentation; keine Änderung am Hauptrepository.
- `results/run_01/`: archivierter vorheriger Ergebnisstand.
- `results/run_02/`: neuer, direkt protokollierter Lauf.
- `documentation/`: Entwicklungsprotokoll, Berichte, Lückenliste und bisherige Dokumentation.
- `tests/`: Testhistorie, Laufmanifest, Sicherheits-/Berechtigungsmatrizen.
- `diagrams/`: Ablaufdiagramme und SVGs.
- `implementation/`: Variantenvergleich und priorisierter Implementierungsplan.
- `sources/`: Quellenregister.

## Wichtige Einschränkungen

Nur fiktive Daten und isolierte Testumgebungen. Kein Push, kein Merge, keine Veränderung historischer Migrationen, keine produktiven Zugangsdaten, keine Veröffentlichung privater Schlüssel/Passwörter. Deep-Preflight, externe Legal-Snapshots und reale Hardware-/Serverabnahmen sind nicht durchgeführt.

Die rohen JSON/JSONL-Dateien sind die Primärquelle für Messwerte. Keine fehlenden Messwerte wurden geschätzt.
