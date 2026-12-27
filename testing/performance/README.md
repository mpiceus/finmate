# FinMate V2 performance fixtures

Baseline fbc98e7. Local CLI, PHP with pdo_pgsql. Never use production credentials.
The generator accepts 1–200 synthetic users, defaults to 10. Each has two accounts, ten categories and 1,000 transactions over the last 90 days. Initial balance is 10,000,000 per account; 200 income and 800 expense entries per user. Only two categories are used by historical transactions. The probe account is preserved and excluded from workload.
 
PowerShell, from repository root:
```powershell
$env:PER_DB_HOST = 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech'
$env:PER_CONFIRM = 'testing-per'
$env:PER_DB_PASSWORD = [System.Net.NetworkCredential]::new('',(Read-Host 'Neon test password' -AsSecureString)).Password
$env:PER_USER_PASSWORD = [System.Net.NetworkCredential]::new('',(Read-Host 'Synthetic user password (12+ chars)' -AsSecureString)).Password
php testing/performance/seed.php 200
Remove-Item Env:PER_DB_PASSWORD
```
Verify host in Neon before execution. Script refuses existing non-probe users, so do not rerun after success; a separately reviewed reset is required. Choose 200 only if quota permits. Smaller fixtures require a reset before expansion. No load is sent by this script. Credentials are local only. Direct inserts bypass application initialization; fixture is intended for transaction/report performance, not complete registration or AI coverage. Token preparation and JMeter plans are pending. No execution evidence yet.
