# FinMate V1 Postman
Run from a separate checkout of testing/api. Do not switch the ST checkout. Backend must be running at http://127.0.0.1:8000 with a test database and V1 source. Verify the running server actually uses the checkout supplied in BackendPath; Git inspection alone cannot establish that. Do not run against production.
 
Install Node.js/npm if absent, then install Newman once: npm install -g newman. Postman GUI does not include Newman automatically.

From testing/postman:
```powershell
.\run-api.ps1 -Module AUT
```
Default BackendPath is D:\finmate-st-v1\backend; override if necessary. Evidence is saved to D:\finmate-evidence\V1\API\<Module>\<Run ID>. XML is original Newman JUnit output; metadata records preflight failures without inventing XML. No raw JSON response export because it may contain bearer tokens. Inspect XML before sharing; redact any sensitive values in a shareable copy, retain original locally. Runner status is not official TC verdict. Missing fixture, skipped requests, 429, transport failures and partial coverage require review. Capture report screenshots for important cases as required. Modules: AUT, ACC, CAT, TXN, REC, BUD, SAV, RPT; ALL runs all eight folders. Prefer separate module runs with pauses to avoid shared auth throttling.

For GUI demo import both JSON files, select Local V1, run the entire selected module folder in order (not isolated requests). Do not export populated variables or tokens. Use one iteration. Use separate synthetic users; no database reset. Shared IP auth limit 10/minute can affect ST; avoid simultaneous auth bursts, pause API if 429 occurs. Do not run global scheduler or load tests on shared DB. Synthetic users remain in test DB; no automatic deletion. All eight modules were executed on local Windows with Newman 6.2.3 on 2026-12-27. See docs/business-spec/10e-postman-testing.md on docs/business-spec for results.

## Architecture
Postman collection defines HTTP requests, fixture setup, Bearer authentication and JS assertions. Newman executes the same collection from PowerShell against Laravel API on loopback; Laravel reads/writes the test PostgreSQL database. JUnit XML and metadata are saved locally. This is supplemental integration evidence, not new TC IDs or Flutter UI tests. RPT uses historical October/November 2026 dates and dynamic current-day warning fixtures; review dates before rerun. V2, external AI and Google are not covered by this collection.
