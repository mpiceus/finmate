# FinMate V2 performance testing
Baseline fbc98e7; dedicated Render finmate-backend-per and Neon testing-per. No production credentials.
## Safety boundary
The remote runner is restricted to the dedicated Render service `finmate-backend-per` and Neon project `testing-per`. Do not provide production URLs or credentials. CI never seeds or resets the database and never invokes the AI or STRESS plans. Prepare fixtures and `tokens.csv` out of band only after separately verifying the isolated testing-per environment; do not commit `tokens.csv`.

## Setup (PowerShell from repo root)
```powershell
git pull --ff-only origin testing/performance-v2
.\testing\performance\setup-per.ps1
```
Enter the test DB password, a chosen synthetic-user password (12+ characters), and verified available database storage budget in bytes. Never paste secrets into chat or Git. The conservative estimate and actual DB size checks are not guarantees of Neon project-wide storage consumption. Default fixtures: 200 users, 400 accounts, 2,000 categories, 200,000 transactions, 200 each budgets/goals/schedules. Default tokens: 10. Existing probe preserved. No load test starts during setup. Seed refuses existing fixtures; after a successful seed do not rerun it; run verify-data.php 200 and prepare-tokens.ps1 -Users 10 independently if later steps fail. Direct SQL bypasses registration initialization. Data spans previous 90 days, 20% income, 80% expense; amounts/categories varied.
## GUI
```powershell
& 'D:\Tools\apache-jmeter-5.6.3\bin\jmeter.bat' -t (Resolve-Path 'testing/performance/FinMate-Performance-V2.jmx')
```
All eight groups and listeners disabled in overview; use independent plans for execution. Do not enable all at once.
## First smoke
```powershell
.\testing\performance\run-per.ps1 -Plan TXN -Smoke
```
Inspect JTL, log, summary.csv/json and dashboard under results. Official measurement is not approved until smoke succeeds. AUT one thread 30 samples 7s spacing; AI one request and explicit approval; STRESS explicit approval. Standard 1/5/10 users, 30s ramp, 300s hold, 3 repeats; mixed 40/30/20/10. Reset writes by exact run ID using reset-run.php <run-id>, with DB env retained. Verify before/after. Official read/write/mixed/stress runs use separate warm-up and steady-window filtering. AI credentials and approved private images are external prerequisites. Measured results are documented on docs/business-spec; do not rerun completed batches. Never commit tokens or sensitive raw evidence.
