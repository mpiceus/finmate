#!/usr/bin/env python3
"""Reproduce explicit RTM link inventory; not semantic coverage."""
import csv, re, json
from pathlib import Path
from collections import defaultdict, Counter
root = Path(__file__).resolve().parent
condition = re.compile(r"^COND-[A-Z]+-\d+$")
tc = re.compile(r"TC-(?:[A-Z0-9]+-)+\d+")
def cells(line):
    return [x.strip() for x in line.split("|")[1:-1]]
ids = set()
duplicates = Counter()
for line in (root / "10a-test-conditions.md").read_text(encoding="utf-8").splitlines():
    a = cells(line)
    if a and condition.fullmatch(a[0]):
        ids.add(a[0])
        duplicates[a[0]] += 1
links = defaultdict(list)
unknown = set()
for i, line in enumerate((root / "12-traceability-matrix.md").read_text(encoding="utf-8").splitlines(), 1):
    a = cells(line)
    if not a or not condition.fullmatch(a[0]):
        continue
    if a[0] not in ids:
        unknown.add(a[0])
        continue
    for t in tc.findall(line):
        links[a[0], t].append(i)
linked = {c for c, t in links}
with (root / "rtm-normalized-links.csv").open(encoding="utf-8", newline="") as f:
    saved = {(r["condition_id"], r["tc_id"]) for r in csv.DictReader(f)}
assert saved == set(links), "CSV differs from explicit RTM pairs"
modules = {}
for c in sorted(ids):
    m = c.split("-")[1]
    d = modules.setdefault(m, {"total": 0, "linked": 0})
    d["total"] += 1
    d["linked"] += c in linked
print(json.dumps({"conditions": len(ids), "linked": len(linked), "pairs": len(links), "unlinked": len(ids-linked), "unknown_conditions": sorted(unknown), "duplicate_condition_rows": {k:v for k,v in duplicates.items() if v>1}, "modules": modules, "unlinked_ids": sorted(ids-linked)}, ensure_ascii=False, indent=2))
# Limitations: exact first-column condition IDs only; no shorthand expansion,
# TC existence, semantic oracle, scope, execution or level verification.
