param(
    [ValidateSet(25,50,100,200)][int]$Users=25,
    [ValidateRange(60,300)][int]$Hold=180,
    [switch]$ApproveHigherLoad
)
$ErrorActionPreference='Stop'
if($Users -gt 25 -and !$ApproveHigherLoad){throw 'Review previous stress evidence and resource limits before explicitly approving higher load.'}
if($env:PER_CONFIRM -ne 'testing-per' -or $env:PER_DB_HOST -ne 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech' -or !$env:PER_DB_PASSWORD){throw 'Isolated testing-per DB confirmation and credentials required'}
$root=Join-Path $PSScriptRoot 'results'
New-Item -ItemType Directory -Force -Path $root | Out-Null
$step=Join-Path $root ("stress-step-"+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $step | Out-Null
$log=Join-Path $step 'progress.txt'
function Log($msg){ "$(Get-Date -Format o) $msg" | Tee-Object -FilePath $log -Append | Write-Host }
function Verify($file){
    & php (Join-Path $PSScriptRoot 'verify-data.php') 200 | Tee-Object -FilePath $file | Write-Host
    if($LASTEXITCODE -ne 0){throw 'Fixture verification failed'}
}
try {
    Verify (Join-Path $step 'fixture-before.json')
    $csv=Join-Path $PSScriptRoot 'tokens.csv'
    $tokens=@()
    if(Test-Path $csv){$tokens=@(Import-Csv $csv)}
    if($tokens.Count -lt $Users){
        Log "Preparing $Users synthetic user tokens sequentially at the existing login rate limit"
        & (Join-Path $PSScriptRoot 'prepare-tokens.ps1') -Users $Users
        $tokens=@(Import-Csv $csv)
    }
    if($tokens.Count -lt $Users){throw 'Insufficient tokens'}
    $selected=@($tokens | Select-Object -First $Users)
    if(@($selected | Where-Object {!$_.token -or !$_.account_id -or !$_.category_id -or $_.email -notlike 'per-v2-*@example.com'}).Count -gt 0){throw 'Invalid synthetic fixtures'}
    if(@($selected.email | Sort-Object -Unique).Count -ne $Users){throw 'Duplicate synthetic users'}
    $before=@(Get-ChildItem $root -Directory | Select-Object -ExpandProperty Name)
    Log "START STRESS users=$Users ramp=30 hold=$Hold"
    & (Join-Path $PSScriptRoot 'run-per.ps1') -Plan STRESS -Users $Users -Ramp 30 -Hold $Hold -AllowStress
    $new=@(Get-ChildItem $root -Directory | Where-Object {$_.Name -notin $before -and $_.Name -like "STRESS-$Users-*"})
    if($new.Count -ne 1){throw 'Cannot identify unique new stress run; inspect before cleanup'}
    $dir=$new[0].FullName
    Log "RUN $($new[0].Name)"
    $meta=Get-Content (Join-Path $dir 'run-metadata.json') -Raw | ConvertFrom-Json
    $raw=@(Import-Csv (Join-Path $dir 'results.jtl'))
    $summary=@(Import-Csv (Join-Path $dir 'summary.csv'))
    $writes=@($raw | Where-Object {$_.label -eq 'TC-PER-TXN-002'})
    $success=@($writes | Where-Object {$_.success -eq 'true' -and $_.responseCode -eq '201'}).Count
    $reset=& php (Join-Path $PSScriptRoot 'reset-run.php') $meta.run_id
    if($LASTEXITCODE -ne 0){throw 'Reset failed; do not retry load'}
    $reset | Set-Content (Join-Path $dir 'reset-evidence.txt')
    $reset | Write-Host
    if(($reset -join ' ') -notmatch ('Removed '+$success+' completed income writes')){throw 'Write count mismatch; inspect JTL and reset evidence'}
    Verify (Join-Path $dir 'fixture-after.json')
    $summary | Format-Table label,n,p95,p99,max,errors,throughput -AutoSize
    $rawErrors=@($raw | Where-Object {$_.success -ne 'true'}).Count
    $insufficient=@($summary | Where-Object {[int]$_.n -lt 30}).Count
    $slow=@($summary | Where-Object {[double]$_.p95 -gt 2000}).Count
    Log "COMPLETE raw_samples=$($raw.Count) raw_errors=$rawErrors insufficient_labels=$insufficient p95_over_base_target_labels=$slow"
    if($rawErrors -gt 0 -or $insufficient -gt 0 -or $slow -gt 0 -or $summary.Count -ne 4){
        Log 'REVIEW REQUIRED: no automatic escalation; examine errors, latency, sample coverage and resource limits'
    } else {
        Log 'Review Render/Neon resource usage and obtain approval before next step; no automatic escalation'
    }
} catch {
    Log "STOPPED: $($_.Exception.Message)"
    Log 'Inspect latest run and any unreset writes before restarting. Do not automatically retry POST requests.'
    throw
}
