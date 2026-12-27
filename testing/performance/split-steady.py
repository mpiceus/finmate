import csv, datetime, json, re, sys
from pathlib import Path

source, log, ramp, hold, target, metadata = sys.argv[1:]
ramp, hold = int(ramp), int(hold)
# JMeter default log timestamp uses the same local clock as JTL epoch timestamps.
# Anchor to the thread-group launch, not the first HTTP sample (which includes think time).
line = next((l for l in Path(log).read_text(encoding="utf-8", errors="replace").splitlines()
             if "Starting thread group" in l and re.match(r"\d{4}-\d\d-\d\d", l)), None)
if line is None:
    raise SystemExit("Cannot identify thread group launch in JMeter log")
stamp = re.match(r"\d{4}-\d\d-\d\d \d\d:\d\d:\d\d[,.]\d{3}", line)
if not stamp:
    raise SystemExit("Unrecognized JMeter log timestamp")
launch = int(datetime.datetime.strptime(stamp.group().replace(".", ","), "%Y-%m-%d %H:%M:%S,%f").timestamp()*1000)
start, end = launch + ramp*1000, launch + (ramp+hold)*1000
with open(source, newline="", encoding="utf-8-sig") as f:
    reader = csv.DictReader(f)
    fields = reader.fieldnames
    rows = list(reader)
selected = [r for r in rows if int(r["timeStamp"]) >= start and int(r["timeStamp"])+int(r["elapsed"]) <= end]
if not selected:
    raise SystemExit("No completed samples inside steady window")
with open(target, "w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=fields)
    w.writeheader()
    w.writerows(selected)
Path(metadata).write_text(json.dumps(dict(launch_ms=launch,start_ms=start,end_ms=end,ramp_seconds=ramp,hold_seconds=hold,total_samples=len(rows),steady_samples=len(selected),excluded_samples=len(rows)-len(selected),anchor_log=line),indent=2),encoding="utf-8")
print(f"Steady samples: {len(selected)}/{len(rows)}; excluded: {len(rows)-len(selected)}")
