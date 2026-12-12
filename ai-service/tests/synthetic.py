import json

BIDV_TEXT = """XÁC NHẬN GIAO DỊCH
Đã trừ tiền
Số tiền giao dịch: 174.540,50 VNĐ
Phí giao dịch: 2.200 VND
Số dư khả dụng: 1.824.500 VND
Ngày giao dịch: 04/10/2026 17:12:58
Nội dung chuyển khoản: Bữa trưa nhóm A
Số tài khoản: 000000000111
Người thụ hưởng: Khách Tổng Hợp
Mã tham chiếu: SYNREF-000001
Email: synthetic@example.invalid
Số điện thoại: 0901234567
Số thẻ: 0000 0000 0000 0000
"""

COOP_TEXT = """Ghi có
Transaction amount:
VND 2,000,000.25
Ngày giao dịch: 29/02/2024
Diễn giải:
Hoàn ứng nhóm B
"""

CATEGORIES = [
    {"key": "synthetic-meal", "label": "Khác", "type": "EXPENSE", "parent_path": ["Bữa ăn"]},
    {"key": "synthetic-travel", "label": "Khác", "type": "EXPENSE", "parent_path": ["Di chuyển"]},
    {"key": "synthetic-income", "label": "Hoàn ứng", "type": "INCOME"},
]


def draft(**overrides):
    return {
        "amount": "174540.50", "currency": "VND",
        "transaction_date": "2026-10-04T17:12:58+07:00", "observed_date": None,
        "note": "Bữa trưa nhóm A", "transaction_type": "EXPENSE", "category_key": "synthetic-meal",
        "amount_line": 3, "date_line": 6, "note_line": 7,
        **overrides,
    }


def ocr_body(*pages, **overrides):
    return {
        "IsErroredOnProcessing": False, "OCRExitCode": "1",
        "ParsedResults": [{"FileParseExitCode": "1", "ParsedText": text} for text in pages],
        **overrides,
    }


def gemini_body(data=None, *, raw=None, reason="STOP"):
    return {"candidates": [{
        "finishReason": reason,
        "content": {"role": "model", "parts": [{"text": raw if raw is not None else json.dumps(data, ensure_ascii=False)}]},
    }]}
