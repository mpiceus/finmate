# FinMate Phase 1 migration — kết quả áp dụng Neon

Thời điểm: 22/10/2026 (Asia/Bangkok). Trạng thái: **thành công; đã dừng trước khi code API**.

## Target đã xác minh

- Neon project: `wild-bird-81668420`
- Branch: `br-super-bonus-azflh25s`
- Primary endpoint: `ep-frosty-lake-azuh18mr`
- Database / role / schema: `neondb` / `neondb_owner` / `public`
- PostgreSQL 18.6, compute mode primary

Tên endpoint không chứa nhãn development và `.env` không có metadata môi trường riêng. Target trên là target đã cấu hình và đã được dùng xuyên suốt quá trình chuẩn bị/review migration. Không có Neon API key để kiểm tra hoặc tạo branch snapshot trên Control Plane.

## Backup trước migration

Đã tạo logical SQL backup nhất quán bằng PDO trong transaction `REPEATABLE READ READ ONLY`, nằm ngoài Git:

- SQL: `D:\finmate\.migration-test\backups\finmate-neon-pre-phase1-20261022T042946Z.sql`
- Manifest: `D:\finmate\.migration-test\backups\finmate-neon-pre-phase1-20261022T042946Z.json`
- SHA-256: `1bd950f5ac2010e329f4c6ad87612059afcaf405e1dc1b5008fef1cdf974f2e1`
- Kích thước: 17.894 byte

Backup gồm DDL v1, dữ liệu của cả 8 bảng và trạng thái 8 identity sequence. Đã restore thành công vào PostgreSQL 18.6 local, xác minh 8 bảng, 68 cột và row count từng bảng khớp nguồn. Tại thời điểm backup, cả 8 bảng nghiệp vụ đều có 0 dòng. Database restore local được giữ lại để đối chiếu.

`pg_dump` qua tiến trình con không xác thực được với endpoint, nên các file `.dump` 0 byte không được coi là backup. Backup đã xác minh ở trên là file `.sql` tạo qua chính kết nối PDO hoạt động của Laravel.

## Preflight và áp dụng

Preflight cuối trước ghi:

- `php artisan finmate:baseline`: schema v1 khớp, preview không ghi.
- `php artisan finmate:migration-check`: không có user có nhiều CASH; không có thay đổi.

Áp dụng tuần tự:

1. `php artisan finmate:baseline --apply` thành công, ghi baseline ở batch 1; không tạo/ALTER/xóa 8 bảng nghiệp vụ.
2. `php artisan migrate:status` xác nhận baseline Ran và đúng 4 migration còn Pending.
3. `php artisan migrate --force` chạy thành công cả 4 migration bổ sung ở batch 2.

Không chạy fresh, refresh, rollback, reset, wipe hoặc DROP TABLE. Không có lỗi cần rollback.

## Xác minh sau migration

- Batch 1: `2026_10_22_000000_create_finmate_v1_baseline`.
- Batch 2: Google identity, mở rộng category need type, unique CASH/user và personal access tokens.
- Public có 10 bảng: 8 bảng nghiệp vụ + `migrations` + `personal_access_tokens`.
- `users.google_id`: VARCHAR(255), nullable, unique.
- `users.password_hash`: nullable.
- `categories_need_type_check`: chấp nhận REQUIRED, ESSENTIAL, WANT hoặc NULL.
- `accounts_one_cash_per_user`: unique partial index cho account_type CASH.
- `personal_access_tokens`: 10 cột, PK/unique/index cần thiết có đủ, hiện có 0 dòng.
- 8 bảng nghiệp vụ vẫn có 0 dòng; không có user trùng CASH.

Xác minh schema/dữ liệu được chạy trong transaction `REPEATABLE READ READ ONLY`. Snapshot đầy đủ: `neon-schema-phase1-applied.json`. Kết quả rút gọn: `phase1-application-result.json`.

PHP lint các script vận hành đạt. Chưa commit/push và chưa bắt đầu code API.
