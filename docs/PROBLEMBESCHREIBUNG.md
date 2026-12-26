# Problembeschreibung / Problem statement

Stand / Updated: 26.12.2026 · [Original-Grundfassung und Freigabe / Original baseline and permission](../baseline/sozialhilfe-assistent-2.0/README.md)

## Ausgangspunkt / Origin

DE: Aus der Beta-Test-Anfrage vom 22.12.2026 entstand die eigenständige Entwicklung von BetreuungsSystem durch Destiny Rai-Ko Pulvermacher. Adrians Sozialhilfe-Assistent 2.0 ermöglicht lokale SGB-XII-Anträge, Folgeanträge und Änderungsmitteilungen. Er vereint HTML, CSS, JS, eingebettete JSON-Daten, PDF-Erstellung und verschlüsselte Dateien in einer Anwendung ohne relationale SQL-Datenbank oder Backend. Die drei reproduzierten Befunde und Prüfgrenzen stehen in der [Bestandsanalyse](BESTANDSANALYSE.md). In seiner E-Mail vom 25.12.2026 bestätigt Adrian, dass diese drei Probleme noch nicht behoben sind.

EN: BetreuungsSystem is Destiny Rai-Ko Pulvermacher's independent development originating from the 22 Dec beta-test request. Adrian's local SGB XII assistant handles initial and renewal applications and change notifications with a single HTML/CSS/JS application, embedded JSON, PDF generation and encrypted files, without a relational SQL store or backend. See the [source analysis](BESTANDSANALYSE.md). Adrian confirmed on 25 Dec that the three reported issues remained unresolved.

## Warum ein zentraler Datenbankserver? / Why a dedicated database server?

DE: Eine gemeinsame, versionierte Datenbasis trennt Identität, Fall, Antragsvorgang, Behördenreferenz, zeitliche Gültigkeit und Datenherkunft. Das ist die Motivation für eine eigene MySQL-Architektur: dieselbe bestätigte Information soll bei berechtigten Anträgen wiederverwendbar sein, ohne eine ältere oder nicht eindeutig zuordenbare Datei stillschweigend über den aktuellen Bestand zu schreiben. Behördenkontakte, Formularfamilien, Fachbegriffe und Übersetzungen werden getrennt von personenbezogenen Falldaten gepflegt. Datenbanken ermöglichen verbindliche Integritätsregeln und Transaktionen; sie ersetzen weder korrekte Import-/Anwendungslogik noch Datenschutz, Autorisierung oder fachliche Prüfung.

EN: A shared versioned store separates identity, case, application, authority reference, effective validity and provenance. This motivates an independent MySQL architecture: authorized reuse of confirmed records without silently overwriting current data with older or ambiguous files; separate institutional, form, terminology and locale catalogs from personal case data. Databases enable enforceable integrity and transactions; they do not replace correct import/application logic, privacy controls, authorization or domain review.

| Befund / Finding | Vorgesehene und vorhandene Gegenmaßnahme / Mitigation and evidence | Noch offen / Pending |
| --- | --- | --- |
| B-001: Ältere Änderung überschreibt neueren Betrag / older change overwrites newer amount | 001–002: `changes`, `application_versions`, `append_confirmed_change` mit Vorgänger-/Datumsprüfung und Transaktion; 010: zeitbezogene Fakten; [History-Test](../tests/mysql/test_history.py), [Facts-Test](../tests/mysql/test_reusable_facts.py) | Importadapter, Konfliktanzeige, kontrollierter rückwirkender Korrekturablauf und vollständige Browser-/API-Abnahme |
| B-002: Aktenzeichen kann im externen Suchlink erscheinen / file reference may leak into external link | 013: dokumentierte Datenschutz- und Übermittlungsprüfung, 014: gezielte Referenzen; [Datenschutz](../database/PRIVACY_TRANSFER_CONSISTENCY.md). Keine Behauptung, dass SQL allein einen URL-Leak verhindert. | Suchbegriff strikt vom Fall trennen; Allowlist/freigegebene öffentliche Behördenquelle; keine Personendaten in URL/LLM-Prompt; Tests auf tatsächliche Netzwerk-/Browserausgabe |
| B-003: Abweichendes Aktenzeichen beim Import trotz Namens-/Geburtsdatumübereinstimmung / mismatching reference on import | 001: organisations- und fallbezogene `case_references`, 002: Ablehnung `REFERENCE_CONFLICT`; [History-Test](../tests/mysql/test_history.py) | Import muss Referenz aus der Datei ausdrücklich auflösen, Mehrdeutigkeit oder Abweichung zur manuellen Prüfung aussteuern; kein Namens-/Geburtsdatum-Match als alleiniger Nachweis |
| Skalierung auf weitere Leistungen / scaling to more benefits | 004–009: Behörden, Regionen, Institutionstypen, Formularfamilien und Rechtsgrundlagen; 010–013: wiederverwendbare Fakten, Profil, geprüfte Übernahme; 015: Sprachkatalog | Vollständige Fachregeln, Nachweischecklisten, Quellen-/Versionspflege, Resolver, geprüfte Mappings, Portal und fachliche Abnahme |

Die Gegenmaßnahmen sind nach jeweiligem Umfang SQL-Grundlagen. Sie sind keine Korrekturen am unveränderten HTML-Original. Der erfolgreiche MySQL-Lauf [#106](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220) vom 23.12.2026 dokumentiert den bestehenden Datenbankstand (15 Migrationen, 13 Testgruppen), nicht die Ende-zu-Ende-Funktion eines späteren Assistenten. / These are database-level safeguards where stated, not fixes to the unchanged HTML original; the existing successful CI does not establish end-to-end behavior.

## Systemgrenze / System boundary

- Original lokal und eigenständig ohne Pflichtkonto erhalten. / Preserve the standalone local original.
- BetreuungsSystem: getrennte Datenbank- und Webserver als Ziel; MySQL nicht öffentlich; Berechtigungen pro Organisation, Fall und Aktion. / Separate server roles as target, no public SQL endpoint, organization/case/action authorization.
- Gemeinsame öffentliche Fachkataloge können unabhängig von Falldaten nutzbar sein. Ein lokaler Assistent erhält ohne ausdrücklich autorisierte Schnittstelle keine personenbezogenen Daten aus der zentralen Datenbank; kein automatischer Upload. / Public domain catalogs may be reused independently of case data; no personal-data access or automatic upload without an explicitly authorized integration.
- Eine spätere Integration erfordert einen geprüften, versionierten Adapter, der Importformate abbildet, Fälle/Referenzen prüft, Konflikte anzeigt und nur freigegebene Änderungen atomar schreibt. / A later integration requires a verified versioned adapter for format mapping, references, conflict handling and authorized atomic writes.
- Ein separater, nach Muss/Soll/Kann priorisierter Katalog des Berufsbetreuers ist noch offen. / The separate practitioner's high/medium/low requirements catalog remains outstanding.

[Abgleich Sozialhilfemanager-Roadmap](ROADMAP.md#integration-der-sozialhilfemanager-roadmap--social-assistance-manager-roadmap-integration) · [Datenstruktur](../database/SOCIAL_ASSISTANCE.md).
