import os,json,secrets,hashlib,ssl,socket
from pathlib import Path
import requests,psycopg,bcrypt
out=Path("security-evidence")
f=json.loads((out/"fixtures.json").read_text())
assert f["status"]=="FIXTURES_CREATED" and f["render_db_binding"]=="VERIFIED"
m=f["manifest"]; A,B,C=m["A"],m["B"],m["C"]
pw=os.environ["SEC_FIXTURE_PASSWORD"]
base=os.environ.get("SEC_BASE_URL", "https://finmate-backend-per.onrender.com").rstrip("/")+"/api/v1"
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
    (out/"core.json").write_text(json.dumps(results,indent=2))
    print(results[-1]["id"],status,flush=True)
def c1():
    global ta,lr
    ta,lr=login("A")
    check(bool(ta),"token present")
    r=req("GET","/auth/me",200,ta); check(data(r)["user"]["user_id"]==A["user_id"],"me owner")
    r=req("GET","/accounts",200,ta); check({x["account_id"] for x in data(r)["accounts"]}=={A["account_id"],A["account2_id"]},"account owner set")
def c2(token=None):
    for p in ("/accounts","/transactions","/reports/overview"): denied(req("GET",p,401,token))
def c3():
    c2("invalid-"+secrets.token_hex(16)); req("GET","/accounts",200,ta)
def c4():
    before=snapshot()
    body={"account_id":A["account_id"],"category_id":A["expense_id"],"transaction_type":"EXPENSE","amount":10,"transaction_date":m["report_date"]}
    for method,p,b in (("POST","/transactions",body),("PATCH",f"/accounts/{A['account_id']}",{"account_name":"SEC forbidden"}),("DELETE",f"/transactions/{A['expense_txn_id']}",None)):
        denied(req(method,p,401,body=b)); check(snapshot()==before,"database unchanged")
def c5():
    global wrong
    before=count_tokens(A["user_id"]); h=q("SELECT password_hash FROM users WHERE user_id=%s",(A["user_id"],))
    wrong=req("POST","/auth/login",401,body={"email":email("A"),"password":secrets.token_urlsafe(24)})
    denied(wrong); check(count_tokens(A["user_id"])==before,"no token created"); check(h==q("SELECT password_hash FROM users WHERE user_id=%s",(A["user_id"],)),"password unchanged")
def c6():
    before=q("SELECT count(*) FROM users"),q("SELECT count(*) FROM personal_access_tokens")
    r=req("POST","/auth/login",401,body={"email":email("D"),"password":secrets.token_urlsafe(24)})
    denied(r); check(r.json().get("message")==wrong.json().get("message"),"same error message")
    check(before==(q("SELECT count(*) FROM users"),q("SELECT count(*) FROM personal_access_tokens")),"no user or token created")
def c7():
    t1,_=login("C"); t2,_=login("C")
    for t in (t1,t2): req("GET","/auth/me",200,t)
    req("POST","/auth/logout",204,t1)
    for p in ("/auth/me","/accounts"): denied(req("GET",p,401,t1))
    req("GET","/auth/me",200,t2)
    for t,expected in ((t1,False),(t2,True)):
        check(bool(q("SELECT id FROM personal_access_tokens WHERE id=%s AND tokenable_id=%s",(int(t.split("|")[0]),C["user_id"])))==expected,"token existence")
def owned(kind,key,idkey,listing=False):
    global tb
    if not tb: tb,_=login("B")
    p="/"+kind
    for role,t in ((A,ta),(B,tb)):
        r=req("GET",p+"/"+str(role[key]),200,t)
        check(data(r)[idkey.removesuffix("_id")][idkey]==role[key],"owner control")
    if listing:
        r=req("GET",p,200,ta)
        expected={A["account_id"],A["account2_id"]} if kind=="accounts" else {A["income_id"],A["expense_id"],A["unused_id"]}
        check({x[idkey] for x in data(r)[kind]}==expected,"owner list")
    denied(req("GET",p+"/"+str(B[key]),404,ta))
def c11():
    host="finmate-backend-per.onrender.com"
    with socket.create_connection((host,443),timeout=20) as sock:
        with ssl.create_default_context().wrap_socket(sock,server_hostname=host) as tls: check(bool(tls.getpeercert()),"verified certificate and hostname")
    r=requests.get("https://"+host+"/api/health",timeout=45); check(r.status_code==200,"HTTPS health")
    r=requests.get("http://"+host+"/api/health",timeout=30,allow_redirects=False)
    steps.append({"assertion":"HTTP redirect or refusal observation","pass":True,"http":r.status_code,"https_redirect":r.headers.get("Location","").startswith("https://")})
def c12():
    check(safe(lr,True),"login secret fields restricted")
    for p in ("/auth/me","/transactions"): check(safe(req("GET",p,200,ta)),"no secret fields")
def c13():
    for r in (req("GET","/accounts",401,"invalid"),req("GET",f"/accounts/{B['account_id']}",404,ta),req("GET","/transactions?sort=invalid",422,ta)): check(safe(r),"sanitized error")
def c14():
    r=req("POST","/auth/register",201,body={"full_name":"SEC D","email":email("D"),"password":pw,"password_confirmation":pw})
    check(safe(r,True),"no password hash in response")
    h=q("SELECT password_hash FROM users WHERE email=%s",(email("D"),))[0][0]
    check(h.startswith(("$2y$","$2b$","$2a$")) and h!=pw and bcrypt.checkpw(pw.encode(),h.encode()),"bcrypt verified")
def c15():
    i,s=ta.split("|",1); rows=q("SELECT token FROM personal_access_tokens WHERE id=%s AND tokenable_id=%s",(int(i),A["user_id"]))
    check(len(rows)==1 and rows[0][0]!=ta and rows[0][0]!=s and rows[0][0]==hashlib.sha256(s.encode()).hexdigest(),"Sanctum SHA256 verified")
tb=None
for n,fn in enumerate((c1,c2,c3,c4,c5,c6,c7,lambda:owned("accounts","account_id","account_id",True),lambda:owned("categories","expense_id","category_id",True),lambda:owned("transactions","expense_txn_id","transaction_id"),c11,c12,c13,c14,c15),1): run(n,fn)
for t in tokens:
    try: requests.post(base+"/auth/logout",headers={"Authorization":"Bearer "+t,"Accept":"application/json"},timeout=20)
    except requests.RequestException: pass
db.close()
raise SystemExit(0 if all(r["status"]=="PASS" for r in results) else 1)
