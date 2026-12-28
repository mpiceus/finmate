# FinMate performance — local runner
Historical baseline fbc98e7; preserve historical results. New executions record actual checkout and independently verified deployment SHA. Target only finmate-backend-per and testing-per. Do not use production.

## Prerequisites
JMeter 5.6.3, Java, Python, PowerShell. Set JMETER_PATH to your jmeter.bat or add it to PATH. Set PER_CONFIRM=testing-per and PER_DB_HOST to the pinned host in run-per.ps1 only after verifying Render/Neon binding and deployment. Use existing approved synthetic fixtures; do not seed/reset from this branch. Historical setup-per.ps1, seed.php and reset-run.php remain on testing/performance-v2 for reference, not required to run existing fixtures. If fixtures are absent or cleanup is required, coordinate with the environment owner; do not run writes blindly.

Set PER_USER_PASSWORD privately; prepare-tokens.ps1 -Users 10 creates ignored tokens.csv from existing fixtures with 7s login spacing. Do not commit tokens. No concurrent security or performance runs.

## Run from repo root
```powershell
.\testing\performance\run-per.ps1 -Plan TXN -Smoke
.\testing\performance\run-per.ps1 -Plan RPT -Users 5
```
Smoke is read-only; verify results before measurement. AUT/AI one user. AI dataset runner requires -Dataset and -AllowAI, stress runner requires -AllowStress and precreated tokens. Write/mixed/stress require owner-approved cleanup plan before execution. Standard 1/5/10 users, 30s ramp, 300s hold, 3 repeats. Historical AI and stress results are not overwritten. Evidence under results/; retain metadata, JTL, summary and dashboard privately. Do not rerun completed measurements just for consolidation.
