param(
    [switch]$ApproveProviderUpload,
    [string]$EvaluateOnly,
    [string]$BaseUrl = 'http://127.0.0.1:8000'
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
if ($EvaluateOnly) {
    python (Join-Path $root 'evaluate_ai_results.py') $EvaluateOnly
    if ($LASTEXITCODE -ne 0) { throw 'Evaluation failed' }
    return
}
if (-not $ApproveProviderUpload) {
    throw 'Explicit -ApproveProviderUpload is required for real OCR/Gemini requests.'
}
if (-not $env:FINMATE_AI_TEST_TOKEN) { throw 'Set FINMATE_AI_TEST_TOKEN first.' }
python (Join-Path $root 'run_ai_evaluation.py') --base-url $BaseUrl --approve-provider-upload
if ($LASTEXITCODE -ne 0) { throw 'Runner failed; inspect local results before any rerun.' }
Write-Host 'Run complete or stopped early. Use -EvaluateOnly with the printed result directory.'
