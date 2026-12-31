# Projektübergabe / Independent development handover — 31.12.2026

## Deutsch

**Projektstand:** Phase 2B bleibt der laufende Core-Verifikationsstand. Phasen 3 (Backend/Schnittstellen), 4 (Authentifizierung/Autorisierung) und erste Teile der Phase 5 (Anwendungen) werden parallel experimentell bearbeitet. Kein Phasensprung, keine Produktivfreigabe. Die Abnahmekriterien der Phasen bleiben verbindlich. Diese Übergabe ist auch ohne Chatverlauf anwendbar.

### Einstieg und Arbeitsablauf

1. [README](../README.md) und [Roadmap](ROADMAP.md) lesen; [Projektstatus](PROJEKTSTATUS.md) enthält den Datenbankbestand und Nachweise.
2. [Anwendungsschablone](../lab/application_template_20261231/README.md) aus einem eigenen Git-Zweig ausführen; keine historischen Migrationen, Baseline oder Arena-Originaldateien ändern.
3. [Anwendungsmodule](ANWENDUNGSMODULE_20261231.md) und [Praxis-Roadmap](ROADMAP_BETREUUNGSPRAXIS.md) für Fachanforderungen lesen. APP-P01–P06 sind Modulziele, keine Behauptung vollständiger Produkte.
4. Eine neue Funktion ausschließlich über die gemeinsame Servicegrenze erweitern, Rollenzugriff, Fall-/Feldgrenze, Revision und Negativtests ergänzen. Neue SQL-Migrationen nur additiv. Originale unverändert ablegen; Befunde mit ID, Reproduktion, Status, Korrektur/Test und Einschränkung dokumentieren.
5. [Entwicklungshistorie](ENTWICKLUNGSHISTORIE.md) und [Testhistorie](TESTHISTORIE.md) fortführen; CI und Review vor Merge. Keine Produktivdaten in das Repository oder die Versuchsaufbauten.

### Phasen und tatsächlicher Status

| Phase | Ist-Stand | Offener nächster Schritt |
|---|---|---|
| 1 Fachmodell/Architektur | historisch abgeschlossen | Erweiterungen nachführen |
| 2A Datenbankbasis | historisch abgeschlossen | bewährte Basis bewahren |
| 2B Core-Verifikation | laufend; 27 Migrationen, 175 Core-Basistabellen und 846 Trigger aus bisheriger Live-Inventur | Actor-/Sessionbindung, Rollen/Definer, privilegiertes DDL, Transaktionen; erneute reale SQL-Prüfung |
| 3 Backend/Resolver | gemeinsame Python-Servicegrenze, direkte und Loopback-HTTP-Aufrufe; Arena-SQL-Prototyp als Referenz | persistenter atomarer Adapter und produktionsfähiges Backend |
| 4 Auth/Autorisierung | simulierte Sitzungen, Rollen, Fälle, QR-Lesefreigabe, revisionsgebundene simulierte Schreibfreigabe | echter Identitätsprovider, externe Gerätebeweise, echte Hardware/QR- und Netzabnahme |
| 5 Anwendungen | lokale Weboberfläche und sechs Modulansätze | getrennte produktfähige Anwendungen und vollständige Adrians Anforderungen |
| 6–7 | Planung/isolierte Ansätze | vollständige Formulare/Portal |
| 8–9 | offene Abnahme und Pilotfreigabe | kein Echtbetrieb, solange Gates fehlen |

Arena v2 berichtet **189 Tabellen** im separaten Versuch inkl. additiver Labortabellen, nicht 189 Core-Tabellen. Kein neuer Core-Tabellenbestand durch diese Integration.

### Kostenloser ausführbarer Einstieg

Python 3.12. Im Repo-Hauptverzeichnis:

```bash
cd lab/application_template_20261231
python -m pip install -r requirements.txt
python run.py demo
python -m unittest discover -s tests -v
python run.py serve
```

Browser: http://127.0.0.1:8765/ ; zufälligen Laborcode aus Terminal verwenden, Rolle wählen, beim Wechsel erneut eingeben. Nur synthetische Daten. Ohne HTTP: `run.py demo` oder Python `LocalAdapter`. Ohne KI: `BS_AI_MODE=off` beim Start der Weboberfläche; Regeln sind Standard. Lokale KI oder OpenAI optional und ausdrücklich freizugeben; Details in der Schablone. Keine Cloud-/API-Ausgaben im Test. Daten werden im Speicher gehalten und gehen beim Neustart verloren.

### Gemeinsame Schnittstelle (keine zweite Autorisierung)

`bs_template/service.py` ist Autorisierungs-/Anwendungsgrenze, `modules.py` enthält Arena-v2-Funktionen; `transport.py` bietet lokale direkte und HTTP-Aufrufe. `POST /api/login` erwartet `role`, `code` (nur Labor); `POST /api/action` erwartet Bearer-Handle und JSON `action`, `data`. Kein Client-/KI-Zugriff auf MySQL. Keine Rolle oder Actor-ID im Action-Body als Autorisierungsquelle. HTTP bindet nur Loopback.

| Modul | Aktionen im gemeinsamen Service | Zustand |
|---|---|---|
| APP-P01 Schlüssel | key_status, key_loss | Registerstatus, Verlust und Sperre simuliert; keine Neu-/Ersatzregistrierung als Route |
| APP-P02 Betreuer | read, issue, apply, audit_status | getrennte revisionsgebundene Freigabe und ausdrückliche simulierte Bestätigung |
| APP-P03 Betreute | read, propose, qr_request, qr_redeem, qr_revoke | Änderungsantrag, Einwilligung und QR-Lesefreigabe simuliert |
| APP-P04 Büro | decide, office_overview, qr_approve | Prüfung/Entscheidung, fiktive Übersicht |
| APP-P05 Finanzen | finance | fallgebundene fiktive Lesedaten; keine Zahlung |
| APP-P06 Formulare | forms | fiktive Metadaten; keine echte Form-/Rechtsprüfung |
| F4 Assistenz | assistant, save_draft, list_drafts | Beratung/Entwurf getrennt vom Core, Regeln/optional lokales Modell oder OpenAI |

QR-Ablauf: Client `qr_request` mit `case_id`, `fields` (address/phone) und `confirm=SIMULATED_DISCLOSURE_CONSENT`; Büro `qr_approve` mit `request_id`; Client `qr_redeem` mit `grant_id`, `raw_reference`. Eine Genehmigung je Antrag und eine Einlösung je Grant. `qr_revoke` mit `request_id` widerruft die konkrete Einwilligung und Freigabe. Andere Einwilligung desselben Zwecks darf sie nicht ersetzen. Der Gerätebeweis wird in der Fixture simuliert, die Referenz ist kein QR-Bild. Keine tatsächliche rechtliche Einwilligungs-/Identitätsprüfung.

### Belege und Grenzen

- [Arena-v2-Paket unverändert](../lab/application_template_20261231/original/BetreuungsSystem_App_Prototypes_API_20261231%282%29.zip), 465.687 Bytes, SHA-256 `da52bfc46b3ffe20ffc98690abe7743e59fe65e0b4852ca5d7c9c23e8e295b04`. 175 ZIP-Einträge, 174/174 Manifest, 42/42 Referenzmigrationen/Laborquellen identisch mit Core-Basis `b3833059046f614d29bc6e71b7ff609471fd59c4`.
- Externe Arena-Berichte: 9/9 HTTP, 20/20 SQL-Smoke, 19/19 Live, 8/8 E2E, 29/29 Security-Lab. Nicht mit eigenen Ergebnissen addieren.
- Eigene Wiederholung: 9/9 HTTP, 7/7 Offline-E2E (1 SQL NOT_RUN), 29/29 Originaltests. Lokale Umgebung Python 3.12, cryptography 50.0.0; PyMySQL Import-Stub blockiert bewusst SQL; nicht die exakte Arena-Abhängigkeitsversion. [Protokolle](../lab/application_template_20261231/verification/arena_v2/).
- Integrierte Schablone: 19/19 PASS (12 alte + 7 neue), lokaler Demoaufruf PASS, echte Loopback-HTTP-Kette getestet. `verification/arena_v2/verify_archive.py` prüft Archiv/Manifest und Referenzen offline; `countercheck_original.py` reproduziert Originalbefunde mit gesperrtem SQL und Mock. Keine live MySQL-/Provider-/Hardware-/Browserinteraktions-Abnahme.
- APP-V2-001: Original reproduziert — wiederholte Registrierung nach Verlust liefert active, Register bleibt revoked, Mock-SQL-Spiegel active andererseits. Gemeinsame Schablone zeigt autoritativen Status und bietet keine Registerroute; Regression test_register_route_not_exposed. Vollständige Ersatzschlüsselregistrierung bleibt offen.
- APP-V2-002: Original reproduziert — synthetischer SQL-Fehler nach In-Memory-Apply belässt Proposal applied und Revision geändert. Unsichere Spiegelung bewusst nicht übernommen, kein SQL-Adapter aktiv. Echte Behebung der SQL-Atomarität offen und verbindlicher Gate; nicht als korrigierte DB melden.
- APP-V2-003: Original reproduziert — zwei verschiedene Grants je Antrag, beide einlösbar. Architekturentscheidung für diesen Prototyp: maximal ein Grant je Antrag; wirksam in beiden Transporten; Widerruf erzwingt neuen Antrag. Keine Behauptung eines produktiven Sicherheitsvorfalls.
- APP-V2-004: Original startet für Arena-Vorschau standardmäßig auf 0.0.0.0 mit frei wählbarem Rollenlogin; ausschließlich Labor. Gemeinsame Vorlage behält zufälligen Laborcode und Loopback-Bindung/Origin-Prüfung. Kein echtes Login.
- LAB001 Actor-/Sessionbindung und LAB003 privilegierter DDL/TRUNCATE-Pfad bleiben offen. Audit-Persistenz, minimale Rollen und kontrollierte Definer sind Pflicht. In-Memory-Audit ist keine produktive unveränderbare Historie.

### Priorisierte nächste Schritte mit Abnahmebedingungen

1. **SQL-01 / Phase 2B+3:** Additiven SQL-Adapter konzipieren, verbindliche DB-seitige Actor-/Session-Bindung, keine freie p_actor-Identität, minimale Rechte und kontrollierte Definer. Atomare Transaktion aus Freigabeverbrauch + erwarteter Revision + kanonischem Ereignis + Audit; eindeutige IDs für mehrere Änderungen, idempotenter Retry und Rollback bei gezielten Fehlern. Neue Tests: fremder Actor, widerrufene Sitzung, stale revision, konkurrierende Writer, Fehler zwischen jedem Schreibschritt, Wiederholung, privilegierte DDL-Grenze. Erst nach realem isolierten MySQL-PASS ins aktive Backend.
2. **QR-01 / Phase 4:** echtes QR-Bild aus opaker Referenz erzeugen, getrennte Login-/Lese-/Schreibarten, Browser-/Telefon- und unabhängiger Gerätebesitznachweis, Abläufe bei Verlust, Widerruf, Ablauf und Weiterleitung testen. Keine Daten im QR selbst. Vorhandenes Labor ist Ausgangspunkt, kein physischer Nachweis.
3. **APP-01 / Phase 5:** erste separate Web-App aus gemeinsamer Vorlage (z.B. Schlüsselverwaltung oder Betreutenportal), Fachanforderungen und tatsächliche Test-IDs zuordnen. Weitere Module nutzen dieselbe API/Servicegrenze, nicht direkten Datenbankzugriff.
4. **SEC-01 / Phase 8:** echte Hardware, Speicher-/Backup-Verschlüsselung, Deployment/Netz, Rechte, Recovery und produktive Abnahme mit Fachverantwortlichen. Kein Produktivbetrieb vorher.

## English

**Current baseline: Phase 2B remains open for database verification; phases 3 (backend/interfaces), 4 (authentication/authorization) and parts of 5 (applications) progress experimentally in parallel.** No phase gate has been waived. Read the README, roadmap, status, module plan and practice roadmap linked above; start work in a separate branch, preserve historical migrations and original evidence; update test/development history and review CI before merge. This handover is standalone, no conversation is required.

Core inventory remains 27 migrations, 175 base tables and 846 triggers from the prior live inventory. Arena v2 separately reported 189 tables including its experimental additive tables; not a new core inventory. The executable shared Python service and loopback HTTP/UI provide synthetic key status/loss, guardian write release, client amendment and QR read release, office review, read-only finance and form metadata. APP-P01–P06 are partial prototypes, not six completed applications. Commands and action contract above. Default rule-based assistance is offline; AI off/local/OpenAI independently configurable, no paid calls in tests. No SQL write adapter, real identity provider, physical hardware, actual QR renderer or production approval. All lab data reset at restart.

Original archive is preserved byte-for-byte; SHA-256 and 174/174 manifest checks, 42/42 reference files match the checked base. External Arena counts above are not added to independent runs. Independently repeated 9/9 HTTP, 7/7 offline E2E (1 SQL NOT_RUN), 29/29 original security tests with Python 3.12, cryptography 50.0.0 and SQL-blocking import stub; not the exact Arena dependency versions. Integrated template 19/19 PASS including local and real loopback HTTP parity; demo PASS. Archive verification and reproducible original countercheck scripts provided. No new SQL, live provider, physical device, interactive browser or production acceptance test.

APP-V2-001 original revoked key inconsistency reproduced; shared template denies re-registration and uses authoritative status. Replacement lifecycle API pending. APP-V2-002 original SQL failure/memory divergence reproduced using an intentionally failing mock; unsafe mirror excluded from active service, atomic SQL transaction fix remains OPEN. APP-V2-003 original multiple approvals reproduced; explicit lab design decision: one grant per request, one redemption, revoke or create a new request. APP-V2-004 original preview exposes role-selection login on all interfaces; the shared template retains random lab code and loopback/origin restriction. LAB001 and LAB003 remain open.

Next gates: SQL-01 real isolated MySQL tests with session/actor binding, least privilege and controlled definers, unique change IDs, atomic release/revision/audit, failure rollback/parallel/retry testing; QR-01 actual QR renderer and independent client device/browser/phone proof, revocation/replay/expiry; APP-01 a first separate app based on the shared template and traceable practice requirements; SEC-01 real hardware, storage/backups, network, recovery and formal production acceptance. The data model is the target authority; no direct UI or AI SQL access.


### 31.12.2026 – Integration und unabhängiger Nachtest / Main integration and retest

[PR #13](https://github.com/RaikoPulvermacher/BetreuungsSystem/pull/13) nach CI [53007256537](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53007256537) SUCCESS zusammengeführt. Geprüfter Head `b43636fb3a2c2ee86408b74f62dc58dc61bb3491`, Merge `8fbabc4dc33a82191f97f28585437a682a758ebb`. Main-Nachtest [53007379509](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/53007379509) SUCCESS. Merge-Tree exakt identisch mit geprüftem PR-Tree. 130/130 bisher geschützte Dateien und Originalarchive unverändert; neues Arena-v2-ZIP als Git-Blob `702c5add629b2ea40def1382aec0ecaa831b1f6b` identisch mit Upload. Beide CI-Läufe: 19 Schablonentests, Demo, Archivprüfung und Original-Gegenproben erfolgreich. Dieser Nachtrag ist reine Dokumentation. Keine neue MySQL-, Hardware-, Live-KI- oder Produktivabnahme.

Merged after successful PR CI and repeated successful main push CI. Exact tested tree, 130 protected blobs unchanged, new archive byte-identical. Both runs passed template tests, demo, archive verification and original counterchecks. Documentation-only follow-up; no new SQL, hardware, live AI or production acceptance.
