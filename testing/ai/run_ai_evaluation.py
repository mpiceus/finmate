"""Run real FinMate V2 scans; never retry automatically."""
import argparse
import hashlib
import json
import os
import time
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlsplit

import requests
from PIL import Image

ROOT = Path(__file__).resolve().parent
def save(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--approve-provider-upload", action="store_true")
    p.add_argument("--base-url", default="http://127.0.0.1:8000")
    args = p.parse_args()
    if not args.approve_provider_upload:
        p.error("Explicit approval for OCR.space and Gemini processing is required.")
    url = urlsplit(args.base_url)
    if url.scheme != "http" or url.hostname not in ("127.0.0.1", "localhost") or url.username or url.password or url.path not in ("", "/") or url.query or url.fragment:
        p.error("Only an isolated loopback Laravel origin is supported.")
    token = os.environ["FINMATE_AI_TEST_TOKEN"]
    manifest = json.loads((ROOT / "dataset/ground-truth.local.json").read_text(encoding="utf-8"))
    cases = manifest["cases"]
    if len(cases) != 11 or {c["image_id"] for c in cases} != {f"AI-IMG-{i:03}" for i in range(1,12)}:
        p.error("Expected exactly 11 distinct case IDs.")
    frozen = json.loads((ROOT / "dataset/image-manifest.json").read_text(encoding="utf-8"))["images"]
    fixed = {item["image_id"]: item for item in frozen}
    if len(frozen) != 11 or set(fixed) != {c["image_id"] for c in cases}:
        p.error("Invalid frozen image manifest.")
    prepared = []
    hashes = set()
    for case in cases:
        name = case["filename"]
        if Path(name).name != name or not case.get("expected") or case.get("label_status") != "approved":
            p.error("All cases must have approved labels and safe filenames.")
        path = ROOT / "dataset/images" / name
        raw = path.read_bytes()
        identity = fixed[case["image_id"]]
        if name != identity["filename"] or len(raw) != identity["bytes"] or hashlib.sha256(raw).hexdigest() != identity["sha256"]:
            p.error(f"{case['image_id']}: image does not match frozen manifest.")
        if not 0 < len(raw) <= 1_000_000:
            p.error(f"{case['image_id']}: invalid byte size")
        with Image.open(path) as im:
            if im.format not in ("JPEG", "PNG") or im.width * im.height > 12_000_000 or getattr(im, "n_frames", 1) != 1:
                p.error(f"{case['image_id']}: invalid image format/dimensions")
            mime = "image/jpeg" if im.format == "JPEG" else "image/png"
            if im.size != (identity["width"], identity["height"]):
                p.error(f"{case['image_id']}: dimensions differ from manifest.")
            im.verify()
        digest = hashlib.sha256(raw).hexdigest()
        if digest in hashes:
            p.error("Duplicate image content")
        hashes.add(digest)
        prepared.append((case, raw, mime, digest))
    session = requests.Session()
    session.trust_env = False
    session.headers.update({"Authorization": f"Bearer {token}", "Accept": "application/json"})
    base = args.base_url.rstrip("/") + "/api/v1"
    me = session.get(base + "/auth/me", timeout=15, allow_redirects=False)
    me.raise_for_status()
    def emails(obj):
        if isinstance(obj, dict):
            for k,v in obj.items():
                if k == "email" and isinstance(v,str):
                    yield v
                else:
                    yield from emails(v)
        elif isinstance(obj,list):
            for v in obj:
                yield from emails(v)
    if set(emails(me.json())) != {"ai.test.a@example.com"}:
        p.error("Token must belong to fixture User A.")
    response = session.get(base + "/categories", params={"tree":"true"}, timeout=15, allow_redirects=False)
    if response.status_code != 200 or response.json().get("success") is not True:
        p.error("Cannot retrieve fixture categories.")
    roots = response.json()["data"]["categories"]
    eligible = {}
    seen = set()
    def visit(nodes, parent=None, active=True, depth=1):
        for node in nodes:
            ident = node["category_id"]
            if type(ident) is not int or ident <= 0 or ident in seen or node["parent_category_id"] != parent or depth > 8:
                p.error("Invalid category tree.")
            seen.add(ident)
            available = active and node["status"] == "ACTIVE"
            if available and node["category_type"] == "EXPENSE" and node["is_available_for_transactions"] is True:
                eligible.setdefault(node["category_name"], []).append(ident)
            visit(node.get("children", []), ident, available, depth+1)
    visit(roots)
    for case in cases:
        exp = case["expected"]
        pairs = []
        for name in exp["accepted_categories"]:
            if name is None:
                continue
            ids = eligible.get(name, [])
            if len(ids) != 1:
                p.error(f"Missing or ambiguous eligible fixture category: {name}")
            pairs.append({"category_name":name,"category_id":ids[0]})
        exp["accepted_category_pairs"] = pairs
    out = ROOT / "results" / datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    out.mkdir(parents=True, exist_ok=False)
    save(out / "ground-truth.json", manifest)
    save(out / "category-snapshot.json", roots)
    save(out / "run.json", {"base_url":base,"cases":[{"image_id":c["image_id"],"sha256":h} for c,_,_,h in prepared]})
    last = None
    for case, raw, mime, digest in prepared:
        cid = case["image_id"]
        if last is not None:
            time.sleep(max(0, 13 - (time.monotonic()-last)))
        last = time.monotonic()
        target = out / (cid + ".json")
        save(target, {"state":"REQUEST_STARTED","sha256":digest})
        try:
            response = session.post(base + "/transactions/scan", files={"image":("receipt."+("jpg" if mime=="image/jpeg" else "png"),raw,mime)}, timeout=(5,150), allow_redirects=False)
            save(target, {"state":"RESPONSE","http_status":response.status_code,"elapsed_seconds":round(time.monotonic()-last,3),"body":response.text,"sha256":digest})
            print(cid, response.status_code)
            if response.status_code in (401,403,429,502,503,504) or 300 <= response.status_code < 400:
                break
        except requests.RequestException as exc:
            save(target, {"state":"TRANSPORT_ERROR","error_type":type(exc).__name__,"sha256":digest})
            print(cid, "transport error; stopped without retry")
            break
    print("Local results:",out)
    subprocess.run([sys.executable, str(ROOT / "evaluate_ai_results.py"), str(out)], check=True)

if __name__ == "__main__":
    main()
