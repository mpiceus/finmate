param([Parameter(Mandatory)][string]$Dataset,[switch]$AllowAI,[string]$ResumeFrom="",[string]$JMeterPath=$env:JMETER_PATH)
$ErrorActionPreference='Stop'
if(!$AllowAI){throw 'Explicit -AllowAI required'}
if($env:PER_CONFIRM -ne 'testing-per' -or $env:PER_DB_HOST -ne 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech'){throw 'Pinned testing-per confirmation required.'}
$jmeter=$JMeterPath
if (!$jmeter) { $cmd=Get-Command jmeter.bat -ErrorAction SilentlyContinue; if ($cmd) { $jmeter=$cmd.Source } }
if (!$jmeter) { throw 'Set JMETER_PATH or add JMeter to PATH.' }
$csv=Join-Path $PSScriptRoot 'tokens.csv'
if(!(Test-Path $jmeter) -or !(Test-Path $csv)){throw 'JMeter and fixture tokens required'}
$token=@(Import-Csv $csv)[0]
if($token.email -ne 'per-v2-001@example.com' -or !$token.token){throw 'Expected performance fixture token'}
$manifest=Get-Content (Join-Path $PSScriptRoot 'ai-image-manifest.json') -Raw | ConvertFrom-Json
if(@($manifest.images).Count -ne 11){throw 'Expected 11 images'}
$files=@(foreach($im in $manifest.images){
 $f=Join-Path (Join-Path $Dataset 'images') $im.filename
 if((Get-Item -LiteralPath $f).Length -ne $im.bytes -or (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash -ne $im.sha256){throw "Dataset mismatch: $($im.filename)"}
 (Resolve-Path -LiteralPath $f).Path
})
$prior=@()
if($ResumeFrom){
 $prior=@(Import-Csv (Join-Path $ResumeFrom 'results.jtl'))
 if($prior.Count -ne 6 -or @($prior | Where-Object {$_.success -eq 'true'}).Count -ne 5 -or $prior[5].responseCode -ne '504'){throw 'Resume requires original six-sample run with final HTTP 504'}
}
$out=Join-Path $PSScriptRoot ('results/AI-1-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $out | Out-Null
$list=Join-Path $out 'images.local.txt'
[IO.File]::WriteAllLines($list,[string[]]$files,(New-Object System.Text.UTF8Encoding($false)))
$meta=[ordered]@{test_case='TC-PER-AIQ-001';started_utc=[DateTime]::UtcNow.ToString('o');base_url='https://finmate-backend-per.onrender.com/api/v1';users=1;planned=33;spacing_seconds=13;target_p95_ms=60000;git_commit=(git -C $PSScriptRoot rev-parse HEAD);image_ids=@($manifest.images | ForEach-Object {$_.image_id})}
$meta | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $out 'run-metadata.json') -Encoding UTF8
function Run-Phase($name,$loops,$offset=0){
 $jtl=Join-Path $out "$name.jtl"
 & $jmeter -n -t (Join-Path $PSScriptRoot 'AI-dataset.jmx') "-Jcsv=$csv" "-Jimages=$list" "-Jloops=$loops" "-Joffset=$offset" '-Jhttpclient4.retrycount=0' '-Jjmeter.save.saveservice.output_format=csv' '-Jjmeter.save.saveservice.print_field_names=true' '-Jjmeter.save.saveservice.timestamp_format=ms' '-Jjmeter.save.saveservice.response_data=false' '-Jjmeter.save.saveservice.samplerData=false' '-Jjmeter.save.saveservice.requestHeaders=false' '-Jjmeter.save.saveservice.responseHeaders=false' -l $jtl -j (Join-Path $out "$name.log") | Out-Host
 if($LASTEXITCODE -ne 0){throw "JMeter failed: $name"}
}
try {
 if(!$ResumeFrom){
 Run-Phase smoke 1
 $smoke=@(Import-Csv (Join-Path $out 'smoke.jtl'))
 if($smoke.Count -ne 1 -or $smoke[0].success -ne 'true'){throw 'Smoke failed; no measured requests started'}
 Run-Phase results 33
 } else {
 Run-Phase continuation 27 6
 $first=Get-Content (Join-Path $ResumeFrom "results.jtl")
 $second=Get-Content (Join-Path $out "continuation.jtl")
 if($first[0] -ne $second[0]){throw "JTL headers differ; cannot merge"}
 @($first)+@($second | Select-Object -Skip 1) | Set-Content (Join-Path $out "results.jtl") -Encoding ASCII
 Copy-Item (Join-Path $ResumeFrom "results.jtl") (Join-Path $out "original.jtl")
 $meta["resume_from"]=(Resolve-Path $ResumeFrom).Path
 $meta["execution"]="split run; original failure retained"
 $meta | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $out "run-metadata.json") -Encoding utf8
 }
 $rows=@(Import-Csv (Join-Path $out 'results.jtl'))
 $ok=@($rows | Where-Object {$_.success -eq 'true'})
 $times=@($ok | ForEach-Object {[double]$_.elapsed} | Sort-Object)
 $p95=$null
 if($times.Count){$p95=$times[[int][Math]::Ceiling(.95*$times.Count)-1]}
 $verdict=if($rows.Count -ne 33){'INCOMPLETE_OR_ERROR'}elseif($ok.Count -ne 33){'FAIL'}elseif($p95 -le 60000){'PASS'}else{'FAIL'}
 $summary=[ordered]@{planned=33;attempted=$rows.Count;successful=$ok.Count;errors=($rows.Count-$ok.Count);p95_ms=$p95;verdict=$verdict}
 $summary | ConvertTo-Json | Set-Content (Join-Path $out 'verdict.json') -Encoding UTF8
 & python (Join-Path $PSScriptRoot 'summarize-results.py') (Join-Path $out 'results.jtl') --json (Join-Path $out 'summary.json') --csv (Join-Path $out 'summary.csv')
 & $jmeter -g (Join-Path $out 'results.jtl') -o (Join-Path $out 'dashboard') -j (Join-Path $out 'dashboard.log')
 $summary | ConvertTo-Json | Write-Host
} finally {
 Remove-Item -LiteralPath $list -ErrorAction SilentlyContinue
 Write-Host "Evidence: $out"
}
