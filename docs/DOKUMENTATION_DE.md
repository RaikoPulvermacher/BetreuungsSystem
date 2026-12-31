# BetreuungsSystem – Deutsche Dokumentation

**Integrationsstand / Integration state (31.12.2026):** [Gemeinsame Integration / Combined integration](INTEGRATION_ARENA_20261231.md). Die nachstehenden Angaben sind historische Zweigstände / The figures below are historical branch snapshots.

**Ergänzung 31.12.2026:** Die folgenden Kennzahlen sind historische Momentaufnahmen. Der Ausgangsstand 026 ist im Projektstatus belegt; Migration 027 ist im Korrekturzweig als additiver Audit-Schutz ergänzt, noch keine Produktivfreigabe. [Review](REVIEW_ARENA_20261231.md) · [Status](PROJEKTSTATUS.md)


**Aktueller Stand – 31.12.2026 (Phase 2B):** Main: 26 Migrationen, 175 Tabellen, 1.870 Feldkennungen; PR #2: zusätzliche Migration 027 (Audit), 846 Trigger im extern installierten kombinierten Review-Stand; PR #3: 38 Quellenkandidaten, 8 XML-Quellenkandidaten, keine Freigabe; PR #4: getrenntes experimentelles Sicherheitslabor, 29/29 Offline-Tests lokal und GitHub CI bestanden. Alle drei PRs sind Entwürfe, nicht gemergt. Phase 3/4 und separate Anwendungsprototypen sind parallel vorbereitet, nicht produktiv implementiert. [Verbindlicher Status](PROJEKTSTATUS.md) · [Parallelentwicklung](ANWENDUNGSMODULE_20261231.md) · [Labor](SICHERHEITSLABOR_20261231.md).

[Zurück zur README](../README.md) · **Deutsch** · [English](DOCUMENTATION_EN.md)

Modulare, datenbankgestützte Software zur Unterstützung der rechtlichen Betreuung in Deutschland. Das Projekt verbindet die Verwaltung von Betreuungsfällen mit der Transparenz und den Mitwirkungsmöglichkeiten betreuter Personen.

**Entwicklerin:** Destiny Rai-Ko Pulvermacher  
**Lizenz:** [Pulvermacher Open Research License (PORL 1.0)](../LICENSE)  
**Entwicklungsmethodik:** Bottom-up  
**Stand:** 27.12.2026, 18:30:27 MEZ – Phase 2B, 001–025; SQL-Basis der Betreuungspraxis und juristische XML-Grundlage technisch getestet; DB-10 teilweise umgesetzt, DB-11 und fachliche Abnahme offen. Keine produktive Anwendung.

**Rollen:** Destiny Rai-Ko Pulvermacher verantwortet Architekturentscheidungen, Anforderungen und Entwicklungsprioritäten; **ChatGPT wird als KI-Programmierer** für technische Umsetzung, Codeerstellung, Tests, Fehleranalyse, Korrekturen und Dokumentationspflege eingesetzt. Keine unabhängige fachliche, juristische oder sicherheitstechnische Abnahme.

[Entwicklungschronik mit Datum und Uhrzeit, Commits, Fehlern und Nachtests](ENTWICKLUNGSHISTORIE.md). Projektbeginn: 22.12.2026, 12:50:07 MEZ; erste Datenbankmigration: 13:03:39 MEZ. Stand 27.12.2026: 119 Workflow-Run-IDs (106 erfolgreich, 13 fehlgeschlagen im jeweils letzten Versuch).

[Projektstatus](PROJEKTSTATUS.md) · [Roadmap](ROADMAP.md) · [Anforderungsmatrix](ANFORDERUNGEN.md) · [MySQL-Integrationstest](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049)

## 1. Hintergrund und Ziel

Ausgangspunkt war eine Beta-Test-Anfrage von Adrian Beer, Entwickler des Sozialhilfe-Assistenten 2.0. BetreuungsSystem ist eine eigenständige Entwicklung. Am 25.12.2026 um 23:31:27 MEZ genehmigte Adrian per E-Mail die öffentliche GitHub-Veröffentlichung seines SGB-XII-Assistenten im damaligen Stand. Nur die unveränderte HTML-Grundfassung ist separat archiviert; das übrige Testpaket verbleibt privat. [Herkunft, Wortlaut und Prüfsumme](../baseline/sozialhilfe-assistent-2.0/README.md). Die Veröffentlichung ändert nicht die Urheberschaft oder SQL-Implementierung.

Die drei reproduzierten Befunde motivieren die zentrale Datenbank (siehe [Problembeschreibung](PROBLEMBESCHREIBUNG.md)). Adrians fachliche Roadmap ist in [unsere Roadmap](ROADMAP.md#integration-der-sozialhilfemanager-roadmap--social-assistance-manager-roadmap-integration) übernommen; zwölf Vorhabengruppen mit vorhandenen SQL-Bezügen und offenen Fach-/Anwendungsschritten. [Datenstrukturplanung](../database/SOCIAL_ASSISTANCE.md). Der separate priorisierte Anforderungskatalog des Betreuers steht noch aus. Keine neue Migration oder produktive Integration.

Die Entwicklerin verbindet ihre IT-Ausbildung mit eigener Erfahrung aus der Perspektive einer betreuten Person. Ziel ist eine zentrale Datenbasis für Betreuungsbüros und individuelle, autorisierte Zugänge für betreute Personen: Antragsstatus, Finanzübersicht, Dokumente, Termine, Kommunikation und kontrollierte Änderungsmöglichkeiten.

## 2. Architektur und Entwicklungsmethodik

Die Entwicklung erfolgt von unten nach oben: Identitäten und Beziehungen, Datenintegrität, Historisierung, Berechtigungsstruktur und Erweiterbarkeit bilden das Fundament. Danach folgen Backend, Authentifizierung, Anwendungsfunktionen und Benutzeroberflächen.

Eine Person besitzt innerhalb einer Organisation eine eindeutige Identität. Benutzerkonto, Betreuungsfall, Antrag, Vertrag und externe Aktenzeichen sind getrennte Objekte. Neue Module verwenden die verbindliche Datenbasis, statt parallele personenbezogene Stammdaten aufzubauen. Die fachliche Gültigkeit einer Information ist nicht allein durch den Importzeitpunkt bestimmt.

```mermaid
flowchart TD
    G["Betreuer / Betreuungsbüro"] --> W
    C["Betreute Person / registriertes Gerät"] --> W
    M["PWA / Smartphone-App (geplant)"] --> W
    W["Webserver / HTTPS 443"] --> A["Python / FastAPI (geplant)"]
    A --> R["Identität, Fallrechte, Modulrechte, Fachdienste"]
    R --> F["Privates Netz / Firewall"]
    F --> D[("Separater MySQL-Server")]
    R --> S["Geschützte Dokumentablage"]
    R -. optional .-> KI["KI-Auskunft ohne Schreibrechte"]
```

Die physische Servertrennung, produktive Authentifizierung, API, geschützte Dokumentablage und Apps sind Zielarchitektur, keine bereits geprüfte Betriebsinstallation. Die MySQL-Grundlage ist implementiert.

[Architektur](ARCHITEKTUR.md) · [Fachliches Datenmodell](DATENMODELL.md) · [Sicherheitskonzept](SICHERHEIT.md)

## 3. Aktueller Entwicklungsstand

[Roadmap 2](ROADMAP_BETREUUNGSPRAXIS.md) · [Betreuungspraxis SQL (016–023)](../database/PRACTICE.md) · [CI #111 – SQL 016–023](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004298763). 68 neue Tabellen ergänzen das unveränderte Schema 001–015.

**Datenbank-Selbstprüfung 024 / Database self-check:** 1.746 eindeutige Feldcodes / 1,746 stable field codes, 17 Fehlerarten / error types, fünf Diagnosetabellen / diagnostic tables, automatische Schreibguards, Vorabprüfung und Schemaabgleich / automatic write guards, candidate preflight and schema checks. [Details](../database/INTEGRITY.md) · [Feldcodes / Field codes](../database/FIELD_CODES.csv) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651). Kein produktiver Rollout / No production deployment.

| Kennzahl | Stand |
| --- | ---: |
| SQL-Migrationen | 25 |
| Datenbanktabellen | 170 |
| Trigger (statisches SQL-Inventar) | 829 |
| Gespeicherte Prozeduren | 23 |
| SQL-Funktionen | 4 |
| Views | 10 |
| Registrierte Feldcodes | 1.819 |
| Rechtsoriginale / Norm- und Gliederungsdatensätze | 7 / 3.988 |
| Institutionstypen | 43 |
| Gerichtliche Aufgabenkategorien | 17 |
| Module im Katalog | 25 |
| Formularfamilien | 93 |
| Semantische Wiederverwendungsregeln | 29 (27 aktiv) |
| Lokal untersuchte BA-PDF-Originale | 15 |
| Erfasste PDF-Felder | 1.341 |
| Erste Mapping-Kandidaten | 64 |
| OpenAPI-Pfade / Operationen (Entwurf) | 24 / 26 |
| Bisherige MySQL-Testgruppen + Rechtsdaten-Teststufen | 15 + 2 |

Die historische Ausbaustufe 014 (14 Migrationen und zwölf Testgruppen) wurde im [dokumentierten MySQL-8.4-Integrationslauf](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) erfolgreich ausgeführt. Die damaligen Testfälle sind ausschließlich fiktiv. Aktuell: [CI #119](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52144855603) bestand am 27.12.2026, 18:29:16 MEZ die abschließende MySQL-Tiefenprüfung (`PASS 170 1819 0`), einschließlich sieben tatsächlicher Rechtsquellen und vier verknüpfter Normreferenzen; die Falldaten bleiben fiktiv. Die zusätzlichen SQL-Objektzahlen sind statisch aus den Migrationen 001–025 ermittelt. Die fachliche, betriebliche, rechtliche und sicherheitstechnische Abnahme der Gesamtanwendung steht aus.

### Test- und Fehlerhistorie

Am 23.12.2026 wurden alle 103 historischen GitHub-Actions-Ausführungen vom 22.12.2026 ausgewertet: 93 erfolgreich, 10 fehlgeschlagen. Bei allen zehn Fehlschlägen scheiterte die Migration, der Konsistenztest wurde übersprungen. Drei Fehlergruppen wurden anhand der Korrektur-Diffs dokumentiert: fehlerhaftes JSON-Pfadliteral (007), beschädigter regulärer Ausdruck (010), reservierter Spaltenname (012). Die jeweiligen Nachtests #38, #65 und #79 sowie der letzte geprüfte vollständige Lauf #103 waren erfolgreich. Keine neue Testausführung im Rahmen dieser Auswertung. Vollständige Belege, Ursachen, Grenzen und verbindliche künftige Fehlerpflege: [Test- und Fehlerhistorie](TESTHISTORIE.md).

**Erneuter vollständiger Test – 23.12.2026, 12:07–12:08 MEZ:** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) erfolgreich, MySQL 8.4.13, 14/14 Migrationen und 12/12 Testgruppen bestanden (Original-Joblog geprüft). Der damalige SQL-/Teststand war bis zur Migration 015 identisch mit dem Hauptzweig; seit dem geprüften Commit `43afa725` wurden nur Dokumentationsdateien geändert. Alle zehn historischen Fehlermeldungen sind nun direkt aus den Logs bestätigt: MySQL 1064 (42000). Keine neue SQL-Korrektur nötig; die drei bereits vorgenommenen Korrekturen und ihre Vorher-/Nachher-Details sind in der Testhistorie dokumentiert. Keine Aussage über noch nicht implementierte Funktionen oder vollständige Produktionssicherheit.

Migration 015 ist ein geprüfter DB-05-Teilschritt: `supported_locales` (eine neue Tabelle), Locale-Fremdschlüssel statt DE/EN-ENUM in `labels` und `users.preferred_locale`, View `localized_labels` mit deutschem Fallback. 35 russische Systembegriffe ergänzen die bisherigen je 35 deutschen und englischen Werte (105 Übersetzungsdatensätze). Der technische Schlüssel und der fiktive Fall bleiben unverändert. Bulgarisch wurde rein als temporärer Datensatz im Test hinzugefügt und zurückgerollt. Weitere zweisprachige Fachkataloge, vollständige UI/API-Lokalisierung und fachlich geprüfte Übersetzungen bleiben offen. [Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

Hauptzweig-Nachtest: [CI #106 – main](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220/job/158537268412) – 15/15 Migrationen und 13/13 Testgruppen bestanden.

## 4. Implementierte Datenbankbereiche

Die Tabellenzahlen in dieser Übersicht bezeichnen die jeweilige kumulative Ausbaustufe, nicht separate Datenbanken.

| Migration | Inhalt | Tabellen insgesamt |
| --- | --- | ---: |
| 001–002 | Organisationen, Nutzer, Berechtigungen, Personen, Fälle, Anträge, bestätigte Historie, Import, Status, Dokumente, Kommunikation und Audit | 17 |
| 003 | Finanzübersichten, Geldanfragen und Statusverlauf; keine automatische Auszahlung | 20 |
| 004 | Kontakte, Wohnsitzhistorie, Regionen, Behörden- und Zuständigkeitszuordnung | 27 |
| 005 | Konfigurierbare Institutionstypen und versionierte Zusatzfelder | 31 |
| 006 | Gerichtliche Aufgabenbereiche, Einwilligungsvorbehalte, Unterstützung und getrennte Modulfreigaben | 38 |
| 007–009 | Amtliche Formularfamilien, Vorlagen-/Feld-/Freigabestand, Verwaltungs-, Versicherungs- und Steuerkataloge, BA-Manifest | 51 |
| 010 | Typisierte, versionierte, bestätigte Fakten mit Herkunft, fachlicher Gültigkeit und Wiederverwendungsregeln | 54 |
| 011–012 | Profil, Ärzte/Hilfenetz, Beschäftigung, Leistungen, Gesundheit, GdB/Pflegegrad, Haushalt, Aufgaben, Korrespondenz, Verträge, Konten, Buchungen und gerichtliche Neuaufnahme | 76 |
| 013 | Datenschutz-/Schweigepflichtprüfung, Versicherungsvertragsidentität, geprüfte Übertragung mit Konfliktbegründung und Ausgabesperre | 81 |
| 014 | Logische Falladressen, typisierte aktuelle oder historische QR-Datenziele, empfängergebundene Zufallsreferenzen, Hashspeicherung, Ablauf, Widerruf und Einlösungsprotokoll | 86 |
| 015 | Dynamischer Sprachkatalog, Locale-Fremdschlüssel, russische Systembegriffe und Fallback-View | 87 |
| [16](../database/migrations/016_practice_initiatives.sql) | Initiative core | 95 |
| [17](../database/migrations/017_practice_initiative_links.sql) | Typed links | 104 |
| [18](../database/migrations/018_practice_inbox_workflows.sql) | Inbox/workflows | 115 |
| [19](../database/migrations/019_practice_profile_timeline.sql) | Profile/timelines | 122 |
| [20](../database/migrations/020_practice_client_accounting.sql) | Client accounting | 128 |
| [21](../database/migrations/021_practice_office_remuneration.sql) | Office remuneration | 133 |
| [22](../database/migrations/022_practice_participation_documentation.sql) | Participation/documentation | 144 |
| [23](../database/migrations/023_practice_rules_integrations.sql) | Rules/integrations | 155 |
| [24](../database/migrations/024_integrity_self_check.sql) | Selbstprüfung und Feldcodes | 160 |
| [25](../database/migrations/025_legal_xml_foundation.sql) | Rechtsquellen, versionierte Original-XML, Normbezüge, Fehlerjournal | 170 |

Gerichtliche Aufgabenbereiche, praktische Unterstützung, Modulaktivierung und technische Berechtigungen bleiben getrennt. Konfigurierbare Institutionen und Formularfelder können nach Umsetzung der generischen API/Oberfläche erweitert werden; neue fachliche Funktionen können weiterhin eigene Logik benötigen. Die Antragshistorie verwendet eine bestätigte Vorgängerkette; wiederverwendbare Fakten haben eine eigene fachlich datierte Historie. Ungeprüfte rückwirkende oder konkurrierende Korrekturen werden nicht automatisch zusammengeführt.

## 5. PDF- und Antragsintegration

15 amtliche Jobcenter-PDFs (Stand 10/2026) wurden lokal unverändert heruntergeladen und technisch analysiert. 1.341 Felder und 64 erste Zuordnungskandidaten wurden dokumentiert. HA und WBA wurden mit je acht fiktiven Eingaben geprüft; SV wurde aufgrund einer eingebetteten Datei blockiert. Die Original-PDFs sind nicht Teil des öffentlichen Repositorys.

Die vollständige Feldzuordnung, Pflichtfeld-/Kontextprüfung, geschützte Vorlagenfreigabe, Renderer und autorisierte Übermittlung bleiben offen. Steuerberechnung, ELSTER-Übermittlung und externe Bankzugriffe sind nicht implementiert.

[PDF-Formulare](../database/PDF_FORMS.md) · [BA-Formularanalyse und Import](../forms/README.md) · [Verwaltungs- und Steuerkataloge](../database/ADMINISTRATION_TAX.md) · [Wiederverwendbare Fakten](../database/REUSABLE_FACTS.md)

## 6. Geplante und teilweise umgesetzte Funktionen

| Feature | Funktion | Status |
| --- | --- | --- |
| F1–F2 | Installierbare PWA; eigenständige Android-/iOS-App bei Bedarf | Geplant |
| F3 | Finanzübersicht und Geldanfrage mit Begründung und Status | SQL-Basis vorhanden; Portal/API offen |
| F4 | Optionale KI-Auskunft über kontrollierte, minimierte Leseschnittstelle | Entwurf; standardmäßig deaktiviert |
| F5–F10 | Institutionen, individuelle Module, Formularverwaltung, Verwaltung/Steuern und Wiederverwendung | SQL-Basis vorhanden; Anwendung offen |
| F11 | Erweitertes Profil und gerichtliche Neuaufnahme | SQL-Basis vorhanden |
| F12 | Datenschutz und Konsistenzprüfung | SQL-Basis vorhanden |
| F13 | Gezielte QR-Datenfreigabe | SQL-Basis vorhanden; weitere Zieladapter und Anzeige offen |
| F14 | Gerätegebundener, geräteübergreifender QR-Login | Geplant, getrennt von QR-Datenreferenzen |
| F15 | Änderungsanträge betreuter Personen | Geplant; sieben Tage Bearbeitungsziel, danach offen halten, keine automatische Übernahme |
| F16 | Kryptografischer Hardware-Schlüssel zur Betreuer-Authentifizierung | Geplant; Standard und erneute Verifikationsintervalle offen |
| F17 | Dynamische Mehrsprachigkeit | DE/EN/RU-Systembegriffe getestet; weitere Fachkataloge und UI offen |
| F18 | Physisch getrennte Server und Betriebsarchitektur | Geplant |
| F19 | Transparenz, Beteiligung und Büroverwaltung | SQL-Basis vorhanden; Anwendung offen |
| F20 | Archivierung, Datenschutz und Betriebskontinuität | Teilweise SQL-Basis vorhanden; Betriebskonzept offen |

Betreute Personen sollen keine direkte MySQL-Verbindung erhalten. QR-Datenfreigaben sollen nur die gezielt autorisierten Informationen offenlegen, ohne personenbezogene Klartextdaten im QR-Code. QR-Anmeldung, Registrierung und Geräteverlust benötigen eigene Authentifizierungs- und Wiederherstellungsverfahren. Die Anwendung soll technische Schlüssel sprachunabhängig halten und zusätzliche Sprachen ermöglichen, ohne die personenbezogenen Daten zu vervielfältigen.

[Anforderungsmatrix mit allen 28 Sachabschnitten](ANFORDERUNGEN.md)

## 7. Roadmap

| Phase | Aufgabe | Stand |
| --- | --- | --- |
| 0 | Projekt, Lizenz und Bestandsanalyse | Abgeschlossen |
| 1 | Fachliches Datenmodell | Zur Umsetzung freigegeben |
| 2A | SQL-Grundlage 001–014 | Implementiert, Integrationstest bestanden |
| 2B | Weitere Datenbankgrundlagen und fachliche Abnahme | Offen; nächster Arbeitsschritt |
| 3 | Python/FastAPI, zentrale Autorisierung und Datenresolver | Geplant |
| 4 | Geschlossene Kontoanlage, Geräte, QR-Login, Hardware-MFA, Sitzungen | Geplant |
| 5 | Eigenständige HTML/CSS/JavaScript-Module | Geplant |
| 6 | Vollständige PDF-Zuordnung, Import, Konsistenz, Renderer und Freigabe | Geplant |
| 7 | Büro- und Betreutenportal, Finanzen, Beteiligung, Sprachen | Geplant |
| 8 | Getrennte Server, Netz, Backup, Datenschutz und Systemprüfung | Geplant |
| 9 | Kontrollierte Pilot- und Freigabeentscheidung | Geplant |

Die Phase 2B enthält elf Arbeitspakete (DB-01 bis DB-11): Identität und Rechte, Historisierung, Kontextbezug, Änderungsanträge, dynamische Sprachen, Authentifizierungsmetadaten, Audit/Archiv, weitere QR-/Benachrichtigungsziele und abschließende Prüfungen sowie den aktuellen Entwicklungsschwerpunkt DB-10 (Grundrechte, Rechtsnormen, Fassungen, Geltungsbereich, Rechtsquellen) und DB-11 (reale Formularfeldanalyse aus allen relevanten Zuständigkeitsebenen und sozialen Trägern). Die verbindliche Abnahme der definierten Rechts- und Formularabdeckung liegt vor Phase 3. DB-10 ist mit Migration 025 teilweise technisch umgesetzt und getestet, DB-11 offen; keine fachjuristische Abnahme oder automatische Rechtsentscheidung. [DB-10 / DB-11](ROADMAP.md#phase-2b--rechtsgrundlagen-und-formularfelder--legal-foundation-and-form-fields).

[Roadmap und Arbeitspakete](ROADMAP.md) · [Entwicklungsplan](ENTWICKLUNGSPLAN.md) · [Programmablaufplan (PAP)](PAP.md)

### Geplante eigenständige Sprachpakete (F17-LP)

Geplante Erweiterung F17-LP: ein eigenständiges GitHub-Projekt für installierbare Sprachpakete (vorgeschlagener Name `BetreuungsSystem-LanguagePacks`). Deutsch und Englisch bleiben die Referenzsprachen des Kernprojekts, technische Schlüssel bleiben sprachunabhängig. Sprachpakete enthalten Sprachkennung, Übersetzungen und Versions-/Kompatibilitätsangaben, werden in die bestehende zentrale MySQL-Datenbank importiert und erzeugen keine separate personenbezogene Datenbank. Weitere Sprachen können unabhängig vom Kernprojekt entwickelt und veröffentlicht werden. Beispielpakete: Arabisch (ar), Französisch (fr), Dänisch (da), Niederländisch (nl) sowie einzelne slawische Sprachen wie Russisch (ru), Bulgarisch (bg), Polnisch (pl), Ukrainisch (uk) und Tschechisch (cs). Das separate Repository und der Paketimport sind noch nicht umgesetzt. Sie ergänzen den getesteten DB-05-Piloten, ersetzen ihn nicht. [Roadmap](ROADMAP.md#f17-lp--separates-github-projekt-für-sprachpakete--separate-github-project-for-language-packs).

**Externe Codeprüfung EXT-001:** DeepSeek bestätigt die dynamische Spracharchitektur anhand von Migration 015 und Testcode, ohne eigene MySQL-Ausführung. CI #106 wurde durch ChatGPT erneut als erfolgreich geprüft. Dauerhafte Paketinstallation, Updates, Kompatibilitätsmanifest, Vollständigkeit/Fallback-Quote, Contract-Tests, RTL und Fachübersetzungen bleiben offen und sind in F17-LP dokumentiert. [Testhistorie](TESTHISTORIE.md).

### Konkretisierte Anforderungen aus dem Fachgespräch (23.12.2026)

- **Sicherheit F16:** Geschützte Änderungen nur nach konkreter kryptografischer Haupt-Dongle-Freigabe. Ersatz separat verwahren, mit zusätzlichem Passwort und Pflichtgrund; bei Verlust Hauptschlüssel widerrufen und beide Schlüssel einschließlich Ersatzpasswort erneuern, alte Berechtigungen sperren und Vorgänge auf Datenbankserver protokollieren. Lokale KI darf nur freigegebene Informationen lesen, Vorschläge vorbereiten; verbindliche Datenänderung durch autorisierten Betreuer. Getrennte Dienstrollen für Vorschläge und Audit.
- **F13/F14:** Registrierte Klienten-App mit Konto-/Gerätebindung, bestätigte Telefonnummer als Kontaktmerkmal, berechtigte Anfrage und konkrete Bürofreigabe; QR-Datenreferenz maximal 60 Minuten gültig. QR-Login auch für Betreuer, getrennt von Datenfreigabe und Hardware-Schreibfreigabe.
- **F7/F19:** Tätigkeitsspezifisch unterscheiden, ob jemand selbst handeln kann und möchte, Hilfe/Übernahme wünscht oder umfassendere Unterstützung benötigt. Fähigkeiten und Wünsche getrennt von gerichtlich vergebenen Aufgaben und technischen Berechtigungen.
- **F12:** Bei Anträgen Informationen aus anderen Zuständigkeitsbereichen nur nach Prüfung der konkreten Grundlage, des Zwecks und ggf. gesonderter Einwilligung/Schweigepflichtentbindung weitergeben; Widerruf und Nachweis berücksichtigen.
- **F15/F4:** Vorschläge nach sieben Tagen nicht automatisch übernehmen oder löschen; offen halten, bei Rückkehr des Betreuers vorlegen, Unstimmigkeiten klären und konkrete Änderung bestätigen.
- **Fachkatalog:** Muss-/Soll-/Kann-Anforderungen beim Büro angefragt, noch ausstehend; nach Eingang mit SQL, offenen Funktionen und Tests abgleichen.

Die bestehende SQL-Basis für Unterstützungsprofile, Datenschutz (013) und QR-Datenreferenzen (014) wird weiterverwendet. Neue Anwendungsschritte und Abnahmetests sind geplant, nicht umgesetzt. [Roadmap](ROADMAP.md) · [PAP](PAP.md) · [Sicherheit](SICHERHEIT.md).

## 8. Sicherheits- und Datenschutzkonzept

Ziel ist eine geschlossene Registrierung durch autorisierte Betreuungsbüros, eine geprüfte Konto-/Personen-/Gerätebindung und fallbezogene Autorisierung jeder Operation. Öffentlicher Zugriff nur über erforderliche Anwendungsdienste; kein öffentliches MySQL, keine öffentliche Root-Manager-Schnittstelle. Hardware-Schlüssel, Sitzungswiderruf und Wiederherstellung sind geplant. Fachliche Verwaltungsrechte sind keine System-Root-Rechte.

Aufbewahrung und Löschung werden zweckbezogen festgelegt; verschlüsselte Sicherungen, Wiederherstellung, minimale API-Antworten, Protokolle/Caches und kontrollierte Exporte werden vor Produktivbetrieb geprüft. Keine Sicherheitsgarantie ohne nachgewiesene Implementierung und Abnahme.

[Sicherheitskonzept](SICHERHEIT.md) · [Datenschutz und Konsistenz](../database/PRIVACY_TRANSFER_CONSISTENCY.md) · [QR-Datenreferenzen](../database/QR_REFERENCE_ADDRESSES.md)

## 9. Technische Dokumentation

| Projektführung | Datenbank und Fachmodule |
| --- | --- |
| [Aktueller Projektstatus](PROJEKTSTATUS.md) | [Datenbankdokumentation](../database/README.md) |
| [Architektur](ARCHITEKTUR.md) | [Datenwörterbuch – vollständiger Tabellenindex](../database/DATA_DICTIONARY.md) |
| [Anforderungsmatrix](ANFORDERUNGEN.md) | [SQL-Migrationen](../database/migrations) |
| [Roadmap](ROADMAP.md) | [MySQL-Tests](../tests/mysql) |
| [Entwicklungsplan](ENTWICKLUNGSPLAN.md) | [Finanzmodul](../database/FINANCE.md) |
| [Programmablaufplan](PAP.md) | [Kontakte, Regionen und Behörden](../database/CONTACTS_REGIONS.md) |
| [Fachliches Datenmodell](DATENMODELL.md) | [Konfigurierbare Institutionen](../database/INSTITUTIONS.md) |
| [Historische Bestandsanalyse](BESTANDSANALYSE.md) | [Gerichtliche Aufgaben und Module](../database/GUARDIANSHIP_MODULES.md) |
| [Historische Modellprüfung](PHASE1_TESTFAELLE.md) | [Amtliche PDF-Formulare](../database/PDF_FORMS.md) |
| [Sicherheitskonzept](SICHERHEIT.md) | [Verwaltung und Steuern](../database/ADMINISTRATION_TAX.md) |
| [KI-API-Entwurf](KI_API.md) | [Wiederverwendbare Fakten](../database/REUSABLE_FACTS.md) |
| [OpenAPI-Vertrag – Entwurf](../api/openapi.json) | [Profil und Neuaufnahme](../database/CLIENT_PROFILE_INTAKE.md) |
| [BA-PDF-Analyse](../forms/README.md) | [Datenschutz und Konsistenz](../database/PRIVACY_TRANSFER_CONSISTENCY.md) |
| [GitHub-Testlauf](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) | [QR-Datenreferenzen](../database/QR_REFERENCE_ADDRESSES.md) |

Die fachlichen Detaildateien sind überwiegend zweisprachig oder enthalten englische Zusammenfassungen. Der OpenAPI-Vertrag ist eine Spezifikation, kein vorhandener laufender FastAPI-Dienst.

## 10. Dokumentationspflege und Lizenz

Die beiden eigenständigen Markdown-Dokumentationen [DOKUMENTATION_DE.md](DOKUMENTATION_DE.md) (Deutsch) und [DOCUMENTATION_EN.md](DOCUMENTATION_EN.md) (Englisch) sind inhaltlich gleichwertig und werden bei jeder neuen Funktion, Migration oder relevanten Statusänderung gemeinsam im selben Commit gepflegt. Kennzahlen, Implementierungsstatus, Testnachweise und Links müssen übereinstimmen. Änderungen an den betroffenen Detaildokumenten, Roadmap, PAP und Datenwörterbuch gehören ebenfalls zum Arbeitspaket. Kein PDF für diese Dokumentationen erforderlich. Die zentrale [README.md](../README.md) verlinkt auf beide Sprachfassungen.

Eigene Projektinhalte stehen unter der unveränderten [PORL 1.0](../LICENSE) aus dem [PORL-Repository](https://github.com/RaikoPulvermacher/PORL). Fremdmaterial wird dadurch nicht neu lizenziert. Die PORL ist ursprünglich auf Forschungsinhalte ausgerichtet; die ausdrückliche Ausgestaltung für Software wird vor einer späteren Freigabe geklärt.

**Keine echten personenbezogenen Daten, Zugangsdaten, produktiven Logs, Sicherungen oder Datenbankdateien veröffentlichen. Entwicklung und Tests ausschließlich mit fiktiven Daten.**
