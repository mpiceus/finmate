# Recurring Schedules + User Confirmation — thiết kế đã triển khai

Ngày cập nhật: 23/10/2026. Trạng thái: **implemented and tested locally**.

## Nguyên tắc

`Schedule → Occurrence dự kiến → User xác nhận → Transaction thực tế`

Schedule/occurrence không tự tạo ledger entry, không giữ tiền, không thay đổi current balance và không tham gia nonnegative timeline. Chỉ confirmation gọi TransactionService và tạo transaction `COMPLETED`.

## Mô hình dữ liệu

- `recurring_schedules`: quy tắc lặp, generation cursor `next_occurrence`, status và revision.
- `recurring_occurrences`: một kỳ cụ thể cùng snapshot name/type/amount/account/category.
- `recurring_schedule_pauses`: các khoảng tạm dừng.
- `transactions.recurring_occurrence_id`: liên kết audit từ mỗi lần xác nhận.

Persistent occurrence state là `PENDING`, `CONFIRMED`, `SKIPPED`; `SUPPRESSED` là trạng thái nội bộ để giữ audit cho kỳ bị loại do `PAUSE` hoặc `SCHEDULE_EDIT`. `UPCOMING`, `DUE`, `OVERDUE` được dẫn xuất theo `Asia/Ho_Chi_Minh`.

Unique `(schedule_id, occurrence_date)` ngăn sinh trùng. Partial unique index trên transaction `COMPLETED` bảo đảm mỗi occurrence chỉ có tối đa một transaction hiệu lực, đồng thời cho phép giữ nhiều lần xác nhận cũ đã `CANCELLED`.

## Materialization và overdue backlog

Materialization là write operation riêng, không nằm trong GET forecast:

- tự chạy khi create/edit/resume;
- `POST /api/v1/recurring-occurrences/materialization`;
- command `finmate:materialize-recurring`, lịch 00:05 Asia/Ho_Chi_Minh.

Service luôn chạy từ `next_occurrence` tới cuối horizon, nên mọi kỳ bỏ lỡ trước horizon đều được lưu và hiển thị OVERDUE. Forecast 30 ngày là khái niệm riêng.

Schedule mới có start date quá khứ bắt đầu từ kỳ đầu tiên không trước ngày tạo, tránh backfill lịch sử ngoài ý muốn.

## Calendar correctness

Mọi kỳ được tính từ `start_date` gốc. Monthly ngày 29/30/31 clamp về cuối tháng ngắn nhưng tháng tiếp theo vẫn trở lại ngày gốc. Yearly 29/2 clamp 28/2 ở năm thường và trở lại 29/2 năm nhuận. Không cộng tháng nối tiếp từ ngày đã clamp.

## Pause/resume

Pause materialize backlog tới hôm nay, giữ due/overdue/confirmed/skipped và suppress future pending. Resume đóng pause interval, phục hồi occurrence từ ngày resume trở đi, giữ nguyên các kỳ nằm trong khoảng pause và tiếp tục cursor. Không backfill pause gap.

## Edit schedule

Edit tăng revision. Due/overdue, confirmed và skipped giữ snapshot. Future pending khớp quy tắc mới được cập nhật snapshot; kỳ không còn khớp bị suppress với lý do `SCHEDULE_EDIT`; kỳ mới được tạo. Transaction lịch sử không đổi.

`transaction_type` immutable. Cho sửa name, amount, account, category, frequency, start/end date.

## Confirmation

Override: amount, account, transaction date, note. Category và type lấy từ snapshot. Account/category được kiểm tra lại tại thời điểm confirm.

Thứ tự khóa:

1. advisory lock user;
2. accounts theo ID khi có financial write;
3. schedule;
4. occurrence;
5. transaction.

Insert transaction, timeline validation và state CONFIRMED nằm trong một database transaction. Thiếu tiền trả 409 và occurrence giữ PENDING.

Retry giống payload trả 200 cùng transaction. Retry khác payload trả 409. Skip/reopen cũng dùng advisory + row locks.

## Cancellation/reconfirmation

Cancel transaction recurring giữ row `CANCELLED`, chạy lại timeline và đưa occurrence về PENDING trong cùng transaction. Nếu cancel làm timeline âm, rollback cả hai. Reconfirm tạo transaction row mới; partial unique index bảo đảm chỉ một completed transaction.

## Forecast read-only

GET `/api/v1/recurring-forecasts` không ghi database. Kỳ chưa materialize được tính trong memory.

Forecast bắt đầu từ current balance, chỉ áp dụng:

1. transaction completed có ngày sau hiện tại;
2. occurrence pending trong 30 ngày.

Confirmed occurrence được tính qua actual transaction; skipped/suppressed bị loại. Thứ tự cùng ngày: actual timestamp/ID, projected income, projected expense. Deficit tạo warning có cấu trúc và không chặn giao dịch thực tế.

## API và tài liệu

Contract đầy đủ: `backend/docs/api/recurring-schedules-api-design.md`.

Báo cáo kỹ thuật: `backend/docs/reports/recurring-schedules-technical-report.md`.

## Kết quả kiểm thử

Full suite: **63 tests, 455 assertions**. Baseline 46/341 vẫn đạt. Migration đã được migrate, rollback và reapply trên PostgreSQL local riêng. Không chạy migration/test trên Neon.

## Phạm vi chưa triển khai

- Notification delivery tới Flutter.
- Recurring transfer.
- Delete schedule.
- Timezone riêng theo user.
- Budget và Saving Goals API.
