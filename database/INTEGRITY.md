# Datenbank-Selbstprüfung und eindeutige Fehlercodes / Database self-check and stable error codes

Stand / Snapshot: 26.12.2026 · [Migration 024](migrations/024_integrity_self_check.sql) · [vollständiger Feldcode-Katalog / complete field-code catalog](FIELD_CODES.csv) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651)

**Nachtrag 27.12.2026, 23:38 MEZ:** Migrationen 025/026 ergänzen den ursprünglichen, unten dokumentierten 024-Katalog ohne Neuvergabe vorhandener IDs. Aktuell 175 Tabellen, 1.870 Feldcodes, 17 Fehlerarten. MySQL-Tiefenprüfung `PASS 175 1870 0`, 23:33:29 MEZ; [SQL CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432). Bei der Einzelfreigabe blockieren zusätzliche 15 Schreibguards unberechtigte, abgelaufene, widerrufene oder erneut verwendete Freigaben; [026: Diagnosen](SIGNATURE_RELEASE.md). Die Browser-Übersetzung wurde separat getestet ([Browser CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227)).

## 1. Kodierung / Encoding

`BS-M016-T093-V004-E005`

| Teil / Part | Bedeutung / Meaning |
| --- | --- |
| BS | Logische Datenbank BetreuungsSystem, unabhängig vom tatsächlichen MySQL-Schemanamen (Test/Produktion). |
| M016 | Ursprungsmigration **des Felds**; bei später ergänzten Spalten weicht sie von der Tabellenmigration ab. |
| T093 | Stabile, datenbankweit eindeutige Tabellen-ID: `initiatives`. |
| V004 | Stabile Feld-ID innerhalb dieser Tabelle: `initiative_id`. V000 ist ausdrücklich für Tabellenfehler reserviert. |
| E005 | Fehlerart: unzulässiger Datentyp. |

Feldcode ohne Fehlerart identifiziert die Variable. Alle 160 Basistabellen und 1.746 Spalten (inklusive der fünf Diagnosetabellen) sind fest registriert. Tabellen-/Feldnummern werden nicht aus aktuellen Ordinalpositionen zur Laufzeit neu erzeugt. Neu hinzugefügte Spalten bekommen neue, niemals wiederverwendete IDs; bei einer Umbenennung bleibt die Feldidentität erhalten. Der Katalog hält Tabellenmigration und Feldmigration separat. Keine Falldaten im Katalog.

| Beispiel / Example | Feldcode / Field code |
| --- | --- |
| `organizations.name` | `BS-M001-T001-V002` |
| `applications.schema_version` | `BS-M001-T008-V005` |
| `form_families.period_policy` (Tabelle 007, Spalte 008) | `BS-M008-T039-V007` |
| `initiative_revisions.title` | `BS-M016-T094-V005` |
| `initiative_document_links.document_id` | `BS-M017-T098-V006` |

| Fehlerart / Error type | Bedeutung / Meaning |
| --- | --- |
| E001 | Sitzungs-Integritätsprüfungen deaktiviert / Unsafe session |
| E002 | Unbekannte Tabelle/Feld/Eingabeform / Unknown table, field or input form |
| E003 | Pflichtfeld fehlt / Missing required field |
| E004 | NULL unzulässig / Null forbidden |
| E005 | Typfehler / Wrong data type |
| E006 | Feldlänge überschritten / Length exceeded |
| E007 | Zahl außerhalb Wertebereich / Range violation |
| E008 | Format/Auswahl/Zeichensatz unzulässig / Invalid format, choice or encoding |
| E009 | Fremdschlüsselfehler / Foreign key |
| E010 | Eindeutigkeitsverletzung / Unique key |
| E011 | CHECK-Regelverletzung / Check constraint |
| E012 | Fachregel/Berechtigung / Business rule or authorization |
| E013 | Schemaabweichung / Schema drift |
| E014 | Teilprüfung, Kontext fehlt (Warnung) / Partial validation warning |
| E015 | Generierte Variable nicht beschreibbar / Generated column read-only |
| E016 | Nicht klassifizierter Datenbankfehler / Unclassified MySQL error |
| E017 | Vorhandener verwaister Fremdschlüssel / Orphaned existing reference |

Zusammengesetzte Schlüssel/CHECK-Regeln können mehrere Feldcodes ergeben; ohne zuverlässige Feldzuordnung wird der Tabellenfehler V000 zurückgegeben, nicht ein erfundenes Feld. Systemweite Fehler nutzen T000/V000. Alle bereits vorhandenen Fachtrigger bleiben unverändert und behalten ihre ursprünglichen nativen Fehlermeldungen; ein späterer Backend-Fehleradapter muss bekannte Tabellen-/Spalten-/Constraint-Kontexte an `db_resolve_error` übergeben. MySQL kann Eingaben bereits vor einem Trigger ablehnen (z. B. SQL-Syntax und Typkonvertierung); ein Trigger kann dann den nativen Fehler nicht selbst umschreiben. Keine Zusage, dass jeder native Fehler ohne Kontext eindeutig einer Spalte zugeordnet werden kann.

## 2. Automatischer Schreibschutz und Vorabprüfung / Automatic write protection and preflight

- 480 neue BEFORE-Trigger (INSERT/UPDATE/DELETE pro registrierter Basistabelle). Sie brechen mit einem stabilen Tabellenfehlercode E001 ab, wenn in der Sitzung Fremdschlüssel- oder Eindeutigkeitschecks ausgeschaltet sind. Bei vorhandenem BEFORE-Trigger wird der Integritätsguard davor ausgeführt. Bestehende FK-, UNIQUE-, CHECK- und fachliche Trigger wirken weiterhin atomar auf den Schreibvorgang. Kein blindes Reparieren oder stillschweigendes Überschreiben.
- `db_self_check(FALSE)` prüft Signaturen der registrierten Spalten, Tabellen, Constraints, Schlüssel, Indizes, Trigger, Routinen und Views (keine Echtdaten in Befunden); meldet fehlende, zusätzliche oder geänderte Objekte. `db_self_check(TRUE)` führt bei intaktem Schema zusätzlich einen vollständigen vorhandenen FK-Verweis-Scan aus. `db_assert_integrity(TRUE)` gibt beim ersten Fehler ein SQLSTATE-45000-Signal aus und stoppt einen SQL-Batch ohne `--force`. Tiefenscan nicht pro Zeile ausführen; für Wartung, Vor-/Nachmigration und CI verwenden.
- `db_validate_candidate(table, 'insert'|'update', json)` prüft einen vorgeschlagenen Datensatz vor der Änderung. Pflichtfelder, NULL, Typ, Länge, Werte-/Formatgrenzen, registrierte referenzielle und eindeutige Schlüssel (mit vorhandenem Kontext; UNIQUE vor INSERT) und vollständig übergebene CHECK-Felder werden geprüft. Keine Domänendaten werden verändert. `db_assert_candidate` bricht bei Fehlern mit Feldcode ab. Teilupdates ohne vollständigen Schlüssel-/CHECK-Kontext liefern Warnungen; die native SQL-Regel bleibt verbindlich. Generierte Felder dürfen nicht geliefert werden. Binärfelder in JSON werden als Hexstring repräsentiert; numerische Felder als JSON-Zahl, Datumswerte ISO. Keine universelle Vorabanalyse beliebiger SQL-/DDL-Anweisungen; Zeit/Parallelität/Fachlogik können zwischen Vorschau und tatsächlichem Write erneut geprüft werden müssen.
- `db_resolve_error(table,column,constraint,mysql_errno)` liefert Feldadressierung und zweisprachige Bedeutung, ohne sensible Eingabewerte auszugeben. Der native Fehleradapter muss die Tabellen-/Constraint-/Spaltenangabe aus dem tatsächlichen Vorgang zuverlässig ableiten. Anbieterfehler, Freitext, generische SQL-Syntax und Fachtrigger ohne Feldkontext bleiben ggf. Tabellen-/Systemfehler.

### Beispiele / Examples

```sql
-- Read-only schema test; PASS and zero findings if healthy.
CALL db_self_check(FALSE);
-- Blocking preflight before an approved migration; no --force.
CALL db_assert_integrity(TRUE);

-- Falsche Versionsnummer: BS-M001-T008-V005-E007 (negative unsigned).
-- Example ID strings are fictitious.
CALL db_validate_candidate('applications','insert',
  JSON_OBJECT('organization_id','example-org','case_id','example-case',
              'application_id','example-app','application_type','initial',
              'schema_version',-1));

-- Missing or null value returns the field's own diagnostic.
CALL db_validate_candidate('organizations','insert',
  JSON_OBJECT('organization_id','example-org'));
-- Resolve actual MySQL 1406 / too long, known column context.
CALL db_resolve_error('organizations','name',NULL,1406);
```

Der vorgelagerte Backend-Dienst muss die Prüfroutine vor beabsichtigtem Write verwenden, anschließend mit gleichem authentifiziertem Akteur und nativen DB-Schutzregeln schreiben und SQL-Fehler vollständig behandeln. Definer-Routinen können sonst Existenzinformationen über Daten liefern: keine EXECUTE- oder Tabellengrants für Endnutzer; nur autorisierte, getrennte Dienste und Betreiber. Kandidatendaten und Abfragewerte gehören nicht in öffentliche Logs. DBA/Root kann die Datenbankdefinition verändern; diese Lösung ist keine Absicherung gegen absichtlich privilegierten Angreifer. Native SQL-Mode-Konvertierung kann vor Triggern stattfinden; der Operator-CLI prüft deshalb den tatsächlichen Verbindungskontext einschließlich STRICT-Modus, nicht nur den bei Routinen-Erzeugung gespeicherten SQL-Modus.

## 3. Migrationsablauf / Migration workflow

Migration 024 legt ausschließlich Diagnoseobjekte und zusätzliche BEFORE-Guards an; 001–023 bleiben unverändert. Der feste Ursprungskatalog wird aus diesen SQL-Dateien abgeleitet und bei Erstinstallation gegen Mindestmanifest (alle bekannten Tabellen/Felder/Trigger/Routinen/Views) überprüft. Danach werden aktuelle Definitionssignaturen gespeichert. Die CI baut alles kontrolliert in einer fiktiven MySQL-8.4-Testdatenbank auf und prüft Bestand, Errorcodes, Vorabfehler, Schutz bei deaktivierten Checks, Erkennung einer bewusst hinzugefügten unregistrierten Spalte und Wiederherstellung des intakten Schemas.

Nach 024: vor einer weiteren Migration `db_assert_integrity(TRUE)` aufrufen; bei Abweichung **stoppen**, Fehlercode nachschlagen. Neue Migration entwirft neue Tabellen-/Feld-IDs, aktualisiert das versionierte, kontrollierte Manifest und CSV mit bewussten Zieldefinitionen; fügt die Schreibguards für neue Tabellen hinzu. Bestehende IDs behalten, keine pauschale Neuerfassung eines unbekannten oder fehlerhaften Schemas. Das Verfahren in einer isolierten Datenbank vollständig testen, geprüfte Sicherung und Restore vor produktivem Upgrade. MySQL-DDL ist nicht als Gesamtmigration atomar rückgängig zu machen; niemals automatisch ungeprüfte Fehler reparieren.

### Betreiber-CLI / Operator CLI

```bash
export MYSQL_DATABASE=betreuung_test
# MYSQL_HOST, MYSQL_USER, MYSQL_PWD from protected environment; never commit secrets.
python3 scripts/db_preflight.py check --deep
python3 scripts/db_preflight.py candidate organizations insert candidate.json
python3 scripts/db_preflight.py resolve organizations 1406 --column name
# Future reviewed 025+ migration only; disposable test database, fail closed before/after DDL.
python3 scripts/db_preflight.py apply-test database/migrations/025_example.sql
```

`025_example.sql` ist ein Platzhalter, keine bereits implementierte Migration. `apply-test` ist absichtlich auf Testdatenbanken beschränkt. Keine produktive Ausführung im Repository-Test. Automatische periodische Ausführung kann über die künftige interne Betriebsüberwachung geplant werden; der Event-Scheduler wird nicht global aktiviert und das neue SQL verändert keinerlei vorhandene Falldaten.

## 4. English summary

The migration establishes persistent per-column identifiers, a bilingual error-kind catalog, schema signatures and automatic session guards. The read-only self-check and candidate preflight provide deterministic diagnostics, including complete composite constraints. Actual MySQL writes still enforce authoritative native constraints and business triggers. The CLI checks strict session mode and can fail a disposable test migration before execution or after intentional manifest changes. Runtime slot/actor identity and full production security acceptance remain separate work.


## 5. Migration 025 – Rechtsdaten / Legal data

[025](migrations/025_legal_xml_foundation.sql) erweitert ausschließlich den festen Katalog um T161–T170 (73 neue Feldcodes; Ziel 1.819), 30 Guards und die neuen Diagnoseobjekte. Vorherige Signaturen unverändert, Vor-/Nachprüfung verpflichtend. [Rechtsdaten-Diagnosen und Importjournal](LEGAL_XML.md#fehlerdiagnostik--error-diagnostics). Die Rechtsdiagnose unterscheidet technische Fehler und fachlich zu prüfende Warnungen. / Extend the explicit 024 manifest without rebaselining existing objects; MySQL CI #116 and #117 passed, including original-source replay; legal review pending. [CI #117](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52143887366).
