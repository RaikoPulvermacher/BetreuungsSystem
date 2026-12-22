# Entwicklungsplan

Grundsatz: Schritte getrennt umsetzen, testen und erst danach zum nächsten Schritt übergehen. Keine automatische Komplettumstellung der vorhandenen Anwendung.

| Schritt | Aufgabe | Abnahmekriterium |
| --- | --- | --- |
| 0 | Projektgrundlage, PORL, Herkunft, Bestandsanalyse dokumentieren | Dokumentation überprüfbar; keine ungeklärten Fremddateien veröffentlicht |
| 1 | Fachliches Datenmodell und Datenfluss verbindlich definieren | Fall-ID, Antrags-ID, Version, Gültigkeit und Importregeln sind eindeutig |
| 2 | MySQL-Schema und Migrationen mit fiktiven Datensätzen entwickeln | Fremdschlüssel, Eindeutigkeit, Konflikte und Historie automatisiert getestet |
| 3 | Python/FastAPI-Backend implementieren | Fallbezogene API mit serverseitiger Validierung und Transaktionen |
| 4 | Authentifizierung und Rollenmodell umsetzen | Betreute können nur ihre freigegebenen Fälle sehen; Zugriffstests bestanden |
| 5 | Bestehendes HTML in Module überführen, nach Freigabe | Funktionsumfang und Offline-Betrieb nachweislich erhalten |
| 6 | VÄM/WBA-Import und PDF-Erstellung integrieren | Fehler B-001 bis B-003 durch Regressionstests abgedeckt |
| 7 | Betreutenportal und Statusverfolgung umsetzen | Fachlich korrekter, nachvollziehbarer Bearbeitungsstand |
| 8 | Vollständige Browser-, Sicherheits- und Wiederherstellungstests | Testprotokoll und dokumentierte offene Risiken |
| 9 | Freigabe und Pilotbetrieb entscheiden | Fachliche und organisatorische Freigaben geklärt |

## Nächster Schritt: Datenmodell

Vor der Programmierung des Datenbankschemas werden gemeinsam die Entitäten, ihre Beziehungen, die Gültigkeitsregeln und die Verantwortlichkeiten festgelegt. Insbesondere unterscheiden wir Antrag, Fall, Dokument und Änderung sowie alte und aktuelle Datenstände.

Adrians Original-Testpaket wird erst nach seiner Freigabe aufgenommen; die Originaldateien bleiben unverändert und werden klar von eigenen Entwicklungen getrennt.
