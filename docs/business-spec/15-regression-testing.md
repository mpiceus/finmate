# Thiết kế kiểm thử hồi quy FinMate — 28/12/2026

Trạng thái: thiết kế sơ bộ lịch sử; đợt A không chọn theo phạm vi hiện tại, đợt B chờ evidence nhóm phụ trách. Không thay thế TC gốc hoặc kết quả lịch sử.
Tham chiếu [Test Plan](10-test-plan.md), [Baseline](10b-test-baselines.md), [TC](11-test-cases.md), [IP](11a-integration-points.md), [RTM](12-traceability-matrix.md).

## 1. Phạm vi và phân tích thay đổi
- Đợt A: BL-01 → BL-02; IT Google BE hồi quy, Google FE và AI BE/FE kiểm thử lần đầu nếu chưa có evidence IT tương ứng; hồi quy chức năng cũ AUT/TXN và điểm liên quan.
- Đợt B: sửa một defect nhỏ đã xác nhận, tái hiện trước sửa, retest sau sửa và hồi quy lân cận. Chưa chọn defect; tách nhánh và evidence.
- V1 tham chiếu fbc98e78f0f35935d60596e8051456f697c251f5; testing/v2 hiện 83cf7aab9165687aa3c1a6ba41fea8d7c48b4944; frontend ed61ce1e45bb9494c0bd0807051466da09745c86.
- Compare feature...testing/v2: 25 commit, thay đổi workflow, seeder, script AI; không có thay đổi mã FE sản phẩm. Compare testing/v2...frontend: diverged; thay đổi router, API client, auth repository/controller/screens, Google auth, profile, transaction form, scan model/repository, dependency và một số widget ACC/CAT/RPT; backend UserResource và test AUT/profile cũng thay đổi trên frontend. Baseline tích hợp: testing/regression-v2, merge PR #5, ab7fa3a654b6e4424af4c41008161dc21feae782. Đã xác nhận cây mã nguồn có bộ test BE/FE; chưa xác nhận build hoặc runtime.
- [Diff V2](https://github.com/mpiceus/finmate/compare/fbc98e7...83cf7aa), [diff frontend](https://github.com/mpiceus/finmate/compare/83cf7aa...ed61ce1).

## 2. Thiết kế chọn ca hồi quy nâng cấp (lịch sử, không chọn)
Các ID dưới đây là TC gốc đã ghi PASS V1 trong bảng TC; ánh xạ method là ứng viên, phải kiểm tra toàn bộ assertion trước khi công nhận verdict. Không tạo TC mới chỉ vì chạy lại.

| TC gốc | IP / lý do | Dữ liệu và expected theo TC gốc | Script ứng viên | V1 | V2 |
|---|---|---|---|---|---|
| TC-IT-AUT-001 | IP-AUT-01; provisioning dùng chung | Đăng ký hợp lệ; 201, một user/CASH, 57 danh mục, token | AuthApiTest::test_register_creates_user_cash_categories_and_token_atomically | PASS | NOT RUN |
| TC-IT-AUT-011 | IP-AUT-03; Google BE | Identity mới; 200, user/CASH/danh mục/token | AuthApiTest::test_google_login_creates_once_and_never_stores_id_token | PASS | NOT RUN |
| TC-IT-AUT-012 | IP-AUT-03; chống trùng | Identity đã tồn tại; 200 đúng user, không trùng | cùng method 011 | PASS | NOT RUN |
| TC-IT-AUT-013 | IP-AUT-03; xác thực | InvalidGoogleToken; 401 không tạo user/token | AuthApiTest::test_invalid_google_token_returns_401_and_creates_nothing | PASS | NOT RUN |
| TC-IT-AUT-014 | IP-AUT-03; collision | Subject mới, email trùng; 409 không liên kết/tạo token | AuthApiTest::test_google_email_collision_returns_409_without_auto_linking | PASS | NOT RUN |
| TC-IT-AUT-016 | IP-AUT-02; login cũ | Credentials hợp lệ; 200, token đúng user | AuthApiTest::test_login_me_and_logout_use_only_current_bearer_token | PASS | NOT RUN |
| TC-IT-AUT-028 | IP-AUT-04; session | Token A1; logout 204, token xóa, GET me 401 | cùng method 016 | PASS | NOT RUN |
| TC-IT-AUT-048 | IP-AUT-03; validation | Thiếu id_token; 422 id_token | AuthApiTest::test_google_login_requires_an_id_token | PASS | NOT RUN |

## 3. Nhóm ứng viên nâng cấp (lịch sử, không chọn)
| Nhóm | Điểm tích hợp | Script hiện có / mục tiêu | Loại |
|---|---|---|---|
| TXN | IP-TXN-01/02/04 | TransactionApiTest: core money flow, CRUD, insufficient balance, transfer, category/ownership, cancel; đối chiếu TC gốc và PASS V1 | Regression |
| ACC/CAT/BUD/RPT | Điểm tích hợp dùng chung với giao dịch và UI thay đổi | AccountApiTest, CategoryApiTest, BudgetApiTest, ReportsAnalyticsApiTest; chọn theo diff và assertion | Regression |
| AI BE | API scan → category context → HTTP upstream → draft | TransactionScanApiTest: route, read-only, transport contract, invalid upload/response, upstream error; Http::fake và preventStrayRequests | IT lần đầu nếu chưa chạy |
| Google FE | SDK → repository/controller → API/session | frontend/test/google_auth_test.dart trên frontend; audit mock và assertion | IT lần đầu nếu chưa chạy |
| AI FE | Scan repository → draft → transaction form | frontend/test/scan_test.dart trên frontend; audit mock và assertion | IT lần đầu nếu chưa chạy |
| AUT/TXN FE | API client/router/auth/transaction form | Script V1 từ các nhánh test tương ứng; chọn TC theo diff | Regression |

Không chạy lại bộ ảnh AI thật trong đợt này; giữ evidence AIQ và nhãn mức kiểm thử gốc, không tự đổi IT thành ST. ST hồi quy không chọn trong đợt IT này; rủi ro còn lại: OAuth thực tế, chất lượng AI thật, UI/device và tích hợp end-to-end. REC/SAV và các ca extended chưa chọn cho đến khi hoàn tất phân tích ảnh hưởng; không coi là PASS.

## 4. Môi trường và thực thi
GitHub Actions riêng, PHP 8.2/Laravel 12/PostgreSQL 18 test DB; Flutter theo lockfile khi tích hợp FE. Fake GoogleIdTokenVerifier, HTTP Fake AI; không dùng production secrets, không gọi dịch vụ thật. Workflow guard nhánh test, không deploy/scheduler, lưu JUnit XML và metadata cả khi FAIL. Chốt source/test SHA và revision; chạy smoke trước suite. Phân biệt lỗi script/môi trường và lỗi sản phẩm. Không đổi expected để PASS.

## 5. Kết quả và điều kiện đóng
Chưa chạy. Ghi TC gốc, run ID, baseline, SHA, actual, verdict, evidence, defect/QA; chỉ PASS khi assertion đủ, thiếu coverage ghi PARTIAL/NOT RUN theo quy tắc. Tách thống kê IT lần đầu, regression, retest; không cộng trùng TC duy nhất. Đợt B bổ sung defect ID, diff sửa, evidence FAIL trước sửa và PASS/FAIL sau sửa, ca hồi quy lân cận. Chưa đóng thiết kế: cần xác minh build, ánh xạ TXN/FE và đối soát evidence V1.

## 6. Rà soát sau merge và lựa chọn sơ bộ (lịch sử)
Nguồn: commit ab7fa3a654b6e4424af4c41008161dc21feae782. PR #5 chỉ merge vào testing/regression-v2.

| File | Số test phát hiện | Lựa chọn ưu tiên | Loại |
|---|---:|---|---|
| AuthApiTest.php | 12 | 6 methods ánh xạ 8 TC AUT tại mục 2; kiểm tra assertion | Regression ứng viên |
| google_auth_test.dart | 6 | token exchange/session, cancel, missing token, backend conflict, pending double tap | IT chức năng mới ứng viên; loại render đơn thuần |
| TransactionScanApiTest.php | 17 | route/auth, transport/read-only, invalid upload, partial draft, invalid upstream, upstream errors | IT chức năng mới ứng viên; HTTP fake, không gọi AI thật |
| scan_test.dart | 10 | upload/interceptor, gateway/client errors, preview/removal, draft không ghi đè chỉnh sửa | IT ứng viên; loại parser/icon/image processor độc lập |
| transactions_test.dart | 18 | create payload, stale filter, lỗi giữ draft, create về list, transfer form | Regression ứng viên; cần đối chiếu TC FE V1 |

Tổng 63 test phát hiện, không phải 63 TC hồi quy. Bảng 11-test-cases.md tại thời điểm rà soát ghi V1 TXN là 'Chưa tổng hợp' ở các dòng TXN-001–029 đã đọc; không gán PASS V1 từ tên method. Cần tìm evidence/module result trên nhánh thực thi để xác minh. Các test AIQ đã có evidence giữ nguyên nhãn gốc, không đếm trùng. Mọi kết quả đợt này NOT RUN. Không chạy ST; rủi ro thiết bị và dịch vụ thật được chấp nhận trong phạm vi đợt này.

## 7. Thiết kế hồi quy sau sửa lỗi (phạm vi hiện tại)
| Hạng mục | Nội dung cần nhận từ nhóm thực thi |
|---|---|
| Defect và thay đổi | ID, TC gốc, FR/BR/DC/IP, diff sửa, phạm vi ảnh hưởng |
| Trước sửa BL-02 | SHA, môi trường, dữ liệu, actual FAIL tái hiện, đối chứng ca hồi quy |
| Sau sửa BL-03 | SHA, script revision, retest TC gốc, actual và verdict |
| Regression | TC gốc từng PASS/đối chứng, lý do chọn/loại, expected, actual, verdict, evidence |
| Tổng hợp | Run ID, XML/log, defect/RTM, thống kê riêng retest và regression, rủi ro còn lại |
Chưa nhận dữ liệu thực thi; không gán kết quả. Không yêu cầu nhóm chạy lại chỉ vì thiếu tài liệu nếu có evidence đủ để đối soát.

## Quyết định chuẩn hóa phạm vi — 28/12/2026
Áp dụng thay cho các đề xuất hồi quy V1 → V2 và ST V2 ở các mục lịch sử phía trên. BL-01 (V1): UT/IT/ST chức năng cơ bản, Google BE đã thuộc phạm vi V1; ST V1 đã đóng đợt thực thi theo 11b, không đồng nghĩa nghiệm thu. BL-02 (V2): Google FE và AI là phạm vi chức năng nâng cao; AIQ giữ nhãn IT gốc, bảo mật và hiệu năng theo evidence riêng. Không mặc định tất cả Google/AI IT đã chạy. Không bố trí đợt hồi quy nâng cấp riêng V1 → V2 trong phạm vi hiện tại; rủi ro ảnh hưởng chức năng cũ chưa được chứng minh đầy đủ, ghi giới hạn báo cáo. BL-03 (V2.1, nhãn kiểm thử dự kiến): V2 sau sửa defect; nhóm phụ trách gom script/sửa lỗi/thực thi hồi quy, chưa xác nhận nhánh, SHA, defect hoặc kết quả. Tái hiện trên V2, lấy đối chứng TC liên quan trước sửa, retest và regression sau sửa; phạm vi cuối theo diff, evidence và yêu cầu giảng viên. Không sửa lịch sử V1/V2, không suy PASS, không tạo mã TC trùng. Mốc tích hợp tham khảo PR #5 ab7fa3a654b6e4424af4c41008161dc21feae782 không mặc định là SHA chạy thực tế của nhóm. Kế hoạch có thể cập nhật nếu giảng viên yêu cầu hồi quy toàn bộ.
