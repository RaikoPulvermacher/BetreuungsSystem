# BetreuungsSystem

Modulare, datenbankgestützte Software zur Unterstützung der rechtlichen Betreuung: Antragsverwaltung, Fallverwaltung, Dokumente, Bearbeitungsstände und Kommunikation zwischen Betreuern und betreuten Personen.

**Status:** Konzept- und Entwicklungsphase. Keine produktive Nutzung mit echten Betreuungsdaten.

## Ausgangspunkt und Beteiligte

- Raiko Pulvermacher – Initiator dieses Repositorys, technische Konzeption und Weiterentwicklung.
- Adrian Beer – Entwickler des bestehenden Sozialhilfe-Assistenten 2.0 und fachlicher Ausgangspunkt des Projekts. Eine mögliche gemeinsame Weiterentwicklung ist besprochen; Veröffentlichungsgenehmigung für sein Original-Testpaket steht noch aus.

Der Sozialhilfe-Assistent 2.0 (Stand 22.12.2026) wurde auf Funktionsebene anhand eines separat bereitgestellten, fiktiven Testpakets untersucht. Seine Originaldateien sind nicht Bestandteil dieses öffentlichen Repositorys. Es wird keine Mitautorenschaft an seinem bisherigen Quellcode beansprucht.

## Ziele

- Bestehende Antragslogik und Offline-Funktionalität als Ausgangspunkt nutzen, soweit die Freigabe vorliegt.
- Frontend (HTML, CSS, JavaScript), Backend (Python/FastAPI) und MySQL-Datenhaltung trennen.
- Benutzer, Berechtigungen und Fälle eindeutig zuordnen.
- Daten historisch erhalten; Gültigkeit unabhängig von der Importreihenfolge bestimmen.
- Bearbeitungsstände für betreute Personen zugänglich machen.
- Reproduzierbare Tests ausschließlich mit erfundenen Daten durchführen.

## Dokumentation

- [Bestandsanalyse](docs/BESTANDSANALYSE.md)
- [Architektur und Datenmodell](docs/ARCHITEKTUR.md)
- [Phase 1 – Fachliches Datenmodell](docs/DATENMODELL.md)
- [Phase 1 – Modellprüfung](docs/PHASE1_TESTFAELLE.md)
- [Schrittweiser Entwicklungsplan](docs/ENTWICKLUNGSPLAN.md)
- [Roadmap – grafischer Entwicklungsablauf](docs/ROADMAP.md)
- [Programmablaufplan (PAP) – Antrags- und Änderungsverarbeitung](docs/PAP.md)

## Lizenz

Die neu erstellten Projektinhalte stehen unter der [Pulvermacher Open Research License (PORL), Version 1.0](LICENSE), unverändert aus dem [PORL-Repository](https://github.com/RaikoPulvermacher/PORL). Fremdmaterial und insbesondere Adrians bestehender Quellcode werden dadurch nicht neu lizenziert. Die PORL ist ursprünglich auf Forschungsinhalte ausgerichtet; die ausdrückliche Ausgestaltung für Software wird vor einer späteren Freigabe gemeinsam geklärt.

Keine echten Sozial-, Gesundheits- oder Kontodaten, keine Zugangsdaten und keine produktiven Datenbankdateien veröffentlichen.
