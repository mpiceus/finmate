import os,json,secrets,hashlib,ssl,socket
from pathlib import Path
import requests,psycopg,bcrypt
out=Path("security-evidence")
f=json.loads((out/"fixtures.json").read_text())
assert f["status"]=="FIXTURES_CREATED" and f["render_db_binding"]=="VERIFIED"
m=f["manifest"]; A,B,C=m["A"],m["B"],m["C"]
pw=os.environ["SEC_FIXTURE_PASSWORD"]
base="https://finmate-backend-per.onrender.com/api/v1"
results=[]; steps=[]; tokens=[]
db=psycopg.connect(os.environ["SEC_DB_URL"],autocommit=True,options="-c default_transaction_read_only=on")
def q(sql,args=()): return db.execute(sql,args).fetchall()
def check(ok,label):
    steps.append({"assertion":label,"pass":bool(ok)})
def req(method,path,expected,token=None,body=None):
    h={"Accept":"application/json"}
    if token: h["Authorization"]="Bearer "+token
    r=requests.request(method,base+path,headers=h,json=body,timeout=45,allow_redirects=False)
    check(r.status_code==expected,method+" "+path+" HTTP "+str(r.status_code)+" expected "+str(expected))
    return r
def data(r): return r.json()["data"]
def email(role): return "sec-v1-"+role.lower()+"-"+f["run_id"]+"@example.com"
def login(role):
    r=req("POST","/auth/login",200,body={"email":email(role),"password":pw})
    t=data(r)["token"]; tokens.append(t)
    check(data(r)["user"]["user_id"]==m[role]["user_id"],"correct user")
    return t,r
def safe(r,allow=False):
    forbidden={"password","password_hash","secret","api_key","google_id","stack","trace","exception","file"}
    def walk(x,path=()):
        if isinstance(x,dict):
            return all(k.lower() not in forbidden and (k.lower()!="token" or (allow and path==("data",))) and walk(v,path+(k,)) for k,v in x.items())
        if isinstance(x,list): return all(walk(v,path) for v in x)
        if isinstance(x,str): return pw not in x and not any(t in x for t in tokens) if not (allow and path==("data","token")) else True
        return True
    return walk(r.json()) and not any(x in r.text.lower() for x in ("sqlstate","postgresql://","stack trace"))
def denied(r): check(safe(r) and not r.json().get("data"),"no business data or secrets")
def snapshot():
    return q("SELECT row_to_json(a)::text FROM accounts a WHERE user_id=%s ORDER BY account_id",(A["user_id"],))+q("SELECT row_to_json(t)::text FROM transactions t WHERE account_id IN (%s,%s) ORDER BY transaction_id",(A["account_id"],A["account2_id"]))
def count_tokens(uid): return q("SELECT count(*) FROM personal_access_tokens WHERE tokenable_id=%s",(uid,))[0][0]
def run(n,fn):
    global steps
    steps=[]
    try: fn(); status="PASS" if steps and all(s["pass"] for s in steps) else "FAIL"
    except Exception as e:
        steps.append({"assertion":"execution "+type(e).__name__,"pass":False}); status="BLOCKED" if isinstance(e,(requests.RequestException,psycopg.Error)) else "INCOMPLETE"
    results.append({"id":f"TC-SEC-{n:03}","status":status,"steps":steps})
    (out/"risk-ownership.json").write_text(json.dumps(results,indent=2))
    print(results[-1]["id"],status,flush=True)

def snap():
    ids=(A["user_id"],B["user_id"])
    queries=[
      ("accounts","user_id"),("categories","user_id"),("budgets","user_id"),("saving_goals","user_id")]
    rows=[]
    for table,key in queries:
        rows+=q(f"SELECT row_to_json(t)::text FROM {table} t WHERE {key} IN (%s,%s) ORDER BY 1",ids)
    accounts=(A["account_id"],A["account2_id"],B["account_id"],B["account2_id"])
    for table in ("transactions","recurring_schedules","goal_contributions"):
        rows+=q(f"SELECT row_to_json(t)::text FROM {table} t WHERE account_id IN (%s,%s,%s,%s) ORDER BY 1",accounts)
    rows+=q("SELECT row_to_json(t)::text FROM recurring_occurrences t WHERE schedule_id IN (%s,%s) ORDER BY 1",(A["schedule_id"],B["schedule_id"]))
    return rows
def read(path,token): return data(req("GET",path,200,token))
def c16():
    before=snap()
    for suffix,expected in (("",{A["income_txn_id"],A["expense_txn_id"]}),("?account_id="+str(B["account_id"]),set()),("?category_id="+str(B["income_id"]),set()),("?account_id="+str(A["account_id"]),{A["income_txn_id"],A["expense_txn_id"]}),("?category_id="+str(A["income_id"]),{A["income_txn_id"]})):
        check({x["transaction_id"] for x in read("/transactions"+suffix,ta)["transactions"]}==expected,"filter owner set")
    check(snap()==before,"DB unchanged")
def mutation(method,path,body=None,field=None,control=None):
    before=snap()
    r=req(method,path,422 if field else 404,ta,body)
    if field: check(field in r.json().get("errors",{}),"expected validation field")
    else: denied(r)
    unchanged=snap()==before
    check(unchanged,"A/B database unchanged")
    if control: read(control,tb)
    if not unchanged: raise RuntimeError("fixture mutated; stop variants")
def path(kind,key,role=B): return "/"+kind+"/"+str(role[key])
def c17():
    p=path("accounts","account_id"); before=read("/accounts/summary",tb)
    mutation("PATCH",p,{"account_name":"SEC-CHANGED"},control=p)
    check(read("/accounts/summary",tb)==before,"B balance unchanged")
def c18():
    p=path("categories","unused_id")
    mutation("PATCH",p,{"category_name":"SEC-CHANGED"},control=p)
    mutation("DELETE",p,control=p)
def txn_mut(method,key,body=None):
    p=path("transactions",key); before=read("/accounts/summary",tb)
    mutation(method,p,body,control=p)
    check(read("/accounts/summary",tb)==before,"B balance unchanged")
def create(field):
    body={"account_id":A["account_id"],"category_id":A["income_id"],"transaction_type":"INCOME","amount":1,"transaction_date":m["report_date"]}
    if field=="account_id": body[field]=B["account_id"]
    elif field=="category_id": body[field]=B["income_id"]
    else: body.update(transaction_type="TRANSFER",destination_account_id=B["account_id"]); body.pop("category_id")
    mutation("POST","/transactions",body,field)
def reads(kind,key,suffixes):
    for suffix in suffixes:
        read(path(kind,key,A)+suffix,ta); read(path(kind,key,B)+suffix,tb)
        denied(req("GET",path(kind,key,B)+suffix,404,ta))
def c25():
    p=path("budgets","budget_id")
    mutation("PATCH",p,{"name":"SEC-CHANGED"},control=p)
    mutation("DELETE",p,control=p)
def c27():
    p=path("saving-goals","goal_id")
    before=[read("/accounts/summary",t) for t in (ta,tb)]
    mutation("POST",p+"/contributions",{"account_id":A["account_id"],"amount":1},control=p)
    mutation("POST",p+"/contributions/"+str(B["contribution_id"])+"/releases",{"amount":1},control=p)
    check(before==[read("/accounts/summary",t) for t in (ta,tb)],"balance unchanged")
def c28():
    reads("recurring-schedules","schedule_id",[""])
    reads("recurring-occurrences","occurrence_id",[""])
def c29():
    p=path("recurring-schedules","schedule_id"); mutation("POST",p+"/pause",{},control=p)
    p=path("recurring-occurrences","occurrence_id"); mutation("POST",p+"/confirmation",{},control=p)
def c30():
    from decimal import Decimal
    for role,t in ((A,ta),(B,tb)):
        totals=q("SELECT COALESCE(sum(t.amount) FILTER (WHERE t.transaction_type='INCOME'),0), COALESCE(sum(t.amount) FILTER (WHERE t.transaction_type='EXPENSE'),0) FROM transactions t JOIN accounts a USING(account_id) WHERE a.user_id=%s AND t.status='COMPLETED' AND t.transaction_date::date=%s",(role["user_id"],m["report_date"]))[0]
        expected=(2000,500) if role==A else (9000,800)
        check(totals==expected,"fixture SQL oracle")
        suffix="?date_from="+m["report_date"]+"&date_to="+m["report_date"]
        for p in ("/reports/cash-flow","/reports/overview"):
            d=read(p+suffix,t)
            if p.endswith("overview"): d=d["period_metrics"]
            check(tuple(Decimal(d[k]) for k in ("total_income","total_expense","net_cash_flow"))==(*totals,totals[0]-totals[1]),"owner report totals")
        initial=q("SELECT sum(initial_balance) FROM accounts WHERE user_id=%s",(role["user_id"],))[0][0]
        check(Decimal(read("/accounts/summary",t)["total_balance"])==initial+totals[0]-totals[1],"owner balance SQL oracle")
ta,_=login("A"); tb,_=login("B")
assert all(s["pass"] for s in steps)
for n,fn in enumerate((c16,c17,c18,lambda:txn_mut("PATCH","expense_txn_id",{"note":"SEC-CHANGED"}),lambda:txn_mut("DELETE","income_txn_id"),lambda:create("account_id"),lambda:create("category_id"),lambda:create("destination_account_id"),lambda:reads("budgets","budget_id",["","/summary"]),c25,lambda:reads("saving-goals","goal_id",["","/contributions"]),c27,c28,c29,c30),16):
    run(n,fn)
    if any(s["assertion"]=="A/B database unchanged" and not s["pass"] for s in results[-1]["steps"]): break
for t in tokens:
    try: requests.post(base+"/auth/logout",headers={"Authorization":"Bearer "+t,"Accept":"application/json"},timeout=20)
    except requests.RequestException: pass
db.close()
raise SystemExit(0 if len(results)==15 and all(r["status"]=="PASS" for r in results) else 1)
