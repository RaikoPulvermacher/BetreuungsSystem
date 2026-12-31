# Reproduktion der Labor- und Projektläufe

## Umgebung

- Datum/Stand: 2026-12-31; Haupt-Commit `fc092442fc0afa9067932e00f6bff37176a62a07`.
- MySQL 8.4.13 nur lokal, Port 3308, Wegwerf-Datenbanken.
- Python-Umgebungen: `/tmp/bs-load-venv`, `/tmp/bs-review-venv` (temporär, nicht im Paket).
- Projekt-Snapshot: im Paket `source/project/`; ursprünglicher temporärer Pfad `/tmp/bs-review-combined`.
- Nur fiktive Daten; keine produktiven Zugangsdaten.

## Labor-Unit-Tests

```bash
cd /path/to/package/source/lab
PYTHONPATH=src:. /tmp/bs-load-venv/bin/python -m unittest discover -s tests -t . -v
```

Erwarteter RUN-02-Stand: 29 Tests, OK. Einzelne Unit-Testdauern werden von `unittest` nicht ausgegeben.

## Büro-Simulation

```bash
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/office_simulation.py
```

Erwartung: `PASS_SIMULATION_ONLY`; keine physische Hardwareabnahme.

## SQL-Laststufen

```bash
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/sql_load_stage.py --persons 10 --workers 2
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/sql_load_stage.py --persons 100 --workers 2
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/sql_load_stage.py --persons 1000 --workers 4
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/sql_load_stage.py --persons 10000 --workers 4
```

Jeder Lauf erstellt und entfernt eine Wegwerf-Datenbank und ein zufälliges Testkonto. Ergebnisse: `results/run_02/load_*.json`.

## Recovery

```bash
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/recovery_test.py
```

Erwartung: `PASS_SIMULATION_ONLY`; nur Klartext-Dumps mit fiktiven Daten.

## SQL-Sicherheitsprobe

```bash
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/sql_security_probe.py
```

Erwartung: `CONFIRMED_ISOLATED_FINDINGS`; keine Remote- oder Produktivangriffe.

## Projekt-/PR-Läufe

```bash
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/run_remaining_regressions.py
PYTHONPATH=src /tmp/bs-load-venv/bin/python scripts/run_project_regressions.py
```

Die Skripte erwarten den ursprünglichen Snapshot-Pfad `/tmp/bs-review-combined`; für eine andere Ablage muss der Pfad im Skript angepasst werden. RUN-02 Ergebnis: kombinierter Lauf 53 PASS/1 NOT_RUN; Nachlauf 33 PASS-Einträge.

## Bereinigung und Grenzen

Nach den Läufen wurden `lab_*`-Datenbanken entfernt und die MySQL-Instanz beendet. Deep-Preflight, externe Legal-Snapshots, reale Hardware, produktive APIs/Netzwerk und vollständige Ausfalltests sind nicht enthalten.
