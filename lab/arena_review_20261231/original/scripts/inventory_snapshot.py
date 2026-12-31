#!/usr/bin/env python3
"""Create a SHA-256 inventory of a clean project checkout without .git/caches."""
from __future__ import annotations
import argparse
import csv
import hashlib
import json
from pathlib import Path


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument('--repo', type=Path, required=True)
    p.add_argument('--commit', required=True)
    p.add_argument('--out', type=Path, required=True)
    args = p.parse_args()
    repo = args.repo.resolve()
    args.out.mkdir(parents=True, exist_ok=True)
    rows = []
    for path in sorted(repo.rglob('*')):
        if not path.is_file():
            continue
        rel = path.relative_to(repo)
        if '.git' in rel.parts or '__pycache__' in rel.parts or '.pytest_cache' in rel.parts:
            continue
        data = path.read_bytes()
        rows.append({'path': rel.as_posix(), 'extension': path.suffix or '[ohne Endung]',
                     'bytes': len(data), 'sha256': hashlib.sha256(data).hexdigest()})
    with (args.out / 'inventory.csv').open('w', encoding='utf-8', newline='') as h:
        writer = csv.DictWriter(h, fieldnames=['path', 'extension', 'bytes', 'sha256'])
        writer.writeheader(); writer.writerows(rows)
    (args.out / 'file_list.txt').write_text(''.join(row['path'] + '\n' for row in rows), encoding='utf-8')
    summary = {'commit': args.commit, 'tracked_file_count': len(rows),
               'non_git_file_count': len(rows), 'total_bytes': sum(row['bytes'] for row in rows),
               'excluded': ['.git', '__pycache__', '.pytest_cache'],
               'note': 'Metadata inventory only; no file contents are included by this script.'}
    (args.out / 'inventory.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(json.dumps(summary, ensure_ascii=False), flush=True)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
