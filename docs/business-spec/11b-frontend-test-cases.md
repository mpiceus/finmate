# AUT — Thiết kế kiểm thử frontend

[Quy ước kết quả theo phiên bản](10b-test-baselines.md). Cột KQ V1 phản ánh trạng thái hiện có trong tài liệu, chưa audit SHA từng run; trạng thái gốc và evidence được giữ nguyên. Chưa tổng hợp/Chờ đối soát không phải kết quả thực thi. KQ V2 NOT RUN; phương án hồi quy chưa chốt.


[Chỉ mục](README.md) · [Quy tắc TC](11-test-cases.md) · [RTM backend](12-traceability-matrix.md) · [Điểm tích hợp backend](11a-integration-points.md)

Nguồn: nhánh feature, frontend/lib và frontend/test. 48 TC (25 UT, 23 IT), 41 mới, 7 tái sử dụng; toàn bộ NOT RUN. Không thay đổi backend. UT cô lập dependency; Widget Test cô lập controller/provider. IT dùng thành phần frontend thật phối hợp với HTTP adapter giả lập và memory storage; không chứng minh backend, Secure Storage thiết bị hoặc Google thật. TC 097 là kiểm chứng khả năng tích hợp, không phải bằng chứng IT thành công. Không gọi production. Fixture mặc định độc lập: email a@example.com, tên An, password Abc12345, confirmation giống; thay trường nêu trong bảng. UT mock dependency, IT dùng adapter giả lập; cấu hình password bật khi cần. Kỹ thuật EP mặc định, BVA cho biên 7/8, ST cho chuyển trạng thái phiên, WB cho lỗi và đồng thời. P2 mặc định, P1 cho cách ly/phiên bảo mật (IT 091–096, UT 020). Loại FUN, thêm SEC cho ca phiên/cách ly. Các mã DC/NFR rút gọn sau dấu / cùng prefix. Điều kiện — là kiểm chứng kỹ thuật bổ trợ, không tự tạo BR.

## UT và Widget Test

| TC | Đối tượng | Tiền điều kiện/dữ liệu | Bước | Expected | Yêu cầu | Condition | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|
| TC-UT-AUT-013 | AuthRepository | email ' USER@Example.com ', password ' Pass123 ' | login | POST /auth/login; email user@example.com; password nguyên văn | FR-AUT-05, DC-AUT-04 | COND-AUT-031 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-014 | AuthRepository | name ' An ', email ' USER@Example.com ', password và confirmation Pass1234 | register | POST /auth/register; name An, email user@example.com, hai mật khẩu nguyên văn | FR-AUT-01, DC-AUT-01/04 | COND-AUT-001, COND-AUT-004 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-015 | AuthRepository | response data không có token | login | FormatException; không trả token | FR-AUT-05 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-016 | AuthRepository | response data.token = chuỗi rỗng | login | Không chấp nhận token rỗng là xác thực thành công | FR-AUT-05, BR-AUT-02 | — | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-017 | AppSession | storage trả token-A | restore | token-A; authenticated true | NFR-SEC-11 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-018 | AppSession | storage trả null | restore | token null; authenticated false | NFR-SEC-01/11 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-019 | AppSession | storage.write ném lỗi; phiên ban đầu rỗng | establish token-A | Không tạo phiên thành công; lỗi được truyền ra | NFR-SEC-11 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-020 | AppSession | phiên A; storage.clear ném lỗi | clear; ghi nhận token và exception | Characterization: ghi nhận trạng thái RAM/storage và lỗi; chưa có chính sách fallback duyệt | NFR-SEC-11 | — | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-021 | AuthController | repository ném ValidationApiException với email error | register | false; fieldErrors đúng; loading false | NFR-USA-02 | COND-AUT-002 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-022 | AuthController | repository ném lỗi bất ngờ | login | false; thông báo fallback; loading false | FR-AUT-05 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-023 | RegisterScreen | tên rỗng | submit | Lỗi tên; không gọi controller submit | FR-AUT-01, DC-AUT-01 | COND-AUT-009 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-024 | RegisterScreen | email abc | submit | Lỗi email; không submit | FR-AUT-01, DC-AUT-02 | COND-AUT-015 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-025 | RegisterScreen | password Abc1234; confirmation giống | submit | Lỗi mật khẩu; không submit | DC-AUT-05 | COND-AUT-020 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-026 | RegisterScreen | password Abc12345; confirmation giống | submit | Không lỗi độ dài; submit một lần | DC-AUT-05 | COND-AUT-017 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-027 | RegisterScreen | confirmation Abc12346 | submit | Lỗi confirmation; không submit | DC-AUT-06 | COND-AUT-023 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-028 | LoginScreen | email rỗng | submit | Lỗi email; không submit | FR-AUT-05 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-029 | LoginScreen | password rỗng | submit | Lỗi password; không submit | DC-AUT-07 | COND-AUT-034 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-030 | AuthScreen | controller state loading=true | tap submit liên tục | Không phát sinh submit mới | FR-AUT-05 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-031 | EditProfileScreen | tên toàn khoảng trắng | save | Lỗi tên; không mutation | FR-AUT-09, DC-AUT-01 | COND-AUT-037 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-032 | EditProfileScreen | email a@example.com | thử sửa email | Email không chỉnh sửa được | DC-AUT-10 | COND-AUT-038 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-033 | PasswordScreen | current_password rỗng; flag bật | submit | Lỗi current_password; không mutation | DC-AUT-08 | COND-AUT-042 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-034 | PasswordScreen | new password Abc1234; flag bật | submit | Lỗi độ dài; không mutation | DC-AUT-09 | COND-AUT-046 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-035 | PasswordScreen | confirmation khác password; flag bật | submit | Lỗi confirmation; không mutation | DC-AUT-06 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-036 | UserProfile | Nguyen Gia Linh | đọc initials | NL | FR-AUT-10 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-AUT-037 | ProfileScreen | provider giả lập FinMate Tester, tester@example.com | render | Hiển thị đúng tên và email | FR-AUT-10 | COND-AUT-036 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

## IT

| TC | IP frontend (số cuối) | Tiền điều kiện/dữ liệu | Bước | Expected | Yêu cầu | Condition | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|
| TC-IT-AUT-084 | 01–07 | đăng ký hợp lệ; HTTP success token-A | submit đăng ký | Payload đúng; lưu token; điều hướng home | FR-AUT-01 | COND-AUT-001 | PASS (phần UT/IT) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-085 | 01–04 | HTTP 422 email trùng | submit đăng ký | Hiển thị lỗi email; không tạo phiên | FR-AUT-01, BR-AUT-01 | COND-AUT-002 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-086 | 01–07 | login hợp lệ; HTTP success token-A | submit login | Lưu token-A; home; loading kết thúc | FR-AUT-05 | COND-AUT-031 | PASS (phần UT/IT) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-087 | 01–04 | HTTP 401 sai mật khẩu; chưa đăng nhập | submit login | Thông báo lỗi; không tạo phiên | BR-AUT-02 | COND-AUT-032 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-088 | 01–04 | HTTP 429 | submit login | Thông báo giới hạn; không tạo phiên | NFR-SEC-10 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-089 | 01–04 | Dio connection error | submit login | Thông báo kết nối; loading false; không tạo phiên | FR-AUT-05 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-090 | 06–07 | storage token-A | khởi động app | Khôi phục phiên; điều hướng home; chưa chứng minh token còn hiệu lực | NFR-SEC-11 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-091 | 07 | storage rỗng | đi route bảo vệ | Redirect welcome; không hiển thị dữ liệu bảo vệ | NFR-SEC-01 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-092 | 04,08 | session token-A | gọi GET /users/me | Authorization Bearer token-A | NFR-SEC-01 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-093 | 06–08 | session A; protected API trả 401 | gọi API | Xóa token RAM/storage; về public route | NFR-SEC-05/11 | COND-AUT-052 | PASS (phần UT/IT) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-094 | 05–09 | A có cache; logout 204; B login success | logout A rồi login B; mở các màn hình | Không hiển thị dữ liệu A; token B; cache tải lại | FR-AUT-11, NFR-SEC-02/11 | COND-AUT-051, COND-AUT-053 | PASS (phần UT/IT) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-095 | 05–09 | A có cache; protected API 401; B login success | gây 401 rồi login B; mở màn hình | Không hiển thị dữ liệu A; token B | NFR-SEC-02/11 | — | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-096 | 05,08 | request A bị trì hoãn; thiết lập B trước khi A trả 401 | hoàn thành response A | Phiên B không bị xóa bởi response A; kiểm chứng cách ly phiên | NFR-SEC-02/11 | — | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-097 | 01–04 | Google button; kiểm tra wiring; không dùng Google thật | tap Google; quan sát lời gọi | Xác định có đường tích hợp Google hay không; nếu thiếu wiring ghi NC-03 và Q-AUT-FE-01; không tuyên bố kiểm thử Google thật | FR-AUT-02/06 | COND-AUT-025, COND-AUT-026 | NOT RUN | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-098 | 10–14,17 | profile A; PATCH success tên mới; GET trả tên mới | edit/save rồi mở profile | Tên mới hiển thị; email giữ nguyên; GET được tải lại | FR-AUT-09/10 | COND-AUT-037, COND-AUT-038 | PASS (phần UT/IT) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-099 | 11–13 | PATCH trả 422 full_name | save | Lỗi đúng trường; không báo thành công; dữ liệu cũ giữ nguyên | FR-AUT-09, NFR-USA-02 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-100 | 15–16 | flag bật; current OldPass1, new NewPass1; PATCH success | submit đổi mật khẩu | Payload đúng; báo thành công; token hiện tại giữ; revoke phiên khác chỉ xác minh backend | FR-AUT-12, NFR-SEC-12 | COND-AUT-041, COND-AUT-045, COND-AUT-049 | PASS (phần UT/IT) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-101 | 15–16 | flag bật; PATCH trả 422 current_password | submit | Lỗi mật khẩu hiện tại; không báo thành công; phiên giữ nguyên | BR-AUT-05 | COND-AUT-043 | PASS (phần UT/IT) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-102 | 13–14 | GET /users/me envelope hợp lệ | repository.getProfile | Tên và email đúng | FR-AUT-10 | COND-AUT-036 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-103 | 13–14 | HTTP 200 success true, data rỗng | repository.getProfile | FormatException | FR-AUT-10 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-104 | 12–13 | name '  New Name  ' | repository.updateProfile | PATCH /users/me; payload chỉ full_name New Name | FR-AUT-09, DC-AUT-01/10 | COND-AUT-037, COND-AUT-038 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-105 | 16 | current OldPassword123!, new NewPassword456!, confirmation giống | repository.changePassword | PATCH /users/me/password; đúng chính xác ba trường và giá trị | FR-AUT-12 | COND-AUT-041, COND-AUT-045 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-AUT-106 | 06–07 | storage token; restore | render FinMateApp | Shell có Home, Analytics, Transactions, Categories, Profile | NFR-SEC-11 | — | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

## Điểm tích hợp frontend

| IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận |
|---|---|---|---|
| FE-AUT-IP01 | AuthScreen → AuthController | form fields, submit | loading, errors, bool |
| FE-AUT-IP02 | AuthController → AuthRepository | credentials | token, exception |
| FE-AUT-IP03 | AuthRepository → ApiClient | path, JSON | response envelope |
| FE-AUT-IP04 | ApiClient → HTTP adapter/backend | method, headers, body | status, JSON |
| FE-AUT-IP05 | AuthController → AppSession | token, clear | auth state |
| FE-AUT-IP06 | AppSession → TokenStorage | read/write/delete token | token, completion/error |
| FE-AUT-IP07 | AppSession → Router | auth state notification | redirect |
| FE-AUT-IP08 | ApiClient ↔ AppSession | token, 401 | Bearer header, clear |
| FE-AUT-IP09 | AuthController → providers | invalidate on logout | cache reset/reload |
| FE-AUT-IP10 | ProfileScreen → currentUserProvider | load profile | AsyncValue<UserProfile> |
| FE-AUT-IP11 | EditProfileScreen → mutation controller | full_name | loading, errors |
| FE-AUT-IP12 | Profile controller → repository | get/update | profile/error |
| FE-AUT-IP13 | ProfileRepository → ApiClient | GET/PATCH, JSON | envelope |
| FE-AUT-IP14 | ProfileRepository → UserProfile | data.user | typed model/error |
| FE-AUT-IP15 | PasswordScreen → PasswordMutationController | three password fields | loading/errors |
| FE-AUT-IP16 | Password controller → repository → ApiClient | PATCH password JSON | profile/error |
| FE-AUT-IP17 | ProfileMutationController → currentUserProvider | invalidate | reload profile |

## RTM frontend

Bảng TC trên là ánh xạ trực tiếp từng TC → yêu cầu/condition; bảng dưới tổng hợp theo FR. Bao phủ một phần ở cấp hệ thống vì mock HTTP và chưa thực thi.

| FR | TC (UT/IT, prefix TC-UT-AUT-/TC-IT-AUT-) | Phạm vi còn thiếu |
|---|---|---|
| FR-AUT-01 | UT 014,023–027; IT 084–085 | Backend thật; các biến thể biên đã có backend |
| FR-AUT-02/06 | IT 097 | Google thật và wiring; NC-03/04 cần xác minh |
| FR-AUT-03/04/07/08 | — | NC-03 chưa triển khai |
| FR-AUT-05 | UT 013,015–022,028–030; IT 086–093 | Backend thật; storage thiết bị |
| FR-AUT-09 | UT 031–032; IT 098–099,104 | Backend thật |
| FR-AUT-10 | UT 036–037; IT 098,102–103 | Backend thật |
| FR-AUT-11 | IT 094 | Revoke token thật ở backend |
| FR-AUT-12 | UT 033–035; IT 100–101,105 | Flag mặc định false; revoke phiên khác ở backend |

## Tái sử dụng script

home_profile_test.dart: UT 036 initials, UT 037 Profile shows real user; IT 102 strictly unwraps, IT 103 rejects malformed, IT 104/105 profile and password mutations (105 cần assertion equality toàn payload). foundation_test.dart: IT 106 authenticated shell has five destinations; IT 090 có thể dùng chung harness nhưng cần assertion redirect riêng. Không tính test layout/status bar/API URL là bao phủ nghiệp vụ AUT. Không đánh dấu PASS trước baseline.

## Nghi vấn và giới hạn

Q-AUT-FE-01: Google wiring/phạm vi bàn giao (097). Q-AUT-FE-02: cấu hình APK đổi mật khẩu (100; AppConfig mặc định false). Q-AUT-FE-03: chính sách khi storage.clear lỗi (020). Tất cả OPEN về phạm vi/chính sách; xem QA Log và kết quả thực thi. Rủi ro token rỗng 016; token hết hạn 090/093; cache 094/095; 401 muộn 096; submit liên tục 030 chỉ bao phủ UI, controller concurrency trực tiếp chưa bao phủ (NC-05); email sai 024. Không tạo defect trước khi xác nhận; đối chiếu DEF-AUT hiện có. Không lặp kiểm thử kiểu JSON number, giới hạn SMTP và race DB ở frontend (backend đã có TC); không suy diễn frontend PASS từ backend. Các biến thể ngoài tập đại diện NC-05; kiểm thử thiết bị/backend thật NC-04 nếu thiếu môi trường. Trạng thái thiết kế ban đầu NOT RUN; xem kết quả thực thi bên dưới. Thu thập evidence theo 11-test-cases.md; chạy baseline trước, không sửa expected hoặc sản phẩm để ép PASS.

## Test Double — phương pháp và giới hạn

Mock kiểm chứng tương tác (số lần gọi, đối số); Stub cung cấp response/exception định trước; Fake là triển khai nhẹ có trạng thái hoạt động (MemoryStorage); Spy ghi lại tương tác để assertion. Không thay thế chính SUT. HTTP interceptor trả response là Stub; assertion request là kiểm chứng tương tác, không mặc nhiên là mock framework.

| TC (prefix TC-) | Test Double | Mục đích / thành phần thật |
|---|---|---|
| UT-AUT-013–016 | Stub ApiClient + Spy request 013–014 | AuthRepository thật, ApiClient cô lập; UT |
| UT-AUT-017–020 | Fake TokenStorage; cấu hình ném lỗi 019–020 | AppSession thật; kiểm tra trạng thái phiên và ngoại lệ |
| UT-AUT-021–022 | Stub repository exception | Controller thật; lỗi validation và lỗi bất ngờ |
| UT-AUT-023–035,037 | Stub/Mock controller hoặc provider | Widget thật; kiểm tra validation, trạng thái và số lần submit |
| UT-AUT-036 | Không cần | UserProfile thật |
| IT-AUT-084–089,092–096,098–105 | HTTP Stub; Fake storage khi cần; Spy request | Các thành phần frontend thật; response, lỗi, header, cache và payload; không chứng minh backend thật |
| IT-AUT-090–091,106 | Fake storage, Stub HTTP khi cần | Session/router/shell thật |
| IT-AUT-097 | Mock dịch vụ Google, Stub ID Token nếu wiring tồn tại | Kiểm tra tương tác UI/controller/repository/API thật; nếu chưa có wiring, ghi NC-03, không tạo luồng giả để PASS |

### Google — điều kiện thực thi

TC-IT-AUT-097 kiểm chứng wiring trước. Nếu có, dùng ID Token giả cố định, xác minh dịch vụ được gọi và token được chuyển đúng API theo contract. Nếu không có, ghi NOT RUN/NC-03 và Q-AUT-FE-01; không giả lập chính chức năng chưa triển khai. Các biến thể token hết hạn, sai chữ ký, audience đã thiết kế backend (COND-AUT-027–029); không lặp frontend nếu không có logic riêng. Google thật và token thật dành cho ST hoặc tích hợp môi trường thật, không dùng tài khoản production. Không tạo thêm TC Google trước khi xác minh wiring.

## Kết quả thực thi AUT frontend — 25/12/2026

48 TC: 36 PASS đầy đủ, 7 PASS phần UT/IT (expected UI/ST còn mở), 3 FAIL, 1 OBSERVED, 1 NOT RUN. 47 TC thực thi/ánh xạ baseline. Runner 49 PASS, 3 FAIL trên 52 lượt. [CI #17](https://github.com/mpiceus/finmate/actions/runs/51701482979); build 5ad054d68866ccfb72bb2cb27faaf58eb16f9208. Giữ nguyên thống kê backend.

| TC | Yêu cầu | Condition | Kết quả | Defect/QA hoặc giới hạn |
|---|---|---|---|---|
| TC-UT-AUT-013 | FR-AUT-05, DC-AUT-04 | COND-AUT-031 | PASS | — |
| TC-UT-AUT-014 | FR-AUT-01, DC-AUT-01/04 | COND-AUT-001, COND-AUT-004 | PASS | — |
| TC-UT-AUT-015 | FR-AUT-05 | — | PASS | — |
| TC-UT-AUT-016 | FR-AUT-05, BR-AUT-02 | — | FAIL | DEF-AUT-006 |
| TC-UT-AUT-017 | NFR-SEC-11 | — | PASS | — |
| TC-UT-AUT-018 | NFR-SEC-01/11 | — | PASS | — |
| TC-UT-AUT-019 | NFR-SEC-11 | — | PASS | — |
| TC-UT-AUT-020 | NFR-SEC-11 | — | OBSERVED | Q-AUT-FE-03; RAM/storage vẫn có token |
| TC-UT-AUT-021 | NFR-USA-02 | COND-AUT-002 | PASS | — |
| TC-UT-AUT-022 | FR-AUT-05 | — | PASS | — |
| TC-UT-AUT-023 | FR-AUT-01, DC-AUT-01 | COND-AUT-009 | PASS | — |
| TC-UT-AUT-024 | FR-AUT-01, DC-AUT-02 | COND-AUT-015 | PASS | — |
| TC-UT-AUT-025 | DC-AUT-05 | COND-AUT-020 | PASS | — |
| TC-UT-AUT-026 | DC-AUT-05 | COND-AUT-017 | PASS | — |
| TC-UT-AUT-027 | DC-AUT-06 | COND-AUT-023 | PASS | — |
| TC-UT-AUT-028 | FR-AUT-05 | — | PASS | — |
| TC-UT-AUT-029 | DC-AUT-07 | COND-AUT-034 | PASS | — |
| TC-UT-AUT-030 | FR-AUT-05 | — | PASS | — |
| TC-UT-AUT-031 | FR-AUT-09, DC-AUT-01 | COND-AUT-037 | PASS | — |
| TC-UT-AUT-032 | DC-AUT-10 | COND-AUT-038 | PASS | — |
| TC-UT-AUT-033 | DC-AUT-08 | COND-AUT-042 | PASS | — |
| TC-UT-AUT-034 | DC-AUT-09 | COND-AUT-046 | PASS | — |
| TC-UT-AUT-035 | DC-AUT-06 | — | PASS | — |
| TC-UT-AUT-036 | FR-AUT-10 | — | PASS | — |
| TC-UT-AUT-037 | FR-AUT-10 | COND-AUT-036 | PASS | — |
| TC-IT-AUT-084 | FR-AUT-01 | COND-AUT-001 | PASS (phần UT/IT) | Payload đầy đủ PASS; route Home chuyển ST |
| TC-IT-AUT-085 | FR-AUT-01, BR-AUT-01 | COND-AUT-002 | PASS | — |
| TC-IT-AUT-086 | FR-AUT-05 | COND-AUT-031 | PASS (phần UT/IT) | Session PASS; route Home chuyển ST |
| TC-IT-AUT-087 | BR-AUT-02 | COND-AUT-032 | PASS | — |
| TC-IT-AUT-088 | NFR-SEC-10 | — | PASS | — |
| TC-IT-AUT-089 | FR-AUT-05 | — | PASS | — |
| TC-IT-AUT-090 | NFR-SEC-11 | — | PASS | — |
| TC-IT-AUT-091 | NFR-SEC-01 | — | PASS | — |
| TC-IT-AUT-092 | NFR-SEC-01 | — | PASS | — |
| TC-IT-AUT-093 | NFR-SEC-05/11 | COND-AUT-052 | PASS (phần UT/IT) | Clear RAM/storage PASS; redirect chuyển ST |
| TC-IT-AUT-094 | FR-AUT-11, NFR-SEC-02/11 | COND-AUT-051, COND-AUT-053 | PASS (phần UT/IT) | Profile B và bearer B PASS; các màn hình khác chuyển ST |
| TC-IT-AUT-095 | NFR-SEC-02/11 | — | FAIL | DEF-AUT-007 |
| TC-IT-AUT-096 | NFR-SEC-02/11 | — | FAIL | DEF-AUT-008 |
| TC-IT-AUT-097 | FR-AUT-02/06 | COND-AUT-025, COND-AUT-026 | NOT RUN | NC-03; Q-AUT-FE-01 |
| TC-IT-AUT-098 | FR-AUT-09/10 | COND-AUT-037, COND-AUT-038 | PASS (phần UT/IT) | Tên/email và 2 GET PASS; UI chuyển ST |
| TC-IT-AUT-099 | FR-AUT-09, NFR-USA-02 | — | PASS | — |
| TC-IT-AUT-100 | FR-AUT-12, NFR-SEC-12 | COND-AUT-041, COND-AUT-045, COND-AUT-049 | PASS (phần UT/IT) | Payload/token PASS; flag APK và thông báo UI chuyển ST; Q-AUT-FE-02 |
| TC-IT-AUT-101 | BR-AUT-05 | COND-AUT-043 | PASS (phần UT/IT) | Controller fieldErrors PASS; hiển thị UI chuyển ST |
| TC-IT-AUT-102 | FR-AUT-10 | COND-AUT-036 | PASS | — |
| TC-IT-AUT-103 | FR-AUT-10 | — | PASS | — |
| TC-IT-AUT-104 | FR-AUT-09, DC-AUT-01/10 | COND-AUT-037, COND-AUT-038 | PASS | — |
| TC-IT-AUT-105 | FR-AUT-12 | COND-AUT-041, COND-AUT-045 | PASS | Equality toàn payload đúng fixture PASS |
| TC-IT-AUT-106 | NFR-SEC-11 | — | PASS | — |

Không sửa sản phẩm. Google nút chỉ báo chưa cấu hình. Password widget chạy flag true; mutation IT không kiểm tra flag. 094 lần #14 lỗi harness, #15 PASS phần profile. Các ca một phần cần bổ sung assertion hoặc chuyển ST, không tuyên bố hoàn tất toàn bộ expected.

### Chốt phạm vi AUT frontend — CI #17

[CI #17](https://github.com/mpiceus/finmate/actions/runs/51701482979). 084/086/093: ST điều hướng sau đăng ký/login/401; 094: ST đổi tài khoản và kiểm tra các màn hình; 098: ST hiển thị hồ sơ sau lưu; 100/101: ST đổi mật khẩu, thông báo thành công/lỗi và cấu hình APK. Đây là các mục bàn giao ST theo TC nguồn, chưa cấp mã ST mới hoặc tuyên bố đã chạy ST. 105 PASS đầy đủ. Không thay đổi expected gốc; 7 ca chỉ PASS phần UT/IT. 097 NOT RUN NC-03; 020 OBSERVED. Không bổ sung script ngoài phạm vi đã chọn.
