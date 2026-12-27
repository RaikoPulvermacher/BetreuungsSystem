# Migration 026 – Zweckgebundene Unterschriftsfreigabe / Purpose-bound signature release

**Stand:** 27.12.2026, Phase 2B. **Architektur/Anforderungen:** Destiny Rai-Ko Pulvermacher. **Programmierung und Tests:** ChatGPT. Kein Produktionsbetrieb, keine rechtliche oder sicherheitstechnische Abnahme.

## Ablauf

1. Beim persönlichen Kennenlernen wird die Identitätszuordnung aus 022 verifiziert. Die betreute Person entscheidet freiwillig über die Hinterlegung; ein eigener Nachweis wird festgehalten. Ein Vertrauensdienst bzw. gesonderter verschlüsselter Objektspeicher muss eine echte Grafik oder Signaturmittel gegen Zugriff schützen. Die Datenbank speichert **keine Bilddatei**, nur interne Referenz, SHA-256 und Nachweis. Keine frei kopierbare Datei im Betreuerportal.
2. Der berechtigte Betreuer erstellt eine konkrete Anfrage mit Zweck (Vollmacht, Datenschutzfreigabe, Antrag oder anderer geprüfter Zweck), Empfänger, unveränderlicher Dokumentversion (SHA-256), Signaturverfahren und Gültigkeit. Graphische Verfahren verlangen getrennten Prüfungsnachweis und Berechtigung. Weder Datenschutzfreigabe noch Bild allein begründen Bankvollmacht oder ersetzen eine gegebenenfalls nötige qualifizierte elektronische Signatur. Testdauer: 15 Minuten, Schema-Maximum: sieben Tage. Das sind technische Festlegungen, keine gesetzlichen Gültigkeitsfristen.
3. Ein geschützter Benachrichtigungsweg soll der betreuten Person die Entscheidung ermöglichen. Im Test simuliert, keine echte E-Mail. Die bestätigte Person muss selbst zustimmen, ablehnen oder widerrufen. Kein Zustimmen durch den Betreuer, keine stillschweigende Zustimmung. Dokumenthash muss übereinstimmen.
4. Eine konkrete, noch gültige Einzelfreigabe kann nur der anfordernde und weiterhin berechtigte Betreuer verwenden. Der SQL-Trigger prüft Antrag, Person, Freigabe, Zeitpunkt, Methode, Empfänger, Zweck und tatsächlichen Dokumenthash erneut. Das Bild/Signaturmittel darf nicht direkt zugänglich werden. Genau ein Verwendungsnachweis pro Anfrage; konkurrierende Versuche werden über Sperren/Primärschlüssel serialisiert. Neue, veränderte oder weitere Dokumentversion: neue Freigabe erforderlich.
5. Entscheidung, Widerruf, Ausgabehash und Zeitpunkt werden historisiert; Einzelfreigaben werden nicht überschrieben. Nachträglicher Widerruf stoppt zukünftige Verwendung, löscht aber keine bereits rechtmäßig erzeugten Dokumente. Keine automatische Banktransaktion oder Antragsübermittlung.

## Erweiterung ohne Änderungen der Migrationen 001–025

| Tabelle | Bedeutung |
|---|---|
| signature_assets (T171) | Interner Archivverweis, Hash und Nachweis der persönlichen Hinterlegung |
| signature_asset_revocations (T172) | Widerruf einer hinterlegten Grafik |
| signature_requests (T173) | Zweck, Empfänger, genaues Dokument, Signaturform, Ablauf, anfordernde Person |
| signature_decisions (T174) | Zustimmung, Ablehnung, Widerruf mit Person und Dokumenthash |
| signature_uses (T175) | Einmalige Verwendung, Ausgabe- und Eingabehash, Zeitpunkt, ausführende Person |

5 zusätzliche Tabellen, 51 neue stabile Feldkennungen, 15 Schreibguards. Gesamt: 26 Migrationen, 175 Tabellen, 1.870 Feldkennungen; weiterhin 17 Fehlerarten. Kein Neubaseline-Verfahren; die Migration ergänzt nur ausdrückliche 026-Kennungen und Signaturen und prüft das Schema vor und nach der Erweiterung. Das Rechtekonzept verwendet `identity.bind`, `signature.asset`, `signature.request`, `signature.review`, `signature.decide`, `signature.apply` im Fallkontext. Die existierende Rollen-/Identitätsprüfung aus 010/022 wird wiederverwendet.

## Technische Tests

- **23:33:20–23:33:27 MEZ**: SQL-Negativtests (inkl. gleichzeitigem Doppelverbrauch), [CI #121](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432). Reguläre MySQL-Gruppen und Rechtsdaten-Replay ebenfalls erfolgreich. **23:33:29**: `PASS 175 1870 0` aus der DB-Tiefenprüfung. [Testprotokolle](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181412432/artifacts/18004123974).
- **23:35:15 MEZ**: unabhängige lokale pypdf-/PNG-Prüfung einer ausschließlich synthetischen Testmarkierung – eingebettetes Bild und Feldwert ausgelesen, sichtbarer Hinweis „KEINE UNTERSCHRIFT“. Kein echtes Bild verwendet.

- **23:38:02 MEZ** `PASS_SIGNATURE_BROWSER` – echte Chrome-/MySQL-Tests: erlaubte Ausgabe mit synthetischem Bild, falscher Akteur, ohne Freigabe, Dokumentänderung, Zweck/Empfänger geändert, Wiederverwendung, Ablehnung und Widerruf wurden blockiert. **23:38:05** gesamter Test: 34.782 Hilfetextkombinationen, 17 reale Szenarien, zwei PDF-Formulare. **23:38:07** Schema gelöscht; `remaining_test_database=0`. [Browser CI](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227) · [Protokolle](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52181888227/artifacts/18004358937). Compose-Konfiguration validiert; kein lokaler Docker-Image-Build nachgewiesen.

### Tatsächliche Diagnosen (Auswahl)

| Code | Tatsächliche SQL-Diagnose |
|---|---|
| BS-M026-T171-V008-E012 | only verified client may register asset |
| BS-M026-T173-V014-E012 | request needs authorized guardian actor |
| BS-M026-T173-V011-E012 | graphical method requires reviewed policy evidence |
| BS-M026-T173-V013-E008 | expiry outside permitted interval |
| BS-M026-T174-V008-E012 | only verified client may decide |
| BS-M026-T174-V007-E012 | document version changed |
| BS-M026-T175-V004-E012 | no active client approval / release expired / graphical signature not authorized / signature asset revoked or missing |
| BS-M026-T175-V005-E012 | document changed; new approval required |
| BS-M026-T175-V006-E012 | purpose differs from release |
| BS-M026-T175-V007-E012 | recipient differs from release |
| BS-M026-T175-V010-E012 | only assigned authorized guardian may use release |
| BS-M026-T175-V004-E010 | release already used |
| BS-M026-T174-V006-E012 | decision is not permitted in this state |
| BS-M026-T173-V005-E012 | signature asset unavailable |
| BS-M026-T173-V004-E012 / BS-M026-T174-V004-E012 | immutable signature history |

Die gleichen Feldcodes können unterschiedliche konkrete Ursachen tragen. Der Testadapter unterscheidet dafür SQL-Originaldiagnosen und übersetzt die bekannten Signaturfehler ursachenspezifisch.

## Einschränkungen / Limitations

Der Test verwendet eine feste, eindeutig künstliche Bildmarkierung und simulierte Rollen, einen geschützten Link nur als Vorstellung und eine simulierte E-Mail. Keine echten Unterschriften, kein tatsächlicher E-Mail-Versand, keine Bankanbindung. MySQL prüft die übergebenen Dokument-/Ausgabehashes und Fall-/Personenbeziehungen, aber nur ein vertrauenswürdiger authentifizierter Backend-/Renderer-Dienst kann echte Identitäten, Dateiinhalte und tatsächliche Signaturerzeugung verifizieren. Vor Produktivbetrieb: getrennte minimale DB-Grants (keine Endnutzer-SQL-Zugriffe), Schlüssel-/Vault-Management, auditierte Entschlüsselung erst im autorisierten Signaturprozess, Wiederanlauf-/Transaktionskonzept einschließlich sicherer Speicherung der Ausgabe, Widerruf-, Lösch- und Archivkonzept, rechtliche Prüfung von Signaturform und Empfängeranforderungen, Datenschutz-Informationen und separate Einwilligungen. Eine bereits sichtbare grafische Unterschrift aus einem ausgegebenen PDF lässt sich nicht zuverlässig gegen Kopieren oder Extraktion schützen.

**English:** This is the additive data and rule foundation for single-document, purpose- and recipient-bound signature release, not a production electronic-signature or bank-authority implementation. It reuses existing verified client identities, scoped permissions, documents and stable field diagnostics. Real credentials, encrypted vault storage, qualified-signature provider, notification and production role separation remain mandatory later work. Use only a synthetic non-signature image during the isolated browser test.


### Vollständige absichtliche SQL-Ablehnungen im Testlauf

```text
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T171-V008-E012: only verified client may register asset
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T173-V014-E012: request needs authorized guardian actor
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T173-V011-E012: graphical method requires reviewed policy evidence
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T173-V013-E008: expiry outside permitted interval
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V004-E012: no active client approval
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T174-V008-E012: only verified client may decide
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T174-V008-E012: only verified client may decide
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T174-V007-E012: document version changed
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V010-E012: only assigned authorized guardian may use release
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V005-E012: document changed; new approval required
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V006-E012: purpose differs from release
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V007-E012: recipient differs from release
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V004-E010: release already used
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V004-E012: no active client approval
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T174-V006-E012: decision is not permitted in this state
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V004-E012: no active client approval
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V004-E012: graphical signature not authorized for form
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V004-E012: release expired
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T175-V004-E012: signature asset revoked or missing
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T173-V005-E012: signature asset unavailable
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T173-V004-E012: immutable signature history
EXPECTED REJECTION: ERROR 1644 (45000) at line 2: BS-M026-T174-V004-E012: immutable signature history
PARALLEL: BS-M026-T175-V004-E010: release already used (zweiter konkurrierender Schreibversuch abgewiesen; genau einer erfolgreich)
```
