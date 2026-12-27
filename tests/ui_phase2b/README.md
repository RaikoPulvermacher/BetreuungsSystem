# Phase 2B – lokaler Test der Unterschriftsfreigabe

**Nur fiktive Daten. Nicht produktiv. Keine echten Unterschriften eingeben. Keine echte E-Mail, keine echte Bank, kein echter Antrag.** Architektur und Anforderungen: Destiny/Raiko Pulvermacher; Programmierung: ChatGPT.

## Start für den Praxistest

Voraussetzung ist Docker Desktop (oder Docker mit Compose) im Linux-Container-Modus. Den [Testbranch als ZIP herunterladen](https://github.com/RaikoPulvermacher/BetreuungsSystem/archive/refs/heads/test/signature-release-20261227.zip) und vollständig entpacken.

1. Docker Desktop starten.
2. Im entpackten Ordner `tests/ui_phase2b` unter Windows `START_TEST.cmd` ausführen (alternativ im Hauptordner `docker compose -f tests/ui_phase2b/compose.yaml up --build`).
3. Sobald die Konsole die Testoberfläche meldet, im Browser **http://127.0.0.1:8765/signature.html** öffnen (nicht localhost, weil der Testserver die Origin absichtlich prüft). Das erste Laden von Images/Paketen und die MySQL-Migrationen können einige Minuten dauern.
4. Zum Beenden STRG+C und danach `STOP_TEST.cmd` (alternativ `docker compose -f tests/ui_phase2b/compose.yaml down --volumes --remove-orphans`). Die Datenbank liegt nur im temporären Container-Speicher.

Die Browser- und SQL-Tests verwenden echte MySQL 8.4. Docker-Dateien sind für den lokalen Test gedacht; die Ausführbarkeit auf Adrians Rechner hängt von seiner Docker-Installation und Verbindung ab. Keine bestehende Datenbank anschließen! Der Testserver schaltet ausdrücklich zwischen fest vorgegebenen **simulierten Rollen** um; er stellt keine produktionsreife Anmeldung dar.

## Testablauf für Adrian

- Fiktive Grafik bei persönlicher Aufnahme hinterlegen. Die im Test verwendete Grafik ist ein farbiges Muster, keine Unterschrift. Die SQL-Datenbank speichert Referenz, Hash und Nachweis der Hinterlegung, nicht die Bilddatei.
- Als Betreuer Vollmacht, Datenschutzfreigabe oder Antrag auswählen, Anfrage erstellen. Die E-Mail ist nur ein simulierter Hinweis.
- Versuchen, das PDF **vor** Freigabe zu erzeugen. Das System muss blockieren; das Hilfefenster erklärt den Fehler.
- Als betreute Person das genaue Test-PDF öffnen und prüfen, dann freigeben. Der Betreuer darf nicht selbst freigeben.
- Verändertes Dokument, anderen Zweck und anderen Empfänger testen; jeweils blockiert. Das unveränderte Dokument einmalig erzeugen. Das PDF enthält eine sichtbare Testmarkierung und keine echte Signatur.
- Erneut verwenden: blockiert. Weitere Anfrage ablehnen oder widerrufen: blockiert. Qualifizierte oder ungeklärte Signaturform: kein Bild-Einsatz.
- Die übrigen Seiten (Datenbank/Selbstprüfung, Eingabe, PDF-Test) sind weiterhin vorhanden.
- Rückmeldung: Sind Begriffe, Reihenfolge, Hilfetexte und Freigabe verständlich? Welche Schritte fehlen? Bitte keine Echtdaten in die Rückmeldung aufnehmen.

## Vor Produktivbetrieb zwingend

Echte Identitätsprüfung und Authentifizierung, getrennte Servicekonten, verschlüsselter Objektspeicher/KMS, Zugriff nur durch gesonderten Renderer, sichere Einzelfreigabe inkl. Dokumenthash, Transaktions-/Wiederanlaufkonzept, Lösch- und Aufbewahrungskonzept, rechtliche Prüfung der Signaturform und der Vollmacht je Empfänger, sicherer E-Mail-Link ohne personenbezogene Inhalte. Ein bereits ausgegebenes PDF mit grafischer Unterschrift lässt sich technisch nicht gegen jede Bildextraktion absichern. Eine Bildmarkierung ist keine qualifizierte elektronische Signatur; die echte Signaturausführung ist nicht Bestandteil dieses Tests.
