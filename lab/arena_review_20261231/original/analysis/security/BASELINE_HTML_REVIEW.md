# Manuelle Baseline-HTML-Prüfung – sieben Punkte

**Datei:** `baseline/sozialhilfe-assistent-2.0/Sozialhilfe_Assistent_2.0.html`  
**Prüfstand:** `f2c705133ec91236bcebfe9b233b92056f4669e1`  
**Methode:** statische Quelltextprüfung mit Zeilennachweisen; kein Browser-/Renderer-Test  
**Einordnung:** historische Baseline-Datei, keine nachgewiesene produktive Anwendung

## Ergebnisübersicht

| ID | Kandidat und Quelle | Tatsächlicher statischer Befund | Einordnung / Gegenbeweis | Teststatus |
|---|---|---|---|---|
| **BASE-HTML-001** | `external_ai_link`, Zeile 259; Eingabe/Dialog Zeilen 248, 253, 258 | Die vom Benutzer eingegebene Stelle/Ort-Angabe `s` wird in einen Prompt und in die URL `https://chatgpt.com/?q=...` übernommen. Beim Öffnen des Links wird diese Anfrage an einen externen Dienst übergeben. | **Bestätigter externer Datenfluss, offene Datenschutzentscheidung.** Gegenbeweis: Zeile 248 weist ausdrücklich auf die Übermittlung und den möglichen Verlauf hin und sagt, Formularfelder würden nicht mitgesendet. `connect-src 'none'` verhindert keine Navigation des Links. Kein stiller Exploit nachgewiesen. | Statische Prüfung abgeschlossen; externer Aufruf und Datenschutzabnahme **NOT_RUN** |
| **BASE-HTML-002** | `object_url`, Zeile 436 | `URL.createObjectURL(blob)` wird für den Download verwendet und nach 120 Sekunden widerrufen. | **Kein konkretes Sicherheitsproblem statisch bestätigt.** Gegenbeweis: lokales Blob, kontrollierter Download und ausdrückliches Revoke. Eine PDF-/Browser-Renderingprüfung bleibt erforderlich. | Browser-/PDF-Test **NOT_RUN** |
| **BASE-HTML-003** | `object_url`, Zeile 641 | Ein Blob-URL wird in ein `<iframe>` für die PDF-Vorschau eingesetzt; das Modal wird über `innerHTML` aufgebaut (Zeile 439). | **Rendering-/Active-Content-Risiko als Prüfpunkt, keine bestätigte XSS-/PDF-Lücke.** Gegenbeweis: Aufrufstellen 642 und 663 verwenden lokal erzeugte PDFs (`makePDF`/`asPdf`), nicht ein beliebig hochgeladenes fremdes PDF. CSP erlaubt `frame-src blob:`. | Browser-/Renderer-Test mit aktiven PDF-Inhalten **NOT_RUN** |
| **BASE-HTML-004** | `script_tag`, Zeile 14 | Das gesamte Anwendungs-Skript ist inline. | **Bestätigter statischer Härtungs-/Architekturpunkt.** Die Einbettung allein ist kein XSS-Nachweis. | Dynamischer XSS-Test **NOT_RUN** |
| **BASE-HTML-005** | `insecure_http_url`, Zeile 715 | Der Lizenzhinweis enthält `http://scripts.sil.org/OFL`. | **Bestätigter Klartext-URL, geringes Risiko.** Gegenbeweis: Es handelt sich um einen Lizenzlink, nicht um einen API-Endpunkt; der Lizenztext ist zusätzlich im Dokument enthalten. Keine Übermittlung personenbezogener Daten statisch gefunden. | Externer Link-/Transporttest **NOT_RUN** |
| **BASE-HTML-006** | `csp_meta`, Zeile 1 | CSP enthält `script-src 'unsafe-inline'`, `style-src 'unsafe-inline'` und `frame-src blob:`. | **Bestätigter statischer CSP-Härtungsgap.** Positive Begrenzung: `default-src 'none'`, `connect-src 'none'`, `base-uri 'none'`, `form-action 'none'`. Kein XSS wurde allein daraus bestätigt. | Browser-XSS-/CSP-Test **NOT_RUN** |
| **BASE-HTML-007** | `password_input`, Zeilen 445–452 | Passwortfeld für lokal verschlüsselte `.sgbxii`/`.sgbprofil`-Dateien; PBKDF2-SHA-256 mit 600.000 Iterationen, zufälliger 16-Byte-Salt, 12-Byte-IV und AES-GCM-256. | **Positive kryptografische Kontrollen; keine produktive Kryptoabnahme.** Gegenbeweis: keine Netzübertragung im geprüften Codepfad, randomisierter Salt/IV und Authentifizierung durch AES-GCM. Passwortlänge, Schlüsselableitung, Dateiintegralität und Browser-Implementierung benötigen eine separate fachliche/kryptografische Prüfung. | Browser-Krypto- und Manipulationstests **NOT_RUN** |

## Gesamtbewertung

Die sieben Kandidaten wurden einzeln gesichtet. **BASE-HTML-001**, **BASE-HTML-004** und **BASE-HTML-006** sind konkrete Design-/Härtungspunkte; **BASE-HTML-005** ist ein geringes Transportproblem. Für **BASE-HTML-002**, **BASE-HTML-003** und **BASE-HTML-007** wurde kein konkreter Fehler statisch bestätigt. Diese Einordnung ist keine Browser-, Renderer-, Krypto- oder Produktivsicherheitsabnahme.

## Empfohlene nächste praktische Prüfung

1. Externen Datenfluss und Einwilligung für BASE-HTML-001 fachlich entscheiden; keine personenbezogenen Formularfelder in KI-Anfragen.
2. CSP ohne `unsafe-inline` durch Nonces/Hashes oder eine externe, lokale Skriptdatei prototypisch erproben.
3. PDF-Vorschau mit synthetischen aktiven Inhalten in einem isolierten Browser testen; keine echten Personen- oder Falldaten verwenden.
4. Verschlüsselte Baseline-Dateien mit synthetischen Daten auf Integritäts-, Versions- und Passwortfehlerfälle prüfen.

**Keine Änderung an der historischen Baseline-Datei vorgenommen.**
