# Protokoll- und Laufkorrekturen

## Alte und neue Logs

Beim ersten RUN-02-Durchgang wurden beim Kopieren versehentlich ältere `results/*.log`-Dateien über einige `run_02/*`-Logs geschrieben. Die JSON-Ergebnisse waren separat und wurden nicht als neue Logs verwendet. Für die endgültige Dokumentation wurden die Simulationen erneut direkt mit eigenem Stdout-Log ausgeführt:

- `run_02/unit.log`
- `run_02/office.log`
- `run_02/load_10.log`, `load_100.log`, `load_1000.log`, `load_10000.log`
- `run_02/recovery.log`
- `run_02/sql_security.log`
- `run_02/project_regressions.log` und `project_stdout.log`
- `run_02/remaining_stdout.log`

Die veralteten Kopien bleiben nur als Dokumentationsfehler im Arbeitsverzeichnis `results_archive_run_01` bzw. in zusätzlichen RUN-02-Artefakten nachvollziehbar; für Messwerte sind die JSON-Dateien und die oben genannten direkten Logs maßgeblich.

## Recovery-Messung

Ein früher kopierter Logauszug zeigte alte Werte. Der direkte erneute Lauf erzeugte eine neue Messung (`duration_seconds` im jeweiligen JSON). Es wurden keine Werte geschätzt; die finale RUN-02-JSON ist maßgeblich.

## Unit-Testdauer

`unittest -v` gibt nur die Gesamtdauer aus. In `tests/testhistorie.json` ist `duration_seconds` für einzelne Unit-Tests `null` mit dem Hinweis `not measured individually`; die Gesamtdauer steht im Log.

## Harness-Zählung

Der kombinierte RUN-02-Lauf und der separate Nachlauf werden getrennt gezählt. Der Nachlauf enthält 33 PASS-Einträge inklusive 27 Migrationen und zwei Setup-Einträgen; dies sind nicht 33 eigenständige Anwendungstests.
