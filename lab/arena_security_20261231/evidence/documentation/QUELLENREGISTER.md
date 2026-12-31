# Quellenregister – unabhängige Sicherheits- und Betriebssimulation

**Stand/Abrufdatum:** 2026-12-31 (Europe/Berlin)  
**Zweck:** Dokumentation der externen Prinzipen und ihrer Grenzen. Fremde Quellen und eigene Laborarbeit sind getrennt. Es wurden keine Projektzugangsdaten, personenbezogenen Daten oder privaten Schlüssel an externe Dienste übertragen.  
**Wichtig:** Die folgenden Quellen sind Orientierung, keine Produktivfreigabe, Rechtsberatung oder Hardware-Zertifizierung. Lizenz-/Rechteangaben sind nur so weit dokumentiert, wie sie geprüft wurden; bei Unsicherheit ist das ausdrücklich vermerkt.

## A. Externe offizielle Quellen

### SRC-001 – NIST SP 800-63-4 / SP 800-63B-4, Digital Identity Guidelines
- **Kennung/Titel:** NIST SP 800-63-4, *Digital Identity Guidelines*, insbesondere SP 800-63B-4.
- **Autor/Herausgeber:** David Temoshok, Diana Proud-Madruga, Yee-Yin Choong, Ryan Galluzzo, Sarbari Gupta, Connie LaSalle, Naomi Lefkovitz, Andrew Regenscheid; National Institute of Standards and Technology (NIST).
- **Datum/Version:** Final, July 2025; Dokumenthistorie final 2025-07-31. Die einzelne B-Seite trug bei Abruf den Zeitstempel 2025-08-26.
- **URL:** https://csrc.nist.gov/pubs/sp/800/63/4/final ; https://pages.nist.gov/800-63-4/sp800-63b.html
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Authenticator-Bindung, Replay-Schutz, Sitzung/Lebenszyklus, Widerruf, nicht exportierbare Schlüssel als Zielprinzip.
- **Übernommenes Prinzip:** Ein frisch zufälliger, zweck- und kontextgebundener Nachweis; Sitzungen und Authenticators erhalten einen kontrollierten Lebenszyklus.
- **Anpassung:** Nur ein kleines Ed25519-Testmodell mit injizierbarer Uhr; keine AAL-Einstufung und kein WebAuthn-Protokoll.
- **Einschränkungen:** NIST betrifft Remote-Authentifizierung, nicht physischen Zugang oder eine absolute Hardwaregarantie. Ein Software-Schlüssel ist kein nicht exportierbarer Hardware-Schlüssel.
- **Lizenz/Rechte:** NIST-Veröffentlichung; die einzelnen Nutzungsbedingungen wurden nicht vollständig neu geprüft. Es werden keine Normtexte kopiert.
- **Eigene Nachprüfung:** Aktuelle SP-800-63-4-Seite mit der älteren SP-800-63-3-Fassung verglichen; Challenge-, Replay-, Ablauf- und WiderrufsTests im Labor ausgeführt. Keine Konformitätsbehauptung.

### SRC-002 – W3C Web Authentication Level 3
- **Kennung/Titel:** *Web Authentication: An API for accessing Public Key Credentials – Level 3*.
- **Autor/Herausgeber:** W3C Web Authentication Working Group / W3C.
- **Datum/Version:** W3C Recommendation, 2026-08-25; versionierte URL https://www.w3.org/TR/2026/REC-webauthn-3-20260825/ ; Live-URL https://www.w3.org/TR/webauthn-3/ .
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Public-Key-Credentials, RP-/Account-Scoping, Registrierung und Authentisierung, Hardware-/Plattform-Authenticators.
- **Übernommenes Prinzip:** Öffentliche Credential-Identität und Kontextbindung statt eines frei wählbaren Akteurs.
- **Anpassung:** Das Labor verwendet nur ein eigenständiges Ed25519-Simulationsmodell; es implementiert keine WebAuthn-API, Origin-/RP-Prüfung oder Attestierung.
- **Einschränkungen:** Eine W3C-Spezifikation allein beweist keine sichere Implementierung oder physischen Schlüsselschutz.
- **Lizenz/Rechte:** W3C Recommendation; die Quelle nennt royalty-free Implementation-Lizenzierung. Die Dokumentenlizenz wurde nicht vollständig kopiert oder neu bewertet.
- **Eigene Nachprüfung:** Einleitung, Authenticator-Modelle und Registrierung/Authentisierung gelesen; negative Tests für falsche Identität, Challenge-Replay und Gerätebindung durchgeführt.

### SRC-003 – FIDO Alliance Server Requirements
- **Kennung/Titel:** *Server Requirements (WebAuthn Level 3 and CTAP2.3)*.
- **Autor/Herausgeber:** FIDO Alliance; Editors David Waite, John Bradley, Matthew Miller, Tim Cappalli.
- **Datum/Version:** Version 2.3, **Review Draft**, 2026-02-26; URL https://fidoalliance.org/specs/fidoserver/fido-server-v2.3-rd-20260226.html .
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Zufällige Challenges, Attestation-/Assertion-Prüfung und User-Presence/User-Verification als zukünftige Prüfpunkte.
- **Übernommenes Prinzip:** Challenges nicht wiederverwenden; Registrierungs-/Assertionsdaten nicht unbemerkt verändern.
- **Anpassung:** Nur als Prüfliste für ein späteres Standards-Based-Design; keine FIDO-Implementierung.
- **Einschränkungen:** Der Dokumentstatus ist ausdrücklich Review Draft und nicht als Basis für Implementierungen vorgesehen. Attestation, Metadata Service, UV/UP und plattformspezifische Abläufe sind im Labor nicht umgesetzt.
- **Lizenz/Rechte:** Die Review-Draft-Seite gewährt nur Review-Zwecke und keine Ableitungsrechte für andere Verwendungen; daher keine Text-/Codeübernahme.
- **Eigene Nachprüfung:** nur das hohe Level-Prinzip zufälliger Challenges notiert; keine FIDO-Konformität behauptet.

### SRC-004 – MySQL 8.4 Reference Manual, Stored Object Access Control
- **Kennung/Titel:** MySQL 8.4 Reference Manual, Abschnitt 27.6 *Stored Object Access Control*.
- **Autor/Herausgeber:** Oracle Corporation / MySQL.
- **Datum/Version:** MySQL 8.4 manual, documents 8.4 through 8.4.13; generated 2026-12-21, revision 85096 (Manual-Übersicht).
- **URL:** https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** DEFINER-/INVOKER-Semantik und Rechtekontext gespeicherter Routinen.
- **Übernommenes Prinzip:** DEFINER allein erzeugt keine vertrauenswürdige Sitzungs- oder Akteurbindung.
- **Anpassung:** Isolierte SQL-Proben mit fiktiven Konten; kein produktives GRANT-Modell übernommen.
- **Einschränkungen:** Kein produktiver MySQL-Zugang und keine vollständige Rechteabnahme; privilegierte Administratoren sind ein separates Risiko.
- **Lizenz/Rechte:** MySQL Software ist dual lizenziert (GPL/kommerziell); Dokumentation und Legal Notices bleiben bei Oracle. Keine Dokumentation kopiert.
- **Eigene Nachprüfung:** Isolierte Probe zeigte, dass ein freigegebener `p_actor`-Parameter nicht an `CURRENT_USER()` oder eine Sitzung gebunden ist; privilegiertes `TRUNCATE` wurde nur in einer wegwerfbaren Klon-Datenbank ausgeführt.

### SRC-005 – MySQL 8.4 Reference Manual, Transaktionen und Isolation
- **Kennung/Titel:** *START TRANSACTION, COMMIT, and ROLLBACK Statements* und *Transaction Isolation Levels*.
- **Autor/Herausgeber:** Oracle Corporation / MySQL.
- **Datum/Version:** MySQL 8.4 Reference Manual; Abruf der 8.4-Dokumentation am 2026-12-31.
- **URL:** https://dev.mysql.com/doc/refman/8.4/en/commit.html ; https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-isolation-levels.html
- **Relevanz:** Transaktionale Schreibkette, Rollback, Isolation und Nebenläufigkeit.
- **Übernommenes Prinzip:** Mehrere zusammengehörige Änderungen gehören in eine Transaktion; Isolation allein ersetzt keine Autorisierung.
- **Anpassung:** Kein produktiver Transaktionscode übernommen; Recovery- und Nebenläufigkeitstests sind separat und nur in Wegwerf-Datenbanken.
- **Einschränkungen:** Keine Aussage über die tatsächliche Produktivkonfiguration.
- **Lizenz/Rechte:** Oracle-Dokumentation; keine Textkopie, Legal Notices bleiben maßgeblich.
- **Eigene Nachprüfung:** Dokumentation gelesen; Recovery-/Lastläufstatus wird separat in den Messergebnissen ausgewiesen.

### SRC-006 – OWASP Authorization Cheat Sheet
- **Kennung/Titel:** *Authorization Cheat Sheet*.
- **Autor/Herausgeber:** OWASP Foundation / OWASP Cheat Sheet Series.
- **Datum/Version:** laufend gepflegte Cheat Sheet; auf der abgerufenen Seite kein eigenständiges Versionsdatum.
- **URL:** https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Deny by default, least privilege und Prüfung bei jeder Anfrage.
- **Übernommenes Prinzip:** Rolle allein genügt nicht; Organisation, Fall, Objekt, Feld, Operation und Umgebung werden geprüft.
- **Anpassung:** Zentrale Simulation mit serverseitig abgeleitetem Akteur; keine Produktions-API.
- **Einschränkungen:** Keine vollständige API-, SQL- oder Netzwerkabnahme.
- **Lizenz/Rechte:** OWASP Cheat Sheet Series: CC BY-SA 4.0 laut Projektseite/Repository; nur Prinzip-Referenz, keine Cheat-Sheet-Texte kopiert.
- **Eigene Nachprüfung:** Negative Tests für fremde Organisation, fremden Fall, Feld und Operation.

### SRC-007 – OWASP SQL Injection Prevention Cheat Sheet
- **Kennung/Titel:** *SQL Injection Prevention Cheat Sheet*.
- **Autor/Herausgeber:** OWASP Foundation / OWASP Cheat Sheet Series.
- **Datum/Version:** laufend gepflegt; kein Versionsdatum auf der abgerufenen Seite.
- **URL:** https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Parameterbindung, Allowlist für strukturelle Bezeichner und minimale SQL-Rechte.
- **Übernommenes Prinzip:** Datenwerte nicht in SQL-Text konkatenieren; Validierung ersetzt Parameterbindung nicht.
- **Anpassung:** Für künftige additive SQL-Adapter als Anforderung notiert; keine pauschale Sicherheit der bestehenden Prozeduren behauptet.
- **Einschränkungen:** Keine vollständige statische/dynamische SQL-Prüfung aller Prozeduren.
- **Lizenz/Rechte:** CC BY-SA 4.0 laut OWASP-Projekt; nur Prinzip-Referenz.
- **Eigene Nachprüfung:** Bestehende Tests und isolierte SQL-Proben gelesen/ausgeführt; kein vollständiger Injection-Scan behauptet.

### SRC-008 – OWASP Logging Cheat Sheet
- **Kennung/Titel:** *Logging Cheat Sheet*.
- **Autor/Herausgeber:** OWASP Foundation / OWASP Cheat Sheet Series.
- **Datum/Version:** laufend gepflegt; kein Versionsdatum auf der abgerufenen Seite.
- **URL:** https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Sicherheitsereignisse, Schutz von Logs und Vermeidung von Secret-/Log-Injection.
- **Übernommenes Prinzip:** Tokens, PINs, private Schlüssel und Passwörter nicht protokollieren; strukturierte, bereinigte Ereignisse.
- **Anpassung:** Labor-Audit nimmt nur approved metadata und reason codes auf; freie Secret-Felder werden abgelehnt.
- **Einschränkungen:** Hash-Kette des Labor-Modells ist kein Ersatz für getrennte, privilegiert geschützte Log-Ablage.
- **Lizenz/Rechte:** CC BY-SA 4.0 laut OWASP-Projekt; nur Prinzip-Referenz.
- **Eigene Nachprüfung:** Audit-Tests für Update/Delete/Truncate im Modell und Secret-Feldablehnung.

### SRC-009 – BSI Hardware Sicherheitsanker
- **Kennung/Titel:** BSI-VS-AP-0022-2021, *Hardware Sicherheitsanker*.
- **Autor/Herausgeber:** Bundesamt für Sicherheit in der Informationstechnik (BSI).
- **Datum/Version:** Version 1.0, 2021-12-14.
- **URL:** https://www.bsi.bund.de/DE/Themen/Oeffentliche-Verwaltung/Zulassung/VS-Anforderungsprofile/Anforderungsprofile/BSI-VS-AP-0022.html
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Dedizierte Hardware, Authentisierung, Schutz besonders schützenswerter Daten und Schlüsselmanagement.
- **Übernommenes Prinzip:** Ein gewöhnlicher USB-Datenträger ist nicht mit einem kryptografischen Hardware-Schlüssel gleichzusetzen.
- **Anpassung:** Separate Software-USB- und Hardware-API-Testmodelle; keine physische Abnahme.
- **Einschränkungen:** VS-NfD-Kontext ist nicht ohne Weiteres auf dieses Projekt übertragbar; keine Zertifizierung.
- **Lizenz/Rechte:** BSI-Veröffentlichung; Nutzungsbedingungen nicht vollständig neu geprüft, keine Textkopie.
- **Eigene Nachprüfung:** Export-/Kopierverhalten des Software-Modells getestet; physische Nicht-Exportierbarkeit nicht behauptet.

### SRC-010 – Ubuntu Server Security Architecture
- **Kennung/Titel:** *Layered defense-in-depth architecture*.
- **Autor/Herausgeber:** Canonical / Ubuntu Server Documentation.
- **Datum/Version:** Documentation page, abrufbare Version 2026; Seite kündigt Umzug Anfang 2027 an.
- **URL:** https://ubuntu.com/server/docs/reference/security-architecture/defense-in-depth-layers/
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Getrennte physische, logische Netzwerk-, Server- und externe Schutzschichten.
- **Übernommenes Prinzip:** Defense in depth; Firewall ist opt-in und ersetzt keine Anwendungsautorisierung.
- **Anpassung:** Nur als Betriebs-Checkliste für späteren Zielsystem-Test.
- **Einschränkungen:** In dieser Sandbox wurden keine produktiven Firewall-, TLS-, IPv6- oder physischen Server-Tests durchgeführt.
- **Lizenz/Rechte:** Canonical-Dokumentation; Lizenz nicht vollständig neu geprüft, keine Textkopie.
- **Eigene Nachprüfung:** Nur Dokumentation gelesen; SEC-06/SEC-07 bleiben offen.

### SRC-011 – EU DSGVO, Artikel 5 und 25
- **Kennung/Titel:** Regulation (EU) 2016/679 (GDPR), Artikel 5 und 25.
- **Autor/Herausgeber:** Europäisches Parlament und Rat der Europäischen Union / EUR-Lex.
- **Datum/Version:** 2016-04-27; konsolidierte Dokumentation, ELI https://eur-lex.europa.eu/eli/reg/2016/679/2016-05-04/eng .
- **URL:** https://eur-lex.europa.eu/eli/reg/2016/679/2016-05-04/eng
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Datenminimierung, Zweckbindung, Integrität/Vertraulichkeit und Datenschutz by design.
- **Übernommenes Prinzip:** Nur notwendige fiktive Testdaten und minimale Audit-Metadaten.
- **Anpassung:** Keine Rechtsbewertung; fachliche und rechtliche Prüfung bleibt offen.
- **Einschränkungen:** Kein Datenschutz-Gutachten und keine Einwilligungsgültigkeitsentscheidung durch Software.
- **Lizenz/Rechte:** EUR-Lex-Hinweis: Dokumentation hat keine Rechtswirkung; authentische Versionen im Official Journal. Keine Textkopie.
- **Eigene Nachprüfung:** Nur fiktive IDs/Werte verwendet; Consent-Simulation prüft Zweck/Empfänger/Fall/Felder und Widerruf.

### SRC-012 – OASIS PKCS #11 Base Specification (nur künftige Schnittstelle)
- **Kennung/Titel:** *PKCS #11 Cryptographic Token Interface Base Specification Version 3.0*.
- **Autor/Herausgeber:** OASIS PKCS 11 Technical Committee; Editors Chris Zimman, Dieter Bong.
- **Datum/Version:** OASIS Standard, 2020-06-15.
- **URL:** https://docs.oasis-open.org/pkcs11/pkcs11-base/v3.0/pkcs11-base-v3.0.html
- **Abrufdatum:** 2026-12-31.
- **Relevanz:** Mögliche standardisierte Token-API für eine spätere Hardware-Adapterprüfung.
- **Übernommenes Prinzip:** Token/Slot/Session als logische Schnittstellen trennen.
- **Anpassung:** Kein PKCS-#11-Adapter implementiert; Ed25519-Bibliothek nur für das Simulationmodell.
- **Einschränkungen:** Keine Hardware- oder Modul-Zertifizierung; neuere Versionen/Profiles sind separat zu prüfen.
- **Lizenz/Rechte:** OASIS-Standard; Nutzungs-/Patent-/Dokumentrechte nicht vollständig neu geprüft, keine Textkopie.
- **Eigene Nachprüfung:** Nur als Kandidat für späteres Design notiert, nicht als implementierte Komponente.

## B. Projektaufzeichnungen (nicht mit externen Quellen vermischen)

| Kennung | Gegenstand | Stand | Lokal geprüft | Lizenz/Hinweis |
|---|---|---|---|---|
| PROJ-MAIN | `/home/user/BetreuungsSystem`, `main` | `fc092442fc0afa9067932e00f6bff37176a62a07` | clean; keine Änderung/Push/Merge | Pulvermacher Open Research License (PORL) 1.0; Namensnennung/Transparent bei Ableitung |
| PROJ-PR2 | PR #2 `fix/arena-review-20261231` | `a24d081635d9e98e0bb4043f430659cd3e9bba73` | Snapshot `/tmp/bs-review-pr2`; Offline 11/11 frühere Prüfung | PORL 1.0; keine historische Datei verändert |
| PROJ-PR3 | PR #3 `sources/sgb-catalog-20261231` | `d821b614bf37295284742ea271d84ffe2e70ddd9` | Snapshot `/tmp/bs-review-pr3`; Offline 8/8 frühere Prüfung | PORL 1.0; Katalogkandidaten keine Importfreigabe |
| LAB-OWN | `BetreuungsSystem_Sicherheitslabor_20261231` | eigene additive Testmodelle und Berichte | 29 Simulationstests bestanden am 2026-12-31 | abgeleitete Laborarbeit auf PORL-Grundlage; Namensnennung Raiko Pulvermacher und Kennzeichnung als Ableitung erforderlich; keine Veröffentlichung erfolgt |

**PORL-Hinweis:** Die Projekt-Lizenz verlangt bei Forschung/Publikation eine Information des Urhebers und bei wesentlichen Beiträgen eine mögliche Mitautorenschaft. Diese Unterlagen sind lokale Arbeitsunterlagen, keine Veröffentlichung. Vor einer späteren Veröffentlichung sind Lizenz und Beteiligung neu zu prüfen.
