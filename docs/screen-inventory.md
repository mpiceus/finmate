# FinMate Screen Inventory

> Inventory lấy từ Light/Dark Mode và Information Architecture. Các frame A/B/C… được gộp thành một màn hình với state/step. “Có thiết kế” chỉ nói về UI hiện hữu, không khẳng định backend hỗ trợ.

## 1. Danh sách màn hình hiện có

| Nhóm | Màn hình/state trong Figma | Trạng thái |
|---|---|---|
| Launch | Splash; landing với Login/Sign Up/Forgot Password | Có thiết kế light/dark |
| Onboarding | 2 bước giới thiệu | Có thiết kế light/dark; nội dung tĩnh |
| Auth | Login; Create Account; Forgot Password; Security PIN; New Password; Fingerprint | UI đầy đủ về hình, nhưng forgot/reset/PIN/fingerprint không có API |
| Home | Dashboard; floating menu; notifications | Có thiết kế; dashboard cần nhiều API; notification không có API |
| Accounts | Account Balance + recent transactions | Có một màn hình tổng quan; thiếu account list/detail/create/edit |
| Quick Analysis | KPI và biểu đồ tuần | Có thiết kế |
| Transactions | All, Income, Expense; form Add Expense trong từng category | Có list/tab và form expense; thiếu detail/edit/cancel/transfer/add income |
| Analysis | Daily, Weekly, Monthly, Yearly, Search, Calendar/Spends/Categories | Có thiết kế; một số filter/biểu đồ không khớp trực tiếp contract |
| Categories | Grid; category detail/history; add expense; new category | Có cho các category mẫu; thiếu edit/deactivate/tree/need type |
| Savings | Saving goal list; Travel/House/Car/Wedding detail; Add Savings | Có thiết kế nhưng copy/action đang mô tả contribution như expense/deposit |
| Profile | Profile; Edit Profile | Có thiết kế; field phone/email/id không thể cập nhật theo API |
| Security | Change PIN, fingerprint add/delete, terms | Có UI, không có API tương ứng |
| Settings | Notification settings; password settings; delete account | Có UI, không có API tương ứng |
| Help | FAQ/contact; support chat list/detail | Có UI tĩnh, không có API |
| Session | Logout + confirmation | Có thiết kế và API |

## 2. Luồng điều hướng quan sát được

```text
Splash → Launch → Login / Sign Up / Forgot Password
Login → (PIN/Fingerprint trong prototype) → Home
Home ↔ Analysis ↔ Transactions ↔ Categories ↔ Profile (bottom navigation)
Home → Notifications / Account Balance / Quick Analysis / Transactions
Analysis → Daily / Weekly / Monthly / Yearly / Search / Calendar
Transactions → All / Income / Expense
Categories → Category detail → Add Expense
Categories → Savings → Goal detail → Add Savings
Categories → New Category
Profile → Edit Profile / Security / Settings / Help / Logout
Security → Change PIN / Fingerprint / Terms
Settings → Notifications / Password / Delete Account
Help → FAQ / Contact / Online Support
Logout → confirmation → Launch/Login
```

## 3. Màn hình backend yêu cầu nhưng chưa được thiết kế

- Account list, account detail, create REGULAR/SAVINGS, edit/inactivate account.
- Transaction detail, create Income, create Transfer, edit transaction, cancel confirmation, future-dated indicator.
- Recurring schedule list/detail/create/edit, pause/resume.
- Recurring occurrence list/detail, confirm/skip/reopen và manual materialization.
- Recurring 30-day forecast và projected deficit warning.
- Budget list/detail/create/edit/deactivate và summary/planning warnings.
- Saving goal create/edit/cancel/complete; contribution history; release contribution; completion expense allocation; reservations by account.
- Category edit/deactivate, parent selection/tree, need type, inactive state.
- Report views theo accounts, budgets, saving goals, recurring; date-range empty/error states.
- Global session-expired, validation/conflict/throttle/server-error states.

## 4. Màn hình ngoài khả năng backend hiện tại

Các màn hình sau không được xem là chức năng hoàn chỉnh và không nên triển khai API giả:

- Forgot/reset/change password, PIN, biometric server flow.
- Delete user account.
- Notification feed/settings/push preferences.
- Support chat/contact integration.
- Phone/date-of-birth profile fields.
- Receipt upload (backend chỉ nhận `image` string/URL).

