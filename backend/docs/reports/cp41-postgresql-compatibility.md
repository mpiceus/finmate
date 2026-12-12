# CP4.1 — PostgreSQL compatibility and CP4 acceptance

## Quyết định nghiệp vụ IT04

Kết quả lịch sử CP4 vẫn là **PARTIAL**. Kỳ vọng tại thời điểm chạy là **Hóa đơn** (ID 506), còn bản nháp chọn **Nhà ở → Điện** (ID 403). Cả hai danh mục khi đó thuộc User A và có loại EXPENSE. Số tiền 850.000 VND, timestamp UTC, ngày chứng từ, loại giao dịch và note đều đúng.

CP4.1 **chấp nhận hồi cứu** lựa chọn **Nhà ở → Điện** vì cụ thể và phù hợp hơn với giao dịch thanh toán tiền điện. Quy tắc áp dụng là chọn danh mục phù hợp nhất trong các danh mục người dùng được phép sử dụng. Quyết định này không thay giá trị kỳ vọng trong artifact lịch sử. Lượt ST03 trong CP4.1 là kiểm thử riêng sau khi chọn cấu hình PostgreSQL.

## PostgreSQL

Kiểm thử trên nhánh Neon cô lập đã được duyệt. Runtime dùng PHP 8.2.35, PDO PostgreSQL/libpq 14.24, Laravel 12.70.1 và PostgreSQL 18.7. Kết nối không persistent trong ma trận.

Với endpoint pooled và native prepares, probe thấy Parse và Execute theo protocol PostgreSQL thành công. `pdo_pgsql` 8.2.35 gửi SQL `DEALLOCATE` khi giải phóng statement và bỏ qua kết quả của lệnh này. Trên cùng endpoint, phép thử tách riêng lệnh đó trả **26000** (prepared statement does not exist). Observer trên phiên test ghi nhận phiên chuyển sang `idle in transaction (aborted)` ngay sau lần giải phóng PDO statement. Câu lệnh kế tiếp trả **25P02**. Qua API đăng ký, lỗi lộ ra ở truy vấn tài khoản mặc định trong `UserProvisioningService::provisionDefaults`; Laravel rollback transaction và người dùng tổng hợp không được lưu.

[Neon — transaction pooling](https://neon.com/docs/connect/connection-pooling) · [PHP 8.2.35 — PDO statement destructor](https://raw.githubusercontent.com/php/php-src/php-8.2.35/ext/pdo_pgsql/pgsql_statement.c) · [PHP — PostgreSQL PDO one-shot](https://www.php.net/manual/en/class.pdo-pgsql.php)

## Kết quả kiểm thử CP4.1

| Cấu hình | Truy vấn tham số trong transaction | Đăng ký, cấp danh mục, đăng nhập và Sanctum | Scan mock, mapping và rollback |
|---|---|---|---|
| A — Direct + native | PASS | PASS | PASS |
| B — Pooled + native | FAIL, `25P02` sau `26000` | Đăng ký 500, user thử không tồn tại sau rollback | Dừng sau lỗi; login và scan chưa chạy |
| C — Pooled + one-shot | PASS | PASS | PASS |
| D — Pooled + emulation | PASS | PASS | PASS |

Ở A, C và D, đăng ký cấp 57 danh mục và một tài khoản tiền mặt. Ca rollback có chủ đích ném lỗi sau khi cấp đủ danh mục, xác minh không còn user, danh mục hay tài khoản từ transaction bị hủy. Draft mock ánh xạ đúng danh mục thuộc user ở cả ba cấu hình.

Retest thật chạy một lần qua Laravel với cấu hình A và ảnh ST03 cũ. HTTP 200 sau 4,368 giây. Draft trả decimal string `"850000"`, VND, `2026-10-06T07:20:00Z`, `observed_date=2026-10-06`, EXPENSE, **Nhà ở → Điện** thuộc user thử và `requires_confirmation=true`. Transport ghi 1 lượt OCR.space và 1 lượt Gemini, cả hai HTTP 200, không retry. Snapshot tài chính và danh sách file lưu trước/sau scan trùng khớp.

## Cấu hình đề xuất cho CP5

Dùng endpoint **direct + native PDO prepares** cho Laravel. Trong Neon Console, chọn đúng nhánh, database và role của môi trường được duyệt, mở **Connect**, tắt **Connection pooling**, rồi đưa cấu hình direct vào secret store của backend. Nếu dùng `DB_URL`, kiểm tra giá trị hiệu lực vì Laravel ưu tiên URL khi hợp nhất cấu hình. Nếu dùng các biến rời, đặt đúng host direct và tránh một `DB_URL` pooled còn sót lại. Giữ TLS và xác minh cấu hình hiệu lực sau khi tái tạo config cache. Không chép connection string vào issue, log hay chat.

Direct dùng một kết nối PostgreSQL cho mỗi kết nối PDO đang mở. Trước khi mở rộng số instance hoặc worker trên Render, kiểm tra giới hạn kết nối theo compute và dự trù phần dành cho worker hoặc tác vụ khác. Nếu cần pooling, `PDO::PGSQL_ATTR_DISABLE_PREPARES` với emulation tắt là phương án cần cấu hình và kiểm chứng riêng trên runtime đích. One-shot vẫn gửi tham số tách khỏi câu lệnh ở protocol; emulation xử lý tham số ở client. Không bật emulation toàn cục.

Để rollback thay đổi cấu hình khi triển khai, dùng cấu hình đã xác minh tương thích hoặc tắt `AI_SERVICE_ENABLED` trong khi xử lý. Cờ AI chỉ dừng scan, nên không giải quyết lỗi đăng ký nếu backend quay lại pooled + native prepares.
