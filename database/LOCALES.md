# Dynamischer Sprachkatalog / Dynamic locale registry (DB-05 pilot)

23.12.2026 · Migration 015 · 87 Tabellen / tables · 13 Testgruppen / test groups · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856)

## Deutsch

Vorher waren `labels.locale` und `users.preferred_locale` auf `ENUM('de','en')` beschränkt. Migration 015 ersetzt sie durch referenzierte Zeichenketten und einen Sprachkatalog `supported_locales` (DE, EN, RU). Die View `localized_labels` erhält die technischen Schlüssel und liefert den angefragten Systembegriff oder den deutschen Fallback sowie die tatsächlich gelieferte Sprache. 35 russische Begriffe ergänzen die 70 unveränderten DE/EN-Zeilen: 105 Einträge für 35 Schlüssel in drei Sprachen. Die Übersetzungen sind Pilottexte, keine amtlichen oder professionell geprüften Übersetzungen.

Der Test prüft denselben fiktiven Fall und dieselbe Person bei unverändertem Statuscode `open`:

| Sprache | Anzeige |
| --- | --- |
| de | Offen |
| en | Open |
| ru | Открыто |

Zusätzlich testet er kyrillische Personendaten, Ablehnung nicht registrierter Sprachen und das Hinzufügen von Bulgarisch ausschließlich per INSERT in einer zurückgerollten Transaktion: zunächst deutscher Fallback, dann bulgarische Übersetzung. Bulgarisch bleibt nicht dauerhaft installiert. Die 70 DE/EN-Zeilen werden vor und nach 015 byteweise verglichen. Die drei bisherigen Tests zur deutschen und englischen Vollständigkeit wurden auf genau diese beiden Sprachen eingegrenzt; keine bisherige Fachprüfung entfällt.

**Grenze:** Andere Kataloge mit `label_de/label_en` und `help_de/help_en` bleiben im bisherigen Schema; dynamische Übersetzung dieser Kataloge, API/GUI, Übersetzungsprüfung, Rechtsbegriffe und weitere Sprachen sind Folgeaufgaben. Keine automatische Übersetzung persönlicher Informationen und keine zweite Datenbank.

## English

Previously `labels.locale` and `users.preferred_locale` were limited to `ENUM('de','en')`. Migration 015 replaces these with foreign-key references to the `supported_locales` registry (DE, EN, RU). The `localized_labels` view resolves a registered locale to the requested machine-key label or German fallback, including the resolved locale. 35 Russian pilot labels extend 70 unchanged DE/EN rows: 105 entries for 35 keys in three languages. The translations are pilot vocabulary, not official or professionally reviewed translations.

The test checks the same fictional case and client with unchanged machine status `open` and display values Offen, Open and Открыто. It also checks Cyrillic personal data round-trip, rejection of unregistered locales, and adding Bulgarian by INSERT alone within a rolled-back transaction: German fallback first, then Bulgarian text. Bulgarian is not permanently installed. The 70 DE/EN rows are compared byte-for-byte before and after 015. The three prior DE/EN completeness checks are scoped to those two locales; existing domain checks remain intact.

**Limit:** Other catalogs with fixed `label_de/label_en` and `help_de/help_en` columns retain their existing structure; dynamic translation of those catalogs, UI/API, translation review, legal terms and additional languages remain pending. No automatic translation of personal records and no second database.

[Migration](migrations/015_dynamic_locales.sql) · [Test](../tests/mysql/test_locales.py) · [Test history](../docs/TESTHISTORIE.md).


## Externe Prüfung und Folgearbeiten / External review and follow-up

DeepSeek (23.12.2026) bestätigte den Mechanismus statisch; keine eigene MySQL-Ausführung. GitHub CI #106 durch ChatGPT erneut als erfolgreich verifiziert. Der Bulgarisch-Test arbeitet mit ROLLBACK und belegt keine dauerhafte Installation. Die View setzt einen deutschen Basisdatensatz für jeden Schlüssel voraus; fehlt er, fehlt der Schlüssel vollständig in der View. Fremdschlüssel binden sowohl Labels als auch Nutzersprachen an den Katalog. / DeepSeek statically confirmed the mechanism, without running MySQL. ChatGPT reverified GitHub CI #106 success. Bulgarian test uses rollback, not persistent installation. The view requires a German base row per key; without it the key disappears entirely from the view. FKs bind labels and user locales to the registry.

F17-LP ergänzt Manifest-/Kompatibilitätsprüfung, Vollständigkeit/Fallback-Quote, persistente Installation/Updates/Deinstallation, Contract-CI, RTL und fachliche Übersetzungsprüfung sowie messbasierte Leistungsprüfung. Keine Schemaänderung in dieser Dokumentationsaktualisierung. / F17-LP adds manifest/compatibility, completeness/fallback coverage, persistent install/update/uninstall, contract CI, RTL, specialist translation review and measured performance checks. No schema change in this documentation update.

[Externe Prüfung / External review](../docs/TESTHISTORIE.md) · [Roadmap](../docs/ROADMAP.md).
