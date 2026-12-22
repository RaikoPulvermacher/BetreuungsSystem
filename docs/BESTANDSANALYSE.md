# Bestandsanalyse – 22.12.2026

## Ausgangspunkt

Der vorhandene Sozialhilfe-Assistent 2.0 von Adrian Beer ist eine lokale, clientseitige Anwendung für Erstanträge, Weiterbewilligungen (WBA) und Veränderungsmitteilungen (VÄM). Das separat bereitgestellte Testpaket enthält eine HTML-Anwendung, ein Testheft mit 15 Fällen und acht verschlüsselte fiktive Voranträge.

Keine Originaldateien, Testdaten, Passwörter oder personenbezogenen Angaben aus dem Paket sind in diesem Repository veröffentlicht.

## Technischer Befund

- HTML, CSS, JavaScript und eingebettete JSON-Daten in einer einzigen HTML-Datei.
- PDF-Erstellung, lokale Adresssuche und verschlüsselte Antragsdateien (AES-256-GCM, PBKDF2/SHA-256).
- Acht fiktive Voranträge auf Funktionsebene erfolgreich entschlüsselt und importiert, einschließlich eines älteren Formats.
- Kein serverseitiges Backend, keine SQL-Datenbank und keine Benutzerkonten.
- JavaScript-Syntax und Ausführung der Anwendungslogik geprüft; Erzeugung einer 23-seitigen PDF-Grundvorlage geprüft.

## Reproduzierte Befunde

| ID | Befund | Auswirkung | Priorität |
| --- | --- | --- | --- |
| B-001 | Zeitlich ältere Änderungsmitteilung kann einen neueren Betrag überschreiben. | Falscher gültiger Datenstand. | Hoch |
| B-002 | Ein extern erzeugter Suchlink kann ein im Suchfeld eingegebenes fiktives Aktenzeichen enthalten. | Daten könnten beim Öffnen übertragen werden. | Hoch |
| B-003 | Beim Änderungsimport werden Name und Geburtsdatum, aber nicht das abweichende Aktenzeichen abgeglichen. | Zuordnung zu einem falschen Vorgang möglich. | Hoch |

B-001 und B-002 waren bereits gemeldet; B-003 wurde in der unabhängigen Prüfung zusätzlich reproduziert. Ein identischer Doppelimport wurde auf Funktionsebene erkannt.

## Grenzen

Die Funktionstests liefen mit dem unveränderten JavaScript in einer isolierten Node.js-Umgebung mit nachgebildeten Browserfunktionen. Der vollständige praktische Browsertest aller 15 Fälle ist noch offen. Keine Originaldateien wurden geändert, kein externer Suchlink geöffnet und keine echten Daten verwendet.

Die veröffentlichte Analyse beschreibt die Befunde, nicht Adrians Quellcode. Die Übernahme seines Testpakets erfolgt erst nach seiner ausdrücklichen Veröffentlichungsfreigabe.


## English – historical source analysis

Adrian Beer's separate Sozialhilfe-Assistent 2.0 was examined from an unpublished fictional beta package. It consisted of a local HTML/CSS/JavaScript application with embedded JSON, local PDF and encrypted application-file functionality, without SQL/backend or user accounts. Eight fictional prior applications were imported in an isolated Node.js environment. Findings: B-001 older effective information may overwrite newer values; B-002 generated external search links may include entered file references; B-003 differing authority references were not checked during matching by name and birth date. No external link was opened and no original files were modified or published. A complete browser test of all 15 scenarios was not performed. These findings concern the predecessor application, not confirmed vulnerabilities in the independent BetreuungsSystem. See [current project status](PROJEKTSTATUS.md) for the separate SQL implementation.
