# Thiết kế API Recurring Schedules — FinMate Backend

Ngày hoàn tất: 23/10/2026. Phiên bản: Phase 1. Trạng thái: **đã triển khai và kiểm thử trên PostgreSQL local**.

## 1. Tổng quan và phạm vi

Module quản lý các khoản thu/chi dự kiến theo chu kỳ, từng kỳ phát sinh và dự báo dòng tiền 30 ngày. Schedule và occurrence không phải ledger. Chỉ thao tác xác nhận occurrence mới tạo một transaction `COMPLETED` qua `TransactionService`.

Phạm vi gồm `INCOME`, `EXPENSE` và tần suất `DAILY`, `WEEKLY`, `MONTHLY`, `YEARLY`. Recurring `TRANSFER`, upload ảnh, notification delivery và xóa schedule không thuộc Phase 1.

## 2. Business rules

- Schedule không tự trừ tiền, giữ tiền hoặc thay đổi `current_balance`.
- Occurrence chưa xác nhận không tham gia `AccountBalanceService::assertNonNegativeTimeline()`.
- Persistent state: `PENDING`, `CONFIRMED`, `SKIPPED`; `SUPPRESSED` là trạng thái audit nội bộ cho kỳ bị loại do pause/edit.
- Display state của `PENDING`: `UPCOMING`, `DUE`, `OVERDUE`, tính theo `Asia/Ho_Chi_Minh`.
- Confirmation cho override `amount`, `account_id`, `transaction_date`, `note`; không cho đổi category/type.
- Confirmation thiếu tiền trả `409` và rollback toàn bộ.
- Retry cùng payload của occurrence confirmed trả `200`; payload khác trả `409`.
- Skip không tạo transaction; reopen đưa `SKIPPED` về `PENDING`.
- Pause giữ due/overdue và lịch sử, suppress future pending. Resume không backfill khoảng pause.
- Edit chỉ reconcile future pending; due/overdue, skipped, confirmed và transaction cũ giữ nguyên.
- Cancel transaction confirmed đưa occurrence về `PENDING` nếu timeline vẫn hợp lệ; transaction cancelled được giữ để audit.

## 3. Database design

### `recurring_occurrences`

Lưu `occurrence_id`, `schedule_id`, `occurrence_date`, state, suppression reason, schedule revision và snapshot name/type/amount/account/category. Unique `(schedule_id, occurrence_date)` chống sinh trùng.

### `recurring_schedule_pauses`

Lưu khoảng pause bằng `paused_at`, `resumed_at`. Partial unique index bảo đảm một schedule chỉ có một khoảng pause đang mở.

### `transactions.recurring_occurrence_id`

Nullable FK về occurrence. Partial unique index trên occurrence khi transaction `COMPLETED` bảo đảm tối đa một transaction hiệu lực; nhiều transaction `CANCELLED` vẫn được giữ.

```mermaid
erDiagram
    ACCOUNTS ||--o{ RECURRING_SCHEDULES : owns
    CATEGORIES ||--o{ RECURRING_SCHEDULES : classifies
    RECURRING_SCHEDULES ||--o{ RECURRING_OCCURRENCES : generates
    RECURRING_SCHEDULES ||--o{ RECURRING_SCHEDULE_PAUSES : records
    RECURRING_OCCURRENCES ||--o{ TRANSACTIONS : confirms
```

## 4. Hợp đồng chung

- Prefix: `/api/v1`.
- Auth: `Authorization: Bearer <sanctum-token>`.
- Money trả dưới dạng chuỗi decimal.
- Success: `{ "success": true, "data": ..., "message": "..." }`.
- Validation: `422`; unauthenticated: `401`; hidden ownership: `404`; business conflict: `409`.

## 5. Recurring Schedules API

### GET `/recurring-schedules`

Query: `type`, `status`, `account_id`, `page`, `per_page`, `sort=name|start_date|next_occurrence|schedule_id`, `direction`.

```json
{"success":true,"data":{"schedules":[{"schedule_id":10,"account_id":2,"category_id":8,"name":"Tiền nhà","transaction_type":"EXPENSE","amount":"5000000.00","frequency":"MONTHLY","start_date":"2026-11-15","end_date":null,"next_occurrence":"2027-01-15","status":"ACTIVE","revision":1}],"pagination":{"current_page":1,"per_page":15,"total":1,"last_page":1}},"message":"Lấy danh sách lịch định kỳ thành công"}
```

Success `200`; validation `422`; auth `401`.

### POST `/recurring-schedules`

```json
{"account_id":2,"category_id":8,"name":"Tiền nhà","transaction_type":"EXPENSE","amount":"5000000.00","frequency":"MONTHLY","start_date":"2026-11-15","end_date":null}
```

Validation: account/category integer; name required max 100; type `INCOME|EXPENSE`; amount > 0, tối đa 2 số lẻ; frequency enum; end >= start. Account/category phải thuộc user, ACTIVE/khả dụng và category cùng type. Server quản lý status, cursor, revision.

Success `201` với `data.schedule`; invalid reference `422`.

### GET `/recurring-schedules/{schedule}`

Trả schedule như mẫu trên. Success `200`; không thuộc user `404`.

### PATCH `/recurring-schedules/{schedule}`

Cho phép: `account_id`, `category_id`, `name`, `amount`, `frequency`, `start_date`, `end_date`. `transaction_type` immutable; status chỉ đổi qua pause/resume.

```json
{"amount":"5500000.00","account_id":3,"frequency":"MONTHLY"}
```

Success `200`; validation `422`; ownership `404`. Revision tăng và chỉ future pending được reconcile.

### POST `/recurring-schedules/{schedule}/pause`

Không cần body. Materialize backlog tới hôm nay, ghi pause interval, giữ due/overdue, chuyển future pending thành `SUPPRESSED/PAUSE`. Retry khi đã paused trả `200`. Schedule completed trả `409`.

### POST `/recurring-schedules/{schedule}/resume`

Không cần body. Đóng pause interval, phục hồi future occurrence từ ngày resume trở đi, bỏ nguyên khoảng pause, materialize 30 ngày. Retry ACTIVE trả `200`; completed trả `409`.

## 6. Recurring Occurrences API

### POST `/recurring-occurrences/materialization`

Thao tác ghi có kiểm soát để đồng bộ toàn bộ overdue backlog và 30 ngày tới. Không tạo transaction.

```json
{"success":true,"data":{"created_count":4},"message":"Đồng bộ các kỳ định kỳ thành công"}
```

Success `200`. Command tương đương: `php artisan finmate:materialize-recurring`, được đăng ký chạy 00:05 theo `Asia/Ho_Chi_Minh`.

### GET `/recurring-occurrences`

Query: `schedule_id`, `account_id`, `type`, `state`, `date_from`, `date_to`, pagination/sort. `state` nhận persistent hoặc `UPCOMING|DUE|OVERDUE`. Mặc định ẩn `SUPPRESSED`.

```json
{"success":true,"data":{"occurrences":[{"occurrence_id":25,"schedule_id":10,"occurrence_date":"2026-11-15","status":"PENDING","display_state":"UPCOMING","name":"Tiền nhà","transaction_type":"EXPENSE","amount":"5000000.00","account_id":2,"category_id":8,"schedule_revision":1,"transaction":null,"created_at":"2026-10-23T02:00:00.000000Z","updated_at":"2026-10-23T02:00:00.000000Z"}],"pagination":{"current_page":1,"per_page":15,"total":1,"last_page":1}},"message":"Lấy danh sách kỳ định kỳ thành công"}
```

GET này read-only; client gọi materialization endpoint khi cần đồng bộ backlog.

### GET `/recurring-occurrences/{occurrence}`

Trả một occurrence và transaction `COMPLETED` nếu có. Success `200`; ownership `404`.

### POST `/recurring-occurrences/{occurrence}/confirmation`

Body có thể rỗng hoặc override:

```json
{"account_id":3,"amount":"4800000.00","transaction_date":"2026-11-15 09:00:00","note":"Đã thanh toán"}
```

Server lấy category/type/schedule từ snapshot. Confirmation mới trả `201`; retry cùng dữ liệu trả `200`; retry khác dữ liệu, skipped/suppressed hoặc lỗi trạng thái trả `409`; thiếu tiền trả `409`; account/category không khả dụng trả `422`.

```json
{"success":true,"data":{"occurrence":{"occurrence_id":25,"schedule_id":10,"occurrence_date":"2026-11-15","status":"CONFIRMED","display_state":"CONFIRMED","name":"Tiền nhà","transaction_type":"EXPENSE","amount":"5000000.00","account_id":2,"category_id":8,"schedule_revision":1,"transaction":{"transaction_id":90,"account_id":3,"category_id":8,"transaction_type":"EXPENSE","amount":"4800000.00","transaction_date":"2026-11-15T09:00:00.000000Z","note":"Đã thanh toán","location":null,"image":null,"destination_account_id":null,"status":"COMPLETED"},"created_at":"2026-10-23T02:00:00.000000Z","updated_at":"2026-10-23T02:01:00.000000Z"},"transaction":{"transaction_id":90,"account_id":3,"category_id":8,"transaction_type":"EXPENSE","amount":"4800000.00","transaction_date":"2026-11-15T09:00:00.000000Z","note":"Đã thanh toán","location":null,"image":null,"destination_account_id":null,"status":"COMPLETED"}},"message":"Xác nhận kỳ định kỳ thành công"}
```

### POST `/recurring-occurrences/{occurrence}/skip`

`PENDING → SKIPPED`; retry skipped trả `200`. Confirmed/suppressed trả `409`. Không tạo ledger entry.

### POST `/recurring-occurrences/{occurrence}/reopen`

`SKIPPED → PENDING`, display state được tính lại. Retry pending trả `200`; state khác trả `409`.

## 7. Forecast API

### GET `/recurring-forecasts`

Query tùy chọn `account_id`. Endpoint hoàn toàn read-only. Những kỳ chưa materialize được tính tạm trong bộ nhớ.

```json
{"success":true,"data":{"timezone":"Asia/Ho_Chi_Minh","from":"2026-11-12","through":"2026-12-12","accounts":[{"account_id":2,"current_balance":"2000000.00","projected_balance":"-3000000.00"}],"events":[{"id":25,"occurrence_id":25,"schedule_id":10,"date":"2026-11-15","type":"EXPENSE","amount":"5000000.00","account_id":2,"name":"Tiền nhà","materialized":true,"kind":"PROJECTED","order":2,"destination_account_id":null,"transaction_id":null,"projected_balance":"-3000000.00"}],"warnings":[{"account_id":2,"occurrence_id":25,"schedule_id":10,"expected_date":"2026-11-15","schedule_name":"Tiền nhà","projected_balance":"-3000000.00","deficit_amount":"3000000.00"}]},"message":"Lấy dự báo định kỳ thành công"}
```

Tính toán bắt đầu từ `current_balance`, sau đó áp dụng transaction `COMPLETED` có ngày tương lai và projected `PENDING`. Confirmed được tính qua actual transaction; skipped/suppressed bị loại. Cùng ngày: actual theo timestamp/ID, projected INCOME, rồi projected EXPENSE theo ID. Warning không chặn Transactions API.

## 8. Confirmation, idempotency và locking

Thứ tự khóa bắt buộc cho mọi thao tác liên quan:

1. `pg_advisory_xact_lock(user_id)`;
2. account rows theo `account_id ASC` nếu có dòng tiền;
3. schedule row;
4. occurrence row;
5. transaction row.

Confirmation và cancellation dùng cùng thứ tự. Database transaction bao trùm create/cancel transaction, timeline validation và state occurrence. Unique `(schedule,date)` chống duplicate generation; partial unique completed transaction chống double-confirm ở lớp cuối.

## 9. Error handling và edge cases

| Trường hợp | Kết quả |
|---|---|
| Ngày 31 gặp tháng ngắn | Clamp cuối tháng, kỳ sau vẫn theo anchor 31 |
| Leap day yearly | 28/2 năm thường, trở lại 29/2 năm nhuận |
| Không mở app lâu | Materialization chạy từ cursor, tạo đầy đủ overdue backlog |
| Pause | Future pending suppressed; due/overdue giữ nguyên |
| Cancel confirmed transaction | Giữ cancelled audit; occurrence về pending nếu timeline hợp lệ |
| Inactive/foreign reference | `422`, không tạo transaction |
| Thiếu tiền | `409`, rollback transaction và occurrence |
| Forecast deficit | Warning có cấu trúc; không chặn giao dịch thực tế |

## 10. Automated tests

Suite sau triển khai: **63 tests, 455 assertions**, gồm 17 recurring test cases. Test bao phủ recurrence calendar, lifecycle, ownership, atomic confirmation, idempotency, rollback, cancellation/reconfirmation, partial unique index, forecast read-only, virtual occurrence, same-day order và dedup. Toàn bộ Auth/User/Accounts/Categories/Transactions regression tests tiếp tục đạt.
