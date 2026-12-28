param(
[ValidateSet('AUT','RPT','TXN','WRITE','CASH','MIX','STRESS','AI')][string]$Plan='TXN',
[ValidateRange(1,200)][int]$Users=1,
[ValidateRange(1,120)][int]$Ramp=30,
[ValidateRange(1,1800)][int]$Hold=300,
[string]$Image='',
[switch]$AllowAI,
[switch]$AllowStress,
[switch]$Smoke,
[string]$JMeterPath=$env:JMETER_PATH
)
$ErrorActionPreference='Stop'
if(!$env:HEAP){$env:HEAP='-Xms128m -Xmx512m -XX:MaxMetaspaceSize=256m'}
$jmeter=$JMeterPath
if (!$jmeter) { $cmd=Get-Command jmeter.bat -ErrorAction SilentlyContinue; if ($cmd) { $jmeter=$cmd.Source } }
if (!$jmeter) { throw 'Set JMETER_PATH to jmeter.bat or add JMeter to PATH.' }
if(!(Test-Path $jmeter)){throw "JMeter not found at $jmeter"}
if($Plan -eq 'STRESS' -and !$AllowStress){throw 'Explicit -AllowStress required'}
if($Plan -eq 'AI' -and (!$AllowAI -or !(Test-Path -LiteralPath $Image))){throw 'Explicit -AllowAI and a local image path are required'}
if($Users -gt 10 -and ($Plan -ne 'STRESS' -or !$AllowStress)){throw 'Plans above 10 users require explicit stress approval'}
$csv=Join-Path $PSScriptRoot 'tokens.csv'
if(!(Test-Path $csv)){throw 'Prepare tokens first'}
if(@(Import-Csv $csv).Count -lt $Users){throw 'Insufficient tokens'}
if($Plan -in @('AUT','AI') -and $Users -ne 1){throw 'This plan requires one user'}
if($Plan -in @('AUT','AI') -and !$env:PER_USER_PASSWORD){throw 'Set PER_USER_PASSWORD'}
if($Plan -eq 'AI'){$Image=(Resolve-Path -LiteralPath $Image).Path}
if($Smoke -and $Plan -notin @('RPT','TXN','CASH')){throw 'Smoke is restricted to read plans'}
if($Smoke){$Ramp=1;$Hold=15}
if($env:PER_CONFIRM -ne 'testing-per' -or $env:PER_DB_HOST -ne 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech'){throw 'Set PER_CONFIRM=testing-per and the pinned testing-per Neon host.'}
$id=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$out=Join-Path $PSScriptRoot "results/$Plan-$Users-$id"
New-Item -ItemType Directory -Path $out | Out-Null
$date=Get-Date -Format yyyy-MM-dd
$from=(Get-Date).AddDays(-89).ToString('yyyy-MM-dd')
$steady=(!$Smoke -and $Plan -in @('RPT','TXN','WRITE','CASH','MIX','STRESS'))
$meta=[ordered]@{run_id=$id;started_utc=[DateTime]::UtcNow.ToString('o');plan=$Plan;users=$Users;ramp_seconds=$Ramp;hold_seconds=$Hold;duration_seconds=($Ramp+$Hold);base_url='https://finmate-backend-per.onrender.com/api/v1';git_commit=(git -C (Join-Path $PSScriptRoot '..\..') rev-parse HEAD);machine=$env:COMPUTERNAME;warmup_separate=$steady;steady_window_seconds=$(if($steady){$Hold}else{0});smoke=[bool]$Smoke}
$meta | ConvertTo-Json | Set-Content (Join-Path $out 'run-metadata.json') -Encoding utf8
$jmArgs=@('-n','-t',(Join-Path $PSScriptRoot "$Plan.jmx"),"-Jcsv=$csv","-Jusers=$Users","-Jramp=$Ramp","-Jduration=$($Ramp+$Hold)","-Jrun=$id","-Jdate=$date","-Jfrom=$from","-Jimage=$Image",'-Jhost=finmate-backend-per.onrender.com','-Jprotocol=https','-Jwarmup=false','-Jjmeter.save.saveservice.output_format=csv','-Jjmeter.save.saveservice.print_field_names=true','-Jjmeter.save.saveservice.timestamp_format=ms','-Jjmeter.save.saveservice.response_data=false','-Jjmeter.save.saveservice.samplerData=false','-Jjmeter.save.saveservice.requestHeaders=false','-Jjmeter.save.saveservice.responseHeaders=false','-l',(Join-Path $out 'results.jtl'),'-j',(Join-Path $out 'jmeter.log'))
if($steady){
    $warmArgs=@('-n','-t',(Join-Path $PSScriptRoot 'TXN.jmx'),"-Jcsv=$csv",'-Jusers=1','-Jramp=1','-Jduration=16','-Jjmeter.save.saveservice.output_format=csv','-Jjmeter.save.saveservice.print_field_names=true','-Jjmeter.save.saveservice.timestamp_format=ms','-l',(Join-Path $out 'warmup.jtl'),'-j',(Join-Path $out 'warmup.log'))
    & $jmeter @warmArgs
    if($LASTEXITCODE -ne 0){throw 'Warm-up execution failed'}
    $warm=@(Import-Csv (Join-Path $out 'warmup.jtl'))
    if(!$warm.Count -or @($warm | Where-Object {$_.success -ne 'true'}).Count){throw 'Warm-up failed; inspect warmup.jtl'}
}
& $jmeter @jmArgs
if($LASTEXITCODE -ne 0){throw 'JMeter failed; inspect log'}
$analysis=Join-Path $out 'results.jtl'
if($steady){
    $analysis=Join-Path $out 'steady.jtl'
    & python (Join-Path $PSScriptRoot 'split-steady.py') (Join-Path $out 'results.jtl') (Join-Path $out 'jmeter.log') $Ramp $Hold $analysis (Join-Path $out 'window.json')
    if($LASTEXITCODE -ne 0){throw 'Steady window extraction failed'}
}
& python (Join-Path $PSScriptRoot 'summarize-results.py') $analysis --json (Join-Path $out 'summary.json') --csv (Join-Path $out 'summary.csv')
if($LASTEXITCODE -ne 0){throw 'Summary failed'}
& $jmeter -g $analysis -o (Join-Path $out 'dashboard') -j (Join-Path $out 'dashboard.log')
if($LASTEXITCODE -ne 0){throw 'Dashboard generation failed'}
Write-Host "Evidence: $out"
