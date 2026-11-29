# FinMate Backend API Inventory

> Snapshot: 2026-10-27. Nguồn sự thật: `backend/routes/api.php`, `backend/bootstrap/app.php` và `php artisan route:list`. Không đọc `.env`, không dùng credential/token. Base path API nghiệp vụ: `/api/v1`.

## Quy ước

- `Public`: không cần token. Ba API auth bị giới hạn `10 request/phút/IP` (`throttle:auth`).
- `Bearer`: cần `Authorization: Bearer <Sanctum plain-text token>` (`auth:sanctum`).
- Mọi resource theo user đều được scope theo user đang đăng nhập; ID của user khác thường trả `404`, không phải `403`.
- Trừ `204`, response thành công nghiệp vụ có dạng `{ "success": true, "data": ..., "message": "..." }`.
- Ký hiệu xác minh: **T** = route/contract có feature test trong repository; **C** = xác nhận từ code/route nhưng không khẳng định đã gọi runtime trong lần rà soát này. Theo yêu cầu, không chạy lại test.

## Authentication & Users

| Method | Endpoint | Chức năng | Auth | Kết quả | Mức |
|---|---|---|---|---|---|
| POST | `/api/v1/auth/register` | Đăng ký, tạo CASH account + category mặc định, cấp token | Public, throttled | `201` user + token | T |
| POST | `/api/v1/auth/login` | Đăng nhập email/password, cấp token mới | Public, throttled | `200` user + token | T |
| POST | `/api/v1/auth/google` | Xác minh Google ID token, tìm/tạo user, cấp token | Public, throttled | `200` user + token | T |
| POST | `/api/v1/auth/logout` | Xóa token hiện tại | Bearer | `204` | T |
| GET | `/api/v1/auth/me` | Alias lấy profile | Bearer | `200` user | T |
| GET | `/api/v1/users/me` | Lấy profile chuẩn | Bearer | `200` user | T |
| PATCH | `/api/v1/users/me` | Đổi `full_name` | Bearer | `200` user | T |
| PATCH | `/api/v1/users/me/password` | Đổi mật khẩu, giữ token hiện tại và revoke các token khác | Bearer | `200` user | T — chờ deploy/CI |

## Accounts

| Method | Endpoint | Chức năng | Auth | Kết quả | Mức |
|---|---|---|---|---|---|
| GET | `/api/v1/accounts` | Danh sách/filter/sort/page, kèm số dư hiện tại | Bearer | `200` list + pagination | T |
| POST | `/api/v1/accounts` | Tạo REGULAR/SAVINGS; CASH không cho tạo | Bearer | `201` account | T |
| GET | `/api/v1/accounts/summary` | Tổng số dư active/all, cash/bank, số account | Bearer | `200` aggregate | T |
| GET | `/api/v1/accounts/{account}` | Chi tiết account + current balance | Bearer | `200` account | T |
| PATCH | `/api/v1/accounts/{account}` | Sửa metadata/status/initial balance có điều kiện | Bearer | `200` account | T |

Không có API xóa account. Inactivate qua PATCH; CASH không được inactivate.

## Categories

| Method | Endpoint | Chức năng | Auth | Kết quả | Mức |
|---|---|---|---|---|---|
| GET | `/api/v1/categories` | List hoặc tree category, filter/sort/page | Bearer | `200` categories | T |
| POST | `/api/v1/categories` | Tạo category | Bearer | `201` category | T |
| GET | `/api/v1/categories/{category}` | Chi tiết category | Bearer | `200` category | T |
| PATCH | `/api/v1/categories/{category}` | Sửa category/status/parent | Bearer | `200` category | T |
| DELETE | `/api/v1/categories/{category}` | Soft deactivate (`status=INACTIVE`) | Bearer | `204` | T |

## Transactions

| Method | Endpoint | Chức năng | Auth | Kết quả | Mức |
|---|---|---|---|---|---|
| GET | `/api/v1/transactions` | List/filter/sort/page transaction | Bearer | `200` list + pagination | T |
| POST | `/api/v1/transactions` | Tạo INCOME/EXPENSE/TRANSFER | Bearer | `201` transaction + reservation warnings | T |
| GET | `/api/v1/transactions/{transaction}` | Chi tiết transaction | Bearer | `200` transaction | T |
| PATCH | `/api/v1/transactions/{transaction}` | Sửa transaction; không đổi type | Bearer | `200` transaction + warnings | T |
| DELETE | `/api/v1/transactions/{transaction}` | Soft cancel (`status=CANCELLED`) | Bearer | `204` | T |

## Recurring Schedules / Occurrences / Forecast

| Method | Endpoint | Chức năng | Auth | Kết quả | Mức |
|---|---|---|---|---|---|
| GET | `/api/v1/recurring-schedules` | List/filter/page lịch định kỳ | Bearer | `200` schedules + pagination | T |
| POST | `/api/v1/recurring-schedules` | Tạo lịch và materialize occurrence | Bearer | `201` schedule | T |
| GET | `/api/v1/recurring-schedules/{schedule}` | Chi tiết lịch | Bearer | `200` schedule | T |
| PATCH | `/api/v1/recurring-schedules/{schedule}` | Sửa lịch, tăng revision, reconcile future occurrence | Bearer | `200` schedule | T |
| POST | `/api/v1/recurring-schedules/{schedule}/pause` | Pause lịch | Bearer | `200` schedule | T |
| POST | `/api/v1/recurring-schedules/{schedule}/resume` | Resume lịch | Bearer | `200` schedule | T |
| GET | `/api/v1/recurring-occurrences` | List kỳ đã materialize theo state/date | Bearer | `200` occurrences + pagination | T |
| POST | `/api/v1/recurring-occurrences/materialization` | Materialize lịch của user đến forecast horizon | Bearer | `200` `created_count` | T |
| POST | `/api/v1/internal/scheduler/recurring-materialization` | Global recurring materialization for GitHub Actions | `X-Scheduler-Secret`, internal only | `200` `created_count`; `401` invalid; `503` unconfigured | T — chờ CI/deploy |
| GET | `/api/v1/recurring-occurrences/{occurrence}` | Chi tiết kỳ, có transaction confirmed | Bearer | `200` occurrence | T |
| POST | `/api/v1/recurring-occurrences/{occurrence}/confirmation` | Xác nhận kỳ thành transaction | Bearer | `201` lần đầu, `200` idempotent | T |
| POST | `/api/v1/recurring-occurrences/{occurrence}/skip` | Bỏ qua kỳ pending | Bearer | `200` occurrence | T |
| POST | `/api/v1/recurring-occurrences/{occurrence}/reopen` | Mở lại kỳ skipped | Bearer | `200` occurrence | T |
| GET | `/api/v1/recurring-forecasts` | Dự báo số dư 30 ngày từ actual future + projected occurrence | Bearer | `200` aggregate forecast | T |

Không có delete schedule; vòng đời dùng pause/resume và tự chuyển COMPLETED khi quá `end_date`.

## Budgets

| Method | Endpoint | Chức năng | Auth | Kết quả | Mức |
|---|---|---|---|---|---|
| GET | `/api/v1/budgets` | List budget kèm summary | Bearer | `200` budgets + pagination | T |
| POST | `/api/v1/budgets` | Tạo active budget không chồng lấn | Bearer | `201` budget + summary | T |
| GET | `/api/v1/budgets/{budget}` | Chi tiết + summary | Bearer | `200` budget | T |
| PATCH | `/api/v1/budgets/{budget}` | Sửa budget/status | Bearer | `200` budget | T |
| DELETE | `/api/v1/budgets/{budget}` | Soft deactivate | Bearer | `204` | T |
| GET | `/api/v1/budgets/{budget}/summary` | Spending + goal allocation + cảnh báo | Bearer | `200` aggregate | T |

## Saving Goals & Goal Contributions

| Method | Endpoint | Chức năng | Auth | Kết quả | Mức |
|---|---|---|---|---|---|
| GET | `/api/v1/saving-goals` | List goal kèm projection | Bearer | `200` goals + pagination | T |
| POST | `/api/v1/saving-goals` | Tạo goal | Bearer | `201` goal + summary | T |
| GET | `/api/v1/saving-goals/reservations` | Số dư current/reserved/available theo account | Bearer | `200` aggregate | T |
| GET | `/api/v1/saving-goals/{goal}` | Chi tiết goal + projection | Bearer | `200` goal | T |
| PATCH | `/api/v1/saving-goals/{goal}` | Sửa goal đang IN_PROGRESS | Bearer | `200` goal | T |
| DELETE | `/api/v1/saving-goals/{goal}` | Cancel goal và release phần reserve | Bearer | `204` | T |
| GET | `/api/v1/saving-goals/{goal}/summary` | Tiến độ + planning projection | Bearer | `200` aggregate | T |
| GET | `/api/v1/saving-goals/{goal}/forecast` | Hiện trả cùng projection với summary | Bearer | `200` aggregate | T |
| GET | `/api/v1/saving-goals/{goal}/contributions` | Lịch sử contribution/release | Bearer | `200` list, không pagination | T |
| POST | `/api/v1/saving-goals/{goal}/contributions` | Reserve tiền từ account | Bearer | `201` contribution + goal summary | T |
| POST | `/api/v1/saving-goals/{goal}/contributions/{contribution}/releases` | Giải phóng một phần/toàn phần contribution | Bearer | `201` release + goal summary | T |
| POST | `/api/v1/saving-goals/{goal}/completion` | Tạo expense, release reserve, complete goal | Bearer | `201` lần đầu, `200` idempotent | T |

## Analytics & Reports

Tất cả dùng chung query `date_from`, `date_to`, `group_by`, `type` (endpoint không dùng field vẫn chấp nhận vì cùng Form Request).

| Method | Endpoint | Dữ liệu tổng hợp trả sẵn | Auth | Mức |
|---|---|---|---|---|
| GET | `/api/v1/reports/overview` | Period metrics, current snapshot, warning counts | Bearer | T |
| GET | `/api/v1/reports/cash-flow` | Totals + time series day/month/year | Bearer | T |
| GET | `/api/v1/reports/categories` | Category hierarchy, amount/count/percentage | Bearer | T |
| GET | `/api/v1/reports/accounts` | Flow + current/reserved/available theo account | Bearer | T |
| GET | `/api/v1/reports/budgets` | Budget summaries giao kỳ report | Bearer | T |
| GET | `/api/v1/reports/saving-goals` | Goal projection + progress time series | Bearer | T |
| GET | `/api/v1/reports/recurring` | Confirmed actual + occurrence count + forecast | Bearer | T |

## Hạ tầng

| Method | Endpoint | Chức năng | Auth | Response |
|---|---|---|---|---|
| GET | `/api/health` | Liveness an toàn | Public | `200 {"status":"ok","service":"finmate-backend"}` |
| GET | `/up` | Laravel framework health route | Public | Framework response; không phải contract mobile nghiệp vụ |

Tổng cộng trong `routes/api.php`: **60 route nghiệp vụ** (tính GET/HEAD là một API), cộng `/api/health`; `/up` do framework đăng ký riêng.
