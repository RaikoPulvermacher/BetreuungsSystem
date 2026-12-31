# Lücken und offene Nachweise

Stand: 2026-12-31. Diese Liste verhindert, dass der bestehender Laborstand als vollständige Erledigung des umfangreichen Auftrags dargestellt wird.

## Nicht oder nur teilweise nachgewiesene Arbeitsbereiche

| Bereich | aktueller Stand | fehlende Arbeit / klare Kennzeichnung |
|---|---|---|
| Internetrecherche | `QUELLENREGISTER.md` enthält bereits dokumentierte Quellen und Grenzen | keine neue vollständige Recherche zu jedem geforderten Bereich (ENISA, wissenschaftliche Literatur, Open-Source-Implementierungen, Linux/Distribution) in RUN-02 |
| Projektgrundlagen F13–F20/R-01/R-02/SEC-01–18 | Matrix und vorhandene Projektdoku referenziert | vollständige implementierungs-/testbezogene Abnahme jeder Anforderung steht aus |
| Zentrale Autorisierung | Labor-Simulation und Tests | produktive API-, SQL- und alternative Modulwege nicht durchgehend implementiert/getestet |
| Hardware/Dongles | Software-Simulation | keine physische Hardware, keine PKCS-#11-/FIDO2-/WebAuthn-Hardwareabnahme |
| Schlüsselverlust/Rotation | Labor-Lifecycle-Tests | reale Hauptschlüssel, Ersatzschlüssel, Geräte und Recovery nicht getestet |
| Änderungsanträge | Labor-Simulation | produktive Antragstabelle, Benachrichtigung/Rückfrage und Schreibprozedur offen |
| QR/Geräte | Labor- und Projekt-Tests | registrierte mobile Geräte, App-API und produktive 60-Minuten-Richtlinie offen |
| Rollen/Netzwerk | logische Simulation und SQL-Proben | echte Netzwerk-, Firewall-, IPv4/IPv6-, TLS-, Servertrennungs- und Admin-Abnahme offen |
| Geschäftsprozesse | Büro-Simulation mit 100 fiktiven Fällen | Neuaufnahme, Betreuerwechsel, Finanz-/Behörden-/Vertrags-/Termin-/Widerspruchsprozesse nicht vollständig simuliert |
| Lasttest | vier synthetische SQL-Stufen | CPU, Trigger-Einzelzeiten, Transaktionsdauer, DB-Größe, Sperren/Deadlocks und Verbindungsabbrüche fehlen |
| Ausfall/Recovery | Klartext-Dump/Restore-Simulation | Verbindungsabbruch, unterbrochene Transaktion, MySQL-Neustart, Power Loss, verschlüsselte Backups und Berechtigungs-/Audit-Konsistenz nach Recovery offen |
| Variantenvergleich | Bewertung vorgelegt | keine unabhängig implementierten Alternativvarianten und keine finale Architekturentscheidung |
| SQL-Prototypen | vorhandene Migrationen unverändert getestet; keine neue produktive Migration | additive sichere Prozeduren/Tabellen/Trigger müssen noch entworfen, implementiert und getestet werden |
| Deep-Preflight | nicht ausgeführt | kein PASS beansprucht |
| Externe Legal-Snapshots | nicht ausgeführt | `NOT_RUN`; kein PASS beansprucht |
| Bilingualer Abschlussbericht | DE/EN-Dateien im Paket | fachliche Gegenprüfung durch ChatGPT steht aus |
| Reale Sicherheitsabnahme | nicht durchgeführt | Hardware, produktionsnahe Server, registrierte Geräte und reale APIs bleiben spätere Phase |

## Dokumentations- und Protokollierungsfehler, die ausdrücklich erhalten bleiben

- Früher Harness: `TEST-TEST_BA_MANIFEST` scheiterte am relativen Manifestpfad; Arbeitsverzeichnis korrigiert, späterer Lauf bestanden.
- Frühe SQL-Probe: Timeout und anschließend SQL-Aliasfehler 1064; beide Versuchsergebnisse sind archiviert.
- Frühe MySQL-Restarts: Lock-/Timeout- und InnoDB-Initialisierungsprobleme; frisches Testdatenverzeichnis verwendet.
- Beim neuen Lauf wurden zunächst alte Logdateien beim Kopieren über neue Logs geschrieben. Die maßgebliche JSON-Dateien und direkten Stdout-Logs wurden danach getrennt; die Korrektur ist in `LOG_KORREKTUREN.md` dokumentiert.
- Individuelle `unittest`-Dauern werden von Python nicht ausgegeben; sie sind in der Testhistorie `null`, nicht geschätzt.

## Verbindliche Grenzen

- Keine reale personenbezogene Daten, keine produktiven Zugangsdaten, keine Veröffentlichung privater Schlüssel/Passwörter.
- Kein Push, kein Merge, keine Veränderung historischer Migrationen oder Adrian Originaldatei.
- Keine absolute Sicherheitsgarantie, keine Rechts-/Konformitätsaussage und keine Produktivfreigabe.
