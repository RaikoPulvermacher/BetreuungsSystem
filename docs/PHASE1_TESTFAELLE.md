# Phase 1 – Modellprüfung mit fiktiven Daten

Stand: 22.12.2026. Keine echten Betreutendaten. Die Testvektoren in [phase1_import_cases.json](../tests/fixtures/phase1_import_cases.json) sind für die spätere Implementierung wiederverwendbar.

Ausgangsbetrag 200 EUR ab September. Oktober: 100 EUR; November: 200 EUR. Beträge in Testdaten sind Ganzzahlen in Cent. Auswertungsstichtag 22.12.2026.

| ID | Prüfung | Erwartung | Modellprüfung |
| --- | --- | --- | --- |
| T01 | Chronologisch Oktober, November | 100, dann 200 EUR | Bestanden |
| T02 | November zuerst, Oktober danach | November wartet auf Vorgänger; nach dessen Eintreffen sind beide gültig eingeordnet; aktueller Betrag 200 EUR | Bestanden |
| T03 | Oktober nach beiden Änderungen erneut | Duplikat, weiterhin 200 EUR | Bestanden |
| T04 | Abweichendes Aktenzeichen | Konflikt, weiterhin 200 EUR | Bestanden |
| T05 | Gleiche Änderungs-ID mit verändertem Inhalt | Konflikt, bestätigter Stand bleibt erhalten | Bestanden |
| T06 | Falscher alter Betrag | Konflikt, kein fachliches Überschreiben | Bestanden |
| T07 | Änderung erst ab Januar 2027 gültig | Speichern, am Stichtag noch 200 EUR | Bestanden |
| T08 | Abweichende interne Fall-ID | Ablehnung, weiterhin 200 EUR | Bestanden |

Diese acht Fälle wurden mit einer kleinen isolierten JavaScript-Modellprüfung der angegebenen Vorgängerketten durchgespielt. Keine MySQL-Datenbank oder produktive API war beteiligt. Die spätere Implementierung muss dieselben Fälle unabhängig erneut bestehen. Keine vollständige Behandlung paralleler Änderungen, Berechtigungsprüfung, Korrekturereignisse oder Kryptografie getestet.

## Bekannte Fehler aus der Bestandsanalyse

- B-001: T01–T03 prüfen die gewünschte zeitliche Einordnung und Duplikaterkennung auf Modellebene.
- B-003: T04 und T08 prüfen die Fallzuordnung auf Modellebene.
- B-002: Als verbindliche Entwurfsregel keine Übertragung personenbezogener Formularinhalte über generierte externe Suchlinks. Die tatsächliche Netzwerk- und UI-Prüfung bleibt bis zur Implementierung offen.

## Abnahme Phase 1

Fachliches Datenmodell und Testvektoren liegen vor. Vor Phase 2 sind die Modellannahmen gemeinsam zu prüfen, insbesondere die Vorgängerkette, die Organisations-/Fallzuordnung und das Vorgehen bei Altdaten. Dieser Abschnitt beschreibt die ursprüngliche Abnahmebedingung. Phase 1 wurde inzwischen zur Umsetzung freigegeben; siehe [Projektstatus](PROJEKTSTATUS.md).


## English – historical phase 1 model tests

Eight fictional cases were checked in an isolated JavaScript model: chronological events, out-of-order predecessor arrival, duplicate replay, different authority reference, same change ID with conflicting contents, incorrect previous amount, future-effective change, and different internal case ID. Expected behavior: retain the confirmed state on conflicts or unauthorized references; do not make future changes current prematurely. All eight model checks passed; no database or production API was involved. B-002 remains a requirement for network/UI testing. Phase 2 has since been implemented and integration-tested; see [current status](PROJEKTSTATUS.md). These historical results do not replace end-to-end testing.
