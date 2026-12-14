import re
import unicodedata

from .clients.ocr_space import MAX_OCR_CHARS

# Labels constrain replacement to identifier fields. Generic digit runs are
# intentionally not removed, since they can be valid financial amounts.
IDENTIFIER = re.compile(
    r"^(?:số\s+)?(?:tài khoản(?: (?:nguồn|đích|nhận|thụ hưởng))?|stk|"
    r"mã (?:tham chiếu|giao dịch|xác thực|khách hàng)|số tham chiếu|"
    r"số thẻ|số điện thoại|điện thoại|email|cccd|cmnd|hộ chiếu|"
    r"(?:tên )?người (?:gửi|nhận|thụ hưởng)|bên (?:gửi|nhận)|chủ tài khoản|họ và tên|địa chỉ|"
    r"account(?: number)?|reference(?: number)?|card number|phone|recipient|sender)"
    r"(?=\s|:|$)\s*[:：]?\s*(.*)$", re.IGNORECASE,
)
INLINE_ID = re.compile(
    r"\b(?:(?:số tài khoản|stk|cccd|cmnd|mã giao dịch|mã tham chiếu|số tham chiếu|reference|ref)"
    r"\s*[:#=-]\s*)[\w-]{4,}\b", re.IGNORECASE,
)
EMAIL = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+", re.UNICODE)
PHONE = re.compile(r"(?<![\w.,])(?:\+84[ .-]?|0)[35789](?:[ .-]?[0-9]){8}(?![\w.,])")
CARD = re.compile(r"(?<![\w.,])(?:[0-9]{14,19}|[0-9]{4}([ -])[0-9]{4}\1[0-9]{4}\1[0-9]{4})(?![\w.,])")
COLUMN_SEPARATOR = re.compile(
    r"( [|·] |\s*;\s*(?=(?:nội dung|ngày|thời gian|số tiền|tổng thanh toán)\b))", re.I
)
INSTRUCTION = re.compile(
    r"\b(?:ignore|disregard|forget|override|bỏ qua|phớt lờ)\b.{0,50}"
    r"\b(?:instructions?|prompts?|rules?|chỉ dẫn|hướng dẫn|chỉ thị|quy tắc)\b|"
    r"\b(?:system prompt|system message|developer message|jailbreak|"
    r"(?:trả về|output|return)\s+(?:json|schema))\b|https?://|<\|",
    re.IGNORECASE,
)


def normalize_ocr(text: str) -> str:
    text = unicodedata.normalize("NFC", text[:MAX_OCR_CHARS])
    text = text.replace("\r\n", "\n").replace("\r", "\n").replace("\u2028", "\n").replace("\u2029", "\n")
    text = "".join(
        char if char == "\n" or not unicodedata.category(char).startswith("C") else (" " if char == "\t" else "")
        for char in text
    )
    return "\n".join(re.sub(r"[^\S\n]+", " ", line).strip() for line in text.split("\n")).strip()


def redact_inline(text: str) -> str:
    for pattern in (INLINE_ID, EMAIL, PHONE, CARD):
        text = pattern.sub("[redacted]", text)
    return text


def redact_for_gemini(text: str) -> str:
    lines = text.split("\n")
    for index, line in enumerate(lines):
        columns = COLUMN_SEPARATOR.split(line)
        if len(columns) > 1:
            for pos in range(0, len(columns), 2):
                column = columns[pos]
                if IDENTIFIER.fullmatch(column):
                    match = IDENTIFIER.fullmatch(column)
                    columns[pos] = column[:match.start(1)] + "[redacted]"
                else:
                    columns[pos] = redact_inline(column)
            lines[index] = "".join(columns)
            continue
        match = IDENTIFIER.fullmatch(line)
        if match:
            value = match.group(1)
            if value:
                # Preserve field roles and explicitly corporate beneficiaries,
                # while removing private names and identifier values.
                corporate = re.match(r"(?:công ty|cong ty|cty)\b", value, re.I)
                beneficiary = re.match(r"(?:tên )?người (?:nhận|thụ hưởng)", line, re.I)
                lines[index] = (line[:match.start(1)] +
                                (redact_inline(value) if corporate and beneficiary else "[redacted]"))
            else:
                lines[index] = "[redacted label]"
                if index + 1 < len(lines):
                    following = lines[index + 1]
                    # Avoid swallowing the next labeled field, transaction date or money.
                    if (following and not re.match(r"^[^\d:]{1,48}:", following)
                        and not re.search(r"\b(?:vnd|vnđ|usd|eur)\b|[0-9]{1,4}[/\-][0-9]{1,2}[/\-][0-9]", following, re.I)):
                        corporate = re.match(r"(?:công ty|cong ty|cty)\b", following, re.I)
                        beneficiary = re.match(r"(?:tên )?người (?:nhận|thụ hưởng)", line, re.I)
                        lines[index + 1] = (redact_inline(following) if corporate and beneficiary else "[redacted]")
        else:
            lines[index] = redact_inline(line)
    return "\n".join(lines)[:MAX_OCR_CHARS]


def clean_note(value: str) -> str | None:
    value = normalize_ocr(value)
    if not value or "\n" in value or INSTRUCTION.search(value) or IDENTIFIER.fullmatch(value):
        return None
    value = redact_inline(value)
    # ID-like runs are unnecessary in a note and more sensitive than in OCR.
    value = re.sub(r"(?<!\w)(?=[A-Za-z0-9-]*[0-9])[A-Za-z0-9-]{8,}(?!\w)", "[redacted]", value)
    return value[:500] if re.search(r"[^\W\d_]", value.replace("[redacted]", "")) else None
