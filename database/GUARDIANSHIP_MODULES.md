# F7 – Gerichtliche Aufgabenbereiche und modulare Freigaben / Court duties and modular activation

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

## Rechtliche und fachliche Trennung / Legal and functional separation

DE: Aufgabenkreise bilden den konkreten gerichtlichen Beschluss ab (§§ 1815, 1823 BGB). Einwilligungsvorbehalte (§ 1825 BGB) werden gesondert dokumentiert; sie dürfen nicht per Softwarehaken oder aus einer allgemeinen Vermögenssorge abgeleitet werden. Die Unterstützung selbstständiger Entscheidungen und die Wünsche der betreuten Person werden separat dokumentiert (§ 1821 BGB). Es gibt kein allgemeines Feld „geschäftsunfähig“ und keine automatisierte rechtliche Bewertung. Die Zuständigkeit des Betreuers ist keine automatische Einschränkung der betreuten Person.

EN: Assigned duties represent the actual court decision. Consent reservations are documented separately and must not be inferred from general asset-management authority or created by a software toggle. Practical support and client wishes are separate; no blanket incapacity field or automated legal determination. Guardian authority does not automatically restrict the client.

- [§ 1815 BGB](https://www.gesetze-im-internet.de/bgb/__1815.html)
- [§ 1821 BGB](https://www.gesetze-im-internet.de/bgb/__1821.html)
- [§ 1823 BGB](https://www.gesetze-im-internet.de/bgb/__1823.html)
- [§ 1825 BGB](https://www.gesetze-im-internet.de/bgb/__1825.html)

## Vergleich / Market research

DE: Die öffentlich dokumentierten Funktionen von [BdB at work](https://www.datensysteme.de/atwork), [BT-Professional](https://www.bt-professional.de/btprofessional.php) und [PersonalClientCare](https://personalclientcare.com/funktionen) wurden als Funktionsbenchmark herangezogen (22.12.2026). Unabhängige Eigenentwicklung; keine Übernahme fremder Benutzeroberflächen, Texte, Software oder Daten. Die unten aufgeführten Module sind unser eigener Vorschlag, nicht eine Aussage, dass alle Wettbewerber jedes Modul anbieten.

EN: Publicly documented product features were used as a functional benchmark (2026-12-22). Independent development; no copying of third-party UI, text, software or data. The following modules are our own proposal, not a claim that every competitor offers every module.

## Startkatalog / Initial catalog

| Modulcode / Module code | Deutsch | English | Betreutenportal zulässig / Client portal eligible |
|---|---|---|---|
| client_records | Stammdaten und Kontakte | Client records and contacts | Nein / No |
| court_orders | Gerichtsbeschlüsse und Aufgabenkreise | Court orders and assigned duties | Nein / No |
| documents | Digitale Akte und Dokumente | Digital file and documents | Ja / Yes |
| applications | Anträge, Bescheide und Status | Applications, decisions and status | Ja / Yes |
| authority_contacts | Behörden und Institutionen | Authorities and institutions | Ja / Yes |
| finance_overview | Finanzübersicht | Financial overview | Ja / Yes |
| funds_requests | Geldanfragen | Funds requests | Ja / Yes |
| bank_accounts | Konten und Buchungen | Bank accounts and transactions | Ja / Yes |
| assets_inventory | Vermögensverzeichnis | Asset inventory | Ja / Yes |
| accounting | Rechnungslegung und Belege | Accounting and receipts | Nein / No |
| health | Gesundheitsangelegenheiten | Health matters | Ja / Yes |
| insurance | Kranken-, Pflege- und andere Versicherungen | Health, care and other insurance | Ja / Yes |
| housing | Wohnen und Mietangelegenheiten | Housing and tenancy | Ja / Yes |
| contracts | Verträge und Verbindlichkeiten | Contracts and liabilities | Ja / Yes |
| appointments | Termine, Fristen und Wiedervorlagen | Appointments, deadlines and reminders | Ja / Yes |
| communication | Nachrichten und Korrespondenz | Messages and correspondence | Ja / Yes |
| reports | Anfangs-, Jahres- und Abschlussberichte | Initial, annual and final reports | Nein / No |
| remuneration | Betreuervergütung und Abrechnung | Guardian remuneration and billing | Nein / No |
| care_network | Hilfenetz und Ansprechpartner | Support network and contacts | Ja / Yes |
| activity_log | Tätigkeitsdokumentation | Activity documentation | Nein / No |
| secure_court_mail | Sichere gerichtliche Kommunikation (eBO-Adapter) | Secure court communication (eBO adapter) | Nein / No |
| assistant | KI-Statusauskunft | AI status assistant | Ja / Yes |
| mobile_portal | Mobiles Portal / PWA | Mobile portal / PWA | Ja / Yes |
| export | Datenexport und Auskunft | Data export and access | Ja / Yes |

**Portal-fähig bedeutet nicht freigegeben. / Portal-eligible does not mean enabled.** Alle Module zunächst aus; Anzeige erst nach ausdrücklicher Aktivierung, laufzeitfähiger Implementierung, Sicherheitsprüfung und separater fallbezogener Berechtigung. / All modules off by default; show only after explicit activation, implemented runtime, security review and independent case authorization.

## Aufgabenkreise / Scope catalog

| Code | Deutsch | English | Ausdrückliche Anordnung § 1815 Abs. 2 / Express order |
|---|---|---|---|
| assets | Vermögenssorge | Asset management | – |
| banking | Bank- und Kontoangelegenheiten | Banking matters | – |
| health | Gesundheitssorge | Health matters | – |
| housing | Wohnungsangelegenheiten | Housing matters | – |
| residence | Aufenthaltsbestimmung | Determination of residence | – |
| authorities | Behörden- und Sozialleistungsangelegenheiten | Authorities and social benefits | – |
| insurance | Versicherungsangelegenheiten | Insurance matters | – |
| legal | Rechtsangelegenheiten | Legal matters | – |
| contracts | Vertragsangelegenheiten | Contracts | – |
| custodial_placement | Freiheitsentziehende Unterbringung | Custodial placement | Ja / Yes |
| liberty_restrictions | Freiheitsentziehende Maßnahmen | Liberty-restricting measures | Ja / Yes |
| residence_abroad | Gewöhnlicher Aufenthalt im Ausland | Habitual residence abroad | Ja / Yes |
| personal_contacts | Bestimmung des Umgangs | Determination of personal contacts | Ja / Yes |
| telecommunications | Telekommunikation und elektronische Kommunikation | Telecommunications and electronic communication | Ja / Yes |
| postal_control | Entgegennahme, Öffnen und Anhalten der Post | Receipt, opening and withholding of mail | Ja / Yes |
| control_attorney | Kontrollbetreuung | Supervision of attorney-in-fact | – |
| other | Sonstiger ausdrücklich angeordneter Bereich | Other expressly ordered area | – |

DE: Katalogeinträge sind Orientierung, niemals Ersatz für den individuellen Wortlaut. Die sechs besonders gekennzeichneten Bereiche müssen ausdrücklich angeordnet sein; die Liste ist kein automatischer Zulässigkeitscheck und ersetzt keine weiteren erforderlichen gerichtlichen Genehmigungen.

EN: Catalog entries are aids, never substitutes for the exact decision wording. Six marked areas require express assignment; catalog membership is not an automated legality check and does not replace further court approvals.

## Vier getrennte Ebenen / Four independent layers

1. **Beschluss / Court decision**: Gericht, Aktenzeichen, Belegdokument, Betreuerzuordnung, Gültigkeit, Überprüfungsdatum, vollständige versionierte Aufgabenkreis-Liste, genauer Umfang und separater gerichtlicher Einwilligungsvorbehalt (unbekannt, nicht angeordnet, angeordnet + Wortlaut). Nach berechtigter Verifikation keine weitere Änderung dieser Revision. Neue Entscheidung = neue Revision. Beendigung = eigene Revision ohne Aufgabenkreise. Nur verifizierte, aktuell wirksame Beschlüsse auswerten, bei Widerspruch manuelle Klärung. / Court, reference, source document, guardian mapping, validity, review date, complete versioned scope list, exact wording and separate court-ordered consent reservation. Verification seals the revision; new decision creates a revision. Termination has no scopes. Resolve conflicts manually.
2. **Praktische Unterstützung / Practical support**: unbekannt, eigenständig, mit Unterstützung, Betreuer übernimmt Aufgaben; Wünsche, Vereinbarung, Gültigkeit und Wiedervorlage je Person/Aufgabenbereich. Keine Einschränkung der Geschäftsfähigkeit durch Einstellung. / Unknown, self-managed, assisted or guardian handles tasks; wishes, arrangement, validity and review per client/scope. Not a legal capacity determination.
3. **Modulkonfiguration / Module activation**: pro Person und Fall zwei getrennte Schalter Büro / Portal; Portal nur wenn Büro aktiviert und Katalog portal-fähig. Deaktivierung lässt Historie bestehen. Die Rechte `module.configure` und `guardianship.verify` werden separat an befugte Mitarbeitende vergeben. / Separate office and portal toggles per client/case; portal requires office activation and eligibility. Deactivation preserves history. Separate authorization grants for configuration and verification.
4. **Technische Autorisierung / Technical authorization**: bestehende `case_permissions`, aktive Mitgliedschaft und Identität, konkrete Aktion, Dokumentfreigabe und Modulaktivierung werden in der API gemeinsam geprüft. Kein Haken erzeugt automatisch eine Berechtigung. / Existing grants, active identity/membership, concrete action, document release and module activation are checked jointly. No automatic permission grants.

## Beispielansicht (fiktiv) / Example (fictional)

| Bereich / Area | Gericht / Court | Unterstützung / Support | Büro / Office | Portal |
|---|---|---|---|---|
| Bank / Banking | angeordnet / assigned | eigenständig / self-managed | an / on | an / on |
| Gesundheit / Health | nicht im Beschluss / not assigned | mit Unterstützung / assisted | an / on | aus / off |
| Vergütung / Remuneration | nicht anwendbar / n/a | – | an / on | nicht verfügbar / unavailable |

Die Beispiele sind unabhängige Einstellungen; die Aktivierung eines Moduls erlaubt keine vertretende Handlung. / Examples are independent settings; activation does not authorize legal representation.

## Implementierungsstand / Implementation status

Migration 006: sieben Tabellen, 17 Aufgabenkreis-Kategorien, 24 Module. Fremdschlüssel binden Personen, Fälle, Belege und Mitgliedschaften. Trigger verhindern gewöhnliche Überschreibungen historischer Einträge und schließen verifizierte Beschlussrevisionen. Modulaktivierung und Beschlussprüfung verlangen ein aktives Fallrecht; der Datenbanktest nutzt fiktive Nutzer und simulierte Berechtigungen. Noch kein produktives RBAC, keine Authentifizierung, keine Formulare, keine automatisierte gerichtliche Kommunikation oder Bankanbindung. / Seven tables, 17 scope categories, 24 modules. Foreign keys bind persons, cases, documents and memberships. Triggers preserve ordinary history and seal verified orders. Activation and verification require active case grants. No production RBAC, authentication, UI, court messaging or banking integration yet.

Phase 3: authentifizierten Akteur aus Sitzung beziehen (nicht aus Client-Input), dedizierte Schreibprozeduren mit transaktionaler Revisionserhöhung, Audit, Konfliktprüfung, Belegprüfung, vollständige Berechtigungsmatrix pro Aktion, keine direkten Tabellenrechte; Datenzugriff bei Moduldeaktivierung sofort blockieren (auch API/App/LLM), Pflichtzugänge für Datenschutzrechte außerhalb Modulschalter gewährleisten. Beschluss- und Unterstützungsdaten nur gezielt freigeben. Versions- und Freigabeprüfung auch bei späterer Katalogänderung. / Derive actor from authenticated session, transactional append procedures, audit, revision conflict handling, source validation and action grant matrix, no direct table access; immediate access enforcement after deactivation (API/app/LLM); keep legally required data access channels independent. Release order/support data selectively; revalidate catalog changes.

Phase 7: drei getrennte UI-Bereiche für Beschluss, Unterstützung und Modulfreigabe, jeweils mit Quellenstatus und Verlauf; keine impliziten Querveränderungen. Neue Katalogmodule konfigurierbar, neue Funktionen erfordern implementierte Adapter und Sicherheitsabnahme. / Three separate UI sections with source status and history; no implicit changes across sections. New catalog modules configurable, new functionality requires implemented adapters and security review.
