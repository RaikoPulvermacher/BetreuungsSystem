# F8 – Amtliche PDF-Formulare / Official PDF forms

## Ziel / Goal

DE: Stammdaten und antragsbezogene Angaben einmal erfassen, berechtigt für amtliche Formulare wiederverwenden, ergänzen, prüfen und als ausgefüllte PDF-Datei bereitstellen. Keine automatische Unterschrift oder Übermittlung. Die amtliche Originalvorlage bleibt bytegenau erhalten; Ausgabe als separate Datei. Neue Formulare, Formularstände und unterstützte Eingabefelder sind datengetrieben ergänzbar.

EN: Enter client and application data once, reuse authorized values for official forms, complete and review them, and produce a filled PDF. No automatic signature or submission. Preserve the exact original template; produce a separate output. New forms, revisions and supported fields can be added as data.

## Startverzeichnis / Initial directory

| Code | Deutsch | English | Offizielle Einstiegsseite / Official entry point |
|---|---|---|---|
| sgb2_ha | SGB II – Hauptantrag | SGB II – initial application | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb2_wba | SGB II – Weiterbewilligungsantrag | SGB II – renewal application | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb2_vaem | SGB II – Veränderungsmitteilung | SGB II – change notification | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb2_kdu | SGB II – Unterkunft und Heizung | SGB II – housing and heating | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb2_ek | SGB II – Einkommen | SGB II – income | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb2_vm | SGB II – Vermögen | SGB II – assets | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb2_ki | SGB II – Kind | SGB II – child | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb2_wep | SGB II – weitere Person | SGB II – additional person | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb2_hg | SGB II – Haushaltsgemeinschaft | SGB II – household community | [Quelle / Source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) |
| sgb12_basic | SGB XII – Grundsicherung im Alter und bei Erwerbsminderung | SGB XII – basic income in old age and reduced earning capacity | Regional / institution-specific; pending |
| sgb12_living | SGB XII – Hilfe zum Lebensunterhalt | SGB XII – subsistence assistance | Regional / institution-specific; pending |
| housing_benefit | Wohngeldantrag | Housing benefit application | Regional / institution-specific; pending |
| pension_r0100 | R0100 – Versichertenrente | R0100 – insured person's pension | [Quelle / Source](https://www.deutsche-rentenversicherung.de/SharedDocs/Formulare/DE/_pdf/R0100.html?groupName_str=formulare) |
| pension_v0100 | V0100 – Kontenklärung | V0100 – pension account clarification | [Quelle / Source](https://www.deutsche-rentenversicherung.de/SharedDocs/Formulare/DE/_pdf/V0100.html) |
| health_cost | Antrag auf Kostenübernahme | Application for coverage of costs | Regional / institution-specific; pending |
| care_benefits | Antrag auf Pflegeleistungen | Application for long-term care benefits | Regional / institution-specific; pending |
| disability | Antrag zur Feststellung der Behinderung | Application for disability assessment | Regional / institution-specific; pending |
| court_report | Betreuungsbericht | Guardianship report | Regional / institution-specific; pending |

DE: Katalogeinträge sind **Formulargruppen, keine geprüften PDF-Dateien**. Die offizielle [Downloadseite der Bundesagentur](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) führt aktuell Grundsicherungsgeld-Hauptantrag und WBA; VÄM-PDF ggf. beim Jobcenter anfordern. Ältere HA/WBA-Versionen verwenden die Bezeichnung Bürgergeld. SGB II und SGB XII sind getrennte Formularfamilien. Für regionale und institutionseigene Vorlagen die zuständige Stelle verifizieren. Die Kandidatenliste ist bewusst nicht vollständig.

EN: Catalog records are form families, not verified PDF files. The official agency download catalog currently lists the basic income application and renewal; request a change-notification PDF from the jobcenter where necessary. Older HA/WBA revisions use Bürgergeld. SGB II and SGB XII remain separate form families. Verify the responsible office for local or institution-specific templates. Candidate list is intentionally non-exhaustive.

## Ablauf / Workflow

1. Offizielle Quelle und Zuständigkeit feststellen; PDF separat in geschützten Vorlagenspeicher importieren, SHA-256, Herkunft, Version, Gültigkeit und Seitenzahl erfassen. / Identify official source and jurisdiction; import into protected storage, record SHA-256, provenance, version, validity and pages.
2. PDF ohne aktive Inhalte in isolierter Verarbeitung prüfen; AcroForm-Feldnamen auslesen bzw. bei statischem PDF geprüfte Seiten-Koordinaten definieren. XFA/dynamische oder nicht sicher unterstützte Vorlagen blockieren. / Inspect PDF in isolated processing without active content; extract AcroForm names or map static PDF coordinates. Block unsupported XFA/dynamic formats.
3. Semantische Feldkennungen zuordnen (Name, Adresse, Aktenzeichen etc.). Fehlende Daten explizit abfragen; nicht raten, nicht aus display_name ableiten. Ausfüllverbote für Behördenfelder und Unterschriften. / Map semantic keys; explicitly request missing data, never guess or derive names from display_name. No filling authority-only or signature fields.
4. Mapping und Vorlage visuell prüfen; freigeben. Änderungen an PDF oder Mapping = neue Vorlage/Revision, keine Änderung historischer Zuordnungen. / Visually verify mapping and template; approve. Any PDF or mapping correction creates a new revision.
5. Authentifizierte Person oder Betreuer wählt Fall und Antrag. Nur mit Fallrechten sowie aktivem Antrags-/Dokumentmodul Daten vorschlagen, Eingaben ergänzen, Pflichtfelder, Abhängigkeiten, Auswahlwerte, Format, aktuelle Gültigkeit und Zuständigkeit prüfen. / Authorized client or guardian selects case/application. Require case grants and activated modules, suggest permitted data, validate required and conditional fields, options, formats, validity and jurisdiction.
6. Versionierten Datenstand und Vorschau erzeugen. PDF renderer uses validated mappings, never executes template JS or arbitrary expressions. Keine unbeabsichtigte Änderung an amtlichem Layout, Barcodes oder Seitenzahl; Überläufe, fehlende Schriftzeichen, Auswahlmarkierungen und Druckansicht prüfen. / Produce versioned data and preview without executing scripts. Preserve layout, barcodes and page count; check overflow, fonts, choices and print view.
7. Nutzer prüft und bestätigt; PDF-Kopie mit Prüfsumme in fallbezogener Dokumentenablage speichern. Unterschrift und Versand bleiben getrennte, ausdrücklich autorisierte Vorgänge. / User reviews and confirms; store PDF copy/hash in protected case document storage. Signature and dispatch remain separate authorized actions.

## Datenmodell / Data model

- `form_families`: 18 initiale Formulargruppen, Institutionstyp, DE/EN, Einstiegsquelle. / 18 form families, type, bilingual label, catalog source.
- `form_data_fields`: 17 stabile semantische Datenschlüssel mit Typ; keine personenbezogenen Werte. / 17 stable semantic keys and types, no personal values.
- `form_template_versions`: exakte PDF-Prüfsumme, Quelle, Speicherreferenz, Seitenzahl, regionale/örtliche Zuordnung, PDF- und Mappingrevision. / Exact file hash, source, storage pointer, pages, territory, PDF and mapping revisions.
- `form_template_fields`: Feldname oder Koordinaten, Datenart, semantischer Schlüssel, Eigentümer, Pflichtfeld, Auswahlabbildung. / Field name or rectangle, typed semantic key, owner, required flag and option mapping.
- `form_template_approvals`: Freigabe je Büro, einseitiger Widerruf, eingefrorene Zuordnung; keine automatische Behördenfreigabe. / Office-specific approval, one-way withdrawal, sealed mapping; not government approval.
- `form_fill_revisions`: versionierte fall-/antragsgebundene JSON-Eingaben (Feldcode → Wert). Datenbank weist unbekannte, reservierte Felder und falsche JSON-Grundtypen ab. / Versioned case/application-bound input JSON; rejects unknown/reserved fields and incorrect basic JSON types.
- `form_outputs`: erzeugte PDF-Dokumente mit Hash und konkreter Eingaberevision. / Generated PDF documents tied to exact input revision and hash.

## Erweiterbarkeit und Grenzen / Extensibility and limits

DE: Vorlagen und Mappings werden im Katalog gepflegt, nicht im HTML fest verdrahtet. Generische Renderer für AcroForm/Overlay, sichere Feldresolver, Listen/Wiederholungsgruppen, deklarative Abhängigkeiten (keine ausführbaren Skripte), validierte Auswahlwerte/Daten/Geldbeträge/IBAN, PDF-Preflight, Vorschau, Beleglisten und Aktualisierungsdienst folgen. Bestehende Datensätze bleiben an alte Formversionen gebunden; veraltete/fehlerhafte Vorlagen widerrufen, neue Vorlagen nach Prüfung freigeben. Keine automatische Evaluierung rechtlicher Anspruchsvoraussetzungen. Keine pauschale Vollständigkeitsgarantie. Formulare sind deutschsprachige Behördenoriginale; Systemmetadata zweisprachig.

EN: Configure templates rather than hardcoding HTML. Generic AcroForm/overlay renderer, authorized field resolver, repetition groups, declarative dependencies (no executable scripts), validation, PDF preflight, preview, attachments and update service are pending. Historic results remain bound to prior template versions; withdraw obsolete/incorrect templates and approve new ones after review. No automatic eligibility decisions or universal coverage guarantee. Official PDFs preserve original language; system metadata bilingual.

DE: Migration 007 lieferte die Datenbankbasis zunächst mit fiktiven PDF-Feldern. Seit Migration 009 wurden 15 echte BA-Formulare lokal geprüft, 1.341 Felder und 64 Mapping-Kandidaten erfasst. Keine Original-PDF-Dateien im öffentlichen Repository. Die Tests simulieren Hashes und Feldnamen ausschließlich mit fiktiven Daten. Kein produktiver Download, Renderer, Zugriffsschutz, Freigabeprozess, automatische Aktualisierung oder Versand. Die Datenbank-Freigabeprüfungen ersetzen nicht die serverseitige rollenbasierte Autorisierung; keine direkten Tabellenrechte in Produktion. Rechte der Behördenvorlagen vor Weiterverteilung klären; öffentlich nur eigene Metadaten/Quellenlinks. Detaillierte Prüfung von Formulartypen, Versionsgültigkeit, Zuständigkeit, Feldoptionen, bedingten Pflichtfeldern und visueller Ausgabe bleibt notwendig.

EN: Migration 007 establishes schema only. No official PDFs downloaded, verified or uploaded, no guessed PDF field names. Tests simulate hashes and mappings using fictional data. No production download, renderer, authorization, review workflow, automatic update or dispatch. Database approval checks do not replace server-side RBAC; no direct table grants in production. Check redistribution rights before publishing templates; public repo contains only original metadata and source links. Detailed checks of form types, validity, jurisdiction, option values, conditional requirements and visual output remain necessary.

[MySQL 8.4: alle sieben Migrationen und sechs Testgruppen bestanden / all seven migrations and six test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51061403900).

## Erweiterter Katalog F9 / Extended catalog F9

Migration 008 erweitert den Startkatalog auf 86 Formulargruppen, einschließlich allgemeiner Verwaltungsverfahren, Versicherungen und jahresbezogener Einkommensteuerformulare. / Migration 008 expands the initial catalog to 86 form families, including general administrative procedures, insurance and annual income tax forms. [Details](ADMINISTRATION_TAX.md). [MySQL 8.4 – alle acht Migrationen und sieben Testgruppen bestanden / all eight migrations and seven test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51062434388).

## Erste echte PDF-Integration / First actual PDF integration (22.12.2026)

Migration 009: 93 Formulargruppen, weiterhin 51 Tabellen. 15 amtliche Jobcenter-PDFs (Stand 10/2026) lokal unverändert heruntergeladen und technisch analysiert; 1.341 tatsächliche PDF-Felder und 64 erste Zuordnungskandidaten. HA/WBA mit je acht fiktiven Feldern ausgefüllt und geprüft. Ein PDF (SV) wegen eingebetteter Datei blockiert. Keine dritte Seite oder Original-PDF-Datei im öffentlichen Repository; privater Originaldatei-Import über Skript. / 93 form families, still 51 tables. 15 original official PDFs downloaded and inspected locally, 1,341 actual fields and 64 initial mapping candidates. HA/WBA tested with eight fictional inputs each; SV blocked due to embedded attachment. Public repo contains no PDF binaries; local import via script.

[Details / Details](../forms/README.md). [MySQL 8.4: neun Migrationen und acht Testgruppen bestanden / nine migrations and eight test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51064264110). Keine produktive Vorlagenfreigabe, vollständige Zuordnung oder Übermittlung. / No production template approvals, complete mapping or submission.
