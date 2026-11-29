# FINMATE — PROJECT CONTEXT & DEVELOPMENT HANDOVER

**Cập nhật:** 29/10/2026
**Dự án:** FinMate — Personal Finance Management App
**Mục tiêu:** Phát triển ứng dụng quản lý tài chính cá nhân trên Android bằng Flutter, sử dụng Laravel REST API và PostgreSQL.

## 1. Công nghệ và kiến trúc

| Thành phần | Công nghệ | Trạng thái |
|---|---|---|
| Frontend | Flutter / Dart | Đã khởi tạo, chạy được ứng dụng mẫu |
| IDE | Android Studio | Đã cấu hình |
| AI Coding Agent | Codex Desktop + Codex trong JetBrains | Đã sử dụng được |
| UI/UX | Figma Education | Đã kết nối MCP read/write |
| Backend | Laravel REST API | Đã deploy lên Render |
| Database | PostgreSQL trên Neon | Đã kết nối Backend |
| API Testing | Postman | Đã kiểm tra một số endpoint thành công |
| Version Control | GitHub | Đang phát triển trên nhánh `frontend` |

Kiến trúc:

```text
Flutter Android App
        |
        | HTTPS REST API
        v
Laravel Backend (Render)
        |
        | PostgreSQL
        v
Neon Database
```

Flutter gọi trực tiếp Backend trên Render qua HTTPS.

Không sử dụng localhost, LAN IP hoặc ngrok cho API production/demo hiện tại.

Flutter không kết nối trực tiếp Neon.

**Lưu ý:** URL Render thực tế chưa được cung cấp trong cuộc hội thoại này. Cần bổ sung trước khi cấu hình API client.

---

## 2. Repository và Git

Repository:

`https://github.com/mpiceus/finmate.git`

Đường dẫn local:

`D:\finmate\finmate`

Các nhánh đã sử dụng:

- `main`: Nhánh chính.
- `feature`: Nhánh thực hiện API audit và Figma design audit.
- `frontend`: Nhánh hiện tại để phát triển Flutter, được tạo từ `feature`.

Trạng thái Git được xác nhận trước khi khởi tạo Flutter:

```text
On branch frontend
Your branch is up to date with 'origin/frontend'.

nothing to commit, working tree clean
```

Sau đó đã tạo Flutter project trong thư mục `frontend/`.

**Chưa xác nhận đã commit/push Flutter project mới.**

Cần kiểm tra bằng:

```powershell
cd D:\finmate\finmate

git status
git branch --show-current
```

Không tự động commit hoặc push nếu chưa được yêu cầu.

---

## 3. Backend — Laravel + Render + Neon

Backend Laravel đã hoàn thành phần lớn các API và được deploy lên Render.

Database sử dụng Neon PostgreSQL.

Người dùng đã kiểm tra một số API bằng Postman và xác nhận hoạt động khá ổn định.

### API Documentation

Các tài liệu đã được Codex tạo trong thư mục `docs/`:

```text
docs/
├── api-inventory.md
├── api-contracts.md
├── api-flow.md
├── api-gaps.md
├── design-system.md
├── screen-inventory.md
├── screen-api-mapping.md
└── ui-gap-analysis.md
```

Trong đó:

- `api-inventory.md`: Danh sách khoảng 60 endpoints.
- `api-contracts.md`: Request/response và quy tắc API.
- `api-flow.md`: Luồng nghiệp vụ.
- `api-gaps.md`: Các điểm Backend còn thiếu hoặc cần chú ý.
- `design-system.md`: Quy tắc thiết kế Android, styles, components và node IDs.
- `screen-inventory.md`: Danh sách màn hình.
- `screen-api-mapping.md`: Mapping màn hình với API.
- `ui-gap-analysis.md`: Các màn hình hoặc trạng thái còn thiếu.

**Các file trong repository là nguồn thông tin chính xác nhất.** AI cần đọc nội dung thực tế thay vì suy đoán API hoặc database schema.

### Một số API Transactions đã xác minh

```text
POST   /api/v1/transactions
GET    /api/v1/transactions/{id}
PATCH  /api/v1/transactions/{id}
DELETE /api/v1/transactions/{id}

GET /api/v1/accounts?status=ACTIVE
GET /api/v1/categories?type=INCOME
GET /api/v1/categories?type=EXPENSE
```

Các loại giao dịch:

- `INCOME`
- `EXPENSE`
- `TRANSFER`

Quy tắc quan trọng:

- Transfer phải có tài khoản nguồn và đích khác nhau.
- Transfer không sử dụng `category_id`.
- Không được thay đổi `transaction_type` khi edit.
- DELETE Transaction trả `204`, thực hiện soft-cancel.
- Future-dated transaction không có status riêng.
- Backend chưa có stable error codes cho tất cả business conflicts.
- UI cần xử lý HTTP `401`, `409`, `422`, `429`, `500`.

### Google OAuth

FinMate có kế hoạch hỗ trợ đăng nhập bằng Google.

Tuy nhiên, Google OAuth chưa được xác nhận là đã triển khai.

Kế hoạch:

1. Hoàn thiện Flutter Foundation.
2. Triển khai đăng nhập/đăng ký email-password.
3. Tích hợp Google Sign-In với Flutter và Laravel.
4. Backend xác minh Google ID token và cấp FinMate authentication token.

Cần giữ Android application ID ổn định để cấu hình OAuth.

---

## 4. Figma — Android Design System

File Figma mới:

**File key:** `mWnNjQcl4UbhDgQl2RmLQ9`

File thuộc Figma Education team của tài khoản sinh viên.

Đã xác minh:

```text
Plan: Student/Education
Seat: Full
Figma MCP: Read/Write available
```

File có 5 pages:

1. Light Mode
2. Cover
3. Information Architecture
4. Design System
5. Dark Mode

### Quy tắc thiết kế

**FinMate là ứng dụng Android, không phải iOS.**

- Reference viewport: `412 × 917`.
- Tái sử dụng Android status bar và navigation patterns.
- Sử dụng local Figma text styles và paint styles.
- Tái sử dụng component instances thực tế.
- Không tự sáng tạo design system khác.
- Không tự chuyển sang iOS.
- Không detach components khi không cần thiết.

Figma hiện không có Variable Collections. Màu sắc được quản lý chủ yếu bằng local paint styles.

### Responsive

Kích thước `412 × 917` chỉ là **visual reference**, không phải kích thước cố định khi code Flutter.

Flutter phải responsive theo màn hình Android thực tế.

Yêu cầu:

- `SafeArea`.
- Flexible constraints.
- Scrollable forms.
- Xử lý keyboard insets.
- Tránh RenderFlex overflow.
- Không hardcode kích thước toàn màn hình.
- Không scale toàn bộ UI theo một tỷ lệ cố định.

Có thể kiểm thử các logical screen sizes:

```text
360 × 800
393 × 852
412 × 917
```

Giữ nguyên visual hierarchy, màu sắc, typography và navigation theo Figma.

---

## 5. Accounts — Figma hoàn thành

Section:

`Accounts — New Screens`

Section ID: `11008:2197`

Đã tạo 10 frames:

| Screen | Node ID |
|---|---|
| Account List | `11008:2198` |
| List / Loading | `11008:2238` |
| List / Empty | `11008:2259` |
| List / Error | `11008:2284` |
| Account Detail / Bank | `11008:2298` |
| Account Detail / Cash | `11008:2336` |
| Create Account | `11008:2371` |
| Create / Validation | `11008:2407` |
| Edit Account | `11008:2445` |
| Deactivate Confirmation | `11008:2486` |

Đã xác minh:

- 10/10 frames có kích thước `412 × 917`.
- Android navigation/status bar.
- Tái sử dụng Button, Back, Notification và Bottom Navigation components.
- 127 text nodes liên kết local text styles.
- 198 nodes liên kết local paint styles.
- Không chỉnh sửa màn hình Home và Transactions gốc.

Quyết định navigation:

**Home → Nguồn tiền / Accounts → Account List → Account Detail**

Không cần thêm tab Accounts mới vào Bottom Navigation nếu luồng hiện tại đã hỗ trợ truy cập từ Home.

---

## 6. Reusable Form Components — Figma hoàn thành

Section:

`Forms — Android`

Section ID: `11019:3039`

Đã tạo 5 component sets:

| Component | Node ID |
|---|---|
| Text Field | `11019:3079` |
| Amount Field | `11019:3146` |
| Account Selector | `11019:3223` |
| Category Selector | `11019:3305` |
| Date Field | `11019:3392` |

Mỗi component có 5 variants:

- Default
- Focused
- Filled
- Disabled
- Error

Component properties:

- Label
- Value
- Supporting text
- State

Đã liên kết với Figma typography và paint styles hiện có.

Các form components này cần được dùng làm tham chiếu khi tạo Flutter reusable widgets.

---

## 7. Transactions — Figma hoàn thành

Section:

`Transactions — New Screens`

Section ID: `11022:2336`

Đã tạo 15 frames:

| Screen | Node ID |
|---|---|
| Add Transaction — Expense | `11023:2316` |
| Add Transaction — Income | `11023:2384` |
| Add Transaction — Transfer | `11023:2448` |
| Transaction Detail | `11023:2512` |
| Edit Transaction | `11023:2560` |
| Cancel Transaction Confirmation | `11023:2620` |
| Future-dated Transaction State | `11023:2655` |
| Add Transaction — Loading | `11023:2705` |
| Empty — No Active Accounts | `11023:2745` |
| Empty — No Available Categories | `11023:2815` |
| Validation Errors — 422 | `11023:2883` |
| Conflict — 409 | `11023:2954` |
| Reservation Warning | `11023:3021` |
| Cancel Failure — 409 | `11023:3069` |
| Global Errors — 401/429/500 | `11023:3104` |

Đã xác minh:

- 15/15 frames đúng Android viewport.
- 230 text nodes liên kết local text styles.
- 415 nodes liên kết local paint styles.
- Form fields được tái sử dụng bằng component instances.
- Transfer có đúng 0 Category Selector.
- Các màn hình Transactions gốc không bị thay đổi.

### Quyết định UX

Dùng một luồng tạo giao dịch chung với 3 chế độ:

```text
Add Transaction
├── Expense
├── Income
└── Transfer
```

Giữ các màn Add Expense theo category hiện có.

Future-dated transaction phải phân biệt với recurring transaction.

---

## 8. Flutter Project — Đã khởi tạo

**Local path:**

`D:\finmate\finmate\frontend`

**Git branch:**

`frontend`

Flutter project được tạo bằng:

```powershell
flutter create --platforms=android --org com.finmate --project-name finmate_app frontend
```

Cấu hình dự kiến:

```text
Flutter project name: finmate_app
Android application ID: com.finmate.finmate_app
Target platform: Android
```

Cấu trúc:

```text
finmate/
├── docs/
└── frontend/
    ├── android/
    ├── lib/
    │   └── main.dart
    ├── test/
    ├── pubspec.yaml
    └── ...
```

**Trạng thái:** Flutter project mẫu đã được tạo và chạy kết nối với Android Emulator thành công.

Chưa triển khai FinMate Flutter Foundation, Authentication, Accounts hoặc Transactions trong cuộc hội thoại này.

---

## 9. Android Studio và Emulator

Môi trường đã xác minh:

```text
Flutter: 3.47.5 stable
Android SDK: 36.0.0
OS: Windows 11
```

`flutter doctor` xác nhận:

- Flutter: OK
- Android toolchain: OK
- Network resources: OK

Có cảnh báo thiếu Visual Studio cho Windows Desktop development. Có thể bỏ qua vì FinMate chỉ phát triển Android.

### Android Emulator

Thiết bị đã sử dụng:

```text
emulator-5554
```

Flutter nhận diện:

```text
sdk gphone16k x86 64
```

Lệnh chạy:

```powershell
cd D:\finmate\finmate\frontend

flutter run -d emulator-5554
```

APK đã build thành công:

```text
build\app\outputs\flutter-apk\app-debug.apk
```

Lần build đầu mất khoảng 100 giây.

Quá trình cài đặt ban đầu bị chậm nhưng cuối cùng người dùng đã xác nhận kết nối thành công.

### ADB

PowerShell chưa nhận lệnh `adb` trực tiếp vì `platform-tools` chưa có trong PATH.

Có thể chạy:

```powershell
& "D:\AndroidSDK\platform-tools\adb.exe" devices
```

Đã xác nhận Emulator có trạng thái:

```text
emulator-5554    device
```

Không cần tạo Emulator mới hoặc xóa ứng dụng project cũ.

---

## 10. Công cụ AI

### Codex Desktop

Đã sử dụng để:

- Đọc tài liệu Backend.
- Audit Figma.
- Tạo và chỉnh sửa trực tiếp Figma frames.
- Tạo reusable Figma components.
- Kiểm tra design system và API mappings.

Figma MCP đã hoạt động với Full seat.

### Codex trong Android Studio

Người dùng đã mở được cửa sổ chat Codex qua hệ sinh thái JetBrains/ACP.

Dự định sử dụng để:

- Viết Flutter.
- Phân tích lỗi.
- Chạy Flutter commands.
- Hỗ trợ debug.

**Lưu ý:** Chưa xác nhận Codex trong Android Studio có cùng Figma MCP configuration với Codex Desktop.

Nếu không có Figma MCP, ưu tiên đọc các tài liệu trong `docs/`.

---

## 11. Kế hoạch triển khai tiếp theo

### Milestone 1 — Flutter Foundation

Chưa triển khai.

Cần thực hiện:

- Kiểm tra Flutter project hiện tại.
- Thiết lập folder structure.
- Flutter Theme theo Figma.
- Responsive Android layouts.
- Reusable widgets.
- API client kết nối Render.
- Bearer token support.
- Secure token storage.
- Navigation/router.
- Loading/error handling.
- Minimal runnable application.

API base URL phải cấu hình được bằng `--dart-define` hoặc cơ chế tương đương.

Không hardcode credentials.

### Milestone 2 — Authentication

- Login bằng email/password.
- Register.
- Token persistence.
- Logout.
- Route protection.
- Google Sign-In sau khi login thường hoạt động ổn định.

### Milestone 3 — Accounts

Triển khai theo 10 Figma frames đã hoàn thành.

### Milestone 4 — Transactions

Triển khai theo 15 Figma frames đã hoàn thành.

### Milestone 5 — Integration Testing

Kiểm tra luồng:

```text
Flutter → Render Laravel API → Neon PostgreSQL
```

Kiểm thử CRUD, authentication, validation và business errors.

### Milestone 6 — Các module còn lại

- Budgets
- Saving Goals
- Recurring Transactions
- Reports/Statistics
- Các tính năng mở rộng

---

## 12. Nguyên tắc bắt buộc cho Codex

1. Luôn kiểm tra repository và branch trước khi chỉnh sửa.
2. Đọc tài liệu `docs/` trước khi triển khai API hoặc UI.
3. Không tự phát minh API endpoints, fields hoặc business rules.
4. Không chỉnh sửa Backend Laravel khi đang thực hiện Flutter Foundation.
5. Không chỉnh sửa Figma nếu task chỉ yêu cầu Flutter.
6. Không tự thiết kế lại giao diện khác với Figma.
7. Flutter phải responsive; không cố định viewport `412 × 917`.
8. Ưu tiên component reuse và code dễ bảo trì.
9. Không triển khai quá nhiều module cùng lúc.
10. Chạy `flutter analyze` và `flutter test` sau khi code.
11. Không tự động commit/push nếu chưa được yêu cầu.
12. Báo cáo các file đã sửa, dependencies, kết quả kiểm thử và vấn đề còn tồn tại.

---

## 13. Trạng thái hiện tại và hành động tiếp theo

**Tính đến 29/10/2026:**

- Backend Render: Đã deploy và được kiểm tra một số API.
- Neon PostgreSQL: Đã kết nối.
- Figma Accounts: Hoàn thành.
- Figma Transactions: Hoàn thành.
- Figma reusable forms: Hoàn thành.
- Flutter project: Đã khởi tạo.
- Android Emulator: Đã kết nối và chạy được.
- Flutter Foundation: Chưa triển khai.
- Google OAuth: Chưa triển khai.

**NEXT TASK:**

1. Kiểm tra `git status` trên nhánh `frontend`.
2. Commit Flutter project mẫu nếu chưa commit.
3. Đọc tài liệu `docs/`.
4. Kiểm tra cấu trúc Flutter project.
5. Lấy URL Render thực tế.
6. Triển khai Flutter Foundation theo Android design system.
7. Kiểm thử trên Emulator `emulator-5554`.

**Mục tiêu gần nhất:** Có ứng dụng FinMate Flutter chạy trên Android Emulator, responsive theo Figma và sẵn sàng kết nối Laravel API trên Render.
