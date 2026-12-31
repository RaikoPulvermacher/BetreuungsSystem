# F18-DP – Physischer Datenträgerschutz / Physical storage protection

**31.12.2026 · DEC-20261231-DP-001 · Status: geplant / planned.** Anforderung und Architektur: Destiny Rai-Ko Pulvermacher; technische Ausarbeitung und Dokumentation: ChatGPT. Ergänzung zu F18, F20 und DB-07, keine neue Migration. Phase 2B: Entwurf und getrenntes Testlabor; Phase 8: verbindliche Abnahme auf realer Zielinstallation. Keine Produktivfreigabe.

## Deutsch

### Bedrohung und Ziel

Physischer Diebstahl oder Verlust eines ausgeschalteten, gesperrten Servers, eines ausgebauten Datenträgers, einer Datenträgerkopie oder eines Backups darf nicht durch Umgehung von MySQL-/Betriebssystemkonten zum Lesen vertraulicher Nutzdaten führen. Verschlüsselung ruhender Daten schützt Vertraulichkeit; sie ersetzt weder Datenintegritätsprüfung, Autorisierung, Manipulations-/Rollback-Schutz, Verfügbarkeit noch Schutz des bereits entsperrten Servers. Keine absolute Sicherheitsgarantie.

### Architektur und offene Entscheidungen

- **Datenträgerverschlüsselung:** standardisierte Vollvolume-/Blockgeräteverschlüsselung, z. B. LUKS2 unter Linux oder BitLocker unter Windows; konkrete Plattform, Schlüsselmechanismus und Boot-Konzept entscheiden. Keine eigene Kryptografie. Alle sensiblen Volumes erfassen (System-/DB-Daten, Anhänge, Logs, temporäre Dateien, Swap, Auslagerungen, Snapshots, Exporte und Sicherungen). Unverschlüsselte Boot-Bestandteile enthalten keine Geheimnisse; Bootintegrität separat prüfen.
- **Schlüssel:** kryptografisch zufällig erzeugte Datenschlüssel; Passwort/PIN dient nur der geschützten Entsperrung bzw. Schlüsselableitung über standardisierte Funktionen, nicht als direkt verwendeter Datenschlüssel. Kein Geheimnis im Klartext auf dem zu schützenden Medium, in SQL, Git, Logs oder Konfigurationen. Hardwaregebundene Entsperrung und zusätzliche Bediener-PIN, abgesicherter Bootvorgang, alternativ kontrollierte externe Freigabe prüfen; kein ungeschützter automatischer Entsperrpfad.
- **Getrennte Rollen:** dedizierte Server-/Speicherschlüssel und Wiederherstellungsschlüssel strikt getrennt von persönlichen Haupt-/Ersatzdongles, SQL-Passwörtern und Anwendungsschlüsseln. Fachliche Schreibfreigabe berechtigt nicht zur Festplattenentschlüsselung; physische Geräteanwesenheit allein keine Autorisierung.
- **Recovery:** separat gesicherte und kontrolliert verfügbare Wiederherstellungsinformationen, dokumentierte Verantwortlichkeit und Stellvertretung; verschlüsselte Backups mit separater Schlüsselverwaltung. Verlust/Rotation/Entzug prüfen. Alte Kopien mit alten Schlüsseln werden durch Rotation nicht rückwirkend geschützt. Kein automatisches Löschen bei Fehler; keine produktive Aktivierung ohne erfolgreiches Restore.
- **MySQL:** mögliche zusätzliche InnoDB-Verschlüsselung bewerten (Keyring, Tablespaces, Redo-/Undo und ggf. Binlog gesondert prüfen). Sie ersetzt weder vollständige Volumeabdeckung noch verschlüsselte Exporte oder Backups. Keine produktive Keyring-Konfiguration oder Migration in diesem Planungsschritt.
- **Betriebsüberwachung:** Laufzeitrisiken bei bereits geöffneten Volumes getrennt behandeln; unabhängige Überwachung, Zugriffsschutz, TLS, minimale Dienstrechte und Audit. Vertraulichkeit und Integrität/Verfügbarkeit separat abnehmen.

### Entwicklung und Abnahmekriterien

| ID | Szenario | Erwartung | Status |
| --- | --- | --- | --- |
| SEC-19 | Ausgeschaltete isolierte Testinstanz; Datenträgerabbild auf anderem Testsystem ohne Schlüssel und mit falscher PIN/Passphrase | Keine Entsperrung und kein Zugriff auf fiktive vertrauliche Testdaten; autorisierte Entsperrung funktioniert. Nicht behaupten, dass alle denkbaren Offline-Angriffe geprüft wurden. | NOT_RUN |
| SEC-20 | Volumen-/Pfadinventar, Start, Neustart, Schlüssel-/Rollen-Trennung, kontrollierter sicherer Boot | Alle sensiblen Pfade nachgewiesen verschlüsselt, kein Klartextschlüssel auf demselben Medium, Betreuungsdongle/SQL-Passwort allein reicht nicht; freigegebener Start und Wiederanlauf möglich. | NOT_RUN |
| SEC-21 | Verschlüsseltes Testbackup, falscher/fehlender Schlüssel, autorisierter Restore auf getrenntem Testsystem, Schlüsselverlust/Rotation | Unautorisierter Zugriff scheitert, autorisierter Restore und MySQL-Tiefenprüfung erfolgreich, Daten-/Historien-Stichproben übereinstimmend; kontrollierter Ersatz und dokumentierter Rückfallplan funktionieren. | NOT_RUN |
| SEC-22 | Manipulations-/Rollback-Szenario und bereits entsperrte isolierte Instanz | Grenzen der Verschlüsselung nachweisen; Integritätsprüfung, Zugriffs- und Audit-Kontrollen sowie unabhängige Überwachung separat bewerten; keine pauschale Integritätszusage. | NOT_RUN |

Nur fiktive Daten, entbehrliche Test-VMs bzw. Testdatenträger, vorher gesicherte Ausgangslage. Keine Befehle auf produktiven oder unbestätigten Geräten; keine Schlüssel, Passwörter oder realen Dumps protokollieren. Aufzeichnungen: Test-ID, Software-/Hardwareversion, Konfigurationsnachweis ohne Geheimnisse, Datum, erwartetes und tatsächliches Ergebnis, Fehlerkennung/Korrektur/Nachtest. Keine Freigabe bei offenem kritischem Befund. Alle vier Tests derzeit nicht ausgeführt.

## English

### Threat and objective

Physical theft or loss of a powered-off locked server, removed drive, copied volume or backup must not expose confidential application data by bypassing DB/OS accounts. Storage encryption protects confidentiality at rest, not integrity, rollback protection, runtime access or availability. No absolute protection asserted.

### Architecture and pending decisions

- Use standard full-volume/block-device encryption, e.g. LUKS2 on Linux or BitLocker on Windows. Select platform, boot and unlocking design; cover all sensitive storage paths, including attachments, logs, temporary files, swap, snapshots, exports and backups. No homemade cryptography. Protect boot integrity separately.
- Generate cryptographically random data keys; passwords/PINs only protect unlocking/standard key derivation rather than serving as raw data keys. No unprotected secrets on the protected media, in SQL, configuration, Git or logs. Evaluate hardware-bound unlocking with additional operator PIN or controlled external authorization; do not allow an unprotected automatic unlock path.
- Separate server/storage and recovery keys from personal primary/backup guardian tokens, SQL passwords and application keys. Domain write approval never grants storage decryption.
- Securely retain independent recovery material, define responsibilities and backup key management; test loss, rotation and revocation. Rotation does not retroactively protect copies encrypted with old keys. No automatic deletion on failure; no deployment before successful restore.
- Evaluate additional InnoDB at-rest encryption, keyring and tablespace/log coverage separately. It does not replace full volume coverage or encrypted exports/backups. No new keyring configuration or migration in this plan.
- Already unlocked volumes remain a separate runtime threat; verify independent monitoring, least privilege, transport security, audit and data integrity.

| ID | Scenario | Expected result | Status |
| --- | --- | --- | --- |
| SEC-19 | Powered-off disposable instance; copied disk image on separate test host without key or with wrong PIN/passphrase | Cannot unlock/read fictional confidential data; authorized unlock works. No claim to cover all possible offline attacks. | NOT_RUN |
| SEC-20 | Inventory of volumes/paths, boot/restart, role/key separation and controlled boot integrity | All sensitive paths demonstrably encrypted; no clear key on protected media; guardian token/SQL password alone cannot unlock; authorized startup/restart works. | NOT_RUN |
| SEC-21 | Encrypted fictional backup, wrong/missing key, authorized restore on separate host, key loss/rotation | Unauthorized access fails; authorized restore and MySQL deep integrity check pass, data/history samples match; controlled replacement and fallback work. | NOT_RUN |
| SEC-22 | Tampering/rollback scenario and already unlocked isolated instance | Demonstrate encryption limits and separately assess integrity, authorization, audit and independent monitoring; no blanket integrity guarantee. | NOT_RUN |

Fictional data, disposable VMs/media only, verified baseline and backup before tests. No production or unconfirmed device commands; no secrets or real dumps in logs. Record ID, versions, non-secret configuration evidence, date, expected/actual result, defect/fix/retest. All four tests remain NOT_RUN; critical unresolved findings block acceptance.

## Referenzen / References (geprüft / checked 31.12.2026)

- [Red Hat Enterprise Linux 10 – Encrypting block devices using LUKS](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/10/html/managing_storage_devices/encrypting-block-devices-by-using-luks) – Blockverschlüsselung, mehrere Entsperrschlüssel / block encryption, multiple unlocking keys.
- [Microsoft Learn – BitLocker device encryption](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker) – TPM, PIN, Start- und Recovery-Schutz / TPM, PIN, startup and recovery protection.
- [Microsoft Learn – BitLocker countermeasures](https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/bitlocker-countermeasures) – Grenzen bei Schlafzustand und physischem Zugriff / sleep and physical-access limits.
- [MySQL 8.4 – InnoDB Data-at-Rest Encryption](https://dev.mysql.com/doc/refman/8.4/en/innodb-data-encryption.html) – Tablespaces, Keyring, Redo/Undo; separate Abdeckung / separate coverage.
- [OWASP Cryptographic Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Cryptographic_Storage_Cheat_Sheet.html) – Schlüsseltrennung und standardisierte Algorithmen / key separation and standard algorithms.

Keine Herstellerzertifizierung, Rechtsfreigabe oder Implementierung durch Quellenverweis. / References do not certify or implement the design.
