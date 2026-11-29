# FinMate Screen ↔ API Mapping

> Base path `/api/v1`; trừ auth, mọi endpoint cần Bearer token. Money/percentage là string; date-only là `YYYY-MM-DD`; không suy diễn field ngoài contract. Tất cả màn hình cần loading, retry error, 401 global và 500 generic; list cần empty + pagination.

## 1. Launch, onboarding và authentication

| Màn hình | Chức năng/thao tác | API, request | Response dùng | State/gap |
|---|---|---|---|---|
| Splash/Launch/Onboarding | Điều hướng local | Không API | — | Local loading; quyết định session bằng token + `GET /users/me` |
| Login | Email/password, Google | `POST /auth/login` `{email,password}`; `POST /auth/google` `{id_token}` | `user`, `token`, `token_type` | 401 credential, 422 fields, 429; Google conflict 409 |
| Create Account | Đăng ký | `POST /auth/register` `{full_name,email,password,password_confirmation}` | auth payload | Bỏ phone/date of birth vì API không nhận |
| Forgot/PIN/New password/Fingerprint | Khôi phục/xác thực | Không có API | — | Chỉ đánh dấu unsupported; không giả lập |

Sau auth: bootstrap `GET /users/me`, có thể song song `/accounts/summary`, `/reports/overview`, `/transactions?per_page=N` và lookup `/accounts`, `/categories`.

## 2. Home, account balance, quick analysis, notifications

| Màn hình | API cần gọi | Request | Fields hiển thị / dữ liệu phụ | State/gap |
|---|---|---|---|---|
| Home dashboard | `GET /reports/overview`; `GET /transactions`; `GET /accounts/summary`; tùy card: `GET /saving-goals`, `/budgets` | report dates tùy chọn; transactions `per_page,sort=transaction_date,direction=desc` | Overview `period_metrics`, `current_snapshot`, `warning_summary`, `future_dated_transactions`; transaction fields; account summary | Join account/category names từ `/accounts` + `/categories`; empty từng card, partial error; không có composite API |
| Account Balance | `GET /accounts/summary`; `GET /accounts`; `GET /transactions` | account filters/page | balances, counts, Account fields, recent Transaction | Thiếu màn account management; future transaction không tác động current balance |
| Quick Analysis | `GET /reports/overview`; `GET /reports/cash-flow`; `GET /reports/saving-goals` | `date_from,date_to,group_by` | totals, time series, goal progress | Backend group_by chỉ day/month/year; “weekly” phải dùng date range + day buckets, không gửi `week` |
| Notifications | Không có endpoint | — | — | UI ngoài contract; có thể thay bằng local/in-app derived alerts nhưng đó cần requirements riêng |

## 3. Transactions và search/calendar

| Màn hình | API/request | Response/lookup | User actions và state |
|---|---|---|---|
| Transaction list/tabs | `GET /transactions` với `type,status,account_id,category_id,date_from,date_to,page,per_page,sort,direction` | `transactions,pagination`; join names qua `/accounts`, `/categories` | Filter, paginate, open detail; empty theo filter; fallback `#id` nếu lookup thiếu |
| Search | Cùng `GET /transactions` | Không có free-text search param | Figma có ô Search nhưng backend chỉ filter structured; cần bỏ search text hoặc bổ sung API |
| Calendar | `GET /transactions?date_from&date_to`; `GET /reports/categories` | transaction ngày; category hierarchy/percentage | Chọn ngày/range; zero-data state |
| Add Income/Expense | `POST /transactions` | Request: `account_id,transaction_type,amount,transaction_date`; category bắt buộc cho income/expense; optional `note,location,image` | Trước form: active `/accounts`, available `/categories?type=...`; response `transaction,reservation_warnings` | `image` là URL/string, không upload; 409 timeline; warnings reservation |
| Add Transfer | `POST /transactions` | `transaction_type=TRANSFER,account_id,destination_account_id,amount,transaction_date`, category absent/null | Active accounts | Chưa có UI; source ≠ destination |
| Detail/Edit/Cancel | `GET/PATCH/DELETE /transactions/{id}` | PATCH không được đổi type; DELETE 204 | Chưa có UI; cancelled/goal-completion conflict 409; refetch aggregates |

## 4. Categories

| Màn hình | API/request | Response/actions | State/gap |
|---|---|---|---|
| Category grid/tree | `GET /categories?tree=true` hoặc paged list | Category identity, icon, need type, status, parent, availability, children | Existing icons require string mapping; empty by type |
| Category detail/history | `GET /categories/{id}` + `GET /transactions?category_id={id}` | Category + transactions; account names from lookup | Category totals in Figma should come from `/reports/categories`, not client floating-point sum |
| New category | `POST /categories` | `{category_name,category_type,icon?,need_type?,parent_category_id?}` | Figma popup only has name; must add type, optional icon/need type/parent |
| Edit/deactivate | `PATCH/DELETE /categories/{id}` | editable name/icon/need type/parent/status; DELETE 204 | Chưa có UI; explain soft deactivate and unavailable descendants |

## 5. Saving goals

| Màn hình | API/request | Response/actions | State/gap |
|---|---|---|---|
| Savings list | `GET /saving-goals`; optionally `/saving-goals/reservations` | Goal + summary; account current/reserved/available | Render all planning states; empty CTA |
| Goal detail | `GET /saving-goals/{id}`; `/summary`; `/contributions` | target, saved, remaining, progress, deadline/planning; immutable contribution/release ledger | Figma deposits must not be described as expenses/current-balance deduction |
| Add Savings | `POST /saving-goals/{id}/contributions` | `{account_id,amount,contribution_date?,note?}` → `contribution,goal_summary` | Must choose account and display available balance; 409/422 |
| Release | `POST /saving-goals/{id}/contributions/{cid}/releases` | `{amount,date?,note?}` | Chưa có UI |
| Create/Edit/Cancel | `POST/PATCH/DELETE /saving-goals...` | name,target,start,deadline?,description?; DELETE 204 | Chưa có UI |
| Complete | `POST /saving-goals/{id}/completion` | `{expenses:[{account_id,category_id,amount,transaction_date?,note?}]}` | Chưa có UI; needs allocation form and idempotent result handling |

## 6. Analysis/reports

| Figma view | Endpoint | Fields |
|---|---|---|
| Daily/Weekly/Monthly/Yearly cash flow | `GET /reports/cash-flow` | totals + `time_series`; use `group_by=day/month/year`; weekly = bounded daily range |
| Category/spends chart | `GET /reports/categories?type=EXPENSE` | `total_amount,transaction_count,hierarchy,uncategorized` |
| Account report | `GET /reports/accounts` | flow + current/reserved/available by account |
| Budget report | `GET /reports/budgets` | intersecting budgets + full summary |
| Goal report | `GET /reports/saving-goals` | projection, progress series, shortfalls, warnings |
| Recurring report | `GET /reports/recurring` | actual, occurrence counts, forecast |

Mọi report nhận `date_from,date_to,group_by,type`, nhưng một số query được validator chấp nhận mà endpoint không dùng. UI chỉ gửi tham số có tác dụng. Empty range phải hiển thị zero/empty đúng shape backend.

## 7. Profile, settings, help và logout

| Màn hình | API/request | Mapping/gap |
|---|---|---|
| Profile | `GET /users/me` | Chỉ `user_id,full_name,email,timestamps`; không phone/avatar |
| Edit Profile | `PATCH /users/me` `{full_name}` | Email/phone/avatar/theme/push là read-only local hoặc unsupported |
| Logout | `POST /auth/logout` | 204; luôn xóa local token sau response |
| Password/PIN/Fingerprint/Delete account | Không có API | Không triển khai server action |
| Notification settings/feed | Không có API | Không triển khai remote preferences/feed |
| Help/Support/Terms | Không có API | Static/local content hoặc cần backend ngoài scope |

## 8. Recurring và budgets (chưa có màn hình)

- Schedules: `GET/POST /recurring-schedules`, `GET/PATCH /{id}`, `POST /{id}/pause|resume`.
- Occurrences: `GET /recurring-occurrences`, detail, confirmation, skip, reopen; manual materialization.
- Forecast: `GET /recurring-forecasts?account_id?`; chỉ event có `materialized=true` và `occurrence_id` mới được confirm.
- Budgets: list/create/detail/update/deactivate + `/budgets/{id}/summary`; render `warning_status`, effective budget, daily capacity, allocations and planning warnings.

## 9. Mutation invalidation

Sau mutation, không tự cộng/trừ balance lâu dài. Refetch theo ma trận `api-flow.md`: transaction → accounts/summary/overview/reports/budgets; occurrence confirm → thêm transactions; goal mutation → goals/contributions/reservations/budgets/overview; schedule mutation → schedules/occurrences/forecast.

