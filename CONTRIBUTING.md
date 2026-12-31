# Beiträge / Contributing

## Deutsch

Willkommen beim BetreuungsSystem. Aktueller Stand und eigenständiger Einstieg: [Projektübergabe](docs/UEBERGABE_20261231.md), [README](README.md), [Roadmap](docs/ROADMAP.md). Phase 2B bleibt aktiv; Phasen 3/4 und erste Teile 5 werden parallel experimentell bearbeitet. Kein Produktivbetrieb.

1. Fork oder separaten Entwicklungszweig vom aktuellen main anlegen. Größere Architekturänderungen vorab abstimmen.
2. Historische SQL-Migrationen, Baseline, Adrians Originaldateien und externe Originalarchive unverändert lassen. SQL-Änderungen ausschließlich additiv; neue Modulaktionen über die gemeinsame Servicegrenze, kein direkter UI-/KI-SQL-Zugriff.
3. Nur fiktive Daten verwenden; Zugangsdaten, personenbezogene Informationen, private Schlüssel und produktive Datenbankdateien nie einchecken.
4. Fehler eindeutig kennzeichnen: Ausgangscommit, Reproduktion, Erwartung/Ist, Gegenbeweis, Korrektur, Regressionstest; Architekturentscheidung, FAIL und NOT_RUN getrennt halten.
5. Tests tatsächlich ausführen und Ergebnisse dokumentieren. Lokaler Anwendungstest (Python 3.12):

```bash
cd lab/application_template_20261231
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
python run.py demo
```

SQL-Tests nur auf isolierten Wegwerf-Datenbanken nach [Datenbankdokumentation](database/README.md) und CI-Anleitung; nicht gegen echte Infrastruktur. Hardware-/Live-Provider-/Produktivfreigabe nie aus Simulation ableiten.

6. Relevante deutsche und englische Dokumentation, README-Phase, Roadmap, [Entwicklungshistorie](docs/ENTWICKLUNGSHISTORIE.md) und [Testhistorie](docs/TESTHISTORIE.md) gemeinsam aktualisieren. KI-Unterstützung und Prüfgrenzen offenlegen.
7. Pull Request mit Vorlage erstellen; Merge erst nach erfolgreicher passender CI und Review. Sicherheitslücken nicht öffentlich melden: [SECURITY.md](SECURITY.md).
8. [PORL 1.1.1](LICENSE) und [Lizenzzuordnung](LICENSE-SCOPE.md) beachten; keine ungeklärte Drittmaterialübernahme. Bei Pull Requests Herkunft und Lizenz offenlegen und die für Übernahme, Bearbeitung und Weitergabe unter der vorgesehenen Projektlizenz notwendigen Rechte ausdrücklich einräumen, soweit dazu berechtigt. Keine automatische Rechteabtretung. [Historische PORL 1.0](licenses/PORL-1.0.md) und [PORL 1.1](licenses/PORL-1.1.md) bleiben erhalten.

## English

Start with the [independent handover](docs/UEBERGABE_20261231.md), [README](README.md) and [roadmap](docs/ROADMAP.md). Phase 2B remains active; phases 3/4 and initial parts of 5 proceed experimentally in parallel. No production use.

Work in a fork or separate branch. Discuss major architecture decisions first. Preserve historical migrations, baseline, Adrian's originals and external original archives; SQL changes additive only. Use the shared service, never a separate UI/AI SQL path. Fictional data only; never commit personal data, credentials, private keys or production databases.

Give each verified defect a traceable ID and reproduction, expected/actual result, correction and regression test. Distinguish architecture decisions, FAIL and NOT_RUN. Run relevant tests (commands above) and document actual outcomes in German and English, including development/test history, AI assistance and limitations. SQL tests only on disposable databases. Simulation is not hardware or production acceptance.

Use the pull request template; merge after applicable CI and review. Report vulnerabilities privately as described in [SECURITY.md](SECURITY.md). Respect [PORL 1.1.1](LICENSE) and the [license scope](LICENSE-SCOPE.md); do not submit third-party material without sufficient rights. For pull requests disclose provenance and license, and expressly grant the permissions required for integration, modification and redistribution under the intended project license to the extent authorized. No automatic assignment of rights. [Historical PORL 1.0](licenses/PORL-1.0.md) and [PORL 1.1](licenses/PORL-1.1.md) remain available.
