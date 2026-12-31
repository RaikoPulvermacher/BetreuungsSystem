# Sicherheitslabor BetreuungsSystem – Ergebnisübersicht

**Datum:** 2026-12-31 (Europe/Berlin)  
**Vollständiges Aktions-, Fehler- und Datenprotokoll:** `DOKUMENTATION_20261231.md`  
**Art der Nachweise:** isolierte Simulationen und synthetische MySQL-Tests mit fiktiven Daten  
**Nicht enthalten:** reale personenbezogene Daten, Produktivzugriff, Produktivfreigabe oder physische Hardwareabnahme

## 1. Repository und Isolation

- Hauptrepository: `/home/user/BetreuungsSystem`, `main`, Commit `fc092442fc0afa9067932e00f6bff37176a62a07`.
- `git status --short`: leer. Kein Push, kein Merge, keine Änderung am Hauptrepository.
- MySQL 8.4.13 wurde nur lokal auf Port 3308 mit Wegwerf-Testdatenbanken betrieben. Die abschließend verwendete Instanz wurde ohne `lab_*`-Datenbanken oder -Benutzer beendet.
- Alle unten genannten Zeit- und Durchsatzwerte sind Messwerte dieser Laborumgebung, keine Produktivbenchmarks.

## 2. Labor- und Projekt-Tests

### Labor-Unit-Tests

**29 Tests, OK.** Letzter Nachweis: `results/lifecycle_tests_final.log`.

Darunter sind Verlust, Backup-Recovery, Rotation, Rechtewiderruf, QR-Freigabe, Änderungsanträge und negative Hardware-/Sitzungsprüfungen.

### Projekt-Harness – erster Lauf

`results/project_regression_summary.json`:

- **47 PASS**
- **4 BLOCKED** durch den Speicherwächter
- **1 NOT_RUN** für externe Legal-Snapshots

Der zuvor fehlgeschlagene `TEST-TEST_BA_MANIFEST` bestand nach Korrektur des Arbeitsverzeichnisses des Harness. Der Fehler war kein Anwendungsfehler.

### PR-#2/#3-Nachlauf

`results/remaining_regression_summary.json`:

- **33 PASS-Einträge** in einem separaten, frischen Wegwerf-DB-Lauf:
  - Migrationen 001–027,
  - `TEST-SIGNATURE-RELEASE`,
  - `TEST-REVIEW-AUDIT-PR2`,
  - `TEST-REVIEW-REGRESSIONS-OFFLINE`,
  - `TEST-SGB-CATALOG-OFFLINE-PR3`,
  - zwei Setup-Einträge.

Die beiden Läufe bleiben getrennt dokumentiert und werden nicht zu einer angeblich vollständigen Suite addiert. Deep-Preflight und externe Netz-Snapshots sind weiterhin nicht ausgeführt.

## 3. Büro-Simulation

`results/office_simulation_results.json`:

| Fixture | Wert |
|---|---:|
| Fiktive Betreuer | 5 |
| Fiktive Büroangestellte | 3 |
| Fiktive Personen / Fälle | 100 / 100 |
| Leseabläufe | 100 |
| Änderungsvorschläge | 100 |
| Büroentscheidungen | 100 |
| QR-Freigabeabläufe | 100 |
| Representative Hardware-Schreibsimulationen | 1 |
| Genehmigt, aber nicht geschrieben | 99 |
| Audit-Ereignisse / Kette gültig | 100 / ja |

Negative Prüfungen für fallübergreifenden Lesezugriff, Client-Entscheidung ohne Bürobefugnis, Schreiben ohne Freigabe und überfällige Entscheidungen waren erfolgreich. **Nur In-Memory-Simulation:** keine API-, SQL-, physische Hardware- oder Produktivsicherheitsaussage.

## 4. Synthetische SQL-Laststufen

Alle Stufen verwendeten parameterisierte Statements, frische Wegwerf-Datenbanken und ein zufälliges Testkonto mit nur SELECT/INSERT/UPDATE. Für dieses Konto wurden DELETE, TRUNCATE, DROP, CREATE und GRANT jeweils blockiert.

| Personen | Worker | ID-Abdeckung | SQL-Operationen | Lastdauer | p95-Latenz |
|---:|---:|---:|---:|---:|---:|
| 10 | 2 | 10/10 | 34 | 0,023 s | 0,000381 s |
| 100 | 2 | 100/100 | 334 | 0,059 s | 0,000516 s |
| 1.000 | 4 | 1.000/1.000 | 3.336 | 0,414 s | 0,001064 s |
| 10.000 | 4 | 10.000/10.000 | 33.336 | 3,431 s | 0,000940 s |

Details: `results/load_10.json`, `results/load_100.json`, `results/load_1000.json`, `results/load_10000.json`.

**Grenze:** synthetische lokale SQL-Lastprüfung, keine Produktivlast-, Skalierungs- oder Sicherheitssicherung. Die Zielwerte sind keine vorausgesetzte Abnahmestufe.

## 5. Recovery-Simulation

`results/recovery_results.json`:

- 100 fiktive Personen und 100 fiktive Fälle in Quelle und Restore.
- Alter Dump wiederhergestellt mit Marker `Fiktivstraße 1` und einem Audit-Ereignis.
- Neuer Dump wiederhergestellt mit Marker `Fiktivstraße 2` und zwei Audit-Ereignissen.
- Erneuter Restore des alten Dumps reproduzierte den alten Stand exakt.
- SHA-256 und Dateigrößen der beiden temporären Klartext-Dumps sind im JSON ausgewiesen.

**Grenze:** keine Verschlüsselungs-, Crash-/Stromausfall-, physische Backup- oder produktive Disaster-Recovery-Aussage.

## 6. Isolierte SQL-Sicherheitsprobe

`results/sql_security_results.json`:

| Prüfung | Ergebnis |
|---|---|
| Prozedur mit frei übergebenem `p_actor` | akzeptiert; Actor ohne Sitzungsbindung bestätigt |
| Direkte DML mit EXECUTE-only-Konto | blockiert, MySQL 1142 |
| `audit_log` UPDATE/DELETE nach Migration 027 | blockiert, MySQL 1644 |
| Privilegiertes Root-TRUNCATE | Testtabelle von 2 auf 0 geleert |

Das bestätigt konkrete Schwachstellen im isolierten SQL-Entwurf. Es ist kein Remote-Exploit und keine Aussage über produktive Benutzerrechte.

## 7. Offene Nachweise und nächste Schritte

- Deep-Preflight und externe Legal-Snapshots separat mit Ressourcen-, Zeit- und Netzlimits durchführen.
- Produktive Rechte, Sitzungsbindung, Audit-Retention, Schlüsselmanagement und Hardware-Schreibkette unabhängig prüfen.
- Reale Hardware-, Server-, Geräte-, API- und Produktivabnahme separat durchführen.
- Keine Produktivfreigabe aus diesen Ergebnissen ableiten.

## English summary

The isolated lab completed 29/29 unit tests. The first project harness run recorded 47 passes, four memory-blocked entries and one excluded network test; a separate fresh-database follow-up recorded 33 passing entries, including migrations 001–027 and the four previously blocked PR #2/#3 checks. Synthetic office, SQL-load and recovery simulations passed with explicit limitations. The SQL probe confirmed an unbound procedure actor, blocked ordinary audit DML, and demonstrated that privileged `TRUNCATE` bypasses row triggers. No production release, physical hardware acceptance, deep preflight or external legal-snapshot verification is claimed. The main repository remains unchanged and clean.
