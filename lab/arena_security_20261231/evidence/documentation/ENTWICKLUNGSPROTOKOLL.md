# Entwicklungsprotokoll – vollständige Arbeitshistorie

Stand: 2026-12-31. Dieses Protokoll dokumentiert die bereits existierenden Laborarbeiten und den neuen Lauf `RUN-02`. Es behauptet keine Produktivimplementierung und keine reale Hardwareabnahme. Die vollständige Testhistorie steht in `tests/testhistorie.json` und `tests/testhistorie.csv`.

## EXP-AUTH-001 – Zentrale Autorisierung und Sitzungs-/Rechtelevenszyklus

1. **Ausgangsproblem:** Freie Actor-Kennungen und fehlende durchgehende Bindung zwischen Person, Konto, Gerät, Sitzung, Rolle, Organisation, Fall, Modul und Operation.
2. **Zugehörige Anforderung:** R-01/R-02; SEC-03, SEC-04, SEC-13, SEC-15; zentrale Core-Autorisierung.
3. **Entwicklungsentscheidung:** Separate experimentelle Autorisierungskomponente mit injizierbarer Uhr und expliziten Berechtigungen; kein Ersatz für die Produktiv-API.
4. **Technische Begründung:** Eine zentrale Prüfung verhindert alternative fachliche Schreibwege und macht Widerruf/Sitzungsbindung prüfbar.
5. **Verwendete Recherchequelle:** `SRC-001`, `SRC-006`, `SRC-008` im `sources/QUELLENREGISTER.md`.
6. **Verwendete Methode:** Python-Unit-Tests, negative Fall-/Organisationstests, Sitzungs-/Rechtewiderruf und Konkurrenzfälle.
7. **Entwickelter Quellcode:** `source/lab/src/security_lab/core.py`, `identity.py`, `audit.py`, `consent.py`.
8. **SQL-Anweisungen:** Keine produktive SQL-Änderung; SQL-Proben sind in EXP-SQL-005 getrennt dokumentiert.
9. **Temporäre Schemaerweiterungen:** Keine im Hauptrepository; lediglich experimentelle In-Memory-Modelle.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `source/lab/tests/test_security_chain.py`, `test_identity_audit.py`; fiktive Fixtures.
12. **Erwartetes Verhalten:** Fremde Fälle/Organisationen, ungültige Sitzungen und widerrufene Rechte werden abgelehnt.
13. **Tatsächliches Testergebnis:** RUN-02: 29/29 Labor-Unit-Tests OK; negative Autorisierungstests bestanden.
14. **Aufgetretener Fehler:** Historisch zwei `SESSION_EXPIRED`-Fehler durch nicht frische Sitzungen.
15. **Fehlerkorrektur:** Frische Sitzungen im Test-Fixture; keine Produktionscodeänderung.
16. **Wiederholungstest:** RUN-02 Unit-Testlauf, 29 Tests OK in 1,544 s.
17. **Ergebnis der Nachprüfung:** Simulation funktioniert für die abgedeckten Fälle; Produktiv-API nicht nachgewiesen.
18. **Verbleibende Einschränkungen:** Keine reale API-, MFA-, Netzwerk- oder Hardwareabnahme.
19. **Mögliche Auswirkungen auf andere Module:** Künftige Module müssen diese zentrale Autorisierung verwenden.
20. **Empfohlener nächster Entwicklungsschritt:** Additive API-Autorisierung und Regressionstests gegen den vorhandenen Core.

## EXP-HW-002 – Haupt-/Ersatz-Dongle, Verlust, Rotation und Recovery

1. **Ausgangsproblem:** Schreibfreigaben müssen an konkrete Operationen und registrierte Schlüssel gebunden sein; Ersatzverfahren darf keinen alternativen Schreibzugang öffnen.
2. **Zugehörige Anforderung:** R-01; SEC-11, SEC-14, SEC-15, SEC-16.
3. **Entwicklungsentscheidung:** Softwarebasiertes Ed25519-Simulationsmodell mit getrennten Haupt-/Ersatzidentitäten, PIN, Grund, Sitzungswiderruf und Rotation.
4. **Technische Begründung:** Operations-/Revisionsbindung und Widerruf sind unabhängig von der späteren physischen Hardware prüfbar.
5. **Verwendete Recherchequelle:** `SRC-001`, `SRC-002`, `SRC-009`, `SRC-012`; FIDO Review Draft nur als Prüfliste.
6. **Verwendete Methode:** Simulation, negative Tests für alten/falschen Schlüssel, verlorene Schlüssel, Replay und Rotation.
7. **Entwickelter Quellcode:** `source/lab/src/security_lab/crypto.py`, `hardware.py`, `lifecycle.py`.
8. **SQL-Anweisungen:** Keine; Hardware-Schreibkette ist derzeit nur simuliert.
9. **Temporäre Schemaerweiterungen:** Keine im Repository; keine physischen Schlüssel oder Geheimnisse gespeichert.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `test_lifecycle.py`, `test_security_chain.py`, `test_qr_amendments.py`.
12. **Erwartetes Verhalten:** Verlust sperrt nur das betroffene Gerät; separat registrierte Backup-Sitzung bleibt für kontrollierte Recovery nutzbar; Rotation widerruft alte Identitäten.
13. **Tatsächliches Testergebnis:** RUN-02: Verlust-/Backup-/Rotations- und Negativtests bestanden; 29/29 insgesamt.
14. **Aufgetretener Fehler:** Historisch Org-Mismatch und zu breite Verlustsperrung wurden korrigiert.
15. **Fehlerkorrektur:** Org-Prüfung und gerätespezifische Sperrung in `lifecycle.py` korrigiert.
16. **Wiederholungstest:** RUN-02 Unit-Tests; kein erneuter physischer Hardwaretest.
17. **Ergebnis der Nachprüfung:** Simulierter Lifecycle ist konsistent; reale Hardware bleibt offen.
18. **Verbleibende Einschränkungen:** Kein nicht exportierbarer Hardware-Schlüssel, keine USB-/PKCS-#11-/FIDO2-Hardwareabnahme.
19. **Mögliche Auswirkungen auf andere Module:** Schreiboperationen aller Module benötigen dieselbe Freigabe-Kette.
20. **Empfohlener nächster Entwicklungsschritt:** Separater Hardware-Adapter und reale Negative-Tests mit Hauptschlüssel und Ersatzschlüssel.

## EXP-AMEND-003 – Änderungsantragsverfahren

1. **Ausgangsproblem:** Änderungen durch betreute Personen und direkte Betreuer-Eingaben dürfen keine ungeprüften Stammdaten ändern.
2. **Zugehörige Anforderung:** F15/R-05; SEC-13/SEC-15; sieben Tage Bearbeitungsziel.
3. **Entwicklungsentscheidung:** Getrennter Antrag mit Basisrevision, Büroentscheidung und operationsgebundener Hardware-Freigabe vor neuer Revision.
4. **Technische Begründung:** Antrag, Genehmigung und konkrete Schreiboperation sind getrennte Prüfpunkte.
5. **Verwendete Recherchequelle:** `SRC-001`, `SRC-006`, `SRC-008`.
6. **Verwendete Methode:** Simulation positiver und negativer Änderungsfälle, veraltete Revision, Deadline und Rechteprüfung.
7. **Entwickelter Quellcode:** `source/lab/src/security_lab/amendments.py`, `hardware.py`.
8. **SQL-Anweisungen:** Keine produktive Migration; kein direkte Schreibzugriff auf Stammdaten simuliert.
9. **Temporäre Schemaerweiterungen:** Keine im Hauptrepository.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `test_qr_amendments.py`, Büro-Simulation.
12. **Erwartetes Verhalten:** Antrag bleibt getrennt; Genehmigung allein reicht nicht; Fristüberschreitung bleibt offen.
13. **Tatsächliches Testergebnis:** RUN-02: Änderungs- und Fristtests bestanden; Büro-Simulation 100 Anträge.
14. **Aufgetretener Fehler:** Frische Sitzungen waren in frühen Läufen erforderlich.
15. **Fehlerkorrektur:** Test-Fixture mit frischen Sitzungen; keine Auto-Genehmigung nach Frist.
16. **Wiederholungstest:** RUN-02 Unit- und Büro-Simulation bestanden.
17. **Ergebnis der Nachprüfung:** Experimenteller Ablauf erfüllt die simulierten Fälle.
18. **Verbleibende Einschränkungen:** Keine reale Benachrichtigungs-/Rückfrage-API und keine Produktiv-Schreibprozedur.
19. **Mögliche Auswirkungen auf andere Module:** Alle fachlichen Schreibmodule müssen dieselbe Antrag-/Freigabe-Kette nutzen.
20. **Empfohlener nächster Entwicklungsschritt:** Additive Antragstabelle/Prozeduren mit Basisrevision und Hardware-Nachweis.

## EXP-QR-004 – QR-, Geräte- und Einmalfreigaben

1. **Ausgangsproblem:** QR-Referenzen, App-Anmeldung und Datenfreigabe müssen getrennt und geräte-/empfängergebunden sein.
2. **Zugehörige Anforderung:** R-02/F13/F14; SEC-10, SEC-12, SEC-17, SEC-18.
3. **Entwicklungsentscheidung:** Separates QR-Login-Challenge-Modell und kurzlebige, einmalige Datenfreigaben mit Consent-/Geräteprüfung.
4. **Technische Begründung:** Eine weitergeleitete Referenz allein darf keine Identität oder Berechtigung ersetzen.
5. **Verwendete Recherchequelle:** `SRC-001`, `SRC-002`, `SRC-006`, `SRC-008`, `SRC-011`.
6. **Verwendete Methode:** Simulation von Ablauf, Replay, falschem Gerät, Weiterleitung, Widerruf, Consent und 60-Minuten-Grenze.
7. **Entwickelter Quellcode:** `source/lab/src/security_lab/qr.py`, `identity.py`, `consent.py`.
8. **SQL-Anweisungen:** Keine neue produktive SQL-Anweisung; vorhandene Migration 014 nur gelesen/getestet.
9. **Temporäre Schemaerweiterungen:** Keine im Hauptrepository.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `test_qr_amendments.py`, Projekt-Test `test_qr_references.py`.
12. **Erwartetes Verhalten:** Fremde Empfänger/Geräte, Replay, Ablauf und fehlender Consent werden abgelehnt.
13. **Tatsächliches Testergebnis:** RUN-02 Labor-Tests und Projekt-QR-Test bestanden; 60-Minuten-/Gerätefälle simuliert.
14. **Aufgetretener Fehler:** Frühere QR-Referenzen mit bis zu 30 Tagen waren nicht das 60-Minuten-Ziel.
15. **Fehlerkorrektur:** Getrennte Modelle und kurze Freigabelaufzeit im Labor; Produktiv-API bleibt offen.
16. **Wiederholungstest:** RUN-02 Unit- und Projekt-Läufe bestanden.
17. **Ergebnis der Nachprüfung:** Simulierte Trennschärfe funktioniert; reale App-/Geräteabnahme nicht erfolgt.
18. **Verbleibende Einschränkungen:** Keine registrierten mobilen Endgeräte, keine Produktiv-QR-API.
19. **Mögliche Auswirkungen auf andere Module:** Datenfreigaben benötigen exakten Datenausschnitt und Consent.
20. **Empfohlener nächster Entwicklungsschritt:** App-/Geräteregistrierung und additive 60-Minuten-Richtlinie mit API-Tests.

## EXP-SQL-005 – Isolierte SQL-Sicherheitsprovokation

1. **Ausgangsproblem:** `p_actor` in einer stored procedure ist nicht automatisch an die SQL-Sitzung gebunden; privilegierte Admin-Wege können Trigger umgehen.
2. **Zugehörige Anforderung:** SEC-08, SEC-13, SEC-14, SEC-15; MySQL-Rechte und Audit-Schutz.
3. **Entwicklungsentscheidung:** Kontrolllierte Probe in einer frischen Wegwerf-Datenbank mit getrenntenEXECUTE-only- und Audit-Konten.
4. **Technische Begründung:** Unterschiedliche Instanzen müssen getrennt bewertet werden: Prozedur, Trigger und privilegierter Administrator.
5. **Verwendete Recherchequelle:** `SRC-004`, `SRC-005`, `SRC-007`, `SRC-008`.
6. **Verwendete Methode:** Lokale MySQL-8.4.13-Proben mit fiktiven Identitäten und zufälligen Testpasswörtern.
7. **Entwickelter Quellcode:** `source/lab/scripts/sql_security_probe.py`.
8. **SQL-Anweisungen:** `CALL append_confirmed_change(...)`, direkte `UPDATE`/`DELETE` auf `audit_log`, `TRUNCATE TABLE audit_log` nur als Root-Test in Wegwerf-DB.
9. **Temporäre Schemaerweiterungen:** Migrationen 001–027 in `/tmp/bs-review-combined`; keine historische Migration verändert.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `lab_security_probe_test`; temporäre Benutzer wurden am Ende entfernt.
12. **Erwartetes Verhalten:** Direkte DML und gewöhnliches Audit-UPDATE/DELETE werden blockiert; Befunde werden einzeln protokolliert.
13. **Tatsächliches Testergebnis:** Prozedur akzeptierte frei übergebenen `p_actor`; direkte DML 1142 blockiert; Audit-UPDATE/DELETE 1644 blockiert; Root-TRUNCATE 2→0.
14. **Aufgetretener Fehler:** Versuch 1 Timeout; Versuch 2 SQL-Aliasfehler 1064.
15. **Fehlerkorrektur:** Alias `sql_login`; erwartete Rechteverweigerung separat behandelt; späterer Lauf erfolgreich.
16. **Wiederholungstest:** RUN-02 `CONFIRMED_ISOLATED_FINDINGS`.
17. **Ergebnis der Nachprüfung:** Bestätigte isolierte Schwachstellen; keine Remote-Exploit-Aussage.
18. **Verbleibende Einschränkungen:** Keine produktiven Rechte, keine vollständige SQL-Injection-/Admin-Abnahme.
19. **Mögliche Auswirkungen auf andere Module:** Alle Prozeduren benötigen Sitzungsbindung und minimale Rechte; Audit-Retention braucht separaten Admin-Schutz.
20. **Empfohlener nächster Entwicklungsschritt:** Additive sichere Prozedur-/Rechtekonzepte und unabhängige Regressionstests.

## EXP-OFFICE-006 – Fiktives Betreuungsbüro

1. **Ausgangsproblem:** Fachmodule müssen mit zentraler Autorisierung zusammenwirken, ohne reale Daten zu verwenden.
2. **Zugehörige Anforderung:** Geschäftsprozesse F13–F20, zentrale Core-Sicherheit.
3. **Entwicklungsentscheidung:** In-Memory-Simulation mit 5 Betreuern, 3 Büroangestellten und 100 fiktiven Personen/Fällen.
4. **Technische Begründung:** Workflow- und Isolationsfehler lassen sich ohne Produktivsystem prüfen.
5. **Verwendete Recherchequelle:** `SRC-006`, `SRC-008`, `SRC-011`.
6. **Verwendete Methode:** Lese-, Antrag-, Büroentscheidungs-, QR- und representative Schreibsimulation.
7. **Entwickelter Quellcode:** `source/lab/scripts/office_simulation.py`.
8. **SQL-Anweisungen:** Keine in dieser In-Memory-Simulation.
9. **Temporäre Schemaerweiterungen:** Keine.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `results/run_02/office_simulation_results.json`.
12. **Erwartetes Verhalten:** 100 Workflows je Stufe; negative Isolation und Audit-Kette.
13. **Tatsächliches Testergebnis:** RUN-02 bestanden; eine Hardware-Schreibsimulation, 99 genehmigt/nicht geschrieben, vier negative Prüfungen true, Audit-Kette gültig.
14. **Aufgetretener Fehler:** Keine fachlichen Fehler im finalen Lauf; frühere Log-Kopierfehler wurden separat dokumentiert.
15. **Fehlerkorrektur:** Alte Logs nicht mit neuen JSON-Ergebnissen vermischen; direkte Stdout-Logs verwendet.
16. **Wiederholungstest:** RUN-02 Office-Lauf bestanden.
17. **Ergebnis der Nachprüfung:** Nur Simulationsnachweis, keine vollständige Fachprozessabdeckung.
18. **Verbleibende Einschränkungen:** Neuaufnahme, Betreuerwechsel, Finanz-/Behörden-/Vertrags-/Terminprozesse nicht vollständig simuliert.
19. **Mögliche Auswirkungen auf andere Module:** Zentrale Rechte müssen in jedem Fachmodul durchgesetzt werden.
20. **Empfohlener nächster Entwicklungsschritt:** Vollständige Geschäftsprozessmatrix und separate API-/DB-Tests.

## EXP-LOAD-007 – Synthetische SQL-Belastung

1. **Ausgangsproblem:** Zielgrößen 10/100/1.000/10.000 müssen unter Ressourcenbegrenzung kontrolliert geprüft werden.
2. **Zugehörige Anforderung:** Abschnitt 17 des Auftrags; Integrität nach Laststufe.
3. **Entwicklungsentscheidung:** Parameterisierte synthetische Last mit frischer Wegwerf-DB und restriktivem Testkonto.
4. **Technische Begründung:** Trennung von Anwendungslast und Rechteprüfung; keine realen personenbezogenen Daten.
5. **Verwendete Recherchequelle:** `SRC-005`, `SRC-007`.
6. **Verwendete Methode:** Vier Stufen, Round-Robin-ID-Verteilung, SELECT/UPDATE/INSERT, Rechte-Negativtests.
7. **Entwickelter Quellcode:** `source/lab/scripts/sql_load_stage.py`.
8. **SQL-Anweisungen:** Parameterisierte SELECT/INSERT/UPDATE; negative DELETE/TRUNCATE/DROP/CREATE/GRANT-Versuche.
9. **Temporäre Schemaerweiterungen:** nur Wegwerf-Tabellen `persons`, `cases`, `amendments`, `audit_events`.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `results/run_02/load_*.json` und Logs.
12. **Erwartetes Verhalten:** Alle IDs genau einmal, keine Worker-Fehler, restriktive Rechte blockiert.
13. **Tatsächliches Testergebnis:** RUN-02 alle vier Stufen PASS; 10/100/1.000/10.000 IDs; 34/334/3.336/33.336 Operationen.
14. **Aufgetretener Fehler:** Früher Setup mit DDL unter restriktivem Konto erkannt und vor Lauf korrigiert; frühe Stichprobe durch vollständige ID-Zuweisung ersetzt.
15. **Fehlerkorrektur:** Schema durch Admin-Konto; Round-Robin-Abdeckung.
16. **Wiederholungstest:** RUN-02 alle Stufen bestanden.
17. **Ergebnis der Nachprüfung:** Synthetische Laborlast bestanden; keine Produktivlastaussage.
18. **Verbleibende Einschränkungen:** CPU, Trigger-Einzelzeit, Transaktionsdauer, DB-Größe, Sperren/Deadlocks und Verbindungsabbrüche sind nicht vollständig gemessen.
19. **Mögliche Auswirkungen auf andere Module:** Index-/Transaktionsänderungen müssen separat gemessen werden.
20. **Empfohlener nächster Entwicklungsschritt:** Vollständige Ressourcenmessung mit CPU, InnoDB, Transaktionen und Deadlock-Injection.

## EXP-REC-008 – Datensicherung und Wiederherstellung

1. **Ausgangsproblem:** Alte und neue fiktive Stände müssen reproduzierbar wiederhergestellt werden.
2. **Zugehörige Anforderung:** F20, SEC-07/SEC-14; kontrollierte Recovery.
3. **Entwicklungsentscheidung:** Separate Wegwerf-DBs für Quelle, alten Restore und neuesten Restore.
4. **Technische Begründung:** Punkt-in-Time-Restore und Wiederholbarkeit sind ohne Produktivdaten prüfbar.
5. **Verwendete Recherchequelle:** `SRC-005`, `SRC-008`.
6. **Verwendete Methode:** `mysqldump`, Restore, Marker-/Audit-/Count-Vergleich und SHA-256.
7. **Entwickelter Quellcode:** `source/lab/scripts/recovery_test.py`.
8. **SQL-Anweisungen:** `CREATE DATABASE`, `DROP DATABASE`, Dump/Restore der fiktiven Testtabellen.
9. **Temporäre Schemaerweiterungen:** Nur `persons`, `cases`, `audit_events` in Wegwerf-DBs.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `results/run_02/recovery_results.json` und fiktive Dumps.
12. **Erwartetes Verhalten:** Alter Stand `Fiktivstraße 1`/1 Audit; neuer Stand `Fiktivstraße 2`/2 Audits; alter Restore reproduzierbar.
13. **Tatsächliches Testergebnis:** RUN-02 `PASS_SIMULATION_ONLY`; 100 Personen/Fälle; Hashes dokumentiert.
14. **Aufgetretener Fehler:** Ein Log-Kopierfehler vermischte alte und neue Logs; JSON und direkte Stdout-Logs wurden getrennt.
15. **Fehlerkorrektur:** Direkter Lauf mit eigenem Stdout-Log; keine Altwerte als neue Messung übernommen.
16. **Wiederholungstest:** RUN-02 Recovery bestanden; letzte dokumentierte Dauer 0,291 s in diesem Laborlauf.
17. **Ergebnis der Nachprüfung:** Nur Klartext-Dump-Simulation.
18. **Verbleibende Einschränkungen:** Keine Verschlüsselung, keine Verbindungsabbrüche, keine unterbrochenen Transaktionen, kein Serverneustart-/Power-Loss-Test.
19. **Mögliche Auswirkungen auf andere Module:** Berechtigungs-, Freigabe- und Audit-Konsistenz nach Recovery ist noch zu prüfen.
20. **Empfohlener nächster Entwicklungsschritt:** Verschlüsselte Backups und kontrollierte Ausfall-/Restart-Tests mit Integritätsprüfung.

## EXP-PROJ-009 – Kombinierter Projekt- und PR-Testlauf

1. **Ausgangsproblem:** PR #2/#3 und der DB-Core müssen isoliert und ohne Änderung des Hauptrepositories geprüft werden.
2. **Zugehörige Anforderung:** Abschnitt 23; vollständige kombinierte Testhistorie.
3. **Entwicklungsentscheidung:** Vorhandener Harness mit frischen Wegwerf-Datenbanken und Snapshot `/tmp/bs-review-combined`.
4. **Technische Begründung:** Getrennte Datenbanken verhindern globale Zähler- und Testdaten-Kollisionen.
5. **Verwendete Recherchequelle:** Projektdokumentation und `sources/QUELLENREGISTER.md`.
6. **Verwendete Methode:** Migrationen 001–027, Historie-, Fach-, PDF-, QR-, Legal-XML-, Signatur-, Review- und SGB-Tests.
7. **Entwickelter Quellcode:** `source/lab/scripts/run_project_regressions.py`; Projekt-Snapshot in `source/project/`.
8. **SQL-Anweisungen:** Vorhandene Migrationen unverändert in Wegwerf-Datenbanken.
9. **Temporäre Schemaerweiterungen:** Keine historische Migration geändert; nur Testdatenbanken.
10. **Ablaufdiagramm:** `diagrams/ABLAUFDIAGRAMME.md`, Testisolation.
11. **Testaufbau:** `results/run_02/project_regression_results.jsonl`.
12. **Erwartetes Verhalten:** Jeder ausgeführte Projekt-Test endet mit Returncode 0; externe Snapshots werden nicht als ausgeführt gewertet.
13. **Tatsächliches Testergebnis:** RUN-02 kombiniert **53 PASS, 1 NOT_RUN**, keine BLOCKED; separater Nachlauf **33 PASS**-Einträge.
14. **Aufgetretener Fehler:** Früher Manifestpfad und frühere Ressourcenblockierungen; früherer alter Harness wurde gestoppt.
15. **Fehlerkorrektur:** `cwd=str(ROOT)`; frische MySQL-Instanz und getrennte Nachlauf-Läufe.
16. **Wiederholungstest:** RUN-02 kombinierter Lauf und Nachlauf bestanden die ausgeführten Prüfungen.
17. **Ergebnis der Nachprüfung:** Ausgeführte Offline-/MySQL-Tests bestanden; Deep-Preflight und externe Legal-Snapshots nicht ausgeführt.
18. **Verbleibende Einschränkungen:** Kein Produktiv-/Hardware-Nachweis; Nachlauf-Zählung nicht mit kombinierter Zählung addieren.
19. **Mögliche Auswirkungen auf andere Module:** Neue additive Migrationen benötigen eigenständige Regressionen.
20. **Empfohlener nächster Entwicklungsschritt:** Deep-Preflight und offizielle Netz-Snapshots separat mit Ressourcenlimits.

**Hinweise zur Vollständigkeit:** Verworfene Ansätze, Ressourcenfehler und nicht ausführbare Tests sind zusätzlich in `documentation/LUECKEN_UND_OFFENE_NACHWEISE.md` und `tests/testhistorie.json` erfasst. Keine geschätzten Werte wurden als Messwerte eingesetzt.
