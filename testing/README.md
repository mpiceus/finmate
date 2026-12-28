# FinMate — chạy kiểm thử local

Nhánh tổng hợp: testing/regression-collect. Không bắt buộc chạy toàn bộ. Kết quả lịch sử V1/V2 giữ nguyên; lần chạy mới phải ghi SHA, môi trường và phiên bản thực tế. Script có mặt không đồng nghĩa đã PASS.

## Chuẩn bị
- Git, PHP 8.2, Composer, PostgreSQL 18, Flutter 3.50.4, JDK 17, Android SDK, Node 22, Python 3 và JMeter 5.6.3 theo suite cần chạy.
- Tạo DB riêng, không dùng production. Backend PHPUnit dùng cấu hình phpunit.xml và guard TestCase.php (localhost, port 55432, DB finmate_auth_test*). API/ST dùng backend local với DB riêng đã migrate. Không dùng chung DB đang chạy suite khác.
- Flutter 3.50.4 yêu cầu AGP >=9.1.1: checkout hiện dùng 9.1.0. Từ frontend chạy .\scripts\prepare-st-local.ps1 để áp dụng AGP 9.1.1, flutter pub get và phân tích tĩnh toàn bộ ST. Script sửa cấu hình local có chủ đích; không commit thay đổi AGP/lockfile khi chưa duyệt. Không bỏ qua validation.
- Không commit .env, token, ảnh riêng tư hoặc evidence.

## UT/IT
Backend: cd backend; composer install; php vendor/bin/phpunit. Chọn --filter theo tên test. Frontend: cd frontend; flutter pub get; flutter test. Chạy file riêng bằng flutter test test/<file>.dart.

## API
npm install -g newman@6.2.3. Khởi động backend local đã migrate, kiểm tra /api/health. Từ root: .\testing\postman\run-api.ps1 -Module AUT -ConfirmIsolatedDatabase. Mỗi module chạy riêng; không dùng DB production. JUnit và metadata trong testing/postman/results (ignored). Collection tên V1 là nguồn lịch sử, không mặc định coi toàn bộ đã tương thích V2.

## ST
Backend local cổng 8000. Tạo hai tài khoản fixture finmate.st.a@example.com và finmate.st.b@example.com qua đăng ký local; đặt ST_PASSWORD_A và ST_PASSWORD_B trong môi trường PowerShell. Không dùng tài khoản thật. Kiểm tra dữ liệu fixture theo từng TC, tránh chạy đồng thời. adb devices; dart pub global activate junitreport. Từ frontend: .\scripts\run-st.ps1 -Module AUT -Device <serial> -Baseline V2. Có thể thêm -Filter TC-ST-AUT-003. Mặc định API thật, adb reverse cho thiết bị vật lý. Evidence mặc định D:\finmate-evidence, đổi bằng -EvidenceRoot. Chưa xác nhận end-to-end toàn bộ ST V2.

## Security
Xem security/README.md. Chạy PHPUnit và Flutter security offline trên máy local; remote security chỉ trên môi trường đã được phê duyệt, không chạy cùng performance.

## Performance và AI
Xem README từng thư mục. JMeter chạy từ máy local nhưng target là Render kiểm thử riêng, không phải production. Dữ liệu/token/ảnh AI không nằm trong Git. Không seed/reset hoặc gửi ảnh thật nếu chưa được phê duyệt.

## Minh chứng
Lưu SHA, module, TC, thời gian, thiết bị, target, kết quả thô và JUnit/CSV. Phân biệt FAIL nghiệp vụ với BLOCKED môi trường. Không thay kết quả V1 bằng kết quả V2 chưa thực thi.
