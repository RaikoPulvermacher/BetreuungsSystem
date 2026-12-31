# Sicherheitsrichtlinie / Security Policy

## Deutsch

**Status: Entwicklungsprojekt, keine Produktivfreigabe.** Es gibt derzeit keine unterstützte produktive Version und keine zugesagte Reaktions- oder Updatefrist. Der aktuelle Entwicklungsstand ist main; historische Snapshots bleiben als Nachweise erhalten, nicht als unterstützte Releases.

### Sicherheitsbefunde melden

Bitte keine Schwachstellendetails, Zugangsdaten, Schlüssel, echten Falldaten oder exploitierbaren Beispiele in öffentliche Issues, Pull Requests oder Discussions einstellen. Nutze, sofern im Repository verfügbar, GitHubs private Schwachstellenmeldung; andernfalls melde den Befund vertraulich per E-Mail an den in [LICENSE](LICENSE) veröffentlichten Projektkontakt. Betreff: BetreuungsSystem – vertraulicher Sicherheitsbefund.

Gib Commit/Version, betroffene Komponente, reproduzierbares synthetisches Szenario, beobachtete und erwartete Ergebnisse sowie Auswirkungen und Prüfgrenzen an. Keine Tests an fremden oder produktiven Systemen. Veröffentlichung erst abgestimmt nach Bewertung/Korrektur; keine absolute Geheimhaltungs- oder Behebungsfrist behauptet.

### Abnahmegrenzen

[Projektübergabe](docs/UEBERGABE_20261231.md), [Sicherheitskonzept](docs/SICHERHEIT.md), [Sicherheitslabor](docs/SICHERHEITSLABOR_20261231.md) und [externe Tiefenprüfung](docs/ARENA_TIEFENPRUEFUNG_20261231.md) dokumentieren bestätigte offene Befunde (u. a. Actor-/Sitzungsbindung, kontrollierte Definer, privilegiertes DDL, atomare SQL-Freigaben). Simulierte Sicherheit ist keine produktive Sicherheitsabnahme. Physische Hardware, echte Identitätsprüfung, Netzwerk, Datenträger, Recovery und unabhängige Sicherheitsabnahme bleiben verbindlich.

## English

**Development project; no production release.** No supported production version or guaranteed response/update SLA currently exists. Main is the development baseline; historical snapshots are evidence, not supported releases.

Do not post vulnerability details, credentials, keys, real case data or exploitable examples in public issues, PRs or discussions. Use GitHub private vulnerability reporting if available; otherwise contact the project owner privately via the email published in [LICENSE](LICENSE). Subject: BetreuungsSystem – confidential security report.

Include commit/version, affected component, reproducible synthetic scenario, expected/actual behavior, impact and verification limits. Never test third-party or production systems. Coordinate public disclosure after assessment/remediation; no absolute confidentiality or remediation deadline is promised.

See the linked [handover](docs/UEBERGABE_20261231.md), [security concept](docs/SICHERHEIT.md), [lab](docs/SICHERHEITSLABOR_20261231.md) and [external review](docs/ARENA_TIEFENPRUEFUNG_20261231.md) for known open findings and gates. Simulated security is not production acceptance; physical hardware, actual identity, network/storage/recovery and independent security acceptance remain mandatory.
