# Thiết kế và phương pháp kiểm thử AI V2

## 1. Phạm vi và mục tiêu
Đối tượng là chức năng quét ảnh giao dịch của FinMate V2, API POST /api/v1/transactions/scan. Kiểm thử đầu cuối qua API Laravel, dịch vụ AI Python, OCR.space và Gemini khi bật provider thật. Không đánh đồng với kiểm thử UI hoặc việc lưu giao dịch; kết quả scan là bản nháp cần xác nhận. Các nhóm chức năng V1 được báo cáo riêng.

## 2. Môi trường
| Thành phần | Cấu hình dự kiến |
|---|---|
| Mã nguồn | mpiceus/finmate, testing/v2 |
| Tài liệu | docs/business-spec |
| Máy thực thi | Windows, PowerShell, môi trường local |
| Backend | Laravel, API loopback, xác thực Sanctum |
| Database | PostgreSQL riêng cho kiểm thử, seed AiEvaluationSeeder |
| AI service | Python, OCR.space và Gemini, token nội bộ khớp Laravel |
| Công cụ thực thi | Python requests, Pillow, run-ai.ps1 |
| Kiểm thử công cụ | GitHub Actions Ubuntu, Python 3.12, unittest, không gọi provider |
| Bằng chứng | JSON phản hồi thô, CSV, JSON tổng hợp, JUnit XML |
Phiên bản runtime thực tế, commit thực thi, thời gian và cấu hình model/provider cần ghi nhận tại lần chạy; không suy diễn từ cấu hình dự kiến.

## 3. Thiết kế dữ liệu
11 ảnh JPEG chuyển khoản/thanh toán thực tế đã chọn, gồm 8 ảnh BIDV và 3 ảnh Co-opBank; loại một ảnh trùng về nội dung. Mã AI-IMG-001 đến AI-IMG-011 gắn cố định với tên file và SHA-256 trong image-manifest.json. Giữ ảnh gốc, không resize/nén lại. Kiểm tra giới hạn 1 MB, 12 megapixel, một frame và tính toàn vẹn trước khi gửi.
Ảnh gốc và ground-truth.local.json lưu riêng tư, không commit. Ground Truth được xác lập trước khi xem kết quả AI. Ngày giờ nguồn GMT+7 chuyển UTC; ảnh chỉ có phút quy ước giây 00. Các nhãn loại giao dịch EXPENSE đã được người thiết kế duyệt theo góc nhìn người chuyển tiền.
| Nhóm dữ liệu | Mục đích |
|---|---|
| Thanh toán thể thao/gym | Kiểm tra nhận diện dịch vụ và danh mục cha/con |
| Siêu thị, trái cây | Kiểm tra các danh mục gần nghĩa |
| Ăn uống, cà phê, nhà hàng | Kiểm tra lựa chọn danh mục cụ thể hoặc cha phù hợp |
| Đơn vị chưa rõ ngành nghề | Kiểm tra không suy đoán danh mục; kỳ vọng null |
| Chuyển tiền cọc có ngữ nghĩa mơ hồ | Chấp nhận tập danh mục đã duyệt hoặc null |
User A: danh mục mặc định và 8 danh mục bổ sung, nhiều danh mục không liên quan làm nhiễu; nguồn tiền BIDV, Co-opBank, tiền mặt với số tài khoản giả. User B: danh mục mặc định và 2 danh mục bổ sung, dùng để kiểm tra cách ly. Lần chạy 11 ảnh sử dụng User A; chưa chứng minh cách ly đầu cuối bằng User B. Không đánh giá số tài khoản/ngân hàng như output có cấu trúc vì API không cung cấp.

## 4. Phương pháp
Kiểm thử hộp đen dựa trên dữ liệu có nhãn, kết hợp kiểm tra hợp đồng API và đánh giá ngữ nghĩa. Trước scan xác minh ảnh, nhãn đã duyệt, token User A, cây danh mục và ánh xạ cặp ID/tên; lưu snapshot. Gửi từng ảnh tuần tự, cách thời điểm bắt đầu tối thiểu 13 giây, không retry tự động; dừng khi lỗi xác thực, giới hạn tần suất hoặc lỗi provider nghiêm trọng. Chỉ gửi ảnh thật khi có quyền chia sẻ với provider. Không tự động lưu giao dịch.
Kiểm thử offline runner/evaluator sử dụng dữ liệu giả lập để xác minh công cụ, không tính vào độ chính xác AI.

## 5. Tiêu chí đánh giá
| Trường | Oracle |
|---|---|
| amount | Decimal bằng số tiền kỳ vọng |
| currency | VND |
| transaction_date | Cùng thời điểm có múi giờ |
| observed_date | Ngày địa phương đúng |
| transaction_type | EXPENSE theo nhãn duyệt |
| category | Cặp ID/tên thuộc tập kỳ vọng của User A; null chỉ khi được phép |
| note | Đúng ngữ nghĩa chứng từ, không bịa thông tin |
| requires_confirmation | true |
| missing_fields, warnings | Duyệt thủ công dựa trên dữ liệu và hợp đồng API |
Tỷ lệ đúng từng trường = PASS/(PASS+FAIL), báo cáo kèm mẫu số và số REVIEW_REQUIRED/BLOCKED/NOT_RUN; không tính các trạng thái chưa đánh giá là PASS. Không suy rộng kết quả 11 ảnh thành độ chính xác toàn bộ hệ thống. Ghi chú và cảnh báo cần lý do đánh giá và giá trị thực tế trong manual-review.json.

## 6. Quy trình và bằng chứng
Chuẩn bị DB riêng, seed, giải nén ảnh, đặt Ground Truth đã duyệt, chạy preflight, gọi API khi được phép, lưu raw response, tự động chấm, duyệt thủ công và xuất lại báo cáo offline. Đối chiếu lỗi với đặc tả, mã nguồn, defect hiện có và RTM trước khi ghi nhận lỗi mới. Hướng dẫn thao tác chi tiết: testing/ai/README.md trên testing/v2.
Kết quả AI thật: chưa thực thi tại thời điểm lập tài liệu. Kết quả CI offline: PASS, [run 51952603057](https://github.com/mpiceus/finmate/actions/runs/51952603057). Không ghi tỷ lệ PASS hay số bug khi chưa có bằng chứng.


## 7. Giải thích quy trình dành cho người mới

### Chức năng làm gì?
Thay vì nhập tay giao dịch, người dùng gửi ảnh chuyển khoản. OCR.space đọc chữ trên ảnh; Gemini phân tích chữ và danh mục của người dùng; Laravel trả bản nháp gồm số tiền, ngày, loại, nội dung, danh mục. Người dùng vẫn phải xác nhận. Nhóm gửi ảnh trực tiếp tới API (điểm tiếp nhận yêu cầu của máy chủ), không thao tác màn hình; đây là kiểm thử tích hợp xử lý AI, không kiểm thử giao diện hay lưu giao dịch.

### Làm sao biết AI đúng?
Đọc từng ảnh trước khi chạy và ghi đáp án chuẩn (Ground Truth). Ví dụ minh họa: ảnh thanh toán cà phê 50.000 đồng ngày 20/12/2026. Số tiền và ngày phải đúng; loại là khoản chi; danh mục có thể là Cà phê/đồ uống hoặc Ăn uống nếu đã duyệt cả hai. Ghi chú không cần trùng từng chữ nhưng phải đúng ý, không bịa thông tin. Nếu không đủ căn cứ phân loại, không ép AI đoán. Khóa đáp án trước khi chạy để tránh sửa đáp án theo kết quả. Mỗi ảnh có một TC trong [bảng ca kiểm thử](11-aiq-test-cases.md).

### Vì sao tạo tài khoản kiểm thử?
AI chọn danh mục từ danh sách của người đăng nhập. Tạo A có nhiều danh mục phù hợp và không phù hợp (ăn uống, giáo dục, đi lại, thể thao...) để AI phải thực sự lựa chọn. Nếu chỉ có một danh mục cà phê thì chọn đúng không có nhiều ý nghĩa. B có danh mục riêng để chuẩn bị kiểm thử phân quyền; bộ 11 ảnh chỉ chạy bằng A nên chưa chứng minh đầy đủ cách ly. Nguồn tiền giả phục vụ tái lập môi trường, không phải trường đầu ra của API.

### Hai giai đoạn khác nhau
| Giai đoạn | Cách làm | Ý nghĩa |
|---|---|---|
| Kiểm tra công cụ offline | Dùng phản hồi giả lập đúng/sai, chạy unittest trên GitHub Actions | Kiểm tra bộ gửi và chấm điểm, không gọi AI thật |
| Kiểm thử AI thật | Gửi 11 ảnh qua Laravel, Python, OCR.space, Gemini | Đo độ chính xác sản phẩm trên bộ ảnh |
Ví dụ đáp án 50.000 đồng nhưng phản hồi giả 60.000 đồng thì công cụ phải chấm FAIL. Nếu chấm PASS thì lỗi công cụ, không phải lỗi AI. CI offline đã PASS, AI thật chưa chạy.

### Các bước thực hiện
| Bước | Thao tác | Mục đích |
|---|---|---|
| 1 | Chọn testing/v2, tạo DB riêng, migration và seed | Không ảnh hưởng dữ liệu thật |
| 2 | Chuẩn bị 11 ảnh và đáp án đã duyệt | Có căn cứ đánh giá độc lập |
| 3 | Chạy kiểm thử công cụ offline | Tránh mất phí vì lỗi công cụ |
| 4 | Khởi động backend và AI service, đăng nhập A | Xác định đúng môi trường và người dùng |
| 5 | Kiểm tra quyền gửi provider, file, mã băm, nhãn, token và danh mục | Dừng trước scan nếu điều kiện sai; lưu cây danh mục |
| 6 | Gửi mỗi ảnh một request, cách nhau tối thiểu 13 giây giữa thời điểm bắt đầu | Hạn chế lỗi tần suất và chi phí; không tự retry |
| 7 | OCR đọc chữ, Gemini phân tích, Laravel trả bản nháp | Lưu phản hồi gốc theo mã ảnh |
| 8 | Evaluator so sánh đáp án với phản hồi | Chấm từng trường tự động |
| 9 | Người kiểm thử đọc ghi chú, cảnh báo, trường thiếu | Chấm đúng ngữ nghĩa, ghi lý do |
| 10 | EvaluateOnly tổng hợp lại CSV, JSON, XML | Không gọi AI lần nữa |
| 11 | Điều tra ca sai, đối chiếu đặc tả, defect và RTM | Phân biệt lỗi sản phẩm, môi trường, công cụ, nghi vấn |

### Ví dụ chấm điểm (giả lập, không phải kết quả thật)
| Trường | Đáp án | Phản hồi | Đánh giá |
|---|---|---|---|
| Số tiền | 50.000 | 50.000 | PASS |
| Ngày | 20/12/2026 | 21/12/2026 | FAIL |
| Loại | Chi | Chi | PASS |
| Danh mục | Cà phê/đồ uống hoặc Ăn uống | Ăn uống, ID hợp lệ của A | PASS |
| Ghi chú | Thanh toán cà phê | Thanh toán đồ uống | Cần duyệt |
Một ảnh có thể đúng tiền nhưng sai ngày. Báo cáo riêng từng trường. PASS là đúng; FAIL là sai; REVIEW_REQUIRED là cần duyệt; BLOCKED là bị cản trở; NOT RUN là chưa chạy.

### Khi nào đạt yêu cầu?
NFR-AIQ-01: tiền >=95%, ngày >=90%, loại >=90%, nội dung >=85%; với 11 ảnh chấm đủ cần lần lượt 11,10,10,10 ảnh đúng. NFR-AIQ-02: danh mục >=85% trên ảnh đủ căn cứ; dự kiến 9 ảnh đủ căn cứ cần 8 đúng, hai ảnh thiếu/mơ hồ báo cáo riêng. Đây là lựa chọn thiết kế trước khi chạy, không phải kết quả. Không kết luận đạt khi chưa chấm đủ; không suy rộng ngoài mẫu.

### Bằng chứng báo cáo
run.json ghi thông tin lần chạy; ground-truth.json lưu đáp án; category-snapshot.json lưu cây danh mục; phản hồi thô để kiểm chứng; report.csv lập bảng; report.json tổng hợp; junit.xml là kết quả máy đọc; manual-review.json ghi lý do chấm thủ công. Chỉ đưa minh chứng đã che dữ liệu nhạy cảm vào báo cáo.


## 8. Kiến trúc hệ thống và cấu trúc gọi kiểm thử

### 8.1. Kiến trúc chức năng AI V2
```mermaid
flowchart TD
 F[Flutter] -->|Ảnh và Sanctum token| L[Laravel]
 L -->|Đọc danh mục| D[(PostgreSQL)]
 D --> L
 L -->|Ảnh, context, token nội bộ| P[Python FastAPI]
 P -->|Ảnh| O[OCR.space]
 O -->|Văn bản OCR| P
 P -->|Văn bản đã giảm định danh và context| G[Gemini]
 G -->|Đề xuất JSON| P
 P -->|Bản nháp| L
 L -->|Kiểm tra lại danh mục| D
 L -->|JSON bản nháp| F
```
Flutter gọi POST /api/v1/transactions/scan bằng multipart image và token Sanctum. Laravel xác thực người dùng, kiểm tra ảnh, giới hạn tần suất, đọc danh mục khả dụng từ PostgreSQL. Laravel gọi POST /internal/v1/transactions/scan của FastAPI bằng token nội bộ riêng, không chuyển token Sanctum. Python điều phối OCR.space đọc ảnh thành chữ; Gemini phân tích chữ đã giảm định danh cùng danh mục, locale và timezone. Laravel kiểm tra cấu trúc kết quả, tra category_key tạm thời, kiểm tra lại quyền sở hữu, loại và trạng thái danh mục trước khi trả ID/tên. Scan chỉ trả bản nháp, không ghi giao dịch hay số dư. Tạo giao dịch là API riêng POST /api/v1/transactions.

### 8.2. Kiến trúc kiểm thử tự động
```mermaid
flowchart TD
 S[run-ai.ps1] --> R[run_ai_evaluation.py]
 I[11 ảnh gốc] --> R
 M[Manifest và đáp án chuẩn] --> R
 R -->|Token A và ảnh| L[Laravel local 8000]
 L --> D[(PostgreSQL kiểm thử)]
 L --> P[FastAPI local 8001]
 P --> O[OCR.space]
 O --> P
 P --> G[Gemini]
 G --> P
 P --> L
 L -->|JSON phản hồi| R
 R --> J[Phản hồi thô và snapshot]
 J --> E[evaluate_ai_results.py]
 M --> E
 H[Đánh giá thủ công] --> E
 E --> X[CSV JSON JUnit XML]
```
Runner thay Flutter ở vai trò HTTP client, gọi đúng API sản phẩm, không gọi Gemini trực tiếp. Đáp án chuẩn chỉ dùng trong công cụ kiểm thử, không gửi sang AI. Runner lấy cây danh mục của A qua API, lưu snapshot để đối chiếu ID/tên. Evaluator đọc file đã lưu, không gọi mạng khi chấm lại. GitHub Actions chạy test_runner và test_evaluator bằng dữ liệu giả, không đi qua đường gọi AI thật.

### 8.3. Các thành phần phối hợp và dữ liệu trao đổi
| Điểm tích hợp | Thành phần gửi → nhận | Dữ liệu | Phạm vi kiểm tra |
|---|---|---|---|
| AIQ-1 | Runner → Laravel | Multipart image, Sanctum token | HTTP status và JSON bản nháp |
| AIQ-2 | Laravel ↔ PostgreSQL | User ID, danh mục, trạng thái, loại, quan hệ cha | ID/tên thuộc A; chưa chứng minh đầy đủ cách ly |
| AIQ-3 | Laravel ↔ FastAPI | Ảnh, MIME, context JSON, request ID, token nội bộ; đề xuất trả về | Hợp đồng đầu ra, chưa cô lập từng dependency |
| AIQ-4 | FastAPI ↔ OCR.space | Ảnh → văn bản OCR | Đánh giá gián tiếp qua trích xuất |
| AIQ-5 | FastAPI ↔ Gemini | OCR đã giảm định danh, locale/timezone, category key/label/type/parent_path → đề xuất | Đánh giá gián tiếp qua trích xuất và phân loại |
| AIQ-6 | Runner → Evaluator | Phản hồi thô, snapshot, đáp án | Chấm từng trường và xuất báo cáo |
Các số AIQ-1..6 chỉ là số thứ tự trong bảng này, chưa phải mã IP chính thức. Không thể quy lỗi riêng OCR hoặc Gemini chỉ từ phản hồi cuối; cần điều tra riêng.

### 8.4. Cấu trúc mã nguồn kiểm thử
```text
finmate/
  backend/database/seeders/AiEvaluationSeeder.php
  ai-service/
  testing/ai/
    run-ai.ps1
    run_ai_evaluation.py
    evaluate_ai_results.py
    test_runner.py
    test_evaluator.py
    dataset/
      images/
      categories.json
      image-manifest.json
      ground-truth.local.json
    results/
```
Seeder tạo tài khoản và danh mục; PowerShell khởi chạy; runner kiểm tra đầu vào, gọi API, lưu phản hồi; evaluator chấm điểm; hai test offline xác minh công cụ. Ảnh, đáp án riêng và results không commit. SHA ảnh gốc và seed local chưa xác minh. Nguồn đối chiếu: backend/docs/api/transaction-scan.md, TransactionScanController.php, ai-service/app/main.py trên testing/v2.
