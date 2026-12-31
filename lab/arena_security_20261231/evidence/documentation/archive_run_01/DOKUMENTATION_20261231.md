# Vollständige Arbeits- und Ergebnisdokumentation
## Sicherheitslabor BetreuungsSystem – 2026-12-31

**Dokumentationszeitpunkt:** 2026-12-31, Europe/Berlin  
**Zweck:** Nachvollziehbare Dokumentation der bereits ausgeführten Entwicklungsschritte, Korrekturen, Fehler, Testläufe und der daraus entstandenen Daten.  
**Wichtig:** In diesem Dokumentationsschritt wurden keine weiteren Tests oder Codeänderungen ausgeführt. Die rohen Protokolle und JSON-Dateien bleiben die Primärquelle; diese Übersicht ersetzt sie nicht.

---

## 1. Auftrag, Scope und Repository-Zustand

- Dokumentiert werden alle bekannten Arbeitsschritte des Sicherheitslabors, einschließlich vorübergehender und fehlgeschlagener Läufe.
- Verwendet wurden ausschließlich fiktive Testdaten in isolierten Laborumgebungen.
- Keine Produktivdaten, kein Produktivzugriff, keine Produktivfreigabe und keine physische Hardwareabnahme.
- Hauptrepository: `/home/user/BetreuungsSystem`
  - Branch: `main`
  - Commit: `fc092442fc0afa9067932e00f6bff37176a62a07`
  - `git status --short`: leer
  - kein Push, kein Merge, keine Änderung am Hauptrepository durch das Labor
- Laborverzeichnis: `/home/user/BetreuungsSystem_Sicherheitslabor_20261231` (kein eigenes Git-Repository).

**Statusbegriff:** `PASS` bezieht sich nur auf den jeweils benannten Test oder Lauf. `BLOCKED`, `NOT_RUN` und `FAIL` werden nicht als bestandene Prüfungen gewertet. Simulationen sind keine Produktiv- oder Hardwareabnahme.

---

## 2. Wo die Daten liegen

### 2.1 Persistent im Workspace

| Pfad | Inhalt |
|---|---|
| `/home/user/BetreuungsSystem_Sicherheitslabor_20261231/` | Labor-Quellmodule, Tests, Skripte, Berichte und Ergebnisdateien |
| `/home/user/BetreuungsSystem_Sicherheitslabor_20261231/src/security_lab/` | Eigenständige Sicherheits- und Lifecycle-Testmodelle |
| `/home/user/BetreuungsSystem_Sicherheitslabor_20261231/tests/` | Labor-Unit-Tests und Fixtures |
| `/home/user/BetreuungsSystem_Sicherheitslabor_20261231/scripts/` | Harness, Büro-Simulation, SQL-Last, Recovery und Sicherheitsprobe |
| `/home/user/BetreuungsSystem_Sicherheitslabor_20261231/results/` | Rohe Logs, JSON-Ergebnisse, JSONL und fiktive SQL-Dumps |
| `/home/user/BetreuungsSystem/` | Unverändertes Hauptrepository |
| `/home/user/Review_Sicherheitskonzept_Zielarchitektur_20261231.md` | Früher erstellter Architektur-/SEC-Bericht; nicht erneut erstellt |

### 2.2 Temporäre Laufzeitdaten

Diese Pfade existieren zum Dokumentationszeitpunkt, gehören aber nicht zu den dauerhaften Workspace-Dateien:

| Pfad | Bedeutung |
|---|---|
| `/tmp/bs-review-combined` | Kombinierter Projekt-/PR-Snapshot, etwa 4,5 MiB |
| `/tmp/bs-review-pr2` | PR-#2-Snapshot, etwa 4,4 MiB |
| `/tmp/bs-review-pr3` | PR-#3-Snapshot, etwa 4,3 MiB |
| `/tmp/bs-official-pdfs` | 15 heruntergeladene offizielle BA-PDFs, etwa 4,9 MiB |
| `/tmp/bs-load-venv` | Labor-Python-Umgebung mit `pymysql`, `psutil` und `cryptography` |
| `/tmp/bs-review-venv` | Projekt-Testumgebung mit `pypdf` |
| `/tmp/bs-lab-attempt1` | Archiv des ersten Harness-Teilergebnisses |
| `/tmp/bs-review-mysql-data-fresh` | Frisches MySQL-Datenverzeichnis der abschließenden Laborinstanz |
| `/home/user/.cache/review-mysql/data` | Älteres MySQL-Testdatenverzeichnis; verbleibt in `.cache`, nicht als Workspace-Snapshot gesichert |

**Datenbankstatus:** Die im letzten Lauf verwendeten `lab_*`-Datenbanken und Laborbenutzer wurden vor dem Herunterfahren entfernt. Die abschließende MySQL-Instanz wurde kontrolliert beendet. Es gibt keine laufende Testdatenbank zum Durchsehen. Das ältere Datenverzeichnis unter `.cache` wurde nicht gelöscht und enthält nur Testdaten.

### 2.3 Fiktive Recovery-Dumps

- `/home/user/BetreuungsSystem_Sicherheitslabor_20261231/results/recovery_dump_old.sql`
  - 9.814 Bytes
  - SHA-256: `f30e4453abeb73520f217828286b0cec7c11efa5e2f38862605a68854beb4d6c`
- `/home/user/BetreuungsSystem_Sicherheitslabor_20261231/results/recovery_dump_latest.sql`
  - 9.834 Bytes
  - SHA-256: `2e89655bfcda7ee51383527204e65113b3d7dc1efa2b3adfbc7059fab6b48543`

Beide Dumps enthalten ausschließlich fiktive Daten und sind unverschlüsselt. Sie sind kein Nachweis für verschlüsselte Backups oder produktive Disaster-Recovery.

---

## 3. Chronologisches Entwicklungs- und Aktionsprotokoll

### 3.1 Früherer Arbeitsstand aus der vorherigen Sitzung

Die folgenden Punkte wurden aus dem Sitzungsprotokoll übernommen und in diesem Dokumentationsschritt nicht erneut ausgeführt:

1. **Repository-Klon und Offline-Prüfungen:** `/home/user/BetreuungsSystem` wurde von `https://github.com/RaikoPulvermacher/BetreuungsSystem.git` geklont. Offline-Prüfungen der PR #2 mit 11/11 und PR #3 mit 8/8 bestanden; kein Push/Merge.
2. **Isolierte MySQL-Umgebung:** MySQL 8.4.13 wurde lokal initialisiert. Gezielte Tests und History-Tests in einer frischen `review_history_test`-Datenbank bestanden. Spätere isolierte Instanzen wurden beendet.
3. **Frühe SQL-Sicherheitsproben:** Auf einem isolierten Klon wurden eine nicht sitzungsgebundene `p_actor`-Übergabe und privilegiertes `TRUNCATE TABLE audit_log` (`26` → `0`) bestätigt. Der temporäre SQL-Benutzer wurde entfernt, der Klon verworfen.
4. **BA-PDF-Prüfung:** 15 PDFs wurden nach `/tmp/bs-official-pdfs` geladen. HTTP-Zugriff, Bytes und SHA-256 wurden geprüft; der Importer erzeugte null Freigaben.
5. **Architekturbericht:** `/home/user/Review_Sicherheitskonzept_Zielarchitektur_20261231.md` wurde erstellt und mit dem Verbot einer Produktivfreigabe abgeschlossen.
6. **Labor-Module und Tests:** `crypto.py`, `core.py`, `hardware.py`, `consent.py`, `audit.py`, `identity.py`, `qr.py`, `amendments.py` und Test-Fixtures wurden angelegt. Nach Syntax-/Importkorrektur waren historisch 7 Tests OK; nach der QR-Bereinigung und frischen Sitzungen 24/24 OK.
7. **Lifecycle-Korrektur:** Die Org-Prüfung und anschließend die gerätespezifische Verlustsperrung wurden in `src/security_lab/lifecycle.py` korrigiert. `tests/test_lifecycle.py` erhielt fünf neue Tests. Der Zwischenstand waren 24 Tests OK; der spätere Endstand waren 29 Tests OK.
8. **Quellenregister:** `QUELLENREGISTER.md` wurde angelegt und sprachlich/tippfehlerbereinigt. Externe Quellen und Projektaufzeichnungen sind getrennt; FIDO ist als Review Draft gekennzeichnet.
9. **Frühere Harness-Versuche:** Mehrere `combined-review-test-run-*`-Läufe waren keine vollständigen Nachweise. Ein Deep-Integrity-Scan verursachte extrem hohe Speicherauslastung; ein Restart mit altem Datenverzeichnis erzeugte Handshake-/Shell-Fehler. Diese Läufe werden nicht als erfolgreiche Gesamtabnahme gewertet.

### 3.2 Fortsetzung und Abschluss der isolierten Prüfungen

10. **Alter Harness gestoppt und gesichert:** Prozess `project-regression-tests-35bd81ef` wurde gestoppt. Die damaligen Ergebnisse wurden nach `/tmp/bs-lab-attempt1` kopiert. Die Manifest-Suche hatte relativ zum Laborverzeichnis statt zum Projekt-Snapshot gesucht.
11. **Harness-Arbeitsverzeichnis korrigiert:** In `scripts/run_project_regressions.py` wurde für Projektbefehle `cwd=str(ROOT)` ergänzt. Dadurch wurde `forms/ba_2026_10_manifest.json` wieder aus dem richtigen Snapshot gelesen.
12. **Neuer Projekt-Harness:** Prozess `project-regression-tests-cc8fb6b4` wurde gestartet und beendet. Ergebnis: **47 PASS, 4 BLOCKED, 1 NOT_RUN**. `TEST-TEST_BA_MANIFEST` bestand. Blockiert waren `MIGRATION-026`, `MIGRATION-027`, `TEST-REVIEW-REGRESSIONS-OFFLINE` und `TEST-SGB-CATALOG-OFFLINE-PR3`; `TEST-LEGAL-SNAPSHOTS` blieb `NOT_RUN`.
13. **Büro-Simulation:** `scripts/office_simulation.py` wurde erstellt und ausgeführt. Fixture: 5 fiktive Betreuer, 3 fiktive Büroangestellte, 100 fiktive Personen und 100 fiktive Fälle. Ergebnis: 100 Lese-, Änderungsvorschlags-, Büroentscheidungs- und QR-Freigabeabläufe; eine representative Hardware-Schreibsimulation; 99 genehmigte aber nicht geschriebene Anträge; vier negative Prüfungen bestanden; 100 Audit-Ereignisse mit gültiger Kette. Nur In-Memory-Simulation.
14. **SQL-Lastskript:** `scripts/sql_load_stage.py` wurde angelegt. Vor dem ersten Lauf wurde das Setup korrigiert: Schemaerstellung durch das Admin-Konto, DML durch ein restriktives Testkonto. Später wurde die Round-Robin-Zuweisung ergänzt, damit alle synthetischen IDs genau einmal verarbeitet werden.
15. **SQL-Lastläufe:** Die Stufen 10, 100, 1.000 und 10.000 Personen wurden nacheinander ausgeführt. Alle endeten mit `PASS`; Details stehen in Abschnitt 5.3. DELETE/TRUNCATE/DROP/CREATE/GRANT für das restriktive Konto wurden blockiert.
16. **Recovery-Simulation:** `scripts/recovery_test.py` wurde erstellt und ausgeführt. Alter und neuer fiktiver Dump wurden in Wegwerf-Datenbanken wiederhergestellt; der alte Stand wurde zusätzlich reproduzierbar restauriert. Ergebnis: `PASS_SIMULATION_ONLY`.
17. **SQL-Sicherheitsprobe – erster Versuch:** `scripts/sql_security_probe.py` lief in einen 90-Sekunden-Timeout bei der Migration. Das Ergebnis wurde als `results/sql_security_results_attempt1.json` gesichert.
18. **SQL-Sicherheitsprobe – zweiter Versuch:** Ein Skriptfehler durch den SQL-Alias `current_user` erzeugte Fehler 1064. Das Ergebnis wurde als `results/sql_security_results_attempt2.json` gesichert. Der Alias wurde zu `sql_login` geändert; zusätzlich wurde der erwartete Rechteverweigerungsversuch separat behandelt.
19. **SQL-Sicherheitsprobe – erfolgreicher Lauf:** Der dritte Lauf endete mit `CONFIRMED_ISOLATED_FINDINGS`. Die genauen Feststellungen stehen in Abschnitt 5.5.
20. **MySQL-Ressourcenproblem und Neuaufbau:** Die alte Instanz geriet in Lock-/Timeout-Zustände. `isolated-mysql-security-lab-2061d0fb` wurde gestoppt. Ein Neustart mit altem Datenverzeichnis (`isolated-mysql-security-lab-57a6f8c3`) blieb in der InnoDB-Initialisierung hängen. Es wurde `/tmp/bs-review-mysql-data-fresh` initialisiert; der hängende alte Prozess wurde beendet. Die finale Instanz `isolated-mysql-security-lab-92e08cd0` wurde verwendet und anschließend kontrolliert beendet.
21. **PR-Nachlauf:** `scripts/run_remaining_regressions.py` wurde erstellt und in `lab_pr_remaining_test` ausgeführt. Migrationen 001–027 sowie `TEST-SIGNATURE-RELEASE`, `TEST-REVIEW-AUDIT-PR2`, `TEST-REVIEW-REGRESSIONS-OFFLINE` und `TEST-SGB-CATALOG-OFFLINE-PR3` bestanden. Die Zusammenfassung umfasst 33 Einträge: 27 Migrationen, 4 Tests und 2 Setup-Einträge – nicht 33 eigenständige Anwendungstests.
22. **Abschließender Labor-Testlauf:** `PYTHONPATH=src:. /tmp/bs-load-venv/bin/python -m unittest discover -s tests -t . -v` wurde erneut ausgeführt: **29 Tests, OK**. Log: `results/lifecycle_tests_final.log`.
23. **Erste Abschlussdokumentation:** `STATUS.md`, `LABOR_ERGEBNISSE_20261231.md` und `results/final_summary.json` wurden erstellt; die Ergebnisübersicht wurde im Viewer geöffnet.
24. **Vollständige Dokumentation:** Dieses Dokument sowie `results/dateiinventar.json` wurden ergänzt, um Aktionshistorie, Fehler, Datenablage und Dateiintegrität vollständig zu machen.
25. **Abschließende Bereinigung:** Die finale Laborinstanz wurde ohne verbleibende `lab_*`-Datenbanken/Benutzer beendet. Das Hauptrepository wurde erneut auf clean/Commit `fc0924` geprüft. Kein Push/Merge.

---

## 4. Fehler-, Korrektur- und Nicht-Nachweis-Historie

| Vorgang | Beobachtetes Problem | Maßnahme / Einordnung |
|---|---|---|
| `TEST-TEST_BA_MANIFEST` im ersten Harness | `FileNotFoundError: forms/ba_2026_10_manifest.json` | Harness-Arbeitsverzeichnis auf `/tmp/bs-review-combined` korrigiert; späterer Lauf bestanden |
| Deep-Integrity-Scan | Sehr hohe Speicherauslastung; zuvor etwa 65–91 MiB verfügbar, MySQL etwa 1,1 GiB RSS | Nicht ohne Ressourcen-/Zeitlimits erneut ausgeführt; kein Core-Fehler ohne unabhängigen Nachweis behauptet |
| Restart mit altem MySQL-Datenverzeichnis | Handshake-Cancellation, Shell-/Transportfehler; in der Fortsetzung Hängenbleiben in InnoDB-Initialisierung | Frisches Testdatenverzeichnis initialisiert; keine Produktivdaten betroffen |
| Roh-Zugriff auf CI-Runs `52914130139`, `52916520154`, `52916520321` | API 403/404 beziehungsweise Artefakt-ZIP 401/404 | Keine CI-Artefakte als Nachweis verwendet |
| MariaDB 11.4.8 als Ersatz | Migration 001 scheiterte mit `ERROR 1901` am generierten Column `predecessor_key` | MariaDB nicht als MySQL-Ersatz verwendet |
| Frühe Harness-Fehler | Glob `001_*.sql`, fehlende Prozedur `db_self_check`, verworfene Argumente, oktale Präfixe (`024` → `020`) | Historisch korrigiert; kein aktueller Blocker |
| Labor-Syntax-/Importfehler und zwei `SESSION_EXPIRED`-Fehler | Frühe Testläufe nicht erfolgreich | Korrigiert; durch den finalen 29/29-OK-Lauf abgelöst |
| SQL-Sicherheitsprobe Versuch 1 | 90-Sekunden-Timeout | Als `FAIL` dokumentiert; kein Sicherheitsresultat daraus abgeleitet |
| SQL-Sicherheitsprobe Versuch 2 | SQL-Syntaxfehler 1064 durch Alias `current_user` | Alias korrigiert; als `FAIL` dokumentiert |
| Deep-Preflight | Nicht ausgeführt | Kein PASS beansprucht |
| Externe Legal-Snapshots | Nicht ausgeführt | `NOT_RUN`; kein PASS beansprucht |

---

## 5. Ergebnisse und zugehörige Daten

### 5.1 Labor-Unit-Tests

- **29 Tests, OK**
- Kommando: `PYTHONPATH=src:. /tmp/bs-load-venv/bin/python -m unittest discover -s tests -t . -v`
- Log: `results/lifecycle_tests_final.log`

### 5.2 Projekt-Harness und PR-Nachlauf

| Lauf | Ergebnis | Rohe Daten |
|---|---|---|
| Erster vollständiger Harness | 47 PASS, 4 BLOCKED, 1 NOT_RUN | `results/project_regression_summary.json`, `results/project_regression_results.jsonl`, `results/project_regressions.log` |
| PR-Nachlauf | 33 PASS-Einträge inklusive Migrationen und Setup | `results/remaining_regression_summary.json`, `results/remaining_regression_results.jsonl`, `results/remaining_regressions.log` |

Die beiden Läufe werden getrennt gezählt und nicht zu einer angeblich vollständigen Suite addiert.

### 5.3 Büro- und SQL-Lastdaten

Büro-Simulation: `results/office_simulation_results.json`; Roh-Log: `results/office_simulation.log`.

| Stufe | Worker | ID-Abdeckung | SQL-Operationen | Lastdauer | p95 |
|---:|---:|---:|---:|---:|---:|
| 10 Personen | 2 | 10/10 | 34 | 0,023 s | 0,000381 s |
| 100 Personen | 2 | 100/100 | 334 | 0,059 s | 0,000516 s |
| 1.000 Personen | 4 | 1.000/1.000 | 3.336 | 0,414 s | 0,001064 s |
| 10.000 Personen | 4 | 10.000/10.000 | 33.336 | 3,431 s | 0,000940 s |

Einzelnachweise: `results/load_10.json`, `results/load_100.json`, `results/load_1000.json`, `results/load_10000.json` sowie die entsprechenden `.log`-Dateien. Alle Werte sind synthetische LaborMesswerte, keine Produktivbenchmarks.

### 5.4 Recovery

Ergebnis: `results/recovery_results.json`; Log: `results/recovery.log`.

- Alter Restore: 100 Personen, 100 Fälle, 1 Audit-Ereignis, Marker `Fiktivstraße 1`.
- Neuer Restore: 100 Personen, 100 Fälle, 2 Audit-Ereignisse, Marker `Fiktivstraße 2`.
- Wiederholter alter Restore reproduzierte den alten Stand.
- Dauer des Simulationlaufs: 8,68 s; nur Laborumgebung.

### 5.5 Isolierte SQL-Sicherheitsprobe

Ergebnis: `results/sql_security_results.json`; Log: `results/sql_security.log`.

- Prozedur akzeptierte einen frei übergebenen, nicht sitzungsgebundenen `p_actor`.
- Direkte DML des EXECUTE-only-Kontos: blockiert, MySQL 1142.
- `audit_log` UPDATE/DELETE nach Migration 027: blockiert, MySQL 1644.
- Privilegiertes Root-TRUNCATE: Testtabelle von 2 auf 0 geleert.
- Status: `CONFIRMED_ISOLATED_FINDINGS`; kein Remote-Exploit und keine Produktiv-Rechteaussage.

---

## 6. Vollständiges Dateiinventar

Die maschinenlesbare Inventarliste mit Dateigröße und SHA-256 liegt in:

`results/dateiinventar.json`

Sie enthält das vollständige persistente Laborinventar zum Dokumentationszeitpunkt (mit Ausnahme der Inventardatei selbst). Sie wurde durch Lesen und Hashing der vorhandenen Dateien erstellt, nicht durch erneutes Testen.

### Skripte

- `scripts/run_project_regressions.py`
- `scripts/run_remaining_regressions.py`
- `scripts/office_simulation.py`
- `scripts/sql_load_stage.py`
- `scripts/recovery_test.py`
- `scripts/sql_security_probe.py`

### Labor-Quellmodule

- `src/security_lab/amendments.py`
- `src/security_lab/audit.py`
- `src/security_lab/consent.py`
- `src/security_lab/core.py`
- `src/security_lab/crypto.py`
- `src/security_lab/hardware.py`
- `src/security_lab/identity.py`
- `src/security_lab/lifecycle.py`
- `src/security_lab/qr.py`

### Tests und Fixtures

- `tests/__init__.py`
- `tests/lab_fixture.py`
- `tests/test_identity_audit.py`
- `tests/test_lifecycle.py`
- `tests/test_qr_amendments.py`
- `tests/test_security_chain.py`

### Dokumentation und Quellen

- `STATUS.md`
- `LABOR_ERGEBNISSE_20261231.md`
- `DOKUMENTATION_20261231.md`
- `QUELLENREGISTER.md`
- `/home/user/Review_Sicherheitskonzept_Zielarchitektur_20261231.md`

---

## 7. Offene Nachweise und ausdrücklich nicht erteilte Freigaben

- Deep-Preflight: nicht ausgeführt.
- Externe Legal-Snapshots/Netzabruf: nicht ausgeführt.
- Reale Hardware-, Server-, Geräte-, API- und Produktivabnahme: nicht durchgeführt.
- Verschlüsselte Backups, physische Backup-/Disaster-Recovery-Tests und produktive Rechte-/Schlüsselarchitektur: nicht nachgewiesen.
- Keine Rechts-, Konformitäts- oder Zertifizierungsaussage; FIDO Review Draft ist keine Implementierungsgrundlage.
- Die Zielwerte 10/100/1.000/10.000 sind synthetische Testgrößen, keine vorausgesetzte Abnahmestufe.
- **Keine Produktivfreigabe; kein Push; kein Merge.**
