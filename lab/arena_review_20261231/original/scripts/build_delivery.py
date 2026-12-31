#!/usr/bin/env python3
"""Build and verify the review ZIP without network or database access.

The manifest describes the payload before the manifest/hash-list files are added.
SHA256SUMS.txt then covers every package file except itself, including the
manifest. The ZIP hash and build log are deliberately external to the package,
so they do not create a self-referential hash.
"""
from __future__ import annotations
import hashlib
import json
import stat
import sys
import zipfile
from datetime import datetime, timezone
from pathlib import Path, PurePosixPath

ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
MANIFEST = ROOT / 'analysis' / 'integrity' / 'delivery_manifest.json'
HASHES = ROOT / 'SHA256SUMS.txt'
ZIP = ROOT.parent / f'{ROOT.name}.zip'
ZIP_HASH = ROOT.parent / f'{ROOT.name}.zip.sha256'
BUILD_LOG = ROOT.parent / f'{ROOT.name}.build.log'
SKIP_DIRS = {'.git', '__pycache__', '.pytest_cache', '.cache', '.venv', 'node_modules'}
SENSITIVE_SUFFIXES = {'.pem', '.key', '.p12', '.pfx', '.env', '.credentials', '.netrc'}


def digest(path: Path) -> str:
    h = hashlib.sha256()
    with path.open('rb') as hdl:
        for block in iter(lambda: hdl.read(1024 * 1024), b''):
            h.update(block)
    return h.hexdigest()


def relative_files() -> list[Path]:
    result = []
    for base, dirs, names in __import__('os').walk(ROOT):
        dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS)
        for name in sorted(names):
            p = Path(base) / name
            if p in (MANIFEST, HASHES):
                continue
            if p.is_symlink():
                raise RuntimeError(f'symlink is not allowed: {p}')
            if not p.is_file():
                continue
            rel = p.relative_to(ROOT)
            if '__pycache__' in rel.parts or p.suffix == '.pyc' or p.suffix.lower() == '.zip':
                raise RuntimeError(f'excluded/generated file is present: {rel}')
            if p.suffix.lower() in SENSITIVE_SUFFIXES:
                raise RuntimeError(f'sensitive filename is present: {rel}')
            result.append(p)
    return sorted(result, key=lambda p: p.relative_to(ROOT).as_posix())


def main() -> int:
    if not ROOT.is_dir():
        raise RuntimeError(f'package root does not exist: {ROOT}')
    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    # Do not let stale output files become payload on a rebuild.
    MANIFEST.unlink(missing_ok=True)
    HASHES.unlink(missing_ok=True)
    payload = relative_files()
    payload_rows = [
        {'path': p.relative_to(ROOT).as_posix(), 'bytes': p.stat().st_size, 'sha256': digest(p)}
        for p in payload
    ]
    manifest = {
        'commit': 'f2c705133ec91236bcebfe9b233b92056f4669e1',
        'review_date': '2026-12-31',
        'created_utc': datetime.now(timezone.utc).isoformat(),
        'zip_root': ROOT.name,
        'payload_file_count': len(payload_rows),
        'payload_bytes': sum(row['bytes'] for row in payload_rows),
        'manifest_note': 'Manifest and SHA256SUMS.txt are additional package files; the ZIP hash is external.',
        'files': payload_rows,
    }
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')

    # Include the manifest in the hash list, but never hash the hash list itself.
    all_files = relative_files() + [MANIFEST]
    all_files = sorted(all_files, key=lambda p: p.relative_to(ROOT).as_posix())
    hash_rows = [(digest(p), p.relative_to(ROOT).as_posix()) for p in all_files]
    HASHES.write_text(''.join(f'{sha}  {rel}\n' for sha, rel in hash_rows), encoding='utf-8')

    # Include SHA256SUMS.txt itself in the ZIP, but not in its own hash list.
    zip_files = all_files + [HASHES]
    zip_files = sorted(zip_files, key=lambda p: p.relative_to(ROOT).as_posix())
    expected = {f'{ROOT.name}/{p.relative_to(ROOT).as_posix()}': p for p in zip_files}
    with zipfile.ZipFile(ZIP, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for p in zip_files:
            zf.write(p, f'{ROOT.name}/{p.relative_to(ROOT).as_posix()}')

    # Verify archive structure and every payload hash against SHA256SUMS.txt.
    hash_by_rel = {rel: sha for sha, rel in hash_rows}
    with zipfile.ZipFile(ZIP, 'r') as zf:
        infos = zf.infolist()
        names = [info.filename for info in infos]
        if len(names) != len(set(names)) or set(names) != set(expected):
            raise RuntimeError('ZIP entry set mismatch')
        if zf.testzip() is not None:
            raise RuntimeError('ZIP CRC verification failed')
        for info in infos:
            path = PurePosixPath(info.filename)
            if path.is_absolute() or '..' in path.parts or '\\' in info.filename:
                raise RuntimeError(f'unsafe ZIP path: {info.filename}')
            if stat.S_ISLNK((info.external_attr >> 16) & 0xFFFF):
                raise RuntimeError(f'symlink in ZIP: {info.filename}')
            rel = info.filename[len(ROOT.name) + 1:]
            if rel in hash_by_rel and hashlib.sha256(zf.read(info)).hexdigest() != hash_by_rel[rel]:
                raise RuntimeError(f'ZIP content hash mismatch: {rel}')
    zip_sha = digest(ZIP)
    ZIP_HASH.write_text(f'{zip_sha}  {ZIP.name}\n', encoding='utf-8')
    summary = {
        'root': str(ROOT), 'zip': str(ZIP), 'zip_sha256': zip_sha,
        'zip_entries': len(zip_files), 'payload_files': len(payload_rows),
        'hash_list_entries': len(hash_rows), 'zip_bytes': ZIP.stat().st_size,
        'verification': 'PASS: entry set, CRC, safe paths, no symlinks, payload hashes',
    }
    BUILD_LOG.write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
