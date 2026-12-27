param(
[ValidateSet('AUT','RPT','TXN','WRITE','CASH','MIX','STRESS','COLD','AI')][string]$Plan='TXN',
[ValidateRange(1,200)][int]$Users=1,
[ValidateRange(1,120)][int]$Ramp=30,
[ValidateRange(1,1800)][int]$Hold=300,
[string]$Image='',
[switch]$AllowStress,
[switch]$AllowAI
)
$ErrorActionPreference='Stop'
if($Plan -eq 'STRESS' -and !$AllowStress){throw 'Explicit -AllowStress required'}
if($Users -gt 10 -and ($Plan -ne 'STRESS' -or !$AllowStress)){throw 'Use approved stress plan for >10 users'}
if($Plan -eq 'AI' -and (!$AllowAI -or !(Test-Path $Image))){throw 'Explicit AI approval and image required'}
if($Plan -eq 'AUT'){throw 'AUT needs dedicated paced credential plan; not yet validated'}
$csv=Join-Path $PSScriptRoot 'tokens.csv'
if(!(Test-Path $csv)){throw 'Prepare tokens first'}
if(@(Import-Csv $csv).Count -lt $Users){throw 'Insufficient tokens'}
$id=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$out=Join-Path $PSScriptRoot "results/$Plan-$Users-$id"
New-Item -ItemType Directory -Path $out | Out-Null
$date=Get-Date -Format yyyy-MM-dd
$from=(Get-Date).AddDays(-89).ToString('yyyy-MM-dd')
& jmeter -n -t (Join-Path $PSScriptRoot "$Plan.jmx") "-Jcsv=$csv" "-Jusers=$Users" "-Jramp=$Ramp" "-Jduration=$($Ramp+$Hold)" "-Jrun=$id" "-Jdate=$date" "-Jfrom=$from" "-Jimage=$Image" -l "$out/results.jtl" -j "$out/jmeter.log" -e -o "$out/dashboard"
if($LASTEXITCODE -ne 0){throw 'JMeter failed; inspect log'}
& python (Join-Path $PSScriptRoot 'summarize-results.py') "$out/results.jtl" | Set-Content "$out/summary.jsonl"
if($LASTEXITCODE -ne 0){throw 'Summary failed'}
Write-Host "Evidence: $out"
