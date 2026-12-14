# Phase B release — PASS WITH ACCEPTED SEMANTIC VARIANCE

## Current release status (2026-12-14)

Commit `bd33c4b6ea085eb8fd4a87829e2187b8a7b2a893` was committed and pushed to `origin/feature` without
force push; the remote SHA was verified. The operator reported both Render services manually deployed at
that SHA with auto-deploy disabled. Python and Laravel public health checks each returned HTTP 200 and
their expected status/service JSON; health does not independently verify the deployed SHA.

The operator subsequently ran the approved production smoke once per image. Review of all three sanitized
artifacts confirms HTTP 200, matching local amount/date/note/category, valid reported category mapping,
empty missing_fields/warnings and requires_confirmation=true for both images. Release acceptance:
**PASS WITH ACCEPTED SEMANTIC VARIANCE**, retaining the previously accepted Fitness → Sở thích choice.
See [production acceptance evidence](transaction-scan-phase-b-production-report.md).

The owner officially accepted backend AI Transaction Scan Phase B on 2026-12-14. The only remaining
checkpoint is Flutter autofill testing against the production API when the frontend machine is available.
Finalization is documentation-only: runtime remains at the SHA above; do not redeploy for the docs commit.
Recorded verification: 201 focused Python tests, 70 Laravel tests / 687 assertions, two successful local
real-provider scans and two successful production scans. Both production responses have no missing_fields
or warnings and require confirmation. No further suite run or provider call is part of finalization.

The preparation proposal and approval gates below are retained as historical release documentation.
This acceptance does not authorize further scans, provider calls, commits, pushes or deployments.

Acceptance: **PASS WITH ACCEPTED SEMANTIC VARIANCE**; see [smoke evidence](transaction-scan-phase-b-smoke-report.md).
No additional AI tuning, frontend work, provider calls or full-suite testing is part of this preparation.

## Proposed single commit

Message: `fix(ai-scan): preserve semantic categories, dates and receipt summaries`

Stage only this explicit 16-file allowlist after approval; do not use `git add .`:

```text
ai-service/app/clients/gemini.py
ai-service/app/clients/ocr_space.py
ai-service/app/extraction.py
ai-service/app/pipeline.py
ai-service/app/preprocessing.py
ai-service/app/prompts.py
ai-service/app/validation.py
ai-service/tests/test_ai_first_scan.py
ai-service/tests/test_cp22.py
backend/app/Http/Controllers/Api/V1/TransactionScanController.php
backend/tests/Feature/TransactionScanApiTest.php
backend/scripts/Export-SmokeCategories.ps1
backend/docs/api/transaction-scan-phase-b.md
backend/docs/api/transaction-scan-local-smoke-setup.md
backend/docs/api/transaction-scan-phase-b-smoke-report.md
backend/docs/api/transaction-scan-phase-b-release.md
```

The export script contains no credentials: it prompts with SecureString and only exports category metadata
outside the repository. Mock tests use synthetic identifiers/keys. The curated report is intentionally included;
the actual production category export, receipt files, DB files, environment files and runtime logs are not.
Do not force-add ignored files. No migrations, dependencies, Dockerfile, entrypoint, Render blueprint or frontend
files changed. The existing local .env files were not rewritten; smoke overrides lived in child process memory.

## Approval-gated Render deployment

1. Before any push, inspect both Render services' linked repository/branch and auto-deploy settings. The checked-in
   Laravel blueprint targets `feature` and has `autoDeployTrigger: off`; actual dashboard state, especially Python,
   has not been verified. Disable automatic deployment before a separately approved push so pushing cannot bypass
   deployment approval. Record current deploy IDs/SHAs for rollback.
2. After approval, stage only the allowlist, inspect the staged diff, commit, then push `feature`. Use one exact resulting
   commit SHA for both services. Do not deploy an uncontrolled latest branch head.
3. Verify existing secrets in Render without printing/exporting them. Python: production environment, existing
   Gemini/OCR keys, model matching the approved smoke, OCR engine 2, providers enabled as currently intended,
   valid timeout budgets, and its existing Render-compatible build/start commands and PORT binding. Keep
   `LOG_LEVEL=INFO`. Do not upload a local .env or the temporary launcher.
4. Laravel: keep production DB settings, APP_KEY and Sanctum configuration; `APP_ENV=production`, debug off,
   `AI_SERVICE_URL=https://finmate-ai-fhi4.onrender.com`, the matching internal AI service token, and feature flag/
   timeouts/limits appropriate for the existing service. Use `LOG_LEVEL=info` (lowercase), separately from Python.
   No loopback URL, smoke DB, synthetic user/token or imported categories goes to production.
5. Manually deploy Python to the approved SHA first. Verify its deploy SHA and non-provider `/health` check.
   Public/internal response contracts remain compatible with the old Laravel service.
6. Deploy Laravel to the same approved SHA using the existing Docker setup. The repository blueprint uses
   `dockerContext: ./backend`, `dockerfilePath: ./backend/Dockerfile`, and `/api/health`. The entrypoint rebuilds
   Laravel config/route caches. No migration/reset/seed or production data import is required for this release.
7. Verify Laravel health, deploy SHA, intended upstream target, and safe logs. Do not run production scan or
   spend additional provider calls without a separate approved verification budget.
8. If health/config verification fails, stop rollout. Roll back the affected service to its recorded previous
   successful deploy, retain compatible configuration and verify health. Do not use DB rollback: no schema
   changes are included. Check auto-deploy remains off to prevent an unintended replacement rollout.

Render dashboard access and actual current deployment/configuration are still unverified; these are execution
prerequisites, not assumptions about production. No environment change, deployment or production request was
performed during release preparation.

## Read-only preparation checks (2026-12-14)

Fetched `origin/feature` successfully: local HEAD and remote-tracking HEAD both
`06b9e2d16d1320e731319518d8148b61a08c0e44`, ahead/behind 0/0. The index remains empty.
The 16-file allowlist matches all visible modified/untracked files; `git diff --check` passes.
Checks against configured secret values and credential signatures found no matches in the allowlist.
No receipt, category-export file, raw smoke log, database or local environment file is proposed for commit.
Runtime artifacts are ignored or outside the repository. Production config/blueprint/Docker files and frontend
have no diff. No new provider calls or test-suite runs were made for this release preparation.

References: [manual specific-commit deployment](https://render.com/docs/deploys),
[environment variables](https://render.com/docs/configure-environment-variables),
[rollback behavior](https://render.com/docs/rollbacks).
