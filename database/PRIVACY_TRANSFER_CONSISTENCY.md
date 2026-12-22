# Datenschutz, Schweigepflicht und Konsistenz / Privacy, confidentiality and consistency

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

## Deutsch

Migration 013 fügt fünf Tabellen und eine transaktionale Übernahmeroutine hinzu. Der Bestand zählt damit 81 Tabellen und 13 Migrationen. Alle Beispiele sind fiktiv.

### Datenschutz und Schweigepflicht sind getrennte Prüfungen

- Datenschutzhinweise nach Art. 13/14 DSGVO: Verantwortlicher/Kontakt, Zwecke, Rechtsgrundlagen, Empfänger, Speicherfristen, Rechte und Beschwerdemöglichkeit, ggf. Übermittlung/weitere Pflichtangaben. `privacy_notice_records` dokumentiert Version und Aushändigung; Bestätigung ist keine Einwilligung, Verweigerung einer Empfangsbestätigung ist keine Verweigerung der Betreuung.
- Eine Einwilligung (Art. 6, 7, ggf. ausdrückliche Einwilligung Art. 9 DSGVO) und eine Schweigepflichtentbindung (§ 203 StGB) sind differenziert pro Zweck und Datenkategorie zu prüfen. Möglich sind andere tatsächlich anwendbare gesetzliche Grundlagen; die konkrete Rechtsgrundlage und Offenbarungsbefugnis sind zu dokumentieren.
- Eine Betreuung, auch mit mehreren Aufgabenbereichen, nimmt dem Betreuten nicht automatisch seine Einwilligungsfähigkeit. Wünsche berücksichtigen (§§ 1815, 1821, 1823 BGB). Bei einer konkreten fehlenden Entscheidungsfähigkeit und wirksamer einschlägiger Vertretungsmacht kann der Betreuer unter den rechtlichen Voraussetzungen handeln. Kein automatischer Unterschriftenersatz. Der Arzt/die Praxis prüft seine eigene Offenbarungsbefugnis; die Software ersetzt diese Prüfung nicht.
- `disclosure_review_versions`: benannte Quelle (z. B. Arzt/Praxis, Psychiatrie), Empfänger (konkretes Büro oder konkrete Institution), Zweck, Datenkategorien, Art. 6 und ggf. Art. 9, Schweigepflichtgrund, Entscheidungsträger, einzelfallbezogene Einwilligungsfähigkeit, geprüfte gerichtliche Revision/Aufgabenbereich falls Vertretung, Nachweisdokument, Beginn/Ende, Begründung und Status. Gesundheitsdaten benötigen zusätzliche Rechte. Ein Status „reviewed“ dokumentiert Prüfung, ist **keine technische oder rechtliche Versandfreigabe**. Widerruf, Verweigerung und Fristablauf separat; kein Wiederaufleben derselben widerrufenen Erklärung. Künftiger Backend-Resolver muss bei jeder tatsächlichen Datenanforderung den aktuellen Status, die Gültigkeit, den Umfang, die konkrete Rechtsgrundlage und den Willen prüfen.
- Notwendige Datenverarbeitung und freiwillige Einwilligung nicht vermengen. Keine vorangekreuzten Erklärungen, keine pauschale Entbindung aller Ärzte, keine erzwungene Einwilligung. Gesundheitsdaten nicht automatisch an LLM oder Dritte senden.

Quellen: [DSGVO Art. 5–9, 13–14](https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX%3A32016R0679), [§ 203 StGB](https://www.gesetze-im-internet.de/stgb/__203.html), [§ 1821 BGB](https://www.gesetze-im-internet.de/bgb/__1821.html), [§ 1823 BGB](https://www.gesetze-im-internet.de/bgb/__1823.html), [KBV/BÄK Empfehlungen zur ärztlichen Schweigepflicht](https://www.bundesaerztekammer.de/fileadmin/user_upload/BAEK/Themen/Recht/KBV_BAEK_aerztliche_Schweigepflicht_2025.pdf).

### PDF-Anlage (Entwurf, kein rechtsgeprüftes Formular)

**A. Datenschutzhinweise** separat und unabhängig von Einwilligung. Platzhalter für die tatsächlichen Pflichtangaben; Empfang optional bestätigen.

**B. Freiwillige, zweckgebundene Einwilligung / Schweigepflichtentbindung** getrennt auswählbar. Je Erklärung:

- Betroffene Person, konkrete Praxis/Person bzw. Institution, genau bezeichneter Empfänger, Richtung.
- Zweck, erforderliche Kategorien (z. B. bestimmter Befund, Zeitraum, notwendige Bescheinigung), ausdrücklich nicht freigegebene Kategorien, Gültigkeit.
- Erläuterung der Freiwilligkeit, Widerrufsmöglichkeit für die Zukunft und Kontakt für den Widerruf, Folgen der Verweigerung nur soweit einschlägig.
- Auswahl: Zustimmung / Ablehnung / später besprechen. Keine Vorauswahl.
- Ort, Datum, Unterschrift/Nachweis; bei rechtlich zulässiger Vertretung Name/Rolle, konkrete gerichtliche Bestellung und begründete Einzelfallprüfung; bei anderer Rechtsgrundlage dokumentierte Norm und Umfang statt erzwungener Unterschrift.
- Das Büro muss Inhalte, Verantwortlichkeit, Kontakt, tatsächliche rechtliche Grundlage und Aufbewahrungsregeln vor Freigabe mit Datenschutz-/Rechtsfachleuten prüfen.

### Konsistenz bei Formularfeldern

```mermaid
flowchart TD
 A[Bestätigter Wert / Confirmed value] --> B{Gleiche Person, Kontext, Gültigkeit, Feld und Rechte?}
 B -- Nein / No --> X[Stoppen / Block]
 B -- Ja / Yes --> C{Zielfeld belegt? / Target populated?}
 C -- Nein / No --> D[Neue unveränderliche Formularrevision / New immutable revision]
 C -- Ja / Yes --> E{Wert exakt gleich? / Exact match?}
 E -- Ja / Yes --> F[Übereinstimmung protokollieren / Log match]
 E -- Nein / No --> G[Konflikt offen, PDF gesperrt / Conflict, output blocked]
 G --> H{Manuelle Prüfung und Pflichtbegründung / Required rationale}
 H -- Ziel behalten / Keep target --> I[Begründung protokollieren / Log rationale]
 H -- Quelle übernehmen / Use source --> D
 D --> J[Herkunft und Revision dokumentiert / Provenance recorded]
 I --> J
 F --> J
```

`transfer_verified_form_field` führt in einer Transaktion Rechte-, Personen-, Feld-, Vorlagen-, Gültigkeits- und Versionsprüfung aus. Es nutzt die aktuelle bestätigte Quellenrevision zum geprüften Stichtag und die neueste Zielrevision. Fehlendes Feld: tatsächliche Kopie in neue unveränderliche Formularrevision. Gleicher JSON-Wert: keine neue Revision. Unterschied: offener Konflikt; keine stille Änderung. Bei ausdrücklicher Entscheidung, alten Zielwert zu behalten oder Quelle zu übernehmen, ist eine nichtleere Begründung obligatorisch. Alte Werte und Quell-/Zielrevision bleiben erhalten; Audit ohne Klartextwerte; keine PDF-Ausgabe mit offenem protokolliertem Konflikt. Die Gründe sind für autorisierte Bearbeiter einzusehen, nicht automatisch Teil der amtlichen PDF. Keine Leerzeichen als Begründung.

Die Routine erlaubt absichtlich zunächst ausschließlich kontextfreie, gemäß Policy wiederverwendbare Fakten. Kontextgebundene Felder (Leistungszeitraum, Behörde, Versicherungsvertrag, Schadenfall usw.) müssen bis zur geprüften Zielkontext-Zuordnung manuell behandelt werden. Auch zukünftige Choice-/Format-/PDF-Repräsentation und Pflichtfeldprüfungen benötigen vollständigen Renderer und Mapping. Kein direkter Tabellenzugriff für App/Portal; Server muss actor aus authentifizierter Sitzung binden und nur geprüfte Routinen zugänglich machen. Der Konfliktschutz umfasst protokollierte Konflikte dieser Routine, keinen vollständigen fachlichen Abgleich beliebiger anderer Schreibwege.

### Verträge und Versicherungen

- `insurance_type_catalog`: 11 erweiterbare Versicherungstypen, deutsch und englisch.
- `insurance_contract_details`: genau eine Versicherungsart und ein versichertes Objekt pro Vertrag und Revision. Versicherer und Vertragsnummer aus `client_contract_versions`. Mehrere Policen beim gleichen Anbieter ebenso möglich wie gleiche Versicherungsart bei unterschiedlichen Anbietern.
- Beispiel nur fiktiv: Hund A – Tierhalterhaftpflicht – Versicherung A – Vertrag X; Person A – Privathaftpflicht – Versicherung A – Vertrag Y; Hund B – Tierhalterhaftpflicht – Versicherung B – Vertrag Z. Keine Schlussfolgerung aus Art oder Anbieter alleine.
- Die bisherigen generischen Wiederverwendungsregeln für Policen-/Schadennummer wurden deaktiviert (Historie bleibt bestehen), da der Versicherer allein keine Police identifiziert. Zukünftiges explizites Vertrags-/Schadenfall-Mapping ist ein eigener Meilenstein. Keine automatische Vertragsnummernübernahme ohne diesen Kontext.

## English

Migration 013 adds five tables: privacy notice delivery evidence, purpose-bound disclosure review revisions, extensible insurance type catalog, contract-specific insurance details, and immutable field transfer event history.

Privacy information is distinct from consent and confidentiality release. A guardianship appointment does not automatically remove capacity or override medical confidentiality. Assess the specific decision, the client's wishes, actual applicable legal basis under GDPR Arts. 6/9, confidentiality basis, the verified court mandate if representation is justified, recipient, purpose, categories, validity and evidence. A review record is not a permission grant or automatic authorization to send. Separate optional consent and confidentiality release in the future PDF, with no preselected answer, refusal and future withdrawal. The provider must independently assess disclosure. A reviewed PDF template, retention, access, secure channels and per-request authorization checks remain required.

A transfer procedure compares verified canonical source values and the actual latest target draft, rejecting stale revisions, mismatched fields, people, contexts and absent grants. If absent, copy to a new immutable draft revision in the same transaction. If equal, log match. If different, create a pending conflict and block PDF output for recorded unresolved conflicts. Explicitly keep target or use source only with a nonblank reason, recorded with exact source and target revisions. Old drafts remain unchanged. Current support covers context-free reuse only; authority, time, contract and claim context bindings need further implementation. No automatic external submission.

Insurance is keyed to the actual contract revision, with classification, insured object, provider and policy reference separated. Do not equate personal liability and pet owner's liability, or policies of different people or providers. The generic policy/claim reuse rules based on insurer alone are disabled, preserving historical records.

## Noch offen / Pending

Actual bilingual PDF generation, legally reviewed privacy text per office, authenticated signature evidence, current disclosure-review resolver and expiry/revocation notification, secure transmission, full context binding for insured objects/policy/claim and other repeatable facts, field mapping, full-form validation, audit/permissions and security acceptance. Test with fictitious data only; no real client or insurance data in this public project.


[MySQL 8.4 – 13 Migrationen und 11 Testgruppen erfolgreich / 13 migrations and 11 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51071248690) (22.12.2026). Fiktive Testdaten; kein produktiver Betrieb und keine rechtliche/Datenschutzabnahme. / Fictional test data only; no production or legal/privacy acceptance.
