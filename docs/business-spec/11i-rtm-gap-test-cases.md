# Ca kiểm thử bổ sung truy vết — 29/12/2026

Các ca mới dành cho biến thể phân trang chưa có liên kết. Không thay thế ca cũ; chưa thực thi, chưa chọn vào baseline lịch sử. API prefix /api/v1; route SAV /saving-goals theo 11-sav-test-cases.md.

| TC ID | Condition | Requirement | Tiền điều kiện | Thao tác | Expected | Execution |
|---|---|---|---|---|---|---|
| TC-IT-BUD-1022 | COND-BUD-122 | FR-BUD-07, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?page=-1 | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1023 | COND-BUD-123 | FR-BUD-07, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?page=1.5 | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1024 | COND-BUD-124 | FR-BUD-07, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?page=abc | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1026 | COND-BUD-126 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=1 | HTTP 200; per_page=1; đúng 1 bản ghi thuộc A; total=60; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1027 | COND-BUD-127 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=50 | HTTP 200; per_page=50; đúng 50 bản ghi thuộc A; total=60; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1029 | COND-BUD-129 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=0 | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1030 | COND-BUD-130 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=-1 | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1032 | COND-BUD-132 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=1.5 | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1033 | COND-BUD-133 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=abc | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1059 | COND-SAV-159 | FR-SAV-06, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /saving-goals?page=-1 | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1061 | COND-SAV-161 | FR-SAV-06, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /saving-goals?page=abc | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1064 | COND-SAV-164 | FR-SAV-06, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /saving-goals?per_page=50 | HTTP 200; per_page=50; đúng 50 bản ghi thuộc A; total=60; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1067 | COND-SAV-167 | FR-SAV-06, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /saving-goals?per_page=-1 | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1070 | COND-SAV-170 | FR-SAV-06, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /saving-goals?per_page=abc | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |

| TC-IT-BUD-1123 | COND-BUD-023 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | A có budget ACTIVE 10–20/12/2026 | POST /budgets kỳ 05–25/12 | 409; không thêm budget; DB giữ nguyên | NOT RUN — chưa có script |
| TC-IT-BUD-1125 | COND-BUD-025 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | A có budget ACTIVE 10–20/12/2026 | POST /budgets kỳ 15–25/12 | 409; không thêm budget; DB giữ nguyên | NOT RUN — chưa có script |
| TC-IT-BUD-1196 | COND-BUD-096 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | Clock 30/12/2026; kỳ 30/12–02/01/2027; limit 400; không chi/goal | GET /budgets/{id}/summary | 4 ngày; daily 100 | NOT RUN — chưa có script |
| TC-IT-BUD-1203 | COND-BUD-103 | FR-BUD-14, BR-BUD-13 | limit 1000; goal phân bổ đúng 1000; chi 0 | GET /budgets/{id}/summary | effective=0; không cảnh báo GOAL_ALLOCATION_EXCEEDS_BUDGET | NOT RUN — chưa có script |
| TC-IT-SAV-1124 | COND-SAV-024 | FR-SAV-01, DC-SAV-05 | Payload tạo goal hợp lệ; snapshot DB | Thay description bằng ["x"] rồi POST /saving-goals | 422; lỗi description; không thêm goal | NOT RUN — chưa có script |
| TC-IT-SAV-1152 | COND-SAV-052 | FR-SAV-02, FR-SAV-03, DC-SAV-09 | Goal active; nguồn đủ tiền; payload góp hợp lệ | Thay note bằng ["x"] rồi gửi contribution | 422; lỗi note; ledger, goal, số dư không đổi | NOT RUN — chưa có script |
| TC-IT-SAV-1255 | COND-SAV-155 | FR-SAV-14, DC-SAV-18 | Goal đủ tiền; payload completion hợp lệ | Thay note của khoản chi bằng ["x"] rồi gửi completion | 422; không TXN/release; goal và số dư không đổi | NOT RUN — chưa có script |
| TC-IT-RPT-1135 | COND-RPT-035 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | Kỳ 07–13/12/2026; không giao dịch; clock trong kỳ; Asia/Ho_Chi_Minh | GET /reports/cash-flow với kỳ trên; group_by=day | 200; 7 điểm ngày liên tiếp đúng ranh giới; tất cả 0; DB không đổi | NOT RUN — chưa có script |
| TC-IT-RPT-1136 | COND-RPT-036 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | Kỳ 01–28/02/2026; không giao dịch; clock trong kỳ; Asia/Ho_Chi_Minh | GET /reports/cash-flow với kỳ trên; group_by=day | 200; 28 điểm ngày liên tiếp đúng ranh giới; tất cả 0; DB không đổi | NOT RUN — chưa có script |
| TC-IT-RPT-1138 | COND-RPT-038 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | Kỳ 01–30/04/2026; không giao dịch; clock trong kỳ; Asia/Ho_Chi_Minh | GET /reports/cash-flow với kỳ trên; group_by=day | 200; 30 điểm ngày liên tiếp đúng ranh giới; tất cả 0; DB không đổi | NOT RUN — chưa có script |
| TC-IT-RPT-1139 | COND-RPT-039 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | Kỳ 01–31/01/2026; không giao dịch; clock trong kỳ; Asia/Ho_Chi_Minh | GET /reports/cash-flow với kỳ trên; group_by=day | 200; 31 điểm ngày liên tiếp đúng ranh giới; tất cả 0; DB không đổi | NOT RUN — chưa có script |

## TXN — ảnh và AI

Mỗi ca độc lập, tài khoản A, không lưu giao dịch trong bước phân tích. Fixture OCR/mock dùng cho kiểm tra quy tắc xác định; không thay thế đánh giá chất lượng AI thật. Ca chọn ảnh thực hiện qua tích hợp FE; các ca OCR/Gemini kiểm tra tích hợp pipeline. Chưa xác minh tên trường response và khả năng inject mock trên baseline.

| TC ID | Condition | Requirement | Tiền điều kiện | Thao tác | Expected | Execution |
|---|---|---|---|---|---|---|
| TC-IT-TXN-1307 | COND-TXN-107 | FR-TXN-06, DC-TXN-11 | JPEG hợp lệ dưới giới hạn | Chọn ảnh từ thư viện | Ảnh được chấp nhận để phân tích | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1308 | COND-TXN-108 | FR-TXN-06, DC-TXN-11 | PNG hợp lệ dưới giới hạn | Chọn ảnh từ thư viện | Ảnh được chấp nhận để phân tích | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1311 | COND-TXN-111 | FR-TXN-06, DC-TXN-12 | Ảnh sau xử lý đúng 999999 byte, pixel hợp lệ | Gửi phân tích | Không từ chối vì kích thước | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1312 | COND-TXN-112 | FR-TXN-06, DC-TXN-12 | Ảnh sau xử lý đúng 1000000 byte, pixel hợp lệ | Gửi phân tích | Không từ chối vì kích thước | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1314 | COND-TXN-114 | FR-TXN-06, DC-TXN-13 | Ảnh 4000×3000 pixel, byte hợp lệ | Gửi phân tích | Không từ chối vì số pixel | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1323 | COND-TXN-123 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, NFR-USA-04 | Snapshot giao dịch, số dư; giả lập AI lỗi | Gửi phân tích | Không tạo/sửa giao dịch; số dư giữ nguyên | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1366 | COND-TXN-166 | FR-TXN-07, BR-TXN-26 | OCR: chuyển 100000; phí 2000; số dư 900000; giảm giá 5000 | Phân tích OCR fixture | Số tiền giao dịch 100000 | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1367 | COND-TXN-167 | FR-TXN-07, BR-TXN-26 | OCR có hai số tiền giao dịch mâu thuẫn, không có căn cứ ưu tiên | Phân tích | Không tự chọn số tiền | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1368 | COND-TXN-168 | FR-TXN-07, BR-TXN-26 | OCR chỉ có tên người nhận, không có số tiền | Phân tích | Không điền số tiền | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1369 | COND-TXN-169 | FR-TXN-07, BR-TXN-27 | OCR chuyển 10 USD, không có giá trị VND | Phân tích | Không tự quy đổi thành VND | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1370 | COND-TXN-170 | FR-TXN-07, BR-TXN-28 | OCR ngày 31/02/2026 | Phân tích | Không tự sửa thành ngày khác | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1371 | COND-TXN-171 | FR-TXN-07, BR-TXN-28 | OCR chỉ ngày 15/12/2026 | Phân tích | Không tự tạo giờ | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1373 | COND-TXN-173 | FR-TXN-07, BR-TXN-29 | OCR không xác định chiều tiền | Phân tích | Hướng UNKNOWN | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1375 | COND-TXN-175 | FR-TXN-08, BR-TXN-31 | Hai danh mục cùng tên nhưng key/ID khác nhau; fixture xác định rõ danh mục đích | Phân tích | Key và ID đúng danh mục đích, không chọn theo tên đơn thuần | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1376 | COND-TXN-176 | FR-TXN-08, BR-TXN-31 | Giao dịch chi; chỉ có danh mục thu phù hợp tên | Phân tích | Không đề xuất danh mục thu | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1377 | COND-TXN-177 | FR-TXN-08, BR-TXN-31 | Danh mục con ACTIVE có cha INACTIVE | Phân tích | Không đề xuất danh mục con | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1378 | COND-TXN-178 | FR-TXN-08, BR-TXN-31 | Danh mục hợp lệ lúc bắt đầu; xóa hoặc vô hiệu trước khi AI trả kết quả | Hoàn tất phân tích | Kiểm tra lại; không trả ID đã mất hiệu lực | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1379 | COND-TXN-179 | FR-TXN-08, BR-TXN-32 | Danh sách danh mục rỗng; OCR có số tiền rõ 100000 | Phân tích | Trả số tiền 100000; không bịa danh mục | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1380 | COND-TXN-180 | FR-TXN-08, BR-TXN-30 | Danh mục Ăn uống; OCR mua bữa trưa không chứa tên danh mục | Phân tích | Đề xuất đúng ID Ăn uống | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1384 | COND-TXN-184 | FR-TXN-07, BR-TXN-32, NFR-REL-11 | Mock OCR thất bại; spy Gemini | Phân tích | Gemini được gọi 0 lần | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1385 | COND-TXN-185 | FR-TXN-07, BR-TXN-32, NFR-REL-11 | OCR có số tiền rõ 100000; Gemini lỗi tạm thời | Phân tích | Trả trường đáng tin cậy 100000; không bịa trường khác | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |
| TC-IT-TXN-1386 | COND-TXN-186 | FR-TXN-07, BR-TXN-32, NFR-REL-11 | Mock Gemini trả cấu trúc không hợp lệ | Phân tích | Từ chối phản hồi sai cấu trúc; không dùng dữ liệu sai | NOT RUN — chưa có script; cần fixture/mock theo baseline AI |

## PER — bổ sung thiết kế đo hiệu năng

Không dùng thời gian API thay cho thời gian UI. Đo lặp tối thiểu 100 mẫu hợp lệ mỗi kịch bản p95; ghi riêng lỗi, timeout, warm-up và cấu hình; không loại lỗi để làm đẹp kết quả. Số mẫu là đề xuất thiết kế mới, không phải số liệu lịch sử. Cấu hình tải và danh sách luồng thông thường cần xác nhận trước thực thi.

| TC ID | Condition | Requirement | Tiền điều kiện | Thao tác | Expected | Execution |
|---|---|---|---|---|---|---|
| TC-ST-PER-1401 | COND-PER-001 | NFR-PER-01 | APK baseline; thiết bị và mạng ghi nhận; tài khoản có dữ liệu; đồng hồ đo monotonic | Đo từ thao tác người dùng đến UI ổn định cho từng luồng thông thường; báo p95 riêng từng luồng | p95 thao tác thông thường không quá 3 giây; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
| TC-ST-PER-1403 | COND-PER-003 | NFR-PER-03 | APK baseline; thiết bị và mạng ghi nhận; tài khoản có dữ liệu; đồng hồ đo monotonic | Đo từ xác thực thành công đến tổng quan đầy đủ | p95 từ xác thực thành công đến tổng quan đầy đủ không quá 2 giây; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
| TC-ST-PER-1404 | COND-PER-004 | NFR-PER-04 | APK baseline; thiết bị và mạng ghi nhận; tài khoản có dữ liệu; đồng hồ đo monotonic | Ghi giao dịch thành công; đo từ xác nhận thành công đến số dư mới hiển thị | Số dư cập nhật trong 3 giây sau giao dịch thành công; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
| TC-ST-PER-1407 | COND-PER-007 | NFR-PER-01 | APK baseline; thiết bị và mạng ghi nhận; tài khoản có dữ liệu; đồng hồ đo monotonic | Mở danh sách giao dịch; đo đến khi dữ liệu hiển thị đầy đủ | p95 tải danh sách giao dịch không quá 3 giây; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
| TC-ST-PER-1408 | COND-PER-008 | NFR-PER-01 | APK baseline; thiết bị và mạng ghi nhận; tài khoản có dữ liệu; đồng hồ đo monotonic | Gửi giao dịch hợp lệ; đo đến xác nhận thành công | p95 ghi nhận giao dịch không quá 3 giây; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
| TC-ST-PER-1409 | COND-PER-009 | NFR-PER-01 | APK baseline; thiết bị và mạng ghi nhận; tài khoản có dữ liệu; đồng hồ đo monotonic | Mở báo cáo thu chi; đo đến khi dữ liệu đầy đủ | p95 tải báo cáo thu chi không quá 3 giây; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
| TC-IT-PER-1413 | COND-PER-013 | NFR-PER-02 | Backend và DB cô lập; fixture nghiệp vụ có dữ liệu; token hợp lệ | Gọi API tổng hợp ngân sách | p95 API tổng hợp ngân sách không quá 2.000 ms; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
| TC-IT-PER-1414 | COND-PER-014 | NFR-PER-02 | Backend và DB cô lập; fixture nghiệp vụ có dữ liệu; token hợp lệ | Gọi API dự báo định kỳ | p95 API dự báo định kỳ không quá 2.000 ms; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
| TC-IT-PER-1415 | COND-PER-015 | NFR-PER-02 | Backend và DB cô lập; fixture nghiệp vụ có dữ liệu; token hợp lệ | Gọi API tổng hợp mục tiêu tiết kiệm | p95 API tổng hợp mục tiêu tiết kiệm không quá 2.000 ms; response/UI đúng nghiệp vụ; ghi lỗi và số mẫu | NOT RUN — chưa có script; cấu hình tải cần chốt theo baseline |
