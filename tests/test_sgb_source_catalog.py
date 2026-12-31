"""DB-11 discovery catalog checks; no network, document import, or SQL writes."""
import json
import re
import unittest
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
CAT = json.loads((ROOT / "forms/sgb_source_candidates_2026_12_31.json").read_text())
ITEMS = CAT["source_candidates"]
REGIONS = set(re.findall(r"'state','(DE-[A-Z]{2})'", (ROOT / "database/migrations/004_contacts_regions_authorities.sql").read_text()))
BOOKS = set("I II III IV V VI VII VIII IX X XI XII".split())

class SourceCatalogTests(unittest.TestCase):
    def test_inventory(self):
        self.assertEqual(len(ITEMS), CAT["source_count"])
        self.assertEqual(len(ITEMS), 38)
        self.assertEqual(len({x["id"] for x in ITEMS}), len(ITEMS))
        self.assertEqual(len({x["url"] for x in ITEMS}), len(ITEMS))

    def test_source_links(self):
        for item in ITEMS:
            u = urlsplit(item["url"])
            self.assertEqual(u.scheme, "https")
            self.assertTrue(u.hostname)
            self.assertFalse(u.username or u.password or u.fragment)
            self.assertTrue(set(item["law_books"]) <= BOOKS)
            self.assertIn(item["region_code"], REGIONS | {"DE"})

    def test_nonapproval(self):
        for item in ITEMS:
            gate = item["import_gate"]
            self.assertFalse(gate["approved"])
            self.assertFalse(gate["bytes_verified"])
            self.assertIsNone(gate["sha256"])
            self.assertEqual(gate["rights_status"], "pending")
            self.assertEqual(gate["active_content_status"], "not_inspected")
            self.assertEqual(gate["field_mapping_status"], "not_started")
            self.assertEqual(gate["validity_status"], "pending")

    def test_pdf_vs_portal(self):
        statuses = {}
        for item in ITEMS:
            ob = item["web_observation"]
            status = ob["status"]
            statuses[status] = statuses.get(status, 0) + 1
            if status == "pdf_preview_observed":
                self.assertEqual(item["kind"], "pdf_candidate")
                self.assertEqual(ob["content_type_reported"], "application/pdf")
                self.assertGreater(ob["pages_reported"], 0)
            else:
                self.assertNotEqual(item["kind"], "pdf_candidate")
        self.assertEqual(statuses, {"javascript_required": 1, "html_preview_observed": 16,
                                    "pdf_preview_observed": 14, "retrieval_failed": 3,
                                    "maintenance_redirect": 3, "unrelated_redirect": 1})

    def test_region_coverage(self):
        self.assertEqual(len(REGIONS), 16)
        self.assertEqual({x["region_code"] for x in CAT["region_coverage"]}, REGIONS)
        for row in CAT["region_coverage"]:
            self.assertFalse(row["complete"])
            self.assertEqual(set(row["regional_candidate_ids"]),
                             {x["id"] for x in ITEMS if x["region_code"] == row["region_code"]})

    def test_existing_ba_manifest_untouched(self):
        old = json.loads((ROOT / "forms/ba_2026_10_manifest.json").read_text())
        self.assertEqual(len(old["templates"]), 15)
        existing = {x["source_pdf_url"] for x in old["templates"]}
        self.assertFalse(existing & {x["url"] for x in ITEMS if x["kind"] == "pdf_candidate"})

    def test_missing_legal_books_separate(self):
        queue = json.loads((ROOT / CAT["legal_xml_queue_path"]).read_text())["sources"]
        self.assertEqual({x["law_book"] for x in queue}, BOOKS - {"I", "II", "X", "XII"})
        for x in queue:
            self.assertEqual(urlsplit(x["xml_candidate"]).hostname, "www.gesetze-im-internet.de")
            self.assertTrue(x["xml_candidate"].endswith("/xml.zip"))
            self.assertFalse(x["approved"])
            self.assertIsNone(x["sha256"])
        ix = next(x for x in queue if x["law_book"] == "IX")
        self.assertIn("/sgb_9_2018/", ix["xml_candidate"])

    def test_non_government_templates(self):
        dv = [x for x in ITEMS if "deutscher-verein.de" in x["url"]]
        self.assertEqual(len(dv), 3)
        self.assertTrue(all(x["issuer_type"] == "non_government_association" for x in dv))

if __name__ == "__main__":
    unittest.main(verbosity=2)
