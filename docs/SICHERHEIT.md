# Verbindliches Sicherheitskonzept / Mandatory security architecture

**Zweite externe Tiefenprüfung / Second external deep review (31.12.2026):** [EXT-20261231-002](ARENA_TIEFENPRUEFUNG_20261231.md). Arena current-main: 61 PASS; schema drift 58/58; core smoke 32/32; actor and privileged audit DDL findings remain open. Offline countercheck 4/4 + 9/9; archive verified. Phase 2B remains active; no production acceptance. / Phase 2B bleibt offen, keine Produktivfreigabe.

**Historischer Zwischenstand vor PR #5 / Historical snapshot before PR #5 (31.12.2026):** [Projektstatus](PROJEKTSTATUS.md) · [Sicherheitslabor](SICHERHEITSLABOR_20261231.md) · [Parallele Anwendungsentwicklung](ANWENDUNGSMODULE_20261231.md). Phase 2B bleibt offen; PR #2/#3/#4 ungemergte Entwürfe. 29/29 Offline-Labortests lokal und in CI bestanden, keine produktive Sicherheitsabnahme. Frühere Zahlen/Datumsstände unten sind historische Nachweise. / Phase 2B pending; unmerged draft PRs #2/#3/#4. Offline lab tests passed, not production security acceptance. Earlier figures below are historical.

Stand / Status: 22.12.2026 · Sicherheitsanforderungen und Abnahmekriterien, noch nicht vollständig implementiert / Security requirements and acceptance criteria, not fully implemented.

[Aktueller Entwicklungsstand / Current development status](PROJEKTSTATUS.md). Datenbanktests sind keine Prüfung der Netzwerkinstallation oder produktiven Authentifizierung. / Database tests do not verify networking or production authentication.

## Deutsch

### 1. Geschlossener Benutzerkreis

- Keine öffentliche Selbstregistrierung und kein öffentliches Kontoanlegen. Konten entstehen nur durch eine autorisierte Stelle im Betreuungsbüro.
- Ein Betreutenkonto benötigt eine geprüfte Zuordnung zu genau seiner betreuten Person und ausdrückliche, aktive Fallberechtigungen. Die Identität wird vor der Einladung geprüft. Mitarbeiter erhalten separat provisionierte Konten und begrenzte Rollen.
- Einmalige, kryptografisch zufällige Einladungen mit Ablaufzeit und serverseitig nur gehashtem Token. Eine Einladung akzeptieren darf nur die vorgesehene Person nach Identitätsprüfung; Telefonnummer, E-Mail, Name und Aktenzeichen allein berechtigen nicht zum Zutritt.
- Keine allgemein nutzbaren Standardpasswörter. Bevorzugt Passkeys/WebAuthn bzw. MFA; verpflichtende MFA für Mitarbeiter und Administrationskonten. Zugängliche, sichere Wiederherstellung und Betreuten-MFA mit fachlicher Abnahme.
- Neutrale Login-Fehlermeldungen, Rate Limits und Schutz gegen Passwortversuche, sichere Sitzungen (kurze Gültigkeit, Widerruf, Rotation), protokollierte Kontoänderungen. Bei Ende einer Betreuung Fallrechte entziehen und betroffene Sitzungen widerrufen. Kein Zugriff allein durch Besitz einer Benutzer-ID.
- Die Web-Loginseite darf bei öffentlichem Portal technisch erreichbar sein, aber Fremde erhalten keinen gültigen Account. Bei VPN-Variante ist schon die Erreichbarkeit auf berechtigte Netze beschränkt. Keine Garantie absoluter Angriffssicherheit.

### 2. Serverseitige Berechtigungen

Deny by default: Jede Operation prüft aktive Identität, Organisation, Fallzuordnung und konkrete Aktion/Freigabe im Backend, einschließlich Objekt-ID, Dokument, Finanzdaten, Suchergebnis, KI-Kontext und Export. Die Oberfläche allein ist keine Sicherheitsgrenze. Pfad- oder Benutzerparameter dürfen die Identität nicht bestimmen. Rechte sind nicht pauschal durch eine Rolle oder Kenntnis des Aktenzeichens gegeben.

Datenbankkonten getrennt: Migration/Administration, Backend-Lese-/Schreibdienst und gegebenenfalls eingeschränkter Auskunftsdienst. Keine öffentlichen MySQL-Zugänge; Schreibdienst erhält nur erforderliche Rechte, insbesondere nicht uneingeschränkte DML-Rechte an Historientabellen. Keine direkte SQL-Verbindung aus App oder Browser. Keine administrativen API-Rechte für KI. Freigabestatus und Fallzugehörigkeit auch beim Download prüfen. Temporäre Downloads müssen kurzlebig und zugriffsgeschützt sein.

### 3. Netzwerk-Zielarchitektur (kein bereits konfigurierter Server)

```mermaid
flowchart TD
    C["Berechtigte Clients / Authorized clients"] -->|HTTPS 443| P["Reverse Proxy + TLS"]
    A["Administration"] --> V["Privater Admin-Zugang / VPN"]
    V --> P
    P --> B["FastAPI – privates Netz / private network"]
    B --> D["MySQL – privates Netz / private network"]
    B --> S["Geschützter Dokumentenspeicher / protected storage"]
    B -. optional, minimiert / minimized .-> L["Freigegebener LLM-Adapter / approved LLM adapter"]
    X["Öffentliches Internet / Public internet"] -. blockiert / blocked .-> D
```

| Anschluss | Öffentlich erreichbar? | Aufgabe |
|---|---|---|
| TCP 443 | Ja, falls öffentliches Portal; alternativ nur VPN | HTTPS zum Reverse Proxy |
| TCP 80 | Nein als Standard; nur falls ausdrücklich für Zertifikatslösung erforderlich | Keine unverschlüsselten Logins |
| TCP 3306 | Nein | MySQL nur privates Netz |
| TCP 8000 und sonstige Backend-Ports | Nein | FastAPI intern |
| TCP 22 | Nein im öffentlichen Netz | Administration privat/VPN bzw. Konsolenzugang |
| Sonstige Ports / Dienste | Nein, soweit nicht ausdrücklich erforderlich | Firewall default deny |

IPv4 und IPv6 gleichermaßen prüfen. Bei Containerbetrieb Datenbank und Backend nicht per Host-Port veröffentlichen; Reverse Proxy ist der einzige öffentliche Einstieg (außer notwendigem VPN-Endpunkt bei entsprechender Variante). Firewall und Container-Netzwerkregeln gemeinsam prüfen. Infrastruktur-Administration nicht über das Betreutenportal anbieten. Ausgehende Netzwerkverbindungen auf notwendige, freigegebene Ziele beschränken, insbesondere kein automatischer externer KI-Datentransfer.

### 4. Schutz der Daten und Wiederherstellung

TLS, geschützte Dokumentablage außerhalb öffentlich zugänglicher Verzeichnisse, verschlüsselte Datenträger und Backups mit separater Schlüsselverwaltung; keine Secrets, echten Daten, Backups oder produktiven Logs auf GitHub. Zugriffe und Entscheidungen nachvollziehbar protokollieren, ohne unnötige personenbezogene Inhalte oder Tokens. Schutz vor SQL-Injection, XSS, CSRF (bei Cookie-Sitzungen), Datei-Upload-Risiken und Prompt-Injection. Abhängigkeiten aktualisieren, Wiederherstellung regelmäßig prüfen, Datensparsamkeit und Lösch-/Aufbewahrungskonzept fachlich abstimmen. LLM standardmäßig deaktiviert und keine Schreibrechte; kein unkontrollierter Kontakt- oder Dokumentenzugriff.

### 5. Verbindliche Abnahmetests vor Pilotbetrieb

| ID | Erwartetes Ergebnis |
|---|---|
| SEC-01 | Unbekannte Person kann kein Konto selbst erstellen; allgemeine Registrierung fehlt. |
| SEC-02 | Abgelaufene, benutzte oder falsche Einladungen werden serverseitig abgelehnt. |
| SEC-03 | Entzogene Fallberechtigung sperrt unmittelbar nach serverseitiger Prüfung auch bestehende Sitzungen für diesen Fall. |
| SEC-04 | Fremde Fall-/Dokument-/Antrags-ID wird für jede betroffene API-Operation abgelehnt; keine Datenleckage über Suche, Finanzübersicht oder KI. |
| SEC-05 | Mitarbeiter-MFA, Login-Drosselung, Session-Widerruf und Wiederherstellung werden geprüft. |
| SEC-06 | Externer autorisierter Netzwerkcheck: nur ausdrücklich freigegebene Ports, für IPv4 und IPv6; MySQL/Backend/Admin privat. |
| SEC-07 | Test der Transportverschlüsselung, Upload-/Download-Prüfung, Sicherungsrotation und Wiederherstellung. |
| SEC-08 | Test-Datenbankkonto darf keine nicht erlaubten Änderungen oder Administratoroperationen durchführen. |
| SEC-09 | Deaktivierte KI bleibt offline; freigegebene KI erhält nur autorisierte minimale Daten und keine Schreibrechte. |

Phase 3: zentraler Autorisierungsmechanismus und abgesicherte API. Phase 4: Kontoeinladung, Identitätszuordnung, Authentifizierung, MFA, Sitzungen und Rollen. Phase 8: Sicherheitsprüfung auf dem tatsächlich eingerichteten Server mit fiktiven Daten; keine Produktivfreigabe solange kritische Prüfungen ausstehen. Dieses Dokument ersetzt weder einen Penetrationstest noch eine Datenschutz-/Betriebsprüfung.

## English

### 1. Closed user group

No public self-registration. Only authorized care-office staff may provision accounts. A client account requires verified identity, explicit mapping to that client and active case permissions. Staff use separately provisioned accounts with limited roles. Invitations are cryptographically random, single-use, time-limited, stored only as token hashes, and accepted only by the intended verified person. Phone numbers, email addresses, names and authority file references alone do not grant access. No shared/default passwords. Prefer passkeys/WebAuthn or MFA, require MFA for staff and administrators, with accessible secure recovery and domain review of client MFA. Generic authentication errors, rate limits, secure rotating/revocable sessions and audited account changes. Revoke case rights and affected sessions when authorization ends. Public login may be reachable but unknown people cannot obtain valid accounts; VPN deployment can restrict even network reachability. Absolute attack prevention cannot be guaranteed.

### 2. Server-side authorization

Deny by default. Authenticate and authorize every operation by active identity, organization, case and specific action/release status, including IDs, documents, financial data, search, LLM contexts and exports. UI restrictions are not a security boundary; caller identity is not a freely supplied path parameter. Separate migration/admin and restricted service credentials; no public database access or direct app-to-SQL connection. Do not grant the service unrestricted history writes. AI gets no administrative/write privileges. Check authorization and release status when downloading and use short-lived protected downloads.

### 3. Network

The diagram and port matrix above apply to the target deployment: public uses HTTPS TCP 443 only, unless a documented required exception exists; all protected services stay private (MySQL 3306, backend 8000, SSH 22 via private administration). A VPN-only public deployment is an alternative, with the necessary VPN endpoint exposed. Apply default-deny policies for IPv4 and IPv6 and check container port publishing as well as host firewall. No public MySQL, backend, administration or document storage. Restrict outbound access to necessary approved destinations; no automatic external AI transfer.

### 4. Data protection

TLS, non-public document storage, encrypted storage and backups with separate key management, no secrets/production data/logs/backups in GitHub. Minimal sensitive audit data, dependency updates, SQL injection/XSS/CSRF/upload and prompt-injection safeguards. Test restores and clarify retention/deletion. AI off by default, read-only authorized minimized inputs, no unrestricted document or contact access.

### 5. Release gate

Implement and verify SEC-01–SEC-09 in the German test matrix above. Phase 3: central API authorization; phase 4: invitations, identity mapping, authentication, MFA and sessions; phase 8: actual server security testing with fictional data, critical tests must pass before production. This is a target specification, not a penetration-test or data-protection certification.

## Referenzen / References

- OWASP Authorization Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html
- OWASP Authentication Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html
- Docker packet filtering and firewalls: https://docs.docker.com/engine/network/packet-filtering-firewalls/


## Ergänzungen zum Zielbetrieb / Target deployment additions

- **Physische Trennung / Physical separation:** MySQL auf separatem Server; keine öffentliche Datenbank- oder Root-Manager-Schnittstelle. Detaillierte API-Host-Platzierung bleibt offen. Fachliche Verwaltungsrechte des Betreuers sind keine OS-/DB-Root-Rechte. / Separate MySQL host; no public database or root-manager interface. API host placement TBD; domain administration is not OS/DB root access.
- **Gerätebindung / Device binding:** Geschlossene Identitätsprüfung und Provisionierung; WebAuthn-Cross-Device-Login mit kurzlebiger zweck- und sitzungsgebundener Challenge. QR-Code allein ist keine Anmeldung; Telefonnummer allein kein Identitätsnachweis. / Closed identity verification and provisioning; WebAuthn cross-device sign-in using a short-lived purpose- and session-bound challenge. QR alone is not login, phone number alone is not identity proof.
- **Betreuer / Staff:** kryptografische Hardware-Schlüssel mit kontrollierter Registrierung, erneuter Verifikation sensibler Aktionen und widerrufbaren Sitzungen; Ersatz bei Verlust über geprüftes Wiederherstellungsverfahren. Intervalle und Standards noch festzulegen. / Cryptographic hardware keys, controlled enrollment, step-up verification for sensitive actions and revocable sessions; verified recovery on loss. Intervals and standards TBD.
- **QR-Datenreferenz / QR data reference:** 014 implementiert DB-seitige Hashreferenzen, Empfänger- und Rechteprüfung, Ablauf, Nutzungslimits, Widerruf und Einlösungsprotokoll. Kein Produktiv-QR-Login oder Daten-Download implementiert. / Migration 014 implements DB-side hashed references, recipient and permission checks, expiry, usage limits, revocation and redemption logs. No production QR login or data downloads.
- **Offene Prüfungen / Pending checks:** explizite Konto-Client-Zuordnung, Bindung des SQL-Akteurs an authentifizierte Sitzung, minimale DB-Dienstrechte, konsistente Feld-/Historienrechte, Audit-Schutz, Sitzungs- und Gerätewiderruf, vollständige Datenminimierung, Aufbewahrung/Löschung, Wiederherstellung und Systemtests. / Explicit account-client mapping, SQL actor binding to authenticated sessions, least-privilege DB grants, consistent field/history authorization, audit protection, session/device revocation, complete data minimization, retention/deletion, recovery and system tests.

| Geplante zusätzliche Abnahme / Additional planned acceptance | Erwartung / Expected outcome |
| --- | --- |
| SEC-10 | QR-Login: Ablauf, Wiederholung, falsche Identität und parallele Einlösung abgelehnt / Reject expired, replayed, wrong-identity and concurrent sign-in challenges |
| SEC-11 | Hardwareverlust, Geräteersatz, widerrufene Anmeldedaten und aktive Sitzungen geprüft / Test key loss, device replacement, revoked credentials and active sessions |
| SEC-12 | QR-Datenreferenzen gegen falsche Empfänger, abgelaufene Rechte und fremde Fall-/Objektkontexte geprüft / Test unauthorized recipients, expired grants and foreign case/object contexts |
| SEC-13 | Objekt-/Feld-/Historienrechte über API, DB-Rollen und alternative Schreibwege konsistent / Consistent object, field and historical rights across API, DB roles and alternative write paths |
| SEC-14 | Protokollierung ohne Geheimnisse, Verlust- und Wiederherstellungsszenarien, sichere Endgeräte-/Cache- und Exportgrenzen / No secrets in logs; loss/recovery, safe endpoint/cache and export boundaries |

Diese zusätzlichen Abnahmetests sind Anforderungen, keine bestandenen Produktivtests. / These additional acceptance tests are requirements, not passed production tests.


## R-01/R-02 – Konkretisierungen vom 23.12.2026 / Security refinements

**Zielanforderungen, noch nicht implementiert / Target requirements, not implemented.**

- Hauptschlüssel persönlich mitführen; geschützte fachliche Änderungen benötigen jeweils eine konkret an Operation, Fall und Revision gebundene, kurzlebige, einmalige kryptografische Bestätigung. Bloße USB-Anwesenheit oder eine authentifizierte Sitzung genügen nicht. / Carry primary key personally; protected domain changes require short-lived single-use cryptographic approval tied to operation, case and revision. USB presence or an authenticated session alone is insufficient.
- Ohne Freigabe autorisiertes Lesen, aber keine Veränderung verbindlicher Fachdaten. Separate eng berechtigte Serverdienste für Vorschläge, Nachrichten und Audit; LLM bekommt nur minimierte freigegebene Lesedaten über API, keine direkten SQL-Rechte oder Schlüssel. / Authorized reads but no canonical mutation without approval. Separate least-privilege services for proposals, messages and audit; AI only receives minimized authorized facts through API, never SQL grants or keys.
- Separat verwahrter Ersatzschlüssel mit eigener kryptografischer Identität, zusätzlichem Passwort/PIN und Pflichtgrund. Verlust Hauptschlüssel: widerrufen, betroffene Sitzungen sperren; kontrollierte Wiederherstellung mit Ersatz, beide Schlüsselidentitäten samt Ersatzpasswort erneuern und prüfen, danach Alt-Ersatz und Wiederherstellungssitzungen widerrufen. Kein Passwort-allein-Bypass. Beide Schlüssel verloren: gesondertes verifiziertes Verfahren vorsehen. / Separate backup credential, additional password/PIN and mandatory reason. Primary lost: revoke, invalidate affected sessions; controlled backup recovery, replace and verify both key identities and backup password, then revoke old backup and recovery sessions. No password-only bypass. Both keys lost: separately verified recovery.
- Datenbankserver protokolliert Akteur, Zeitpunkt, Schlüsselkennung, Vorgang, Zielrevision, Ergebnis und ggf. Pflichtgrund; keine Zugangsdaten, privaten Schlüssel oder unnötigen Sensitivdaten; Schreib-/Löschschutz für gewöhnliche Rollen. / DB-host audit records actor, time, credential ID, operation, target revision, outcome and mandatory reason where applicable; no secrets or unnecessary sensitive data; ordinary roles cannot alter/delete records.
- QR-Datenfreigabe nach Anfrage über registrierte App und ausdrücklicher Bürofreigabe: maximal 60 Minuten, opake Referenz, Einmalnutzung bei Einzelabruf, aktive Geräte-/Konto-/Empfängerbindung und aktuelle Rechte bei jeder Einlösung; bei Ablauf neue Anfrage. Telefonnummer ist Kontaktmerkmal, kein Authentifikator. QR-Login für Betreuer bleibt getrennt und gibt keine Schreibrechte ohne Hardwarebestätigung. / Requested via enrolled app and explicitly approved by office: opaque QR data reference, max 60 minutes, single redemption for individual retrieval, active device/account/recipient binding and live authorization on redemption; renew request on expiry. Phone number is a contact attribute, not authenticator. Staff QR sign-in remains separate and cannot authorize writes without hardware approval.

| Neue Abnahmetests / New acceptance tests | Erwartung / Expected |
| --- | --- |
| SEC-15 | Kein verbindlicher Schreibzugriff ohne gültige operationsgebundene Hardware-Bestätigung; manipulierte, alte, wiederholte oder fremde Freigaben scheitern, auch über alternative API-/SQL-Wege / No canonical mutation without valid bound hardware approval; reject altered, stale, replayed or foreign approvals, including alternate API/SQL paths |
| SEC-16 | Ersatzpasswort und Pflichtgrund erforderlich, Verlustsperre, beide alte Schlüssel nach Rotation abgelehnt, neue gültig, Sitzungswiderruf und geschütztes Audit / Require backup password and reason, loss revocation, reject both old credentials after rotation, accept new ones, session revocation and protected audit |
| SEC-17 | QR-Abruf nur für autorisierte App/Person/Datenausschnitt, bei 60 min ab Ausgabe abgelaufen, Weiterleitung und Wiederholung abgelehnt; Login und Datenfreigabe getrennt / QR redemption only for authorized app/person/subset, expires at 60 min from issue, reject forwarding and replay; login separate |
| SEC-18 | Übermittlung mit fehlender/widerrufener erforderlicher Einwilligung gesperrt; falscher Zweck/Empfänger/Fall ebenso / Block disclosure lacking required consent or after revocation, and incorrect purpose/recipient/case |

Diese Tests sind neu spezifiziert und noch nicht ausgeführt. / These tests are newly specified and not yet executed.


## 31.12.2026 – Labor und verbindliche gemeinsame Autorisierung / Laboratory and mandatory shared authorization

[LAB-20261231-001–006, Nachweise und Grenzen](SICHERHEITSLABOR_20261231.md). 29/29 Offline-Tests reproduziert; SEC-01–18 bleiben reale Abnahmeanforderungen. Der bestätigte Actor-Befund bleibt offen. Jedes separate Modul nutzt dieselbe zentrale Autorisierung, kein direktes SQL oder alternative Schreibwege. Test-Clients nur mit fiktiven Daten und ausdrücklich isolierter Simulationslogik; keine Gleichsetzung mit Hardware-/API-/Netzwerkfreigabe. / Offline lab tests passed, not SEC acceptance. Actor binding remains an open weakness. Every module uses shared authorization, never direct SQL or alternate write paths. Synthetic-only test clients; no production/hardware acceptance.

## 31.12.2026 – F18-DP: Physischer Datenträgerschutz / Physical storage protection

DEC-20261231-DP-001 konkretisiert die bereits vorgesehene Datenträger-/Backupverschlüsselung als eigenständige Sicherheitsebene. Server-/Recovery-Schlüssel sind strikt von persönlichen Haupt-/Ersatzdongles und SQL-Zugang getrennt. Schutz gegen offline ausgelesene Datenträger; kein Ersatz für Integritäts- und Laufzeitschutz. SEC-19 (Offline-Diebstahl), SEC-20 (Abdeckung und Start), SEC-21 (verschlüsseltes Restore/Rotation) und SEC-22 (Manipulations-/Laufzeitgrenzen) sind geplante Abnahmen; alle NOT_RUN. [Details, Quellen und Testkriterien](DATENTRAEGERSCHUTZ_20261231.md). / Planned independent protection for data at rest; separate storage/recovery keys from guardian tokens and SQL access. SEC-19–22 remain NOT_RUN. No deployment or production acceptance.
