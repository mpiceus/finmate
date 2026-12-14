# Export production categories for the local Phase B smoke

Run from a normal local terminal. Do not type credentials into a shell command, use HTTP debug tracing,
or paste a token/password into chat. Both email and password prompts use SecureString and are hidden.

```powershell
Set-Location D:\finmate\finmate
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\backend\scripts\Export-SmokeCategories.ps1
```

The script uses the fixed production HTTPS origin and refuses redirects. It makes exactly one login request,
then paginated category GETs (100 per page), without automatic retries. It never calls production scan,
registration, category writes or transaction endpoints. The login API necessarily creates a Sanctum token;
it does not create a user, transaction, category or change a balance. The token is kept only in process memory
and is never printed/exported. The script does not call logout or invalidate other sessions.

Default output is `%LOCALAPPDATA%\FinMate\smoke\production-categories.json`, outside Git. Only category ID,
name, type, status, parent ID and availability are exported, plus export metadata. No user ID/profile,
email, password or token is included. Existing files are not overwritten. For another destination:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\backend\scripts\Export-SmokeCategories.ps1 -OutputPath "$env:LOCALAPPDATA\FinMate\smoke\categories-second.json"
```

Inspect the exported file locally before sharing it: custom category names may contain personal information.
The script does not output category names to the terminal. To continue with the agent, provide just the path
to the completed local export; do not send credentials or a token. Failure produces a generic message without
HTTP response bodies or exception details; there is no automatic login retry.

## Local smoke prerequisites and usage of the export

Do not point Laravel at the production database. Prepare a dedicated disposable local database and local
user, then import only these categories for that user, preserving the tree and recording the export-ID to
local-category-ID mapping. No account, balance or transaction data needs to be copied. Laravel must build
its own opaque keys from those local rows; do not send production IDs directly as Gemini category keys.
Keep inactive categories/ancestors represented so existing availability rules can filter them correctly.

Use an isolated local environment (not the existing database target):

- Laravel `APP_ENV=local`, `AI_SERVICE_ENABLED=true`, `AI_SERVICE_URL=http://127.0.0.1:8001`.
- Python listens on `127.0.0.1:8001`; enable `AI_PROVIDER_CALLS_ENABLED=true` only for the approved run.
- Both local processes use the same internal `AI_SERVICE_TOKEN`; never reuse the production Sanctum token.
- Load provider keys securely from the existing local configuration without printing them.
- Ensure Laravel's effective config/cache points to the isolated local DB and Python loopback. A `.env` edit
  alone is not proof of the effective target. Bind Laravel on loopback, e.g. port 8000.
- Authenticate as the local test user to scan through local Laravel. Verify both services and category context
  before submitting either image. Stop if setup cannot be verified.

Use the exact AEON and Fitness files and make one scan each. Save only sanitized responses and safe stage logs
correlated by request_id. Verify amount, category/date/note, Laravel mapping, and requires_confirmation.
No transaction is created by scan. Do not repeat a semantic failure or change code in this checkpoint.

Approved budget: normally 2 OCR + 2 Gemini calls; at most 8 provider attempts with the existing transient retries.
See [the expected results and smoke plan](transaction-scan-phase-b.md).

At preparation time, Python keys were present but provider calls disabled; Laravel's configured AI URL and DB
host were not loopback and config was not cached. No local server was started, no DB was connected or mutated,
and no real provider or production API had been called by the agent at that preparation checkpoint.
The subsequent approved smoke used the completed export and isolated loopback services, and has now finished.
See [the sanitized results and acceptance](transaction-scan-phase-b-smoke-report.md). No additional scan is
authorized by this document. The temporary PostgreSQL, PHP and Python services were stopped after the run.
