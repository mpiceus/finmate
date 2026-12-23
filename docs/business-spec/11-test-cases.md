# Ca kiểm thử

[Chỉ mục](README.md) · [Kế hoạch](10-test-plan.md)

## Phương pháp thiết kế và lựa chọn ca kiểm thử

Áp dụng kiểm thử dựa trên yêu cầu kết hợp kiểm thử dựa trên rủi ro. Không đặt hạn mức số lượng TC cho từng module hoặc toàn hệ thống. Số lượng xuất phát từ yêu cầu, điều kiện kiểm thử và kỹ thuật thiết kế.

| Nhóm | Phạm vi | Nguyên tắc |
|---|---|---|
| Core | Luồng thành công, thất bại, trường bắt buộc (thiếu/rỗng), kiểu dữ liệu, định dạng, giá trị biên có ý nghĩa, BR và DC | Thiết kế đầy đủ các điều kiện cơ bản áp dụng được |
| Risk-based | Bảo mật, phân quyền, tính toán tài chính, toàn vẹn dữ liệu, rollback, đồng thời, nghi vấn lỗi | Ưu tiên theo Risk Register và P1–P4 trong danh sách điều kiện |
| Extended | Tổ hợp dư thừa, biến thể tương đương, ngoại lệ hiếm | Lựa chọn đại diện; ghi lý do phần chưa bao phủ |

Sử dụng phân vùng tương đương, giá trị biên, bảng quyết định, chuyển đổi trạng thái và hộp trắng phù hợp. Thu gọn bằng loại trùng và tái sử dụng test hiện có, không bỏ validation cơ bản chỉ để đạt số lượng mục tiêu. Không cần kiểm thử mọi tổ hợp đầu vào hoặc thực thi toàn bộ TC nếu nguồn lực không cho phép.

## Quy tắc quản lý TC và truy vết

- Giữ nguyên danh sách điều kiện kiểm thử và đặc tả đã duyệt. Không tự sửa BR, DC, FR, NFR hoặc logic sản phẩm.
- Mỗi TC chính thức có một ID duy nhất theo dạng TC-UT-MODULE-NNN, TC-IT-MODULE-NNN hoặc mức kiểm thử tương ứng. Không dùng alias hay ID phụ. Một TC có thể ánh xạ nhiều yêu cầu và điều kiện; các dataset độc lập có ID riêng.
- Mỗi TC ghi đối tượng, tiền điều kiện, dữ liệu, bước thực hiện, expected có thể kiểm chứng, kỹ thuật, mức/loại, ưu tiên, mã yêu cầu và điều kiện liên quan. Phân loại UT/IT theo dependency thực tế, không theo tên thư mục.
- Expected dựa trên đặc tả đã duyệt; đối chiếu source để phát hiện sai lệch, không sửa expected để test PASS. Hành vi chưa được đặc tả được ghi riêng là kiểm chứng hành vi, không tự đặt BR mới.
- Rà soát test có sẵn trước khi viết mới; chỉ ghi bao phủ nếu assertion thực sự kiểm tra điều kiện. Mock không chứng minh hành vi dependency thật.
- RTM phân biệt bao phủ đầy đủ, một phần, chưa bao phủ; ghi rõ lý do và phần còn thiếu. Phân biệt độ bao phủ phân tích, thiết kế, tỷ lệ thực thi và kết quả PASS/FAIL/BLOCKED/NOT RUN; không suy diễn kết quả chưa chạy.

| Mã | Lý do chưa bao phủ |
|---|---|
| NC-01 | Rủi ro thấp hơn, có căn cứ từ Risk Register |
| NC-02 | Giới hạn thời gian hoặc nguồn lực |
| NC-03 | Chức năng chưa triển khai |
| NC-04 | Thiếu điều kiện môi trường kiểm thử |
| NC-05 | Phạm vi kiểm thử mở rộng |

Không sử dụng các lý do trên để loại bỏ máy móc ca Core. Điều kiện được TC module khác bao phủ phải tham chiếu ID TC đó, không tính là chưa bao phủ.

Mọi nghi vấn phát hiện khi rà soát mã nguồn phải có TC kiểm chứng hoặc tham chiếu TC hiện có; ghi vị trí source, căn cứ expected và ưu tiên theo rủi ro. Không loại bỏ TC nghi vấn để giảm số lượng; nếu đặc tả chưa rõ, ghi characterization và không kết luận BUG khi chưa xác nhận căn cứ.

## Quy trình bàn giao và thực thi

Hoàn thiện từng module: thiết kế TC, loại trùng, đối chiếu test hiện có, cập nhật RTM, duyệt và commit tài liệu trước khi bàn giao module cho session thực thi. Các module có thể thực hiện song song sau khi bàn giao. Tài liệu trên docs/business-spec; PHPUnit và cấu hình kiểm thử trên testing/backend; không sửa hoặc merge vào feature phục vụ demo. Session thực thi đọc bản tài liệu đã duyệt, chạy baseline trước khi thêm test mới, dùng DB kiểm thử cô lập và GitHub Actions; không kiểm thử phá hoại trên production/Render. Ghi nhận kết quả và bằng chứng thực tế, lập bug khi xác nhận sai lệch; không tự sửa logic sản phẩm. Các thay đổi đặc tả hoặc expected cần được duyệt riêng.

## Quy tắc thu thập và quản lý bằng chứng kiểm thử (Test Evidence)

Áp dụng thống nhất cho mọi module, mức kiểm thử, phiên thiết kế/thực thi và lần kiểm thử lại; đồng bộ với mục 2.3 của [Test Plan](10-test-plan.md). Ưu tiên tự động hóa thu thập bằng chứng, không yêu cầu người kiểm thử chụp thủ công nếu công cụ đã cung cấp minh chứng tương đương.

| Trường hợp | Log/kết quả thực tế | Ảnh | Video |
|---|---|---|---|
| Baseline | Bắt buộc | Báo cáo tổng hợp bắt buộc | Không cần |
| PASS thông thường | Bắt buộc | Không bắt buộc | Không cần |
| PASS quan trọng | Bắt buộc | Bắt buộc | Khi cần |
| FAIL hoặc phát hiện lỗi | Bắt buộc | Bắt buộc | Khi cần tái hiện luồng/trạng thái |
| BLOCKED | Nguyên nhân và log nếu có | Bắt buộc, có thể là ảnh báo cáo lỗi môi trường | Khi cần |
| NOT RUN | Lý do chưa chạy | Không cần | Không cần |
| Retest | Bắt buộc, lần chạy mới | Bắt buộc | Khi cần |
| Regression | Bắt buộc | Báo cáo tổng hợp; áp dụng quy tắc FAIL/ca quan trọng cho từng ca | Khi cần |

Ca quan trọng gồm P1/P2 và các ca nghiệp vụ trọng yếu: xác thực, phân quyền, cách ly người dùng, số dư và tính toán tài chính, toàn vẹn dữ liệu, rollback, concurrency, giao dịch định kỳ, tiết kiệm và AI có ảnh hưởng đến ghi nhận giao dịch. Có thể dùng chung ảnh/báo cáo cho nhiều TC nếu từng mã TC và kết quả thực tế truy xuất được; không bắt buộc tạo ảnh trùng lặp.

### Thu thập theo công cụ và môi trường

- Backend UT/IT/API: PHPUnit/Laravel Testing; log, JUnit XML, assertion, dữ liệu kiểm thử và đối chiếu response/DB đã che thông tin nhạy cảm. Workflow riêng trên testing/backend tạo HTML, dùng Playwright chụp báo cáo, upload GitHub Artifacts kể cả khi test thất bại. Ảnh báo cáo không phải ảnh giao diện ứng dụng.
- Frontend Android: Flutter Test/Integration Test, AVD hoặc thiết bị thật; ưu tiên screenshot, log và video tự động khi hỗ trợ; chụp/quay thủ công khi cần đánh giá trực quan hoặc không có cơ chế tự động.
- AI: Pytest/PHPUnit và đánh giá theo đáp án tham chiếu; lưu đầu vào đã ẩn danh, đầu ra thực tế, cấu hình/phiên bản nếu biết, kết quả đối chiếu và ảnh báo cáo hoặc giao diện khi cần.
- Hiệu năng: lưu script, cấu hình tải, số liệu thô và báo cáo; chỉ chạy tải trên môi trường riêng được phép.
- Workflow backend hiện tạo ảnh báo cáo tổng hợp; khả năng chụp ảnh sau khi đổi runner Ubuntu 24.04 và ảnh riêng từng TC cần xác minh. Không ghi nhận bằng chứng chưa tạo. Nếu thiếu ảnh bắt buộc, ghi rõ thiếu minh chứng và bổ sung khi có thể; không tự đổi kết quả nghiệp vụ chỉ vì lỗi công cụ chụp ảnh.

### Định danh, lưu trữ và truy vết

Tên bằng chứng: `EV-{TC-ID}-{RUN}-{RESULT}-{STT}.{ext}`; baseline dùng BASELINE thay TC-ID. Ví dụ: EV-TC-IT-AUT-001-R01-PASS-01.png. RUN phải liên kết được với workflow run ID và attempt hoặc mã lần chạy thủ công duy nhất. Giữ nguyên tên artifact tự sinh nếu cần, lập chỉ mục ánh xạ tới mã EV; không đổi tên hoặc tạo bản sao không cần thiết.

Mỗi bản ghi thực thi liên kết TC ID, lần chạy, ngày giờ, người/công cụ thực thi, môi trường, commit SHA hoặc phiên bản APK, test method/dataset nếu tự động, expected, actual, trạng thái, đường dẫn artifact/file/log và DEF-ID nếu có. Bảng Lần thực thi và RTM phải thống nhất; một test tự động chỉ được ánh xạ tới TC nếu assertion bao phủ expected tương ứng.

PASS: expected được kiểm chứng; FAIL: sai lệch expected đã quan sát; BLOCKED: không thể hoàn thành do điều kiện cản trở; NOT RUN: chưa thực thi. Warning hoặc workflow đỏ/xanh không tự động quyết định trạng thái TC. Điều tra lỗi hạ tầng, mock, cấu hình và công cụ riêng với lỗi sản phẩm; chỉ lập defect sản phẩm khi xác nhận sai lệch. Không sửa expected hoặc logic để ép PASS.

Giữ bằng chứng theo từng lần chạy, không ghi đè khi retest. GitHub Artifacts hiện cấu hình 30 ngày; lưu lâu dài bộ minh chứng cần nộp trước khi hết hạn. Không commit hàng loạt ảnh/video vào mã nguồn; commit chỉ mục, kết quả, RTM và bug report trên nhánh tài liệu/kiểm thử được phép. Không cấp quyền ghi repository cho workflow thu thập bằng chứng hiện tại. Không lưu token, mật khẩu thật, thông tin tài chính cá nhân hoặc secret; dùng dữ liệu giả lập/ẩn danh. Không deploy, merge nhánh sản phẩm hoặc gọi scheduler production để thu thập bằng chứng.

## Danh sách ca kiểm thử

| TC | ID yêu cầu | Mức/loại | Điều kiện | Dữ liệu | Bước | Kết quả mong đợi | Ưu tiên |
|---|---|---|---|---|---|---|---|

## AUT — Bộ ca bàn giao backend (83 TC)

Fixture độc lập mỗi TC. R = POST /api/v1/auth/register, mặc định full_name Nguyen Van A, email new@example.com, password và password_confirmation FinMate123!. L = POST /api/v1/auth/login, tạo trước user A với email new@example.com và hash FinMate123!, gửi email/password. G = POST /api/v1/auth/google, mặc định id_token signed-id-token, mock identity subject-123/newgoogle@example.com/Google User. M = GET /api/v1/users/me và /api/v1/auth/me. P = PATCH /api/v1/users/me. W = PATCH /api/v1/users/me/password, mặc định current_password FinMate123!, password và confirmation NewPass1. O = POST /api/v1/auth/logout. M/P/W/O dùng token thật của A; tạo B khi cần. Reset auth guard giữa request. Các ca 422 chỉ thay trường nêu, kiểm tra validation error và dữ liệu/token không đổi. Các ca thành công kiểm tra DB và response. Email 255/256: local part 64 ký tự, domain gồm các label 63,63,59/60 ký tự nối dấu chấm (tổng 252/253); điều chỉnh label cuối thành 62/63 để đạt đúng 255/256, kiểm tra length trước gửi. Dùng domain hợp lệ về cú pháp. Concurrent dùng fixture committed và kết nối độc lập, không dùng transaction bao ngoài. Không chạy production.

UT: mock Google SDK, config client_id test-client; payload chuẩn sub subject-123, aud test-client, iss accounts.google.com, exp time()+3600, email_verified true, email user@example.com, name Nguyen Van A. Mỗi ca thay đúng trường nêu. Request UT gọi prepareForValidation độc lập không DB. Nếu SDK không có seam mock phù hợp, ghi BLOCKED hoặc đề xuất harness test, không sửa logic.

| TC | Yêu cầu | Mức/loại | Condition | Dữ liệu | Bước | Expected | Ưu tiên | Kỹ thuật |
|---|---|---|---|---|---|---|---|---|
| TC-UT-AUT-001 | FR-AUT-02, FR-AUT-06 | U/FUN | — | payload hợp lệ | Gọi GoogleTokenVerifier với fixture UT | GoogleIdentity đúng | P2 | EP/WB |
| TC-UT-AUT-002 | NFR-SEC-09 | U/FUN | — | SDK trả false | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB |
| TC-UT-AUT-003 | NFR-SEC-09 | U/FUN | — | SDK ném RuntimeException | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB |
| TC-UT-AUT-004 | NFR-SEC-09 | U/FUN | COND-AUT-029 | aud khác client_id | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB |
| TC-UT-AUT-005 | NFR-SEC-09 | U/FUN | COND-AUT-028 | exp = time()-1 | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | BVA |
| TC-UT-AUT-006 | NFR-SEC-09 | U/FUN | COND-SEC-024 | iss invalid | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB |
| TC-UT-AUT-007 | NFR-SEC-09 | U/FUN | COND-SEC-025 | email_verified false | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB |
| TC-UT-AUT-008 | NFR-SEC-09 | U/FUN | COND-SEC-026 | bỏ sub | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB |
| TC-UT-AUT-009 | DC-AUT-04 | U/FUN | — | email ' USER@Example.com ' | Gọi RegisterRequest với fixture UT | user@example.com | P2 | EP/WB |
| TC-UT-AUT-010 | DC-AUT-01 | U/FUN | — | full_name ' Nguyen Van A ' | Gọi RegisterRequest với fixture UT | Nguyen Van A | P2 | EP/WB |
| TC-UT-AUT-011 | DC-AUT-04 | U/FUN | — | email ' USER@Example.com ' | Gọi LoginRequest với fixture UT | user@example.com | P2 | EP/WB |
| TC-UT-AUT-012 | DC-AUT-01 | U/FUN | — | full_name số 123 | Gọi UpdateProfileRequest với fixture UT | giữ kiểu số trước validation | P2 | EP/WB |
| TC-IT-AUT-001 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04, FR-AUT-01, DC-AUT-02, FR-AUT-01, DC-AUT-06 | I/FUN | COND-AUT-001, COND-AUT-012, COND-AUT-022 | mặc định | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201; một user, CASH, 57 danh mục, token | P2 | EP/WB |
| TC-IT-AUT-002 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/FUN | COND-AUT-002 | email đã tồn tại | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-003 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/FUN | COND-AUT-004 | email đã tồn tại thêm khoảng trắng | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-004 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/REL | COND-AUT-005 | hai request cùng email đồng thời | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | chỉ một user và một bộ dữ liệu mặc định | P1 | EP/WB |
| TC-IT-AUT-005 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-010 | name A x101 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 full_name | P2 | BVA |
| TC-IT-AUT-006 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-011 | name số 123 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 full_name | P2 | EP/WB |
| TC-IT-AUT-007 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-020 | password và confirmation Abcd123 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | BVA |
| TC-IT-AUT-008 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-017 | password và confirmation Abcd1234 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA |
| TC-IT-AUT-009 | FR-AUT-01, DC-AUT-06 | I/FUN | COND-AUT-023 | confirmation Other123 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-010 | FR-AUT-01, NFR-REL-02 | I/REL | — | mock provisioner ném exception | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 500; rollback user, account, category, token | P2 | EP/WB |
| TC-IT-AUT-011 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | I/FUN | COND-AUT-025 | mock identity mới | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 200; một user, CASH, danh mục, token | P2 | EP/WB |
| TC-IT-AUT-012 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | I/FUN | COND-AUT-026 | mock identity đã tồn tại | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 200; đúng user, không tạo trùng | P2 | EP/WB |
| TC-IT-AUT-013 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | I/FUN | COND-AUT-027 | mock verifier ném InvalidGoogleToken | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 401; không tạo user hoặc token | P2 | EP/WB |
| TC-IT-AUT-014 | BR-AUT-01, FR-AUT-02 | I/FUN | — | subject mới, email đã tồn tại | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 409; không liên kết hoặc tạo token | P2 | EP/WB |
| TC-IT-AUT-015 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | I/FUN | COND-AUT-030 | id_token x8193 | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 422 id_token | P2 | BVA |
| TC-IT-AUT-016 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-031 | mặc định | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 200; token truy cập đúng user | P2 | EP/WB |
| TC-IT-AUT-017 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-032 | password Wrong123 | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 401; không tạo token | P2 | EP/WB |
| TC-IT-AUT-018 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-033 | email absent@example.com | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 401; không tạo token | P2 | EP/WB |
| TC-IT-AUT-019 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-035 | password số 12345678 | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-020 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | I/FUN | COND-AUT-036, COND-AUT-039 | token A, có user B | Chuẩn bị fixture M; gửi request M; kiểm tra response và DB | 200; chỉ dữ liệu A trên cả hai alias | P1 | EP/WB |
| TC-IT-AUT-021 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | I/FUN | COND-AUT-037 | full_name New Name | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 200; GET đọc lại tên mới; B không đổi | P2 | EP/WB |
| TC-IT-AUT-022 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | I/FUN | COND-AUT-038 | email changed@example.com | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 email; email không đổi | P1 | EP/WB |
| TC-IT-AUT-023 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | I/FUN | COND-AUT-040 | user_id B, full_name New Name | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 user_id; A và B không đổi | P1 | EP/WB |
| TC-IT-AUT-024 | FR-AUT-12, BR-AUT-05, DC-AUT-08, FR-AUT-12, DC-AUT-09, FR-AUT-12, BR-AUT-05, DC-AUT-09 | I/FUN | COND-AUT-041, COND-AUT-045, COND-AUT-049, COND-AUT-050 | mặc định; sau đó login mới và cũ | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 200; login mới 200, cũ 401 | P2 | EP/WB |
| TC-IT-AUT-025 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | I/FUN | COND-AUT-043 | current_password Wrong123 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB |
| TC-IT-AUT-026 | FR-AUT-12, DC-AUT-09 | I/FUN | COND-AUT-047 | password và confirmation FinMate123! | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-027 | NFR-SEC-12 | I/FUN | — | hai token A1,A2 và token B1 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 200; A1,B1 dùng được; A2 bị thu hồi | P1 | EP/WB |
| TC-IT-AUT-028 | FR-AUT-11, BR-AUT-06, NFR-SEC-05 | I/FUN | COND-AUT-051, COND-AUT-052 | token A1 | Chuẩn bị fixture O; gửi request O; kiểm tra response và DB | 204; token bị xóa; GET me 401 | P1 | EP/WB |
| TC-IT-AUT-029 | BR-AUT-06, NFR-SEC-05 | I/FUN | — | token A1, A2 và B1 | Chuẩn bị fixture O; gửi request O; kiểm tra response và DB | 204; A2,B1 vẫn dùng được | P1 | EP/WB |
| TC-IT-AUT-030 | FR-AUT-11, BR-AUT-06, NFR-SEC-05 | I/FUN | COND-AUT-053 | logout rồi login lại | Chuẩn bị fixture O; gửi request O; kiểm tra response và DB | token mới dùng được, token cũ 401 | P2 | EP/WB |
| TC-IT-AUT-031 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-006 | full_name A | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | EP/WB |
| TC-IT-AUT-032 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-007 | full_name A x100 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA |
| TC-IT-AUT-033 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-008 | bỏ full_name | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 full_name | P2 | EP/WB |
| TC-IT-AUT-034 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-009 | full_name rỗng | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 full_name | P2 | EP/WB |
| TC-IT-AUT-035 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-013 | bỏ email | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-036 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-014 | email rỗng | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-037 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-015 | email invalid-email | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-038 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-016 | email dài 256 ký tự | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | BVA |
| TC-IT-AUT-039 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-018 | password và confirmation Abcd12345 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA |
| TC-IT-AUT-040 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-019 | bỏ password | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-041 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-021 | password và confirmation số 12345678 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-042 | FR-AUT-01, DC-AUT-06 | I/FUN | COND-AUT-024 | bỏ confirmation | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-043 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-034 | bỏ password | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-044 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | I/FUN | COND-AUT-042 | bỏ current_password | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB |
| TC-IT-AUT-045 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | I/FUN | COND-AUT-044 | current_password số 12345678 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB |
| TC-IT-AUT-046 | FR-AUT-12, DC-AUT-09 | I/FUN | COND-AUT-046 | password và confirmation Abcd123 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | BVA |
| TC-IT-AUT-047 | FR-AUT-12, DC-AUT-09 | I/FUN | COND-AUT-048 | bỏ password | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-048 | DC-AUT-11 | I/FUN | — | bỏ id_token | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 422 id_token | P2 | EP/WB |
| TC-IT-AUT-049 | DC-AUT-11 | I/FUN | — | id_token rỗng | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 422 id_token | P2 | EP/WB |
| TC-IT-AUT-050 | DC-AUT-11 | I/FUN | — | id_token số 123 | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 422 id_token | P2 | EP/WB |
| TC-IT-AUT-051 | DC-AUT-01, FR-AUT-09 | I/FUN | — | full_name A | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 200; lưu A | P2 | EP/WB |
| TC-IT-AUT-052 | DC-AUT-01, FR-AUT-09 | I/FUN | — | full_name A x100 | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 200; lưu đúng | P2 | BVA |
| TC-IT-AUT-053 | DC-AUT-01 | I/FUN | — | full_name A x101 | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 full_name | P2 | BVA |
| TC-IT-AUT-054 | DC-AUT-01 | I/FUN | — | full_name rỗng | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 full_name | P2 | EP/WB |
| TC-IT-AUT-055 | DC-AUT-01 | I/FUN | — | full_name số 123 | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 full_name | P2 | EP/WB |
| TC-IT-AUT-056 | DC-AUT-06 | I/FUN | — | bỏ confirmation | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-057 | DC-AUT-06 | I/FUN | — | confirmation Other123 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-058 | BR-AUT-02 | I/FUN | — | user Google không có hash | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 401; không tạo token | P2 | EP/WB |
| TC-IT-AUT-059 | BR-AUT-05 | I/FUN | — | user Google không có hash | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB |
| TC-IT-AUT-060 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/FUN | COND-AUT-003 | email đã tồn tại viết hoa | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-061 | DC-AUT-02 | I/FUN | — | email hợp lệ dài 254 ký tự | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA |
| TC-IT-AUT-072 | DC-AUT-02 | I/FUN | — | email hợp lệ dài 253 ký tự | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA |
| TC-IT-AUT-073 | DC-AUT-02 | I/FUN | — | email ASCII dài 255 ký tự | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | BVA |
| TC-IT-AUT-062 | DC-AUT-05 | I/FUN | — | password rỗng | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-063 | DC-AUT-02 | I/FUN | — | bỏ email | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-064 | DC-AUT-02 | I/FUN | — | email rỗng | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-065 | DC-AUT-02 | I/FUN | — | email invalid-email | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 email | P2 | EP/WB |
| TC-IT-AUT-066 | DC-AUT-02 | I/FUN | — | email dài 256 ký tự | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 email | P2 | BVA |
| TC-IT-AUT-067 | DC-AUT-07 | I/FUN | — | password rỗng | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-068 | DC-AUT-08 | I/FUN | — | current_password rỗng | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB |
| TC-IT-AUT-069 | DC-AUT-09 | I/FUN | — | password mới rỗng | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-070 | DC-AUT-09 | I/FUN | — | password và confirmation số 12345678 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB |
| TC-IT-AUT-071 | DC-AUT-11 | I/FUN | — | id_token x8192, mock identity hợp lệ | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 200; verifier được gọi | P2 | BVA |

### Tái sử dụng và giới hạn
Đọc AuthApiTest (12 methods) và UserProfileApiTest (9 methods) trên testing/backend; giữ nguyên baseline. Tái sử dụng assertion đăng ký, login/logout, Google mock, hồ sơ, đổi mật khẩu; bổ sung dataset độc lập cho validation gộp, kiểm tra DB/token, login sau đổi mật khẩu. Không coi method hiện có là PASS trước khi chạy. Google 025–029 chỉ bao phủ một phần (NC-04, chưa xác minh token thật). Facebook/Apple FR-AUT-03/04/07/08 chưa triển khai (NC-03). System Test và rate limit thuộc phạm vi riêng. Các biến thể tương đương và tổ hợp dư thừa chưa chọn (NC-05). Nghi vấn TC-006: RegisterRequest ép kiểu số thành chuỗi; giữ expected 422, xác nhận bằng thực thi. TC-061: kiểm tra giới hạn email theo DC, nếu validator từ chối ghi sai lệch và xác minh nguyên nhân. Không sửa sản phẩm.


## ACC — Bộ bàn giao backend (12 UT, 157 IT)

Fixture độc lập, user A có token thật, user B độc lập. create = POST /api/v1/accounts, mặc định account_name BIDV cá nhân, account_type REGULAR, bank_name BIDV, bank_account_number 00123456789, initial_balance 1000.00. duplicate: tạo trước cặp mặc định, trừ concurrent dùng cặp mới và hai kết nối độc lập với fixture committed. patch = PATCH /api/v1/accounts/{id}, nguồn REGULAR của A chưa có giao dịch trừ khi nêu khác; đổi initial mặc định 1500. balance = seed nguồn A 1000 và B 500 cùng chủ, giao dịch COMPLETED trước now trừ khi nêu khác, GET list/detail/summary. status: REGULAR 1000, thu 200 chi 100, patch status; các ca từ chối tạo dùng nguồn INACTIVE và payload hợp lệ của TXN/REC/SAV theo API contract; kiểm tra DB không đổi. list = GET /api/v1/accounts, fixture 105 nguồn (riêng filter có đủ loại/trạng thái, giá trị khác nhau); query theo dữ liệu. security dùng token thật, reset guard giữa request; kiểm tra response và DB. risk dùng service GoalBalanceService hoặc GET detail/summary tương ứng. Các ca 422 kiểm tra trường validation; mọi ca từ chối kiểm tra không thay đổi dữ liệu. Ca 200/201 kiểm tra response và DB, trạng thái mặc định ACTIVE khi tạo. Không chạy production.

UT gọi prepareForValidation của StoreAccountRequest hoặc UpdateAccountRequest độc lập, không DB; kiểm tra input sau chuẩn hóa. Các ca characterization không tự đặt BR. Các ca timeline chuyển TXN: chi 99.99/100/100.01 trên 100, chi 110 rồi thu 20 và ngược lại, transfer 100/100.01, nhận 50 rồi chi 150, cancelled, future gây âm, cùng timestamp thu/chi theo ID. SAV tiếp nhận ACC-059–062 và available=0/âm. Không cấp mã ACC cho các ca chuyển. TC status liên module tham chiếu lại khi thiết kế TXN/REC/SAV. Tái sử dụng 8 methods AccountApiTest; không coi là PASS trước thực thi. Các tổ hợp lọc/sort tương đương và biến thể dư thừa NC-05.

| TC | Yêu cầu | Mức/loại | Condition | Dữ liệu | Bước | Expected | Ưu tiên | Kỹ thuật |
|---|---|---|---|---|---|---|---|---|
| TC-UT-ACC-001 | DC-ACC-01 | U/FUN | — | account_name:  BIDV  | Gọi StoreAccountRequest::prepareForValidation | BIDV | P2 | EP/WB |
| TC-UT-ACC-002 | DC-ACC-03 | U/FUN | — | bank_name:  VCB  | Gọi StoreAccountRequest::prepareForValidation | VCB | P2 | EP/WB |
| TC-UT-ACC-003 | DC-ACC-04 | U/FUN | — | bank_account_number:  00123  | Gọi StoreAccountRequest::prepareForValidation | 00123 | P2 | EP/WB |
| TC-UT-ACC-004 | DC-ACC-01 | U/FUN | — | account_name: số 123 | Gọi StoreAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB |
| TC-UT-ACC-005 | DC-ACC-03 | U/FUN | — | bank_name: số 123 | Gọi StoreAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB |
| TC-UT-ACC-006 | DC-ACC-04 | U/FUN | — | bank_account_number: số 123 | Gọi StoreAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB |
| TC-UT-ACC-007 | DC-ACC-01 | U/FUN | — | account_name:  BIDV  | Gọi UpdateAccountRequest::prepareForValidation | BIDV | P2 | EP/WB |
| TC-UT-ACC-008 | DC-ACC-03 | U/FUN | — | bank_name:  VCB  | Gọi UpdateAccountRequest::prepareForValidation | VCB | P2 | EP/WB |
| TC-UT-ACC-009 | DC-ACC-04 | U/FUN | — | bank_account_number:  00123  | Gọi UpdateAccountRequest::prepareForValidation | 00123 | P2 | EP/WB |
| TC-UT-ACC-010 | DC-ACC-01 | U/FUN | — | account_name: số 123 | Gọi UpdateAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB |
| TC-UT-ACC-011 | DC-ACC-03 | U/FUN | — | bank_name: số 123 | Gọi UpdateAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB |
| TC-UT-ACC-012 | DC-ACC-04 | U/FUN | — | bank_account_number: số 123 | Gọi UpdateAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB |
| TC-IT-ACC-001 | FR-ACC-01, BR-ACC-01, BR-ACC-02 | I/FUN | COND-ACC-002 | đăng nhập lại 2 lần | Fixture login; thực hiện thao tác; kiểm tra response/DB | đúng một CASH | P2 | EP/WB |
| TC-IT-ACC-002 | FR-ACC-01, BR-ACC-01, BR-ACC-02, FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-003, COND-ACC-012 | CASH, bỏ bank fields | Fixture create; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB |
| TC-IT-ACC-003 | FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-010 | account_type = REGULAR | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-ACC-004 | FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-011 | account_type = SAVINGS | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-ACC-005 | FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-013 | account_type = CREDIT | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-006 | FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-014 | account_type = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-007 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-004 | account_name = A | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-ACC-008 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-005 | account_name = A x100 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | BVA |
| TC-IT-ACC-009 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-006 | account_name = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-010 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-007 | account_name = rỗng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-011 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-008 | account_name = A x101 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-012 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-009 | account_name = số 123 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-013 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-015 | bank_name = A | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-ACC-014 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-016 | bank_name = A x100 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | BVA |
| TC-IT-ACC-015 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-017 | bank_name = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-016 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-018 | bank_name = rỗng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-017 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-019 | bank_name = A x101 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-018 | DC-ACC-03 | I/FUN | — | bank_name = số 123 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-019 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-020 | bank_account_number = 1 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-ACC-020 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-021 | bank_account_number = 1 x50 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | BVA |
| TC-IT-ACC-021 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-022 | bank_account_number = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-022 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-023 | bank_account_number = rỗng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-023 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-024 | bank_account_number = 1 x51 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-024 | DC-ACC-04 | I/FUN | — | bank_account_number = số 123 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-025 | DC-ACC-04 | I/FUN | — | bank_account_number = 001234 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201; giữ số 0 đầu | P2 | EP/WB |
| TC-IT-ACC-026 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-025 | cùng bank và số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB |
| TC-IT-ACC-027 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-026 | khác bank cùng số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-ACC-028 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-027 | cùng bank khác số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-ACC-029 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-028 | B tạo cùng cặp | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-ACC-030 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/REL | COND-ACC-029 | hai request đồng thời cùng cặp mới | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | một 201, một 409; đúng một nguồn | P2 | EP/WB |
| TC-IT-ACC-031 | BR-ACC-04, DC-ACC-05 | I/FUN | — | bank bidv cùng số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB |
| TC-IT-ACC-032 | BR-ACC-04, DC-ACC-05 | I/FUN | — | bank có khoảng trắng cùng số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB |
| TC-IT-ACC-033 | BR-ACC-04, DC-ACC-05 | I/FUN | — | cặp cũ INACTIVE | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB |
| TC-IT-ACC-034 | BR-ACC-04, DC-ACC-05 | I/FUN | — | SAVINGS trùng REGULAR | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB |
| TC-IT-ACC-035 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-030 | initial_balance = 0 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P1 | EP/WB |
| TC-IT-ACC-036 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-031 | initial_balance = 0.01 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P1 | BVA |
| TC-IT-ACC-037 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-032 | initial_balance = 9999999999999.99 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P1 | BVA |
| TC-IT-ACC-038 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-033 | initial_balance = -0.01 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | BVA |
| TC-IT-ACC-039 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-034 | initial_balance = 10000000000000 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB |
| TC-IT-ACC-040 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-035 | initial_balance = 0.001 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB |
| TC-IT-ACC-041 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-036 | initial_balance = abc | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB |
| TC-IT-ACC-042 | DC-ACC-06 | I/FUN | — | initial_balance = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201; 0.00 | P2 | EP/WB |
| TC-IT-ACC-043 | FR-ACC-02, FR-ACC-06, BR-ACC-05, DC-ACC-07, FR-ACC-02, DC-COM-07, NFR-SEC-06 | I/FUN | COND-ACC-037, COND-ACC-083 | current_balance=999999 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | BVA |
| TC-IT-ACC-044 | FR-ACC-02, DC-COM-02, NFR-SEC-06 | I/FUN | COND-ACC-080 | user_id=B | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-045 | FR-ACC-02, DC-COM-06, NFR-SEC-06 | I/FUN | COND-ACC-081 | status=INACTIVE | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-046 | FR-ACC-02, DC-COM-03, NFR-SEC-06 | I/FUN | COND-ACC-082 | account_id=ID khác | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-047 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-039 | không giao dịch | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB |
| TC-IT-ACC-048 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-040 | thu 200 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1200 | P1 | EP/WB |
| TC-IT-ACC-049 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-041 | chi 200 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=800 | P1 | EP/WB |
| TC-IT-ACC-050 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02, FR-ACC-05, BR-ACC-06 | I/FUN | COND-ACC-042, COND-ACC-043, COND-ACC-047 | transfer A→B 200 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=800 B=700 tổng=1500 | P1 | EP/WB |
| TC-IT-ACC-051 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-044 | thu 200 ngày mai | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB |
| TC-IT-ACC-052 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-044 | chi 200 ngày mai | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB |
| TC-IT-ACC-053 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-045 | thu 200 CANCELLED | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB |
| TC-IT-ACC-054 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-045 | chi 200 CANCELLED | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB |
| TC-IT-ACC-055 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-045 | transfer 200 CANCELLED | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 B=500 | P1 | EP/WB |
| TC-IT-ACC-056 | FR-ACC-05, BR-ACC-06 | I/FUN | COND-ACC-046 | A và B không giao dịch | Fixture balance; thực hiện thao tác; kiểm tra response/DB | tổng=1500 | P1 | EP/WB |
| TC-IT-ACC-057 | FR-ACC-05, BR-ACC-06 | I/FUN | COND-ACC-048 | user khác có 5000 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | tổng=1500 | P1 | EP/WB |
| TC-IT-ACC-058 | FR-ACC-05, BR-ACC-06 | I/FUN | COND-ACC-046 | B INACTIVE | Fixture balance; thực hiện thao tác; kiểm tra response/DB | active=1000 all=1500 | P1 | EP/WB |
| TC-IT-ACC-059 | BR-ACC-05, NFR-REL-02 | I/FUN | — | A đầu 0.30, chi 0.10 và 0.20 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=0.00; timeline không exception | P2 | EP/WB |
| TC-IT-ACC-060 | BR-ACC-05, NFR-REL-02 | I/FUN | — | A đầu 100, chi 0.01 x100 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=99.00; timeline không exception | P2 | BVA |
| TC-IT-ACC-061 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-049 | tên New Name | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; lưu tên | P2 | EP/WB |
| TC-IT-ACC-062 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-050 | initial_balance=1500, chưa giao dịch | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; current=1500 | P1 | EP/WB |
| TC-IT-ACC-063 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau thu | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB |
| TC-IT-ACC-064 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau chi | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB |
| TC-IT-ACC-065 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau transfer đi | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB |
| TC-IT-ACC-066 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau transfer đến | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB |
| TC-IT-ACC-067 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau CANCELLED | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB |
| TC-IT-ACC-068 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau giao dịch tương lai | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB |
| TC-IT-ACC-069 | BR-ACC-07 | I/FUN | — | gửi lại initial_balance cũ khi đã giao dịch | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; không đổi (characterization) | P2 | EP/WB |
| TC-IT-ACC-070 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-052 | account_type=SAVINGS | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-071 | FR-ACC-02, FR-ACC-06, BR-ACC-05, DC-ACC-07 | I/FUN | COND-ACC-038 | current_balance=9999 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB |
| TC-IT-ACC-072 | BR-ACC-04 | I/FUN | — | đổi bank và số sang cặp mới | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-ACC-073 | BR-ACC-04 | I/FUN | — | đổi sang cặp nguồn khác | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB |
| TC-IT-ACC-074 | BR-ACC-04 | I/FUN | — | giữ cặp chính nguồn | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-ACC-075 | BR-ACC-03 | I/FUN | — | CASH thêm bank_name | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-076 | BR-ACC-03 | I/FUN | — | CASH thêm bank_account_number | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-077 | DC-ACC-01 | I/FUN | — | account_name = A | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-ACC-078 | DC-ACC-01 | I/FUN | — | account_name = A x100 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | BVA |
| TC-IT-ACC-079 | DC-ACC-01 | I/FUN | — | account_name = A x101 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-080 | DC-ACC-01 | I/FUN | — | account_name = rỗng | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-081 | DC-ACC-01 | I/FUN | — | account_name = số 123 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-082 | DC-ACC-03 | I/FUN | — | bank_name = rỗng | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-083 | DC-ACC-03 | I/FUN | — | bank_name = A x101 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-084 | DC-ACC-03 | I/FUN | — | bank_name = số 123 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-085 | DC-ACC-04 | I/FUN | — | bank_account_number = rỗng | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-086 | DC-ACC-04 | I/FUN | — | bank_account_number = 1 x51 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-087 | DC-ACC-04 | I/FUN | — | bank_account_number = số 123 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-088 | DC-ACC-06 | I/FUN | — | initial_balance = 0 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-ACC-089 | DC-ACC-06 | I/FUN | — | initial_balance = 0.01 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | BVA |
| TC-IT-ACC-090 | DC-ACC-06 | I/FUN | — | initial_balance = 9999999999999.99 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | BVA |
| TC-IT-ACC-091 | DC-ACC-06 | I/FUN | — | initial_balance = -0.01 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-092 | DC-ACC-06 | I/FUN | — | initial_balance = 10000000000000 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-093 | DC-ACC-06 | I/FUN | — | initial_balance = 0.001 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-094 | DC-ACC-06 | I/FUN | — | initial_balance = abc | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-095 | DC-ACC-09 | I/FUN | — | status=DELETED | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-096 | NFR-SEC-06 | I/FUN | — | user_id=B | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-097 | NFR-SEC-06 | I/FUN | — | account_id=ID khác | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-098 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-053 | ngừng REGULAR có thu 200 chi 100 | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; INACTIVE; current=1100; GET detail và lịch sử giữ nguyên | P2 | EP/WB |
| TC-IT-ACC-099 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-054 | ngừng CASH | Fixture status; thực hiện thao tác; kiểm tra response/DB | 409; ACTIVE | P2 | EP/WB |
| TC-IT-ACC-100 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-055 | thu vào INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; không tạo | P2 | EP/WB |
| TC-IT-ACC-101 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-055 | chi từ INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; không tạo | P2 | EP/WB |
| TC-IT-ACC-102 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-055 | transfer từ INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; hai nguồn không đổi | P2 | EP/WB |
| TC-IT-ACC-103 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-055 | transfer đến INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; hai nguồn không đổi | P2 | EP/WB |
| TC-IT-ACC-104 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-056 | tạo lịch dùng INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; không tạo lịch | P2 | EP/WB |
| TC-IT-ACC-105 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-057 | đóng góp từ INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; không tạo đóng góp | P2 | EP/WB |
| TC-IT-ACC-106 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-058 | kích hoạt lại | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; ACTIVE | P2 | EP/WB |
| TC-IT-ACC-107 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-058 | kích hoạt rồi tạo thu 200 | Fixture status; thực hiện thao tác; kiểm tra response/DB | thành công; current tăng 200 | P2 | EP/WB |
| TC-IT-ACC-108 | FR-ACC-03, DC-COM-04, FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-063, COND-ACC-069 | không page/per_page | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; page=1 per_page=15 | P2 | BVA |
| TC-IT-ACC-109 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-064 | page = 1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; page=1 | P2 | BVA |
| TC-IT-ACC-110 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-065 | page = 0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-111 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-066 | page = -1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-112 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-067 | page = 1.5 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-113 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-068 | page = abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-114 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-070 | per_page = 1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; 1 record | P2 | BVA |
| TC-IT-ACC-115 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-071 | per_page = 50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; 50 records | P2 | BVA |
| TC-IT-ACC-116 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-072 | per_page = 100 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; 100 records | P2 | BVA |
| TC-IT-ACC-117 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-073 | per_page = 0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-118 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-074 | per_page = -1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-119 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-075 | per_page = 101 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-120 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-076 | per_page = 1.5 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-121 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-077 | per_page = abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA |
| TC-IT-ACC-122 | FR-ACC-03, DC-COM-04, DC-COM-05 | I/FUN | COND-ACC-078 | page 1 và 2, per_page=50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 50 mỗi trang; không trùng ID | P1 | BVA |
| TC-IT-ACC-123 | FR-ACC-03, DC-COM-04, DC-COM-05 | I/FUN | COND-ACC-079 | page=4 per_page=50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng | P1 | BVA |
| TC-IT-ACC-124 | DC-COM-04, DC-COM-05 | I/FUN | — | page=3 per_page=50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 5 records; total=105 | P2 | BVA |
| TC-IT-ACC-125 | DC-COM-04, DC-COM-05 | I/FUN | — | fixture không nguồn | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng; total=0 | P2 | EP/WB |
| TC-IT-ACC-126 | DC-COM-04, DC-COM-05 | I/FUN | — | cùng giá trị sort, đọc nhiều trang | Fixture list; thực hiện thao tác; kiểm tra response/DB | ổn định, không trùng/mất ID | P2 | EP/WB |
| TC-IT-ACC-127 | FR-ACC-03 | I/FUN | — | type=CASH | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ CASH | P2 | EP/WB |
| TC-IT-ACC-128 | FR-ACC-03 | I/FUN | — | type=REGULAR | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ REGULAR | P2 | EP/WB |
| TC-IT-ACC-129 | FR-ACC-03 | I/FUN | — | type=SAVINGS | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ SAVINGS | P2 | EP/WB |
| TC-IT-ACC-130 | FR-ACC-03 | I/FUN | — | type=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-131 | FR-ACC-03 | I/FUN | — | status=ACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ ACTIVE | P2 | EP/WB |
| TC-IT-ACC-132 | FR-ACC-03 | I/FUN | — | status=INACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ INACTIVE | P2 | EP/WB |
| TC-IT-ACC-133 | FR-ACC-03 | I/FUN | — | status=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-134 | FR-ACC-03 | I/FUN | — | type=REGULAR&status=ACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | thỏa cả hai | P2 | EP/WB |
| TC-IT-ACC-135 | FR-ACC-03 | I/FUN | — | filter không khớp | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng | P2 | EP/WB |
| TC-IT-ACC-136 | FR-ACC-03 | I/FUN | — | sort=account_name&direction=asc | Fixture list; thực hiện thao tác; kiểm tra response/DB | tên tăng | P2 | EP/WB |
| TC-IT-ACC-137 | FR-ACC-03 | I/FUN | — | sort=account_name&direction=desc | Fixture list; thực hiện thao tác; kiểm tra response/DB | tên giảm | P2 | EP/WB |
| TC-IT-ACC-138 | FR-ACC-03 | I/FUN | — | sort=initial_balance&direction=asc | Fixture list; thực hiện thao tác; kiểm tra response/DB | số tăng | P2 | EP/WB |
| TC-IT-ACC-139 | FR-ACC-03 | I/FUN | — | sort=initial_balance&direction=desc | Fixture list; thực hiện thao tác; kiểm tra response/DB | số giảm | P2 | EP/WB |
| TC-IT-ACC-140 | FR-ACC-03 | I/FUN | — | sort=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-141 | FR-ACC-03 | I/FUN | — | direction=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-ACC-142 | FR-ACC-03 | I/FUN | — | không sort/direction | Fixture list; thực hiện thao tác; kiểm tra response/DB | created_at giảm | P2 | EP/WB |
| TC-IT-ACC-143 | FR-ACC-03 | I/FUN | — | sort=account_type | Fixture list; thực hiện thao tác; kiểm tra response/DB | loại giảm | P2 | EP/WB |
| TC-IT-ACC-144 | FR-ACC-03 | I/FUN | — | sort=status | Fixture list; thực hiện thao tác; kiểm tra response/DB | status giảm | P2 | EP/WB |
| TC-IT-ACC-145 | NFR-SEC-02 | I/SEC | — | A list | Fixture security; thực hiện thao tác; kiểm tra response/DB | không có B | P2 | EP/WB |
| TC-IT-ACC-146 | NFR-SEC-02 | I/SEC | — | A GET ID B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404 | P2 | EP/WB |
| TC-IT-ACC-147 | NFR-SEC-02 | I/SEC | — | A PATCH ID B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404; B không đổi | P2 | EP/WB |
| TC-IT-ACC-148 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-ACC-084 | list không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB |
| TC-IT-ACC-149 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-ACC-085 | list token sai | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB |
| TC-IT-ACC-150 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-ACC-086 | list token đã thu hồi | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB |
| TC-IT-ACC-151 | NFR-SEC-01 | I/SEC | — | POST không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB |
| TC-IT-ACC-152 | NFR-SEC-01 | I/SEC | — | PATCH không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB |
| TC-IT-ACC-153 | NFR-SEC-01 | I/SEC | — | GET detail không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB |
| TC-IT-ACC-154 | NFR-SEC-01 | I/SEC | — | GET summary không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB |
| TC-IT-ACC-155 | BR-ACC-12 | I/FUN | — | initial 1000, reserved 800, không txn; patch initial 500 | Fixture risk; thực hiện thao tác; kiểm tra response/DB | characterization: nếu thành công available=-300 shortfall=300 | P1 | EP/WB |
| TC-IT-ACC-156 | BR-ACC-05 | I/FUN | — | A=1000; thu 10 trước t, 20 tại t, 40 sau t; đồng bộ PHP/DB | Fixture risk; thực hiện thao tác; kiểm tra response/DB | tại t current=1030, summary nhất quán | P1 | EP/WB |
| TC-IT-ACC-157 | BR-ACC-06 | I/FUN | — | hai nguồn 6000000000000 mỗi nguồn | Fixture risk; thực hiện thao tác; kiểm tra response/DB | characterization: ghi response và khả năng biểu diễn tổng 12000000000000; không mất dữ liệu | P1 | EP/WB |


## CAT — Bộ bàn giao backend (33 UT, 181 IT)

Fixture độc lập A/B, token Sanctum thật; reset guard giữa request. create POST /api/v1/categories mặc định category_name Ăn uống cá nhân, category_type EXPENSE, icon food, need_type ESSENTIAL, parent_category_id null. patch PATCH /api/v1/categories/{id}, danh mục ACTIVE của A; name/icon/need/type/status là các trường category_name/icon/need_type/category_type/status. hierarchy cây A→B→C cùng chủ và loại, thêm gốc khác khi cần; create hoặc patch theo mô tả. unique tạo trước danh mục tên Ăn uống trong phạm vi nêu, thử tạo/rename/reparent cùng tên; parent-risk tạo cây có trạng thái nêu. concurrent dùng hai kết nối độc lập, fixture committed, barrier và kiểm tra DB cuối; không transaction bao ngoài. status dùng DELETE để ngừng, PATCH status ACTIVE để kích hoạt, GET detail kiểm tra availability. txn dùng nguồn ACTIVE 1000, giao dịch 100, payload hợp lệ theo TXN; báo cáo cùng kỳ có giao dịch chi 100. list GET /api/v1/categories với 105 danh mục A, đủ loại/trạng thái, tree=false; tree fixture theo mô tả, GET tree=true trừ khi nêu khác. security dùng endpoint theo thao tác, token thật hoặc token lỗi. Mọi 422 kiểm tra trường lỗi; mọi từ chối kiểm tra DB không đổi; thành công kiểm tra response, ID, DB. UT activeParentPath dùng Eloquent Collection keyed by ID trong bộ nhớ, A→B→C và D nhánh khác; FormRequest gọi prepareForValidation không DB. Không chạy production.

CAT-01/02: expected nghiệp vụ đã trao đổi nhưng BR-CAT-10–15/DC-CAT-10 chưa có trong đặc tả hiện tại; giữ TC kiểm chứng, chưa kết luận FAIL nghiệp vụ cho đến khi xác nhận căn cứ. CAT-03/04: kiểm chứng đồng thời và cây lọc, characterization nếu chưa có quy tắc. Tái sử dụng 9 methods CategoryApiTest; không coi là PASS trước thực thi. COND-CAT-034 chờ System Test. Các biến thể boolean yes/no/on/off và tổ hợp trạng thái dư thừa NC-05. Các TC liên module tham chiếu lại tại TXN/RPT.

| TC | Yêu cầu | Mức/loại | Condition | Dữ liệu | Bước | Expected | Ưu tiên | Kỹ thuật |
|---|---|---|---|---|---|---|---|---|
| TC-UT-CAT-001 | BR-CAT-06 | U/FUN | — | A ACTIVE gốc | Gọi activeParentPath với fixture UT | [] | P2 | EP/WB |
| TC-UT-CAT-002 | BR-CAT-06 | U/FUN | — | A INACTIVE | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-003 | BR-CAT-06 | U/FUN | — | B ACTIVE dưới A ACTIVE | Gọi activeParentPath với fixture UT | [A] | P2 | EP/WB |
| TC-UT-CAT-004 | BR-CAT-06 | U/FUN | — | C ACTIVE dưới B,A ACTIVE | Gọi activeParentPath với fixture UT | [A,B] | P2 | EP/WB |
| TC-UT-CAT-005 | BR-CAT-06 | U/FUN | — | C INACTIVE | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-006 | BR-CAT-06 | U/FUN | — | B INACTIVE, C ACTIVE | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-007 | BR-CAT-06 | U/FUN | — | A INACTIVE, B,C ACTIVE | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-008 | BR-CAT-06 | U/FUN | — | D nhánh khác INACTIVE; kiểm tra C | Gọi activeParentPath với fixture UT | [A,B] | P2 | EP/WB |
| TC-UT-CAT-009 | BR-CAT-06 | U/FUN | — | A ACTIVE có con | Gọi activeParentPath với fixture UT | [] | P2 | EP/WB |
| TC-UT-CAT-010 | BR-CAT-06 | U/FUN | — | ID không tồn tại | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-011 | BR-CAT-06 | U/FUN | — | cha thiếu trong collection | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-012 | BR-CAT-06 | U/FUN | — | A tự tham chiếu | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-013 | BR-CAT-06 | U/FUN | — | A→B→A | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-014 | BR-CAT-06 | U/FUN | — | A→B→C→A | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-015 | BR-CAT-06 | U/FUN | — | collection rỗng | Gọi activeParentPath với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-016 | DC-CAT-01 | U/FUN | — | name ' Ăn uống ' | Gọi StoreCategoryRequest với fixture UT | Ăn uống | P2 | EP/WB |
| TC-UT-CAT-017 | DC-CAT-03 | U/FUN | — | icon ' food ' | Gọi StoreCategoryRequest với fixture UT | food | P2 | EP/WB |
| TC-UT-CAT-018 | DC-CAT-01 | U/FUN | — | name số | Gọi StoreCategoryRequest với fixture UT | giữ số | P2 | EP/WB |
| TC-UT-CAT-019 | DC-CAT-03 | U/FUN | — | icon số | Gọi StoreCategoryRequest với fixture UT | giữ số | P2 | EP/WB |
| TC-UT-CAT-020 | DC-CAT-03 | U/FUN | — | icon null | Gọi StoreCategoryRequest với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-021 | DC-CAT-01 | U/FUN | — | name ' Ăn uống ' | Gọi UpdateCategoryRequest với fixture UT | Ăn uống | P2 | EP/WB |
| TC-UT-CAT-022 | DC-CAT-03 | U/FUN | — | icon ' food ' | Gọi UpdateCategoryRequest với fixture UT | food | P2 | EP/WB |
| TC-UT-CAT-023 | DC-CAT-01 | U/FUN | — | name số | Gọi UpdateCategoryRequest với fixture UT | giữ số | P2 | EP/WB |
| TC-UT-CAT-024 | DC-CAT-03 | U/FUN | — | icon số | Gọi UpdateCategoryRequest với fixture UT | giữ số | P2 | EP/WB |
| TC-UT-CAT-025 | DC-CAT-03 | U/FUN | — | icon null | Gọi UpdateCategoryRequest với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-026 | FR-CAT-06 | U/FUN | — | true | Gọi IndexCategoryRequest với fixture UT | true | P2 | EP/WB |
| TC-UT-CAT-027 | FR-CAT-06 | U/FUN | — | false | Gọi IndexCategoryRequest với fixture UT | false | P2 | EP/WB |
| TC-UT-CAT-028 | FR-CAT-06 | U/FUN | — | 'true' | Gọi IndexCategoryRequest với fixture UT | true | P2 | EP/WB |
| TC-UT-CAT-029 | FR-CAT-06 | U/FUN | — | 'false' | Gọi IndexCategoryRequest với fixture UT | false | P2 | EP/WB |
| TC-UT-CAT-030 | FR-CAT-06 | U/FUN | — | '1' | Gọi IndexCategoryRequest với fixture UT | true | P2 | EP/WB |
| TC-UT-CAT-031 | FR-CAT-06 | U/FUN | — | '0' | Gọi IndexCategoryRequest với fixture UT | false | P2 | EP/WB |
| TC-UT-CAT-032 | FR-CAT-06 | U/FUN | — | 'abc' | Gọi IndexCategoryRequest với fixture UT | null | P2 | EP/WB |
| TC-UT-CAT-033 | FR-CAT-06 | U/FUN | — | thiếu tree | Gọi IndexCategoryRequest với fixture UT | không bổ sung | P2 | EP/WB |
| TC-IT-CAT-001 | FR-CAT-01, BR-CAT-01 | I/FUN | COND-CAT-002 | login lại hai lần | Fixture default; thực hiện thao tác; kiểm tra response/DB | số lượng và ID danh mục không đổi | P2 | EP/WB |
| TC-IT-CAT-002 | FR-CAT-01, BR-CAT-01 | I/FUN | COND-CAT-003 | đăng ký A và B | Fixture default; thực hiện thao tác; kiểm tra response/DB | mỗi bộ đúng chủ, đủ thu chi | P1 | EP/WB |
| TC-IT-CAT-003 | BR-CAT-01 | I/FUN | — | ngừng một danh mục mặc định | Fixture default; thực hiện thao tác; kiểm tra response/DB | 57 bản ghi giữ nguyên, một INACTIVE | P2 | EP/WB |
| TC-IT-CAT-004 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-004 | name A | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-005 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-005 | name 100 ký tự | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-006 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-006 | thiếu name | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-007 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-007 | name rỗng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-008 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-008 | name 101 ký tự | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-009 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-009 | name số 123 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-010 | DC-CAT-01 | I/FUN | — | name toàn khoảng trắng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-011 | DC-CAT-01 | I/FUN | — | name ' Ăn uống ' | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201; lưu Ăn uống | P2 | EP/WB |
| TC-IT-CAT-012 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02, FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-010, COND-CAT-035 | type INCOME, need=null | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-013 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02, FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-011, COND-CAT-025 | type EXPENSE, parent=null | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-014 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | I/FUN | COND-CAT-012 | thiếu type | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-015 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | I/FUN | COND-CAT-013 | type TRANSFER | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-016 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | I/FUN | COND-CAT-014 | type INVALID | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-017 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-015 | bỏ icon | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-018 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-015 | icon null | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-019 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-016 | icon 100 ký tự | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-020 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-017 | icon 101 ký tự | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-021 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-018 | icon số | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-022 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-019 | need REQUIRED | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-023 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-020 | need ESSENTIAL | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-024 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-021 | need WANT | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-025 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-022 | need null | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-026 | DC-CAT-04 | I/FUN | — | bỏ need | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201; null | P2 | EP/WB |
| TC-IT-CAT-027 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-023 | need INVALID | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-028 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-024 | need số | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-029 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-036 | INCOME need REQUIRED | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-030 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-036 | INCOME need ESSENTIAL | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-031 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-036 | INCOME need WANT | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-032 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-026 | tạo con cùng chủ cùng loại | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB |
| TC-IT-CAT-033 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-027 | tạo con dưới cha B | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB |
| TC-IT-CAT-034 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-028 | EXPENSE dưới INCOME | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-035 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-029 | cha không tồn tại | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-036 | DC-CAT-05 | I/FUN | — | cha ID 0 | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-037 | DC-CAT-05 | I/FUN | — | cha ID -1 | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-038 | DC-CAT-05 | I/FUN | — | cha ID 1.5 | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-039 | DC-CAT-05 | I/FUN | — | cha ID abc | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-040 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-032 | tạo lần lượt cấp 3 và 4 | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 201 mỗi lần; đúng liên kết | P2 | EP/WB |
| TC-IT-CAT-041 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-030 | patch cha thành chính nó | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-042 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-031 | patch cha thành con trực tiếp | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-043 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-031 | patch cha thành cháu | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-044 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-033 | chuyển nhánh sang gốc khác | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 200; giữ quan hệ con | P2 | EP/WB |
| TC-IT-CAT-045 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-027 | patch cha khác chủ | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB |
| TC-IT-CAT-046 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-028 | patch cha khác loại | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-047 | BR-CAT-09 | I/FUN | — | patch parent=null | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 200; thành gốc | P2 | EP/WB |
| TC-IT-CAT-048 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-029 | patch cha không tồn tại | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-049 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | hai gốc cùng tên loại chủ | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối bản ghi thứ hai | P1 | EP/WB |
| TC-IT-CAT-050 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | hai con cùng tên cùng cha | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-051 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | khác hoa thường | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-052 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | khác khoảng trắng đầu cuối | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-053 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | trùng tên INACTIVE | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-054 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | cùng tên khác cha | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB |
| TC-IT-CAT-055 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | cùng tên khác loại | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB |
| TC-IT-CAT-056 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | cùng tên khác user | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB |
| TC-IT-CAT-057 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | rename trùng | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-058 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | reparent gây trùng | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-059 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | giữ tên chính nó | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB |
| TC-IT-CAT-060 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | — | hai create đồng thời cùng tên | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chỉ một bản ghi | P1 | EP/WB |
| TC-IT-CAT-061 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | — | tạo con dưới cha INACTIVE | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-062 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | — | tạo con dưới cha ACTIVE ông INACTIVE | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-063 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | — | reparent sang cha INACTIVE | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-064 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | — | reparent sang cha ACTIVE tổ tiên INACTIVE | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB |
| TC-IT-CAT-065 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | — | reactivate toàn tổ tiên rồi tạo con | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB |
| TC-IT-CAT-066 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | — | rename con dưới cha INACTIVE, không đổi cha | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | chấp nhận; vẫn unavailable | P1 | EP/WB |
| TC-IT-CAT-067 | CAT-03; characterization | I/REL | — | ngừng cha đồng thời tạo con | Fixture concurrent; thực hiện thao tác; kiểm tra response/DB | kết quả tương ứng một thứ tự hợp lệ | P1 | EP/WB |
| TC-IT-CAT-068 | CAT-03; characterization | I/REL | — | ngừng cha đồng thời reparent | Fixture concurrent; thực hiện thao tác; kiểm tra response/DB | kết quả tương ứng một thứ tự hợp lệ | P1 | EP/WB |
| TC-IT-CAT-069 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/REL | COND-CAT-031 | A thành con B đồng thời B thành con A | Fixture concurrent; thực hiện thao tác; kiểm tra response/DB | không chu trình | P1 | EP/WB |
| TC-IT-CAT-070 | BR-CAT-06, NFR-REL-04 | I/REL | — | ngừng danh mục đồng thời tạo giao dịch | Fixture concurrent; thực hiện thao tác; kiểm tra response/DB | kết quả nhất quán thứ tự, không mất dữ liệu | P1 | EP/WB |
| TC-IT-CAT-071 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-004 | name 1 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-CAT-072 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-005 | name 100 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-CAT-073 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-008 | name 101 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-074 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-007 | name rỗng | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-075 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-009 | name số | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-076 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-016 | icon 100 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-CAT-077 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-017 | icon 101 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-078 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-018 | icon số | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-079 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-015 | icon null | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; null | P2 | EP/WB |
| TC-IT-CAT-080 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-019 | need REQUIRED | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-CAT-081 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-020 | need ESSENTIAL | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-CAT-082 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-021 | need WANT | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-CAT-083 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-022 | need null | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-CAT-084 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-023 | need INVALID | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-085 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-024 | need số | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-086 | FR-CAT-04, BR-CAT-08, DC-CAT-08 | I/FUN | COND-CAT-038 | EXPENSE đổi INCOME | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-087 | FR-CAT-04, BR-CAT-08, DC-CAT-08 | I/FUN | COND-CAT-038 | INCOME đổi EXPENSE | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-088 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-036 | INCOME gán need ESSENTIAL | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-089 | DC-CAT-09 | I/FUN | — | status INVALID | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-090 | NFR-SEC-06 | I/FUN | — | user_id B | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-091 | NFR-SEC-06 | I/FUN | — | category_id khác | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-092 | FR-CAT-04, BR-CAT-08, DC-CAT-08 | I/FUN | COND-CAT-037 | name mới và icon mới | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; lưu cả hai | P2 | EP/WB |
| TC-IT-CAT-093 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-039 | ngừng chưa có txn | Fixture status; thực hiện thao tác; kiểm tra response/DB | 204; INACTIVE, còn bản ghi | P2 | EP/WB |
| TC-IT-CAT-094 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-039 | ngừng có txn; đọc lại txn | Fixture status; thực hiện thao tác; kiểm tra response/DB | 204; giữ ID, số tiền, phân loại lịch sử | P2 | EP/WB |
| TC-IT-CAT-095 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | ngừng A | Fixture status; thực hiện thao tác; kiểm tra response/DB | A INACTIVE; B,C ACTIVE unavailable | P2 | EP/WB |
| TC-IT-CAT-096 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | ngừng B | Fixture status; thực hiện thao tác; kiểm tra response/DB | A available; B,C unavailable | P2 | EP/WB |
| TC-IT-CAT-097 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | ngừng C | Fixture status; thực hiện thao tác; kiểm tra response/DB | A,B available | P2 | EP/WB |
| TC-IT-CAT-098 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | reactivate A khi B,C ACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | cả ba available | P2 | EP/WB |
| TC-IT-CAT-099 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | reactivate A khi B INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | A available; B,C unavailable | P2 | EP/WB |
| TC-IT-CAT-100 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | reactivate B khi A INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | B ACTIVE unavailable | P2 | EP/WB |
| TC-IT-CAT-101 | BR-CAT-07; characterization | I/FUN | — | ngừng lại INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | 204; giữ bản ghi | P2 | EP/WB |
| TC-IT-CAT-102 | DC-CAT-09; characterization | I/FUN | — | reactivate ACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; giữ trạng thái | P2 | EP/WB |
| TC-IT-CAT-103 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-043 | GET INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; unavailable | P2 | EP/WB |
| TC-IT-CAT-104 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-033 | chuyển C sang cha khả dụng | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; available | P2 | EP/WB |
| TC-IT-CAT-105 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-041 | thu với INCOME khả dụng | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 1100 | P2 | EP/WB |
| TC-IT-CAT-106 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với EXPENSE khả dụng | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 900 | P2 | EP/WB |
| TC-IT-CAT-107 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với danh mục cha có con | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 900 | P2 | EP/WB |
| TC-IT-CAT-108 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với danh mục cấp 3 | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 900 | P2 | EP/WB |
| TC-IT-CAT-109 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-041 | thu với EXPENSE | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB |
| TC-IT-CAT-110 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-041 | chi với INCOME | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB |
| TC-IT-CAT-111 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với INACTIVE | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB |
| TC-IT-CAT-112 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với ACTIVE dưới cha INACTIVE | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB |
| TC-IT-CAT-113 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với ACTIVE dưới ông INACTIVE | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB |
| TC-IT-CAT-114 | BR-CAT-03, NFR-SEC-02 | I/FUN | — | chi với danh mục B | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB |
| TC-IT-CAT-115 | BR-CAT-06 | I/FUN | — | chi với ID không tồn tại | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB |
| TC-IT-CAT-116 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi sau reactivate toàn tổ tiên | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 900 | P2 | EP/WB |
| TC-IT-CAT-117 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | patch txn sang danh mục unavailable | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối; txn cũ không đổi | P2 | EP/WB |
| TC-IT-CAT-118 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-039 | rename danh mục đã có txn | Fixture txn; thực hiện thao tác; kiểm tra response/DB | giữ ID, số tiền, lịch sử | P2 | EP/WB |
| TC-IT-CAT-119 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-039 | báo cáo sau ngừng | Fixture txn; thực hiện thao tác; kiểm tra response/DB | chi lịch sử 100 vẫn được tính | P2 | EP/WB |
| TC-IT-CAT-120 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | một gốc rồi thêm gốc và nhánh | Fixture tree; thực hiện thao tác; kiểm tra response/DB | đúng cây từng lần | P2 | EP/WB |
| TC-IT-CAT-121 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | cây bốn cấp | Fixture tree; thực hiện thao tác; kiểm tra response/DB | đủ cấp, không mất ID | P2 | EP/WB |
| TC-IT-CAT-122 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | nhánh INACTIVE | Fixture tree; thực hiện thao tác; kiểm tra response/DB | đúng status và availability | P2 | EP/WB |
| TC-IT-CAT-123 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-043 | GET chi tiết con | Fixture tree; thực hiện thao tác; kiểm tra response/DB | đúng cha, loại, status | P2 | EP/WB |
| TC-IT-CAT-124 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | cây rỗng | Fixture tree; thực hiện thao tác; kiểm tra response/DB | rỗng | P2 | EP/WB |
| TC-IT-CAT-125 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | tree=false | Fixture tree; thực hiện thao tác; kiểm tra response/DB | phẳng, pagination | P2 | EP/WB |
| TC-IT-CAT-126 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | tree=true | Fixture tree; thực hiện thao tác; kiểm tra response/DB | children, không pagination | P2 | EP/WB |
| TC-IT-CAT-127 | FR-CAT-06 | I/FUN | — | tree=abc | Fixture tree; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-128 | CAT-04; characterization | I/FUN | — | tree=true status=ACTIVE cha INACTIVE | Fixture tree; thực hiện thao tác; kiểm tra response/DB | ghi nhận con lên gốc kết quả; giữ parent ID, unavailable | P2 | EP/WB |
| TC-IT-CAT-129 | CAT-04; characterization | I/FUN | — | tree=true parent_id=A | Fixture tree; thực hiện thao tác; kiểm tra response/DB | ghi nhận con trực tiếp, giữ parent ID | P2 | EP/WB |
| TC-IT-CAT-130 | CAT-04; characterization | I/FUN | — | tree=true per_page=1 | Fixture tree; thực hiện thao tác; kiểm tra response/DB | ghi nhận bỏ qua pagination | P2 | EP/WB |
| TC-IT-CAT-131 | FR-CAT-06, DC-COM-04, FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-045, COND-CAT-051 | bỏ page/per_page/sort/direction | Fixture list; thực hiện thao tác; kiểm tra response/DB | page1, 15 records, tên tăng | P2 | EP/WB |
| TC-IT-CAT-132 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-046 | page=1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB |
| TC-IT-CAT-133 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-047 | page=0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-134 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-048 | page=-1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-135 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-049 | page=1.5 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-136 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-050 | page=abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-137 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-052 | per_page=1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 1 record | P2 | EP/WB |
| TC-IT-CAT-138 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-053 | per_page=50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 50 records | P2 | EP/WB |
| TC-IT-CAT-139 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-054 | per_page=100 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 100 records | P2 | EP/WB |
| TC-IT-CAT-140 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-055 | per_page=0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-141 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-056 | per_page=-1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-142 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-057 | per_page=101 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-143 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-058 | per_page=1.5 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-144 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-059 | per_page=abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-145 | FR-CAT-06, DC-COM-04, DC-COM-05 | I/FUN | COND-CAT-060 | page1 và 2 per_page50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | không trùng ID | P2 | EP/WB |
| TC-IT-CAT-146 | FR-CAT-06, DC-COM-04, DC-COM-05 | I/FUN | COND-CAT-061 | page4 per_page50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng | P2 | EP/WB |
| TC-IT-CAT-147 | DC-COM-05 | I/FUN | — | page3 per_page50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 5 records total105 | P2 | EP/WB |
| TC-IT-CAT-148 | DC-COM-04 | I/FUN | — | nhiều giá trị sort bằng nhau | Fixture list; thực hiện thao tác; kiểm tra response/DB | ổn định, không trùng/mất ID | P2 | EP/WB |
| TC-IT-CAT-149 | FR-CAT-06 | I/FUN | — | type=INCOME | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ INCOME | P2 | EP/WB |
| TC-IT-CAT-150 | FR-CAT-06 | I/FUN | — | type=EXPENSE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ EXPENSE | P2 | EP/WB |
| TC-IT-CAT-151 | FR-CAT-06 | I/FUN | — | type=TRANSFER | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-152 | FR-CAT-06 | I/FUN | — | status=ACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ ACTIVE, gồm con unavailable | P2 | EP/WB |
| TC-IT-CAT-153 | FR-CAT-06 | I/FUN | — | status=INACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ INACTIVE | P2 | EP/WB |
| TC-IT-CAT-154 | FR-CAT-06 | I/FUN | — | status=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-155 | FR-CAT-06 | I/FUN | — | parent_id=A | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ con trực tiếp | P2 | EP/WB |
| TC-IT-CAT-156 | FR-CAT-06 | I/FUN | — | parent_id null (query rỗng chuẩn hóa null) | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ gốc | P2 | EP/WB |
| TC-IT-CAT-157 | FR-CAT-06 | I/FUN | — | parent_id không tồn tại | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng | P2 | EP/WB |
| TC-IT-CAT-158 | FR-CAT-06 | I/FUN | — | parent_id=0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-159 | FR-CAT-06 | I/FUN | — | parent_id=abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-160 | FR-CAT-06 | I/FUN | — | type=EXPENSE&status=ACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | thỏa cả hai | P2 | EP/WB |
| TC-IT-CAT-161 | FR-CAT-06 | I/FUN | — | sort=category_name&direction=asc | Fixture list; thực hiện thao tác; kiểm tra response/DB | tên tăng | P2 | EP/WB |
| TC-IT-CAT-162 | FR-CAT-06 | I/FUN | — | sort=category_name&direction=desc | Fixture list; thực hiện thao tác; kiểm tra response/DB | tên giảm | P2 | EP/WB |
| TC-IT-CAT-163 | FR-CAT-06 | I/FUN | — | sort=category_id&direction=desc | Fixture list; thực hiện thao tác; kiểm tra response/DB | ID giảm | P2 | EP/WB |
| TC-IT-CAT-164 | FR-CAT-06 | I/FUN | — | sort=category_type | Fixture list; thực hiện thao tác; kiểm tra response/DB | loại tăng | P2 | EP/WB |
| TC-IT-CAT-165 | FR-CAT-06 | I/FUN | — | sort=status | Fixture list; thực hiện thao tác; kiểm tra response/DB | status tăng | P2 | EP/WB |
| TC-IT-CAT-166 | FR-CAT-06 | I/FUN | — | sort=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-167 | FR-CAT-06 | I/FUN | — | direction=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-168 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/SEC | COND-CAT-044 | A GET list và tree có danh mục B | Fixture security; thực hiện thao tác; kiểm tra response/DB | không chứa B | P1 | EP/WB |
| TC-IT-CAT-169 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/SEC | COND-CAT-044 | A GET detail B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404 | P1 | EP/WB |
| TC-IT-CAT-170 | NFR-SEC-02 | I/SEC | — | A PATCH B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404; không đổi | P2 | EP/WB |
| TC-IT-CAT-171 | NFR-SEC-02 | I/SEC | — | A DELETE B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404; không đổi | P2 | EP/WB |
| TC-IT-CAT-172 | FR-CAT-02, DC-COM-02, NFR-SEC-06 | I/SEC | COND-CAT-062 | POST user_id B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-173 | FR-CAT-02, DC-COM-06, NFR-SEC-06 | I/SEC | COND-CAT-063 | POST status INACTIVE | Fixture security; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-174 | FR-CAT-02, DC-COM-03, NFR-SEC-06 | I/SEC | COND-CAT-064 | POST category_id tự gán | Fixture security; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB |
| TC-IT-CAT-175 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-CAT-065 | GET list không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB |
| TC-IT-CAT-176 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-CAT-066 | GET list token sai | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB |
| TC-IT-CAT-177 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-CAT-067 | GET list token thu hồi | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB |
| TC-IT-CAT-178 | NFR-SEC-01 | I/SEC | — | POST không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB |
| TC-IT-CAT-179 | NFR-SEC-01 | I/SEC | — | PATCH không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB |
| TC-IT-CAT-180 | NFR-SEC-01 | I/SEC | — | DELETE không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB |
| TC-IT-CAT-181 | NFR-SEC-01 | I/SEC | — | GET detail không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB |

## Lần thực thi

| Run ID | TC ID | Ngày thực thi | Environment | Build/Commit | Phương pháp | Actual Result | Status | Evidence | Bug ID | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|---|
| 51252386506-1 | TC-IT-AUT-002 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_002; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-003 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_003; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-005 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_005; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-006 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 201; DB assertion chưa chạy | FAIL | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | DEF-AUT-001 | PHPUnit AuthCoreCasesTest::test_tc_it_aut_006; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-007 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_007; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-009 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_009; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-033 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_033; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-034 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_034; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-035 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_035; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-036 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_036; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-037 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_037; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-040 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_040; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-041 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_041; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-042 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_042; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-060 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_060; ảnh nhóm chưa xem trực quan |
| 51252386506-1 | TC-IT-AUT-062 | 23/12/2026 | CI PostgreSQL test | 4d308af | Automatic | HTTP 422; đúng trường lỗi; số bản ghi không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321) | — | PHPUnit AuthCoreCasesTest::test_tc_it_aut_062; ảnh nhóm chưa xem trực quan |

| 51254536910-1 | TC-IT-AUT-021 | 23/12/2026 | CI PostgreSQL test | e38f528 | Automatic | 200; GET tên mới; B không đổi | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254536910) | — | UserProfileApiTest::test_user_can_patch_only_own_full_name; artifact chưa kiểm tra |
| 51254536910-1 | TC-IT-AUT-022 | 23/12/2026 | CI PostgreSQL test | e38f528 | Automatic | 422 email; email không đổi | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254536910) | — | UserProfileApiTest::test_tc_it_aut_022; artifact chưa kiểm tra |
| 51254536910-1 | TC-IT-AUT-023 | 23/12/2026 | CI PostgreSQL test | e38f528 | Automatic | 422 user_id; tên A và B không đổi | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254536910) | — | UserProfileApiTest::test_tc_it_aut_023; artifact chưa kiểm tra |
| 51254536910-1 | TC-IT-AUT-024 | 23/12/2026 | CI PostgreSQL test | e38f528 | Automatic | 200; login mới 200; cũ 401 | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254536910) | — | UserProfileApiTest::test_tc_it_aut_024; artifact chưa kiểm tra |
| 51254773410-1 | TC-IT-AUT-017 | 23/12/2026 | CI PostgreSQL test | df4183f | Automatic | 401; không tạo token | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254773410) | — | AuthApiTest::test_tc_it_aut_017; artifact chưa kiểm tra |
| 51254773410-1 | TC-IT-AUT-018 | 23/12/2026 | CI PostgreSQL test | df4183f | Automatic | 401; không tạo token | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254773410) | — | AuthApiTest::test_tc_it_aut_018; artifact chưa kiểm tra |
| 51254773410-1 | TC-IT-AUT-019 | 23/12/2026 | CI PostgreSQL test | df4183f | Automatic | 422 password | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254773410) | — | AuthApiTest::test_tc_it_aut_019; artifact chưa kiểm tra |
| 51254773410-1 | TC-IT-AUT-029 | 23/12/2026 | CI PostgreSQL test | df4183f | Automatic | 204; A2 và B1 vẫn truy cập đúng user | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254773410) | — | AuthApiTest::test_tc_it_aut_029; artifact chưa kiểm tra |
| 51254773410-1 | TC-IT-AUT-030 | 23/12/2026 | CI PostgreSQL test | df4183f | Automatic | token mới hợp lệ; token cũ 401 | PASS | [Run log](https://github.com/mpiceus/finmate/actions/runs/51254773410) | — | AuthApiTest::test_tc_it_aut_030; artifact chưa kiểm tra |

Mỗi dòng ghi một TC trong một lần thực thi. Phương pháp: Automatic hoặc Manual. Evidence chứa mã và đường dẫn ảnh, video, log hoặc báo cáo tương ứng; có thể tham chiếu nhiều minh chứng trong cùng ô. Ghi chú ghi người/công cụ thực thi, test method/dataset nếu áp dụng, cảnh báo, hạn chế hoặc lý do BLOCKED/NOT RUN. Expected tham chiếu bảng thiết kế theo TC ID; không sao chép hoặc thay đổi expected khi ghi kết quả. Retest tạo dòng mới với Run ID mới. Bug ID sử dụng quy tắc DEF-[GROUP]-[NNN] trong Test Plan. Không điền kết quả giả định vào bảng thực thi.

### AUT — Đối soát đợt chạy 51260242722

Các phương thức có mã TC trực tiếp được ghi nhận theo log tổng hợp; 12 TC tận dụng test cũ đã đối chiếu mã nguồn tại build a0c0206 và expected; ghi PASS theo assertion hiện có, với giới hạn rollback AUT-010 ghi riêng. Chưa coi là đóng nhóm cuối cùng do AUT-004 và AUT-061 cần phân tích.

| Run ID | TC ID | Ngày thực thi | Environment | Build/Commit | Phương pháp | Actual Result | Status | Evidence | Bug ID | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|---|
| 51260242722-1 | TC-UT-AUT-001 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_001; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-002 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_002; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-003 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_003; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-004 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_004; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-005 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_005; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-006 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_006; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-007 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_007; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-008 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_008; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-009 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_009; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-010 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_010; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-011 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_011; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-UT-AUT-012 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_ut_aut_012; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-001 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 201; user, CASH, 57 danh mục, token; fixture khác tên/email nhưng cùng lớp hợp lệ | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_register_creates_user_cash_categories_and_token_atomically; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-002 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_002; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-003 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_003; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-004 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | HTTP 500/201; 1 user, 1 CASH, 57 danh mục; cleanup đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_004; PASS theo assertion dữ liệu; HTTP 500 cần điều tra |
| 51260242722-1 | TC-IT-AUT-005 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_005; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-006 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | HTTP 201 thay vì 422 | FAIL | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | DEF-AUT-001 | test_tc_it_aut_006; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-007 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_007; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-008 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_008; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-009 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_009; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-010 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 500; không còn user/account/category/token; mock ném trước khi tạo danh mục, không chứng minh rollback danh mục đã ghi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_provisioning_failure_rolls_back_user_and_cash; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-011 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 200; một user, account CASH, 57 danh mục, token | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_google_login_creates_once_and_never_stores_id_token; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-012 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 200; cùng user ID; không tạo trùng user/account/category | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_google_login_creates_once_and_never_stores_id_token; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-013 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 401; không user/token | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_invalid_google_token_returns_401_and_creates_nothing; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-014 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 409; google_id không đổi; không token | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_google_email_collision_returns_409_without_auto_linking; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-015 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_015; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-016 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 200; token truy cập đúng email/user | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_login_me_and_logout_use_only_current_bearer_token; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-017 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_017; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-018 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_018; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-019 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_019; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-020 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 200 cả hai alias; chỉ A, không email B | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_user_can_get_own_profile_from_canonical_and_auth_alias_routes; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-021 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 200; GET tên mới; B không đổi | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_user_can_patch_only_own_full_name; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-022 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_022; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-023 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_023; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-024 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_024; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-025 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_025; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-026 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_026; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-027 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_027; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-028 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 204; token bị xóa; GET 401 | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_login_me_and_logout_use_only_current_bearer_token; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-029 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_029; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-030 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_030; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-031 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_031; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-032 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_032; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-033 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_033; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-034 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_034; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-035 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_035; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-036 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_036; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-037 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_037; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-038 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_038; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-039 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_039; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-040 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_040; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-041 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_041; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-042 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_042; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-043 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_043; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-044 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_044; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-045 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_045; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-046 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_046; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-047 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_047; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-048 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 422 id_token | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_google_login_requires_an_id_token; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-049 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_049; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-050 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_050; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-051 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_051; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-052 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_052; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-053 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_053; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-054 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_054; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-055 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_055; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-056 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_056; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-057 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_057; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-058 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_058; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-059 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | 422 current_password; hash vẫn null | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_password_capability_reflects_the_account_even_when_google_is_linked; đã đối chiếu assertion tại build a0c0206; fixture tương đương; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-060 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_060; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-061 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | HTTP 422 email thay vì 201 | FAIL | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_061; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-062 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_062; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-063 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_063; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-064 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_064; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-065 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_065; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-066 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_066; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-067 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_067; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-068 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_068; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-069 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_069; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-070 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_070; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |
| 51260242722-1 | TC-IT-AUT-071 | 23/12/2026 | CI PostgreSQL test | a0c0206 | Automatic | Phương thức không báo lỗi; assertion đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51260242722/job/158340360732), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768) | — | test_tc_it_aut_071; kết quả suy từ tổng hợp PHPUnit; ảnh chưa xem trực quan |

### Điều chỉnh BVA email — 23/12/2026

Theo phê duyệt của người dùng, AUT-061 phiên bản mới kiểm tra 254 ký tự ASCII (expected 201); bổ sung AUT-072 (253, 201), AUT-073 (255, 422); giữ AUT-038 (256, 422). Lý do: điều kiện email hợp lệ độc lập với max:255 của trường. Kết quả FAIL AUT-061 phiên bản 255 được giữ nguyên trong lịch sử, không dùng làm kết quả phiên bản mới. Chờ chạy lại; chưa thay đổi logic sản phẩm hoặc DC-AUT-02. Tổng thiết kế AUT mới 85 TC (12 UT, 73 IT).
