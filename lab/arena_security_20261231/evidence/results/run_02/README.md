# RUN-02 – authoritative results

This directory contains the new isolated run. Use the JSON/JSONL files and the direct logs listed in `documentation/LOG_KORREKTUREN.md` as the authoritative record.

- Combined project: `project_regression_summary.json` and `project_regression_results.jsonl` — 53 PASS, 1 NOT_RUN.
- Separate PR follow-up: `remaining_regression_summary.json` and `remaining_regression_results.jsonl` — 33 PASS entries.
- Unit tests: `unit.log` — 29 tests OK.
- Office: `office_simulation_results.json` and `office.log`.
- Load: `load_10.json`, `load_100.json`, `load_1000.json`, `load_10000.json` with corresponding logs.
- Recovery: `recovery_results.json`, `recovery.log`, and two fictional SQL dumps.
- SQL security: `sql_security_results.json` and `sql_security.log`.

No real personal data, no production release and no physical hardware acceptance. See `documentation/LUECKEN_UND_OFFENE_NACHWEISE.md`.
