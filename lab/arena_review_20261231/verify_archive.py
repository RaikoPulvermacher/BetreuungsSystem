#!/usr/bin/env python3
"""Verify historical Arena evidence. Read-only; never executes archived code or SQL."""
import collections
import csv
import hashlib
import io
import json
from pathlib import Path, PurePosixPath
import sys
import zipfile

ROOT = 'BetreuungsSystem_Arena_Review_20261231/'
ARCHIVE_SHA256 = '45e7cf33f654d6dfa07b90fb26a93d3079d64a9d15db06f13932b13753e3683b'
COMMIT = 'f2c705133ec91236bcebfe9b233b92056f4669e1'
EXPECTED = {'actor_binding': {'PASS': 4}, 'hardware_chain': {'PASS': 9},
            'schema_drift': {'PASS': 58}, 'sql_dynamic_core': {'PASS': 32},
            'audit_privilege': {'PASS': 6}, 'definer_identity': {'PASS': 4},
            'sql_concurrency': {'PASS': 3}, 'sql_actor_binding': {'PASS': 5, 'FAIL': 1},
            'privileged_cleanup': {'PASS': 3, 'FAIL': 1}}

def check(archive, mirrored=None):
    assert hashlib.sha256(archive.read_bytes()).hexdigest() == ARCHIVE_SHA256
    with zipfile.ZipFile(archive) as z:
        names = z.namelist()
        assert len(names) == len(set(names)) == 379 and z.testzip() is None
        assert all(n.startswith(ROOT) and not PurePosixPath(n).is_absolute() and '..' not in PurePosixPath(n).parts for n in names)
        def raw(p): return z.read(ROOT + p)
        def load(p): return json.loads(raw(p))
        def rows(p): return [json.loads(l) for l in raw(p).splitlines() if l.strip()]
        manifest = dict((n,h) for h,n in (l.split('  ',1) for l in raw('SHA256SUMS.txt').decode().splitlines()))
        assert len(manifest) == 378 and set(names) == {ROOT+n for n in set(manifest)|{'SHA256SUMS.txt'}}
        assert all(hashlib.sha256(raw(p)).hexdigest()==h for p,h in manifest.items())
        print('PASS ARCHIVE-001: ZIP SHA-256, CRC, safe unique paths, 378/378 member checksums')
        if mirrored:
            local = [p for p in mirrored.rglob('*') if p.is_file()]
            assert len(local) == 139
            assert all(p.read_bytes() == raw(p.relative_to(mirrored).as_posix()) for p in local)
            print('PASS ARCHIVE-002: 139/139 readable original mirrors byte-identical')
        run = rows('tests/current_run/results.jsonl')
        assert len(run) == 61 and all(r['status']=='PASS' and r['commit']==COMMIT for r in run)
        assert {'PREFLIGHT-SHALLOW-026','PREFLIGHT-DEEP-027'} <= {r['id'] for r in run}
        for name, expected in EXPECTED.items():
            records = rows(f'results/prototypes/{name}/results.jsonl')
            assert dict(collections.Counter(r['status'] for r in records)) == expected, name
        assert any(r['id']=='SQL-ACTOR-002-FOREIGN-ACTOR' and r['status']=='FAIL' for r in rows('results/prototypes/sql_actor_binding/results.jsonl'))
        assert any(r['id']=='CURRENT-PRIVILEGED-TRUNCATE' and r['status']=='FAIL' for r in rows('results/prototypes/privileged_cleanup/results.jsonl'))
        print('PASS EVIDENCE-001: 10 separate final-run counts; both FAIL findings retained')
        register=load('results/run_register.json')
        assert register['commit']==COMMIT and len(register['runs'])==18 and len(register['final_run_ids'])==10
        assert len(load('results/open_items.json')['items'])==9
        print('PASS EVIDENCE-002: run registry (18; 10 final), nine open items')
        counts={'tables':185,'columns':1967,'routines':27,'views':10,'triggers':846,'table_constraints':999,'key_columns':2282,'indexes':1872,'integrity_objects':6358,'integrity_fields':1870}
        for name,n in counts.items(): assert len(load(f'analysis/live_objects/{name}.json'))==n,name
        tables=load('analysis/live_objects/tables.json'); assert sum(t['TABLE_TYPE']=='BASE TABLE' for t in tables)==175
        routines=load('analysis/live_objects/routines.json'); assert collections.Counter(r['ROUTINE_TYPE'] for r in routines)=={'PROCEDURE':23,'FUNCTION':4}
        assert collections.Counter(r['SECURITY_TYPE'] for r in routines)=={'DEFINER':26,'INVOKER':1}
        assert all(r['DEFINER']=='root@localhost' for name in ('routines','views','triggers') for r in load(f'analysis/live_objects/{name}.json'))
        inventory=list(csv.DictReader(io.StringIO(raw('inventory/inventory.csv').decode())))
        assert len(inventory)==223 and sum(int(r['bytes']) for r in inventory)==5188326
        print('PASS INVENTORY-001: actual exported JSON row counts, definers, project inventory')
    print('Evidence consistency only; no new MySQL, hardware or production acceptance.')

if __name__=='__main__':
    default=Path(__file__).parent/'BetreuungsSystem_Arena_Review_20261231.zip'
    check(Path(sys.argv[1]) if len(sys.argv)>1 else default, Path(sys.argv[2]) if len(sys.argv)>2 else None)
