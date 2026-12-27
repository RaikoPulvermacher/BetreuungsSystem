#!/usr/bin/env python3
"""Parser and emergency preview tests. Synthetic XML is a unit-test fixture only."""
import io
import json
from pathlib import Path
import sys
import unittest
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from import_legal_xml import read_document, unwrap, checked_url, ImportFailure, digest, CODE
from legal_emergency_preview import propose

# Intentionally not actual legislation. No fixture is seeded by migration 025.
GII_FIXTURE = b'''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE dokumente SYSTEM "http://www.gesetze-im-internet.de/dtd/1.01/gii-norm.dtd">
<dokumente doknr="TEST-ONLY" builddate="20261227000000">
 <norm doknr="TEST-HEADER"><metadaten><jurabk>TEST</jurabk><langue>Test only - not legislation</langue></metadaten></norm>
 <norm doknr="TEST-42"><metadaten><jurabk>TEST</jurabk><enbez>&#167; 42</enbez><titel>Test node</titel></metadaten>
 <textdaten><text format="XML"><Content><P>Fixture only.</P></Content></text></textdaten></norm>
</dokumente>'''
AKN_FIXTURE = b'''<akomaNtoso xmlns="http://rechtsinformationen.bund.de/schema/norm/0.1">
<act><meta><identification><FRBRWork><FRBRthis value="/test/work"/></FRBRWork>
<FRBRExpression><FRBRthis value="/test/version"/></FRBRExpression></identification></meta>
<body><article eId="a1"><num>Test article</num><heading>Not a legal text</heading>
<paragraph eId="a1-p1"><num>1</num><content><p>Fixture only.</p></content></paragraph>
</article></body></act></akomaNtoso>'''
JUDGMENT_FIXTURE = AKN_FIXTURE.replace(b"http://rechtsinformationen.bund.de/schema/norm/0.1", b"http://docs.oasis-open.org/legaldocml/ns/akn/3.0").replace(b"<act>",b"<judgment>").replace(b"</act>",b"</judgment>")


class ParserTests(unittest.TestCase):
    def assert_code(self, code, fn, *args):
        with self.assertRaises(ImportFailure) as cm:
            fn(*args)
        self.assertEqual(cm.exception.code, CODE.get(code, code))
        print("EXPECTED_NEGATIVE", cm.exception.code, str(cm.exception))

    def test_gii(self):
        doc = read_document(GII_FIXTURE, "gii")
        self.assertEqual(doc["external_id"], "TEST-ONLY")
        self.assertEqual(doc["nodes"][1]["citation_label"], "§ 42")
        self.assertEqual(doc["nodes"][1]["text_content"], "Fixture only.")
        self.assertEqual(len(doc["nodes"]), 2)

    def test_legaldocml(self):
        doc = read_document(AKN_FIXTURE, "neuris_norm")
        self.assertEqual(doc["source_version"], "/test/version")
        self.assertEqual(doc["nodes"][1]["parent_node_id"], "a1")
        self.assertEqual(read_document(JUDGMENT_FIXTURE, "neuris_case")["document_kind"], "judgment")
        self.assertEqual(checked_url("neuris_case","https://testphase.rechtsinformationen.bund.de/v1/rechtsprechung/KORE313282026/KORE313282026.xml").rsplit("/",1)[1],"KORE313282026.xml")
        self.assert_code("url", checked_url, "neuris_case", "https://testphase.rechtsinformationen.bund.de/v1/rechtsprechung/DOC/OTHER.xml")
        self.assert_code("xml", read_document, JUDGMENT_FIXTURE, "neuris_norm")

    def test_xxe_duplicate_bad_xml(self):
        self.assert_code("xml", read_document, b'<!DOCTYPE dokumente [<!ENTITY x SYSTEM "file:///etc/passwd">]><dokumente>&x;</dokumente>', "gii")
        self.assert_code("xml", read_document, GII_FIXTURE.replace(b"</dokumente>", b""), "gii")
        self.assert_code("duplicate", read_document, GII_FIXTURE.replace(b"TEST-42", b"TEST-HEADER"), "gii")
        self.assert_code("xml", read_document, AKN_FIXTURE, "gii")
        self.assert_code("url", checked_url, "gii", "https://example.com/gg/xml.zip")

    def test_size_zip(self):
        buf = io.BytesIO()
        with zipfile.ZipFile(buf,"w") as archive:
            archive.writestr("test.xml",GII_FIXTURE)
        self.assertEqual(digest(unwrap(buf.getvalue())), digest(GII_FIXTURE))
        self.assert_code("xml", unwrap, b"PK-broken")
        self.assert_code("size", unwrap, b"")

    def test_emergency_communication_gap(self):
        facts = {"application_pending": True, "communication_gap": True,
                 "payment_missing": True, "basic_needs_at_risk": True,
                 "administrative_act": None, "benefit_sgb2": True}
        result = propose(facts)
        self.assertEqual(result["priority"], "urgent")
        self.assertFalse(result["automatic_submission"])
        self.assertFalse(result["legal_determination"])
        self.assertIn("Vorschuss nach § 42 SGB I", result["draft"])
        self.assertIn("Soweit die gesetzlichen Voraussetzungen", result["draft"])
        self.assertIn("§ 41a SGB II", result["draft"])
        by_key = {t["key"]:t for t in result["tasks"]}
        self.assertEqual(by_key["advance"]["status"],"conditions_unknown")
        self.assertEqual(by_key["advance"]["source"]["snapshot_status"],"not_imported_or_not_matched")
        self.assertIn("urgent_court",by_key)
        self.assertIsNone(propose(dict(facts,basic_needs_at_risk=False))["draft"])
        no_entitlement=propose(dict(facts,benefit_entitlement_in_principle=False)) 
        self.assertNotIn("§ 42",no_entitlement["draft"])
        self.assertNotIn("§ 41a",propose(dict(facts,responsible_for_delay=True))["draft"])
        print("ANONYMIZED_TEST_PROPOSAL", json.dumps(result,ensure_ascii=False))


if __name__ == "__main__":
    unittest.main(verbosity=2)
