# FinMate — Danh sách nghiệp vụ v0.06

Trạng thái: v0.06, đối chiếu Requirements, Function List và code hiện hành. Phần đồng bộ ngân hàng thuộc mở rộng.

## 1. Quy ước

ID: B-[NHÓM]-[STT]. Giữ ID cũ cho nghiệp vụ chính, cấp số mới cho nghiệp vụ tách ra. Một nhóm người dùng cá nhân; hệ thống là chủ thể tự động. Tiền hành/kế tiếp biểu thị quan hệ xác thực hoặc hình thành đối tượng cần thiết, không phải trình tự thao tác bắt buộc. B-AUT-02 là tiền hành của mọi nghiệp vụ yêu cầu phiên xác thực; B-REC-02 chạy tự động nên không cần phiên đăng nhập. Đăng ký chỉ cần thực hiện khi chưa có tài khoản. Nguồn tiền và danh mục mặc định có thể tồn tại sẵn; danh mục chỉ là tiền hành khi nghiệp vụ cần danh mục tự tạo. Với cập nhật/xóa giao dịch, các nghiệp vụ tạo giao dịch là các nguồn thay thế tùy loại giao dịch, không phải điều kiện đồng thời. Tra cứu danh sách và báo cáo có thể thực hiện khi chưa có dữ liệu; không coi việc mở báo cáo hay phát sinh giao dịch là tiền hành bắt buộc. Dấu — là không có quan hệ được xác định. Quan hệ được ghi đối ứng hai chiều; chưa xác minh source.

## 2. Danh sách tổng hợp

| ID | Phân loại | Tên nghiệp vụ | Tổng quan | Chủ thể |
|---|---|---|---|---|
| B-AUT-01 | Xác thực và quản lý tài khoản | Đăng ký tài khoản | Tạo hồ sơ tài chính riêng | Người dùng |
| B-AUT-02 | Xác thực và quản lý tài khoản | Đăng nhập | Truy cập dữ liệu tài chính cá nhân. | Người dùng |
| B-AUT-03 | Xác thực và quản lý tài khoản | Cập nhật hồ sơ cá nhân | Duy trì thông tin nhận diện cá nhân chính xác. | Người dùng |
| B-AUT-04 | Xác thực và quản lý tài khoản | Tra cứu hồ sơ cá nhân | Nắm được thông tin hồ sơ hiện tại. | Người dùng |
| B-AUT-05 | Xác thực và quản lý tài khoản | Đăng xuất | Chủ động kết thúc quyền truy cập cá nhân. | Người dùng |
| B-ACC-01 | Quản lý nguồn tiền | Tạo nguồn tiền | Phản ánh nơi lưu giữ tiền để quản lý tài sản. | Người dùng |
| B-ACC-02 | Quản lý nguồn tiền | Theo dõi số dư nguồn tiền | Tra cứu nguồn tiền | Người dùng |
| B-ACC-03 | Quản lý nguồn tiền | Cập nhật nguồn tiền | Duy trì nguồn tiền phù hợp với nhu cầu tài chính hiện tại. | Người dùng |
| B-ACC-04 | Quản lý nguồn tiền | Xóa/ngừng sử dụng nguồn tiền | Loại nguồn tiền không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. | Người dùng |
| B-CAT-01 | Quản lý danh mục | Tạo danh mục | Tổ chức thu chi theo mục đích. | Người dùng |
| B-CAT-02 | Quản lý danh mục | Cập nhật danh mục | Duy trì danh mục phù hợp với nhu cầu tài chính hiện tại. | Người dùng |
| B-CAT-03 | Quản lý danh mục | Xóa/ngừng sử dụng danh mục | Loại danh mục không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. | Người dùng |
| B-CAT-04 | Quản lý danh mục | Tra cứu danh mục | Nắm được hệ thống phân loại thu chi hiện có. | Người dùng |
| B-TXN-01 | Quản lý giao dịch | Ghi nhận thu nhập | Ghi nhận biến động tài chính | Người dùng |
| B-TXN-02 | Quản lý giao dịch | Ghi nhận chi tiêu | Ghi nhận biến động tài chính | Người dùng |
| B-TXN-03 | Quản lý giao dịch | Chuyển tiền nội bộ | Ghi nhận biến động tài chính | Người dùng |
| B-TXN-04 | Quản lý giao dịch | Cập nhật giao dịch | Khắc phục thông tin giao dịch sai lệch. | Người dùng |
| B-TXN-05 | Quản lý giao dịch | Tra cứu lịch sử giao dịch | Tra cứu giao dịch | Người dùng |
| B-TXN-06 | Quản lý giao dịch | Lập giao dịch tương lai | Lập giao dịch tương lai | Người dùng |
| B-TXN-07 | Quản lý giao dịch | Xóa giao dịch | Loại bỏ giao dịch không còn hợp lệ. | Người dùng |
| B-REC-01 | Quản lý giao dịch định kỳ | Tạo lịch giao dịch định kỳ | Giảm việc ghi nhận lặp lại giao dịch theo chu kỳ. | Người dùng |
| B-REC-02 | Quản lý giao dịch định kỳ | Xử lý kỳ giao dịch định kỳ đến hạn | Hệ thống tạo kỳ chờ và người dùng xác nhận ghi nhận đúng một lần | Người dùng, Hệ thống |
| B-REC-03 | Quản lý giao dịch định kỳ | Cập nhật lịch giao dịch định kỳ | Duy trì lịch giao dịch định kỳ phù hợp với nhu cầu tài chính hiện tại. | Người dùng |
| B-REC-04 | Quản lý giao dịch định kỳ | Dừng lịch giao dịch định kỳ | Loại lịch giao dịch định kỳ không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. | Người dùng |
| B-REC-05 | Quản lý giao dịch định kỳ | Tra cứu lịch định kỳ | Theo dõi các cam kết giao dịch theo chu kỳ. | Người dùng |
| B-BUD-01 | Quản lý ngân sách | Tạo ngân sách | Xác lập giới hạn chi tiêu theo kế hoạch. | Người dùng |
| B-BUD-02 | Quản lý ngân sách | Theo dõi mức sử dụng ngân sách | Theo dõi ngân sách; Phản ánh chi tiêu thực tế | Người dùng |
| B-BUD-03 | Quản lý ngân sách | Cập nhật ngân sách | Duy trì ngân sách phù hợp với nhu cầu tài chính hiện tại. | Người dùng |
| B-BUD-04 | Quản lý ngân sách | Xóa/ngừng sử dụng ngân sách | Loại ngân sách không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. | Người dùng |
| B-SAV-01 | Quản lý mục tiêu tiết kiệm | Tạo mục tiêu tiết kiệm | Xác định đích tích lũy cho nhu cầu tương lai. | Người dùng |
| B-SAV-02 | Quản lý mục tiêu tiết kiệm | Ghi nhận tích lũy | Ghi nhận tích lũy | Người dùng |
| B-SAV-03 | Quản lý mục tiêu tiết kiệm | Theo dõi tiến độ tiết kiệm | Theo dõi mục tiêu | Người dùng |
| B-SAV-04 | Quản lý mục tiêu tiết kiệm | Cập nhật mục tiêu tiết kiệm | Duy trì mục tiêu tiết kiệm phù hợp với nhu cầu tài chính hiện tại. | Người dùng |
| B-SAV-05 | Quản lý mục tiêu tiết kiệm | Xóa/ngừng sử dụng mục tiêu tiết kiệm | Loại mục tiêu tiết kiệm không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. | Người dùng |
| B-RPT-01 | Theo dõi và phân tích tài chính | Theo dõi tổng quan tài chính | Xem tổng quan tài chính | Người dùng |
| B-RPT-02 | Theo dõi và phân tích tài chính | Phân tích dòng tiền và cơ cấu thu chi | Phân tích dòng tiền; Phân tích theo danh mục | Người dùng |
| B-RPT-03 | Theo dõi và phân tích tài chính | Phân tích tiến độ tiết kiệm | Phân tích tiến độ tiết kiệm | Người dùng |

## 3. Đặc tả chi tiết

### B-AUT-01 — Đăng ký tài khoản

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-AUT-01 |
| Phân loại nghiệp vụ | Xác thực và quản lý tài khoản |
| Tên nghiệp vụ | Đăng ký tài khoản |
| Tổng quan | Tạo hồ sơ tài chính riêng |
| Mô tả chi tiết | ■ **Mục đích:** Thiết lập danh tính riêng để quản lý tài chính cá nhân.<br>■ **Nội dung xử lý chính:** Đăng ký thông tin nhận diện và thông tin xác thực; bảo đảm tài khoản hợp lệ và không trùng lặp.<br>■ **Phạm vi dữ liệu:** Thông tin tài khoản, hồ sơ cá nhân. |
| ID nghiệp vụ tiền hành | — |
| ID nghiệp vụ kế tiếp | B-AUT-02 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu đăng ký tài khoản |
| Điều kiện tiền đề | Chưa đăng nhập |
| Đầu vào | Email, mật khẩu, tên |
| Đầu ra | Tài khoản mới |

### B-AUT-02 — Đăng nhập

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-AUT-02 |
| Phân loại nghiệp vụ | Xác thực và quản lý tài khoản |
| Tên nghiệp vụ | Đăng nhập |
| Tổng quan | Truy cập dữ liệu tài chính cá nhân. |
| Mô tả chi tiết | ■ **Mục đích:** Truy cập dữ liệu tài chính cá nhân.<br>■ **Nội dung xử lý chính:** Xác thực danh tính và thiết lập phiên truy cập hợp lệ.<br>■ **Phạm vi dữ liệu:** Tài khoản, thông tin xác thực, phiên truy cập<br>■ **Bổ sung:** Google Login đã triển khai; Facebook và Apple chưa triển khai. |
| ID nghiệp vụ tiền hành | B-AUT-01 |
| ID nghiệp vụ kế tiếp | B-AUT-03, B-AUT-04, B-AUT-05, B-ACC-01, B-ACC-02, B-ACC-03, B-ACC-04, B-CAT-01, B-CAT-02, B-CAT-03, B-CAT-04, B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-04, B-TXN-05, B-TXN-06, B-TXN-07, B-REC-01, B-REC-03, B-REC-04, B-REC-05, B-BUD-01, B-BUD-02, B-BUD-03, B-BUD-04, B-SAV-01, B-SAV-02, B-SAV-03, B-SAV-04, B-SAV-05, B-RPT-01, B-RPT-02, B-RPT-03 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần truy cập tài khoản |
| Điều kiện tiền đề | Có tài khoản hợp lệ |
| Đầu vào | Email, mật khẩu |
| Đầu ra | Phiên xác thực |

### B-AUT-03 — Cập nhật hồ sơ cá nhân

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-AUT-03 |
| Phân loại nghiệp vụ | Xác thực và quản lý tài khoản |
| Tên nghiệp vụ | Cập nhật hồ sơ cá nhân |
| Tổng quan | Duy trì thông tin nhận diện cá nhân chính xác. |
| Mô tả chi tiết | ■ **Mục đích:** Duy trì thông tin nhận diện cá nhân chính xác.<br>■ **Nội dung xử lý chính:** Cập nhật thông tin hồ sơ được phép thay đổi.<br>■ **Phạm vi dữ liệu:** Hồ sơ cá nhân |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần thay đổi hồ sơ |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Thông tin hồ sơ thay đổi |
| Đầu ra | Hồ sơ cập nhật |

### B-AUT-04 — Tra cứu hồ sơ cá nhân

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-AUT-04 |
| Phân loại nghiệp vụ | Xác thực và quản lý tài khoản |
| Tên nghiệp vụ | Tra cứu hồ sơ cá nhân |
| Tổng quan | Nắm được thông tin hồ sơ hiện tại. |
| Mô tả chi tiết | ■ **Mục đích:** Nắm được thông tin hồ sơ hiện tại.<br>■ **Nội dung xử lý chính:** Tra cứu thông tin nhận diện cá nhân được phép xem.<br>■ **Phạm vi dữ liệu:** Hồ sơ cá nhân |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần xem hồ sơ |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Danh tính người dùng |
| Đầu ra | Thông tin hồ sơ hiện tại |

### B-AUT-05 — Đăng xuất

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-AUT-05 |
| Phân loại nghiệp vụ | Xác thực và quản lý tài khoản |
| Tên nghiệp vụ | Đăng xuất |
| Tổng quan | Chủ động kết thúc quyền truy cập cá nhân. |
| Mô tả chi tiết | ■ **Mục đích:** Chủ động kết thúc quyền truy cập cá nhân.<br>■ **Nội dung xử lý chính:** Kết thúc phiên truy cập hiện tại.<br>■ **Phạm vi dữ liệu:** Phiên truy cập |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần kết thúc truy cập |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Phiên hiện tại |
| Đầu ra | Phiên kết thúc |

### B-ACC-01 — Tạo nguồn tiền

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-ACC-01 |
| Phân loại nghiệp vụ | Quản lý nguồn tiền |
| Tên nghiệp vụ | Tạo nguồn tiền |
| Tổng quan | Phản ánh nơi lưu giữ tiền để quản lý tài sản. |
| Mô tả chi tiết | ■ **Mục đích:** Phản ánh nơi lưu giữ tiền để quản lý tài sản.<br>■ **Nội dung xử lý chính:** Khai báo nguồn tiền và các thông tin nghiệp vụ cần thiết; xác lập dữ liệu hợp lệ.<br>■ **Phạm vi dữ liệu:** Nguồn tiền mặt, tài khoản ngân hàng |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | B-ACC-02, B-ACC-03, B-ACC-04, B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-06, B-REC-01 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi có nhu cầu tạo nguồn tiền |
| Điều kiện tiền đề | Đã đăng nhập; các dữ liệu tham chiếu nếu có phải hợp lệ |
| Đầu vào | Tên, loại nguồn tiền, số dư ban đầu, thông tin ngân hàng nếu có |
| Đầu ra | Nguồn tiền mới được ghi nhận |

### B-ACC-02 — Theo dõi số dư nguồn tiền

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-ACC-02 |
| Phân loại nghiệp vụ | Quản lý nguồn tiền |
| Tên nghiệp vụ | Theo dõi số dư nguồn tiền |
| Tổng quan | Tra cứu nguồn tiền |
| Mô tả chi tiết | ■ **Mục đích:** Nắm được lượng tiền hiện có tại từng nguồn và tổng tài sản.<br>■ **Nội dung xử lý chính:** Xác định số dư theo biến động giao dịch có hiệu lực; tổng hợp số dư các nguồn tiền thuộc người dùng.<br>■ **Phạm vi dữ liệu:** Nguồn tiền, số dư và giao dịch liên quan. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-ACC-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu tra cứu nguồn tiền |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Danh sách nguồn tiền của người dùng |
| Đầu ra | Số dư từng nguồn và tổng tài sản |

### B-ACC-03 — Cập nhật nguồn tiền

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-ACC-03 |
| Phân loại nghiệp vụ | Quản lý nguồn tiền |
| Tên nghiệp vụ | Cập nhật nguồn tiền |
| Tổng quan | Duy trì nguồn tiền phù hợp với nhu cầu tài chính hiện tại. |
| Mô tả chi tiết | ■ **Mục đích:** Duy trì nguồn tiền phù hợp với nhu cầu tài chính hiện tại.<br>■ **Nội dung xử lý chính:** Điều chỉnh thông tin được phép thay đổi; bảo đảm tính nhất quán với dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Nguồn tiền mặt, tài khoản ngân hàng |
| ID nghiệp vụ tiền hành | B-AUT-02, B-ACC-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần thay đổi nguồn tiền |
| Điều kiện tiền đề | Đã đăng nhập; nguồn tiền tồn tại và thuộc phạm vi được phép cập nhật |
| Đầu vào | Mã nguồn tiền, thông tin thay đổi |
| Đầu ra | Nguồn tiền được cập nhật |

### B-ACC-04 — Xóa/ngừng sử dụng nguồn tiền

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-ACC-04 |
| Phân loại nghiệp vụ | Quản lý nguồn tiền |
| Tên nghiệp vụ | Xóa/ngừng sử dụng nguồn tiền |
| Tổng quan | Loại nguồn tiền không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. |
| Mô tả chi tiết | ■ **Mục đích:** Loại nguồn tiền không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành.<br>■ **Nội dung xử lý chính:** Kết thúc hiệu lực hoặc loại bỏ theo chính sách dữ liệu; bảo toàn dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Nguồn tiền mặt, tài khoản ngân hàng<br>■ **Bổ sung:** Bảo toàn lịch sử giao dịch. Cơ chế xóa vật lý hay ngừng hiệu lực cần xác minh theo source. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-ACC-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi không còn nhu cầu sử dụng nguồn tiền |
| Điều kiện tiền đề | Đã đăng nhập; nguồn tiền tồn tại và được phép loại bỏ |
| Đầu vào | Mã nguồn tiền |
| Đầu ra | Nguồn tiền không còn được sử dụng theo chính sách |

### B-CAT-01 — Tạo danh mục

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-CAT-01 |
| Phân loại nghiệp vụ | Quản lý danh mục |
| Tên nghiệp vụ | Tạo danh mục |
| Tổng quan | Tổ chức thu chi theo mục đích. |
| Mô tả chi tiết | ■ **Mục đích:** Tổ chức thu chi theo mục đích.<br>■ **Nội dung xử lý chính:** Khai báo danh mục và các thông tin nghiệp vụ cần thiết; xác lập dữ liệu hợp lệ.<br>■ **Phạm vi dữ liệu:** Danh mục thu/chi, quan hệ cha con |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | B-CAT-02, B-CAT-03, B-TXN-01, B-TXN-02, B-TXN-06, B-REC-01, B-BUD-01 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi có nhu cầu tạo danh mục |
| Điều kiện tiền đề | Đã đăng nhập; các dữ liệu tham chiếu nếu có phải hợp lệ |
| Đầu vào | Tên, biểu tượng, loại thu/chi, danh mục cha nếu có |
| Đầu ra | Danh mục mới được ghi nhận |

### B-CAT-02 — Cập nhật danh mục

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-CAT-02 |
| Phân loại nghiệp vụ | Quản lý danh mục |
| Tên nghiệp vụ | Cập nhật danh mục |
| Tổng quan | Duy trì danh mục phù hợp với nhu cầu tài chính hiện tại. |
| Mô tả chi tiết | ■ **Mục đích:** Duy trì danh mục phù hợp với nhu cầu tài chính hiện tại.<br>■ **Nội dung xử lý chính:** Điều chỉnh thông tin được phép thay đổi; bảo đảm tính nhất quán với dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Danh mục thu/chi, quan hệ cha con |
| ID nghiệp vụ tiền hành | B-AUT-02, B-CAT-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần thay đổi danh mục |
| Điều kiện tiền đề | Đã đăng nhập; danh mục tồn tại và thuộc phạm vi được phép cập nhật |
| Đầu vào | Mã danh mục, thông tin thay đổi |
| Đầu ra | Danh mục được cập nhật |

### B-CAT-03 — Xóa/ngừng sử dụng danh mục

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-CAT-03 |
| Phân loại nghiệp vụ | Quản lý danh mục |
| Tên nghiệp vụ | Xóa/ngừng sử dụng danh mục |
| Tổng quan | Loại danh mục không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. |
| Mô tả chi tiết | ■ **Mục đích:** Loại danh mục không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành.<br>■ **Nội dung xử lý chính:** Kết thúc hiệu lực hoặc loại bỏ theo chính sách dữ liệu; bảo toàn dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Danh mục thu/chi, quan hệ cha con<br>■ **Bổ sung:** Không làm mất lịch sử giao dịch. Cơ chế xóa vật lý hay ngừng hiệu lực cần xác minh theo source. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-CAT-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi không còn nhu cầu sử dụng danh mục |
| Điều kiện tiền đề | Đã đăng nhập; danh mục tồn tại và được phép loại bỏ |
| Đầu vào | Mã danh mục |
| Đầu ra | Danh mục không còn được sử dụng theo chính sách |

### B-CAT-04 — Tra cứu danh mục

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-CAT-04 |
| Phân loại nghiệp vụ | Quản lý danh mục |
| Tên nghiệp vụ | Tra cứu danh mục |
| Tổng quan | Nắm được hệ thống phân loại thu chi hiện có. |
| Mô tả chi tiết | ■ **Mục đích:** Nắm được hệ thống phân loại thu chi hiện có.<br>■ **Nội dung xử lý chính:** Tra cứu danh mục theo loại và phân cấp.<br>■ **Phạm vi dữ liệu:** Danh mục thu/chi |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần tra cứu danh mục |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Loại danh mục nếu có |
| Đầu ra | Danh sách danh mục phù hợp |

### B-TXN-01 — Ghi nhận thu nhập

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-01 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Ghi nhận thu nhập |
| Tổng quan | Ghi nhận biến động tài chính |
| Mô tả chi tiết | ■ **Mục đích:** Theo dõi các khoản tiền nhận được và biến động tăng tài sản.<br>■ **Nội dung xử lý chính:** Ghi nhận giá trị, thời điểm, nguồn tiếp nhận và danh mục thu nhập; phản ánh số dư và số liệu thu nhập tương ứng.<br>■ **Phạm vi dữ liệu:** Giao dịch thu, nguồn tiền, danh mục thu nhập.<br>■ **Bổ sung:** Không bao gồm điều chuyển tiền nội bộ. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-ACC-01, B-CAT-01 |
| ID nghiệp vụ kế tiếp | B-TXN-04, B-TXN-07 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu ghi nhận giao dịch |
| Điều kiện tiền đề | Đã đăng nhập; nguồn tiền hợp lệ |
| Đầu vào | Số tiền, nguồn nhận, danh mục thu, ngày, ghi chú |
| Đầu ra | Giao dịch thu; số dư nguồn nhận tăng khi có hiệu lực |

### B-TXN-02 — Ghi nhận chi tiêu

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-02 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Ghi nhận chi tiêu |
| Tổng quan | Ghi nhận biến động tài chính |
| Mô tả chi tiết | ■ **Mục đích:** Theo dõi các khoản tiền đã chi và kiểm soát mức chi tiêu cá nhân.<br>■ **Nội dung xử lý chính:** Ghi nhận giá trị, thời điểm, nguồn chi và mục đích chi; phản ánh số dư, ngân sách và thống kê liên quan.<br>■ **Phạm vi dữ liệu:** Giao dịch chi, nguồn tiền, danh mục chi, ngân sách, ảnh giao dịch nếu có.<br>■ **Bổ sung:** AI hỗ trợ trích xuất thông tin và gợi ý danh mục từ ảnh; người dùng kiểm tra và xác nhận dữ liệu trước khi ghi nhận. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-ACC-01, B-CAT-01 |
| ID nghiệp vụ kế tiếp | B-TXN-04, B-TXN-07 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu ghi nhận giao dịch |
| Điều kiện tiền đề | Đã đăng nhập; nguồn tiền hợp lệ |
| Đầu vào | Số tiền, nguồn chi, danh mục chi, ngày, ghi chú |
| Đầu ra | Giao dịch chi; số dư giảm khi có hiệu lực; ngân sách liên quan được phản ánh |

### B-TXN-03 — Chuyển tiền nội bộ

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-03 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Chuyển tiền nội bộ |
| Tổng quan | Ghi nhận biến động tài chính |
| Mô tả chi tiết | ■ **Mục đích:** Phân bổ lại tiền giữa các nguồn thuộc cùng người dùng.<br>■ **Nội dung xử lý chính:** Ghi nhận khoản điều chuyển và phản ánh biến động giảm ở nguồn đi, tăng ở nguồn đến.<br>■ **Phạm vi dữ liệu:** Giao dịch chuyển tiền và hai nguồn tiền liên quan.<br>■ **Bổ sung:** Không làm thay đổi tổng tài sản hoặc được tính vào thu nhập, chi tiêu. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-ACC-01 |
| ID nghiệp vụ kế tiếp | B-TXN-04, B-TXN-07 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu ghi nhận giao dịch |
| Điều kiện tiền đề | Đã đăng nhập; nguồn tiền hợp lệ |
| Đầu vào | Số tiền, nguồn đi, nguồn đến, ngày |
| Đầu ra | Giao dịch chuyển; hai số dư thay đổi tương ứng, tổng tài sản không đổi |

### B-TXN-04 — Cập nhật giao dịch

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-04 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Cập nhật giao dịch |
| Tổng quan | Khắc phục thông tin giao dịch sai lệch. |
| Mô tả chi tiết | ■ **Mục đích:** Khắc phục thông tin giao dịch sai lệch.<br>■ **Nội dung xử lý chính:** Điều chỉnh thông tin giao dịch; đối chiếu tác động tài chính cũ và mới.<br>■ **Phạm vi dữ liệu:** Giao dịch, số dư, ngân sách và báo cáo liên quan |
| ID nghiệp vụ tiền hành | B-AUT-02, B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-06, B-REC-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần sửa giao dịch |
| Điều kiện tiền đề | Đã đăng nhập; giao dịch tồn tại và thuộc người dùng |
| Đầu vào | Mã giao dịch, dữ liệu mới |
| Đầu ra | Giao dịch và số liệu liên quan được cập nhật |

### B-TXN-05 — Tra cứu lịch sử giao dịch

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-05 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Tra cứu lịch sử giao dịch |
| Tổng quan | Tra cứu giao dịch |
| Mô tả chi tiết | ■ **Mục đích:** Đối chiếu các khoản thu chi và điều chuyển đã ghi nhận.<br>■ **Nội dung xử lý chính:** Tra cứu danh sách và chi tiết giao dịch theo thời gian, loại, danh mục hoặc nguồn tiền.<br>■ **Phạm vi dữ liệu:** Lịch sử giao dịch thuộc người dùng. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu tra cứu giao dịch |
| Điều kiện tiền đề | Đã đăng nhập; dữ liệu liên quan thuộc người dùng |
| Đầu vào | Khoảng thời gian, loại, danh mục, nguồn tiền |
| Đầu ra | Danh sách phù hợp và chi tiết |

### B-TXN-06 — Lập giao dịch tương lai

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-06 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Lập giao dịch tương lai |
| Tổng quan | Lập giao dịch tương lai |
| Mô tả chi tiết | ■ **Mục đích:** Chủ động dự kiến các khoản thu chi hoặc điều chuyển chưa phát sinh.<br>■ **Nội dung xử lý chính:** Ghi nhận thông tin giao dịch dự kiến gắn với thời điểm tương lai.<br>■ **Phạm vi dữ liệu:** Giao dịch dự kiến, thời điểm và nguồn tiền liên quan.<br>■ **Bổ sung:** Chưa tác động số dư trước khi có hiệu lực; đã triển khai theo phạm vi hiện tại. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-ACC-01, B-CAT-01 |
| ID nghiệp vụ kế tiếp | B-TXN-04, B-TXN-07 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu lập giao dịch tương lai |
| Điều kiện tiền đề | Đã đăng nhập; dữ liệu liên quan thuộc người dùng |
| Đầu vào | Thông tin giao dịch, ngày tương lai |
| Đầu ra | Giao dịch dự kiến chưa tác động số dư |

### B-TXN-07 — Xóa giao dịch

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-07 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Xóa giao dịch |
| Tổng quan | Loại bỏ giao dịch không còn hợp lệ. |
| Mô tả chi tiết | ■ **Mục đích:** Loại bỏ giao dịch không còn hợp lệ.<br>■ **Nội dung xử lý chính:** Loại giao dịch khỏi số liệu hiệu lực theo chính sách; điều chỉnh tác động tài chính tương ứng.<br>■ **Phạm vi dữ liệu:** Giao dịch, số dư, ngân sách và báo cáo liên quan |
| ID nghiệp vụ tiền hành | B-AUT-02, B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-06, B-REC-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần loại bỏ giao dịch |
| Điều kiện tiền đề | Đã đăng nhập; giao dịch tồn tại và thuộc người dùng |
| Đầu vào | Mã giao dịch |
| Đầu ra | Giao dịch bị loại khỏi số liệu hiệu lực; tác động tài chính được điều chỉnh |

### B-REC-01 — Tạo lịch giao dịch định kỳ

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-REC-01 |
| Phân loại nghiệp vụ | Quản lý giao dịch định kỳ |
| Tên nghiệp vụ | Tạo lịch giao dịch định kỳ |
| Tổng quan | Giảm việc ghi nhận lặp lại giao dịch theo chu kỳ. |
| Mô tả chi tiết | ■ **Mục đích:** Giảm việc ghi nhận lặp lại giao dịch theo chu kỳ.<br>■ **Nội dung xử lý chính:** Khai báo lịch giao dịch định kỳ và các thông tin nghiệp vụ cần thiết; xác lập dữ liệu hợp lệ.<br>■ **Phạm vi dữ liệu:** Lịch, mẫu giao dịch, nguồn tiền, danh mục |
| ID nghiệp vụ tiền hành | B-AUT-02, B-ACC-01, B-CAT-01 |
| ID nghiệp vụ kế tiếp | B-REC-02, B-REC-03, B-REC-04 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi có nhu cầu tạo lịch giao dịch định kỳ |
| Điều kiện tiền đề | Đã đăng nhập; các dữ liệu tham chiếu nếu có phải hợp lệ |
| Đầu vào | Mẫu giao dịch, chu kỳ, ngày bắt đầu/kết thúc nếu có |
| Đầu ra | Lịch giao dịch định kỳ mới được ghi nhận |

### B-REC-02 — Xử lý kỳ giao dịch định kỳ đến hạn

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-REC-02 |
| Phân loại nghiệp vụ | Quản lý giao dịch định kỳ |
| Tên nghiệp vụ | Xử lý kỳ giao dịch định kỳ đến hạn |
| Tổng quan | Ghi nhận đúng một lần mỗi kỳ |
| Mô tả chi tiết | ■ **Mục đích:** Bảo đảm các khoản giao dịch theo lịch được ghi nhận đúng kỳ và không trùng lặp.<br>■ **Nội dung xử lý chính:** Xác định kỳ đến hạn, kiểm tra điều kiện thực hiện, ghi nhận giao dịch và quản lý kỳ tiếp theo hoặc kết quả lỗi.<br>■ **Phạm vi dữ liệu:** Lịch định kỳ có hiệu lực, kỳ đến hạn, giao dịch phát sinh. |
| ID nghiệp vụ tiền hành | B-REC-01 |
| ID nghiệp vụ kế tiếp | B-TXN-04, B-TXN-07 |
| Đối tượng thực hiện | Hệ thống |
| Trigger | Đến hạn theo lịch |
| Điều kiện tiền đề | Lịch có hiệu lực và đến hạn |
| Đầu vào | Lịch, kỳ đến hạn, nguồn tiền, danh mục |
| Đầu ra | Giao dịch phát sinh hoặc kết quả lỗi |

### B-REC-03 — Cập nhật lịch giao dịch định kỳ

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-REC-03 |
| Phân loại nghiệp vụ | Quản lý giao dịch định kỳ |
| Tên nghiệp vụ | Cập nhật lịch giao dịch định kỳ |
| Tổng quan | Duy trì lịch giao dịch định kỳ phù hợp với nhu cầu tài chính hiện tại. |
| Mô tả chi tiết | ■ **Mục đích:** Duy trì lịch giao dịch định kỳ phù hợp với nhu cầu tài chính hiện tại.<br>■ **Nội dung xử lý chính:** Điều chỉnh thông tin được phép thay đổi; bảo đảm tính nhất quán với dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Lịch, mẫu giao dịch, nguồn tiền, danh mục |
| ID nghiệp vụ tiền hành | B-AUT-02, B-REC-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần thay đổi lịch giao dịch định kỳ |
| Điều kiện tiền đề | Đã đăng nhập; lịch giao dịch định kỳ tồn tại và thuộc phạm vi được phép cập nhật |
| Đầu vào | Mã lịch giao dịch định kỳ, thông tin thay đổi |
| Đầu ra | Lịch giao dịch định kỳ được cập nhật |

### B-REC-04 — Dừng lịch giao dịch định kỳ

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-REC-04 |
| Phân loại nghiệp vụ | Quản lý giao dịch định kỳ |
| Tên nghiệp vụ | Dừng lịch giao dịch định kỳ |
| Tổng quan | Loại lịch giao dịch định kỳ không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. |
| Mô tả chi tiết | ■ **Mục đích:** Loại lịch giao dịch định kỳ không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành.<br>■ **Nội dung xử lý chính:** Kết thúc hiệu lực hoặc loại bỏ theo chính sách dữ liệu; bảo toàn dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Lịch, mẫu giao dịch, nguồn tiền, danh mục<br>■ **Bổ sung:** Không phát sinh kỳ mới theo lịch đã dừng; giữ giao dịch đã phát sinh. Cơ chế xóa vật lý hay ngừng hiệu lực cần xác minh theo source. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-REC-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi không còn nhu cầu sử dụng lịch giao dịch định kỳ |
| Điều kiện tiền đề | Đã đăng nhập; lịch giao dịch định kỳ tồn tại và được phép loại bỏ |
| Đầu vào | Mã lịch giao dịch định kỳ |
| Đầu ra | Lịch giao dịch định kỳ không còn được sử dụng theo chính sách |

### B-REC-05 — Tra cứu lịch định kỳ

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-REC-05 |
| Phân loại nghiệp vụ | Quản lý giao dịch định kỳ |
| Tên nghiệp vụ | Tra cứu lịch định kỳ |
| Tổng quan | Theo dõi các cam kết giao dịch theo chu kỳ. |
| Mô tả chi tiết | ■ **Mục đích:** Theo dõi các cam kết giao dịch theo chu kỳ.<br>■ **Nội dung xử lý chính:** Tra cứu lịch và thông tin kỳ liên quan.<br>■ **Phạm vi dữ liệu:** Lịch định kỳ, kỳ phát sinh |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần theo dõi lịch |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Điều kiện lọc nếu có |
| Đầu ra | Danh sách lịch và thông tin kỳ |

### B-BUD-01 — Tạo ngân sách

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-BUD-01 |
| Phân loại nghiệp vụ | Quản lý ngân sách |
| Tên nghiệp vụ | Tạo ngân sách |
| Tổng quan | Xác lập giới hạn chi tiêu theo kế hoạch. |
| Mô tả chi tiết | ■ **Mục đích:** Xác lập giới hạn chi tiêu theo kế hoạch.<br>■ **Nội dung xử lý chính:** Khai báo ngân sách và các thông tin nghiệp vụ cần thiết; xác lập dữ liệu hợp lệ.<br>■ **Phạm vi dữ liệu:** Ngân sách, kỳ và danh mục áp dụng |
| ID nghiệp vụ tiền hành | B-AUT-02, B-CAT-01 |
| ID nghiệp vụ kế tiếp | B-BUD-02, B-BUD-03, B-BUD-04 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi có nhu cầu tạo ngân sách |
| Điều kiện tiền đề | Đã đăng nhập; các dữ liệu tham chiếu nếu có phải hợp lệ |
| Đầu vào | Tên, hạn mức, kỳ, danh mục áp dụng |
| Đầu ra | Ngân sách mới được ghi nhận |

### B-BUD-02 — Theo dõi mức sử dụng ngân sách

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-BUD-02 |
| Phân loại nghiệp vụ | Quản lý ngân sách |
| Tên nghiệp vụ | Theo dõi mức sử dụng ngân sách |
| Tổng quan | Theo dõi ngân sách; Phản ánh chi tiêu thực tế |
| Mô tả chi tiết | ■ **Mục đích:** Đánh giá mức chi thực tế so với kế hoạch và nhận biết nguy cơ vượt ngân sách.<br>■ **Nội dung xử lý chính:** Tổng hợp khoản chi thuộc phạm vi ngân sách; xác định số đã sử dụng, còn lại, tỷ lệ sử dụng và trạng thái gần hoặc vượt hạn mức.<br>■ **Phạm vi dữ liệu:** Ngân sách, kỳ áp dụng, danh mục và giao dịch chi liên quan. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-BUD-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu theo dõi ngân sách; Khi tổng hợp ngân sách |
| Điều kiện tiền đề | Đã đăng nhập; ngân sách thuộc người dùng nếu đã tồn tại; Có ngân sách và dữ liệu giao dịch |
| Đầu vào | Ngân sách, giao dịch chi phù hợp; Hạn mức, kỳ, danh mục, giao dịch chi |
| Đầu ra | Đã chi, còn lại, tỷ lệ sử dụng; Mức sử dụng và trạng thái gần/vượt hạn mức |

### B-BUD-03 — Cập nhật ngân sách

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-BUD-03 |
| Phân loại nghiệp vụ | Quản lý ngân sách |
| Tên nghiệp vụ | Cập nhật ngân sách |
| Tổng quan | Duy trì ngân sách phù hợp với nhu cầu tài chính hiện tại. |
| Mô tả chi tiết | ■ **Mục đích:** Duy trì ngân sách phù hợp với nhu cầu tài chính hiện tại.<br>■ **Nội dung xử lý chính:** Điều chỉnh thông tin được phép thay đổi; bảo đảm tính nhất quán với dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Ngân sách, kỳ và danh mục áp dụng |
| ID nghiệp vụ tiền hành | B-AUT-02, B-BUD-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần thay đổi ngân sách |
| Điều kiện tiền đề | Đã đăng nhập; ngân sách tồn tại và thuộc phạm vi được phép cập nhật |
| Đầu vào | Mã ngân sách, thông tin thay đổi |
| Đầu ra | Ngân sách được cập nhật |

### B-BUD-04 — Xóa/ngừng sử dụng ngân sách

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-BUD-04 |
| Phân loại nghiệp vụ | Quản lý ngân sách |
| Tên nghiệp vụ | Xóa/ngừng sử dụng ngân sách |
| Tổng quan | Loại ngân sách không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. |
| Mô tả chi tiết | ■ **Mục đích:** Loại ngân sách không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành.<br>■ **Nội dung xử lý chính:** Kết thúc hiệu lực hoặc loại bỏ theo chính sách dữ liệu; bảo toàn dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Ngân sách, kỳ và danh mục áp dụng<br>■ **Bổ sung:** Không đồng nghĩa với xóa giao dịch chi. Cơ chế xóa vật lý hay ngừng hiệu lực cần xác minh theo source. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-BUD-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi không còn nhu cầu sử dụng ngân sách |
| Điều kiện tiền đề | Đã đăng nhập; ngân sách tồn tại và được phép loại bỏ |
| Đầu vào | Mã ngân sách |
| Đầu ra | Ngân sách không còn được sử dụng theo chính sách |

### B-SAV-01 — Tạo mục tiêu tiết kiệm

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-SAV-01 |
| Phân loại nghiệp vụ | Quản lý mục tiêu tiết kiệm |
| Tên nghiệp vụ | Tạo mục tiêu tiết kiệm |
| Tổng quan | Xác định đích tích lũy cho nhu cầu tương lai. |
| Mô tả chi tiết | ■ **Mục đích:** Xác định đích tích lũy cho nhu cầu tương lai.<br>■ **Nội dung xử lý chính:** Khai báo mục tiêu tiết kiệm và các thông tin nghiệp vụ cần thiết; xác lập dữ liệu hợp lệ.<br>■ **Phạm vi dữ liệu:** Mục tiêu tiết kiệm của người dùng |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | B-SAV-02, B-SAV-03, B-SAV-04, B-SAV-05 |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi có nhu cầu tạo mục tiêu tiết kiệm |
| Điều kiện tiền đề | Đã đăng nhập; các dữ liệu tham chiếu nếu có phải hợp lệ |
| Đầu vào | Tên, số tiền mục tiêu, thời hạn nếu có |
| Đầu ra | Mục tiêu tiết kiệm mới được ghi nhận |

### B-SAV-02 — Ghi nhận tích lũy

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-SAV-02 |
| Phân loại nghiệp vụ | Quản lý mục tiêu tiết kiệm |
| Tên nghiệp vụ | Ghi nhận tích lũy |
| Tổng quan | Ghi nhận tích lũy |
| Mô tả chi tiết | ■ **Mục đích:** Phản ánh phần tiền đã dành cho một mục tiêu tiết kiệm.<br>■ **Nội dung xử lý chính:** Ghi nhận khoản tích lũy gắn với mục tiêu và phản ánh giá trị tích lũy tương ứng.<br>■ **Phạm vi dữ liệu:** Mục tiêu và khoản tích lũy.<br>■ **Bổ sung:** Cơ chế ghi nhận và tác động đến nguồn tiền cần xác minh. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-SAV-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu ghi nhận tích lũy |
| Điều kiện tiền đề | Đã đăng nhập; mục tiêu thuộc người dùng nếu đã tồn tại |
| Đầu vào | Mã mục tiêu, số tiền tích lũy |
| Đầu ra | Tiến độ tích lũy cập nhật |

### B-SAV-03 — Theo dõi tiến độ tiết kiệm

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-SAV-03 |
| Phân loại nghiệp vụ | Quản lý mục tiêu tiết kiệm |
| Tên nghiệp vụ | Theo dõi tiến độ tiết kiệm |
| Tổng quan | Theo dõi mục tiêu |
| Mô tả chi tiết | ■ **Mục đích:** Đánh giá mức độ hoàn thành của từng mục tiêu tiết kiệm.<br>■ **Nội dung xử lý chính:** Xác định số tiền đã tích lũy, số tiền còn thiếu và tiến độ so với giá trị mục tiêu.<br>■ **Phạm vi dữ liệu:** Mục tiêu tiết kiệm và dữ liệu tích lũy. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-SAV-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu theo dõi mục tiêu |
| Điều kiện tiền đề | Đã đăng nhập; mục tiêu thuộc người dùng nếu đã tồn tại |
| Đầu vào | Mục tiêu và khoản tích lũy |
| Đầu ra | Đã tích lũy, còn thiếu, tiến độ |

### B-SAV-04 — Cập nhật mục tiêu tiết kiệm

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-SAV-04 |
| Phân loại nghiệp vụ | Quản lý mục tiêu tiết kiệm |
| Tên nghiệp vụ | Cập nhật mục tiêu tiết kiệm |
| Tổng quan | Duy trì mục tiêu tiết kiệm phù hợp với nhu cầu tài chính hiện tại. |
| Mô tả chi tiết | ■ **Mục đích:** Duy trì mục tiêu tiết kiệm phù hợp với nhu cầu tài chính hiện tại.<br>■ **Nội dung xử lý chính:** Điều chỉnh thông tin được phép thay đổi; bảo đảm tính nhất quán với dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Mục tiêu tiết kiệm của người dùng |
| ID nghiệp vụ tiền hành | B-AUT-02, B-SAV-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi cần thay đổi mục tiêu tiết kiệm |
| Điều kiện tiền đề | Đã đăng nhập; mục tiêu tiết kiệm tồn tại và thuộc phạm vi được phép cập nhật |
| Đầu vào | Mã mục tiêu tiết kiệm, thông tin thay đổi |
| Đầu ra | Mục tiêu tiết kiệm được cập nhật |

### B-SAV-05 — Xóa/ngừng sử dụng mục tiêu tiết kiệm

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-SAV-05 |
| Phân loại nghiệp vụ | Quản lý mục tiêu tiết kiệm |
| Tên nghiệp vụ | Xóa/ngừng sử dụng mục tiêu tiết kiệm |
| Tổng quan | Loại mục tiêu tiết kiệm không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành. |
| Mô tả chi tiết | ■ **Mục đích:** Loại mục tiêu tiết kiệm không còn nhu cầu sử dụng khỏi phạm vi quản lý hiện hành.<br>■ **Nội dung xử lý chính:** Kết thúc hiệu lực hoặc loại bỏ theo chính sách dữ liệu; bảo toàn dữ liệu liên quan.<br>■ **Phạm vi dữ liệu:** Mục tiêu tiết kiệm của người dùng<br>■ **Bổ sung:** Không mặc định xóa giao dịch tài chính liên quan. Cơ chế xóa vật lý hay ngừng hiệu lực cần xác minh theo source. |
| ID nghiệp vụ tiền hành | B-AUT-02, B-SAV-01 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi không còn nhu cầu sử dụng mục tiêu tiết kiệm |
| Điều kiện tiền đề | Đã đăng nhập; mục tiêu tiết kiệm tồn tại và được phép loại bỏ |
| Đầu vào | Mã mục tiêu tiết kiệm |
| Đầu ra | Mục tiêu tiết kiệm không còn được sử dụng theo chính sách |

### B-RPT-01 — Theo dõi tổng quan tài chính

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-RPT-01 |
| Phân loại nghiệp vụ | Theo dõi và phân tích tài chính |
| Tên nghiệp vụ | Theo dõi tổng quan tài chính |
| Tổng quan | Xem tổng quan tài chính |
| Mô tả chi tiết | ■ **Mục đích:** Nắm bắt tình hình tài chính cá nhân một cách tổng thể.<br>■ **Nội dung xử lý chính:** Tổng hợp tài sản, biến động giao dịch và các chỉ số ngân sách, tiết kiệm trong phạm vi theo dõi.<br>■ **Phạm vi dữ liệu:** Nguồn tiền, giao dịch, ngân sách và mục tiêu tiết kiệm. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu xem tổng quan tài chính |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Nguồn tiền, giao dịch, ngân sách, mục tiêu |
| Đầu ra | Tổng tài sản và các chỉ số tổng quan |

### B-RPT-02 — Phân tích dòng tiền và cơ cấu thu chi

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-RPT-02 |
| Phân loại nghiệp vụ | Theo dõi và phân tích tài chính |
| Tên nghiệp vụ | Phân tích dòng tiền và cơ cấu thu chi |
| Tổng quan | Phân tích dòng tiền; Phân tích theo danh mục |
| Mô tả chi tiết | ■ **Mục đích:** Đánh giá cân đối thu chi và nhận diện các nhóm thu nhập, chi tiêu chủ yếu.<br>■ **Nội dung xử lý chính:** Tổng hợp thu nhập, chi tiêu và dòng tiền ròng theo kỳ; phân tích cơ cấu theo danh mục.<br>■ **Phạm vi dữ liệu:** Giao dịch, danh mục và kỳ báo cáo.<br>■ **Bổ sung:** Không tính điều chuyển nội bộ vào thu nhập hoặc chi tiêu. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu phân tích dòng tiền; Khi người dùng yêu cầu phân tích theo danh mục |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Kỳ ngày/tuần/tháng/năm, giao dịch; Kỳ, giao dịch, danh mục |
| Đầu ra | Tổng thu, tổng chi, dòng tiền ròng và biểu đồ; Cơ cấu thu chi theo danh mục |

### B-RPT-03 — Phân tích tiến độ tiết kiệm

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-RPT-03 |
| Phân loại nghiệp vụ | Theo dõi và phân tích tài chính |
| Tên nghiệp vụ | Phân tích tiến độ tiết kiệm |
| Tổng quan | Phân tích tiến độ tiết kiệm |
| Mô tả chi tiết | ■ **Mục đích:** Đánh giá tổng thể tình hình thực hiện các mục tiêu tiết kiệm.<br>■ **Nội dung xử lý chính:** Tổng hợp và đối chiếu tiến độ của từng mục tiêu dựa trên giá trị mục tiêu và số tiền tích lũy.<br>■ **Phạm vi dữ liệu:** Danh sách mục tiêu và dữ liệu tích lũy. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi người dùng yêu cầu phân tích tiến độ tiết kiệm |
| Điều kiện tiền đề | Đã đăng nhập |
| Đầu vào | Mục tiêu, khoản tích lũy |
| Đầu ra | Tiến độ từng mục tiêu |



## 4. Bổ sung nghiệp vụ v0.06

| ID | Phân loại | Tên nghiệp vụ | Tổng quan | Chủ thể |
|---|---|---|---|---|
| B-ACC-05 | Quản lý nguồn tiền | Kết nối và đồng bộ nguồn tiền ngân hàng | Liên kết ngân hàng và cập nhật số dư ở giai đoạn mở rộng. | Người dùng, Hệ thống |
| B-TXN-08 | Quản lý giao dịch | Hỗ trợ ghi nhận và phân loại giao dịch | Nhận ảnh, trích xuất và đề xuất danh mục; người dùng xác nhận. | Người dùng, Hệ thống |
| B-TXN-09 | Quản lý giao dịch | Đồng bộ giao dịch ngân hàng | Nhận dữ liệu giao dịch trực tiếp từ ngân hàng trong tương lai. | Người dùng, Hệ thống |
| B-BUD-05 | Quản lý ngân sách | Quản lý kế hoạch sử dụng ngân sách | Xác định hạn mức khả dụng và cảnh báo cân đối tiết kiệm. | Người dùng, Hệ thống |
| B-SAV-06 | Quản lý mục tiêu tiết kiệm | Đánh giá khả năng thực hiện mục tiêu tiết kiệm | Dự kiến tiến độ, đánh giá tính khả thi và cảnh báo. | Người dùng, Hệ thống |
| B-SAV-07 | Quản lý mục tiêu tiết kiệm | Hoàn thành mục tiêu tiết kiệm | Ghi nhận hoàn thành mục tiêu theo điều kiện. | Người dùng |

### B-ACC-05 — Kết nối và đồng bộ nguồn tiền ngân hàng

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-ACC-05 |
| Phân loại nghiệp vụ | Quản lý nguồn tiền |
| Tên nghiệp vụ | Kết nối và đồng bộ nguồn tiền ngân hàng |
| Tổng quan | Liên kết ngân hàng và cập nhật số dư ở giai đoạn mở rộng. |
| Mô tả chi tiết | Mục đích: Liên kết ngân hàng và cập nhật số dư ở giai đoạn mở rộng. Nội dung xử lý chính: Kết nối và đồng bộ nguồn tiền ngân hàng. Nằm ngoài phạm vi triển khai hiện tại. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng, Hệ thống |
| Trigger | Khi phát sinh nhu cầu nghiệp vụ |
| Điều kiện tiền đề | Dữ liệu thuộc người dùng và hợp lệ |
| Đầu vào | Thông tin nghiệp vụ liên quan |
| Đầu ra | Kết quả nghiệp vụ tương ứng |

### B-TXN-08 — Hỗ trợ ghi nhận và phân loại giao dịch

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-08 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Hỗ trợ ghi nhận và phân loại giao dịch |
| Tổng quan | Nhận ảnh, trích xuất và đề xuất danh mục; người dùng xác nhận. |
| Mô tả chi tiết | Mục đích: Nhận ảnh, trích xuất và đề xuất danh mục; người dùng xác nhận. Nội dung xử lý chính: Hỗ trợ ghi nhận và phân loại giao dịch. Liên kết chi tiết chức năng trong FL v0.06. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng, Hệ thống |
| Trigger | Khi phát sinh nhu cầu nghiệp vụ |
| Điều kiện tiền đề | Dữ liệu thuộc người dùng và hợp lệ |
| Đầu vào | Thông tin nghiệp vụ liên quan |
| Đầu ra | Kết quả nghiệp vụ tương ứng |

### B-TXN-09 — Đồng bộ giao dịch ngân hàng

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-TXN-09 |
| Phân loại nghiệp vụ | Quản lý giao dịch |
| Tên nghiệp vụ | Đồng bộ giao dịch ngân hàng |
| Tổng quan | Nhận dữ liệu giao dịch trực tiếp từ ngân hàng trong tương lai. |
| Mô tả chi tiết | Mục đích: Nhận dữ liệu giao dịch trực tiếp từ ngân hàng trong tương lai. Nội dung xử lý chính: Đồng bộ giao dịch ngân hàng. Nằm ngoài phạm vi triển khai hiện tại. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng, Hệ thống |
| Trigger | Khi phát sinh nhu cầu nghiệp vụ |
| Điều kiện tiền đề | Dữ liệu thuộc người dùng và hợp lệ |
| Đầu vào | Thông tin nghiệp vụ liên quan |
| Đầu ra | Kết quả nghiệp vụ tương ứng |

### B-BUD-05 — Quản lý kế hoạch sử dụng ngân sách

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-BUD-05 |
| Phân loại nghiệp vụ | Quản lý ngân sách |
| Tên nghiệp vụ | Quản lý kế hoạch sử dụng ngân sách |
| Tổng quan | Xác định hạn mức khả dụng và cảnh báo cân đối tiết kiệm. |
| Mô tả chi tiết | Mục đích: Xác định hạn mức khả dụng và cảnh báo cân đối tiết kiệm. Nội dung xử lý chính: Quản lý kế hoạch sử dụng ngân sách. Liên kết chi tiết chức năng trong FL v0.06. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng, Hệ thống |
| Trigger | Khi phát sinh nhu cầu nghiệp vụ |
| Điều kiện tiền đề | Dữ liệu thuộc người dùng và hợp lệ |
| Đầu vào | Thông tin nghiệp vụ liên quan |
| Đầu ra | Kết quả nghiệp vụ tương ứng |

### B-SAV-06 — Đánh giá khả năng thực hiện mục tiêu tiết kiệm

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-SAV-06 |
| Phân loại nghiệp vụ | Quản lý mục tiêu tiết kiệm |
| Tên nghiệp vụ | Đánh giá khả năng thực hiện mục tiêu tiết kiệm |
| Tổng quan | Dự kiến tiến độ, đánh giá tính khả thi và cảnh báo. |
| Mô tả chi tiết | Mục đích: Dự kiến tiến độ, đánh giá tính khả thi và cảnh báo. Nội dung xử lý chính: Đánh giá khả năng thực hiện mục tiêu tiết kiệm. Liên kết chi tiết chức năng trong FL v0.06. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng, Hệ thống |
| Trigger | Khi phát sinh nhu cầu nghiệp vụ |
| Điều kiện tiền đề | Dữ liệu thuộc người dùng và hợp lệ |
| Đầu vào | Thông tin nghiệp vụ liên quan |
| Đầu ra | Kết quả nghiệp vụ tương ứng |

### B-SAV-07 — Hoàn thành mục tiêu tiết kiệm

| Trường thông tin | Nội dung |
|---|---|
| ID nghiệp vụ | B-SAV-07 |
| Phân loại nghiệp vụ | Quản lý mục tiêu tiết kiệm |
| Tên nghiệp vụ | Hoàn thành mục tiêu tiết kiệm |
| Tổng quan | Ghi nhận hoàn thành mục tiêu theo điều kiện. |
| Mô tả chi tiết | Mục đích: Ghi nhận hoàn thành mục tiêu theo điều kiện. Nội dung xử lý chính: Hoàn thành mục tiêu tiết kiệm. Liên kết chi tiết chức năng trong FL v0.06. |
| ID nghiệp vụ tiền hành | B-AUT-02 |
| ID nghiệp vụ kế tiếp | — |
| Đối tượng thực hiện | Người dùng |
| Trigger | Khi phát sinh nhu cầu nghiệp vụ |
| Điều kiện tiền đề | Dữ liệu thuộc người dùng và hợp lệ |
| Đầu vào | Thông tin nghiệp vụ liên quan |
| Đầu ra | Kết quả nghiệp vụ tương ứng |

