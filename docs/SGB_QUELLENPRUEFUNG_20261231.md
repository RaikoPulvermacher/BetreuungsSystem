# DB-11 – SGB-Quellenprüfung / SGB source discovery and review

**Datum / date:** 31.12.2026. **Basis / baseline:** `fc092442fc0afa9067932e00f6bff37176a62a07`. Recherche / research: Arena.ai (Liste durch Destiny Rai-Ko Pulvermacher bereitgestellt). Gegenprüfung, Katalog und Tests / counter-review, catalog and tests: ChatGPT. Separater Zweig / separate branch: `sources/sgb-catalog-20261231`.

## Deutsch

### Umfang und Quellenstatus

[Maschinenlesbarer Kandidatenkatalog](../forms/sgb_source_candidates_2026_12_31.json): Alle 38 gelieferten URLs eindeutig registriert; keine Quelle als freigegeben oder importiert markiert. Jeder Eintrag trennt SGB-Buch, Anbieter, Anbietertyp, Region, Ort, Quellentyp, beobachtete Web-Vorschau, offene Prüfungen und Freigabe. Die Web-Vorschau kann gecacht sein; sie ist weder HTTP-Rohheader- noch Byteprüfung. Keine Formular-PDFs oder ZIP-Dateien heruntergeladen und gespeichert, keine SQL-Datensätze angelegt.

| Beobachtung | Anzahl |
| --- | ---: |
| PDF-Vorschau lesbar | 14 |
| HTML-Vorschau lesbar | 16 |
| JavaScript erforderlich | 1 |
| DRV-Wartungsweiterleitung | 3 |
| DRV-Weiterleitung zur allgemeinen Startseite | 1 |
| Abruf nicht möglich / Web-Fehler | 3 |
| Gesamt | 38 |

### Fachliche Gegenprüfung

- Die [BA](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden) stellt weitere Formularlinks bereit (sieben SGB-II-, zwei SGB-III-PDF-Vorschauen lesbar). Der Unfallfragebogen für SGB III benennt im Kopf Sachsen-Anhalt Nord; bundesweite Anwendbarkeit nicht behaupten. MEB: Seitenzahl der Vorschau (4) widerspricht gedrucktem Seitenkopf (1 von 1); erst am Original klären.
- [DRV](https://www.deutsche-rentenversicherung.de/error_path/maintenance.html): Wartung 30.12.2026 15:00 bis 04.01.2027 07:30 laut abgerufener Seite. Ein Paketlink führt zur Startseite. Kein R0100/R0210 oder Rentenpaket als PDF bestätigt.
- [DGUV](https://www.dguv.de/formtexte/index.jsp): U1000/F1050 sind unterschiedliche Rollenformulare (Unternehmen/Ärzte); keine automatische Zuordnung zur betreuten Person.
- [Wiesbaden](https://www.wiesbaden.de/medien/downloads/buergerinnen-buerger/Antrag-auf-Eingliederungshilfe-Kinder-und-Jugendliche.pdf) und [Stormarn](https://www.kreis-stormarn.de/service/lvw/formulare/index.html?fb=7&fd=93) sind kommunale Quellen, keine landesweiten Vorlagen.
- [Deutscher Verein](https://www.deutscher-verein.de/themen-des-deutschen-vereins/themenunterseite/grundsicherung-im-alter-und-bei-erwerbsminderung/) ist kein staatlicher Herausgeber. Zwei PDF-Vorschauen lesbar; Weitergewährung mit sichtbarem Stand 27.04.2023. Rechte, lokale Anerkennung und Aktualität vor Import prüfen.
- Pflegekassenlinks sind kassenindividuell und teilweise Online-Dienste. Keine Formularübermittlung oder Automatisierung. Knappschaft-Link konnte per Web-Abruf nicht bestätigt werden.
- Die 16 Region-Codes aus Migration 004 sind vorhanden und werden als Kandidatenzuordnung verwendet. Sechs Codes mit mindestens einem regionalen Hinweis (BY, BE, HE, NI, SH, ST); zehn ohne regionalen Link in dieser Lieferung. Nur fünf Länder mit konkreten amtlichen regionalen VIII/IX/XII-Beispielen (BY, BE, HE, NI, SH); ST ist nur der SGB-III-Formularkopf. Keine vollständige Länder- oder Kommunenabdeckung.
- Arena.ai ordnet `source_catalog_url` der falschen Tabelle zu. In Migration 007 liegt dieses Feld in `form_families`, nicht in `form_template_versions`. Letztere enthält `issuer_authority_id`, `region_id`, `source_pdf_url`, `pdf_sha256`, `fetched_at` und Gültigkeitsfelder. Region-Codes sind noch keine autorisierten FK-Zuordnungen. Kein Schemaumbau nötig für den Kandidatenkatalog; spätere rechtliche/technische Importentscheidung bleibt getrennt.

### Gesetzestexte separat

[XML-Prüfliste](../database/legal_sources/sgb_xml_candidates_2026_12_31.json): III, IV, V, VI, VII, VIII, IX, XI. Für sieben Bücher war der XML-Verweis auf dem jeweiligen Inhaltsverzeichnis sichtbar, für VII nur im Suchindex (Direktabruf fehlgeschlagen). Die direkten ZIP-Pfade sind abgeleitete Kandidaten, keine geprüften Archivdateien. Besonderheit IX: Pfad `sgb_9_2018`. Bestehende Snapshots von I, II, X und XII bleiben unverändert. Kein behaupteter neuer Rechtsstand; fachliche Gültigkeit gesondert prüfen.

### Freigabeschranke

Vor einer tatsächlichen Übernahme exakten Herausgeber, Zielregion/Stelle, erlaubte Ziel-URL nach Redirect, HTTP-Status und MIME-Typ, Dateisignatur, Größe, SHA-256, Formularstand/Gültigkeit, Nutzungsrechte, Parser- und aktive Inhalte, Feldinventar, fachliche Zuordnungen und explizite Freigabe prüfen. Keine Weiterveröffentlichung fremder PDFs. Der Katalog ist **keine Vorlage für automatisierte Datenbank-INSERTs**. Historische BA-Manifestdatei und Migrationen bleiben unverändert.

### Tatsächliche Tests

Lokal: acht Tests in `tests/test_sgb_source_catalog.py` erfolgreich (Inventar, HTTPS/Kategorien, keine Freigabe, Statuszählung, 16 Region-Codes, keine doppelte Direkt-PDF-URL zum bestehenden 15er-BA-Manifest, getrennte Rechtsdatenliste und Anbieterklassifikation). Der Test arbeitet offline und schreibt keine Datenbank. Eigener GitHub-Workflow für den Katalog; kein neuer MySQL-, Download- oder PDF-Strukturtest behauptet.

## English

### Scope and evidence

[Machine-readable discovery catalog](../forms/sgb_source_candidates_2026_12_31.json): all 38 supplied URLs indexed without treating any as an approved/imported template. Observed: 14 readable PDF previews, 16 readable HTML previews, 1 Javascript-required page, 3 DRV maintenance redirects, 1 unrelated DRV home redirect, 3 retrieval failures. Crawled previews may be cached; not direct HTTP header/byte checks. No PDF/ZIP bytes persisted and no database inserts.

### Counter-review

- Seven SGB II and two SGB III BA PDFs were readable; the latter accident questionnaire header identifies Sachsen-Anhalt Nord (nationwide applicability unverified). MEB preview count conflicts with printed first-page count; inspect original.
- DRV maintenance: 30 Dec 2026 15:00 to 4 Jan 2027 07:30 per observed page; one package link redirects to home. R0100/R0210 are not verified PDF bytes.
- DGUV U1000 and F1050 are employer and medical-role documents respectively. Wiesbaden and Stormarn are local, not statewide. Deutscher Verein is a non-government association; verify rights, current version and local acceptance; the renewal form displays 27 April 2023.
- Health and care insurer portals are insurer-specific. Knappschaft retrieval failed; online services are not PDFs and must not be submitted automatically.
- All 16 region codes from migration 004 included; six have at least one regional hint, ten have none. Five have concrete local VIII/IX/XII examples; ST is only an SGB III header. No complete state/municipal coverage.
- Schema correction: `source_catalog_url` belongs to `form_families`, not `form_template_versions` (007). Template versions contain issuer/region FKs, source PDF URL, SHA-256, fetch and validity fields. Candidate region codes are not approved FKs. No migration needed for discovery-only metadata.

### Federal legal text queue

[Separate XML candidate list](../database/legal_sources/sgb_xml_candidates_2026_12_31.json) for III, IV, V, VI, VII, VIII, IX, XI. Seven official index previews advertise XML ZIP links; VII was visible only in search index. ZIP endpoints are derived candidates, not byte-verified, IX uses `sgb_9_2018`. Existing I, II, X, XII snapshots preserved. No new legal version or applicability claimed.

### Approval and tests

Before actual imports verify issuing body, scope, redirects, raw headers, content signature/bytes/hash, version/validity, rights, active content, field inventory and expert mapping; explicit approval required. No third-party PDF republication, no production data, no SQL import. Offline tests: 8/8 passed. No duplicate direct PDF candidate URL against the 15-source historic BA manifest. Dedicated catalog CI; no new MySQL/download/PDF-structure verification claimed.
