# Báo cáo kiểm thử chất lượng Frontend Flutter FinMate

**Ngày kiểm thử:** 29/10/2026; cập nhật phân loại 04/11/2026
**Flutter root:** `D:\finmate\finmate\frontend`
**Repository root:** `D:\finmate\finmate`
**Phạm vi:** Frontend Flutter hiện có; không sửa source, backend hoặc test; không thực hiện request làm thay đổi dữ liệu.

## 1. Phương pháp và nguồn bằng chứng

- Kiểm tra toolchain trên Windows host bằng Flutter/Dart/ADB executable thực tế.
- Chạy `flutter pub get`, `flutter analyze`, `flutter test --reporter expanded`, `flutter test --machine`.
- Build và chạy debug app trên Pixel_4 (`emulator-5554`); quan sát Welcome, Login và Registration; không submit form.
- Đọc runtime log, ảnh chụp emulator, source hiện tại và Git history.
- Sự kiện Sign Up sau đó đã được xác minh thêm: Render cold start làm client timeout trong khi request vẫn hoàn tất với `201`; đây là vấn đề môi trường/vận hành, không còn được phân loại là lỗi frontend đã xác nhận.
- Chỉ đưa lỗi có bằng chứng trực tiếp vào thống kê. Code smell, TODO, dependency cũ, chức năng chưa phát triển và cảnh báo debug chưa đủ tiêu chí không được tính là lỗi.

## 2. Môi trường

| Thành phần | Kết quả |
|---|---|
| Hệ điều hành | Windows 11 25H2, build 10.0.26200.9711 |
| Flutter | 3.47.5 stable, revision `6a19cca564` |
| Dart | 3.13.4 stable, windows_x64 |
| Android SDK | `D:\AndroidSDK`, SDK 36.0.0; platform android-37.2; build-tools 36.0.0 |
| Platform Tools / ADB | 37.0.1; `D:\AndroidSDK\platform-tools\adb.exe` |
| Emulator | 37.1.11.0; AVD `Pixel_4`; device `emulator-5554`; Android 17 API 37 |
| JDK | Android Studio JBR OpenJDK 25.0.3 tại `D:\Android Studio\jbr` |
| Gradle wrapper | 9.3.1 (`gradle-wrapper.properties`) |
| Android Gradle Plugin | 9.1.0 |
| Kotlin plugin | 2.4.0 |
| Dependencies | `flutter pub get` thành công; 11 package có phiên bản mới nhưng không tương thích constraints hiện tại |

`flutter doctor -v` xác nhận Flutter, Android toolchain, Chrome, connected devices và network resources hoạt động. Visual Studio chưa cài, nhưng chỉ ảnh hưởng build Windows desktop, không ảnh hưởng phạm vi Android.

Shell Codex không có `JAVA_HOME`, `ANDROID_HOME` và `ANDROID_SDK_ROOT`; lệnh Gradle wrapper trực tiếp vì thế không tìm thấy Java. Flutter vẫn tự xác định đúng JDK/Android SDK và build Android thành công. Đây là vấn đề cấu hình môi trường shell, không phải lỗi FinMate.

## 3. Kiểm tra tĩnh

Lệnh: `flutter analyze`

| Diagnostic | Số lượng |
|---|---:|
| Error | 0 |
| Warning | 0 |
| Info | 0 |
| **Tổng** | **0** |

Kết quả: `No issues found!` sau 11,0 giây. Không có file/dòng diagnostic để liệt kê. Log: `flutter-analyze.log`.

## 4. Kiểm thử tự động

Hai file test hiện có:

- `test/foundation_test.dart`
- `test/widget_test.dart`

| Chỉ số | Kết quả |
|---|---:|
| Test thực thi | 6 |
| Passed | 6 |
| Failed | 0 |
| Skipped | 0 |
| Không thể thực thi | 0 |

Expanded reporter hoàn tất khoảng 3 giây; machine reporter kết thúc tại khoảng 6,9 giây. Hai sự kiện hidden trong machine output là lifecycle/loading suite, không phải test nghiệp vụ và không được cộng vào tổng 6 test.

Phạm vi test hiện có chỉ bao phủ URL API mặc định, auth layout ở ba viewport, số destination shell và counter demo. Chưa có test tự động gọi API thật, secure token persistence, lỗi mạng, login/register thành công hoặc các module tài chính.

## 5. Android build/run và quan sát UI

`flutter run -d emulator-5554 --no-resident --no-pub --dart-define=API_BASE_URL=https://finmate-backend-sv9v.onrender.com/api/v1` hoàn tất với exit code 0:

- Gradle `assembleDebug`: thành công.
- APK debug: build thành công.
- Cài đặt và launch trên Pixel_4: thành công.
- Package foreground: `com.finmate.finmate_app/.MainActivity`.
- Quan sát trực tiếp: Welcome, Login, Registration hiển thị; back navigation Login → Welcome hoạt động; không thấy crash hoặc RenderFlex overflow.
- Không submit Login/Registration trong đợt chạy này để tránh thay đổi database production.

Bằng chứng: `flutter-runtime.log`, `runtime-screen.png`, `runtime-login.png`, `runtime-register.png`.

Runtime debug ghi nhận skipped frames và thời gian fully drawn dài trong lần cold install. Vì đây là debug build, emulator và cùng lúc cài/sync APK, chưa có baseline/tiêu chí release để kết luận lỗi hiệu năng; nội dung này chỉ nằm trong mục cần xác minh.

## 6. Lỗi Frontend đã xác nhận

| ID | Mô tả lỗi | Nhóm lỗi | Trạng thái | Mức độ | Bằng chứng |
|---|---|---|---|---|---|
| FE-002 | Khi force-stop/mở lại ứng dụng, Android từng khôi phục route Registration thay vì bắt đầu tại Splash. | Điều hướng | Đã sửa | Medium | Runtime reproduction trước đó trên chính Pixel_4: ảnh `artifacts/auth/splash-48.png` chụp sau relaunch vẫn là Registration. Source hiện tại có `overridePlatformDefaultLocation: true` tại `lib/app/router.dart:13`; lần build/run hiện tại đi qua Splash rồi Welcome. Không có commit hash vì frontend chưa được commit. |
| FE-003 | Icon status bar trên Welcome màu trắng trên nền mint rất sáng, độ tương phản thấp và gần như không nhìn thấy. | Giao diện | Đã sửa | Low | Ảnh emulator lịch sử `quality-reports/runtime-screen.png`. `WelcomeScreen` hiện đặt `AnnotatedRegion<SystemUiOverlayStyle>` với `SystemUiOverlayStyle.dark`, status/navigation bar màu mint; các màn auth nền xanh vẫn giữ `_BlueSystemChrome` riêng. |
| FE-004 | Account Detail nhận HTTP 200 nhưng không hiển thị vì repository truyền object `data` bao ngoài thay vì `data.account` vào `Account.fromJson`; lỗi parse sau đó kích hoạt cơ chế retry mặc định của Riverpod, tạo nhiều GET liên tiếp. | Tích hợp API | Đã sửa | High | Tái hiện trên Pixel_4 với account ID 6 và ID 4; log đã lược dữ liệu nhạy cảm tại `quality-reports/account-detail-debug.log` ghi nhận HTTP 200, JSON decode thành công, `dataKeys=[account]`, rồi `FormatException: Invalid account_id`. Sau sửa, mỗi lần tải mới chỉ có một GET và Bank/Cash Detail render thành công; ảnh tại `artifacts/account-detail-bank-runtime-final.png` và `artifacts/account-detail-cash-runtime-fixed.png`. |

**Tổng lỗi duy nhất:** 3; đã sửa: 3; chưa sửa: 0.

Không tính lỗi backend hoặc cold-start Render vào bảng. Log `201 623` có nghĩa HTTP 201 và response body 623 byte; dòng `422 506` là request curl rỗng phục vụ kiểm tra validation, trong đó 506 là kích thước response, không phải HTTP 506. Không tự động retry POST Register sau timeout vì có nguy cơ thực hiện thao tác ghi hai lần.

## 7. Pareto lỗi xác nhận

Ba nhóm cùng có số lỗi cao nhất; không có một nhóm chiếm ưu thế duy nhất.

| Nhóm lỗi | Số lỗi duy nhất | Tỷ lệ % | Tỷ lệ tích lũy % |
|---|---:|---:|---:|
| Giao diện | 1 | 33,33% | 33,33% |
| Điều hướng | 1 | 33,33% | 66,67% |
| Tích hợp API | 1 | 33,34% | 100,00% |
| Nghiệp vụ | 0 | 0,00% | 100,00% |
| Xử lý dữ liệu | 0 | 0,00% | 100,00% |
| Biểu mẫu | 0 | 0,00% | 100,00% |
| Khác | 0 | 0,00% | 100,00% |
| **Tổng** | **3** | **100,00%** | **100,00%** |

## 8. Thống kê hoạt động kiểm thử

| Hoạt động kiểm thử | Kết quả | Số lỗi xác nhận | Ghi chú |
|---|---|---:|---|
| Flutter analyze | Pass | 0 | 0 error, 0 warning, 0 info |
| Flutter test | Pass | 0 | 28 passed, 0 failed, 0 skipped |
| Android build/run | Pass có phát hiện | 3 | Build/launch thành công; FE-002, FE-003 và FE-004 đã sửa và xác minh trên Pixel_4 |
| Kiểm thử tích hợp API | Pass có giới hạn an toàn | 1 | GET list/summary/detail hoạt động; FE-004 được tái hiện và sửa. Không gửi POST/PATCH production |
| Phân tích Git history | Hoàn tất | 0 | Không có commit frontend; commit `3d88746` chỉ sửa backend |

## 9. Phân tích Git history

- `git log --all -- frontend/` không trả về commit frontend.
- Frontend hiện là tập file staged/untracked; vì vậy không thể gán commit hash cho FE-002 hoặc phân tích lịch sử sửa lỗi frontend đáng tin cậy.
- Commit có chữ `fix`: `3d88746aab8692aeacf5b5056343589394a27fda`, chỉ thay đổi backend recurring/budget tests và command; không được tính là lỗi frontend.
- Không tìm thấy commit message chứa `bug` hoặc `error` liên quan frontend.

## 10. Vấn đề cần xác minh, không tính vào Pareto

1. Render cold-start timeout: cần kiểm thử resilience có kiểm soát; không tự retry mutation POST.
2. Login bằng tài khoản hợp lệ, invalid credentials, session restoration và logout thật: chưa kiểm tra vì không có tài khoản test được cấp cho hoạt động read-only.
3. Lost network, timeout, TLS/DNS, HTTP 401/403/404/429/500: source có mapping nhưng chưa có runtime test hiện hữu chứng minh hành vi.
4. Dashboard, Accounts, Transactions, Categories, Budgets, Saving Goals và Analytics: frontend hiện chủ yếu là foundation/placeholder; chưa đánh giá chức năng chưa triển khai như bug.
5. Forgot Password, fingerprint và social login: backend/client integration chưa hỗ trợ; UI chỉ thông báo, không tính là lỗi.
6. Hiệu năng startup/skipped frames: cần profile/release measurement và tiêu chí đối chiếu trước khi kết luận.
7. Responsive UI ngoài ba widget-test viewport và Pixel_4: chưa quan sát trên thiết bị vật lý, font scale lớn hoặc xoay màn hình.

## 11. Lỗi/giới hạn môi trường

- Visual Studio chưa cài: chỉ ngăn build Windows desktop, không ảnh hưởng kiểm thử Android.
- Shell Codex thiếu `JAVA_HOME`, `ANDROID_HOME`, `ANDROID_SDK_ROOT`; gọi Gradle wrapper trực tiếp thất bại, nhưng Flutter tự tìm JDK/SDK và build thành công.
- Không có test account/môi trường dữ liệu cô lập; không kiểm thử các thao tác ghi production.
- Không có frontend Git history đã commit, hạn chế phân tích lỗi đã sửa theo commit.

## 12. Nhận xét chất lượng

Foundation hiện build được, analyzer sạch và ba màn auth public chạy trên Pixel_4. Sự cố Sign Up đã được phân loại lại là Render cold-start timeout, không phải lỗi frontend đã xác nhận. Phụ lục bên dưới ghi nhận riêng kết quả triển khai Accounts mới nhất.

## 13. Phụ lục Checkpoint B — Accounts (05/11/2026)

- Đã triển khai typed Account/summary/pagination models, repository cho đúng 5 endpoint đã xác minh, Riverpod state, pagination/filter/race protection, list/detail/create/edit/status confirmation và bottom navigation Figma.
- Money formatter không chuyển decimal qua `double`; current balance chỉ hiển thị dữ liệu backend và không optimistic update.
- Mutation timeout/mất kết nối giữ form và báo kết quả chưa xác nhận; POST/PATCH không tự retry.
- `flutter analyze`: **0 error, 0 warning, 0 info**.
- `flutter test --reporter expanded`: **28 passed, 0 failed, 0 skipped** sau khi bổ sung regression tests cho response envelope, nullable/decimal/date parsing, provider errors, request-loop, Bank/Cash rendering và back navigation.
- Pixel_4 build/install/launch thành công. Ảnh Figma Error: `artifacts/accounts-error-figma.png`; ảnh emulator sau tinh chỉnh: `artifacts/accounts-error-runtime-final.png`.
- Sau khi kết nối emulator ổn định, runtime GET `/accounts`, `/accounts/summary`, `/accounts/6` và `/accounts/4` đều nhận HTTP 200. Account Detail Bank và Cash hiển thị dữ liệu thật; back navigation hoạt động.
- Không thực hiện POST/PATCH Accounts production theo production-safety constraint. Create/Edit/Deactivate được kiểm thử qua fake repository boundary.
- FE-004 được xác định là sai response-envelope phía Flutter, không phải backend/network: HTTP 200 đã decode nhưng `Account.fromJson` nhận nhầm `{account: ...}`. Cơ chế retry mặc định của Riverpod gây nhiều GET; provider detail hiện tắt auto-retry và chỉ retry theo thao tác người dùng.
- Bank/Cash Detail đã được đối chiếu với frame Figma `11008:2298` và `11008:2336`. Bố cục, màu, card, trường read-only và action buttons tương ứng; account number trên ảnh runtime được che. Kiểm thử runtime thao tác ghi Create/Edit/Deactivate vẫn **NOT TESTED** theo production-safety constraint.

## 14. Phụ lục Checkpoint B — Categories (10/11/2026)

- Đã triển khai typed Category/type/status/need-type models, flat pagination, tree hierarchy, strict `data.category` envelope parsing và repository cho đúng năm endpoint Laravel đã xác minh.
- Category List dùng visual foundation Figma node `7035:4`, bổ sung Expense/Income, All/Active/Inactive, breadcrumb và drill-down nhiều cấp. Financial summary trong Figma được bỏ có chủ đích vì Categories API không cung cấp dữ liệu tương ứng.
- Category Detail hiển thị metadata, parent, status, availability và children; không dựng transaction history giả. Create/Edit/Deactivate/Reactivate dùng mutation controller không tự retry, giữ draft với 422/network uncertainty và PATCH chỉ gửi field thay đổi.
- Category selector chỉ trả category ACTIVE và `is_available_for_transactions=true` đúng transaction type; TRANSFER integration được để cho phase Transactions.
- Asset Figma được lưu cục bộ tại `assets/images/category_*.svg`; category có `icon=null` hoặc key không nhận dạng dùng More fallback, không suy đoán icon từ tên seed.
- `flutter analyze`: **0 error, 0 warning, 0 info**.
- Toàn bộ `flutter test --reporter expanded`: **55 passed, 0 failed, 0 skipped**; riêng `categories_test.dart`: **22 passed**.
- Pixel_4 `emulator-5554`: build/install/launch thành công. Runtime GET đã xác minh Expense tree, Income filter, drill-down children, Category Detail và Android back navigation; không thấy exception hoặc RenderFlex overflow trong log quan sát.
- Bằng chứng: `artifacts/categories-figma.png`, `artifacts/categories-runtime.png`, `artifacts/category-detail-runtime.png` và các file `*-runtime-window.xml`.
- So sánh Figma: giữ baby-blue/mint palette, Poppins, grid 3 cột, rounded icon tiles, curved content surface và bottom navigation. Khác biệt được phê duyệt: bỏ financial summary, thêm filters/Create/info/breadcrumb, và thay transaction-history detail bằng metadata quản trị.
- Không thực hiện POST/PATCH/DELETE production. Create/Edit/Deactivate/Reactivate đã được kiểm thử bằng fake API boundary; do đó runtime mutation production vẫn **NOT TESTED**.
- Definition of Done: **PARTIAL** chỉ vì production mutation bị giới hạn bởi production-safety; implementation, automated quality gates và runtime GET đều đạt.

## 15. Phụ lục Checkpoint B — Transactions (11/11/2026)

- Đã triển khai strict typed models cho INCOME/EXPENSE/TRANSFER, COMPLETED/CANCELLED, pagination, filters và reservation warnings; detail/create/update bắt buộc unwrap `data.transaction`, list unwrap `data.transactions`, DELETE xử lý HTTP 204.
- Transactions List có type/status/account/category/date filters, sorting, pagination, stale-response protection, deduplicate theo `transaction_id`, pull-to-refresh và Add Transaction action rõ ràng. Không hiển thị các legacy summary không có API hỗ trợ.
- Add/Edit dùng form chung bám Figma, với Receiving Account cho INCOME, source/destination exclusion cho TRANSFER, không gửi category cho TRANSFER, type read-only khi Edit, PATCH chỉ gửi field thay đổi và optional location/image URL. Không triển khai receipt upload.
- Mutation controller không tự retry POST/PATCH/DELETE; giữ draft cho 409/422/network failure, chặn duplicate submit và đánh dấu timeout/mất kết nối là kết quả chưa xác định.
- Cancel là soft-cancel có confirmation, giữ lịch sử, xử lý 204/409 và không cho cancel/edit transaction CANCELLED.
- Lookup account/category dùng repository hiện có, không N+1 theo row; lookup failure có fallback `Account #id`/`Category #id`. Sau mutation thành công refresh Transactions và Accounts source/destination/summary, không optimistic-update số dư.
- Date picker được quy đổi theo business timezone UTC+07 (`Asia/Ho_Chi_Minh`): selected date gửi mốc UTC tương ứng và list filter gửi explicit start/end UTC. Laravel vẫn dùng `timestamp without time zone` và query comparison trực tiếp; inclusive full-day behavior cần runtime integration test với dữ liệu test trước khi coi là xác minh hoàn toàn.
- `flutter analyze`: **0 error, 0 warning, 0 info**.
- Toàn bộ test suite gần nhất: **74 passed, 0 failed, 0 skipped**. Riêng `transactions_test.dart`: **15 passed**, gồm malformed HTTP 200 envelope, decimal/date boundaries, pagination/race, mutation ambiguity, CANCELLED restriction và responsive 360×800/393×852/412×917.
- Debug APK build thành công cho Pixel_4. `flutter run` gặp ADB pending-install latency sau build; ADB vẫn báo device online và package tồn tại, nhưng screenshot/UIAutomator verification không hoàn tất (`null root node` và screencap timeout). Không restart ADB/emulator theo safety constraint.
- Không thực hiện POST/PATCH/DELETE production. Runtime GET visual comparison cuối cùng vì vậy **BLOCKED/NOT VERIFIED** trong phiên này; Figma contexts/screenshots cho list `7033:2595`, add `11023:2316`, detail `11023:2512`, edit `11023:2560` đã được đối chiếu khi triển khai.
- Definition of Done hiện tại: **PARTIAL** do chưa có runtime screenshot/GET verification thành công trên Pixel_4 và production mutations bị cấm; source implementation và automated quality gates đạt.

## 16. Transactions runtime recovery & verification (11/11/2026)

- ADB và Pixel_4 được kiểm tra lại bằng lệnh bounded: device ở trạng thái `device`, `sys.boot_completed=1`, ứng dụng có process đang chạy và phân vùng `/data` còn khoảng 4,8 GB. Không có bằng chứng emulator/system UI bị frozen tại thời điểm kiểm tra; ADB/emulator không cần restart.
- APK debug được build, cài đè bằng `adb install -r` và launch thành công; application data và authentication session được giữ nguyên.
- Runtime GET `/transactions` hoàn tất và Transactions List hiển thị empty state thật. Pull-to-refresh, type chips và filter sheet mở được, không thấy RenderFlex overflow hoặc Flutter exception trong phạm vi log quan sát.
- Add Expense, Add Income và Add Transfer đã mở trực tiếp trên Pixel_4. Account/category selectors tải lookup thật; Transfer loại source account khỏi destination selector. Keyboard mở và form cuộn để giữ field đang focus nhìn thấy. Không nhấn Save và không gửi mutation production.
- Sửa trực quan phát hiện khi verification: Amount/Date/Note và selector labels chuyển sang external labels để không đè viền; filter-sheet labels Status/Account/Category/Sort by cũng được tách khỏi field. Segmented control và field colors được căn lại theo các frame Figma `11023:2316`, `11023:2384`, `11023:2448`.
- Sau sửa: `flutter analyze` **0 error, 0 warning, 0 info**; toàn bộ `flutter test --reporter expanded` **74 passed, 0 failed, 0 skipped**; debug APK build thành công.
- Trong cross-feature regression, emulator mất DNS tạm thời (`unknown host` trong khi ping IP vẫn thành công), làm Accounts/Categories hiển thị error state. Bật lại Wi-Fi khôi phục DNS, nhưng các GET sau đó vẫn timeout/intermittent; đây là giới hạn môi trường/network của phiên kiểm thử, không đủ bằng chứng xác nhận regression ứng dụng.
- Không có transaction hiện hữu trong response nên Detail/Edit/Cancel/Pagination không thể kiểm thử runtime mà không tạo production data. Các luồng này vẫn chỉ có bằng chứng automated tests/fake API.
- Ảnh runtime lưu tại `artifacts/transactions-runtime/`; các ảnh selector/account có dữ liệu nhạy cảm không được dùng làm ảnh công khai. Ảnh empty list và form không chứa dữ liệu tài chính thật có thể dùng cho đối chiếu nội bộ.
- Definition of Done sau recovery: **PARTIAL**. List và ba create-form variants đã runtime verified; Detail/Edit/Cancel/Pagination và production mutations vẫn NOT TESTED theo production-safety, cross-feature GET cuối phiên bị giới hạn bởi mạng emulator/Render không ổn định.

## 17. Transactions navigation regression fix (12/11/2026)

- Root cause: create success dùng `context.go('/transactions/{id}')`, thay thế route history bằng Detail; Detail sau đó không có route để pop và shared header vô hiệu hóa back khi `Navigator.canPop=false`.
- Create success hiện điều hướng về `/transactions`. Transaction Detail và Transaction Form dùng explicit back callback: pop khi có route history, nếu không thì fallback về Transactions List (Edit fallback về đúng Detail).
- Bổ sung hai widget/router regression tests: create thành công trở về list; Detail mở trực tiếp vẫn quay lại list bằng header back.
- `flutter analyze`: 0 issue. Toàn bộ test suite: **76 passed, 0 failed, 0 skipped**. Debug APK build/install thành công.
- Pixel_4 runtime: mở transaction ID 1, Detail tải dữ liệu thật, bấm mũi tên header trở về Transactions List thành công. Không thực hiện mutation production trong lần xác minh này.
# Budgets Checkpoint B — 2026-11-12

- Implemented Financial Planning entry, Budgets list/detail/create/edit, ACTIVE/INACTIVE filtering, pagination, authoritative summary rendering, deactivate/reactivate flows and strict Laravel response-envelope validation.
- Integrated `GET/POST/PATCH/DELETE /budgets` and `GET /budgets/{id}/summary`; production verification used GET only. No production budget mutation was performed.
- Added Expense transaction → Budget list/detail/summary invalidation. Income and Transfer mutations do not invalidate Budgets.
- Automated quality gate: `flutter analyze` passed with no issues; `flutter test --reporter expanded` passed (86 tests); debug APK built successfully after the final keyboard-scrolling adjustment.
- Pixel_4: existing session preserved; Analytics → Financial Planning → Budgets verified; production GET returned the real empty state; Create form and keyboard scrolling inspected without submitting. The first runtime pass found insufficient bottom scroll clearance above the keyboard and the form bottom padding was increased.
- No dedicated Budget management frames exist in Figma. Screens follow the established FinMate baby-blue header, mint surface, light-blue controls, Poppins/League Spartan and rounded component language.
- Runtime Detail/Edit/Deactivate/Reactivate and pagination remain NOT TESTED against production because the production list is empty and mutation permission was not granted. They are covered through fake-boundary/model/controller tests where applicable.

## 19. Saving Goals Checkpoint B — 2026-11-12

- Implemented Saving Goals list/overview, detail, create/edit, cancel, reservation contribution, immutable contribution/release history, partial/full release, completion expense allocation, reservation account balances and server planning/progress presentation.
- Integrated the verified Laravel endpoints under `/saving-goals`, including strict and distinct envelopes for list, goal detail, summary/forecast, reservations, contribution history, contribution/release mutation, HTTP 204 cancellation and HTTP 201/200 completion.
- Contribution is presented as reservation rather than an Expense or transfer. The UI explicitly distinguishes current, reserved and available balance; contribution/release do not optimistically change account balances or create local transactions.
- Completion submits one atomic `/completion` request with account/category expense allocations. Flutter does not issue separate transaction POST requests. A confirmed completion invalidates Goals, reservations, Budgets, Accounts and Transactions; ordinary contribution/release avoids unnecessary Transaction invalidation.
- Mutation controllers preserve drafts for validation/conflict/network failures, prevent duplicate submission and mark network timeouts as unknown outcomes. POST/PATCH/DELETE are never automatically retried.
- Financial Planning now contains a working Saving Goals entry while retaining Budgets and the existing five-tab navigation. Analytics/Reports remains unavailable without fake data.
- Figma nodes `7064:2811`, `7064:3088` and `7077:771` informed the baby-blue/mint layout, progress treatment and Add Savings flow. The contribution form intentionally replaces Figma's Category/Expense semantics with the backend-required reservation Account semantics.
- `flutter analyze`: **0 error, 0 warning, 0 info**. Full `flutter test --reporter expanded`: **97 passed, 0 failed, 0 skipped**; Saving Goals suite: **11 passed**. Debug APK built and installed with `adb install -r`, preserving the authenticated session.
- Pixel_4 runtime verified Financial Planning → Saving Goals, production GET empty state, filters, Create Goal form, focus/scroll behavior and back navigation. No RenderFlex overflow, assertion or Flutter exception was observed in captured runtime logs.
- Safe screenshots: `artifacts/saving-goals/financial-planning.png`, `goals-list.png`, `create-goal.png`, and `create-goal-keyboard.png`. Production contains no goals, so Detail/Contribution/Release/Completion could not be runtime-verified without prohibited production mutation; these flows are covered by strict repository/controller/fake-boundary tests.
- Definition of Done: **PARTIAL** solely because production goal mutations and data-dependent Detail/Release/Completion screens were not exercised against production. Implementation, automated gates, APK installation and safe GET/form runtime verification passed.

## 20. Analytics & Reports Checkpoint B1 — 2026-11-17

- Replaced the disabled Analytics placeholder with a complete Analytics screen while preserving the five-tab `StatefulShellRoute`, Budgets route and Saving Goals route. Home Dashboard and Recurring Transactions were not implemented in this checkpoint.
- Integrated authenticated GET-only reporting contracts for `/reports/overview`, `/reports/cash-flow`, `/reports/categories` and `/reports/saving-goals`. Each endpoint has strict success/data/message envelope validation and its own typed nested response parser; malformed HTTP 200 responses are rejected.
- Added Daily, Monday–Sunday Weekly, calendar Monthly and calendar Yearly periods. Weekly requests use `group_by=day`; Yearly uses `group_by=month`; Flutter never sends unsupported `group_by=week`.
- Financial amounts remain decimal strings/scaled `BigInt` values. `double` is used only after normalization for chart geometry and progress rendering. Server totals remain authoritative; no totals are derived from chart pixels or paginated Transactions.
- Implemented a dependency-free `CustomPainter` grouped Income/Expense chart with zero buckets, horizontal scrolling, legend and semantic descriptions. Transfers, cancelled/future transactions and Goal reservation operations remain governed by backend report semantics.
- Category Breakdown renders each root category's authoritative aggregate once and does not add child aggregates to the root total. Saving Goal reporting displays individual goal progress and planning status without inventing a global percentage.
- Added selective report refresh signals: Income/Expense transaction mutations refresh relevant overview/cash-flow/category sections; Goal mutations refresh Goals; confirmed Goal completion also refreshes actual cash-flow/category data. Transfer and ordinary Goal reservation operations do not unnecessarily refresh actual spending reports.
- Automated gates: `flutter analyze` **0 issues**; full `flutter test --reporter expanded` **114 passed, 0 failed, 0 skipped**; Analytics suite **12 passed**. Debug APK build **PASS**.
- Pixel_4 `emulator-5554`: APK installed with `adb install -r`, authenticated session preserved. Production GET verified Monthly, Daily, Monday-based Weekly and Yearly selection, authoritative balance/cash-flow, horizontal chart, Category Breakdown, individual Saving Goal progress and Financial Planning shortcuts. Budgets and Saving Goals navigation plus Android Back were verified. Recent logcat contained no Flutter exception, assertion, fatal crash or RenderFlex overflow.
- Runtime artifacts are stored under `artifacts/analytics/`: `analytics_daily.png`, `analytics_weekly.png`, `analytics_monthly.png`, `analytics_yearly.png`, `analytics_sections.png` and UI hierarchy evidence. These contain real financial values and are internal evidence only, not public-report images.
- Figma comparison used nodes `7033:781`, `7136:2057`, `7043:1944`, `7043:2117` and `7043:2262`. The implementation preserves the baby-blue header, curved mint surface, four-period pill selector, rounded light-blue chart/cards, Poppins/League Spartan hierarchy and selected Analytics bottom tab. Intentional deviations: VND/server data replaces illustrative USD; Category Breakdown and Financial Planning extend the scrollable page; Monthly uses calendar-day buckets and Yearly uses month buckets according to the approved API mapping.
- Remaining limitations: error/429/5xx states and mutations are automated-test/fake-boundary concerns rather than induced against production; no production mutation was performed. Home Dashboard and Recurring report UI remain out of scope.
- Definition of Done for Checkpoint B1: **PASS** for implemented scope.

## 21. Cross-feature UX remediation — 2026-11-29

- Replaced the flat Transaction category dropdown with a reusable mobile bottom-sheet hierarchy picker. Root categories are initially shown; tapping a parent expands/collapses descendants at any depth; `Use <parent>` explicitly selects the parent; leaf selection returns the real `category_id`; the closed field shows a parent-to-child breadcrumb. Search matches parent and descendant names while retaining parent context.
- Laravel source confirms that directly assigning a parent category is supported: transaction validation checks ownership, matching INCOME/EXPENSE type and effective availability, but does not require a leaf. Reporting records parent `direct_amount` separately and rolls descendant amounts into `aggregate_amount`; no reporting or assignment rule was changed.
- Added a shared account identity formatter. Bank accounts display `Bank · Account Name` plus account type and a masked last-four suffix when available; CASH displays only its meaningful account name; `Account #ID` remains a last-resort fallback.
- Added one paginated `accountLookupProvider` shared by Transaction and Saving Goal selectors, avoiding per-account GET requests. Saving Goal reservation rows are joined strictly by `account_id`; authoritative current/reserved/available balances continue to come only from `/saving-goals/reservations`.
- Updated Transaction Expense/Income/Transfer account selectors, Saving Goal Contribution, and Goal Completion allocation account rows. Existing IDs, payloads, ACTIVE rules, transfer exclusion, reservation semantics and financial calculations are unchanged.
- Automated coverage includes hierarchy expand/collapse, parent/child selection, exact child ID, breadcrumb, type filtering/TRANSFER absence, child search with parent context, bank/cash identity, masked suffix, reservation-to-account join and unchanged reservation balances.
- Quality gates: `flutter analyze --no-pub` **0 issues**; full `flutter test --reporter expanded --no-pub` **118 passed, 0 failed**; debug APK build and `adb install -r` **PASS**.
- Pixel_4 verified with production GET only: Expense hierarchy root and expanded states, parent action and children, bank/cash labels in Transaction selector, Saving Goal Contribution labels, and Current/Reserved/Available values after selecting Cash. No RenderFlex overflow, FlutterError or fatal exception was found in the checked logcat output. No Transaction or Goal mutation was submitted.
- Internal screenshots are stored under `artifacts/ux-remediation/`. They contain real account/financial information and must not be published unredacted.
- Remaining limitation: production mutation payloads were not submitted by policy; exact IDs and payload preservation are covered by fake-boundary/widget tests. **Status: PASS** for the remediation scope.

## 22. Category selector compact-layout polish — 2026-11-29

- Removed the visible `Tap arrow to view N subcategories` instructional subtitle from expandable category rows while preserving the category icon, name, chevron, recursive hierarchy, `Use <Parent>` action, search, breadcrumb, filters and exact `category_id` selection.
- Reduced each hierarchy row to a 56 px minimum accessible touch target with centered single-line content. Expand/collapse intent remains available through Semantics hints and chevron tooltips rather than visible clutter.
- Updated the Transaction hierarchy widget test to assert that the removed instructional text is absent; the existing expand/collapse and direct-parent selection coverage remains passing.
- Quality gates: `flutter analyze --no-pub` **0 issues**; full `flutter test --reporter expanded --no-pub` **118 passed, 0 failed**; debug APK build and `adb install -r` **PASS**.
- Pixel_4 verified the compact Expense Category picker using production GET data. No RenderFlex overflow, FlutterError or fatal exception was found; no production mutation was submitted. Internal evidence: `artifacts/ux-remediation/category-picker-compact.png`.
- Status: **PASS**.

## 23. Recurring Transactions Checkpoint A audit — 2026-11-29

- Completed a read-only audit of Laravel routes, requests, controllers, resources, recurrence/materialization/forecast/transaction services, migrations, scheduler, report aggregation, feature tests, documentation, Figma metadata and existing Flutter navigation. No Recurring frontend code or routes were created.
- Verified authenticated APIs for schedule list/create/detail/update/pause/resume; occurrence list/detail/materialization/confirmation/skip/reopen; 30-day forecast; and recurring reports. There is no schedule DELETE endpoint.
- Verified model split: a schedule is the template, an occurrence is an immutable revision snapshot, and an actual COMPLETED transaction is created atomically only when an occurrence is confirmed. A same-payload confirmation retry returns HTTP 200 without creating a duplicate; a different retry conflicts.
- Verified calendar rules: DAILY/WEEKLY/MONTHLY/YEARLY in `Asia/Ho_Chi_Minh`; month-end and leap-day dates clamp without drift. The daily scheduler materializes at 00:05. Pause suppresses future pending occurrences; resume does not backfill the paused gap; edits preserve due/history and reconcile only future occurrences.
- Verified actual reporting semantics: `/reports/recurring` separates confirmed actual recurring INCOME/EXPENSE from pending occurrence counts and projected forecast events. Pending/projected values are not actual Transactions and must not be double-counted.
- Figma has no dedicated Recurring Schedule/Occurrence management frames. The only verified recurring-related design is the `Recurring schedule` metadata row in future-dated Transaction Detail node `11023:2655`; Checkpoint B therefore requires FinMate-design-system-derived screens.
- Recommended Checkpoint B scope: Transactions-tab Recurring entry; schedules and occurrences list/detail; create/edit/pause/resume; confirm/skip/reopen; forecast and deficit warnings; strict models/envelopes; selective invalidation; fake-boundary mutation tests; GET-only production runtime verification.
- Open product decisions remain around the exact Transactions entry treatment, whether manual materialization is exposed, and whether confirmation overrides are expanded by default. Implementation is awaiting explicit approval.

## 24. Recurring Transactions Checkpoint B implementation — 2026-11-29

- Implemented strict Recurring Schedule, Occurrence, Forecast and Recurring Report models plus API integration for list/detail/create/update/pause/resume, occurrence confirm/skip/reopen, 30-day forecast and `/reports/recurring`. No manual materialization API is exposed by the Flutter repository or UI.
- Added a Transactions/Recurring segmented control inside the existing Transactions tab, recurring overview, schedule list/detail/create/edit, occurrence list/detail/confirmation, and 30-day forecast screens. The five-tab navigation and existing Transaction list state are preserved.
- Schedule creation supports INCOME/EXPENSE only, shared active-account identity, hierarchical category selection, DAILY/WEEKLY/MONTHLY/YEARLY frequency and calendar-date fields. Edit keeps transaction type read-only and sends changed fields only, including explicit `end_date=null` when clearing an end date.
- Occurrence confirmation shows future-occurrence messaging, keeps overrides collapsed under `Adjust details`, submits only supported overrides, blocks duplicate submission and reconciles an ambiguous timeout with GET before enabling an intentional retry. Skip/reopen and pause/resume require explicit confirmation and are never automatically retried.
- Forecast renders the complete authoritative 30-day account/event/warning response. Actual forecast events support INCOME, EXPENSE and TRANSFER; recurring schedules remain limited to INCOME/EXPENSE. Exact money remains string/scaled-integer based; floating point is not used for authoritative values.
- Added selective cross-feature invalidation. Confirmed recurring financial mutations refresh Transactions, Accounts, Budgets, Analytics cash-flow/category data and recurring report/forecast state. Transaction mutations linked through `recurring_occurrence_id` refresh the corresponding recurring state without globally invalidating unrelated providers.
- Automated coverage added for strict envelopes, malformed HTTP 200, enum failure, occurrence snapshots, confirmation endpoint/payload, actual/materialized/virtual forecast events including TRANSFER, exact large monetary strings and leap/month-end calendar dates. Quality gates: focused recurring tests **7 passed**; full suite **125 passed, 0 failed**; analysis **0 issues**.
- Pixel_4 production-GET verification: authenticated Transactions tab, Recurring overview counts, actual empty Schedule list, Create Schedule form without submission, and 30-day Forecast all rendered successfully. Form scrolling and existing session were preserved; checked logcat contained no RenderFlex overflow, FlutterError or fatal exception. Internal evidence is stored under `artifacts/recurring/` and contains real financial information, so it must not be published unredacted.
- Production scheduler operational audit: Laravel schedules materialization daily at 00:05 `Asia/Ho_Chi_Minh`, but repository deployment configuration defines only one Apache web service (`render.yaml`), the Docker command is only `apache2-foreground`, and the entrypoint starts no scheduler/cron. Therefore scheduler execution is **NOT CONFIGURED in the repository deployment definition**. An external Render cron configured outside the repository could not be verified. Without such an external job, occurrences will not materialize automatically; this is an operational blocker, not a Flutter defect.
- Production POST/PATCH operations, populated schedule/occurrence detail states, confirm/skip/reopen, pause/resume and materialized-occurrence history remain **NOT TESTED at runtime** by policy; they are covered at the fake API/contract layer where available. Checkpoint B status: **PARTIAL** because the frontend is implemented and GET-verified, but production mutations are prohibited and automatic materialization is not configured by the checked deployment files.

## 25. Checkpoint C1 — Home Dashboard — 2026-11-29

- Replaced the Home-tab Accounts placeholder with a responsive, pull-to-refresh Dashboard. Accounts remains accessible through `/accounts` and the Home quick action.
- Added authenticated greeting/profile navigation, authoritative current/available/reserved balance, current-month income and expense, current-date Budget allocation summary, up to two active Saving Goals, up to five completed non-future Transactions, and recurring Upcoming items.
- Home loads independent sections concurrently from `GET /users/me`, `/reports/overview`, `/reports/cash-flow`, `/budgets`, `/reports/saving-goals`, `/transactions` and `/recurring-occurrences`. If no persisted upcoming occurrence is returned, it uses `GET /recurring-forecasts` and explicitly labels projected rows `VIRTUAL FORECAST` or `MATERIALIZED FORECAST`; it never fabricates occurrence IDs or triggers materialization.
- Section failures remain isolated and never silently become financial zero. Money display reuses exact server decimal strings. Budget progress reuses the shared actual-spending/goal-allocation/effective-remaining component.
- Added a selective Home refresh signal emitted only after successful Account, Transaction, Budget, Saving Goal and Recurring mutations. Profile greeting watches the canonical current-user provider.
- Focused automated coverage verifies authenticated greeting, authoritative balance/cash-flow display, independent empty states and strict Profile contracts. Final combined Flutter results are recorded below. Production GET/runtime evidence is stored internally under `artifacts/home/` and may contain sensitive financial data.

## 26. Checkpoint C2 — Profile & Settings — 2026-11-29

- Implemented strict `GET /users/me` parsing, Profile overview, avatar initials, read-only email, Edit Profile using `PATCH /users/me {full_name}`, About FinMate (`1.0.0+1` from project configuration), logout confirmation and user-cache invalidation before session removal.
- Change Password MVP support was added locally as authenticated `PATCH /users/me/password`. It verifies the current password, requires an 8+ character confirmed new password different from the submitted current password, relies on the existing hashed model cast, keeps the requesting token, revokes all other Sanctum tokens and never serializes hashes.
- Flutter includes the password form, visibility controls, validation/error handling and no automatic retry. The functional action is guarded by compile-time `ENABLE_PASSWORD_CHANGE`, defaulting to `false`, so the undeployed production API cannot be called accidentally.
- Backend feature tests cover successful hashing, current-token preservation, other-session revocation, incorrect current password, invalid confirmation/length and authentication. PHP/Composer are unavailable on this Windows environment, so backend tests are **PENDING GITHUB ACTIONS CI VERIFICATION** and no local backend PASS is claimed.
- Flutter quality gates: `flutter analyze --no-pub` **0 issues**; focused Home/Profile tests **6 passed**; full Flutter suite **131 passed, 0 failed**. Production Profile update, password change, logout/token revocation and all other mutations were not executed by policy.
- Outstanding release blockers remain: deploy and CI-verify the password endpoint before enabling `ENABLE_PASSWORD_CHANGE`; configure and prove the Laravel scheduler in production; perform authorized final integration/mutation testing. C1 status: **PASS for implementation, production GET verification pending final runtime pass**. C2 status: **PARTIAL** until the password backend is CI-verified and deployed.

## 27. Recurring Scheduler deployment fix — source implementation — 2026-11-29

- Added protected `POST /api/v1/internal/scheduler/recurring-materialization`. It fails closed when `SCHEDULER_SECRET` is absent or shorter than 32 characters, rejects missing/invalid `X-Scheduler-Secret`, and compares secrets with `hash_equals`.
- Refactored the existing Artisan command and endpoint to share `OccurrenceMaterializationService::materializeAll()`. No competing recurrence calculation was introduced. Existing per-user PostgreSQL advisory locks, schedule row locks and the unique schedule/date database constraint remain authoritative for concurrency and idempotency.
- Added `.github/workflows/recurring-materialization.yml`: daily `17:05 UTC` (00:05 Asia/Ho_Chi_Minh), manual dispatch, concurrency serialization, five-minute HTTP allowance for Render cold starts, failure propagation and GitHub-secret-only credentials.
- Existing `.github/workflows/ci.yml` already supplies PHP 8.2, Composer and isolated PostgreSQL, so scheduler tests were added to the existing backend Feature suite rather than creating duplicate CI infrastructure. Tests cover fail-closed configuration, missing/invalid credentials, delayed backlog recovery, repeated invocation, no Transaction creation and no Account balance mutation.
- Local backend tests were **NOT RUN** because PHP/Composer/Laravel are intentionally unavailable on this frontend workstation. Source implementation is complete; backend tests are **PENDING REMOTE CI**. No endpoint was called, no production materialization occurred, and no external secret/configuration was changed.
- Exact deployment and verification steps are documented in `docs/recurring-scheduler-deployment.md`. Scheduler status remains **NOT VERIFIED RUNNING** until CI passes, Render deploys the route, the workflow is manually dispatched, and resulting PENDING occurrences/no financial side effects are checked.
