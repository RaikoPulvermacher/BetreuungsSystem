# Verbindliches Sicherheitskonzept / Mandatory security architecture

Stand / Status: 22.12.2026 · Sicherheitsanforderungen und Abnahmekriterien, noch nicht vollständig implementiert / Security requirements and acceptance criteria, not fully implemented.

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
