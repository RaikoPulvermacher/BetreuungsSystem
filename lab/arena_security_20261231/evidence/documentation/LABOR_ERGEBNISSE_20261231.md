# Laborergebnisse – RUN-02

Datum: 2026-12-31. Nur isolierte Simulationen und synthetische Tests mit fiktiven Daten.

| Bereich | Ergebnis | Primärquelle |
|---|---|---|
| Labor-Unit-Tests | 29/29 OK | `results/run_02/unit.log` |
| Kombinierter Projektlauf | 53 PASS, 1 NOT_RUN | `results/run_02/project_regression_summary.json` |
| PR-Nachlauf | 33 PASS-Einträge | `results/run_02/remaining_regression_summary.json` |
| Büro-Simulation | PASS_SIMULATION_ONLY | `results/run_02/office_simulation_results.json` |
| SQL-Last 10/100/1.000/10.000 | jeweils PASS, IDs vollständig | `results/run_02/load_*.json` |
| Recovery | PASS_SIMULATION_ONLY | `results/run_02/recovery_results.json` |
| SQL-Sicherheitsprobe | CONFIRMED_ISOLATED_FINDINGS | `results/run_02/sql_security_results.json` |

## SQL-Sicherheitsbefunde

- stored procedure akzeptierte frei übergebenen `p_actor` ohne Sitzungsbindung;
- direkte DML des eingeschränkten Kontos wurde mit 1142 blockiert;
- `audit_log`-UPDATE/DELETE wurden nach Migration 027 mit 1644 blockiert;
- privilegiertes Root-TRUNCATE leerte die isolierte Testtabelle von 2 auf 0.

## Grenzen

Keine reale Hardware-, Server-, API- oder Produktivabnahme. Deep-Preflight und externe Legal-Snapshots wurden nicht ausgeführt. Die vollständigen offenen Punkte stehen in `documentation/LUECKEN_UND_OFFENE_NACHWEISE.md`.
