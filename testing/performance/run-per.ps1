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
$jmeter='D:\Tools\apache-jmeter-5.6.3\bin\jmeter.bat'
if(!(Test-Path $jmeter)){throw "JMeter not found at $jmeter"}
if($Plan -eq 'STRESS' -and !$AllowStress){throw 'Explicit -AllowStress required'}
if($Users -gt 10 -and ($Plan -ne 'STRESS' -or !$AllowStress)){throw 'Use approved stress plan for >10 users'}
if($Plan -eq 'AI' -and (!$AllowAI -or !(Test-Path $Image))){throw 'Explicit AI approval and image required'}
if($Plan -eq 'COLD' -and !$env:PER_COLD_CONFIRMED){throw 'Set PER_COLD_CONFIRMED only after confirming Render service is sleeping.'}
$csv=Join-Path $PSScriptRoot 'tokens.csv'
if(!(Test-Path $csv)){throw 'Prepare tokens first'}
if(@(Import-Csv $csv).Count -lt $Users){throw 'Insufficient tokens'}
$id=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$out=Join-Path $PSScriptRoot "results/$Plan-$Users-$id"
New-Item -ItemType Directory -Path $out | Out-Null
$date=Get-Date -Format yyyy-MM-dd
$from=(Get-Date).AddDays(-89).ToString('yyyy-MM-dd')
$meta=[ordered]@{run_id=$id;started_utc=[DateTime]::UtcNow.ToString('o');plan=$Plan;users=$Users;ramp_seconds=$Ramp;hold_seconds=$Hold;duration_seconds=($Ramp+$Hold);base_url='https://finmate-backend-per.onrender.com/api/v1';git_commit=(git -C (Join-Path $PSScriptRoot '..\..') rev-parse HEAD);machine=$env:COMPUTERNAME;warmup_separate=$true}
$meta | ConvertTo-Json | Set-Content (Join-Path $out 'run-metadata.json') -Encoding utf8
$args=@('-n','-t',(Join-Path $PSScriptRoot "$Plan.jmx"),"-Jcsv=$csv","-Jusers=$Users","-Jramp=$Ramp","-Jduration=$($Ramp+$Hold)","-Jrun=$id","-Jdate=$date","-Jfrom=$from","-Jimage=$Image",'-Jhost=finmate-backend-per.onrender.com','-Jprotocol=https','-Jwarmup=false','-l',(Join-Path $out 'results.jtl'),'-j',(Join-Path $out 'jmeter.log'),'-e','-o',(Join-Path $out 'dashboard'))
& $jmeter @args
if($LASTEXITCODE -ne 0){throw 'JMeter failed; inspect log'}
& python (Join-Path $PSScriptRoot 'summarize-results.py') (Join-Path $out 'results.jtl') --json (Join-Path $out 'summary.json') --csv (Join-Path $out 'summary.csv')
if($LASTEXITCODE -ne 0){throw 'Summary failed'}
Write-Host "Evidence: $out"
