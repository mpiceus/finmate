# Recurring Scheduler deployment with GitHub Actions

## Architecture and safety

- GitHub Actions calls `POST /api/v1/internal/scheduler/recurring-materialization` daily at `17:05 UTC`, which is `00:05 Asia/Ho_Chi_Minh`.
- The endpoint requires `X-Scheduler-Secret`. It returns `503` when the configured server secret is absent or shorter than 32 characters, and `401` for a missing/incorrect request secret.
- Authentication uses PHP `hash_equals` for constant-time comparison. The secret is never used by or exposed to Flutter.
- The endpoint and Artisan command both call `OccurrenceMaterializationService::materializeAll()`. Per-user PostgreSQL advisory locks, schedule row locks and the unique `(schedule_id, occurrence_date)` constraint provide concurrency/idempotency protection.
- Materialization creates only `PENDING` occurrence snapshots. It does not confirm occurrences, create Transactions or update Account balances.

## One-time deployment procedure

1. Generate a 48-byte cryptographically secure secret locally in PowerShell:

   ```powershell
   $schedulerBytes = New-Object byte[] 48
   [System.Security.Cryptography.RandomNumberGenerator]::Fill($schedulerBytes)
   [Convert]::ToBase64String($schedulerBytes)
   ```

   Copy the result into the secret managers below. Do not save it in a repository file, screenshot, issue or chat.

2. In Render, open the `finmate-backend` web service → **Environment** → add:

   - Key: `SCHEDULER_SECRET`
   - Value: the generated value

   Save the environment change. Do not run the workflow yet because the currently deployed backend does not have the protected route.

3. In the GitHub repository, open **Settings → Secrets and variables → Actions → New repository secret** and add:

   - `SCHEDULER_SECRET`: exactly the same generated value.
   - `SCHEDULER_ENDPOINT_URL`: `https://finmate-backend-sv9v.onrender.com/api/v1/internal/scheduler/recurring-materialization`

4. Review, commit and push the source changes. This is a user action; the implementation agent does not commit or push.

5. Wait for the existing `.github/workflows/ci.yml` backend job to pass. It provisions an isolated PostgreSQL service and runs all Laravel tests, including the scheduler endpoint and password endpoint tests. It never connects to Neon.

6. Deploy the updated backend on Render. Verify the health endpoint before invoking materialization.

7. In GitHub **Actions → Recurring occurrence materialization → Run workflow**, manually dispatch one execution.

8. Verify:

   - Workflow result is green and reports only the HTTP success status.
   - Render logs show a successful endpoint request without printing the secret.
   - Authorized user-facing `GET /recurring-occurrences` shows expected PENDING occurrences.
   - Re-run the workflow once and confirm it creates no duplicate `(schedule_id, occurrence_date)` rows.
   - Confirm no new Transaction was created and Account balances did not change solely because of materialization.

Only after these checks may the production scheduler be classified **VERIFIED RUNNING**. Until then it remains implemented but unverified.

## Delays and missed runs

The existing materializer starts from each schedule's persisted `next_occurrence` and advances through the configured forecast horizon. A delayed invocation therefore catches up missed dates. Pause/resume behavior and historical occurrences remain owned by the existing schedule service; the internal endpoint does not bypass them.
