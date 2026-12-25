# Quy tắc và workflow kiểm thử hệ thống FinMate (ST)

## 1. Phạm vi và nguyên tắc
ST kiểm tra quy trình nghiệp vụ xuyên suốt trên APK Flutter chạy trên Android Emulator, kết nối backend thật và database kiểm thử riêng. Không coi widget test dùng fake repository là ST. Dùng Maestro làm công cụ UI automation dự kiến; GitHub Actions để chạy tự động; Android Studio để quản lý emulator khi demo tại máy cá nhân. App ID đã đối chiếu frontend/android/app/build.gradle.kts: com.finmate.finmate_app. Không sửa logic sản phẩm hoặc expected để ép PASS.
Đọc 10-test-plan.md, 11-test-cases.md, tài liệu ST và RTM trước khi triển khai. Ưu tiên Core + Risk-based + Extended; không nhân bản ca UT/IT nếu không có mục tiêu xuyên hệ thống.

## 2. Nhánh, cấu trúc và môi trường
- Tạo testing/system từ feature khi bắt đầu thực thi ST; không merge/deploy tự động vào feature/main/develop. Tài liệu chính thức trên docs/business-spec.
- Đề xuất .github/workflows/system-tests.yml; testing/system/flows/<module>/TC-ST-*.yaml; testing/system/scripts/; testing/system/README.md; thư mục evidence/ được sinh khi chạy, không commit dữ liệu nhạy cảm.
- Chốt commit sản phẩm, Flutter SDK, Java 17, Android SDK/API, ABI emulator, Maestro version tương thích và ghi vào README/CI. Không dùng latest không kiểm soát sau khi đã xác nhận baseline.
- Xác định cấu hình URL backend thực tế từ source trước khi viết lệnh build. Backend test riêng, database test riêng, seed/reset có kiểm soát. Không dùng production hoặc DB demo. Emulator gọi host qua 10.0.2.2 nếu backend chạy trên host; không mặc định localhost là host.
- Secret test credentials, API keys qua GitHub Secrets và biến môi trường local; không ghi vào YAML, log hoặc screenshot. AI dùng dữ liệu ảnh giả lập đã chuẩn bị, giới hạn request; đánh giá trường xác định và tập danh mục chấp nhận được, không yêu cầu AI luôn trả cùng một danh mục.

## 3. Các bước triển khai
1. Rà soát TC-ST, RTM, quy trình nghiệp vụ, tiền điều kiện và dữ liệu; chọn smoke tối thiểu rồi mở rộng theo rủi ro. Mỗi flow có mã TC chính thức và expected độc lập.
2. Kiểm tra môi trường backend/DB, health check, seed tài khoản test; xác định cách reset giữa ca và dọn dữ liệu sau chạy. Không chạy song song các flow chia sẻ dữ liệu nếu chưa cô lập.
3. Tạo nhánh testing/system, cấu hình emulator, cài Flutter/Maestro; build APK debug dành cho môi trường test; cài APK qua adb; kiểm tra app launch và kết nối backend.
4. Viết smoke flow và chạy trên emulator thật trước. Ưu tiên accessibility/semantic ID ổn định, text khi phù hợp; không dùng tọa độ tuyệt đối trừ khi có lý do. Chờ điều kiện UI thay vì sleep tùy tiện. Kiểm tra kết quả nghiệp vụ, không chỉ kiểm tra nút tồn tại.
5. Viết flow theo nhóm nghiệp vụ; mỗi ca độc lập, dữ liệu duy nhất hoặc reset, kiểm tra trạng thái sau thao tác và sau reload khi cần. Không retry để che lỗi; ghi rõ lần chạy lại.
6. Chạy CI, thu minh chứng, phân tích FAIL, cập nhật kết quả và RTM. Kiểm tra defect hiện có trước khi lập mới; nghi vấn chưa rõ oracle đưa vào QA. NOT RUN ghi lý do; BLOCKED chỉ khi có trở ngại thực tế.

## 4. Workflow GitHub Actions dự kiến
Trigger workflow_dispatch (chọn smoke/full hoặc nhóm); push chỉ trên testing/system nếu cần, không kích hoạt deploy. Quyền contents: read, timeout và concurrency phù hợp.
- Checkout đúng SHA; setup Java/Flutter/Android SDK/Maestro phiên bản đã chốt.
- flutter pub get; kiểm tra backend test health và chuẩn bị dữ liệu.
- Build APK với cấu hình test đã xác minh; khởi động emulator trên runner Linux hỗ trợ KVM (ví dụ android-emulator-runner); chờ adb boot completed; cài APK.
- Chạy từng flow Maestro, lưu exit code riêng, JUnit XML, console log, debug output. Nếu FAIL, lấy screenshot ngay khi emulator còn sống (Maestro debug artifacts và/hoặc adb exec-out screencap -p), lưu logcat. Không reset app trước khi chụp. Tiếp tục ca độc lập khi phù hợp, tổng hợp exit code để CI đỏ nếu có lỗi; không dùng continue-on-error để biến FAIL thành PASS.
- Upload artifact với if: always(), kể cả khi thất bại; đặt tên theo run ID, commit, module và TC. Ghi rõ nếu emulator/build lỗi khiến không thể chụp màn hình. Không tuyên bố ảnh đã tồn tại khi chưa kiểm tra artifact.
- Cleanup test data theo quy tắc môi trường; không xóa dữ liệu ngoài phạm vi test.

## 5. Minh chứng và báo cáo
Mỗi TC: mã, SHA, run URL hoặc local run ID, thời gian, thiết bị/API, môi trường, expected/actual, PASS/FAIL/NOT RUN/BLOCKED, link log/screenshot, DEF/QA nếu có. Screenshot FAIL bắt buộc nếu UI còn khả dụng; P1/P2 lưu minh chứng phù hợp. Có thể thêm video nếu cần nhưng không bắt buộc. JUnit XML không thay thế đối chiếu RTM. Lưu ảnh theo TC-ST-xxx/failure.png; log và report cùng thư mục; giữ ảnh PASS đại diện phục vụ báo cáo. Không ghi token, mật khẩu hoặc dữ liệu tài chính thật.

## 6. Hướng dẫn demo trực tiếp trên Windows
Chuẩn bị trước buổi thi: Git, Flutter SDK, Android Studio + SDK/platform-tools, Java tương thích, emulator có tăng tốc, Maestro (ưu tiên WSL2 nếu bản CLI Windows không được hỗ trợ; xác minh adb nhìn thấy emulator Windows trước buổi thi). Có thể dùng môi trường Linux tương thích khác nếu WSL không kết nối được. Không cài lần đầu ngay lúc thi.

PowerShell tại máy cá nhân, sau khi nhánh và script đã được tạo:
```powershell
cd D:\finmate\finmate
git status
git fetch origin
git switch testing/system
git pull --ff-only origin testing/system
git rev-parse HEAD
flutter doctor -v
flutter devices
adb devices
cd frontend
flutter pub get
```
Nếu chưa có nhánh local: git switch -c testing/system --track origin/testing/system. Nếu working tree có thay đổi, xử lý trước khi switch; không reset --hard. Nếu chưa clone, git clone --branch testing/system https://github.com/mpiceus/finmate.git (cần quyền repo).

Mở Android Studio > Device Manager > Start emulator; kiểm tra adb devices có trạng thái device. Khởi động backend test hoặc xác nhận endpoint test sẵn sàng. Build bằng flutter build apk --debug kèm tham số môi trường đã xác minh từ source; cài adb install -r build/app/outputs/flutter-apk/app-debug.apk. Có thể dùng flutter run để demo thủ công nhưng không thay thế script tự động.
Từ môi trường shell có Maestro và adb kết nối cùng emulator, chạy maestro --version, adb devices, sau đó maestro test <đường-dẫn-flow-smoke>. Đường dẫn Windows/WSL và tham số report/debug phải được chốt trong README sau baseline. Khi triển khai, cung cấp script chạy một ca, cả nhóm và thu screenshot FAIL giống CI; demo bằng script đó thay vì gõ từng lệnh dài.
Trình tự trình bày: mở emulator, cho cô xem mã TC và expected, chạy một smoke flow, quan sát app tự thao tác, mở report/screenshot của run thực tế, đối chiếu RTM. Chuẩn bị sẵn artifact CI để dự phòng mạng hoặc emulator lỗi; phân biệt minh chứng chạy trước với kết quả live. Không cố tình làm hỏng app để tạo bug giả.

## 7. Điều kiện sẵn sàng
Chưa coi ST đã triển khai chỉ vì tài liệu này được commit. Cần xác nhận môi trường backend/DB test, config URL, phiên bản công cụ, emulator CI, baseline smoke PASS, thu screenshot khi assertion thất bại và chạy lại cùng flow trên máy cá nhân. Chốt các thông số chưa xác minh trong README trước khi thi. Không bắt buộc toàn bộ UT/IT PASS mới thiết kế ST; khi thực thi cần biết các defect còn mở và tác động đến flow.
