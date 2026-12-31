# Priorisierter additiver Implementierungsplan

Stand: 2026-12-31. Keine der folgenden Änderungen wurde im Hauptrepository vorgenommen. Alle SQL-Erweiterungen müssen additiv, unabhängig geprüft und mit Regressionstests versehen werden.

## Phase 0 – Bestand sichern und Nachweise ergänzen

1. Dokumentationsbasis F13–F20, R-01/R-02 und SEC-01–SEC-18 mit Implementierungsstatus/versionierten Commits abgleichen.
2. Deep-Preflight und offizielle Legal-Snapshots separat ausführen; blockierte Tests nicht als bestanden werten.
3. Vollständige Geschäftsprozess-, Last- und Ausfalltests mit CPU-, Transaktions-, InnoDB-, Sperr- und Datenbankgrößenmessungen.
4. Reale Hardware-, Netzwerk- und API-Abnahme separat planen; keine Produktivfreigabe aus Laborergebnissen ableiten.

## Phase 1 – Akteursbindung und minimale SQL-Rechte

1. Zentrale serverseitige Identitätsableitung aus authentifizierter Sitzung; keine frei übergebenen Actor-IDs als Vertrauensbasis.
2. Additive sichere Stored Procedures mit `SQL SECURITY INVOKER` oder strikt kontrolliertem `DEFINER`-Kontext; minimale EXECUTE-Rechte.
3. Getrennte Dienstkonten für Lesen, Schreiben, Vorschlag und Audit; kein Root für Anwendung.
4. Negative Tests für fremde Actor-IDs, alternative SQL-Wege und privilegierte Administratoren.
5. Audit-Retention und privilegierte Archivierung separat sichern; row-level Trigger allein reichen nicht.

## Phase 2 – Zentrale Autorisierungskette

1. Kette Person → Konto → Gerät → Sitzung → Rolle → Organisation → Fall → Modul → Operation → Freigabe implementieren.
2. Objekt-, Feld-, Historien- und zeitliche Rechte sowie sofortigen Widerruf auf bestehende Sitzungen durchsetzen.
3. Zentrale Autorisierungsfunktion für zukünftige Fachmodule verbindlich machen; keine alternativen Schreibschnittstellen zulassen.
4. API- und DB-Tests für jeden Modulweg, einschließlich KI-/Vorschlagsdiensten ohne Schreibrecht.

## Phase 3 – Hardware-Schreibfreigabe

1. Schlüsselregistrierung mit eindeutigen Identitäten für Haupt- und Ersatz-Dongle.
2. Operationsgebundenes Ticket mit Fall, Objekt, Basisrevision, Zweck, Ablauf und Einmalnutzung.
3. Signaturprüfung, Rechte-/Revisionsprüfung erneut vor dem Schreiben; neue Revision und Audit erst danach.
4. Verlustsperrung, Ersatz-PIN/Passwort, Pflichtgrund, Rotation und Widerruf alter Schlüssel/Sitzungen.
5. Reale Hardware-Tests mit Spezial-Schlüsseln; gewöhnliche USB-Sticks nicht als gleichwertiger Schutz verwenden.

## Phase 4 – Änderungsanträge und QR/Consent

1. Additive Antragstabelle mit Basisrevision, Status, Frist, Entscheidung und Hardware-Freigabe.
2. Sieben Tage als Bearbeitungsziel; Überschreitung bleibt offen, keine Auto-Genehmigung/Löschung.
3. Getrennte QR-Login-Challenges und 60-Minuten-Datenfreigaben mit Empfänger-, Geräte-, Zweck- und Consent-Prüfung.
4. Tests für Weiterleitung, Replay, Ablauf, Widerruf, fremde Fälle und fehlende Consent.

## Phase 5 – Betrieb und Recovery

1. Getrennte Datenbank-/Webserver und private Admin-Zugänge als späteres Deploymentprojekt; keine logische Simulation als Serverabnahme werten.
2. TLS, Firewall/IPv4/IPv6, gesicherte Administration und Netzwerksegmentierung testen.
3. Verschlüsselte Backups, Rotation, Restore, Verbindungsabbruch, unterbrochene Transaktionen und Serverneustart mit Integritätsprüfung.
4. Berechtigungs-, Freigabe- und Audit-Konsistenz nach Recovery nachweisen.

## Benötigte (additive) Bausteine – noch zu entwerfen/zu prüfen

- Identity-/Device-/Session-Registrierung und Widerruf.
- Zentrale Permission-/Grant-Tabellen und operationsgebundene Release-Tickets.
- Sichere Prozeduren für lesen/schreiben/antragen/entscheiden/qr/consent.
- Audit-/Retention-Tabellen mit privilegiertem, kontrolliertem Archivweg.
- Backup-/Recovery-Metadaten und Integritätsmanifest.
- Keine historische Migration oder Adrian Originaldatei verändern.

## Übertragbarkeit der Simulatoren

Übertragbar sind vor allem Prüflogik, negative Testfälle, Datenmodelle und Reproduktionsanleitungen. Nicht ohne erneute Prüfung übertragbar sind simulierte Hardware-Sicherheit, produktive SQL-Rechte, Netzwerksicherheit, reale API-Verhalten und Leistungswerte.

## Empfohlene Reihenfolge für ChatGPT-Gegenprüfung

1. `p_actor`/SQL-Rechte und Audit-Admin-Wege,
2. zentrale Autorisierung und alternative Schreibwege,
3. Hardware-Freigabe/Rotation,
4. Antrag/QR/Consent,
5. Betrieb/Recovery und vollständige Last-/Ausfalltests.
