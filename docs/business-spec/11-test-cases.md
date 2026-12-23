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

## Quy trình bàn giao và thực thi

Hoàn thiện từng module: thiết kế TC, loại trùng, đối chiếu test hiện có, cập nhật RTM, duyệt và commit tài liệu trước khi bàn giao module cho session thực thi. Các module có thể thực hiện song song sau khi bàn giao. Tài liệu trên docs/business-spec; PHPUnit và cấu hình kiểm thử trên testing/backend; không sửa hoặc merge vào feature phục vụ demo. Session thực thi đọc bản tài liệu đã duyệt, chạy baseline trước khi thêm test mới, dùng DB kiểm thử cô lập và GitHub Actions; không kiểm thử phá hoại trên production/Render. Ghi nhận kết quả và bằng chứng thực tế, lập bug khi xác nhận sai lệch; không tự sửa logic sản phẩm. Các thay đổi đặc tả hoặc expected cần được duyệt riêng.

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
| TC-IT-AUT-061 | DC-AUT-02 | I/FUN | — | email hợp lệ dài 255 ký tự | Chuẩn bị fixture R; gửi request R; kiểm tra response và DB | 201 | P2 | BVA |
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

## Lần thực thi

| Run ID | TC | ENV | Build | Kết quả thực tế | Trạng thái | Minh chứng | BUG |
|---|---|---|---|---|---|---|---|
