# Phase B smoke: PASS WITH ACCEPTED SEMANTIC VARIANCE

This is the local smoke record. The subsequent production smoke also passed with the same business fields;
see [the production acceptance report](transaction-scan-phase-b-production-report.md) for separate request IDs,
artifact comparisons and evidence limits.

Accepted by the product owner on 2026-12-14. AEON → Đi chợ and Fitness → Sở thích are accepted semantic
classifications. Fitness may not be optimal; further tuning is explicitly outside this release scope.
The original expected categories are preserved below rather than rewritten to match the actual output.

## Isolation and verification

- Base commit: `06b9e2d16d1320e731319518d8148b61a08c0e44`, branch `feature`, plus the uncommitted Phase B changes.
- Actual local Laravel API → local Python → real OCR.space/Gemini → local Laravel mapping/Sanctum.
- Dedicated PostgreSQL database with one synthetic local user and all 57 exported categories. Names, IDs,
  types, status, availability and parent relationships were compared with the export through the local API.
- Context contained 57 categories and was not limited. IDs below belong to this local test fixture;
  preserving source IDs was deliberate. No production database connection was used.
- OCR engine 2, `language=auto`; Gemini model `gemini-3.1-flash-lite`.
- Each original image was scanned once. Exactly 2 OCR + 2 Gemini calls, all HTTP 200; no retries.
- Before/after: 57 categories, zero transactions, zero accounts. No balance could be changed. Services stopped.
- Previous focused offline checks: 201 Python tests; 70 Laravel tests / 687 assertions. No suite rerun for release.

## Expected and actual

| Image / field | Expected before calls | Actual | Acceptance |
|---|---|---|---|
| AEON amount | 174540 VND | 174540 VND | PASS |
| AEON category | Mua sắm (62), avoid guessing an unseen item | Ăn uống (58) → Đi chợ (59) | Accepted semantic variance |
| AEON date | 2026-10-04T10:12:58Z | Exact match | PASS |
| AEON note | Payment at AEON / MAXVALU WESTBAY | Thanh toán tại AEON MAXVALU WESTBAY | PASS |
| Fitness amount | 4275720 VND | 4275720 VND | PASS |
| Fitness category | Sức khỏe (91), possibly Chăm sóc sức khỏe (94); no Thể thao category existed | Giải trí (81) → Sở thích (85) | Accepted semantic variance; not necessarily optimal |
| Fitness date | 2026-10-19T09:31:00Z | Exact match | PASS |
| Fitness note | Transfer/payment to Fitness Life Việt Nam, no invented plan | Thanh toán cho Công ty CP Fitness Life Việt Nam | PASS |

All relevant categories were ACTIVE, EXPENSE and available. Both responses were HTTP 200, with no missing
fields or warnings and `requires_confirmation=true`. Fitness only displays minute precision; :00 seconds
follow the existing contract. Category variance originated at Gemini, not at validation or Laravel mapping.

## Safe stage evidence

| Metadata | AEON | Fitness |
|---|---|---|
| request_id | b91df22c-f2d7-4787-b280-b932f9db1cd5 | 0ce14fd8-80c5-49ce-b68b-b1139ca0ca3a |
| OCR chars / lines | 373 / 27 | 304 / 19 |
| Sanitized chars / lines | 373 / 27 | 283 / 19 |
| OCR partial | false | false |
| Category count | 57 | 57 |
| Gemini type before → after validation | EXPENSE → EXPENSE | EXPENSE → EXPENSE |
| Gemini category before → after | Đi chợ → retained | Sở thích → retained |
| Gemini amount/date/observed_date/note present | all true | all true |
| Classification decision | model_semantic_evidence / accepted | model_semantic_evidence / accepted |
| Date / note decision | accepted / model_summary | accepted / model_summary |
| Laravel key_present / key_known / mapped | true / true / true | true / true / true |
| Laravel mapping reason | accepted | accepted |

The temporary launcher first needed a Windows process-pipe correction and separate log-level handling before
any image submission; those setup attempts made zero provider calls. During the completed run Laravel's
uppercase log level triggered fallback logging, so safe Laravel metadata was recovered from its fallback log.
Production preparation must use Laravel `LOG_LEVEL=info` separately from Python `LOG_LEVEL=INFO`; this was
a local harness issue, not an extraction or mapping failure. No application fix or rescan was made afterward.

## Sanitized API responses

### AEON — HTTP 200

```json
{
  "success": true,
  "data": {
    "request_id": "b91df22c-f2d7-4787-b280-b932f9db1cd5",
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

### Fitness — HTTP 200

```json
{
  "success": true,
  "data": {
    "request_id": "0ce14fd8-80c5-49ce-b68b-b1139ca0ca3a",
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

These curated business fields contain no personal account numbers, references, personal names, credentials,
tokens, raw OCR or image content. The category export, raw runtime logs, test DB, launcher and private runtime
responses are excluded from the release. This report is not a production smoke or deployment approval.
