# SAV — Thiết kế kiểm thử backend

[Chỉ mục](11-test-cases.md) · [Điều kiện](10a-test-conditions.md)

Core + Risk-based + Extended. Kết quả thực thi cập nhật theo CI; trạng thái từng TC bên dưới. Fixture độc lập, người dùng A/B, nguồn hoạt động thuộc A, danh mục chi hợp lệ, ngày nghiệp vụ cố định; mỗi request kiểm tra HTTP, response và DB. API gốc /api/v1/saving-goals; contribution/release/completion theo route sản phẩm. Không dùng lỗi validation thay cho rollback. Giá trị tiền dùng decimal. Các ca đồng thời cần DB thật hỗ trợ lock. Không sửa sản phẩm. Không cấp UT giả cho GoalPlanningService vì truy vấn ngân sách; tái sử dụng kiểm thử phân bổ BUD, ưu tiên IT cho công thức ngày tương lai.

## Test cases

| TC | Điều kiện | Yêu cầu | Dữ liệu | Bước | Expected | Kỹ thuật | Ưu tiên / loại | Kết quả |
|---|---|---|---|---|---|---|---|---|
| TC-IT-SAV-001 | COND-SAV-097, COND-SAV-194 | FR-SAV-10, BR-SAV-18, NFR-REL-06 | Ngày nghiệp vụ 01/12/2026; start 11/12; deadline 20/12; target 2000000; saved 0 | Tạo rồi GET summary | 10 ngày; daily 200000; không tính ngày trước start | EP/BVA/STT/WB | P2 / FUN | FAIL – DEF-SAV-001 |
| TC-IT-SAV-002 | COND-SAV-017, COND-SAV-098, COND-SAV-077 | FR-SAV-01, BR-SAV-02, DC-SAV-04, FR-SAV-10, BR-SAV-18, NFR-REL-06, FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12 | start=deadline=hôm nay; target 100 | Tạo rồi GET summary | 201; saved 0; days 1; daily 100 | EP/BVA/STT/WB | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-003 | COND-SAV-078, COND-SAV-079, COND-SAV-080, COND-SAV-102, COND-SAV-097 | FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, NFR-REL-06, FR-SAV-10, BR-SAV-18 | target 300; còn 3 ngày; góp 250, giải phóng 50 | GET summary | saved 200; remaining 100; progress 66.66%; daily 33.34 | EP/BVA/STT/WB | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-004 | COND-SAV-016, COND-SAV-099, COND-SAV-021 | FR-SAV-01, BR-SAV-02, DC-SAV-04, FR-SAV-10, BR-SAV-18, NFR-REL-06, DC-SAV-05 | target 1000; bỏ deadline và description | Tạo rồi GET summary | 201; daily null | EP/BVA/STT/WB | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-005 | COND-SAV-100, COND-SAV-104, COND-SAV-113 | FR-SAV-10, BR-SAV-18, NFR-REL-06, FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | target 1000; deadline hôm qua; saved 0 | GET summary | daily null; OVERDUE; kiểm tra trạng thái cảnh báo API | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-006 | COND-SAV-039, COND-SAV-044, COND-SAV-103 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02, FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | target 1000; deadline hôm qua; góp đủ 1000 | GET summary | IN_PROGRESS; TARGET_REACHED; không tự hoàn thành | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-007 | COND-SAV-043, COND-SAV-025, COND-SAV-046, COND-SAV-049, COND-SAV-053 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02, BR-SAV-06, DC-SAV-06, FR-SAV-03, BR-SAV-30, DC-SAV-08, DC-SAV-09, BR-SAV-32 | A current 1000; goal target 2000; góp 400 không ngày/note | GET account trước và sau POST contribution | Trước available 1000; sau current 1000 reserved 400 available 600; ngày nghiệp vụ; không TXN | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-008 | COND-SAV-037 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | A available 600; remaining target 1000 | Góp 600 | 201; available 0 | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-009 | COND-SAV-038 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | A available 600; remaining target 1000 | Góp 600.01 | Từ chối; số dư và lịch sử không đổi | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-010 | COND-SAV-040 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | A available 2000; remaining target 500 | Góp 500.01 | Từ chối; không đổi dữ liệu | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-011 | COND-SAV-028 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | Nguồn thuộc B; goal thuộc A | A góp 10 từ nguồn B | Từ chối; không đổi dữ liệu | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-012 | COND-SAV-029 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | Nguồn A INACTIVE | Góp 10 | Từ chối; không đổi dữ liệu | EP/BVA/STT/WB | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-013 | COND-SAV-045 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | goal target 1000; A available 2000 | Hai request góp 600 đồng thời, kết nối DB độc lập | Chỉ một thành công; saved 600 | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-014 | COND-SAV-045 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | Hai goal target 1000; chung A available 1000 | Hai request góp 600 đồng thời | Chỉ một thành công; reserved 600 | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-015 | COND-SAV-183, COND-SAV-184 | FR-SAV-02, FR-ACC-04, BR-SAV-33 | A current 1000; reserved 800 | Tạo chi hợp lệ 500; GET account | current 500; reserved 800; available -300; shortfall 300; khoản góp giữ nguyên | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-016 | COND-SAV-063, COND-SAV-064, COND-SAV-066, COND-SAV-068, COND-SAV-071, COND-SAV-072, COND-SAV-053 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02, FR-SAV-02, BR-SAV-30, BR-SAV-32, DC-SAV-08 | A current 1000; góp 500 | Giải phóng 200 rồi 300 không ngày | available 700 rồi 1000; current 1000; giữ khoản gốc 500; hai RELEASE cùng nguồn; ngày nghiệp vụ; không thu nhập | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-017 | COND-SAV-065, COND-SAV-067 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | Góp 500; đã release 200 | Release 300.01 | Từ chối; remaining 300; không ghi thêm | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-018 | COND-SAV-073 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | Góp 500 | Hai release 300 đồng thời | Chỉ một thành công; remaining 200 | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-019 | COND-SAV-068 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | Góp 500 từ A | Release 100 kèm account_id B | Từ chối; không đổi dữ liệu | EP/BVA/STT/WB | P1 / FUN | NOT RUN – biến thể nghiệp vụ chưa chọn trong phạm vi ưu tiên |
| TC-IT-SAV-020 | COND-SAV-188 | FR-SAV-03, BR-SAV-35 | Góp 500; release 100 | Release từ ID bản ghi RELEASE | Từ chối; không đổi dữ liệu | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-021 | COND-SAV-189 | FR-SAV-03, BR-SAV-35 | Hai goal cùng chủ; góp 500 vào G1 | Release ID khoản G1 qua G2 | Từ chối; không đổi dữ liệu | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-022 | COND-SAV-047, COND-SAV-050, COND-SAV-054, COND-SAV-055 | FR-SAV-02, FR-SAV-03, BR-SAV-30, DC-SAV-08, DC-SAV-09, BR-SAV-32 | A current 1000; ngày nghiệp vụ 01/12; góp 400 ngày 03/12 note abc | Release 100 ngày 04/12 note xyz; GET account ngay | reserved 300; available 700; ngày/note giữ đúng; hiệu lực ngay | EP/BVA/STT/WB | P1 / FUN | NOT RUN – biến thể nghiệp vụ chưa chọn trong phạm vi ưu tiên |
| TC-IT-SAV-023 | COND-SAV-074, COND-SAV-075, COND-SAV-191 | FR-SAV-04, BR-SAV-31 | Góp 500 ngày 01/12; hai release 100 cùng ngày 02/12 | GET contributions | Giữ gốc; hai release liên kết đúng; thứ tự ngày rồi ID | EP/BVA/STT/WB | P1 / FUN | NOT RUN – biến thể nghiệp vụ chưa chọn trong phạm vi ưu tiên |
| TC-IT-SAV-024 | COND-SAV-119 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | target 1000; saved 999.99 | POST completion chi 500 | Từ chối; IN_PROGRESS; không TXN | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-025 | COND-SAV-120, COND-SAV-123, COND-SAV-125, COND-SAV-133, COND-SAV-137, COND-SAV-149, COND-SAV-152, COND-SAV-081, COND-SAV-101 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07, DC-SAV-14, DC-SAV-15, DC-SAV-17, DC-SAV-18, FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, NFR-REL-06, FR-SAV-10, BR-SAV-18 | A current 1500; target=saved 1000; danh mục chi hợp lệ | Complete chi 1000, bỏ date/note; GET summary/account | 201; COMPLETED; current 500; reserved 0; saved/remaining 0; progress 100; daily null; một TXN | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-026 | COND-SAV-126 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | A current 1500; target=saved 1000 | Complete chi 700 | current 800; reserved 0; một TXN 700; COMPLETED | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-027 | COND-SAV-124, COND-SAV-128 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | A/B current 1000 mỗi nguồn; reserved 600/400 | Complete chi A500 B300 | current A500 B700; reserved cả hai 0; hai TXN | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-028 | COND-SAV-127 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | A reserved 600; B reserved 400; goal đủ 1000 | Complete hai chi A400 và A200.01 | Từ chối; không TXN; reserved giữ nguyên | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-029 | COND-SAV-129, COND-SAV-187 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | goal đã complete chi 700; lưu ID TXN | Gửi lại payload cũ rồi payload hợp lệ chi 600 | 200; trả ID cũ; không ghi thêm TXN/release | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-030 | COND-SAV-130 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | goal đủ 1000; A reserved 1000 | Hai completion chi 700 đồng thời | Một bộ TXN duy nhất; cả response thành công trả cùng ID; reserved 0 | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-031 | COND-SAV-131 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | goal đủ 1000; hai chi 400/300 | Dùng fault injection test-only tại ghi TXN thứ hai sau khi xác nhận TXN đầu đã ghi trong transaction | Lỗi; rollback cả hai TXN, số dư, release, trạng thái; nếu không chứng minh điểm lỗi thì BLOCKED | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-032 | COND-SAV-132 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | goal đủ 1000; chi 700 | Inject lỗi test-only khi ghi release sau khi TXN đã ghi | Rollback toàn bộ; IN_PROGRESS; reserved 1000; số dư gốc | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-033 | COND-SAV-193, COND-SAV-150, COND-SAV-153 | FR-SAV-14, BR-SAV-23, BR-TXN-14, BR-TXN-25, NFR-REL-07, DC-SAV-17, DC-SAV-18 | A current 1500; reserved 1000; ngày nghiệp vụ 01/12 | Complete chi 700 ngày 03/12 note abc; kiểm tra trước và sau ngày hiệu lực | COMPLETED ngay; reserved 0; current 1500 trước hiệu lực, 800 khi hiệu lực; note đúng | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-034 | COND-SAV-192 | FR-SAV-14, BR-SAV-21 | goal CANCELLED | Complete với payload hợp lệ | Từ chối; không TXN | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-035 | COND-SAV-092, COND-SAV-093, COND-SAV-094, COND-SAV-096, COND-SAV-101 | FR-SAV-09, BR-SAV-24, BR-SAV-28, NFR-REL-02, FR-SAV-10, BR-SAV-18, NFR-REL-06 | A/B reserved 600/400; current mỗi nguồn 1000 | DELETE goal hai lần; GET summary/account | CANCELLED; reserved 0 từng nguồn; current không đổi; không thu nhập; không release trùng; daily null | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-036 | COND-SAV-095 | FR-SAV-09, BR-SAV-24, BR-SAV-28, NFR-REL-02 | goal COMPLETED | DELETE goal | Từ chối; không đổi dữ liệu | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-037 | COND-SAV-086, COND-SAV-087 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | target 1000 saved 600 | PATCH name mới và target 1200 | Tên mới; target 1200; progress 50% | EP/BVA/STT/WB | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-038 | COND-SAV-088 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | target 1000 saved 600 | PATCH target 600 | Thành công; remaining 0; vẫn IN_PROGRESS | EP/BVA/STT/WB | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-039 | COND-SAV-089 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | target 1000 saved 600 | PATCH target 599.99 | Từ chối; target 1000 | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-040 | COND-SAV-090 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | goal COMPLETED | PATCH name hợp lệ | Từ chối; không đổi | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-041 | COND-SAV-091 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | goal CANCELLED | PATCH name hợp lệ | Từ chối; không đổi | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-042 | COND-SAV-105, COND-SAV-114, COND-SAV-185 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20, FR-SAV-01, BR-SAV-34 | Ngân sách limit 1000; goal phân bổ 1200 | Tạo goal rồi GET summary | Tạo thành công; NOT_FEASIBLE | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-043 | COND-SAV-106, COND-SAV-115 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | Ngân sách limit 1000; spent 500; allocation 600 | GET summary | AT_RISK | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-044 | COND-SAV-107 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | limit 1000; spent 0; allocation 1000 | GET summary | ON_TRACK; không cảnh báo do bằng biên | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-045 | COND-SAV-108 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | Hai ngân sách giao kỳ: một AT_RISK, một NOT_FEASIBLE | GET summary | NOT_FEASIBLE | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-046 | COND-SAV-109 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | Hai ngân sách giao kỳ: một ON_TRACK, một AT_RISK | GET summary | AT_RISK | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-047 | COND-SAV-110 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | goal chưa đủ; không có ngân sách giao kỳ | GET summary/forecast | Không khẳng định khả thi dòng tiền tương lai | EP/BVA/STT/WB | P1 / FUN | NOT RUN – biến thể nghiệp vụ chưa chọn trong phạm vi ưu tiên |
| TC-IT-SAV-048 | COND-SAV-186 | FR-SAV-08, BR-SAV-34 | goal active; ngân sách limit 1000 | PATCH target để allocation 1200 | Thành công; NOT_FEASIBLE | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-049 | COND-SAV-190 | FR-SAV-11, FR-BUD-12, BR-SAV-19, BR-BUD-16 | goal có allocation tương lai | Cancel rồi kiểm tra budget summary; fixture độc lập complete rồi kiểm tra | Cả hai không còn phân bổ tương lai; lịch sử giữ nguyên | EP/BVA/STT/WB | P1 / FUN | PARTIAL – đã chạy kiểm tra liên quan; chưa đủ toàn bộ expected/fixture |
| TC-IT-SAV-050 | COND-SAV-083, COND-SAV-156, COND-SAV-162 | FR-SAV-06, FR-SAV-07, BR-SAV-03, NFR-SEC-02, DC-COM-04, DC-COM-05 | A có 5 goal; B có 2 | GET list A không tham số | Chỉ 5 goal A; mặc định page 1 | EP/BVA/STT/WB | P1 / FUN | NOT RUN – biến thể nghiệp vụ chưa chọn trong phạm vi ưu tiên |
| TC-IT-SAV-051 | COND-SAV-157, COND-SAV-171, COND-SAV-172 | FR-SAV-06, DC-COM-04, DC-COM-05 | A có 5 goal; B có 2 | GET page 1,2,3,4 per_page 2, sort goal_id | 2,2,1,0; không trùng, không có goal B | EP/BVA/STT/WB | P2 / FUN | NOT RUN – biến thể nghiệp vụ chưa chọn trong phạm vi ưu tiên |
| TC-IT-SAV-052 | COND-SAV-084 | FR-SAV-06, FR-SAV-07, BR-SAV-03, NFR-SEC-02 | A có G1 và G2 khác tên/target | GET G1 | Đúng ID, tên, target, trạng thái G1 | EP/BVA/STT/WB | P2 / FUN | NOT RUN – biến thể nghiệp vụ chưa chọn trong phạm vi ưu tiên |
| TC-IT-SAV-053 | COND-SAV-085 | FR-SAV-06, FR-SAV-07, BR-SAV-03, NFR-SEC-02 | G thuộc B | A GET detail G | 404; không lộ dữ liệu | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-054 | COND-SAV-076 | FR-SAV-04, BR-SAV-31 | G thuộc B | A GET contributions G | 404; không lộ lịch sử | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-055 | COND-SAV-041 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | goal COMPLETED | POST contribution hợp lệ | Từ chối; không đổi | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-056 | COND-SAV-042 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | goal CANCELLED | POST contribution hợp lệ | Từ chối; không đổi | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-057 | COND-SAV-069 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | goal COMPLETED; có khoản góp gốc | POST release hợp lệ | Từ chối; không đổi | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-058 | COND-SAV-070 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | goal CANCELLED; có khoản góp gốc | POST release hợp lệ | Từ chối; không đổi | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-059 | COND-SAV-180 | FR-SAV-06, NFR-SEC-01, NFR-SEC-05 | Không token | GET list | 401 | EP/BVA/STT/WB | P1 / SEC | PASS (method; oracle cần audit) |
| TC-IT-SAV-060 | COND-SAV-181 | FR-SAV-06, NFR-SEC-01, NFR-SEC-05 | Token sai | GET list | 401 | EP/BVA/STT/WB | P1 / SEC | PASS (method; oracle cần audit) |
| TC-IT-SAV-061 | COND-SAV-182 | FR-SAV-06, NFR-SEC-01, NFR-SEC-05 | Token đã thu hồi | GET list | 401 | EP/BVA/STT/WB | P1 / SEC | PASS (method; oracle cần audit) |
| TC-IT-SAV-062 | COND-SAV-043 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | A current 1000; G1/G2 target 1000 | Góp G1 200, G2 300; GET account | reserved 500; available 500; current 1000 | EP/BVA/STT/WB | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-063 | COND-SAV-001 | FR-SAV-01, DC-SAV-01 | Tên mục tiêu: 1 ký tự | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-064 | COND-SAV-002 | FR-SAV-01, DC-SAV-01 | Tên mục tiêu: 100 ký tự | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-065 | COND-SAV-003 | FR-SAV-01, DC-SAV-01 | Tên mục tiêu: thiếu | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-066 | COND-SAV-004 | FR-SAV-01, DC-SAV-01 | Tên mục tiêu: rỗng | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-067 | COND-SAV-005 | FR-SAV-01, DC-SAV-01 | Tên mục tiêu: 101 ký tự | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-068 | COND-SAV-006 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | Số tiền mục tiêu: 0.01 | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-069 | COND-SAV-007 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | Số tiền mục tiêu: 9999999999999.99 | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-070 | COND-SAV-008 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | Số tiền mục tiêu: 0 | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-071 | COND-SAV-009 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | Số tiền mục tiêu: -1 | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-072 | COND-SAV-010 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | Số tiền mục tiêu: 0.001 | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-073 | COND-SAV-011 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | Số tiền mục tiêu: 10000000000000 | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-074 | COND-SAV-012 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | Số tiền mục tiêu: thiếu | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-075 | COND-SAV-013 | FR-SAV-01, DC-SAV-03 | Ngày bắt đầu: ngày hợp lệ | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-076 | COND-SAV-014 | FR-SAV-01, DC-SAV-03 | Ngày bắt đầu: thiếu | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-077 | COND-SAV-015 | FR-SAV-01, DC-SAV-03 | Ngày bắt đầu: sai định dạng | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-078 | COND-SAV-018 | FR-SAV-01, BR-SAV-02, DC-SAV-04 | Hạn mục tiêu: sau ngày bắt đầu | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-079 | COND-SAV-019 | FR-SAV-01, BR-SAV-02, DC-SAV-04 | Hạn mục tiêu: trước ngày bắt đầu | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-080 | COND-SAV-020 | FR-SAV-01, BR-SAV-02, DC-SAV-04 | Hạn mục tiêu: sai định dạng | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-081 | COND-SAV-022 | FR-SAV-01, DC-SAV-05 | Mô tả: chuỗi | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-082 | COND-SAV-023 | FR-SAV-01, DC-SAV-05 | Mô tả: số | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-083 | COND-SAV-026 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | Nguồn đóng góp: thiếu | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-084 | COND-SAV-027 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | Nguồn đóng góp: 0 | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-085 | COND-SAV-030 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | Số tiền đóng góp: 0.01 | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-086 | COND-SAV-031 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | Số tiền đóng góp: 9999999999999.99; fixture nguồn và target đủ đúng giá trị tối đa, không có ngân sách | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-087 | COND-SAV-032 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | Số tiền đóng góp: thiếu | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-088 | COND-SAV-033 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | Số tiền đóng góp: 0 | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-089 | COND-SAV-034 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | Số tiền đóng góp: -1 | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-090 | COND-SAV-035 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | Số tiền đóng góp: 0.001 | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-091 | COND-SAV-036 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | Số tiền đóng góp: 10000000000000 | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-092 | COND-SAV-048 | FR-SAV-02, FR-SAV-03, BR-SAV-30, DC-SAV-08 | Ngày tích lũy: sai định dạng | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-093 | COND-SAV-051 | FR-SAV-02, FR-SAV-03, DC-SAV-09 | Ghi chú tích lũy: số | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-094 | COND-SAV-056 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | Số tiền giải phóng: 0.01 | POST release; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-095 | COND-SAV-057 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | Số tiền giải phóng: 9999999999999.99; fixture nguồn và target đủ đúng giá trị tối đa, không có ngân sách | POST release; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-096 | COND-SAV-058 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | Số tiền giải phóng: thiếu | POST release; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-097 | COND-SAV-059 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | Số tiền giải phóng: 0 | POST release; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-098 | COND-SAV-060 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | Số tiền giải phóng: -1 | POST release; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-099 | COND-SAV-061 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | Số tiền giải phóng: 0.001 | POST release; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-100 | COND-SAV-062 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | Số tiền giải phóng: 10000000000000 | POST release; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-101 | COND-SAV-121 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | Bỏ expenses | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-102 | COND-SAV-122 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | expenses=[] | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-103 | COND-SAV-134 | FR-SAV-14, DC-SAV-14 | Nguồn chi hoàn thành: thiếu | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-104 | COND-SAV-135 | FR-SAV-14, DC-SAV-14 | Nguồn chi hoàn thành: 0 | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-105 | COND-SAV-136 | FR-SAV-14, DC-SAV-14 | Nguồn chi hoàn thành: khác chủ | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-106 | COND-SAV-138 | FR-SAV-14, DC-SAV-15 | Danh mục chi hoàn thành: thiếu | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-107 | COND-SAV-139 | FR-SAV-14, DC-SAV-15 | Danh mục chi hoàn thành: 0 | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-108 | COND-SAV-140 | FR-SAV-14, DC-SAV-15 | Danh mục chi hoàn thành: khác chủ | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | PASS (method; oracle cần audit) |
| TC-IT-SAV-109 | COND-SAV-141 | FR-SAV-14, DC-SAV-15 | Danh mục chi hoàn thành: sai loại | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-110 | COND-SAV-142 | FR-SAV-14, DC-SAV-16 | Số tiền chi hoàn thành: 0.01 | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-111 | COND-SAV-143 | FR-SAV-14, DC-SAV-16 | Số tiền chi hoàn thành: 9999999999999.99; fixture nguồn và target đủ đúng giá trị tối đa, không có ngân sách | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-112 | COND-SAV-144 | FR-SAV-14, DC-SAV-16 | Số tiền chi hoàn thành: thiếu | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-113 | COND-SAV-145 | FR-SAV-14, DC-SAV-16 | Số tiền chi hoàn thành: 0 | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-114 | COND-SAV-146 | FR-SAV-14, DC-SAV-16 | Số tiền chi hoàn thành: -1 | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-115 | COND-SAV-147 | FR-SAV-14, DC-SAV-16 | Số tiền chi hoàn thành: 0.001 | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-116 | COND-SAV-148 | FR-SAV-14, DC-SAV-16 | Số tiền chi hoàn thành: 10000000000000 | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-117 | COND-SAV-151 | FR-SAV-14, DC-SAV-17 | Ngày chi hoàn thành: sai định dạng | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-118 | COND-SAV-154 | FR-SAV-14, DC-SAV-18 | Ghi chú chi hoàn thành: số | POST completion; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-119 | COND-SAV-158 | FR-SAV-06, DC-COM-04 | page: 0 | GET list; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-120 | COND-SAV-160 | FR-SAV-06, DC-COM-04 | page: 1.5 | GET list; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-121 | COND-SAV-163 | FR-SAV-06, DC-COM-05 | per_page: 1 | GET list; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-122 | COND-SAV-165 | FR-SAV-06, DC-COM-05 | per_page: 100 | GET list; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Chấp nhận; lưu/trả đúng giá trị; kiểm tra DB và bất biến tài chính | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-123 | COND-SAV-166 | FR-SAV-06, DC-COM-05 | per_page: 0 | GET list; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-124 | COND-SAV-168 | FR-SAV-06, DC-COM-05 | per_page: 101 | GET list; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-125 | COND-SAV-169 | FR-SAV-06, DC-COM-05 | per_page: 1.5 | GET list; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-126 | COND-SAV-173 | FR-SAV-01, DC-COM-02, NFR-SEC-06 | user_id=B | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-127 | COND-SAV-174 | FR-SAV-01, DC-COM-06, NFR-SEC-06 | status=COMPLETED | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-128 | COND-SAV-175 | FR-SAV-01, DC-COM-03, NFR-SEC-06 | goal_id=999 | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P2 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-129 | COND-SAV-176 | FR-SAV-01, DC-COM-07, NFR-SEC-06 | saved_amount=100 | POST goal; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-130 | COND-SAV-177 | FR-SAV-02, DC-COM-07 | entry_type=RELEASE | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-131 | COND-SAV-178 | FR-SAV-02, DC-COM-07 | source_contribution_id=999 | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |
| TC-IT-SAV-132 | COND-SAV-179 | FR-SAV-02, DC-COM-07 | goal_id=999 | POST contribution; chỉ thay trường đang kiểm tra trên fixture hợp lệ; đối chiếu response/DB | Từ chối; không đổi goal, lịch sử, giao dịch và số dư | EP/BVA | P1 / FUN | NOT RUN – biến thể validation chưa chọn; ưu tiên biên tiền và quyền sở hữu |

## RTM SAV

| Điều kiện | Yêu cầu | TC | Bao phủ | Lý do |
|---|---|---|---|---|
| COND-SAV-001 | FR-SAV-01, DC-SAV-01 | TC-IT-SAV-063 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-002 | FR-SAV-01, DC-SAV-01 | TC-IT-SAV-064 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-003 | FR-SAV-01, DC-SAV-01 | TC-IT-SAV-065 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-004 | FR-SAV-01, DC-SAV-01 | TC-IT-SAV-066 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-005 | FR-SAV-01, DC-SAV-01 | TC-IT-SAV-067 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-006 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | TC-IT-SAV-068 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-007 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | TC-IT-SAV-069 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-008 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | TC-IT-SAV-070 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-009 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | TC-IT-SAV-071 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-010 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | TC-IT-SAV-072 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-011 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | TC-IT-SAV-073 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-012 | FR-SAV-01, BR-SAV-01, DC-SAV-02 | TC-IT-SAV-074 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-013 | FR-SAV-01, DC-SAV-03 | TC-IT-SAV-075 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-014 | FR-SAV-01, DC-SAV-03 | TC-IT-SAV-076 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-015 | FR-SAV-01, DC-SAV-03 | TC-IT-SAV-077 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-016 | FR-SAV-01, BR-SAV-02, DC-SAV-04 | TC-IT-SAV-004 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-017 | FR-SAV-01, BR-SAV-02, DC-SAV-04 | TC-IT-SAV-002 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-018 | FR-SAV-01, BR-SAV-02, DC-SAV-04 | TC-IT-SAV-078 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-019 | FR-SAV-01, BR-SAV-02, DC-SAV-04 | TC-IT-SAV-079 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-020 | FR-SAV-01, BR-SAV-02, DC-SAV-04 | TC-IT-SAV-080 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-021 | FR-SAV-01, DC-SAV-05 | TC-IT-SAV-004 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-022 | FR-SAV-01, DC-SAV-05 | TC-IT-SAV-081 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-023 | FR-SAV-01, DC-SAV-05 | TC-IT-SAV-082 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-024 | FR-SAV-01, DC-SAV-05 | — | Chưa bao phủ | NC-05: biến thể tương đương ít rủi ro |
| COND-SAV-025 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | TC-IT-SAV-007 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-026 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | TC-IT-SAV-083 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-027 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | TC-IT-SAV-084 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-028 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | TC-IT-SAV-011 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-029 | FR-SAV-02, BR-SAV-06, DC-SAV-06 | TC-IT-SAV-012 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-030 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | TC-IT-SAV-085 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-031 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | TC-IT-SAV-086 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-032 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | TC-IT-SAV-087 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-033 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | TC-IT-SAV-088 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-034 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | TC-IT-SAV-089 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-035 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | TC-IT-SAV-090 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-036 | FR-SAV-02, BR-SAV-04, DC-SAV-07 | TC-IT-SAV-091 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-037 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-008 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-038 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-009 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-039 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-006 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-040 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-010 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-041 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-055 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-042 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-056 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-043 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-007, TC-IT-SAV-062 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-044 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-006 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-045 | FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, NFR-REL-02 | TC-IT-SAV-013, TC-IT-SAV-014 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-046 | FR-SAV-02, FR-SAV-03, BR-SAV-30, DC-SAV-08 | TC-IT-SAV-007 | Một phần | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-047 | FR-SAV-02, FR-SAV-03, BR-SAV-30, DC-SAV-08 | TC-IT-SAV-022 | Một phần | NOT RUN |
| COND-SAV-048 | FR-SAV-02, FR-SAV-03, BR-SAV-30, DC-SAV-08 | TC-IT-SAV-092 | Một phần | NOT RUN |
| COND-SAV-049 | FR-SAV-02, FR-SAV-03, DC-SAV-09 | TC-IT-SAV-007 | Một phần | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-050 | FR-SAV-02, FR-SAV-03, DC-SAV-09 | TC-IT-SAV-022 | Một phần | NOT RUN |
| COND-SAV-051 | FR-SAV-02, FR-SAV-03, DC-SAV-09 | TC-IT-SAV-093 | Một phần | NOT RUN |
| COND-SAV-052 | FR-SAV-02, FR-SAV-03, DC-SAV-09 | — | Chưa bao phủ | NC-05: biến thể tương đương ít rủi ro |
| COND-SAV-053 | FR-SAV-02, FR-SAV-03, BR-SAV-30, BR-SAV-32, DC-SAV-08 | TC-IT-SAV-007, TC-IT-SAV-016 | Một phần | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-054 | FR-SAV-02, FR-SAV-03, BR-SAV-30, BR-SAV-32, DC-SAV-08 | TC-IT-SAV-022 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-055 | FR-SAV-02, FR-SAV-03, BR-SAV-30, BR-SAV-32, DC-SAV-08 | TC-IT-SAV-022 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-056 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | TC-IT-SAV-094 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-057 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | TC-IT-SAV-095 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-058 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | TC-IT-SAV-096 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-059 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | TC-IT-SAV-097 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-060 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | TC-IT-SAV-098 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-061 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | TC-IT-SAV-099 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-062 | FR-SAV-03, BR-SAV-11, DC-SAV-10 | TC-IT-SAV-100 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-063 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-016 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-064 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-016 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-065 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-017 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-066 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-016 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-067 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-017 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-068 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-016, TC-IT-SAV-019 | Một phần | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-069 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-057 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-070 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-058 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-071 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-016 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-072 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-016 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-073 | FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, NFR-REL-02 | TC-IT-SAV-018 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-074 | FR-SAV-04, BR-SAV-31 | TC-IT-SAV-023 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-075 | FR-SAV-04, BR-SAV-31 | TC-IT-SAV-023 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-076 | FR-SAV-04, BR-SAV-31 | TC-IT-SAV-054 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-077 | FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, NFR-REL-06 | TC-IT-SAV-002 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-078 | FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, NFR-REL-06 | TC-IT-SAV-003 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-079 | FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, NFR-REL-06 | TC-IT-SAV-003 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-080 | FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, NFR-REL-06 | TC-IT-SAV-003 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-081 | FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, NFR-REL-06 | TC-IT-SAV-025 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-082 | FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, NFR-REL-06 | TC-IT-SAV-129 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-083 | FR-SAV-06, FR-SAV-07, BR-SAV-03, NFR-SEC-02 | TC-IT-SAV-050 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-084 | FR-SAV-06, FR-SAV-07, BR-SAV-03, NFR-SEC-02 | TC-IT-SAV-052 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-085 | FR-SAV-06, FR-SAV-07, BR-SAV-03, NFR-SEC-02 | TC-IT-SAV-053 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-086 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | TC-IT-SAV-037 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-087 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | TC-IT-SAV-037 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-088 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | TC-IT-SAV-038 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-089 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | TC-IT-SAV-039 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-090 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | TC-IT-SAV-040 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-091 | FR-SAV-08, BR-SAV-16, BR-SAV-17 | TC-IT-SAV-041 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-092 | FR-SAV-09, BR-SAV-24, BR-SAV-28, NFR-REL-02 | TC-IT-SAV-035 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-093 | FR-SAV-09, BR-SAV-24, BR-SAV-28, NFR-REL-02 | TC-IT-SAV-035 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-094 | FR-SAV-09, BR-SAV-24, BR-SAV-28, NFR-REL-02 | TC-IT-SAV-035 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-095 | FR-SAV-09, BR-SAV-24, BR-SAV-28, NFR-REL-02 | TC-IT-SAV-036 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-096 | FR-SAV-09, BR-SAV-24, BR-SAV-28, NFR-REL-02 | TC-IT-SAV-035 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-097 | FR-SAV-10, BR-SAV-18, NFR-REL-06 | TC-IT-SAV-001, TC-IT-SAV-003 | Một phần | FAIL – DEF-SAV-001 |
| COND-SAV-098 | FR-SAV-10, BR-SAV-18, NFR-REL-06 | TC-IT-SAV-002 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-099 | FR-SAV-10, BR-SAV-18, NFR-REL-06 | TC-IT-SAV-004 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-100 | FR-SAV-10, BR-SAV-18, NFR-REL-06 | TC-IT-SAV-005 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-101 | FR-SAV-10, BR-SAV-18, NFR-REL-06 | TC-IT-SAV-025, TC-IT-SAV-035 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-102 | FR-SAV-10, BR-SAV-18, NFR-REL-06 | TC-IT-SAV-003 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-103 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-006 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-104 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-005 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-105 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-042 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-106 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-043 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-107 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-044 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-108 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-045 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-109 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-046 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-110 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-047 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-111 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | — | Chưa bao phủ | NC-03: chưa triển khai |
| COND-SAV-112 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | — | Chưa bao phủ | NC-03: chưa triển khai |
| COND-SAV-113 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-005 | Một phần | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-114 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-042 | Một phần | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-115 | FR-SAV-11, FR-SAV-12, BR-SAV-19, BR-SAV-20 | TC-IT-SAV-043 | Một phần | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-116 | FR-SAV-13, BR-SAV-19, BR-SAV-20 | — | Chưa bao phủ | Chuyển ST; chưa xác minh triển khai đề xuất |
| COND-SAV-117 | FR-SAV-13, BR-SAV-19, BR-SAV-20 | — | Chưa bao phủ | Chuyển ST; chưa xác minh triển khai đề xuất |
| COND-SAV-118 | FR-SAV-13, BR-SAV-19, BR-SAV-20 | — | Chưa bao phủ | Chuyển ST; chưa xác minh triển khai đề xuất |
| COND-SAV-119 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-024 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-120 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-025 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-121 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-101 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-122 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-102 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-123 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-025 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-124 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-027 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-125 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-025 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-126 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-026 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-127 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-028 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-128 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-027 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-129 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-029 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-130 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-030 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-131 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-031 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-132 | FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, NFR-REL-07 | TC-IT-SAV-032 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-133 | FR-SAV-14, DC-SAV-14 | TC-IT-SAV-025 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-134 | FR-SAV-14, DC-SAV-14 | TC-IT-SAV-103 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-135 | FR-SAV-14, DC-SAV-14 | TC-IT-SAV-104 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-136 | FR-SAV-14, DC-SAV-14 | TC-IT-SAV-105 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-137 | FR-SAV-14, DC-SAV-15 | TC-IT-SAV-025 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-138 | FR-SAV-14, DC-SAV-15 | TC-IT-SAV-106 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-139 | FR-SAV-14, DC-SAV-15 | TC-IT-SAV-107 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-140 | FR-SAV-14, DC-SAV-15 | TC-IT-SAV-108 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-141 | FR-SAV-14, DC-SAV-15 | TC-IT-SAV-109 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-142 | FR-SAV-14, DC-SAV-16 | TC-IT-SAV-110 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-143 | FR-SAV-14, DC-SAV-16 | TC-IT-SAV-111 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-144 | FR-SAV-14, DC-SAV-16 | TC-IT-SAV-112 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-145 | FR-SAV-14, DC-SAV-16 | TC-IT-SAV-113 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-146 | FR-SAV-14, DC-SAV-16 | TC-IT-SAV-114 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-147 | FR-SAV-14, DC-SAV-16 | TC-IT-SAV-115 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-148 | FR-SAV-14, DC-SAV-16 | TC-IT-SAV-116 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-149 | FR-SAV-14, DC-SAV-17 | TC-IT-SAV-025 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-150 | FR-SAV-14, DC-SAV-17 | TC-IT-SAV-033 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-151 | FR-SAV-14, DC-SAV-17 | TC-IT-SAV-117 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-152 | FR-SAV-14, DC-SAV-18 | TC-IT-SAV-025 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-153 | FR-SAV-14, DC-SAV-18 | TC-IT-SAV-033 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-154 | FR-SAV-14, DC-SAV-18 | TC-IT-SAV-118 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-155 | FR-SAV-14, DC-SAV-18 | — | Chưa bao phủ | NC-05: biến thể tương đương ít rủi ro |
| COND-SAV-156 | FR-SAV-06, DC-COM-04 | TC-IT-SAV-050 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-157 | FR-SAV-06, DC-COM-04 | TC-IT-SAV-051 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-158 | FR-SAV-06, DC-COM-04 | TC-IT-SAV-119 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-159 | FR-SAV-06, DC-COM-04 | — | Chưa bao phủ | NC-05: biến thể tương đương ít rủi ro |
| COND-SAV-160 | FR-SAV-06, DC-COM-04 | TC-IT-SAV-120 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-161 | FR-SAV-06, DC-COM-04 | — | Chưa bao phủ | NC-05: biến thể tương đương ít rủi ro |
| COND-SAV-162 | FR-SAV-06, DC-COM-05 | TC-IT-SAV-050 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-163 | FR-SAV-06, DC-COM-05 | TC-IT-SAV-121 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-164 | FR-SAV-06, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể tương đương ít rủi ro |
| COND-SAV-165 | FR-SAV-06, DC-COM-05 | TC-IT-SAV-122 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-166 | FR-SAV-06, DC-COM-05 | TC-IT-SAV-123 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-167 | FR-SAV-06, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể tương đương ít rủi ro |
| COND-SAV-168 | FR-SAV-06, DC-COM-05 | TC-IT-SAV-124 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-169 | FR-SAV-06, DC-COM-05 | TC-IT-SAV-125 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-170 | FR-SAV-06, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể tương đương ít rủi ro |
| COND-SAV-171 | FR-SAV-06, DC-COM-04, DC-COM-05 | TC-IT-SAV-051 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-172 | FR-SAV-06, DC-COM-04, DC-COM-05 | TC-IT-SAV-051 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-173 | FR-SAV-01, DC-COM-02, NFR-SEC-06 | TC-IT-SAV-126 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-174 | FR-SAV-01, DC-COM-06, NFR-SEC-06 | TC-IT-SAV-127 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-175 | FR-SAV-01, DC-COM-03, NFR-SEC-06 | TC-IT-SAV-128 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-176 | FR-SAV-01, DC-COM-07, NFR-SEC-06 | TC-IT-SAV-129 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-177 | FR-SAV-02, DC-COM-07 | TC-IT-SAV-130 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-178 | FR-SAV-02, DC-COM-07 | TC-IT-SAV-131 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-179 | FR-SAV-02, DC-COM-07 | TC-IT-SAV-132 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-180 | FR-SAV-06, NFR-SEC-01, NFR-SEC-05 | TC-IT-SAV-059 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-181 | FR-SAV-06, NFR-SEC-01, NFR-SEC-05 | TC-IT-SAV-060 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-182 | FR-SAV-06, NFR-SEC-01, NFR-SEC-05 | TC-IT-SAV-061 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-183 | FR-SAV-02, FR-ACC-04, BR-SAV-33 | TC-IT-SAV-015 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-184 | FR-ACC-04, FR-SAV-02, BR-SAV-33 | TC-IT-SAV-015 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-185 | FR-SAV-01, BR-SAV-34 | TC-IT-SAV-042 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-186 | FR-SAV-08, BR-SAV-34 | TC-IT-SAV-048 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-187 | FR-SAV-14, BR-SAV-27 | TC-IT-SAV-029 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-188 | FR-SAV-03, BR-SAV-35 | TC-IT-SAV-020 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-189 | FR-SAV-03, BR-SAV-35 | TC-IT-SAV-021 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-190 | FR-SAV-11, FR-BUD-12, BR-SAV-19, BR-BUD-16 | TC-IT-SAV-049 | Một phần | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-191 | FR-SAV-04, BR-SAV-31 | TC-IT-SAV-023 | Đầy đủ thiết kế | NOT RUN |
| COND-SAV-192 | FR-SAV-14, BR-SAV-21 | TC-IT-SAV-034 | Đầy đủ thiết kế | Có minh chứng PASS method; chưa chốt coverage điều kiện |
| COND-SAV-193 | FR-SAV-14, BR-SAV-23, BR-TXN-14, BR-TXN-25, NFR-REL-07 | TC-IT-SAV-033 | Đầy đủ thiết kế | PARTIAL – có minh chứng thực thi; chưa đủ oracle/biến thể |
| COND-SAV-194 | FR-SAV-10, BR-SAV-18, NFR-REL-06 | TC-IT-SAV-001 | Đầy đủ thiết kế | FAIL – DEF-SAV-001 |

## Liên nhóm

ACC-059/060: TC-IT-SAV-007; ACC-061: TC-IT-SAV-016; ACC-062: TC-IT-SAV-062. TXN-056 tái sử dụng kiểm tra hủy giao dịch hoàn thành; BUD-083–086 tham chiếu phân bổ, không tính thêm coverage SAV khi chưa đối chiếu assertion.

## Tổng hợp

132 IT, 0 UT mới; 194 điều kiện, 168 đầy đủ thiết kế, 13 một phần, 13 chưa bao phủ. Đã thực thi 62 method, 61 PASS, 1 FAIL; không phải code coverage. Cần audit oracle và fixture trước chạy, đặc biệt ca validation sinh từ điều kiện và rollback.


## Kết quả thực thi đợt 1 (24/12/2026)

Build 0d884f0281e1ded26a8a22916ab447611adadc63; [CI run 51521411194](https://github.com/mpiceus/finmate/actions/runs/51521411194). 35 method API (34 PASS, 1 FAIL), 4 method đồng thời PASS; 305 assertions. Tỷ lệ PASS method 97,44%, không phải tỷ lệ TC/điều kiện. Các nhãn PASS theo method còn cần audit đầy đủ oracle; PARTIAL không tính PASS TC. Các ca chưa chọn không đồng nghĩa không quan trọng. Bốn ca đồng thời có request overlap nhưng chưa chứng minh mọi lịch xen kẽ/lock. SAV-043 retest PASS sau sửa fixture UTC; SAV-001 FAIL DEF-SAV-001. Bảng điều kiện phía trên vẫn là coverage thiết kế, chưa cập nhật coverage thực thi.


## Kết quả thực thi mở rộng (24/12/2026)

Build 5fa8f5505defac718190d60e1a15c9c73cd91170; [CI run 51522522122](https://github.com/mpiceus/finmate/actions/runs/51522522122). API: 58 method, 57 PASS, 1 FAIL, 572 assertions; concurrency: 4 PASS, 30 assertions. Tổng 62 method, 61 PASS, 1 FAIL, 602 assertions, 98,39% PASS method. DEF-SAV-001 duy nhất. Ánh xạ TC: {"FAIL":1,"PASS (method; oracle cần audit)":69,"PARTIAL":12,"NOT RUN":50}. PASS method không đồng nghĩa đủ oracle TC; không công bố coverage thực thi điều kiện cho đến khi audit assertion. Không sửa logic sản phẩm. Các method có nhiều biến thể được tính một lần ở thống kê PHPUnit.
