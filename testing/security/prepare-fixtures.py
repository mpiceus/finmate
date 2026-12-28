"""Prepare synthetic fixtures only in the explicitly approved security database.
No credentials or token values are persisted. Run IDs are unique per attempt.
"""
import os, json, secrets, datetime as dt, urllib.parse
from pathlib import Path
import bcrypt
import psycopg
import requests

BASE = "https://finmate-backend-per.onrender.com/api/v1"
RUN = os.environ["GITHUB_RUN_ID"] + "-" + os.environ["GITHUB_RUN_ATTEMPT"]
OUT = Path("security-evidence")
OUT.mkdir(exist_ok=True)
report = {"run_id": RUN, "status": "BLOCKED", "render_db_binding": "UNVERIFIED"}
stage = "configuration"
try:
    shared = os.environ["SEC_FIXTURE_PASSWORD"]
    new_password = os.environ["SEC_FIXTURE_NEW_PASSWORD"]
    if not (8 <= len(shared.encode()) <= 72 and 8 <= len(new_password.encode()) <= 72) or shared == new_password:
        raise RuntimeError("invalid fixture secrets")
    url = os.environ["SEC_DB_URL"]
    host = os.environ["SEC_DB_HOST"]
    parsed = urllib.parse.urlsplit(url)
    if not host or parsed.hostname != host or not host.endswith(".neon.tech") or "-pooler" in host or parsed.path != "/neondb":
        raise RuntimeError("target")
    with psycopg.connect(url, connect_timeout=15) as db:
        def scalar(sql, params=()):
            return db.execute(sql, params).fetchone()[0]
        def insert(table, key, fields):
            # All identifiers below are constants supplied by this script.
            cols = ", ".join(fields)
            placeholders = ", ".join(["%s"] * len(fields))
            return scalar(f"INSERT INTO public.{table} ({cols}) VALUES ({placeholders}) RETURNING {key}", tuple(fields.values()))
        def guard():
            if scalar("SELECT current_database()") != "neondb" or scalar("SELECT count(*) FROM users WHERE email LIKE %s", ("per-v2-%@example.com",)):
                raise RuntimeError("wrong target")
            if scalar("SELECT count(*) FROM migrations") != 8:
                raise RuntimeError("schema mismatch")
        guard()
        stage = "health"
        if requests.get(BASE.removesuffix("/v1")+"/health", timeout=90, allow_redirects=False).status_code != 200:
            raise RuntimeError("health")
        stage = "binding_probe"
        email = f"sec-v1-a-{RUN}@example.com"
        password = shared
        uid = insert("users","user_id",dict(full_name="SEC-A "+RUN,email=email,password_hash=bcrypt.hashpw(password.encode(),bcrypt.gensalt(rounds=12,prefix=b"2b")).decode().replace("$2b$","$2y$",1)))
        db.commit()
        # Only a synthetic credential is sent. No existing account is queried.
        res = requests.post(BASE+"/auth/login",json={"email":email,"password":password},headers={"Accept":"application/json"},timeout=45,allow_redirects=False)
        report["probe_http"] = res.status_code
        if res.status_code != 200:
            raise RuntimeError("binding login failed")
        data = res.json()["data"]
        token = data["token"]
        token_id, secret = token.split("|",1)
        import hashlib
        if int(data["user"]["user_id"]) != uid or not scalar("SELECT EXISTS(SELECT 1 FROM personal_access_tokens WHERE id=%s AND tokenable_id=%s AND token=%s)",(int(token_id),uid,hashlib.sha256(secret.encode()).hexdigest())):
            raise RuntimeError("binding proof failed")
        report["render_db_binding"] = "VERIFIED"
        # Revoke only this disposable probe token.
        logout = requests.post(BASE+"/auth/logout",headers={"Accept":"application/json","Authorization":"Bearer "+token},timeout=45,allow_redirects=False)
        if logout.status_code != 204 or scalar("SELECT EXISTS(SELECT 1 FROM personal_access_tokens WHERE id=%s)",(int(token_id),)):
            raise RuntimeError("probe logout failed")
        guard()
        stage = "fixtures"
        today = dt.datetime.now(dt.timezone(dt.timedelta(hours=7))).date()
        historical = today - dt.timedelta(days=7)
        manifest = {"A":{"user_id":uid},"D":{"email":f"sec-v1-d-{RUN}@example.com"},"report_date":str(historical)}
        for role in ("B","C"):
            pwd = shared
            manifest[role] = {"user_id":insert("users","user_id",dict(full_name="SEC-"+role+" "+RUN,email=f"sec-v1-{role.lower()}-{RUN}@example.com",password_hash=bcrypt.hashpw(pwd.encode(),bcrypt.gensalt(rounds=12)).decode().replace("$2b$","$2y$",1)))}
        for role in ("A","B","C"):
            m = manifest[role]
            user = m["user_id"]
            tag = "SEC-"+role+"-"+RUN
            m["account_id"] = insert("accounts","account_id",dict(user_id=user,account_name=tag+" Cash",account_type="CASH",initial_balance=10000,status="ACTIVE"))
            if role=="C":
                continue
            m["account2_id"] = insert("accounts","account_id",dict(user_id=user,account_name=tag+" Bank",account_type="REGULAR",initial_balance=20000,status="ACTIVE"))
            for key,kind,need in (("income","INCOME",None),("expense","EXPENSE","ESSENTIAL"),("unused","EXPENSE","WANT")):
                m[key+"_id"] = insert("categories","category_id",dict(user_id=user,category_name=tag+" "+key,category_type=kind,need_type=need,status="ACTIVE"))
            income, expense = (2000,500) if role=="A" else (9000,800)
            for key,kind,amount in (("income","INCOME",income),("expense","EXPENSE",expense)):
                m[key+"_txn_id"] = insert("transactions","transaction_id",dict(account_id=m["account_id"],category_id=m[key+"_id"],transaction_type=kind,amount=amount,transaction_date=dt.datetime.combine(historical,dt.time(12)),note=tag+" "+key,status="COMPLETED"))
            m["budget_id"] = insert("budgets","budget_id",dict(user_id=user,name=tag+" Budget",limit_amount=10000,start_date=historical,end_date=today+dt.timedelta(days=30),status="ACTIVE"))
            m["goal_id"] = insert("saving_goals","goal_id",dict(user_id=user,name=tag+" Goal",target_amount=5000,start_date=historical,deadline=today+dt.timedelta(days=90),status="IN_PROGRESS"))
            m["contribution_id"] = insert("goal_contributions","contribution_id",dict(goal_id=m["goal_id"],account_id=m["account_id"],amount=100,contribution_date=today,note=tag,entry_type="CONTRIBUTION"))
            m["schedule_id"] = insert("recurring_schedules","schedule_id",dict(account_id=m["account_id"],category_id=m["expense_id"],name=tag+" Recurring",transaction_type="EXPENSE",amount=10,frequency="DAILY",start_date=today,next_occurrence=today+dt.timedelta(days=1),status="ACTIVE",revision=1))
            m["occurrence_id"] = insert("recurring_occurrences","occurrence_id",dict(schedule_id=m["schedule_id"],occurrence_date=today,status="PENDING",schedule_revision=1,snapshot_name=tag+" Recurring",snapshot_type="EXPENSE",snapshot_amount=10,snapshot_account_id=m["account_id"],snapshot_category_id=m["expense_id"],created_at=dt.datetime.now(dt.timezone.utc),updated_at=dt.datetime.now(dt.timezone.utc)))
            if scalar("SELECT count(*) FROM accounts WHERE user_id=%s",(user,)) != 2:
                raise RuntimeError("account count")
            if scalar("SELECT count(*) FROM categories WHERE user_id=%s",(user,)) != 3:
                raise RuntimeError("category count")
            if scalar("SELECT sum(amount) FROM transactions WHERE account_id=%s AND transaction_type='INCOME'",(m["account_id"],)) != income:
                raise RuntimeError("income oracle")
        if scalar("SELECT EXISTS(SELECT 1 FROM users WHERE email=%s)",(manifest["D"]["email"],)):
            raise RuntimeError("D exists")
        db.commit()
        report["manifest"] = manifest
        report["status"] = "FIXTURES_CREATED"
except Exception as exc:
    report["stage"] = stage
    report["error_type"] = type(exc).__name__
finally:
    (OUT/"fixtures.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
    print(json.dumps(report,indent=2))
raise SystemExit(0 if report["status"]=="FIXTURES_CREATED" else 1)
