# Prototypkatalog – isoliertes Labor

**Stand:** 2026-12-31 · **Commit des geprüften Projekts:** `f2c705133ec91236bcebfe9b233b92056f4669e1`  
**Prinzip:** Alle Prototypen liegen außerhalb des Originalrepositories. Sie verwenden synthetische Daten und wegwerfbare Laborressourcen. `PASS` bezieht sich nur auf den benannten Test; ein `FAIL`-Sicherheitsprobe ist ein bestätigter Befund, kein erfolgreicher Sicherheitsnachweis.

## 1. Schema-Drift und reversible Wiederherstellung

- **Datei:** `prototypes/schema_drift_prototype.py`; Ergebnisse: `results/prototypes/schema_drift/`.
- **Problem/Fehlererkennung:** Abweichungen an Tabelle, Spalte, Trigger, View, Prozedur, Index und Constraint sollen durch die vorhandene `db_self_check`-Prozedur erkannt und nach kontrollierter Bereinigung wieder als `PASS` erscheinen.
- **Varianten:** Manifest-/Hashvergleich gegen Live-Metadaten versus reine Regex-Prüfung; reversible DDL auf einer eigenen Datenbank versus Veränderung des Prüfklons. Gewählt wurde Live-Metadaten plus frische wegwerfbare Datenbank.
- **Quellen:** MySQL 8.4 `INFORMATION_SCHEMA` und die projektnahen Prozeduren in `development_history/project_reference/database/migrations/024_integrity_self_check.sql`; offizielle Referenz: https://dev.mysql.com/doc/refman/8.4/en/information-schema.html (Abruf 2026-12-31).
- **Implementation/Versuchsaufbau:** Alle 27 Migrationen in `arena_drift_20261231_test`; anschließendes `CREATE`/`ALTER` je Objektart, Selbstprüfung und jeweils reversibles `DROP`/`ALTER`.
- **Erwartetes Verhalten:** Beim Drift `FAIL` mit Fehlern, nach Bereinigung `PASS` mit null Fehlern.
- **Tatsächliches Verhalten:** Finaler Lauf **58/58 PASS**. Die neue Tabelle erzeugte fünf Selbstprüfungsfehler; Spalte/Trigger/View/Prozedur/Constraint jeweils eins, Index zwei. `DRIFT-FINAL` und `DRIFT-DATABASE-CLEANUP` waren `PASS`.
- **Tests/Grenzen:** `DRIFT-TABLE-*`, `DRIFT-COLUMN-*`, `DRIFT-TRIGGER-*`, `DRIFT-VIEW-*`, `DRIFT-PROCEDURE-*`, `DRIFT-INDEX-*`, `DRIFT-CONSTRAINT-*` jeweils DDL/DETECT/CLEANUP/RESTORED. DDL kann implizit committen; keine Produktivdaten, keine vollständige semantische Prüfung und keine Datakorruption. Der erste Lauf (`schema_drift_initial`) blieb wegen eines ungültigen Test-Triggers mit `SELECT 1` (MySQL 1415) und falsch interpretierter Detektion als Rohprotokoll erhalten; der korrigierte Lauf wurde vollständig wiederholt.
- **Praktische Umsetzung/Core:** Als additives CI-/Deployment-Gate für Manifest und Live-Objekte geeignet; hohe Eignung für DB-07, aber kein Ersatz für fachliche Integrität oder Rechteabnahme.

## 2. Serverseitige Actor-/Sitzungsbindung (In-Memory)

- **Datei:** `prototypes/actor_binding_simulation.py`; Ergebnisse: `results/prototypes/actor_binding/`.
- **Problem:** Ein vom Aufrufer gelieferter `requested_actor` darf nicht die Sitzung ersetzen.
- **Varianten:** client-supplied actor versus actor aus authentifizierter Sitzung; SQL-Login versus fachliche Mitgliedschaft.
- **Quellen:** OWASP Authorization Cheat Sheet, https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html; NIST SP 800-63-4, https://csrc.nist.gov/pubs/sp/800/63/4/final; W3C WebAuthn Level 3, https://www.w3.org/TR/webauthn-3/ (jeweils Abruf 2026-12-31).
- **Implementation/Versuchsaufbau:** `SessionBoundWriter` leitet `recorded_by` aus `session.membership_id` ab und prüft aktive Sitzung, Berechtigung und Actor-Übereinstimmung mit synthetischem `LabFixture`.
- **Erwartet/Tatsächlich:** Fremd-Actor, widerrufene Sitzung und ungültiges Token müssen abgelehnt werden; gültiger Actor wird protokolliert. **4/4 PASS**: `ACTOR-PROTO-001-SPOOF` bis `004-INVALID-TOKEN`.
- **Grenzen:** In-Memory-Simulation, keine SQL-/API-Implementierung, kein WebAuthn oder physischer Token. Die portable Laborquelle wurde mit `BS_SECURITY_LAB` erneut ausgeführt; die vorherigen Sandbox-Pfadläufe bleiben als `*_sandbox_path` erhalten.
- **Praktische Umsetzung/Core:** Vertrauenswürdige Backend-Sitzung ableiten, `p_actor` nicht als Identitätsquelle verwenden, negative Integrationstests über alle Schreibwege. Hohe Eignung für DB-06, aber noch keine behobene SQL-Schwachstelle.

## 3. Hardware-Schreibfreigabe als In-Memory-Kette

- **Datei:** `prototypes/hardware_chain_simulation.py`; Ergebnisse: `results/prototypes/hardware_chain/`.
- **Problem:** Änderungsantrag, Büroentscheidung und operations-/revisionsgebundene Schreibfreigabe müssen durchgängig und replay-sicher sein.
- **Varianten:** signierte In-Memory-Freigabe versus physischer Token/WebAuthn; operation/revision scope versus freie Freigabe.
- **Quellen:** W3C WebAuthn Level 3 und NIST SP 800-63-4 (URLs oben, Abruf 2026-12-31); diese sind Zielprinzipien, keine Konformitätsbehauptung.
- **Implementation/Versuchsaufbau:** Vorhandenes `LabFixture` mit synthetischen Schlüsseln, Antrag, Büroentscheidung, signierter Freigabe, Apply, Replay, Scope-, Stale-Revision-, Parallel- und Widerrufsfall.
- **Erwartet/Tatsächlich:** Ohne Freigabe kein Schreiben; gültige Freigabe erzeugt Revision; Replay/Scope/Stale/Parallel-Zweiter werden abgelehnt. **9/9 PASS** (`HW-CHAIN-001` bis `009`).
- **Grenzen:** Kein physischer Token, keine Nicht-Exportierbarkeit, Manipulationssicherheit, WebAuthn-, SQL- oder Produktivabnahme. **Physische Hardwareprüfung: NOT_RUN.**
- **Praktische Umsetzung/Core:** Atomare SQL-Freigabetabelle/Transaktion, serverseitige Scope-/Revisionsbindung, Hardware-Adapter und unabhängige Negative Tests. Eignung für DB-04/DB-06 als Entwurfsgrundlage; nicht als fertige Core-Funktion.

## 4. Minimale Audit-Schreibrechte

- **Datei:** `prototypes/audit_privilege_prototype.py`; Ergebnisse: `results/prototypes/audit_privilege/`.
- **Problem:** Ein Audit-Schreiber darf keine existing Audit-Zeilen ändern oder leeren.
- **Varianten:** `SELECT,INSERT` versus `UPDATE,DELETE,TRUNCATE`; gewöhnliche DML versus privilegiertes DDL.
- **Quellen:** MySQL 8.4 [TRUNCATE TABLE](https://dev.mysql.com/doc/refman/8.4/en/truncate-table.html) (DROP-Recht, implicit commit, keine ON DELETE-Trigger) und [Privileges](https://dev.mysql.com/doc/refman/8.4/en/privileges-provided.html), Abruf 2026-12-31; OWASP Logging Cheat Sheet, https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html.
- **Implementation/Versuchsaufbau:** Frische Datenbanktabelle, zufälliges lokales Testlogin mit `SELECT,INSERT`; anschließend INSERT, UPDATE, DELETE und TRUNCATE versuchen.
- **Erwartet/Tatsächlich:** INSERT erlaubt; UPDATE/DELETE/TRUNCATE mit Fehler 1142 blockiert; eine synthetische Zeile bleibt. **6/6 PASS** einschließlich Bereinigung.
- **Grenzen:** Kein produktives Rollenmodell; Root/Admin/Retention bleibt separater Risiko- und Testbereich. Keine physische Hardware.
- **Praktische Umsetzung/Core:** Separate Dienstrolle nur für Append/Lesen, kein direktes Endnutzer-SQL, getrenntes privilegiertes Retention-/Backupkonzept. Hohe Eignung für DB-06/DB-07.

## 5. DEFINER-/INVOKER-Identitätskontext

- **Datei:** `prototypes/definer_identity_prototype.py`; Ergebnisse: `results/prototypes/definer_identity/`.
- **Problem:** `CURRENT_USER()` darf nicht mit einem fachlichen Akteur oder einer Anwendungssitzung verwechselt werden.
- **Varianten:** `SQL SECURITY DEFINER` versus `INVOKER`; `CURRENT_USER()` versus `SESSION_USER()`/`USER()`.
- **Quellen:** MySQL 8.4 [Stored Object Access Control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html) und [Information Functions](https://dev.mysql.com/doc/refman/8.4/en/information-functions.html), Abruf 2026-12-31.
- **Implementation/Versuchsaufbau:** Zwei synthetische Prozeduren mit zufälligem lokalem Login; Ausgabe der drei Identitätsfunktionen und Registry-Definer.
- **Erwartet/Tatsächlich:** DEFINER verwendet Definer für `CURRENT_USER()` und Login für `SESSION_USER()`; INVOKER verwendet Login für beide. **4/4 PASS** nach Harness-Korrekturen; `DEFINER-003-NO-ACTOR-BINDING` bestätigt die semantische Grenze.
- **Grenzen:** Keine produktive Rechte-/Deploymentabnahme. `definer_identity_initial` (SQL-Alias-Fehler 1064) und `definer_identity_host_mismatch` (unterschiedliche Host-Darstellung im Harness-Vergleich) bleiben als fehlerhafte Harness-Versuche erhalten.
- **Praktische Umsetzung/Core:** Explizites Definer-/Dienstrollenkonzept, keine fachliche Actor-Abkehr allein über SQL-Identitätsfunktionen. Hohe Eignung für DB-06 als Design- und Testgrundlage.

## 6. Transaktions- und Nebenläufigkeits-Smoke-Test

- **Datei:** `prototypes/sql_concurrency_prototype.py`; Ergebnisse: `results/prototypes/sql_concurrency/`.
- **Problem:** Doppelte und conflicting gleichzeitige Änderungen sowie Rollback bei ungültigem Snapshot.
- **Varianten:** zeilenbasiertes Locking/idempotente Wiederholung versus ungebremste parallele Schreibzugriffe; eigenständige Transaktion versus Teilzeilen.
- **Quellen:** MySQL 8.4 [START TRANSACTION, COMMIT, ROLLBACK](https://dev.mysql.com/doc/refman/8.4/en/commit.html) und [InnoDB Isolation Levels](https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-isolation-levels.html), Abruf 2026-12-31.
- **Implementation/Versuchsaufbau:** Vier Clients auf dem unveränderten `append_confirmed_change` mit synthetischen Fixtures; identische ID, conflicting ID und Snapshot `[]`.
- **Erwartet/Tatsächlich:** Identisch: ein `accepted`, drei `duplicate`, jeweils eine Zeile; conflicting: ein Gewinner, drei `EVENT_ID_CONFLICT`, keine Teilzeilen; ungültig: `INVALID_INPUT` und null Zeilen. **3/3 PASS**.
- **Grenzen:** Begrenzter Smoke-Test, kein vollständiger Last-, Deadlock-, Failover- oder Produktivtest.
- **Praktische Umsetzung/Core:** Row-Locks, Idempotenzschlüssel und transaktionale Negativtests beibehalten; danach realistic load/soak. Hohe Eignung für DB-04/DB-07.

## 7. Isolierte SQL-Actor-Probe

- **Datei:** `prototypes/sql_actor_binding_prototype.py`; Ergebnisse: `results/prototypes/sql_actor_binding/`.
- **Problem:** Reproduzieren, ob die aktuelle Prozedur einen fremden `p_actor` als protokollierten Actor akzeptiert.
- **Varianten:** vertrauenswürdige Sitzung versus frei übergebener Actor; eigene unberechtigte Mitgliedschaft versus fremde berechtigte Mitgliedschaft.
- **Quellen:** MySQL DEFINER-Semantik und OWASP Authorization (URLs oben, Abruf 2026-12-31).
- **Implementation/Versuchsaufbau:** Frische Datenbank mit Migrationen 001/002, zwei synthetische Mitglieder, `EXECUTE`-nur Login; negative eigene Actor- und direkte-DML-Kontrolle.
- **Erwartet/Tatsächlich:** Fremder Actor soll abgelehnt/gebunden werden. **FAIL** bei `SQL-ACTOR-002-FOREIGN-ACTOR`: akzeptiert und als fremdes `recorded_by` gespeichert. Eigenen unberechtigten Actor: `FORBIDDEN` (`PASS`); direkte DML: 1142 (`PASS`). Fünf PASS-Einträge plus dieser eine bestätigte Sicherheits-FAIL; kein Harness-Abbruch.
- **Grenzen:** Nur Migrationen 001/002 in einer Wegwerf-Datenbank; kein Remote-Exploit oder Produktivbefund. Der Befund ist nicht behoben.
- **Praktische Umsetzung/Core:** Actor serverseitig aus vertrauenswürdiger Sitzung ableiten und alle Schreibprozeduren auf gleiche Bindung umstellen; hohe Priorität für DB-06.

## 8. Begrenzter Full-Core-Dynamik-Smoke-Test

- **Datei:** `prototypes/sql_dynamic_core_prototype.py`; Ergebnisse: `results/prototypes/sql_dynamic_core/`.
- **Problem:** Core-Verhalten unter kleiner Parallelität sowie DML-Verhalten von Statushistorie und bestätigter Historie beobachten.
- **Varianten:** unabhängige Anträge versus gleiche Antrags-Races; Statushistorie ohne vorab angenommene Unveränderbarkeit versus `changes` mit expliziter Unveränderbarkeit.
- **Quellen:** MySQL Transaktions-/Rechtequellen oben; Projektdoku `development_history/project_reference/DATENMODELL.md` (Original: `docs/DATENMODELL.md`) und Migration 024.
- **Implementation/Versuchsaufbau:** Frische Datenbank mit allen 27 Migrationen; 40 synthetische Anträge, vier Worker; getrennte DML-Proben mit expliziten Testrechten.
- **Erwartet/Tatsächlich:** Finaler Lauf **32/32 PASS**. `DYNAMIC-LOAD-40x4`: 40/40 accepted, 40 changes/versions/audit events; `DYNAMIC-STATUS-EVENTS-DML`: UPDATE/DELETE beobachtet erlaubt, Architekturentscheidung offen; `DYNAMIC-CHANGES-IMMUTABILITY`: beide mit 1644 blockiert.
- **Grenzen:** Kein realistischer vollständiger Last-/Soak-/Failover-Test. `sql_dynamic_core_initial` blieb wegen fehlendem `SELECT`-Recht im positiven Kontroll-Harness erhalten; nach Korrektur vollständig wiederholt.
- **Praktische Umsetzung/Core:** Zuerst Statushistorie fachlich festlegen, dann additive Guards und größere kontrollierte Last-/Recovery-Tests. Eignung für DB-07 als Testharness, keine Produktivbenchmarks.

## 9. Privilegierter Audit-DDL-Pfad und Bereinigung

- **Datei:** `prototypes/privileged_cleanup_prototype.py`; Ergebnisse: `results/prototypes/privileged_cleanup/`.
- **Problem:** Ordinary-DML-Trigger allein schützen nicht gegen privilegiertes `TRUNCATE`/DDL.
- **Varianten:** DML-Trigger versus administrativer DDL-/Retention-/Backup-Pfad.
- **Quellen:** MySQL [TRUNCATE TABLE](https://dev.mysql.com/doc/refman/8.4/en/truncate-table.html), Abruf 2026-12-31; Migration 027 Zeilen 1–18.
- **Implementation/Versuchsaufbau:** Root-`TRUNCATE` nur auf der benannten wegwerfbaren current-main-Testdatenbank, Zeilenzählung vorher/nachher; anschließend werden sieben hart kodierte Arena-Testdatenbanken sowie **alle** gefundenen Konten mit den Mustern `arena_` oder `lab_` entfernt. Daher nur in einer eigenen isolierten Wegwerf-Instanz ausführen.
- **Erwartet/Tatsächlich:** Falls Unveränderbarkeit privilegiertes DDL einschließt, müsste der Pfad blockiert werden. **FAIL**: 44 → 0 Zeilen. `CURRENT-CLEANUP` und `CURRENT-CLEANUP-VERIFY`: **PASS**.
- **Grenzen:** Destruktiver Prototyp nur für die hart kodierten Arena-Testdatenbanken; niemals auf Produktiv-/anderen Datenbanken ausführen. Kein ordinary DML-Bypass und kein produktiver Exploit.
- **Praktische Umsetzung/Core:** Getrennte administrative Rolle, Retention-/Archivkonzept, geschützte Backups und unabhängige DDL-/Admin-Tests. Hohe Eignung für DB-07, aber Designentscheidung erforderlich.

## Harness-Fehlerhistorie (nicht als Projektergebnisse)

- `PREFLIGHT-SHALLOW-026` war historisch durch die Speicherwache `available=172.2 MiB` **BLOCKED**; der neue current-main-Lauf erreichte `PASS`. Der historische Eintrag wird nicht nachträglich geändert.
- MariaDB 11.4.8 scheiterte bei Migration 001 mit Fehler 1901 am generierten `predecessor_key`; kein MySQL-Ersatz.
- Der erste Drift-Lauf enthielt einen ungültigen Test-Trigger (`SELECT 1`, Fehler 1415) und eine falsche Erwartungsinterpretation; beide wurden im Labor korrigiert und der Lauf vollständig wiederholt.
- DEFINER-Harness: SQL-Alias 1064 und anschließend Host-Vergleich; beide sind Harness-Fehler, keine Core-Befunde.
- Dynamischer Harness: fehlendes `SELECT` für die positive `changes`-Kontrolle; nach `GRANT SELECT,UPDATE,DELETE` bestand die Kontrolle.
- Ungebremster früherer Deep-Scan und altes MySQL-Datadir: Ressourcen-/Startprobleme; keine produktiven Fehlerbeweise. Details in `development_history/` und `test_history/`.

**Keine dieser Laborarbeit hat Migrationen, Originaldateien, `main`, Push oder Merge verändert.**
