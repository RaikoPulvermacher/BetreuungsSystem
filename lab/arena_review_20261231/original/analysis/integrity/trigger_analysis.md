# Trigger-Analyse (offline, Live-Metadaten)

Trigger: **846**; generische Session-Guards: **525**; exakt doppelte Aktionsgruppen: **0**.

## Observed pattern results

- Erkannte Unveränderbarkeits-Guard-Gruppen: **252**.
- UPDATE/DELETE-Gruppen ohne erkannten Unveränderbarkeits-Guard: **98**. Diese Liste ist eine Prüfliste, keine Fehlerliste.
- Definer: `{'root@localhost': 846}`.
- Keine exakt identischen Aktionsrümpfe innerhalb derselben Tabellen-/Event-/Timing-Gruppe gefunden.
- Widersprüche in bedingter Triggerlogik sind durch dieses Musterverfahren nicht ausgeschlossen.

## status_events review candidate

- `status_events` / `DELETE`: OPEN_POLICY_OR_POTENTIAL_INTEGRITY_GAP
  Trigger: bs_guard_t013_bd
  Trigger-Quellen: 024_integrity_self_check.sql:2988
  Tabellenquelle: 001_initial_schema.sql:155
  Dokumentation bezeichnet die Tabelle als Statushistorie; ob sie unveränderbar sein muss, ist eine Architekturentscheidung. Ein dynamischer DML-Test mit expliziten Testrechten ist erforderlich.
- `status_events` / `UPDATE`: OPEN_POLICY_OR_POTENTIAL_INTEGRITY_GAP
  Trigger: bs_guard_t013_bu
  Trigger-Quellen: 024_integrity_self_check.sql:2981
  Tabellenquelle: 001_initial_schema.sql:155
  Dokumentation bezeichnet die Tabelle als Statushistorie; ob sie unveränderbar sein muss, ist eine Architekturentscheidung. Ein dynamischer DML-Test mit expliziten Testrechten ist erforderlich.

## Grenzen

Offline-Metadatenanalyse. Keine produktive Rechteaussage, keine physische Hardwareprüfung und keine vollständige semantische Verifikation aller 846 Trigger.
