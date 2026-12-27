param(
    [ValidateSet('AUT','ALL')][string]$Module = 'AUT',
    [string]$BackendPath = 'D:\finmate-st-v1\backend',
    [string]$EvidenceRoot = 'D:\finmate-evidence',
    [string]$Purpose = 'initial'
)
$ErrorActionPreference = 'Stop'
$base = 'http://127.0.0.1:8000'
$baseline = 'fbc98e78f0f35935d60596e8051456f697c251f5'
$run = "$Module-V1-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff')-$([guid]::NewGuid().ToString('N').Substring(0,8))"
$out = Join-Path $EvidenceRoot "V1\API\$Module\$run"
New-Item -ItemType Directory -Path $out -ErrorAction Stop | Out-Null
$xml = Join-Path $out "$run.xml"
$meta = [ordered]@{run_id=$run; baseline='BL-01'; module=$Module; started=(Get-Date -Format o); base_url=$base; purpose=$Purpose; source_sha='unverified'; test_sha='unverified'; source_dirty='unverified'; test_dirty='unverified'; spec_revision='fa2499379480d31683789d3a02971b7bcfe5f978'; fixture='unique synthetic API users'; runner='Newman'; exit_code=$null; status='PENDING'; xml_present=$false}
# spec revision below is the reviewed documentation commit, not a product SHA.
$meta.spec_revision='bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad'
$exitCode=2
function Invoke-GitChecked {
    param([string[]]$GitArgs)
    $gitExe = (Get-Command git.exe -ErrorAction Stop).Source
    $output = & $gitExe @GitArgs
    $code = $LASTEXITCODE
    if ($code -ne 0) { throw "Git failed (exit $code): $($GitArgs -join ' ')" }
    return $output
}
try {
    $meta.source_sha = [string](Invoke-GitChecked -GitArgs @('-C',$BackendPath,'rev-parse','HEAD'))
    $meta.test_sha = [string](Invoke-GitChecked -GitArgs @('-C',$PSScriptRoot,'rev-parse','HEAD'))
    if ($meta.source_sha -notmatch '^[0-9a-f]{40}    $meta.backend_path = $BackendPath
    $meta.source_reference = $baseline
    $diff = Invoke-GitChecked -GitArgs @('-C',$BackendPath,'diff','--name-only',$baseline,'HEAD','--','.')
    if ($diff -or $meta.source_dirty) { throw 'Backend differs from V1 reference or has local changes; verify baseline first' }
    if ($meta.test_dirty) { throw 'Test files have uncommitted changes' }
    $meta.server_checkout_verified = $false
    $null = Invoke-WebRequest -Uri "$base/api/health" -UseBasicParsing -TimeoutSec 10 -MaximumRedirection 0
    $newman = Get-Command newman -ErrorAction SilentlyContinue
    if (-not $newman) { throw 'Newman missing. Install once: npm install -g newman' }
    $meta.runner_version = (& newman --version | Select-Object -First 1)
    $arguments = @('run',(Join-Path $PSScriptRoot 'FinMate-V1.postman_collection.json'),'-e',(Join-Path $PSScriptRoot 'Local.postman_environment.json'),'--reporters','cli,junit','--reporter-junit-export',$xml,'--ignore-redirects','--timeout-request','15000','--delay-request','1000','--color','off')
    if ($Module -ne 'ALL') { $arguments += @('--folder',$Module) }
    & newman @arguments
    $exitCode = $LASTEXITCODE
    $meta.status = 'PENDING INVESTIGATION'
} catch {
    $meta.status = 'BLOCKED'
    $meta.reason = $_.Exception.Message
    Write-Warning $meta.reason
} finally {
    $meta.finished = Get-Date -Format o
    $meta.exit_code = $exitCode
    $meta.xml_present = Test-Path $xml
    $meta | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 (Join-Path $out 'metadata.json')
    Write-Host "Evidence: $out"
}
exit $exitCode
 -or $meta.test_sha -notmatch '^[0-9a-f]{40}    $meta.backend_path = $BackendPath
    $meta.source_reference = $baseline
    $diff = git -C $BackendPath diff --name-only $baseline HEAD -- .
    if ($LASTEXITCODE -ne 0) { throw 'Cannot compare backend against V1 reference' }
    if ($diff -or $meta.source_dirty) { throw 'Backend differs from V1 reference or has local changes; verify baseline first' }
    if ($meta.test_dirty) { throw 'Test files have uncommitted changes' }
    $meta.server_checkout_verified = $false
    $null = Invoke-WebRequest -Uri "$base/up" -UseBasicParsing -TimeoutSec 10 -MaximumRedirection 0
    $newman = Get-Command newman -ErrorAction SilentlyContinue
    if (-not $newman) { throw 'Newman missing. Install once: npm install -g newman' }
    $meta.runner_version = (& newman --version | Select-Object -First 1)
    $arguments = @('run',(Join-Path $PSScriptRoot 'FinMate-V1.postman_collection.json'),'-e',(Join-Path $PSScriptRoot 'Local.postman_environment.json'),'--reporters','cli,junit','--reporter-junit-export',$xml,'--ignore-redirects','--timeout-request','15000','--delay-request','1000','--color','off')
    if ($Module -ne 'ALL') { $arguments += @('--folder',$Module) }
    & newman @arguments
    $exitCode = $LASTEXITCODE
    $meta.status = 'PENDING INVESTIGATION'
} catch {
    $meta.status = 'BLOCKED'
    $meta.reason = $_.Exception.Message
    Write-Warning $meta.reason
} finally {
    $meta.finished = Get-Date -Format o
    $meta.exit_code = $exitCode
    $meta.xml_present = Test-Path $xml
    $meta | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 (Join-Path $out 'metadata.json')
    Write-Host "Evidence: $out"
}
exit $exitCode
) { throw 'Invalid Git SHA returned' }
    $meta.source_dirty = [bool](Invoke-GitChecked -GitArgs @('-C',$BackendPath,'status','--porcelain','--','.'))
    $meta.test_dirty = [bool](Invoke-GitChecked -GitArgs @('-C',$PSScriptRoot,'status','--porcelain','--','.'))
    $meta.backend_path = $BackendPath
    $meta.source_reference = $baseline
    $diff = git -C $BackendPath diff --name-only $baseline HEAD -- .
    if ($LASTEXITCODE -ne 0) { throw 'Cannot compare backend against V1 reference' }
    if ($diff -or $meta.source_dirty) { throw 'Backend differs from V1 reference or has local changes; verify baseline first' }
    if ($meta.test_dirty) { throw 'Test files have uncommitted changes' }
    $meta.server_checkout_verified = $false
    $null = Invoke-WebRequest -Uri "$base/up" -UseBasicParsing -TimeoutSec 10 -MaximumRedirection 0
    $newman = Get-Command newman -ErrorAction SilentlyContinue
    if (-not $newman) { throw 'Newman missing. Install once: npm install -g newman' }
    $meta.runner_version = (& newman --version | Select-Object -First 1)
    $arguments = @('run',(Join-Path $PSScriptRoot 'FinMate-V1.postman_collection.json'),'-e',(Join-Path $PSScriptRoot 'Local.postman_environment.json'),'--reporters','cli,junit','--reporter-junit-export',$xml,'--ignore-redirects','--timeout-request','15000','--delay-request','1000','--color','off')
    if ($Module -ne 'ALL') { $arguments += @('--folder',$Module) }
    & newman @arguments
    $exitCode = $LASTEXITCODE
    $meta.status = 'PENDING INVESTIGATION'
} catch {
    $meta.status = 'BLOCKED'
    $meta.reason = $_.Exception.Message
    Write-Warning $meta.reason
} finally {
    $meta.finished = Get-Date -Format o
    $meta.exit_code = $exitCode
    $meta.xml_present = Test-Path $xml
    $meta | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 (Join-Path $out 'metadata.json')
    Write-Host "Evidence: $out"
}
exit $exitCode
