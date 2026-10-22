# FinMate — báo cáo migrations

Ngày: 22/10/2026. Phần chuẩn bị trong tài liệu này đã được review; baseline và bốn migration Phase 1 đã áp dụng thành công lên Neon. Xem `phase1-application-report.md` để biết target, backup và kết quả hậu kiểm. Chưa code API.

## 1. Nguồn và kết quả đối chiếu

- SQL gốc: `D:\code-tạo-db-(v1).txt`, đã lưu nguyên bản tại `database/baseline/source-v1.sql`.
- SHA-256 SQL gốc: `3E4E04990E0AD55D94AE8F210B36E341AAC67344AF2C23969E7FEA16BEC18878`.
- Đặc tả: `D:\QLDACNTT\FinMate_API_Spec_Phase1.md`, bản review trong thư mục này.
- Đã import độc lập SQL gốc vào PostgreSQL **18.6 local**, lấy metadata làm `database/baseline/expected-v1.json`, rồi so sánh với metadata Neon. Không dùng snapshot Neon làm nguồn sinh schema.

**Kết quả: không có sai khác trong metadata schema được kiểm tra.**

| Bảng | Cột | PK/FK/UNIQUE/CHECK | Index |
|---|---:|---:|---:|
| accounts | 9 | 5 | 1 |
| budgets | 8 | 6 | 1 |
| categories | 8 | 7 | 1 |
| goal_contributions | 6 | 4 | 1 |
| recurring_schedules | 11 | 8 | 1 |
| saving_goals | 8 | 5 | 1 |
| transactions | 12 | 9 | 1 |
| users | 6 | 2 | 2 |
| Tổng | 68 | 46 | 9 |

Đối chiếu gồm tên/thứ tự cột, kiểu và độ dài/precision/scale, NULL/default, GENERATED ALWAYS AS IDENTITY, định nghĩa/tên/trạng thái constraint và hành vi FK, index, cấu hình/ownership của 8 sequence, trigger, application function, view, extension và RLS. Không phát hiện application trigger/function/view/policy. Các constraint NOT NULL mà PostgreSQL 18 ghi riêng trong catalog cũng được đối chiếu, nhưng không cộng vào cột 46 phía trên.

Không so sánh chủ sở hữu bảng/quyền role, thiết lập cấp database/collation của môi trường, dữ liệu nghiệp vụ hoặc giá trị hiện tại của sequence: đây là khác biệt triển khai và dữ liệu, không phải DDL v1. Không sao chép các giá trị sequence từ Neon.

Trạng thái Laravel trên Neon: **chưa có `public.migrations`**; `php artisan migrate:status` báo `Migration table not found`. Điều này chỉ xác nhận lịch sử Laravel hiện tại, không suy luận lịch sử thao tác SQL thủ công. Snapshot cuối `neon-schema-after.json` khớp toàn bộ metadata và lịch sử với `neon-schema-before.json` (chỉ khác thời điểm chụp), xác nhận không có thay đổi schema trong phiên chuẩn bị này.

## 2. Baseline

`2026_10_22_000000_create_finmate_v1_baseline.php` chạy 37 câu DDL schema trích từ SQL v1, lưu tại `database/baseline/v1.sql`. Không chạy các SET session trong dump, không đổi owner, không import dữ liệu.

Giữ nguyên 8 bảng, bigint GENERATED ALWAYS, numeric(15,2), timestamp without time zone, tên CHECK/FK/PK/UNIQUE và sequence. Baseline không dùng `hasTable()` để bỏ qua xung đột.

Ba migration mặc định Laravel được chuyển nguyên bản sang `database/legacy-laravel/`, ngoài đường dẫn Laravel tự quét. Migration users mặc định xung đột `users.user_id`; các bảng sessions/cache/jobs không nằm trong schema v1 hoặc yêu cầu migration Phase 1 nên không tự thêm. Các file cấu hình runtime chưa được sửa: giai đoạn API cần chọn session/cache/queue driver phù hợp hoặc thiết kế bảng hỗ trợ riêng.

Baseline là mốc cố định: `down()` luôn từ chối để tránh xóa bảng nghiệp vụ, kể cả trên database dựng mới. Không dùng rollback/reset để xóa baseline.

## 3. Ghi nhận baseline trên Neon hiện hữu

`php artisan finmate:baseline` mặc định **chỉ đọc**: transaction REPEATABLE READ READ ONLY; so sánh metadata với SQL v1; không tạo bảng migrations.

Chỉ tùy chọn `--apply` mới tạo repository Laravel nếu chưa có và ghi đúng một migration baseline vào **batch 1**, trong một transaction. Nó không gọi baseline `up()` và không tạo lại/ALTER/xóa 8 bảng nghiệp vụ. Có advisory lock để tuần tự hóa adoption, SHARE lock trên 8 bảng trong lúc kiểm tra và ghi nhận, lock timeout 5 giây. Thực hiện trong cửa sổ bảo trì, có thể chặn writer ngắn hạn.

Schema lệch hoặc lịch sử migrations không phù hợp => từ chối. Chạy lại adoption khi schema vẫn là v1 và baseline đã ghi => không thêm dòng. Sau khi đã áp dụng Phase 1, command sẽ báo schema khác v1; không dùng command này để ghi nhận lại một schema đã nâng cấp.

`--apply` vẫn là thay đổi Neon (tạo bảng lịch sử/ghi dữ liệu lịch sử), **chưa chạy và phải chờ bạn xác nhận**.

## 4. Bốn migration bổ sung

| Suffix | Thay đổi | Rollback |
|---|---|---|
| 000100_add_google_identity_to_users | google_id VARCHAR(255) NULL UNIQUE; password_hash nullable | Chặn nếu còn password_hash NULL hoặc google_id khác NULL; không tự xóa liên kết Google |
| 000200_expand_category_need_type | Giữ tên categories_need_type_check, chấp nhận REQUIRED/ESSENTIAL/WANT hoặc NULL | Chặn nếu còn REQUIRED; trả đúng CHECK v1 |
| 000300_enforce_one_cash_account_per_user | Unique partial index accounts(user_id) WHERE account_type='CASH', bao gồm cả INACTIVE | Kiểm tra CASH trùng trước khi tạo, không tự gộp/xóa; down chỉ bỏ index |
| 000400_create_personal_access_tokens_table | Bảng token theo cấu trúc Sanctum: bigint id, polymorphic tokenable, name, token(64) unique, abilities, last_used_at, expires_at có index, timestamps | Chặn nếu còn token; chỉ xóa bảng khi rỗng |

Chưa cài Sanctum hoặc triển khai model/controller/API. Migration token chuẩn bị schema cho bước đó. `tokenable_id` tương thích bigint `users.user_id`; polymorphic relation không dùng FK cố định sang users.

Chưa thêm unique cho ngân hàng, normalization, email_verified_at, currency, current_balance, seed danh mục hoặc các chính sách chưa chốt. Index CASH được chuẩn bị theo mục 10 của đặc tả. Không backfill CASH/danh mục cho user hiện hữu trong migration.

## 5. Kiểm thử và giới hạn rollback

`scripts/test-migrations.php` khóa cứng target **127.0.0.1:55432**, role `finmate_test`, DB có prefix `finmate_migration_test_`; không dùng cấu hình Neon để kết nối. PostgreSQL portable vẫn nằm tại `D:\finmate\.migration-test`, ngoài Git repository `D:\finmate\finmate`. Không cài Windows service.

Kết quả: **37 kiểm tra PostgreSQL đạt**, chi tiết `test-results.json`. Bao gồm import SQL gốc độc lập; baseline trên DB trống; default migrate toàn bộ; baseline adoption trên DB đã có bảng và dữ liệu; preview không ghi; adoption idempotent; tách batch; giữ dữ liệu; rollback/reapply bổ sung; partial rollout; identity/CHECK/FK/unique; chặn schema lệch/lịch sử lạ/CASH trùng; chặn rollback mất dữ liệu.

Ngoài ra: PHP lint các file mới đạt, Pint đạt, 2 PHPUnit test sẵn có đạt. PHPUnit có sẵn chỉ là smoke test, không thay thế 37 kiểm tra PostgreSQL.

Laravel transaction theo **từng migration**, không theo cả batch. Nếu migration thứ ba thất bại thì hai migration đầu có thể đã commit. Rollback cũng có thể dừng sau khi đã rollback một số migration. Vì vậy phải chạy kiểm tra trước, dừng writer trong cửa sổ bảo trì và đọc migrate:status trước khi xử lý lỗi. Không có thao tác tự sửa dữ liệu để cưỡng ép rollback. `finmate:migration-check --rollback` kiểm tra tổng hợp tất cả blocker trước khi rollback; từng down vẫn khóa bảng và kiểm tra lại.

Database test được giữ trong cluster local để review; không xóa database. Server local đã được dừng sau kiểm thử. Chạy lại test sẽ tạo bộ database mới. Để chạy lại:

```powershell
Set-Location D:\finmate
& .\.migration-test\pgsql\bin\pg_ctl.exe -D D:\finmate\.migration-test\data -l D:\finmate\.migration-test\postgres.log -o '-h 127.0.0.1 -p 55432' -w start
Set-Location D:\finmate\finmate\backend
php scripts/test-migrations.php
& D:\finmate\.migration-test\pgsql\bin\pg_ctl.exe -D D:\finmate\.migration-test\data -m fast -w stop
```

## 6. Lệnh dự kiến chạy trên Neon — CHƯA thực hiện phần ghi

Các lệnh dùng kết nối pgsql hiện có trong `backend/.env`. Kiểm tra đúng target và tạo snapshot/backup bằng cơ chế quản trị Neon trước cửa sổ bảo trì. Không chạy `composer setup` vì script đó tự gọi migrate.

Các lệnh chỉ đọc sau **đã chạy thành công** trên Neon trong lần chuẩn bị này; CASH trùng theo user = **0**:

```powershell
Set-Location D:\finmate\finmate\backend
php scripts/inspect-schema.php
php artisan finmate:baseline
php artisan finmate:migration-check
```

Sau khi bạn review và xác nhận, dự kiến chạy tuần tự, dừng ngay nếu một lệnh thất bại:

```powershell
# Recheck read-only ngay trước khi ghi
php artisan finmate:baseline
php artisan finmate:migration-check

# Ghi repository và baseline batch 1; KHÔNG chạy baseline up()
php artisan finmate:baseline --apply
php artisan migrate:status

# Chỉ bốn additions còn pending; dự kiến vào batch 2
php artisan migrate --force
php artisan migrate:status
php scripts/inspect-schema.php
```

Không chạy `migrate --pretend` trước khi có repository: Laravel có thể cài bảng migrations trong bước chuẩn bị lệnh. Không chạy migration thông thường trước khi adoption thành công.

Kiểm tra blocker rollback có thể chạy ở chế độ chỉ đọc:

```powershell
php artisan finmate:migration-check --rollback
```

**Không đề xuất chạy rollback toàn batch trên Neon theo chỉ dẫn hiện tại**, vì down() của migration token sẽ DROP TABLE ngay cả khi bảng rỗng, trong khi bạn đã cấm DROP TABLE trên Neon. Khả năng rollback toàn bộ chỉ được chứng minh trên database local qua `php scripts/test-migrations.php`; runner khóa cứng kết nối local. Trên local, batch 2 chứa bốn additions và rollback batch đó giữ nguyên baseline. Nếu cần khôi phục Neon sau triển khai, phải lập phương án cụ thể để review theo dữ liệu và phạm vi được cho phép lúc đó, ưu tiên migration sửa tiến thay vì xóa bảng.

Không dùng migrate:fresh, migrate:refresh, db:wipe, migrate:reset hoặc bất kỳ DROP TABLE nào trên Neon. Không chạy migrate:rollback mặc định trên Neon theo runbook này.

## 7. Trạng thái bàn giao

Neon chỉ được truy vấn trong transaction READ ONLY. Không thay đổi .env, schema, dữ liệu nghiệp vụ hoặc lịch sử migration trên Neon. Backend đã được sao chép và xác minh vào `D:\finmate\finmate\backend` bên trong Git repository; bản cũ tại `D:\finmate\backend` được giữ nguyên để đối chiếu. Chưa commit hay sửa CI. Chờ bạn review migrations và lệnh dự kiến trước mọi thao tác ghi trên Neon hoặc tiếp tục code API.
