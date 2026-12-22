# Erweitertes Profil und Neuaufnahme / Extended profile and onboarding

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

## Deutsch

Migration 011 erweitert das fallbezogene Profil um 18 Tabellen:
- Hilfenetz: Hausärztinnen/Hausärzte, Fachärzte, Psychologen, Psychiater, Psychotherapeuten, Kliniken, Pflege, Tagesstätten, Assistenz, betreutes Wohnen, weitere Einrichtungen und Vertrauenspersonen. Anschrift, Telefon, E-Mail, Fachrichtung und Gültigkeit. Ein Kontakt zu einem Betreuer belegt keine gerichtliche Bestellung.
- 12 Beschäftigungsarten, 18 Leistungsarten (u. a. SGB II, III, XII, Rente, Pflege, Teilhabe), mehrere parallele Leistungsfälle, zuständige Behörde, Bescheid, Geltungszeitraum, nächste Prüfung.
- Gesundheitsangaben getrennt nach Diagnose, Einschränkung und Unterstützungsbedarf; Eigenangabe vs. dokumentierter Befund; optional Klassifikationssystem und Code. GdB-Bescheid mit 20–100 in Zehnerschritten (kein Prozentwert), Merkzeichen, Pflegegrad 1–5 separat; unbekannt/beantragt/nicht festgestellt sind eigene Zustände. Keine automatische Ableitung von Erwerbsfähigkeit, Leistungsanspruch oder rechtlicher Handlungsfähigkeit. [§ 152 SGB IX](https://www.gesetze-im-internet.de/sgb_9_2018/__152.html).
- Haushalt, Aufgaben/Termine/Fristen, eingehende und ausgehende Korrespondenz, Verträge, Konten, Buchungen und Vermögenspositionen. Kein Bankzugriff, keine Überweisung, keine vollständige Rechnungslegung. Keine PINs, Passwörter oder unmaskierte Kontoreferenzen in der Kontentabelle.
- Versionen, Quellen, Organisations-/Fall-/Klientenschlüssel und explizite Schreibrechte. Geschützter Gesundheitsleseaufruf: `get_case_health_profile` (aktives `health.read`); für die übrigen Bereiche sind autorisierte Lese-/Schreib-API und transaktionale Auditierung noch zu implementieren. Datenbank-Testbenutzer sind keine produktiven Benutzer. Rechte- und Zeitprüfung muss bei jedem HTTP-Aufruf erfolgen; Akteur aus authentifizierter Sitzung, nicht aus Benutzereingabe.
- Gesundheitsdaten besonders schützen ([Art. 9 DSGVO](https://eur-lex.europa.eu/eli/reg/2016/679/oj/de)); keine automatisierte Weitergabe an Dritte, andere Module oder LLM. Die Rechtsgrundlage und Erforderlichkeit pro Verarbeitung sowie Lösch-/Aufbewahrungskonzept vor Pilotbetrieb klären. GdB-Merkzeichen sind append-only, vollständige transaktionale Versiegelung der Entscheidung und ihrer Merkzeichen folgt. Stammdaten dürfen nicht beliebig als JSON-Freifelder ausgeweitet werden; Kataloge sind erweiterbar.

Migration 012 ergänzt vier Tabellen:
- `court_extraction_candidates`: private gerichtliche Dokumente; PDF-Text/OCR oder manuelle Kandidaten mit Herkunft und Prüfstatus. Kandidaten aktivieren weder Aufgabenkreise noch technische Zugriffsrechte.
- `intake_question_catalog`: 16 zweisprachige, erweiterbare Fragekategorien.
- `case_intake_question_versions`: Liste nur fehlender/zu bestätigender Angaben, Status, Erhebungsweg (Gespräch, PDF, Portal, Büro), Begründung und Quellnachweis; sensible Fragen erfordern zusätzlich Gesundheitsrecht. Antworten nach Prüfung in zuständige kanonische Datenbestände übernehmen, nicht in der Checkliste doppelt speichern.
- `case_guardian_notice_versions`: Empfänger, gerichtliche Revision/Aufgabenbereich, Zweck, Notwendigkeit, Datensparsamkeitsprüfung, Art des Nachweises, Freigabe und dokumentierter Versand. Eine Versanddokumentation erfordert eine passende vorherige Freigabe. Kein Versanddienst implementiert.

### Aufnahme-PAP / Intake flow
```mermaid
flowchart TD
 A[Neuer Fall / New case] --> B[Gerichtsdokument privat erfassen / Capture court document privately]
 B --> C[PDF OCR Kandidaten / PDF OCR candidates]
 C --> D{Fachlich geprüft? / Human verified?}
 D -- Nein / No --> C
 D -- Ja / Yes --> E[Bestellung, Wortlaut und Gültigkeit / Appointment, wording and validity]
 E --> F[Vorhandene Fakten prüfen / Check existing facts]
 F --> G[Individueller Aufnahmebogen / Individual intake form]
 G --> H[Antworten prüfen und bestätigen / Review and confirm answers]
 E --> I[Relevante Empfänger vorschlagen / Propose relevant recipients]
 I --> J{Notwendig, rechtlich gedeckt und minimal? / Necessary, authorized and minimal?}
 J -- Nein / No --> K[Nicht übermitteln / Do not disclose]
 J -- Ja / Yes --> L[Manuelle Freigabe / Manual approval]
 L --> M[Gesicherter Versand und Nachweis geplant / Secure dispatch and evidence planned]
 H --> N[Fallprofil und offene Aufgaben / Profile and open work items]
 M --> N
```

Gericht liefert im Regelfall die Bestellungsurkunde: Person/Betreuer, Aufgabenkreise, ggf. Einwilligungsvorbehalt, vorläufige Befristung und Befreiungen. Gerichtsbeschluss kann weitere Angaben enthalten. Nur tatsächlich enthaltene Daten als Kandidaten übernehmen; keine Diagnosen oder Kontodaten erfinden. [§ 290 FamFG](https://www.gesetze-im-internet.de/famfg/__290.html), [§ 1815 BGB](https://www.gesetze-im-internet.de/bgb/__1815.html), [§ 1821 BGB](https://www.gesetze-im-internet.de/bgb/__1821.html), [§ 1823 BGB](https://www.gesetze-im-internet.de/bgb/__1823.html).

| Aufgabe (Beispiel) | Möglicher Empfänger (nur relevant/erforderlich) |
|---|---|
| Behörden/Sozialleistungen | aktuelles Jobcenter, Sozialamt, Arbeitsagentur, Rentenstelle |
| Vermögenssorge/Konto | tatsächlich kontoführende Bank, relevante Gläubiger |
| Gesundheit/Versicherung | tatsächlich behandelnde Praxis, zuständige Krankenkasse/Pflegekasse |
| Wohnung/Verträge | Vermieter, Vertragspartner, ggf. Einrichtung |
| Sonstige Aufgabe | fallbezogen prüfen; kein pauschaler Verteiler |

Der Betreuer prüft tatsächliche Zuständigkeit/Notwendigkeit, konkreten gerichtlichen Umfang, Wünsche, Empfänger und möglichst engen Nachweis (bei Bedarf eingeschränkte Urkunde vom Gericht nach § 290 Abs. 2 FamFG). Keine pauschale Übersendung des gesamten Beschlusses oder Ausweises. Keine automatische Vertretung von Personen; ein Einwilligungsvorbehalt ist separat zu erfassen. Der Betreuer kann nicht automatisch sämtliche Gesundheitsdaten an alle Empfänger geben. Bei Änderung der Bestellung erneut prüfen; aktuelle technische Zugriffsbeschränkung unabhängig von Gerichtsbeschluss.

### Individueller Aufnahmebogen (Entwurf)
Wird später aus der Checkliste als private PDF und/oder gesichertes Portalformular generiert. Bereits bestätigte und erlaubte Werte erscheinen zur Bestätigung; fehlende Werte werden gezielt abgefragt. Auswahlfelder „unbekannt“, „nicht zutreffend“, „möchte ich besprechen“; keine erzwungene Angabe. Fragen nach Namen/Kontakt, Haushalt/Wohnen, gewünschter Unterstützung, Beschäftigung, Leistungen, Arzt-/Hilfenetz, ggf. GdB-/Pflegebescheid, Versicherungen, Bank-/Vertragsangelegenheiten oder fehlenden Belegen ausschließlich fallbezogen. Gesundheitsangaben getrennt und nicht im allgemeinen Formular anzeigen. Keine automatisierte Unterschrift. Das öffentliche Repository enthält nur den Entwurf und kein ausgefülltes personenbezogenes Formular.

## English

Migration 011 adds 18 case-bound tables for the care network, employment episodes, multiple benefits, health conditions and documented disability degree and marks, care grade, household, appointments/tasks/deadlines, correspondence, contracts, bank-account metadata, ledger entries and financial positions. It includes 20 network roles, 12 employment statuses, 18 benefit programs and eight disability marks. Health read requires an explicit active case permission; do not infer capacity, eligibility or legal appointment. Unknown/ pending is not zero. German disability degree is not a percentage. Versioned records are append-only for operational history; production retention/erasure, permission-safe reads, actor binding, full revision sealing, auditing and encryption require further work.

Migration 012 adds four tables for court document extraction candidates, the bilingual intake question catalog, case-specific intake checklist and reviewed guardian notices. Court PDFs/ OCR never automatically establish facts or legal or technical authority. Confirm exact scope and effective dates against the actual order. Check actual recipients, necessity and minimal disclosure; a bank, insurer, agency or doctor is a possible recipient only where appropriate. A restricted certificate may be requested under § 290(2) FamFG; do not send all court documents to every contact.

The individual intake PDF/portal form is a planned renderer, not a finished PDF. It should show only appropriate already-confirmed facts for correction and ask remaining questions. Keep sensitive data separate. After human confirmation, write answers into the corresponding canonical records. Sending a notice requires reviewed current scope, explicit approval and evidence; the schema does not send anything. No real data, appointments, identities or original Adrian files in the repository.

## Ausstehend / Pending

- Backend/OCR and form resolver, private storage, per-domain read permissions, identity binding, transaction/audit and all PDF/portal generation. / Backend, OCR und Formularresolver, privater Speicher, Leserechte je Bereich, Identitätsbindung, Transaktionen/Audit und PDF/Portal-Erzeugung.
- Catalog-driven recipient suggestions, restricted-certificate verification, approval and dispatch adapter with revalidation, secure notification, change/expiry review. / Empfängervorschläge, Nachweisprüfung, Freigabe und Versandadapter mit erneuter Prüfung, Benachrichtigung und Änderungsprüfung.
- Role-separated DB service account, encryption, key management, backup/recovery, retention and deletion; no raw table grants to end users. / Getrenntes DB-Dienstkonto, Verschlüsselung, Schlüsselverwaltung, Backup/Wiederherstellung, Löschung und Aufbewahrung.
- Additional channels and providers stay configurable; no hard-coded real institution or person. / Erweiterbare Kanäle und Anbieter; keine fest codierten echten Stellen oder Personen.


[MySQL 8.4 – 12 Migrationen angewendet und 10 Testgruppen bestanden / 12 migrations applied and 10 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51070138301) (22.12.2026). Ausschließlich fiktive Testdaten; keine Produktions- oder Datenschutzabnahme. / Fictional test data only; no production or privacy acceptance.


## Datenschutz und geprüfte Übernahme / Privacy and checked transfer (Migration 013)

Fünf zusätzliche Tabellen (81 insgesamt). Getrennte Datenschutzhinweise, fallbezogene Einwilligungs-/Schweigepflichtprüfung, Versicherungsvertragsidentität und transaktionale Feldübernahme mit Konfliktbegründung und Ausgabesperre. / Five additional tables (81 total): notice evidence, disclosure review, policy identity and transactional field copy, conflict rationale and output guard. 29 Wiederverwendungsregeln, 27 aktiv; Policen-/Schadennummern generisch deaktiviert, bis der konkrete Vertrags-/Schadenkontext geprüft werden kann. / 29 reuse rules, 27 active; unsafe generic policy/claim keys disabled.

[Zweisprachige Spezifikation, PDF-Anlage und PAP / Bilingual specification, PDF annex and flow](PRIVACY_TRANSFER_CONSISTENCY.md).

- [ ] Rechtlich geprüfte Datenschutzhinweise und separate freiwillige Einwilligungs-/Schweigepflichtentbindung als dynamische PDF-Anlage, Nachweiserfassung und aktuelle Widerrufs-/Geltungsprüfung vor jeder Weitergabe. / Reviewed privacy information, separate optional consent/release PDF annex, evidence and per-disclosure validity/revocation checks.
- [ ] Zielkontext für Versicherungsvertrag, versichertes Objekt, Schadenfall, Behörden und Zeiträume eindeutig binden; Abweichungen anzeigen, Pflichtbegründung erfassen und freigeben, offene Konflikte nicht exportieren. / Bind exact insurance contract, insured object, claim, authority and period; show differences, require rationale, approve and block unresolved output.
- [ ] Vollständige Feld-/Format-/Pflichtfeldprüfungen, UI, Berechtigungs- und Regressionstests mit fiktiven Daten. / Full mapping, format and required field checks, UI, permissions and regression tests with fictional data.
