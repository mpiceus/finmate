import logging
from datetime import time
from decimal import Decimal
from typing import Literal, TypeVar
from zoneinfo import ZoneInfo

from .clients.gemini import GeminiDraft
from .clients.common import request_id
from .errors import ApiError
from .extraction import (
    AmountCandidate, Candidates, DateValue, canonical_amount, contextual_amounts, extract_candidates, parse_date,
    transaction_rows, UNPAID_STATUS, DATE_TEXT,
)
from .preprocessing import INSTRUCTION, clean_note
from .schemas import Classification, ExtractedTransaction, ScanContext, ScanResult

T = TypeVar("T")
logger = logging.getLogger("finmate_ai.validation")


def _evidence(lines: list[str], indices: list[int]) -> bool:
    """Check provenance; semantic relevance is the model's responsibility."""
    return bool(indices) and all(
        1 <= index <= len(lines) and bool(lines[index - 1].strip())
        and lines[index - 1].strip() not in ("[redacted]", "[redacted label]")
        and not INSTRUCTION.search(lines[index - 1]) for index in indices
    )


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
    context: ScanContext, warnings: list[str], lines: list[str], decisions: dict[str, str],
) -> DateValue | None:
    decisions['date'] = 'no_grounded_date'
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
    # Accept model-normalized dates with literal OCR provenance even when the
    # receipt format is outside deterministic parsing. Never synthesize a clock.
    evidence_text = " ".join(" ".join(line.split()) for line in lines if not INSTRUCTION.search(line))
    grounded_day = bool(draft and draft.date_evidence and draft.date_evidence.strip() and
                        " ".join(draft.date_evidence.split()) in evidence_text
                        and "[redacted" not in draft.date_evidence)
    if grounded_day and (proposal or provider_day):
        local = proposal.timestamp.astimezone(ZoneInfo(context.timezone)) if proposal and proposal.timestamp else None
        model_day = provider_day or (local.date() if local else proposal.observed_date)
        # If the evidence has a known numeric date format, it must itself be
        # valid and agree with the normalized day (e.g. reject February 30).
        if DATE_TEXT.fullmatch(draft.date_evidence.strip()):
            parsed_evidence, ambiguous_evidence = parse_date(draft.date_evidence, context)
            if not parsed_evidence or ambiguous_evidence or parsed_evidence.observed_date != model_day:
                decisions['date'] = 'invalid_or_conflicting_date_evidence'
                warnings.append("AMBIGUOUS_DATE")
                return None
        if provider_day and local and provider_day != local.date():
            decisions['date'] = 'date_timezone_mismatch'
            warnings.append("AMBIGUOUS_DATE")
            return None
        clock_matches = False
        if local and draft.time_evidence and draft.time_evidence in evidence_text:
            try:
                clock = time.fromisoformat(draft.time_evidence)
                verified, ambiguous_clock = parse_date(f"{local.date()} {draft.time_evidence}", context)
                clock_matches = (clock.tzinfo is None and clock == local.time() and verified is not None
                                 and not ambiguous_clock and verified.timestamp == proposal.timestamp)
            except ValueError:
                pass
        if days and model_day not in days:
            decisions['date'] = 'day_conflict'
            warnings.append("AMBIGUOUS_DATE")
            return None
        if not days:
            days.add(model_day)
        if local and clock_matches:
            if stamps and local != unique(stamps):
                decisions['date'] = 'time_conflict'
                warnings.append("AMBIGUOUS_DATE")
                return None
            stamps.add(proposal.timestamp)
    if (len(stamps) > 1 or len(days) > 1 or (days and provider_day and provider_day not in days)
        or (stamps and proposal and proposal.timestamp and proposal.timestamp not in stamps)
        or (days and not stamps and proposal and
            (proposal.timestamp.astimezone(ZoneInfo(context.timezone)).date()
             if proposal.timestamp else proposal.observed_date) not in days)):
        decisions['date'] = 'conflicting_dates_or_times'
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
    decisions['date'] = 'accepted' if result.timestamp else 'date_only_no_verified_clock'
    return result


def _note(candidates: Candidates, cited: Candidates, draft: GeminiDraft | None, lines: list[str], decisions: dict[str, str]) -> str | None:
    decisions['note'] = 'missing_or_no_valid_citation'
    if draft and draft.note and _evidence(lines, draft.note_evidence_lines):
        note = clean_note(draft.note)
        decisions['note'] = 'model_summary' if note else 'unsafe_or_empty_note'
        return note
    notes = {candidate.value for candidate in candidates.notes}
    if len(notes) == 1:
        decisions['note'] = 'unique_labeled_description'
        return unique(notes)
    if draft and draft.note:
        proposal = clean_note(draft.note)
        if proposal and proposal in {candidate.value for candidate in cited.notes}:
            decisions['note'] = 'cited_description'
            return proposal
        if proposal in notes and draft.note_line is not None and any(
            candidate.line == draft.note_line and candidate.value == proposal for candidate in candidates.notes
        ):
            decisions['note'] = 'cited_description'
            return proposal
    return None


def _classification(
    candidates: Candidates, draft: GeminiDraft | None, context: ScanContext, warnings: list[str], lines: list[str]
) -> Classification:
    direction = unique(candidates.directions)
    transaction_type: Literal["INCOME", "EXPENSE", "UNKNOWN"] = "UNKNOWN"
    reason = "no_model_or_direction_evidence"
    conflict = len(candidates.directions) > 1 or any(UNPAID_STATUS.match(line) for line in lines)
    if draft is not None and not conflict and direction in ("INCOME", "EXPENSE"):
        other_direction = "INCOME" if direction == "EXPENSE" else "EXPENSE"
        if draft.transaction_type != other_direction:
            transaction_type = direction
            reason = "explicit_direction"
    elif (draft is not None and not conflict and not candidates.directions
          and draft.transaction_type in ("INCOME", "EXPENSE")
          and _evidence(lines, draft.classification_evidence_lines)):
        transaction_type = draft.transaction_type
        reason = "model_semantic_evidence"
    if conflict or (draft and direction and draft.transaction_type in ("INCOME", "EXPENSE")
                    and draft.transaction_type != direction):
        reason = "contradictory_evidence"
    if transaction_type == "UNKNOWN":
        warnings.append("TRANSACTION_TYPE_UNCERTAIN")

    key = draft.category_key if draft else None
    entry = next((item for item in context.categories if item.key == key), None)
    accepted = bool(draft and draft.transaction_type == transaction_type and entry
                    and transaction_type in ("INCOME", "EXPENSE") and entry.type == transaction_type)
    category_reason = ("accepted" if accepted else "unknown_key" if key and entry is None
                       else "type_unresolved" if transaction_type == "UNKNOWN"
                       else "type_mismatch" if entry else "no_key")
    logger.info("request_id=%s stage=classification type_before=%s type_after=%s type_reason=%s category_present=%s category_kept=%s category_reason=%s",
                request_id.get(), draft.transaction_type if draft else "NONE", transaction_type, reason,
                key is not None, accepted, category_reason)
    if accepted:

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
    decisions: dict[str, str] = {}
    amount, currency = _amount(
        candidates, _line_candidates(lines, draft.amount_line if draft else None, context),
        contextual_amounts(lines), draft, warnings,
    )
    parsed_date = _date(
        candidates, _line_candidates(lines, draft.date_line if draft else None, context), draft, context, warnings, lines, decisions
    )
    note = _note(candidates, _line_candidates(lines, draft.note_line if draft else None, context), draft, lines, decisions)
    classification = _classification(candidates, draft, context, warnings, lines)
    logger.info("request_id=%s stage=validation amount_kept=%s date_kept=%s timestamp_kept=%s note_kept=%s date_reason=%s note_reason=%s",
                request_id.get(), amount is not None, parsed_date is not None,
                parsed_date is not None and parsed_date.timestamp is not None, note is not None,
                decisions['date'], decisions['note'])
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
