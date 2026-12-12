# FinMate AI Service

FastAPI nhận một ảnh và ngữ cảnh danh mục từ Laravel. Laravel chịu trách nhiệm xác thực người dùng, sở hữu tài khoản, ánh xạ danh mục và tạo giao dịch sau xác nhận. Python chỉ xử lý gợi ý và không có kết nối database. CP2 đã nối pipeline OCR–LLM vào ứng dụng. Lời gọi provider mặc định tắt. Pipeline trả bản nháp cần xác nhận, với cùng schema CP1.

## Cấu trúc

| Đường dẫn | Trách nhiệm |
|---|---|
| `app/main.py`, `app/config.py` | Entrypoint `app.main:app`, metadata OpenAPI, cấu hình có kiểu |
| `app/routes.py`, `app/auth.py`, `app/schemas.py` | Health, xác thực nội bộ, multipart và schema |
| `app/image_validation.py`, `app/pipeline.py` | Xác minh ảnh JPEG/PNG, interface DI, điều phối pipeline và quản lý vòng đời client |
| `app/preprocessing.py`, `app/extraction.py`, `app/validation.py` | Chuẩn hóa và che dữ liệu, tìm ứng viên, đối chiếu và kiểm tra nghiệp vụ |
| `app/prompts.py` | System instruction và context JSON sử dụng danh mục theo request |
| `app/errors.py`, `app/logging.py` | Error response an toàn và log vận hành |
| `app/clients/`, `tests/` | Transport giới hạn, client OCR.space/Gemini và test CP1/CP2 |

## Chạy local bằng PowerShell

Từ repository root, tạo venv bằng Python 3.10 và cài các bản đã pin. Bỏ qua lệnh tạo venv nếu `.venv` đã tồn tại.

```powershell
Set-Location D:\finmate\finmate\ai-service
python --version
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m pip check
```

Tạo cấu hình local một lần. Để chạy health, có thể bỏ qua bước tạo `.env`. Để thử request scan có xác thực, tạo token ngẫu nhiên riêng cho local. Lệnh bên dưới chỉ tạo file mới khi chưa có `.env` và ghi token trực tiếp vào file.

```powershell
if (Test-Path -LiteralPath '.env') {
    throw 'The local .env already exists. Keep its local settings or edit it directly.'
}
$finmateAiLocalToken = & .\.venv\Scripts\python.exe -c 'from secrets import token_urlsafe; print(token_urlsafe(32))'
if ($LASTEXITCODE -ne 0 -or -not $finmateAiLocalToken) { throw 'Token generation failed.' }
$finmateAiExample = Get-Content -LiteralPath '.env.example' -Raw
$finmateAiConfig = $finmateAiExample -replace '(?m)^AI_SERVICE_TOKEN=[^\r\n]*', "AI_SERVICE_TOKEN=$finmateAiLocalToken"
[System.IO.File]::WriteAllText((Join-Path (Get-Location).Path '.env'), $finmateAiConfig)
Remove-Variable finmateAiLocalToken,finmateAiExample,finmateAiConfig
```

Khi được phê duyệt thử provider, nhập key OCR.space vào `OCR_SPACE_API_KEY` và key Gemini vào `GEMINI_API_KEY` trong file local hoặc secret môi trường tiến trình. Khi đó mới đặt `AI_PROVIDER_CALLS_ENABLED=true`. Hiện giữ cờ mặc định false. Mỗi key phải dùng cho đúng provider. Dùng cùng giá trị `AI_SERVICE_TOKEN` ở Laravel và Python khi triển khai kết nối ở checkpoint tích hợp. File `.env` được Git ignore.

Chạy Uvicorn qua entrypoint đọc `HOST`, `PORT` và `LOG_LEVEL` từ settings. Dùng Ctrl+C để dừng.

```powershell
.\.venv\Scripts\python.exe -m app.main
```

Từ PowerShell khác, gọi liveness và xem OpenAPI local.

```powershell
Invoke-RestMethod -Uri 'http://127.0.0.1:8001/health'
Invoke-RestMethod -Uri 'http://127.0.0.1:8001/openapi.json'
```

`GET /health` trả `{"status":"ok","service":"finmate-ai"}` và chỉ kiểm tra liveness. Tài liệu tương tác tại `/docs` ở local. `APP_ENV=production` tắt các route tài liệu và debug HTTP luôn tắt.

## Internal API

`POST /internal/v1/transactions/scan` dùng `Authorization: Bearer <AI_SERVICE_TOKEN>` và `Content-Type: multipart/form-data`. `X-Request-ID` là tùy chọn, dài 1–64 ký tự ASCII. Ký tự đầu là chữ hoặc số, các ký tự sau có thể thêm dấu chấm, gạch dưới hoặc gạch ngang. Request ID vắng mặt hoặc không hợp lệ được thay bằng UUID hex. ID hiệu lực được trả trong header `X-Request-ID` và trong response scan. Dùng ID ngẫu nhiên, tránh đặt thông tin người dùng vào ID.

| Multipart field | Quy tắc |
|---|---|
| `image` | Đúng một file JPEG/PNG một khung hình, tối đa 1.000.000 byte và 12.000.000 pixel theo mặc định. Kiểm tra theo nội dung và giải mã thực tế. |
| `context` | Đúng một field text chứa JSON UTF-8, tối đa 32.768 byte. Bắt buộc `locale` dạng gọn như `vi-VN` (tối đa 35 ký tự), `timezone` theo IANA (tối đa 64 ký tự) và `categories` (0–100 phần tử). |
| Category item | `key` duy nhất, 1–64 ký tự chữ, số hoặc `._~-`. `label` dài 1–120 ký tự sau trim. `type` là `INCOME` hoặc `EXPENSE`. `parent_path` tùy chọn là danh sách tối đa 8 nhãn tổ tiên, theo thứ tự từ gốc. |
| Tổng body | Tối đa 1.049.152 byte ở cấu hình mặc định, gồm file, context và 16.384 byte multipart overhead. Có thể giảm giới hạn file và pixel trong settings. |

Context tổng hợp có dạng sau.

```json
{"locale":"vi-VN","timezone":"Asia/Ho_Chi_Minh","categories":[{"key":"sample-a","label":"Danh mục mẫu","type":"EXPENSE","parent_path":["Nhóm mẫu"]}]}
```

Contract thành công dành cho pipeline đã triển khai hoặc mock trong test. Response nội bộ dùng cấu trúc dưới đây, không có envelope Laravel.

```json
{
  "request_id": "generated-request-id",
  "extracted": {
    "amount": null,
    "currency": null,
    "transaction_date": null,
    "observed_date": null,
    "note": null
  },
  "classification": {
    "transaction_type": "UNKNOWN",
    "category_key": null,
    "reason_code": null
  },
  "missing_fields": [],
  "warnings": [],
  "requires_confirmation": true
}
```

`amount` là chuỗi decimal dương có tối đa 13 chữ số nguyên và 2 chữ số thập phân, hoặc `null`. `currency` là mã ba chữ cái in hoa hoặc `null`. `transaction_date` dùng ISO 8601 UTC và được trả với hậu tố `Z`. `observed_date` là ngày dạng `YYYY-MM-DD` khi chỉ đọc được ngày. Kiểu giao dịch thuộc `INCOME`, `EXPENSE`, `TRANSFER`, `UNKNOWN`. Category key phải có trong context và cùng loại. Laravel sẽ ánh xạ key sang ID theo quyền sở hữu. Các trường ngoài schema bị từ chối. Dữ liệu cần xác nhận luôn có `requires_confirmation: true` do ứng dụng đặt.

| HTTP | Code | Trường hợp |
|---|---|---|
| 401 | `UNAUTHENTICATED` | Thiếu token, token sai hoặc service chưa cấu hình token |
| 413 | `REQUEST_TOO_LARGE`, `IMAGE_TOO_LARGE` | Body, số byte ảnh hoặc số pixel vượt giới hạn |
| 415 | `UNSUPPORTED_MEDIA_TYPE`, `UNSUPPORTED_IMAGE_TYPE` | Request sai media type, ảnh ngoài định dạng hỗ trợ hoặc nhiều khung hình |
| 422 | `VALIDATION_ERROR`, `IMAGE_UNREADABLE`, `OCR_UNREADABLE` | Request sai schema, ảnh không giải mã được hoặc OCR không cung cấp dữ liệu trích xuất đáng tin cậy |
| 503 | `AI_UNAVAILABLE`, `AI_TIMEOUT` | Provider bị tắt/thiếu cấu hình, deadline toàn request theo contract CP1, hoặc timeout trong bước provider |
| 503 | `OCR_PROVIDER_UNAVAILABLE`, `GEMINI_PROVIDER_UNAVAILABLE` | Provider từ chối cấu hình/xác thực hoặc lỗi kết nối/máy chủ không thể tiếp tục |
| 503 | `PROVIDER_RATE_LIMITED` | Provider báo quá giới hạn hoặc quota |
| 503 | `AI_BAD_RESPONSE` | Response quá lớn, sai JSON/schema, lỗi upstream không phân loại được hoặc Gemini từ chối an toàn |
| 500 | `INTERNAL_ERROR` | Lỗi không dự kiến hoặc kết quả pipeline sai schema |

Lỗi có `code`, `message`, `request_id` và có thể có `errors` theo field. `AI_REQUEST_TIMEOUT=75` là deadline scan ở application. `OCR_SPACE_TIMEOUT=30` và `GEMINI_TIMEOUT=30` là budget tính bằng giây cho từng bước, gồm retry và backoff. Các giá trị khởi điểm này chưa phải SLA production.

## Test và giới hạn bảo mật

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
.\.venv\Scripts\python.exe -m pip check
.\.venv\Scripts\python.exe -m pytest -q
```

Tests dùng Pillow tạo ảnh trong bộ nhớ và inject pipeline giả lập. Test ASGI đếm số lần gọi `receive` để xác nhận request thiếu/sai token bị từ chối trước khi ứng dụng đọc multipart. Ứng dụng kiểm tra cả `Content-Length` và số byte từ ASGI stream. Parser đóng upload khi parse lỗi, application đóng upload sau khi lấy nội dung. Log vận hành chỉ gồm request ID, route, status, thời lượng, kích thước ảnh và mã lỗi an toàn.

Reverse proxy và ASGI server có thể đã nhận hoặc buffer dữ liệu trước khi ứng dụng xác thực. Khi triển khai, đặt giới hạn body, timeout nhận body và concurrency ở reverse proxy hoặc nền tảng. Hủy coroutine chỉ giới hạn thời gian chờ xử lý. Công việc giải mã đồng bộ đã bắt đầu trong worker thread có thể cần chạy đến khi kết thúc. Các giới hạn byte và pixel áp dụng độc lập với deadline.

## Pipeline CP2

Ảnh đã xác thực → OCR.space → chuẩn hóa và che dữ liệu → ứng viên regex và Gemini structured output → đối chiếu, kiểm tra nghiệp vụ → response nội bộ.

- **OCR.space** gửi HTTPS POST với header apikey, multipart field file và OCREngine mặc định 2. Client đọc cờ lỗi, mã kết quả toàn ảnh và từng trang, hỗ trợ nhiều ParsedResults và giữ trang đọc được khi có kết quả một phần. Response tối đa 256 KiB, văn bản tối đa 24.000 ký tự. [Đặc tả OCR.space](https://ocr.space/ocrapi)
- **Gemini** dùng google-genai 2.33.0 và models.generate_content qua client async. Model lấy từ GEMINI_MODEL, mặc định gemini-3.1-flash-lite. Schema GeminiDraft độc lập với ScanResponse. Ứng dụng kiểm tra JSON và kiểu trường cục bộ, giới hạn response 128 KiB, 1.024 token đầu ra và 8.192 ký tự JSON. Tools, tự gọi hàm và tự tiếp tục được tắt. [Gemini structured output](https://ai.google.dev/gemini-api/docs/structured-output)
- **Nhận diện trường** khớp nhãn từ đầu dòng, ưu tiên nhãn cụ thể trong mỗi nhóm và ưu tiên các vai trò như phí/số dư trước số tiền chung. Parser nhận giá trị cùng dòng hoặc trên dòng liền sau nếu kiểu giá trị phù hợp. Các nhãn như `Số tiền đã trừ`, `Tổng thanh toán` và `Ngày` có fixture hồi quy. Phần quảng cáo có tiêu đề nhận diện được được loại khỏi bước tạo ứng viên và xác minh bằng chứng.
- **Đối chiếu** phân biệt thiếu ứng viên với mâu thuẫn. Gemini có thể bổ sung số tiền khi OCR xác nhận cùng giá trị và vai trò trên dòng được trích dẫn, kể cả cột phân cách rõ hoặc số tiền có tiền tệ đặt ngay sau tiêu đề giao dịch. Số dư, phí, giảm giá và định danh không đủ để chứng minh vai trò số tiền giao dịch. Ứng viên OCR rõ ràng vẫn dùng được khi Gemini thiếu giá trị. Khi nhiều khoản đáng tin cậy cạnh tranh, hoặc hai nguồn còn mâu thuẫn sau khi kiểm tra vai trò và giá trị, giữ số tiền rỗng và cảnh báo. Không đưa bằng chứng thô hoặc điểm xác suất vào response.
- **Số tiền và tiền tệ** dùng Decimal dương, tối đa 9999999999999.99 với hai chữ số thập phân. Cách nhóm hàng nghìn và phần thập phân phải hợp lệ, không tự làm tròn. Chỉ điền amount khi OCR xác nhận VND. Tiền tệ được chứng từ xác nhận có thể giữ lại khi amount còn tranh chấp hoặc là ngoại tệ. Locale và đề xuất của Gemini không đủ để xác nhận tiền tệ. Pipeline không quy đổi tiền.
- **Thời gian** giữ ngày lịch trên chứng từ trong `observed_date` theo `YYYY-MM-DD`. Ngày Gemini trả theo định dạng khác chỉ được dùng sau khi phân tích hợp lệ, không mơ hồ theo locale và được OCR đối chiếu. Timestamp được chuẩn hóa UTC. Nếu thiếu offset, dùng múi giờ IANA trong context và kiểm tra giờ bị lặp hoặc bị bỏ qua do DST. Khi ảnh chỉ có giờ và phút `HH:mm`, giây `00` là quy ước biểu diễn độ chính xác đến phút. Khi ảnh chỉ có ngày, `transaction_date` là null và có `DATE_TIME_REQUIRED`.
- **Loại và danh mục** suy ra hướng từ các dấu hiệu như ghi nợ, ghi có hoặc hóa đơn có tổng thanh toán và nội dung mua hàng phù hợp. Trạng thái chưa thanh toán hoặc chờ thanh toán chặn suy luận dựa trên hóa đơn. Hướng thiếu căn cứ hoặc mâu thuẫn trả `UNKNOWN`. Chữ chuyển tiền không xác nhận quyền sở hữu hai tài khoản. Category dùng opaque key cùng loại trong context, với `parent_path` để phân biệt nhãn trùng. Note lấy nội dung giao dịch có nhãn và đi qua bộ lọc.
- **Kết quả một phần** giữ được trường có chứng cứ khi bước Gemini lỗi kết nối, timeout hoặc lỗi máy chủ và còn budget toàn request. Khi đó loại giao dịch là UNKNOWN, category key rỗng và có cảnh báo AI_CLASSIFICATION_UNAVAILABLE. Lỗi xác thực/quota/schema/safety là lỗi provider. OCR không đọc được hoặc không còn trường đáng tin cậy sẽ trả lỗi thay vì bản nháp trống.

| Cảnh báo | Điều kiện |
|---|---|
| `AMBIGUOUS_AMOUNT` | Nhiều khoản cạnh tranh, mâu thuẫn hoặc giá trị không đủ căn cứ |
| `DATE_TIME_REQUIRED` | Chỉ có ngày lịch |
| `AMBIGUOUS_DATE` | Ngày hoặc giờ mơ hồ, mâu thuẫn |
| `CURRENCY_REVIEW_REQUIRED` | Tiền tệ khác VND, chưa rõ hoặc mâu thuẫn |
| `CATEGORY_UNRESOLVED` | Không có key phù hợp hoặc key sai allowlist/loại |
| `TRANSACTION_TYPE_UNCERTAIN` | Chưa xác nhận được hướng dòng tiền |
| `OCR_PARTIAL_RESULT` | OCR còn phần đọc được hoặc văn bản bị giới hạn |
| `AI_CLASSIFICATION_UNAVAILABLE` | Lỗi tạm thời của Gemini và có bản nháp một phần |

Deadline toàn scan bắt đầu trước khi đọc multipart, dùng đồng hồ monotonic và được áp dụng cả ở hai bước provider. HTTPX và SDK có timeout transport tính theo budget còn lại. Mỗi bước retry tối đa một lần cho lỗi tạm thời khi còn budget cho backoff 150 ms. SDK được cấu hình một lần thử để tránh retry chồng. Cả client HTTP và SDK được đóng ở lifespan. Cancellation chặn retry tiếp theo và hủy việc chờ trong app. Provider vẫn có thể tiếp tục xử lý yêu cầu đã nhận.

## Chạy mock trên cổng 8001

~~~powershell
.\.venv\Scripts\python.exe -m tests.runtime_smoke
~~~

Lệnh chạy Uvicorn trên 127.0.0.1:8001 với hai MockTransport, dùng cấu hình tổng hợp riêng và bỏ qua dotenv. Nó kiểm tra health, OpenAPI, từ chối thiếu token và một scan đầy đủ. Server do lệnh tạo tự dừng. Nếu cổng đang dùng, lệnh báo lỗi và giữ server hiện tại. Bộ pytest chặn HTTP transport mạng thật kể cả khi môi trường có key.

## Hồi quy CP2.2

CP2.1 ghi nhận ST01 mất số tiền vì parser chỉ khớp tiền tố `Số tiền`. ST04 mất số tiền và ngày vì thiếu nhãn `Tổng thanh toán` và `Ngày`, còn Gemini trả ngày dạng `DD/MM/YYYY`. Các ca trong `tests/test_cp22.py` tái hiện hai lỗi bằng chính endpoint FastAPI với mock tại HTTP transport. Suite cũng kiểm tra các ca ST02/ST03/ST05, xung đột bằng chứng, số tiền nhiều định dạng, ngày nhuận, bảo vệ định danh và hai bố cục BIDV/Co-opBank tổng hợp.

~~~powershell
.\.venv\Scripts\python.exe -m pytest -q tests/test_cp22.py
.\.venv\Scripts\python.exe -m pytest -q
~~~

Retest provider thật qua FastAPI đạt 5/5 ảnh tổng hợp ST01–ST05, với 5 lượt OCR.space và 5 lượt Gemini, cùng model `gemini-3.1-flash-lite`. Cả 10 lượt upstream trả HTTP 200. Không phát sinh timeout hoặc retry. Độ trễ toàn request trên năm ảnh khoảng 1,77–2,86 giây, trung bình 2,19 giây. Kết quả chỉ áp dụng cho mẫu đã chạy. ST06/ST07 vẫn chờ xác minh quyền gửi và điều kiện xử lý dữ liệu.

## Trước khi thử provider thật

`ai-service/.gitignore` bảo vệ `private-fixtures/` và `ocr-outputs/`. Giữ ảnh nghiên cứu, bản che và dữ liệu đo thử trong các thư mục được ignore. Fixture tổng hợp dùng chung nằm dưới `tests/`.

OCR.space nhận ảnh được gửi vào endpoint. Redaction chỉ giảm dữ liệu gửi tiếp tới Gemini và có thể bỏ sót định danh thiếu nhãn, dính chữ hoặc OCR sai. Hệ thống không ghi ảnh vĩnh viễn, lưu OCR/prompt, ghi log payload hay truy cập database. Độ chính xác phân loại và khả năng đọc từng bố cục thực tế chưa được đánh giá bằng fixture tổng hợp.

Sau khi được duyệt riêng, chạy một số ít ảnh tổng hợp với key của môi trường test. Xác nhận model/quota, upload multipart, định dạng trang OCR, schema Gemini, header và giới hạn response, độ trễ và lỗi. Giữ log an toàn, đối chiếu amount/date/category với fixture rồi tắt cờ gọi provider. Trước chứng từ thật, xác minh quyền gửi ảnh gốc, chính sách lưu/xóa dữ liệu, nơi xử lý dữ liệu, giới hạn quota/tải và mức chấp nhận sai số. CP3 cần kết quả smoke test và quyết định phê duyệt riêng.
