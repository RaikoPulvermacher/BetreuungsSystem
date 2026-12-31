#!/usr/bin/env python3
"""Bounded package hygiene scan; no network and no privileged DB operations.

The scan reports paths and pattern names only. It never writes matched credential
values to the log. Generated runtime-password expressions are listed separately
for review instead of being silently treated as secrets.
"""
from __future__ import annotations
import json, os, re, stat, sys
from pathlib import Path

ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
OUT = ROOT / 'logs' / 'package_security_scan.log'
SUMMARY = ROOT / 'analysis' / 'integrity' / 'package_scan.json'
OUTPUT_PATHS = {OUT.resolve(), SUMMARY.resolve()}
KEY_PATTERNS = {
    'private_key_block': re.compile(rb'-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----'),
    'aws_access_key_id': re.compile(rb'\b(?:AKIA|ASIA)[A-Z0-9]{16}\b'),
    'github_token': re.compile(rb'\b(?:ghp|github_pat)_[A-Za-z0-9_]{20,}\b'),
    'slack_token': re.compile(rb'\bxox[baprs]-[A-Za-z0-9-]{10,}\b'),
}
GENERIC_PASSWORD = re.compile(rb'(?i)(?:password|passwd|pwd)\s*[:=]\s*["\']?[A-Za-z0-9!@#$%^&*_.+\-]{12,}')
GENERATED_RUNTIME_PASSWORD = re.compile(rb'\bsecrets\.(?:token_urlsafe|token_hex|token_bytes)\s*\(')
SUFFIXES = {'.pem', '.key', '.p12', '.pfx', '.env', '.credentials', '.netrc'}
SENSITIVE_NAMES = ('id_rsa', 'id_ed25519', 'credentials', 'secret', 'token')
SKIP_DIRS = {'.git', '__pycache__', '.cache', 'node_modules', '.venv'}
BINARY_SUFFIXES = {'.zip', '.jpg', '.jpeg', '.png', '.gif', '.pdf', '.woff', '.woff2', '.mp3', '.mp4'}
findings = []
reviewed_generated = []
scanned = skipped_binary = files = bytes_total = 0

for base, dirs, names in os.walk(ROOT):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
    for name in sorted(names):
        p = Path(base) / name
        try:
            if p.resolve() in OUTPUT_PATHS:
                continue
            st = p.lstat()
            if stat.S_ISLNK(st.st_mode):
                findings.append({'type': 'SYMLINK', 'path': str(p.relative_to(ROOT))})
                continue
            if not p.is_file():
                continue
            files += 1
            bytes_total += st.st_size
            rel = p.relative_to(ROOT)
            if p.suffix.lower() in SUFFIXES or any(x in name.lower() for x in SENSITIVE_NAMES):
                findings.append({'type': 'SENSITIVE_FILENAME', 'path': str(rel)})
            if p.suffix.lower() in BINARY_SUFFIXES:
                skipped_binary += 1
                continue
            data = p.read_bytes()
            if b'\x00' in data:
                skipped_binary += 1
                continue
            scanned += 1
            for label, pattern in KEY_PATTERNS.items():
                for m in pattern.finditer(data):
                    findings.append({'type': label, 'path': str(rel), 'offset': m.start()})
            for m in GENERIC_PASSWORD.finditer(data):
                line_start = data.rfind(b'\n', 0, m.start()) + 1
                line_end = data.find(b'\n', m.start())
                if line_end < 0:
                    line_end = len(data)
                line = data[line_start:line_end]
                item = {'type': 'GENERATED_RUNTIME_PASSWORD_EXPRESSION', 'path': str(rel),
                        'line': data.count(b'\n', 0, m.start()) + 1}
                if GENERATED_RUNTIME_PASSWORD.search(line):
                    reviewed_generated.append(item)
                else:
                    findings.append({'type': 'generic_password_assignment', 'path': str(rel),
                                     'offset': m.start()})
        except OSError as e:
            findings.append({'type': 'SCAN_ERROR', 'path': str(p), 'error': type(e).__name__})

summary = {
    'root': str(ROOT), 'files': files, 'bytes': bytes_total,
    'text_files_scanned': scanned, 'binary_or_excluded_files_skipped': skipped_binary,
    'status': 'REVIEW_REQUIRED' if findings else 'PASS_NO_UNREVIEWED_SECRET_PATTERNS',
    'findings': findings, 'reviewed_generated_runtime_expressions': reviewed_generated,
    'limitation': 'Bounded filename/content pattern scan only; not a complete forensic or secrets audit. Binary/archive contents and external services are not covered. No external services contacted.',
}
SUMMARY.parent.mkdir(parents=True, exist_ok=True)
SUMMARY.write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
lines = [
    'package security scan', f'root={ROOT}', f'files={files}', f'bytes={bytes_total}',
    f'text_files_scanned={scanned}', f'binary_or_excluded_files_skipped={skipped_binary}',
    f'status={summary["status"]}', f'findings={len(findings)}',
    f'reviewed_generated_runtime_expressions={len(reviewed_generated)}',
]
for f in findings:
    lines.append('FINDING ' + json.dumps(f, ensure_ascii=False))
for f in reviewed_generated:
    lines.append('REVIEWED_GENERATED_EXPRESSION ' + json.dumps(f, ensure_ascii=False))
lines.append(summary['limitation'])
OUT.write_text('\n'.join(lines) + '\n', encoding='utf-8')
print('\n'.join(lines))
# The reviewer must inspect any FINDING; generated runtime expressions are listed above.
