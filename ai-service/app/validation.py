from decimal import Decimal
from typing import Literal, TypeVar

from .clients.gemini import GeminiDraft
from .errors import ApiError
from .extraction import (
    AmountCandidate, Candidates, DateValue, canonical_amount, contextual_amounts, extract_candidates, parse_date,
    transaction_rows,
)
from .preprocessing import INSTRUCTION, clean_note
from .schemas import Classification, ExtractedTransaction, ScanContext, ScanResult

T = TypeVar("T")


def unique(values: set[T]) -> T | None:
    return next(iter(values)) if len(values) == 1 else None


def _line_candidates(lines: list[str], index: int | None, context: ScanContext) -> Candidates:
    if index is None or not 1 <= index <= len(lines) or INSTRUCTION.search(lines[index - 1]):
        return Candidates()
    # Explicit columns can carry independent labels on the same OCR row.
    return extract_candidates(
        lines[index - 1].replace(" | ", "\n").replace(" · ", "\n"), context
    )


def _amount(
    candidates: Candidates, cited: Candidates, contextual: list[AmountCandidate],
    draft: GeminiDraft | None, warnings: list[str],
) -> tuple[Decimal | None, str | None]:
    primary_roles = {"amount", "payable"}
    excluded_roles = {"fee", "balance", "discount"}
    primary = [c for c in candidates.amounts if c.role in primary_roles]
    totals = [c for c in candidates.amounts if c.role == "total"]
    has_transaction_context = bool(candidates.dates or candidates.notes or candidates.directions)
    bare = [c for c in candidates.amounts if c.role == "bare"] if has_transaction_context else []
    totals_uncertain = bool(totals and any(c.role in {"fee", "discount"} for c in candidates.amounts))
    proposed = canonical_amount(draft.amount) if draft else None

    # Check the model's citation against parsed OCR. A standalone amount can also
    # be grounded by the transaction heading immediately above it.
    row_matches = [c for c in cited.amounts if c.value.amount == proposed]
    header_match = any(
        c.line == draft.amount_line and c.value.amount == proposed for c in contextual
    ) if draft else False
    row_primary = [c for c in row_matches if c.role in primary_roles]
    if primary or row_primary or header_match:
        other_row_amounts = [c for c in cited.amounts if c.role in primary_roles]
        selected = primary + other_row_amounts + contextual
    else:
        selected = totals if totals else bare

    amounts = {c.value.amount for c in selected}
    discarded_proposal = bool(row_matches) and all(c.role in excluded_roles for c in row_matches) and not header_match
    disagreement = proposed is not None and bool(amounts) and proposed not in amounts and not discarded_proposal
    ambiguous = (
        len(amounts) > 1 or disagreement
        or (not (primary or row_primary or header_match) and totals_uncertain)
        or (not amounts and (candidates.ambiguous_amount or (proposed is not None and not discarded_proposal)))
    )
    currencies = {c.value.currency for c in selected if c.value.currency}
    currency = unique(currencies)
    if ambiguous or len(currencies) > 1:
        warnings.append("AMBIGUOUS_AMOUNT")

    provider_currency_conflict = (
        draft is not None and proposed is not None and proposed == unique(amounts)
        and draft.currency not in (None, currency) and not discarded_proposal
    )
    if currency != "VND" or provider_currency_conflict:
        warnings.append("CURRENCY_REVIEW_REQUIRED")
        return None, currency
    return (None if ambiguous else unique(amounts)), currency


def _date(
    candidates: Candidates, cited: Candidates, draft: GeminiDraft | None,
    context: ScanContext, warnings: list[str],
) -> DateValue | None:
    if candidates.uncertain_date:
        warnings.append("AMBIGUOUS_DATE")
    rows = candidates.dates
    trusted = [c.value for c in rows if c.labeled] or [c.value for c in rows]
    proposal, provider_ambiguous = parse_date(draft.transaction_date, context) if draft and draft.transaction_date else (None, False)
    reported_day, day_ambiguous = (
        parse_date(draft.observed_date, context) if draft and draft.observed_date else (None, False)
    )
    provider_day = reported_day.observed_date if reported_day and reported_day.timestamp is None else None
    if not trusted:
        evidence = [c.value for c in cited.dates if c.labeled]
        matching = [value for value in evidence if
                    (proposal and proposal.timestamp and value.timestamp == proposal.timestamp)
                    or (not (proposal and proposal.timestamp) and provider_day == value.observed_date)]
        trusted = matching
    stamps = {value.timestamp for value in trusted if value.timestamp}
    days = {value.observed_date for value in trusted}
    if (len(stamps) > 1 or len(days) > 1 or (days and provider_day and provider_day not in days)
        or (stamps and proposal and proposal.timestamp and proposal.timestamp not in stamps)
        or (days and not stamps and proposal and proposal.observed_date not in days)):
        if "AMBIGUOUS_DATE" not in warnings:
            warnings.append("AMBIGUOUS_DATE")
        return None
    if not days:
        if (provider_ambiguous or day_ambiguous or proposal or provider_day) and "AMBIGUOUS_DATE" not in warnings:
            warnings.append("AMBIGUOUS_DATE")
        return None
    result = DateValue(next(iter(days)), unique(stamps))
    if not result.timestamp:
        warnings.append("DATE_TIME_REQUIRED")
    return result


def _note(candidates: Candidates, cited: Candidates, draft: GeminiDraft | None) -> str | None:
    notes = {candidate.value for candidate in candidates.notes}
    if len(notes) == 1:
        return unique(notes)
    if draft and draft.note:
        proposal = clean_note(draft.note)
        if proposal and proposal in {candidate.value for candidate in cited.notes}:
            return proposal
        if proposal in notes and draft.note_line is not None and any(
            candidate.line == draft.note_line and candidate.value == proposal for candidate in candidates.notes
        ):
            return proposal
    return None


def _classification(
    candidates: Candidates, draft: GeminiDraft | None, context: ScanContext, warnings: list[str]
) -> Classification:
    direction = unique(candidates.directions)
    transaction_type: Literal["INCOME", "EXPENSE", "UNKNOWN"] = "UNKNOWN"
    if draft is not None and direction in ("INCOME", "EXPENSE"):
        other_direction = "INCOME" if direction == "EXPENSE" else "EXPENSE"
        if draft.transaction_type != other_direction:
            transaction_type = direction
    if transaction_type == "UNKNOWN":
        warnings.append("TRANSACTION_TYPE_UNCERTAIN")

    key = draft.category_key if draft else None
    if (draft and draft.transaction_type == transaction_type and transaction_type in ("INCOME", "EXPENSE")
        and key and any(key == item.key and transaction_type == item.type for item in context.categories)):

        return Classification(transaction_type=transaction_type, category_key=key)
    if key is not None or transaction_type != "UNKNOWN":
        warnings.append("CATEGORY_UNRESOLVED")
    return Classification(transaction_type=transaction_type)


def reconcile(
    text: str, candidates: Candidates, draft: GeminiDraft | None, context: ScanContext,
    *, ocr_partial: bool = False,
) -> ScanResult:
    warnings = []
    if ocr_partial:
        warnings.append("OCR_PARTIAL_RESULT")
    if draft is None:
        warnings.append("AI_CLASSIFICATION_UNAVAILABLE")
    lines = transaction_rows(text)
    amount, currency = _amount(
        candidates, _line_candidates(lines, draft.amount_line if draft else None, context),
        contextual_amounts(lines), draft, warnings,
    )
    parsed_date = _date(
        candidates, _line_candidates(lines, draft.date_line if draft else None, context), draft, context, warnings
    )
    note = _note(candidates, _line_candidates(lines, draft.note_line if draft else None, context), draft)
    classification = _classification(candidates, draft, context, warnings)
    if not (amount is not None or parsed_date or note or currency):
        raise ApiError(422, "OCR_UNREADABLE", "No reliable transaction fields could be extracted.")
    extracted = ExtractedTransaction(
        amount=format(amount, "f") if amount is not None else None,
        currency=currency,
        transaction_date=parsed_date.timestamp if parsed_date else None,
        observed_date=parsed_date.observed_date if parsed_date else None,
        note=note,
    )
    missing = [
        name for name in ("amount", "currency", "transaction_date", "note")
        if getattr(extracted, name) is None
    ]
    if classification.transaction_type == "UNKNOWN":
        missing.append("transaction_type")
    if classification.category_key is None:
        missing.append("category_key")
    return ScanResult(extracted=extracted, classification=classification, missing_fields=missing, warnings=warnings)
