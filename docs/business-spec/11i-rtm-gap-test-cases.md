> **ARCHIVED PROPOSALS — Không thuộc bộ TC chính thức. Không tính vào RTM, coverage hoặc execution.**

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

## REL và COM — thiết kế bổ sung

Các ca REL sử dụng DB kiểm thử riêng, fixture độc lập; kiểm tra cả response và dữ liệu persisted. Các ca COM dùng hợp đồng API của baseline; trường hợp chưa có giá trị minSdk/targetSdk hoặc quy tắc enum cụ thể phải xác minh trước thực thi. STATIC là kiểm tra tĩnh, không tính vào UT/IT/ST. Các ca U,I hiện mới thiết kế IT, chưa tuyên bố đủ UT.

| TC ID | Condition | Requirement | Tiền điều kiện | Thao tác | Expected | Execution |
|---|---|---|---|---|---|---|
| TC-IT-REL-1505 | COND-REL-005 | FR-TXN-04, FR-BUD-06, FR-SAV-05, FR-RPT-01, NFR-REL-02 | Nguồn 1000; budget 1000; goal active; snapshot các summary | Tạo chi 100 hợp lệ; đọc account, budget, goal, report | Số dư 900; spent tăng 100; report chi tăng 100; khoản góp goal không đổi | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-REL-1506 | COND-REL-006 | FR-TXN-04, FR-BUD-06, FR-SAV-05, FR-RPT-01, NFR-REL-02 | Nguồn ban đầu 1000; chi 100 đã ghi; snapshot summary | Sửa chi 100 thành 150; đọc các summary | Số dư 850; spent và report chi tăng thêm 50; không tạo giao dịch trùng; khoản góp goal không đổi | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-REL-1507 | COND-REL-007 | FR-TXN-04, FR-BUD-06, FR-SAV-05, FR-RPT-01, NFR-REL-02 | Nguồn ban đầu 1000; chi 100 đã ghi | Hủy giao dịch; đọc các summary | Số dư 1000; spent và report chi giảm 100; khoản góp goal không đổi | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-REL-1508 | COND-REL-008 | NFR-REL-08 | Nguồn khả dụng 1000; hai request chi 700; DB thật, hai kết nối độc lập | Đồng bộ thời điểm gửi hai request | Không cùng thành công; nếu một thành công số dư 300; không âm | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-REL-1509 | COND-REL-009 | NFR-REL-08 | Nguồn A 1000, B 0; hai transfer 200 và 300; DB thật | Gửi đồng thời; đối chiếu ledger và số dư | Nếu cả hai thành công A=500 B=500; nếu bị từ chối chỉ tính transfer thành công; tổng 1000 | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-REL-1510 | COND-REL-010 | NFR-REL-08 | Nguồn 1000; goal active; chi 300 và góp 400; DB thật | Gửi đồng thời; đọc account và goal | Nếu cả hai thành công current 700, reserved 400, available 300; ledger đúng; nếu từ chối đối chiếu theo thao tác thành công | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-REL-1517 | COND-REL-017 | NFR-REL-09 | Hai user có lịch đến hạn; fixture committed; fault injection sau khi xử lý user đầu | Chạy scheduler lỗi rồi bỏ fault và chạy lại | Mỗi kỳ đến hạn của mỗi user có đúng một bản ghi; không mất hoặc trùng | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-REL-1518 | COND-REL-018 | NFR-REL-09 | Một lịch đến hạn; hai process scheduler dùng chung DB test | Khởi chạy đồng thời hai process | Đúng một bản ghi cho kỳ; không trùng | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-REL-1519 | COND-REL-019 | NFR-REL-06 | Nguồn 1000.00; 100 thu 0.10 và 100 chi 0.03 | Ghi lần lượt; đối chiếu ledger và summary | Số dư 1007.00 chính xác; tổng thu 10.00, chi 3.00 | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-COM-1508 | COND-COM-008 | NFR-COM-02 | Flutter fixture response hợp lệ theo hợp đồng endpoint | Gọi repository với HTTP stub | Parse đúng trường, kiểu và giá trị; không lỗi | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-COM-1510 | COND-COM-010 | NFR-COM-02 | HTTP stub trả lần lượt 401,403,422,500 | Gọi repository/UI xử lý lỗi | Không coi là thành công; lỗi được chuyển thành trạng thái phù hợp; không crash | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-COM-1511 | COND-COM-011 | NFR-COM-02 | Response hợp lệ trừ trường số tiền đổi thành object | Gọi parser qua repository | Không chấp nhận giá trị sai kiểu; lỗi có kiểm soát | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-STATIC-COM-1512 | COND-COM-012 | NFR-COM-01 | APK baseline và yêu cầu minSdk đã xác định | Đọc manifest APK bằng apkanalyzer | minSdk khớp yêu cầu; ghi giá trị thực tế | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-STATIC-COM-1513 | COND-COM-013 | NFR-COM-01 | APK baseline và yêu cầu targetSdk đã xác định | Đọc manifest APK bằng apkanalyzer | targetSdk khớp yêu cầu; ghi giá trị thực tế | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-COM-1519 | COND-COM-019 | NFR-COM-02 | Fixture response có trường nullable hợp lệ và trường bắt buộc không null | Parse qua model/repository | Giữ null đúng hợp đồng; không crash; từ chối null ở trường bắt buộc | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-COM-1520 | COND-COM-020 | NFR-COM-02 | Fixture từng enum hợp lệ theo hợp đồng và một giá trị ngoài danh mục | Parse qua model/repository | Giá trị hợp lệ ánh xạ đúng; giá trị lạ xử lý theo hợp đồng, không crash | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-COM-1521 | COND-COM-021 | NFR-COM-02 | Response phân trang có 2 bản ghi, total 5, page 2, per_page 2 | Parse qua repository | Danh sách và metadata giữ đúng giá trị | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-COM-1522 | COND-COM-022 | NFR-COM-02 | Flutter baseline, Laravel baseline, DB test, token thật | Gọi endpoint đọc giao dịch qua repository thật | HTTP thành công; model khớp dữ liệu DB; không mock transport | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-UT-COM-1523 | COND-COM-023 | NFR-COM-02, NFR-REL-06 | Giá trị tiền lớn trong miền DC và số thập phân 0.01 | Parse và serialize qua model tiền | Giữ chính xác giá trị theo miền và scale hợp đồng | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-IT-COM-1525 | COND-COM-025 | NFR-COM-02, NFR-SEC-06 | Model tạo giao dịch hợp lệ; có dữ liệu read-only ID và owner | Serialize payload tạo mới | Không chứa trường bị cấm theo DC-COM-07; trường được phép giữ đúng | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |
| TC-UT-COM-1527 | COND-COM-027 | NFR-COM-02 | Clock Asia/Ho_Chi_Minh tại 01/01/2027; fixture ngày cuối năm và đầu năm | Tính ranh giới ngày, tuần, tháng, năm | Ngày 01/01; tuần 28/12–03/01; tháng 01/01–31/01; năm 01/01–31/12/2027 | NOT RUN — chưa có script; xác nhận fixture/hợp đồng trước chạy |

## MAI — kiểm tra khả năng bảo trì và tái lập

Kiểm tra tĩnh không tính vào UT/IT/ST. MAI-014 cần cả kiểm tra cấu hình và xác nhận runtime; không truy cập production. Các thao tác CI chỉ thực hiện trên nhánh test cô lập, không merge/deploy. Không suy diễn PASS từ tài liệu lịch sử.

| TC ID | Condition | Requirement | Tiền điều kiện | Thao tác | Expected | Execution |
|---|---|---|---|---|---|---|
| TC-STATIC-MAI-1601 | COND-MAI-001 | NFR-MAI-01 | Baseline và run log | Đối chiếu SHA checkout với SHA ghi trong log | SHA đầy đủ trùng khớp | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1602 | COND-MAI-002 | NFR-MAI-01 | APK và metadata build | Đọc versionName/versionCode và đối chiếu SHA hoặc hash APK | Xác định duy nhất APK đã test | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1603 | COND-MAI-003 | NFR-MAI-01 | Run log và cấu hình | Đối chiếu OS, thiết bị, DB, API, biến môi trường không bí mật | Đủ thông tin tái lập | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1604 | COND-MAI-004 | NFR-MAI-02 | Repo và hướng dẫn chạy | Kiểm tra script, lệnh, dependencies, fixture | Có lệnh và tiền điều kiện đủ để chạy lại | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1605 | COND-MAI-005 | NFR-MAI-02 | Run đã hoàn tất | Kiểm tra artifact hoặc file kết quả | Có kết quả truy cập được | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1606 | COND-MAI-006 | NFR-MAI-02 | Artifact và baseline | Đối chiếu SHA/version/run ID | Kết quả liên kết duy nhất baseline | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-IT-MAI-1607 | COND-MAI-007 | NFR-MAI-02 | Workflow test có workflow_dispatch | Chạy thủ công trên nhánh test cô lập | Run được tạo đúng ref | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-IT-MAI-1608 | COND-MAI-008 | NFR-MAI-02 | Workflow có push filter | Push commit vô hại trên nhánh test phù hợp | Run tự khởi chạy đúng SHA | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-IT-MAI-1609 | COND-MAI-009 | NFR-MAI-02 | Workflow có PR filter | Tạo/cập nhật PR test không merge | Run tự khởi chạy đúng PR | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-IT-MAI-1610 | COND-MAI-010 | NFR-MAI-02 | Workflow test cô lập | Chạy fixture cố ý fail không sửa sản phẩm | Job báo failure; không nuốt exit code | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1611 | COND-MAI-011 | NFR-MAI-03 | Lock file và workflow | Kiểm tra lệnh cài dependency và chế độ lock | Không tự cập nhật lock; dùng phiên bản khóa | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1612 | COND-MAI-012 | NFR-MAI-03 | Run log | Đọc phiên bản PHP Flutter PostgreSQL | Có phiên bản cụ thể cho thành phần áp dụng | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-IT-MAI-1613 | COND-MAI-013 | NFR-MAI-05 | DB test riêng | Chạy migration trên DB test; kiểm tra schema | Migration thành công đúng DB test | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1614 | COND-MAI-014 | NFR-MAI-05 | Cấu hình DB test và production | Kiểm tra cấu hình; xác nhận DB đích trước chạy test | Không trùng DB production; không kết nối production | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1615 | COND-MAI-015 | NFR-MAI-04 | PHP source và cấu hình Pint | Kiểm tra log hoặc chạy Pint --test | Có kết quả kiểm tra và exit code | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1616 | COND-MAI-016 | NFR-MAI-04 | Dart source và cấu hình analyzer | Kiểm tra log hoặc chạy flutter analyze | Có kết quả kiểm tra và exit code | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-IT-MAI-1617 | COND-MAI-017 | NFR-MAI-03 | Dockerfile và môi trường build | Build image backend không deploy | Build thành công; ghi image ID | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-IT-MAI-1618 | COND-MAI-018 | NFR-MAI-02 | Baseline cố định và fixture reset | Chạy lại bộ test cùng SHA và cấu hình | Kết quả tái lập; sai khác được ghi rõ | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1619 | COND-MAI-019 | NFR-MAI-02 | Báo cáo thực thi | Kiểm tra SHA, timestamp, kết quả và run ID | Đủ trường và đối chiếu được | NOT RUN — kiểm tra bổ sung chưa thực hiện |
| TC-STATIC-MAI-1620 | COND-MAI-020 | NFR-MAI-05 | Workflow test và workflow được gọi | Kiểm tra toàn bộ job và reusable workflow | Không có bước tự deploy production | NOT RUN — kiểm tra bổ sung chưa thực hiện |

## Khoảng trống chưa triển khai

| Condition | Requirement | Design | Scope | Lý do |
|---|---|---|---|---|
| COND-SAV-111 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | UNCOVERED | NOT_IMPLEMENTED | BR-SAV-19 xác nhận chưa xét thu nhập dự kiến |
| COND-SAV-112 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | UNCOVERED | NOT_IMPLEMENTED | BR-SAV-19 xác nhận chưa xét chi phí định kỳ |
