[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z]+$')][string]$Module,
    [string]$Filter,
    [string]$Device = 'emulator-5554',
    [ValidateSet('V1','V2')][string]$Baseline = 'V1',
    [string]$EvidenceRoot = 'D:\finmate-evidence',
    [string]$ApiBaseUrl,
    [switch]$NoDemo
)
$ErrorActionPreference = 'Stop'
$Module = $Module.ToUpperInvariant()
$frontend = Split-Path -Parent $PSScriptRoot
Push-Location $frontend
try {
    $test = "integration_test/system/$($Module.ToLowerInvariant())_system_test.dart"
    if (!(Test-Path $test)) { throw "Test file not found: $test" }
    if (!$env:ST_PASSWORD_A) { throw 'Set ST_PASSWORD_A locally before running.' }
    if ($Module -eq 'ACC' -and !$env:ST_PASSWORD_B) { throw 'Set ST_PASSWORD_B locally before running ACC.' }
    $isEmulator = $Device -match '^emulator-\d+
    $null = Get-Command flutter,dart,git -ErrorAction Stop
    & dart pub global run junitreport:tojunit --help *> $null
    if ($LASTEXITCODE -ne 0) { throw 'Install converter: dart pub global activate junitreport' }
    $runId = "$Module-$Baseline-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff')"
    $dir = Join-Path (Join-Path (Join-Path $EvidenceRoot $Baseline) 'ST') $Module
    $dir = Join-Path $dir $runId
    New-Item -ItemType Directory -Path $dir -ErrorAction Stop | Out-Null
    $json = Join-Path $dir "$runId.json"
    $xml = Join-Path $dir "$runId.xml"
    $meta = Join-Path $dir 'metadata.json'
    $sha = (& git rev-parse HEAD | Out-String).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Cannot determine Git SHA.' }
    $metadata = [ordered]@{
        run_id=$runId; baseline=$Baseline; module=$Module; filter=$Filter
        checkout_sha=$sha; dirty_state=@(& git status --short)
        start=(Get-Date).ToString('o'); device=$Device; api=$ApiBaseUrl
        android_model=(& adb -s $Device shell getprop ro.product.model | Out-String).Trim()
        android_version=(& adb -s $Device shell getprop ro.build.version.release | Out-String).Trim()
        android_api_level=(& adb -s $Device shell getprop ro.build.version.sdk | Out-String).Trim()
        flutter_version=(& flutter --version | Out-String).Trim()
        os=[Environment]::OSVersion.VersionString
        test_file=$test; demo=(-not $NoDemo.IsPresent)
        fixture='ST user A/B as applicable'; database='Verify local finmate_test before execution'
    }
    $metadata | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 $meta
    $argsList = @('test',$test,'-d',$Device,'--machine',
        "--dart-define=API_BASE_URL=$ApiBaseUrl",
        "--dart-define=ST_PASSWORD_A=$env:ST_PASSWORD_A",
        '--dart-define=ENABLE_PASSWORD_CHANGE=true',
        "--dart-define=ST_DEMO=$((-not $NoDemo.IsPresent).ToString().ToLowerInvariant())")
    if ($env:ST_PASSWORD_B) { $argsList += "--dart-define=ST_PASSWORD_B=$env:ST_PASSWORD_B" }
    if ($Filter) { $argsList += @('--name',$Filter) }
    Write-Host "Running $runId on $Device"
    # Keep stdout machine-readable; do not merge stderr into JSON.
    & flutter @argsList | Tee-Object -FilePath $json
    $testExit = $LASTEXITCODE
    # PowerShell 5 Tee-Object uses UTF-16; Get-Content decodes it before piping.
    Get-Content $json | & dart pub global run junitreport:tojunit --output $xml
    $convertExit = $LASTEXITCODE
    $valid = $false
    if ($convertExit -eq 0 -and (Test-Path $xml)) {
        try {
            [xml]$report = Get-Content $xml -Raw
            $valid = @($report.SelectNodes('//testcase')).Count -gt 0
        } catch { $valid = $false }
    }
    $metadata['end'] = (Get-Date).ToString('o')
    $metadata['test_exit_code'] = $testExit
    $metadata['converter_exit_code'] = $convertExit
    $metadata['xml_has_testcases'] = $valid
    $metadata | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 $meta
    Write-Host "Evidence: $dir"
    if (!$valid) { Write-Warning 'XML missing or invalid; retain JSON and investigate.' }
    if ($testExit -ne 0) { exit $testExit }
    if (!$valid) { exit 2 }
    exit 0
} finally { Pop-Location }

    $expectedApi = if ($isEmulator) { 'http://10.0.2.2:8000/api/v1' } else { 'http://127.0.0.1:8000/api/v1' }
    if (!$ApiBaseUrl) { $ApiBaseUrl = $expectedApi }
    if ($ApiBaseUrl -ne $expectedApi) { throw 'API URL must match the selected local Android device.' }
    $null = Get-Command adb -ErrorAction Stop
    $deviceState = (& adb -s $Device get-state | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $deviceState -ne 'device') { throw 'Selected Android device is not ready.' }
    if (!$isEmulator) {
        & adb -s $Device reverse tcp:8000 tcp:8000
        if ($LASTEXITCODE -ne 0) { throw 'ADB reverse failed.' }
    }
    $null = Get-Command flutter,dart,git -ErrorAction Stop
    & dart pub global run junitreport:tojunit --help *> $null
    if ($LASTEXITCODE -ne 0) { throw 'Install converter: dart pub global activate junitreport' }
    $runId = "$Module-$Baseline-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff')"
    $dir = Join-Path (Join-Path (Join-Path $EvidenceRoot $Baseline) 'ST') $Module
    $dir = Join-Path $dir $runId
    New-Item -ItemType Directory -Path $dir -ErrorAction Stop | Out-Null
    $json = Join-Path $dir "$runId.json"
    $xml = Join-Path $dir "$runId.xml"
    $meta = Join-Path $dir 'metadata.json'
    $sha = (& git rev-parse HEAD | Out-String).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Cannot determine Git SHA.' }
    $metadata = [ordered]@{
        run_id=$runId; baseline=$Baseline; module=$Module; filter=$Filter
        checkout_sha=$sha; dirty_state=@(& git status --short)
        start=(Get-Date).ToString('o'); device=$Device; api=$ApiBaseUrl
        flutter_version=(& flutter --version | Out-String).Trim()
        os=[Environment]::OSVersion.VersionString
        test_file=$test; demo=(-not $NoDemo.IsPresent)
        fixture='ST user A/B as applicable'; database='Verify local finmate_test before execution'
    }
    $metadata | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 $meta
    $argsList = @('test',$test,'-d',$Device,'--machine',
        "--dart-define=API_BASE_URL=$ApiBaseUrl",
        "--dart-define=ST_PASSWORD_A=$env:ST_PASSWORD_A",
        '--dart-define=ENABLE_PASSWORD_CHANGE=true',
        "--dart-define=ST_DEMO=$((-not $NoDemo.IsPresent).ToString().ToLowerInvariant())")
    if ($env:ST_PASSWORD_B) { $argsList += "--dart-define=ST_PASSWORD_B=$env:ST_PASSWORD_B" }
    if ($Filter) { $argsList += @('--name',$Filter) }
    Write-Host "Running $runId on $Device"
    # Keep stdout machine-readable; do not merge stderr into JSON.
    & flutter @argsList | Tee-Object -FilePath $json
    $testExit = $LASTEXITCODE
    # PowerShell 5 Tee-Object uses UTF-16; Get-Content decodes it before piping.
    Get-Content $json | & dart pub global run junitreport:tojunit --output $xml
    $convertExit = $LASTEXITCODE
    $valid = $false
    if ($convertExit -eq 0 -and (Test-Path $xml)) {
        try {
            [xml]$report = Get-Content $xml -Raw
            $valid = @($report.SelectNodes('//testcase')).Count -gt 0
        } catch { $valid = $false }
    }
    $metadata['end'] = (Get-Date).ToString('o')
    $metadata['test_exit_code'] = $testExit
    $metadata['converter_exit_code'] = $convertExit
    $metadata['xml_has_testcases'] = $valid
    $metadata | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 $meta
    Write-Host "Evidence: $dir"
    if (!$valid) { Write-Warning 'XML missing or invalid; retain JSON and investigate.' }
    if ($testExit -ne 0) { exit $testExit }
    if (!$valid) { exit 2 }
    exit 0
} finally { Pop-Location }
