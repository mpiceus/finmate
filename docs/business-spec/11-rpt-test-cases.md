# Thiết kế UT/IT — RPT

[Quy ước kết quả theo phiên bản](10b-test-baselines.md). Cột KQ V1 phản ánh trạng thái hiện có trong tài liệu, chưa audit SHA từng run; trạng thái gốc và evidence được giữ nguyên. Chưa tổng hợp/Chờ đối soát không phải kết quả thực thi. KQ V2 NOT RUN; phương án hồi quy chưa chốt.


Trạng thái thực thi: xem bảng lựa chọn và kết quả thực thi cuối tài liệu; không suy diễn PASS từ thiết kế. Thời gian cố định 10/11/2026 12:00 Asia/Ho_Chi_Minh, trừ khi ghi khác. Mỗi TC dùng DB cô lập, user/token riêng, fixture hợp lệ, ngày giao dịch quy đổi UTC; GET /api/v1/reports/{endpoint}, mặc định kỳ 01–10/11/2026 nếu không ghi khác; các ca bỏ tham số phải thực sự bỏ tham số tương ứng. Kiểm tra HTTP 200 nếu không ghi khác, đối chiếu expected và xác nhận không thay đổi dữ liệu nghiệp vụ. ALL gồm overview, cash-flow, categories, accounts, budgets, saving-goals, recurring. Không dùng production.

## UT — ActualTransactionReportService::period (không DB)

| ID | Dữ liệu filters | Expected (giờ địa phương) | Điều kiện | Ưu tiên | Kỹ thuật | Yêu cầu | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|
| TC-UT-RPT-001 | {} | from 01/11 00:00; to 10/11 cuối ngày; actual_to 10/11 12:00 | COND-RPT-043, COND-RPT-044 | P2 | Biên thời gian | FR-RPT-08; DC-RPT-01, DC-RPT-02 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-RPT-002 | date_from=05/11; date_to=05/11 | from đầu ngày; to và actual_to cuối ngày 05/11 | COND-RPT-041, COND-RPT-042 | P2 | Biên thời gian | FR-RPT-08; BR-RPT-02, BR-RPT-12 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-RPT-003 | date_from=01/11; date_to=09/11 | actual_to cuối ngày 09/11 | COND-RPT-011 (một phần: giới hạn actual_to) | P2 | Biên thời gian | FR-RPT-02, FR-RPT-03; BR-RPT-03 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-RPT-004 | date_from=01/11; date_to=11/11 | actual_to 10/11 12:00 | COND-RPT-011 | P2 | Biên thời gian | FR-RPT-02, FR-RPT-03; BR-RPT-03 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-RPT-005 | date_from=05/11 | to cuối ngày 10/11 | COND-RPT-044 | P2 | Biên thời gian | FR-RPT-08; DC-RPT-01, DC-RPT-02 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-RPT-006 | date_to=05/11 | from đầu ngày 01/11 | COND-RPT-043 | P2 | Biên thời gian | FR-RPT-08; DC-RPT-01, DC-RPT-02 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

Bước UT: cố định clock, gọi period với filters (ngày ISO đầy đủ năm 2026), assert từng trường và timezone; reset clock. UT chỉ bao phủ helper, không thay thế IT.

## IT — API và DB

| ID | Endpoint | Fixture / tham số | Expected | Điều kiện | Yêu cầu | Ưu tiên | Kỹ thuật | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|
| TC-IT-RPT-001 | cash-flow | date_from=2010-01-01; bỏ date_to | 422 | COND-RPT-112 | FR-RPT-08, BR-RPT-02, DC-RPT-05 | P2 | Risk-based / biên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-002 | cash-flow | date_from=2026-11-11; bỏ date_to | 422 | COND-RPT-111 | FR-RPT-08, BR-RPT-02, DC-RPT-02 | P2 | Risk-based / biên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-003 | cash-flow | Hai nguồn riêng, mỗi nguồn thu 6000000000000 ngày 05/11 | 200; tổng thu và net 12000000000000.00 | COND-RPT-113 | FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-04, BR-RPT-05, BR-RPT-07 | P2 | Risk-based / biên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-004 | cash-flow | Thu 100000 đúng 12:00 ngày 10/11; kỳ 01–11/11 | Thu 100000; future count 0 | COND-RPT-99 | FR-RPT-02, FR-RPT-03, BR-RPT-03 | P2 | Risk-based / biên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-005 | overview | Ngân sách 5000000, ngưỡng 80%, chi 4250000, không mục tiêu | Cảnh báo ngân sách 1 | COND-RPT-088, COND-RPT-110 | FR-RPT-18, BR-RPT-23 | P3 | Risk-based / biên | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-006 | overview | ACTIVE số dư 1000 dành riêng 200; INACTIVE số dư 500 | Tổng 1000, dành riêng 200, khả dụng 800 | COND-RPT-001, COND-RPT-002, COND-RPT-003 | FR-RPT-01, FR-RPT-12, BR-RPT-15, BR-RPT-16 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-007 | overview | Dữ liệu ca trước; đổi kỳ tháng 10 sang tháng 11 | Ba chỉ tiêu snapshot không đổi | COND-RPT-004 | FR-RPT-01, FR-RPT-12, BR-RPT-15, BR-RPT-16 | P1 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-008 | overview | Không có nguồn | Ba chỉ tiêu bằng 0 | COND-RPT-005 | FR-RPT-01, FR-RPT-12, BR-RPT-15, BR-RPT-16 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-009 | cash-flow | Tái sử dụng test_cash_flow_is_zero_filled_and_excludes_transfer_cancelled_future_and_other_users | Thu 2000, chi 500, net 1500, future 1, 4 điểm, ngày 2 và 4 bằng 0 | COND-RPT-006, COND-RPT-007, COND-RPT-010, COND-RPT-011, COND-RPT-012, COND-RPT-015, COND-RPT-016, COND-RPT-023, COND-RPT-99 | FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17, FR-RPT-05, BR-RPT-13, BR-RPT-14 | P1 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-010 | cash-flow | Kỳ 01–10/11; thu 100 và chi 50 ngày 31/10; thu 200 ngày 05/11 | Thu 200, chi 0 | COND-RPT-008, COND-RPT-009 | FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-011 | cash-flow | Thu 200 từ nguồn INACTIVE, chi 50 danh mục INACTIVE ngày 05/11 | Thu 200, chi 50 | COND-RPT-013, COND-RPT-014 | FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-012 | cash-flow | Thu 200 chi 500 ngày 05/11 | Net -300 | COND-RPT-017 | FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-013 | cash-flow | Thu 500 chi 500 ngày 05/11 | Net 0 | COND-RPT-018 | FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-014 | cash-flow | Kỳ 11–12/11, thu 500 ngày 11/11 | Thu chi net 0; future 1 | COND-RPT-98 | FR-RPT-02, FR-RPT-03, BR-RPT-03 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-015 | categories | Tái sử dụng test_category_hierarchy_reports_direct_and_aggregate_amount_without_double_counting | Tổng 1200, cha direct 200 aggregate 1200, con direct 1000, tỷ trọng cha 100 | COND-RPT-027, COND-RPT-029, COND-RPT-033, COND-RPT-052 | FR-RPT-06, BR-RPT-08, BR-RPT-09, DC-RPT-04 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-016 | categories | Cha A, con B và C, cháu D thuộc B; chi A=100 B=200 C=300 D=400 | Tổng 1000; A aggregate 1000, B 600, C 300, D 400 | COND-RPT-028, COND-RPT-96 | FR-RPT-06, BR-RPT-08, BR-RPT-09 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-017 | categories | Cha chi 100, con không phát sinh | Cha direct=aggregate=100 | COND-RPT-025 | FR-RPT-06, BR-RPT-08, BR-RPT-09 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-018 | categories | Con chi 100, cha không phát sinh | Cha direct 0 aggregate 100 | COND-RPT-026 | FR-RPT-06, BR-RPT-08, BR-RPT-09 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-019 | categories | Hai danh mục chi 2 và 1 | Tỷ trọng 66.66 và 33.33 | COND-RPT-030 | FR-RPT-06, BR-RPT-08, BR-RPT-09 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-020 | categories | Danh mục chi tồn tại, không giao dịch | Tổng, direct, aggregate, tỷ trọng 0 | COND-RPT-031, COND-RPT-97 | FR-RPT-06, BR-RPT-08, BR-RPT-09 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-021 | categories | Thu 200 và chi 100, type=INCOME | Tổng 200; không có chi | COND-RPT-032, COND-RPT-051 | FR-RPT-06, BR-RPT-08, BR-RPT-09, DC-RPT-04 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-022 | cash-flow | Kỳ 01–02/11; thu 10 lúc 31/10 17:00 UTC, 20 lúc 02/11 16:59:59 UTC, 40 lúc 02/11 17:00 UTC | Tổng 30; hai điểm 10 và 20 | COND-RPT-034, COND-RPT-041, COND-RPT-042 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-023 | cash-flow | Kỳ 01/01–31/12/2026; group_by=month; thu 100 tháng 1 và 200 tháng 2 | 12 điểm, tháng 1=100 tháng 2=200 còn lại 0 | COND-RPT-022, COND-RPT-047 | FR-RPT-05, BR-RPT-13, BR-RPT-14, DC-RPT-03 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-024 | cash-flow | Kỳ 01/12/2025–31/01/2026; group_by=year; thu 100 ngày 31/12 và 200 ngày 01/01 | Hai điểm 2025=100, 2026=200 | COND-RPT-040, COND-RPT-048 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02, FR-RPT-05, DC-RPT-03 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-025 | cash-flow | Kỳ 01/11–01/11, group_by=day, không giao dịch | Một điểm 0 | COND-RPT-019, COND-RPT-024, COND-RPT-046 | FR-RPT-05, BR-RPT-13, BR-RPT-14, DC-RPT-03 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-026 | cash-flow | date_from=2026-11-10&date_to=2026-11-01 | 422 | COND-RPT-045 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-027 | cash-flow | date_from=not-a-date | 422 | COND-RPT-107 | FR-RPT-08, BR-RPT-02, DC-RPT-01, DC-RPT-02 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-028 | cash-flow | date_to=2026-02-30 | 422 | COND-RPT-107 | FR-RPT-08, BR-RPT-02, DC-RPT-01, DC-RPT-02 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-029 | cash-flow | group_by=week | 422 | COND-RPT-050 | FR-RPT-05, DC-RPT-03 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-030 | cash-flow | Kỳ 01–03/11; bỏ group_by; không giao dịch | 3 điểm ngày, đều 0 | COND-RPT-049 | FR-RPT-05, DC-RPT-03 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-031 | categories | type=TRANSFER | 422 | COND-RPT-054 | FR-RPT-06, DC-RPT-04 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-032 | categories | type=UNKNOWN | 422 | COND-RPT-055 | FR-RPT-06, DC-RPT-04 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-033 | categories | Thu 200 chi 100; bỏ type | Tổng 100 | COND-RPT-053 | FR-RPT-06, DC-RPT-04 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-034 | cash-flow | date_from=2016-01-01; date_to=2026-01-07; group_by=year | 200 | COND-RPT-056 | FR-RPT-08, DC-RPT-05 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-035 | cash-flow | date_from=2016-01-01; date_to=2026-01-08; group_by=year | 200 | COND-RPT-057 | FR-RPT-08, DC-RPT-05 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-036 | cash-flow | date_from=2016-01-01; date_to=2026-01-09; group_by=year | 422 | COND-RPT-058 | FR-RPT-08, DC-RPT-05 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-037 | cash-flow | Bỏ cả hai ngày; thu 100 ngày 31/10, 200 ngày 01/11 | Tổng 200; 10 điểm ngày | COND-RPT-043, COND-RPT-044 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-038 | cash-flow | Kỳ 01–29/02/2024; không giao dịch; group_by=day | 29 điểm 0 | COND-RPT-037 | FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-039 | accounts | Tái sử dụng test_account_report_separates_transfers_and_reuses_reservation_balances; bổ sung assertion | Nguồn thu 1000 chi 500 net 500 chuyển ra 2000 số dư 3500 dành riêng 1000 khả dụng 2500; đích chuyển vào 2000 | COND-RPT-076, COND-RPT-077, COND-RPT-078, COND-RPT-079, COND-RPT-080 | FR-RPT-15, BR-RPT-20 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-040 | accounts | Nguồn INACTIVE có thu 100 ngày 05/11 | Có nguồn, thu 100 | COND-RPT-100 | FR-RPT-15, BR-RPT-20 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-041 | accounts | Nguồn số dư 1000; đổi kỳ tháng 10 sang tháng 11 | Snapshot không đổi | COND-RPT-101 | FR-RPT-15, BR-RPT-20 | P1 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-042 | budgets | Ngân sách 01–30/11; kỳ 05–10/11 | Có ngân sách | COND-RPT-059 | FR-RPT-09, BR-RPT-10, BR-RPT-24 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-043 | budgets | Ngân sách 01–31/10; kỳ 05–10/11 | Không có ngân sách | COND-RPT-060 | FR-RPT-09, BR-RPT-10, BR-RPT-24 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-044 | budgets | Ngân sách INACTIVE 01–30/11; kỳ 05–10/11 | Có ngân sách | COND-RPT-102 | FR-RPT-09, BR-RPT-24 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-045 | budgets | Ngân sách 01–30/11 hạn mức 5000; chi 500 ngày 02/11, 200 ngày 06/11; kỳ 05–10/11 | Spent 700, khớp chi tiết ngân sách | COND-RPT-061, COND-RPT-062 | FR-RPT-09, BR-RPT-10, BR-RPT-24 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-046 | saving-goals | Mục tiêu IN_PROGRESS 2000, đóng góp 500 | Saved 500, tiến độ 25%, trạng thái khớp chi tiết | COND-RPT-063, COND-RPT-065 | FR-RPT-10, FR-RPT-11, BR-RPT-11 | P1 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-047 | saving-goals | Đóng góp 1000 ngày 02/11, thêm 300 ngày 06/11, release 200 ngày 08/11; kỳ 05–10/11 | Chuỗi 1000,1300,1300,1100,1100,1100 | COND-RPT-084, COND-RPT-085, COND-RPT-086, COND-RPT-087 | FR-RPT-17, BR-RPT-22 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-048 | saving-goals | Đóng góp 500 ngày 12/11, kỳ 01–10/11 | Saved hiện tại 500; chuỗi kỳ 0 | COND-RPT-105 | FR-RPT-17, BR-RPT-22 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-049 | saving-goals | Mục tiêu COMPLETED đã giải phóng toàn bộ tiền | Tiến độ 100%, saved 0 | COND-RPT-114 | FR-RPT-10, FR-RPT-17, BR-RPT-11, BR-RPT-22 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-050 | recurring | Tái sử dụng test_recurring_report_separates_confirmed_actual_from_pending_forecast; bổ sung kiểm tra dự báo riêng | Actual expense 500, count 1, due 1 overdue 1; pending không vào actual | COND-RPT-081, COND-RPT-082, COND-RPT-083 | FR-RPT-16, BR-RPT-21 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-051 | recurring | Dữ liệu ca trước; đổi kỳ tháng 10 sang tháng 11 | Due, overdue, forecast không đổi | COND-RPT-103, COND-RPT-104 | FR-RPT-16, BR-RPT-21 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-052 | overview | Một mục tiêu quá hạn chưa đủ tiền, không mục tiêu khác | Cảnh báo mục tiêu 1 | COND-RPT-089 | FR-RPT-18, BR-RPT-23 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-053 | overview | Nguồn 100, kỳ chi dự báo 500, không thu dự báo | Có cảnh báo thiếu hụt định kỳ | COND-RPT-090 | FR-RPT-18, BR-RPT-23 | P2 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-054 | overview | Nguồn số dư 100, dành riêng 200 | Cảnh báo thiếu hụt dành riêng 1 | COND-RPT-091 | FR-RPT-18, BR-RPT-23 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-055 | overview | Không có dữ liệu cảnh báo | Mọi nhóm cảnh báo 0 | COND-RPT-092 | FR-RPT-18, BR-RPT-23 | P3 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-056 | overview | Không token | 401 | COND-RPT-093 | FR-RPT-01, NFR-SEC-01, NFR-SEC-05 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-057 | overview | Token sai | 401 | COND-RPT-094 | FR-RPT-01, NFR-SEC-01, NFR-SEC-05 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-058 | overview | Token đã thu hồi | 401 | COND-RPT-095 | FR-RPT-01, NFR-SEC-01, NFR-SEC-05 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-059 | ALL | Hai người dùng, mỗi người có nguồn, giao dịch, danh mục, ngân sách, mục tiêu, lịch riêng; gọi 7 API bằng token A | Chỉ ID và số liệu A; không chứa dữ liệu B | COND-RPT-015 | FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | P1 | Phân vùng tương đương / biên | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-060 | cash-flow | Kỳ 02–08/11; group_by=day; không giao dịch | 7 điểm 0 | COND-RPT-020 | FR-RPT-05, BR-RPT-13, BR-RPT-14 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-RPT-061 | cash-flow | Kỳ 01–30/10; group_by=day; không giao dịch | 30 điểm 0 | COND-RPT-021 | FR-RPT-05, BR-RPT-13, BR-RPT-14 | P2 | Phân vùng tương đương / biên | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |

## Phát hiện khi thiết kế và kết quả xác minh

- DEF-RPT-001 (đã xác nhận), IT-001/002: ShowReportRequest chỉ kiểm tra khoảng khi đủ hai ngày; mặc định có thể bỏ qua giới hạn hoặc thứ tự.
- DEF-RPT-002 (đã xác nhận), IT-003: ActualTransactionReportService::totals ép SUM numeric(15,2), nguy cơ overflow.
- DEF-RPT-003 (đã xác nhận), IT-004: futureDatedCount dùng >= now trong khi query thực tế dùng <= now.
- DEF-RPT-004 (đã xác nhận), IT-005: ReportService overview đếm planning_warnings, có thể bỏ warning_status ngưỡng chi.
- ST: reports_repository.dart cố định EXPENSE, cần kiểm tra FR-RPT-06 thống kê thu nhập trên UI.

## RTM RPT (thiết kế, không phải thực thi)

| Điều kiện | TC liên quan | Trạng thái thiết kế | Ghi chú | Kết quả TC (không phải coverage) |
|---|---|---|---|---|
| COND-RPT-001 | TC-IT-RPT-006 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-006: PASS |
| COND-RPT-002 | TC-IT-RPT-006 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-006: PASS |
| COND-RPT-003 | TC-IT-RPT-006 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-006: PASS |
| COND-RPT-004 | TC-IT-RPT-007 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-007: NOT RUN |
| COND-RPT-005 | TC-IT-RPT-008 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-008: PASS |
| COND-RPT-006 | TC-IT-RPT-009 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-009: NOT RUN |
| COND-RPT-007 | TC-IT-RPT-009 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-009: NOT RUN |
| COND-RPT-008 | TC-IT-RPT-010 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-010: PASS |
| COND-RPT-009 | TC-IT-RPT-010 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-010: PASS |
| COND-RPT-010 | TC-IT-RPT-009 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-009: NOT RUN |
| COND-RPT-011 | TC-UT-RPT-003, TC-UT-RPT-004, TC-IT-RPT-009 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-UT-RPT-003: PASS; TC-UT-RPT-004: PASS; TC-IT-RPT-009: NOT RUN |
| COND-RPT-012 | TC-IT-RPT-009 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-009: NOT RUN |
| COND-RPT-013 | TC-IT-RPT-011 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-011: NOT RUN |
| COND-RPT-014 | TC-IT-RPT-011 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-011: NOT RUN |
| COND-RPT-015 | TC-IT-RPT-009, TC-IT-RPT-059 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-009: NOT RUN; TC-IT-RPT-059: PASS |
| COND-RPT-016 | TC-IT-RPT-009 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-009: NOT RUN |
| COND-RPT-017 | TC-IT-RPT-012 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-012: PASS |
| COND-RPT-018 | TC-IT-RPT-013 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-013: NOT RUN |
| COND-RPT-019 | TC-IT-RPT-025 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-025: NOT RUN |
| COND-RPT-020 | TC-IT-RPT-060 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-060: NOT RUN |
| COND-RPT-021 | TC-IT-RPT-061 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-061: NOT RUN |
| COND-RPT-022 | TC-IT-RPT-023 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-023: NOT RUN |
| COND-RPT-023 | TC-IT-RPT-009 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-009: NOT RUN |
| COND-RPT-024 | TC-IT-RPT-025 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-025: NOT RUN |
| COND-RPT-025 | TC-IT-RPT-017 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-017: NOT RUN |
| COND-RPT-026 | TC-IT-RPT-018 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-018: NOT RUN |
| COND-RPT-027 | TC-IT-RPT-015 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-015: PASS |
| COND-RPT-028 | TC-IT-RPT-016 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-016: NOT RUN |
| COND-RPT-029 | TC-IT-RPT-015 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-015: PASS |
| COND-RPT-030 | TC-IT-RPT-019 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-019: PASS |
| COND-RPT-031 | TC-IT-RPT-020 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-020: NOT RUN |
| COND-RPT-032 | TC-IT-RPT-021 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-021: PASS |
| COND-RPT-033 | TC-IT-RPT-015 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-015: PASS |
| COND-RPT-034 | TC-IT-RPT-022 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-022: PASS |
| COND-RPT-035 | — | Chưa bao phủ | Frontend: lựa chọn kỳ lịch; cần test tháng 28/30/31 ngày và tuần thứ Hai–Chủ nhật; NC-02 | Chưa có TC |
| COND-RPT-036 | — | Chưa bao phủ | Frontend: lựa chọn kỳ lịch; cần test tháng 28/30/31 ngày và tuần thứ Hai–Chủ nhật; NC-02 | Chưa có TC |
| COND-RPT-037 | TC-IT-RPT-038 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-038: NOT RUN |
| COND-RPT-038 | — | Chưa bao phủ | Frontend: lựa chọn kỳ lịch; cần test tháng 28/30/31 ngày và tuần thứ Hai–Chủ nhật; NC-02 | Chưa có TC |
| COND-RPT-039 | — | Chưa bao phủ | Frontend: lựa chọn kỳ lịch; cần test tháng 28/30/31 ngày và tuần thứ Hai–Chủ nhật; NC-02 | Chưa có TC |
| COND-RPT-040 | TC-IT-RPT-024 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-024: NOT RUN |
| COND-RPT-041 | TC-UT-RPT-002, TC-IT-RPT-022 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-UT-RPT-002: PASS; TC-IT-RPT-022: PASS |
| COND-RPT-042 | TC-UT-RPT-002, TC-IT-RPT-022 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-UT-RPT-002: PASS; TC-IT-RPT-022: PASS |
| COND-RPT-043 | TC-UT-RPT-001, TC-UT-RPT-006, TC-IT-RPT-037 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-UT-RPT-001: PASS; TC-UT-RPT-006: PASS; TC-IT-RPT-037: NOT RUN |
| COND-RPT-044 | TC-UT-RPT-001, TC-UT-RPT-005, TC-IT-RPT-037 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-UT-RPT-001: PASS; TC-UT-RPT-005: PASS; TC-IT-RPT-037: NOT RUN |
| COND-RPT-045 | TC-IT-RPT-026 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-026: PASS |
| COND-RPT-046 | TC-IT-RPT-025 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-025: NOT RUN |
| COND-RPT-047 | TC-IT-RPT-023 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-023: NOT RUN |
| COND-RPT-048 | TC-IT-RPT-024 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-024: NOT RUN |
| COND-RPT-049 | TC-IT-RPT-030 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-030: NOT RUN |
| COND-RPT-050 | TC-IT-RPT-029 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-029: PASS |
| COND-RPT-051 | TC-IT-RPT-021 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-021: PASS |
| COND-RPT-052 | TC-IT-RPT-015 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-015: PASS |
| COND-RPT-053 | TC-IT-RPT-033 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-033: NOT RUN |
| COND-RPT-054 | TC-IT-RPT-031 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-031: NOT RUN |
| COND-RPT-055 | TC-IT-RPT-032 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-032: NOT RUN |
| COND-RPT-056 | TC-IT-RPT-034 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-034: NOT RUN |
| COND-RPT-057 | TC-IT-RPT-035 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-035: NOT RUN |
| COND-RPT-058 | TC-IT-RPT-036 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-036: PASS |
| COND-RPT-059 | TC-IT-RPT-042 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-042: NOT RUN |
| COND-RPT-060 | TC-IT-RPT-043 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-043: NOT RUN |
| COND-RPT-061 | TC-IT-RPT-045 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-045: NOT RUN |
| COND-RPT-062 | TC-IT-RPT-045 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-045: NOT RUN |
| COND-RPT-063 | TC-IT-RPT-046 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-046: NOT RUN |
| COND-RPT-064 | — | Chưa bao phủ | ST: đối chiếu biểu đồ tiến độ với tỷ lệ; NC-02 | Chưa có TC |
| COND-RPT-065 | TC-IT-RPT-046 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-046: NOT RUN |
| COND-RPT-066 | — | Chưa bao phủ | Frontend: danh sách giao dịch gần đây và phân trang; NC-02 | Chưa có TC |
| COND-RPT-067 | — | Chưa bao phủ | Frontend: danh sách giao dịch gần đây và phân trang; NC-02 | Chưa có TC |
| COND-RPT-068 | — | Chưa bao phủ | Frontend: danh sách giao dịch gần đây và phân trang; NC-02 | Chưa có TC |
| COND-RPT-069 | — | Chưa bao phủ | Frontend: danh sách giao dịch gần đây và phân trang; NC-02 | Chưa có TC |
| COND-RPT-070 | — | Chưa bao phủ | Frontend: danh sách giao dịch gần đây và phân trang; NC-02 | Chưa có TC |
| COND-RPT-071 | — | Chưa bao phủ | Frontend: danh sách kỳ định kỳ, giới hạn và dự báo/phân trang; NC-02 | Chưa có TC |
| COND-RPT-072 | — | Chưa bao phủ | Frontend: danh sách kỳ định kỳ, giới hạn và dự báo/phân trang; NC-02 | Chưa có TC |
| COND-RPT-073 | — | Chưa bao phủ | Frontend: danh sách kỳ định kỳ, giới hạn và dự báo/phân trang; NC-02 | Chưa có TC |
| COND-RPT-074 | — | Chưa bao phủ | Frontend: danh sách kỳ định kỳ, giới hạn và dự báo/phân trang; NC-02 | Chưa có TC |
| COND-RPT-075 | — | Chưa bao phủ | Frontend: danh sách kỳ định kỳ, giới hạn và dự báo/phân trang; NC-02 | Chưa có TC |
| COND-RPT-076 | TC-IT-RPT-039 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-039: PASS |
| COND-RPT-077 | TC-IT-RPT-039 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-039: PASS |
| COND-RPT-078 | TC-IT-RPT-039 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-039: PASS |
| COND-RPT-079 | TC-IT-RPT-039 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-039: PASS |
| COND-RPT-080 | TC-IT-RPT-039 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-039: PASS |
| COND-RPT-081 | TC-IT-RPT-050 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-050: PASS |
| COND-RPT-082 | TC-IT-RPT-050 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-050: PASS |
| COND-RPT-083 | TC-IT-RPT-050 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-050: PASS |
| COND-RPT-084 | TC-IT-RPT-047 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-047: PASS |
| COND-RPT-085 | TC-IT-RPT-047 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-047: PASS |
| COND-RPT-086 | TC-IT-RPT-047 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-047: PASS |
| COND-RPT-087 | TC-IT-RPT-047 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-047: PASS |
| COND-RPT-088 | TC-IT-RPT-005 | Một phần | Kiểm tra cảnh báo ngưỡng; chưa kiểm tra UI và các loại cảnh báo ngân sách khác | TC-IT-RPT-005: FAIL |
| COND-RPT-089 | TC-IT-RPT-052 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-052: PASS |
| COND-RPT-090 | TC-IT-RPT-053 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-053: PASS |
| COND-RPT-091 | TC-IT-RPT-054 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-054: PASS |
| COND-RPT-092 | TC-IT-RPT-055 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-055: PASS |
| COND-RPT-093 | TC-IT-RPT-056 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-056: PASS |
| COND-RPT-094 | TC-IT-RPT-057 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-057: PASS |
| COND-RPT-095 | TC-IT-RPT-058 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-058: PASS |
| COND-RPT-96 | TC-IT-RPT-016 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-016: NOT RUN |
| COND-RPT-97 | TC-IT-RPT-020 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-020: NOT RUN |
| COND-RPT-98 | TC-IT-RPT-014 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-014: PASS |
| COND-RPT-99 | TC-IT-RPT-004, TC-IT-RPT-009 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-004: FAIL; TC-IT-RPT-009: NOT RUN |
| COND-RPT-100 | TC-IT-RPT-040 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-040: PASS |
| COND-RPT-101 | TC-IT-RPT-041 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-041: NOT RUN |
| COND-RPT-102 | TC-IT-RPT-044 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-044: NOT RUN |
| COND-RPT-103 | TC-IT-RPT-051 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-051: NOT RUN |
| COND-RPT-104 | TC-IT-RPT-051 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-051: NOT RUN |
| COND-RPT-105 | TC-IT-RPT-048 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-048: NOT RUN |
| COND-RPT-106 | — | Chưa bao phủ | Frontend: tái sử dụng reports_test.dart kiểm tra phản hồi cũ; NC-02 | Chưa có TC |
| COND-RPT-107 | TC-IT-RPT-027, TC-IT-RPT-028 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-027: NOT RUN; TC-IT-RPT-028: NOT RUN |
| COND-RPT-108 | — | Chưa bao phủ | Frontend: danh sách giao dịch gần đây và phân trang; NC-02 | Chưa có TC |
| COND-RPT-109 | — | Chưa bao phủ | Frontend: danh sách kỳ định kỳ, giới hạn và dự báo/phân trang; NC-02 | Chưa có TC |
| COND-RPT-110 | TC-IT-RPT-005 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-005: FAIL |
| COND-RPT-111 | TC-IT-RPT-002 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-002: FAIL |
| COND-RPT-112 | TC-IT-RPT-001 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-001: FAIL |
| COND-RPT-113 | TC-IT-RPT-003 | Đầy đủ (thiết kế) | Expected trực tiếp kiểm tra điều kiện | TC-IT-RPT-003: FAIL |
| COND-RPT-114 | TC-IT-RPT-049 | Một phần | Có thiết kế backend; cần xác minh assertion chi tiết và phần UI nếu áp dụng | TC-IT-RPT-049: PASS |

FR-RPT-07 chưa triển khai (NC-03). DC-RPT-04 dùng enum chữ hoa theo cột ràng buộc; cột expected chữ thường cần xác nhận. Không sửa đặc tả.

## Bổ sung quy trình fixture và assertion

- Mỗi ca dùng transaction rollback hoặc reset DB; tạo nguồn REGULAR với initial_balance đủ chi, tài khoản đích riêng khi chuyển tiền; tạo danh mục đúng loại, giao dịch COMPLETED trừ ca hủy. Các ca INACTIVE tạo dữ liệu lịch sử trước khi đổi trạng thái. Không dùng API sản phẩm để tạo fixture nếu việc đó che khuất lỗi báo cáo.
- IT-003: hai nguồn initial_balance=0, mỗi nguồn một INCOME 6000000000000.00; assert HTTP 200, total_income và net_cash_flow chính xác dạng decimal, total_expense=0.
- IT-004: lưu transaction_date=2026-11-10 05:00:00 UTC; assert total_income=100000.00, future_dated_transactions=0.
- IT-005: nguồn initial_balance=5000000, ngân sách ACTIVE 01–30/11, chi COMPLETED 4250000 ngày 05/11, không mục tiêu/lịch; assert cảnh báo ngân sách bằng 1, tỷ lệ chi 85% theo phép tính độc lập.
- Các ca xác thực reset guard giữa các request; token thu hồi phải được tạo rồi xóa trước request. Các ca validation assert 422 và trường lỗi tương ứng; snapshot DB trước/sau.
- Các ca tái sử dụng phải đọc fixture gốc, giữ clock gốc nếu khác mặc định. Ca cash-flow baseline chỉ assert net ngày 2 và income ngày 4; bổ sung assertion expense/income/net từng điểm trước khi coi bao phủ đầy đủ.
- Các ca cảnh báo định kỳ và mục tiêu cần xác nhận fixture tạo đúng trạng thái nghiệp vụ trước khi chạy; nếu không tạo được, ghi BLOCKED, không sửa expected để PASS.

## Lựa chọn thực thi UT/IT (Core + Risk-based + Extended)

Giữ nguyên toàn bộ thiết kế. NOT RUN không đồng nghĩa PASS; các ca không chọn là rủi ro tồn dư được chấp nhận trong phạm vi bài tập theo quyết định người dùng. Không suy diễn bao phủ đầy đủ từ ca đại diện. Kết quả CI của IT cần đối chiếu riêng.

| Mã TC | Trạng thái | Quyết định / lý do |
|---|---|---|
| TC-UT-RPT-001 | PASS | CI run 51516780516; 6 UT, 42 assertions tổng. |
| TC-UT-RPT-002 | PASS | CI run 51516780516; 6 UT, 42 assertions tổng. |
| TC-UT-RPT-003 | PASS | CI run 51516780516; 6 UT, 42 assertions tổng. |
| TC-UT-RPT-004 | PASS | CI run 51516780516; 6 UT, 42 assertions tổng. |
| TC-UT-RPT-005 | PASS | CI run 51516780516; 6 UT, 42 assertions tổng. |
| TC-UT-RPT-006 | PASS | CI run 51516780516; 6 UT, 42 assertions tổng. |
| TC-IT-RPT-001 | FAIL | Run #11; DEF-RPT-001. |
| TC-IT-RPT-002 | FAIL | Run #11; DEF-RPT-001. |
| TC-IT-RPT-003 | FAIL | Run #11; DEF-RPT-002. |
| TC-IT-RPT-004 | FAIL | Run #11; DEF-RPT-003. |
| TC-IT-RPT-005 | FAIL | Run #11; DEF-RPT-004. |
| TC-IT-RPT-006 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-007 | NOT RUN | Snapshot đã có IT-006; đổi kỳ ít rủi ro hơn. |
| TC-IT-RPT-008 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-009 | NOT RUN | Assertion đại diện PASS Run #11; Baseline kiểm tra tổng và một số điểm chuỗi, chưa đủ mọi điểm. |
| TC-IT-RPT-010 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-011 | NOT RUN | Chấp nhận rủi ro lịch sử INACTIVE; IT-040 kiểm tra nguồn. |
| TC-IT-RPT-012 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-013 | NOT RUN | Net bằng 0 đã có dữ liệu rỗng; phép trừ đã kiểm tra. |
| TC-IT-RPT-014 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-015 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-016 | NOT RUN | Cây sâu ít gặp; IT-015 kiểm tra cộng dồn cha/con. |
| TC-IT-RPT-017 | NOT RUN | IT-015 đại diện cộng dồn. |
| TC-IT-RPT-018 | NOT RUN | IT-015 đại diện cộng dồn. |
| TC-IT-RPT-019 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-020 | NOT RUN | Dữ liệu rỗng đã kiểm tra ở overview; chấp nhận rủi ro riêng danh mục. |
| TC-IT-RPT-021 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-022 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-023 | NOT RUN | Nhóm tháng chuyển ST/extended; chưa bao phủ backend. |
| TC-IT-RPT-024 | NOT RUN | Nhóm năm ít dùng; chấp nhận rủi ro. |
| TC-IT-RPT-025 | NOT RUN | Chuỗi ngày rỗng đã có IT-009. |
| TC-IT-RPT-026 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-027 | NOT RUN | Assertion đại diện PASS Run #11; Baseline ngày sai có thêm date_to; chưa đúng fixture chỉ date_from. |
| TC-IT-RPT-028 | NOT RUN | Ngày sai định dạng có IT-027; chấp nhận rủi ro ngày không tồn tại. |
| TC-IT-RPT-029 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-030 | NOT RUN | Mặc định ngày được dùng ở các ca cash-flow; không kiểm riêng số điểm. |
| TC-IT-RPT-031 | NOT RUN | Enum không hợp lệ; chấp nhận rủi ro riêng type. |
| TC-IT-RPT-032 | NOT RUN | Tương tự IT-031; chưa kiểm riêng. |
| TC-IT-RPT-033 | NOT RUN | Mặc định EXPENSE được dùng ở IT-059. |
| TC-IT-RPT-034 | NOT RUN | Biên dưới giới hạn; ưu tiên IT-036 và IT-001. |
| TC-IT-RPT-035 | NOT RUN | Biên đúng giới hạn; chấp nhận rủi ro từ chối nhầm. |
| TC-IT-RPT-036 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-037 | NOT RUN | UT-001 và các IT mặc định đại diện; không kiểm riêng toàn bộ expected. |
| TC-IT-RPT-038 | NOT RUN | Năm nhuận ít gặp; chấp nhận rủi ro. |
| TC-IT-RPT-039 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-040 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-041 | NOT RUN | Snapshot nguồn đã có IT-039; không kiểm riêng đổi kỳ. |
| TC-IT-RPT-042 | NOT RUN | IT-045 dùng kỳ giao nhau. |
| TC-IT-RPT-043 | NOT RUN | Ngân sách ngoài kỳ; chấp nhận rủi ro lọc riêng. |
| TC-IT-RPT-044 | NOT RUN | Ngân sách INACTIVE ít gặp; chấp nhận rủi ro. |
| TC-IT-RPT-045 | NOT RUN | Assertion đại diện PASS Run #11; Đã kiểm spent 700; chưa đối chiếu API chi tiết. |
| TC-IT-RPT-046 | NOT RUN | Assertion đại diện PASS Run #11; Đã kiểm saved/progress/status; chưa đối chiếu API chi tiết. |
| TC-IT-RPT-047 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-048 | NOT RUN | Đóng góp tương lai ít gặp; chấp nhận rủi ro. |
| TC-IT-RPT-049 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-050 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-051 | NOT RUN | Snapshot định kỳ đổi kỳ; chấp nhận rủi ro, IT-050 đại diện. |
| TC-IT-RPT-052 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-053 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-054 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-055 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-056 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-057 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-058 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-059 | PASS | Assertion thực thi PASS Run #11; chưa audit toàn bộ expected. |
| TC-IT-RPT-060 | NOT RUN | Chuỗi 7 ngày tương tự IT-009. |
| TC-IT-RPT-061 | NOT RUN | Chuỗi 30 ngày tương tự IT-009. |


### RPT — Tổng kết thực thi ưu tiên 24/12/2026

Run [#11](https://github.com/mpiceus/finmate/actions/runs/51519212615), build 022882b9da428755dc579b27bae30f2afa0d1f5a: 38 lượt PHPUnit, 33 pass, 5 fail, 185 assertions. 40 TC chọn, 27 không chọn; không đồng nhất lượt PHPUnit với TC. Kết quả PASS dưới đây là assertion đã chạy, không khẳng định bao phủ toàn bộ expected/điều kiện; chưa audit JUnit từng dòng. Bốn ca có thiếu assertion/khác fixture đã biết giữ NOT RUN cho toàn bộ thiết kế, dù assertion đại diện PASS. 4 defect Open, không sửa sản phẩm.

| TC | Defect |
|---|---|
| TC-IT-RPT-001, TC-IT-RPT-002 | DEF-RPT-001 |
| TC-IT-RPT-003 | DEF-RPT-002 |
| TC-IT-RPT-004 | DEF-RPT-003 |
| TC-IT-RPT-005 | DEF-RPT-004 |

Trạng thái chi tiết: [11-rpt-test-cases.md](11-rpt-test-cases.md#lựa-chọn-thực-thi-utit-core--risk-based--extended). Giữ nguyên coverage thiết kế 13 đầy đủ, 83 một phần, 18 chưa bao phủ; chưa tính coverage thực thi.


### Audit mã RTM

Đối chiếu hai chiều TC ↔ COND với 10a-test-conditions.md: 114 điều kiện nguồn, 114 dòng RTM, 67 mã TC có trạng thái. Bổ sung 8 ánh xạ thiếu (COND-RPT-011 → TC-UT-RPT-003; COND-RPT-011 → TC-UT-RPT-004; COND-RPT-041 → TC-UT-RPT-002; COND-RPT-042 → TC-UT-RPT-002; COND-RPT-043 → TC-UT-RPT-001; COND-RPT-043 → TC-UT-RPT-006; COND-RPT-044 → TC-UT-RPT-001; COND-RPT-044 → TC-UT-RPT-005); loại 0 ánh xạ không có trong thiết kế TC. Giữ nguyên mã điều kiện gốc (kể cả 96–99), không đổi expected. Cột kết quả TC không đại diện coverage thực thi; PASS theo assertion đã chạy. 
