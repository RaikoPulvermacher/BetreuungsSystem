# Phase 2B – Temporäre Browser- und Fehlerhilfeprüfung / Disposable UI and diagnostic help test

**Datum / Date:** 27.12.2026 (Europe/Berlin, CET, UTC+01:00).  
**Architektur und Vorgaben / Architecture and requirements:** Raiko Pulvermacher.  
**Programmierung und Testdurchführung / Programming and testing:** ChatGPT.  
**Status:** Separater, reproduzierbarer Versuch; **kein Beginn der produktiven Phase 3**.  
**Ausgangscommit:** `9a7beb3ec47ab8f9e02d173eb749f5f2040f95a3`; [isolierter Testbranch](https://github.com/RaikoPulvermacher/BetreuungsSystem/tree/test/phase2b-html-20261227/tests/ui_phase2b).

## Ziel und Grenzen

Drei lokale HTML-Seiten über einen temporären Python/JSON-Adapter: Datenbank-Inspektion einschließlich Tiefenprüfung und Fehlerhilfe-Katalog, Eingabe mit fiktivem Änderungsantrag, zwei synthetische AcroForm-PDF-Vorlagen. Echte MySQL-8.4-Instanz, kein Datenbank-Mock. SQL-Migrationen 001–025 bleiben im Repository unverändert; eine absichtlich erzeugte und anschließend entfernte Zusatzspalte dient ausschließlich der Driftprüfung in der Testdatenbank. Nur fiktive Datensätze, keine echte Nachricht, keine Produktivberechtigungen oder produktive API. Die Änderungsantrags-Warteschlange ist im Speicher des Testadapters simuliert; die Bestätigung und Versionierung des Sachverhalts erfolgt über bestehende SQL-Routinen. Keine Geschlechtsableitung aus Namen.

## Fehlerhilfe: verbindliche Kennung und textliche Anzeige

- Die bestehende Migration 024/025 liefert Feld- und Tabellenkennungen, Fehlerarten und Constraint-Feld-Zuordnungen. Der Adapter liest diesen aktuellen Katalog; er erfindet keine BS-Kennungen. Die bestehende `db_preflight.py`-CLI führt die Prüfungen aus.
- Die 17 Fehlerarten erhalten jeweils eine eigene deutschsprachige Handlungsempfehlung. Kombinationen mit 1.819 Feldkennungen sowie 170 Tabellen- und einem Systemkontext ergeben 33.830 darstellbare Hilfetext-Vorschauen. Dies bedeutet **nicht**, dass jede Kombination eine tatsächlich mögliche oder ausgelöste SQL-Diagnose ist.
- Jede Popup-Hilfe zeigt Feldbezeichnung, Fehlerursache, Handlungsempfehlung, die ursprüngliche Kennung und technische Originaldiagnose. Weitere Felder werden ausschließlich anhand der realen Constraint-Zuordnung angezeigt. Unbekannte Kennungen werden als nicht zugeordnet behandelt. Neue Fehlerarten ohne Hilfetext lassen den Test scheitern.
- Präzise Feldbezeichnungen sind explizit hinterlegt oder aus deutschen Begriffen zusammengesetzt; automatisch abgeleitete Bezeichnungen müssen fachlich noch geprüft werden. Der Katalog ist ein Ausgangspunkt für spätere sprach- und fachbereichsspezifische Hilfetexte, kein vollständiger redaktionell abgenommener Wortlaut für die Produktiv-UI.
- Beispiel einer wirklich ausgelösten zusammengesetzten Fremdschlüsseldiagnose: `BS-M001-T005-V001-E009` (Organisation) und `BS-M001-T005-V003-E009` (betreute Person). Beide Felder erscheinen im Hilfefenster derselben Regel.

## Testchronik (CET)

| Zeitpunkt | Vorgang / Ergebnis |
|---|---|
| 20:43:27–20:43:46 | Lauf 1: SQL-Migrationen und Tiefenprüfung bestanden: `PASS 170 1819 0`. |
| 20:43:46–20:44:42 | Lauf 1: 7 originale Rechtsquellen-Archive, 3.988 Knoten und 4 konkrete Normverweise erfolgreich getestet. |
| 20:44–20:45:27 | Lauf 1: 17 Fehlerarten im Vorschau-Popup getestet, 13 reale Negativszenarien einschließlich Berechtigung und zusammengesetztem Fremdschlüssel bestanden. |
| 20:45:40 | Lauf 1 **fehlgeschlagen**: `Error: Command failed: sh -c command -v pdftotext >/dev/null` (Exit 127; fehlendes optionales Prüfprogramm, kein MySQL-Fehler). Nach erfolgreicher Prüfung der AcroForm-Widget-Werte brach der Browser-Test ab, daher keine vollständige Abnahme des Laufs. |
| 20:45:41–20:45:43 | Lauf 1: Testdatenbank entfernt, Protokollartefakt hochgeladen. |
| 20:47:02 | Lokaler unabhängiger PDF-Test: aus bereits autorisiert heruntergeladenem BA-Originalarchiv HA (8 Seiten) und WBA (6 Seiten) anhand SHA-256 verifiziert, jeweils 7 fiktive Felder mit pypdf im Speicher ausgefüllt und vollständig wieder ausgelesen. Keine Originale verändert, keine ausgefüllten PDFs gespeichert oder veröffentlicht. Kein Browser-End-to-End-Test der amtlichen Vorlagen. |
| 20:50:28 | Unabhängige lokale PDF-Prüfung beider synthetischen Testvorlagen: pypdf las jeweils alle sieben Widget-Werte, pdftotext fand alle sieben Werte im sichtbaren Text. Temporäre Dateien gelöscht. |

[Lauf 1 – vollständiges Fehlerprotokoll](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52161519619), [Artefakt](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52161519619/artifacts/17996791590). 
[Lauf 2 – Korrektur des Testwerkzeugs, erweiterte deutsche Feldhilfe und zusätzliche reale Diagnosen](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52161927468).

## Tatsächlicher Abschluss des zweiten Laufs / Verified second run

**Erfolgreich (success)**: [GitHub Actions Run 52161927468](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52161927468), [Protokoll-Artefakt](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52161927468/artifacts/17997520746), Testcommit `f3a43a208bdb212aa58d78bc27d7ff745fa7dfd4`.

| Zeitpunkt CET | Verifiziertes Ergebnis |
|---|---|
| 20:46:16 | Start GitHub-Lauf 2. |
| 20:47:23 | 25 unveränderte Migrationen mit Vor-/Nachprüfung, `PASS 170 1819 0`. |
| 20:49:21 | 7 originale Rechtsquellen-Archive, 3.988 Knoten, 4 konkrete Normverweise erfolgreich getestet. |
| 20:49:28–20:50:24 | Echte Chrome-Prüfung aller 17 Fehlerarten als Vorschau, 17 gezielte Negativszenarien (16 unterschiedliche tatsächlich erzeugte Fehler-/Warnungsarten), alle Popups und reale zusammengesetzte Feldzuordnung bestanden. E017: Hilfetext-Vorschau, kein absichtlich erzeugter verwaister Datensatz. |
| 20:50:43–20:50:55 | PDF vor Änderung; ungültige Eingabe blockiert; Namensvorschlag ohne Bestätigung, Sperre des PDF bei offenem Antrag, berechtigte Bestätigung und alte Revision weiterhin vorhanden; beide fiktiven PDF-Vorlagen mit neuer bestätigter Angabe. Gleichbleibende Anschrift geprüft. |
| 20:50:59 | Browser-Test PASS: 33.830 Hilfetext-Kombinationen (generierte Abdeckung), 17 reale Szenarien, 17 Vorschauarten, 2 PDF-Formulare, alte Revision 1, neue Revision 2. |
| 20:51:01 | Testdatenbank gelöscht und geprüft: `remaining_test_database = 0`. |
| 20:51:04 | GitHub-Lauf vollständig abgeschlossen: SUCCESS. |

Im Runner fehlte weiterhin das optionale Programm `pdftotext`. Der korrigierte Browser-Test prüfte die tatsächlichen PDF-AcroForm-Werte stattdessen direkt; der unabhängige lokale pypdf-/pdftotext-Test beider synthetischen Vorlagen war erfolgreich. Beide Hinweise sind bewusst dokumentiert. Die 1.819 Feldbezeichnungen verteilen sich laut versioniertem Feldkatalog auf 1.169 explizit beschriftete Feldvorkommen und 650 automatisch deutsch abgeleitete Feldvorkommen. Diese Bezeichnungen wurden nicht einzeln fachlich abgenommen.

### Tatsächlich empfangene Fehler-/Warnungskennungen (Browser-Protokoll)

| CET | Originalcode | Hilfetitel |
|---|---|---|
| 20:49:36 | `BS-M001-T001-V002-E003` | Name: Pflichtfeld fehlt |
| 20:49:39 | `BS-M001-T001-V002-E004` | Name: NULL nicht zulässig |
| 20:49:43 | `BS-M001-T001-V002-E005` | Name: Unzulässiger Datentyp |
| 20:49:47 | `BS-M001-T001-V002-E006` | Name: Maximallänge überschritten |
| 20:49:50 | `BS-M001-T001-V000-E002` | organizations: Unbekannte Tabelle oder Variable |
| 20:49:54 | `BS-M001-T001-V001-E010` | Organisation: Eindeutigkeitsverletzung |
| 20:49:58 | `BS-M001-T004-V001-E009` | Organisation: Fremdschlüssel-/Referenzfehler |
| 20:50:01 | `BS-M001-T008-V005-E007` | Schemaversion: Wertebereich überschritten |
| 20:50:05 | `BS-M001-T008-V006-E008` | Zeitraum ab: Ungültiges Format oder Auswahl |
| 20:50:08 | `BS-M001-T008-V005-E011` | Schemaversion: CHECK-Regel verletzt |
| 20:50:09 | `BS-M001-T001-V000-E001` | organizations: Sitzungs-Integritätsprüfung deaktiviert |
| 20:50:09 | `BS-M010-T054-V000-E012` | client_fact_revisions: Fachregel oder Berechtigungsprüfung verletzt |
| 20:50:09 | `BS-M001-T005-V001-E009` | Organisation: Fremdschlüssel-/Referenzfehler |
| 20:50:13 | `BS-M001-T005-V001-E014` | Organisation: Teilprüfung; Kontext fehlt |
| 20:50:17 | `BS-M010-T053-V012-E015` | Fall · Schlüssel: Generierte Spalte nicht beschreibbar |
| 20:50:24 | `BS-M001-T001-V000-E013` | organizations: Schema fehlt oder weicht ab |
| 20:50:24 | `BS-M001-T001-V000-E016` | organizations: Unklassifizierter Datenbankfehler |
| 20:50:47 | `BS-M001-T004-V003-E006` | Anzeigename: Maximallänge überschritten |

Die absichtlich ausgelösten Fehler sind erwartete Testergebnisse. Die ursprünglichen MySQL-Ausgaben und zusätzlichen Constraint-Diagnosen sind im Server-Protokollartefakt enthalten; die Fachregel-/Rechteverletzung `FACT_FORBIDDEN` wurde über den vorhandenen SQL-Resolver mit geprüftem Tabellenkontext auf E012 abgebildet. Der ursprüngliche Name und die später bestätigte Revision wurden getrennt; die provisorische Antragswarteschlange selbst ist noch keine produktive DB-04-Implementierung.

## Noch offene Produktivschritte / Production work not included

- Durchgehend redaktionell geprüfte Feld- und Fachregeltexte, weitere UI-Sprachen, konkrete produktive Kontext-/Rollenfreigaben. Keine technische Originaldiagnose mit potenziell sensiblen Werten ungefiltert an Klienten ausgeben.
- Produktiv-Authentifizierung, DB-04-Änderungsanträge, Rechte-/Sicherheitsabnahme, vollständiger Original-PDF-Resolver, Versand, Signaturen, alle Fachbereiche sowie sämtliche Bedingungen der Formulare sind **nicht** durch diese lokale Testoberfläche implementiert.
- Der Test verwendet zwei bewusst synthetische PDF-Formularversionen und die vorhandenen, tatsächlich geprüften Datenbank-Freigaben, Formulareingabe-Revisions- und Output-Tabellen. Der synthetische Renderer ist auf den technischen Test beschränkt (WinAnsi-Text, keine vollständige Unicode-/Barrierefreiheitsabnahme).
- Der Originalquellen-Prüfvorschlag ist kein verbindlicher Rechtsentscheid oder automatische Antragsstellung.

**English:** This is a throwaway browser integration test against a real MySQL 8.4 service. It dynamically translates the registered diagnostic IDs into German field/context labels and 17 class-specific actions. Generated labels need domain review. No production schema migration, persistent client data, real notification, production authentication, or Phase 3 implementation. Test database and temporary PDF files are discarded; source and fictional logs remain reproducible in the separate branch.

