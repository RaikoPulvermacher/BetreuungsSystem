# Abschlussbericht der technischen Tiefprüfung 2026-12-31

## 1. Auftrag, Prüfstand und Einordnung

**Projekt:** `RaikoPulvermacher/BetreuungsSystem`  
**Geprüfter Commit:** `f2c705133ec91236bcebfe9b233b92056f4669e1`  
**Entwicklungsphase:** 2B; Datenbank-Core, Integrität, Sicherheitsarchitektur, Reproduzierbarkeit und Dokumentation  
**Datum:** 2026-12-31 (Europe/Berlin)  
**Ergebnisstatus:** isolierte Tiefprüfung mit ausdrücklich begrenzten Nachweisen. **Keine vollständige fachliche Abnahme, keine Produktivfreigabe und keine Hardware-, Browser- oder produktive Rechteabnahme.**

Beide Prüfklone (`BetreuungsSystem_Current_Review_20261231` und `BetreuungsSystem_Arena_TestCheckout_20261231`) stehen auf demselben Commit und waren bei der Abschlussprüfung sauber (`git status --porcelain` leer). Historische Migrationen und Adrians Originaldateien wurden nicht verändert; kein Push und kein Merge wurde durchgeführt. Neue Skripte und Prototypen liegen im separaten Labor beziehungsweise in diesem Review-Paket.

## 2. Management Summary

- Der neue, ressourcenbegrenzte current-main-Harness endete mit **61 PASS, 0 FAIL, 0 BLOCKED, 0 NOT_RUN** (`tests/current_run/summary.json`). Er enthält Migrationen 001–027, ausgewählte Projekt-/Offline-Tests sowie `PREFLIGHT-SHALLOW-026` und `PREFLIGHT-DEEP-027` als PASS. Das ist **kein Gesamt-PASS für Sicherheit oder Produktivbetrieb**.
- **B-01 – Actor-Bindung:** `SQL-ACTOR-002-FOREIGN-ACTOR` ist **FAIL**. Eine Prozedur mit nur `EXECUTE`-Recht akzeptierte einen fremden berechtigten `p_actor` und speicherte diesen als `recorded_by` sowie Audit-Actor. Dies ist ein bestätigter isolierter Befund; ein Remote-Exploit oder eine Produktivschwache wurde nicht gezeigt. Der Befund ist nicht behoben.
- **B-02 – privilegierter Audit-DDL-Pfad:** `CURRENT-PRIVILEGED-TRUNCATE` ist **FAIL**. Root-`TRUNCATE` auf der Wegwerf-Testdatenbank veränderte `audit_log` von **44 auf 0** Zeilen. Das ist eine separate privilegierte Threat-Schicht, kein ordinary DML-Bypass.
- **Reversible Driftprobe:** final **58/58 PASS** für Migrationen, Baseline, Tabellen, Spalten, Trigger, Views, Prozeduren, Indizes, Constraints und Bereinigung. Die Selbstprüfung erkannte den Drift; nach der Bereinigung war sie wieder PASS.
- **Begrenzter Core-Dynamiktest:** final **32/32 PASS**, einschließlich 40 unabhängiger synthetischer Anträge mit vier Workern und 40 Änderungen/Versionen/Audit-Ereignissen. Das ist kein vollständiger Lasttest.
- **Offene Architekturentscheidung:** `status_events` ließ in der dynamischen Probe UPDATE und DELETE zu. Ob diese Statushistorie wie `changes` unveränderbar sein soll, muss fachlich entschieden werden; die Beobachtung ist nicht automatisch ein bestätigter Fehler.
- **Deploymentbefund:** Im Live-Test tragen alle **27 Routinen, 846 Trigger und 10 Views** `root@localhost` als Definer; **26 Routinen** verwenden `SQL SECURITY DEFINER`. Das ist ein Rechte-/Portabilitäts-/Deploymentbefund, kein produktiver Exploit-Nachweis.

## 3. Inventar und Live-Objekte

Das Inventar `inventory/inventory.json` beschreibt den **Projekt-Clone**, nicht die Dateizahl des Review-Pakets: **223 Nicht-Git-Dateien / 5.188.326 Bytes**, darunter **27 Migrationen 001–027**. Es enthält nur Metadaten, keine Dateiinhalte.

Der Live-Export `analysis/live_objects/` wurde nach dem current-main-Lauf mit MySQL **8.4.13** erzeugt:

| Objekt / Kennzahl | Wert |
|---|---:|
| Basistabellen | 175 |
| Views | 10 |
| Tabellen insgesamt (`tables.json`) | 185 |
| Spalten (`columns.json`) | 1.967 |
| Prozeduren | 23 |
| Funktionen | 4 |
| Trigger | 846 |
| Constraints | 999 |
| Schlüsselspalten | 2.282 |
| Indexspalten | 1.872 |
| registrierte `db_integrity_objects` | 6.358 |
| registrierte Felder | 1.870 |

Diese Zählungen beschreiben den isolierten migrierten Teststand, nicht eine produktive Datenbank. Maßgeblich für diese Tabelle sind die exportierten Live-Metadaten.

## 4. Testergebnisse – Läufe getrennt

`results/run_register.json` enthält **18 Einträge**: 10 final ausgewertete aktuelle Läufe/Proben und 8 historische, intermediäre oder Harness-Vorläufe. `results/test_matrix.csv` enthält 25 Matrixzeilen; `results/open_items.json` enthält 9 FAIL-/NOT_RUN-Punkte. **Überlappende Läufe werden nicht addiert.** Ein `FAIL` in einer Sicherheitsprobe ist ein Befund und kein Harness-Abbruch. Die 61 current-main-Einträge enthalten Setup-/Migrationseinträge und sind nicht 61 eigenständige Anwendungstests; auch die historischen 33 Nachläufe sind entsprechend zu lesen.

| Lauf / Nachweis | Roh-Ergebnis | Aussagegrenze |
|---|---|---|
| `CURRENT-MAIN-DEEP-FINAL` | 61 PASS / 0 FAIL / 0 BLOCKED / 0 NOT_RUN | isolierter Harness, keine Sicherheitsabnahme |
| `schema_drift` | 58 PASS | reversible DDL-/Selbstprüfungsprobe |
| `sql_dynamic_core` | 32 PASS | begrenzter Full-Schema-Smoke-Test, kein Full-Load |
| `actor_binding` | 4 PASS | In-Memory-Actor-/Sitzungsmodell, keine SQL-Integration |
| `hardware_chain` | 9 PASS | In-Memory-Freigabekette; physische Hardware NOT_RUN |
| `audit_privilege` | 6 PASS | isolierte MySQL-Rechteprobe |
| `definer_identity` | 4 PASS | DEFINER/INVOKER-Semantik, keine fachliche Actor-Bindung |
| `sql_concurrency` | 3 PASS | vier Clients, begrenzte Transaktionsszenarien |
| `sql_actor_binding` | 5 PASS / 1 FAIL | bestätigter isolierter Actor-Bindungsbefund |
| `privileged_cleanup` | 3 PASS / 1 FAIL | privilegierter TRUNCATE-Pfad; Bereinigung PASS |
| historische Same-Commit-Sicherheitsprobe | 2 PASS / 2 FAIL | älterer isolierter DB-Lauf, nicht addiert |
| historische Labor RUN-02 / Nachlauf / Unit-Tests | 53 PASS/1 NOT_RUN; 33 PASS; 29/29 | ältere Labornachweise, nicht mit neuen Läufen addiert |

Die sieben statischen Baseline-HTML-Prüfpunkte sind in `analysis/security/BASELINE_HTML_REVIEW.md` dokumentiert: **7/7 statische Nachweise verifiziert**; Browser-, Renderer- und Kryptolaufzeittests bleiben **NOT_RUN**.

## 5. Befunde, Gegenbeweise und Architekturentscheidungen

Die strukturierte Matrix steht in `analysis/integrity/findings.json`; die ausführliche deutschsprachige Bewertung in `analysis/integrity/FINDINGS_DE.md`.

### 5.1 B-01 – Actor-/Sitzungsbindung

- **Quellcode:** `development_history/project_reference/database/migrations/002_confirmed_history.sql:30-37` prüft den übergebenen `p_actor`; `:76-82` schreibt denselben Wert in `changes.recorded_by` und `audit_log.actor_membership_id`.
- **Aktueller Nachweis:** `SQL-ACTOR-002-FOREIGN-ACTOR` = FAIL. `SQL-ACTOR-001-OWN-ACTOR-NEGATIVE` = PASS (`FORBIDDEN`), `SQL-ACTOR-003-DIRECT-DML` = PASS (Fehler 1142).
- **Gegenbeweis/Grenze:** Die fachliche Rechteprüfung und die direkte DML-Sperre funktionieren in den benannten Fällen, beweisen aber keine Identität. Die In-Memory-Prototypen zeigen eine mögliche serverseitige Ableitung, sind aber keine SQL-Lösung. Kein Remote-Angriff und keine Produktivrechtebehauptung.
- **Roadmap:** DB-06, Phase 3/4, LAB-20261231-001; fachlich relevant sind insbesondere Anforderungen 16/19, mit Hardware-Bindung zusätzlich 24/F16.

### 5.2 B-02 – Privilegiertes `TRUNCATE`

- **Quellcode:** `development_history/project_reference/database/migrations/027_audit_append_only.sql:1-3` trennt ausdrücklich ordinary DML von privilegiertem Retention/TRUNCATE/DDL; `:9-18` schützt nur UPDATE/DELETE.
- **Aktueller Nachweis:** `CURRENT-PRIVILEGED-TRUNCATE` = FAIL, 44 → 0 Zeilen in der Wegwerf-Testdatenbank.
- **Gegenbeweis:** `DYNAMIC-CHANGES-IMMUTABILITY` = PASS (UPDATE/DELETE mit 1644 `IMMUTABLE_HISTORY`); historisch wurden auch `audit_log`-UPDATE/DELETE mit 1644 blockiert. Privilegiertes DDL bleibt eine andere Schicht.
- **Roadmap:** DB-07, LAB-20261231-003, Anforderung 26, Phase 8.

### 5.3 S-01 – DEFINER-/Dienstrollen-/Deploymentkonzept

- **Live-Befund:** 27 Routinen, 846 Trigger und 10 Views mit `root@localhost`; 26 Routinen `SQL SECURITY DEFINER`, eine Prozedur `INVOKER`; neun Views `INVOKER`, `localized_labels` `DEFINER`.
- **Quellen:** `analysis/live_objects/`; MySQL 8.4 [Stored Object Access Control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html) und [Information Functions](https://dev.mysql.com/doc/refman/8.4/en/information-functions.html), Abruf 2026-12-31.
- **Prototyp:** `DEFINER-001-CONTEXT` bis `DEFINER-CLEANUP` = 4/4 PASS. `CURRENT_USER()` und `SESSION_USER()` sind SQL-Identitätskontexte, keine fachliche Actor-/Geräte-/Sitzungsidentität.
- **Einordnung:** bestätigter Konfigurations-/Portabilitätsbefund; dedizierte Dienstrollen und kontrolliertes Definer-Deployment sind offen. Kein produktiver Exploit.

### 5.4 S-02 – Baseline-HTML

Die vollständige Matrix steht in `analysis/security/BASELINE_HTML_REVIEW.md`; **7/7 statische Nachweise** wurden verifiziert, alle Laufzeittests sind **NOT_RUN**.

- `BASE-HTML-001`: externer, ausdrücklich angekündigter KI-Link; externer Datenfluss und Datenschutzentscheidung bleiben offen. Keine stille Übertragung von Formularfeldern und kein XSS-Nachweis.
- `BASE-HTML-002/003`: lokale Blob-Erzeugung und Revoke sind Gegenbeweise; aktive PDF-Inhalte/Renderer bleiben zu testen.
- `BASE-HTML-004/006`: Inline-Skript und CSP mit `unsafe-inline`; CSP enthält zugleich Einschränkungen wie `default-src 'none'`, `connect-src 'none'`, `base-uri 'none'` und `form-action 'none'`. Kein XSS allein bestätigt.
- `BASE-HTML-005`: Klartext-Lizenz-URL `http://scripts.sil.org/OFL`; geringes Risiko, kein API-Endpunkt und keine nachgewiesene Datenübertragung.
- `BASE-HTML-007`: lokale PBKDF2-SHA-256 mit 600.000 Iterationen, zufälligem Salt/IV und AES-GCM-256; positive Kontrollen, keine produktive Kryptoabnahme.
- **Roadmap:** F4/F18, Phasen 5/6/8; die Baseline-Datei wurde nicht verändert.

### 5.5 A-01/A-02 – Statushistorie und Trigger-Heuristik

- `status_events`: dynamische UPDATE/DELETE-Beobachtung erlaubt; die Trigger in `024_integrity_self_check.sql:2981-2993` prüfen nur Integrity-Flags. Offen ist die Unveränderbarkeit als Architekturentscheidung. Gegenbeweis: `changes` wurde mit `IMMUTABLE_HISTORY` blockiert.
- Offline-Triggeranalyse: **846 Trigger**, **525 generische Session-Guards**, **252 erkannte Unveränderbarkeits-Guard-Gruppen**, **0 exakt doppelte Trigger-Aktionsrümpfe**; **98 UPDATE/DELETE-Kandidaten** sind nur eine Prüfliste, keine Fehlerliste. Die vollständige semantische Prüfung aller 846 Trigger ist **NOT_RUN**.

## 6. Prototypen und praktische Umsetzung

Der vollständige Katalog mit Problem/Fehlererkennung, Varianten, offiziellen Quellen, Implementierung, Versuchsaufbau, erwartetem und tatsächlichem Verhalten, Tests, Grenzen, späterer Umsetzung und Core-Eignung steht in:

- `documentation/PROTOTYPE_CATALOG_DE.md`
- `documentation/PROTOTYPE_CATALOG_EN.md`
- Quellcode: `prototypes/`
- Rohdaten: `results/prototypes/`

Als **additive spätere Arbeit**, nicht als bereits umgesetzter Stand, sind zu prüfen: vertrauenswürdige Actor-/Sitzungsbindung im Backend und in allen Schreibprozeduren, minimale Dienstrollen, kontrolliertes Definer-Deployment, atomare revisions-/operationsgebundene Freigaben sowie ein separates privilegiertes Retention-/Backupkonzept.

## 7. Offene Prüfungen / NOT_RUN

1. Physischer Hardware-Token, Nicht-Exportierbarkeit, Manipulationssicherheit, WebAuthn und produktive Hardware-Integration.
2. Browser-, PDF-Renderer-, XSS-, CSP- und Kryptolauf für die sieben HTML-Prüfpunkte.
3. Realistische vollständige Last-, Soak-, Deadlock-, Failover- und Crash-/Stromausfalltests; die 40-Antrags-/Vier-Worker-Smoke-Tests ersetzen diese nicht.
4. Produktive SQL-Rollen, Netz-/Deployment-, API-/QR-/WebAuthn- und produktive Sicherheitsabnahme.
5. Verschlüsseltes Backup, Rotation und physische Disaster-Recovery; der historische Klartext-Recovery-Lauf ist nicht gleichzusetzen.
6. Live-Abruf externer Rechtsquellen und vollständige fachliche/rechtliche Abdeckung; Offline-Legal-Snapshots bleiben separates Ergebnis.
7. Vollständige semantische Verifikation aller 846 Trigger und die fachliche Entscheidung zu `status_events`.

Die maschinenlesbare Liste steht in `results/open_items.json`.

## 8. Fehler-, Harness- und Ressourcenhistorie

- `PREFLIGHT-SHALLOW-026` war historisch durch die Speicherwache `available=172.2 MiB` **BLOCKED**; dieser historische Eintrag wurde nicht nachträglich geändert. Der neue Lauf zeigt PASS.
- MariaDB 11.4.8 scheiterte bei Migration 001 mit Fehler 1901 am generierten `predecessor_key`; MariaDB wurde nicht als MySQL-Ersatz verwendet.
- Frühe unbegrenzte Deep-Scans und das alte MySQL-Datadir verursachten Ressourcen-/Startprobleme; sie sind keine produktiven Fehlerbeweise. Das alte Cache-Datadir wurde nicht wiederverwendet.
- Drift-Harness: ungültiger Test-Trigger (`SELECT 1`, Fehler 1415) und fehlerhafte Detektionsinterpretation; korrigiert und vollständig wiederholt.
- DEFINER-Harness: SQL-Alias-Fehler 1064 und Host-Vergleichsfehler; korrigiert und wiederholt.
- Dynamischer Harness: fehlendes `SELECT`-Recht in der positiven Kontrolle; korrigiert und vollständig wiederholt.
- Alle Rohprotokolle einschließlich fehlerhafter Versuche sind unter `logs/`, `results/prototypes/` und `test_history/` erhalten.

## 9. Roadmap-Zuordnung

| Thema | Roadmap / Anforderung | Stand |
|---|---|---|
| Actor-/Sitzung/Identität | DB-06, Phase 3/4, Anforderungen 16/19; Hardware-Bindung 24/F16, LAB-20261231-001 | Befund bestätigt, Lösung offen |
| Änderungs-/Hardware-Freigabe | DB-04/DB-06, F15/F16, R-01 | nur In-Memory-Prototyp |
| Audit/Recovery/Integrität | DB-07, Anforderung 26, Phase 8 | Drift-/Transaktionsnachweise; privilegierter DDL-Pfad und offene Abnahmen |
| Rechtsgrundlagen/Formulare | DB-10/DB-11 | Offline-Tests teilweise; Live-/fachliche Abdeckung offen |
| Produktiv-/Systemabnahme | S1/F18, Phasen 8–9 | nicht ausgeführt, keine Freigabe |

## 10. Reproduktion, Quellen und Archiv

- Reproduktionsanleitung: `REPRODUKTION.md` (Umgebung, Abhängigkeiten, Installation, Ressourcen, synthetische Daten, Ausführungsreihenfolge, harte Pfadgrenzen und kontrollierte Bereinigung).
- Offizielle Quellen und Abrufgrenzen: `sources/official_sources.md`; historische Quellen: `sources/historical/QUELLENREGISTER.md`.
- Archiv: `BetreuungsSystem_Arena_Review_20261231.zip` mit Wurzel `BetreuungsSystem_Arena_Review_20261231/`; Integritätsliste: `SHA256SUMS.txt`.
- Der begrenzte Paket-Scan (`logs/package_security_scan.log`, `analysis/integrity/package_scan.json`) prüft Dateinamen und bestimmte Textmuster. Er ist keine vollständige Forensik und keine Archiv-/Binärforensik. Generierte Laufzeit-Passwortausdrücke werden separat als reviewte False-Positive ausgewiesen.

**Keine Produktivfreigabe. Kein Merge. Kein Push. Keine Änderung historischer Migrationen oder Adrians Originaldatei.**
