# Parallele modulare Anwendungen / Parallel modular application development

**31.12.2026 · Entscheidung der Projektverantwortlichen / owner decision:** Das zentrale Sicherheitsfundament hat Vorrang. Getrennte Anwendungsprototypen dürfen parallel entworfen, mit fiktiven Daten umgesetzt und getestet werden; produktive Anbindung erst nach Freigabe der verbindlichen Autorisierungskette. Dies ergänzt die Bottom-up-Roadmap, ersetzt keine Abnahmegrenze. Kein neues App-Produkt ist in diesem Dokumentationsstand implementiert.

## Deutsch

### Architektur und Grenzen

```mermaid
flowchart TD
 BP[Betreuerportal] --> API[Zentrale autorisierte API]
 AP[Betreuten-App] --> API
 BO[Büroverwaltung] --> API
 FI[Finanzen] --> API
 FO[Formulare] --> API
 KE[Schlüsselverwaltung] --> API
 API --> AUTH[Identität + Sitzung + Fall + Modul + konkrete Freigabe]
 AUTH --> DB[MySQL Core / verbindliche Daten]
 LAB[Isoliertes Sicherheitslabor / fiktive Daten] -. Prototypen und Regressionen .-> AUTH
```

- Eine gemeinsame verbindliche Datenquelle; keine unabhängigen produktiven Kopien von Stammdaten in Modulen.
- Jede Anwendung hat ihre eigene Oberfläche und fachliche Logik. Kein direkter SQL-Zugriff durch Browser, App oder KI; kein Endnutzer-Root und keine alternative Schreibroute.
- Einheitliche Identitäts-, Sitzungs-, Organisations-, Fall-, Objekt-, Feld-, Modul- und Routinenautorisierung; deny by default; bei jeder Operation erneut aktuelle Rechte und Revision prüfen.
- Autorisiertes Lesen ohne physische Schreibfreigabe. Geschützte Änderungen nur mit konkreter kryptografischer Hardwarebestätigung und erforderlicher fachlicher Entscheidung. Vorschlags-/Nachrichten-/Auditdienste erhalten getrennte minimale Rechte.
- Offline-Modelle und Adapter nutzen ausschließlich fiktive Daten, Testidentitäten und Testschlüssel. Keine Simulationsfreigabe als Produktionsberechtigung verwenden.
- Technische Adminrolle und fachliche Betreuerrolle getrennt halten. Hardwarestandard, reale Session-/Actorbindung sowie SQL-Dienstrechte bleiben offen. Die Python-Laborlogik ist kein Netzwerkdienst, keine Produktiv-API und kein Datenbank-Guard.
- Gemeinsame Schnittstellenverträge versionieren; neue Module über kontrollierte fachliche API-Routen, keine generischen ungeprüften SQL-Pfade.

### Entwicklungsaufgaben (APP-P Kennungen: Planung, keine reservierten Migrationen)

| ID | Separater Prototyp | Kern-/Sicherheitsabhängigkeiten | Status |
|---|---|---|---|
| APP-P01 | Schlüsselverwaltung | DB-06, F16: Haupt-/Ersatzschlüssel, Registrierung, Verlust, Rotation, Widerruf, Audit | Python-Lebenszyklusprototyp getestet; UI geplant |
| APP-P02 | Betreuerportal | Fall-/Modulrechte, F15/F16, atomare Änderung, Ausgangsrevision, Protokollierung | Planung |
| APP-P03 | Betreuten-App / Web | F13/F14/F15, Konto-/Gerätebindung, QR-Login getrennt von 60-Minuten-Freigabe, Vorschläge | Planung |
| APP-P04 | Büroverwaltung | Autorisierte Konto-/Modul-/Fallverwaltung, F19, getrennte Rollen | Planung |
| APP-P05 | Finanzverwaltung | Fachliche Finanzprotokolle, Fallrechte, Quellen-/Aktualitätsnachweis; keine automatische Auszahlung | SQL-Grundlagen vorhanden; UI geplant |
| APP-P06 | Behörden-/Formularverwaltung | DB-10/11, Quellen-/Versions-/Feldmapping, Datenschutz, Freigaben | Grundlagen/Quellenkandidaten vorhanden; UI geplant |

Keine feste Reihenfolge oder Fertigstellungstermine für die Prototyp-UIs festgelegt. APP-P01 dient als möglicher erster isolierter Anwendungstest, nicht als Freigabe der Hardwareentscheidung. Fachlich neue Anforderungen sind abzustimmen.

### Gemeinsame Prüf- und Freigabegrenzen

1. Testadapter: isolierte fiktive Testidentitäten, simulierter Dongle, keine Produktivdaten oder Produktionsschnittstellen; erwartete Ablehnungen protokollieren.
2. Zentrale API als verbindlicher Vertrag und Actorbindung (LAB-20261231-001); Rechteprüfungen in realer SQL-/API-Transaktion, minimale Dienstrechte und Negativtests über alternative Modulpfade.
3. Freigabeoperationen atomar und einmalig, Versionskonflikte, Ablauf, Widerruf, Schlüsselrotation, falsche Identität und Mehrfachverbrauch testen.
4. Zugriff auf fremde Fälle/Objekte, deaktivierte Module, Suche/Export/Dateien, QR-Weiterleitung und KI-Schreibversuche abweisen; fachliche Tests je Modul.
5. Produktivbetrieb erst nach realer Hardware-/Geräte-/Netzwerk-/API-Abnahme, SEC-01–18, Wiederherstellung sowie fachlicher und Datenschutzprüfung. Eine erfolgreiche Simulation beweist nicht absolute Sicherheit.

### Umsetzung und Chronik

PR #4 importiert die unabhängigen Prototypen und Nachweise ohne Produktionsverbindung. DB-04, DB-06, DB-07 bleiben Phase-2B-Arbeitspakete für additive Datenbankgrundlagen. Phase 3/4 bleibt formale API-/Sicherheitsimplementierung. Phase 5–7 können als isolierte Prototypen vorbereitet werden. Phase 8–9 bleiben Freigabegrenzen. Status und Prüfnachweise siehe [Projektstatus](PROJEKTSTATUS.md), [Labor](SICHERHEITSLABOR_20261231.md), [Sicherheitsanforderungen](SICHERHEIT.md).

**31.12.2026 – APP-TPL-20261231:** Ausführbare gemeinsame [Anwendungsschablone](ANWENDUNGSSCHABLONE_20261231.md): lokaler Aufruf ohne HTTP oder Loopback-HTTP; KI aus, Offline-Regeln, lokales Modell oder optional OpenAI. 12/12 neue Tests und 29/29 Original-Labortests bestanden; keine SQL-, Hardware- oder Produktivabnahme. Beide Arena-App-Archive unverändert erhalten.

**31.12.2026 – APP-V2-20261231:** Phase 2B läuft; Phasen 3 und 4 sowie erste Teile von Phase 5 werden parallel experimentell umgesetzt. [Eigenständige Übergabe](UEBERGABE_20261231.md) mit Startanleitung, Schnittstellenvertrag, Modulstatus und Abnahmekriterien. Arena v2 byteidentisch archiviert; QR-Lesefreigabe, Büro-/Finanz-/Formularmetadaten in gemeinsamer Schablone integriert. 19/19 Schablonentests PASS. SQL-Spiegel bewusst nicht aktiviert; echte SQL-Atomarität, Hardware und QR-Geräteabnahme offen.

## English

The owner prioritizes central security. Independent application prototypes may be developed in parallel using synthetic data, simulated keys and sandbox adapters; no production connection before central authorization is implemented and accepted. This supplements the bottom-up roadmap without waiving release gates. The architecture uses one authoritative database, a versioned API and a shared identity/session/organization/case/module/object/field/operation authorization chain, deny by default. No direct SQL access from end users, browsers, app or AI. Authorized reads do not need a hardware write approval; canonical mutations require a specific cryptographic approval and applicable domain authorization. Narrowly scoped suggestion/message/audit services remain separate. Existing offline Python simulations are not a production API/DB guard. Hardware standard and least-privilege/service-role decisions are still open.

APP-P01 key management: lifecycle model tested, UI planned. APP-P02 guardian portal, APP-P03 client app/web, APP-P04 office administration, APP-P05 finance, APP-P06 authority/forms: UI prototypes planned, with existing SQL/research foundations only where documented; no new application implemented by this documentation change. Do not copy canonical data, bypass the shared API or use real data. Test each module for cross-case and alternative-path denial, stale revisions, replay, revoked sessions/keys, parallel operations and export/QR/AI restrictions. Actual API/SQL integration, hardware, device and network testing, SEC-01–18, recovery, domain/privacy acceptance remain required before production. Phases 3/4 are experimentally prepared, not complete; phases 5–7 can be prototyped in isolation; phases 8–9 remain gates. No fixed release dates, no absolute security claim.


**31 Dec 2026 – APP-TPL-20261231:** Executable common [application template](ANWENDUNGSSCHABLONE_20261231.md): direct local calls or loopback HTTP; AI off, offline rules, local model or optional OpenAI. 12/12 new and 29/29 original lab tests passed; no SQL, hardware or production acceptance. Both original Arena app archives preserved.


**31 Dec 2026 – APP-V2-20261231:** Phase 2B remains open; phases 3, 4 and initial parts of phase 5 proceed experimentally in parallel. [Standalone handover](UEBERGABE_20261231.md) with setup, interface contract, module status and acceptance gates. Arena v2 archive preserved byte-for-byte; QR read release, office/finance/form metadata integrated in the shared template. 19/19 template tests PASS. Unsafe SQL mirror excluded; SQL atomicity, actual hardware and QR device acceptance remain open.
