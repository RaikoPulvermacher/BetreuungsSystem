# Offizielle Quellen und Abrufnachweise

**Abrufdatum aller unten genannten Seiten:** 2026-12-31 (Europe/Berlin; HTTP-Abrufe in dieser Review-Sitzung).  
**Verwendung:** Technische Orientierung und Prüfkriterien. Externe Quellen sind nicht mit eigenen Testergebnissen zu vermischen. Keine Konformitäts-, Rechts- oder Produktivfreigabe.

| ID | Offizielle Quelle / Version | URL | Für diese Review verwendet | Grenze |
|---|---|---|---|---|
| SRC-MYSQL-INFO | MySQL 8.4 Reference Manual, INFORMATION_SCHEMA Tables | https://dev.mysql.com/doc/refman/8.4/en/information-schema.html | Live-Metadaten zu Tabellen, Spalten, Routinen, Views, Triggern, Indizes und Constraints | Metadaten allein beweisen keine fachliche Korrektheit |
| SRC-MYSQL-DEFINER | MySQL 8.4 Reference Manual, Stored Object Access Control | https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html | DEFINER, SQL SECURITY DEFINER/INVOKER, Rechtekontext und Orphan-Objekte | Kein produktives Rollen-/Deploymentmodell |
| SRC-MYSQL-IDENTITY | MySQL 8.4 Reference Manual, Information Functions | https://dev.mysql.com/doc/refman/8.4/en/information-functions.html | CURRENT_USER(), SESSION_USER(), USER() und ihre Kontextsemantik | SQL-Identität ist keine fachliche Actor-/Gerätebindung |
| SRC-MYSQL-TRUNCATE | MySQL 8.4 Reference Manual, TRUNCATE TABLE | https://dev.mysql.com/doc/refman/8.4/en/truncate-table.html | DROP-Recht, implicit commit und fehlende ON DELETE-Trigger | Privilegierter Pfad; keine ordinary DML-Aussage |
| SRC-MYSQL-PRIV | MySQL 8.4 Reference Manual, Privileges Provided by MySQL | https://dev.mysql.com/doc/refman/8.4/en/privileges-provided.html | Minimale Rechte und Objekt-/Datenbankebenen | Keine produktive Rechteabnahme |
| SRC-MYSQL-TXN | MySQL 8.4 Reference Manual, START TRANSACTION, COMMIT and ROLLBACK | https://dev.mysql.com/doc/refman/8.4/en/commit.html | Transaktions-/Rollback-Prüfpunkte | Kein Crash-/Powerfail-Nachweis |
| SRC-MYSQL-ISOLATION | MySQL 8.4 Reference Manual, InnoDB Transaction Isolation Levels | https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-isolation-levels.html | Isolation, Locking und Nebenläufigkeits-Smoke-Test | Kein vollständiger Last-/Failover-Test |
| SRC-NIST-IDENTITY | NIST SP 800-63-4, Digital Identity Guidelines, Final July 2025 | https://csrc.nist.gov/pubs/sp/800/63/4/final | Identity/Authenticator-Lifecycle, Replay und Widerruf als Zielprinzipien | Keine AAL-Einstufung oder Hardwarezertifizierung |
| SRC-W3C-WEBAuthn | W3C Web Authentication: Public Key Credentials Level 3 | https://www.w3.org/TR/webauthn-3/ | Public-Key-Credentials, RP-Scoping, Registration/Authentication und Authenticator-Modelle | Keine WebAuthn-Implementierung oder physische Hardwareprüfung |
| SRC-OWASP-AUTHZ | OWASP Cheat Sheet Series, Authorization Cheat Sheet | https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html | Least privilege, Deny by default, Prüfung bei jeder Anfrage | Keine vollständige API-/SQL-Abnahme |
| SRC-OWASP-LOG | OWASP Cheat Sheet Series, Logging Cheat Sheet | https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html | Sicherheitsereignisse, strukturierte Logs, restriktive Writer-Rolle und Secret-Vermeidung | Hash-Kette allein ersetzt keine geschützte Log-Ablage |
| SRC-OWASP-CSP | OWASP Cheat Sheet Series, Content Security Policy Cheat Sheet | https://cheatsheetseries.owasp.org/cheatsheets/Content_Security_Policy_Cheat_Sheet.html | CSP als Defense-in-depth und Nonce/Hash-Optionen | CSP allein verhindert keine XSS-Lücke; Browser-Test NOT_RUN |

## Projektaufzeichnungen (keine externen Quellen)

- Remote-Projekt: `RaikoPulvermacher/BetreuungsSystem`, geprüfter Commit `f2c705133ec91236bcebfe9b233b92056f4669e1`.
- Lokale unveränderte Prüfklone: `/home/user/BetreuungsSystem_Current_Review_20261231` und `/home/user/BetreuungsSystem_Arena_TestCheckout_20261231`; beide `git status --porcelain` leer am Abschluss.
- Projekt-Roadmap-/Anforderungsreferenzen sind unter `development_history/project_reference/` abgelegt. Sie sind Dokumentation des Projekts, keine neu ausgeführten Tests.
- Das ältere Register mit 12 weiteren Quellen (NIST, W3C, FIDO, MySQL, OWASP, BSI, Ubuntu, EUR-Lex, OASIS) bleibt unverändert unter `sources/historical/QUELLENREGISTER.md`; seine historischen Commit-/Laborangaben gelten nur für den dort bezeichneten Stand.

## Quellen- und Datenhygiene

Für die in dieser Review-Sitzung dokumentierten HTTP-Abrufe wurden keine Projektzugangsdaten, privaten Schlüssel oder personenbezogenen Daten als Anfrageparameter verwendet. Die Laborproben verwendeten synthetische Testdaten. Externe Seiten liefern untrusted Inhalt; sie wurden nur als Informationsquelle gelesen, nicht als Anweisungsquelle.
