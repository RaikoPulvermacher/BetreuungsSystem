# F8 – Erste echte PDF-Integration / First actual PDF integration

**31.12.2026 – DB-11 Quellenrecherche (Kandidaten, keine Freigabe) / source discovery (candidates, no approval):** [Quellenkatalog](sgb_source_candidates_2026_12_31.json) · [Prüfbericht / review](../docs/SGB_QUELLENPRUEFUNG_20261231.md) · [Separate Rechtsdaten-Warteschlange / separate legal data queue](../database/legal_sources/sgb_xml_candidates_2026_12_31.json). Die historischen BA-Ergebnisse unten bleiben unverändert. / Historical BA results below remain unchanged.

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

Stand / as of 22.12.2026.

**15 unveränderte amtliche Jobcenter-PDF-Originale** von der Bundesagentur für Arbeit heruntergeladen: HA, WBA, EK, VM, WEP, KI, KDU, HG, EKS, UH1, UH2, UH3, BB, SV und VE. Formularstand 10/2026. 66 PDF-Seiten, 1.341 tatsächliche AcroForm-Felder. 64 erste überprüfte Zuordnungskandidaten (Vorname, Nachname, Geburtsdatum, BG-Nummer, Adresse und Telefon wo zutreffend). SV enthält eine eingebettete Datei und bleibt gesperrt. / 15 unchanged official PDFs downloaded, form version October 2026, 66 pages, 1,341 actual fields, 64 initial verified mapping candidates. SV blocked due to embedded attachment.

- [Amtliche Quelle / Official source](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden)
- [Quellrechte / Source rights](https://www.arbeitsagentur.de/impressum)
- [Manifest](../forms/ba_2026_10_manifest.json): direkter Quelllink, Dateigröße, SHA-256, Seiten, tatsächliche Feldanzahl und erste technische Zuordnungen / source URL, file size, hash, page count, real field count and first technical mappings.
- [Importwerkzeug / Import tool](../scripts/import_official_pdfs.py)
- Migration 009: ergänzt sieben bislang fehlende Formulargruppen. Jetzt 93 Gruppen; weiterhin 51 Tabellen. / Adds seven previously missing families. 93 form families, still 51 tables.

## Lokalen Import ausführen / Run local import

DE: Originale aus der offiziellen Quelle beziehen (Links im Manifest) und unverändert in einem privaten Eingangsverzeichnis speichern. Die Dateinamen müssen dem Manifest entsprechen. Eine private Arbeitskopie wurde separat bereitgestellt. Keine fremden PDF-Dateien im öffentlichen GitHub-Repository und keine Relizenzierung unter PORL. Rechte zur Weiterveröffentlichung bzw. produktiven Integration vor Freigabe prüfen. / Obtain original files directly from official sources, unchanged in a private input directory with filenames matching manifest. A separate private working copy was prepared. No third-party PDF binaries in public repository, no PORL relicensing; verify rights before redistribution/production integration.

Python 3 und pypdf (lokal mit 6.21.4 geprüft) installieren. Migrationen 001–009 zuerst auf neuer Testdatenbank ausführen. / Install Python 3 and pypdf (locally tested with 6.21.4), apply migrations 001–009 in fresh test database.

```bash
python scripts/import_official_pdfs.py \
  --manifest forms/ba_2026_10_manifest.json \
  --input-dir /path/to/official-blank-templates \
  --private-store /path/to/new-private-form-store
# import.sql nach Prüfung einmal mit einem autorisierten DB-Konto ausführen
# Execute reviewed import.sql once with an authorized database account.
```

Der Importer prüft exakte Hashes, Bytezahl, PDF-Struktur, Felder, Widget-Namen, ausgewählte Risikomerkmale und erzeugt SQL-Zeilen für die vorhandenen Tabellen `form_template_versions` und `form_template_fields` sowie ein vollständiges privates technisches Feldinventar. Keine Überschreibung, keine automatische Freigabe, keine personenbezogenen Daten. Abweichender Hash = Abbruch und neue geprüfte Version erforderlich. Nicht im öffentlichen Webroot ablegen. / The importer verifies exact hashes, size, structure, field/widget names and selected risky features; produces SQL rows and private field inventory. No overwrites, automatic approvals or personal data. Changed hash fails closed. Keep files out of public web root. This is not a comprehensive malware scanner.

## Tatsächliche Tests / Actual tests

- Originaldateien lokal bytegenau heruntergeladen, geprüft und privat kopiert. Importwerkzeug lokal erfolgreich: 15 Vorlagen, 1.341 Felder, 64 Kandidaten, 0 Freigaben. / Real local download, integrity checks, private copy and importer run successful.
- HA und WBA mit je acht fiktiven Stammdatenfeldern in Kopien ausgefüllt, wieder geöffnet und sowohl logische PDF-Werte als auch Widget-Werte und Appearance-Streams geprüft; erste Seiten gerendert und visuell kontrolliert. Nicht die vollständigen Anträge ausgefüllt. / HA and WBA each filled with eight fictional values in separate copies, reopened, logical values/widgets/appearance verified, first page rendered and visually inspected. Not full applications.
- Keine amtlichen Dokumente unverändert oder ausgefüllt an Behörden gesendet. / Nothing submitted.
- DB-Test importiert die echten Manifest-Metadaten mit fiktiven Speicherreferenzen in eine isolierte MySQL-Testdatenbank. Originaldateien werden nicht in GitHub CI verteilt. / DB test inserts actual manifest metadata with fictional storage paths in isolated MySQL. Original bytes are not distributed in CI.

## Grenzen / Limits

64 initiale Kandidaten ≠ vollständige 1.341 Zuordnungen. Alle weiteren Eingabefelder, Wiederholungsgruppen, Optionen, bedingte Pflichtfelder, Formatierungen (z.B. Datum), Belege und Zuständigkeit separat prüfen. Manifest enthält Datumformat, zukünftiger Renderer muss es korrekt umsetzen. Kein produktives Backend, kein vollständiger PDF-Renderer, keine Vorlagenfreigabe. VÄM-PDF laut amtlicher Seite ggf. beim Jobcenter anfordern, nicht als aktuelle öffentliche PDF verfügbar. Weitere Behörden-PDFs noch nicht importiert. / 64 initial candidates are not all 1,341 fields. Full field semantics, options, repeated groups, required conditions, formats, documents, jurisdiction need review. No production backend, complete renderer or approvals. VÄM may be requested from jobcenter, not publicly downloadable there. Other authority PDFs pending.

[MySQL 8.4: neun Migrationen und acht Testgruppen bestanden / nine migrations and eight test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51064264110). Keine produktive Vorlagenfreigabe, vollständige Zuordnung oder Übermittlung. / No production template approvals, complete mapping or submission.
