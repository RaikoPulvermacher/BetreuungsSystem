#!/usr/bin/env python3
"""Assemble review artifacts without changing either project checkout."""
from __future__ import annotations
import shutil
from pathlib import Path

HOME = Path('/home/user')
ROOT = HOME / 'BetreuungsSystem_Arena_Review_20261231'
IGNORE = shutil.ignore_patterns('__pycache__', '.pytest_cache', '.git', '.venv', 'node_modules', 'dist', 'build')


def copy_tree(src: Path, dst: Path):
    if src.exists():
        shutil.copytree(src, dst, ignore=IGNORE, dirs_exist_ok=True)


def copy_file(src: Path, dst: Path):
    if src.exists():
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)


def main():
    for name in ('documentation', 'inventory', 'analysis/live_objects', 'analysis/security',
                 'analysis/integrity', 'simulations', 'prototypes', 'scripts', 'tests',
                 'results', 'logs', 'sources', 'development_history', 'test_history'):
        (ROOT / name).mkdir(parents=True, exist_ok=True)
    # New isolated prototypes, kept separate from the historical laboratory.
    copy_tree(HOME / 'BetreuungsSystem_Arena_Simulationslabor_20261231/prototypes', ROOT / 'prototypes')
    # Historical raw evidence remains in clearly named history directories.
    copy_tree(HOME / 'BetreuungsSystem_Sicherheitslabor_20261231', ROOT / 'test_history/historical_lab')
    copy_tree(HOME / 'BetreuungsSystem_Neubewertung_20261231', ROOT / 'test_history/previous_review')
    # Reusable in-memory source for the two offline prototypes.
    copy_tree(HOME / 'BetreuungsSystem_Sicherheitslabor_20261231/src', ROOT / 'simulations/security_lab/src')
    copy_tree(HOME / 'BetreuungsSystem_Sicherheitslabor_20261231/tests', ROOT / 'simulations/security_lab/tests')
    copy_tree(HOME / 'BetreuungsSystem_Sicherheitslabor_20261231/scripts', ROOT / 'simulations/historical_scripts')
    # Static analyses from the preceding review are historical, not new main evidence.
    for name in ('SECURITY_CANDIDATE_TRIAGE.md', 'security_candidate_triage.json',
                 'security_static_candidates.json', 'file_assessment.csv', 'static_scan.json',
                 'sql_static_inventory.json', 'static_audit.py', 'static_audit.log'):
        copy_file(HOME / 'BetreuungsSystem_Neubewertung_20261231/analysis' / name,
                  ROOT / 'analysis/security/historical_static' / name)
    copy_file(HOME / 'BetreuungsSystem_Sicherheitslabor_20261231/QUELLENREGISTER.md',
              ROOT / 'sources/historical/QUELLENREGISTER.md')
    # Project roadmap references are source documentation, not newly executed evidence.
    for name in ('ROADMAP.md', 'ANFORDERUNGEN.md', 'SICHERHEIT.md',
                 'SICHERHEITSLABOR_20261231.md', 'TESTHISTORIE.md', 'DATENTRAEGERSCHUTZ_20261231.md',
                 'DATENMODELL.md'):
        copy_file(HOME / 'BetreuungsSystem_Arena_TestCheckout_20261231/docs' / name,
                  ROOT / 'development_history/project_reference' / name)
    copy_file(HOME / 'BetreuungsSystem_Neubewertung_20261231/reports/ZWISCHENSTAND_Pruefung_20261231.md',
              ROOT / 'development_history/ZWISCHENSTAND_Pruefung_20261231.md')
    # Unmodified source references for line-level findings; not a new test run.
    copy_tree(HOME / 'BetreuungsSystem_Arena_TestCheckout_20261231/database/migrations',
              ROOT / 'development_history/project_reference/database/migrations')
    (ROOT / 'test_history/README.md').write_text(
        '# Historische Nachweise\n\n'
        'Dieser Baum enthält ältere Labor- und Review-Artefakte. Sie sind nicht mit den neuen current-main-Ergebnissen zu addieren. '
        'Alle Daten sind als synthetisch zu behandeln; die Originaldateien wurden nicht verändert. '
        'Die vollständigen Rohprotokolle einschließlich fehlerhafter Versuche bleiben erhalten.\n', encoding='utf-8')
    (ROOT / 'simulations/README.md').write_text(
        '# Isolierte Simulationen\n\n'
        '`security_lab/` enthält den vorhandenen In-Memory-Testcode für Actor-, Sitzungs-, QR-, Amendments- und Hardware-Simulationen. '
        '`historical_scripts/` enthält ältere Labor-Harnesses. Keine Datei hier ist ein physischer Hardware-, Browser-, API- oder Produktivnachweis.\n', encoding='utf-8')
    (ROOT / 'prototypes/README.md').write_text(
        '# Isolierte Prototypen\n\n'
        'Die Python-Dateien wurden ausschließlich in separaten Laborumgebungen entwickelt. '
        'SQL-Prototypen verwenden wegwerfbare Datenbanken und synthetische Daten. '
        '`privileged_cleanup_prototype.py` ist destruktiv nur für die benannten Arena-Testdatenbanken gedacht; es entfernt zusätzlich alle gefundenen Konten mit den Mustern `arena_` oder `lab_` und darf nicht auf einem anderen Zielsystem ausgeführt werden. '
        'Details und Grenzen stehen in `documentation/PROTOTYPE_CATALOG_DE.md`.\n', encoding='utf-8')
    print('assembled', ROOT)


if __name__ == '__main__':
    main()
