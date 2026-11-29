# Authentication API — handoff đã hoàn tất

> Authentication WBS 4.2.2 đã hoàn tất ngày 22/10/2026. Kết quả cuối nằm tại `docs/authentication-phase1-report.md`; nội dung bên dưới được giữ lại làm lịch sử handoff.

Thời điểm dừng: 22/10/2026 (Asia/Bangkok).

## Đã hoàn thành

- Xác nhận Git repository: `D:\finmate\finmate`; Backend: `D:\finmate\finmate\backend`.
- Xác nhận Neon migrations vẫn đầy đủ: baseline batch 1 và bốn migration Phase 1 batch 2 đều `Ran`.
- Đã đọc `FinMate_API_Spec_Phase1.md` và chọn cách triển khai:
  - Laravel Sanctum personal access tokens cho Flutter/mobile API.
  - Google API Client chính thức để xác minh ID token tại backend (`signature`, `aud`, `iss`, `exp`).
  - Không chạy `artisan install:api` vì bảng `personal_access_tokens` đã tồn tại từ migration được review.
- Đã thêm dependency vào `composer.json`/`composer.lock`:
  - `laravel/sanctum` v4.3.3
  - `google/apiclient` v2.20.1
- Package đã được tải và Composer nhận diện bằng `composer show`.

## Chưa thực hiện

- Chưa tạo/chỉnh controller, request, service, model, route hoặc cấu hình Authentication.
- Chưa thêm `GOOGLE_CLIENT_ID` vào `.env.example`.
- Chưa viết Feature Tests.
- Chưa chạy test Authentication.
- Chưa ghi dữ liệu thử nghiệm vào Neon.
- Chưa commit, push hoặc deploy.

## Điểm tiếp tục

1. Chạy `composer validate` và xác nhận autoload/package discovery.
2. Cấu hình `routes/api.php` với prefix `/api/v1`, middleware JSON và `auth:sanctum`.
3. Sửa model `User` cho schema thực: `user_id`, `full_name`, `password_hash`, `google_id`, `HasApiTokens`, timestamps và auth password.
4. Tạo model `Account`, `Category`; tạo service provisioning user+CASH+danh mục mặc định trong một DB transaction và idempotent.
5. Tạo Google token verifier có interface để mock trong Feature Tests; production implementation dùng `Google\Client::verifyIdToken()` và kiểm tra claims bắt buộc.
6. Tạo validation requests/controllers cho register, login, Google login, logout, me; giữ response envelope theo spec.
7. Dùng PostgreSQL local `127.0.0.1:55432` và database test riêng. Không dùng Neon trong test.
8. Viết Feature Tests cho success, validation, invalid token, email collision không auto-link, transaction rollback, đúng một CASH, default categories, protected routes và logout token.

## Quyết định dữ liệu cần giữ

Specification liệt kê tên danh mục mặc định nhưng không gán `need_type` cụ thể cho từng danh mục EXPENSE. Khi tiếp tục, để tránh tự suy diễn nghiệp vụ, tạo các danh mục mặc định với `need_type = NULL`; INCOME cũng NULL. Người dùng có thể phân loại REQUIRED/ESSENTIAL/WANT sau. Cấu trúc cha/con và tên phải đúng bảng trong specification.

Không tiếp tục sang User Profile, Accounts hoặc Categories API sau khi hoàn tất Authentication; dừng để báo cáo theo yêu cầu.
