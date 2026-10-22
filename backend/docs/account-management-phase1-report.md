# FinMate Account Management (WBS 4.2.4) — báo cáo hoàn tất

Thời điểm: 22/10/2026 (Asia/Bangkok). Trạng thái: **hoàn tất; đã dừng trước Categories và Transactions API**.

## API đã triển khai

Tất cả endpoint dùng `auth:sanctum` và chỉ truy vấn account có `user_id` bằng user của Bearer token:

- `GET /api/v1/accounts`: danh sách có pagination, lọc `type`, `status`, sắp xếp theo whitelist và chiều `asc|desc`.
- `POST /api/v1/accounts`: tạo `REGULAR` hoặc `SAVINGS`, trả `201`.
- `GET /api/v1/accounts/summary`: tổng quan số dư.
- `GET /api/v1/accounts/{account}`: chi tiết account thuộc user; account của user khác trả `404`.
- `PATCH /api/v1/accounts/{account}`: cập nhật các trường được phép và trạng thái.

Không có `DELETE`: account được giữ nguyên để bảo toàn lịch sử và quan hệ khóa ngoại. `PUT` và `DELETE` trả `405`.

## Business rules

- Hỗ trợ đúng `CASH`, `REGULAR`, `SAVINGS`.
- Client không thể tạo CASH. CASH được provisioning khi tạo user và partial unique index hiện có tiếp tục bảo đảm tối đa một CASH/user.
- CASH không thể chuyển `INACTIVE`, đổi `account_type` hoặc nhận thông tin ngân hàng.
- REGULAR/SAVINGS được chuyển `ACTIVE ↔ INACTIVE`.
- REGULAR/SAVINGS bắt buộc có `bank_name` và `bank_account_number`.
- Cặp `bank_name + bank_account_number` không được trùng trong cùng user; so sánh tên ngân hàng không phân biệt hoa thường.
- Việc tạo/sửa danh tính tài khoản ngân hàng dùng PostgreSQL transaction advisory lock theo user để tránh hai request ứng dụng cùng vượt qua bước kiểm tra trùng.
- `initial_balance` chỉ được sửa nếu account chưa từng xuất hiện trong bất kỳ transaction nào. Kiểm tra cả `account_id` và `destination_account_id`, mọi status và mọi thời điểm. Nếu đã có transaction, trả `409`.
- `user_id`, `account_id`, `account_type`, `current_balance` và status lúc tạo không thể do client tự đặt.

Account `INACTIVE` vẫn giữ nguyên số dư và lịch sử. Account Management đã cung cấp trạng thái này; Transactions API tương lai bắt buộc phải từ chối account INACTIVE ở cả nguồn và đích chuyển tiền. WBS này không tạo Transactions endpoint.

## Tính số dư

`AccountBalanceService` tính `current_balance` trực tiếp từ PostgreSQL `numeric`, không dùng số thực PHP và không thêm cột schema:

`initial_balance + INCOME - EXPENSE - transfer_out + transfer_in`

Chỉ transaction `COMPLETED` có `transaction_date <= CURRENT_TIMESTAMP` được tính. Transaction `CANCELLED` và transaction tương lai bị loại.

Summary trả:

- `total_balance`: alias tương thích của `active_total_balance`;
- `active_total_balance`: tổng account ACTIVE;
- `all_total_balance`: tổng tất cả account, gồm INACTIVE;
- `cash_balance`: CASH ACTIVE;
- `bank_balance`: REGULAR + SAVINGS đang ACTIVE;
- `accounts_count`: số account ACTIVE;
- `all_accounts_count`: tổng số account.

Ví dụ đã kiểm thử: CASH `350.00`, REGULAR ACTIVE `900.00`, SAVINGS INACTIVE `2300.00` cho `active_total_balance=1250.00`, `all_total_balance=3550.00`, `bank_balance=900.00`.

## Validation và response

Validation dùng ba Form Request cho list, create và update. Account output dùng `AccountResource`, trả các cột công khai cùng `current_balance` tính toán và không trả `user_id`.

Response tiếp tục dùng envelope `success`, `data`, `message`; validation trả `422`, xung đột nghiệp vụ trả `409`, ownership ẩn bằng `404`, thiếu hoặc sai token trả `401`.

## Kiểm thử

Feature Tests chạy trên PostgreSQL local riêng `127.0.0.1:55432/finmate_auth_test`; guard trong `tests/TestCase.php` từ chối database target khác.

- Toàn bộ suite: **26 passed, 197 assertions**.
- Account tests: create/list/filter/sort/pagination/detail/update; validation; uniqueness CASH và tài khoản ngân hàng; ACTIVE/INACTIVE; khóa initial balance từ giao dịch nguồn và đích kể cả CANCELLED; ownership; authentication; HTTP methods; phép tính balance và summary.
- Authentication và User Profile regression suites tiếp tục đạt.
- Laravel Pint: đạt.
- Route list xác nhận đúng 5 Account endpoints với `auth:sanctum`.

Không chạy test hoặc thao tác ghi trên Neon. Không sửa schema, không tạo/chạy migration, không commit, push hoặc deploy.

