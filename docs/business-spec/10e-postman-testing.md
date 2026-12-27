# Kiểm thử REST API bằng Postman/Newman

Áp dụng [Test Plan](10-test-plan.md), [TC](11-test-cases.md), [baseline](10b-test-baselines.md), [quy tắc minh chứng](10d-execution-log-rules.md).

## Mục tiêu và kiến trúc
Postman/Newman gửi HTTP thật tới Laravel REST API, qua routing, middleware, xác thực, validation, controller, service và database. Không cần Flutter. Đây là phương thức thực thi bổ sung cho IT, không phải mức kiểm thử độc lập. Tái sử dụng TC gốc; không cộng trùng số TC. Assertion DB hoặc mock không được suy ra từ response HTTP.

## Môi trường
Nhánh testing/api xuất phát từ mốc BL-01 fbc98e78f0f35935d60596e8051456f697c251f5. Xác minh SHA backend thực tế trước mỗi run. Chỉ dùng backend local và DB kiểm thử. Tài khoản API riêng với ST; ưu tiên instance, DB và port riêng nếu có reset, scheduler hoặc thay đổi thời gian. Không gọi production, không migrate fresh trên DB dùng chung. AI hoãn BL-02 theo baseline hiện hành.

## Lựa chọn AUT ban đầu
| TC gốc | Request | Expected HTTP | Giới hạn đối chứng | Trạng thái Postman |
|---|---|---|---|---|
| TC-IT-AUT-001 | POST auth/register | 201, user và token | Kiểm tra provisioning qua API nếu có; không chứng minh số bản ghi DB | PARTIAL |
| TC-IT-AUT-006 | POST auth/register với full_name số 123 | 422 full_name | Không chứng minh DB không đổi | FAIL – DEF-AUT-001 |
| TC-IT-AUT-016 | POST auth/login | 200, token đúng user | Kiểm tra token qua GET me | PASS |
| TC-IT-AUT-017 | POST auth/login sai mật khẩu | 401 | Không chứng minh số token DB | PARTIAL |
| TC-IT-AUT-020 | GET users/me và auth/me | 200, chỉ dữ liệu A | Cần fixture B để đối chứng | PASS |
| TC-IT-AUT-028 | POST auth/logout rồi GET users/me với token cũ | 204 rồi 401 | Không chứng minh xóa vật lý token DB | PARTIAL |

Danh sách ban đầu, không phải giới hạn số lượng. Các module còn lại lựa chọn theo Core + Risk-based + Extended, ghi lý do không chọn. Không thay đổi expected hoặc kết quả PHPUnit hiện có.

## Minh chứng
Mỗi run lưu XML gốc, metadata Run ID, baseline, source SHA, test SHA, revision đặc tả, môi trường, thời gian. JSON nếu xuất phải che token, mật khẩu và dữ liệu nhạy cảm. Ảnh báo cáo cho ca quan trọng/FAIL/BLOCKED theo quy tắc chung. Không commit secret. Đối chiếu DEF-ID trước khi lập lỗi mới; phân biệt lỗi fixture, HTTP transport và sản phẩm. Kết quả Postman chưa chạy không được ghi PASS. Không ghi đè kết quả UT/IT/ST.

## Kết quả AUT – 27/12/2026

Run ID: AUT-V1-20261227-091959-960-1574e382. Local Newman 6.2.3; 09:19:59–09:20:27 UTC+7; API 127.0.0.1:8000. Source checkout a36061a; test c039936. Hai checkout sạch; chưa xác minh tiến trình server thuộc checkout này.

12 request gồm setup/teardown; 20 assertion, 18 đạt, 2 fail cùng TC-IT-AUT-006 (201 thay vì 422). Tái hiện DEF-AUT-001, không tạo bug mới. Hai TC PASS đầy đủ phạm vi HTTP, ba TC PARTIAL do chưa đối chứng DB, một TC FAIL. Không cộng trùng TC IT. Exit code 1. XML và metadata lưu local tại D:/finmate-evidence/V1/API/AUT/AUT-V1-20261227-091959-960-1574e382/. Chưa xác nhận ảnh minh chứng hoặc bản XML trên Git. Chỉ thực thi local, không dùng GitHub Actions. Không cần chạy lại chỉ để cập nhật tài liệu.
