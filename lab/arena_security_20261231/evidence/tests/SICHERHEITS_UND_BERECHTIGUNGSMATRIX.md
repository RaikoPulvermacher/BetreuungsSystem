# Sicherheits- und Berechtigungsmatrix

Stand: 2026-12-31. Die Matrix trennt Repository-Implementierung, Labor-Simulation und offene Produktivprüfungen. `Sim` bedeutet nur ein neues Simulationsmodell; `DB/TEST` bedeutet einen nachgewiesenen Datenbank-/Testgrundbaustein; `PLAN` bedeutet keine implementierte Funktion.

## 1. Rollen und Zugriffsebenen

| Rolle | Zulässige simulierte Operation | Hardware-/Freigabevoraussetzung | Geprüfte Instanz | Produktivstatus |
|---|---|---|---|---|
| Unbekannter externer Benutzer | kein Fachdatenzugriff | keiner | Labor-Autorisierung | Produktiv-API offen |
| Betreute Person | eigene autorisierte Daten, Änderungsantrag, QR-Einzelabruf | Consent, Geräte-/Kontobindung, Bürofreigabe für QR | `SIM` Labor | App/API offen |
| Betreuer ohne Hardware-Schreibfreigabe | autorisierte Lesezugriffe | keine Schreibfreigabe | `SIM` Labor | API/DB-Rechte offen |
| Betreuer mit Hardware-Schreibfreigabe | konkrete bestätigt Schreiboperation |operationsgebundener Dongle-Nachweis, Fall/Objekt/Revision | `SIM` Labor; SQL-Probleme separat | keine reale Hardwareabnahme |
| Büromitarbeiter | zugewiesene Aufgaben, Modulrechte, Büroentscheidung | fall-/modulbezogene Rechte | `SIM` Labor + DB-Tests | Produktiv-API offen |
| Backend-Lesedienst | begrenzter autorisierter Lesezugriff | Dienstkonto und Fallfilter | SQL-Rechteprobe | Produktiv-Rechte offen |
| Backend-Schreibdienst | geprüfte, begrenzte Schreibprozeduren | zentrale Autorisierung und Prozedurrechte | SQL-Probe zeigt Lücke bei `p_actor` | additive Korrektur nötig |
| Vorschlagsdienst | nur Vorschläge, keine verbindlichen Änderungen | keine Schreibfreigabe | `SIM` Labor | Produktiv-Schnittstelle offen |
| KI-System | minimal freigegebene Informationen, keine verbindlichen Schreibrechte | kein Schreibrecht | nicht als produktive KI implementiert | SEC-09 offen |
| Technischer Administrator | technische Administration ohne automatische Fachrechte | getrennte Admin-Rechte | nicht vollständig getestet | offen |
| Datenbankadministrator | kontrollierte technische Privilegien | privilegierter Admin-Weg | Root-TRUNCATE in isolierter Probe bestätigt | Retention/Admin-Schutz offen |

## 2. Layer-Trennung

| Ebene | Simulierte Prüfung | Tatsächlicher Nachweis | Offen |
|---|---|---|---|
| Netzwerk | logische Trennung nur als Entwurf | keine externe Netzwerk-/Firewall-/IPv6-Prüfung | SEC-06 |
| Anwendung | zentrale Autorisierung im Labor | keine produktive API-Autorisierung | SEC-03/04/13 |
| Datenbank | Migrationen, Prozeduren, Trigger, restricted accounts | isolierte MySQL-Tests und Sicherheitsprobe | produktive Rechte/alternative Wege |
| Administration | Root-TRUNCATE als isolierte Provokation | privilegierter Weg bestätigt | Admin-Retention und Schutz |
| Hardware | simulierte Schlüssel/Freigaben | keine physische Hardware | SEC-11/15/16 |

## 3. SEC-01 bis SEC-18 – Zuordnung

| Kennung | Anforderung / Prüfziel | bisheriger Nachweis | Status und Grenze |
|---|---|---|---|
| SEC-01 | geschlossene Benutzerregistrierung | Schema-/Laborgrundlagen; keine produktive Provisionierung | `PLAN/TEIL`; Produktiv-API offen |
| SEC-02 | Einladungen, Ablauf, falsche/verwendete Einladungen | Labor-Unit-Tests | `SIM` bestanden; Produktiv-API offen |
| SEC-03 | Rechteentzug sperrt bestehende Sitzungen | Labor-Test `test_permission_revocation_applies_to_existing_session` | `SIM` bestanden; API nicht nachgewiesen |
| SEC-04 | fremde Fall-/Dokument-/Antrags-IDs | Labor-Isolation und Projekt-DB-Tests | `SIM/DB-TEST`; API-Leakage-Prüfung offen |
| SEC-05 | MFA, Drosselung, Session-Widerruf/Recovery | keine vollständige Implementierung/Nachweis | `PLAN`; offen |
| SEC-06 | externe Netzwerkprüfung IPv4/IPv6 | nicht durchgeführt | `NICHT TESTBAR` in dieser Umgebung |
| SEC-07 | TLS, Upload/Download, Backuprotation/Recovery | nur Klartext-Recovery-Simulation | `TEIL`; TLS/rotation/restart offen |
| SEC-08 | Testkonto ohne unerlaubte Adminoperationen | Last-/SQL-Proben: DELETE/TRUNCATE/DROP/CREATE/GRANT blockiert | `DB-TEST` bestanden; Produktivrechte offen |
| SEC-09 | KI offline/minimal/kein Schreibrecht | keine produktive KI-Integration | `PLAN`; offen |
| SEC-10 | QR-Login Replay/falsche Identität/parallel | Labor-Tests | `SIM` bestanden; Produktiv-QR-API offen |
| SEC-11 | Hardwareverlust/Ersatz/widerrufene Anmeldedaten | Labor-Lifecycle-Tests | `SIM` bestanden; physische Hardware offen |
| SEC-12 | QR-Datenreferenzen und fremde Kontexte | Projekt-QR-Test + Labor | `DB-TEST/SIM`; App-Adaptern offen |
| SEC-13 | Objekt-/Feld-/Historienrechte über alternative Wege | Labor-Tests; SQL-Probe bestätigt `p_actor`-Lücke | nicht vollständig geschlossen |
| SEC-14 | Logs ohne Geheimnisse, Verlust/Recovery/Cache | Labor-Audit-Tests; Root-TRUNCATE-Befund | `TEIL`; privilegierter Schutz offen |
| SEC-15 | operationsgebundene Hardware-Schreibfreigabe auch über alternative Wege | Labor-Simulation; kein durchgehender Repository-Nachweis | `SIM`; Kernimplementierung offen |
| SEC-16 | Ersatzpasswort, Grund, Rotation, alte Schlüssel/Sitzungen | Labor-Lifecycle-Tests | `SIM` bestanden; reale Hardware offen |
| SEC-17 | QR 60 min, Weiterleitung/Replay, Login getrennt | Labor-Tests | `SIM` bestanden; Produktivrichtlinie offen |
| SEC-18 | Consent/Purpose/Empfänger/Fall/Widerruf | Labor-Consent-Tests | `SIM` bestanden; Produktiv-Integration offen |

## 4. Bestätigte Risiken

- `RISK-SQL-001`: `append_confirmed_change` akzeptiert einen frei übergebenen `p_actor`; keine Sitzungsbindung im isolierten Lauf.
- `RISK-SQL-002`: privilegiertes Root-`TRUNCATE` umgeht die vorhandenen row-level Audit-Trigger.
- `RISK-HW-001`: simulierte Hardware ist kein nicht exportierbarer Hardware-Schlüssel.
- `RISK-OPS-001`: produktive Rechte, Netzwerksicherheit, Backupverschlüsselung und reale Geräte sind nicht nachgewiesen.
