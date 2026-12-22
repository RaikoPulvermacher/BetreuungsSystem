# F10 – Zentraler, wiederverwendbarer Datenbestand / Canonical reusable client facts

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

## Prinzip / Principle

DE: Angaben werden unabhängig von einem PDF einmal erfasst, bestätigt, historisiert und anschließend für neue Anträge vorgeschlagen. Ein Formular ist eine Ausgabe bzw. Momentaufnahme, nicht die führende Stammdatenquelle. Vorhandene ausgefüllte Formulare können nach Prüfung einzelne Werte in den zentralen Bestand übernehmen; weder ein PDF-Druck noch eine Formularerstellung ist zur Erfassung erforderlich.

EN: Capture, confirm and version data independently of a PDF, then propose it for subsequent applications. A form is an output/snapshot, not the authoritative master record. Reviewed values from already completed forms may enter the canonical store; no printing or PDF creation required.

## Datenbank / Database

Migration 010 adds three tables (54 total) and guarded stored routines.

| SQL | Deutsch | English |
|---|---|---|
| form_reuse_policies | Wiederverwendungsregeln je semantischem Schlüssel | Reuse policy per semantic key |
| client_fact_series | Datensatzreihe je Person, Schlüssel und Kontext | Fact series per client, key and context |
| client_fact_revisions | Historisierte, bestätigte Einzelwerte und Herkunft | Confirmed historical values and provenance |

29 initial semantic data keys have explicit reuse policies. New supported keys can be registered as data; missing/inactive policy fails closed. / 29 bestehende Datenschlüssel mit expliziten Regeln; weitere als Konfiguration, unbekannte/inaktive Regeln gesperrt.

Examples / Beispiele:
- `person.given_name`, `person.birth_date`, address and contact fields: client-level context, explicit sharing grant. / Personenbezogene Stammdaten nur mit ausdrücklicher Freigabeberechtigung fallübergreifend.
- `benefit.bg_number`, `insurance.member_number`, file references: specific case and institution context; not copied to unrelated authorities. / Fall- und institutionsbezogen.
- `finance.income_minor`, `housing.rent_minor`: case and exact time period; not silently copied into another month. / Fall und konkreter Zeitraum.
- `tax.gross_wage_minor` etc.: application and exact period; no tax-year leakage. / Antrag und Zeitraum, keine Vermischung von Steuerjahren.

Only the actual client's own values are modeled here. Other household members, dependants, third-party account owners, multiple contracts/accounts or employers need explicit subject/instance identity types before automatic reuse. Do not equate applicant, benefit recipient, guardian and third party. / Nur Werte der betreuten Person selbst. Weitere Haushaltsmitglieder, Kontoinhaber, mehrere Verträge/Konten oder Arbeitgeber erst mit expliziter Subjekt-/Instanzidentität wiederverwenden. Rollen nicht vermischen.

## Ablauf / Workflow

1. Manually record a fact without any PDF, or select a reviewed applicant field of a stored form revision. / Wert ohne PDF erfassen oder geprüftes Feld aus vorhandener Formularrevision auswählen.
2. Select person, semantic key and scope; define period or institution when required. / Person, Schlüssel, Geltungsbereich und ggf. Zeitraum oder Institution festlegen.
3. `create_client_fact_series` creates an empty series. `append_client_fact` records a confirmed revision linked to source case and (if form-derived) exact form input revision and mapped field. Form value and semantic key must match. / Serie anlegen, Wert bestätigen; Formularquelle muss exakt passen.
4. Transaction locks series; expected revision must match. Date, status, value type, source and case rights validated; history and audit append atomically. / Transaktion mit Konfliktprüfung, typisiertem Wert, Herkunft, Rechten und Audit.
5. On a new application, resolve its authorized matches via `get_client_fact_as_of`. Explicit person, target case/application, period and institution context. Choose latest effective date, then latest revision, not latest import time. A withdrawal or expiry of the current revision returns no value and does not resurrect older entries. / Aktuell gültigen Wert im passenden Kontext vorschlagen, nicht nach Importreihenfolge. Widerruf/Verfall ergibt keinen Wert.
6. User reviews generated suggestions, updates missing/outdated data, then saves a new independent form snapshot. Historical forms are never changed by a fact update. / Vorschläge überprüfen, fehlende Werte ergänzen, neue Formular-Momentaufnahme speichern. Alte Anträge bleiben unverändert.

## Sicherheit / Security

Separate case grants `facts.confirm` (write), `facts.share` (client-level scope) and `facts.read` (read on BOTH source and destination case). Active membership/account required. A source from another client or organization is prohibited; a source form must have an approved mapping and exact value. No direct unrestricted table access in production. The API derives actor and case from authenticated session, checks legal authority, document release, module state, source rights and privacy. No automated capacity, authority or eligibility determination. / Getrennte Fallrechte; Herkunft und Ziel werden geprüft; Quellwert und Feldzuordnung müssen stimmen. Keine direkten Tabellenrechte in Produktion; Identität aus Sitzung und zusätzliche fachliche/technische Prüfung im Backend.

The read routine returns candidates, not final truth. It does not update a form. Date values are ISO strings, integer money in cents. Manually confirmed values and source form values are not automatically true. Confirm recent/relevant values; don't transfer signatures, authority-only fields, legal declarations, prior yes/no assertions or third-party data blindly. Reuse should never silently approve or send a form. / Kandidat ist keine automatische fachliche Bestätigung; benutzerseitige Prüfung erforderlich.

DE: Noch kein fertig implementierter Generik-Resolver, keine API/GUI, keine automatische Übernahme von 1.341 PDF-Feldern. Bestehende Adress-/Kontakt- und Finanzmodule müssen später über geprüfte Resolver synchronisiert werden; keine automatischen Mehrfachschreibvorgänge oder Schattenstammdaten. Richtlinien für Aktualitätswarnungen, Mehrfachwerte, Korrektur/Widerruf, Aufbewahrung, Löschung und ggf. Verschlüsselung vor Pilotbetrieb festlegen. Prozeduren für bestätigte Fakten sind Datenbankbasis; API muss Benutzer aus Sitzung beziehen, Rechte und Modulfreigabe prüfen, keine vom Client behauptete Akteur-ID akzeptieren.

EN: No complete generic resolver, API/UI or automatic mapping of all 1,341 actual PDF fields. Address/contact and finance modules later need verified source resolvers and synchronization; avoid dual writes or shadow master data. Define freshness warnings, multi-value handling, correction/revocation, retention, deletion and encryption before pilot. Procedures establish database foundation, not finished production authorization.

[MySQL 8.4: alle zehn Migrationen und neun Testgruppen bestanden / all ten migrations and nine test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51066365735).


## Datenschutz und geprüfte Übernahme / Privacy and checked transfer (Migration 013)

Fünf zusätzliche Tabellen (81 insgesamt). Getrennte Datenschutzhinweise, fallbezogene Einwilligungs-/Schweigepflichtprüfung, Versicherungsvertragsidentität und transaktionale Feldübernahme mit Konfliktbegründung und Ausgabesperre. / Five additional tables (81 total): notice evidence, disclosure review, policy identity and transactional field copy, conflict rationale and output guard. 29 Wiederverwendungsregeln, 27 aktiv; Policen-/Schadennummern generisch deaktiviert, bis der konkrete Vertrags-/Schadenkontext geprüft werden kann. / 29 reuse rules, 27 active; unsafe generic policy/claim keys disabled.

[Zweisprachige Spezifikation, PDF-Anlage und PAP / Bilingual specification, PDF annex and flow](PRIVACY_TRANSFER_CONSISTENCY.md).

- [ ] Rechtlich geprüfte Datenschutzhinweise und separate freiwillige Einwilligungs-/Schweigepflichtentbindung als dynamische PDF-Anlage, Nachweiserfassung und aktuelle Widerrufs-/Geltungsprüfung vor jeder Weitergabe. / Reviewed privacy information, separate optional consent/release PDF annex, evidence and per-disclosure validity/revocation checks.
- [ ] Zielkontext für Versicherungsvertrag, versichertes Objekt, Schadenfall, Behörden und Zeiträume eindeutig binden; Abweichungen anzeigen, Pflichtbegründung erfassen und freigeben, offene Konflikte nicht exportieren. / Bind exact insurance contract, insured object, claim, authority and period; show differences, require rationale, approve and block unresolved output.
- [ ] Vollständige Feld-/Format-/Pflichtfeldprüfungen, UI, Berechtigungs- und Regressionstests mit fiktiven Daten. / Full mapping, format and required field checks, UI, permissions and regression tests with fictional data.
