"""Offline evaluation of a FinMate AI scan run."""
import argparse
import csv
import json
from datetime import datetime
from decimal import Decimal
from pathlib import Path
from collections import Counter
import xml.etree.ElementTree as ET

def read(path):
    return json.loads(path.read_text(encoding="utf-8"))

def instant(value):
    if value is None:
        return None
    result = datetime.fromisoformat(value.replace("Z", "+00:00"))
    if result.tzinfo is None:
        raise ValueError("Missing timezone")
    return result

def main():
    p = argparse.ArgumentParser()
    p.add_argument("run_dir", type=Path)
    args = p.parse_args()
    root = args.run_dir
    cases = read(root / "ground-truth.json")["cases"]
    review_path = root / "manual-review.json"
    reviews = read(review_path) if review_path.exists() else {}
    def manual(cid, field, expected, actual):
        entry = reviews.get(cid, {}).get(field, {})
        status = entry.get("status")
        if status in ("PASS", "FAIL") and isinstance(entry.get("reason"), str) and entry["reason"].strip() and "actual" in entry and entry["actual"] == actual:
            add(cid, field, status, expected, {"value": actual, "reason": entry["reason"]})
        else:
            add(cid, field, "REVIEW_REQUIRED", expected, actual)
    rows = []
    def add(cid, field, status, expected=None, actual=None):
        rows.append(dict(image_id=cid, field=field, status=status, expected=expected, actual=actual))
    def check(cid, field, expected, actual, ok):
        add(cid, field, "PASS" if ok else "FAIL", expected, actual)
    fields = ["amount","currency","transaction_date","observed_date","transaction_type","category","requires_confirmation","note","missing_fields","warnings"]
    for case in cases:
        cid, exp = case["image_id"], case["expected"]
        path = root / (cid + ".json")
        if not path.exists():
            for field in fields:
                add(cid,field,"NOT_RUN")
            continue
        raw = read(path)
        if raw["state"] != "RESPONSE" or raw["http_status"] != 200:
            status = "BLOCKED" if raw.get("http_status") in (None,401,403,429,503,504) else "FAIL"
            add(cid,"api_response",status,200,raw.get("http_status"))
            for field in fields:
                add(cid,field,"BLOCKED")
            continue
        try:
            body = json.loads(raw["body"])
            assert body["success"] is True
            data = body["data"]
            ext, cls = data["extracted"], data["classification"]
            for field in ("amount","currency","transaction_date","observed_date","note"):
                assert field in ext
            for field in ("transaction_type","category_id","category_name"):
                assert field in cls
            for field in ("requires_confirmation","missing_fields","warnings"):
                assert field in data
        except (ValueError,KeyError,TypeError,AssertionError):
            add(cid,"api_response","FAIL","Valid scan envelope","Malformed response")
            for field in fields:
                add(cid,field,"BLOCKED")
            continue
        add(cid,"api_response","PASS",200,200)
        for field in ("amount","currency","transaction_date","observed_date"):
            e,a = exp[field],ext[field]
            try:
                if field == "amount":
                    ok = (a is None and e is None) or (isinstance(a,str) and e is not None and Decimal(a)==Decimal(e))
                elif field == "transaction_date":
                    ok = instant(a)==instant(e)
                else:
                    ok = a==e
            except (ValueError,TypeError,ArithmeticError,AttributeError):
                ok = False
            check(cid,field,e,a,ok)
        types = exp.get("accepted_transaction_types",[exp.get("transaction_type")])
        check(cid,"transaction_type",types,cls["transaction_type"],cls["transaction_type"] in types)
        names = exp["accepted_categories"]
        name, ident = cls["category_name"],cls["category_id"]
        valid_pair = (name is None and ident is None) or (isinstance(name,str) and type(ident) is int and ident > 0)
        pairs = exp.get("accepted_category_pairs")
        if not valid_pair or name not in names:
            add(cid,"category","FAIL",names,cls)
        elif name is None:
            check(cid,"category",names,cls,True)
        elif pairs is None:
            add(cid,"category","REVIEW_REQUIRED",names,cls)
        else:
            check(cid,"category",pairs,cls,any(
                pair["category_name"] == name and pair["category_id"] == ident
                for pair in pairs
            ))
        check(cid,"requires_confirmation",True,data["requires_confirmation"],data["requires_confirmation"] is True)
        manual(cid,"note",exp.get("note_semantics"),ext["note"])
        manual(cid,"missing_fields",None,data["missing_fields"])
        manual(cid,"warnings",None,data["warnings"])
    with (root/"report.csv").open("w",encoding="utf-8-sig",newline="") as f:
        writer=csv.DictWriter(f,fieldnames=["image_id","field","status","expected","actual"])
        writer.writeheader()
        for row in rows:
            writer.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in row.items()})
    summary={}
    for field in sorted({r["field"] for r in rows}):
        counts=Counter(r["status"] for r in rows if r["field"]==field)
        n=counts["PASS"]+counts["FAIL"]
        summary[field]={"counts":dict(counts),"evaluated":n,"accuracy":counts["PASS"]/n if n else None}
    acceptance = {}
    for field, threshold in (("amount",.95),("observed_date",.90),("transaction_type",.90),("note",.85),("category",.85)):
        selected = [r for r in rows if r["field"] == field and (field != "category" or r["image_id"] not in ("AI-IMG-002","AI-IMG-010"))]
        counts = Counter(r["status"] for r in selected)
        n = counts["PASS"] + counts["FAIL"]
        total = len(selected)
        accuracy = counts["PASS"]/n if n else None
        acceptance[field] = dict(threshold=threshold, total=total, evaluated=n, counts=dict(counts), accuracy=accuracy,
            status="NOT_EVALUATED" if not total or n != total else ("PASS" if accuracy >= threshold else "FAIL"))
    (root/"report.json").write_text(json.dumps({"summary":summary,"acceptance":acceptance,"rows":rows},ensure_ascii=False,indent=2),encoding="utf-8")
    suite=ET.Element("testsuite",name="FinMate AI V2",tests=str(len(rows)),failures=str(sum(r["status"]=="FAIL" for r in rows)),skipped=str(sum(r["status"] not in ("PASS","FAIL") for r in rows)))
    for row in rows:
        node=ET.SubElement(suite,"testcase",classname=row["image_id"],name=row["field"])
        if row["status"]=="FAIL":
            ET.SubElement(node,"failure",message="Expected mismatch")
        elif row["status"]!="PASS":
            ET.SubElement(node,"skipped",message=row["status"])
    ET.ElementTree(suite).write(root/"junit.xml",encoding="utf-8",xml_declaration=True)
    print(json.dumps(summary,ensure_ascii=False,indent=2))

if __name__=="__main__":
    main()
