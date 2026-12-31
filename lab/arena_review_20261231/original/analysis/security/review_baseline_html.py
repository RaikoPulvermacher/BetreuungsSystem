#!/usr/bin/env python3
"""Reproduce the seven static baseline HTML review points; no browser/network test."""
from __future__ import annotations
import argparse
import json
from pathlib import Path

ENTRIES = [
    ("BASE-HTML-001", "external_ai_link", 259, "https://chatgpt.com/?q=",
     "CONFIRMED_EXTERNAL_DATA_FLOW_OPEN_PRIVACY_DECISION",
     "Lines 248/253/258 show disclosed user query -> prompt -> external URL; line 248 is a counter-evidence disclosure."),
    ("BASE-HTML-002", "object_url", 436, "URL.createObjectURL(blob)",
     "NO_CONFIRMED_VULNERABILITY_RENDERING_NOT_RUN",
     "Local blob download with revoke after 120 seconds; browser PDF test not run."),
    ("BASE-HTML-003", "object_url", 641, "<iframe title=\"PDF-Vorschau\"",
     "OPEN_RENDERING_REVIEW_NO_CONFIRMED_XSS",
     "Blob iframe and innerHTML modal; call sites 642/663 use locally generated PDFs; browser active-content test not run."),
    ("BASE-HTML-004", "script_tag", 14, "<script>",
     "CONFIRMED_STATIC_HARDENING_ARCHITECTURE_POINT",
     "Inline application script; inline presence alone is not an XSS finding."),
    ("BASE-HTML-005", "insecure_http_url", 715, "http://scripts.sil.org/OFL",
     "CONFIRMED_PLAINTEXT_LICENSE_URL_LOW_RISK",
     "License URL only; license text is embedded and no application data flow was found."),
    ("BASE-HTML-006", "csp_meta", 1, "script-src 'unsafe-inline'",
     "CONFIRMED_STATIC_CSP_HARDENING_GAP",
     "CSP also has default-src none/connect-src none/base-uri none/form-action none; no XSS confirmed."),
    ("BASE-HTML-007", "password_input", 445, "type=\"password\"",
     "POSITIVE_CONTROLS_CRYPTO_REVIEW_OPEN",
     "Lines 448-452 use PBKDF2-SHA-256 600000, random salt/IV and AES-GCM-256; no production crypto acceptance."),
]


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--html", type=Path, required=True)
    p.add_argument("--out", type=Path, required=True)
    args = p.parse_args()
    lines = args.html.read_text(encoding="utf-8").splitlines()
    results = []
    for identifier, kind, line, needle, status, note in ENTRIES:
        actual = lines[line - 1] if 0 < line <= len(lines) else ""
        verified = needle in actual
        if identifier == "BASE-HTML-007":
            crypto_text = "\n".join(lines[447:452])
            verified = verified and all(x in crypto_text for x in ("600000", "AES-GCM", "getRandomValues"))
        results.append({"id": identifier, "type": kind, "source": f"{args.html.name}:{line}",
                        "static_evidence_verified": verified, "status": status, "note": note,
                        "browser_or_runtime_test": "NOT_RUN"})
    output = {"method": "static source review only", "html": str(args.html),
              "candidate_count": len(results), "results": results,
              "limitations": "No browser, renderer, external network, crypto certification or production security test."}
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"candidates": len(results), "evidence_verified": sum(x["static_evidence_verified"] for x in results),
                      "runtime_tests": "NOT_RUN"}, ensure_ascii=False))
    return 0 if all(x["static_evidence_verified"] for x in results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
