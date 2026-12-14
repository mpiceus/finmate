"""Deterministic candidates from receipt text, with line and role evidence."""
import re
from dataclasses import dataclass, field
from datetime import date, datetime, time, timezone
from decimal import Decimal
from typing import Literal
from zoneinfo import ZoneInfo

from .preprocessing import IDENTIFIER, INSTRUCTION, clean_note
from .schemas import ScanContext

MAX_AMOUNT = Decimal("9999999999999.99")
CANONICAL_AMOUNT = re.compile(r"(?:0|[1-9][0-9]{0,12})(?:\.[0-9]{1,2})?")
CURRENCY_TOKEN = r"VNĐ|VND|USD|EUR|JPY|GBP|AUD|CAD|CNY|KRW|SGD|THB|HKD|CHF|MYR|₫|đ|[$€£¥]"
MONEY = re.compile(
    rf"(?:(?P<left>{CURRENCY_TOKEN})\s*)?(?P<number>[0-9][0-9., ]*)(?:\s*(?P<right>{CURRENCY_TOKEN}))?",
    re.IGNORECASE,
)
CURRENCIES = {"VNĐ": "VND", "Đ": "VND", "₫": "VND", "€": "EUR", "£": "GBP"}
# $ and ¥ are shared symbols. An adjacent ISO code is required to resolve them.
SHARED = {"$", "¥"}
Role = Literal["amount", "payable", "total", "fee", "balance", "discount", "bare", "date", "note"]


def labeled(pattern: str) -> re.Pattern:
    words = pattern.replace(" ", r"[ \t]+")
    return re.compile(rf"^(?:{words})(?=[ \t]|[:：=]|$)[ \t]*[:：=]?[ \t]*(.*)$", re.IGNORECASE)


FIELDS: dict[str, re.Pattern] = {
    "amount": labeled(r"số tiền(?: giao dịch| chuyển khoản| chuyển| nhận| thanh toán| ghi nợ| ghi có| đã trừ)?|"
                      r"giá trị giao dịch|transaction amount|amount (?:sent|received)|amount"),
    "payable": labeled(r"tổng (?:(?:số )?tiền )?(?:đã thanh toán|thanh toán|thực trả)|total paid|amount paid"),
    "total": labeled(r"tổng (?:cộng|(?:số )?tiền)|total amount|grand total|total"),
    "fee": labeled(r"(?:phí|lệ phí)(?: giao dịch| chuyển khoản)?|thuế|vat|fee|tax"),
    "balance": labeled(r"số dư(?: khả dụng| tài khoản| sau giao dịch)?|(?:available |account )?balance"),
    "discount": labeled(r"chiết khấu|giảm giá|khuyến mại|khuyến mãi|hoàn thưởng|ưu đãi|discount|reward|cashback"),
    "date": labeled(r"ngày giờ giao dịch|ngày giao dịch|thời gian(?: giao dịch)?|thời điểm giao dịch|"
                    r"transaction (?:date|time)|date(?: and time)?|ngày"),
    "note": labeled(r"nội dung(?: giao dịch| chuyển khoản| thanh toán| chuyển tiền)?|"
                    r"diễn giải|lời nhắn|transaction description|description|memo"),
}
FIELD_ORDER = ("fee", "balance", "discount", "payable", "total", "amount", "date", "note")
INCOME = re.compile(r"^(?:ghi có|tiền vào|đã nhận tiền|nhận được tiền|tiền nhận được|giao dịch ghi có|credited|incoming transfer)\b", re.I)
EXPENSE = re.compile(r"^(?:ghi nợ|tiền ra|đã trừ tiền|giao dịch ghi nợ|đã thanh toán|"
                     r"thanh toán thành công|debited|outgoing transfer|payment successful)\b", re.I)
DEBIT_AMOUNT = re.compile(r"^số tiền[ \t]+(?:ghi nợ|đã trừ)\b", re.I)
CREDIT_AMOUNT = re.compile(r"^số tiền[ \t]+(?:nhận|ghi có)\b", re.I)
INVOICE_HEADING = re.compile(r"hóa đơn thanh toán", re.I)
PURCHASE_DESCRIPTION = re.compile(r"^mua\s", re.I)
UNPAID_STATUS = re.compile(
    r"^(?:(?:trạng thái(?: thanh toán)?)[ :：]+)?(?:chưa thanh toán|chờ thanh toán|cần thanh toán)\b", re.I
)
TRANSACTION_HEADING = re.compile(
    r"(?:giao dịch|chuyển tiền|thanh toán) thành công|biên nhận (?:giao dịch|chuyển khoản)|"
    r"transaction (?:receipt|successful)|payment successful",
    re.I,
)
PROMOTION_HEADING = re.compile(
    r"^(?:quảng cáo|ưu đãi đầu tư|khuyến m[ạã]i dành riêng|advertisement)(?=\s|:|$)", re.I
)
DATE_TEXT = re.compile(
    r"(?<![0-9])(?P<day>[0-9]{4}-[0-9]{2}-[0-9]{2}|[0-9]{1,2}(?P<sep>[/\.\-])[0-9]{1,2}(?P=sep)[0-9]{4})"
    r"(?:[ T]*(?P<clock>[0-9]{2}:[0-9]{2}(?::[0-9]{2}(?:\.[0-9]{1,6})?)?)"
    r" *(?P<offset>Z|[+-][0-9]{2}:[0-9]{2})?)?"
)


@dataclass(frozen=True)
class Money:
    amount: Decimal
    currency: str | None


@dataclass(frozen=True)
class AmountCandidate:
    value: Money
    role: Role
    line: int


@dataclass(frozen=True)
class DateValue:
    observed_date: date
    timestamp: datetime | None = None


@dataclass(frozen=True)
class DateCandidate:
    value: DateValue
    labeled: bool
    line: int


@dataclass(frozen=True)
class NoteCandidate:
    value: str = field(repr=False)
    line: int


@dataclass
class Candidates:
    amounts: list[AmountCandidate] = field(default_factory=list, repr=False)
    dates: list[DateCandidate] = field(default_factory=list, repr=False)
    notes: list[NoteCandidate] = field(default_factory=list, repr=False)
    directions: set[str] = field(default_factory=set)
    uncertain_date: bool = False
    ambiguous_amount: bool = False


def canonical_amount(value: str | None) -> Decimal | None:
    if value is None or not CANONICAL_AMOUNT.fullmatch(value):
        return None
    amount = Decimal(value)
    return amount if 0 < amount <= MAX_AMOUNT else None


def parse_money(value: str) -> Money | None:
    if len(value) > 60 or not (match := MONEY.fullmatch(value.strip())):
        return None
    left, right = match.group("left", "right")
    tokens = [CURRENCIES.get(token.upper(), token.upper()) for token in (left, right) if token]
    codes = {token for token in tokens if token not in SHARED}
    if (len(codes) > 1 or ("$" in tokens and codes and not codes <= {"USD", "CAD", "AUD", "SGD", "HKD"})
        or ("¥" in tokens and codes and not codes <= {"JPY", "CNY"})):
        return None

    raw = match.group("number").strip()
    separators = {char for char in raw if char in " .,"}
    fraction = ""
    if "." in separators or "," in separators:
        last = max(raw.rfind("."), raw.rfind(","))
        sep = raw[last]
        tail = raw[last + 1:]
        if len(tail) in (1, 2) and tail.isascii() and tail.isdecimal():
            fraction = "." + tail
            raw = raw[:last]
            if sep in raw:
                return None
    group_separators = {char for char in raw if char in " .,"}
    if group_separators:
        if len(group_separators) != 1:
            return None
        sep = re.escape(next(iter(group_separators)))
        if not re.fullmatch(rf"[0-9]{{1,3}}(?:{sep}[0-9]{{3}})+", raw):
            return None
        raw = raw.replace(next(iter(group_separators)), "")
    if not re.fullmatch(r"[0-9]+", raw):
        return None
    amount = canonical_amount((raw.lstrip("0") or "0") + fraction)
    return Money(amount, next(iter(codes), None)) if amount is not None else None


def parse_date(value: str, context: ScanContext) -> tuple[DateValue | None, bool]:
    match = DATE_TEXT.fullmatch(value.strip())
    if not match:
        return None, False
    day, sep, clock, offset = match.group("day", "sep", "clock", "offset")
    try:
        if sep:
            d, m, y = map(int, day.split(sep))
            if d != m and d <= 12 and m <= 12 and context.locale.split("-")[0].lower() != "vi":
                return None, True
            observed = date(y, m, d)
        else:
            observed = date.fromisoformat(day)
        if clock is None:
            return DateValue(observed), False

        local = datetime.combine(observed, time.fromisoformat(clock))
        if offset:
            timestamp = datetime.fromisoformat(local.isoformat() + ("+00:00" if offset == "Z" else offset))
            # Python normalizes offsets such as +07:60, which are invalid ISO offsets.
            if offset != "Z" and int(offset[-2:]) >= 60:
                return None, False
            return DateValue(observed, timestamp.astimezone(timezone.utc)), False
        zone = ZoneInfo(context.timezone)
        possible = set()
        for fold in (0, 1):
            utc = local.replace(tzinfo=zone, fold=fold).astimezone(timezone.utc)
            if utc.astimezone(zone).replace(tzinfo=None) == local:
                possible.add(utc)
        if len(possible) != 1:
            return DateValue(observed), True
        return DateValue(observed, possible.pop()), False
    except (ValueError, OverflowError):
        return None, False


def split_field(line: str) -> tuple[str | None, str]:
    for role in FIELD_ORDER:
        if match := FIELDS[role].fullmatch(line):
            return role, match.group(1).strip()
    return None, line


def transaction_rows(text: str) -> list[str]:
    """Keep OCR line numbering and ignore clearly marked promotional footers."""
    lines = text.split("\n")
    for index, line in enumerate(lines):
        if PROMOTION_HEADING.match(line):
            return lines[:index]
    return lines


def contextual_amounts(lines: list[str]) -> list[AmountCandidate]:
    """Link a currency token to a transaction heading in the same row or the row above."""
    evidence = []
    for index, row in enumerate(lines):
        columns = re.split(r" [|·] ", row)
        if len(columns) == 2:
            heading, value = columns
        elif index > 0:
            heading, value = lines[index - 1], row
        else:
            continue
        if TRANSACTION_HEADING.fullmatch(heading.rstrip(" :：")):
            money = parse_money(value)
            if money is not None and money.currency:
                evidence.append(AmountCandidate(money, "amount", index + 1))
    return evidence


def extract_candidates(text: str, context: ScanContext) -> Candidates:
    result = Candidates()
    lines = transaction_rows(text)
    consumed: set[int] = set()
    for index, raw in enumerate(lines):
        if index in consumed or not raw or IDENTIFIER.fullmatch(raw) or INSTRUCTION.search(raw):
            continue
        role, value = split_field(raw)
        if role is None:
            if INCOME.match(raw):
                result.directions.add("INCOME")
            if EXPENSE.match(raw):
                result.directions.add("EXPENSE")
        value_index = index
        if role and not value and index + 1 < len(lines):
            below = lines[index + 1]
            if below and not split_field(below)[0] and not IDENTIFIER.fullmatch(below) and not INSTRUCTION.search(below):
                if role == "note":
                    continues = not (parse_money(below) is not None or DATE_TEXT.fullmatch(below))
                elif role == "date":
                    continues = bool(DATE_TEXT.fullmatch(below))
                else:
                    continues = parse_money(below) is not None
                if continues:
                    value, value_index = below, index + 1
                    consumed.add(value_index)
        if role == "note":
            if note := clean_note(value):
                result.notes.append(NoteCandidate(note, value_index + 1))
            continue
        source = value_index + 1
        if role in (None, "date"):
            for match in DATE_TEXT.finditer(value):
                parsed, ambiguous = parse_date(match.group(0), context)
                result.uncertain_date |= ambiguous
                if parsed:
                    result.dates.append(DateCandidate(parsed, role == "date", source))
        if role != "date":
            money = parse_money(value)
            if money and (role or money.currency):
                result.amounts.append(AmountCandidate(money, role or "bare", source))
                if role == "amount" and CREDIT_AMOUNT.match(raw):
                    result.directions.add("INCOME")
                if role == "amount" and DEBIT_AMOUNT.match(raw):
                    result.directions.add("EXPENSE")
            elif role in {"amount", "payable", "total"} and value:
                result.ambiguous_amount = True
    if (
        any(INVOICE_HEADING.fullmatch(line.rstrip(" :：")) for line in lines)
        and any(candidate.role == "payable" and candidate.value.currency == "VND" for candidate in result.amounts)
        and any(PURCHASE_DESCRIPTION.match(note.value) for note in result.notes)
        and not any(UNPAID_STATUS.match(line) for line in lines)
    ):
        result.directions.add("EXPENSE")
    return result
