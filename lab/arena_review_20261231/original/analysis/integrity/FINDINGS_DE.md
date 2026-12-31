# Befunde und Einordnung – current-main-Tiefprüfung

**Prüfstand:** `f2c705133ec91236bcebfe9b233b92056f4669e1`  
**Datum:** 2026-12-31 (Europe/Berlin)  
**Umfang:** isolierte MySQL-8.4.13-Laborprüfung, statische Analysen und ausdrücklich gekennzeichnete Simulationen. Keine produktive Sicherheits-, Rechts- oder Hardwareabnahme.

## 1. Bestätigte isolierte Fehler/Befunde

### B-01 – Actor-/Sitzungsbindung in `append_confirmed_change` ist nicht durchgängig

- **Quellcode:** `development_history/project_reference/database/migrations/002_confirmed_history.sql:30-37` prüft die Berechtigung für den übergebenen Parameter `p_actor`; `:76-82` schreibt denselben Wert in `changes.recorded_by` und `audit_log.actor_membership_id`. In dieser Prozedur gibt es keine Bindung an `CURRENT_USER()`, `SESSION_USER()` oder eine vertrauenswürdige Anwendungssitzung.
- **Aktueller isolierter Test:** `SQL-ACTOR-002-FOREIGN-ACTOR` = **FAIL**. Ein Testlogin mit nur `EXECUTE` auf der Prozedur übergab das Mitglied mit `application.write`; die Prozedur akzeptierte die Änderung und protokollierte dieses fremde Mitglied als `recorded_by`. `SQL-ACTOR-001-OWN-ACTOR-NEGATIVE` = **PASS** zeigt, dass ein Mitglied ohne die erforderliche Berechtigung mit `FORBIDDEN` abgelehnt wird. `SQL-ACTOR-003-DIRECT-DML` = **PASS** blockiert direkte DML mit Fehler 1142.
- **Historischer Gegen-/Wiederholungsnachweis:** `SEC-ACTOR-BINDING` = **FAIL** in `test_history/previous_review/tests/current_run/security_probe_results.json`; derselbe Commit, andere Wegwerf-Datenbank. Nicht mit neuen Läufen addieren.
- **Einordnung:** bestätigte isolierte Architektur-/Bindungslücke, nicht behoben. Kein Remote-Exploit und keine Aussage über produktive APIs oder Rechte. Ein vertrauenswürdiges Backend könnte den Actor korrekt ableiten, aber diese verbindliche Schicht ist im geprüften Core nicht durchgängig nachgewiesen.
- **Roadmap:** DB-06, Phase 3/4, Anforderung 16, LAB-20261231-001.
- **Gegenbeweis/Grenze:** Die Prozedur prüft fachliche Rechte und blockiert direkte Tabellen-DML; das beweist keine Actor-Identität. Die In-Memory-Simulation `ACTOR-PROTO-*` (4/4 PASS) zeigt eine mögliche serverseitige Ableitung, ist aber keine SQL-Implementierung.

### B-02 – Privilegiertes `TRUNCATE` liegt außerhalb des Audit-DML-Schutzes

- **Quellcode:** `development_history/project_reference/database/migrations/027_audit_append_only.sql:1-3` unterscheidet ausdrücklich ordinary DML von privilegiertem Retention/TRUNCATE/DDL; `:9-18` erzeugt UPDATE-/DELETE-Trigger mit `audit log is append-only`.
- **Aktueller isolierter Test:** `CURRENT-PRIVILEGED-TRUNCATE` = **FAIL** unter der bedingten Erwartung, dass ein etwaig geltender Unveränderbarkeitsanspruch auch privilegiertes DDL umfassen soll. Root-`TRUNCATE` auf der wegwerfbaren current-main-Testdatenbank veränderte `audit_log` von **44 auf 0** Zeilen.
- **Historischer Nachweis:** `SEC-PRIVILEGED-TRUNCATE` = **FAIL** in derselben isolierten Probe-Familie; nicht als neuer Lauf addieren.
- **Einordnung:** bestätigter privilegierter Administrativ-/DDL-Pfad in einer synthetischen Testdatenbank. **Kein gewöhnlicher DML-Bypass**, kein produktiver Exploit. `CURRENT-CLEANUP` und `CURRENT-CLEANUP-VERIFY` = **PASS**; Testdatenbanken/Konten wurden entfernt.
- **Roadmap:** DB-07, LAB-20261231-003, Anforderung 26, Phase 8.
- **Gegenbeweis:** Gewöhnliche `changes`-UPDATE/DELETE wurden im dynamischen Lauf mit `1644 IMMUTABLE_HISTORY` blockiert (`DYNAMIC-CHANGES-IMMUTABILITY` = PASS). Historisch wurden auch `audit_log`-UPDATE/DELETE mit 1644 blockiert. Diese Kontrollen schützen nicht gegen privilegiertes `TRUNCATE`.

## 2. Neue statische/kryptografische und Deployment-Befunde

### S-01 – DEFINER-/Dienstrollen-/Deploymentkonzept ist nicht portabel und nicht minimal

- **Live-Metadaten:** `analysis/live_objects/routines.json`, `views.json`, `triggers.json`; Export mit MySQL 8.4.13. Alle **27 Routinen, 846 Trigger und 10 Views** tragen im Test `root@localhost`; **26 Routinen** sind `SQL SECURITY DEFINER`, eine Prozedur `INVOKER`; neun Views `INVOKER`, `localized_labels` `DEFINER`.
- **Quellen:** keine expliziten `DEFINER=<Benutzer@Host>`-Klauseln in den Migrationen gefunden; die 26 `DEFINER`-Treffer sind `SQL SECURITY DEFINER`. Das ist ein konkreter Rechte-/Portabilitäts-/Deploymentbefund, kein produktiver Exploit-Nachweis.
- **Offizielle Semantik:** MySQL 8.4 Reference Manual, [Stored Object Access Control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html) und [Information Functions](https://dev.mysql.com/doc/refman/8.4/en/information-functions.html), Abruf 2026-12-31. DEFINER legt den Rechtekontext fest; `CURRENT_USER()` ist in DEFINER-Objekten der Definer, `SESSION_USER()`/`USER()` das Client-Login. Beides ist keine fachliche Mitglieder-/Geräte-/Sitzungsidentität.
- **Prototyp:** `DEFINER-001-CONTEXT`, `DEFINER-002-INVOKER`, `DEFINER-003-NO-ACTOR-BINDING`, `DEFINER-CLEANUP` = **4/4 PASS** in `results/prototypes/definer_identity/`. Frühe Harness-Fehler (`definer_identity_initial`, `definer_identity_host_mismatch`) bleiben als Rohprotokolle erhalten und sind keine Projektergebnisse.
- **Einordnung:** bestätigter Konfigurations-/Architektur-/Portabilitätsbefund. Offene Entscheidung: dedizierte Dienstkonten, minimale Rechte, kontrollierte Definer-Ersetzung und Deployment-Migration. Keine Änderung am Repository durchgeführt.
- **Roadmap:** DB-06/DB-07, S1, Anforderungen 16/25/27.

### S-02 – Sieben Baseline-HTML-Quelltextpunkte

Die vollständige Matrix steht in `analysis/security/BASELINE_HTML_REVIEW.md`; **7/7 statische Nachweise** wurden verifiziert, sämtliche Browser-/Renderer-/Krypto-Laufzeittests sind **NOT_RUN**.

- `BASE-HTML-001`: externer, angekündigter KI-Link mit promptbasierter URL (`Sozialhilfe_Assistent_2.0.html:259`; Disclosure `:248,253,258`). Bestätigter externer Datenfluss, offene Datenschutzentscheidung; keine stille Übertragung von Formularfeldern und kein XSS-Nachweis.
- `BASE-HTML-002/003`: Blob-Download und PDF-iframe (`:436`, `:641-642`, `:663`). Lokale Blob-Erzeugung und Revoke sind Gegenbeweise; aktive PDF-Inhalte/Renderer bleiben zu testen.
- `BASE-HTML-004/006`: Inline-Skript und CSP mit `unsafe-inline` (`:14`, `:1`). Statischer Härtungs-/Architekturpunkt; CSP enthält zugleich `default-src 'none'`, `connect-src 'none'`, `base-uri 'none'`, `form-action 'none'`. Kein XSS allein bestätigt.
- `BASE-HTML-005`: Klartext-Lizenz-URL `http://scripts.sil.org/OFL` (`:715`); geringes Risiko, kein API-Endpunkt und keine nachgewiesene Datenübertragung.
- `BASE-HTML-007`: Passwortfeld und lokale PBKDF2-SHA-256 mit 600.000 Iterationen, zufälligem Salt/IV und AES-GCM-256 (`:445-452`). Positive Kontrollen; keine produktive Kryptoabnahme.
- **Roadmap:** F4/F18, Phasen 5/6/8; keine Baseline-Datei verändert.

## 3. Architekturentscheidungen und Prüflisten – nicht automatisch Fehler

### A-01 – `status_events`: Unveränderbarkeit ist nicht entschieden

- Statische Kandidaten: `bs_guard_t013_bu` und `bs_guard_t013_bd`; Quellen `development_history/project_reference/database/migrations/024_integrity_self_check.sql:2981-2993`, Tabellenquelle `development_history/project_reference/database/migrations/001_initial_schema.sql:155`.
- Dynamische Beobachtung in `DYNAMIC-STATUS-EVENTS-DML` = **PASS als Beobachtungsprobe**: mit expliziten Testrechten waren UPDATE und DELETE auf `status_events` erlaubt; eine Zeile blieb mit geändertem Status übrig, eine wurde gelöscht.
- **Einordnung:** offene Architekturentscheidung, kein automatisch bestätigter Fehler. `development_history/project_reference/DATENMODELL.md` (Projektquelle `docs/DATENMODELL.md`) bezeichnet die Tabelle als Statushistorie; ob sie wie `changes` unveränderbar sein muss, muss fachlich entschieden werden.
- **Gegenbeweis:** `changes`-UPDATE/DELETE wurden mit `IMMUTABLE_HISTORY` blockiert; die Trigger von `status_events` prüfen nur `foreign_key_checks`/`unique_checks` und enthalten keinen Unveränderbarkeits-`SIGNAL`.
- **Roadmap:** DB-07; vor einer Änderung Anforderung/Korrektur-/Retentionkonzept festlegen und additive Migration testen.

### A-02 – 98 heuristic UPDATE/DELETE-Kandidaten sind keine Fehlerliste

Die Offline-Analyse `analysis/integrity/trigger_analysis.md` zählt **846 Trigger**, **525 generische Session-Guards**, **252 erkannte Unveränderbarkeits-Guard-Gruppen**, **0 exakt doppelte Trigger-Aktionsrümpfe** und **98 UPDATE/DELETE-Gruppen ohne erkannten Unveränderbarkeits-Guard**. Letztere sind nur Prüfliste. Bedingte Logik, fachliche Ausnahmen und semantische Korrektheit aller 846 Trigger wurden nicht vollständig verifiziert; vollständiger semantischer Test = **NOT_RUN**.

## 4. Geplante Funktionen und nicht ausgeführte Abnahmen

- Durchgängige SQL-/API-Actor- und Sitzungsbindung, minimale Dienstrollen und kontrolliertes Definer-/Deploymentkonzept: **geplant, nicht als behoben dargestellt**.
- Hardware-Schreibkette in SQL/API: nur In-Memory-Prototyp (`HW-CHAIN-*`, 9/9 PASS); physischer Token, Nicht-Exportierbarkeit, Manipulationssicherheit, WebAuthn und produktive Integration: **NOT_RUN**.
- Browser-/PDF-/XSS-/Kryptolauf, produktive API/QR/WebAuthn, produktive Rechte/Netz/Deployment: **NOT_RUN**.
- Vollständige Last-/Soak-/Failover- und Crash-/Stromausfall-/verschlüsselte-Recovery-Prüfung: **NOT_RUN**. Der neue Core-Smoke-Test (`DYNAMIC-LOAD-40x4`, 40 Anträge/4 Worker) und historische synthetische Last-/Recovery-Läufe ersetzen diese nicht.
- Live-Rechtsquellenabruf und vollständige fachliche/rechtliche Abdeckung: **NOT_RUN**; offline Legal-Snapshots und statische Katalogprüfungen bleiben getrennt.

## 5. Nachweisdateien

- Aktuelle Harness: `tests/current_run/summary.json`, `tests/current_run/results.jsonl`.
- Laufregister ohne Addition überlappender Läufe: `results/run_register.json`.
- Testmatrix und offene Punkte: `results/test_matrix.csv`, `results/open_items.json`.
- Prototypen: `results/prototypes/`; Dokumentation: `documentation/PROTOTYPE_CATALOG_DE.md`.
- Quellen: `sources/official_sources.md`; historische Quellen: `sources/historical/QUELLENREGISTER.md`.

**Kein Merge, kein Push, keine Änderung historischer Migrationen oder Adrians Baseline, keine Produktivfreigabe.**
