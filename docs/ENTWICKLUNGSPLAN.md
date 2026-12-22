# Entwicklungsplan

Grundsatz: Schritte getrennt umsetzen, testen und erst danach zum nächsten Schritt übergehen. Keine automatische Komplettumstellung der vorhandenen Anwendung.

| Schritt | Aufgabe | Abnahmekriterium |
| --- | --- | --- |
| 0 | Projektgrundlage, PORL, Herkunft, Bestandsanalyse dokumentieren | Dokumentation überprüfbar; keine ungeklärten Fremddateien veröffentlicht |
| 1 | Fachliches Datenmodell und Datenfluss verbindlich definieren | Fall-ID, Antrags-ID, Version, Gültigkeit und Importregeln sind eindeutig |
| 2 | MySQL-Schema und Migrationen mit fiktiven Datensätzen entwickeln | Fremdschlüssel, Eindeutigkeit, Konflikte und Historie automatisiert getestet |
| 3 | Python/FastAPI-Backend implementieren | Fallbezogene API mit serverseitiger Validierung und Transaktionen |
| 4 | Geschlossene Benutzerregistrierung, Einladung, Authentifizierung, MFA und Rollenmodell / Closed enrollment, invitation, authentication, MFA and roles | Nur vom Büro geprüfte aktive Konten; Fallzugriff und Widerruf geprüft / Office-verified active accounts only; case access and revocation tested |
| 5 | Bestehendes HTML in Module überführen, nach Freigabe | Funktionsumfang und Offline-Betrieb nachweislich erhalten |
| 6 | VÄM/WBA-Import und PDF-Erstellung integrieren | Fehler B-001 bis B-003 durch Regressionstests abgedeckt |
| 7 | Betreutenportal und Statusverfolgung umsetzen | Fachlich korrekter, nachvollziehbarer Bearbeitungsstand |
| 8 | Browser-, Sicherheits-, Netzwerk- und Wiederherstellungstests / Browser, security, network and recovery tests | SEC-01 bis SEC-09 auf Zielsystem geprüft / SEC-01 through SEC-09 checked on target deployment |
| 9 | Freigabe und Pilotbetrieb entscheiden | Fachliche und organisatorische Freigaben geklärt |

## Optionale Features / Optional features

| Feature | Aufgabe / Task | Abnahmekriterium / Acceptance criterion |
| --- | --- | --- |
| F1 | Installierbare PWA nach Phase 7 / Installable PWA after phase 7 | Android- und iOS-Browsertests, sichere Anmeldung, fallbezogene Zugriffsprüfung / Android and iOS browser tests, secure sign-in, case-specific authorization |
| F2 | Eigenständige Android-/iOS-App bei Bedarf / Dedicated Android/iOS app if needed | Dieselbe abgesicherte API und separate mobile Sicherheitstests / Same secured API and separate mobile security tests |

| F4 | KI-Auskunft per API / LLM status assistant via API | Autorisierte Statusdaten, regelbasierter Fallback, kein KI-Schreibzugriff / Authorized status data, deterministic fallback, no AI write access |

Die Funktionen sind optional und setzen eine abgesicherte Serverbereitstellung voraus. / Features are optional and require secure server deployment.

## Kernfeature F3 / Core feature F3

Finanzübersicht und Geldanfragen gehören zum Hauptportal. Datenbank bereits in Phase 2 erweitert; fallbezogene Lese-/Schreib-API in Phase 3/4, Oberfläche in Phase 7. / Financial overview and funds requests belong to the core portal. Database extended in phase 2; case-authorized API in phase 3/4 and portal UI in phase 7.

Details zu F3: [Roadmap – Finanzübersicht und Geldanfrage / Financial overview and funds request](ROADMAP.md#feature-f3--finanzübersicht-und-geldanfrage--financial-overview-and-funds-request).

[KI-API / LLM API](KI_API.md) und [OpenAPI-Vertrag / OpenAPI contract](../api/openapi.json) für Phase 3.

## Nächster Schritt: Datenmodell

Vor der Programmierung des Datenbankschemas werden gemeinsam die Entitäten, ihre Beziehungen, die Gültigkeitsregeln und die Verantwortlichkeiten festgelegt. Insbesondere unterscheiden wir Antrag, Fall, Dokument und Änderung sowie alte und aktuelle Datenstände.

Adrians Original-Testpaket wird erst nach seiner Freigabe aufgenommen; die Originaldateien bleiben unverändert und werden klar von eigenen Entwicklungen getrennt.

## Kernfeature F5 / Core feature F5

Kontaktwege, Wohnort/Region, lokales Behördenverzeichnis und bestätigte Fall-/Antragszuständigkeit; Schema Phase 2, API und Rechte Phase 3/4, Portal Phase 7. / Contact channels, residence/region, local authority directory and confirmed case/application jurisdiction; schema phase 2, API and access phase 3/4, portal phase 7.

[Dokumentation / Documentation](../database/CONTACTS_REGIONS.md).

Verbindliches Sicherheitskonzept / Mandatory security architecture: [SICHERHEIT.md](SICHERHEIT.md).

## Kernfeature F6 / Core feature F6

Konfigurierbare Institutionentypen und versionierte Zusatzfelder in Phase 2 (Migration 005). Phase 3: generische Metadaten-API, kontrollierter Konfigurationsdienst, validierte Schreiboperationen und Modulschnittstellen. Phase 7: dynamische Formulare. Abnahme: neue unterstützte Kategorie und Feld ohne Änderung am Web-/Backendcode; Rechte, historische Werte und Audit bleiben intakt. / Configurable institution types and versioned custom fields in Phase 2 (migration 005). Phase 3: generic metadata API, controlled configuration service, validated writes and module interfaces. Phase 7: dynamic forms. Acceptance: add a supported category and field without web/backend code changes; permissions, history and audit remain intact.

[Dokumentation / Documentation](../database/INSTITUTIONS.md). [MySQL-Integration / MySQL integration](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51058167531) bestanden / passed.

## Kernfeature F7 – Gerichtliche Aufgabenbereiche und Modulfreigaben / Court duties and module activation

Migration 006: sieben Tabellen, insgesamt 38. 17 Aufgabenkreis-Kategorien, 24 Module; Beschluss, Einwilligungsvorbehalt, praktische Unterstützung sowie Büro-/Portalaktivierung und technische Fallrechte bleiben unabhängig. Neues Modul standardmäßig aus. / Migration 006: seven tables, 38 total. 17 scope categories, 24 modules; court decision, consent reservation, practical support, office/portal activation and technical case grants remain independent. Modules off by default.

[Dokumentation / Documentation](../database/GUARDIANSHIP_MODULES.md). [MySQL test](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51059212210) bestanden / passed. Abnahme: Gerichtsbeschluss mit Beleg und Verifikation, Supportmodus separat; zwei Schalter pro Modul, Fallrecht und Audit; keine automatische Rechtsänderung; neue Module über Katalog und überprüfte Adapter. / Acceptance: source-backed verified court order, separate support mode, two module toggles, case grant and audit; no automatic legal changes; new modules via catalog and reviewed adapters.

## Kernfeature F8 – Amtliche PDF-Formulare / Official PDF forms

Migration 007: sieben Tabellen (45 insgesamt), 18 initiale Formulargruppen und 17 semantische Datenschlüssel. Versionierte PDF-Vorlagen, exakte Dateihashes, Feldmapping, Freigabe/Widerruf je Büro, fallbezogene Eingabeversionen und erzeugte Dokumente. / Seven tables (45 total), 18 initial form families and 17 semantic data keys; versioned templates, exact hashes, field mapping, office-level approval/withdrawal, case-bound input revisions and generated documents.

[Dokumentation / Documentation](../database/PDF_FORMS.md). Keine realen PDF-Dateien importiert, noch keine Feldzuordnungen für Behörden-PDFs verifiziert. / No actual PDFs imported or real PDF mappings verified yet.

Abnahme in Phase 6: zunächst echte HA/WBA-Dateien aus offizieller Quelle mit ausschließlich fiktiven Daten prüfen, danach VÄM/Anlagen sowie lokale SGB-XII- und andere Formulare. Neues kompatibles Formular durch geprüfte Konfiguration statt Codeänderung. / Phase 6 acceptance: verify actual official HA/WBA files with fictional inputs only, then VÄM, annexes, local SGB XII and other forms; compatible new forms via verified configuration rather than code changes.

## F9 – Verwaltung, Versicherungen und Steuererklärungen / Administration, insurance and tax returns

Migration 008: sechs zusätzliche Tabellen (51 insgesamt), 43 Institutionentypen, 86 Formulargruppen, 12 Fachbereiche, 27 rechtliche Referenztags, 29 semantische Datenschlüssel und 25 Module. Neue Arten, Rechtsgrundlagen, Formulare und Quellen werden konfiguriert; Rechts-Tags sind keine automatische Anspruchsprüfung. Jahresbezogene Steuerformulare müssen zum Antragsjahr passen. / Six additional tables (51 total), 43 institution types, 86 form families, 12 domains, 27 legal tags, 29 semantic keys and 25 modules. Configure additional types, laws, forms and sources; legal tags do not establish eligibility. Annual tax forms must match the application year.

[Dokumentation / Documentation](../database/ADMINISTRATION_TAX.md). [MySQL 8.4 – alle acht Migrationen und sieben Testgruppen bestanden / all eight migrations and seven test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51062434388). Keine echten amtlichen PDFs, Steuerberechnung, ELSTER-Übermittlung oder externe Kontozugriffe implementiert. / No actual PDFs imported, tax calculation, ELSTER transmission or external account access implemented.

Abnahme: neue Behördenart und Formular per Konfiguration ohne Schemaänderung; mehrere Institutionstypen, Fachbereiche und Rechtsgrundlagen frei zuordenbar; Steuerjahrkonflikt abgelehnt. Neue elektronische Funktionen erst nach Implementierung und Sicherheitsabnahme freigeben. / Acceptance: add a new category and form by configuration; flexible many-to-many tags; reject tax year mismatches. Enable new electronic functions only after implementation and review.

## F10 – Zentraler wiederverwendbarer Datenbestand / Canonical reusable client facts

Migration 010 ergänzt drei Tabellen (54 insgesamt) und geschützte Datenbankroutinen. 29 semantische Datenschlüssel mit expliziter Wiederverwendungsregel, typisierten und versionierten Werten, Herkunft und fachlicher Gültigkeit. Ein Wert kann manuell ohne PDF bestätigt oder aus einer genau zugeordneten Formularrevision übernommen werden. / Three tables (54 total) and guarded routines. 29 semantic keys with explicit reuse policies, typed versioned values, provenance and business validity. Confirm manually without a PDF or transfer from an exact mapped form revision.

[Dokumentation / Documentation](../database/REUSABLE_FACTS.md). Abnahme: gleicher Klient, nur passende Berechtigung und Kontext; verspätete ältere Daten verdrängen keinen aktuelleren gültigen Stand; unveränderte historische Formulare. / Acceptance: same client, matching rights and context; late older input cannot displace a newer effective value; historical forms unchanged. Backend/GUI und vollständiger Formular-Resolver ausstehend; keine automatische Übernahme, keine neuen Berechtigungen durch einen Formularwert. / Backend/UI and complete form resolver pending; no automatic reuse or grants from a form value.
