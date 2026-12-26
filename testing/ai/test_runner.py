import hashlib
import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from PIL import Image
import run_ai_evaluation as runner

class RunnerPreflightTests(unittest.TestCase):
    def test_preflight(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            dataset = root / "dataset"
            images = dataset / "images"
            images.mkdir(parents=True)
            cases, frozen = [], []
            for i in range(1,12):
                cid = f"AI-IMG-{i:03}"
                name = f"{i}.jpeg"
                path = images / name
                Image.new("RGB",(16,16),(i*20,0,0)).save(path)
                raw = path.read_bytes()
                cases.append(dict(image_id=cid,filename=name,label_status="approved",
                                  expected={"accepted_categories":["Food"]}))
                frozen.append(dict(image_id=cid,filename=name,bytes=len(raw),
                                   sha256=hashlib.sha256(raw).hexdigest(),width=16,height=16))
            (dataset/"image-manifest.json").write_text(json.dumps({"images":frozen}))
            def write_cases():
                (dataset/"ground-truth.local.json").write_text(json.dumps({"cases":cases}))
            write_cases()
            with patch.object(runner,"ROOT",root), patch.dict(os.environ,{"FINMATE_AI_TEST_TOKEN":"fake"}), patch("sys.argv",["runner","--approve-provider-upload"]), patch.object(runner.requests,"Session") as session:
                cases[0]["label_status"]="pending_review"
                write_cases()
                with self.assertRaises(SystemExit): runner.main()
                session.assert_not_called()
                cases[0]["label_status"]="approved"
                write_cases()
                path=images/"1.jpeg"
                raw=path.read_bytes()
                path.write_bytes(raw+b"x")
                with self.assertRaises(SystemExit): runner.main()
                session.assert_not_called()
                path.unlink()
                with self.assertRaises(FileNotFoundError): runner.main()
                session.assert_not_called()
                path.write_bytes(raw)
                client=session.return_value
                client.get.return_value.json.return_value={"data":{"email":"ai.test.b@example.com"}}
                with self.assertRaises(SystemExit): runner.main()
                client.post.assert_not_called()
                me=client.get.return_value
                me.json.return_value={"data":{"email":"ai.test.a@example.com"}}
                from unittest.mock import Mock
                categories=Mock(status_code=200)
                categories.json.return_value={"success":True,"data":{"categories":[]}}
                client.get.side_effect=[me,categories]
                with self.assertRaises(SystemExit): runner.main()
                client.post.assert_not_called()

if __name__ == "__main__":
    unittest.main()
