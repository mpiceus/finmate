# Phase B: category, date and note

## Final checkpoint status — 2026-12-14

Backend AI Transaction Scan Phase B is officially accepted: **PASS WITH ACCEPTED SEMANTIC VARIANCE**.
Runtime deployed on both Render services: `bd33c4b6ea085eb8fd4a87829e2187b8a7b2a893` (operator-confirmed SHA).
Offline verification passed 201 Python tests and 70 Laravel tests / 687 assertions. The real local smoke
passed for both receipts with four measured provider calls. The subsequent production smoke also passed
amount, category, date, note, API-level category mapping and requires_confirmation for both images, with
empty missing_fields and warnings. Production business fields exactly match the accepted local results.

See [local evidence](transaction-scan-phase-b-smoke-report.md),
[production acceptance](transaction-scan-phase-b-production-report.md), and
[release record](transaction-scan-phase-b-release.md). The final documentation commit does not change or
redeploy runtime; production provider attempts were not measured from server logs.

**Only remaining checkpoint:** test Flutter autofill against the production API when the frontend machine
is available. This is pending end-to-end UI verification, not an outstanding backend Phase B acceptance issue.

Public scan contract, category ownership/status checks, confirmation and amount reconciliation are unchanged.
Gemini classifies by purpose using the supplied opaque keys and parent paths. Its supported INCOME/EXPENSE
result is no longer vetoed solely because the direction regex found nothing. Classification citations establish
OCR provenance; Gemini assesses semantic relevance. Explicit direction conflicts and unpaid status still block
classification. A category never manufactures direction; genuine UNKNOWN/TRANSFER remains unresolved.

Gemini can summarize a note with OCR citations instead of copying a labeled description. Date normalization can
use literal date/clock evidence outside the deterministic formats, including separate lines. Valid calendars,
timezone conversion, clock provenance, numeric date agreement and conflicting candidates remain checked.
Date-only evidence never supplies an invented clock. These checks do not prove the model's semantic interpretation;
provider smoke testing and user confirmation remain necessary.

OCR engine 2/3 explicitly requests `language=auto`; engine 1 retains English. References:
https://ocr.space/blog/ocr-api-language-autodetect/ and https://ocr.space/ocrapi .
Metadata logs link OCR size/partial status, category count, model field presence, validation decisions and Laravel
mapping by request_id. They contain no raw OCR, notes, monetary values, image data or category keys/IDs.

## Human-reviewed expectations before smoke (historical)

The exact supplied files were opened locally before implementation. Do not substitute the earlier CP5 receipt.

| File | Amount | UTC transaction_date / observed_date | Acceptable grounded note | Conditional category |
|---|---|---|---|---|
| `D:\Fintech\KT2\image\ảnh chuyển khoản\aeon.jpg` | 174540 VND | 2026-10-04T10:12:58Z / 2026-10-04 | Thanh toán tại AEON, MAXVALU WESTBAY | Broad Mua sắm if available; no item list to assert food, clothes or household goods |
| `D:\Fintech\KT2\image\ảnh chuyển khoản\fitness.jpg` | 4275720 VND | 2026-10-19T09:31:00Z / 2026-10-19 | Chuyển tiền đến Fitness Life Việt Nam | Thể thao if available, otherwise a suitable Sức khỏe category; no evidence of a specific training plan |

The second receipt displays HH:mm only; seconds :00 follow the existing contract. Both are payer-side
successful payment/transfer receipts to businesses. EXPENSE is supported by this context, not by their filenames.
Neither image proves a specific purchased product or plan. The local default-category provisioner includes
Mua sắm and Sức khỏe but that is not proof of the production user's current categories. Actual category_id and
the best available child must be verified against the authenticated user's context during an approved smoke.

## Original smoke plan (completed)

After approval, use the authenticated user's Laravel scan route and these exact images, once each; record
request_id, response fields/warnings and safe stage metadata. No transaction creation or balance change.
Expected normal traffic: two scans, two OCR calls plus two Gemini calls = four provider calls.
Existing transient-error retry policy can raise this to eight attempts total (one retry per stage per scan).
Stop after those two scans and report any fallback/error; do not repeat automatically beyond existing retries.
Production code/config deployment and access to the intended user's context must be confirmed separately.
The approved local smoke completed on 2026-12-14 with four real provider calls and no retries.
AEON returned Đi chợ and Fitness returned Sở thích; the owner accepted both choices, noting Fitness may
not be optimal. Final acceptance: **PASS WITH ACCEPTED SEMANTIC VARIANCE**. No further tuning is required
in this scope. See [the sanitized smoke report](transaction-scan-phase-b-smoke-report.md).
No production scan, production database mutation, commit, push or deployment was performed.
