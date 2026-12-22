# FinMate API Contracts cho Flutter

> Contract được trích trực tiếp từ Backend tại 2026-10-27. Không tự thêm endpoint/field. Các số tiền từ Eloquent `decimal:2` và SQL aggregate được trả chủ yếu dưới dạng **string** (`"1000.00"`), Flutter không nên parse bằng `double` cho tính toán tiền.

## 1. Envelope, auth và lỗi chung

Base URL nghiệp vụ: `/api/v1`.

Header cho API protected:

```http
Authorization: Bearer <token>
Accept: application/json
Content-Type: application/json
```

Success JSON thông thường:

```json
{"success": true, "data": {}, "message": "localized message"}
```

List pagination:

```json
{"current_page": 1, "per_page": 15, "total": 42, "last_page": 3}
```

Lỗi chuẩn:

```json
{"success": false, "message": "Unauthenticated."}
```

```json
{
  "success": false,
  "message": "The given data was invalid.",
  "errors": {"field": ["validation message"]}
}
```

| Status | Khi nào |
|---|---|
| 200 | Read/update/action thành công; action idempotent đã thực hiện trước đó |
| 201 | Create; confirm occurrence lần đầu; contribution/release; complete goal lần đầu |
| 204 | Logout, soft-delete/cancel/deactivate thành công; body rỗng |
| 401 | Thiếu/sai Bearer token; sai credentials/Google token |
| 404 | Route model ID không tồn tại hoặc không thuộc user |
| 405 | Sai HTTP method |
| 409 | Vi phạm business invariant/concurrency state |
| 422 | Form Request hoặc reference/domain validation lỗi |
| 429 | Auth throttle quá 10 request/phút/IP |
| 500+ | `{success:false,message:"Internal server error."}`; không dựa vào nội dung chi tiết |

`message` đang có dấu hiệu mojibake trong source ở nhiều controller/service. Flutter nên dùng mã/state và field errors để điều khiển UI, không dùng `message` làm machine-readable key.

## 2. Shared response models

### User

`user_id:int`, `full_name:string`, `email:string`, `has_password:boolean`, `created_at:string|null` ISO-8601, `updated_at:string|null` ISO-8601. `has_password` is derived server-side from `password_hash !== null`; neither the hash nor the Google subject is serialized. This User representation is shared by profile and auth responses.

### Account

`account_id:int`, `account_name:string`, `account_type:CASH|REGULAR|SAVINGS`, `bank_name:string|null`, `bank_account_number:string|null`, `initial_balance:money-string`, `current_balance:money-string`, `status:ACTIVE|INACTIVE`, `created_at:string|null` ISO-8601.

### Category

`category_id:int`, `category_name:string`, `category_type:INCOME|EXPENSE`, `icon:string|null`, `need_type:REQUIRED|ESSENTIAL|WANT|null`, `status:ACTIVE|INACTIVE`, `parent_category_id:int|null`, `is_available_for_transactions:bool`, `children:Category[]` chỉ có khi gọi `tree=true`.

### Transaction

`transaction_id:int`, `account_id:int`, `category_id:int|null`, `transaction_type:INCOME|EXPENSE|TRANSFER`, `amount:money-string`, `transaction_date:string|null` ISO-8601, `note:string|null`, `location:string|null`, `image:string|null`, `destination_account_id:int|null`, `status:COMPLETED|CANCELLED`.

Không expose `schedule_id`, `recurring_occurrence_id`, `saving_goal_id`, dù model/database có các field này.

### RecurringSchedule

`schedule_id:int`, `account_id:int`, `category_id:int`, `name:string`, `transaction_type:INCOME|EXPENSE`, `amount:money-string`, `frequency:DAILY|WEEKLY|MONTHLY|YEARLY`, `start_date/end_date/next_occurrence:YYYY-MM-DD|null`, `status:ACTIVE|PAUSED|COMPLETED`, `revision:int`.

### RecurringOccurrence

`occurrence_id:int`, `schedule_id:int`, `occurrence_date:YYYY-MM-DD`, `status:PENDING|CONFIRMED|SKIPPED|SUPPRESSED`, `display_state:UPCOMING|DUE|OVERDUE|CONFIRMED|SKIPPED|SUPPRESSED`, `name:string`, `transaction_type:INCOME|EXPENSE`, `amount:money-string`, `account_id:int`, `category_id:int`, `schedule_revision:int`, `transaction:Transaction|null`, `created_at/updated_at:ISO-8601|null`.

### Budget

`budget_id:int`, `name:string`, `limit_amount:money-string`, `start_date/end_date:YYYY-MM-DD`, `alert_threshold:decimal-string`, `status:ACTIVE|INACTIVE`, `summary:BudgetSummary`.

`BudgetSummary`: `limit_amount`, `spent_amount`, `remaining_amount`, `usage_percentage`, `warning_status:NORMAL|WARNING|EXCEEDED`, `total_goal_allocation`, `effective_budget`, `remaining_effective_budget`, `remaining_budget_days:int`, `daily_spending_capacity:money-string|null`, `goal_allocations:array`, `goal_allocation_historical_snapshot:bool`, `planning_warnings:[{code,message,suggestion}]`.

### SavingGoal và GoalContribution

SavingGoal: `goal_id:int`, `name:string`, `target_amount:money-string`, `start_date/deadline:YYYY-MM-DD|null`, `description:string|null`, `status:IN_PROGRESS|COMPLETED|CANCELLED`, `summary:GoalProjection`.

GoalProjection: `saved_amount`, `remaining_amount`, `progress_percentage`, `target_reached:bool`, `remaining_days:int|null`, `required_daily_saving:money-string|null`, `planning_status:TARGET_REACHED|ON_TRACK|AT_RISK|NOT_FEASIBLE|OVERDUE|COMPLETED|CANCELLED`, `forecast_basis:string|null`, `budget_allocations:array`.

GoalContribution: `contribution_id:int`, `goal_id:int`, `account_id:int`, `amount:money-string`, `contribution_date:YYYY-MM-DD`, `note:string|null`, `entry_type:CONTRIBUTION|RELEASE`, `source_contribution_id:int|null`.

## 3. Authentication & Users

### POST `/auth/register`

- Required: `full_name` string max 100; `email` valid/max 255/unique; `password` string min 8; `password_confirmation` phải khớp (`confirmed`).
- Normalization: trim name; lowercase + trim email.
- `201`: `data = {user: User, token: string, token_type:"Bearer"}`.
- Side effects: tạo đúng một CASH account mặc định và default categories trong cùng transaction.
- Errors: `422` validation/duplicate email; `429` throttle.

### POST `/auth/login`

- Required: `email` valid/max 255; `password` string. Email được lowercase/trim.
- `200`: cùng auth payload như register; mỗi lần login tạo token mới.
- `401`: credentials sai hoặc account Google không có password.

### POST `/auth/google`

- Required: `id_token` string max 8192.
- `200`: auth payload. User mới cũng được provision CASH/categories.
- `401`: Google token không hợp lệ. `409`: email đã thuộc account chưa link Google. `429`.

### POST `/auth/logout`

- Bearer; xóa **current access token**; `204` body rỗng.

### GET `/auth/me`, GET `/users/me`

- `200 data={user:User}`. Hai endpoint cùng controller/contract.

### PATCH `/users/me`

- Optional: `full_name` (`sometimes|required|string|max:100`, trim).
- Prohibited: `email,user_id,google_id,password_hash,created_at,updated_at`.
- `200 data={user:User}`; payload rỗng hợp lệ và trả profile hiện tại.

### PATCH `/users/me/password`

- Bearer required. Payload: `current_password`, `password`, `password_confirmation`.
- `password` dùng cùng `Password::min(8)` và confirmation convention với đăng ký, đồng thời phải khác mật khẩu hiện tại được nhập.
- Sai mật khẩu hiện tại hoặc validation lỗi trả `422` theo Laravel validation envelope.
- Thành công trả `200 data={user:User}`. Password hash không bao giờ được serialize.
- Chính sách session: token hiện tại được giữ để thiết bị đang thao tác không bị logout; tất cả personal access token khác của user bị revoke.
- Clients use `has_password` to show password change only for accounts with an existing password. The endpoint independently verifies the current password; an account without a password receives `422` for `current_password`.

### POST `/internal/scheduler/recurring-materialization`

- Internal deployment endpoint; không thuộc Flutter/user-facing API. Không gửi Bearer token.
- Required header: `X-Scheduler-Secret`, so sánh constant-time với server-only `SCHEDULER_SECRET`.
- Server secret thiếu hoặc ngắn hơn 32 ký tự: `503`; credential thiếu/sai: `401` generic.
- `200 data={created_count:int}`. Gọi cùng `OccurrenceMaterializationService::materializeAll()` với Artisan command.
- Chỉ tạo occurrence snapshot `PENDING`; không confirm, không tạo Transaction và không thay đổi Account balance.
- Idempotency/concurrency dựa trên per-user advisory transaction lock, schedule row lock và unique `(schedule_id,occurrence_date)`.
- Route/workflow đang chờ GitHub Actions CI, Render deploy và manual dispatch verification; chưa được phân loại VERIFIED RUNNING.

## 4. Accounts

### GET `/accounts`

- Query optional: `type` enum account type; `status`; `page>=1`; `per_page 1..100` default 15; `sort` in `account_name,account_type,initial_balance,status,created_at` default `created_at`; `direction asc|desc` default desc.
- `200 data={accounts:Account[],pagination}`.

### POST `/accounts`

- Required: `account_name` string/max100, `account_type` enum.
- `bank_name` string/max100 và `bank_account_number` string/max50: required trừ CASH; nullable theo validator.
- Optional: `initial_balance` numeric/min0/decimal 0..2/max `9999999999999.99`, default 0.
- Prohibited: `status,user_id,account_id,current_balance`.
- `201 data={account:Account}`. Business: không cho tạo CASH; duplicate `(bank_name case-insensitive, bank_account_number)` trong cùng user → `409`.

### GET `/accounts/{id}`; PATCH `/accounts/{id}`

- GET `200 data={account:Account}`.
- PATCH optional: `account_name`; `bank_name`; `bank_account_number`; `initial_balance`; `status ACTIVE|INACTIVE`. Prohibited `account_type,user_id,account_id,current_balance`.
- CASH không được inactive/không nhận bank fields. `initial_balance` không đổi được sau khi account từng xuất hiện ở source hoặc destination của bất kỳ transaction nào, kể cả cancelled. Business conflict → `409`; field rule → `422`.

### GET `/accounts/summary`

`200 data={total_balance,active_total_balance,all_total_balance,cash_balance,bank_balance,accounts_count:int,all_accounts_count:int}`. Chỉ transaction COMPLETED có `transaction_date <= current time` tác động current balance; transfer trừ source/cộng destination.

## 5. Categories

### GET `/categories`

- Query: `type INCOME|EXPENSE`, `status`, `parent_id:int|null`, `tree:boolean`, pagination, `sort` in `category_name,category_type,status,category_id`, `direction`.
- `tree=false`/omitted: `data={categories:Category[],pagination}`.
- `tree=true`: `data={categories:Category[]}` không pagination; mỗi node có `children`.

### POST `/categories`

- Required: `category_name` string/max100; `category_type INCOME|EXPENSE`.
- Optional nullable: `icon` string/max100, `need_type` enum, `parent_category_id` int>=1.
- Prohibited: `status,user_id,category_id`.
- `need_type` chỉ cho EXPENSE; parent phải cùng user/cùng type; `201 data={category}`.

### GET/PATCH/DELETE `/categories/{id}`

- GET/PATCH: `data={category}`.
- PATCH cho `category_name,icon,need_type,parent_category_id,status`; cấm đổi `category_type`; kiểm tra self-parent/cycle/same-type.
- DELETE chỉ đặt INACTIVE, `204`. `is_available_for_transactions=false` nếu node hoặc bất kỳ ancestor nào inactive/missing/cycle.

## 6. Transactions

### GET `/transactions`

- Query: `type INCOME|EXPENSE|TRANSFER`; `status`; `account_id`; `category_id`; `date_from`; `date_to>=date_from`; pagination; sort `transaction_date|amount|transaction_id`; direction.
- Filter account khớp source **hoặc** destination. `200 data={transactions:Transaction[],pagination}`.

### POST `/transactions`

- Required: `account_id`, `transaction_type`, `amount>0` decimal<=2/max, `transaction_date:date`.
- `category_id`: required unless TRANSFER, nullable int. Với INCOME/EXPENSE phải thuộc user, đúng type, available.
- `destination_account_id`: required iff TRANSFER, nullable int, khác source. Với INCOME/EXPENSE phải null/absent.
- Optional nullable: `note:string`, `location:string max255`, `image:string max2048` (chỉ là chuỗi/URL contract, không upload multipart).
- Prohibited: `status,schedule_id,saving_goal_id,user_id,transaction_id,current_balance`.
- `201 data={transaction:Transaction,reservation_warnings:AccountReservationSummary[]}`.
- Source/destination phải ACTIVE và thuộc user. Mọi transaction được tạo `COMPLETED`. Nếu timeline theo `(transaction_date,transaction_id)` làm account âm → `409`; toàn transaction rollback.

### GET/PATCH/DELETE `/transactions/{id}`

- GET `200 data={transaction, reservation_warnings:[]}` (helper luôn thêm array rỗng).
- PATCH optional các field nhập trừ `transaction_type` bị prohibited. Service merge dữ liệu cũ rồi validate lại; cancelled hoặc transaction tạo bởi goal completion không sửa được (`409`). Response có warnings.
- DELETE soft-cancel `204`; cancelled lần hai hoặc goal-completion transaction → `409`; nếu transaction từ occurrence thì occurrence quay về PENDING. Hủy cũng bị từ chối nếu làm timeline sau đó âm.

## 7. Recurring Schedules & Occurrences

### Schedule list/create/update/actions

- GET query: `type INCOME|EXPENSE`, `status ACTIVE|PAUSED|COMPLETED`, `account_id`, pagination, sort `name|start_date|next_occurrence|schedule_id`, direction.
- POST required: `account_id,category_id,name(max100),transaction_type,amount,frequency,start_date`; optional nullable `end_date>=start_date`; protected fields bị cấm.
- PATCH optional: `account_id,category_id,name,amount,frequency,start_date,end_date`; cấm đổi `transaction_type,status,next_occurrence,revision,schedule_id,user_id`. Cross-field date được service kiểm lại.
- POST pause/resume: body không có contract; `200 data={schedule}`. Invalid transition → `409`.
- Account/category phải active/available, thuộc user, category đúng type. Tạo/sửa materialize/reconcile occurrence; future occurrence không còn phù hợp chuyển SUPPRESSED, không hard-delete.

### GET `/recurring-occurrences`

- Query: `schedule_id`, `account_id`, `type INCOME|EXPENSE`, `state UPCOMING|DUE|OVERDUE|PENDING|CONFIRMED|SKIPPED|SUPPRESSED`, dates, pagination, sort `occurrence_date|snapshot_amount|occurrence_id`, direction.
- Không truyền state: loại SUPPRESSED. `display_state` phân PENDING theo business date.
- `200 data={occurrences:RecurringOccurrence[],pagination}`.

### Occurrence actions

- Materialization: POST no body contract; `200 data={created_count:int}`; horizon mặc định 30 ngày.
- GET `{id}`: `data={occurrence}`.
- Confirmation body optional overrides: `account_id`, `amount`, `transaction_date`, `note`; các field khác bị cấm. Tạo transaction từ snapshot category/type/schedule. `201 data={occurrence,transaction}`; gọi lại cùng dữ liệu `200`; khác dữ liệu hoặc state không hợp lệ `409`.
- Skip/reopen: no body contract; `200 data={occurrence}`. Chỉ pending có thể skip; chỉ skipped có thể reopen (reopen pending là idempotent theo service); invalid state `409`.

### GET `/recurring-forecasts`

- Query optional `account_id:int>=1` và phải thuộc user.
- `data={timezone,from,through,accounts,events,warnings}`.
- Account item: `{account_id,current_balance,projected_balance}`.
- Event: `{kind:ACTUAL|PROJECTED,date,order,id,type,amount,account_id,destination_account_id,transaction_id,occurrence_id,name,projected_balance}`; projected còn có `schedule_id,materialized`.
- Warning: `{account_id,occurrence_id,schedule_id,expected_date,schedule_name,projected_balance,deficit_amount}`.

## 8. Budgets

### List/create/update/delete

- GET query: `status`, overlapping `date_from/date_to`, pagination, sort `name|limit_amount|start_date|end_date|budget_id`, direction. Mỗi item đã có full summary.
- POST required: `name,max100`, `limit_amount>0`, `start_date`, `end_date>=start_date`; optional `alert_threshold 0..100 decimal<=2`, default `80.00`; protected fields cấm.
- PATCH optional cùng fields + status. Date cuối được service kiểm sau merge.
- Không cho hai ACTIVE budget của cùng user overlap → `409`.
- DELETE chuyển INACTIVE, vẫn đọc lịch sử/summary được, `204`.

### GET `/budgets/{id}/summary`

`data={budget_id,summary:BudgetSummary}`. `spent_amount` chỉ tính completed EXPENSE trong kỳ tới thời điểm hiện tại. Pending recurring không tính. Goal allocation có thể làm effective budget âm nhưng trả structured warnings, không chặn create goal.

## 9. Saving Goals & Contributions

### Goal CRUD/projection

- GET list query: `status`, pagination, sort `name|target_amount|start_date|deadline|goal_id`, direction; mỗi goal có summary.
- POST: required `name,max100`, `target_amount>0`, `start_date`; optional nullable `deadline>=start_date`, `description`; protected fields cấm.
- PATCH optional cùng fields; chỉ IN_PROGRESS; target không được thấp hơn saved amount.
- DELETE: cancel + release toàn bộ reserve còn lại; completed không cancel được; `204`.
- Summary và forecast hiện trả cùng shape: `data={goal_id,...GoalProjection}`.

### Reservations/contributions/releases

- Reservations: `data={accounts:[{account_id,current_balance,reserved_balance,available_balance,reservation_shortfall}]}`.
- GET contributions: `data={contributions:GoalContribution[]}`; sort date/id; không pagination.
- POST contribution: required `account_id,amount`; optional date/note; `201 data={contribution,goal_summary}`. Đây là **reserve logic**, không tạo transaction và không đổi current balance. Không vượt available balance hoặc goal target.
- POST release: required `amount`; optional date/note; `201 data={release,goal_summary}`. Release là entry mới, không sửa/xóa contribution gốc.
- POST completion: required `expenses` array min1; mỗi item cần `account_id,category_id,amount`, optional `transaction_date,note`. Tạo EXPENSE transactions atomically, release reserve, đặt COMPLETED. `201 data={goal,transactions}`; gọi lại trả `200` và danh sách transaction đã tạo.

## 10. Reports

Query chung: `date_from:date`, `date_to:date>=date_from`, khoảng tối đa 3660 ngày; `group_by:day|month|year`; `type:INCOME|EXPENSE`. Default range: đầu tháng hiện tại đến hiện tại theo `Asia/Ho_Chi_Minh`. Metadata chung: `timezone,currency:"VND",date_from,date_to,actual_through`.

- Overview: `period_metrics` (metadata + `total_income,total_expense,net_cash_flow`), `current_snapshot` (`as_of,total_current_balance,total_reserved_balance,total_available_balance,active_budgets,active_saving_goals,upcoming_recurring_occurrences`), `warning_summary`, `future_dated_transactions`.
- Cash flow: metadata + `group_by,total_income,total_expense,net_cash_flow,time_series:[{period,income,expense,net_cash_flow}],future_dated_transactions`.
- Categories: metadata + `transaction_type,total_amount,transaction_count,hierarchy` recursive nodes (`category_id,category_name,direct_amount,aggregate_amount,percentage,direct_transaction_count,children`), `uncategorized`.
- Accounts: metadata + `accounts:[{account_id,account_name,account_type,status,income,expense,transfer_in,transfer_out,net_cash_flow,current_balance,reserved_balance,available_balance,reservation_shortfall}]`.
- Budgets: metadata + `budgets:[{budget_id,name,status,start_date,end_date,summary}]`.
- Saving goals: metadata + `group_by,goals`; mỗi goal chứa identity/target/status, toàn GoalProjection, `reservation_shortfalls`, `progress_time_series:[{period,actual_saved}]`, `warnings:[{code}]`.
- Recurring: metadata + `actual:{confirmed_income,confirmed_expense,net_cash_flow,transaction_count}`, `occurrences:{upcoming_count,due_count,overdue_count}`, `forecast` full forecast shape.

## 11. Mức độ xác minh

- **Đã triển khai:** tất cả endpoint liệt kê ở trên đều có route + controller callable; `route:list` xác nhận registration.
- **Đã có feature test trong repository:** auth/users, accounts, categories, transactions, recurring, budgets, saving goals/contributions, reports, health. Theo chỉ dẫn hiện tại, tài liệu không chạy lại suite.
- **Response suy ra từ code:** field/shape chi tiết trong tài liệu được lấy từ Resource, controller và service; đây là nguồn chính xác nhất cho client hiện tại.
- **Xác minh thực tế trong phiên tài liệu:** chỉ xác minh registration bằng `route:list`; không gọi API/database. Không gắn nhãn runtime-verified cho payload trong phiên này.
- **Route có nhưng chưa hoàn thiện:** không phát hiện stub/TODO/controller rỗng trong `routes/api.php`. Các “gap” sản phẩm/client được ghi riêng, không bị gọi nhầm là endpoint đã có.
