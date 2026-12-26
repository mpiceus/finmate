# BUD — Thiết kế UT/IT frontend

[Quy ước kết quả theo phiên bản](10b-test-baselines.md). Cột KQ V1 phản ánh trạng thái hiện có trong tài liệu, chưa audit SHA từng run; trạng thái gốc và evidence được giữ nguyên. Chưa tổng hợp/Chờ đối soát không phải kết quả thực thi. KQ V2 NOT RUN; phương án hồi quy chưa chốt.


Bản thiết kế và kết quả V1; xem tổng kết cuối tài liệu. 19 UT, 74 IT. Nhánh feature chỉ đọc; thực thi testing/frontend-bud. Tuân thủ 11-test-cases.md và 11b-frontend-testing-rules.md. Core + Risk-based + Extended. Mỗi dòng độc lập; kết quả V1 cập nhật theo minh chứng. Reuse/Reuse+ là ứng viên tái sử dụng budgets_test.dart, phải kiểm tra assertion trước khi ghi PASS.

## Fixture và phương pháp
Form mặc định name December, limit 5000000.00, start 2026-12-01, end 2026-12-31, threshold 80; user giả lập, id7 ACTIVE. Summary chuẩn spent 2000000, remaining 3000000, usage 40, allocation 1500000, effective 3500000, effective remaining 1500000, days 10, daily 150000. Các response biến thể phải nhất quán với fixture trừ ca malformed. UT gọi đơn vị trực tiếp; IT dùng ProviderScope, controller/repository thật, Dio interceptor stub HTTP; spy ghi method/path/payload/count; Completer cho pending; GoRouter thật cho navigation. Fake repository chỉ dùng khi kiểm tra phối hợp provider; không chứng minh backend. Validation âm nếu FE gửi request thì stub 422 theo DC; không tự yêu cầu chặn FE nếu chưa đặc tả. Mọi lỗi không báo thành công. P1/P2 lưu log và ảnh theo quy tắc. Không dùng production.

## UT (FUN, trừ characterization)
| TC | Đối tượng | Dữ liệu | Bước | Expected | FR | DC | COND | Kỹ thuật | Ưu tiên | Nguồn | Kết quả | Lựa chọn thực thi / lý do | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-UT-BUD-016 | Model | JSON hợp lệ | Parse; đối chiếu ID, tên, kỳ, tiền | Khớp fixture | FR-BUD-08 | DC-BUD-03, DC-BUD-04 | COND-BUD-013, COND-BUD-017 | EP | P2 | Reuse+ | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-017 | Summary | spent 6250000, limit 5000000, remaining -1250000, usage 125% | Parse | Giữ nguyên dấu và chuỗi tiền | FR-BUD-06, FR-BUD-08 | — | COND-BUD-058 | BVA | P2 | Reuse+ | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-018 | Summary | daily null | Parse | Giữ null | FR-BUD-13 | — | COND-BUD-094 | EP | P2 | Reuse | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-019 | Model | Thiếu id | Parse | FormatException | FR-BUD-08 | — | — | EP | P2 | New | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-020 | Model | 2026-02-30 | Parse | Không chấp nhận ngày không tồn tại; kiểm chứng hợp đồng response | FR-BUD-08 | DC-BUD-03 | COND-BUD-015 | BVA | P2 | New | FAIL | CHỌN — baseline hoặc script ưu tiên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-021 | Status | DELETED | Parse enum | FormatException | FR-BUD-11 | DC-BUD-07 | — | EP | P2 | New | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-022 | Pagination | page 2 last_page 2 | Đọc hasMore | false | FR-BUD-07 | — | — | BVA | P2 | New | NOT RUN | KHÔNG CHỌN — NC-05: biên trang cuối, ưu tiên IT157 và baseline pagination | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-023 | Pagination | page 1 last_page 2 | Đọc hasMore | true | FR-BUD-07 | — | — | BVA | P2 | New | NOT RUN | KHÔNG CHỌN — NC-05: tương tự UT022; ưu tiên IT157 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-024 | Draft | Ngưỡng trống | createPayload | Không có alert_threshold, status, spent_amount | FR-BUD-01 | DC-BUD-05, DC-BUD-06 | COND-BUD-039, COND-BUD-067 | EP | P2 | Reuse+ | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-025 | Draft | Chỉ đổi limit 6000000 | changedPayload | Chỉ limit_amount | FR-BUD-10 | DC-BUD-02 | — | EP | P2 | Reuse+ | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-026 | Draft | Không đổi | changedPayload | Map rỗng | FR-BUD-10 | — | COND-BUD-030 | EP | P2 | New | NOT RUN | KHÔNG CHỌN — NC-05: ưu tiên IT142 kiểm tra không PATCH | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-027 | Draft | Ngưỡng cũ 80, xóa trắng | changedPayload | Characterization: ghi payload; QA ý nghĩa xóa | FR-BUD-10 | DC-BUD-05 | — | WB | P2 | New | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-028 | Draft | 2028-02-29 | Serialize | 2028-02-29 | FR-BUD-01 | DC-BUD-03 | COND-BUD-013 | BVA | P2 | Reuse+ | NOT RUN | KHÔNG CHỌN — NC-05: ngày nhuận mở rộng; baseline serialize ngày thông thường | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-029 | Segments | limit 1000, spent 300, goal 200, effective remaining 500 | fromSummary | 3000/2000/5000 | FR-BUD-12 | — | COND-BUD-087 | WB | P2 | Reuse | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-030 | Segments | limit 1000, spent 0, goal 0 | fromSummary | 0/0/10000 | FR-BUD-12 | — | COND-BUD-074 | EP | P2 | Reuse | NOT RUN | KHÔNG CHỌN — NC-05: baseline allocation zero; không viết script riêng nếu assertion đã đủ | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-031 | Segments | limit 1000, spent 800, goal 400 | fromSummary | Tổng 10000, overAllocated true | FR-BUD-14 | — | COND-BUD-085, COND-BUD-089 | BVA | P2 | Reuse | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-032 | Segments | limit 9999999999999.99, spent 0.01, goal 0 | fromSummary | Không overflow; tổng 10000 | FR-BUD-12 | DC-BUD-02 | COND-BUD-007 | BVA | P2 | Reuse+ | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-033 | Formatter | 1234.56 | money | Giữ giá trị tiền; đối chiếu quy ước hiển thị, QA nếu chưa rõ | FR-BUD-08 | — | — | BVA | P2 | New | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-034 | Budget.hasEnded | Thiết bị khác +07 tại giao ngày | Chạy timezone fixture | Characterization: so sánh ngày VN và thiết bị | FR-BUD-13 | — | COND-BUD-094 | WB | P2 | New | NOT RUN | CHỌN — baseline hoặc script ưu tiên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |

## IT (FUN; race/recovery REL)
| TC | Đối tượng | Dữ liệu | Bước | Expected | FR | DC | COND | Kỹ thuật | IP-FE-BUD | Nguồn | Ưu tiên | Kết quả | Lựa chọn thực thi / lý do | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-IT-BUD-113 | Form | name = 1 ký tự | Nhập; submit; spy HTTP | Chấp nhận | FR-BUD-01 | DC-BUD-01 | COND-BUD-001 | BVA | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: tên hợp lệ đại diện IT137; biên dưới BE | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-114 | Form | name = 100 ký tự | Nhập; submit; spy HTTP | Chấp nhận | FR-BUD-01 | DC-BUD-01 | COND-BUD-002 | BVA | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: biên tên hợp lệ BE; ưu tiên IT116 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-115 | Form | name = rỗng | Nhập; submit; spy HTTP | Không gọi API; lỗi trường | FR-BUD-01 | DC-BUD-01 | COND-BUD-003, COND-BUD-004 | EP | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-116 | Form | name = 101 ký tự | Nhập; submit; spy HTTP | Nếu gửi, stub 422; lỗi đúng trường, không báo thành công | FR-BUD-01 | DC-BUD-01 | COND-BUD-005 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-117 | Form | name = toàn dấu cách | Nhập; submit; spy HTTP | Không gọi API | FR-BUD-01 | DC-BUD-01 | COND-BUD-004 | EP | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: cùng nhánh trim/empty IT115 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-118 | Form | limit = 0.01 | Nhập; submit; spy HTTP | Chấp nhận | FR-BUD-01 | DC-BUD-02 | COND-BUD-006 | BVA | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: biên dưới BE; giữ IT119 và IT120 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-119 | Form | limit = 9999999999999.99 | Nhập; submit; spy HTTP | Payload giữ chính xác | FR-BUD-01 | DC-BUD-02 | COND-BUD-007 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-120 | Form | limit = 0 | Nhập; submit; spy HTTP | Không gọi API | FR-BUD-01 | DC-BUD-02 | COND-BUD-008 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-121 | Form | limit = -1 | Nhập; submit; spy HTTP | Không gọi API | FR-BUD-01 | DC-BUD-02 | COND-BUD-009 | EP | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-122 | Form | limit = 0.001 | Nhập; submit; spy HTTP | Không gọi API | FR-BUD-01 | DC-BUD-02 | COND-BUD-010 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-123 | Form | limit = 10000000000000 | Nhập; submit; spy HTTP | Nếu gửi, stub 422; lỗi trường | FR-BUD-01 | DC-BUD-02 | COND-BUD-011 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-124 | Form | limit = rỗng | Nhập; submit; spy HTTP | Không gọi API | FR-BUD-01 | DC-BUD-02 | COND-BUD-012 | EP | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-125 | Form | limit = abc | Nhập; submit; spy HTTP | Không gọi API | FR-BUD-01 | DC-BUD-02 | — | EP | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: cùng validator định dạng IT122 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-126 | Form | start = thiếu | Nhập; submit; spy HTTP | Không gọi API; thông báo | FR-BUD-01 | DC-BUD-03 | COND-BUD-014 | EP | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-127 | Form | end = thiếu | Nhập; submit; spy HTTP | Không gọi API; thông báo | FR-BUD-01 | DC-BUD-04 | COND-BUD-018 | EP | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-128 | Form | end = bằng start | Nhập; submit; spy HTTP | Chấp nhận | FR-BUD-01 | DC-BUD-04 | COND-BUD-016 | BVA | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: biên ngày hợp lệ BE; giữ IT129 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-129 | Form | end = trước start | Nhập; submit; spy HTTP | Không gọi API; thông báo | FR-BUD-01 | DC-BUD-04 | COND-BUD-019 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-130 | Form | threshold = 0 | Nhập; submit; spy HTTP | Chấp nhận | FR-BUD-01 | DC-BUD-05 | COND-BUD-032 | BVA | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: biên hợp lệ BE; giữ IT132 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-131 | Form | threshold = 100 | Nhập; submit; spy HTTP | Chấp nhận | FR-BUD-01 | DC-BUD-05 | COND-BUD-034 | BVA | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: biên hợp lệ BE; giữ IT132 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-132 | Form | threshold = 80.01 | Nhập; submit; spy HTTP | Chấp nhận | FR-BUD-01 | DC-BUD-05 | COND-BUD-035 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-133 | Form | threshold = -0.01 | Nhập; submit; spy HTTP | Không gọi API | FR-BUD-01 | DC-BUD-05 | COND-BUD-036 | BVA | 03,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: cùng nhánh ngoài khoảng IT134; BE kiểm tra biên dưới | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-134 | Form | threshold = 100.01 | Nhập; submit; spy HTTP | Không gọi API | FR-BUD-01 | DC-BUD-05 | COND-BUD-037 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-135 | Form | threshold = 80.001 | Nhập; submit; spy HTTP | Nếu gửi, stub 422; lỗi trường | FR-BUD-01 | DC-BUD-05 | COND-BUD-038 | BVA | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-136 | Form | threshold = NaN | Nhập; submit; spy HTTP | Nếu gửi, stub 422; lỗi trường | FR-BUD-01 | DC-BUD-05 | — | WB | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-137 | Create | Draft chuẩn, threshold trống | Submit | POST đúng; response 80%; list mới; Home signal tăng | FR-BUD-01 | DC-BUD-05, DC-BUD-06 | COND-BUD-039, COND-BUD-067 | EP | 03,07,12 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-138 | Create | 409 | Submit | Thông báo chồng kỳ; giữ draft | FR-BUD-01 | — | COND-BUD-021 | DT | 03,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-139 | Edit | id7, limit 6000000 | Save | PATCH đúng ID và trường đổi; list và summary refresh; Home signal | FR-BUD-10 | DC-BUD-02 | COND-BUD-113 | ST | 04,07,12 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-140 | Edit | Kỳ đã hết, đổi end hợp lệ | Save | Cho phép sửa kỳ; hiển thị summary mới từ stub; không kết luận công thức snapshot | FR-BUD-10 | DC-BUD-04 | COND-BUD-151, COND-BUD-152 | ST | 04,07 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-141 | Edit | 409 | Save | Không báo thành công; giữ draft | FR-BUD-10 | — | COND-BUD-021 | DT | 04,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: cùng xử lý conflict IT138; giữ edit thành công IT139 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-142 | Edit | Không đổi | Save | Không PATCH; kết quả không đổi | FR-BUD-10 | — | — | WB | 04 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-143 | Deactivate | ACTIVE id7 | Confirm | DELETE đúng ID; list refresh; INACTIVE tra cứu được; Home signal | FR-BUD-11 | DC-BUD-07 | COND-BUD-115, COND-BUD-150 | ST | 06,07,12 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-144 | Deactivate | ACTIVE id7 | Cancel dialog | Không request | FR-BUD-11 | DC-BUD-07 | — | ST | 06 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: hủy dialog rủi ro thấp; ưu tiên xác nhận IT143 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-145 | Reactivate | INACTIVE id7 | Confirm | PATCH status ACTIVE; list refresh | FR-BUD-10 | DC-BUD-07 | COND-BUD-115 | ST | 06,07 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-146 | Reactivate | 409 | Confirm | Không báo thành công; giữ trạng thái | FR-BUD-10 | DC-BUD-07 | COND-BUD-143 | DT | 06,09 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: conflict đại diện IT138; baseline reactivate nếu có | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-147 | Mutation | Completer pending | Nhấn submit hai lần | Một request | FR-BUD-01 | — | — | WB | 03 | New | P1 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-148 | Mutation | Completer pending | Submit; sửa name; submit lại | Không tạo request thứ hai trong khi pending | FR-BUD-01 | — | — | WB | 03 | New | P1 | FAIL | CHỌN — baseline hoặc script ưu tiên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-149 | Mutation | 422 name | Submit | Lỗi đúng trường; giữ draft | FR-BUD-01 | DC-BUD-01 | COND-BUD-005 | EP | 09 | Reuse+ | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-150 | Mutation | Timeout | Submit | Outcome unknown; không tự retry; giữ draft | FR-BUD-01 | — | — | ST | 09 | Reuse+ | P1 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-151 | Mutation | 422 rồi sửa hợp lệ | Submit lại | Payload mới; không giữ lỗi cũ sau thành công | FR-BUD-01 | DC-BUD-01 | COND-BUD-005 | ST | 09 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-152 | List | ACTIVE mặc định | Mount | GET đúng filter; đúng ID | FR-BUD-07 | — | COND-BUD-120 | EP | 02 | Reuse+ | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-153 | List | INACTIVE | Chọn chip | GET đúng filter; đúng ID | FR-BUD-07 | DC-BUD-07 | — | EP | 02 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-154 | List | All | Chọn chip | Không gửi status | FR-BUD-07 | — | — | EP | 02 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: lọc All mở rộng; giữ ACTIVE/INACTIVE | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-155 | List | Rỗng | Mount | Empty state | FR-BUD-07 | — | — | EP | 02 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-156 | List | Lỗi rồi success | Retry | Error panel rồi dữ liệu mới | FR-BUD-07 | — | — | ST | 02,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-157 | List | Trang 2 có ID trùng | Scroll | Không trùng ID; đúng page | FR-BUD-07 | — | — | WB | 02 | Reuse+ | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-158 | List | Request cũ pending | Đổi filter; resolve mới rồi cũ | Không ghi đè dữ liệu mới | FR-BUD-07 | — | — | WB | 02 | Reuse | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-159 | List | Trang 2 lỗi | Scroll; retry/refresh | Giữ trang 1; ghi khả năng phục hồi và thông báo (QA) | FR-BUD-07 | — | — | ST | 02,09 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-160 | List | Response mới | Pull refresh | Thay dữ liệu cũ | FR-BUD-07 | — | — | ST | 02 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: refresh đại diện IT170 và IT156 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-161 | Detail | Fixture chuẩn | Mở id7 | Đúng ID, tên, kỳ, trạng thái và toàn bộ metric, On track | FR-BUD-08, FR-BUD-12, FR-BUD-13 | — | COND-BUD-056, COND-BUD-068, COND-BUD-086, COND-BUD-087, COND-BUD-092, COND-BUD-110 | EP | 05,08 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-162 | Detail | usage 40%, NORMAL | Render | On track | FR-BUD-09 | — | COND-BUD-068 | DT | 08 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: kiểm tra NORMAL trong IT161 (bổ sung assertion) | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-163 | Detail | usage 80%, WARNING | Render | Warning | FR-BUD-09 | — | COND-BUD-069 | DT | 08 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-164 | Detail | usage 100%, EXCEEDED | Render | Exceeded | FR-BUD-09 | — | COND-BUD-071 | DT | 08 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: EXCEEDED đại diện IT165; BE kiểm tra đúng 100% | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-165 | Detail | usage 125%, remaining âm | Render | Exceeded; giữ số âm | FR-BUD-08, FR-BUD-09 | — | COND-BUD-058, COND-BUD-072 | BVA | 08 | Reuse+ | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-166 | Detail | allocation 6000000, spent 0, limit 5000000 | Render | Effective -1000000; daily -100000; warning message/suggestion | FR-BUD-12, FR-BUD-13, FR-BUD-14 | — | COND-BUD-085, COND-BUD-089, COND-BUD-100, COND-BUD-102, COND-BUD-104, COND-BUD-106 | EP | 08 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-167 | Detail | daily null, kỳ hết | Render | Not available | FR-BUD-13 | — | COND-BUD-094 | EP | 05 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-168 | Detail | Hai goal allocation | Render | Hiển thị cả hai mục tiêu | FR-BUD-12 | — | COND-BUD-079 | EP | 05 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: nhiều goal mở rộng; giữ IT166/169 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-169 | Detail | Snapshot lịch sử | Render | Hiển thị snapshot response | FR-BUD-12 | — | COND-BUD-081 | EP | 05 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-170 | Detail | Summary mới | Refresh Summary | Metric mới thay cũ | FR-BUD-08 | — | — | ST | 05 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-171 | Detail | Summary lỗi, embedded cũ | Refresh | Characterization: ghi stale data và cảnh báo; QA | FR-BUD-08 | — | — | ST | 05,09 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-172 | Detail | Summary lỗi, không embedded | Mount; retry | Summary Unavailable; retry gọi lại | FR-BUD-08 | — | — | ST | 05,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-173 | Detail | GET detail lỗi | Mount | Budget Not Available | FR-BUD-08 | — | — | EP | 05,09 | New | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-174 | Repository | GET summary id7 trả budget_id 8 | Gọi rồi render | Không hiển thị số liệu ID8 cho ID7; kiểm chứng contract | FR-BUD-08 | — | — | WB | 05,09 | New | P2 | FAIL | CHỌN — baseline hoặc script ưu tiên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-175 | Detail | Tiền tối đa | Render màn hình hẹp | Không overflow; ghi khả năng đọc đủ tiền (QA) | FR-BUD-08 | DC-BUD-02 | COND-BUD-007 | BVA | 08 | Reuse+ | P2 | FAIL | CHỌN — baseline hoặc script ưu tiên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-176 | Detail | Tiền 0.001 trong response | Render | Characterization xử lý response sai contract; ghi exception | FR-BUD-08 | DC-BUD-02 | COND-BUD-010 | WB | 08 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-177 | TXN | Expense mới | Mutation thật; stub summary mới | List/detail/summary refresh; nhận giá trị stub | FR-BUD-06 | — | COND-BUD-060 | WB | 10 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-178 | TXN | Sửa amount expense | Mutation thật; stub summary mới | Không giữ metric cũ | FR-BUD-06 | — | COND-BUD-061 | WB | 10 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: refresh expense đại diện IT177; BE kiểm tra sửa | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-179 | TXN | Detail id7 đang watch nhưng list không chứa id7 | Mutation expense | Kiểm chứng cache id7; không giữ số liệu cũ sau đọc lại | FR-BUD-06 | — | COND-BUD-060 | WB | 10 | New | P2 | FAIL | CHỌN — baseline hoặc script ưu tiên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-180 | SAV | Tạo goal | Mutation thật; stub summary mới | BUD refresh; nhận allocation mới | FR-BUD-12 | — | — | WB | 11 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-181 | SAV | Sửa goal | Mutation thật; stub summary mới | BUD refresh; nhận allocation mới | FR-BUD-12 | — | — | WB | 11 | New | P2 | OBSERVED | CHỌN — baseline hoặc script ưu tiên | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-182 | SAV | Hủy goal | Mutation thật; stub summary mới | BUD refresh | FR-BUD-12 | — | — | WB | 11 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: refresh SAV đại diện IT180/181; BE kiểm tra hủy | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-183 | SAV | Hoàn thành goal | Mutation thật; stub summary mới | BUD refresh | FR-BUD-12 | — | — | WB | 11 | New | P2 | NOT RUN | KHÔNG CHỌN — NC-05: refresh SAV đại diện IT180/181; BE kiểm tra hoàn thành | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-184 | HOME | 101 ACTIVE, kỳ hiện tại ở trang 2 | Load Home | Chọn đúng kỳ; characterization giới hạn trang | FR-BUD-07 | — | — | WB | 12 | New | P2 | FAIL | CHỌN — baseline hoặc script ưu tiên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-185 | HOME | Ngày thiết bị khác VN | Load Home | Characterization lựa chọn kỳ tại giao ngày | FR-BUD-13 | — | — | WB | 12 | New | P2 | NOT RUN | CHỌN — baseline hoặc script ưu tiên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-186 | Router | Planning → list → detail id7 → edit | Tap theo luồng | Đúng route và ID | FR-BUD-07, FR-BUD-08, FR-BUD-10 | — | COND-BUD-110 | ST | 01,04 | Reuse+ | P2 | PASS | CHỌN — baseline hoặc script ưu tiên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

## Điểm tích hợp
| IP-FE-BUD | Thành phần phối hợp | Dữ liệu trao đổi |
|---|---|---|
| 01 | Planning → GoRouter → list | route /budgets |
| 02 | List → controller → repository → ApiClient | page, status, items, metadata, error |
| 03 | Form → draft → mutation → repository | name, limit, dates, threshold, POST |
| 04 | Edit → detail provider → form → repository | id, draft, PATCH |
| 05 | Detail → detail/summary providers → repository | id, JSON, summary, refresh |
| 06 | Dialog → mutation → repository | id, confirm, status, DELETE/PATCH |
| 07 | Mutation → list/detail/summary | id, invalidation, reload |
| 08 | Summary → allocation bar/metrics → formatter | decimal strings, warning, allocation, days |
| 09 | ApiClient → repository → controller/UI | 409,422,timeout, malformed |
| 10 | TXN mutation → BUD providers | expense type, known budget IDs, refresh |
| 11 | SAV mutation → BUD providers | goal mutation, known budget IDs, refresh |
| 12 | BUD mutation → HomeRefreshSignal → HomeController | signal, active budgets, current date |

## Truy vết và phạm vi
FR-BUD-01: BR01/02/03/15; FR06: BR04/05/06/07/09; FR08: BR06/07; FR09: BR08/15; FR10: BR01/02/03/19/20/21; FR11: BR14; FR12: BR10/11/16/17/18/20; FR13: BR12; FR14: BR13. Các mã BR ở đây thuộc BUD; chỉ bao phủ phần FE tương ứng assertion, không coi toàn bộ BR đã bao phủ. NFR-REL-02: refresh liên module; NFR-REL-06: decimal; NFR-REL-04: tra cứu INACTIVE (BE xác minh bảo toàn DB). FR-BUD-02 NC-03 chưa triển khai. Hủy chi tái sử dụng TC-IT-TXN-272; REC xác nhận tái sử dụng TC-IT-REC-786. Đổi loại TXN không áp dụng form thông thường, cần xác nhận API. Các biến thể công thức/rollback/phân quyền DB tham chiếu TC backend trong 11-test-cases.md; không nhân bản. QA: xóa trắng threshold khi edit, timezone thiết bị, stale summary, lỗi loadMore, giới hạn Home 100, formatter/ellipsis, malformed response. Không kết luận defect khi chưa có oracle hoặc bằng chứng. Cần đối chiếu RTM chính và bổ sung mã BR/COND chi tiết trước bàn giao.

## Lựa chọn thực thi đợt đầu
Giữ nguyên 93 ID và thiết kế. Chọn 68 TC; không chọn 25 TC (NOT RUN, NC-05, không phải BLOCKED). Các ca Core vẫn có thiết kế; ca biên chưa chạy FE không được coi là FE đã bao phủ bởi BE. Nếu baseline có assertion tương đương cho ca không chọn, được ghi kết quả thực tế sau đối chiếu, không cần script mới. Không loại ca nghi vấn nguồn. Ưu tiên chạy baseline trước, P1/risk tiếp theo, rồi Core còn lại. Đây là lựa chọn đợt đầu, không phải xóa TC.

## Đối soát baseline
Nguồn: [budgets_test.dart](https://github.com/mpiceus/finmate/blob/feature/frontend/test/budgets_test.dart). 15 test khai báo; 2 TC reuse trực tiếp, 14 cần bổ sung, 52 TC chọn còn lại cần assertion mới. Không ghi PASS trước khi chạy. Fixture summary baseline có remaining/effective cố định dù limit thay đổi; chỉ dùng cho parse/visualization, không làm oracle nghiệp vụ.

| TC | Assertion baseline và phần thiếu |
|---|---|
| TC-UT-BUD-016 | Parse ID/name; thêm ngày/limit |
| TC-UT-BUD-017 | Negative money/125%; thêm spent/limit |
| TC-UT-BUD-018 | Nullable capacity: reuse trực tiếp |
| TC-UT-BUD-024 | Changed payload test; thêm threshold/spent |
| TC-UT-BUD-025 | Changed payload test; thêm dataset limit |
| TC-UT-BUD-029 | Normal allocation; thêm dataset |
| TC-UT-BUD-031 | Over-allocation; thêm dataset |
| TC-UT-BUD-032 | Large decimal; thêm dataset |
| TC-IT-BUD-149 | 422 giữ draft; thêm field errors/UI |
| TC-IT-BUD-150 | Timeout giữ draft; thêm unknown/count |
| TC-IT-BUD-152 | API unwrap list; thêm query/UI |
| TC-IT-BUD-157 | Dedup; thêm page/scroll |
| TC-IT-BUD-158 | Stale response: reuse trực tiếp |
| TC-IT-BUD-165 | Shared bar âm; thêm Exceeded |
| TC-IT-BUD-175 | Responsive; thêm tiền tối đa |
| TC-IT-BUD-186 | Planning entry; thêm GoRouter |

## Đối soát RTM
Đã sửa ánh xạ COND theo dataset; double submit FE không chứng minh lock DB, SAV refresh không chứng minh công thức, snapshot hiển thị không chứng minh bất biến. Xem RTM phần BUD frontend. Giữ 68 chọn và 25 NC-05.

## Baseline 2026-12-25
Run [51720039579](https://github.com/mpiceus/finmate/actions/runs/51720039579), commit 75e68cd, Flutter 3.50.4 / Dart 3.14.4: 15/15 baseline PASS. Log artifact 17822991352. Hai TC tái sử dụng trực tiếp UT018 (daily null), IT158 (stale response) PASS; 14 partial chưa chốt. CI pub get đổi 3 dependency trong runner, không sửa lockfile repository. Không suy diễn 15 TC chính thức PASS.

## Tổng kết V1 — 26/12/2026
Run [51880069388](https://github.com/mpiceus/finmate/actions/runs/51880069388), test commit 81032092, [log](https://github.com/mpiceus/finmate/actions/runs/51880069388/artifacts/17885487070): 81 script, 72 pass, 7 fail, 2 skip (gồm 15 baseline). TC chính thức: {"PASS":40,"FAIL":6,"NOT RUN":28,"OBSERVED":19}. OBSERVED gồm ca characterization và ca assertion chỉ bao phủ một phần expected; không tính PASS. UT034/IT185 chưa có chênh lệch ngày UTC/VN; IT186 lỗi finder tìm Edit thay vì Edit Budget, đã sửa commit c1813f8, chờ CI. 25 NC-05 không chọn. Sáu FAIL sản phẩm/phòng vệ: UT020, IT148, IT174, IT175, IT179, IT184. UT020/IT174 BE bảo vệ theo source, ghi thiếu phòng vệ FE mức thấp theo quy tắc đã thống nhất; không chứng minh BE trả sai. Không sửa sản phẩm. Mock không chứng minh API thật, APK hoặc DB; chưa có ảnh minh chứng. V2 NOT RUN. Đóng phạm vi thiết kế/thực thi đợt V1 có ngoại lệ, không đóng defect hoặc QA.


BUD FE V1 — chốt bổ sung: [run 51880669151](https://github.com/mpiceus/finmate/actions/runs/51880669151), commit c1813f8, 73 PASS / 6 FAIL / 2 SKIP trên 81 script. IT186 PASS sau sửa finder Edit Budget; không phải defect. Thống kê TC cuối: 93 thiết kế, 68 chọn, 41 PASS, 6 FAIL, 19 OBSERVED, 27 NOT RUN (25 NC-05, 2 timezone). Thay thế thống kê tạm trước đó. Đóng đợt V1 có ngoại lệ; defect/QA mở, V2 NOT RUN.
