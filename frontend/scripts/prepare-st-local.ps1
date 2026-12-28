$ErrorActionPreference='Stop'
$frontend=Split-Path -Parent $PSScriptRoot
Push-Location $frontend
try {
 $null=Get-Command flutter -ErrorAction Stop
 $version=(& flutter --version | Out-String)
 if($LASTEXITCODE -ne 0 -or $version -notmatch 'Flutter 3\.50\.4\b'){throw 'Use Flutter 3.50.4 for this documented ST toolchain.'}
 $settings='android/settings.gradle.kts'
 $s=[IO.File]::ReadAllText((Resolve-Path $settings))
 $old='id("com.android.application") version "9.1.0"'
 $new='id("com.android.application") version "9.1.1"'
 if($s.Contains($old)){[IO.File]::WriteAllText((Resolve-Path $settings),$s.Replace($old,$new))}
 elseif(!$s.Contains($new)){throw 'Unexpected AGP version; inspect before changing.'}
 & flutter pub get
 if($LASTEXITCODE -ne 0){throw 'Dependency resolution failed'}
 & flutter analyze --no-fatal-infos --no-fatal-warnings integration_test/system
 if($LASTEXITCODE -ne 0){throw 'ST static analysis failed; do not start device tests'}
 Write-Host 'ST preflight complete. Local AGP/lockfile changes are intentional; record dirty state and do not commit without review.'
} finally {Pop-Location}
