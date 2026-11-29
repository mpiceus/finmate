# FINMATE — ĐẶC TẢ REST API, ĐỢT 1

**Phiên bản:** 0.2 — Bản thiết kế để triển khai Laravel theo WBS 4.2.2–4.2.4 và 4.2.6  
**Trạng thái:** Có thể triển khai các phần được đánh dấu `READY`; các điểm `NEEDS DECISION` phải được xác nhận trước khi Codex tự động triển khai.  
**Nguồn đối chiếu:** WBS (sheet WBS, dòng 45–54), Requirements (Business Requirements, Functional Requirements, Yêu cầu phi chức năng), `Nhóm 1_J05_App quản lý chi tiêu.docx`, `code-tạo-db-(v1).txt`.  
**Giới hạn:** Chưa xác minh được bản gốc `FinMate.drawio` trong các tệp được cung cấp; không tuyên bố đã kiểm tra sơ đồ này. Các đường dẫn API và response JSON dưới đây là **đề xuất thiết kế**, không phải nội dung đã được quy định nguyên văn trong nguồn.

## 1. Phạm vi và thứ tự WBS

| WBS | Hạng mục | Phụ thuộc WBS | Phạm vi đợt này |
|---|---|---|---|
| 4.2.1 | Xây dựng CSDL | 3.2.7, 4.1 | Schema 8 bảng đã có trên Neon; xác minh, không tạo lại |
| 4.2.2 | Xác thực và phân quyền | 3.3, 4.2.1 | READY: email/password, Sanctum |
| 4.2.3 | API quản lý người dùng | 4.2.2, 3.2.1 | READY: xem/sửa hồ sơ |
| 4.2.4 | API quản lý nguồn tiền | 4.2.1, 3.3, 3.2.2 | READY với các quy tắc xác nhận dưới đây |
| 4.2.6 | API quản lý danh mục | 4.2.1, 3.3, 3.2.4 | READY, làm song song nguồn tiền |
| 4.2.5 | API giao dịch | 4.2.4, 3.3, 3.2.3 | Chưa thuộc đợt 1; cần Categories để tạo Income/Expense |
| 4.2.7–4.2.9 | Budget, Goal, Reports | Theo WBS | Đợt sau |

**Không thuộc đợt 1:** API Banking, đồng bộ ngân hàng, phân loại tự động; các yêu cầu này ở mức Proposed/Low. Quyết định mới: chỉ triển khai Google social login (không Facebook/Apple). Cần migration bổ sung `google_id` unique nullable và đổi `password_hash` thành nullable; tuyệt đối không tự liên kết account chỉ dựa vào email.

## 2. Hợp đồng chung (đề xuất)

- Base path: `/api/v1`.
- Content-Type: `application/json`; Accept: `application/json`.
- Authentication: `Authorization: Bearer <token>`; chọn **Laravel Sanctum personal access token** từ hai phương án JWT/Sanctum mà TR-10 cho phép.
- Phản hồi thành công: `{ "success": true, "data": ..., "message": "..." }`; danh sách có `meta` nếu phân trang.
- Phản hồi lỗi: `{ "success": false, "message": "...", "errors": { "field": ["..."] } }` (`errors` có thể vắng mặt).
- HTTP: `200` thành công; `201` tạo mới; `204` logout/xóa nếu không trả body; `401` chưa xác thực; `403` không được phép; `404` tài nguyên không tồn tại/không thuộc user; `409` trùng hoặc xung đột nghiệp vụ; `422` validation; `500` lỗi không dự kiến.
- Tiền: PostgreSQL `numeric(15,2)`, JSON response biểu diễn dưới dạng **chuỗi thập phân** (ví dụ `"1250000.00"`) để tránh sai số float; request chấp nhận chuỗi thập phân hợp lệ. Mặc định VND là **giả định cần xác nhận** vì SQL không có cột `currency`.
- Tất cả dữ liệu thuộc người dùng phải scope theo `auth()->id()`; không tin `user_id` từ request. Không tiết lộ `password_hash` và token qua API hồ sơ.
- API được test trên local; Render/CD triển khai sau, không bắt buộc để bắt đầu.

## 3. Authentication — WBS 4.2.2 (READY)

### 3.1 POST `/auth/register`
**Nguồn:** FR-01-01, FR-01-02; TR-09, TR-10. **Auth:** public.

Request:
```json
{"full_name":"Nguyen Van A","email":"a@example.com","password":"StrongPass123!","password_confirmation":"StrongPass123!"}
```
Validation đề xuất: `full_name` required string max:100; `email` required email max:255 unique:users,email; `password` required string min:8 confirmed (quy tắc độ mạnh có thể chỉnh). Băm Bcrypt trước khi lưu `users.password_hash`; không lưu plaintext. Trả `201` với user và access token (đề xuất đăng ký tự đăng nhập):
```json
{"success":true,"data":{"user":{"user_id":1,"full_name":"Nguyen Van A","email":"a@example.com"},"token":"<sanctum-token>","token_type":"Bearer"},"message":"Đăng ký thành công"}
```
Tạo CASH mặc định **bắt buộc** trong cùng database transaction với việc tạo user: `account_name="Tiền mặt"`, `account_type="CASH"`, `initial_balance=0`, `status="ACTIVE"`. Nếu thao tác thất bại, rollback toàn bộ.

### 3.1a POST `/auth/google` — Google Sign-In
**Đề xuất thiết kế đã được người dùng chọn:** Flutter lấy Google ID token bằng Google Sign-In và gửi `{ "id_token": "..." }` đến Laravel. Backend **xác minh chữ ký, issuer, audience, expiration** của token với Google; lấy `sub` ổn định làm `users.google_id`; không tin email hay google_id do client tự khai. Nếu `google_id` tồn tại, đăng nhập; nếu chưa có, tạo user Google mới và CASH mặc định trong cùng DB transaction, sau đó phát Sanctum token. Nếu email trùng tài khoản password nhưng chưa liên kết Google, **không tự liên kết**, trả `409` kèm thông báo cần xác minh/liên kết qua luồng riêng. Không triển khai Facebook/Apple. Schema cần `google_id` unique nullable và `password_hash` nullable. Không lưu ID token Google vào database.

### 3.2 POST `/auth/login`
**Nguồn:** FR-01-06. **Auth:** public.

Request: `{ "email":"a@example.com", "password":"StrongPass123!" }`. Kiểm tra hash bằng `Hash::check`; lỗi thông tin đăng nhập trả `401` chung, không phân biệt email có tồn tại hay không. Thành công `200`, cấu trúc `data` như register. Rate limit đề xuất cho login/register.

### 3.3 POST `/auth/logout`
**Auth:** Sanctum. Hủy token hiện tại (`currentAccessToken()->delete()`), `204` không body. Đăng xuất các thiết bị khác không nằm trong đợt 1.

### 3.4 GET `/auth/me`
**Auth:** Sanctum. `200` trả `user_id`, `full_name`, `email`, `created_at`, `updated_at`, không có `password_hash`.

**Ghi chú Laravel bắt buộc:** Model `User` phải khai báo `$primaryKey='user_id'`, `getAuthPassword()` trả `password_hash` hoặc cấu hình tương đương; `full_name` thay vì `name`; `password_hash` thay vì `password`; sử dụng `HasApiTokens`. Sanctum cần bảng `personal_access_tokens` **chưa có trong SQL v1**, phải tạo migration bổ sung an toàn. Không chạy `migrate:fresh` trên Neon.

## 4. User profile — WBS 4.2.3 (READY)

### 4.1 GET `/users/me`
**Nguồn:** FR-01-07; BR-01. **Auth:** Sanctum. Trả hồ sơ người dùng hiện tại. Có thể alias `/auth/me` nhưng Codex phải giữ một nguồn logic duy nhất.

### 4.2 PATCH `/users/me`
Request: `{ "full_name":"Nguyen Van B" }`. Validation: `full_name` sometimes|required|string|max:100; `email` sometimes|required|email|max:255|unique ngoại trừ chính user. Chỉ cho phép `full_name`, `email`; không cho client sửa `user_id`, `password_hash`, timestamps. Trả `200` với hồ sơ mới. Thay đổi email có cần xác minh email hay không: **NEEDS DECISION** (không có trường `email_verified_at`).

**Không tự thêm:** đổi mật khẩu/quên mật khẩu, xóa tài khoản, avatar, phân quyền admin vì chưa có hợp đồng dữ liệu tương ứng trong SQL v1; nếu cần sẽ đặc tả sau.

## 5. Accounts — WBS 4.2.4 (READY với quyết định nghiệp vụ)

**Nguồn:** BR-02; FR-02-01..09; TR-08, TR-11. Bảng `accounts` có `account_id`, `user_id`, `account_name`, `account_type` (`CASH|REGULAR|SAVINGS`), `bank_name`, `bank_account_number`, `initial_balance`, `status` (`ACTIVE|INACTIVE`), `created_at`. **Không có `current_balance`**.

### 5.1 GET `/accounts`
Query đề xuất: `type=CASH|REGULAR|SAVINGS`, `status=ACTIVE|INACTIVE`, `page`, `per_page`. Chỉ liệt kê của user. Response item:
```json
{"account_id":12,"account_name":"BIDV","account_type":"REGULAR","bank_name":"BIDV","bank_account_number":"123456789","initial_balance":"500000.00","current_balance":"500000.00","status":"ACTIVE","created_at":"2026-10-22T10:00:00"}
```
`current_balance` là **trường tính toán API**, không phải cột SQL. Trước khi có giao dịch = initial_balance; sau đó = initial_balance + tổng INCOME COMPLETED đã đến hạn − tổng EXPENSE COMPLETED đã đến hạn + transfer vào − transfer ra. Không tính `CANCELLED` hay giao dịch tương lai. Chi tiết thời điểm thực thi phải đồng bộ với module Transactions sau.

### 5.2 GET `/accounts/{account_id}`
Chỉ lấy account thuộc user; không thuộc user => `404`.

### 5.3 POST `/accounts`
Request ví dụ:
```json
{"account_name":"BIDV","account_type":"REGULAR","bank_name":"BIDV","bank_account_number":"123456789","initial_balance":"500000.00"}
```
Validation theo schema: `account_name` required max:100; `account_type` required enum; `initial_balance` optional numeric >=0, max 13 chữ số phần nguyên và 2 thập phân; `bank_name` nullable max:100; `bank_account_number` nullable max:50. Đề xuất nghiệp vụ: REGULAR/SAVINGS yêu cầu cả bank_name + bank_account_number; CASH không có hai trường ngân hàng. `user_id` từ token, status mặc định ACTIVE. `201` trả account.

**Bất biến ứng dụng cần triển khai:** CASH được tạo tự động khi đăng ký/Google sign-in lần đầu, `POST /accounts` **từ chối** `account_type=CASH`; tối đa **một CASH/user** (FR-02-01); tránh trùng cặp `bank_name + bank_account_number` trong cùng user (FR-02-05). SQL v1 chưa có unique constraint tương ứng; cần quyết định bổ sung unique index hoặc khóa phù hợp để tránh race condition.

### 5.4 PATCH `/accounts/{account_id}`
Cho phép sửa `account_name`, `bank_name`, `bank_account_number`, `status`; **không tự ý cho sửa `initial_balance` khi đã có giao dịch** vì có thể làm sai lịch sử. Đề xuất: nếu chưa có giao dịch, cho phép chỉnh `initial_balance`; nếu đã có giao dịch, trả `409` và yêu cầu nghiệp vụ điều chỉnh số dư riêng (chưa thiết kế). Không cho đổi `account_type` sau khi tạo nếu chưa xác nhận.

### 5.5 GET `/accounts/summary`
`200`:
```json
{"success":true,"data":{"total_balance":"1250000.00","cash_balance":"250000.00","bank_balance":"1000000.00","accounts_count":3}}
```
**NEEDS DECISION:** `bank_balance` có bao gồm SAVINGS hay không (đề xuất có); có tính account INACTIVE vào tổng tài sản hay không (đề xuất có nếu còn số dư). FR-02-08 yêu cầu tổng bank + cash, không quy định cụ thể trường hợp inactive.

### 5.6 Vô hiệu hóa thay cho DELETE
`PATCH /accounts/{id}` với `{ "status":"INACTIVE" }` là lựa chọn an toàn theo schema. **Không đặc tả DELETE vật lý** vì có FK từ transactions, recurring_schedules, goal_contributions; chưa có chính sách xóa nguồn tiền. Đề xuất chỉ cho vô hiệu hóa khi không làm hỏng lịch giao dịch còn hoạt động, cần thống nhất khi xây module lịch.

## 6. Categories — WBS 4.2.6 (READY)

**Nguồn:** BR-03; FR-03-01..11; TR-15. SQL: `category_id`, `user_id`, `category_name`, `category_type` (`INCOME|EXPENSE`), `icon`, `need_type` (`REQUIRED|ESSENTIAL|WANT` hoặc NULL **sau migration được duyệt**; SQL v1 chỉ `ESSENTIAL|WANT`), `status` (`ACTIVE|INACTIVE`), `parent_category_id` (nullable, self-FK).

| Method | Endpoint | Mô tả | Response |
|---|---|---|---|
| GET | `/categories` | Danh sách, filter `type`, `status`, `parent_id`; tùy chọn `tree=true` | 200 |
| GET | `/categories/{category_id}` | Chi tiết danh mục thuộc user | 200/404 |
| POST | `/categories` | Tạo danh mục cha/con | 201/422 |
| PATCH | `/categories/{category_id}` | Sửa tên, icon, need_type, parent_category_id | 200/422 |
| DELETE | `/categories/{category_id}` | **Soft delete nghiệp vụ:** cập nhật status=INACTIVE, không xóa row | 204/409 |

POST example:
```json
{"category_name":"Ăn uống","category_type":"EXPENSE","icon":"restaurant","need_type":"ESSENTIAL","parent_category_id":null}
```
Validation: `category_name` required max:100; `category_type` enum; `icon` nullable max:100; `need_type` nullable enum; `parent_category_id` nullable integer phải thuộc cùng user. Danh mục cha và con phải cùng `category_type`; không cho self-parent hoặc chu trình nhiều cấp (kiểm tra service; SQL chỉ chặn self-parent). Chỉ cho phép chọn ACTIVE khi tạo giao dịch mới. Với DELETE: đặt `INACTIVE`, giữ lịch sử và FK nguyên vẹn. Nếu danh mục có con ACTIVE, **NEEDS DECISION**: chặn xóa hoặc cascade INACTIVE; đề xuất chặn `409` để không có thay đổi ngầm.

**FR-03-01:** người dùng đã yêu cầu danh mục mặc định. Bộ danh mục đề xuất (không phải SQL v1):

| Loại | Danh mục cha | Danh mục con gợi ý |
|---|---|---|
| EXPENSE | Ăn uống | Đi chợ, Ăn ngoài, Cà phê/đồ uống |
| EXPENSE | Mua sắm | Quần áo, Đồ gia dụng, Mỹ phẩm, Khác |
| EXPENSE | Nhà ở | Tiền thuê nhà, Điện, Nước, Phí dịch vụ |
| EXPENSE | Đi lại | Taxi/Grab, Xe buýt, Tàu xe |
| EXPENSE | Phương tiện giao thông | Xăng xe, Sửa chữa/bảo dưỡng, Gửi xe, Đăng kiểm/bảo hiểm xe |
| EXPENSE | Giải trí | Xem phim, Du lịch, Trò chơi, Sở thích |
| EXPENSE | Liên lạc & máy tính | Điện thoại, Internet, Phần mềm/dịch vụ số, Thiết bị |
| EXPENSE | Sức khỏe | Khám chữa bệnh, Thuốc, Chăm sóc sức khỏe |
| EXPENSE | Giáo dục | Học phí, Sách/tài liệu, Khóa học |
| EXPENSE | Tài chính | Phí ngân hàng, Lãi vay, Bảo hiểm, Đầu tư (dòng tiền ra) |
| EXPENSE | Khác | Chi phí khác |
| INCOME | Thu nhập | Lương, Thưởng, Làm thêm, Kinh doanh, Quà tặng, Lãi tiết kiệm, Lợi nhuận đầu tư, Thu nhập khác |

Danh mục cha/con là các hàng `categories` riêng; mọi hàng đều gắn `user_id` của user vừa đăng ký, không dùng chung ID giữa người dùng. Seeder phải **idempotent** (không tạo trùng khi chạy lại). `need_type` cho EXPENSE là mặc định gợi ý và người dùng có quyền chỉnh; INCOME để NULL. **Không tự gán tính chất cố định theo danh mục cha** vì tiền thuê nhà và đồ trang trí cùng nhóm Nhà ở nhưng khác tính chất.

**FR-03-05:** ba mức `REQUIRED` (bắt buộc), `ESSENTIAL` (cần thiết), `WANT` (mong muốn). Cần migration thay CHECK của `categories.need_type` trước khi API chấp nhận `REQUIRED`.

## 7. Recurring Schedules, Budget và Saving Goals

### 7.1 Recurring Schedules — IMPLEMENTED

Thiết kế chi tiết nằm tại `backend/docs/recurring-schedules-confirmation-design.md`; hợp đồng API tại `backend/docs/api/recurring-schedules-api-design.md`.

- Recurring Schedule chỉ là dự báo/nhắc việc. Backend **không tự sinh transaction**, không giữ trước tiền và không trừ số dư khi user chưa xác nhận.
- Hỗ trợ `INCOME`, `EXPENSE` với tần suất `DAILY`, `WEEKLY`, `MONTHLY`, `YEARLY`. Phép lặp dùng ngày neo ban đầu; ngày 29/30/31 được kẹp vào ngày cuối tháng mà không làm trôi các kỳ sau.
- Mỗi kỳ được lưu trong `recurring_occurrences` với snapshot của schedule. Trạng thái lưu là `PENDING`, `CONFIRMED`, `SKIPPED` hoặc trạng thái nội bộ `SUPPRESSED`; `UPCOMING`, `DUE`, `OVERDUE` được suy ra theo `Asia/Ho_Chi_Minh`.
- Việc materialize có kiểm soát bắt kịp toàn bộ backlog quá hạn và tạo trước 30 ngày. `GET /recurring-forecasts` chỉ đọc; các kỳ chưa lưu được tính tạm trong bộ nhớ.
- Khi user xác nhận một kỳ, backend tạo transaction thực tế qua `TransactionService` trong cùng database transaction. Thiếu số dư trả `409`, không tạo transaction và kỳ vẫn chờ.
- Xác nhận lại cùng payload là idempotent và trả `200`; payload khác với transaction đã xác nhận trả `409`. Partial unique index bảo đảm tối đa một transaction `COMPLETED` cho mỗi occurrence.
- `SKIPPED` không ảnh hưởng ledger và có thể mở lại. Transaction xác nhận bị hủy khiến occurrence trở lại `PENDING`, giữ transaction `CANCELLED` để audit và cho phép xác nhận lại.
- Pause giữ các kỳ đã đến hạn và lịch sử; các kỳ `PENDING` tương lai trong khoảng pause chuyển thành `SUPPRESSED`. Resume không backfill khoảng pause.
- Các kỳ chưa xác nhận không tham gia `current_balance` hoặc `assertNonNegativeTimeline()`. Forecast bắt đầu từ current balance, cộng/trừ transaction `COMPLETED` trong tương lai và occurrence `PENDING`, đồng thời loại `CONFIRMED`, `SKIPPED`, `SUPPRESSED` để tránh tính trùng.

Các endpoint dưới `/api/v1`, đều dùng Sanctum:

| Method | Endpoint | Chức năng |
|---|---|---|
| GET, POST | `/recurring-schedules` | Danh sách/tạo lịch |
| GET, PATCH | `/recurring-schedules/{id}` | Chi tiết/cập nhật lịch |
| POST | `/recurring-schedules/{id}/pause` | Tạm dừng |
| POST | `/recurring-schedules/{id}/resume` | Tiếp tục |
| GET | `/recurring-occurrences` | Danh sách kỳ, gồm backlog quá hạn |
| POST | `/recurring-occurrences/materialization` | Materialize backlog và cửa sổ 30 ngày |
| GET | `/recurring-occurrences/{id}` | Chi tiết kỳ |
| POST | `/recurring-occurrences/{id}/confirmation` | Xác nhận và tạo transaction |
| POST | `/recurring-occurrences/{id}/skip` | Bỏ qua một kỳ |
| POST | `/recurring-occurrences/{id}/reopen` | Mở lại kỳ đã bỏ qua |
| GET | `/recurring-forecasts` | Dự báo dòng tiền 30 ngày, read-only |

Migration bổ sung `recurring_occurrences`, `recurring_schedule_pauses`, `recurring_schedules.revision` và `transactions.recurring_occurrence_id`. Migration này chỉ được chạy trên PostgreSQL test trong quá trình triển khai; chưa chạy trên Neon.

### 7.2 Budget và Saving Goals — quyết định thiết kế

- Mỗi user có một Budget tổng cho mỗi tháng; Phase 1 không có Budget theo category. Chỉ `EXPENSE COMPLETED` tính vào actual spent; vượt Budget chỉ cảnh báo.
- Saving Goal không tự tạo EXPENSE và không tự trừ account.

Các công thức sản phẩm cần được giữ nhưng còn cần chốt định nghĩa đầu vào chi tiết:

- `Flexible Budget = Total Budget - Fixed Expenses`.
- `Daily Budget Limit = Flexible Budget / số ngày tương ứng`.
- `Daily Goal Rate = số tiền mục tiêu còn thiếu / số ngày còn lại`.
- Daily Capacity kết hợp thu nhập dự kiến/ngày, fixed expenses/ngày, budget/ngày và nghĩa vụ tiết kiệm của các goal khác; không được trừ lặp fixed expense hoặc saving obligation.

## 8. Kiểm thử chấp nhận tối thiểu để giao Codex

- AUTH-01: register hợp lệ tạo users.password_hash bằng Bcrypt, không lưu password thô.
- AUTH-02: email trùng => 422; login sai => 401; logout token cũ => 401.
- AUTH-03: route private thiếu Bearer => 401.
- USER-01: người dùng chỉ đọc/sửa chính mình; `user_id` trong payload bị từ chối hoặc bỏ qua an toàn.
- ACC-01: tạo CASH đầu tiên thành công; CASH thứ hai cùng user bị từ chối; user khác vẫn tạo CASH được.
- ACC-02: tài khoản cùng bank_name + bank_account_number trong một user bị từ chối; cùng số ở bank khác hợp lệ.
- ACC-03: user A không thể GET/PATCH account user B (`404`).
- ACC-04: số dư ban đầu và tổng tài sản chính xác trước khi có giao dịch; numeric không bị lỗi float.
- CAT-01: tạo cha/con hợp lệ; parent của user khác bị từ chối.
- CAT-02: parent khác loại INCOME/EXPENSE bị từ chối; không cho chu trình.
- CAT-03: DELETE chuyển INACTIVE, không xóa vật lý; lịch sử FK còn nguyên.
- CAT-04: user A không thể đọc/sửa/xóa category của user B.

**Môi trường test:** dùng PostgreSQL test DB riêng hoặc ephemeral database; tuyệt đối không chạy `migrate:fresh`/test reset trên Neon đang chứa schema của dự án.

## 9. Các quyết định phải chốt trước khi Codex triển khai đầy đủ

1. **ĐÃ CHỐT:** CASH tạo khi đăng ký/Google sign-in lần đầu, mặc định 0; không tạo CASH thủ công.
2. **ĐÃ CHỐT:** email/password + Google; bỏ Facebook/Apple. Cần migration Google ID và nullable password hash; luồng liên kết tài khoản trùng email vẫn cần thiết kế riêng.
3. Accounts: có bắt buộc `bank_name` và `bank_account_number` với REGULAR/SAVINGS? Quy tắc unique có cần normalize tên ngân hàng?
4. Accounts: tổng tài sản có bao gồm account INACTIVE không? Cho phép chỉnh `initial_balance` khi nào?
5. **ĐÃ CHỐT VỀ PHẠM VI:** seed danh mục theo bảng gợi ý, ba mức REQUIRED/ESSENTIAL/WANT; **CẦN XÁC NHẬN** tên danh mục cuối cùng và cách xử lý xóa cha còn con ACTIVE.
6. User: thay đổi email có cần xác minh? Có đưa change password vào đợt 1 không?

**Nguyên tắc:** các câu hỏi trên không ngăn Codex xây dựng skeleton, model, controller, routes và các endpoint không phụ thuộc quyết định. Không được tự đổi schema để “giải quyết” những điểm này.

## 10. Hướng dẫn triển khai Laravel cho Codex

- Xây dựng theo thứ tự: `User` + Sanctum → `AuthController` → `UserController` → `Account` + service số dư → `Category` + service cây danh mục.
- Định nghĩa Eloquent primary key đúng: `user_id`, `account_id`, `category_id`; bảng SQL v1 dùng `GENERATED ALWAYS AS IDENTITY` và không phải mọi bảng đều có `updated_at`.
- `User` dùng `full_name`, `password_hash`, `created_at`, `updated_at`; `Account` chỉ có `created_at`; `Category` không có timestamp; cấu hình `$timestamps` đúng theo từng model.
- `Auth::user()` và policy/query scope để cách ly user. Không nhận user_id từ Flutter.
- Không tạo lại các bảng có sẵn, không chạy `migrate:fresh`/`migrate:refresh` trên Neon. Chỉ tạo migration bổ sung có kiểm soát (ví dụ Sanctum).
- Tách request validation khỏi controllers; viết Feature Tests trước khi nối Flutter; giữ business logic tính số dư trong service dùng chung cho Transactions tương lai.
- Ghi rõ mọi `NEEDS DECISION` thành TODO, không âm thầm tự quyết.

## 11. Kế hoạch migration an toàn (bổ sung sau quyết định 2026-10-22)

- Migration 1: thêm `users.google_id VARCHAR(255) NULL UNIQUE`; đổi `users.password_hash` thành nullable. Không sửa hoặc xóa người dùng hiện có.
- Migration 2: `ALTER TABLE categories DROP CONSTRAINT categories_need_type_check;` rồi tạo lại CHECK chấp nhận `REQUIRED`, `ESSENTIAL`, `WANT` (hoặc NULL). Kiểm tra tên constraint thực tế trên Neon trước khi chạy.
- Migration 3 (khuyến nghị): partial unique index `accounts(user_id) WHERE account_type='CASH'`, sau khi kiểm tra không có CASH trùng.
- Chạy `php artisan migrate` **chỉ sau khi baseline Laravel migration đã được đối chiếu với schema Neon**. Tuyệt đối không dùng `migrate:fresh`/`refresh` để áp dụng thay đổi.
- Test case bổ sung: Google token sai audience/issuer/expired bị từ chối; email trùng account chưa liên kết không auto-merge; Google signup sinh CASH=0 và categories seed đúng một lần; `POST /accounts` tạo CASH bị từ chối; REQUIRED được DB chấp nhận.
