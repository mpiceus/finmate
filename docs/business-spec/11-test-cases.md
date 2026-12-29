# Ca kiểm thử

[Quy ước kết quả theo phiên bản](10b-test-baselines.md). Cột KQ V1 phản ánh trạng thái hiện có trong tài liệu, chưa audit SHA từng run; trạng thái gốc và evidence được giữ nguyên. Chưa tổng hợp/Chờ đối soát không phải kết quả thực thi. KQ V2 NOT RUN; phương án hồi quy chưa chốt.


[Chỉ mục](README.md) · [Kế hoạch](10-test-plan.md)

## Phiên bản áp dụng và thực thi

Tuân thủ [quản lý baseline](10b-test-baselines.md): Google FE và AI BE/FE chưa chạy trên BL-01 ghi NOT RUN — Deferred to BL-02; Google BE vẫn thực thi BL-01. Giữ nguyên TC, expected, RTM và kết quả đã có. Mỗi lần chạy ghi baseline, SHA, môi trường, kết quả và evidence riêng; không suy ra PASS BL-02 từ BL-01.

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

| TC | Yêu cầu | Mức/loại | Condition | Dữ liệu | Bước | Expected | Ưu tiên | Kỹ thuật | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-UT-AUT-001 | FR-AUT-02, FR-AUT-06 | U/FUN | COND-AUT-025, COND-AUT-026 | payload hợp lệ | Gọi GoogleTokenVerifier với fixture UT | GoogleIdentity đúng | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-002 | NFR-SEC-09 | U/FUN | COND-AUT-027 | SDK trả false | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-003 | NFR-SEC-09 | U/FUN | COND-AUT-027 | SDK ném RuntimeException | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-004 | NFR-SEC-09 | U/FUN | COND-AUT-029 | aud khác client_id | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-005 | NFR-SEC-09 | U/FUN | COND-AUT-028 | exp = time()-1 | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-006 | NFR-SEC-09 | U/FUN | COND-SEC-024 | iss invalid | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-007 | NFR-SEC-09 | U/FUN | COND-SEC-025 | email_verified false | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-008 | NFR-SEC-09 | U/FUN | COND-SEC-026 | bỏ sub | Gọi GoogleTokenVerifier với fixture UT | InvalidGoogleToken | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-009 | DC-AUT-04 | U/FUN | COND-AUT-003, COND-AUT-004 | email ' USER@Example.com ' | Gọi RegisterRequest với fixture UT | user@example.com | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-010 | DC-AUT-01 | U/FUN | COND-AUT-054 | full_name ' Nguyen Van A ' | Gọi RegisterRequest với fixture UT | Nguyen Van A | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-011 | DC-AUT-04 | U/FUN | COND-AUT-031 | email ' USER@Example.com ' | Gọi LoginRequest với fixture UT | user@example.com | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-012 | DC-AUT-01 | U/FUN | COND-AUT-055 | full_name số 123 | Gọi UpdateProfileRequest với fixture UT | giữ kiểu số trước validation | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-001 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04, FR-AUT-01, DC-AUT-02, FR-AUT-01, DC-AUT-06 | I/FUN | COND-AUT-001, COND-AUT-012, COND-AUT-022 | mặc định | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201; một user, CASH, 57 danh mục, token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-002 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/FUN | COND-AUT-002 | email đã tồn tại | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-003 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/FUN | COND-AUT-004 | email đã tồn tại thêm khoảng trắng | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-004 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/REL | COND-AUT-005 | hai request cùng email đồng thời | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | chỉ một user và một bộ dữ liệu mặc định | P1 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-074 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/REL | COND-AUT-005 | hai request cùng email đồng thời | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | một HTTP 201, một HTTP 422 lỗi email; không HTTP 500; chỉ một user và một bộ dữ liệu mặc định | P3 | EP/WB | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-005 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-010 | name A x101 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 full_name | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-006 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-011 | name số 123 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 full_name | P2 | EP/WB | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-007 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-020 | password và confirmation Abcd123 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-008 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-017 | password và confirmation Abcd1234 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-009 | FR-AUT-01, DC-AUT-06 | I/FUN | COND-AUT-023 | confirmation Other123 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-010 | FR-AUT-01 | I/REL | COND-AUT-089 | mock provisioner ném exception | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 500; rollback user, account, category, token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-011 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | I/FUN | COND-AUT-025 | mock identity mới | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 200; một user, CASH, danh mục, token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-012 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | I/FUN | COND-AUT-026 | mock identity đã tồn tại | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 200; đúng user, không tạo trùng | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-013 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | I/FUN | COND-AUT-027 | mock verifier ném InvalidGoogleToken | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 401; không tạo user hoặc token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-014 | BR-AUT-01, FR-AUT-02 | I/FUN | COND-AUT-056 | subject mới, email đã tồn tại | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 409; không liên kết hoặc tạo token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-015 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | I/FUN | COND-AUT-030 | id_token x8193 | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 422 id_token | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-016 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-031 | mặc định | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 200; token truy cập đúng user | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-017 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-032 | password Wrong123 | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 401; không tạo token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-018 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-033 | email absent@example.com | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 401; không tạo token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-019 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-035 | password số 12345678 | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-020 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | I/FUN | COND-AUT-036, COND-AUT-039 | token A, có user B | Chuẩn bị fixture M; gửi request M; kiểm tra response và DB | 200; chỉ dữ liệu A trên cả hai alias | P1 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-021 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | I/FUN | COND-AUT-037 | full_name New Name | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 200; GET đọc lại tên mới; B không đổi | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-022 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | I/FUN | COND-AUT-038 | email changed@example.com | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 email; email không đổi | P1 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-023 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | I/FUN | COND-AUT-040 | user_id B, full_name New Name | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 user_id; A và B không đổi | P1 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-024 | FR-AUT-12, BR-AUT-05, DC-AUT-08, FR-AUT-12, DC-AUT-09, FR-AUT-12, BR-AUT-05, DC-AUT-09 | I/FUN | COND-AUT-041, COND-AUT-045, COND-AUT-049, COND-AUT-050 | mặc định; sau đó login mới và cũ | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 200; login mới 200, cũ 401 | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-025 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | I/FUN | COND-AUT-043 | current_password Wrong123 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-026 | FR-AUT-12, DC-AUT-09 | I/FUN | COND-AUT-047 | password và confirmation FinMate123! | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-027 | NFR-SEC-12 | I/FUN | COND-AUT-057 | hai token A1,A2 và token B1 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 200; A1,B1 dùng được; A2 bị thu hồi | P1 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-028 | FR-AUT-11, BR-AUT-06, NFR-SEC-05 | I/FUN | COND-AUT-051, COND-AUT-052 | token A1 | Chuẩn bị fixture O; gửi request O; kiểm tra response và DB | 204; token bị xóa; GET me 401 | P1 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-029 | BR-AUT-06, NFR-SEC-05 | I/FUN | COND-AUT-058 | token A1, A2 và B1 | Chuẩn bị fixture O; gửi request O; kiểm tra response và DB | 204; A2,B1 vẫn dùng được | P1 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-030 | FR-AUT-11, BR-AUT-06, NFR-SEC-05 | I/FUN | COND-AUT-053 | logout rồi login lại | Chuẩn bị fixture O; gửi request O; kiểm tra response và DB | token mới dùng được, token cũ 401 | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-031 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-006 | full_name A | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-032 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-007 | full_name A x100 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-033 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-008 | bỏ full_name | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 full_name | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-034 | FR-AUT-01, DC-AUT-01 | I/FUN | COND-AUT-009 | full_name rỗng | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 full_name | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-035 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-013 | bỏ email | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-036 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-014 | email rỗng | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-037 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-015 | email invalid-email | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-038 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-016 | email ASCII 256 octet; local 64, nhãn 63/62/60/3 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-039 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-018 | password và confirmation Abcd12345 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-040 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-019 | bỏ password | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-041 | FR-AUT-01, DC-AUT-05 | I/FUN | COND-AUT-021 | password và confirmation số 12345678 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-042 | FR-AUT-01, DC-AUT-06 | I/FUN | COND-AUT-024 | bỏ confirmation | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-043 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | I/FUN | COND-AUT-034 | bỏ password | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-044 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | I/FUN | COND-AUT-042 | bỏ current_password | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-045 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | I/FUN | COND-AUT-044 | current_password số 12345678 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-046 | FR-AUT-12, DC-AUT-09 | I/FUN | COND-AUT-046 | password và confirmation Abcd123 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-047 | FR-AUT-12, DC-AUT-09 | I/FUN | COND-AUT-048 | bỏ password | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-048 | DC-AUT-11 | I/FUN | COND-AUT-059 | bỏ id_token | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 422 id_token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-049 | DC-AUT-11 | I/FUN | COND-AUT-060 | id_token rỗng | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 422 id_token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-050 | DC-AUT-11 | I/FUN | COND-AUT-061 | id_token số 123 | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 422 id_token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-051 | DC-AUT-01, FR-AUT-09 | I/FUN | COND-AUT-062 | full_name A | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 200; lưu A | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-052 | DC-AUT-01, FR-AUT-09 | I/FUN | COND-AUT-063 | full_name A x100 | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 200; lưu đúng | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-053 | DC-AUT-01 | I/FUN | COND-AUT-064 | full_name A x101 | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 full_name | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-054 | DC-AUT-01 | I/FUN | COND-AUT-065 | full_name rỗng | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 full_name | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-055 | DC-AUT-01 | I/FUN | COND-AUT-066 | full_name số 123 | Chuẩn bị fixture P; gửi request P; kiểm tra response và DB | 422 full_name | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-056 | DC-AUT-06 | I/FUN | COND-AUT-067 | bỏ confirmation | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-057 | DC-AUT-06 | I/FUN | COND-AUT-068 | confirmation Other123 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-058 | BR-AUT-02 | I/FUN | COND-AUT-069 | user Google không có hash | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 401; không tạo token | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-059 | BR-AUT-05 | I/FUN | COND-AUT-090 | user Google không có hash | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-060 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | I/FUN | COND-AUT-003 | email đã tồn tại viết hoa | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-061 | DC-AUT-02 | I/FUN | COND-AUT-070 | email ASCII 254 octet; local 64, nhãn 63/62/58/3 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA | Chờ đối soát lịch sử | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-072 | DC-AUT-02 | I/FUN | COND-AUT-071 | email ASCII 253 octet; local 64, nhãn 63/62/57/3 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-073 | DC-AUT-02 | I/FUN | COND-AUT-072 | email ASCII 255 octet; local 64, nhãn 63/62/59/3 | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 email | P2 | BVA | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-062 | DC-AUT-05 | I/FUN | COND-AUT-073 | password rỗng | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-063 | DC-AUT-02 | I/FUN | COND-AUT-074 | bỏ email | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-064 | DC-AUT-02 | I/FUN | COND-AUT-075 | email rỗng | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-065 | DC-AUT-02 | I/FUN | COND-AUT-076 | email invalid-email | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 email | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-066 | DC-AUT-02 | I/FUN | COND-AUT-077 | email ASCII 256 octet; local 64, nhãn 63/62/60/3 | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 email | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-067 | DC-AUT-07 | I/FUN | COND-AUT-078 | password rỗng | Chuẩn bị fixture L; gửi request L; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-068 | DC-AUT-08 | I/FUN | COND-AUT-079 | current_password rỗng | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 current_password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-069 | DC-AUT-09 | I/FUN | COND-AUT-080 | password mới rỗng | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-070 | DC-AUT-09 | I/FUN | COND-AUT-081 | password và confirmation số 12345678 | Chuẩn bị fixture W; gửi request W; kiểm tra response và DB | 422 password | P2 | EP/WB | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-071 | DC-AUT-11 | I/FUN | COND-AUT-082 | id_token x8192, mock identity hợp lệ | Chuẩn bị fixture G; gửi request G; kiểm tra response và DB | 200; verifier được gọi | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

### Tái sử dụng và giới hạn
Đọc AuthApiTest (12 methods) và UserProfileApiTest (9 methods) trên testing/backend; giữ nguyên baseline. Tái sử dụng assertion đăng ký, login/logout, Google mock, hồ sơ, đổi mật khẩu; bổ sung dataset độc lập cho validation gộp, kiểm tra DB/token, login sau đổi mật khẩu. Không coi method hiện có là PASS trước khi chạy. Google 025–029 chỉ bao phủ một phần (NC-04, chưa xác minh token thật). Facebook/Apple FR-AUT-03/04/07/08 chưa triển khai (NC-03). System Test và rate limit thuộc phạm vi riêng. Các biến thể tương đương và tổ hợp dư thừa chưa chọn (NC-05). Nghi vấn TC-006: RegisterRequest ép kiểu số thành chuỗi; giữ expected 422, xác nhận bằng thực thi. TC-061: kiểm tra giới hạn email theo DC, nếu validator từ chối ghi sai lệch và xác minh nguyên nhân. Không sửa sản phẩm.


## ACC — Bộ bàn giao backend (12 UT, 157 IT)

Fixture độc lập, user A có token thật, user B độc lập. create = POST /api/v1/accounts, mặc định account_name BIDV cá nhân, account_type REGULAR, bank_name BIDV, bank_account_number 00123456789, initial_balance 1000.00. duplicate: tạo trước cặp mặc định, trừ concurrent dùng cặp mới và hai kết nối độc lập với fixture committed. patch = PATCH /api/v1/accounts/{id}, nguồn REGULAR của A chưa có giao dịch trừ khi nêu khác; đổi initial mặc định 1500. balance = seed nguồn A 1000 và B 500 cùng chủ, giao dịch COMPLETED trước now trừ khi nêu khác, GET list/detail/summary. status: REGULAR 1000, thu 200 chi 100, patch status; các ca từ chối tạo dùng nguồn INACTIVE và payload hợp lệ của TXN/REC/SAV theo API contract; kiểm tra DB không đổi. list = GET /api/v1/accounts, fixture 105 nguồn (riêng filter có đủ loại/trạng thái, giá trị khác nhau); query theo dữ liệu. security dùng token thật, reset guard giữa request; kiểm tra response và DB. risk dùng service GoalBalanceService hoặc GET detail/summary tương ứng. Các ca 422 kiểm tra trường validation; mọi ca từ chối kiểm tra không thay đổi dữ liệu. Ca 200/201 kiểm tra response và DB, trạng thái mặc định ACTIVE khi tạo. Không chạy production.

UT gọi prepareForValidation của StoreAccountRequest hoặc UpdateAccountRequest độc lập, không DB; kiểm tra input sau chuẩn hóa. Các ca characterization không tự đặt BR. Các ca timeline chuyển TXN: chi 99.99/100/100.01 trên 100, chi 110 rồi thu 20 và ngược lại, transfer 100/100.01, nhận 50 rồi chi 150, cancelled, future gây âm, cùng timestamp thu/chi theo ID. SAV tiếp nhận ACC-059–062 và available=0/âm. Không cấp mã ACC cho các ca chuyển. TC status liên module tham chiếu lại khi thiết kế TXN/REC/SAV. Tái sử dụng 8 methods AccountApiTest; không coi là PASS trước thực thi. Các tổ hợp lọc/sort tương đương và biến thể dư thừa NC-05.

| TC | Yêu cầu | Mức/loại | Condition | Dữ liệu | Bước | Expected | Ưu tiên | Kỹ thuật | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-UT-ACC-001 | DC-ACC-01 | U/FUN | COND-ACC-089 | account_name:  BIDV  | Gọi StoreAccountRequest::prepareForValidation | BIDV | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-002 | DC-ACC-03 | U/FUN | COND-ACC-090 | bank_name:  VCB  | Gọi StoreAccountRequest::prepareForValidation | VCB | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-003 | DC-ACC-04 | U/FUN | COND-ACC-087 | bank_account_number:  00123  | Gọi StoreAccountRequest::prepareForValidation | 00123 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-004 | DC-ACC-01 | U/FUN | COND-ACC-091 | account_name: số 123 | Gọi StoreAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-005 | DC-ACC-03 | U/FUN | COND-ACC-092 | bank_name: số 123 | Gọi StoreAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-006 | DC-ACC-04 | U/FUN | COND-ACC-093 | bank_account_number: số 123 | Gọi StoreAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-007 | DC-ACC-01 | U/FUN | COND-ACC-094 | account_name:  BIDV  | Gọi UpdateAccountRequest::prepareForValidation | BIDV | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-008 | DC-ACC-03 | U/FUN | COND-ACC-095 | bank_name:  VCB  | Gọi UpdateAccountRequest::prepareForValidation | VCB | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-009 | DC-ACC-04 | U/FUN | COND-ACC-088 | bank_account_number:  00123  | Gọi UpdateAccountRequest::prepareForValidation | 00123 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-010 | DC-ACC-01 | U/FUN | COND-ACC-096 | account_name: số 123 | Gọi UpdateAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-011 | DC-ACC-03 | U/FUN | COND-ACC-097 | bank_name: số 123 | Gọi UpdateAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-012 | DC-ACC-04 | U/FUN | COND-ACC-098 | bank_account_number: số 123 | Gọi UpdateAccountRequest::prepareForValidation | giữ kiểu số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-001 | FR-ACC-01, BR-ACC-01, BR-ACC-02 | I/FUN | COND-ACC-002 | đăng nhập lại 2 lần | Đăng ký thành công qua API, xác nhận đúng một CASH và lưu ID; đăng nhập hai lần, kiểm tra HTTP 200 và DB sau mỗi lần | Sau mỗi lần đăng nhập vẫn đúng một CASH, ID không đổi, trạng thái ACTIVE | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-002 | FR-ACC-01, BR-ACC-01, BR-ACC-02, FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-003, COND-ACC-012 | CASH, bỏ bank fields | Fixture create; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-003 | FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-010 | account_type = REGULAR | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-004 | FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-011 | account_type = SAVINGS | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-005 | FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-013 | account_type = CREDIT | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-006 | FR-ACC-02, DC-ACC-02 | I/FUN | COND-ACC-014 | account_type = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-007 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-004 | account_name = A | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-008 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-005 | account_name = A x100 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-009 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-006 | account_name = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-010 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-007 | account_name = rỗng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-011 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-008 | account_name = A x101 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-012 | FR-ACC-02, DC-ACC-01 | I/FUN | COND-ACC-009 | account_name = số 123 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-013 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-015 | bank_name = A | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-014 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-016 | bank_name = A x100 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-015 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-017 | bank_name = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-016 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-018 | bank_name = rỗng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-017 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | I/FUN | COND-ACC-019 | bank_name = A x101 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-018 | DC-ACC-03 | I/FUN | COND-ACC-099 | bank_name = số 123 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-019 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-020 | bank_account_number = 1 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-020 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-021 | bank_account_number = 1 x50 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-021 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-022 | bank_account_number = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-022 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-023 | bank_account_number = rỗng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-023 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | I/FUN | COND-ACC-024 | bank_account_number = 1 x51 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-024 | DC-ACC-04 | I/FUN | COND-ACC-100 | bank_account_number = số 123 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-025 | DC-ACC-04 | I/FUN | COND-ACC-101 | bank_account_number = 001234 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201; giữ số 0 đầu | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-026 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-025 | cùng bank và số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-027 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-026 | khác bank cùng số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-028 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-027 | cùng bank khác số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-029 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-028 | B tạo cùng cặp | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-030 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | I/REL | COND-ACC-029 | hai request đồng thời cùng cặp mới | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | một 201, một 409; đúng một nguồn | P2 | EP/WB | PASS theo log | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-031 | BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-102 | bank bidv cùng số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-032 | BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-103 | bank có khoảng trắng cùng số | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-033 | BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-104 | cặp cũ INACTIVE | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-034 | BR-ACC-04, DC-ACC-05 | I/FUN | COND-ACC-105 | SAVINGS trùng REGULAR | Fixture duplicate; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-035 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-030 | initial_balance = 0 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-036 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-031 | initial_balance = 0.01 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P1 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-037 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-032 | initial_balance = 9999999999999.99 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P1 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-038 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-033 | initial_balance = -0.01 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-039 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-034 | initial_balance = 10000000000000 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-040 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-035 | initial_balance = 0.001 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-041 | FR-ACC-02, DC-ACC-06 | I/FUN | COND-ACC-036 | initial_balance = abc | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-042 | DC-ACC-06 | I/FUN | COND-ACC-106 | initial_balance = thiếu | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201; 0.00 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-043 | FR-ACC-02, FR-ACC-06, BR-ACC-05, DC-ACC-07, FR-ACC-02, DC-COM-07, NFR-SEC-06 | I/FUN | COND-ACC-037, COND-ACC-083 | current_balance=999999 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-044 | FR-ACC-02, DC-COM-02, NFR-SEC-06 | I/FUN | COND-ACC-080 | user_id=B | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-045 | FR-ACC-02, DC-COM-06, NFR-SEC-06 | I/FUN | COND-ACC-081 | status=INACTIVE | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-046 | FR-ACC-02, DC-COM-03, NFR-SEC-06 | I/FUN | COND-ACC-082 | account_id=ID khác | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-047 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-039 | không giao dịch | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-048 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-040 | thu 200 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1200 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-049 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-041 | chi 200 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=800 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-050 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02, FR-ACC-05, BR-ACC-06 | I/FUN | COND-ACC-042, COND-ACC-043, COND-ACC-047 | transfer A→B 200 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=800 B=700 tổng=1500 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-051 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-044 | thu 200 ngày mai | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-052 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-044 | chi 200 ngày mai | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-053 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-045 | thu 200 CANCELLED | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-054 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-045 | chi 200 CANCELLED | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-055 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-045 | transfer 200 CANCELLED | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=1000 B=500 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-056 | FR-ACC-05, BR-ACC-06 | I/FUN | COND-ACC-046 | A và B không giao dịch | Fixture balance; thực hiện thao tác; kiểm tra response/DB | tổng=1500 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-057 | FR-ACC-05, BR-ACC-06 | I/FUN | COND-ACC-048 | user khác có 5000 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | tổng=1500 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-058 | FR-ACC-05, BR-ACC-06 | I/FUN | COND-ACC-046 | B INACTIVE | Fixture balance; thực hiện thao tác; kiểm tra response/DB | active=1000 all=1500 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-059 | BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-107 | A đầu 0.30, chi 0.10 và 0.20 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=0.00; timeline không exception | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-060 | BR-ACC-05, NFR-REL-02 | I/FUN | COND-ACC-108 | A đầu 100, chi 0.01 x100 | Fixture balance; thực hiện thao tác; kiểm tra response/DB | A=99.00; timeline không exception | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-061 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-049 | tên New Name | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; lưu tên | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-062 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-050 | initial_balance=1500, chưa giao dịch | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; current=1500 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-063 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau thu | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-064 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau chi | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-065 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau transfer đi | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-066 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau transfer đến | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-067 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau CANCELLED | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-068 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-051 | đổi initial_balance sau giao dịch tương lai | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-069 | BR-ACC-07 | I/FUN | COND-ACC-109 | gửi lại initial_balance cũ khi đã giao dịch | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; không đổi (characterization) | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-070 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | I/FUN | COND-ACC-052 | account_type=SAVINGS | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-071 | FR-ACC-02, FR-ACC-06, BR-ACC-05, DC-ACC-07 | I/FUN | COND-ACC-038 | current_balance=9999 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-072 | BR-ACC-04 | I/FUN | COND-ACC-110 | đổi bank và số sang cặp mới | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-073 | BR-ACC-04 | I/FUN | COND-ACC-111 | đổi sang cặp nguồn khác | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 409 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-074 | BR-ACC-04 | I/FUN | COND-ACC-112 | giữ cặp chính nguồn | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-075 | BR-ACC-03 | I/FUN | COND-ACC-113 | CASH thêm bank_name | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-076 | BR-ACC-03 | I/FUN | COND-ACC-114 | CASH thêm bank_account_number | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-077 | DC-ACC-01 | I/FUN | COND-ACC-115 | account_name = A | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-078 | DC-ACC-01 | I/FUN | COND-ACC-116 | account_name = A x100 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-079 | DC-ACC-01 | I/FUN | COND-ACC-117 | account_name = A x101 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-080 | DC-ACC-01 | I/FUN | COND-ACC-118 | account_name = rỗng | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-081 | DC-ACC-01 | I/FUN | COND-ACC-119 | account_name = số 123 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-082 | DC-ACC-03 | I/FUN | COND-ACC-120 | bank_name = rỗng | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-083 | DC-ACC-03 | I/FUN | COND-ACC-121 | bank_name = A x101 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-084 | DC-ACC-03 | I/FUN | COND-ACC-122 | bank_name = số 123 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-085 | DC-ACC-04 | I/FUN | COND-ACC-123 | bank_account_number = rỗng | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-086 | DC-ACC-04 | I/FUN | COND-ACC-124 | bank_account_number = 1 x51 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-087 | DC-ACC-04 | I/FUN | COND-ACC-125 | bank_account_number = số 123 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-088 | DC-ACC-06 | I/FUN | COND-ACC-126 | initial_balance = 0 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-089 | DC-ACC-06 | I/FUN | COND-ACC-127 | initial_balance = 0.01 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-090 | DC-ACC-06 | I/FUN | COND-ACC-128 | initial_balance = 9999999999999.99 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-091 | DC-ACC-06 | I/FUN | COND-ACC-129 | initial_balance = -0.01 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-092 | DC-ACC-06 | I/FUN | COND-ACC-130 | initial_balance = 10000000000000 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-093 | DC-ACC-06 | I/FUN | COND-ACC-131 | initial_balance = 0.001 | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-094 | DC-ACC-06 | I/FUN | COND-ACC-132 | initial_balance = abc | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-095 | DC-ACC-09 | I/FUN | COND-ACC-133 | status=DELETED | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-096 | NFR-SEC-06 | I/FUN | COND-ACC-134 | user_id=B | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-097 | NFR-SEC-06 | I/FUN | COND-ACC-135 | account_id=ID khác | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-098 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-053 | ngừng REGULAR có thu 200 chi 100 | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; INACTIVE; current=1100; GET detail và lịch sử giữ nguyên | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-099 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-054 | ngừng CASH | Fixture status; thực hiện thao tác; kiểm tra response/DB | 409; ACTIVE | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-100 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-055 | thu vào INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; không tạo | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-101 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-055 | chi từ INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; không tạo | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-102 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-055 | transfer từ INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; hai nguồn không đổi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-103 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-055 | transfer đến INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; hai nguồn không đổi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-104 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-056 | tạo lịch dùng INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; không tạo lịch | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-105 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-057 | đóng góp từ INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | từ chối; không tạo đóng góp | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-106 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-058 | kích hoạt lại | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; ACTIVE | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-107 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | I/FUN | COND-ACC-058 | kích hoạt rồi tạo thu 200 | Fixture status; thực hiện thao tác; kiểm tra response/DB | thành công; current tăng 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-108 | FR-ACC-03, DC-COM-04, FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-063, COND-ACC-069 | không page/per_page | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; page=1 per_page=15 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-109 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-064 | page = 1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; page=1 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-110 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-065 | page = 0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-111 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-066 | page = -1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-112 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-067 | page = 1.5 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-113 | FR-ACC-03, DC-COM-04 | I/FUN | COND-ACC-068 | page = abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-114 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-070 | per_page = 1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; 1 record | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-115 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-071 | per_page = 50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; 50 records | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-116 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-072 | per_page = 100 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200; 100 records | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-117 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-073 | per_page = 0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-118 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-074 | per_page = -1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-119 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-075 | per_page = 101 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-120 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-076 | per_page = 1.5 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-121 | FR-ACC-03, DC-COM-05 | I/FUN | COND-ACC-077 | per_page = abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-122 | FR-ACC-03, DC-COM-04, DC-COM-05 | I/FUN | COND-ACC-078 | page 1 và 2, per_page=50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 50 mỗi trang; không trùng ID | P1 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-123 | FR-ACC-03, DC-COM-04, DC-COM-05 | I/FUN | COND-ACC-079 | page=4 per_page=50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng | P1 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-124 | DC-COM-04, DC-COM-05 | I/FUN | COND-ACC-136 | page=3 per_page=50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 5 records; total=105 | P2 | BVA | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-125 | DC-COM-04, DC-COM-05 | I/FUN | COND-ACC-137 | fixture không nguồn | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng; total=0 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-126 | DC-COM-04, DC-COM-05 | I/FUN | COND-ACC-138 | cùng giá trị sort, đọc nhiều trang | Fixture list; thực hiện thao tác; kiểm tra response/DB | ổn định, không trùng/mất ID | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-127 | FR-ACC-03 | I/FUN | COND-ACC-139 | type=CASH | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ CASH | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-128 | FR-ACC-03 | I/FUN | COND-ACC-140 | type=REGULAR | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ REGULAR | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-129 | FR-ACC-03 | I/FUN | COND-ACC-141 | type=SAVINGS | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ SAVINGS | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-130 | FR-ACC-03 | I/FUN | COND-ACC-142 | type=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-131 | FR-ACC-03 | I/FUN | COND-ACC-143 | status=ACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ ACTIVE | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-132 | FR-ACC-03 | I/FUN | COND-ACC-144 | status=INACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ INACTIVE | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-133 | FR-ACC-03 | I/FUN | COND-ACC-145 | status=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-134 | FR-ACC-03 | I/FUN | COND-ACC-146 | type=REGULAR&status=ACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | thỏa cả hai | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-135 | FR-ACC-03 | I/FUN | COND-ACC-147 | filter không khớp | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-136 | FR-ACC-03 | I/FUN | COND-ACC-148 | sort=account_name&direction=asc | Fixture list; thực hiện thao tác; kiểm tra response/DB | tên tăng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-137 | FR-ACC-03 | I/FUN | COND-ACC-149 | sort=account_name&direction=desc | Fixture list; thực hiện thao tác; kiểm tra response/DB | tên giảm | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-138 | FR-ACC-03 | I/FUN | COND-ACC-150 | sort=initial_balance&direction=asc | Fixture list; thực hiện thao tác; kiểm tra response/DB | số tăng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-139 | FR-ACC-03 | I/FUN | COND-ACC-151 | sort=initial_balance&direction=desc | Fixture list; thực hiện thao tác; kiểm tra response/DB | số giảm | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-140 | FR-ACC-03 | I/FUN | COND-ACC-152 | sort=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-141 | FR-ACC-03 | I/FUN | COND-ACC-153 | direction=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-142 | FR-ACC-03 | I/FUN | COND-ACC-154 | không sort/direction | Fixture list; thực hiện thao tác; kiểm tra response/DB | created_at giảm | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-143 | FR-ACC-03 | I/FUN | COND-ACC-155 | sort=account_type | Fixture list; thực hiện thao tác; kiểm tra response/DB | loại giảm | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-144 | FR-ACC-03 | I/FUN | COND-ACC-156 | sort=status | Fixture list; thực hiện thao tác; kiểm tra response/DB | status giảm | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-145 | NFR-SEC-02 | I/SEC | COND-ACC-157 | A list | Fixture security; thực hiện thao tác; kiểm tra response/DB | không có B | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-146 | NFR-SEC-02 | I/SEC | COND-ACC-158 | A GET ID B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-147 | NFR-SEC-02 | I/SEC | COND-ACC-159 | A PATCH ID B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404; B không đổi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-148 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-ACC-084 | list không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-149 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-ACC-085 | list token sai | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-150 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-ACC-086 | list token đã thu hồi | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-151 | NFR-SEC-01 | I/SEC | COND-ACC-160 | POST không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-152 | NFR-SEC-01 | I/SEC | COND-ACC-161 | PATCH không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-153 | NFR-SEC-01 | I/SEC | COND-ACC-162 | GET detail không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-154 | NFR-SEC-01 | I/SEC | COND-ACC-163 | GET summary không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-155 | BR-ACC-12 | I/FUN | COND-ACC-164 | initial 1000, reserved 800, không txn; patch initial 500 | Fixture risk; thực hiện thao tác; kiểm tra response/DB | characterization: nếu thành công available=-300 shortfall=300 | P1 | EP/WB | PASS characterization | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-156 | BR-ACC-05 | I/FUN | COND-ACC-165 | A=1000; thu 10 trước t, 20 tại t, 40 sau t; đồng bộ PHP/DB | Fixture risk; thực hiện thao tác; kiểm tra response/DB | tại t current=1030, summary nhất quán | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-157 | BR-ACC-06 | I/FUN | COND-ACC-166 | hai nguồn 6000000000000 mỗi nguồn | Fixture risk; thực hiện thao tác; kiểm tra response/DB | characterization: ghi response và khả năng biểu diễn tổng 12000000000000; không mất dữ liệu | P1 | EP/WB | FAIL assertion; characterization ghi nhận giới hạn | Chờ phân tích ảnh hưởng | NOT RUN |


## CAT — Bộ bàn giao backend (33 UT, 181 IT)

Fixture độc lập A/B, token Sanctum thật; reset guard giữa request. create POST /api/v1/categories mặc định category_name Ăn uống cá nhân, category_type EXPENSE, icon food, need_type ESSENTIAL, parent_category_id null. patch PATCH /api/v1/categories/{id}, danh mục ACTIVE của A; name/icon/need/type/status là các trường category_name/icon/need_type/category_type/status. hierarchy cây A→B→C cùng chủ và loại, thêm gốc khác khi cần; create hoặc patch theo mô tả. unique tạo trước danh mục tên Ăn uống trong phạm vi nêu, thử tạo/rename/reparent cùng tên; parent-risk tạo cây có trạng thái nêu. concurrent dùng hai kết nối độc lập, fixture committed, barrier và kiểm tra DB cuối; không transaction bao ngoài. status dùng DELETE để ngừng, PATCH status ACTIVE để kích hoạt, GET detail kiểm tra availability. txn dùng nguồn ACTIVE 1000, giao dịch 100, payload hợp lệ theo TXN; báo cáo cùng kỳ có giao dịch chi 100. list GET /api/v1/categories với 105 danh mục A, đủ loại/trạng thái, tree=false; tree fixture theo mô tả, GET tree=true trừ khi nêu khác. security dùng endpoint theo thao tác, token thật hoặc token lỗi. Mọi 422 kiểm tra trường lỗi; mọi từ chối kiểm tra DB không đổi; thành công kiểm tra response, ID, DB. UT activeParentPath dùng Eloquent Collection keyed by ID trong bộ nhớ, A→B→C và D nhánh khác; FormRequest gọi prepareForValidation không DB. Không chạy production.

CAT-01/02: expected nghiệp vụ đã trao đổi nhưng BR-CAT-10–15/DC-CAT-10 chưa có trong đặc tả hiện tại; giữ TC kiểm chứng, chưa kết luận FAIL nghiệp vụ cho đến khi xác nhận căn cứ. CAT-03/04: kiểm chứng đồng thời và cây lọc, characterization nếu chưa có quy tắc. Tái sử dụng 9 methods CategoryApiTest; không coi là PASS trước thực thi. COND-CAT-034 chờ System Test. Các biến thể boolean yes/no/on/off và tổ hợp trạng thái dư thừa NC-05. Các TC liên module tham chiếu lại tại TXN/RPT.

| TC | Yêu cầu | Mức/loại | Condition | Dữ liệu | Bước | Expected | Ưu tiên | Kỹ thuật | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-UT-CAT-001 | BR-CAT-06 | U/FUN | COND-CAT-068 | A ACTIVE gốc | Gọi activeParentPath với fixture UT | [] | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-002 | BR-CAT-06 | U/FUN | COND-CAT-069 | A INACTIVE | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-003 | BR-CAT-06 | U/FUN | COND-CAT-070 | B ACTIVE dưới A ACTIVE | Gọi activeParentPath với fixture UT | [A] | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-004 | BR-CAT-06 | U/FUN | COND-CAT-071 | C ACTIVE dưới B,A ACTIVE | Gọi activeParentPath với fixture UT | [A,B] | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-005 | BR-CAT-06 | U/FUN | COND-CAT-072 | C INACTIVE | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-006 | BR-CAT-06 | U/FUN | COND-CAT-073 | B INACTIVE, C ACTIVE | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-007 | BR-CAT-06 | U/FUN | COND-CAT-074 | A INACTIVE, B,C ACTIVE | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-008 | BR-CAT-06 | U/FUN | COND-CAT-075 | D nhánh khác INACTIVE; kiểm tra C | Gọi activeParentPath với fixture UT | [A,B] | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-009 | BR-CAT-06 | U/FUN | COND-CAT-076 | A ACTIVE có con | Gọi activeParentPath với fixture UT | [] | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-010 | BR-CAT-06 | U/FUN | COND-CAT-077 | ID không tồn tại | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-011 | BR-CAT-06 | U/FUN | COND-CAT-078 | cha thiếu trong collection | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-012 | BR-CAT-06 | U/FUN | COND-CAT-079 | A tự tham chiếu | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-013 | BR-CAT-06 | U/FUN | COND-CAT-080 | A→B→A | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-014 | BR-CAT-06 | U/FUN | COND-CAT-081 | A→B→C→A | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-015 | BR-CAT-06 | U/FUN | COND-CAT-082 | collection rỗng | Gọi activeParentPath với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-016 | DC-CAT-01 | U/FUN | COND-CAT-083 | name ' Ăn uống ' | Gọi StoreCategoryRequest với fixture UT | Ăn uống | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-017 | DC-CAT-03 | U/FUN | COND-CAT-084 | icon ' food ' | Gọi StoreCategoryRequest với fixture UT | food | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-018 | DC-CAT-01 | U/FUN | COND-CAT-085 | name số | Gọi StoreCategoryRequest với fixture UT | giữ số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-019 | DC-CAT-03 | U/FUN | COND-CAT-086 | icon số | Gọi StoreCategoryRequest với fixture UT | giữ số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-020 | DC-CAT-03 | U/FUN | COND-CAT-087 | icon null | Gọi StoreCategoryRequest với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-021 | DC-CAT-01 | U/FUN | COND-CAT-088 | name ' Ăn uống ' | Gọi UpdateCategoryRequest với fixture UT | Ăn uống | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-022 | DC-CAT-03 | U/FUN | COND-CAT-089 | icon ' food ' | Gọi UpdateCategoryRequest với fixture UT | food | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-023 | DC-CAT-01 | U/FUN | COND-CAT-090 | name số | Gọi UpdateCategoryRequest với fixture UT | giữ số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-024 | DC-CAT-03 | U/FUN | COND-CAT-091 | icon số | Gọi UpdateCategoryRequest với fixture UT | giữ số | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-025 | DC-CAT-03 | U/FUN | COND-CAT-092 | icon null | Gọi UpdateCategoryRequest với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-026 | FR-CAT-06 | U/FUN | COND-CAT-093 | true | Gọi IndexCategoryRequest với fixture UT | true | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-027 | FR-CAT-06 | U/FUN | COND-CAT-094 | false | Gọi IndexCategoryRequest với fixture UT | false | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-028 | FR-CAT-06 | U/FUN | COND-CAT-095 | 'true' | Gọi IndexCategoryRequest với fixture UT | true | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-029 | FR-CAT-06 | U/FUN | COND-CAT-096 | 'false' | Gọi IndexCategoryRequest với fixture UT | false | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-030 | FR-CAT-06 | U/FUN | COND-CAT-097 | '1' | Gọi IndexCategoryRequest với fixture UT | true | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-031 | FR-CAT-06 | U/FUN | COND-CAT-098 | '0' | Gọi IndexCategoryRequest với fixture UT | false | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-032 | FR-CAT-06 | U/FUN | COND-CAT-099 | 'abc' | Gọi IndexCategoryRequest với fixture UT | null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-033 | FR-CAT-06 | U/FUN | COND-CAT-100 | thiếu tree | Gọi IndexCategoryRequest với fixture UT | không bổ sung | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-001 | FR-CAT-01, BR-CAT-01 | I/FUN | COND-CAT-002 | login lại hai lần | Fixture default; thực hiện thao tác; kiểm tra response/DB | số lượng và ID danh mục không đổi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-002 | FR-CAT-01, BR-CAT-01 | I/FUN | COND-CAT-003 | đăng ký A và B | Fixture default; thực hiện thao tác; kiểm tra response/DB | mỗi bộ đúng chủ, đủ thu chi | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-003 | BR-CAT-01 | I/FUN | COND-CAT-101 | ngừng một danh mục mặc định | Fixture default; thực hiện thao tác; kiểm tra response/DB | 57 bản ghi giữ nguyên, một INACTIVE | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-004 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-004 | name A | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-005 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-005 | name 100 ký tự | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-006 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-006 | thiếu name | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-007 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-007 | name rỗng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-008 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-008 | name 101 ký tự | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-009 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-009 | name số 123 | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-010 | DC-CAT-01 | I/FUN | COND-CAT-007 | name toàn khoảng trắng | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-011 | DC-CAT-01 | I/FUN | COND-CAT-102 | name ' Ăn uống ' | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201; lưu Ăn uống | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-012 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02, FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-010, COND-CAT-035 | type INCOME, need=null | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-013 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02, FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-011, COND-CAT-025 | type EXPENSE, parent=null | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-014 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | I/FUN | COND-CAT-012 | thiếu type | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-015 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | I/FUN | COND-CAT-013 | type TRANSFER | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-016 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | I/FUN | COND-CAT-014 | type INVALID | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-017 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-015 | bỏ icon | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-018 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-015 | icon null | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-019 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-016 | icon 100 ký tự | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-020 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-017 | icon 101 ký tự | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-021 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-018 | icon số | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-022 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-019 | need REQUIRED | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-023 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-020 | need ESSENTIAL | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-024 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-021 | need WANT | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-025 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-022 | need null | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-026 | DC-CAT-04 | I/FUN | COND-CAT-022 | bỏ need | Fixture create; thực hiện thao tác; kiểm tra response/DB | 201; null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-027 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-023 | need INVALID | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-028 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-024 | need số | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-029 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-036 | INCOME need REQUIRED | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-030 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-036 | INCOME need ESSENTIAL | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-031 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-036 | INCOME need WANT | Fixture create; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-032 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-026 | tạo con cùng chủ cùng loại | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 201 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-033 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-027 | tạo con dưới cha B | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-034 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-028 | EXPENSE dưới INCOME | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-035 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-029 | cha không tồn tại | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-036 | DC-CAT-05 | I/FUN | COND-CAT-103 | cha ID 0 | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-037 | DC-CAT-05 | I/FUN | COND-CAT-104 | cha ID -1 | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-038 | DC-CAT-05 | I/FUN | COND-CAT-105 | cha ID 1.5 | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-039 | DC-CAT-05 | I/FUN | COND-CAT-106 | cha ID abc | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-040 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-032 | tạo lần lượt cấp 3 và 4 | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 201 mỗi lần; đúng liên kết | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-041 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-030 | patch cha thành chính nó | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-042 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-031 | patch cha thành con trực tiếp | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-043 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-031 | patch cha thành cháu | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-044 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-033 | chuyển nhánh sang gốc khác | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 200; giữ quan hệ con | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-045 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-027 | patch cha khác chủ | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-046 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-028 | patch cha khác loại | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-047 | BR-CAT-09 | I/FUN | COND-CAT-107 | patch parent=null | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 200; thành gốc | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-048 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-029 | patch cha không tồn tại | Fixture hierarchy; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-049 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-108 | hai gốc cùng tên loại chủ | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối bản ghi thứ hai | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-050 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-109 | hai con cùng tên cùng cha | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-051 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-110 | khác hoa thường | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-052 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-111 | khác khoảng trắng đầu cuối | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-053 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-112 | trùng tên INACTIVE | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-054 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-113 | cùng tên khác cha | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-055 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-114 | cùng tên khác loại | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-056 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-115 | cùng tên khác user | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-057 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-116 | rename trùng | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-058 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-117 | reparent gây trùng | Fixture unique; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-059 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-118 | giữ tên chính nó | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-060 | Nghi vấn CAT-01; quy tắc duy nhất đã trao đổi, chưa đồng bộ BR/DC | I/FUN | COND-CAT-119 | hai create đồng thời cùng tên | Fixture unique; thực hiện thao tác; kiểm tra response/DB | chỉ một bản ghi | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-061 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | COND-CAT-120 | tạo con dưới cha INACTIVE | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-062 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | COND-CAT-121 | tạo con dưới cha ACTIVE ông INACTIVE | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-063 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | COND-CAT-122 | reparent sang cha INACTIVE | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-064 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | COND-CAT-123 | reparent sang cha ACTIVE tổ tiên INACTIVE | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | từ chối | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-065 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | COND-CAT-124 | reactivate toàn tổ tiên rồi tạo con | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | chấp nhận | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-066 | Nghi vấn CAT-02; quy tắc cha khả dụng chưa đồng bộ BR/DC | I/FUN | COND-CAT-125 | rename con dưới cha INACTIVE, không đổi cha | Fixture parent-risk; thực hiện thao tác; kiểm tra response/DB | chấp nhận; vẫn unavailable | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-067 | CAT-03; characterization | I/REL | COND-CAT-126 | ngừng cha đồng thời tạo con | Fixture concurrent; thực hiện thao tác; kiểm tra response/DB | kết quả tương ứng một thứ tự hợp lệ | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-068 | CAT-03; characterization | I/REL | COND-CAT-127 | ngừng cha đồng thời reparent | Fixture concurrent; thực hiện thao tác; kiểm tra response/DB | kết quả tương ứng một thứ tự hợp lệ | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-069 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/REL | COND-CAT-031 | A thành con B đồng thời B thành con A | Fixture concurrent; thực hiện thao tác; kiểm tra response/DB | không chu trình | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-070 | BR-CAT-06, NFR-REL-04 | I/REL | COND-CAT-128 | ngừng danh mục đồng thời tạo giao dịch | Fixture concurrent; thực hiện thao tác; kiểm tra response/DB | kết quả nhất quán thứ tự, không mất dữ liệu | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-071 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-004 | name 1 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-072 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-005 | name 100 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-073 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-008 | name 101 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-074 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-007 | name rỗng | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-075 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | I/FUN | COND-CAT-009 | name số | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-076 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-016 | icon 100 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-077 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-017 | icon 101 ký tự | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-078 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-018 | icon số | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-079 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | I/FUN | COND-CAT-015 | icon null | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; null | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-080 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-019 | need REQUIRED | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-081 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-020 | need ESSENTIAL | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-082 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-021 | need WANT | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-083 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-022 | need null | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-084 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-023 | need INVALID | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-085 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | I/FUN | COND-CAT-024 | need số | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-086 | FR-CAT-04, BR-CAT-08, DC-CAT-08 | I/FUN | COND-CAT-038 | EXPENSE đổi INCOME | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-087 | FR-CAT-04, BR-CAT-08, DC-CAT-08 | I/FUN | COND-CAT-038 | INCOME đổi EXPENSE | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-088 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | I/FUN | COND-CAT-036 | INCOME gán need ESSENTIAL | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-089 | DC-CAT-09 | I/FUN | COND-CAT-129 | status INVALID | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-090 | NFR-SEC-06 | I/FUN | COND-CAT-130 | user_id B | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-091 | NFR-SEC-06 | I/FUN | COND-CAT-131 | category_id khác | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-092 | FR-CAT-04, BR-CAT-08, DC-CAT-08 | I/FUN | COND-CAT-037 | name mới và icon mới | Fixture patch; thực hiện thao tác; kiểm tra response/DB | 200; lưu cả hai | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-093 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-039 | ngừng chưa có txn | Fixture status; thực hiện thao tác; kiểm tra response/DB | 204; INACTIVE, còn bản ghi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-094 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-039 | ngừng có txn; đọc lại txn | Fixture status; thực hiện thao tác; kiểm tra response/DB | 204; giữ ID, số tiền, phân loại lịch sử | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-095 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | ngừng A | Fixture status; thực hiện thao tác; kiểm tra response/DB | A INACTIVE; B,C ACTIVE unavailable | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-096 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | ngừng B | Fixture status; thực hiện thao tác; kiểm tra response/DB | A available; B,C unavailable | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-097 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | ngừng C | Fixture status; thực hiện thao tác; kiểm tra response/DB | A,B available | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-098 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | reactivate A khi B,C ACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | cả ba available | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-099 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | reactivate A khi B INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | A available; B,C unavailable | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-100 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | reactivate B khi A INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | B ACTIVE unavailable | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-101 | BR-CAT-07; characterization | I/FUN | COND-CAT-132 | ngừng lại INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | 204; giữ bản ghi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-102 | DC-CAT-09; characterization | I/FUN | COND-CAT-133 | reactivate ACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; giữ trạng thái | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-103 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-043 | GET INACTIVE | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; unavailable | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-104 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | I/FUN | COND-CAT-033 | chuyển C sang cha khả dụng | Fixture status; thực hiện thao tác; kiểm tra response/DB | 200; available | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-105 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-041 | thu với INCOME khả dụng | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 1100 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-106 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với EXPENSE khả dụng | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 900 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-107 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với danh mục cha có con | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 900 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-108 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với danh mục cấp 3 | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 900 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-109 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-041 | thu với EXPENSE | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-110 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-041 | chi với INCOME | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-111 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với INACTIVE | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-112 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với ACTIVE dưới cha INACTIVE | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-113 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi với ACTIVE dưới ông INACTIVE | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-114 | BR-CAT-03, NFR-SEC-02 | I/FUN | COND-TXN-034 | chi với danh mục B | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-115 | BR-CAT-06 | I/FUN | COND-TXN-033 | chi với ID không tồn tại | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-116 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | chi sau reactivate toàn tổ tiên | Fixture txn; thực hiện thao tác; kiểm tra response/DB | thành công; số dư 900 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-117 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-040 | patch txn sang danh mục unavailable | Fixture txn; thực hiện thao tác; kiểm tra response/DB | từ chối; txn cũ không đổi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-118 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-039 | rename danh mục đã có txn | Fixture txn; thực hiện thao tác; kiểm tra response/DB | giữ ID, số tiền, lịch sử | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-119 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | I/FUN | COND-CAT-039 | báo cáo sau ngừng | Fixture txn; thực hiện thao tác; kiểm tra response/DB | chi lịch sử 100 vẫn được tính | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-120 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | một gốc rồi thêm gốc và nhánh | Fixture tree; thực hiện thao tác; kiểm tra response/DB | đúng cây từng lần | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-121 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | cây bốn cấp | Fixture tree; thực hiện thao tác; kiểm tra response/DB | đủ cấp, không mất ID | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-122 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | nhánh INACTIVE | Fixture tree; thực hiện thao tác; kiểm tra response/DB | đúng status và availability | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-123 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-043 | GET chi tiết con | Fixture tree; thực hiện thao tác; kiểm tra response/DB | đúng cha, loại, status | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-124 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | cây rỗng | Fixture tree; thực hiện thao tác; kiểm tra response/DB | rỗng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-125 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | tree=false | Fixture tree; thực hiện thao tác; kiểm tra response/DB | phẳng, pagination | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-126 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/FUN | COND-CAT-042 | tree=true | Fixture tree; thực hiện thao tác; kiểm tra response/DB | children, không pagination | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-127 | FR-CAT-06 | I/FUN | COND-CAT-134 | tree=abc | Fixture tree; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-128 | CAT-04; characterization | I/FUN | COND-CAT-135 | tree=true status=ACTIVE cha INACTIVE | Fixture tree; thực hiện thao tác; kiểm tra response/DB | ghi nhận con lên gốc kết quả; giữ parent ID, unavailable | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-129 | CAT-04; characterization | I/FUN | COND-CAT-136 | tree=true parent_id=A | Fixture tree; thực hiện thao tác; kiểm tra response/DB | ghi nhận con trực tiếp, giữ parent ID | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-130 | CAT-04; characterization | I/FUN | COND-CAT-137 | tree=true per_page=1 | Fixture tree; thực hiện thao tác; kiểm tra response/DB | ghi nhận bỏ qua pagination | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-131 | FR-CAT-06, DC-COM-04, FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-045, COND-CAT-051 | bỏ page/per_page/sort/direction | Fixture list; thực hiện thao tác; kiểm tra response/DB | page1, 15 records, tên tăng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-132 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-046 | page=1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 200 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-133 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-047 | page=0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-134 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-048 | page=-1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-135 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-049 | page=1.5 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-136 | FR-CAT-06, DC-COM-04 | I/FUN | COND-CAT-050 | page=abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-137 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-052 | per_page=1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 1 record | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-138 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-053 | per_page=50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 50 records | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-139 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-054 | per_page=100 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 100 records | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-140 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-055 | per_page=0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-141 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-056 | per_page=-1 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-142 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-057 | per_page=101 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-143 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-058 | per_page=1.5 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-144 | FR-CAT-06, DC-COM-05 | I/FUN | COND-CAT-059 | per_page=abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-145 | FR-CAT-06, DC-COM-04, DC-COM-05 | I/FUN | COND-CAT-060 | page1 và 2 per_page50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | không trùng ID | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-146 | FR-CAT-06, DC-COM-04, DC-COM-05 | I/FUN | COND-CAT-061 | page4 per_page50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-147 | DC-COM-05 | I/FUN | COND-CAT-138 | page3 per_page50 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 5 records total105 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-148 | DC-COM-04 | I/FUN | COND-CAT-139 | nhiều giá trị sort bằng nhau | Fixture list; thực hiện thao tác; kiểm tra response/DB | ổn định, không trùng/mất ID | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-149 | FR-CAT-06 | I/FUN | COND-CAT-140 | type=INCOME | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ INCOME | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-150 | FR-CAT-06 | I/FUN | COND-CAT-141 | type=EXPENSE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ EXPENSE | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-151 | FR-CAT-06 | I/FUN | COND-CAT-142 | type=TRANSFER | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-152 | FR-CAT-06 | I/FUN | COND-CAT-143 | status=ACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ ACTIVE, gồm con unavailable | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-153 | FR-CAT-06 | I/FUN | COND-CAT-144 | status=INACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ INACTIVE | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-154 | FR-CAT-06 | I/FUN | COND-CAT-145 | status=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-155 | FR-CAT-06 | I/FUN | COND-CAT-146 | parent_id=A | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ con trực tiếp | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-156 | FR-CAT-06 | I/FUN | COND-CAT-147 | parent_id null (query rỗng chuẩn hóa null) | Fixture list; thực hiện thao tác; kiểm tra response/DB | chỉ gốc | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-157 | FR-CAT-06 | I/FUN | COND-CAT-148 | parent_id không tồn tại | Fixture list; thực hiện thao tác; kiểm tra response/DB | rỗng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-158 | FR-CAT-06 | I/FUN | COND-CAT-149 | parent_id=0 | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-159 | FR-CAT-06 | I/FUN | COND-CAT-150 | parent_id=abc | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-160 | FR-CAT-06 | I/FUN | COND-CAT-151 | type=EXPENSE&status=ACTIVE | Fixture list; thực hiện thao tác; kiểm tra response/DB | thỏa cả hai | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-161 | FR-CAT-06 | I/FUN | COND-CAT-152 | sort=category_name&direction=asc | Fixture list; thực hiện thao tác; kiểm tra response/DB | tên tăng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-162 | FR-CAT-06 | I/FUN | COND-CAT-153 | sort=category_name&direction=desc | Fixture list; thực hiện thao tác; kiểm tra response/DB | tên giảm | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-163 | FR-CAT-06 | I/FUN | COND-CAT-154 | sort=category_id&direction=desc | Fixture list; thực hiện thao tác; kiểm tra response/DB | ID giảm | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-164 | FR-CAT-06 | I/FUN | COND-CAT-155 | sort=category_type | Fixture list; thực hiện thao tác; kiểm tra response/DB | loại tăng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-165 | FR-CAT-06 | I/FUN | COND-CAT-156 | sort=status | Fixture list; thực hiện thao tác; kiểm tra response/DB | status tăng | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-166 | FR-CAT-06 | I/FUN | COND-CAT-157 | sort=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-167 | FR-CAT-06 | I/FUN | COND-CAT-158 | direction=INVALID | Fixture list; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-168 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/SEC | COND-CAT-044 | A GET list và tree có danh mục B | Fixture security; thực hiện thao tác; kiểm tra response/DB | không chứa B | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-169 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | I/SEC | COND-CAT-044 | A GET detail B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-170 | NFR-SEC-02 | I/SEC | COND-CAT-159 | A PATCH B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404; không đổi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-171 | NFR-SEC-02 | I/SEC | COND-CAT-160 | A DELETE B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 404; không đổi | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-172 | FR-CAT-02, DC-COM-02, NFR-SEC-06 | I/SEC | COND-CAT-062 | POST user_id B | Fixture security; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-173 | FR-CAT-02, DC-COM-06, NFR-SEC-06 | I/SEC | COND-CAT-063 | POST status INACTIVE | Fixture security; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-174 | FR-CAT-02, DC-COM-03, NFR-SEC-06 | I/SEC | COND-CAT-064 | POST category_id tự gán | Fixture security; thực hiện thao tác; kiểm tra response/DB | 422 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-175 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-CAT-065 | GET list không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-176 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-CAT-066 | GET list token sai | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-177 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-CAT-067 | GET list token thu hồi | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P1 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-178 | NFR-SEC-01 | I/SEC | COND-CAT-161 | POST không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-179 | NFR-SEC-01 | I/SEC | COND-CAT-162 | PATCH không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-180 | NFR-SEC-01 | I/SEC | COND-CAT-163 | DELETE không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-181 | NFR-SEC-01 | I/SEC | COND-CAT-164 | GET detail không token | Fixture security; thực hiện thao tác; kiểm tra response/DB | 401 | P2 | EP/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |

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

## TXN — Bộ bàn giao backend (248 IT)

Fixture mặc định A=1000000 B=500000 C=200000, ACTIVE cùng chủ; token Sanctum thật, danh mục đúng loại khả dụng; POST mặc định EXPENSE amount=200000 transaction_date=T, account_id=A; TRANSFER bỏ category_id, đích B; INCOME dùng danh mục thu. T=23/12/2026 12:00 +07. API /api/v1/transactions; PATCH/DELETE/GET detail dùng ID fixture. Dữ liệu riêng từng ca; số dư ghi trong expected là số dư sau thao tác, các nguồn không nêu giữ nguyên. POST thành công 201, PATCH 200, DELETE 204; kiểm tra DB, số bản ghi, ID, số dư; mọi từ chối không đổi dữ liệu. Timeline dùng số dư và thứ tự thời gian nêu trong dòng, ngày tăng dần trước T trừ khi ghi tương lai; tạo fixture trước thao tác cuối. Clock freeze rồi advance; query GET list trừ khi ghi khác, fixture 105 giao dịch đa dạng loại/trạng thái/ngày và user khác; kiểm tra toàn bộ ID, thứ tự và metadata. Concurrency hai worker/kết nối độc lập, fixture committed, barrier, không transaction bao ngoài; fault injection chỉ test. Reserved fixture đóng góp A600000, giữ nguyên contribution và không tự release; kiểm tra current/reserved/available/shortfall và warning API nếu có. History tạo giao dịch hợp lệ trước khi ngừng tham chiếu. Characterization không kết luận bug nếu thiếu căn cứ. TXN-09 đã đồng bộ COND100/102 theo DC-TXN-17; date/id là ca âm COND103; TXN-08 frontend BusinessDate gửi UTC đầu/cuối ngày, API date-only khảo sát. TXN-06 retry sau commit cần xác minh REL/frontend. 11 methods TransactionApiTest tái sử dụng theo assertion thực tế; chưa chạy. Không UT riêng vì service phụ thuộc DB. AI 107–129,166–188 bàn giao nhóm AI. COND160/161 dùng dataset chi trước khoản chi đã tồn tại, kiểm tra rollback và số dư. Không thay đổi sản phẩm.

| TC | Yêu cầu | Mức/loại | Condition | Dữ liệu | Bước | Expected | Ưu tiên | Kỹ thuật | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-IT-TXN-001 | FR-TXN-01, BR-TXN-01, BR-TXN-06, DC-TXN-02, FR-TXN-01, FR-TXN-02, FR-TXN-03 | I/FUN | COND-TXN-001, COND-TXN-002, COND-TXN-024 | thu A 200000 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=1200000, một giao dịch | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-002 | FR-TXN-02, BR-TXN-01, BR-TXN-07, DC-TXN-02, FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01 | I/FUN | COND-TXN-003, COND-TXN-004, COND-TXN-025, COND-TXN-016 | chi A 200000 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=800000, một giao dịch | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-003 | FR-TXN-03, BR-TXN-01, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, DC-TXN-02, FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, NFR-REL-01 | I/FUN | COND-TXN-005, COND-TXN-006, COND-TXN-026, COND-TXN-037, COND-TXN-047 | chuyển A B 200000 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=800000 B=700000 tổng 1700000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-004 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, NFR-REL-01 | I/FUN | COND-TXN-045 | chuyển A B 1000000 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=0 B=1500000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-005 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, NFR-REL-01 | I/FUN | COND-TXN-046, COND-TXN-048 | chuyển A B 1000000.01 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-006 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-189 | chi A 1000000 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=0 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-007 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-190 | chi A 1000000.01 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-008 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, NFR-REL-01 | I/FUN | COND-TXN-044 | TRANSFER có category_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-009 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-191 | INCOME có destination_account_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-010 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-192 | EXPENSE có destination_account_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-011 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-193 | chuyển A B rồi B C mỗi lần 100000 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=900000 B=500000 C=300000 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-012 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-007 | amount=0.01 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-013 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-008 | amount=1 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-014 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-009 | thu max 9999999999999.99 nguồn ban đầu 0 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-015 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-010 | thiếu amount | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-016 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-011 | amount=0 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-017 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-012 | amount=-0.01 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-018 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-013 | amount=0.001 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-019 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-014 | amount=10000000000000 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-020 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | I/FUN | COND-TXN-015 | amount=abc | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-021 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-194 | amount rỗng | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-022 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-195 | amount null | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-023 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-196 | amount mảng | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-024 | FR-TXN-02, FR-TXN-03, BR-TXN-25 | I/FUN | COND-TXN-160 | A=100; đã có chi80 tại T-1 ngày; thêm chi30 tại T-2 ngày | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409; A=20, chỉ còn chi80, không thêm bản ghi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-025 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-197 | A=100 thu50 ngày10 thêm chi120 ngày11 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=30 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-026 | FR-TXN-02, FR-TXN-15, BR-TXN-25 | I/FUN | COND-TXN-161 | A=100; đã có chi80 tại T+2 ngày; thêm chi30 tại T+1 ngày | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409; A hiện tại=100, chỉ còn chi80 tương lai | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-027 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-198 | A=100 chi tương lai80 thêm chi hiện tại20 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-028 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, BR-TXN-25 | I/FUN | COND-TXN-059 | A=100 chuyển tương lai100.01 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-029 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-199 | A=100 thu tương lai100 rồi chi150 sau thu | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 hiện tại A=100 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-030 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-200 | A=100 thu tương lai100 rồi chi150 trước thu | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-031 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-068 | thu A200000 thành300000 | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=1300000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-032 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-069 | thu A200000 thành100000 | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=1100000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-033 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-068 | chi A200000 thành300000 | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=700000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-034 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-069 | chi A200000 thành100000 | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=900000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-035 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-070 | thu A200000 đổi B | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=1000000 B=700000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-036 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-070 | chi A200000 đổi B | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=1000000 B=300000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-037 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-068 | chuyển A B200000 thành300000 | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=700000 B=800000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-038 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-069 | chuyển A B200000 thành100000 | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=900000 B=600000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-039 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-201 | chuyển A B200000 đổi đích C | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=800000 B=500000 C=400000 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-040 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-070 | chuyển A B200000 đổi nguồn C | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=1000000 B=700000 C=0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-041 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-202 | chi A200000 đổi danh mục hợp lệ | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=800000 danh mục mới | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-042 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-203 | chi A200000 sửa note | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=800000 note mới | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-043 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-073 | chi đổi INCOME | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-044 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-165 | chi A200000 tăng 1000000.01 | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-045 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-071 | chi A200000 đổi ngày tương lai | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=1000000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-046 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-072 | chi tương lai A200000 đổi ngày hiện tại | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=800000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-047 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-074 | CANCELLED sửa note | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | từ chối | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-048 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | I/FUN | COND-TXN-075 | giao dịch hoàn thành mục tiêu sửa amount | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | từ chối | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-049 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-076 | hủy thu A200000 | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 204 A=1000000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-050 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-077 | hủy chi A200000 | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 204 A=1000000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-051 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-078 | hủy chuyển A B200000 | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 204 A=1000000 B=500000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-052 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-079 | hủy thu tương lai | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 204 số dư không đổi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-053 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-079 | hủy chi tương lai | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 204 số dư không đổi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-054 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-079 | hủy chuyển tương lai | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 204 hai số dư không đổi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-055 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-080 | hủy lần hai | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-056 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-081 | hủy giao dịch hoàn thành mục tiêu | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-057 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, NFR-REL-02 | I/FUN | COND-TXN-082 | hủy giao dịch xác nhận kỳ | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | CANCELLED kỳ PENDING | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-058 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-204 | hủy rồi GET chi tiết | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | giữ lịch sử | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-059 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-205 | hủy chi rồi GET báo cáo | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | không tính khoản chi | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-060 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-206 | hủy chi rồi GET ngân sách | DELETE; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | không tính khoản chi | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-061 | FR-TXN-17, BR-TXN-16, BR-TXN-25 | I/FUN | COND-TXN-163 | A100 thu100 chi150 hủy thu | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 A50 thu COMPLETED | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-062 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-207 | A100 B0 chuyển100 B chi80 hủy chuyển | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 A0 B20 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-063 | FR-TXN-10, BR-TXN-15, BR-TXN-25 | I/FUN | COND-TXN-165 | A100 thu100 chi150 giảm thu40 | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 A50 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-064 | FR-TXN-10, BR-TXN-15, BR-TXN-25 | I/FUN | COND-TXN-165 | A100 thu100 chi150 đổi ngày thu sau chi | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-065 | FR-TXN-10, BR-TXN-15, BR-TXN-25 | I/FUN | COND-TXN-162 | A500 B100 chi A200 đổi nguồn B | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 A300 B100 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-066 | FR-TXN-10, BR-TXN-15, BR-TXN-25 | I/FUN | COND-TXN-165 | A100 B0 chuyển100 B chi80 giảm chuyển70 | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 A0 B20 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-067 | FR-TXN-10, BR-TXN-15, BR-TXN-25 | I/FUN | COND-TXN-165 | A100 chi tương lai80 tăng110 | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-068 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-163 | A100 thu tương lai100 chi tương lai150 hủy thu | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-069 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-208 | A100 B0 chuyển tương lai100 B chi tương lai80 hủy chuyển | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-070 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-25 | I/FUN | COND-TXN-164 | A0 thu100 rồi chi100 cùng timestamp | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-071 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-25 | I/FUN | COND-TXN-164 | A0 chi100 trước thu cùng timestamp | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-072 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-25 | I/FUN | COND-TXN-164 | A0 thu100 chi100 cùng timestamp thêm chi0.01 | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-073 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01 | I/FUN | COND-TXN-017 | thiếu account_id | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-074 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01 | I/FUN | COND-TXN-018 | account_id=0 | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-075 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01 | I/FUN | COND-TXN-019 | account_id=-1 | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-076 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01 | I/FUN | COND-TXN-020 | account_id=1.5 | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-077 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01 | I/FUN | COND-TXN-021 | account_id không tồn tại | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-078 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01 | I/FUN | COND-TXN-022 | account_id khác chủ | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-079 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01 | I/FUN | COND-TXN-023 | account_id INACTIVE | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-080 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-209 | account_id abc | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-081 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-210 | account_id null | timeline; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-082 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08 | I/FUN | COND-TXN-038 | thiếu destination_account_id | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-083 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-01 | I/FUN | COND-TXN-039, COND-TXN-153 | destination_account_id=0 | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-084 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-01 | I/FUN | COND-TXN-040, COND-TXN-154 | destination_account_id=-1 | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-085 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08 | I/FUN | COND-TXN-041 | đích khác chủ | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-086 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08 | I/FUN | COND-TXN-042 | đích INACTIVE | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-087 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08 | I/FUN | COND-TXN-043 | đích trùng nguồn | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-088 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-211 | đích không tồn tại | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-089 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-01 | I/FUN | COND-TXN-155 | đích 1.5 | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-090 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-212 | đích abc | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-091 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-213 | đích null | POST TRANSFER; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-092 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-02 | I/FUN | COND-TXN-027 | thiếu transaction_type | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-093 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-02 | I/FUN | COND-TXN-028 | type INVALID | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-094 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-214 | type null | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-095 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06 | I/FUN | COND-TXN-030 | INCOME thiếu category_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-096 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06 | I/FUN | COND-TXN-030 | EXPENSE thiếu category_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-097 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-01 | I/FUN | COND-TXN-031, COND-TXN-153 | category_id=0 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-098 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-01 | I/FUN | COND-TXN-032, COND-TXN-154 | category_id=-1 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-099 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-01 | I/FUN | COND-TXN-155 | category_id=1.5 | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-100 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-215 | category_id abc | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-101 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-216 | EXPENSE category_id null | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-102 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-217 | PATCH note nguồn INACTIVE | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | khảo sát 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-103 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-218 | PATCH note danh mục INACTIVE | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | khảo sát 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-104 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-219 | PATCH note tổ tiên INACTIVE | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | khảo sát 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-105 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-220 | PATCH thay nguồn INACTIVE bằng ACTIVE | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | khảo sát chấp nhận nếu timeline hợp lệ | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-106 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-221 | PATCH thay danh mục INACTIVE bằng khả dụng | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | khảo sát chấp nhận | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-107 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-222 | DELETE giao dịch nguồn INACTIVE | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chấp nhận nếu timeline hợp lệ | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-108 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-223 | DELETE giao dịch danh mục INACTIVE | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chấp nhận nếu timeline hợp lệ | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-109 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-224 | GET giao dịch nguồn và danh mục INACTIVE | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | giữ lịch sử | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-110 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-225 | POST recurring_occurrence_id tự gán | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | không liên kết trái phép | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-111 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-226 | PATCH recurring_occurrence_id tự gán | history; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | không đổi liên kết | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-112 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-04, FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24 | I/FUN | COND-TXN-050, COND-TXN-054 | chi T-1 ngày | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 A800000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-113 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24 | I/FUN | COND-TXN-055 | chi đúng T | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 A800000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-114 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, FR-TXN-15, BR-TXN-14 | I/FUN | COND-TXN-056, COND-TXN-159 | chi T+1 giây | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 COMPLETED A1000000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-115 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24 | I/FUN | COND-TXN-057 | tiến đồng hồ đến hạn chi | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A800000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-116 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24 | I/FUN | COND-TXN-058 | đọc số dư ba lần sau hạn | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A800000 mỗi lần | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-117 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, FR-TXN-15, BR-TXN-14 | I/FUN | COND-TXN-056, COND-TXN-057, COND-TXN-159 | thu tương lai rồi đến hạn | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | COMPLETED ngay A1000000 rồi1200000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-118 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, FR-TXN-15, BR-TXN-14 | I/FUN | COND-TXN-056, COND-TXN-057, COND-TXN-159 | chuyển tương lai rồi đến hạn | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | COMPLETED ngay A1000000 B500000 rồi A800000 B700000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-119 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-04 | I/FUN | COND-TXN-051 | thiếu transaction_date | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-120 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-04 | I/FUN | COND-TXN-052 | transaction_date abc | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-121 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-04 | I/FUN | COND-TXN-053 | 30/02/2026 | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-122 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-04 | I/FUN | COND-TXN-050 | 29/02/2028 | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-123 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-04 | I/FUN | COND-TXN-053 | 29/02/2027 | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-124 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-227 | transaction_date null | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-125 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-228 | hai biểu diễn timezone cùng thời điểm | clock; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | hiệu lực giống nhau | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-126 | FR-TXN-05, DC-TXN-09 | I/FUN | COND-TXN-060 | bỏ note | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-127 | FR-TXN-05, DC-TXN-09 | I/FUN | COND-TXN-060 | note null | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-128 | FR-TXN-05, DC-TXN-09 | I/FUN | COND-TXN-061 | note Ăn trưa | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 lưu đúng | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-129 | FR-TXN-05, DC-TXN-09 | I/FUN | COND-TXN-062 | note số | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-130 | FR-TXN-05, DC-TXN-09 | I/FUN | COND-TXN-063 | note mảng | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-131 | FR-TXN-05, DC-TXN-10 | I/FUN | COND-TXN-064 | bỏ location | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-132 | FR-TXN-05, DC-TXN-10 | I/FUN | COND-TXN-064 | location null | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-133 | FR-TXN-05, DC-TXN-10 | I/FUN | COND-TXN-065 | location 255 ký tự | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-134 | FR-TXN-05, DC-TXN-10 | I/FUN | COND-TXN-066 | location 256 ký tự | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-135 | FR-TXN-05, DC-TXN-10 | I/FUN | COND-TXN-067 | location số | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-136 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-229 | location mảng | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-137 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-230 | image null | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-138 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-231 | image 2048 ký tự | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 201 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-139 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-232 | image 2049 ký tự | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-140 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-233 | image số | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-141 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-234 | image mảng | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-142 | FR-TXN-11, FR-TXN-12, BR-TXN-03, NFR-SEC-02 | I/FUN | COND-TXN-083 | GET list | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chỉ bản thân | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-143 | FR-TXN-11, FR-TXN-12, BR-TXN-03, NFR-SEC-02 | I/FUN | COND-TXN-084 | GET detail | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | đúng ID amount loại ngày nguồn danh mục | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-144 | FR-TXN-11, FR-TXN-12, BR-TXN-03, NFR-SEC-02 | I/FUN | COND-TXN-085 | GET detail khác chủ | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 404 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-145 | FR-TXN-11, FR-TXN-12, BR-TXN-03, NFR-SEC-02 | I/FUN | COND-TXN-086 | PATCH khác chủ | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 404 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-146 | FR-TXN-11, FR-TXN-12, BR-TXN-03, NFR-SEC-02 | I/FUN | COND-TXN-087 | DELETE khác chủ | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 404 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-147 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-235 | GET ID không tồn tại | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 404 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-148 | FR-TXN-13, DC-TXN-14 | I/FUN | COND-TXN-088 | type INCOME | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chỉ INCOME | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-149 | FR-TXN-13, DC-TXN-14 | I/FUN | COND-TXN-089 | type EXPENSE | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chỉ EXPENSE | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-150 | FR-TXN-13, DC-TXN-14 | I/FUN | COND-TXN-090 | type TRANSFER | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chỉ TRANSFER | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-151 | FR-TXN-13, DC-TXN-14 | I/FUN | COND-TXN-091 | type INVALID | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-152 | FR-TXN-13, DC-TXN-15 | I/FUN | COND-TXN-092 | status COMPLETED | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chỉ COMPLETED | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-153 | FR-TXN-13, DC-TXN-15 | I/FUN | COND-TXN-093 | status CANCELLED | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chỉ CANCELLED | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-154 | FR-TXN-13, DC-TXN-15 | I/FUN | COND-TXN-094 | status INVALID | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-155 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-236 | account_id A | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | nguồn đi hoặc đến A | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-156 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-237 | category_id hợp lệ | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chỉ danh mục đó | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-157 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-238 | account_id khác chủ | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | không lộ dữ liệu | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-158 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-239 | category_id khác chủ | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | không lộ dữ liệu | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-159 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-240 | account_id 0 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-160 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-241 | category_id 0 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-161 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-242 | ID lọc không tồn tại | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | rỗng | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-162 | FR-TXN-13, DC-TXN-16 | I/FUN | COND-TXN-098 | type status account_id và ngày | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | thỏa tất cả | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-163 | FR-TXN-13, DC-TXN-16 | I/FUN | COND-TXN-095 | cùng ngày đủ cận giờ | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | đủ giao dịch | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-164 | FR-TXN-13, DC-TXN-16 | I/FUN | COND-TXN-096 | khoảng nhiều ngày | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | đúng khoảng | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-165 | FR-TXN-13, DC-TXN-16 | I/FUN | COND-TXN-097 | date_to trước date_from | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-166 | FR-TXN-13, DC-TXN-16 | I/FUN | COND-TXN-099 | khoảng không có giao dịch | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | rỗng | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-167 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-243 | date_from abc | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-168 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-244 | date_to abc | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-169 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-245 | chỉ date_from | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | đúng cận dưới | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-170 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-246 | chỉ date_to | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | đúng cận trên | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-171 | FR-TXN-13, DC-TXN-16 | I/FUN | COND-TXN-095 | giao dịch đúng cận dưới | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | bao gồm | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-172 | FR-TXN-13, DC-TXN-16 | I/FUN | COND-TXN-095 | giao dịch đúng cận trên | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | bao gồm | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-173 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-247 | hai cận chỉ ngày | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | khảo sát cận cuối ngày | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-174 | FR-TXN-14, DC-TXN-17 | I/FUN | COND-TXN-103 | sort date | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 theo DC-TXN-17 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-175 | FR-TXN-14, DC-TXN-17 | I/FUN | COND-TXN-101 | sort amount | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 200 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-176 | FR-TXN-14, DC-TXN-17 | I/FUN | COND-TXN-103 | sort id | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 theo DC-TXN-17 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-177 | FR-TXN-14, DC-TXN-17 | I/FUN | COND-TXN-100 | sort transaction_date | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 200 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-178 | FR-TXN-14, DC-TXN-17 | I/FUN | COND-TXN-102 | sort transaction_id | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 200 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-179 | FR-TXN-14, DC-TXN-17 | I/FUN | COND-TXN-103 | sort INVALID | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-180 | FR-TXN-14, DC-TXN-18 | I/FUN | COND-TXN-104 | direction asc | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | tăng | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-181 | FR-TXN-14, DC-TXN-18 | I/FUN | COND-TXN-105 | direction desc | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | giảm | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-182 | FR-TXN-14, DC-TXN-18 | I/FUN | COND-TXN-106 | direction INVALID | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-183 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-248 | bỏ sort direction | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | ngày giảm ID giảm | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-184 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-249 | trùng ngày | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | thứ tự ID ổn định | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-185 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-250 | trùng amount | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | thứ tự ID ổn định | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-186 | FR-TXN-11, DC-COM-04, DC-COM-05 | I/FUN | COND-TXN-130, COND-TXN-136 | bỏ page per_page | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | trang1 15 bản ghi | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-187 | FR-TXN-11, DC-COM-04 | I/FUN | COND-TXN-131 | page1 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 200 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-188 | FR-TXN-11, DC-COM-04 | I/FUN | COND-TXN-132 | page0 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-189 | FR-TXN-11, DC-COM-04 | I/FUN | COND-TXN-133 | page-1 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-190 | FR-TXN-11, DC-COM-04 | I/FUN | COND-TXN-134 | page1.5 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-191 | FR-TXN-11, DC-COM-04 | I/FUN | COND-TXN-135 | page abc | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-192 | FR-TXN-11, DC-COM-05 | I/FUN | COND-TXN-137 | per_page1 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 1 bản ghi | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-193 | FR-TXN-11, DC-COM-05 | I/FUN | COND-TXN-138 | per_page50 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 50 bản ghi | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-194 | FR-TXN-11, DC-COM-05 | I/FUN | COND-TXN-139 | per_page100 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 100 bản ghi | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-195 | FR-TXN-11, DC-COM-05 | I/FUN | COND-TXN-140 | per_page0 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-196 | FR-TXN-11, DC-COM-05 | I/FUN | COND-TXN-141 | per_page-1 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-197 | FR-TXN-11, DC-COM-05 | I/FUN | COND-TXN-142 | per_page101 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-198 | FR-TXN-11, DC-COM-05 | I/FUN | COND-TXN-143 | per_page1.5 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-199 | FR-TXN-11, DC-COM-05 | I/FUN | COND-TXN-144 | per_page abc | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-200 | FR-TXN-11, DC-COM-04, DC-COM-05 | I/FUN | COND-TXN-145 | hai trang liên tiếp | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | không trùng ID | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-201 | FR-TXN-11, DC-COM-04, DC-COM-05 | I/FUN | COND-TXN-146 | page4 per_page50 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | rỗng | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-202 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-251 | page3 per_page50 | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 5 bản ghi | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-203 | TXN — kiểm chứng bổ sung | I/FUN | COND-TXN-252 | lọc rồi phân trang | query; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | total last_page đúng | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-204 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-02, NFR-SEC-06 | I/SEC | COND-TXN-147 | tự gán user_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-205 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-06, NFR-SEC-06 | I/SEC | COND-TXN-148 | tự gán status | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-206 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-03, NFR-SEC-06 | I/SEC | COND-TXN-149 | tự gán transaction_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-207 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-07, NFR-SEC-06 | I/SEC | COND-TXN-150 | tự gán schedule_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-208 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-07, NFR-SEC-06 | I/SEC | COND-TXN-151 | tự gán saving_goal_id | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-209 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-07, NFR-SEC-06 | I/SEC | COND-TXN-152 | tự gán current_balance | POST; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-210 | TXN — kiểm chứng bổ sung | I/SEC | COND-TXN-147 | tự gán user_id | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-211 | TXN — kiểm chứng bổ sung | I/SEC | COND-TXN-148 | tự gán status | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-212 | TXN — kiểm chứng bổ sung | I/SEC | COND-TXN-149 | tự gán transaction_id | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-213 | TXN — kiểm chứng bổ sung | I/SEC | COND-TXN-150 | tự gán schedule_id | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-214 | TXN — kiểm chứng bổ sung | I/SEC | COND-TXN-151 | tự gán saving_goal_id | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-215 | TXN — kiểm chứng bổ sung | I/SEC | COND-TXN-152 | tự gán current_balance | PATCH; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 422 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-216 | FR-TXN-11, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-TXN-156 | GET list không token | auth; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 401 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-217 | FR-TXN-11, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-TXN-157 | GET token sai | auth; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 401 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-218 | FR-TXN-11, NFR-SEC-01, NFR-SEC-05 | I/SEC | COND-TXN-158 | GET token thu hồi | auth; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 401 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-219 | NFR-SEC-01 | I/SEC | COND-TXN-253 | POST không token | auth; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 401 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-220 | NFR-SEC-01 | I/SEC | COND-TXN-254 | PATCH không token | auth; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 401 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-221 | NFR-SEC-01 | I/SEC | COND-TXN-255 | DELETE không token | auth; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 401 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-222 | NFR-SEC-01 | I/SEC | COND-TXN-256 | GET detail không token | auth; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 401 | P2 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-223 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-257 | A100 hai chi60 | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | một thành công A40 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-224 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-258 | A100 hai chi50 | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | cả hai thành công A0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-225 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-259 | A100 hai thu50 | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | cả hai thành công A200 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-226 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, NFR-REL-01 | I/REL | COND-TXN-049 | A100 chuyển B60 C60 | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | một thành công | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-227 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, NFR-REL-01 | I/REL | COND-TXN-049 | A100 chuyển B50 C50 | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | cả hai thành công A0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-228 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-260 | A=B100 chuyển ngược chiều50 | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A=B100 không deadlock | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-229 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-261 | A100 chi60 và chuyển60 | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | một thành công | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-230 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-262 | hai hủy cùng giao dịch | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | một204 một409 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-231 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-263 | sửa và hủy cùng giao dịch | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | kết quả tương ứng thứ tự hợp lệ | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-232 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-264 | hai sửa cùng giao dịch | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | không tính trùng | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-233 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-265 | fault sau insert | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | rollback không còn bản ghi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-234 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-266 | advisory lock và row lock | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | có khóa khi ghi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-235 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-267 | hai kết nối tranh chấp khóa | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | giải phóng sau transaction | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-236 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-268 | mất mạng trước commit rồi retry | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | chỉ một giao dịch | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-237 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-269 | commit mất response rồi retry | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | khảo sát số bản ghi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-238 | BR-TXN-25, NFR-REL-08 | I/REL | COND-TXN-270 | chuyển commit mất response rồi retry | concurrency; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | khảo sát hai số dư và số bản ghi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-239 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-271 | chi300000 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A700000 khả dụng100000 thiếu0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-240 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-272 | chi400000 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A600000 khả dụng0 thiếu0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-241 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-273 | chi400000.01 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A599999.99 khả dụng-0.01 thiếu0.01 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-242 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-274 | chi800000 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A200000 khả dụng-400000 thiếu400000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-243 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-275 | chi1000000.01 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | 409 A1000000 khả dụng400000 thiếu0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-244 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-276 | chuyển B800000 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A200000 B1300000 khả dụng-400000 thiếu400000 tổng không đổi | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-245 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-277 | sửa chi300000 thành800000 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A200000 khả dụng-400000 thiếu400000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-246 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-278 | hủy chi800000 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A1000000 khả dụng400000 thiếu0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-247 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-279 | sau chi800000 thu400000 | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A600000 khả dụng0 thiếu0 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-248 | BR-ACC-12, BR-SAV-33 | I/FUN | COND-TXN-280 | chi tương lai800000 rồi đến hạn | reserved; tạo fixture, thực hiện thao tác cuối, đối chiếu response và DB | A1000000 khả dụng400000 thiếu0 rồi A200000 khả dụng-400000 thiếu400000 | P1 | EP/BVA/WB | Chưa tổng hợp | Chờ phân tích ảnh hưởng | NOT RUN |

TC-IT-AUT-074 được duyệt 23/12/2026; bổ sung kiểm tra response đồng thời, giữ nguyên AUT-004. Build test 401c5bf; đã thực thi chính thức run 51280425636, xem bảng dưới.

### Kết quả thực thi AUT-004 và AUT-074 — run 51280425636

| Run ID | TC ID | Ngày thực thi | Environment | Build/Commit | Phương pháp | Actual Result | Status | Evidence | Bug ID | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|---|
| 51280425636-1 | TC-IT-AUT-004 | 23/12/2026 | CI PostgreSQL test | 401c5bf | Automatic | 201/500; 1 user, 1 CASH, 57 danh mục | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51280425636/job/158406473669), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51280425636/artifacts/17640378385) | — | Assertion dữ liệu đạt |
| 51280425636-1 | TC-IT-AUT-074 | 23/12/2026 | CI PostgreSQL test | 401c5bf | Automatic | 201/500 thay vì 201/422; SQLSTATE 23505; assertion dữ liệu đạt | FAIL | [Log](https://github.com/mpiceus/finmate/actions/runs/51280425636/job/158406473669), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51280425636/artifacts/17640378385) | DEF-AUT-004 | Assertion response thất bại; chưa sửa sản phẩm |

Toàn suite 248 tests, 1732 assertions, 5 failures; diagnostic email 255 vẫn FAIL. Không đồng nhất số test suite với số TC AUT. Chờ đồng bộ DC/TC email để chốt tổng AUT.

### Bổ sung biên email độc lập theo DC-AUT-02

| TC ID | Yêu cầu | Mức/loại | Điều kiện | Dữ liệu | Bước | Expected | Priority | Kỹ thuật | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-IT-AUT-075 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-083 | ASCII local 32, nhãn 62/20/3 | Fixture R; POST register; kiểm tra HTTP và DB | 201; user tồn tại | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-076 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-084 | ASCII local 32, nhãn 63/20/3 | Fixture R; POST register; kiểm tra HTTP và DB | 201; user tồn tại | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-077 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-085 | ASCII local 32, nhãn 64/20/3 | Fixture R; POST register; kiểm tra HTTP và DB | 422 email; DB không đổi | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-078 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-083 | ASCII local 32, nhãn 20/62/3 | Fixture R; POST register; kiểm tra HTTP và DB | 201; user tồn tại | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-079 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-084 | ASCII local 32, nhãn 20/63/3 | Fixture R; POST register; kiểm tra HTTP và DB | 201; user tồn tại | P2 | BVA | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-080 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-085 | ASCII local 32, nhãn 20/64/3 | Fixture R; POST register; kiểm tra HTTP và DB | 422 email; DB không đổi | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-081 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-086 | ASCII local 63, nhãn 20/20/3 | Fixture R; POST register; kiểm tra HTTP và DB | 201; user tồn tại | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-082 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-087 | ASCII local 64, nhãn 20/20/3 | Fixture R; POST register; kiểm tra HTTP và DB | 201; user tồn tại | P2 | BVA | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-083 | FR-AUT-01, DC-AUT-02 | I/FUN | COND-AUT-088 | ASCII local 65, nhãn 20/20/3 | Fixture R; POST register; kiểm tra HTTP và DB | 422 email; DB không đổi | P2 | BVA | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |

Điều chỉnh fixture 038/061/066/072/073 để cô lập tổng độ dài; giữ expected và lịch sử thực thi. Hai diagnostic API 254/255 được thay bằng TC chính thức tương ứng; không tính trùng. Chờ CI mới. Biên nhãn và local-part bổ sung theo DC hiện hành; chưa mở rộng login ngoài các TC hiện có.

### Kết quả biên email độc lập — run 51285050019

| Run ID | TC ID | Ngày thực thi | Environment | Build/Commit | Phương pháp | Actual Result | Status | Evidence | Bug ID | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|---|
| 51285050019-1 | TC-IT-AUT-038 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-061 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-066 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-072 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-073 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | 201 thay vì 422 | FAIL | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | DEF-AUT-003 | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-075 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-076 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-077 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-078 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-079 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | 422 thay vì 201 | FAIL | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | DEF-AUT-002 | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-080 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-081 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-082 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | Assertion HTTP và DB đạt | PASS | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | — | Fixture độc lập; kết quả từ log tổng hợp |
| 51285050019-1 | TC-IT-AUT-083 | 23/12/2026 | CI PostgreSQL test | 81072b5 | Automatic | 201 thay vì 422 | FAIL | [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610) | DEF-AUT-005 (đề xuất) | Fixture độc lập; kết quả từ log tổng hợp |


## REC — Bộ ca kiểm thử backend (lựa chọn Core + Risk-based)

Fixture chung: PostgreSQL test cô lập; người dùng A/B, nguồn A1 ACTIVE số dư 1.000.000, A2 ACTIVE 500.000, danh mục thu/chi đúng chủ; đóng băng 2026-11-15 12:00 theo timezone nghiệp vụ. Payload tạo mặc định name=Tiền thuê nhà, transaction_type=EXPENSE, amount=100000, frequency=MONTHLY, start_date=2026-11-20, end_date=null, account_id=A1, category_id=danh mục chi A. Mỗi dòng là dataset độc lập; thay đúng trường được nêu. Với từ chối, đối chiếu DB trước/sau, không tạo giao dịch hoặc thay số dư. Tất cả NOT RUN. Các ca phân trang biến thể âm, thập phân, chuỗi được hoãn NC-05; không tính bao phủ. Bảng này là phần Core truy vết trực tiếp; các ca nghi vấn bổ sung bên dưới.

| TC | Điều kiện | Yêu cầu | Dữ liệu và expected | Bước | Kỹ thuật | Ưu tiên / loại | Status | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|
| TC-IT-REC-001 | COND-REC-001 | FR-REC-01, DC-REC-01 | name='A'; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-002 | COND-REC-002 | FR-REC-01, DC-REC-01 | name='A' lặp 100 lần; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-003 | COND-REC-003 | FR-REC-01, DC-REC-01 | bỏ name; HTTP 422, errors.name; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-004 | COND-REC-004 | FR-REC-01, DC-REC-01 | name=''; HTTP 422, errors.name; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-005 | COND-REC-005 | FR-REC-01, DC-REC-01 | name='A' lặp 101 lần; HTTP 422, errors.name; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-011 | COND-REC-006 | FR-REC-01, BR-REC-03, DC-REC-02 | transaction_type=INCOME; category_id=danh mục thu A; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-012 | COND-REC-007 | FR-REC-01, BR-REC-03, DC-REC-02 | transaction_type=EXPENSE; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-013 | COND-REC-008 | FR-REC-01, BR-REC-03, DC-REC-02 | transaction_type=TRANSFER; HTTP 422, errors.transaction_type; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-014 | COND-REC-009 | FR-REC-01, BR-REC-03, DC-REC-02 | bỏ transaction_type; HTTP 422, errors.transaction_type; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-020 | COND-REC-010 | FR-REC-01, DC-REC-03 | amount='0.01'; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | BVA | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-021 | COND-REC-011 | FR-REC-01, DC-REC-03 | amount='9999999999999.99'; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | BVA | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-022 | COND-REC-012 | FR-REC-01, DC-REC-03 | amount=0; HTTP 422, errors.amount; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | BVA | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-023 | COND-REC-013 | FR-REC-01, DC-REC-03 | amount=-1; HTTP 422, errors.amount; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-024 | COND-REC-014 | FR-REC-01, DC-REC-03 | amount='0.001'; HTTP 422, errors.amount; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | BVA | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-025 | COND-REC-015 | FR-REC-01, DC-REC-03 | amount='10000000000000'; HTTP 422, errors.amount; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | BVA | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-026 | COND-REC-016 | FR-REC-01, DC-REC-03 | bỏ amount; HTTP 422, errors.amount; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-037 | COND-REC-017 | FR-REC-01, BR-REC-04, DC-REC-04 | account_id=A1; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-038 | COND-REC-018 | FR-REC-01, BR-REC-04, DC-REC-04 | account_id=0; HTTP 422, errors.account_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-039 | COND-REC-019 | FR-REC-01, BR-REC-04, DC-REC-04 | account_id=nguồn ACTIVE của B; HTTP 422, errors.account_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P1 / FUN,SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-040 | COND-REC-020 | FR-REC-01, BR-REC-04, DC-REC-04 | account_id=nguồn inactive của A; HTTP 422, errors.account_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-041 | COND-REC-021 | FR-REC-01, BR-REC-04, DC-REC-04 | bỏ account_id; HTTP 422, errors.account_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-049 | COND-REC-022 | FR-REC-01, BR-REC-04, DC-REC-05 | category_id=danh mục chi A; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P2 / FUN,SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-050 | COND-REC-023 | FR-REC-01, BR-REC-04, DC-REC-05 | category_id=0; HTTP 422, errors.category_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-051 | COND-REC-024 | FR-REC-01, BR-REC-04, DC-REC-05 | category_id=danh mục chi B; HTTP 422, errors.category_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P1 / FUN,SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-052 | COND-REC-025 | FR-REC-01, BR-REC-04, DC-REC-05 | category_id=danh mục thu A; HTTP 422, errors.category_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-053 | COND-REC-026 | FR-REC-01, BR-REC-04, DC-REC-05 | category_id=danh mục chi unavailable A; HTTP 422, errors.category_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-054 | COND-REC-027 | FR-REC-01, BR-REC-04, DC-REC-05 | bỏ category_id; HTTP 422, errors.category_id; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-062 | COND-REC-028 | FR-REC-01, BR-REC-01, DC-REC-06 | frequency=DAILY; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-063 | COND-REC-029 | FR-REC-01, BR-REC-01, DC-REC-06 | frequency=WEEKLY; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-064 | COND-REC-030 | FR-REC-01, BR-REC-01, DC-REC-06 | frequency=MONTHLY; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-065 | COND-REC-031 | FR-REC-01, BR-REC-01, DC-REC-06 | frequency=YEARLY; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-066 | COND-REC-032 | FR-REC-01, BR-REC-01, DC-REC-06 | frequency=HOURLY; HTTP 422, errors.frequency; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-067 | COND-REC-033 | FR-REC-01, BR-REC-01, DC-REC-06 | bỏ frequency; HTTP 422, errors.frequency; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-072 | COND-REC-034 | FR-REC-01, DC-REC-07 | start_date=2026-11-20; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-073 | COND-REC-035 | FR-REC-01, DC-REC-07 | bỏ start_date; HTTP 422, errors.start_date; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-074 | COND-REC-036 | FR-REC-01, DC-REC-07 | start_date='abc'; HTTP 422, errors.start_date; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-082 | COND-REC-037 | FR-REC-01, BR-REC-02, DC-REC-08 | bỏ end_date; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-084 | COND-REC-038 | FR-REC-01, BR-REC-02, DC-REC-08 | end_date=2026-11-20; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-085 | COND-REC-039 | FR-REC-01, BR-REC-02, DC-REC-08 | end_date=2026-11-21; HTTP 201; đúng một lịch mới của A, trường nhập lưu đúng, không tạo transaction, số dư không đổi. Kỳ nếu được sinh phải PENDING, đúng lịch/ngày. | POST /api/v1/recurring-schedules | BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-086 | COND-REC-040 | FR-REC-01, BR-REC-02, DC-REC-08 | end_date=2026-11-19; HTTP 422, errors.end_date; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-087 | COND-REC-041 | FR-REC-01, BR-REC-02, DC-REC-08 | end_date='abc'; HTTP 422, errors.end_date; không thêm lịch, kỳ hoặc transaction; số dư và dữ liệu cũ không đổi. | POST /api/v1/recurring-schedules | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-098 | COND-REC-042 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Seed ACTIVE DAILY anchor/cursor 2026-01-01; through 05/01; đúng 5 kỳ PENDING ngày 01–05/01. | Gọi materialization service với through nêu rõ hoặc scheduler test | BVA / EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-099 | COND-REC-043 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Seed WEEKLY anchor/cursor 01/01/2026; through 31/01; đúng 01,08,15,22,29/01. | Gọi materialization service với through nêu rõ hoặc scheduler test | BVA / EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-100 | COND-REC-044 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Seed MONTHLY anchor/cursor 15/01/2026; through 31/03; đúng 15/01,15/02,15/03. | Gọi materialization service với through nêu rõ hoặc scheduler test | BVA / EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-101 | COND-REC-045 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Seed YEARLY anchor/cursor 15/01/2026; through 31/12/2028; đúng 15/01 các năm 2026,2027,2028. | Gọi materialization service với through nêu rõ hoặc scheduler test | BVA / EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-102 | COND-REC-046 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Seed DAILY anchor/cursor 05/01/2026; through 04/01; không sinh kỳ. | Gọi materialization service với through nêu rõ hoặc scheduler test | BVA / EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-103 | COND-REC-047 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Seed DAILY anchor/cursor 01/01/2026 end 03/01; through 05/01; đúng 3 kỳ 01–03/01. | Gọi materialization service với through nêu rõ hoặc scheduler test | BVA / EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-107 | COND-REC-048 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Seed expense 100000, A1 balance 1000000; materialize kỳ 15/11; một PENDING, transaction count không tăng, balance 1000000. | Gọi materialization service với through nêu rõ hoặc scheduler test | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-113 | COND-REC-049 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Scheduler DAILY cursor 15/11 through 16/11 chạy hai lần; HTTP 200 cả hai, lần hai created_count=0, đúng hai kỳ, không transaction. | Gọi materialization service với through nêu rõ hoặc scheduler test | Idempotence / concurrency | P1 / FUN,REL | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-121 | COND-REC-050 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | Hai scheduler process độc lập cùng DAILY cursor 15/11 through 16/11, barrier trước gọi; cả hai hoàn tất, đúng hai kỳ duy nhất, không transaction. | Gọi materialization service với through nêu rõ hoặc scheduler test | Idempotence / concurrency | P1 / FUN,REL | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-151 | COND-REC-051 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | PENDING expense 100000 ngày 15/11; confirm {}; 201, một COMPLETED transaction liên kết đúng kỳ, CONFIRMED, A1=900000. | POST /api/v1/recurring-occurrences/{id}/confirmation | Chuyển trạng thái / kịch bản nghiệp vụ | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-230 | COND-REC-052 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | Confirm fixture trên hai lần {}; 201 rồi 200, cùng transaction ID, đúng một COMPLETED, A1=900000. | POST /api/v1/recurring-occurrences/{id}/confirmation | Idempotence / concurrency | P1 / FUN,REL | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-239 | COND-REC-053 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | Hai process confirm cùng PENDING expense 100000, barrier; một 201 một 200, cùng transaction ID, A1=900000. | POST /api/v1/recurring-occurrences/{id}/confirmation | Idempotence / concurrency | P1 / FUN,REL | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-207 | COND-REC-054 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | Confirm expense với transaction_type=INCOME; 422 errors.transaction_type, PENDING, không transaction, A1=1000000. | POST /api/v1/recurring-occurrences/{id}/confirmation | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-208 | COND-REC-055 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | Confirm expense với category_id=danh mục chi khác của A; 422 errors.category_id, PENDING, không transaction. | POST /api/v1/recurring-occurrences/{id}/confirmation | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-194 | COND-REC-056 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | Confirm với transaction_date=abc; 422 errors.transaction_date, PENDING, không transaction. | POST /api/v1/recurring-occurrences/{id}/confirmation | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-201 | COND-REC-057 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | Confirm với note=123 (JSON number); 422 errors.note, PENDING, không transaction. | POST /api/v1/recurring-occurrences/{id}/confirmation | EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-266 | COND-REC-058 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | Skip PENDING expense 100000; 200 SKIPPED, không transaction, A1=1000000. | POST /api/v1/recurring-occurrences/{id}/skip | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-270 | COND-REC-059 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | Confirm expense 100000 rồi skip; 409, CONFIRMED và transaction giữ nguyên, A1=900000. | POST /api/v1/recurring-occurrences/{id}/skip | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-271 | COND-REC-060 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | Pause lịch để kỳ 16/11 SUPPRESSED rồi skip kỳ đó; 409, SUPPRESSED giữ nguyên, không transaction. | POST /api/v1/recurring-occurrences/{id}/skip | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-278 | COND-REC-061 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | Skip rồi reopen kỳ 15/11; 200 PENDING, không transaction, A1=1000000. | POST /api/v1/recurring-occurrences/{id}/reopen | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-282 | COND-REC-062 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | Confirm expense 100000 rồi reopen; 409, CONFIRMED, transaction giữ nguyên, A1=900000. | POST /api/v1/recurring-occurrences/{id}/reopen | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-320 | COND-REC-063 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | DAILY rev1 amount 100000; PATCH amount=200000 ngày 15/11; 200 rev2, kỳ 14–15/11 giữ 100000, kỳ 16/11 PENDING 200000. | PATCH /api/v1/recurring-schedules/{id} | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-344 | COND-REC-064 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | DAILY anchor 01/11; PATCH WEEKLY ngày 15/11; 200, kỳ <=15/11 giữ nguyên, kỳ 16/11 SUPPRESSED, kỳ 22/11 PENDING. | PATCH /api/v1/recurring-schedules/{id} | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-321 | COND-REC-065 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | Confirm kỳ 15/11 từ A1; PATCH account_id=A2; 200, transaction cũ vẫn A1, kỳ 16/11 snapshot A2, A1=900000 A2=500000. | PATCH /api/v1/recurring-schedules/{id} | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-392 | COND-REC-066 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | PATCH transaction_type=INCOME trên EXPENSE; 422 errors.transaction_type, revision và snapshot không đổi. | PATCH /api/v1/recurring-schedules/{id} | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-334 | COND-REC-067 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | Confirm kỳ 15/11 amount 100000; PATCH amount=200000; 200, kỳ confirmed và transaction vẫn 100000, balance 900000. | PATCH /api/v1/recurring-schedules/{id} | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-427 | COND-REC-068 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | ACTIVE DAILY pause 15/11; 200 PAUSED, kỳ <=15/11 giữ nguyên, PENDING >15/11 SUPPRESSED. | POST /api/v1/recurring-schedules/{id}/pause | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-448 | COND-REC-069 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | Pause DAILY 15/11; tiến thời gian 60 ngày, chạy scheduler; không thêm kỳ cho lịch PAUSED. | POST /api/v1/recurring-schedules/{id}/pause | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-453 | COND-REC-070 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | Pause DAILY 15/11, resume 20/11; 200 ACTIVE, kỳ 20/11 PENDING, 16–19/11 không khôi phục. | POST /api/v1/recurring-schedules/{id}/resume | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-440 | COND-REC-071 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | Seed COMPLETED, gọi pause; 409, lịch và kỳ không đổi. | POST /api/v1/recurring-schedules/{id}/pause | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-466 | COND-REC-072 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | Seed COMPLETED, gọi resume; 409, lịch và kỳ không đổi. | POST /api/v1/recurring-schedules/{id}/resume | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-504 | COND-REC-073 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | Seed 2 lịch A, 1 lịch B; GET schedules token A; 200, đúng 2 ID A, total=2, không ID B. | GET API lịch/kỳ theo dữ liệu | Bảng quyết định phân quyền | P1 / FUN,SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-557 | COND-REC-074 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | GET schedules/{id A}; 200, đúng ID, name, amount, frequency và account_id đã seed. | GET API lịch/kỳ theo dữ liệu | Bảng quyết định phân quyền | P1 / FUN,SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-579 | COND-REC-075 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | Seed 2 kỳ PENDING lịch S1 A, 1 kỳ S2 A, 1 kỳ B; GET occurrences?schedule_id=S1; 200 đúng 2 ID S1. | GET API lịch/kỳ theo dữ liệu | Bảng quyết định phân quyền | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-560 | COND-REC-076 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | GET schedules/{id B} token A; 404, không dữ liệu B. | GET API lịch/kỳ theo dữ liệu | Bảng quyết định phân quyền | P1 / FUN,SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-646 | COND-REC-077 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | GET occurrences/{id B} token A; 404, không dữ liệu B. | GET API lịch/kỳ theo dữ liệu | Bảng quyết định phân quyền | P1 / FUN,SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-251 | COND-REC-078 | FR-REC-03, BR-REC-14 | Confirm expense 100000, hủy transaction; 204, transaction CANCELLED, kỳ PENDING, A1=1000000. | Hủy transaction liên kết qua API; confirm lại nếu yêu cầu | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-253 | COND-REC-079 | FR-REC-03, BR-REC-14 | Sau hủy, confirm lại {}; 201, ID mới, đúng một COMPLETED và một CANCELLED, A1=900000. | Hủy transaction liên kết qua API; confirm lại nếu yêu cầu | Chuyển trạng thái / kịch bản nghiệp vụ | P1 / FUN,REL | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-659 | COND-REC-080 | FR-REC-12, FR-REC-13, BR-REC-15 | A1=1000000, projected income 200000 ngày 20/11 và expense 100000 ngày 21/11; forecast 200, hai event đúng loại/amount, projected balance 1100000. | GET /api/v1/recurring-forecast | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-694 | COND-REC-081 | FR-REC-12, FR-REC-13, BR-REC-15 | A1=1000000, PENDING expense 100000 ngày 20/11; forecast 200, PROJECTED 100000, actual balance 1000000, projected balance 900000. | GET /api/v1/recurring-forecast | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-696 | COND-REC-082 | FR-REC-12, FR-REC-13, BR-REC-15 | Forecast trước/sau materialize expense 100000 ngày 20/11, rồi confirm tương lai; mỗi lần đúng một event của kỳ, PROJECTED rồi ACTUAL, projected balance 900000. | GET /api/v1/recurring-forecast | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-725 | COND-REC-083 | FR-REC-12, FR-REC-13, BR-REC-15 | Snapshot DB và balance A1=1000000, GET forecast hai lần với PENDING expense 100000; 200, không đổi transaction, occurrence, schedule, balance. | GET /api/v1/recurring-forecast | Chuyển trạng thái / kịch bản nghiệp vụ | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-672 | COND-REC-084 | FR-REC-12, FR-REC-13, BR-REC-15 | A1=100000, projected expense 100000.01; forecast 200, projected balance -0.01, warning deficit 0.01. | GET /api/v1/recurring-forecast | BVA / EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-671 | COND-REC-085 | FR-REC-12, FR-REC-13, BR-REC-15 | A1=100000, projected expense 100000; forecast 200, projected balance 0, không warning. | GET /api/v1/recurring-forecast | BVA / EP | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-537 | COND-REC-086 | FR-REC-09, DC-COM-04 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; Bỏ page; 200, current_page=1, per_page=15, 15 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-538 | COND-REC-087 | FR-REC-09, DC-COM-04 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; page=1; 200, current_page=1, per_page=15, 15 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-539 | COND-REC-088 | FR-REC-09, DC-COM-04 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; page=0; 422 errors.page; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-543 | COND-REC-092 | FR-REC-09, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; Bỏ per_page; 200, per_page=15, 15 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-544 | COND-REC-093 | FR-REC-09, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=1; 200, per_page=1, 1 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-545 | COND-REC-094 | FR-REC-09, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=50; 200, per_page=50, 50 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-546 | COND-REC-095 | FR-REC-09, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=100; 200, per_page=100, 100 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-547 | COND-REC-096 | FR-REC-09, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=0; 422 errors.per_page; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-549 | COND-REC-098 | FR-REC-09, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=101; 422 errors.per_page; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-552 | COND-REC-101 | FR-REC-09, DC-COM-04, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=50, gọi page=1 rồi page=2; 200 cả hai, mỗi trang 50 ID, giao hai tập rỗng, hợp đúng 100 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-553 | COND-REC-102 | FR-REC-09, DC-COM-04, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=50&page=4; 200, data=[], current_page=4, last_page=3, total=105; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-schedules?sort=schedule_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-621 | COND-REC-103 | FR-REC-11, DC-COM-04 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; Bỏ page; 200, current_page=1, per_page=15, 15 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-622 | COND-REC-104 | FR-REC-11, DC-COM-04 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; page=1; 200, current_page=1, per_page=15, 15 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-623 | COND-REC-105 | FR-REC-11, DC-COM-04 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; page=0; 422 errors.page; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-627 | COND-REC-109 | FR-REC-11, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; Bỏ per_page; 200, per_page=15, 15 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-628 | COND-REC-110 | FR-REC-11, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=1; 200, per_page=1, 1 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-629 | COND-REC-111 | FR-REC-11, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=50; 200, per_page=50, 50 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-630 | COND-REC-112 | FR-REC-11, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=100; 200, per_page=100, 100 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-631 | COND-REC-113 | FR-REC-11, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=0; 422 errors.per_page; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-633 | COND-REC-115 | FR-REC-11, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=101; 422 errors.per_page; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-636 | COND-REC-118 | FR-REC-11, DC-COM-04, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=50, gọi page=1 rồi page=2; 200 cả hai, mỗi trang 50 ID, giao hai tập rỗng, hợp đúng 100 ID đầu; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-637 | COND-REC-119 | FR-REC-11, DC-COM-04, DC-COM-05 | Seed 105 bản ghi A và 5 B, sắp xếp ID tăng; per_page=50&page=4; 200, data=[], current_page=4, last_page=3, total=105; mọi ID thuộc A, total=105 khi 200, DB không đổi. | GET /api/v1/recurring-occurrences?sort=occurrence_id&direction=asc với token A và query nêu trên | EP/BVA | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-095 | COND-REC-120 | FR-REC-01, DC-COM-02, NFR-SEC-06 | Payload tạo mặc định + user_id=B; 422 errors.user_id, không thêm lịch/kỳ/transaction, balance không đổi. | POST /api/v1/recurring-schedules | EP/BVA | P2 / SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-091 | COND-REC-121 | FR-REC-01, DC-COM-06, NFR-SEC-06 | Payload tạo mặc định + status=PAUSED; 422 errors.status, không thêm lịch/kỳ/transaction, balance không đổi. | POST /api/v1/recurring-schedules | EP/BVA | P2 / SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-094 | COND-REC-122 | FR-REC-01, DC-COM-03, NFR-SEC-06 | Payload tạo mặc định + schedule_id=999999; 422 errors.schedule_id, không thêm lịch/kỳ/transaction, balance không đổi. | POST /api/v1/recurring-schedules | EP/BVA | P2 / SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-092 | COND-REC-123 | FR-REC-01, DC-COM-07, NFR-SEC-06 | Payload tạo mặc định + next_occurrence=2026-11-25; 422 errors.next_occurrence, không thêm lịch/kỳ/transaction, balance không đổi. | POST /api/v1/recurring-schedules | EP/BVA | P2 / SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-093 | COND-REC-124 | FR-REC-01, DC-COM-07, NFR-SEC-06 | Payload tạo mặc định + revision=99; 422 errors.revision, không thêm lịch/kỳ/transaction, balance không đổi. | POST /api/v1/recurring-schedules | EP/BVA | P2 / SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-096 | COND-REC-125 | FR-REC-09, NFR-SEC-01, NFR-SEC-05 | Không Authorization header; 401, không trả dữ liệu lịch, DB không đổi. | GET /api/v1/recurring-schedules | Kịch bản nghiệp vụ / chuyển trạng thái | P1 / SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-097 | COND-REC-126 | FR-REC-09, NFR-SEC-01, NFR-SEC-05 | Authorization Bearer invalid-token; 401, không trả dữ liệu lịch, DB không đổi. | GET /api/v1/recurring-schedules | Kịch bản nghiệp vụ / chuyển trạng thái | P1 / SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-765 | COND-REC-127 | FR-REC-09, NFR-SEC-01, NFR-SEC-05 | Tạo token A rồi revoke token đó; 401, không trả dữ liệu lịch, DB không đổi. | GET /api/v1/recurring-schedules | Kịch bản nghiệp vụ / chuyển trạng thái | P1 / SEC | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-105 | COND-REC-128 | FR-REC-02, BR-REC-01 | Seed MONTHLY anchor/cursor 2026-01-31; through 31/05; đúng 31/01,28/02,31/03,30/04,31/05; không trùng. | Materialization service/scheduler test | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-106 | COND-REC-129 | FR-REC-02, BR-REC-01 | Seed YEARLY anchor/cursor 2024-02-29; through 31/12/2028; đúng 29/02/2024,28/02/2025,28/02/2026,28/02/2027,29/02/2028. | Materialization service/scheduler test | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-117 | COND-REC-130 | FR-REC-02, BR-REC-17 | Seed DAILY cursor 01/11, horizon 1; đóng băng 10/11, chạy scheduler; đúng 11 kỳ 01–11/11, retry created_count=0, không transaction. | Materialization service/scheduler test | Kịch bản nghiệp vụ / chuyển trạng thái | P1 / FUN,REL | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-428 | COND-REC-131 | FR-REC-07, BR-REC-12 | DAILY, kỳ 14 và 15/11 PENDING; pause 15/11; cả hai giữ trạng thái và snapshot. | POST schedule pause | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-430 | COND-REC-132 | FR-REC-07, BR-REC-12 | DAILY, kỳ 16–20/11 PENDING; pause 15/11; tất cả SUPPRESSED, reason PAUSE. | POST schedule pause | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-454 | COND-REC-133 | FR-REC-08, BR-REC-13 | Pause 15/11, resume 20/11; kỳ 16–19/11 vẫn SUPPRESSED, 20/11 PENDING đúng một lần. | POST schedule resume | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-331 | COND-REC-134 | FR-REC-06, BR-REC-11 | DAILY rev1 amount 100000; PATCH amount=200000 ngày 15/11; kỳ 14 và 15/11 giữ 100000 rev1; kỳ 16/11 200000 rev2. | PATCH schedule | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-233 | COND-REC-135 | FR-REC-03, BR-REC-08 | Confirm expense 100000 rồi retry amount=120000; 409, một transaction COMPLETED 100000, balance 900000. | POST occurrence confirmation | Kịch bản nghiệp vụ / chuyển trạng thái | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-221 | COND-REC-136 | FR-REC-03, BR-REC-07, BR-TXN-25 | A1 balance 1000000, PENDING expense 1000000.01; confirm {}; 409, PENDING, không transaction, balance 1000000. | POST occurrence confirmation | Kịch bản nghiệp vụ / chuyển trạng thái | P1 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-699 | COND-REC-137 | FR-REC-12, BR-REC-15 | A1=1000000, SKIPPED expense 100000 ngày 20/11; forecast 200, không event của kỳ, projected balance 1000000. | GET /api/v1/recurring-forecast; đối chiếu DB | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-731 | COND-REC-138 | FR-REC-13, BR-REC-15 | A1=1000000, projected expense 1200000 ngày 20/11; forecast cảnh báo 200000; tạo chi thực tế 200000 hôm nay; 201, balance 800000. | GET /api/v1/recurring-forecast; đối chiếu DB | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-680 | COND-REC-139 | FR-REC-12, BR-REC-18 | A1=100000; ngày 20/11 ACTUAL expense 80000, PROJECTED income 200000, PROJECTED expense 250000; forecast thứ tự đúng như trên, balance trung gian 20000,220000,-30000, warning 30000. | GET /api/v1/recurring-forecast; đối chiếu DB | Kịch bản nghiệp vụ / chuyển trạng thái | P2 / FUN | NOT RUN | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |


### REC — Unit Test: RecurrenceCalculator

Không DB, không HTTP, dùng ngày Carbon cố định; gọi nextOnOrAfter với frequency, anchor, from theo từng dòng. Kỹ thuật EP/BVA (biên ngày đến hạn, cuối tháng, năm nhuận); FUN, P2, NOT RUN. Tái sử dụng dữ liệu từ test_monthly_and_yearly_recurrence_clamp_without_drift, tách assertion độc lập.

| TC | Frequency | Anchor | From | Expected | Điều kiện | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|
| TC-UT-REC-001 | DAILY | 2026-01-01 | 2026-01-05 | 2026-01-05 | COND-REC-042 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-002 | WEEKLY | 2026-01-01 | 2026-01-08 | 2026-01-08 | COND-REC-043 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-003 | WEEKLY | 2026-01-01 | 2026-01-07 | 2026-01-08 | COND-REC-043 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-005 | MONTHLY | 2026-01-15 | 2026-02-15 | 2026-02-15 | COND-REC-044 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-007 | MONTHLY | 2026-01-15 | 2026-02-16 | 2026-03-15 | COND-REC-044 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-008 | YEARLY | 2026-06-15 | 2027-06-15 | 2027-06-15 | COND-REC-045 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-010 | DAILY | 2026-01-01 | 2025-12-31 | 2026-01-01 | COND-REC-046 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-012 | MONTHLY | 2026-01-31 | 2026-02-01 | 2026-02-28 | COND-REC-128 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-013 | MONTHLY | 2026-01-31 | 2026-03-01 | 2026-03-31 | COND-REC-128 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-014 | MONTHLY | 2026-01-31 | 2026-04-01 | 2026-04-30 | COND-REC-128 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-015 | MONTHLY | 2028-01-31 | 2028-02-01 | 2028-02-29 | COND-REC-128 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-016 | YEARLY | 2024-02-29 | 2025-01-01 | 2025-02-28 | COND-REC-129 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-017 | YEARLY | 2024-02-29 | 2028-01-01 | 2028-02-29 | COND-REC-129 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

| TC | Bước và dữ liệu | Expected | Điều kiện | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|
| TC-UT-REC-020 | nextAfter MONTHLY anchor 2026-01-31, date 2026-02-28 | 2026-03-31 | COND-REC-128 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-024 | datesBetween DAILY anchor/from 2026-01-01, through 2026-01-05, end 2026-01-03 | đúng 01,02,03/01/2026 | COND-REC-047 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-027 | datesBetween MONTHLY anchor/from 2026-01-31, through 2026-05-31 | 31/01,28/02,31/03,30/04,31/05 | COND-REC-128 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-029 | nextOnOrAfter HOURLY anchor 2026-01-01, from 2025-12-31 | Characterization: ghi nhận trả anchor hay exception; chưa có contract nội bộ | — | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-REC-030 | nextOnOrAfter HOURLY anchor 2026-01-01, from 2026-01-02 | Characterization: ghi nhận InvalidArgumentException hay kết quả khác | — | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |

### REC — Nghi vấn Pause/Edit/Resume

Fixture: DAILY anchor 2026-11-01, amount 100000, A1, danh mục chi C1, name Lịch A, horizon 30 ngày. Pause 15/11, PATCH 16/11, resume 20/11. Đối chiếu toàn bộ kỳ từ 20/11 trở đi; kỳ trước hoặc bằng 15/11 giữ nguyên. Nguồn RecurringScheduleService::update/resume; BR-REC-11,12,13. IT, FUN/REL, P1, NEW, NOT RUN. Kỹ thuật chuyển trạng thái kết hợp bảng quyết định.

| TC | PATCH | Expected | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|
| TC-IT-REC-415 | amount=200000 | Kỳ tương lai hợp lệ dùng 200000, không dùng snapshot cũ | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-416 | account_id=A2 | Kỳ tương lai hợp lệ dùng A2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-417 | category_id=C2 (chi hợp lệ của A) | Kỳ tương lai hợp lệ dùng C2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-418 | name=Lịch B | Kỳ tương lai hợp lệ dùng Lịch B | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-419 | frequency=WEEKLY | Chỉ ngày đúng chu kỳ anchor 01/11: 22/11,29/11,06/12... trong horizon | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-420 | end_date=2026-11-25 | Không có PENDING sau 25/11 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |


### REC — Ca nghi vấn bổ sung (IT, NOT RUN)

Dùng fixture chung REC; mỗi dòng độc lập, DB PostgreSQL test. Characterization (C) ghi nhận response và DB, không kết luận lỗi nếu chưa có quy tắc. Các ca còn lại kiểm chứng expected theo BR tương ứng. NEW trừ khi có ánh xạ tái sử dụng. Kỹ thuật: bảng quyết định/chuyển trạng thái; concurrency dùng hai kết nối độc lập và barrier, fault injection chỉ trong test.

| TC | Dữ liệu và bước | Expected / oracle | Căn cứ | Priority | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|
| TC-IT-REC-146 | Tạo lịch DAILY bắt đầu/kết thúc 20/11, horizon 30 | C: ghi nhận COMPLETED khi kỳ vẫn PENDING | RecurringScheduleService::create | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-147 | Fixture 146, pause trước 20/11 | C: ghi nhận 409 hay cho pause; không mất kỳ | BR-REC-13 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-148 | Fixture 146, confirm kỳ 20/11 | C: ghi nhận khả năng confirm và số giao dịch | BR-REC-07 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-149 | Tạo DAILY anchor 01/11 tại 15/11 | C: ghi nhận có sinh kỳ 01–14/11 hay không | RecurringScheduleService::create | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-150 | Tạo DAILY anchor 01/11 end 10/11 tại 15/11 | C: ghi nhận trạng thái và tập kỳ | RecurringScheduleService::create | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-260 | Confirm PENDING với category_id=null | C: ghi nhận 422 hay bỏ qua; không đổi danh mục snapshot | DC-REC-11 | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-261 | Confirm với transaction_type=null | C: ghi nhận 422 hay bỏ qua; không đổi loại snapshot | DC-REC-11 | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-262 | Confirm với category_id chuỗi rỗng | C: ghi nhận 422 hay bỏ qua; không đổi danh mục | DC-REC-11 | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-263 | Confirm với transaction_type chuỗi rỗng | C: ghi nhận 422 hay bỏ qua; không đổi loại | DC-REC-11 | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-264 | Confirm 100000, sửa giao dịch thành 150000, retry 100000 | C: ghi nhận 200/409; chỉ một giao dịch hiệu lực | BR-REC-08 | P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-265 | Confirm 100000, sửa giao dịch thành 150000, retry 150000 | C: ghi nhận 200/409; chỉ một giao dịch hiệu lực | BR-REC-08 | P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-421 | PATCH name trên lịch COMPLETED | C: ghi nhận trạng thái và tập kỳ trước/sau | RecurringScheduleService::update | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-422 | PATCH end_date=null trên lịch COMPLETED | C: ghi nhận tái kích hoạt và tập kỳ | RecurringScheduleService::update | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-423 | PATCH end_date=2026-12-31 trên lịch COMPLETED | C: ghi nhận tái kích hoạt và tập kỳ | RecurringScheduleService::update | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-424 | PATCH {} trên lịch ACTIVE revision=1 | C: ghi nhận revision và snapshot trước/sau | RecurringScheduleService::update | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-425 | PATCH amount bằng 100000 hiện tại | C: ghi nhận revision và snapshot trước/sau | RecurringScheduleService::update | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-426 | PATCH unknown_field=1 | C: ghi nhận response, revision, snapshot | RecurringScheduleService::update | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-492 | Skip kỳ 21/11, pause 15/11, reopen kỳ 21/11 | PENDING; lịch PAUSED không đổi, không tạo giao dịch | BR-REC-10 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-493 | Sau 492 chạy scheduler | Không sinh kỳ mới của lịch PAUSED | BR-REC-12 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-494 | Sau 492 confirm kỳ 21/11 | C: ghi nhận response, số dư và transaction | BR-REC-07 | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-495 | Sau 492 PATCH amount=200000 | C: ghi nhận trạng thái kỳ và snapshot | RecurringScheduleService::update | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-496 | Lịch PAUSED end 25/11, resume 24/11 | Chỉ sinh kỳ hợp lệ 24–25/11, không bù khoảng pause | BR-REC-13 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-497 | Lịch PAUSED end 25/11, resume 25/11 | Chỉ sinh kỳ 25/11 | BR-REC-13 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-498 | Lịch PAUSED end 25/11, resume 26/11 | Không sinh kỳ sau end | BR-REC-02,13 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-499 | Lịch PAUSED end 25/11, resume 25/12 | Không sinh bù trong pause hoặc sau end | BR-REC-02,13 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-500 | Sau 498 đọc trạng thái lịch | C: ghi nhận COMPLETED hay trạng thái khác | RecurringScheduleService::resume | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-501 | ACTIVE cursor 15/11 end 15/11, pause 15/11 | C: ghi nhận trạng thái cuối; giữ kỳ 15/11 | RecurringScheduleService::pause | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-502 | ACTIVE cursor 14/11 end 14/11, pause 15/11 | C: ghi nhận trạng thái cuối; giữ kỳ 14/11 | RecurringScheduleService::pause | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-503 | Sau 502 resume 20/11 | C: ghi nhận response; không sinh kỳ sau end | RecurringScheduleService::resume | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-593 | GET occurrences?date_to=2026-11-15 không date_from | C: ghi nhận 200 lọc đến 15/11 hay 422 | IndexRecurringOccurrenceRequest | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-655 | Scheduler trễ, GET occurrences trước materialize | C: ghi nhận kỳ thiếu; GET không thay đổi DB | RecurringOccurrenceController::index | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-656 | Sau 655 gọi materialization rồi GET | Kỳ đến hạn còn thiếu xuất hiện đúng một lần | BR-REC-17 | P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-657 | GET occurrences hai lần | Không thay đổi DB, tập kết quả ổn định | RecurringOccurrenceController::index | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-751 | Hai giao dịch ACTUAL cùng ngày, ID ngược thứ tự giờ | C: ghi nhận thứ tự và số dư trung gian | RecurringForecastService | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-752 | Đảo ID fixture 751 | C: so sánh thứ tự, tổng cuối ngày không đổi | RecurringForecastService | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-753 | PENDING expense quá hạn 100000 ngày 14/11 | C: ghi nhận có tính vào dự báo hay không | RecurringForecastService | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-754 | PENDING income quá hạn 100000 ngày 14/11 | C: ghi nhận có tính vào dự báo hay không | RecurringForecastService | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-755 | PENDING trên nguồn inactive | C: ghi nhận event và warning | RecurringForecastService | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-756 | Lọc forecast theo nguồn inactive của A | C: ghi nhận response và event | RecurringForecastService | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-757 | ACTIVE schedule trên nguồn inactive, kỳ chưa materialize | C: ghi nhận virtual event | RecurringForecastService | P2 | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-758 | Hai chi cùng ngày 600000 và 500000, balance 1000000, trước materialize | C: ghi nhận event nào mang warning; tổng -100000 | RecurringForecastService | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-759 | Materialize fixture 758 rồi forecast | C: so sánh warning attribution; tổng -100000 | RecurringForecastService | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-760 | Đảo thứ tự tạo lịch fixture 758 | C: so sánh warning attribution; tổng -100000 | RecurringForecastService | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-761 | Forecast đọc balance 1000000, barrier, confirm expense 100000, tiếp tục forecast | Kiểm chứng snapshot: tổng dự báo 900000 nếu kỳ trong horizon; ghi nhận lệch nếu có | BR-REC-15; RecurringForecastService | P1 | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-762 | Như 761 nhưng income 100000 | Kiểm chứng snapshot: tổng 1100000; ghi nhận lệch nếu có | BR-REC-15; RecurringForecastService | P1 | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-763 | Forecast đọc ACTUAL, barrier, confirm kỳ tương lai expense 100000, đọc projected | Kiểm chứng kỳ được tính đúng một lần, tổng 900000 | BR-REC-15 | P1 | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-764 | Forecast đọc balance sau confirm expense 100000, barrier, cancel, đọc projected | Kiểm chứng tổng 900000 nếu kỳ vẫn trong horizon; không tính hai lần | BR-REC-15 | P1 | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |


### REC — Tái sử dụng test hiện có

Nguồn: backend/tests/Feature/RecurringScheduleApiTest.php, testing/backend. Các mã dưới đây là mục tiêu ánh xạ, không phải bằng chứng thực thi; mã chưa có bảng chi tiết vẫn cần thiết kế. REUSE chỉ tái sử dụng assertion tương ứng, không mặc định bao phủ toàn TC.

| Method | Mục tiêu TC-IT-REC (UT ghi riêng) | Hướng |
|---|---|---|
| test_create_list_show_update_and_ownership | 012,037,049,064,320,504,557,560 | EXTEND |
| test_schedule_validation_rejects_invalid_types_references_and_protected_fields | 013,022,039,066,091–095 | EXTEND |
| test_monthly_and_yearly_recurrence_clamp_without_drift | UT-012–017,UT-027 | REUSE assertion |
| test_pause_suppresses_future_pending_and_resume_does_not_backfill_pause_gap | 427–430,453–455 | EXTEND |
| test_materialization_catches_overdue_backlog_outside_forecast_window | 117 | EXTEND |
| test_edit_preserves_due_history_and_reconciles_only_future_pending | 320,331–333,344,349–351 | EXTEND |
| test_confirmation_is_atomic_idempotent_and_rejects_different_retry | 151,207–208,230,233 | EXTEND |
| test_confirmation_overrides_and_insufficient_balance_roll_back | 157,221 | EXTEND |
| test_skip_reopen_and_cross_user_protection | 266,274,278 | EXTEND |
| test_cancel_preserves_history_and_allows_reconfirmation | 251,253 | EXTEND |
| test_cancelling_confirmed_income_rolls_back_occurrence_when_later_expense_needs_it | 255 | EXTEND |
| test_confirmation_rejects_inactive_or_foreign_references | 188–190,192 | EXTEND |
| test_end_date_limits_occurrences_and_database_enforces_one_active_transaction | 103,253 | EXTEND |
| test_forecast_is_read_only_deduplicated_and_does_not_block_real_expense | 696,731 | EXTEND |
| test_forecast_computes_virtual_occurrences_and_orders_same_day_income_before_expenses | 680,695 | EXTEND |
| test_forecast_excludes_skipped_and_deduplicates_confirmed_occurrence | 698–699 | REUSE assertion |
| test_routes_require_authentication_and_reject_unsupported_methods | 096–097 | EXTEND |
| test_materialization_command_is_executable_and_idempotent | 114 | REUSE assertion |
| test_internal_scheduler_endpoint_fails_closed_and_rejects_invalid_secret | 133,138–139 | EXTEND |
| test_internal_scheduler_materializes_delayed_backlog_idempotently_without_financial_side_effects | 107,113,117 | EXTEND |

### REC — Risk-based: đồng thời, rollback và phân quyền

Fixture chung REC, mỗi dòng độc lập; IT, P1, FUN/REL/SEC, NOT RUN. Dùng PostgreSQL thật, hai process/kết nối độc lập và barrier cho concurrency; fault injection chỉ trong test. So sánh DB và số dư trước/sau.

| TC | Dữ liệu và bước | Expected | Căn cứ | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|
| TC-IT-REC-122 | Hai process scheduler và API materialization cùng lịch DAILY cursor 15/11, through 16/11 | Đúng một kỳ mỗi ngày 15,16/11; không giao dịch thực tế | BR-REC-05,06 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-123 | Hai user có lịch DAILY cursor 15/11; gây lỗi khi xử lý B, chạy lại sau bỏ lỗi | A không trùng; B được bù đủ; không giao dịch thực tế | BR-REC-05,17 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-228 | Confirm expense 100000; inject lỗi sau insert transaction trước cập nhật occurrence | Rollback transaction; PENDING; balance 1000000 | BR-REC-07 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-240 | Hai confirm cùng kỳ, amount 100000 và 200000 | Một 201, một 409; một transaction hiệu lực, balance tương ứng 900000 hoặc 800000 | BR-REC-08 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-255 | Confirm income 100000 trên nguồn 0; chi 100000 sau đó; cancel income | 409, income vẫn hiệu lực, occurrence CONFIRMED, balance 0 | BR-REC-14 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-302 | Skip và confirm expense 100000 cùng kỳ PENDING | Skip thắng: SKIPPED, 0 transaction; confirm thắng: CONFIRMED, 1 transaction; thao tác còn lại 409 | BR-REC-07,09 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-407 | PATCH amount 200000, inject lỗi sau sửa snapshot đầu tiên | Rollback revision, amount, mọi snapshot | BR-REC-11 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-482 | Pause đồng thời scheduler, DAILY horizon 30 | PAUSED, không còn PENDING sau hôm nay, không trùng kỳ | BR-REC-05,12 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-489 | Resume lịch PAUSED, inject lỗi sau đóng pause record | Rollback: PAUSED, pause record vẫn mở, snapshot không đổi | BR-REC-13 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-188 | Confirm override account_id thuộc B | Từ chối, không transaction, PENDING, số dư A/B không đổi | BR-REC-04 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-189 | Confirm override account_id inactive A | Từ chối, không transaction, PENDING | BR-REC-04 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-190 | Confirm không override khi snapshot account inactive | Từ chối, không transaction, PENDING | BR-REC-04 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-192 | Confirm khi snapshot category unavailable | Từ chối, không transaction, PENDING | BR-REC-04 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-274 | B gọi skip kỳ của A | 404, kỳ và số dư không đổi | Phân quyền | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-315 | Reopen SKIPPED trên lịch PAUSED | 200 PENDING, lịch PAUSED không đổi | BR-REC-10 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-316 | Reopen SKIPPED trên lịch COMPLETED | 200 PENDING, lịch COMPLETED không đổi | BR-REC-10 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-317 | Skip PENDING trên lịch PAUSED | 200 SKIPPED, lịch PAUSED không đổi | BR-REC-09 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-318 | Skip PENDING trên lịch COMPLETED | 200 SKIPPED, lịch COMPLETED không đổi | BR-REC-09 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |


### REC — Bổ sung validation và hoàn tất mục tiêu tái sử dụng

IT, NOT RUN; fixture chung REC. Mỗi dòng độc lập. Với phân trang: GET /api/v1/recurring-schedules hoặc /api/v1/recurring-occurrences, token A hợp lệ, 105 bản ghi thuộc A và 5 thuộc B; expected HTTP 422, lỗi đúng trường, DB không đổi. EP/BVA, FUN, P2.

| TC | Endpoint | Query | Điều kiện |
|---|---|---|---|
| TC-IT-REC-540 | recurring-schedules | page=-1 | COND-REC-089 |
| TC-IT-REC-541 | recurring-schedules | page=1.5 | COND-REC-090 |
| TC-IT-REC-542 | recurring-schedules | page=abc | COND-REC-091 |
| TC-IT-REC-548 | recurring-schedules | per_page=-1 | COND-REC-097 |
| TC-IT-REC-550 | recurring-schedules | per_page=1.5 | COND-REC-099 |
| TC-IT-REC-551 | recurring-schedules | per_page=abc | COND-REC-100 |
| TC-IT-REC-624 | recurring-occurrences | page=-1 | COND-REC-106 |
| TC-IT-REC-625 | recurring-occurrences | page=1.5 | COND-REC-107 |
| TC-IT-REC-626 | recurring-occurrences | page=abc | COND-REC-108 |
| TC-IT-REC-632 | recurring-occurrences | per_page=-1 | COND-REC-114 |
| TC-IT-REC-634 | recurring-occurrences | per_page=1.5 | COND-REC-116 |
| TC-IT-REC-635 | recurring-occurrences | per_page=abc | COND-REC-117 |

| TC | Dữ liệu và bước | Expected | Kỹ thuật / ưu tiên | Căn cứ | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|
| TC-IT-REC-429 | DAILY, kỳ 15/11 PENDING; pause 15/11 | Kỳ 15/11 giữ PENDING và snapshot; lịch PAUSED | Chuyển trạng thái/P2 | BR-REC-12 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-455 | DAILY, pause 15/11, resume 20/11 | Kỳ 20/11 PENDING đúng một bản ghi; 16–19/11 không được khôi phục | Chuyển trạng thái/P2 | BR-REC-13 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-332 | DAILY amount 100000 rev1; PATCH amount 200000 ngày 15/11 | Kỳ 15/11 giữ 100000 rev1 | BVA/P2 | BR-REC-11 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-333 | Fixture 332, đọc kỳ 16/11 | PENDING amount 200000 rev2 | BVA/P2 | BR-REC-11 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-349 | DAILY anchor 01/11; PATCH WEEKLY ngày 15/11 | Kỳ 16/11 SUPPRESSED, lịch sử giữ nguyên | Chuyển trạng thái/P2 | BR-REC-11 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-350 | Fixture 349, kỳ 22/11 đã PENDING | Giữ ID kỳ 22/11, cập nhật revision và snapshot mới | Chuyển trạng thái/P2 | BR-REC-11 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-351 | WEEKLY anchor 01/11; PATCH DAILY ngày 15/11 | Tạo đúng một kỳ 16/11 PENDING | Chuyển trạng thái/P2 | BR-REC-11 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-157 | Confirm expense snapshot 100000; override A2, amount 150000, date 14/11, note Đã trả | 201, một transaction đúng override, A2 còn 350000, A1 không đổi, CONFIRMED | Bảng quyết định/P1 | BR-REC-07 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-695 | A1 1000000, lịch expense 100000 ngày 20/11 chưa materialize, GET forecast | Một PROJECTED event 100000; projected balance 900000, DB không đổi | EP/P2 | BR-REC-15 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-698 | Confirm expense tương lai 100000 ngày 20/11 rồi GET forecast | Một ACTUAL event, không PROJECTED trùng; projected balance 900000 | Bảng quyết định/P1 | BR-REC-15 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-114 | DAILY cursor 15/11 horizon 1; chạy command materialize hai lần | Exit 0 cả hai; đúng một kỳ mỗi ngày 15,16/11; lần hai không tăng count | Idempotence/P1 | BR-REC-05 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-133 | Scheduler secret config null; POST internal scheduler endpoint | 503, không tạo kỳ hoặc giao dịch | EP/P1 | COND-SEC-021 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-138 | Secret config 32 ký tự hợp lệ; POST không header secret | 401, DB không đổi | EP/P1 | COND-SEC-022 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-REC-139 | Secret config 32 ký tự hợp lệ; POST header sai một ký tự | 401, DB không đổi | EP/P1 | COND-SEC-022 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |


## ACC — Kết quả thực thi backend và kết thúc đợt kiểm thử 23/12/2026

Build df8318a010cdd6195dccb1b1183ca9ec302f836e, testing/backend-acc; run 51271139690; PostgreSQL finmate_auth_test độc lập. 169 TC chính thức (12 UT, 157 IT); log toàn suite 400 tests, 2600 assertions, 4 failures (1 ACC, 3 AUT). Thống kê ACC sơ bộ: 168 không có failure, 1 FAIL; chưa xác minh từng dòng JUnit nên không gán PASS hàng loạt hoặc khẳng định không có warning/skipped.

| TC | Actual | Kết quả | Defect |
|---|---|---|---|
| TC-IT-ACC-030 | HTTP [201,409], assertion số nguồn tiền duy nhất không thất bại | PASS theo log | — |
| TC-IT-ACC-155 | HTTP 200, reserved 800.00, available -300.00, shortfall 300.00 | PASS characterization | — |
| TC-IT-ACC-157 | HTTP 500, SQLSTATE 22003; tổng không biểu diễn được | FAIL assertion; characterization ghi nhận giới hạn | DEF-ACC-001 |

[Run](https://github.com/mpiceus/finmate/actions/runs/51271139690), [log](https://github.com/mpiceus/finmate/actions/runs/51271139690/job/158375988384), [artifact](https://github.com/mpiceus/finmate/actions/runs/51271139690/artifacts/17637050492) hết hạn 22/01/2027. Kết thúc đợt backend ACC theo phạm vi đã thống nhất, giữ nguyên 169 TC; defect Open, chưa sửa/retest; đối chiếu JUnit chi tiết còn hạn chế, không đồng nghĩa hoàn tất System Test.

## BUD — Bộ bàn giao backend (15 UT, 108 IT)

Fixture: PostgreSQL cô lập, A/B có token, nguồn đủ số dư, danh mục riêng; clock 22/12/2026 12:00 Asia/Ho_Chi_Minh trừ khi nêu khác. Payload mặc định name=Ngân sách tháng 12, limit_amount=5000000, start_date=2026-12-01, end_date=2026-12-31. API prefix /api/v1. PATCH/GET/DELETE dùng budget A đã tạo, trừ khi nêu khác. Mỗi dòng độc lập; lỗi không đổi DB; tạo 201 đúng một bản ghi đúng chủ; update 200 đối chiếu DB. UT mock ActualTransactionReportService và BudgetGoalAllocationSnapshotService, limit 10000, threshold 80, allocation 0, còn 10 ngày; không DB. G1: clock 01/12, target 5000000, saved 2000000, deadline 20/12, budget 01–10/12. Ba cảnh báo: GOAL_ALLOCATION_EXCEEDS_BUDGET, EFFECTIVE_BUDGET_EXCEEDED, NEGATIVE_DAILY_SPENDING_CAPACITY. Concurrency dùng kết nối độc lập và fixture đã commit. Tất cả NOT RUN. Characterization không tính coverage.

| TC | Điều kiện | Yêu cầu | Dữ liệu | Bước | Expected | Kỹ thuật | Ưu tiên / loại | Status | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-UT-BUD-001 | COND-BUD-055 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06 | chi 0 | summarize() | còn 10000; usage 0; NORMAL | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-002 | COND-BUD-056, COND-BUD-059, COND-BUD-068, COND-BUD-073 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06, FR-BUD-09, BR-BUD-08 | chi 7999.99 | summarize() | còn 2000.01; usage 79.99; NORMAL | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-003 | COND-BUD-069 | FR-BUD-09, BR-BUD-08 | chi 8000 | summarize() | còn 2000; usage 80; WARNING | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-004 | COND-BUD-057, COND-BUD-071 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06, FR-BUD-09, BR-BUD-08 | chi 10000 | summarize() | còn 0; usage 100; EXCEEDED | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-005 | COND-BUD-058, COND-BUD-072 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06, FR-BUD-09, BR-BUD-08 | chi 12000 | summarize() | còn -2000; usage 120; EXCEEDED | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-006 | COND-BUD-069 | FR-BUD-09, BR-BUD-08 | chi 0, threshold 0 | summarize() | WARNING | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-007 | COND-BUD-086, COND-BUD-087 | FR-BUD-12, BR-BUD-10, BR-BUD-11 | allocation 3000, chi 2000 | summarize() | effective 7000; còn khả dụng 5000; daily 500 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-008 | COND-BUD-088, COND-BUD-105 | FR-BUD-12, BR-BUD-10, BR-BUD-11, FR-BUD-14, BR-BUD-13 | allocation 3000, chi 7000 | summarize() | còn khả dụng 0; daily 0; không cảnh báo mất cân đối | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-009 | COND-BUD-089, COND-BUD-104 | FR-BUD-12, BR-BUD-10, BR-BUD-11, FR-BUD-14, BR-BUD-13 | allocation 3000, chi 8000 | summarize() | còn khả dụng -1000; daily -100; EFFECTIVE_BUDGET_EXCEEDED và NEGATIVE_DAILY_SPENDING_CAPACITY | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-010 | COND-BUD-085 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | allocation 12000, chi 0 | summarize() | effective -2000; daily -200; đủ ba cảnh báo | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-011 | COND-BUD-095 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | 30/01–02/02/2026, hôm nay 30/01, limit 400 | summarize() | 4 ngày; daily 100 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-012 | COND-BUD-097 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | 28/02–01/03/2028, hôm nay 28/02, limit 300 | summarize() | 3 ngày; daily 100 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-013 | COND-BUD-098 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | còn khả dụng 100.01, 2 ngày | summarize() | daily 50.01 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-014 | COND-BUD-099 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | còn khả dụng -100.01, 2 ngày | summarize() | daily -50.01 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-BUD-015 | COND-BUD-155 | BR-BUD-12 | còn khả dụng 100, 3 ngày | summarize() | daily 33.33 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-001 | COND-BUD-013, COND-BUD-017, COND-BUD-039, COND-BUD-110 | FR-BUD-01, DC-BUD-03, BR-BUD-02, DC-BUD-04, FR-BUD-09, BR-BUD-15, DC-BUD-05, FR-BUD-07, FR-BUD-08, NFR-SEC-02 | payload mặc định | POST /budgets; GET detail | 201; ACTIVE; threshold 80; detail 200 đúng ID | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-002 | COND-BUD-016 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | end_date=start_date | POST /budgets | 201; lưu chính xác; ACTIVE | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-003 | COND-BUD-001 | FR-BUD-01, DC-BUD-01 | name 1 ký tự | POST /budgets | 201; lưu chính xác; ACTIVE | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-004 | COND-BUD-002 | FR-BUD-01, DC-BUD-01 | name 100 ký tự | POST /budgets | 201; lưu chính xác; ACTIVE | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-005 | COND-BUD-005 | FR-BUD-01, DC-BUD-01 | name 101 ký tự | POST /budgets | 422; errors.name; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-006 | COND-BUD-003 | FR-BUD-01, DC-BUD-01 | thiếu name | POST /budgets | 422; errors.name; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-007 | COND-BUD-004 | FR-BUD-01, DC-BUD-01 | name rỗng | POST /budgets | 422; errors.name; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-008 | COND-BUD-006 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | limit_amount=0.01 | POST /budgets | 201; lưu chính xác; ACTIVE | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-009 | COND-BUD-007 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | limit_amount=9999999999999.99 | POST /budgets | 201; lưu chính xác; ACTIVE | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-010 | COND-BUD-008 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | limit_amount=0 | POST /budgets | 422; errors.limit_amount; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-011 | COND-BUD-009 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | limit_amount=-1 | POST /budgets | 422; errors.limit_amount; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-012 | COND-BUD-010 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | limit_amount=0.001 | POST /budgets | 422; errors.limit_amount; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-013 | COND-BUD-011 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | limit_amount=10000000000000 | POST /budgets | 422; errors.limit_amount; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-014 | COND-BUD-012 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | thiếu limit_amount | POST /budgets | 422; errors.limit_amount; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-015 | COND-BUD-014 | FR-BUD-01, DC-BUD-03 | thiếu start_date | POST /budgets | 422; errors.start_date; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-016 | COND-BUD-015 | FR-BUD-01, DC-BUD-03 | start_date=abc | POST /budgets | 422; errors.start_date; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-017 | COND-BUD-018 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | thiếu end_date | POST /budgets | 422; errors.end_date; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-018 | COND-BUD-019 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | end_date=2026-11-30 | POST /budgets | 422; errors.end_date; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-019 | COND-BUD-020 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | end_date=abc | POST /budgets | 422; errors.end_date; DB không đổi | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-020 | COND-BUD-032 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | alert_threshold=0 | POST /budgets | 201; lưu chính xác; ACTIVE | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-021 | COND-BUD-034 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | alert_threshold=100 | POST /budgets | 201; lưu chính xác; ACTIVE | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-022 | COND-BUD-035 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | alert_threshold=80.01 | POST /budgets | 201; lưu chính xác; ACTIVE | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-023 | COND-BUD-036 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | alert_threshold=-0.01 | POST /budgets | 422; errors.alert_threshold; DB không đổi | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-024 | COND-BUD-037 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | alert_threshold=100.01 | POST /budgets | 422; errors.alert_threshold; DB không đổi | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-025 | COND-BUD-038 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | alert_threshold=80.001 | POST /budgets | 422; errors.alert_threshold; DB không đổi | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-026 | COND-BUD-040 | FR-BUD-01, FR-BUD-09, BR-BUD-15, DC-BUD-05 | alert_threshold=null | POST /budgets | 422; errors.alert_threshold; DB không đổi | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-027 | COND-BUD-021 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | kỳ cũ A 10–20/12 ACTIVE trừ khi nêu khác; 10–20/12 | POST /budgets | 409 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-028 | COND-BUD-022 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | kỳ cũ A 10–20/12 ACTIVE trừ khi nêu khác; 12–18/12 | POST /budgets | 409 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-029 | COND-BUD-024 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | kỳ cũ A 10–20/12 ACTIVE trừ khi nêu khác; 05–15/12 | POST /budgets | 409 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-030 | COND-BUD-026 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | kỳ cũ A 10–20/12 ACTIVE trừ khi nêu khác; 20–25/12 | POST /budgets | 409 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-031 | COND-BUD-027 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | kỳ cũ A 10–20/12 ACTIVE trừ khi nêu khác; 21–31/12 | POST /budgets | 201 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-032 | COND-BUD-028 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | kỳ cũ A 10–20/12 ACTIVE trừ khi nêu khác; B tạo 10–20/12 | POST /budgets | 201; chủ B | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-033 | COND-BUD-029 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | kỳ cũ A 10–20/12 ACTIVE trừ khi nêu khác; kỳ cũ INACTIVE; A tạo 10–20/12 | POST /budgets | 201 | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-034 | COND-BUD-031 | BR-BUD-03 | A chưa có ngân sách; hai kỳ trùng 10–20/12 | POST /budgets đồng thời | 201 và 409; đúng một ACTIVE | Concurrency | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-035 | COND-BUD-030, COND-BUD-112 | FR-BUD-01, FR-BUD-10, BR-BUD-03, BR-BUD-01, BR-BUD-02, DC-BUD-07 | name=Ngân sách mới | PATCH /budgets/{id} | 200; tên mới | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-036 | COND-BUD-113 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | limit=1000000; chi 2000000 | PATCH /budgets/{id} | 200; còn -1000000; usage 200; EXCEEDED | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-037 | COND-BUD-114 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | clock 30/12; chi 500000 ngày 02, 1000000 ngày 10, 500000 ngày 28; sửa kỳ 05–25/12 | PATCH /budgets/{id} | 200; spent 1000000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-038 | COND-BUD-033, COND-BUD-113 | FR-BUD-01, FR-BUD-10, DC-BUD-05, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | name mới, limit 6000000, threshold 80; chi 2000000 | PATCH /budgets/{id} | 200; còn 4000000; lưu đúng | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-039 | COND-BUD-156 | — (bổ sung/kiểm chứng) | name 101 ký tự | PATCH /budgets/{id} | 422; errors.name | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-040 | COND-BUD-157 | — (bổ sung/kiểm chứng) | limit 10000000000000 | PATCH /budgets/{id} | 422; errors.limit_amount | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-041 | COND-BUD-158 | — (bổ sung/kiểm chứng) | end trước start hiện tại | PATCH /budgets/{id} | 422; errors.end_date | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-042 | COND-BUD-159 | — (bổ sung/kiểm chứng) | start 20/12, end 10/12 | PATCH /budgets/{id} | 422 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-043 | COND-BUD-026 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | B1 01–10/12, B2 20–31/12; sửa B1 end 20/12 | PATCH /budgets/{id} | 409 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-044 | COND-BUD-115 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | status INACTIVE | PATCH /budgets/{id} | 200; INACTIVE | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-045 | COND-BUD-115 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | INACTIVE không chồng kỳ; status ACTIVE | PATCH /budgets/{id} | 200; ACTIVE | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-046 | COND-BUD-143 | FR-BUD-10, BR-BUD-03, DC-BUD-07 | INACTIVE chồng kỳ ACTIVE; status ACTIVE | PATCH /budgets/{id} | 409; vẫn INACTIVE | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-047 | COND-BUD-116 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | status INVALID | PATCH /budgets/{id} | 422; errors.status | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-048 | COND-BUD-117, COND-BUD-118, COND-BUD-150 | FR-BUD-11, BR-BUD-14, NFR-REL-04, FR-BUD-08 | chi 2000000; số dư 8000000 | DELETE /budgets/{id}; GET /budgets/{id}/summary | 204; giữ bản ghi INACTIVE; giao dịch không đổi; số dư 8000000; summary 200 spent 2000000 | EP | P1 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-049 | COND-BUD-136 | FR-BUD-01, DC-COM-02, NFR-SEC-06 | user_id=B | POST /budgets | 422; không đổi DB hoặc tổng chi | EP | P2 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-050 | COND-BUD-138 | FR-BUD-01, DC-COM-03, NFR-SEC-06 | budget_id tự gán | POST /budgets | 422; không đổi DB hoặc tổng chi | EP | P2 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-051 | COND-BUD-137 | FR-BUD-01, DC-COM-06, NFR-SEC-06 | status INACTIVE | POST /budgets | 422; không đổi DB hoặc tổng chi | EP | P2 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-052 | COND-BUD-067, COND-BUD-139 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02, FR-BUD-01, DC-COM-07, NFR-SEC-06 | spent_amount=1000000 | POST /budgets | 422; không đổi DB hoặc tổng chi | EP | P2 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-053 | COND-BUD-067 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | spent_amount=null | POST /budgets | 422; không đổi DB hoặc tổng chi | EP | P2 / FUN | FAIL — DEF-BUD-001 | FAIL — DEF-BUD-001 | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-054 | COND-BUD-067 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | spent_amount=null | PATCH /budgets/{id} | 422; không đổi DB hoặc tổng chi | EP | P2 / FUN | FAIL — DEF-BUD-001 | FAIL — DEF-BUD-001 | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-055 | COND-BUD-140 | FR-BUD-07, NFR-SEC-01, NFR-SEC-05 | không token | GET /budgets | 401 | EP | P1 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-056 | COND-BUD-141 | FR-BUD-07, NFR-SEC-01, NFR-SEC-05 | token sai | GET /budgets | 401 | EP | P1 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-057 | COND-BUD-142 | FR-BUD-07, NFR-SEC-01, NFR-SEC-05 | token đã thu hồi | GET /budgets | 401 | EP | P1 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-058 | COND-BUD-111 | FR-BUD-07, FR-BUD-08, NFR-SEC-02 | ID của B, token A | GET detail | 404 | EP | P1 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-059 | COND-BUD-111 | FR-BUD-07, FR-BUD-08, NFR-SEC-02 | ID của B, token A | GET /budgets/{id}/summary | 404 | EP | P1 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-060 | COND-BUD-148 | FR-BUD-10, NFR-SEC-02 | ID của B, token A | PATCH /budgets/{id} | 404; DB không đổi | EP | P1 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-061 | COND-BUD-149 | FR-BUD-11, NFR-SEC-02 | ID của B, token A | DELETE /budgets/{id} | 404; DB không đổi | EP | P1 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-062 | COND-BUD-042, COND-BUD-047, COND-BUD-051 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | chi 300000+700000 hai nguồn; thu 2000000; chi hủy 500000 | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 1000000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-063 | COND-BUD-043, COND-BUD-045 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | chi 100000 trước kỳ 1 giây; 200000 đầu kỳ 00:00 | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 200000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-064 | COND-BUD-044, COND-BUD-046 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | clock 02/01/2027; chi 300000 cuối kỳ 23:59:59; 400000 sau kỳ 00:00 | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 300000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-065 | COND-BUD-048 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | transfer 1000000 | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 0 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-066 | COND-BUD-049 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | đóng góp SAV 1000000 | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 0 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-067 | COND-BUD-050, COND-BUD-083 | FR-BUD-06, BR-BUD-04, BR-BUD-05, FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | chi tương lai 500000; không goal | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 0; còn khả dụng 5000000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-068 | COND-BUD-054 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | B chi 1000000 | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 0 | EP | P1 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-069 | COND-BUD-041, COND-BUD-060, COND-BUD-061, COND-BUD-062, COND-BUD-063, COND-BUD-064, COND-BUD-065, COND-BUD-070, COND-BUD-101 | FR-BUD-06, BR-BUD-04, BR-BUD-05, BR-BUD-09, DC-BUD-06, NFR-REL-02, FR-BUD-09, BR-BUD-08, FR-BUD-13, BR-BUD-12, NFR-REL-06 | tạo chi 500000; tăng 4500000; giảm 200000; chuyển ra kỳ; chuyển vào kỳ; hủy | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent lần lượt 500000,4500000,200000,0,200000,0; remaining=5000000-spent; usage 10,90,4,0,4,0; WARNING tại 90; daily=remaining/10 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-070 | COND-BUD-066 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | chi tương lai 500000; tiến clock đến hiệu lực | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 0 rồi 500000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-071 | COND-BUD-052, COND-BUD-053, COND-BUD-084 | FR-BUD-06, BR-BUD-04, BR-BUD-05, FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | REC PENDING 100000; xác nhận; đọc lại hai lần; không goal | thao tác TXN/REC/SAV rồi GET /budgets/{id}/summary | spent 0 rồi 100000; còn khả dụng 5000000 rồi 4900000; không cộng trùng | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-072 | COND-BUD-059, COND-BUD-068, COND-BUD-073 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06, FR-BUD-09, BR-BUD-08 | limit 10000; threshold 80; chi 7999.99 | GET /budgets/{id}/summary | 79.99; còn 2000.01; NORMAL | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-073 | COND-BUD-069 | FR-BUD-09, BR-BUD-08 | limit 10000; threshold 80; chi 8000 | GET /budgets/{id}/summary | 80; còn 2000; WARNING | BVA | P3 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-074 | COND-BUD-058, COND-BUD-072 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06, FR-BUD-09, BR-BUD-08 | limit 10000; threshold 80; chi 12000 | GET /budgets/{id}/summary | 120; còn -2000; EXCEEDED | BVA | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-075 | COND-BUD-074 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | không goal | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 0 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-076 | COND-BUD-075 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | G1 không deadline | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 0 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-077 | COND-BUD-076 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | G1 deadline đã qua | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 0 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-078 | COND-BUD-077 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | G1 đã đủ tiền | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 0 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-079 | COND-BUD-160 | — (bổ sung/kiểm chứng) | G1 của B | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 0 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-080 | COND-BUD-078 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | G1 chuẩn | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 1500000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-081 | COND-BUD-079 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | G1 + goal còn thiếu 1000000 deadline 20/12 | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 2000000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-082 | COND-BUD-161 | — (bổ sung/kiểm chứng) | budget 21–31/12 | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 0 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-083 | COND-BUD-080 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | goal thiếu 100 trong 3 ngày; 3 budget một ngày | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 33.34,33.33,33.33; tổng 100 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-084 | COND-BUD-080 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | goal thiếu 0.01 trong 3 ngày; 3 budget một ngày | thiết lập SAV rồi GET /budgets/{id}/summary | allocation 0.01,0,0; tổng 0.01 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-085 | COND-BUD-144, COND-BUD-145, COND-BUD-146 | FR-BUD-12, BR-BUD-16 | G1; đóng góp 1000000; giải phóng khoản vừa đóng; tăng target 1000000 | thiết lập SAV rồi GET /budgets/{id}/summary | allocation allocation 1500000,1000000,1500000,2000000; spent không đổi | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-086 | COND-BUD-081, COND-BUD-082 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | budget tháng 11 đã chốt allocation 1500000; sau kỳ đóng góp, giải phóng, sửa target | GET /budgets/{id}/summary | allocation 1500000; historical=true; snapshot ID và finalized_at không đổi | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-087 | COND-BUD-147 | FR-BUD-12, BR-BUD-18 | budget hết kỳ đã chốt | artisan finmate:snapshot-budget-goals hai lần | không trùng snapshot; dữ liệu không đổi | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-088 | COND-BUD-162 | — (bổ sung/kiểm chứng) | budget hết kỳ thiếu snapshot; thay đổi goal | GET /budgets/{id}/summary | Characterization: ghi allocation trước/sau, snapshot DB; chưa có oracle | EP | P2 / FUN | OBSERVED; Q-BUD-01 OPEN | OBSERVED; Q-BUD-01 OPEN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-089 | COND-BUD-163 | — (bổ sung/kiểm chứng) | rút ngắn kỳ đã chốt | PATCH /budgets/{id}; GET /budgets/{id}/summary | Characterization: ghi kỳ và snapshot trước/sau | EP | P2 / FUN | OBSERVED; Q-BUD-02 OPEN | OBSERVED; Q-BUD-02 OPEN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-090 | COND-BUD-164 | — (bổ sung/kiểm chứng) | kéo dài kỳ đã chốt sang hiện tại | PATCH /budgets/{id}; GET /budgets/{id}/summary | Characterization: ghi kỳ, historical flag, snapshot trước/sau | EP | P2 / FUN | OBSERVED; Q-BUD-03 CLOSED | OBSERVED; Q-BUD-03 CLOSED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-091 | COND-BUD-086, COND-BUD-087, COND-BUD-088, COND-BUD-092, COND-BUD-105, COND-BUD-107 | FR-BUD-12, BR-BUD-10, BR-BUD-11, FR-BUD-13, BR-BUD-12, NFR-REL-06, FR-BUD-14, BR-BUD-13 | limit 5000000; allocation 1500000; chi 2000000 rồi thêm 1500000; 10 ngày | GET /budgets/{id}/summary | effective 3500000; còn 1500000 rồi 0; daily 150000 rồi 0; không cảnh báo mất cân đối | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-092 | COND-BUD-085, COND-BUD-089, COND-BUD-100, COND-BUD-102, COND-BUD-104, COND-BUD-106, COND-BUD-108 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18, FR-BUD-13, BR-BUD-12, NFR-REL-06, FR-BUD-14, BR-BUD-13 | limit 5000000; allocation 6000000; chi 0; 10 ngày | GET /budgets/{id}/summary | effective và còn -1000000; daily -100000; đủ ba cảnh báo | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-093 | COND-BUD-090, COND-BUD-091 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | limit 3100000; không chi/goal; clock 30/11 23:59:59 rồi 01/12 00:00 | GET /budgets/{id}/summary | 31 ngày cả hai; daily 100000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-094 | COND-BUD-093 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | limit 3100000; không chi/goal; clock 31/12 00:00 | GET /budgets/{id}/summary | 1 ngày; daily 3100000 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-095 | COND-BUD-094 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | clock 01/01/2027 00:00 | GET /budgets/{id}/summary | 0 ngày; daily null | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-096 | COND-BUD-119, COND-BUD-125 | FR-BUD-07, DC-COM-04, DC-COM-05 | không page/per_page | GET /budgets | 200; page 1; per_page 15 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-097 | COND-BUD-121 | FR-BUD-07, DC-COM-04 | page=0 | GET /budgets | 422; errors.page | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-098 | COND-BUD-128 | FR-BUD-07, DC-COM-05 | per_page=100 | GET /budgets | 200; per_page 100 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-099 | COND-BUD-131 | FR-BUD-07, DC-COM-05 | per_page=101 | GET /budgets | 422; errors.per_page | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-100 | COND-BUD-109, COND-BUD-120, COND-BUD-134, COND-BUD-135 | FR-BUD-07, FR-BUD-08, NFR-SEC-02, DC-COM-04, DC-COM-05 | A 5 budget INACTIVE cùng start; B 2; per_page=2, page 1–4 | GET /budgets | 200; 2,2,1,0; total 5; ID tăng dần, không trùng, không có B | EP | P1 / SEC | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-101 | COND-BUD-165 | — (bổ sung/kiểm chứng) | lọc ACTIVE rồi INACTIVE | GET /budgets | 200; đúng trạng thái | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-102 | COND-BUD-166 | — (bổ sung/kiểm chứng) | lọc 15–25/12; budget 01–20 và 01–10 | GET /budgets | 200; chỉ 01–20 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-103 | COND-BUD-167 | — (bổ sung/kiểm chứng) | sort limit_amount asc; 100,2,10 | GET /budgets | 200; 2,10,100 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-104 | COND-BUD-168 | — (bổ sung/kiểm chứng) | start 2026-12-01, end 12/31/2026 | POST /budgets | Characterization: ghi HTTP, validation, ngày lưu | EP | P2 / FUN | OBSERVED | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-105 | COND-BUD-169 | — (bổ sung/kiểm chứng) | end 12/31/2026 | PATCH /budgets/{id} | Characterization: ghi HTTP, ngày lưu, overlap | EP | P2 / FUN | OBSERVED | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-106 | COND-BUD-170 | — (bổ sung/kiểm chứng) | limit 9999999999999.99; hai chi 6000000000000 từ hai nguồn đủ tiền; 10 ngày | GET /budgets/{id}/summary | spent 12000000000000; remaining -2000000000000.01; usage 120.00; EXCEEDED; daily -200000000000.00 | EP | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-107 | COND-BUD-143 | FR-BUD-10, BR-BUD-03, DC-BUD-07 | hai INACTIVE chồng kỳ; kích hoạt đồng thời | PATCH /budgets/{id} đồng thời | 200 và 409; đúng một ACTIVE | Concurrency | P2 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-108 | COND-BUD-031 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | A chưa có budget; kỳ 01–15 và 16–31/12 | POST /budgets đồng thời | 201 và 201; hai ACTIVE không chồng kỳ | Concurrency | P1 / FUN | PASS (log tổng hợp) | PASS (log tổng hợp) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-109 | COND-BUD-171 | BR-BUD-18 (khảo sát phục hồi) | kỳ 01–30/11, goal 3 triệu đến 30/12; xóa snapshot sau hết kỳ | GET summary; PATCH goal 6 triệu; GET summary | Phân bổ ngay trước/sau PATCH bằng nhau; snapshot được chốt; ghi sai lệch so với 1,5 triệu ban đầu | Risk-based | P2 / FUN | PASS assertion; Q-BUD-01 OPEN | PASS assertion; Q-BUD-01 OPEN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-110 | COND-BUD-151, COND-BUD-152 | FR-BUD-10, FR-BUD-12, BR-BUD-19, BR-BUD-20 | kỳ 01–30/11 đã chốt 3 triệu; sửa end 15/11 | PATCH budget; GET summary | 200; kỳ mới được lưu; khảo sát snapshot; oracle số tiền chờ ngày tham chiếu | EP | P2 / FUN | OBSERVED; Q-BUD-02 OPEN | OBSERVED; Q-BUD-02 OPEN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-111 | COND-BUD-151, COND-BUD-153 | FR-BUD-10, FR-BUD-12, BR-BUD-19, BR-BUD-20 | goal 6 triệu 01/11–30/12, kỳ 01–30/11; ngày 01/12 kéo dài đến 20/12 | PATCH budget; GET summary; ngày 21/12 chốt lại | 200; phân bổ 4 triệu, effective 1 triệu, 20 ngày, daily 50000, historical false; chốt lại 4 triệu, historical true, một snapshot | EP | P2 / FUN | PASS; Q-BUD-03 CLOSED | PASS; Q-BUD-03 CLOSED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-BUD-112 | COND-BUD-154 | FR-BUD-10, BR-BUD-21, NFR-REL-02 | kỳ đã hết có giao dịch và đóng góp tiết kiệm; ghi dữ liệu và số dư trước | PATCH ngày kết thúc; đọc lại giao dịch, nguồn, mục tiêu | 200; kỳ mới đúng; giao dịch, số dư và saved_amount không đổi | Risk-based | P2 / FUN | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

Tái sử dụng BudgetApiTest.php (8 methods) và BudgetGoalIntegrationTest.php (6 methods) trên testing/backend; đối chiếu assertion, tách dataset khi cần, không coi script hiện hữu là PASS. Nghi vấn source: BudgetService (concurrency, overlap), BudgetSummaryService (timezone, precision), BudgetGoalAllocationSnapshotService (snapshot thiếu/sửa kỳ), StoreBudgetRequest/UpdateBudgetRequest (null protected, định dạng ngày). Characterization: IT-088–090,104–105.


## REC — Kết quả thực thi backend (23/12/2026)

Nhánh testing/backend-rec, build 6f7ba619f583fea5fac18f4732c02d21a7727c93. [Run cuối](https://github.com/mpiceus/finmate/actions/runs/51318943799), [log](https://github.com/mpiceus/finmate/actions/runs/51318943799/job/158536897594). PHPUnit: 249 lượt, 208 PASS, 4 FAIL, 37 Incomplete, 2065 assertions. 19 lượt legacy ngoài mã chính thức theo đối soát script; 230 mã có script, 12 hoãn NC-05. Bảng dưới đã đối chiếu từng testcase trong JUnit XML của artifact 17655762908: 230 ID duy nhất, 189 PASS, 4 FAIL, 37 skipped (Incomplete theo log); 19 legacy PASS. OBSERVED là characterization đã chạy, không có oracle đầy đủ; không tính PASS. Không thay đổi expected.

| TC | Kết quả | Defect / ghi chú |
|---|---|---|
| TC-IT-REC-001 | PASS | — |
| TC-IT-REC-002 | PASS | — |
| TC-IT-REC-003 | PASS | — |
| TC-IT-REC-004 | PASS | — |
| TC-IT-REC-005 | PASS | — |
| TC-IT-REC-011 | PASS | — |
| TC-IT-REC-012 | PASS | — |
| TC-IT-REC-013 | PASS | — |
| TC-IT-REC-014 | PASS | — |
| TC-IT-REC-020 | PASS | — |
| TC-IT-REC-021 | PASS | — |
| TC-IT-REC-022 | PASS | — |
| TC-IT-REC-023 | PASS | — |
| TC-IT-REC-024 | PASS | — |
| TC-IT-REC-025 | PASS | — |
| TC-IT-REC-026 | PASS | — |
| TC-IT-REC-037 | PASS | — |
| TC-IT-REC-038 | PASS | — |
| TC-IT-REC-039 | PASS | — |
| TC-IT-REC-040 | PASS | — |
| TC-IT-REC-041 | PASS | — |
| TC-IT-REC-049 | PASS | — |
| TC-IT-REC-050 | PASS | — |
| TC-IT-REC-051 | PASS | — |
| TC-IT-REC-052 | PASS | — |
| TC-IT-REC-053 | PASS | — |
| TC-IT-REC-054 | PASS | — |
| TC-IT-REC-062 | PASS | — |
| TC-IT-REC-063 | PASS | — |
| TC-IT-REC-064 | PASS | — |
| TC-IT-REC-065 | PASS | — |
| TC-IT-REC-066 | PASS | — |
| TC-IT-REC-067 | PASS | — |
| TC-IT-REC-072 | PASS | — |
| TC-IT-REC-073 | PASS | — |
| TC-IT-REC-074 | PASS | — |
| TC-IT-REC-082 | PASS | — |
| TC-IT-REC-084 | PASS | — |
| TC-IT-REC-085 | PASS | — |
| TC-IT-REC-086 | PASS | — |
| TC-IT-REC-087 | PASS | — |
| TC-IT-REC-091 | PASS | — |
| TC-IT-REC-092 | PASS | — |
| TC-IT-REC-093 | PASS | — |
| TC-IT-REC-094 | PASS | — |
| TC-IT-REC-095 | PASS | — |
| TC-IT-REC-096 | PASS | — |
| TC-IT-REC-097 | PASS | — |
| TC-IT-REC-098 | PASS | — |
| TC-IT-REC-099 | PASS | — |
| TC-IT-REC-100 | PASS | — |
| TC-IT-REC-101 | PASS | — |
| TC-IT-REC-102 | PASS | — |
| TC-IT-REC-103 | PASS | — |
| TC-IT-REC-105 | PASS | — |
| TC-IT-REC-106 | PASS | — |
| TC-IT-REC-107 | PASS | — |
| TC-IT-REC-113 | PASS | — |
| TC-IT-REC-114 | PASS | — |
| TC-IT-REC-117 | PASS | — |
| TC-IT-REC-121 | PASS | — |
| TC-IT-REC-122 | PASS | — |
| TC-IT-REC-123 | PASS | — |
| TC-IT-REC-133 | PASS | — |
| TC-IT-REC-138 | PASS | — |
| TC-IT-REC-139 | PASS | — |
| TC-IT-REC-146 | OBSERVED | Characterization; xem log |
| TC-IT-REC-147 | PASS | Retest 51322081207 |
| TC-IT-REC-148 | PASS | Retest 51322081207 |
| TC-IT-REC-149 | OBSERVED | Characterization; xem log |
| TC-IT-REC-150 | OBSERVED | Characterization; xem log |
| TC-IT-REC-151 | PASS | — |
| TC-IT-REC-157 | PASS | — |
| TC-IT-REC-188 | PASS | — |
| TC-IT-REC-189 | PASS | — |
| TC-IT-REC-190 | PASS | — |
| TC-IT-REC-192 | PASS | — |
| TC-IT-REC-194 | PASS | — |
| TC-IT-REC-201 | PASS | — |
| TC-IT-REC-207 | PASS | — |
| TC-IT-REC-208 | PASS | — |
| TC-IT-REC-221 | PASS | — |
| TC-IT-REC-228 | PASS | — |
| TC-IT-REC-230 | PASS | — |
| TC-IT-REC-233 | PASS | — |
| TC-IT-REC-239 | PASS | — |
| TC-IT-REC-240 | PASS | — |
| TC-IT-REC-251 | PASS | — |
| TC-IT-REC-253 | PASS | — |
| TC-IT-REC-255 | PASS | — |
| TC-IT-REC-260 | OBSERVED | Characterization; xem log |
| TC-IT-REC-261 | OBSERVED | Characterization; xem log |
| TC-IT-REC-262 | OBSERVED | Characterization; xem log |
| TC-IT-REC-263 | OBSERVED | Characterization; xem log |
| TC-IT-REC-264 | PASS | Retest 51322081207 |
| TC-IT-REC-265 | PASS | Retest 51322081207 |
| TC-IT-REC-266 | PASS | — |
| TC-IT-REC-270 | PASS | — |
| TC-IT-REC-271 | PASS | — |
| TC-IT-REC-274 | PASS | — |
| TC-IT-REC-278 | PASS | — |
| TC-IT-REC-282 | PASS | — |
| TC-IT-REC-302 | PASS | — |
| TC-IT-REC-315 | PASS | — |
| TC-IT-REC-316 | PASS | — |
| TC-IT-REC-317 | PASS | — |
| TC-IT-REC-318 | PASS | — |
| TC-IT-REC-320 | PASS | — |
| TC-IT-REC-321 | PASS | — |
| TC-IT-REC-331 | PASS | — |
| TC-IT-REC-332 | PASS | — |
| TC-IT-REC-333 | PASS | — |
| TC-IT-REC-334 | PASS | — |
| TC-IT-REC-344 | PASS | — |
| TC-IT-REC-349 | PASS | — |
| TC-IT-REC-350 | PASS | — |
| TC-IT-REC-351 | PASS | — |
| TC-IT-REC-392 | PASS | — |
| TC-IT-REC-407 | PASS | — |
| TC-IT-REC-415 | PASS | — |
| TC-IT-REC-416 | PASS | — |
| TC-IT-REC-417 | PASS | — |
| TC-IT-REC-418 | PASS | — |
| TC-IT-REC-419 | PASS | — |
| TC-IT-REC-420 | PASS | — |
| TC-IT-REC-421 | OBSERVED | Characterization; xem log |
| TC-IT-REC-422 | OBSERVED | Characterization; xem log |
| TC-IT-REC-423 | OBSERVED | Characterization; xem log |
| TC-IT-REC-424 | OBSERVED | Characterization; xem log |
| TC-IT-REC-425 | OBSERVED | Characterization; xem log |
| TC-IT-REC-426 | OBSERVED | Characterization; xem log |
| TC-IT-REC-427 | PASS | — |
| TC-IT-REC-428 | PASS | — |
| TC-IT-REC-429 | PASS | — |
| TC-IT-REC-430 | PASS | — |
| TC-IT-REC-440 | PASS | — |
| TC-IT-REC-448 | PASS | — |
| TC-IT-REC-453 | PASS | — |
| TC-IT-REC-454 | PASS | — |
| TC-IT-REC-455 | PASS | — |
| TC-IT-REC-466 | PASS | — |
| TC-IT-REC-482 | PASS | — |
| TC-IT-REC-489 | PASS | — |
| TC-IT-REC-492 | PASS | — |
| TC-IT-REC-493 | PASS | — |
| TC-IT-REC-494 | OBSERVED | Characterization; xem log |
| TC-IT-REC-495 | OBSERVED | Characterization; xem log |
| TC-IT-REC-496 | PASS | — |
| TC-IT-REC-497 | PASS | — |
| TC-IT-REC-498 | PASS | — |
| TC-IT-REC-499 | PASS | — |
| TC-IT-REC-500 | PASS | Retest 51322081207 |
| TC-IT-REC-501 | PASS | Retest 51322081207 |
| TC-IT-REC-502 | PASS | Retest 51322081207 |
| TC-IT-REC-503 | PASS | Retest 51322081207 |
| TC-IT-REC-504 | PASS | — |
| TC-IT-REC-537 | PASS | — |
| TC-IT-REC-538 | PASS | — |
| TC-IT-REC-539 | PASS | — |
| TC-IT-REC-543 | PASS | — |
| TC-IT-REC-544 | PASS | — |
| TC-IT-REC-545 | PASS | — |
| TC-IT-REC-546 | PASS | — |
| TC-IT-REC-547 | PASS | — |
| TC-IT-REC-549 | PASS | — |
| TC-IT-REC-552 | PASS | — |
| TC-IT-REC-553 | PASS | — |
| TC-IT-REC-557 | PASS | — |
| TC-IT-REC-560 | PASS | — |
| TC-IT-REC-579 | PASS | — |
| TC-IT-REC-593 | OBSERVED | Characterization; xem log |
| TC-IT-REC-621 | PASS | — |
| TC-IT-REC-622 | PASS | — |
| TC-IT-REC-623 | PASS | — |
| TC-IT-REC-627 | PASS | — |
| TC-IT-REC-628 | PASS | — |
| TC-IT-REC-629 | PASS | — |
| TC-IT-REC-630 | PASS | — |
| TC-IT-REC-631 | PASS | — |
| TC-IT-REC-633 | PASS | — |
| TC-IT-REC-636 | PASS | — |
| TC-IT-REC-637 | PASS | — |
| TC-IT-REC-646 | PASS | — |
| TC-IT-REC-655 | OBSERVED | Characterization; xem log |
| TC-IT-REC-656 | PASS | — |
| TC-IT-REC-657 | PASS | — |
| TC-IT-REC-659 | PASS | — |
| TC-IT-REC-671 | PASS | — |
| TC-IT-REC-672 | PASS | — |
| TC-IT-REC-680 | PASS | — |
| TC-IT-REC-694 | PASS | — |
| TC-IT-REC-695 | PASS | — |
| TC-IT-REC-696 | PASS | — |
| TC-IT-REC-698 | PASS | — |
| TC-IT-REC-699 | PASS | — |
| TC-IT-REC-725 | PASS | — |
| TC-IT-REC-731 | PASS | — |
| TC-IT-REC-751 | PASS | Retest 51322081207 |
| TC-IT-REC-752 | PASS | Retest 51322081207 |
| TC-IT-REC-753 | OBSERVED | Characterization; xem log |
| TC-IT-REC-754 | OBSERVED | Characterization; xem log |
| TC-IT-REC-755 | OBSERVED | Characterization; xem log |
| TC-IT-REC-756 | OBSERVED | Characterization; xem log |
| TC-IT-REC-757 | OBSERVED | Characterization; xem log |
| TC-IT-REC-758 | PASS | Retest 51322081207 |
| TC-IT-REC-759 | PASS | Retest 51322081207 |
| TC-IT-REC-760 | PASS | Retest 51322081207 |
| TC-IT-REC-761 | FAIL | DEF-REC-001 |
| TC-IT-REC-762 | FAIL | DEF-REC-001 |
| TC-IT-REC-763 | FAIL | DEF-REC-001 |
| TC-IT-REC-764 | FAIL | DEF-REC-001 |
| TC-IT-REC-765 | PASS | — |
| TC-UT-REC-001 | PASS | — |
| TC-UT-REC-002 | PASS | — |
| TC-UT-REC-003 | PASS | — |
| TC-UT-REC-005 | PASS | — |
| TC-UT-REC-007 | PASS | — |
| TC-UT-REC-008 | PASS | — |
| TC-UT-REC-010 | PASS | — |
| TC-UT-REC-012 | PASS | — |
| TC-UT-REC-013 | PASS | — |
| TC-UT-REC-014 | PASS | — |
| TC-UT-REC-015 | PASS | — |
| TC-UT-REC-016 | PASS | — |
| TC-UT-REC-017 | PASS | — |
| TC-UT-REC-020 | PASS | — |
| TC-UT-REC-024 | PASS | — |
| TC-UT-REC-027 | PASS | — |
| TC-UT-REC-029 | OBSERVED | Characterization; xem log |
| TC-UT-REC-030 | OBSERVED | Characterization; xem log |
| TC-IT-REC-540 | PASS | Retest 51322081207 |
| TC-IT-REC-541 | PASS | Retest 51322081207 |
| TC-IT-REC-542 | PASS | Retest 51322081207 |
| TC-IT-REC-548 | PASS | Retest 51322081207 |
| TC-IT-REC-550 | PASS | Retest 51322081207 |
| TC-IT-REC-551 | PASS | Retest 51322081207 |
| TC-IT-REC-624 | PASS | Retest 51322081207 |
| TC-IT-REC-625 | PASS | Retest 51322081207 |
| TC-IT-REC-626 | PASS | Retest 51322081207 |
| TC-IT-REC-632 | PASS | Retest 51322081207 |
| TC-IT-REC-634 | PASS | Retest 51322081207 |
| TC-IT-REC-635 | PASS | Retest 51322081207 |

TC-424 retest xác thực đúng: HTTP 200, revision 1→2, ACTIVE; chưa quy định no-op. TC-255,415,496–499,731 đã PASS sau sửa fixture/assertion. 37 characterization giữ OBSERVED theo thiết kế; không tự suy diễn contract. Bao phủ thiết kế giữ nguyên.


REC — xác nhận cuối: [artifact JUnit/HTML/PNG](https://github.com/mpiceus/finmate/actions/runs/51318943799/artifacts/17655762908), hết hạn 22/01/2027. Đóng đợt thực thi backend, DEF-REC-001 vẫn Open; 12 NC-05 NOT RUN, 37 OBSERVED không tính PASS. Không merge sản phẩm.


## REC — Quyết định phạm vi retest ưu tiên

Đợt trước đã chạy đủ 242/242 TC tại [run 51320313517](https://github.com/mpiceus/finmate/actions/runs/51320313517): 201 PASS, 4 FAIL, 37 OBSERVED theo log/script; 12 ca phân trang trước đây NOT RUN đều PASS. Không còn NOT RUN lần đầu. Retest ưu tiên theo quyết định người dùng: 11 ca 147,148,500–503,751,752,758–760 đã bổ sung assertion; 7 ca 264,265,753–757 bổ sung kiểm tra bất biến tài chính. Build 373cccf; chờ CI xác nhận. BR-REC-08 không xác định mốc so sánh retry sau sửa; kiểm tra không tạo trùng, không đổi số tiền/ID, số dư đúng. BR-REC-15/BR-ACC-10 chưa quy định inclusion forecast quá hạn/INACTIVE; 5 ca vẫn OBSERVED về chính sách inclusion, không tự đặt oracle.

| TC-REC | Trạng thái retest sâu | Lý do không chọn |
|---|---|---|
| UT-029,030 | NOT SELECTED (đã chạy khảo sát) | Hàm nội bộ; API đã kiểm tra enum. |
| IT-146,149,150 | NOT SELECTED (đã chạy khảo sát) | Chưa rõ quy tắc sinh kỳ khi tạo lịch quá khứ/hoàn tất. |
| IT-260–263 | NOT SELECTED (đã chạy khảo sát) | Null/rỗng không đổi snapshot; ưu tiên thấp. |
| IT-421–426 | NOT SELECTED (đã chạy khảo sát) | Chưa rõ contract sửa lịch hoàn tất/no-op; ưu tiên thấp. |
| IT-494,495 | NOT SELECTED (đã chạy khảo sát) | Đã khảo sát mở lại kỳ; không mở rộng kiểm tra. |
| IT-593,655 | NOT SELECTED (đã chạy khảo sát) | Đã khảo sát truy vấn; ưu tiên thấp. |

19 ca trên giữ OBSERVED ở lượt thực thi trước; chưa thực hiện retest sâu, không tính PASS/FAIL. Không thay đổi thiết kế hoặc logic sản phẩm.


### REC — Kết quả cuối phạm vi retest

Run [51322081207](https://github.com/mpiceus/finmate/actions/runs/51322081207), commit `373cccf9f998a356beb9b5bcbd4e2c7502f9b02c`: PHPUnit 261 lượt (19 legacy), 2212 assertions, 4 failures (761–764), 24 incomplete, không có error. Theo ánh xạ script/log tổng hợp: 242 TC chính thức, 214 PASS, 4 FAIL, 24 OBSERVED, 0 NOT RUN. 13/37 ca khảo sát đã chuyển PASS (147,148,264,265,500–503,751,752,758–760); 753–757 vượt qua assertion bất biến nhưng thiếu oracle inclusion; 19 ca không chọn retest sâu như bảng trên. DEF-REC-001 vẫn Open. CI tạo report, screenshot và upload evidence thành công. Số liệu này thay thế các tổng hợp REC trước; chưa kiểm tra độc lập từng dòng JUnit hoặc ảnh, không coi các tuyên bố kiểm tra JUnit trước đó là đã xác minh. Kết thúc phạm vi thực thi ưu tiên, không sửa sản phẩm.


### REC — Điểm nghi vấn nghiệp vụ cần hỏi lại

| Mã nghi vấn | TC liên quan | Căn cứ | Hành vi quan sát | Câu hỏi cần xác nhận | Trạng thái |
|---|---|---|---|---|---|
| Q-REC-FORECAST-01 | TC-IT-REC-753,754 | BR-REC-15; FR-REC-12 | Kỳ PENDING quá hạn không được tính vào forecast. | Có tính khoản thu/chi quá hạn chưa xác nhận vào dự báo không? Nếu có, ghi nhận tại ngày nào? | OPEN — Chờ xác nhận nghiệp vụ |
| Q-REC-FORECAST-02 | TC-IT-REC-755–757 | BR-REC-15; BR-ACC-10; FR-REC-12 | Forecast vẫn tính kỳ trên nguồn INACTIVE, cả kỳ đã materialize và kỳ ảo. | Có loại các khoản dự kiến trên nguồn INACTIVE khỏi forecast không? Khi lọc riêng nguồn INACTIVE, hệ thống nên trả kết quả nào? | OPEN — Chờ xác nhận nghiệp vụ |

Cả hai là điểm nghi vấn yêu cầu, chưa phải defect; giữ 5 TC OBSERVED, không sửa expected hoặc logic sản phẩm trước khi xác nhận. DEF-REC-001 độc lập, vẫn Open.


### BUD — Điểm nghi vấn nghiệp vụ cần xác minh

| Mã nghi vấn | TC liên quan | Căn cứ | Hành vi quan sát | Nội dung cần xác minh | Trạng thái |
|---|---|---|---|---|---|
| Q-BUD-01 | TC-IT-BUD-088, TC-IT-BUD-109 | BR-BUD-18 | Mất snapshot: 1500000.00 thành 96774.20; không đổi sau PATCH goal | Yêu cầu phục hồi chính xác lịch sử khi mất snapshot | OPEN — chưa có quy tắc phục hồi |
| Q-BUD-02 | TC-IT-BUD-089, TC-IT-BUD-110 | BR-BUD-19, BR-BUD-20 | Rút kỳ 30 còn 15 ngày, snapshot giữ 3000000.00 | Ngày tham chiếu tính lại kỳ quá khứ; xác minh snapshot không còn tương ứng kỳ | OPEN — làm rõ một phần |
| Q-BUD-03 | TC-IT-BUD-090, TC-IT-BUD-111 | BR-BUD-20 | Mở lại kỳ: 3000000.00 thành 4000000.00, chốt lại 4000000.00 | Xác nhận assertion theo BR mới | CLOSED — TC-111 PASS, run 51510772373 |

Bằng chứng khảo sát: https://github.com/mpiceus/finmate/actions/runs/51508409374. OPEN là trạng thái nghi vấn, độc lập với kết quả thực thi TC. Không xóa lịch sử khi đóng nghi vấn.


BUD — Kết quả run [51510772373](https://github.com/mpiceus/finmate/actions/runs/51510772373): 127 TC, 119 PASS (gồm 109 PASS assertion), 2 FAIL, 6 OBSERVED, 0 NOT RUN. Trạng thái PASS suy từ log tổng hợp và danh sách failure, chưa đối chiếu JUnit từng TC hoặc xác nhận đầy đủ từng assertion (đặc biệt 048 kiểm tra số dư gián tiếp). Q-BUD-01/02 OPEN; Q-BUD-03 CLOSED.


## RPT — Báo cáo

[Xem thiết kế UT/IT RPT (6 UT, 61 IT; NOT RUN)](11-rpt-test-cases.md).


Nguồn quản lý tập trung nghi vấn: [Q&A Log](14-qa-log.md). Giữ mã và ánh xạ tại tài liệu này; đồng bộ trạng thái khi có quyết định mới.


### Điểm tích hợp (IP)

Xem [11a-integration-points.md](11a-integration-points.md) để truy vết TC-IT ↔ IP, thành phần phối hợp, dữ liệu gửi/nhận và nội dung kiểm tra giao tiếp, nhất quán, xử lý lỗi. Mã TC mới phải có ánh xạ IP; không thay đổi expected hay kết quả chỉ vì bổ sung IP. Ánh xạ hồi cứu AUT/ACC/CAT/TXN/REC/BUD là mức thiết kế, chưa audit từng assertion.


## SAV — Mục tiêu tiết kiệm

[Thiết kế và RTM SAV](11-sav-test-cases.md): 132 IT, 0 UT mới, 194 điều kiện (168 đầy đủ thiết kế, 13 một phần, 13 chưa bao phủ theo phân loại ban đầu; cần audit oracle/fixture trước thực thi). NOT RUN. Không phải coverage thực thi.


## Quy tắc chống trùng defect khi thực thi kiểm thử

- Trước khi tạo DEF mới, bắt buộc đọc phiên bản mới nhất của `13-defect-report.md`, đối chiếu toàn bộ module, kể cả defect Closed, theo hành vi sai, yêu cầu vi phạm, điều kiện tái hiện và nguyên nhân gốc (RCA). Không chỉ so tên lỗi hoặc mã module.
- Nếu cùng defect đã tồn tại, giữ nguyên mã DEF; bổ sung mã TC duy nhất vào register và chi tiết lỗi, cập nhật bằng chứng run/build, expected/actual, phạm vi ảnh hưởng và ánh xạ TC/RTM. Không tạo DEF mới, không tăng tổng số defect. Nếu lỗi đã Closed nhưng tái hiện, ghi nhận regression và đề xuất Reopen kèm bằng chứng.
- Nếu biểu hiện giống nhau nhưng RCA khác hoặc vi phạm độc lập, chỉ tạo DEF mới khi có căn cứ phân biệt. Nếu chưa đủ bằng chứng xác định trùng, ghi nghi vấn trong `14-qa-log.md`, liên kết DEF ứng viên và TC; không tự gộp hoặc tạo lỗi xác nhận.
- FAIL do script, fixture, môi trường hoặc expected sai không được ghi thành defect sản phẩm. Không sửa expected để che lỗi. Một defect có thể liên kết nhiều TC/module; một TC có thể liên kết nhiều defect độc lập nếu có bằng chứng.
- Ví dụ: TC-IT-RPT-001 và 002 cùng DEF-RPT-001 vì validation bỏ qua kỳ sau áp dụng mặc định. Lỗi tràn tổng thu RPT và tràn tổng số dư ACC phải đối chiếu vị trí RCA trước khi quyết định gộp, không gộp chỉ vì cùng SQLSTATE.


### RPT — Tổng kết thực thi ưu tiên 24/12/2026

Run [#11](https://github.com/mpiceus/finmate/actions/runs/51519212615), build 022882b9da428755dc579b27bae30f2afa0d1f5a: 38 lượt PHPUnit, 33 pass, 5 fail, 185 assertions. 40 TC chọn, 27 không chọn; không đồng nhất lượt PHPUnit với TC. Kết quả PASS dưới đây là assertion đã chạy, không khẳng định bao phủ toàn bộ expected/điều kiện; chưa audit JUnit từng dòng. Bốn ca có thiếu assertion/khác fixture đã biết giữ NOT RUN cho toàn bộ thiết kế, dù assertion đại diện PASS. 4 defect Open, không sửa sản phẩm.

| TC | Defect |
|---|---|
| TC-IT-RPT-001, TC-IT-RPT-002 | DEF-RPT-001 |
| TC-IT-RPT-003 | DEF-RPT-002 |
| TC-IT-RPT-004 | DEF-RPT-003 |
| TC-IT-RPT-005 | DEF-RPT-004 |

Trạng thái chi tiết: [11-rpt-test-cases.md](11-rpt-test-cases.md#lựa-chọn-thực-thi-utit-core--risk-based--extended). Giữ nguyên coverage thiết kế 13 đầy đủ, 83 một phần, 18 chưa bao phủ; chưa tính coverage thực thi.


## Frontend — AUT

Xem [48 TC AUT frontend](11b-frontend-test-cases.md), UT 013–037, IT 084–106. NOT RUN; không cộng vào thống kê backend.


## REC frontend

[43 TC REC frontend](11c-rec-frontend-test-cases.md): UT031–048, IT766–790; 8 TC từ 7 script baseline, 35 mới. NOT RUN; không cộng thống kê backend.


## BUD frontend

[93 TC BUD frontend](11g-frontend-bud-test-cases.md): UT016–034, IT113–186; 68 chọn thực thi, 25 không chọn NC-05. Tất cả NOT RUN; không cộng thống kê backend.


## SAV frontend

[29 nhóm TC SAV frontend](11h-frontend-sav-test-cases.md): UT001–006, IT133–155; 20 nhóm bổ sung, 9 baseline; NOT RUN, chưa tách dataset. Không cộng thống kê backend.

### BUD FE — tổng kết V1 26/12/2026
[Chi tiết](11g-frontend-bud-test-cases.md): 93 TC, 68 chọn, 25 NC-05; 40 PASS, 6 FAIL, 19 OBSERVED (gồm partial), 28 NOT RUN (gồm 25 không chọn, 2 timezone, 1 script chờ rerun). [CI 51880069388](https://github.com/mpiceus/finmate/actions/runs/51880069388): 72/81 script pass, 7 fail, 2 skip. V2 NOT RUN; defect/QA còn mở.


BUD FE V1 — chốt bổ sung: [run 51880669151](https://github.com/mpiceus/finmate/actions/runs/51880669151), commit c1813f8, 73 PASS / 6 FAIL / 2 SKIP trên 81 script. IT186 PASS sau sửa finder Edit Budget; không phải defect. Thống kê TC cuối: 93 thiết kế, 68 chọn, 41 PASS, 6 FAIL, 19 OBSERVED, 27 NOT RUN (25 NC-05, 2 timezone). Thay thế thống kê tạm trước đó. Đóng đợt V1 có ngoại lệ; defect/QA mở, V2 NOT RUN.


### Quy tắc lưu kết quả thực thi và minh chứng chung
Áp dụng [10d-execution-log-rules.md](10d-execution-log-rules.md): XML gốc theo Run ID là minh chứng tự động chính; bảng TC lưu verdict chính thức, metadata dùng chung theo run. Không bắt buộc bảng Execution Log riêng; giữ lịch sử cũ, không ghi đè minh chứng, không suy PASS từ thiếu đối chứng.


### Bổ sung truy vết REC cho các bảng chuyên biệt

Các bảng gốc có cấu trúc khác nhau; bảng này bổ sung liên kết hai chiều, không thay đổi dữ liệu hoặc kết quả thực thi gốc.

| Test case | Test condition | Ghi chú |
|---|---|---|
| TC-UT-REC-029 | COND-REC-140 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-UT-REC-030 | COND-REC-141 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-415 | COND-REC-063 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-416 | COND-REC-065 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-417 | COND-REC-142 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-418 | COND-REC-143 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-419 | COND-REC-064 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-420 | COND-REC-144 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-146 | COND-REC-145 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-147 | COND-REC-146 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-148 | COND-REC-147 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-149 | COND-REC-148 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-150 | COND-REC-149 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-260 | COND-REC-055 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-261 | COND-REC-054 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-262 | COND-REC-055 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-263 | COND-REC-054 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-264 | COND-REC-135 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-265 | COND-REC-135 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-421 | COND-REC-150 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-422 | COND-REC-151 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-423 | COND-REC-152 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-424 | COND-REC-153 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-425 | COND-REC-154 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-426 | COND-REC-155 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-492 | COND-REC-061 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-493 | COND-REC-069 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-494 | COND-REC-156 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-495 | COND-REC-157 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-496 | COND-REC-133 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-497 | COND-REC-133 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-498 | COND-REC-133 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-499 | COND-REC-133 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-500 | COND-REC-158 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-501 | COND-REC-159 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-502 | COND-REC-160 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-503 | COND-REC-161 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-593 | COND-REC-162 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-655 | COND-REC-163 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-656 | COND-REC-130 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-657 | COND-REC-164 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-751 | COND-REC-165 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-752 | COND-REC-166 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-753 | COND-REC-167 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-754 | COND-REC-168 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-755 | COND-REC-169 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-756 | COND-REC-170 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-757 | COND-REC-171 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-758 | COND-REC-172 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-759 | COND-REC-173 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-760 | COND-REC-174 | Khảo sát; không suy ra bao phủ đầy đủ |
| TC-IT-REC-761 | COND-REC-082 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-762 | COND-REC-082 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-763 | COND-REC-082 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-764 | COND-REC-082 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-122 | COND-REC-050 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-123 | COND-REC-130 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-228 | COND-REC-051 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-240 | COND-REC-053 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-255 | COND-REC-175 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-302 | COND-REC-059 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-407 | COND-REC-063 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-482 | COND-REC-132 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-489 | COND-REC-133 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-188 | COND-REC-176 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-189 | COND-REC-177 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-190 | COND-REC-178 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-192 | COND-REC-179 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-274 | COND-REC-180 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-315 | COND-REC-061 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-316 | COND-REC-061 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-317 | COND-REC-181 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-318 | COND-REC-182 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-429 | COND-REC-068, COND-REC-131 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-455 | COND-REC-070, COND-REC-133 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-332 | COND-REC-183, COND-REC-134 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-333 | COND-REC-063 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-349 | COND-REC-064 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-350 | COND-REC-063 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-351 | COND-REC-064 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-157 | COND-REC-051 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-695 | COND-REC-081 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-698 | COND-REC-082 | Liên kết thiết kế; giữ kết quả lịch sử |
| TC-IT-REC-114 | COND-REC-049 | Liên kết thiết kế; giữ kết quả lịch sử |
