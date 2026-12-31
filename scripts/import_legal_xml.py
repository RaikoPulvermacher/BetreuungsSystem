#!/usr/bin/env python3
"""Bounded legal XML reader and test-only MySQL importer. No personal data or legal decisions."""
from __future__ import annotations

import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import urllib.parse
import urllib.request
import uuid
import zipfile
import xml.etree.ElementTree as ET
from xml.parsers import expat
from datetime import datetime, timezone

from db_preflight import mysql, literal, preflight_session

MAX_XML = 8 * 1024 * 1024
MAX_DEPTH = 100
MAX_ELEMENTS = 150_000
MAX_NODES = 15_000
MAX_EXTRACTED_TEXT = 32 * 1024 * 1024  # REV-20261231-004
AKN = "http://docs.oasis-open.org/legaldocml/ns/akn/3.0"
AKN_DE = "http://rechtsinformationen.bund.de/schema/norm/0.1"
SOURCES = {
    "gii": ("www.gesetze-im-internet.de", "gii_xml"),
    "neuris_norm": ("testphase.rechtsinformationen.bund.de", "legaldocml_de"),
    "neuris_case": ("testphase.rechtsinformationen.bund.de", "legaldocml"),
}
DTD = {"https://www.gesetze-im-internet.de/dtd/1.01/gii-norm.dtd",
       "http://www.gesetze-im-internet.de/dtd/1.01/gii-norm.dtd"}
CODE = {
    "source": "BS-M025-T162-V002-E012",
    "url": "BS-M025-T163-V003-E008",
    "download": "BS-M025-T163-V003-E014",
    "xml": "BS-M025-T163-V009-E008",
    "size": "BS-M025-T163-V009-E006",
    "id": "BS-M025-T162-V003-E008",
    "duplicate": "BS-M025-T164-V003-E010",
    "node": "BS-M025-T164-V003-E008",
    "title": "BS-M025-T163-V006-E006",
    "version": "BS-M025-T163-V005-E006",
    "data": "BS-M025-T164-V009-E006",
    "law": "BS-M025-T162-V005-E009",
    "history": "BS-M025-T162-V005-E012",
    "sql": "BS-M025-T170-V000-E016",
    "log": "BS-M025-T170-V008-E016",
}


class ImportFailure(Exception):
    def __init__(self, code, message):
        super().__init__(message)
        self.code = CODE.get(code, code)
        self.codes = [self.code]


def fail(code, message):
    raise ImportFailure(code, message)


def digest(value):
    return hashlib.sha256(value if isinstance(value, bytes) else value.encode("utf-8")).hexdigest()


# REV-20261231-004: optional trusted pin of exact unwrapped XML bytes.
def verify_expected_sha256(raw, expected):
    if expected is None:
        return False
    if not re.fullmatch(r"[a-fA-F0-9]{64}", expected) or digest(raw) != expected.lower():
        fail("xml", "XML SHA-256 does not match the supplied trusted pin")
    return True


def checked_url(source, url):
    if source not in SOURCES:
        fail("source", "Unknown XML source")
    try:
        p = urllib.parse.urlsplit(url)
        valid = (p.scheme == "https" and p.netloc == SOURCES[source][0]
                 and not p.query and not p.fragment)
    except ValueError:
        valid = False
    if not valid or len(url) > 1000:
        fail("url", "Only the configured HTTPS host without query, credentials or fragment is allowed")
    if source == "gii" and not re.fullmatch(r"/[A-Za-z0-9_.-]+/xml\.zip", p.path):
        fail("url", "Expected an official law XML ZIP URL")
    if source == "neuris_norm" and not (p.path.startswith("/v1/legislation/") and p.path.endswith(".xml")):
        fail("url", "Expected a NeuRIS legislation XML endpoint")
    if source == "neuris_case" and not re.fullmatch(r"/v1/rechtsprechung/([A-Za-z0-9_-]+)(?:/\1)?\.xml", p.path):
        fail("url", "Expected a NeuRIS case-law XML endpoint")
    return url


def download(source, url):
    class SameSourceRedirect(urllib.request.HTTPRedirectHandler):
        def redirect_request(self, req, fp, code, msg, headers, newurl):
            checked_url(source, newurl)
            return super().redirect_request(req, fp, code, msg, headers, newurl)
    try:
        with urllib.request.build_opener(SameSourceRedirect()).open(
                urllib.request.Request(url, headers={"User-Agent": "BetreuungsSystem/0.1 legal importer"}), timeout=20) as response:
            checked_url(source, response.geturl())
            result = response.read(MAX_XML + 1)
    except OSError as exc:
        fail("download", "Official source unavailable: " + type(exc).__name__ + ": " + str(exc)[:300])
    return result


def unwrap(blob):
    if not blob or len(blob) > MAX_XML:
        fail("size", "Empty input or input exceeds 8 MiB")
    if not blob.startswith(b"PK"):
        return blob
    try:
        with zipfile.ZipFile(io.BytesIO(blob)) as archive:
            members = [x for x in archive.infolist() if not x.is_dir()]
            xml = [x for x in members if x.filename.lower().endswith(".xml")]
            if len(members) > 100 or len(xml) != 1 or xml[0].file_size > MAX_XML:
                fail("xml", "Expected one bounded XML document per ZIP; attachments not imported")
            with archive.open(xml[0]) as stream:
                raw = stream.read(MAX_XML + 1)
            if len(raw) > MAX_XML:
                fail("size", "Expanded XML exceeds 8 MiB")
            return raw
    except (OSError, RuntimeError, zipfile.BadZipFile, NotImplementedError) as exc:
        fail("xml", "Unreadable ZIP: " + type(exc).__name__)


def parse_xml(raw, source):
    # Expat rejects entities and all external references; the known GiI external DTD
    # declaration is accepted but never loaded. No XInclude, network or filesystem resolution.
    parser = expat.ParserCreate()
    depth = count = 0

    def start(name, attrs):
        nonlocal depth, count
        depth += 1
        count += 1
        if depth > MAX_DEPTH or count > MAX_ELEMENTS:
            fail("size", "XML nesting or element count exceeds limit")

    def end(name):
        nonlocal depth
        depth -= 1

    def doctype(name, system, public, internal):
        if source != "gii" or name != "dokumente" or system not in DTD or public or internal:
            fail("xml", "Unapproved DTD or internal subset rejected")

    def forbidden(*args):
        fail("xml", "XML entities or external references rejected")

    parser.StartElementHandler = start
    parser.EndElementHandler = end
    parser.StartDoctypeDeclHandler = doctype
    parser.EntityDeclHandler = forbidden
    parser.ExternalEntityRefHandler = forbidden
    parser.SetParamEntityParsing(expat.XML_PARAM_ENTITY_PARSING_NEVER)
    try:
        parser.Parse(raw, True)
        root = ET.fromstring(raw)
    except (expat.ExpatError, ET.ParseError) as exc:
        fail("xml", "Malformed XML: " + str(exc)[:200])
    return root


def name(element):
    return element.tag.rsplit("}", 1)[-1]


def text(element):
    if element is None:
        return ""
    return " ".join(" ".join(element.itertext()).split())


def bounded(value, n, error, required=False):
    if (required and not value) or (value is not None and len(value) > n):
        fail(error, "Required identifier or value missing, or field length exceeded")
    return value


def child(element, local):
    return next((el for el in element if name(el) == local), None)


def first(element, local):
    return next((el for el in element.iter() if name(el) == local), None)


def read_document(raw, source):
    root = parse_xml(raw, source)
    nodes = []
    seen = set()
    extracted_bytes = 0

    def node(source_id, parent, kind, label, heading, body):
        bounded(source_id, 255, "node", True)
        if source_id in seen:
            fail("duplicate", "Duplicate XML node identity")
        if len(nodes) >= MAX_NODES:
            fail("size", "Too many legal nodes")
        # REV-20261231-004: reject before retaining repeated nested text.
        nonlocal extracted_bytes
        extracted_bytes += len(body.encode("utf-8"))
        if extracted_bytes > MAX_EXTRACTED_TEXT:
            fail("data", "Extracted text exceeds 32 MiB")
        seen.add(source_id)
        nodes.append({
            "source_node_id": source_id, "parent_node_id": parent,
            "ordinal_no": len(nodes) + 1, "node_kind": kind,
            "citation_label": bounded(label or None, 255, "node"),
            "heading": bounded(heading or None, 1000, "title"),
            "text_content": body,
        })

    if source == "gii":
        if root.tag != "dokumente":
            fail("xml", "Expected GiI dokumente root")
        ext = bounded(root.get("doknr"), 255, "id", True)
        version = root.get("builddate")
        kind = "legislation"
        title = None
        for norm in root.findall("norm"):
            meta = norm.find("metadaten")
            if meta is None:
                fail("xml", "GiI norm has no metadaten")
            title = title or text(meta.find("langue")) or text(meta.find("kurzue"))
            label = text(meta.find("enbez"))
            heading = text(meta.find("titel")) or text(meta.find("gliederungseinheit/gliederungstitel"))
            node(norm.get("doknr"), None, "norm", label, heading, text(norm.find("textdaten")))
        if not title:
            # Abbreviation is still sourced from the XML; never invent a legal title.
            title = text(first(root, "jurabk"))
    else:
        namespace = AKN_DE if source == "neuris_norm" else AKN
        if root.tag != "{" + namespace + "}akomaNtoso":
            fail("xml", "Expected the source-specific LegalDocML akomaNtoso namespace")
        doc = next((el for el in root if name(el) in ("act", "judgment", "doc", "bill")), None)
        if doc is None or sum(name(el) in ("act", "judgment", "doc", "bill") for el in root) != 1:
            fail("xml", "Expected one LegalDocML work; multi-document packages are not yet imported")
        kind = "judgment" if name(doc) == "judgment" else "legislation"
        if (source == "neuris_case") != (kind == "judgment"):
            fail("xml", "Unmatched document kind and source")
        meta = child(doc, "meta")
        if meta is None:
            fail("xml", "LegalDocML meta missing")
        work, expression = first(meta, "FRBRWork"), first(meta, "FRBRExpression")
        if work is None or expression is None:
            fail("id", "LegalDocML FRBR work/expression missing")
        work_id = child(work, "FRBRthis")
        expression_id = child(expression, "FRBRthis")
        ext = work_id.get("value") if work_id is not None else None
        version = expression_id.get("value") if expression_id is not None else None
        title = text(first(doc, "docTitle")) or text(first(doc, "shortTitle"))
        if not title:
            alias = child(work, "FRBRalias")
            title = alias.get("value") if alias is not None else ext
        structural = {"book", "part", "chapter", "title", "section", "subsection", "article",
                      "paragraph", "subparagraph", "point", "subpoint", "clause", "subclause",
                      "alinea", "list", "item", "hcontainer", "level", "attachment",
                      "decision", "motivation", "arguments", "background", "remedies", "conclusions"}
        def walk(el, parent=None):
            if name(el) == "meta":
                return
            eid = el.get("eId")
            if name(el) in structural and eid:
                node(eid, parent, name(el), text(child(el, "num")), text(child(el, "heading")), text(el))
                parent = eid
            for sub in el:
                walk(sub, parent)
        walk(doc)
    bounded(ext, 255, "id", True)
    bounded(version, 255, "version")
    bounded(title, 1000, "title", True)
    if not nodes:
        fail("node", "No identifiable legal nodes found")
    return {"external_id": ext, "source_version": version, "document_kind": kind, "title": title, "nodes": nodes}


def sql_string(value):
    if value is None:
        return "NULL"
    return literal(str(value))


def insert(table, record):
    def value(v):
        if isinstance(v, bytes):
            return "UNHEX('" + v.hex() + "')"
        if isinstance(v, int):
            return str(v)
        return sql_string(v)
    return "INSERT INTO " + table + "(" + ",".join(record) + ") VALUES (" + ",".join(map(value, record.values())) + ");"


def mysql_checked(database, sql):
    result = mysql(database, sql)
    if result.returncode:
        # Keep actual native error number/message. The input is public legal XML only.
        native = result.stderr.strip()[:900]
        found = re.findall(r"BS-M\d{3}-T\d{3}-V\d{3}-E\d{3}", native)
        if found:
            exc = ImportFailure(found[0], native)
            exc.codes = list(dict.fromkeys(found))
            raise exc
        # The mysql wrapper adds one SET line; map native error line to the actual INSERT.
        # Without reliable context use E016 instead of guessing a field.
        err = re.search(r"ERROR (\d+).*? at line (\d+)", native)
        if err:
            ix = int(err.group(2)) - 2
            lines = sql.splitlines()
            table = re.match(r"INSERT INTO (legal_[a-z_]+)\(", lines[ix]) if 0 <= ix < len(lines) else None
            if table:
                col = re.search(r"[Cc]olumn ['`\"]([a-z_]+)['`\"]", native)
                constraint = re.search(r"(?:CONSTRAINT [`']|constraint ['`]|for key ['`])([a-zA-Z0-9_.]+)", native)
                cname = constraint.group(1).split(".")[-1] if constraint else None
                mapped = mysql(database, "CALL db_resolve_error(" + ",".join([
                    literal(table.group(1)), sql_string(col.group(1) if col else None),
                    sql_string(cname), err.group(1)]) + ");")
                codes = re.findall(r"BS-M\d{3}-T\d{3}-V\d{3}-E\d{3}", mapped.stdout)
                if codes:
                    exc = ImportFailure(codes[0], native)
                    exc.codes = list(dict.fromkeys(codes))
                    raise exc
        fail("sql", native or "MySQL returned a failure")
    return result.stdout.strip()


def record_event(database, event, source):
    # MySQL's schema or connectivity may be broken. JSONL remains the independent fallback.
    # Do not log paths, XML contents, case data or credentials.
    source = source if source in SOURCES else None
    row = {
        "event_id": digest(uuid.uuid4().hex),
        "source_code": source,
        "severity": event["severity"],
        "error_code": event.get("code"),
        "document_id": event.get("document_id"),
        "source_sha256": bytes.fromhex(event["sha256"]) if event.get("sha256") else None,
        "detail": event["detail"][:1000],
    }
    mysql_checked(database, insert("legal_import_events", row))


def apply_document(database, source, url, method, raw, document, law_code):
    if not database or not re.fullmatch(r"[A-Za-z0-9_]+_test", database):
        fail("source", "Only an isolated *_test MySQL database is permitted in phase 2B")
    if preflight_session(database):
        fail("BS-M024-T000-V000-E001", "MySQL session preflight failed")
    mysql_checked(database, "CALL db_assert_integrity(TRUE); CALL legal_assert_integrity();")
    if mysql_checked(database, "SELECT import_enabled FROM legal_sources WHERE source_code=" + literal(source)) != "1":
        fail("source", "Source not enabled (NeuRIS remains preview-only pending reuse and format review)")
    if law_code and mysql_checked(database, "SELECT COUNT(*) FROM legal_basis_catalog WHERE law_code=" + literal(law_code)) != "1":
        fail("law", "Unknown existing law_code")
    if law_code and source == "gii":
        catalog_url = mysql_checked(database, "SELECT official_reference_url FROM legal_basis_catalog WHERE law_code=" + literal(law_code))
        if not catalog_url or url != catalog_url.rstrip("/") + "/xml.zip":
            fail("history", "GiI URL does not match the existing law_code catalog reference")
    docid = digest(source + "\0" + document["external_id"])
    sha = digest(raw)
    versionid = digest(docid + "\0" + sha)
    old = mysql_checked(database, "SELECT COALESCE(law_code,'') FROM legal_documents WHERE document_id=" + literal(docid))
    exists = mysql_checked(database, "SELECT COUNT(*) FROM legal_documents WHERE document_id=" + literal(docid)) == "1"
    if exists and old != (law_code or ""):
        fail("history", "Law association differs from immutable document identity; review required")
    if mysql_checked(database, "SELECT COUNT(*) FROM legal_version_seals WHERE version_id=" + literal(versionid)) == "1":
        return docid, sha, "identical XML version already sealed; no change"
    # All rows are written in one transaction. A failure closes the CLI connection and rolls it back.
    stmts = ["SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;", "START TRANSACTION;"]
    if not exists:
        stmts.append(insert("legal_documents", {
            "document_id": docid, "source_code": source, "external_id": document["external_id"],
            "document_kind": document["document_kind"], "law_code": law_code,
        }))
    stmts.append(insert("legal_document_versions", {
        "version_id": versionid, "document_id": docid, "source_url": url,
        "source_sha256": bytes.fromhex(sha), "source_version": document["source_version"],
        "title": document["title"], "retrieval_method": method, "original_xml": raw,
    }))
    for n in document["nodes"]:
        parent = n["parent_node_id"]
        stmts.append(insert("legal_nodes", {
            "version_id": versionid, "node_key": digest(docid + "\0" + n["source_node_id"]),
            "source_node_id": n["source_node_id"],
            "parent_node_key": digest(docid + "\0" + parent) if parent else None,
            "ordinal_no": n["ordinal_no"], "node_kind": n["node_kind"],
            "citation_label": n["citation_label"], "heading": n["heading"], "text_content": n["text_content"],
        }))
    stmts.append(insert("legal_version_seals", {"version_id": versionid, "node_count": len(document["nodes"])}))
    stmts.extend(["CALL legal_assert_integrity();", "CALL db_assert_integrity(TRUE);", "COMMIT;"])
    mysql_checked(database, "\n".join(stmts))
    return docid, sha, "new XML version sealed"


def log_event(path, event):
    try:
        with path.open("a", encoding="utf-8") as handle:
            handle.write(json.dumps(event, ensure_ascii=False) + "\n")
    except OSError as exc:
        print(CODE["log"] + " log write failed: " + type(exc).__name__, file=sys.stderr)
        return False
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", choices=sorted(SOURCES), required=True)
    parser.add_argument("--source-url", required=True)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--file", type=Path)
    source.add_argument("--download", action="store_true")
    parser.add_argument("--law-code")
    parser.add_argument("--expected-xml-sha256", help="Trusted SHA-256 of exact unwrapped XML; mismatch rejects import")
    parser.add_argument("--apply", action="store_true", help="explicit write to isolated *_test DB; default is parse-only")
    parser.add_argument("--database", default=os.environ.get("MYSQL_DATABASE"))
    parser.add_argument("--log", type=Path, default=Path("legal-import-events.jsonl"))
    args = parser.parse_args()
    event = {"time": datetime.now(timezone.utc).isoformat(), "severity": "INFO", "source_code": args.source}
    rc = 0
    try:
        url = checked_url(args.source, args.source_url)
        event["source_url"] = url
        event["law_code"] = args.law_code
        if args.law_code and not re.fullmatch(r"[a-z0-9_-]{1,60}", args.law_code):
            fail("law", "Invalid law_code")
        if args.file:
            with args.file.open("rb") as f:
                blob = f.read(MAX_XML + 1)
        else:
            blob = download(args.source, url)
        raw = unwrap(blob)
        event["sha256"] = digest(raw)
        event["trusted_pin_verified"] = verify_expected_sha256(raw, args.expected_xml_sha256)
        doc = read_document(raw, args.source)
        event["document_id"] = digest(args.source + "\0" + doc["external_id"])
        event["nodes"] = len(doc["nodes"])
        event["external_id"] = doc["external_id"]
        event["source_version"] = doc["source_version"]
        if args.apply:
            _, _, event["detail"] = apply_document(args.database, args.source, url,
                                                    "local_file" if args.file else "download",
                                                    raw, doc, args.law_code)
        else:
            event["detail"] = "XML parsed; no database write; source authenticity and legal applicability not certified"
    except (ImportFailure, OSError, subprocess.SubprocessError) as exc:
        event.update(severity="ERROR", code=getattr(exc, "code", CODE["sql"]), codes=getattr(exc, "codes", [CODE["sql"]]), detail=str(exc)[:900])
        rc = 2
    if args.apply and args.database and re.fullmatch(r"[A-Za-z0-9_]+_test", args.database):
        try:
            for code in event.get("codes", [event.get("code")]):
                record_event(args.database, dict(event, code=code), args.source)
        except (ImportFailure, OSError, subprocess.SubprocessError) as exc:
            separate = dict(time=event["time"], severity="ERROR", code=getattr(exc, "code", CODE["log"]),
                            source_code=args.source, detail="database event log unavailable: " + str(exc)[:800])
            log_event(args.log, separate)
            print(json.dumps(separate, ensure_ascii=False), file=sys.stderr)
            rc = 2
    if not log_event(args.log, event):
        rc = 2
    print(json.dumps(event, ensure_ascii=False), file=sys.stderr if rc else sys.stdout)
    return rc


if __name__ == "__main__":
    sys.exit(main())
