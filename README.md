# FinMate V2 — consolidated test suites

Branch: testing/regression-collect. Start with [local testing guide](testing/README.md).

The consolidated CI retains backend/frontend UT/IT, API and AI offline. ST, security and remote performance jobs in regression-v2.yml are disabled; their scripts and historical workflows remain for reference. Do not interpret skipped jobs as PASS. Run individual suites locally as needed; no full rerun is required for consolidation.

Historical ST evidence is V1. The imported ST scripts are being adapted for V2; V2 end-to-end execution has not been confirmed. Keep evidence by actual baseline and SHA. Google/AI are not new ST modules.

Do not commit secrets, private datasets or raw evidence. Remote tests require an independently verified isolated deployment and database. See suite-specific instructions under testing/.
