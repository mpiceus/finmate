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
Kết quả AI thật: chưa thực thi tại thời điểm lập tài liệu. Kết quả CI offline: cần xác minh riêng. Không ghi tỷ lệ PASS hay số bug khi chưa có bằng chứng.
