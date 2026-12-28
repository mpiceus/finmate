param(
 [Parameter(Mandatory)][ValidateSet('AUT','ACC','CAT','TXN','REC','BUD','SAV','RPT')][string]$Module,
 [string]$BaseUrl='http://127.0.0.1:8000',
 [switch]$ConfirmIsolatedDatabase
)
$ErrorActionPreference='Stop'
if (!$ConfirmIsolatedDatabase) { throw 'Verify the disposable local database first.' }
if ($BaseUrl -notmatch '^http://127\.0\.0\.1:[0-9]{1,5}$') { throw 'Loopback API only.' }
$null=Get-Command newman -ErrorAction Stop
$null=Invoke-RestMethod "$BaseUrl/api/health" -TimeoutSec 10
$root=Join-Path $PSScriptRoot 'results'
$out=Join-Path $root "$Module-$(Get-Date -Format yyyyMMdd-HHmmss-fff)"
New-Item -ItemType Directory -Path $out -Force | Out-Null
@{module=$Module;checkout_sha=(git -C $PSScriptRoot rev-parse HEAD);api=$BaseUrl;start=(Get-Date).ToString('o')} | ConvertTo-Json | Set-Content (Join-Path $out 'metadata.json')
& newman run (Join-Path $PSScriptRoot 'FinMate-V1.postman_collection.json') --env-var "baseUrl=$BaseUrl" --folder $Module --reporters junit --reporter-junit-export (Join-Path $out 'newman.xml') --ignore-redirects --timeout-request 45000 --delay-request 7000
$rc=$LASTEXITCODE
Set-Content (Join-Path $out 'exit.txt') $rc
Write-Host "Evidence: $out"
exit $rc
