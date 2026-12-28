# FinMate V2 regression suites

## CI

`regression-v2.yml` runs Backend PHPUnit, Frontend Flutter unit/widget tests, AI offline checks, Newman API modules and the existing local security jobs on push to `testing/regression-v2` or `testing/regression-collect`. System Tests are available from **Actions → FinMate V2 regression → Run workflow**: enable `run_st`, choose a module (or `ALL`), then optionally enter `st_tc` or `st_filter`. Select the matching module when running one TC. JMeter, ZAP and extended remote security each have a separate opt-in input and default off. Their jobs share a concurrency group so only one may use Render/Neon at a time.

Remote jobs require the configured `RENDER_DEPLOY_SHA` variable to record the deployed Render commit; it is separate from the checkout SHA under test and is not independently verified against Render by this workflow. JMeter also requires the `performance-testing` environment vars `PER_CONFIRM=testing-per`, pinned `PER_DB_HOST`, and a local untracked `testing/performance/tokens.csv`; AUT additionally needs `PER_USER_PASSWORD`. Extended Security requires the `security-testing` environment vars `SEC_RENDER_SERVICE=finmate-backend-per`, `SEC_NEON_PROJECT=testing-per`, and secrets `SEC_DB_URL`, `SEC_DB_HOST`, `SEC_FIXTURE_PASSWORD`, `SEC_FIXTURE_NEW_PASSWORD`. Missing settings block the selected job. ZAP is passive-only and sends explicit unauthenticated GET requests.

## Local

- Backend: from `backend`, run `composer install`, configure local test DB in `.env`, then `vendor/bin/phpunit`.
- Frontend UT/IT: from `frontend`, run `flutter pub get`, `flutter test`; integration/device tests require Android SDK/device. System tests use `frontend/scripts/run-st.ps1 -Module REC -Baseline V2 -Filter TC-ST-REC-003` against a local backend and local fixture passwords `ST_PASSWORD_A` and `ST_PASSWORD_B`.
- AI offline: from `testing/ai`, install `requirements.txt`, then `python -m unittest test_runner test_evaluator`.
- JMeter: use `testing/performance/run-per.ps1 -Plan TXN -Smoke` for a bounded local runner invocation. AI requires `-Plan AI -AllowAI -Image <path>`; stress requires `-Plan STRESS -AllowStress`. All remote plans require the explicit testing-per confirmation and pre-created ignored tokens. No runner in this consolidated workflow seeds or resets a database.
- Extended Security and ZAP are CI opt-in; do not point them at Production.

## Known limitations

Flutter is not available in the current PATH, so `pubspec.lock` has not been regenerated after adding `integration_test`. `RENDER_DEPLOY_SHA` is an operator-supplied declaration and this workflow does not verify the live Render deployment SHA. ZAP and remote suites remain opt-in. Never add `.env`, token CSVs, secrets, or old result/evidence folders to Git.
