# BÁO CÁO KỸ THUẬT MODULE RECURRING SCHEDULES — FINMATE

## 1. Giới thiệu bài toán

Người dùng quản lý tài chính cá nhân thường có những khoản lặp lại như lương, tiền thuê nhà và phí dịch vụ. Nếu ghi nhận chúng thành giao dịch ngay khi lập lịch, số dư sẽ phản ánh một sự kiện chưa xảy ra và có thể khiến hệ thống chặn nhầm hoạt động chi tiêu. FinMate vì vậy tách dữ liệu dự kiến khỏi sổ cái thực tế và yêu cầu người dùng xác nhận từng kỳ.

Module được triển khai trên Laravel 12, PHP 8.2.35 và PostgreSQL. Authentication sử dụng Sanctum; các quy tắc số dư tái sử dụng TransactionService và AccountBalanceService của Phase 1.

## 2. Phân tích yêu cầu

Hệ thống phải hỗ trợ lịch INCOME/EXPENSE theo ngày, tuần, tháng và năm; sinh từng occurrence; cho phép xác nhận, skip, reopen, pause, resume và chỉnh lịch; đồng thời dự báo 30 ngày mà không thay đổi ledger. Mọi dữ liệu phải cách ly theo user. Confirmation phải nguyên tử, idempotent và không làm số dư âm theo timeline.

## 3. Lý do chọn xác nhận thủ công

FinMate chưa kết nối hệ thống ngân hàng. Một ngày đến hạn không chứng minh khoản tiền đã thực sự thu hoặc chi. Mô hình tự động tạo transaction có thể làm sai số dư và diễn giải sai hành vi tài chính. Xác nhận thủ công bảo đảm transaction thể hiện quyết định của user, còn schedule vẫn cung cấp dự báo và nhắc việc.

## 4. Phân biệt Schedule, Occurrence và Transaction

| Thành phần | Vai trò | Ảnh hưởng số dư |
|---|---|---|
| Recurring Schedule | Quy tắc lặp và giá trị mặc định | Không |
| Recurring Occurrence | Một kỳ cụ thể và snapshot lịch sử | Không khi chưa xác nhận |
| Transaction | Bút toán thực tế đã xác nhận | Có nếu `COMPLETED` |

Occurrence giúp bảo toàn dữ liệu từng kỳ khi schedule thay đổi. Transaction cancelled vẫn tồn tại để audit và occurrence có thể được xác nhận lại.

## 5. Thiết kế cơ sở dữ liệu

Migration `2026_10_23_000500_create_recurring_occurrences` thực hiện ba thay đổi cộng thêm:

1. `recurring_occurrences`: lưu ngày kỳ, persistent state, suppression reason, revision và snapshot.
2. `recurring_schedule_pauses`: lưu lịch sử pause/resume.
3. `transactions.recurring_occurrence_id`: liên kết transaction với đúng kỳ.

Unique `(schedule_id, occurrence_date)` chống sinh trùng. Partial unique index chỉ cho một transaction `COMPLETED` trên mỗi occurrence. Transaction `CANCELLED` không bị unique index loại bỏ, nên lịch sử được giữ và reconfirm tạo row mới.

Rollback đã được thử trên database local trống. Khi có recurring history, rollback bị chặn để không xóa audit data.

## 6. Thiết kế kiến trúc

- Controller tiếp nhận HTTP và dựng envelope.
- Form Request kiểm tra shape, enum và trường bị cấm.
- `RecurringScheduleService` quản lý create/edit/pause/resume.
- `RecurrenceCalculator` tính ngày từ anchor, không nối tiếp ngày đã clamp.
- `OccurrenceMaterializationService` tạo overdue backlog và horizon.
- `RecurringOccurrenceService` quản lý skip/reopen.
- `TransactionService` thực hiện confirmation và đồng bộ cancellation.
- `RecurringForecastService` mô phỏng read-only.
- API Resources chuẩn hóa output.

Kiến trúc này giữ một nguồn logic cho validation tài khoản, category, timeline và khóa dòng tiền.

## 7. Thiết kế RESTful API

Module cung cấp 13 routes: 6 schedule routes, 6 occurrence routes và một forecast route. Các collection dùng pagination/filter/sort; ownership không hợp lệ trả 404. Pause/resume, confirmation, skip/reopen là command trên resource nên dùng POST. Không có DELETE schedule vì chưa có chính sách xóa lịch sử.

Chi tiết request/response nằm tại `backend/docs/api/recurring-schedules-api-design.md`.

## 8. Quy trình xác nhận giao dịch

Sau khi xác thực, backend khóa user/accounts/schedule/occurrence theo thứ tự thống nhất. Dữ liệu transaction được lấy từ snapshot và override hợp lệ. TransactionService kiểm tra account ACTIVE, category đúng type và khả dụng, insert transaction rồi chạy toàn bộ timeline. Nếu hợp lệ, occurrence đổi thành CONFIRMED trong cùng database transaction. Bất kỳ exception nào cũng rollback cả hai thay đổi.

## 9. Toàn vẹn dữ liệu

Toàn vẹn được bảo vệ theo nhiều lớp:

- Form Request chặn dữ liệu ngoài contract.
- Query ownership cách ly user.
- FK bảo vệ quan hệ.
- CHECK constraints bảo vệ state/type/amount.
- Unique constraints bảo vệ occurrence và active transaction.
- Database transaction bảo đảm atomicity.
- Timeline validation ngăn số dư âm.
- Snapshot bảo toàn lịch sử.

## 10. Concurrency và idempotency

Mọi write recurring trước tiên lấy advisory lock theo user. Các khóa sau đó theo thứ tự account ID, schedule, occurrence, transaction. Vì cùng user bị serialize ngay từ advisory lock, confirmation, cancellation, skip/reopen và materialization không đảo thứ tự khóa.

Khi retry confirmation, backend khóa occurrence rồi đọc transaction completed. Payload canonical giống nhau trả lại kết quả với HTTP 200; payload khác trả 409. Partial unique index là hàng rào cuối nếu code hoặc worker tương lai vi phạm lock protocol.

## 11. Các trường hợp đặc biệt

| Tình huống | Đầu vào | Quy tắc xử lý | Kết quả/database | Test tương ứng |
|---|---|---|---|---|
| Ngày 31 trong tháng 2 | Monthly anchor 31/1 | Clamp theo số ngày tháng, luôn tính lại từ anchor | 28/2 rồi 31/3; không drift | `monthly_and_yearly_recurrence_clamp_without_drift` |
| Năm nhuận | Yearly anchor 29/2/2028 | Clamp năm thường, giữ anchor | 28/2 năm thường, 29/2/2032 | Cùng test calendar |
| Pause | Daily schedule có future pending | Giữ due/overdue; future pending → SUPPRESSED/PAUSE | Pause interval và audit rows còn nguyên | `pause_suppresses_future...` |
| Resume | Resume 20/11 | Kết thúc interval; không backfill 06–19/11 | Từ ngày resume tiếp tục, khoảng pause vẫn suppressed | Cùng test pause |
| Skip | PENDING occurrence | State → SKIPPED | Không transaction, không balance effect | `skip_reopen_and_cross_user...` |
| Reopen | SKIPPED occurrence | State → PENDING | Display state dẫn xuất lại | Cùng test skip |
| Xác nhận trùng | Hai lần cùng payload | Lock + idempotency lookup | Một transaction, lần sau 200 | `confirmation_is_atomic_idempotent...` |
| Retry khác payload | Confirmed rồi đổi amount | Không sửa transaction cũ | 409, database không đổi | Cùng test idempotency |
| Hai request đồng thời | Cùng user/occurrence | Advisory lock, row locks, partial unique | Tối đa một completed transaction | Lock assertions và PostgreSQL concurrency regression |
| Không đủ số dư | Expense 100 trên account 50 | Timeline validation | 409; occurrence PENDING; không transaction | `confirmation_overrides_and_insufficient...` |
| Account/category inactive | Ref bị vô hiệu hóa sau khi tạo schedule | Validation tại thời điểm confirm | 422, occurrence giữ nguyên | `confirmation_rejects_inactive...` |
| Sửa lịch | Weekly 100 → monthly 200 | Chỉ future pending reconcile | Due snapshot 100 giữ; future snapshot 200 | `edit_preserves_due_history...` |
| Hủy confirmed expense | Transaction completed từ occurrence | Cancel và occurrence update atomic | Cancelled giữ lại; occurrence PENDING | `cancel_preserves_history...` |
| Hủy confirmed income gây âm | Income đã được dùng bởi expense sau | Timeline revalidation | 409; income và occurrence vẫn confirmed | `cancelling_confirmed_income...` |
| Reconfirm | Occurrence pending sau cancel | Tạo transaction mới | Một cancelled + một completed | `cancel_preserves_history...` |
| Không mở app hai tháng | Cursor còn ở kỳ cũ | Materialize từ cursor tới horizon | Mọi kỳ cũ xuất hiện OVERDUE | `materialization_catches_overdue...` |
| Forecast thiếu tiền | Balance 2 triệu, dự kiến chi 5 triệu | Mô phỏng, không ghi ledger | Warning thiếu 3 triệu; real transaction trước đó vẫn hợp lệ | `forecast_is_read_only...` |
| Không double count | Confirmed occurrence có future transaction | Loại occurrence khỏi projected, dùng actual transaction | Chỉ một event | `forecast_excludes_skipped...` |
| Virtual occurrence | Kỳ trong horizon chưa lưu | Tính trong memory | Forecast có event, row count không đổi | `forecast_computes_virtual...` |

## 12. Thiết kế cảnh báo dòng tiền

Forecast bắt đầu từ `current_balance`, vốn đã gồm transaction completed đến thời điểm hiện tại. Sau đó service áp dụng transaction completed tương lai và occurrence pending trong 30 ngày. Confirmed occurrence chỉ xuất hiện qua transaction; skipped/suppressed bị loại.

Cùng ngày, actual transaction được xử lý theo timestamp/ID; projected INCOME trước projected EXPENSE. Sau mỗi projected expense làm số dư âm, response thêm warning gồm account, schedule, occurrence, ngày, projected balance và deficit. Warning không được gửi vào timeline validation và không chặn Transactions API.

## 13. Kiểm thử chức năng

Test chạy trên PostgreSQL local `127.0.0.1:55432/finmate_auth_test`, được TestCase guard bảo vệ. Recurring suite gồm 17 cases và 109 assertions tại lần chạy riêng sau khi sửa assertion index. Full suite kiểm tra cả năm module cũ.

Migration cũng được kiểm thử trên database local riêng theo chuỗi migrate → rollback migration mới → migrate lại. Không dùng Neon.

## 14. Kết quả kiểm thử

- Full Laravel suite: **63 passed, 455 assertions**.
- Baseline trước module: 46 passed, 341 assertions.
- Tăng thêm: 17 tests, 109 assertions.
- Laravel Pint ban đầu phát hiện style trong file mới; các file đó được format đúng phạm vi. Kiểm tra cuối được thực hiện sau khi hoàn thiện tài liệu/code.
- Composer autoload và route bootstrap đạt.

Không có business regression trong Authentication, User Profile, Accounts, Categories hoặc Transactions.

## 15. Hạn chế và hướng phát triển

- Notification delivery chưa triển khai; command hiện chỉ materialize occurrence.
- Không hỗ trợ recurring transfer.
- Không có DELETE schedule.
- Timezone đang cố định `Asia/Ho_Chi_Minh`; chưa có timezone theo user.
- Confirmation concurrency được bảo vệ và kiểm tra ở lớp database lock/index; chưa có bài test hai HTTP worker chạy thật song song.
- Forecast là mô hình dự kiến, không bảo đảm tiền ngân hàng thực tế.
- Flutter cần gọi materialization khi mở màn hình nếu scheduler hạ tầng chưa chạy đều.

Hướng phát triển gồm notification queue, timezone theo user, skip reason, recurring transfer nếu có nghiệp vụ rõ ràng và quan sát metrics của scheduler.
