# QR-Referenzen und logische Falladressen / QR references and logical case addresses

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

## Deutsch

Migration 014 ergänzt fünf Tabellen (86 insgesamt, 14 Migrationen). Das QR-Symbol nutzt ISO/IEC 18004; unser Projekt definiert die fachliche Adressierung und den abgesicherten Auflösungsprozess, kein neues QR-Format.

### Internes Adressschema

Ein fallbezogener numerischer Alias wird einmal pro Organisation eindeutig vergeben; UUID-Schlüssel bleiben unverändert. Unterhalb jeder Fallnummer befinden sich konfigurierbare numerische Pfade, beispielsweise (rein fiktiv):

| Logische Adresse | Objekt |
|---|---|
| 10001.00 | Fallübersicht (nur erlaubte Metadaten) |
| 10001.01.01 | bestätigter einzelner Datenwert |
| 10001.02.03 | aktueller einzelner Vertrag (z. B. Versicherung) |
| 10001.02.03.0001 | exakt festgelegte Vertragsrevision |
| 10001.03.01 | aktueller einzelner Antrag |

Pfade sind Bezeichner, keine IP-Adressen oder Zugriffsrechte; die Segmente haben erst durch die explizite Zielzuordnung Bedeutung. Andere Nutzer erhalten durch Erraten einer Adresse keinerlei Zugriff. Pro Fall kann ein Pfad nur einmal vergeben werden. Die Tabellen unterstützen zunächst Fallübersicht, Antrag, Fakt und Vertrag. Komplexe Modulansichten, Arzt-/Gesundheitsdaten, einzelne Leistungsfälle, Bankkonten und weitere Objektarten benötigen je eine spezifische Freigabe und sichere Referenzierung; keine generischen ungeprüften SQL-Pfade.

- `case_logical_addresses`: fallbezogener Alias.
- `qr_data_targets`: genaues Ziel, aktueller Datenstand oder konkrete historische Revision, Organisations-/Fall-/Klientenschlüssel.
- `qr_access_links`: zufälliger 256-Bit-Token (MySQL RANDOM_BYTES), einmalige Rückgabe beim Ausstellen, Speicherung nur SHA-256, fest benannter Empfänger, Zweck `view` oder `request_update`, Verfallszeit, Anzahl erlaubter Einlösungen.
- `qr_link_revocations`: unveränderlicher Widerruf mit Grund.
- `qr_access_events`: erfolgreiche Einlösungen samt aufgelöster Revision und abgelehnte Einlösungen des adressierten Kontos, ohne Token/Klartextfachdaten.

### Ablauf / PAP

```mermaid
flowchart TD
 A[Fallnummer und Ziel / Case number and target] --> B[QR-Referenz ausstellen / Issue QR reference]
 B --> C[Zufallstoken einmalig / One-time token disclosure]
 C --> D[Standard QR und HTTPS-Link / Standard QR and HTTPS link]
 D --> E[Einloggen / Authenticate]
 E --> F{Empfänger, Organisation, Rechte, Gültigkeit? / Check recipient, tenant, rights, expiry}
 F -- Nein / No --> G[Generische Ablehnung / Generic denial]
 F -- Ja / Yes --> H{Aktuell oder fest / Current or pinned}
 H --> I[Geprüfte Revision auflösen / Resolve verified revision]
 I --> J[Einlösung protokollieren / Log redemption]
 J --> K[API: Fachzugriff erneut prüfen / API: re-check domain access]
 K --> L[Erlaubte Daten anzeigen oder Änderung anfragen / View or request update]
```

Datenbankroutinen:
- `issue_qr_reference`: Aussteller und Empfänger müssen bereits die fachlichen Rechte besitzen. Token und Ziel werden nicht zur Berechtigungserteilung verwendet. Historische Ziele benötigen zusätzlich `qr.history.read`; sensible Fakten explizit `qr.sensitive.read`, Quellenfallrechte ebenfalls.
- `redeem_qr_reference`: nimmt Organisation, aus der authentifizierten Sitzung gebundenen Akteur, Token an. Prüft den konkret vorgesehenen Empfänger, Ausstellerrechte erneut, Fachrechte, Widerruf, Ablauf und Einlösungslimit. Serialisiert Einlösungen durch Zeilensperre. Rückgabe ist nur Routingziel/Revision, keine Fachdaten und kein Zugriffstoken für weitere API-Aufrufe. Nicht autorisierte und unbekannte Tokens erhalten einheitlich DENIED; fremde Konto-/Organisationsversuche werden nicht in fremden Fallakten geloggt. Missbrauchserkennung/Rate-Limit und datensparsames technisches Sicherheitslogging im Backend erforderlich.
- `revoke_qr_reference`: explizites Recht, Fallbezug, Pflichtbegründung, sofortiger Widerruf bei späterer Einlösung. Keine Änderung der Falldaten.
- Aktuelle Ziele folgen der fachlichen Gültigkeit zum aktuellen Datum; gepinnte Ziele bleiben auf derselben Revision und verlangen historische Leserechte. Unbekannte oder nicht mehr gültige aktuelle Werte sind nicht auflösbar. Ein Update-Hinweis darf nicht auf eine historische Revision ausgestellt werden. Weder Scan noch Update-Hinweis erzeugt eine Schreibberechtigung.

Entwicklungsentscheidung: Pro Link maximal 30 Tage Gültigkeit und 1–100 Einlösungen; später als geprüfte Büropolitik konfigurierbar. Der Link und die Archivdauer sind voneinander unabhängig. Mehrfach nutzbarer QR-Code kann innerhalb dieser Grenzen aktuelle Werte referenzieren; nach Ablauf neu ausstellen. QR-Ziel ist nicht ablaufende interne ID, nicht ein dauerhaft öffentlich nutzbarer QR-Code.

### Integration Web/App/E-Mail (noch offen)

- QR-Bibliothek mit Standardformat ISO/IEC 18004 nutzen, HTTPS-Ziel eines fest konfigurierten vertrauenswürdigen Hosts. Beispielsyntax nur illustrativ: `https://portal.example.invalid/qr#<zufaelliger-token>`. Keine Fallnummer, Namen, Gesundheitsdaten, Kontonummern, Session-ID oder API-Schlüssel im QR-Code.
- Web/App extrahiert Token lokal aus Fragment, entfernt ihn aus Adresszeile, überträgt ihn nach Login in einem geschützten POST ohne Logging. Kein Einlösen per GET, keine automatische Einlösung durch E-Mail-Linkscanner. Keine Drittanbieter-QR-Generatoren, Analytics, Referrer-Weitergabe. Servergenerierung oder lokale App-Generierung. Kein echter QR-Code mit Echtdaten im Repository.
- Identität aus authentifizierter Sitzung binden (kein Client-Parameter für Akteur/Organisation), MFA, Rate-Limits, HTTPS, sichere Session, no-store und no-referrer. Keine direkten DB-Tabellengrants; DB-Servicekonto nur für notwendige Routinen, interne Hilfsfunktion nicht als öffentliche API. Token nicht in Logs oder Crashreports ablegen.
- Nach Auflösung fachlichen Zugriff bei jeder API-Operation erneut prüfen (auch Widerruf und Ablauf soweit Zugriff aus QR-Kontext). `request_update` öffnet Formularentwurf; Änderungen durch bestehende Validierung, Konsistenzprüfung und Bestätigung; keine unmittelbare Datenänderung durch QR.
- Archivregeln getrennt nach Datenkategorie konfigurierbar, mit gesetzlicher Prüfung zu Aufbewahrung, Löschung und Sperrung. Archivierung historischer Revisionen und Vergleich sind nicht gleichbedeutend mit unbefristeter Speicherung personenbezogener Daten. Kein öffentliches Langzeit-Token. Lösch-/Archivverfahren, Zugriffsschutz sowie Backup/Restore vor Produktion umsetzen.
- Relevante Sicherheitsprinzipien: [OWASP Authorization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html), [OWASP Token Guidelines](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html) (Analogie für Zufallstoken, Gültigkeit und Schutz, kein Passwort-Reset-Mechanismus implementiert).

## English

Migration 014 adds five tables for unique case aliases, typed data targets with current or pinned revisions, recipient-bound hashed random link tokens, immutable revocation and redemption history. Numeric logical addresses are private identifiers, not IP addresses or access rights. Targets initially support case overview, application, verified fact and contract. Actual disclosure is not implemented. Issuance/redeeming verifies existing case and domain permissions, issuer and intended recipient, sensitive/history/source-case permissions where applicable, expiration, revocation and redemption count. A 256-bit random token is returned only on issuance; only its SHA-256 digest is stored. Current targets follow effective data; pinned targets remain fixed. Update requests are labels for a future form flow, not write authorizations. One-use redemption is serialized. Default development limits: up to 30 days and 1–100 uses, separately from legal data retention.

Future web/app/email integration should use an established ISO/IEC 18004-compatible local/server QR library, trusted HTTPS host, authenticated POST redemption, no personal data in payload, no third-party generator, no token logging, no automatic redemption by email scanners. Bind actor to authenticated session, MFA, rate limits, secure sessions and recheck all rights on subsequent domain operations. Data retention/archive and deletion must follow separate category-specific policies; historical comparisons require authorized reads. Production access controls and penetration/security review remain pending. Only fictitious data in the repository.


[MySQL 8.4 – 14 Migrationen und 12 Testgruppen erfolgreich / 14 migrations and 12 test groups passed](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) (22.12.2026). Fiktive Testdaten; noch keine produktive API/App oder Sicherheitsabnahme. / Fictional test data only; no production API/app or security acceptance yet.
