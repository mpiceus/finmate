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
    (out/"risk-validation.json").write_text(json.dumps(results,indent=2))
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

import time
from datetime import datetime,timezone
new=os.environ["SEC_FIXTURE_NEW_PASSWORD"]
def payload(): return {"account_id":A["account_id"],"category_id":A["income_id"],"transaction_type":"INCOME","amount":1,"transaction_date":m["report_date"]}
def invalid(field,value):
    before=snap(); b=payload(); b[field]=value
    r=req("POST","/transactions",422,ta,b)
    check(field in r.json().get("errors",{}),"validation field "+field)
    check(safe(r),"sanitized error"); check(snap()==before,"DB unchanged")
def c31():
    for k,v in (("user_id",B["user_id"]),("status","COMPLETED"),("schedule_id",B["schedule_id"]),("saving_goal_id",B["goal_id"])): invalid(k,v)
def c32():
    for v in (0,-0.01,0.001,"not-a-number"): invalid("amount",v)
def counts(): return q("SELECT count(*) FROM users"),q("SELECT count(*) FROM personal_access_tokens")
def c33():
    before=counts(); r=req("POST","/auth/login",422,body={"email":"SEC ' sample","password":secrets.token_urlsafe(20)})
    check("email" in r.json().get("errors",{}),"email validation"); check(safe(r),"sanitized error"); check(counts()==before,"no user/token created")
def c34():
    before=snap(); b=payload(); b["note"]="SEC-"+f["run_id"]+" O'Reilly; sample"
    r=req("POST","/transactions",201,ta,b)
    tid=data(r)["transaction"]["transaction_id"]
    check(data(req("GET","/transactions/"+str(tid),200,ta))["transaction"]["note"]==b["note"],"literal note")
    rows=q("SELECT account_id,note,amount FROM transactions WHERE transaction_id=%s",(tid,))
    check(rows==[(A["account_id"],b["note"],1)],"one owned transaction")
    after=snap(); check(len(after)==len(before)+1 and all(x in after for x in before),"only one new row")
    (out/"note-cleanup.json").write_text(json.dumps({"transaction_id":tid,"owner":A["user_id"]}))
    req("DELETE","/transactions/"+str(tid),204,ta)
    check(q("SELECT status FROM transactions WHERE transaction_id=%s",(tid,))==[("CANCELLED",)],"synthetic transaction cancelled")
def c35():
    before=snap(); req("GET","/transactions?sort=amount&direction=asc",200,ta)
    for field in ("sort","direction"):
        r=req("GET","/transactions?"+field+"=invalid%3Bsample",422,ta)
        check(field in r.json().get("errors",{}),"validation field "+field); check(safe(r),"sanitized error")
    check(snap()==before,"DB unchanged")
def rate(method,path,body,expected):
    r=req(method,path,expected,body=body)
    steps[-1]["utc"]=datetime.now(timezone.utc).isoformat()
    steps[-1]["remaining"]=r.headers.get("X-RateLimit-Remaining")
    steps[-1]["retry_after"]=r.headers.get("Retry-After")
    if r.status_code>=500 or (r.status_code==429 and expected!=429): raise requests.RequestException("unexpected limiter state")
    return r
def wait_reset(r=None):
    delay=65
    if r is not None:
        try: delay=max(65,int(r.headers.get("Retry-After","60"))+2)
        except ValueError: pass
    time.sleep(min(delay,125))
def wrong_body(): return {"email":email("A"),"password":secrets.token_urlsafe(24)}
def c36():
    wait_reset(); before=counts()
    for i in range(10):
        r=rate("POST","/auth/login",wrong_body(),401)
        if i==0 and r.headers.get("X-RateLimit-Remaining")!="9": raise requests.RequestException("clean limiter unverified")
    r=rate("POST","/auth/login",wrong_body(),429); wait_reset(r)
    rate("POST","/auth/login",wrong_body(),401); check(counts()==before,"no new user/token")
def c37():
    wait_reset(); before=counts()
    for i in range(5):
        r=rate("POST","/auth/login",wrong_body(),401)
        if i==0 and r.headers.get("X-RateLimit-Remaining")!="9": raise requests.RequestException("clean limiter unverified")
    for i in range(5): rate("POST","/auth/register",{},422)
    r=rate("POST","/auth/google",{},429); check(counts()==before,"no new user/token"); wait_reset(r)
def hash_c(): return q("SELECT password_hash FROM users WHERE user_id=%s",(C["user_id"],))[0][0]
def c38():
    global t1,t2
    t1,_=login("C"); t2,_=login("C"); before=hash_c()
    r=req("PATCH","/users/me/password",422,t1,{"current_password":secrets.token_urlsafe(24),"password":new,"password_confirmation":new})
    check("current_password" in r.json().get("errors",{}),"wrong current password rejected")
    check(hash_c()==before and bcrypt.checkpw(pw.encode(),before.encode()) and not bcrypt.checkpw(new.encode(),before.encode()),"old hash unchanged")
    for t in (t1,t2): req("GET","/auth/me",200,t)
def c39():
    req("PATCH","/users/me/password",200,t1,{"current_password":pw,"password":new,"password_confirmation":new})
    req("GET","/auth/me",200,t1); denied(req("GET","/auth/me",401,t2))
    r=req("POST","/auth/login",200,body={"email":email("C"),"password":new}); tokens.append(data(r)["token"])
    denied(req("POST","/auth/login",401,body={"email":email("C"),"password":pw}))
    h=hash_c(); check(h.startswith(("$2y$","$2b$","$2a$")) and h!=new and bcrypt.checkpw(new.encode(),h.encode()) and not bcrypt.checkpw(pw.encode(),h.encode()),"new bcrypt verified")
    for t,expected in ((t1,True),(t2,False)):
        check(bool(q("SELECT id FROM personal_access_tokens WHERE id=%s AND tokenable_id=%s",(int(t.split("|")[0]),C["user_id"])))==expected,"token existence")
ta,_=login("A")
assert all(s["pass"] for s in steps)
for n,fn in enumerate((c31,c32,c33,c34,c35,c36,c37,c38,c39),31): run(n,fn)
for t in tokens:
    try: requests.post(base+"/auth/logout",headers={"Authorization":"Bearer "+t,"Accept":"application/json"},timeout=20)
    except requests.RequestException: pass
db.close()
raise SystemExit(0 if all(r["status"]=="PASS" for r in results) else 1)
