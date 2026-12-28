# Kiểm thử AI FinMate V2

## Phạm vi
11 ảnh chuyển khoản đã duyệt nhãn; đánh giá API scan, không phải luồng UI hay tự động tạo giao dịch. Không đánh giá ngân hàng/STK như trường output vì API không cung cấp. User A có danh mục mặc định và 8 danh mục bổ sung; User B là fixture cách ly.

## Chuẩn bị (PowerShell)
- Checkout testing/regression-collect (testing/v2 là nhánh lịch sử). Dùng database PostgreSQL riêng, không dùng dữ liệu production. Kiểm tra APP_ENV=local hoặc testing và cấu hình DB trước khi seed.
- Giải nén ZIP riêng tư vào testing/ai/dataset; giữ nguyên manifest đã commit, đặt 11 ảnh trong images/ và ground-truth.local.json đã duyệt cạnh manifest. Không commit ảnh, nhãn riêng tư, token hoặc kết quả thô.
- Từ testing/ai: `python -m pip install -r requirements.txt`.
- Từ backend: đặt FINMATE_AI_TEST_PASSWORD trong môi trường local (ít nhất 12 ký tự), chạy `php artisan db:seed --class=AiEvaluationSeeder` trên DB kiểm thử đã migrate.
- Khởi động Laravel và AI service V2 theo cấu hình dự án. AI_SERVICE_ENABLED=true, AI_SERVICE_URL trỏ service local, AI_SERVICE_TOKEN khớp giữa hai service. Giữ AI_PROVIDER_CALLS_ENABLED=false khi kiểm tra offline.
- Đăng nhập fixture ai.test.a@example.com qua API auth/login bằng mật khẩu đã seed; đặt access token vào FINMATE_AI_TEST_TOKEN. Không ghi token vào Git.
- Chỉ bật AI_PROVIDER_CALLS_ENABLED=true và cấu hình khóa provider khi đã được phép gửi ảnh thật tới OCR.space và dữ liệu OCR tới Gemini.

## Chạy
Từ testing/ai: ` .\run-ai.ps1 -ApproveProviderUpload` (bỏ khoảng trắng đầu lệnh nếu sao chép).
Runner kiểm tra nhãn, SHA-256, định dạng, kích thước, tài khoản và danh mục trước khi scan. Gửi tuần tự, không retry tự động. Nếu dừng sớm, không chạy lại toàn bộ khi chưa kiểm tra kết quả và chi phí.
Runner tự động xuất báo cáo sau khi kết thúc vòng scan, kể cả dừng sớm có kiểm soát. Chấm lại offline: `.\run-ai.ps1 -EvaluateOnly .\results\<run-id>`.

## Bằng chứng
results/<run-id>/ chứa ground-truth.json, category-snapshot.json, run.json, phản hồi thô theo mã ảnh, report.csv, report.json và junit.xml sau bước chấm.
Số tiền so sánh Decimal, timestamp so sánh cùng thời điểm UTC, danh mục so sánh cặp ID/tên trong tập được chấp nhận. Ghi chú, missing_fields và warnings cần duyệt thủ công; không tính REVIEW_REQUIRED, BLOCKED, NOT_RUN là PASS. Báo cáo cả số lượng đã đánh giá và tỷ lệ đúng từng trường. Đối chiếu defect hiện có và RTM trước khi ghi nhận lỗi mới.
Không đưa bằng chứng chứa dữ liệu thật lên repo công khai.

## Trạng thái
Hướng dẫn chưa được xác nhận end-to-end trên DB local. Chưa có kết quả AI thật. Không coi việc commit script là bằng chứng thực thi.

## Duyệt thủ công
Tạo manual-review.json trong thư mục run, ví dụ (dữ liệu minh họa):
```json
{"AI-IMG-001":{"note":{"status":"PASS","actual":"Thanh toán dịch vụ","reason":"Khớp nội dung chứng từ, không suy diễn"}}}
```
Áp dụng tương tự cho missing_fields và warnings; actual phải khớp chính xác giá trị phản hồi đã lưu. Chạy lại -EvaluateOnly để cập nhật báo cáo. Không gọi lại provider.

## Kiểm thử công cụ offline
Từ testing/ai chạy `python -m unittest test_evaluator -v`. Đây là kiểm thử dữ liệu giả lập, không phải kết quả AI thật.


## Tài khoản fixture local và kết quả seed

Chỉ dùng cho database kiểm thử riêng `finmate_ai_v2`, không dùng cho production hoặc tài khoản thật.

| Fixture | Email | Danh mục | Nguồn tiền |
|---|---|---:|---:|
| A | ai.test.a@example.com | 65 | 3 |
| B | ai.test.b@example.com | 59 | 1 |

Mật khẩu mẫu chung của fixture: `FinMateAI@Test2026`.

```powershell
$env:FINMATE_AI_TEST_PASSWORD = 'FinMateAI@Test2026'
php artisan db:seed --class=AiEvaluationSeeder
```

Kết quả local do người kiểm thử cung cấp ngày 27/12/2026: 8 migration Ran, 2 users, 124 categories, 4 accounts; 65 và 59 danh mục khả dụng tương ứng. Đây là bằng chứng chuẩn bị dữ liệu, không phải kết quả AI thật. Không commit mật khẩu PostgreSQL, API key, token nội bộ, Sanctum token hoặc `.env`.
