# FinMate Authentication API (WBS 4.2.2) — báo cáo hoàn tất

Thời điểm: 22/10/2026 (Asia/Bangkok). Trạng thái: **hoàn tất; đã dừng trước User Profile, Accounts và Categories API**.

## Phạm vi đã triển khai

- Laravel Sanctum Personal Access Token cho API stateless.
- `POST /api/v1/auth/register`: đăng ký email/password, trả `201`.
- `POST /api/v1/auth/login`: đăng nhập email/password, trả `200`.
- `POST /api/v1/auth/google`: xác minh Google ID token tại backend và đăng nhập/tạo user, trả `200`.
- `POST /api/v1/auth/logout`: chỉ thu hồi Bearer token hiện tại, trả `204`.
- `GET /api/v1/auth/me`: trả user của Bearer token hiện tại, trả `200`.
- Ba endpoint cấp token có rate limit; hai endpoint riêng tư dùng `auth:sanctum`.
- Validation dùng Laravel Form Request; dữ liệu user dùng API Resource.
- Lỗi API được xử lý tập trung theo JSON envelope và không lộ stack trace.

Google login dùng `google/apiclient`. Production verifier kiểm tra ID token bằng `Google\Client::verifyIdToken()` và yêu cầu subject, email đã xác minh và audience cấu hình bởi `GOOGLE_CLIENT_ID`. Email đã tồn tại nhưng chưa liên kết Google trả `409`; hệ thống không tự liên kết tài khoản.

## Khởi tạo dữ liệu user

Việc tạo user, một tài khoản CASH và danh mục mặc định chạy trong cùng transaction:

- đúng một account `Tiền mặt`, loại `CASH`, số dư `0.00`, trạng thái `ACTIVE`;
- 57 danh mục mặc định theo cấu trúc cha/con trong Specification;
- `need_type` để `NULL` vì Specification chưa ánh xạ từng danh mục vào REQUIRED/ESSENTIAL/WANT;
- lỗi ở bất kỳ bước nào làm transaction rollback toàn bộ.

## Quy ước REST/API

Các endpoint Authentication giữ nguyên contract ưu tiên của Specification. Đây là các lệnh xác thực nên dùng `POST`; tài nguyên người dùng hiện tại dùng `GET`; logout thu hồi token thành công không có response body nên dùng `204`.

Response thành công có `success`, `data`, `message` khi có body. Lỗi dùng `success: false`, `message`, và `errors` cho lỗi validation. Các mã đã kiểm thử gồm `200`, `201`, `204`, `401`, `404`, `405`, `409`, `422`, `500`.

Các điểm cần áp dụng ở module tiếp theo:

- route theo danh từ số nhiều như `/api/v1/accounts` và `/api/v1/categories`;
- danh sách có pagination/filtering/sorting khi Specification cho phép;
- mọi truy vấn phải scope bằng user từ Bearer token;
- `DELETE /categories/{id}` trong Specification thực chất là soft delete nghiệp vụ. Giữ contract hiện tại, nhưng cần ghi rõ hành vi response trước khi triển khai;
- nếu thêm `/api/v1/users/me`, phải dùng lại cùng User Resource/service để tránh hai định dạng user.

## Kiểm thử và xác minh

Feature Tests chạy trên PostgreSQL local riêng tại `127.0.0.1:55432`, database `finmate_auth_test`. `tests/TestCase.php` từ chối chạy nếu target không đúng database test này.

- `php artisan test`: **13 passed, 85 assertions**.
- Kiểm thử gồm đăng ký, validation, email trùng, đăng nhập, Google login, ID token thiếu/không hợp lệ, email collision, transaction rollback, đúng một CASH, 57 danh mục, ownership của token, logout, route riêng tư, HTTP method sai và 404 JSON.
- Laravel Pint: đạt.
- `composer validate --no-check-publish`: đạt.
- `php artisan route:list --path=api/v1 --json`: đúng 5 route và middleware dự kiến.
- `php artisan migrate:status` trên kết nối Neon: baseline batch 1 và bốn migration Phase 1 batch 2 vẫn `Ran`. Lệnh này chỉ đọc.

Không có test ghi dữ liệu lên Neon. Không chạy migration mới, rollback, fresh, refresh, wipe hoặc DROP TABLE. Không commit, push hoặc deploy.

## Cấu hình trước khi dùng Google Login

Thiết lập `GOOGLE_CLIENT_ID` trong `.env` của từng môi trường bằng OAuth Web Client ID mà ứng dụng dùng làm audience. `.env`, `vendor/`, log và các mẫu file khóa/credentials đều đã được `.gitignore` loại trừ; `.env.example` chỉ chứa placeholder trống.

