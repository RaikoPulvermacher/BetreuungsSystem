# BetreuungsSystem – Entwicklungsregeln / Development rules

- Bottom-up: Datenbankfundament vor API und Anwendung. / Database core before API and application.
- Historische Migrationen und historische Baseline nicht verändern; neue Korrekturen additiv registrieren. / Preserve historical migrations and baseline; register additive changes.
- Fehler mit dauerhafter Kennung, Ursache, vorher/nachher, reproduzierbarem Test und tatsächlichem Ergebnis dokumentieren. / Record stable ID, cause, before/after, reproducible test and actual result.
- Architekturentscheidungen (insbesondere Identität, Rechte, Aufbewahrung, Schlüssel und Betriebsmodell) offenlegen und fachlich abstimmen; nicht als erledigt ausgeben. / Surface and agree architecture decisions; do not claim unimplemented work.
- Nur fiktive Testdaten; keine produktiven Zugangsdaten. / Synthetic test data only; no production credentials.
- Änderungen zunächst im Testzweig prüfen; keine ungeprüfte Übernahme. / Verify on a separate branch before integration.
- Deutsch und Englisch dokumentieren; historische Nachweise unverändert erhalten. / Document in German and English; preserve historical evidence.
