param([switch]$IncludeWrites)
$ErrorActionPreference='Stop'
$root=Join-Path $PSScriptRoot 'results'
New-Item -ItemType Directory -Force -Path $root | Out-Null
$batch=Join-Path $root ("batch-"+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $batch | Out-Null
$log=Join-Path $batch 'progress.txt'
function Log($msg) { "$(Get-Date -Format o) $msg" | Tee-Object -FilePath $log -Append | Write-Host }
if(!$env:PER_USER_PASSWORD){throw 'PER_USER_PASSWORD is missing; use the existing configured PowerShell session'}
if(@(Import-Csv (Join-Path $PSScriptRoot 'tokens.csv')).Count -lt 10){throw 'Need 10 prepared tokens'}
function Verify($file) {
    & php (Join-Path $PSScriptRoot 'verify-data.php') 200 | Tee-Object -FilePath $file | Write-Host
    if($LASTEXITCODE -ne 0){throw 'Fixture verification failed'}
}
function Run($plan,$users,$hold) {
    Log "START $plan users=$users hold=$hold"
    $before=@(Get-ChildItem $root -Directory | Select-Object -ExpandProperty Name)
    & (Join-Path $PSScriptRoot 'run-per.ps1') -Plan $plan -Users $users -Hold $hold
    $new=@(Get-ChildItem $root -Directory | Where-Object {$_.Name -notin $before -and $_.Name -like "$plan-$users-*"})
    if($new.Count -ne 1){throw 'Cannot identify unique new run; stop and inspect'}
    $dir=$new[0].FullName
    $summary=@(Import-Csv (Join-Path $dir 'summary.csv'))
    if(!$summary.Count){throw 'Missing summary rows'}
    foreach($r in $summary){Log ("RESULT "+$new[0].Name+" "+$r.label+" n="+$r.n+" p95="+$r.p95+" errors="+$r.errors)}
    if($plan -in @('WRITE','MIX')){
        $meta=Get-Content (Join-Path $dir 'run-metadata.json') -Raw | ConvertFrom-Json
        $raw=@(Import-Csv (Join-Path $dir 'results.jtl') | Where-Object {$_.label -eq 'TC-PER-TXN-002'})
        $success=@($raw | Where-Object {$_.success -eq 'true' -and $_.responseCode -eq '201'}).Count
        $reset=& php (Join-Path $PSScriptRoot 'reset-run.php') $meta.run_id
        if($LASTEXITCODE -ne 0){throw 'Reset failed; stop before next run'}
        $reset | Set-Content (Join-Path $dir 'reset-evidence.txt')
        $reset | Write-Host
        if(($reset -join ' ') -notmatch ('Removed '+$success+' completed income writes')){throw 'Write count mismatch; inspect raw JTL and reset evidence'}
        Verify (Join-Path $dir 'fixture-after.json')
    }
    if(@($summary | Where-Object {[int]$_.errors -gt 0}).Count){throw 'Request errors detected; inspect before proceeding'}
    Log "DONE $($new[0].Name)"
}
try {
    # CASH is being executed separately; never repeat it in this batch.
    foreach($u in @(1,5,10)){
        $completed=@(Get-ChildItem $root -Directory -Filter "CASH-$u-*" | Where-Object {
            (Test-Path (Join-Path $_.FullName 'summary.csv')) -and
            (Test-Path (Join-Path $_.FullName 'window.json')) -and
            (Test-Path (Join-Path $_.FullName 'dashboard/index.html'))
        })
        if(!$completed.Count){throw "CASH users=$u has no complete evidence; finish the existing CASH loop first"}
        Log "SKIP CASH users=$u (existing completed evidence)"
    }
    Log 'SKIP TXN and RPT (already executed)'
    Run 'AUT' 1 300
    Log 'SKIP STRESS, COLD, AI (separate approval or environment prerequisites)'
    if($IncludeWrites){
        Verify (Join-Path $batch 'fixture-before.json')
        foreach($u in @(1,5,10)){Run 'WRITE' $u 150}
        foreach($u in @(5,10)){Run 'MIX' $u 180}
    }
    Log 'BATCH COMPLETE'
} catch {
    Log "BATCH STOPPED: $($_.Exception.Message)"
    throw
}
