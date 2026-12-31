"""Regression cases for REV-20261231. Synthetic data only."""
import contextlib
import hashlib
import io
import pathlib
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "scripts"))
import db_preflight as preflight
import legal_emergency_preview as preview
import import_legal_xml as xml
import import_official_pdfs as pdf
from pypdf import PdfWriter
from pypdf.generic import DictionaryObject, NameObject

class ReviewRegressions(unittest.TestCase):
    # REV-20261231-001: run both real CLI dispatch paths with synthetic mysql output.
    def run_preflight(self, command, stdout, rc=0):
        with patch.object(preflight, "preflight_session", return_value=0), \
             patch.object(preflight, "mysql", return_value=subprocess.CompletedProcess([], rc, stdout, "")), \
             patch.object(sys, "argv", ["db_preflight.py", "--database", "review_test"]+command), \
             contextlib.redirect_stderr(io.StringIO()) as err, contextlib.redirect_stdout(io.StringIO()):
            result = preflight.main()
            return result, err.getvalue()

    def test_empty_check(self):
        for output in ("", " \n\t "):
            self.assertEqual(self.run_preflight(["check"], output)[0], 2)
            self.assertIn("E016", self.run_preflight(["check"], output)[1])

    def test_empty_candidate(self):
        with tempfile.TemporaryDirectory() as directory:
            p = pathlib.Path(directory)/"candidate.json"
            p.write_text("{}")
            command = ["candidate", "users", "insert", str(p)]
            self.assertIn("E016", self.run_preflight(command, "")[1])
            self.assertEqual(self.run_preflight(command, "PASS\n")[0], 0)

    def test_check_result_and_native_error(self):
        self.assertEqual(self.run_preflight(["check"], "PASS\t175\t1870\t0\n")[0], 0)
        self.assertEqual(self.run_preflight(["check"], "FAIL\t1\n")[0], 2)
        self.assertEqual(self.run_preflight(["check"], "", 7)[0], 7)

    # REV-20261231-002: urgent needs must not disappear behind missing context.
    def test_urgent_missing_context(self):
        for additional in ({}, {"application_pending": False}, {"communication_gap": None}):
            result = preview.propose({"payment_missing": True, "basic_needs_at_risk": True, **additional})
            self.assertEqual(result["priority"], "urgent")
            self.assertTrue(result["tasks"])
            self.assertIsNone(result["draft"])
            self.assertFalse(result["automatic_submission"])

    def test_unknown_emergency_fact(self):
        result = preview.propose({"payment_missing": True, "basic_needs_at_risk": None})
        self.assertEqual(result["priority"], "high")
        self.assertTrue(result["tasks"])
        self.assertIsNone(result["draft"])

    def test_unknown_facts_are_not_an_all_clear(self):
        result = preview.propose({})
        self.assertTrue(result["assessment_incomplete"])
        self.assertTrue(result["tasks"])
        self.assertIsNone(result["draft"])

    def test_known_non_emergency(self):
        result = preview.propose({"payment_missing": False, "basic_needs_at_risk": False})
        self.assertEqual(result["priority"], "normal")

    # REV-20261231-004: expected hash must reject altered XML before parsing.
    def test_xml_hash_pin(self):
        raw = b"<dokumente/>"
        self.assertTrue(xml.verify_expected_sha256(raw, hashlib.sha256(raw).hexdigest()))
        with self.assertRaises(xml.ImportFailure):
            xml.verify_expected_sha256(raw, "0"*64)
        self.assertFalse(xml.verify_expected_sha256(raw, None))

    def test_xml_early_text_budget(self):
        raw = b'<dokumente doknr="A"><norm doknr="B"><metadaten><langue>Test</langue></metadaten><textdaten>example</textdaten></norm></dokumente>'
        with patch.object(xml, "MAX_EXTRACTED_TEXT", 5):
            with self.assertRaises(xml.ImportFailure) as exc:
                xml.read_document(raw, "gii")
            self.assertEqual(exc.exception.code, xml.CODE["data"])

    # REV-20261231-005: inspect actual synthetic PDF objects, including nested actions.
    def test_pdf_nested_action_and_attachment(self):
        for key in ("/JS", "/AF", "/RichMediaContent", "/EF"):
            nested = DictionaryObject({NameObject(key): NameObject("/Synthetic")})
            root = DictionaryObject({NameObject("/Nested"): nested})
            self.assertTrue(pdf.has_blocked_content(root))

    def test_pdf_clean_and_hash_mismatch(self):
        with tempfile.TemporaryDirectory() as directory:
            path = pathlib.Path(directory)/"fixture.pdf"
            writer = PdfWriter()
            writer.add_blank_page(width=100, height=100)
            writer.write(path)
            blob = path.read_bytes()
            entry = {"bytes": len(blob), "sha256": hashlib.sha256(blob).hexdigest(),
                     "page_count": 1, "field_count": 0, "widget_count": 0,
                     "render_mode": "acroform", "mappings": []}
            self.assertEqual(pdf.inspect_pdf(path, entry), [])
            with self.assertRaises(ValueError):
                pdf.inspect_pdf(path, {**entry, "sha256": "0"*64})

if __name__ == "__main__":
    unittest.main(verbosity=2)
