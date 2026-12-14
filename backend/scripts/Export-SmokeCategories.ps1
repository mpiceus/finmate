# Run in a normal local terminal, not with tracing or HTTP payload logging.
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $env:LOCALAPPDATA 'FinMate\smoke\production-categories.json')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$VerbosePreference = 'SilentlyContinue'
$DebugPreference = 'SilentlyContinue'
Set-PSDebug -Off

# Fixed HTTPS origin; never send credentials to a caller-supplied host or redirect.
$origin = 'https://finmate-backend-sv9v.onrender.com'
$repoRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$destination = [IO.Path]::GetFullPath($OutputPath)
if ($destination.Equals($repoRoot, [StringComparison]::OrdinalIgnoreCase) -or
    $destination.StartsWith($repoRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Choose an output path outside this repository.'
}
if (Test-Path -LiteralPath $destination) {
    throw 'Output already exists. Choose a new -OutputPath; existing exports are not overwritten.'
}

Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$handler = New-Object Net.Http.HttpClientHandler
$handler.AllowAutoRedirect = $false
$client = New-Object Net.Http.HttpClient($handler)
$client.Timeout = [TimeSpan]::FromSeconds(120)
$client.DefaultRequestHeaders.Accept.ParseAdd('application/json')
$client.DefaultRequestHeaders.UserAgent.ParseAdd('FinMate-Category-Export/1.0')

function Read-SecretText([Security.SecureString]$Secret) {
    $pointer = [IntPtr]::Zero
    try {
        $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Secret)
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
    } finally {
        if ($pointer -ne [IntPtr]::Zero) {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
        }
    }
}

function Read-ApiJson([Net.Http.HttpResponseMessage]$Response, [string]$Stage) {
    if (-not $Response.IsSuccessStatusCode) {
        # Do not expose a response body, request, exception details or credentials.
        throw "$Stage failed: HTTP $([int]$Response.StatusCode). No automatic retry."
    }
    try {
        $content = $Response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
        return ConvertFrom-Json -InputObject $content
    } catch {
        throw "$Stage returned invalid JSON."
    }
}

$emailSecret = $null
$passwordSecret = $null
$emailText = $null
$passwordText = $null
$loginJson = $null
$loginPayload = $null
$loginContent = $null
$loginResponse = $null
$loginResult = $null
$token = $null
$stage = 'Preparation'
try {
    Write-Host 'Production: login and category GETs only. No production scan.'
    # Both prompts are hidden, including in ordinary terminal transcripts.
    $emailSecret = Read-Host 'Email (hidden input)' -AsSecureString
    $passwordSecret = Read-Host 'Password (hidden input)' -AsSecureString
    $emailText = (Read-SecretText $emailSecret).Trim()
    $passwordText = Read-SecretText $passwordSecret
    if ([string]::IsNullOrWhiteSpace($emailText) -or [string]::IsNullOrEmpty($passwordText)) {
        throw 'Email and password are required.'
    }
    $stage = 'Login'
    $loginPayload = @{ email = $emailText; password = $passwordText }
    $loginJson = ConvertTo-Json -InputObject $loginPayload -Compress
    $loginContent = New-Object Net.Http.StringContent($loginJson, [Text.Encoding]::UTF8, 'application/json')
    $loginResponse = $client.PostAsync("$origin/api/v1/auth/login", $loginContent).GetAwaiter().GetResult()
    $loginResult = Read-ApiJson $loginResponse 'Login'
    if ($loginResult.success -ne $true -or [string]::IsNullOrWhiteSpace($loginResult.data.token)) {
        throw 'Login response does not contain a usable token.'
    }
    $token = [string]$loginResult.data.token
    $client.DefaultRequestHeaders.Authorization = New-Object Net.Http.Headers.AuthenticationHeaderValue('Bearer', $token)
    $loginContent.Dispose()
    $loginContent = $null
    $loginResponse.Dispose()
    $loginResponse = $null
    $loginPayload.Clear()
    $loginPayload = $null
    $loginResult = $null
    $loginJson = $null
    $emailText = $null
    $passwordText = $null
    $token = $null
    $emailSecret.Dispose()
    $emailSecret = $null
    $passwordSecret.Dispose()
    $passwordSecret = $null

    $stage = 'Category export'
    $rows = New-Object 'System.Collections.Generic.List[object]'
    $seen = New-Object 'System.Collections.Generic.HashSet[long]'
    $page = 1
    $lastPage = 1
    do {
        $response = $null
        try {
            # Flat pagination retains every parent, including inactive nodes.
            # Never follow pagination URLs supplied by a response.
            $url = "$origin/api/v1/categories?per_page=100&page=$page&sort=category_id&direction=asc"
            $response = $client.GetAsync($url).GetAwaiter().GetResult()
            $result = Read-ApiJson $response 'Categories'
            if ($result.success -ne $true) { throw 'Category response was unsuccessful.' }
            $lastPage = [int]$result.data.pagination.last_page
            if ($lastPage -lt $page -or $lastPage -gt 1000) { throw 'Unexpected pagination.' }
            foreach ($category in @($result.data.categories)) {
                $id = [long]$category.category_id
                if ($id -le 0 -or -not $seen.Add($id)) { throw 'Invalid or duplicate category ID.' }
                $rows.Add([ordered]@{
                    category_id = $id
                    category_name = [string]$category.category_name
                    category_type = [string]$category.category_type
                    status = [string]$category.status
                    parent_category_id = $category.parent_category_id
                    is_available_for_transactions = [bool]$category.is_available_for_transactions
                })
            }
        } finally {
            if ($null -ne $response) { $response.Dispose() }
        }
        $page++
    } while ($page -le $lastPage)

    if ($rows.Count -ne [int]$result.data.pagination.total) {
        throw 'Category count changed during export; no file written.'
    }
    $export = [ordered]@{
        schema_version = 1
        source = 'production-category-api'
        exported_at_utc = [DateTime]::UtcNow.ToString('o')
        categories = @($rows.ToArray())
    }
    $json = ConvertTo-Json -InputObject $export -Depth 8
    $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($destination))
    [IO.File]::WriteAllText($destination, $json, (New-Object Text.UTF8Encoding($false)))
    Write-Host "Exported $($rows.Count) categories to $destination"
    Write-Host 'No email, password, user profile or token was exported. Do not paste secrets into chat.'
} catch {
    # Suppress detailed HTTP/JSON/PowerShell exceptions, which may retain input.
    Write-Host "$stage failed. No further API calls will be made. Check connectivity, credentials and API availability locally."
    exit 1
} finally {
    if ($null -ne $loginContent) { $loginContent.Dispose() }
    if ($null -ne $loginResponse) { $loginResponse.Dispose() }
    if ($null -ne $loginPayload) { $loginPayload.Clear() }
    if ($null -ne $emailSecret) { $emailSecret.Dispose() }
    if ($null -ne $passwordSecret) { $passwordSecret.Dispose() }
    $client.DefaultRequestHeaders.Authorization = $null
    $client.Dispose()
    $handler.Dispose()
    $emailText = $passwordText = $loginJson = $loginResult = $token = $null
}
