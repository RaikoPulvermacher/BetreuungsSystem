# Externes Review und Korrekturen / External review and corrective actions – 31.12.2026

Basis / baseline: [fc092442](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/fc092442fc0afa9067932e00f6bff37176a62a07).
Quelle / source: Arena.ai Agent Mode, Review 31.12.2026 (Phase 2/2B), bereitgestellt von Destiny Rai-Ko Pulvermacher; Gegenprüfung und technische Umsetzung: ChatGPT. Zielzweig / target branch: `fix/arena-review-20261231`. Keine Produktivfreigabe / no production approval.

## Deutsch

### Bestätigte Befunde und Korrekturen

| ID | Ursprung und Ursache | Korrektur / Nachweis | Status |
| --- | --- | --- | --- |
| REV-20261231-001 | Arena.ai: `db_preflight.py`, Zugriff auf letzte Zeile leerer Ausgabe; reproduzierter IndexError für check/candidate. | Beide Pfade nutzen gemeinsame kontrollierte Ergebnisprüfung; fehlende Ausgabe → E016, nicht-null Exitcode bleibt erhalten. Regression: leer/Whitespace, PASS, FAIL, nativer Fehler. | Lokal bestanden |
| REV-20261231-002 | Gegenprüfung: fehlende Antrags-/Kommunikationsdaten unterdrückten gemeldete Notlage; unbekannte Tatsachen erschienen wie normale Priorität. | Bestätigte Versorgungslücke → urgent, mögliche → high, fehlende Fakten explizit markieren und zur menschlichen Prüfung aussteuern; keine automatische Rechtsentscheidung, kein Entwurf ohne Voraussetzungen. | Lokal bestanden |
| REV-20261231-003 | Gegenprüfung: `audit_log` besitzt in 024 FK/Unique-Guards, aber keine DML-Unveränderlichkeit. | Additive Migration 027 ergänzt zwei Trigger, registriert nur neue Objekte, E012 bei UPDATE/DELETE. Regression prüft INSERT, UPDATE, DELETE, unveränderte Zeile und Integritätsmanifest. | Implementiert; MySQL-CI erforderlich |
| REV-20261231-004 | Arena.ai: Live-XML ohne erwarteten Hash; wiederholt extrahierter verschachtelter Text erst nach vollständiger Sammlung begrenzt. | Optionaler vertrauenswürdiger SHA-256-Pin der entpackten XML-Bytes, Mismatch vor Parsing/Import ablehnen; kumulatives 32-MiB-Textlimit vor Speicherung jedes Knotens. Ungepinnter isolierter Live-Probe bleibt ausdrücklich möglich (kein Echtheitsnachweis). | Lokal bestanden |
| REV-20261231-005 | Arena.ai: PDF-Prüfung nur ausgewählter Oberflächenobjekte; Gegenprüfung: zwischen Hashprüfung und Kopieren konnten sich Quelldaten ändern. | Zyklensichere Traversierung erreichbarer PDF-Dictionaries, zusätzliche Sperrindikatoren, Objektlimit; exakt geprüfte Bytes schreiben. Keine Freigabe, keine PDF-Sanitizer-Garantie. | Synthetische lokale PDF-Tests bestanden |
| REV-20261231-006 | Arena.ai: fehlende gezielte Tests, unvollständige CI-Pfadfilter, pypdf nicht gepinnt. | Neue Regressionstests, CI-Filter für scripts/tests/api/forms/baseline, explizite pypdf-Version 6.21.4 (lokal installierte Version). | Lokale Tests und YAML-Parse bestanden; CI erforderlich |
| REV-20261231-007 | Arena.ai: veraltetes MYSQL_PWD. | CI nutzt nur für die isolierte Testdatenbank eine private Client-Konfigurationsdatei (chmod 600); keine produktiven Zugangsdaten. | CI erforderlich |

### Widerlegte oder zu relativierende Befunde

- Sprache: [015](../database/migrations/015_dynamic_locales.sql) Zeilen 14–20 ersetzt DE/EN-ENUM durch FK auf `supported_locales`. [Test](../tests/mysql/test_locales.py). API-Lokalisierung bleibt separat offen.
- Nebenläufigkeit: [QR](../tests/mysql/test_qr_references.py) Zeilen 68–72 und [Signatur](../tests/mysql/test_signature_release.py) Zeilen 60–64 testen echte parallele Einlösung. Weitere konkurrierende Domänen fehlen.
- Benchmark vorhanden: [Workflow](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52159025369), [Dokumentation](TRIGGER_BENCHMARK.md); nicht Bestandteil der regulären CI, keine produktive Lastmessung.
- Browser-Test vorhanden: [Workflow](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227); separater Testzweig, keine flächendeckende Browser-CI.
- MySQL-Notfallvorschau vorhanden: [Test](../tests/mysql/test_legal_xml.py) Zeilen 100–108, [Originalquellen](../tests/mysql/test_legal_snapshots.py) Zeilen 59–70.
- Archivierte XML-Pins vorhanden: [Replay](../tests/mysql/test_legal_snapshots.py) Zeilen 20–38 prüft Archiv- und XML-Hash gegen Manifest. Live-Pin ist neu; Quelle und Rechtsgültigkeit bleiben getrennt.
- 024 muss nicht regeneriert werden: [025](../database/migrations/025_legal_xml_foundation.sql) Zeilen 593–605, [026](../database/migrations/026_signature_release.sql) Zeilen 311–319, nun 027. Bestehende Registrierung bleibt intakt.
- Snapshot-Hash: [002](../database/migrations/002_confirmed_history.sql) Zeilen 45–46 ausdrücklich DB-interner Hash, keine externe kanonische Signatur.
- UTC: u.a. `db_preflight.py` setzt UTC; MySQL TIMESTAMP speichert UTC. Produktionsverbindungen müssen noch verbindlich konfiguriert werden.
- Baseline B-002 und PDF-Hinweise: [historische Fassung](../baseline/sozialhilfe-assistent-2.0/README.md), [bekanntes Problem](PROBLEMBESCHREIBUNG.md). Adrians Original bleibt byteidentisch erhalten, keine produktive Nutzung. Neue UI darf keine Falldaten in Such-URLs übertragen und muss sicheres Exportkonzept umsetzen.
- API: `expected_sequence_no` entspricht fachlich `p_expected_seq`; kein Nachweis funktionierender API. Bearer-Auth ist nur Entwurf. Keine ungeprüfte Implementierung.
- Branches: Test- und Benchmarkzweige sind reproduzierbare Nachweise; allein ihre Existenz ist kein Fehler.

### Offene Architektur- und Abnahmeentscheidungen (nicht als behoben ausgeben)

| Thema | Entscheidung/Restarbeit |
| --- | --- |
| Authentifizierung, Sitzungen, Actor-Bindung, SQL-GRANTs | Sicherheitsblocker; Rollen, Identitäts- und Schlüsselmodell abstimmen. Keine frei übergebene Benutzer-ID als Authentifizierung. |
| Audit und Aufbewahrung | 027 schützt normale DML, nicht privilegiertes DDL/TRUNCATE, Backup-Retention oder Löschpflichten. Fachlich abgestimmtes Archiv-/Löschverfahren, minimaler Auditinhalt, Wiederherstellung und Rechte erforderlich. IP und Vorher/Nachher nicht pauschal speichern. |
| Berechtigungszeitfenster, Snapshot-JSON | Überlappungsregeln, fachliche Schemas und Versionierung festlegen. Hash-Kanonizität nur bei externem/mehrsystemigem Vergleich erforderlich. |
| Migrationen, Betrieb | Persistenter Migrations-Runner mit Checksummen, Restore, Serverkonfiguration, UTC für alle Verbindungen, sichere Dienstzugänge; Docker ist optional. |
| Rechtsdaten | Aktualität, Normgültigkeit und freigegebene Regeln fachlich prüfen; Doppel-Parsing ist bewusste Sicherheitsprüfung. SQL-Fehlerzeilenzuordnung bleibt best-effort mit E016-Fallback. |
| PDF | Strikter Parsermodus und Kompatibilität aller amtlichen Originale nachtesten; externe URI-Aktionen nach wie vor möglich, nicht ausführen. Storage-Referenzmodell gemeinsam festlegen; absolute Pfade aktuell nicht ersetzt. |
| API / Tests | Error-Schema, Pagination, Idempotenz, Rate-Limits, Prompt-Injection-Schutz, Contract-/breitere Parallelitäts- und Lasttests. API-Draft nicht mit implementierter Schicht gleichsetzen. |
| DX | Generierung stabiler Feldcodes und Upgrade-/Drift-Tests, SECURITY.md/CONTRIBUTING bei Bedarf, Lizenz/SPDX und Infrastruktur abstimmen. |

### Testnachweis

Vorher: 10 neue Tests gegen den Ausgangscode: 3 erfolgreich, 2 Assertion-Fehler, 5 Exceptions (darunter fehlende neu vorgesehene Funktionen). Zwei konkret reproduzierte Fehler sind nicht mit drei fehlenden neuen Funktionen zu verwechseln.
Nachher: 11/11 Review-Regressionstests, 5/5 bestehende XML-Tests; Python 3.12.16, pypdf 6.21.4. Synthetische PDF-Dateien, kein Netzwerkzugriff. YAML-Parse und Python-Kompilierung erfolgreich. Kein lokaler MySQL-Server, keine lokale SQL-/Browser-Produktivprüfung. GitHub-CI-Ergebnis siehe ergänzenden Testhistorieneintrag, sobald verfügbar. Keine Übernahme in main.

## English

### Confirmed findings and corrective actions

| ID | Origin/cause | Fix and evidence | Status |
| --- | --- | --- | --- |
| REV-20261231-001 | Arena.ai: empty MySQL output indexed at -1; reproduced IndexError in check/candidate. | Shared controlled result check; missing result emits E016, nonzero native exit retained. Regression checks missing/whitespace, PASS, FAIL and native error. | Local pass |
| REV-20261231-002 | Counter-review: missing application/communication context suppressed reported emergency. | Confirmed supply gap → urgent; potential emergency → high; incomplete facts explicitly marked for human review, no automated legal decision/draft without prerequisites. | Local pass |
| REV-20261231-003 | Counter-review: 024 audit guards check FK/unique settings but allow UPDATE/DELETE. | Additive 027 introduces two append-only DML guards, registers only new triggers, E012. Regression checks insert, rejection, preserved row and manifest. | Implemented; MySQL CI required |
| REV-20261231-004 | Arena.ai: no expected hash for live XML; nested text budget checked after accumulation. | Optional trusted SHA-256 of exact unwrapped XML, reject mismatch before parsing/import; cumulative 32 MiB retained-text budget. Unpinned isolated source discovery still permitted, not certification. | Local pass |
| REV-20261231-005 | Arena.ai: limited active-content checks; counter-review: source could change between inspection and copying. | Cycle-safe reachable dictionary screening, additional indicators, object limit; persist exactly the verified bytes. Not a sanitizer or approval. | Synthetic PDF local pass |
| REV-20261231-006 | Arena.ai: missing targeted tests, CI filters and dependency pin. | Regression suite, expanded CI triggers, pypdf 6.21.4 pin as locally installed. | Local pass; CI required |
| REV-20261231-007 | Arena.ai: deprecated MYSQL_PWD. | Private chmod-600 disposable CI MySQL client configuration instead; no production credential. | CI required |

### Refuted / qualified findings with evidence

- Locales are dynamic since [015](../database/migrations/015_dynamic_locales.sql), lines 14–20; [locale tests](../tests/mysql/test_locales.py). API locale support still pending.
- Real concurrency tests exist: [QR](../tests/mysql/test_qr_references.py) 68–72 and [signature](../tests/mysql/test_signature_release.py) 60–64. Broader concurrency coverage remains pending.
- Successful [benchmark](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52159025369) and [browser test](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227) ran on separate branches; not general regular CI or production load verification.
- DB preview tests exist in [legal XML](../tests/mysql/test_legal_xml.py) 100–108 and [snapshot replay](../tests/mysql/test_legal_snapshots.py) 59–70; archived XML/ZIP hash pins are verified in the latter at 20–38.
- 024 need not be regenerated: [025](../database/migrations/025_legal_xml_foundation.sql) 593–605, [026](../database/migrations/026_signature_release.sql) 311–319, and new 027 register additive objects.
- [002](../database/migrations/002_confirmed_history.sql) 45–46 expressly defines DB-local hash, not external canonical signature. UTC is used by scripts and timestamp storage; production connection policy remains open.
- B-002 and PDF observations concern [Adrian's immutable historical baseline](../baseline/sozialhilfe-assistent-2.0/README.md) with an [already documented issue](PROBLEMBESCHREIBUNG.md). Preserve original bytes; future UI must not leak case details into URLs and needs secure export.
- API expected_sequence_no conceptually maps to p_expected_seq; bearer auth is a draft. No implemented API is implied. Test branches retain reproducible historical evidence.

### Open design/acceptance decisions

Actor/session binding, service roles and GRANTs, audit retention/deletion and privileged DDL protection, backup/restore, key and identity design, permission-window policy, domain/versioned JSON schemas, external canonical hashes, migration ledger/checksums, connection UTC, source/legal applicability, strict PDF compatibility with all official originals and remote URI policy, storage resolver, API errors/pagination/idempotency/rate limits/prompt-injection/contract coverage, generation of stable field codes and patch-upgrade drift tests, dependency and infrastructure policies. These are not claimed fixed. Docker and licensing conventions are decisions rather than runtime defects. Current double XML parsing is intentional security validation; native-error line mapping is best effort with E016 fallback. Audit IP/before-after logging is not an automatic requirement; minimize sensitive data.

### Actual test evidence

Before: 10 new tests on baseline: 3 passes, 2 assertions failed, 5 errors (including missing newly proposed interfaces); not seven distinct confirmed bugs.
After: 11/11 review regressions and 5/5 existing XML tests passed; Python 3.12.16, pypdf 6.21.4, synthetic PDFs. YAML parse and Python compile passed. No local MySQL server, no new local SQL/browser test. GitHub CI outcome to be recorded in test history once available. No main merge.

## CI-Nachtrag / CI follow-up – 31.12.2026

**Workflow #123: SUCCESS** — [Run 52914130139](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52914130139) · [Original-Joblog 163818380594](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52914130139/job/163818380594) · getesteter Commit / tested commit [c34b71e](https://github.com/RaikoPulvermacher/BetreuungsSystem/commit/c34b71e484c53a75382e46a73b9edbd52314e560). MySQL 8.4.13; pypdf 6.21.4 in CI installiert / installed in CI. Zeiten / timestamps: Europe/Berlin (MEZ/CET, UTC+01:00).

| Zeit / Time MEZ | Nachweis / Evidence | Ergebnis / Result |
| --- | --- | --- |
| 07:13:54 | 11 Review-Regressionstests / review regressions | PASS |
| 07:14:00–07:14:56 | SQL 001–024, Konsistenz und Diagnostik / consistency and diagnostics; 5 XML-Tests | PASS |
| 07:16:18 | Migration 025 und MySQL-Rechtsdaten-Tests / legal foundation | PASS |
| 07:17:46 | Archivierte amtliche Originalquellen / archived originals replay | PASS |
| 07:18:16 | Migration 026 und Signaturtests / signature tests | PASS |
| 07:18:37 | REV-20261231-003: INSERT akzeptiert; UPDATE/DELETE abgelehnt; ursprünglicher Datensatz und registriertes Schema intakt / insert accepted; update/delete rejected; old record and registered schema intact | PASS |
| 07:18:41 | Abschließende Tiefenprüfung / final deep check: `PASS 175 1870 0` | PASS |
| 07:18:43 | Workflow beendet / job completed | SUCCESS |

Der Live-Netzwerkprobe-Schritt wurde planmäßig übersprungen (nur bei workflow_dispatch); keine neue Browser- oder Produktivabnahme. / Live-network probe was intentionally skipped (workflow_dispatch only); no new browser or production acceptance. Die vorher dokumentierten offenen CI-Status sind historische Zwischenstände, jetzt durch diesen Nachweis ersetzt. / Prior pending CI statuses are historical intermediate states now superseded by this evidence. Historische Migrationen 001–026 und beide Baseline-Dateien wurden anhand der Git-Blob-IDs byteidentisch verifiziert; main bleibt unverändert. / Historical migrations and both baseline files verified byte-identical by Git blob IDs; main remains unchanged. Dieser Nachtrag ändert ausschließlich Dokumentation. / This follow-up changes documentation only.
