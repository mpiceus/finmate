import argparse,csv,json,math,statistics
from collections import defaultdict
p=argparse.ArgumentParser()
p.add_argument('jtl')
p.add_argument('--json',required=True)
p.add_argument('--csv',required=True)
a=p.parse_args()
groups=defaultdict(list)
with open(a.jtl,newline='',encoding='utf-8-sig') as f:
    for r in csv.DictReader(f): groups[r['label']].append(r)
if not groups: raise SystemExit('No samples')
out=[]
for label,rows in groups.items():
    times=sorted(int(r['elapsed']) for r in rows)
    n=len(times)
    span=(max(int(r['timeStamp'])+int(r['elapsed']) for r in rows)-min(int(r['timeStamp']) for r in rows))/1000
    errors=sum(r['success'].lower()!='true' for r in rows)
    out.append(dict(label=label,n=n,p50=times[math.ceil(.5*n)-1],p95=times[math.ceil(.95*n)-1],p99=times[math.ceil(.99*n)-1],mean=statistics.mean(times),max=max(times),errors=errors,error_pct=100*errors/n,throughput=n/span if span else None,rate_limited=sum(r['responseCode']=='429' for r in rows),timeouts=sum('timeout' in (r.get('responseCode','')+' '+r.get('responseMessage','')).lower() for r in rows),assertion_errors=sum(r['success'].lower()!='true' and r['responseCode'] in ('200','201') for r in rows)))
with open(a.json,'w',encoding='utf-8') as f: json.dump(out,f,indent=2)
with open(a.csv,'w',newline='',encoding='utf-8-sig') as f:
    w=csv.DictWriter(f,fieldnames=list(out[0]));w.writeheader();w.writerows(out)
