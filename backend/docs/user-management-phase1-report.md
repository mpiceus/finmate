# FinMate User Management (WBS 4.2.3) — báo cáo hoàn tất

Thời điểm: 22/10/2026 (Asia/Bangkok). Trạng thái: **hoàn tất phần User Profile đã đủ quyết định; đã dừng trước Accounts, Categories và Transactions**.

## API đã triển khai

- `GET /api/v1/users/me`: lấy hồ sơ của user sở hữu Sanctum Bearer token, trả `200`.
- `PATCH /api/v1/users/me`: cập nhật `full_name` của chính user, trả `200`.
- `GET /api/v1/auth/me` tiếp tục được hỗ trợ như alias và gọi cùng `UserController@show`.

Cả hai route `/users/me` dùng middleware `auth:sanctum`. API không nhận `user_id` từ client và không có route cập nhật theo ID, vì vậy không thể chọn profile của người khác để sửa.

Response tiếp tục dùng JSON envelope `success`, `data`, `message`. Dữ liệu profile dùng lại `UserResource` đã có từ Authentication, gồm `user_id`, `full_name`, `email`, `created_at`, `updated_at`; không trả `google_id` hoặc `password_hash`.

## Validation và trường được phép cập nhật

`UpdateProfileRequest` trim `full_name` và áp dụng `sometimes|required|string|max:100`. Controller chỉ lấy `full_name` từ validated data.

Các trường sau bị từ chối bằng validation `422`: `user_id`, `email`, `google_id`, `password_hash`, `created_at`, `updated_at`.

Specification đánh dấu thay đổi email là **NEEDS DECISION** vì schema không có `email_verified_at` và chưa xác định luồng xác minh địa chỉ mới. Vì vậy WBS này chưa mở cập nhật email; không có thay đổi schema để tự giải quyết điểm chưa rõ. Khi có quyết định sản phẩm, có thể mở validation email trong cùng Form Request mà không đổi contract route.

Không bổ sung đổi mật khẩu, quên mật khẩu, xóa tài khoản, avatar hoặc quyền admin vì không thuộc contract Phase 1.

## Kiểm thử

Feature Tests chạy trên PostgreSQL local riêng `127.0.0.1:55432/finmate_auth_test`. Guard trong `tests/TestCase.php` tiếp tục từ chối mọi database target khác.

- Toàn bộ suite: **18 passed, 130 assertions**.
- User Profile: GET route chuẩn và alias, PATCH `full_name`, trim dữ liệu, ownership, validation trường bảo vệ, request không có token, Bearer token sai và HTTP methods không được hỗ trợ.
- Authentication regression suite tiếp tục đạt, bao gồm Google ID token verifier hiện có.
- Laravel Pint: đạt.
- Route list xác nhận đúng `GET|HEAD` và `PATCH` cho `/api/v1/users/me`, cùng middleware `auth:sanctum`.

Không cấu hình giả hoặc bỏ qua Google token verification. Không chạy test trên Neon, không sửa schema, không tạo/chạy migration, không commit, push hoặc deploy.

