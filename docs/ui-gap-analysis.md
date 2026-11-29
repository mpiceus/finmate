# FinMate UI Gap Analysis

## 1. Kết luận theo mức hoàn chỉnh

### Có thể triển khai với API hiện tại sau khi bổ sung state

- Login, register email/password, Google login.
- Dashboard cơ bản, account balance summary, recent transactions.
- Transaction list/filter Income/Expense.
- Add Expense cho category.
- Category list/tree và create category (cần mở rộng form fields).
- Cash-flow/category analysis theo day/month/year.
- Saving goal list/detail và contribution (cần sửa copy/semantics).
- Profile view và update full name.
- Logout.

### Có UI nhưng thiếu chức năng hoặc contract không khớp

- Register có phone/date of birth; backend không nhận.
- Profile edit có username/phone/email/avatar; backend chỉ đổi `full_name`.
- Search có free-text; backend không có search query.
- Add Expense không thể upload receipt; `image` chỉ là string URL.
- Saving “Add Savings” thiếu account/available balance và diễn đạt như expense.
- Analysis có weekly selector nhưng backend không có `group_by=week`.
- Category create thiếu category type, icon, need type, parent.
- Mọi list/detail thiếu loading, empty, pagination, retry và lookup fallback.
- Dashboard names cần join accounts/categories từ API khác.

### Có UI nhưng chưa có API

- Forgot/reset/change password, PIN và biometric management.
- Delete account.
- Notification feed/settings.
- Help/support chat/contact.
- Server-side theme/push preference, phone/date of birth/avatar.

### Backend có nghiệp vụ nhưng chưa có UI

- Full account management.
- Income, transfer, transaction detail/edit/cancel.
- Toàn bộ recurring schedules/occurrences/forecast.
- Toàn bộ budget CRUD/detail/warnings.
- Goal create/edit/cancel/release/complete/reservation details.
- Category edit/deactivate/hierarchy management.
- Account/budget/goal/recurring reports.

## 2. UI chưa phù hợp với các giới hạn backend

1. Không được dùng message text làm logic vì encoding chưa ổn định và không có stable error code.
2. Money/percentage phải giữ string Decimal/fixed-point; không dùng `double`.
3. Contribution là reserve, không giảm current balance. UI phải hiển thị Current / Reserved / Available.
4. Future-dated transaction là actual tương lai nhưng chưa tác động current balance.
5. Pending recurring không tính budget; confirmation mới tạo transaction.
6. Budget là tổng chi theo thời gian, không phải category envelope.
7. Transaction/schedule/occurrence không embed account/category name; UI cần lookup cache và fallback ID.
8. Forecast event ảo có thể mang ID âm; action phải dựa vào `materialized` và `occurrence_id`.
9. Delete là soft transition ở nhiều resource và thường trả 204 body rỗng.
10. Goal forecast và summary hiện cùng shape; không vẽ time-series riêng từ endpoint forecast.

## 3. Thành phần UI cần bổ sung

- Shared async states: skeleton, inline retry, full-page error, empty filtered/unfiltered, pagination/load-more.
- Shared error presenter: 401, 404, 409, 422 field arrays, 429, 500; không parse message thành code.
- Money block: current/reserved/available + shortfall.
- Status badges: account/category active; transaction future/cancelled; recurring 6 display states; budget 3 warnings; goal 7 planning states.
- Lookup placeholder `Account #id` / `Category #id`.
- Confirmation dialogs cho soft cancel/deactivate, pause/resume, goal release/complete.
- Date-range and group-by controls chỉ cho tham số backend hỗ trợ.
- Conflict recovery: refetch và giải thích state đã thay đổi.

## 4. API nên bổ sung (ngoài phạm vi thay đổi hiện tại)

Ưu tiên để UI hiện có có thể hoạt động đúng:

1. Stable `error_code` và sửa UTF-8 message.
2. Password reset/change nếu giữ các màn auth/security.
3. Free-text transaction search nếu giữ ô Search.
4. Notification APIs nếu giữ notification feed/settings.
5. User delete nếu giữ Delete Account.
6. Receipt upload nếu giữ camera/upload UX.
7. Nested/display names hoặc composite dashboard để giảm lookup joins (không bắt buộc để MVP chạy).

Không đề xuất API cho PIN/fingerprint server-side: biometric/PIN có thể là cơ chế local device, nhưng cần requirements bảo mật riêng trước khi thiết kế/triển khai.

## 5. Đề xuất màn hình bổ sung, giữ phong cách FinMate

Tái sử dụng top bar, cards, segmented controls, switches, bottom navigation, form fields, category icons, progress và accordion hiện có.

### P0 — luồng tài chính lõi

1. Transaction form chung với 3 mode Income / Expense / Transfer.
2. Transaction detail + edit + cancel + future badge.
3. Account list/detail/create/edit/inactivate.
4. Global loading/empty/error/validation/conflict states.
5. Category create/edit form đầy đủ contract.

### P1 — planning đã có backend

6. Budget list/detail/create/edit/deactivate + warning states.
7. Saving goal create/edit/cancel; contribution account picker; history/release; completion allocation.
8. Recurring schedule list/detail/form/pause/resume.
9. Occurrence inbox/detail/confirm/skip/reopen và forecast warning.

### P2 — analytics và quản trị

10. Report hub hoặc mở rộng Analysis cho account/budget/goal/recurring reports.
11. Category tree/inactive management.
12. Profile/settings cleanup: chỉ giữ field/action được hỗ trợ; các mục unsupported gắn “chưa khả dụng” hoặc loại khỏi scope.

## 6. Thứ tự triển khai đề xuất để duyệt

1. Chuẩn hóa shared states + error/money/date models trong UI spec.
2. Auth được backend hỗ trợ: login/register/Google/logout; loại khỏi MVP các auth screen không API.
3. Accounts + transaction CRUD/transfer vì là nền cho balance, budget, reports và recurring.
4. Dashboard + lookup caches + categories.
5. Budgets và saving goals/reservations.
6. Recurring schedules/occurrences/forecast.
7. Analytics/report screens.
8. Chỉ sau khi backend scope được duyệt mới làm password reset, notification, delete account, support chat và receipt upload.

## 7. Giới hạn của lần audit

- Figma được đọc bằng plugin ở chế độ read-only; không sửa node.
- Đã lấy page/frame inventory, text/copy, local styles, component sets, instance usage, IA và reaction counts. Truy vấn compact cuối để xuất toàn bộ cạnh prototype bị giới hạn lượt gọi của Figma Starter; vì vậy luồng điều hướng được tổng hợp từ IA, tên frame, controls và reactions đã đọc, không tuyên bố là bảng exhaustive từng hotspot.
- Bốn tài liệu backend không có trong working tree `main`; chúng được đọc nguyên bản từ `origin/feature:docs/...`.
- Không chạy test, không gọi backend runtime, không sửa Flutter/Backend.
