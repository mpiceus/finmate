# DEF-ACC-001 — API tổng tài sản lỗi tràn số khi tổng các nguồn hợp lệ vượt numeric(15,2)

- Trạng thái: Open; TC-IT-ACC-157 FAIL; Severity: Major; Priority xử lý: P3 (thấp). TC giữ P1 theo rủi ro tổng hợp tài sản; ca dữ liệu cực trị thuộc Extended. Khả năng xảy ra thực tế rất thấp do tổng tài sản phải vượt gần 10.000 tỷ đồng; phạm vi ảnh hưởng hẹp đối với khách hàng mục tiêu. Không ưu tiên sửa trước demo.
- Yêu cầu: BR-ACC-06.
- Build: 8a707374e4ba407c281d61c789e921c6c2d1eb1f; testing/backend-acc.
- Môi trường: GitHub Actions Ubuntu 24.04, PHP 8.2.37, PostgreSQL test độc lập; 23/12/2026.
- Tiền điều kiện: người dùng có hai nguồn REGULAR ACTIVE, mỗi nguồn có số dư ban đầu 6000000000000.00, không có giao dịch.
- Tái hiện: GET /api/v1/accounts/summary với token người dùng.
- Expected: HTTP 200, active_total_balance và all_total_balance bằng 12000000000000.00; không mất dữ liệu.
- Actual: HTTP 500; hai trường tổng không có giá trị; SQLSTATE 22003. Assertion bảo toàn số dư ban đầu đã chạy trước assertion HTTP.
- Nguyên nhân: AccountBalanceService::summary ép SUM(balance) sang numeric(15,2), giới hạn 9999999999999.99; tổng hợp vượt phạm vi dù từng nguồn hợp lệ.
- Ảnh hưởng: không xem được tổng quan nguồn tiền khi tổng vượt giới hạn; chưa xác minh ảnh hưởng production; không có bằng chứng mất dữ liệu.
- Đề xuất: dùng kiểu tổng hợp đủ rộng hoặc numeric không giới hạn precision, kiểm tra tương thích API/frontend; không sửa sản phẩm trong phạm vi kiểm thử.
- Minh chứng: [run đầu](https://github.com/mpiceus/finmate/actions/runs/51265669231), [retest](https://github.com/mpiceus/finmate/actions/runs/51266305859), [artifact](https://github.com/mpiceus/finmate/actions/runs/51266305859/artifacts/17634661459).
- Retest sau chỉnh harness (không sửa sản phẩm): xác nhận HTTP 500 và SQLSTATE 22003. Chưa retest sau sửa sản phẩm.
- Artifact có log, JUnit, HTML, PNG theo workflow; chưa kiểm tra trực tiếp từng dòng JUnit hoặc ảnh.

## Sai lệch mã kiểm thử đã xử lý

TC-IT-ACC-001: fixture factory bỏ qua provisioning khi đăng ký, dẫn tới không có CASH. Sửa fixture đăng ký qua API, giữ expected, retest không ghi nhận failure. Không cấp defect sản phẩm.
