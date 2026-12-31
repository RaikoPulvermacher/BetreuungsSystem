# APP-TPL-20261231 – Gemeinsame Anwendungsschablone / Shared application template

## Deutsch

**31.12.2026 · Phase 2B, experimentelle Vorbereitung der Phasen 3–5.** Basis `d34e6135502d81af6695dbed9c0d49828bce2290`. Eigenständiger Korrektur-/Entwicklungszweig. Keine Produktionsfreigabe.

### Entwicklung und Provenienz
- Nutzerin: zwei unabhängige Achsen (lokal ohne HTTP / HTTP; ohne KI / lokale KI / externe KI), ein gemeinsamer Sicherheitskern für mehrere Anwendungen.
- Arena.ai: zwei App-Labore mit fiktiven Anwendungsprototypen und SQL/HTTP-Nachweisen; unveränderte ZIPs in [original](../lab/application_template_20261231/original/). SHA-256:
  - `BetreuungsSystem_App_Prototypes_20261231.zip`: `043605628f963d587e01749047fff6ea7c40516d81a3b3179a6a24ebd5f9a3c7` (153/153 Manifestdateien; 154 ZIP-Einträge).
  - `BetreuungsSystem_App_Prototypes_API_20261231.zip`: `b077da36b0238e26402b7855752564302a051f1f5ce9f4404b361015a6be197b` (170/170 Manifestdateien; 171 ZIP-Einträge).
- Gegenprüfung: 15/15 tatsächlich importierte Python-Laborquellen und Tests sind als Git-Blobs identisch mit der Basis (keine Änderung). Arena berichtet 8/8 SQL-Proben im ersten Paket, 13/13 SQL-API-Smoke und 12/12 Live-Smoke im zweiten Paket. Das sind externe historische Nachweise, nicht erneut ausgeführte SQL-Tests. Beide Archive werden nur verwahrt, nicht automatisch ausgeführt.
- ChatGPT: [ausführbare neue Vorlage](../lab/application_template_20261231/README.md), gemeinsamer Service, lokale direkte Aufrufe, Loopback-HTTP-Adapter, Browser-UI, kontrollierte KI-Adapter. Keine Übernahme des alten SQL-Schreibpfads.

### Architektur und Sicherheitsgrenzen

| Ebene | Implementierter Prototyp |
|---|---|
| Anwendungszugriff | Dieselbe Service-Instanz für lokale Aufrufe und HTTP; Autorisierung serverseitig |
| Identität | Zufälliger Laborcode, synthetische Rollenauswahl; Session-Handle und erneute Sessionprüfung |
| Falländerung | Änderungsantrag, Bürobeurteilung, separate ausdrückliche Betreuerbestätigung, simulierte revisionsgebundene Einmalfreigabe |
| Assistenz | Aus, Offline-Regeln, Loopback-Modell oder optional OpenAI; niemals automatisch kostenpflichtiger Fallback |
| Daten | Fiktive In-Memory-Fixture; keine SQL-Verbindung, Persistenz oder Echtfalldaten |
| Module | Wiederverwendbare Vorlage für APP-P01–P06, keine Implementierungsbehauptung für die sechs vollständigen Anwendungen |

Der tatsächliche MySQL-Core bleibt maßgebliches Ziel. SQL-Adapter erst nach geschlossener Actor-/Sitzungsbindung, minimalen Rollen, Definer-/Deployment-Konzept und atomarer Kopplung von Freigabeverbrauch, Revision und Audit. Browser und KI erhalten keinen direkten DB-Zugriff. Das Labor signiert mit einem simulierten Schlüssel in der Fixture; kein Ersatz für echte Hardware. Lokaler direkter Python-Zugriff ist eine vertrauenswürdige Entwicklungsumgebung, keine Sicherheitsgrenze gegen beliebigen Python-Code.

### Befunde und Prüfungen
- **APP-TPL-001:** Arena-App-Registrierung eines verlorenen Schlüssels meldet nach Verlust erneut `active`, obwohl das Register widerrufen bleibt (in beiden ursprünglichen Paketen reproduziert). Neue Vorlage liest Status nur aus autoritativem Register; erneute Registrierung ist bewusst nicht als Route angeboten. Regression `test_key_loss_cannot_reactivate`. Originalfehler bleibt im unveränderten Archiv sichtbar; vollständige Wiederherstellungs-/Registrierungs-API bleibt offen.
- **APP-TPL-002:** Identität kommt aus serverseitigem Session-Handle, nicht aus Actor-Parametern; `test_local_complete_flow` und `test_http_complete_flow`. Dies behebt nicht den offenen SQL-Befund LAB001.
- Privilegiertes DDL/TRUNCATE (LAB003) und SQL-Atomarität offen; Architektur- und Implementierungsaufgaben, kein neuer SQL-Fix.
- Erster eigener Demoaufruf scheiterte mit `DECISION_INVALID` (falscher Parameter `approve` statt `approved`); neuer Demoaufruf PASS. Erstaufruf der Originaltests scheiterte wegen falschem Arbeitsverzeichnis/Python-Importpfad (4 Importfehler); mit identischem Originalcode im korrekten Verzeichnis 29/29 PASS. Kein Core-Fehler.
- **T-APP-TPL-01:** 12/12 PASS (Python 3.12, cryptography 50.0.0, 1,115 s); lokale und echte Loopback-HTTP-Kette, Fallgrenze, fremde Identität, Rollen, Revision, Replay, getrennte Bestätigung, Freigabeablauf, Verlust, Entwurfsisolation, KI-Grenze und Adapterantworten.
- **T-APP-TPL-02:** 29/29 Originaltests PASS, 2,223 s (unveränderte Laborquellen).
- **T-APP-TPL-03:** lokaler Demoaufruf PASS; Revision rev-1 → rev-2-fictional.
- **NOT_RUN:** echte OpenAI-Abrechnung/Antwort, laufendes Ollama/LM Studio, Browserinteraktion (HTML per HTTP geprüft), MySQL-Adapter, physische Hardware, echte Authentifizierung und Produktions-/Datenschutzabnahme. Keine API-Kosten.
- Rohprotokolle: [verification](../lab/application_template_20261231/verification/). CI wird separat ausgewertet, kein PASS vor tatsächlich abgeschlossenem Lauf.

### Offizielle technische Quellen (Gegenprüfung 31.12.2026)
- [OpenAI API Quickstart](https://developers.openai.com/api/docs/quickstart) – Responses API, serverseitiger API-Schlüssel.
- [Ollama OpenAI compatibility](https://docs.ollama.com/api/openai-compatibility) – kompatibler Chat-Completions-Endpunkt.
- [LM Studio OpenAI compatibility](https://lmstudio.ai/docs/developer/openai-compat) – lokaler kompatibler Endpunkt.

OpenAI-Option ist ein getrennt abrechenbarer Dienst, keine Voraussetzung für die Anwendung. Im Labor werden nur fest vorgegebene allgemeine Themen gesendet; `store:false` ersetzt keine Datenschutz-/Vertragsprüfung. Echte Betreuungsdaten dürfen nicht in diesen Versuchsaufbau gelangen.

## English

**31 December 2026 · Phase 2B, experimental preparation of phases 3–5.** Base commit above; separate development branch, no production approval. Two independent axes: local direct invocation or loopback HTTP; AI off, offline rules, local model or optional OpenAI. All use one application service; AI has no case data, tool calls or write rights. The model endpoint contracts use fixed generic topics only, explicit opt-in, no automatic paid fallback. The original Arena ZIPs remain byte-identical with SHA-256 and manifest counts above; 15/15 reused lab source/test Git blobs match the base. Arena SQL counts are historical external evidence, not new SQL runs.

The template uses synthetic memory records and simulated hardware, not MySQL, genuine identity proofing or physical devices. Role selection is intentionally available through a random lab code. Arbitrary Python code in the trusted local process is outside its security boundary. APP-P01–P06 are future consumers, not six completed applications. The SQL adapter requires actor/session binding, minimal SQL roles, controlled definers and atomic release/revision/audit; LAB001/LAB003 remain open.

APP-TPL-001: both original Arena app versions returned active on re-registering a lost key although registry status was revoked. New template reads authoritative status and exposes no re-registration route; regression verifies revocation and prevents re-login. Full replacement API is pending. APP-TPL-002: common service uses server-side session identity, tested locally and over HTTP; not a fix of SQL LAB001. First demo call failed due to wrong decision literal; corrected rerun passed. First original-test invocation had four import errors due to path; corrected invocation passed without modifying the lab.

Actual results: T-APP-TPL-01 12/12 PASS (1.115 s); T-APP-TPL-02 29/29 PASS (2.223 s); T-APP-TPL-03 demo PASS. Logs linked above. NOT_RUN: paid OpenAI call, live local model, interactive browser use, MySQL adapter, physical hardware, actual identity and production/privacy acceptance. No API cost. Official technical sources and integrity evidence above. No absolute security claim.


### CI-Nachtrag / CI follow-up (31.12.2026)

[Actions 53000016071](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53000016071), Commit `33c5095291c8e0b9ecd917977bdc7c6a9dedadaf`: **SUCCESS**. Job template: Abhängigkeiten installiert, 12 neue Tests, lokaler Demoaufruf und beide Archiv-SHA-256-Prüfungen erfolgreich (Schritte 4–7). 128 geschützte Git-Blobs unverändert. / Dependency setup, 12 tests, demo and both archive hash checks successful; 128 protected Git blobs unchanged. Documentation-only follow-up; no new SQL, hardware, provider or production test, draft PR #12 remains unmerged.


### 31.12.2026 – Integration in main / Main integration (APP-TPL-20261231)

[Pull Request #12](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/12) nach zwei erfolgreichen CI-Läufen zusammengeführt: [53000016071](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53000016071) und [53000125830](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53000125830). Geprüfter Head `8d8a39c08bb68a2a3d043491166e312183a3b2fe`, Merge `8eb3a3bc518f7c929218df4c5c08fb2bc9938aa5`. Git-Tree des Merge-Commits exakt identisch zum geprüften Head; 128/128 geschützte Dateien und beide Arena-ZIP-Blobs unverändert. CI-Nachweis: 12 neue Tests, lokaler Demoaufruf und Archiv-Hashprüfung erfolgreich. Kein separater Push-Testlauf auf diesem Merge-Commit beobachtet. Dieser Nachtrag ändert ausschließlich Dokumentation. SQL-Anbindung, echte Hardware und produktive Abnahme weiterhin NOT_RUN.

Merged after both successful CI runs; exact merge tree equals tested PR head, 128/128 protected files and both Arena ZIP blobs unchanged. The 12 new tests, local demo and archive hash checks passed. No separate post-merge push test observed. This follow-up changes documentation only; SQL adapter, physical hardware and production acceptance remain NOT_RUN.


## 31.12.2026 – APP-V2-20261231 / Parallel experimental integration

**31.12.2026 – APP-V2-20261231:** Phase 2B läuft; Phasen 3 und 4 sowie erste Teile von Phase 5 werden parallel experimentell umgesetzt. [Eigenständige Übergabe](UEBERGABE_20261231.md) mit Startanleitung, Schnittstellenvertrag, Modulstatus und Abnahmekriterien. Arena v2 byteidentisch archiviert; QR-Lesefreigabe, Büro-/Finanz-/Formularmetadaten in gemeinsamer Schablone integriert. 19/19 Schablonentests PASS. SQL-Spiegel bewusst nicht aktiviert; echte SQL-Atomarität, Hardware und QR-Geräteabnahme offen.

**31 Dec 2026 – APP-V2-20261231:** Phase 2B remains open; phases 3, 4 and initial parts of phase 5 proceed experimentally in parallel. [Standalone handover](UEBERGABE_20261231.md) with setup, interface contract, module status and acceptance gates. Arena v2 archive preserved byte-for-byte; QR read release, office/finance/form metadata integrated in the shared template. 19/19 template tests PASS. Unsafe SQL mirror excluded; SQL atomicity, actual hardware and QR device acceptance remain open.

APP-V2-001: revoked registration defect reproduced; no register route in shared lab. APP-V2-002: SQL failure/memory inconsistency reproduced; unsafe mirror excluded, SQL fix OPEN. APP-V2-003: one grant per request selected, replay/revocation tested. APP-V2-004: preview-only login kept out of shared service. Independent original checks 9/9 HTTP, 7/7 offline E2E + 1 NOT_RUN, 29/29 lab; integrated 19/19. Separate evidence, not summed. Historical migrations, baseline and original archives unchanged.


### 31.12.2026 – Integration und unabhängiger Nachtest / Main integration and retest

[PR #13](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/13) nach CI [53007256537](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53007256537) SUCCESS zusammengeführt. Geprüfter Head `b43636fb3a2c2ee86408b74f62dc58dc61bb3491`, Merge `8fbabc4dc33a82191f97f28585437a682a758ebb`. Main-Nachtest [53007379509](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53007379509) SUCCESS. Merge-Tree exakt identisch mit geprüftem PR-Tree. 130/130 bisher geschützte Dateien und Originalarchive unverändert; neues Arena-v2-ZIP als Git-Blob `702c5add629b2ea40def1382aec0ecaa831b1f6b` identisch mit Upload. Beide CI-Läufe: 19 Schablonentests, Demo, Archivprüfung und Original-Gegenproben erfolgreich. Dieser Nachtrag ist reine Dokumentation. Keine neue MySQL-, Hardware-, Live-KI- oder Produktivabnahme.

Merged after successful PR CI and repeated successful main push CI. Exact tested tree, 130 protected blobs unchanged, new archive byte-identical. Both runs passed template tests, demo, archive verification and original counterchecks. Documentation-only follow-up; no new SQL, hardware, live AI or production acceptance.
