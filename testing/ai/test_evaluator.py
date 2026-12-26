import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

class EvaluatorTests(unittest.TestCase):
    def test_scoring(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            expected = dict(amount="100.00", currency="VND",
                transaction_date="2026-01-01T00:00:00Z", observed_date="2026-01-01",
                accepted_transaction_types=["EXPENSE"], accepted_categories=["Food", "Cafe"],
                accepted_category_pairs=[dict(category_name="Food",category_id=1),
                                         dict(category_name="Cafe",category_id=2)])
            cases = []
            for i in range(1,7):
                cid = f"AI-IMG-{i:03}"
                cases.append(dict(image_id=cid,expected=expected))
                if i == 6:
                    continue
                ext = dict(amount="100.00",currency="VND",transaction_date="2026-01-01T07:00:00+07:00",
                           observed_date="2026-01-01",note="Food")
                cls = dict(transaction_type="EXPENSE",category_name="Food",category_id=1)
                if i == 2: cls["category_id"] = 2
                if i == 3: ext["amount"] = "101.00"
                if i == 4: ext["transaction_date"] = "2026-01-01T07:01:00+07:00"
                body = dict(success=True,data=dict(extracted=ext,classification=cls,
                    requires_confirmation=True,missing_fields=[],warnings=[]))
                (root/(cid+".json")).write_text(json.dumps(dict(state="RESPONSE",
                    http_status=429 if i==5 else 200,body=json.dumps(body))))
            (root/"ground-truth.json").write_text(json.dumps(dict(cases=cases)))
            subprocess.run([sys.executable,str(Path(__file__).with_name("evaluate_ai_results.py")),str(root)],
                           check=True,capture_output=True)
            report = json.loads((root/"report.json").read_text())
            rows = report["rows"]
            self.assertEqual(report["acceptance"]["category"]["total"],5)
            self.assertEqual(report["acceptance"]["category"]["counts"].get("FAIL",0),0)
            self.assertEqual(report["acceptance"]["category"]["status"],"NOT_EVALUATED")
            self.assertEqual(report["summary"]["category"]["counts"]["FAIL"],1)
            status = {(r["image_id"],r["field"]):r["status"] for r in rows}
            for i,field,want in [(1,"category","PASS"),(1,"transaction_date","PASS"),
                (2,"category","FAIL"),(3,"amount","FAIL"),(4,"transaction_date","FAIL"),
                (5,"amount","BLOCKED"),(6,"amount","NOT_RUN"),(1,"note","REVIEW_REQUIRED")]:
                self.assertEqual(status[(f"AI-IMG-{i:03}",field)],want)
            import xml.etree.ElementTree as ET
            self.assertEqual(ET.parse(root/"junit.xml").getroot().attrib["failures"],"3")

if __name__ == "__main__":
    unittest.main()
