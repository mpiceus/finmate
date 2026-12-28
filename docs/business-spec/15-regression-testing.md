# Thiết kế kiểm thử hồi quy FinMate — 28/12/2026

Trạng thái: thiết kế sơ bộ lịch sử; đợt A không chọn theo phạm vi hiện tại, đợt B có evidence trước sửa tại mục 8. Không thay thế TC gốc hoặc kết quả lịch sử.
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


## 8. Thiết kế chính thức hồi quy chọn lọc BL-02 → BL-03
Thay thế trạng thái chờ tại mục 7. Nhánh testing/regression-defect-fix tách từ testing/regression-collect tại 5c416326b1d8da47507709d503132aebad6219d4. Chưa sửa sản phẩm, chưa merge. Chọn theo thay đổi, ràng buộc, phụ thuộc, rủi ro và nguồn lực, không chạy toàn bộ.

| Defect | Ràng buộc / thay đổi dự kiến | Phụ thuộc và rủi ro |
|---|---|---|
| DEF-AUT-001 | FR-AUT-01, DC-AUT-01; RegisterRequest chỉ trim full_name nếu là chuỗi, giữ kiểu gốc để rule string từ chối số; giữ required/max100 và chuẩn hóa email | User, Account, Category, Token; rủi ro từ chối đăng ký hợp lệ, sai chuẩn hóa hoặc ảnh hưởng provisioning dùng chung |
| DEF-BUD-001 | FR-BUD-06, BR-BUD-09, DC-BUD-06; StoreBudgetRequest/UpdateBudgetRequest đổi spent_amount từ prohibited sang missing, từ chối cả null; tổng chi do hệ thống tính | Budget, Transaction, Summary; rủi ro từ chối POST/PATCH hợp lệ, sai tổng chi, hạn mức, kỳ |

### 8.1. Ma trận lựa chọn và kết quả
R: retest; G: regression. Tái sử dụng TC gốc, không tạo ID mới. BL-03 chưa chạy.

| TC | Loại | Ràng buộc / lý do chọn | Expected | BL-02 actual / verdict |
|---|---|---|---|---|
| TC-IT-AUT-006 | R | full_name số 123 | 422 full_name, DB không đổi | 201 / FAIL |
| TC-IT-AUT-001 | G | Chuỗi hợp lệ, trim, provisioning | 201, user/CASH/57 danh mục/token | Đạt assertion / PASS |
| TC-IT-AUT-002 | G | Email duy nhất | 422 email, DB không đổi | Đạt assertion / PASS |
| TC-IT-AUT-003 | G | Chuẩn hóa email có khoảng trắng | 422 email, DB không đổi | Đạt assertion / PASS |
| TC-IT-AUT-005 | G | Biên không hợp lệ 101 ký tự | 422 full_name, DB không đổi | Đạt assertion / PASS |
| TC-IT-AUT-011 | G | Google dùng chung provisioning | 200, user/CASH/danh mục/token | Đạt assertion / PASS |
| TC-IT-AUT-016 | G | Xác thực thông thường | 200, token đúng user | Đạt assertion / PASS |
| TC-IT-BUD-053 | R | POST spent_amount=null | 422 spent_amount, DB không đổi | 201 / FAIL |
| TC-IT-BUD-054 | R | PATCH spent_amount=null | 422 spent_amount, DB không đổi | 200 / FAIL |
| TC-IT-BUD-001 | G | POST hợp lệ không có spent_amount | 201 ACTIVE, GET 200, threshold 80 | Đạt assertion / PASS |
| TC-IT-BUD-035 | G | PATCH tên hợp lệ | 200, tên mới | Đạt assertion / PASS |
| TC-IT-BUD-036 | G | Hạn mức 1 triệu, đã chi 2 triệu | 200, còn -1 triệu, 200%, EXCEEDED | Đạt assertion / PASS |
| TC-IT-BUD-037 | G | Đổi kỳ 05–25/12 | 200, tổng chi 1 triệu | Đạt assertion / PASS |
| TC-IT-BUD-038 | G | Đổi tên/hạn mức 6 triệu/ngưỡng 80 | 200, còn 4 triệu | Đạt assertion / PASS |
| TC-IT-BUD-052 | G | POST spent_amount=1000000 | 422 spent_amount, DB không đổi | Đạt assertion / PASS |

### 8.2. Đánh giá loại trừ
Giữ 3 retest vì đủ ba tình huống tái hiện hai defect đã xác nhận. 12 regression theo đường xử lý trực tiếp và phụ thuộc. Không chạy toàn bộ UT/IT/ST, FE, Postman, AI, hiệu năng, bảo mật vì diff dự kiến giới hạn validation BE; tránh chạy trùng mức. Các biên tên 1/100 ký tự, thiếu/rỗng, PATCH spent_amount khác null và kiểu dữ liệu khác chưa chọn; rủi ro còn lại là chưa xác minh riêng từng biên. Google dùng fake verifier, không xác minh OAuth thật, UI/device, AI thật. Không gán PASS cho TC không chọn. Nếu diff mở rộng hoặc có fail mới, đánh giá lại phạm vi.

### 8.3. Minh chứng BL-02
- SHA 4c05d527d6d851bbfd7e76bbdf1e71f0934aca94; assertion validation BUD bổ sung tại 6b7d9bba4033963c61c7196d83c4efc0ae2cf8c1. BUD protected kiểm tra HTTP, lỗi trường, snapshot DB; chưa kiểm tra trực tiếp summary tổng chi.
- Workflow regression-defect-fix.yml; PHP 8.2.37, PHPUnit 11.5.57, PostgreSQL 18 độc lập, không Render.
- [Run 52213187697](https://github.com/mpiceus/finmate/actions/runs/52213187697), [artifact 18016103727](https://github.com/mpiceus/finmate/actions/runs/52213187697/artifacts/18016103727): backend.xml, backend.log, selected.txt, commit.txt. Log: 15 test, 101 assertions, 3 failures, 0 error, 0.951 giây. Setup/migration/upload thành công.
- Retest trước sửa: 0/3 PASS, 3 FAIL đúng defect. Regression đối chứng: 12/12 PASS. Tổng 12/15 (80%). Không cộng AUT-012/028 dù method dùng chung có assertion liên quan.
- BL-03: NOT RUN cả 15 TC. Dùng cùng script/filter/môi trường; ghi SHA/diff/run/artifact/actual. Điều kiện đóng: 3/3 retest PASS, 12/12 regression PASS, không lỗi môi trường, đối soát defect/RTM. Không suy diễn nghiệm thu toàn V2.1.


### 8.4. Quy trình tái hiện và sửa lỗi có minh chứng
Thực hiện trên test DB độc lập, không dùng tài khoản/dữ liệu production. Checkout BL-02 4c05d527d6d851bbfd7e76bbdf1e71f0934aca94, cài Composer, cấu hình test DB, migrate, chạy workflow chọn lọc. Dữ liệu còn lại theo fixture của TC gốc.
| Bug / TC | Các bước tái hiện | Expected | Actual BL-02 |
|---|---|---|---|
| DEF-AUT-001 / TC-IT-AUT-006 | Chuẩn bị email mới và mật khẩu hợp lệ; gửi request đăng ký với full_name là JSON number 123 (không phải chuỗi); kiểm tra HTTP, lỗi full_name và snapshot DB | 422, lỗi full_name, không tạo dữ liệu | 201; assertion HTTP fail |
| DEF-BUD-001 / TC-IT-BUD-053 | Tạo user/token test; gửi POST tạo ngân sách với các trường hợp lệ và thêm spent_amount:null; kiểm tra HTTP, lỗi trường và snapshot DB | 422, lỗi spent_amount, DB không đổi | 201; assertion HTTP fail |
| DEF-BUD-001 / TC-IT-BUD-054 | Tạo user/token và ngân sách thuộc user; gửi PATCH ngân sách với payload fixture hợp lệ và spent_amount:null; kiểm tra HTTP, lỗi trường và snapshot DB | 422, lỗi spent_amount, DB không đổi | 200; assertion HTTP fail |

Minh chứng tái hiện: run 52213187697 và artifact 18016103727 tại mục 8.3; log ghi rõ ba TC và expected/actual. Không suy diễn snapshot DB đã được kiểm tra khi assertion HTTP fail trước đó.
Nguyên nhân: RegisterRequest ép full_name sang string trước validation; hai Budget Request dùng prohibited cho phép null. Sửa tại [bb494b4](https://github.com/mpiceus/finmate/commit/bb494b41a66e3589d0f58e33a92b32792c8360a1): chỉ trim full_name nếu string, đổi spent_amount sang missing ở POST/PATCH. [Diff trước/sau](https://github.com/mpiceus/finmate/compare/4c05d527d6d851bbfd7e76bbdf1e71f0934aca94...bb494b41a66e3589d0f58e33a92b32792c8360a1) xác nhận 3 file sản phẩm, +6/-3 dòng, không đổi test/expected/workflow.
Sau sửa: [run 52214152187](https://github.com/mpiceus/finmate/actions/runs/52214152187), cùng 15 TC; kết quả cần đối soát log/XML trước khi đóng defect. Lưu run ID, artifact ID, SHA, TC, expected/actual/verdict trước và sau; phân biệt retest và regression. Artifact GitHub có thời hạn lưu, cần tải bản ZIP để lưu hồ sơ báo cáo lâu dài. Chưa xác nhận lưu bản ZIP ngoài Actions.


### 8.5. Checklist ảnh minh chứng để viết báo cáo Word
Các tên PNG dưới đây là tên đề xuất, chưa phải file ảnh đã chụp. Chụp màn hình thực tế, giữ run ID/SHA và mã TC; không dựng lại kết quả. Mở job Laravel 12 / PHP 8.2 / PostgreSQL, mở rộng bước Run Laravel tests.
| Ưu tiên / tên ảnh | Nơi mở và nội dung cần chụp | Chú thích hình đề xuất / vị trí báo cáo |
|---|---|---|
| Bắt buộc — REG_01_Selected_TC.png | [Run V2](https://github.com/mpiceus/finmate/actions/runs/52213187697), phần Available tests: đủ 15 test, gồm AUT và BUD; nếu dài chia 01a/01b | Danh sách ca kiểm thử được lựa chọn theo phạm vi ảnh hưởng — phần thiết kế/thực thi |
| Bắt buộc — REG_02_AUT_Reproduce.png | Run V2, failure 1: test_tc_it_aut_006, expected 422, actual 201 | Tái hiện DEF-AUT-001 trước sửa — phần tái hiện lỗi |
| Bắt buộc — REG_03_BUD_Reproduce.png | Run V2, failures 2 và 3: TC-IT-BUD-053/054, expected 422, actual 201/200 | Tái hiện DEF-BUD-001 trên API tạo và cập nhật ngân sách — phần tái hiện lỗi |
| Bắt buộc — REG_04_V2_Summary.png | Run V2, dòng Tests: 15, Assertions: 101, Failures: 3 và tiến trình 15/15 | Kết quả thực thi trước sửa trên V2 — phần kết quả cơ sở |
| Bắt buộc — REG_05_AUT_Fix.png | [Commit sửa](https://github.com/mpiceus/finmate/commit/bb494b41a66e3589d0f58e33a92b32792c8360a1), diff RegisterRequest.php, giữ dòng đỏ/xanh | Khắc phục ép kiểu họ tên trước validation — phần sửa lỗi |
| Bắt buộc — REG_06_BUD_Fix.png | Cùng commit, diff StoreBudgetRequest.php và UpdateBudgetRequest.php, prohibited → missing; chia 06a/06b nếu cần | Khắc phục validation tổng chi ở POST/PATCH — phần sửa lỗi |
| Bắt buộc — REG_07_V21_Summary.png | [Run V2.1](https://github.com/mpiceus/finmate/actions/runs/52214152187), Run Laravel tests: danh sách TC, dòng tổng kết PHPUnit và verdict thực tế; chỉ chụp sau khi hoàn thành | Kết quả kiểm thử xác nhận và hồi quy sau sửa — phần kết quả V2.1 |
| Bổ sung — REG_08_Evidence.png | Trang Summary hai run, phần Artifacts và tên selective-regression-evidence; có thể chia trước/sau | Hồ sơ minh chứng thực thi tự động — phụ lục |

Không cần chụp toàn bộ log cài đặt, tất cả TC riêng lẻ hoặc chạy lại trên điện thoại/Postman chỉ để lấy ảnh. Nếu cần minh họa payload, mở script gốc AuthCoreCasesTest.php và BudgetSecurityCasesTest.php tại SHA BL-02, chụp đúng fixture và assertion, ghi là mã test chứ không phải ảnh response thực tế. Tải ZIP trước/sau để lưu lâu dài cùng ảnh; che token/email thật nếu xuất hiện. Kết quả V2.1 phải lấy từ log thực tế, không dùng kết quả kỳ vọng làm minh chứng.


### 8.6. Kết quả thực tế BL-03 (V2.1) — 28/12/2026
Thay thế trạng thái NOT RUN/chờ đối soát BL-03 tại các mục 8.1–8.5. SHA bb494b41a66e3589d0f58e33a92b32792c8360a1. [Run 52214152187](https://github.com/mpiceus/finmate/actions/runs/52214152187), job 161464730860: SUCCESS toàn bộ setup, migration, test, upload. Log đối chiếu đủ cùng 15 test, PHP 8.2.37/PHPUnit 11.5.57, 15/15 PASS, 112 assertions, 0 failure/error, 0.717 giây. [Artifact sau sửa 18017746999](https://github.com/mpiceus/finmate/actions/runs/52214152187/artifacts/18017746999), upload thành công 4 file; chưa tải ZIP/XML để đối chiếu độc lập.
| TC | BL-02 | BL-03 actual / verdict |
|---|---|---|
| TC-IT-AUT-006 | 201 FAIL | 422 và assertion còn lại đạt / PASS |
| TC-IT-BUD-053 | 201 FAIL | 422 và assertion còn lại đạt / PASS |
| TC-IT-BUD-054 | 200 FAIL | 422 và assertion còn lại đạt / PASS |
| TC-IT-AUT-001 | PASS | Đạt assertion / PASS |
| TC-IT-AUT-002 | PASS | Đạt assertion / PASS |
| TC-IT-AUT-003 | PASS | Đạt assertion / PASS |
| TC-IT-AUT-005 | PASS | Đạt assertion / PASS |
| TC-IT-AUT-011 | PASS | Đạt assertion / PASS |
| TC-IT-AUT-016 | PASS | Đạt assertion / PASS |
| TC-IT-BUD-001 | PASS | Đạt assertion / PASS |
| TC-IT-BUD-035 | PASS | Đạt assertion / PASS |
| TC-IT-BUD-036 | PASS | Đạt assertion / PASS |
| TC-IT-BUD-037 | PASS | Đạt assertion / PASS |
| TC-IT-BUD-038 | PASS | Đạt assertion / PASS |
| TC-IT-BUD-052 | PASS | Đạt assertion / PASS |

Retest 0/3 → 3/3; regression 12/12 → 12/12; tổng 80% → 100%. Đạt điều kiện thực thi chọn lọc; hai defect được xác nhận khắc phục trên nhánh riêng, không suy diễn đã merge/deploy hay toàn V2.1 đạt. Còn đối soát Defect Report/RTM và lưu ZIP dài hạn. Ảnh REG_07_V21_Summary.png chụp dòng thực tế OK (15 tests, 112 assertions), 15/15 (100%); REG_08 chụp artifact 18017746999. Không cần chạy lại.


### 8.7. Cơ sở không lựa chọn System Testing (ST) sau sửa lỗi
Quyết định phạm vi: không thực thi thêm ST trong đợt hồi quy chọn lọc BL-02 → BL-03. Căn cứ diff thực tế 4c05d527...bb494b4: chỉ ba file FormRequest backend thay đổi (+6/-3 dòng); không thay đổi mã frontend, giao diện, điều hướng, cấu trúc CSDL, công thức tính tổng chi, luồng nghiệp vụ, Google Login hoặc AI. Hợp đồng validation API được siết lại theo đặc tả gốc, không bổ sung chức năng.

| Tiêu chí đánh giá | Cơ sở lựa chọn mức kiểm thử |
|---|---|
| DEF-AUT-001 | Lỗi kiểu dữ liệu JSON full_name tại API; ô nhập họ tên trên UI thông thường gửi chuỗi. IT Backend kiểm tra trực tiếp kiểu dữ liệu, validation, provisioning và xác thực liên quan. |
| DEF-BUD-001 | spent_amount là trường hệ thống tính, không phải dữ liệu người dùng nhập trực tiếp. IT Backend kiểm tra POST/PATCH, từ chối trường cấm, snapshot DB và các ca tính toán ngân sách liên quan. |
| Phạm vi ảnh hưởng | Không thay đổi UI, điều hướng hoặc trình tự nghiệp vụ; phụ thuộc backend chính đã được kiểm tra bằng 12 TC regression. |
| Nguồn lực và rủi ro | Ưu tiên ca có khả năng phát hiện lỗi do diff; tránh chạy lại ST toàn hệ thống hoặc lặp kiểm thử không có mục tiêu. 3/3 retest và 12/12 regression đã PASS trên BL-03. |

Giới hạn: chưa xác minh lại luồng đầu cuối FE–API–DB trên thiết bị sau sửa; chưa chứng minh ứng dụng khách luôn gửi payload phù hợp với validation mới, cách hiển thị lỗi trên UI, OAuth Google thật hoặc AI thật. IT với fake verifier không thay thế ST thực tế. Không gán PASS cho ST V2.1, không dùng ST V1 làm bằng chứng ST V2.1, không suy diễn toàn hệ thống không còn lỗi. Rủi ro còn lại được chấp nhận trong phạm vi đợt hồi quy chọn lọc này theo quyết định của nhóm; không phải kết luận ST nói chung là không cần thiết.

Nếu sau này thay đổi FE/hợp đồng payload/luồng nghiệp vụ, phát hiện lỗi tích hợp hoặc giảng viên yêu cầu, đánh giá lại và ưu tiên hai luồng ST: đăng ký → đăng nhập → kiểm tra nguồn tiền/danh mục mặc định; tạo ngân sách → ghi nhận giao dịch chi → cập nhật ngân sách → xem tổng chi. Hai luồng này hiện không được chọn, không tính vào 15 TC đã thực thi. Phạm vi cuối: IT Backend 3 retest + 12 regression; UT, IT FE và ST không thực thi thêm trong đợt này.

### 8.8. Hồ sơ môi trường, phiên bản và phương pháp thực thi chính thức
| Hạng mục | Cấu hình / phạm vi |
|---|---|
| Đối tượng | FinMate ứng dụng quản lý chi tiêu cá nhân; backend Laravel 12 Web API, frontend Flutter thuộc hệ thống nhưng không thực thi trong đợt này |
| BL-02 / V2 | Phiên bản tích hợp có Google Login và AI; nhánh testing/regression-defect-fix, SHA 4c05d527d6d851bbfd7e76bbdf1e71f0934aca94, trước sửa |
| BL-03 / V2.1 | Cùng V2 sau sửa DEF-AUT-001 và DEF-BUD-001; SHA bb494b41a66e3589d0f58e33a92b32792c8360a1; nhãn baseline kiểm thử, không phải bản phát hành production |
| Hạ tầng | GitHub Actions, job Laravel 12 / PHP 8.2 / PostgreSQL; PHP 8.2.37, PHPUnit 11.5.57, PostgreSQL 18; Composer; database migrate trước test |
| Dữ liệu | Fixture tự động, DB finmate_auth_test, user finmate_test, host 127.0.0.1, cổng động 32768 ở hai run; APP_ENV=testing, TZ Asia/Ho_Chi_Minh, cache/session array, queue sync; không dùng DB production hoặc Render |
| Công cụ | PHPUnit Feature tests, Laravel HTTP test client, GitHub Actions, Git diff, JUnit XML/log; Google verifier giả lập, không gọi OAuth thật |
| Mức và phương pháp | IT Backend tự động; kiểm thử xác nhận lỗi và hồi quy chọn lọc dựa trên phân tích thay đổi, ràng buộc, phụ thuộc, rủi ro và nguồn lực. Kỹ thuật hộp đen theo đặc tả API, phân vùng tương đương (kiểu hợp lệ/sai, trường vắng mặt/null/giá trị), giá trị biên (101 ký tự), kết hợp kiểm tra trạng thái DB và tích hợp nghiệp vụ; đọc mã nguồn để phân tích ảnh hưởng, không tuyên bố bao phủ cấu trúc toàn bộ |
| Kiểm soát thực nghiệm | Cùng workflow, test script, filter, fixture, môi trường và expected; chỉ thay đổi ba file validation; 15 TC duy nhất, 30 lượt thực thi |
| Tiêu chí | Trước sửa tái hiện đúng 3 FAIL, 12 đối chứng PASS; sau sửa 3/3 retest và 12/12 regression PASS, không error; thực tế đạt |
Quy trình: chọn defect và TC gốc → phân tích ràng buộc/phụ thuộc/rủi ro → chốt BL-02 và môi trường → tái hiện và lưu evidence → sửa đúng phạm vi → chốt BL-03 và đối chiếu diff → chạy lại cùng TC → đối chiếu log, truy vết và kết luận. Các mục 1–6 là lịch sử, mục 8 là hồ sơ chính thức. Kết thúc thực thi chọn lọc, không nghiệm thu toàn hệ thống; chưa merge/deploy. Artifact chưa lưu bản dài hạn, XML chưa đối chiếu độc lập; ảnh chỉ có checklist. Không yêu cầu chạy lại toàn bộ.
