# Quét ảnh giao dịch qua Laravel — CP3

## Trạng thái tổng thể — 14/12/2026

Backend AI Transaction Scan Giai đoạn B đã được nghiệm thu chính thức:
**PASS WITH ACCEPTED SEMANTIC VARIANCE**. Runtime đang deploy trên Laravel và Python:
`bd33c4b6ea085eb8fd4a87829e2187b8a7b2a893` (SHA do người vận hành xác nhận trên Render).
Offline đạt 201 test Python, 70 test Laravel / 687 assertions; local smoke và production smoke đều đạt
cả hai ảnh. Production khớp local về amount, category, date, note; mapping danh mục đạt,
`requires_confirmation=true`, `missing_fields=[]`, `warnings=[]`.

Xem [tổng kết Giai đoạn B](transaction-scan-phase-b.md) và
[báo cáo nghiệm thu production](transaction-scan-phase-b-production-report.md).
Checkpoint duy nhất còn lại: kiểm thử autofill Flutter qua production API khi có máy frontend.
Commit chốt tài liệu không thay đổi runtime và không yêu cầu deploy lại.

## Luồng xử lý

Flutter gửi ảnh tới Laravel bằng token Sanctum. Laravel kiểm tra upload, xây ngữ cảnh danh mục cho người đã xác thực, rồi gọi Python FastAPI tại `POST /internal/v1/transactions/scan`. Python trả đề xuất trích xuất. Laravel kiểm tra response, đối chiếu danh mục với quyền hiện tại và trả bản nháp. Tạo giao dịch vẫn là thao tác riêng qua `POST /api/v1/transactions`. Người dùng phải xác nhận và tự chọn tài khoản, ngày giờ hoặc danh mục còn thiếu. Luồng scan chỉ đọc danh mục, không tạo giao dịch, không ghi số dư và không lưu lịch sử.

## Cấu hình máy chủ

Đặt các biến trong `backend/.env` của môi trường đã được duyệt. Giữ mặc định tắt cho tới khi sẵn sàng kiểm thử hoặc triển khai.

| Biến | Giá trị mặc định | Ý nghĩa |
|---|---|---|
| `AI_SERVICE_ENABLED` | `false` | Bật route nghiệp vụ scan |
| `AI_SERVICE_URL` | `http://127.0.0.1:8001` | Origin FastAPI, không có path, query, fragment hay thông tin đăng nhập |
| `AI_SERVICE_TOKEN` | rỗng | Secret nội bộ, đặt cùng giá trị trong Laravel và FastAPI |
| `AI_SERVICE_CONNECT_TIMEOUT` | `5` | Giây chờ kết nối |
| `AI_SERVICE_TIMEOUT` | `85` | Giây tối đa Laravel chờ upstream, cấu hình giới hạn 120 giây |
| `AI_SCAN_RATE_PER_MINUTE` | `5` | Số lượt mỗi người dùng trong cửa sổ 60 giây |
| `AI_SCAN_RATE_STORE` | `file` | Cache riêng cho scan, hỗ trợ file, Redis hoặc Memcached |

Laravel đọc `config/services.php` và tương thích config cache. Làm mới config cache theo quy trình môi trường khi đổi biến. HTTP chỉ được chấp nhận cho loopback ở local/testing. Production dùng HTTPS đã xác minh chứng chỉ, giới hạn truy cập mạng vào FastAPI và giữ token trong secret store. Client không theo redirect, dùng tên multipart cố định và không gửi Sanctum token hoặc header đầu vào sang Python. Laravel không retry. Timeout cấu hình Python tiếp tục là 75 giây cho toàn scan theo CP2.2. Có thể bắt đầu thử timeout Flutter khoảng 95 giây và đo lại trong CP4/CP6.

Quota dùng ID từ phiên xác thực. Lượt tới controller sau khi feature và cấu hình hợp lệ tính vào quota, kể cả upload bị từ chối. Laravel trả `Retry-After` khi hết quota hoặc đang khóa bộ đếm. Cache file phù hợp một instance hoặc một cache được chia sẻ thực sự. Khi chạy nhiều instance, dùng Redis hoặc Memcached chung cho bộ đếm và khóa. Scan từ chối cache driver database.

## Contract cho Flutter

`POST /api/v1/transactions/scan` nhận `multipart/form-data` với đúng trường file `image`. Không có query params hay trường text. Multipart do HTTP client dựng để có boundary đúng. JPEG/PNG, tối đa **1.000.000 byte** và **12.000.000 pixel**. Laravel kiểm tra theo byte, MIME phát hiện từ nội dung và chiều ảnh trong header. Python giải mã đầy đủ và kiểm tra một khung hình. Đặt giới hạn ingress/PHP đủ cho ảnh hợp lệ và multipart overhead. Giá trị PHP CLI xác minh ở máy dev là 40M cho cả `upload_max_filesize` và `post_max_size`; kiểm tra lại SAPI thực tế khi triển khai. Trường bị PHP parser chuẩn hóa chỉ có thể được kiểm tra sau khi PHP hoàn tất parsing.

Ví dụ request dùng ảnh tổng hợp và token Sanctum của môi trường thử nghiệm được phê duyệt.

~~~sh
curl -X POST http://127.0.0.1:8000/api/v1/transactions/scan \
  -H 'Authorization: Bearer <sanctum-token>' \
  -H 'Accept: application/json' \
  -F 'image=@synthetic.png'
~~~

Ví dụ response nếu danh mục có khóa hợp lệ trong ngữ cảnh đã gửi.

~~~json
{
  "success": true,
  "data": {
    "request_id": "2d427afc-1371-4a32-83a1-2ee1d9e073d1",
    "extracted": {
      "amount": "174540.00",
      "currency": "VND",
      "transaction_date": "2026-10-04T10:12:58Z",
      "observed_date": "2026-10-04",
      "note": "Thanh toán bữa trưa"
    },
    "classification": {
      "transaction_type": "EXPENSE",
      "category_id": 11,
      "category_name": "Ăn uống"
    },
    "missing_fields": [],
    "warnings": [],
    "requires_confirmation": true
  },
  "message": "Transaction draft extracted."
}
~~~

Amount là decimal string dương trong phạm vi `numeric(15,2)`. Tiền ngoài VND hoặc chưa rõ chỉ giữ currency nếu có, amount là null. Timestamp UTC giữ nguyên offset UTC. Date-only có `observed_date` và timestamp null. `UNKNOWN` yêu cầu người dùng chọn loại, và đề xuất `TRANSFER` từ upstream cũng được hạ về `UNKNOWN`. Các trường bị thiếu hoặc loại bỏ được tính lại từ bản nháp công khai. `category_key` nội bộ tương ứng với `category_id` trong `missing_fields`. `observed_date` là thông tin bổ trợ. Flutter luôn hiển thị bước xác nhận kể cả khi `missing_fields` rỗng. Tài khoản do người dùng chọn qua luồng hiện hành.

## Ngữ cảnh danh mục

Laravel đọc từ quan hệ `User::categories()`. Default categories được backend cấp riêng cho từng user, nên đi qua quy tắc sở hữu và trạng thái như danh mục tùy chỉnh. Chỉ gửi `INCOME` hoặc `EXPENSE` của user có chuỗi cha hoạt động. Chuỗi cha thiếu, không cùng user, không hoạt động hoặc có vòng lặp làm danh mục không khả dụng. Các nhãn trùng được phân biệt bằng `parent_path`. Timezone lấy từ `finmate.business_timezone` (hiện là `Asia/Ho_Chi_Minh`), fallback UTC nếu không hợp lệ. Locale OCR dùng `vi-VN`.

Danh sách trên 100 mục, JSON trên 32.768 byte, đường dẫn sâu quá 8 cấp, hoặc nhãn vượt contract/có mẫu định danh rõ sẽ gửi danh sách rỗng. Laravel thêm `CATEGORY_CONTEXT_LIMITED` để Flutter yêu cầu chọn danh mục. Khóa ngẫu nhiên chỉ tồn tại trong một scan. Sau khi có đề xuất, Laravel tra khóa và đọc lại loại, quyền sở hữu và trạng thái chuỗi cha trước khi xuất ID. Thay đổi quyền hoặc category key không hợp lệ trả category null cùng cảnh báo, giữ phần trích xuất còn lại.

## Lỗi và dữ liệu gửi upstream

Lỗi trả `success=false`, `message` và với lỗi phát sinh trong scan controller có thêm `code`, `request_id`, tùy trường hợp có `errors.image`. HTTP 200 có warnings vẫn là bản nháp. Một số lỗi từ ingress hoặc middleware, ví dụ body vượt giới hạn PHP hoặc thiếu token Sanctum, dùng envelope lỗi chung.

| HTTP | Mã hoặc tình huống |
|---|---|
| 401 | Thiếu hoặc sai phiên Sanctum |
| 413 | `IMAGE_TOO_LARGE` hoặc giới hạn body/PHP |
| 415 | `UNSUPPORTED_MEDIA_TYPE`, `UNSUPPORTED_IMAGE_TYPE` |
| 422 | `VALIDATION_ERROR`, `IMAGE_UNREADABLE`, `OCR_UNREADABLE` |
| 429 | `AI_SCAN_RATE_LIMITED` của user Laravel |
| 502 | `AI_BAD_RESPONSE`, gồm JSON/schema sai, redirect hoặc downstream từ chối contract Laravel tạo |
| 503 | `AI_SCAN_DISABLED`, `AI_NOT_CONFIGURED`, `AI_UPSTREAM_AUTH`, `AI_UNAVAILABLE`, `PROVIDER_RATE_LIMITED`, `AI_SCAN_UNAVAILABLE` |
| 504 | `AI_TIMEOUT` khi transport hoặc upstream xác định timeout |

Python trả 401 nội bộ được ánh xạ sang 503. Body lỗi upstream và exception chi tiết không gửi Flutter. Log gateway chỉ ghi ID, trạng thái, thời lượng và mã lỗi an toàn. PHP dùng file upload tạm và HTTP client đóng stream. Khi provider thực sự được bật, OCR.space nhận ảnh đã upload và Gemini nhận văn bản OCR đã giảm định danh cùng danh mục tối thiểu. Redaction và lọc note/nhãn theo mẫu có thể bỏ sót dữ liệu. Chứng từ thật vẫn cần phê duyệt riêng về quyền gửi và điều kiện xử lý của provider.

## Chạy local và chuẩn bị CP4

Kiểm thử CP3 dùng Laravel framework test và `Http::fake()`. Test suite riêng nạp đường dẫn dotenv rỗng, từ chối config/route cache có sẵn, vô hiệu toàn bộ DB connection và dùng danh mục synthetic hoặc PDO giả lập. Không dùng các trait reset database. Từ `backend/` chạy:

~~~powershell
php vendor/bin/phpunit -c phpunit.ai-scan.xml
~~~

Không dùng lệnh chạy toàn bộ test Laravel hoặc migration để thử AI scan khi chưa xác minh DB cô lập. CP3 không cần khởi động hai server. Khi CP4 được duyệt, chuẩn bị backend thử nghiệm có PostgreSQL cô lập và tài khoản thử đã được duyệt. Chạy Laravel tại `127.0.0.1:8000` bằng `php artisan serve --host=127.0.0.1 --port=8000` từ môi trường đó. Từ `ai-service/`, chạy `.\.venv\Scripts\python.exe -m app.main` với FastAPI ở loopback 8001. Giữ `AI_PROVIDER_CALLS_ENABLED=false` cho đến khi duyệt smoke test thật của CP4. Đặt token đồng nhất, kiểm tra giới hạn upload và log, sau đó chỉ dùng ảnh tổng hợp. Không gửi ảnh nghiên cứu nếu chưa có phê duyệt dữ liệu độc lập.
