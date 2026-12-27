param([ValidateRange(1,200)][int]$FixtureUsers=200,[ValidateRange(1,200)][int]$TokenUsers=10)
$ErrorActionPreference='Stop'
if($TokenUsers -gt $FixtureUsers){throw 'TokenUsers cannot exceed FixtureUsers'}
$env:PER_DB_HOST='ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech'
$env:PER_CONFIRM='testing-per'
if(!$env:PER_DB_PASSWORD){$env:PER_DB_PASSWORD=[System.Net.NetworkCredential]::new('',(Read-Host 'Neon testing-per DB password' -AsSecureString)).Password}
if(!$env:PER_USER_PASSWORD){$env:PER_USER_PASSWORD=[System.Net.NetworkCredential]::new('',(Read-Host 'Choose fixture user password (12+ characters; keep for subsequent login)' -AsSecureString)).Password}
if(!$env:PER_DB_MAX_BYTES){$env:PER_DB_MAX_BYTES=Read-Host 'Verified available database storage limit in bytes (check Neon project quota, including other branches)'}
& php (Join-Path $PSScriptRoot 'seed.php') $FixtureUsers
if($LASTEXITCODE -ne 0){throw 'Seed failed; do not proceed'}
$out=Join-Path $PSScriptRoot 'results/setup'
New-Item -ItemType Directory -Force -Path $out | Out-Null
& php (Join-Path $PSScriptRoot 'verify-data.php') $FixtureUsers | Tee-Object -FilePath (Join-Path $out 'verify.json')
if($LASTEXITCODE -ne 0){throw 'Fixture verification failed'}
& (Join-Path $PSScriptRoot 'prepare-tokens.ps1') -Users $TokenUsers
Write-Host 'Setup complete. Use run-per.ps1 -Plan TXN -Smoke for first read-only smoke.'
