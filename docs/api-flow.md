# FinMate API & Data Flows cho Flutter/Figma

## 1. Login → lưu token → gọi API protected

1. Flutter gọi một trong `POST /api/v1/auth/login`, `/auth/register`, `/auth/google`.
2. Nhận `data.token` và `data.token_type = "Bearer"`; lưu token trong secure storage, không log/plain preferences.
3. Gắn `Authorization: Bearer <token>` cho mọi API nghiệp vụ.
4. Bootstrap app bằng `GET /api/v1/users/me`; có thể song song lấy `/accounts/summary`, `/reports/overview` và các list cần cho màn hình đầu.
5. `401`: xóa local session và về login (trừ sai credentials tại login thì chỉ hiển thị lỗi).
6. Logout: gọi `POST /auth/logout`, chấp nhận `204`, sau đó xóa token local kể cả UI không có JSON body.

Lưu ý: login nhiều lần tạo nhiều token; logout chỉ revoke token đang dùng. Backend chưa có refresh token/expiry contract hay revoke-all.

## 2. Tạo giao dịch → số dư → Dashboard

1. Flutter tải active account và available category (`is_available_for_transactions=true`).
2. Gọi `POST /transactions`.
3. Backend lock user/accounts, validate ownership/type/state, insert COMPLETED, rồi kiểm tra toàn timeline không âm. Lỗi sẽ rollback và trả `409`/`422`.
4. Thành công trả transaction và `reservation_warnings`; số dư không được lưu trên transaction/account mà được tính từ initial balance + completed due transactions.
5. Flutter invalidate/refetch tối thiểu:
   - `/accounts` hoặc account chi tiết;
   - `/accounts/summary`;
   - `/reports/overview` cho dashboard;
   - budget summary/list nếu EXPENSE;
   - reservations/goal UI nếu có warning hoặc account liên quan.

Không cộng/trừ số dư lâu dài ở client từ response transaction: future-dated transaction hợp lệ nhưng chưa tác động `current_balance`; update/cancel/backdate cũng có thể thay đổi chuỗi số dư.

## 3. Transfer → nguồn gửi và nhận

Payload bắt buộc: `transaction_type=TRANSFER`, `account_id=source`, `destination_account_id=destination`, `category_id=null/absent`, amount/date. Hai account phải active, thuộc user và khác nhau.

Backend tạo **một** transaction: trừ source, cộng destination. Sau create/update/cancel Flutter refetch cả hai account và account summary. Report accounts tách `transfer_out`/`transfer_in`; transfer không cộng vào income/expense/net cash flow.

## 4. Expense → Budget

1. POST/PATCH/DELETE transaction thay đổi tập COMPLETED EXPENSE.
2. Budget không lưu `spent_amount`; `BudgetSummaryService` tính lại expense trong range budget đến hiện tại.
3. `GET /budgets` đã trả `summary` cho từng item; detail/summary cũng trả aggregate.
4. UI dùng `warning_status`, `usage_percentage`, `planning_warnings`, không tự suy từ limit nếu muốn khớp backend.
5. Pending recurring expense không tính vào spent; sau confirmation mới thành transaction và tính vào budget.

Budget hiện không gắn category. Mọi EXPENSE của user trong khoảng thời gian đều tính vào budget active tương ứng.

## 5. Goal Contribution → tiến độ tiết kiệm

1. Tải `/saving-goals/reservations` để biết `available_balance`.
2. POST contribution tạo ledger entry `CONTRIBUTION`; không tạo transaction, không đổi `current_balance`, nhưng tăng `reserved_balance` và giảm `available_balance`.
3. Response đã có `goal_summary`; cập nhật ngay goal card, sau đó invalidate reservations/budget summaries/overview khi cần.
4. Release tạo entry `RELEASE` trỏ `source_contribution_id`, giữ lịch sử bất biến.
5. Expense bình thường vẫn có thể khiến available âm; transaction response trả `reservation_warnings` thay vì tự release contribution.
6. Completion yêu cầu goal đã đủ target; backend tạo EXPENSE, release reserve và complete atomically. Refetch goal, transactions, accounts, budget/report.

## 6. Recurring Transactions → hiển thị và quản lý lịch

- Schedule là template. Occurrence là snapshot theo revision/date. Transaction chỉ xuất hiện khi occurrence được confirm.
- Create/update schedule materialize/reconcile kỳ tương lai. Scheduler server chạy materialization hằng ngày `00:05 Asia/Ho_Chi_Minh`; mobile cũng có API manual materialization.
- List occurrence dùng `display_state` cho UI badge: UPCOMING/DUE/OVERDUE được suy từ PENDING + ngày business.
- Confirm lần đầu `201`; retry cùng dữ liệu `200` nên Flutter có thể xử lý retry an toàn. Confirmed transaction bị cancel thì occurrence trở lại PENDING.
- Pause suppress future pending occurrence; resume tính lại lịch. Không có delete schedule.
- Forecast ghép future-dated actual transaction và projected occurrence trong 30 ngày, chạy số dư theo thứ tự và trả deficit warnings. Event `materialized=false` là projection ảo; không được dùng `id` âm như occurrence ID để confirm.

## 7. Dashboard và dữ liệu tổng hợp

Khuyến nghị màn hình dashboard dùng `GET /reports/overview` làm nguồn chính, rồi bổ sung:

- `/accounts/summary`: breakdown cash/bank và counts;
- `/reports/cash-flow`: chart theo day/month/year;
- `/budgets`: card budget có summary;
- `/saving-goals`: card tiến độ;
- `/recurring-occurrences?state=DUE` và `OVERDUE`, hoặc `/reports/recurring`.

Backend đã tổng hợp, Flutter chỉ render/format:

- account balances + summary;
- budget spent/usage/effective budget/warnings;
- goal progress/planning/budget allocations;
- recurring balance forecast/warnings;
- toàn bộ report overview/cash-flow/category/account/budget/goal/recurring.

Flutter còn phải tự ghép cho UI (không có endpoint composite riêng):

- tên account/category vào Transaction vì TransactionResource chỉ trả ID;
- tên account/category vào RecurringSchedule/Occurrence;
- danh sách recent transactions trên dashboard (gọi `/transactions?per_page=...` riêng);
- trạng thái loading/empty/error và optimistic UI;
- mapping icon category từ chuỗi `icon` sang asset/widget;
- locale/currency/date formatting; tuyệt đối không tính tiền bằng binary floating point.

## 8. Cache invalidation matrix

| Mutation | Refetch/invalidate tối thiểu |
|---|---|
| Login/register | user, accounts, categories, dashboard |
| Account create/update | accounts, account summary, reports overview/accounts, forecasts |
| Category create/update/delete | categories; forms transaction/schedule |
| Transaction create/update/cancel | transactions, accounts, account summary, overview, account/cashflow/category reports, budgets; reservations nếu warning |
| Schedule create/update/pause/resume | schedules, occurrences, recurring forecast/report |
| Occurrence materialize/skip/reopen | occurrences, recurring forecast/report |
| Occurrence confirm | occurrences, transactions, accounts, budgets, dashboard/reports |
| Budget mutation | budgets, overview, budget report, goal projection |
| Goal mutation/contribution/release | goals, contributions, reservations, budgets, overview/reports |
| Goal completion/cancel | goals, contributions, reservations; completion thêm transactions/accounts/budgets/reports |

## 9. State/UI notes cho Figma

- Thiết kế money states gồm normal, warning, exceeded, reservation shortfall và recurring projected deficit.
- Goal card cần state: ON_TRACK, AT_RISK, NOT_FEASIBLE, OVERDUE, TARGET_REACHED, COMPLETED, CANCELLED; deadline có thể null.
- Recurring occurrence cần state: UPCOMING, DUE, OVERDUE, CONFIRMED, SKIPPED, SUPPRESSED.
- Lists có pagination trừ category tree và contribution history.
- Các mutation delete/logout trả 204 nên success UI không chờ JSON.
- Error form phải hỗ trợ nhiều message theo từng field (`errors[field][]`) và business conflict toàn form (`409 message`).
- Empty-state riêng cho report date range không có dữ liệu; series backend vẫn có bucket zero cho cash-flow/goal progress.
