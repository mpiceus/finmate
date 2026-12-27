import csv,sys,math,statistics,json
from collections import defaultdict
groups=defaultdict(list)
with open(sys.argv[1],newline='',encoding='utf-8-sig') as f:
    for r in csv.DictReader(f): groups[r['label']].append(r)
for label,rows in groups.items():
    times=sorted(int(r['elapsed']) for r in rows)
    n=len(times)
    p=lambda q:times[math.ceil(q*n)-1]
    span=(max(int(r['timeStamp'])+int(r['elapsed']) for r in rows)-min(int(r['timeStamp']) for r in rows))/1000
    print(json.dumps(dict(label=label,n=n,p50=p(.5),p95=p(.95),p99=p(.99),mean=statistics.mean(times),max=max(times),errors=sum(r['success'].lower()!='true' for r in rows),error_pct=100*sum(r['success'].lower()!='true' for r in rows)/n,throughput=n/span if span else None,rate_limited=sum(r['responseCode']=='429' for r in rows))))
