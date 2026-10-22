# FinMate Transaction Management (WBS 4.2.5) — báo cáo hoàn tất

Thời điểm: 22/10/2026 (Asia/Bangkok). Trạng thái: **hoàn tất luồng nghiệp vụ cốt lõi Phase 1**.

## API

Tất cả endpoint dùng Sanctum và scope qua account thuộc user:

- `GET /api/v1/transactions`: pagination; filter type, status, account, category, khoảng ngày; sorting whitelist, mặc định mới nhất trước.
- `POST /api/v1/transactions`: tạo INCOME, EXPENSE hoặc TRANSFER, trả `201`.
- `GET /api/v1/transactions/{transaction}`: chi tiết, trả `200/404`.
- `PATCH /api/v1/transactions/{transaction}`: sửa các trường được phép, trả `200`.
- `DELETE /api/v1/transactions/{transaction}`: chuyển COMPLETED sang CANCELLED, trả `204`; không xóa row.

## Quy tắc dòng tiền không âm

Mọi write chạy trong một database transaction. `TransactionService` lấy PostgreSQL advisory lock theo user, sau đó khóa toàn bộ account của user bằng `FOR UPDATE` theo `account_id` tăng dần.

Thay đổi được ghi tạm, rồi `AccountBalanceService::assertNonNegativeTimeline()` duyệt toàn bộ transaction COMPLETED theo `transaction_date ASC, transaction_id ASC`, bắt đầu từ `initial_balance`. Nếu bất kỳ account nào âm tại bất kỳ mốc quá khứ hoặc tương lai đã ghi nhận, service ném conflict và database rollback toàn bộ; API trả `409`.

Cơ chế này áp dụng cho create, patch và cancel. PATCH đổi account kiểm tra lại toàn bộ account cũ/mới. Cancel INCOME hoặc transfer nhận vào bị từ chối nếu làm một giao dịch sau thiếu tiền. Transaction tương lai không vào `current_balance` hôm nay nhưng vẫn tham gia validation timeline.

## Reference và trạng thái

- INCOME/EXPENSE bắt buộc category cùng loại và khả dụng; tái sử dụng `CategoryAvailabilityService`, nên mọi ancestor cũng phải ACTIVE.
- TRANSFER bắt buộc category NULL; nguồn và đích khác nhau, cùng user và ACTIVE.
- Account INACTIVE không thể làm nguồn hoặc đích của giao dịch mới/sửa.
- `transaction_type` bất biến; `schedule_id`, `status`, `user_id`, `transaction_id`, `current_balance` bị cấm trong payload.
- CANCELLED không ảnh hưởng balance, không thể sửa, hủy lại hoặc kích hoạt lại.
- `image` là nullable string URL/path, chưa có upload file.
- Danh sách hiển thị có thể sort DESC; kiểm tra balance luôn dùng ASC theo thời gian và ID.

## Kiểm thử

- Toàn bộ suite: **46 passed, 341 assertions**.
- Kịch bản tích hợp cốt lõi đã đạt: đăng ký tạo CASH và 57 danh mục; tạo BIDV `1.000.000`; nhận INCOME `5.000.000`; chuyển `2.000.000` sang CASH; chi CASH `150.000`; summary còn `5.850.000`; chi vượt số dư trả `409` và không làm đổi số dư hay tạo thêm transaction.
- Transaction tests: CRUD/list/filter/detail; validation/ownership; backdated overspend; future transaction; INCOME/EXPENSE/TRANSFER; nguồn/đích ACTIVE; sửa account cũ/mới; cancel làm âm; rollback khi 409; soft cancel và CANCELLED immutable.
- Write path được xác nhận phát cả `pg_advisory_xact_lock` và `FOR UPDATE`; test overspend xác nhận thay đổi tiếp theo không thể vượt invariant.
- Kiểm thử concurrency dùng hai PostgreSQL session độc lập: session thứ hai không lấy được cùng advisory transaction lock cho đến khi session thứ nhất rollback. Chưa chạy hai HTTP worker song song end-to-end; phần đã kiểm chứng trực tiếp là cơ chế serialization tại database mà write path sử dụng.
- Nhiều giao dịch cùng timestamp được kiểm thử theo `transaction_id ASC`; danh sách API vẫn mặc định hiển thị mới nhất trước.
- Current balance sau future transaction và transfer được kiểm tra qua Account API hiện có.
- Authentication, User Profile, Account và Category regression suites đều đạt.
- Laravel Pint, Composer/autoload và route checks đạt.

Không chạy test hoặc ghi dữ liệu lên Neon. Không thay đổi schema, không tạo/chạy migration, không commit, push hoặc deploy.

