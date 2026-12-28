param([ValidateRange(25,200)][int]$Users=25,[ValidateRange(60,300)][int]$Hold=180,[switch]$AllowStress)
$ErrorActionPreference='Stop'
if(!$AllowStress){throw 'Explicit -AllowStress required; no stress run starts by default.'}
if($env:PER_CONFIRM -ne 'testing-per' -or $env:PER_DB_HOST -ne 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech'){throw 'Pinned testing-per confirmation required.'}
$csv=Join-Path $PSScriptRoot 'tokens.csv'
if(!(Test-Path -LiteralPath $csv)){throw 'Pre-created tokens.csv required; this runner never prepares fixtures.'}
$tokens=@(Import-Csv -LiteralPath $csv)
if($tokens.Count -lt $Users){throw 'Insufficient pre-created tokens.'}
if(@($tokens | Select-Object -First $Users | Where-Object {$_.email -notlike 'per-v2-*@example.com' -or !$_.token -or !$_.account_id -or !$_.category_id}).Count){throw 'Fixture token validation failed.'}
& (Join-Path $PSScriptRoot 'run-per.ps1') -Plan STRESS -Users $Users -Ramp 30 -Hold $Hold -AllowStress
if($LASTEXITCODE -ne 0){throw 'Stress JMeter run failed.'}
