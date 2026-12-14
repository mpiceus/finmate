# Phase B production acceptance — PASS WITH ACCEPTED SEMANTIC VARIANCE

Officially accepted by the product owner on 2026-12-14. Backend Phase B is complete. Runtime deployed on
both services remains `bd33c4b6ea085eb8fd4a87829e2187b8a7b2a893`; documentation finalization does not
trigger a new deployment. The sole remaining checkpoint is Flutter autofill verification using the
production API when the frontend machine is available.

Reviewed on 2026-12-14 using existing local artifacts only. No rescan, provider/API call, application change,
test-suite run, commit, push or deployment was performed during this review.

## Deployment and evidence

- Release commit: `bd33c4b6ea085eb8fd4a87829e2187b8a7b2a893`. Push to `origin/feature` was verified previously.
- The operator reported Python and Laravel manually deployed at this SHA. No direct dashboard/API access
  was available to independently inspect deployed SHAs or startup logs.
- Previously checked Python `/health`: HTTP 200, `{"status":"ok","service":"finmate-ai"}`.
- Previously checked Laravel `/api/health`: HTTP 200, `{"status":"ok","service":"finmate-backend"}`.
- These health checks prove endpoint availability, not deployed SHA, DB health or upstream connectivity.
- The subsequent two successful authenticated scan responses provide functional evidence of the production
  scan pipeline and category mapping. They do not independently identify the exact upstream host or SHA.
- Artifact sources: `comparison.json`, `aeon-response.json`, `fitness-response.json`, and `run.json` from
  the operator's external production-smoke directory. Their full contents are not imported into Git.
- Both response data objects and request IDs exactly match their entries in comparison.json. Decimal values,
  timestamps, observed dates, selected categories, notes and confirmation flags were independently compared
  with the accepted local baseline. The two relevant categories were also checked against the prior category export.

## Local versus production

| Criterion | AEON local → production | Fitness local → production | Result |
|---|---|---|---|
| HTTP | 200 → 200 | 200 → 200 | PASS |
| Amount / currency | 174540 VND → identical | 4275720 VND → identical | PASS |
| UTC timestamp | 2026-10-04T10:12:58Z → identical | 2026-10-19T09:31:00Z → identical | PASS |
| GMT+7 timestamp | 04/10/2026 17:12:58 → identical | 19/10/2026 16:31:00 → identical | PASS |
| observed_date | 2026-10-04 → identical | 2026-10-19 → identical | PASS |
| Category | Ăn uống → Đi chợ, ID 59 → identical | Giải trí → Sở thích, ID 85 → identical | PASS under accepted semantics |
| Note | Thanh toán tại AEON MAXVALU WESTBAY → identical | Thanh toán cho Công ty CP Fitness Life Việt Nam → identical | PASS after semantic review |
| category_mapping | true → true | true → true | PASS within artifact evidence |
| requires_confirmation | true → true | true → true | PASS |
| missing_fields / warnings | [] / [] → identical | [] / [] → identical | PASS |

The notes identify the correct visible businesses/payment context and do not invent products, a training plan,
account numbers or personal names. Thus comparison.json's automatic `REQUIRES_HUMAN_REVIEW` note placeholder
is resolved to PASS by this review; the original artifacts remain unchanged.

The production script first confirmed 57 categories via the authenticated category API. Its mapping check
requires the returned ID/name/type to match a category in that response, with ACTIVE status and availability
through the parent chain. Both checks are true. The prior export agrees: 59 is EXPENSE/Đi chợ under 58/Ăn uống;
85 is EXPENSE/Sở thích under 81/Giải trí. Backend opaque-key internals were not observed directly in production
logs, so this is API-level evidence rather than a new server-log audit.

Fitness → Sở thích may not be the most specific health-related classification, but the owner already accepted
this semantic choice. Production exactly reproduces the accepted local classification; no further tuning is needed.

## Sanitized production responses

AEON, HTTP 200:

```json
{
  "success": true,
  "data": {
    "request_id": "3cf9e50a-dff3-42dd-9576-36ab80749654",
    "extracted": {
      "amount": "174540", "currency": "VND",
      "transaction_date": "2026-10-04T10:12:58Z", "observed_date": "2026-10-04",
      "note": "Thanh toán tại AEON MAXVALU WESTBAY"
    },
    "classification": {"transaction_type": "EXPENSE", "category_id": 59, "category_name": "Đi chợ"},
    "missing_fields": [], "warnings": [], "requires_confirmation": true
  },
  "message": "Transaction draft extracted."
}
```

Fitness, HTTP 200:

```json
{
  "success": true,
  "data": {
    "request_id": "618b899a-71e2-47f1-bcb5-e150df23cebd",
    "extracted": {
      "amount": "4275720", "currency": "VND",
      "transaction_date": "2026-10-19T09:31:00Z", "observed_date": "2026-10-19",
      "note": "Thanh toán cho Công ty CP Fitness Life Việt Nam"
    },
    "classification": {"transaction_type": "EXPENSE", "category_id": 85, "category_name": "Sở thích"},
    "missing_fields": [], "warnings": [], "requires_confirmation": true
  },
  "message": "Transaction draft extracted."
}
```

## Limits and final decision

Run metadata records client_retry=false, with one submission marker and one successful response per image.
Normal provider traffic would be 2 OCR + 2 Gemini calls, with at most 8 attempts under the existing transient
retry policy. Exact production provider attempts/retries cannot be established from client artifacts alone;
no server logs were supplied. Do not report four as a measured production provider count.

The script uses the scan endpoint, not transaction-creation endpoints, and the scan contract returns a draft
requiring confirmation. No production DB or balance before/after snapshot was taken, so absence of business
mutation is supported by the reviewed scan flow, not a new database-level audit.

Release functional acceptance for these two receipts: **PASS WITH ACCEPTED SEMANTIC VARIANCE**.
No remaining blocker was observed for amount, category, date, note, API-level mapping or confirmation.
This evidence covers these two receipts and the supplied user context; it does not claim universal OCR/AI accuracy.
