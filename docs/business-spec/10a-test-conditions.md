# 2.1. Phân tích yêu cầu kiểm thử

Bản dự thảo để rà soát. Căn cứ: 03-business-rules.md, 04-data-constraints.md, 05-requirements.md, 10-test-plan.md. Không ghi kết quả thực thi. Mã COND theo mã nguồn và số thứ tự; thay thế mã nhóm dự thảo trước đây để tránh trùng.

## Rà soát yêu cầu

| ID | Vấn đề | Xử lý |
|---|---|---|
| REV-01 | BR-TXN-24: trạng thái giao dịch tương lai thiếu số dư chưa rõ | Kiểm tra không đổi số dư; xác nhận trạng thái với nhóm |
| REV-02 | BR-SAV-19: thiếu ngân sách | Không suy diễn khả thi dòng tiền |
| REV-03 | FR-SAV-13: mức cụ thể của đề xuất | Xác nhận tiêu chí nội dung |
| REV-04 | NFR-PER: cấu hình đo | Theo Test Plan |
| REV-05 | NFR-AIQ: mẫu 10 ảnh | Báo cáo mẫu nhỏ, không suy rộng |
| REV-06 | NFR-REL-05: phục hồi mạng | Đối chiếu trạng thái thực tế, không giả định retry tự động |
| REV-07 | NFR-USA-03: định dạng | Đối chiếu quy ước ứng dụng |
| REV-08 | DC-COM-06: trường trạng thái | Kiểm tra cấm tự gán |
| REV-09 | DC-SAV-13: mảng chi | Kiểm tra thiếu, rỗng, một và nhiều phần tử |
| REV-10 | DC-TXN-12: kích thước | Đo sau xử lý |

## Bảng điều kiện


### AUT

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-FR-AUT-01-01 | AUT | Đăng ký bằng email — Tạo tài khoản bằng email | Tạo tài khoản email hợp lệ | FR-AUT-01 | BR-AUT-01 | DC-AUT-01, DC-AUT-02, DC-AUT-03, DC-AUT-04, DC-AUT-05, DC-AUT-06 | — | RSK-AUT-01, RSK-SEC-02, RSK-USA-01 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-01-02 | AUT | Đăng ký bằng email — Tạo tài khoản bằng email | email trùng hoặc dữ liệu sai bị từ chối. | FR-AUT-01 | BR-AUT-01 | DC-AUT-01, DC-AUT-02, DC-AUT-03, DC-AUT-04, DC-AUT-05, DC-AUT-06 | — | RSK-AUT-01, RSK-SEC-02, RSK-USA-01 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-02-01 | AUT | Đăng ký bằng Google — Tạo tài khoản qua Google | Google token hợp lệ tạo tài khoản duy nhất | FR-AUT-02 | BR-AUT-01 | DC-AUT-11 | — | RSK-AUT-03 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-02-02 | AUT | Đăng ký bằng Google — Tạo tài khoản qua Google | token sai bị từ chối. | FR-AUT-02 | BR-AUT-01 | DC-AUT-11 | — | RSK-AUT-03 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-05-01 | AUT | Đăng nhập bằng email — Xác thực bằng email và mật khẩu | Thông tin đúng tạo phiên | FR-AUT-05 | BR-AUT-02 | DC-AUT-02, DC-AUT-04, DC-AUT-07 | — | RSK-AUT-01, RSK-AUT-02, RSK-SEC-02, RSK-SEC-03 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-05-02 | AUT | Đăng nhập bằng email — Xác thực bằng email và mật khẩu | thông tin sai không tạo phiên. | FR-AUT-05 | BR-AUT-02 | DC-AUT-02, DC-AUT-04, DC-AUT-07 | — | RSK-AUT-01, RSK-AUT-02, RSK-SEC-02, RSK-SEC-03 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-06-01 | AUT | Đăng nhập bằng Google — Xác thực qua Google | Google token hợp lệ tạo phiên đúng người dùng | FR-AUT-06 | BR-AUT-02 | DC-AUT-11 | — | RSK-AUT-02, RSK-AUT-03, RSK-SEC-02 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-06-02 | AUT | Đăng nhập bằng Google — Xác thực qua Google | token sai bị từ chối. | FR-AUT-06 | BR-AUT-02 | DC-AUT-11 | — | RSK-AUT-02, RSK-AUT-03, RSK-SEC-02 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-09-01 | AUT | Cập nhật thông tin cá nhân — Thay đổi hồ sơ người dùng | Thông tin hợp lệ được cập nhật và đọc lại | FR-AUT-09 | BR-AUT-04 | DC-AUT-01, DC-AUT-10 | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-AUT-09-02 | AUT | Cập nhật thông tin cá nhân — Thay đổi hồ sơ người dùng | email không đổi. | FR-AUT-09 | BR-AUT-04 | DC-AUT-01, DC-AUT-10 | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-AUT-10-01 | AUT | Xem thông tin cá nhân — Tra cứu hồ sơ cá nhân | Hiển thị đúng hồ sơ của người đang đăng nhập. | FR-AUT-10 | — | — | — | RSK-SEC-01 | P1 | Hệ thống | Chức năng |
| COND-FR-AUT-11-01 | AUT | Đăng xuất — Kết thúc phiên sử dụng | Phiên đã đăng xuất không truy cập được tài nguyên bảo vệ. | FR-AUT-11 | BR-AUT-06 | — | — | RSK-AUT-02 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-12-01 | AUT | Đổi mật khẩu — Thay đổi mật khẩu tài khoản | Mật khẩu hiện tại đúng và mật khẩu mới hợp lệ được chấp nhận | FR-AUT-12 | BR-AUT-05 | DC-AUT-06, DC-AUT-08, DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Hệ thống | Chức năng |
| COND-FR-AUT-12-02 | AUT | Đổi mật khẩu — Thay đổi mật khẩu tài khoản | mật khẩu cũ không đăng nhập được. | FR-AUT-12 | BR-AUT-05 | DC-AUT-06, DC-AUT-08, DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Hệ thống | Chức năng |
| COND-BR-AUT-01-01 | AUT | Tính duy nhất của tài khoản | Mỗi email chỉ định danh một tài khoản. | FR-AUT-01, FR-AUT-02 | BR-AUT-01 | — | — | RSK-AUT-01, RSK-AUT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-AUT-02-01 | AUT | Điều kiện đăng nhập | Thông tin xác thực phải hợp lệ. | FR-AUT-05, FR-AUT-06 | BR-AUT-02 | — | — | RSK-AUT-01, RSK-AUT-02, RSK-AUT-03, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-AUT-03-01 | AUT | Quyền sở hữu dữ liệu | Người dùng chỉ truy cập và xử lý dữ liệu thuộc quyền sở hữu của mình. | — | BR-AUT-03 | — | — | RSK-SEC-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-AUT-04-01 | AUT | Điều kiện cập nhật hồ sơ | Người dùng chỉ cập nhật hồ sơ của chính mình. | FR-AUT-09 | BR-AUT-04 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-AUT-05-01 | AUT | Xác thực khi đổi mật khẩu | Tài khoản sử dụng mật khẩu phải xác thực mật khẩu hiện tại trước khi đổi. | FR-AUT-12 | BR-AUT-05 | — | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-AUT-06-01 | AUT | Kết thúc phiên truy cập | Phiên đã đăng xuất không còn được dùng để thực hiện nghiệp vụ yêu cầu xác thực. | FR-AUT-11 | BR-AUT-06 | — | — | RSK-AUT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-01-01 | AUT | Họ tên (full_name) | Thiếu trường trong trường hợp bắt buộc | FR-AUT-01, FR-AUT-09 | — | DC-AUT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-01-02 | AUT | Họ tên (full_name) | Có giá trị hợp lệ | FR-AUT-01, FR-AUT-09 | — | DC-AUT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-01-03 | AUT | Họ tên (full_name) | Độ dài 99 ký tự | FR-AUT-01, FR-AUT-09 | — | DC-AUT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-01-04 | AUT | Họ tên (full_name) | Độ dài 100 ký tự | FR-AUT-01, FR-AUT-09 | — | DC-AUT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-01-05 | AUT | Họ tên (full_name) | Độ dài 101 ký tự | FR-AUT-01, FR-AUT-09 | — | DC-AUT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-02-01 | AUT | Email (email) | Thiếu trường trong trường hợp bắt buộc | FR-AUT-01, FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-02-02 | AUT | Email (email) | Có giá trị hợp lệ | FR-AUT-01, FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-02-03 | AUT | Email (email) | Độ dài 254 ký tự | FR-AUT-01, FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-02-04 | AUT | Email (email) | Độ dài 255 ký tự | FR-AUT-01, FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-02-05 | AUT | Email (email) | Độ dài 256 ký tự | FR-AUT-01, FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-02-06 | AUT | Email (email) | Email đúng định dạng | FR-AUT-01, FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-02-07 | AUT | Email (email) | Email sai định dạng | FR-AUT-01, FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-03-01 | AUT | Email đăng ký | Tham chiếu tồn tại hợp lệ | FR-AUT-01 | — | DC-AUT-03 | — | RSK-AUT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-03-02 | AUT | Email đăng ký | Tham chiếu không tồn tại | FR-AUT-01 | — | DC-AUT-03 | — | RSK-AUT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-03-03 | AUT | Email đăng ký | Giá trị trùng | FR-AUT-01 | — | DC-AUT-03 | — | RSK-AUT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-03-04 | AUT | Email đăng ký | Giá trị không trùng | FR-AUT-01 | — | DC-AUT-03 | — | RSK-AUT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-03-05 | AUT | Email đăng ký | Email đúng định dạng | FR-AUT-01 | — | DC-AUT-03 | — | RSK-AUT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-03-06 | AUT | Email đăng ký | Email sai định dạng | FR-AUT-01 | — | DC-AUT-03 | — | RSK-AUT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-04-01 | AUT | Chuẩn hóa email | Email có khoảng trắng đầu cuối | FR-AUT-01, FR-AUT-05 | — | DC-AUT-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-04-02 | AUT | Chuẩn hóa email | Email có chữ hoa | FR-AUT-01, FR-AUT-05 | — | DC-AUT-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-05-01 | AUT | Mật khẩu đăng ký (password) | Thiếu trường trong trường hợp bắt buộc | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-05-02 | AUT | Mật khẩu đăng ký (password) | Có giá trị hợp lệ | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-05-03 | AUT | Mật khẩu đăng ký (password) | 7 ký tự | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-05-04 | AUT | Mật khẩu đăng ký (password) | 8 ký tự | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-05-05 | AUT | Mật khẩu đăng ký (password) | 9 ký tự | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-06-01 | AUT | Xác nhận mật khẩu (password_confirmation) | Xác nhận khớp | FR-AUT-01, FR-AUT-12 | — | DC-AUT-06 | — | RSK-AUT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-06-02 | AUT | Xác nhận mật khẩu (password_confirmation) | Xác nhận không khớp | FR-AUT-01, FR-AUT-12 | — | DC-AUT-06 | — | RSK-AUT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-07-01 | AUT | Mật khẩu đăng nhập | Thiếu trường trong trường hợp bắt buộc | FR-AUT-05 | — | DC-AUT-07 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-07-02 | AUT | Mật khẩu đăng nhập | Có giá trị hợp lệ | FR-AUT-05 | — | DC-AUT-07 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-08-01 | AUT | Mật khẩu hiện tại (current_password) | Thiếu trường trong trường hợp bắt buộc | FR-AUT-12 | — | DC-AUT-08 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-08-02 | AUT | Mật khẩu hiện tại (current_password) | Có giá trị hợp lệ | FR-AUT-12 | — | DC-AUT-08 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-09-01 | AUT | Mật khẩu mới (password) | Thiếu trường trong trường hợp bắt buộc | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-09-02 | AUT | Mật khẩu mới (password) | Có giá trị hợp lệ | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-09-03 | AUT | Mật khẩu mới (password) | 7 ký tự | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-09-04 | AUT | Mật khẩu mới (password) | 8 ký tự | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-09-05 | AUT | Mật khẩu mới (password) | 9 ký tự | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-09-06 | AUT | Mật khẩu mới (password) | Mật khẩu mới trùng hiện tại | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-09-07 | AUT | Mật khẩu mới (password) | Mật khẩu mới khác hiện tại | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-10-01 | AUT | Email khi cập nhật hồ sơ | Không gửi trường bị cấm | FR-AUT-09 | — | DC-AUT-10 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-10-02 | AUT | Email khi cập nhật hồ sơ | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-AUT-09 | — | DC-AUT-10 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-11-01 | AUT | Token Google (id_token) | Thiếu trường trong trường hợp bắt buộc | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-03, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-11-02 | AUT | Token Google (id_token) | Có giá trị hợp lệ | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-03, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-11-03 | AUT | Token Google (id_token) | Độ dài 8191 ký tự | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-03, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-11-04 | AUT | Token Google (id_token) | Độ dài 8192 ký tự | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-03, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-AUT-11-05 | AUT | Token Google (id_token) | Độ dài 8193 ký tự | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-03, RSK-SEC-02 | P2 | Đơn vị; Tích hợp | Chức năng |

### ACC

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-FR-ACC-01-01 | ACC | Khởi tạo nguồn tiền mặt — Tạo nguồn tiền mặt mặc định | Mỗi người dùng có đúng một nguồn tiền mặt mặc định. | FR-ACC-01 | BR-ACC-01, BR-ACC-02 | DC-ACC-02 | — | RSK-ACC-04 | P2 | Hệ thống | Chức năng |
| COND-FR-ACC-02-01 | ACC | Tạo nguồn tiền ngân hàng — Tạo nguồn tiền ngân hàng thường hoặc tiết kiệm | Tạo được nguồn ngân hàng thường hoặc tiết kiệm | FR-ACC-02 | BR-ACC-02, BR-ACC-03, BR-ACC-04 | DC-ACC-01, DC-ACC-02, DC-ACC-03, DC-ACC-04, DC-ACC-05, DC-ACC-06, DC-ACC-07 | — | RSK-ACC-04 | P2 | Hệ thống | Chức năng |
| COND-FR-ACC-02-02 | ACC | Tạo nguồn tiền ngân hàng — Tạo nguồn tiền ngân hàng thường hoặc tiết kiệm | từ chối trùng ngân hàng và số tài khoản cùng người dùng. | FR-ACC-02 | BR-ACC-02, BR-ACC-03, BR-ACC-04 | DC-ACC-01, DC-ACC-02, DC-ACC-03, DC-ACC-04, DC-ACC-05, DC-ACC-06, DC-ACC-07 | — | RSK-ACC-04 | P2 | Hệ thống | Chức năng |
| COND-FR-ACC-03-01 | ACC | Xem danh sách nguồn tiền — Tra cứu các nguồn tiền | Danh sách chỉ chứa nguồn của người dùng. | FR-ACC-03 | BR-ACC-05 | — | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-ACC-04-01 | ACC | Xem chi tiết nguồn tiền — Tra cứu thông tin và số dư nguồn tiền | Chi tiết và số dư khớp nguồn được chọn. | FR-ACC-04 | BR-ACC-05, BR-ACC-12 | — | — | RSK-ACC-01, RSK-SEC-01, RSK-USA-02 | P1 | Hệ thống | Chức năng |
| COND-FR-ACC-05-01 | ACC | Tính tổng tài sản — Tổng hợp số dư các nguồn tiền | Tổng tài sản bằng tổng số dư các nguồn thuộc phạm vi tính. | FR-ACC-05 | BR-ACC-06, BR-TXN-11, BR-SAV-09 | — | — | RSK-ACC-02, RSK-REL-03 | P1 | Hệ thống | Chức năng |
| COND-FR-ACC-06-01 | ACC | Cập nhật nguồn tiền — Thay đổi thông tin nguồn tiền | Thông tin hợp lệ được cập nhật | FR-ACC-06 | BR-ACC-03, BR-ACC-04, BR-ACC-07, BR-ACC-08 | DC-ACC-01, DC-ACC-03, DC-ACC-04, DC-ACC-05, DC-ACC-06, DC-ACC-07, DC-ACC-08 | — | RSK-ACC-01 | P1 | Hệ thống | Chức năng |
| COND-FR-ACC-06-02 | ACC | Cập nhật nguồn tiền — Thay đổi thông tin nguồn tiền | loại nguồn không đổi. | FR-ACC-06 | BR-ACC-03, BR-ACC-04, BR-ACC-07, BR-ACC-08 | DC-ACC-01, DC-ACC-03, DC-ACC-04, DC-ACC-05, DC-ACC-06, DC-ACC-07, DC-ACC-08 | — | RSK-ACC-01 | P1 | Hệ thống | Chức năng |
| COND-FR-ACC-07-01 | ACC | Ngừng sử dụng nguồn tiền — Ngừng sử dụng và giữ lịch sử | Nguồn ngừng hoạt động không dùng cho giao dịch mới | FR-ACC-07 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | — | RSK-ACC-03 | P2 | Hệ thống | Chức năng |
| COND-FR-ACC-07-02 | ACC | Ngừng sử dụng nguồn tiền — Ngừng sử dụng và giữ lịch sử | lịch sử giữ nguyên. | FR-ACC-07 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | — | RSK-ACC-03 | P2 | Hệ thống | Chức năng |
| COND-FR-ACC-08-01 | ACC | Khôi phục nguồn tiền — Kích hoạt lại nguồn tiền | Nguồn được kích hoạt lại và dùng được. | FR-ACC-08 | BR-ACC-10 | DC-ACC-09 | — | RSK-ACC-03 | P2 | Hệ thống | Chức năng |
| COND-BR-ACC-01-01 | ACC | Nguồn tiền mặt mặc định | Mỗi người dùng có duy nhất một nguồn tiền mặt được tự động khởi tạo. | FR-ACC-01 | BR-ACC-01 | — | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-02-01 | ACC | Phân loại nguồn tiền | Nguồn tiền gồm tiền mặt, tài khoản ngân hàng thông thường và tài khoản tiết kiệm. | FR-ACC-01, FR-ACC-02 | BR-ACC-02 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-03-01 | ACC | Thông tin nguồn tiền ngân hàng | Nguồn tiền ngân hàng phải có thông tin ngân hàng và số tài khoản. | FR-ACC-02, FR-ACC-06 | BR-ACC-03 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-04-01 | ACC | Tính duy nhất của nguồn tiền ngân hàng | Một người dùng không được tạo nhiều nguồn tiền có cùng ngân hàng và số tài khoản. | FR-ACC-02, FR-ACC-06 | BR-ACC-04 | — | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-05-01 | ACC | Xác định số dư | Số dư bằng số dư ban đầu cộng các biến động tăng giảm do giao dịch có hiệu lực. | FR-ACC-03, FR-ACC-04, FR-TXN-04 | BR-ACC-05 | — | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-06-01 | ACC | Xác định tổng tài sản | Tổng tài sản bằng tổng số dư các nguồn tiền thuộc người dùng. | FR-ACC-05 | BR-ACC-06 | — | — | RSK-ACC-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-07-01 | ACC | Điều chỉnh số dư ban đầu | Không thay đổi số dư ban đầu của nguồn tiền đã phát sinh giao dịch. | FR-ACC-06 | BR-ACC-07 | — | — | RSK-ACC-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-08-01 | ACC | Thay đổi loại nguồn tiền | Không thay đổi loại nguồn tiền sau khi tạo. | FR-ACC-06 | BR-ACC-08 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-09-01 | ACC | Ngừng sử dụng nguồn tiền mặt | Nguồn tiền mặt mặc định không được ngừng sử dụng. | FR-ACC-07 | BR-ACC-09 | — | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-10-01 | ACC | Sử dụng nguồn tiền | Chỉ nguồn tiền đang hoạt động được dùng để tạo giao dịch, lịch định kỳ hoặc đóng góp tiết kiệm. | FR-ACC-07, FR-ACC-08, FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-REC-01, FR-SAV-02 | BR-ACC-10 | — | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-11-01 | ACC | Bảo toàn lịch sử nguồn tiền | Ngừng sử dụng nguồn tiền không làm mất lịch sử giao dịch. | FR-ACC-07 | BR-ACC-11 | — | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-ACC-12-01 | ACC | Số dư khả dụng | Số dư khả dụng bằng số dư hiện tại trừ tiền dành riêng cho mục tiêu tiết kiệm. | FR-ACC-04, FR-SAV-02, FR-SAV-03 | BR-ACC-12 | — | — | RSK-ACC-01, RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-01-01 | ACC | Tên nguồn tiền (account_name) | Thiếu trường trong trường hợp bắt buộc | FR-ACC-02, FR-ACC-06 | — | DC-ACC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-01-02 | ACC | Tên nguồn tiền (account_name) | Có giá trị hợp lệ | FR-ACC-02, FR-ACC-06 | — | DC-ACC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-01-03 | ACC | Tên nguồn tiền (account_name) | Độ dài 99 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-01-04 | ACC | Tên nguồn tiền (account_name) | Độ dài 100 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-01-05 | ACC | Tên nguồn tiền (account_name) | Độ dài 101 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-02-01 | ACC | Loại nguồn tiền (account_type) | Giá trị CASH | FR-ACC-01, FR-ACC-02 | — | DC-ACC-02 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-02-02 | ACC | Loại nguồn tiền (account_type) | Giá trị REGULAR | FR-ACC-01, FR-ACC-02 | — | DC-ACC-02 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-02-03 | ACC | Loại nguồn tiền (account_type) | Giá trị SAVINGS | FR-ACC-01, FR-ACC-02 | — | DC-ACC-02 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-02-04 | ACC | Loại nguồn tiền (account_type) | Giá trị ngoài tập cho phép | FR-ACC-01, FR-ACC-02 | — | DC-ACC-02 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-03-01 | ACC | Tên ngân hàng (bank_name) | Thiếu trường trong trường hợp bắt buộc | FR-ACC-02, FR-ACC-06 | — | DC-ACC-03 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-03-02 | ACC | Tên ngân hàng (bank_name) | Có giá trị hợp lệ | FR-ACC-02, FR-ACC-06 | — | DC-ACC-03 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-03-03 | ACC | Tên ngân hàng (bank_name) | Độ dài 99 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-03 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-03-04 | ACC | Tên ngân hàng (bank_name) | Độ dài 100 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-03 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-03-05 | ACC | Tên ngân hàng (bank_name) | Độ dài 101 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-03 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-04-01 | ACC | Số tài khoản (bank_account_number) | Thiếu trường trong trường hợp bắt buộc | FR-ACC-02, FR-ACC-06 | — | DC-ACC-04 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-04-02 | ACC | Số tài khoản (bank_account_number) | Có giá trị hợp lệ | FR-ACC-02, FR-ACC-06 | — | DC-ACC-04 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-04-03 | ACC | Số tài khoản (bank_account_number) | Độ dài 49 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-04 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-04-04 | ACC | Số tài khoản (bank_account_number) | Độ dài 50 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-04 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-04-05 | ACC | Số tài khoản (bank_account_number) | Độ dài 51 ký tự | FR-ACC-02, FR-ACC-06 | — | DC-ACC-04 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-05-01 | ACC | Ngân hàng và số tài khoản | Giá trị trùng | FR-ACC-02, FR-ACC-06 | — | DC-ACC-05 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-05-02 | ACC | Ngân hàng và số tài khoản | Giá trị không trùng | FR-ACC-02, FR-ACC-06 | — | DC-ACC-05 | — | RSK-ACC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-01 | ACC | Số dư ban đầu (initial_balance) | Thiếu trường trong trường hợp bắt buộc | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-02 | ACC | Số dư ban đầu (initial_balance) | Có giá trị hợp lệ | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-03 | ACC | Số dư ban đầu (initial_balance) | Bỏ trống trường | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-04 | ACC | Số dư ban đầu (initial_balance) | Cung cấp giá trị hợp lệ | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-05 | ACC | Số dư ban đầu (initial_balance) | Giá trị âm | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-06 | ACC | Số dư ban đầu (initial_balance) | Bằng 0 | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-07 | ACC | Số dư ban đầu (initial_balance) | 0.01 | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-08 | ACC | Số dư ban đầu (initial_balance) | 9999999999999.98 | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-09 | ACC | Số dư ban đầu (initial_balance) | 9999999999999.99 | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-10 | ACC | Số dư ban đầu (initial_balance) | 10000000000000.00 | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-11 | ACC | Số dư ban đầu (initial_balance) | Một chữ số thập phân | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-12 | ACC | Số dư ban đầu (initial_balance) | Hai chữ số thập phân | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-06-13 | ACC | Số dư ban đầu (initial_balance) | Ba chữ số thập phân | FR-ACC-02, FR-ACC-06 | — | DC-ACC-06 | — | RSK-ACC-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-07-01 | ACC | Số dư hiện tại (current_balance) | Không gửi trường bị cấm | FR-ACC-02, FR-ACC-06 | — | DC-ACC-07 | — | RSK-ACC-01, RSK-ACC-02, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-07-02 | ACC | Số dư hiện tại (current_balance) | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-ACC-02, FR-ACC-06 | — | DC-ACC-07 | — | RSK-ACC-01, RSK-ACC-02, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-08-01 | ACC | Loại nguồn tiền khi cập nhật | Không gửi trường bị cấm | FR-ACC-06 | — | DC-ACC-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-08-02 | ACC | Loại nguồn tiền khi cập nhật | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-ACC-06 | — | DC-ACC-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-09-01 | ACC | Trạng thái (status) | Giá trị ACTIVE | FR-ACC-07, FR-ACC-08 | — | DC-ACC-09 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-09-02 | ACC | Trạng thái (status) | Giá trị INACTIVE | FR-ACC-07, FR-ACC-08 | — | DC-ACC-09 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-ACC-09-03 | ACC | Trạng thái (status) | Giá trị ngoài tập cho phép | FR-ACC-07, FR-ACC-08 | — | DC-ACC-09 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |

### CAT

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-FR-CAT-01-01 | CAT | Khởi tạo danh mục mặc định — Cung cấp danh mục thu chi mặc định | Danh mục mặc định được tạo cho người dùng. | FR-CAT-01 | BR-CAT-01 | — | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-CAT-02-01 | CAT | Tạo danh mục cha — Thêm danh mục cấp cha | Danh mục cha hợp lệ được tạo đúng loại. | FR-CAT-02 | BR-CAT-02, BR-CAT-05 | DC-CAT-01, DC-CAT-02, DC-CAT-03, DC-CAT-04, DC-CAT-07 | — | RSK-CAT-01 | P2 | Hệ thống | Chức năng |
| COND-FR-CAT-03-01 | CAT | Tạo danh mục con — Thêm danh mục thuộc danh mục cha | Danh mục con thuộc cha cùng người dùng và cùng loại. | FR-CAT-03 | BR-CAT-02, BR-CAT-03, BR-CAT-04, BR-CAT-05 | DC-CAT-01, DC-CAT-02, DC-CAT-03, DC-CAT-04, DC-CAT-05, DC-CAT-06, DC-CAT-07 | — | RSK-CAT-01, RSK-CAT-02 | P2 | Hệ thống | Chức năng |
| COND-FR-CAT-04-01 | CAT | Cập nhật danh mục — Điều chỉnh tên, biểu tượng và tính chất | Tên, biểu tượng và tính chất hợp lệ được cập nhật | FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-05, BR-CAT-08 | DC-CAT-01, DC-CAT-03, DC-CAT-04, DC-CAT-05, DC-CAT-06, DC-CAT-07, DC-CAT-08 | — | RSK-CAT-01, RSK-CAT-02 | P2 | Hệ thống | Chức năng |
| COND-FR-CAT-04-02 | CAT | Cập nhật danh mục — Điều chỉnh tên, biểu tượng và tính chất | loại không đổi. | FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-05, BR-CAT-08 | DC-CAT-01, DC-CAT-03, DC-CAT-04, DC-CAT-05, DC-CAT-06, DC-CAT-07, DC-CAT-08 | — | RSK-CAT-01, RSK-CAT-02 | P2 | Hệ thống | Chức năng |
| COND-FR-CAT-05-01 | CAT | Ngừng sử dụng danh mục — Ngừng dùng và giữ lịch sử | Danh mục ngừng sử dụng không chọn cho giao dịch mới | FR-CAT-05 | BR-CAT-06, BR-CAT-07 | DC-CAT-09 | — | RSK-CAT-03 | P2 | Hệ thống | Chức năng |
| COND-FR-CAT-05-02 | CAT | Ngừng sử dụng danh mục — Ngừng dùng và giữ lịch sử | lịch sử giữ nguyên. | FR-CAT-05 | BR-CAT-06, BR-CAT-07 | DC-CAT-09 | — | RSK-CAT-03 | P2 | Hệ thống | Chức năng |
| COND-FR-CAT-06-01 | CAT | Xem danh sách danh mục — Tra cứu cấu trúc danh mục | Danh sách thể hiện đúng cấu trúc cha con và loại. | FR-CAT-06 | — | — | — | RSK-CAT-02 | P3 | Hệ thống | Chức năng |
| COND-FR-CAT-07-01 | CAT | Xem chi tiết danh mục — Tra cứu thông tin danh mục | Chi tiết khớp danh mục được chọn. | FR-CAT-07 | — | — | — | — | P3 | Hệ thống | Chức năng |
| COND-BR-CAT-01-01 | CAT | Danh mục mặc định | Người dùng được cung cấp bộ danh mục thu nhập và chi tiêu mặc định khi khởi tạo tài khoản. | FR-CAT-01 | BR-CAT-01 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-02-01 | CAT | Phân loại danh mục | Mỗi danh mục thuộc loại thu nhập hoặc chi tiêu. | FR-CAT-02, FR-CAT-03 | BR-CAT-02 | — | — | RSK-CAT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-03-01 | CAT | Quan hệ cha – con | Danh mục cha và con phải cùng người dùng và cùng loại thu nhập hoặc chi tiêu. | FR-CAT-03, FR-CAT-04 | BR-CAT-03 | — | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-04-01 | CAT | Tính hợp lệ của cấu trúc phân cấp | Cha hợp lệ | FR-CAT-03, FR-CAT-04 | BR-CAT-04 | — | — | RSK-CAT-02 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-04-02 | CAT | Tính hợp lệ của cấu trúc phân cấp | tự tham chiếu | FR-CAT-03, FR-CAT-04 | BR-CAT-04 | — | — | RSK-CAT-02 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-04-03 | CAT | Tính hợp lệ của cấu trúc phân cấp | chu trình trực tiếp | FR-CAT-03, FR-CAT-04 | BR-CAT-04 | — | — | RSK-CAT-02 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-04-04 | CAT | Tính hợp lệ của cấu trúc phân cấp | chu trình gián tiếp | FR-CAT-03, FR-CAT-04 | BR-CAT-04 | — | — | RSK-CAT-02 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-05-01 | CAT | Phân loại theo tính chất chi tiêu | Chỉ danh mục chi tiêu mới được gán tính chất chi tiêu. Danh mục thu nhập không được gán tính chất này. | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-05 | — | — | RSK-CAT-01, RSK-SAV-07 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-06-01 | CAT | Điều kiện sử dụng danh mục | Chỉ danh mục khả dụng và phù hợp loại giao dịch được dùng để ghi nhận giao dịch mới. | FR-CAT-05, FR-TXN-01, FR-TXN-02 | BR-CAT-06 | — | — | RSK-CAT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-07-01 | CAT | Bảo toàn lịch sử danh mục | Ngừng sử dụng danh mục không làm mất thông tin phân loại giao dịch đã ghi nhận. | FR-CAT-05 | BR-CAT-07 | — | — | RSK-CAT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-CAT-08-01 | CAT | Thay đổi loại danh mục | Không thay đổi loại danh mục sau khi tạo. | FR-CAT-04 | BR-CAT-08 | — | — | RSK-CAT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-01-01 | CAT | Tên danh mục (category_name) | Thiếu trường trong trường hợp bắt buộc | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-01-02 | CAT | Tên danh mục (category_name) | Có giá trị hợp lệ | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-01-03 | CAT | Tên danh mục (category_name) | Độ dài 99 ký tự | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-01-04 | CAT | Tên danh mục (category_name) | Độ dài 100 ký tự | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-01-05 | CAT | Tên danh mục (category_name) | Độ dài 101 ký tự | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-02-01 | CAT | Loại danh mục (category_type) | Giá trị INCOME | FR-CAT-02, FR-CAT-03 | — | DC-CAT-02 | — | RSK-CAT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-02-02 | CAT | Loại danh mục (category_type) | Giá trị EXPENSE | FR-CAT-02, FR-CAT-03 | — | DC-CAT-02 | — | RSK-CAT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-02-03 | CAT | Loại danh mục (category_type) | Giá trị ngoài tập cho phép | FR-CAT-02, FR-CAT-03 | — | DC-CAT-02 | — | RSK-CAT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-03-01 | CAT | Biểu tượng (icon) | Bỏ trống trường | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-03-02 | CAT | Biểu tượng (icon) | Cung cấp giá trị hợp lệ | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-03-03 | CAT | Biểu tượng (icon) | Độ dài 99 ký tự | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-03-04 | CAT | Biểu tượng (icon) | Độ dài 100 ký tự | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-03-05 | CAT | Biểu tượng (icon) | Độ dài 101 ký tự | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-04-01 | CAT | Tính chất chi tiêu (need_type) | Giá trị REQUIRED | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-04 | — | RSK-CAT-01, RSK-SAV-07 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-04-02 | CAT | Tính chất chi tiêu (need_type) | Giá trị ESSENTIAL | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-04 | — | RSK-CAT-01, RSK-SAV-07 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-04-03 | CAT | Tính chất chi tiêu (need_type) | Giá trị WANT | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-04 | — | RSK-CAT-01, RSK-SAV-07 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-04-04 | CAT | Tính chất chi tiêu (need_type) | Giá trị NULL | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-04 | — | RSK-CAT-01, RSK-SAV-07 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-04-05 | CAT | Tính chất chi tiêu (need_type) | Giá trị ngoài tập cho phép | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-04 | — | RSK-CAT-01, RSK-SAV-07 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-05-01 | CAT | Mã danh mục cha (parent_category_id) | Bỏ trống trường | FR-CAT-03, FR-CAT-04 | — | DC-CAT-05 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-05-02 | CAT | Mã danh mục cha (parent_category_id) | Cung cấp giá trị hợp lệ | FR-CAT-03, FR-CAT-04 | — | DC-CAT-05 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-05-03 | CAT | Mã danh mục cha (parent_category_id) | 0 | FR-CAT-03, FR-CAT-04 | — | DC-CAT-05 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-05-04 | CAT | Mã danh mục cha (parent_category_id) | 1 | FR-CAT-03, FR-CAT-04 | — | DC-CAT-05 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-05-05 | CAT | Mã danh mục cha (parent_category_id) | 2 | FR-CAT-03, FR-CAT-04 | — | DC-CAT-05 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-06-01 | CAT | Danh mục cha | Tham chiếu tồn tại hợp lệ | FR-CAT-03, FR-CAT-04 | — | DC-CAT-06 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-06-02 | CAT | Danh mục cha | Tham chiếu không tồn tại | FR-CAT-03, FR-CAT-04 | — | DC-CAT-06 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-06-03 | CAT | Danh mục cha | Tham chiếu của người khác | FR-CAT-03, FR-CAT-04 | — | DC-CAT-06 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-06-04 | CAT | Danh mục cha | Tham chiếu sai loại | FR-CAT-03, FR-CAT-04 | — | DC-CAT-06 | — | RSK-CAT-02, RSK-RPT-02 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-07-01 | CAT | Loại danh mục và tính chất chi tiêu | Không gửi trường bị cấm | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-07 | — | RSK-CAT-01, RSK-SAV-07 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-07-02 | CAT | Loại danh mục và tính chất chi tiêu | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | DC-CAT-07 | — | RSK-CAT-01, RSK-SAV-07 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-08-01 | CAT | Loại danh mục khi cập nhật | Không gửi trường bị cấm | FR-CAT-04 | — | DC-CAT-08 | — | RSK-CAT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-08-02 | CAT | Loại danh mục khi cập nhật | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-CAT-04 | — | DC-CAT-08 | — | RSK-CAT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-09-01 | CAT | Trạng thái danh mục (status) | Giá trị ACTIVE | FR-CAT-05 | — | DC-CAT-09 | — | RSK-CAT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-09-02 | CAT | Trạng thái danh mục (status) | Giá trị INACTIVE | FR-CAT-05 | — | DC-CAT-09 | — | RSK-CAT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-CAT-09-03 | CAT | Trạng thái danh mục (status) | Giá trị ngoài tập cho phép | FR-CAT-05 | — | DC-CAT-09 | — | RSK-CAT-03 | P2 | Đơn vị; Tích hợp | Chức năng |

### TXN

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-FR-TXN-01-01 | TXN | Tạo giao dịch thu nhập — Ghi nhận khoản tiền thu | Thu nhập hợp lệ được lưu | FR-TXN-01 | BR-ACC-10, BR-CAT-06, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-04, BR-TXN-06 | DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-05, DC-TXN-06 | — | RSK-ACC-03, RSK-CAT-01, RSK-TXN-01, RSK-SEC-03, RSK-PER-02, RSK-REL-02, RSK-USA-01 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-01-02 | TXN | Tạo giao dịch thu nhập — Ghi nhận khoản tiền thu | số dư tăng đúng số tiền khi có hiệu lực. | FR-TXN-01 | BR-ACC-10, BR-CAT-06, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-04, BR-TXN-06 | DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-05, DC-TXN-06 | — | RSK-ACC-03, RSK-CAT-01, RSK-TXN-01, RSK-SEC-03, RSK-PER-02, RSK-REL-02, RSK-USA-01 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-02-01 | TXN | Tạo giao dịch chi tiêu — Ghi nhận khoản tiền chi | Chi tiêu hợp lệ được lưu | FR-TXN-02 | BR-ACC-10, BR-CAT-06, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-05, BR-TXN-07 | DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-05, DC-TXN-06 | — | RSK-ACC-03, RSK-CAT-01, RSK-TXN-01, RSK-PER-02, RSK-REL-02 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-02-02 | TXN | Tạo giao dịch chi tiêu — Ghi nhận khoản tiền chi | số dư giảm đúng số tiền khi có hiệu lực. | FR-TXN-02 | BR-ACC-10, BR-CAT-06, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-05, BR-TXN-07 | DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-05, DC-TXN-06 | — | RSK-ACC-03, RSK-CAT-01, RSK-TXN-01, RSK-PER-02, RSK-REL-02 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-03-01 | TXN | Tạo giao dịch chuyển tiền — Ghi nhận chuyển tiền giữa các nguồn | Nguồn đi giảm, nguồn đến tăng cùng số tiền khi có hiệu lực | FR-TXN-03 | BR-ACC-10, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-07, DC-TXN-08 | — | RSK-ACC-03, RSK-TXN-02, RSK-TXN-03, RSK-PER-02, RSK-REL-01, RSK-REL-02 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-03-02 | TXN | Tạo giao dịch chuyển tiền — Ghi nhận chuyển tiền giữa các nguồn | tổng tài sản không đổi. Chuyển vượt số dư bị từ chối, không tạo giao dịch có hiệu lực và không đổi số dư. | FR-TXN-03 | BR-ACC-10, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-07, DC-TXN-08 | — | RSK-ACC-03, RSK-TXN-02, RSK-TXN-03, RSK-PER-02, RSK-REL-01, RSK-REL-02 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-04-01 | TXN | Cập nhật số dư theo giao dịch — Phản ánh tác động giao dịch đến số dư | Số dư phản ánh đúng giao dịch có hiệu lực khi tạo, sửa, hủy hoặc đến hạn. | FR-TXN-04 | BR-ACC-05, BR-TXN-06, BR-TXN-07, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-13, BR-TXN-15, BR-TXN-16 | — | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-02, RSK-TXN-04, RSK-TXN-05, RSK-PER-01, RSK-REL-01 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-05-01 | TXN | Bổ sung thông tin giao dịch — Thêm ghi chú và địa điểm giao dịch | Ghi chú và địa điểm hợp lệ được lưu và đọc lại. | FR-TXN-05 | — | DC-TXN-09, DC-TXN-10 | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-TXN-06-01 | TXN | Thêm hình ảnh giao dịch — Chụp hoặc chọn ảnh để hệ thống phân tích | Chụp hoặc chọn ảnh chuyển khoản hợp lệ để phân tích | FR-TXN-06 | BR-TXN-18 | DC-TXN-11, DC-TXN-12, DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-06-02 | TXN | Thêm hình ảnh giao dịch — Chụp hoặc chọn ảnh để hệ thống phân tích | ảnh lỗi được xử lý không crash. | FR-TXN-06 | BR-TXN-18 | DC-TXN-11, DC-TXN-12, DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-07-01 | TXN | Trích xuất thông tin giao dịch bằng AI — Nhận diện tiền, ngày, loại và nội dung từ ảnh | Trích xuất số tiền, ngày, loại và nội dung từ ảnh chuyển khoản | FR-TXN-07 | BR-TXN-18 | DC-TXN-11, DC-TXN-12, DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-07-02 | TXN | Trích xuất thông tin giao dịch bằng AI — Nhận diện tiền, ngày, loại và nội dung từ ảnh | trường thiếu không được coi là chắc chắn | FR-TXN-07 | BR-TXN-18 | DC-TXN-11, DC-TXN-12, DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-07-03 | TXN | Trích xuất thông tin giao dịch bằng AI — Nhận diện tiền, ngày, loại và nội dung từ ảnh | đạt NFR-AIQ-01. | FR-TXN-07 | BR-TXN-18 | DC-TXN-11, DC-TXN-12, DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-08-01 | TXN | Tự động phân loại giao dịch bằng AI — Đề xuất danh mục từ dữ liệu được phân tích | Đề xuất danh mục khả dụng phù hợp loại giao dịch | FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | — | RSK-TXN-08, RSK-PER-03, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-08-02 | TXN | Tự động phân loại giao dịch bằng AI — Đề xuất danh mục từ dữ liệu được phân tích | đạt NFR-AIQ-02. | FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | — | RSK-TXN-08, RSK-PER-03, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-09-01 | TXN | Xác nhận kết quả phân tích — Kiểm tra, chỉnh sửa và xác nhận trước khi lưu | Người dùng kiểm tra, sửa và xác nhận trước khi lưu | FR-TXN-09 | BR-TXN-18, BR-TXN-19 | — | — | RSK-TXN-07, RSK-TXN-08, RSK-TXN-09, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-09-02 | TXN | Xác nhận kết quả phân tích — Kiểm tra, chỉnh sửa và xác nhận trước khi lưu | chưa xác nhận không đổi dữ liệu tài chính. | FR-TXN-09 | BR-TXN-18, BR-TXN-19 | — | — | RSK-TXN-07, RSK-TXN-08, RSK-TXN-09, RSK-AIQ-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-10-01 | TXN | Cập nhật giao dịch — Sửa thông tin giao dịch | Sửa dữ liệu hợp lệ và thay tác động tài chính cũ bằng mới | FR-TXN-10 | BR-TXN-02, BR-TXN-04, BR-TXN-05, BR-TXN-08, BR-TXN-09, BR-TXN-15, BR-TXN-17, BR-TXN-20, BR-TXN-23, BR-TXN-24 | DC-TXN-01, DC-TXN-03, DC-TXN-06, DC-TXN-08, DC-TXN-19 | — | RSK-TXN-03, RSK-TXN-04 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-10-02 | TXN | Cập nhật giao dịch — Sửa thông tin giao dịch | loại không đổi. | FR-TXN-10 | BR-TXN-02, BR-TXN-04, BR-TXN-05, BR-TXN-08, BR-TXN-09, BR-TXN-15, BR-TXN-17, BR-TXN-20, BR-TXN-23, BR-TXN-24 | DC-TXN-01, DC-TXN-03, DC-TXN-06, DC-TXN-08, DC-TXN-19 | — | RSK-TXN-03, RSK-TXN-04 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-11-01 | TXN | Xem danh sách giao dịch — Tra cứu lịch sử giao dịch | Danh sách hiển thị đúng giao dịch thuộc người dùng. | FR-TXN-11 | — | DC-COM-04, DC-COM-05 | — | RSK-CAT-03, RSK-TXN-06, RSK-PER-01 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-12-01 | TXN | Xem chi tiết giao dịch — Tra cứu thông tin từng giao dịch | Chi tiết khớp giao dịch được chọn. | FR-TXN-12 | — | — | — | RSK-CAT-03, RSK-SEC-01, RSK-USA-02 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-13-01 | TXN | Lọc giao dịch — Lọc theo thời gian, loại, danh mục và nguồn | Kết quả thỏa điều kiện lọc thời gian, loại, danh mục, nguồn. | FR-TXN-13 | — | DC-TXN-14, DC-TXN-15, DC-TXN-16 | — | RSK-TXN-06, RSK-SEC-03 | P2 | Hệ thống | Chức năng |
| COND-FR-TXN-14-01 | TXN | Sắp xếp giao dịch — Sắp xếp theo thời gian hoặc số tiền | Kết quả đúng thứ tự ngày hoặc số tiền đã chọn. | FR-TXN-14 | — | DC-TXN-17, DC-TXN-18 | — | RSK-TXN-06 | P3 | Hệ thống | Chức năng |
| COND-FR-TXN-15-01 | TXN | Tạo giao dịch tương lai — Ghi nhận giao dịch có ngày phát sinh tương lai | Giao dịch tương lai được lưu nhưng chưa đổi số dư. | FR-TXN-15 | BR-TXN-13, BR-TXN-14 | DC-TXN-04 | — | RSK-TXN-05 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-16-01 | TXN | Xử lý giao dịch tương lai đến hạn — Phản ánh số dư khi đến thời điểm có hiệu lực | Giao dịch đến hạn được tính vào số dư đúng một lần. | FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-03, RSK-TXN-05 | P1 | Hệ thống | Chức năng |
| COND-FR-TXN-17-01 | TXN | Xóa giao dịch — Xóa và cập nhật lại dữ liệu tài chính | Giao dịch hủy không còn tính vào số dư, ngân sách và báo cáo. | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20, BR-REC-14 | — | — | RSK-TXN-04, RSK-REC-03 | P1 | Hệ thống | Chức năng |
| COND-BR-TXN-01-01 | TXN | Phân loại giao dịch | Mỗi giao dịch thuộc loại thu nhập, chi tiêu hoặc chuyển tiền nội bộ. | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-01 | — | — | RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-02-01 | TXN | Giá trị giao dịch | Số tiền giao dịch phải lớn hơn 0. | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | BR-TXN-02 | — | — | RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-03-01 | TXN | Quyền sở hữu nguồn tiền | Tất cả nguồn tiền trong giao dịch phải thuộc người dùng thực hiện. | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | — | — | RSK-SEC-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-04-01 | TXN | Danh mục giao dịch thu nhập | Giao dịch thu nhập phải có danh mục thu nhập hợp lệ. | FR-TXN-01, FR-TXN-10 | BR-TXN-04 | — | — | RSK-CAT-01, RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-05-01 | TXN | Danh mục giao dịch chi tiêu | Giao dịch chi tiêu phải có danh mục chi tiêu hợp lệ. | FR-TXN-02, FR-TXN-10 | BR-TXN-05 | — | — | RSK-CAT-01, RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-06-01 | TXN | Ảnh hưởng của giao dịch thu nhập | Giao dịch thu nhập có hiệu lực làm tăng số dư nguồn nhận bằng giá trị giao dịch. | FR-TXN-01, FR-TXN-04 | BR-TXN-06 | — | — | RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-07-01 | TXN | Ảnh hưởng của giao dịch chi tiêu | Giao dịch chi tiêu có hiệu lực làm giảm số dư nguồn chi bằng giá trị giao dịch. | FR-TXN-02, FR-TXN-04 | BR-TXN-07 | — | — | RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-08-01 | TXN | Nguồn tiền chuyển tiền nội bộ | Nguồn đi và đến phải khác nhau, cùng thuộc người dùng và đủ điều kiện sử dụng. | FR-TXN-03, FR-TXN-10 | BR-TXN-08 | — | — | RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-09-01 | TXN | Danh mục giao dịch chuyển tiền | Chuyển tiền nội bộ không sử dụng danh mục thu nhập hoặc chi tiêu. | FR-TXN-03, FR-TXN-10 | BR-TXN-09 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-10-01 | TXN | Ảnh hưởng của chuyển tiền nội bộ | Khi có hiệu lực, nguồn đi giảm và nguồn đến tăng cùng giá trị giao dịch. | FR-TXN-03, FR-TXN-04 | BR-TXN-10 | — | — | RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-11-01 | TXN | Bảo toàn tổng tài sản | Chuyển tiền nội bộ không làm thay đổi tổng tài sản. | FR-ACC-05, FR-TXN-03, FR-TXN-04 | BR-TXN-11 | — | — | RSK-ACC-02, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-12-01 | TXN | Tính toàn vẹn của chuyển tiền | Biến động tại nguồn đi và đến phải được ghi nhận đồng thời, không chỉ một phía. | FR-TXN-03, FR-TXN-04 | BR-TXN-12 | — | — | RSK-TXN-02, RSK-REL-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-13-01 | TXN | Thời điểm có hiệu lực | Ngày quá khứ | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13 | — | — | RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-13-02 | TXN | Thời điểm có hiệu lực | ngày hiện tại | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13 | — | — | RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-13-03 | TXN | Thời điểm có hiệu lực | ngày tương lai | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13 | — | — | RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-13-04 | TXN | Thời điểm có hiệu lực | giao dịch hủy | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13 | — | — | RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-14-01 | TXN | Giao dịch trong tương lai | Giao dịch tương lai không thay đổi số dư hiện tại trước khi đến hạn. | FR-TXN-15, FR-TXN-16 | BR-TXN-14 | — | — | RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-15-01 | TXN | Cập nhật giao dịch | Sửa số tiền | FR-TXN-04, FR-TXN-10 | BR-TXN-15 | — | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-15-02 | TXN | Cập nhật giao dịch | sửa nguồn | FR-TXN-04, FR-TXN-10 | BR-TXN-15 | — | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-15-03 | TXN | Cập nhật giao dịch | sửa danh mục | FR-TXN-04, FR-TXN-10 | BR-TXN-15 | — | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-15-04 | TXN | Cập nhật giao dịch | sửa ngày | FR-TXN-04, FR-TXN-10 | BR-TXN-15 | — | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-16-01 | TXN | Xóa giao dịch | Giao dịch bị xóa hoặc hủy không còn được tính vào số dư, ngân sách và thống kê có hiệu lực. | FR-TXN-04, FR-TXN-17 | BR-TXN-16 | — | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-17-01 | TXN | Giao dịch đã hủy | Giao dịch đã hủy không được chỉnh sửa hoặc hủy lại. | FR-TXN-10, FR-TXN-17 | BR-TXN-17 | — | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-18-01 | TXN | Xác nhận dữ liệu phân tích | Thông tin trích xuất và phân loại từ ảnh chỉ là đề xuất cho đến khi người dùng kiểm tra và xác nhận ghi nhận. | FR-TXN-06, FR-TXN-07, FR-TXN-08, FR-TXN-09 | BR-TXN-18 | — | — | RSK-TXN-07, RSK-TXN-09, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-19-01 | TXN | Tính hợp lệ của danh mục đề xuất | Danh mục đề xuất phải thuộc tập danh mục khả dụng của người dùng và phù hợp loại giao dịch được xác nhận. | FR-TXN-08, FR-TXN-09 | BR-TXN-19 | — | — | RSK-TXN-08, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-20-01 | TXN | Giao dịch hoàn thành mục tiêu tiết kiệm | Giao dịch phát sinh khi hoàn thành mục tiêu không được chỉnh sửa hoặc hủy riêng lẻ. | FR-TXN-10, FR-TXN-17, FR-SAV-14 | BR-TXN-20 | — | — | RSK-TXN-04, RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-23-01 | TXN | Thay đổi loại giao dịch | Không thay đổi loại giao dịch sau khi ghi nhận. | FR-TXN-10 | BR-TXN-23 | — | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-24-01 | TXN | Giới hạn số dư chuyển tiền | Chuyển dưới số dư | FR-TXN-03, FR-TXN-10, FR-TXN-16 | BR-TXN-24 | — | — | RSK-TXN-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-24-02 | TXN | Giới hạn số dư chuyển tiền | bằng số dư | FR-TXN-03, FR-TXN-10, FR-TXN-16 | BR-TXN-24 | — | — | RSK-TXN-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-24-03 | TXN | Giới hạn số dư chuyển tiền | vượt số dư | FR-TXN-03, FR-TXN-10, FR-TXN-16 | BR-TXN-24 | — | — | RSK-TXN-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-24-04 | TXN | Giới hạn số dư chuyển tiền | sửa vượt số dư | FR-TXN-03, FR-TXN-10, FR-TXN-16 | BR-TXN-24 | — | — | RSK-TXN-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-24-05 | TXN | Giới hạn số dư chuyển tiền | đến hạn đủ số dư | FR-TXN-03, FR-TXN-10, FR-TXN-16 | BR-TXN-24 | — | — | RSK-TXN-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-TXN-24-06 | TXN | Giới hạn số dư chuyển tiền | đến hạn thiếu số dư | FR-TXN-03, FR-TXN-10, FR-TXN-16 | BR-TXN-24 | — | — | RSK-TXN-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-01 | TXN | Mã nguồn tiền (account_id) | Thiếu trường trong trường hợp bắt buộc | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-02 | TXN | Mã nguồn tiền (account_id) | Có giá trị hợp lệ | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-03 | TXN | Mã nguồn tiền (account_id) | −1 | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-04 | TXN | Mã nguồn tiền (account_id) | 0 | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-05 | TXN | Mã nguồn tiền (account_id) | 1 | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-06 | TXN | Mã nguồn tiền (account_id) | Số nguyên dương khác | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-07 | TXN | Mã nguồn tiền (account_id) | Số thập phân | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-08 | TXN | Mã nguồn tiền (account_id) | Sai kiểu dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-09 | TXN | Mã nguồn tiền (account_id) | Tham chiếu tồn tại hợp lệ | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-01-10 | TXN | Mã nguồn tiền (account_id) | Tham chiếu không tồn tại | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-01 | — | RSK-ACC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-02-01 | TXN | Loại giao dịch (transaction_type) | Giá trị INCOME | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-02-02 | TXN | Loại giao dịch (transaction_type) | Giá trị EXPENSE | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-02-03 | TXN | Loại giao dịch (transaction_type) | Giá trị TRANSFER | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-02-04 | TXN | Loại giao dịch (transaction_type) | Giá trị ngoài tập cho phép | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-01 | TXN | Số tiền (amount) | Thiếu trường trong trường hợp bắt buộc | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-02 | TXN | Số tiền (amount) | Có giá trị hợp lệ | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-03 | TXN | Số tiền (amount) | Giá trị âm | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-04 | TXN | Số tiền (amount) | Bằng 0 | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-05 | TXN | Số tiền (amount) | 0.01 | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-06 | TXN | Số tiền (amount) | 9999999999999.98 | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-07 | TXN | Số tiền (amount) | 9999999999999.99 | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-08 | TXN | Số tiền (amount) | 10000000000000.00 | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-09 | TXN | Số tiền (amount) | Một chữ số thập phân | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-10 | TXN | Số tiền (amount) | Hai chữ số thập phân | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-03-11 | TXN | Số tiền (amount) | Ba chữ số thập phân | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-10 | — | DC-TXN-03 | — | RSK-ACC-01, RSK-TXN-01, RSK-TXN-03, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-04-01 | TXN | Thời điểm giao dịch (transaction_date) | Thiếu trường trong trường hợp bắt buộc | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-15 | — | DC-TXN-04 | — | RSK-ACC-01, RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-04-02 | TXN | Thời điểm giao dịch (transaction_date) | Có giá trị hợp lệ | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-15 | — | DC-TXN-04 | — | RSK-ACC-01, RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-04-03 | TXN | Thời điểm giao dịch (transaction_date) | Ngày hợp lệ | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-15 | — | DC-TXN-04 | — | RSK-ACC-01, RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-04-04 | TXN | Thời điểm giao dịch (transaction_date) | Ngày không tồn tại | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-15 | — | DC-TXN-04 | — | RSK-ACC-01, RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-04-05 | TXN | Thời điểm giao dịch (transaction_date) | Sai định dạng ngày | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-TXN-15 | — | DC-TXN-04 | — | RSK-ACC-01, RSK-TXN-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-05-01 | TXN | Mã danh mục (category_id) | Thiếu trường trong trường hợp bắt buộc | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05 | — | RSK-TXN-08 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-05-02 | TXN | Mã danh mục (category_id) | Có giá trị hợp lệ | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05 | — | RSK-TXN-08 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-05-03 | TXN | Mã danh mục (category_id) | −1 | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05 | — | RSK-TXN-08 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-05-04 | TXN | Mã danh mục (category_id) | 0 | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05 | — | RSK-TXN-08 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-05-05 | TXN | Mã danh mục (category_id) | 1 | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05 | — | RSK-TXN-08 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-05-06 | TXN | Mã danh mục (category_id) | Số nguyên dương khác | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05 | — | RSK-TXN-08 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-05-07 | TXN | Mã danh mục (category_id) | Số thập phân | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05 | — | RSK-TXN-08 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-05-08 | TXN | Mã danh mục (category_id) | Sai kiểu dữ liệu | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05 | — | RSK-TXN-08 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-06-01 | TXN | Danh mục giao dịch | Tham chiếu tồn tại hợp lệ | FR-TXN-01, FR-TXN-02, FR-TXN-10 | — | DC-TXN-06 | — | RSK-CAT-01, RSK-TXN-01, RSK-TXN-08 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-06-02 | TXN | Danh mục giao dịch | Tham chiếu không tồn tại | FR-TXN-01, FR-TXN-02, FR-TXN-10 | — | DC-TXN-06 | — | RSK-CAT-01, RSK-TXN-01, RSK-TXN-08 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-06-03 | TXN | Danh mục giao dịch | Tham chiếu của người khác | FR-TXN-01, FR-TXN-02, FR-TXN-10 | — | DC-TXN-06 | — | RSK-CAT-01, RSK-TXN-01, RSK-TXN-08 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-06-04 | TXN | Danh mục giao dịch | Tham chiếu sai loại | FR-TXN-01, FR-TXN-02, FR-TXN-10 | — | DC-TXN-06 | — | RSK-CAT-01, RSK-TXN-01, RSK-TXN-08 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-07-01 | TXN | Nguồn tiền đích (destination_account_id) | Thiếu trường trong trường hợp bắt buộc | FR-TXN-03 | — | DC-TXN-07 | — | RSK-ACC-03, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-07-02 | TXN | Nguồn tiền đích (destination_account_id) | Có giá trị hợp lệ | FR-TXN-03 | — | DC-TXN-07 | — | RSK-ACC-03, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-07-03 | TXN | Nguồn tiền đích (destination_account_id) | −1 | FR-TXN-03 | — | DC-TXN-07 | — | RSK-ACC-03, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-07-04 | TXN | Nguồn tiền đích (destination_account_id) | 0 | FR-TXN-03 | — | DC-TXN-07 | — | RSK-ACC-03, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-07-05 | TXN | Nguồn tiền đích (destination_account_id) | 1 | FR-TXN-03 | — | DC-TXN-07 | — | RSK-ACC-03, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-07-06 | TXN | Nguồn tiền đích (destination_account_id) | Số nguyên dương khác | FR-TXN-03 | — | DC-TXN-07 | — | RSK-ACC-03, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-07-07 | TXN | Nguồn tiền đích (destination_account_id) | Số thập phân | FR-TXN-03 | — | DC-TXN-07 | — | RSK-ACC-03, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-07-08 | TXN | Nguồn tiền đích (destination_account_id) | Sai kiểu dữ liệu | FR-TXN-03 | — | DC-TXN-07 | — | RSK-ACC-03, RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-08-01 | TXN | Nguồn đi và nguồn đến | Hai mã giống nhau | FR-TXN-03, FR-TXN-10 | — | DC-TXN-08 | — | RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-08-02 | TXN | Nguồn đi và nguồn đến | Hai mã khác nhau | FR-TXN-03, FR-TXN-10 | — | DC-TXN-08 | — | RSK-TXN-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-09-01 | TXN | Ghi chú (note) | Bỏ trống trường | FR-TXN-05 | — | DC-TXN-09 | — | RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-09-02 | TXN | Ghi chú (note) | Cung cấp giá trị hợp lệ | FR-TXN-05 | — | DC-TXN-09 | — | RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-10-01 | TXN | Địa điểm (location) | Bỏ trống trường | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-10-02 | TXN | Địa điểm (location) | Cung cấp giá trị hợp lệ | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-10-03 | TXN | Địa điểm (location) | Độ dài 254 ký tự | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-10-04 | TXN | Địa điểm (location) | Độ dài 255 ký tự | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-10-05 | TXN | Địa điểm (location) | Độ dài 256 ký tự | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-11-01 | TXN | Ảnh phân tích | JPEG giải mã được | FR-TXN-06, FR-TXN-07 | — | DC-TXN-11 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-11-02 | TXN | Ảnh phân tích | PNG giải mã được | FR-TXN-06, FR-TXN-07 | — | DC-TXN-11 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-11-03 | TXN | Ảnh phân tích | Định dạng khác | FR-TXN-06, FR-TXN-07 | — | DC-TXN-11 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-11-04 | TXN | Ảnh phân tích | Ảnh hỏng | FR-TXN-06, FR-TXN-07 | — | DC-TXN-11 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-12-01 | TXN | Dung lượng ảnh gửi phân tích | 999999 byte sau xử lý | FR-TXN-06, FR-TXN-07 | — | DC-TXN-12 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-12-02 | TXN | Dung lượng ảnh gửi phân tích | 1000000 byte sau xử lý | FR-TXN-06, FR-TXN-07 | — | DC-TXN-12 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-12-03 | TXN | Dung lượng ảnh gửi phân tích | 1000001 byte sau xử lý | FR-TXN-06, FR-TXN-07 | — | DC-TXN-12 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-13-01 | TXN | Kích thước ảnh gửi phân tích | Chiều rộng hoặc cao bằng 0 | FR-TXN-06, FR-TXN-07 | — | DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-13-02 | TXN | Kích thước ảnh gửi phân tích | 11999999 pixel | FR-TXN-06, FR-TXN-07 | — | DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-13-03 | TXN | Kích thước ảnh gửi phân tích | 12000000 pixel | FR-TXN-06, FR-TXN-07 | — | DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-13-04 | TXN | Kích thước ảnh gửi phân tích | 12000001 pixel | FR-TXN-06, FR-TXN-07 | — | DC-TXN-13 | — | RSK-TXN-07, RSK-PER-03, RSK-AIQ-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-14-01 | TXN | Loại giao dịch lọc (type) | Giá trị INCOME | FR-TXN-13 | — | DC-TXN-14 | — | RSK-TXN-06, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-14-02 | TXN | Loại giao dịch lọc (type) | Giá trị EXPENSE | FR-TXN-13 | — | DC-TXN-14 | — | RSK-TXN-06, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-14-03 | TXN | Loại giao dịch lọc (type) | Giá trị TRANSFER | FR-TXN-13 | — | DC-TXN-14 | — | RSK-TXN-06, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-14-04 | TXN | Loại giao dịch lọc (type) | Giá trị ngoài tập cho phép | FR-TXN-13 | — | DC-TXN-14 | — | RSK-TXN-06, RSK-SEC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-15-01 | TXN | Trạng thái lọc (status) | Giá trị COMPLETED | FR-TXN-13 | — | DC-TXN-15 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-15-02 | TXN | Trạng thái lọc (status) | Giá trị CANCELLED | FR-TXN-13 | — | DC-TXN-15 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-15-03 | TXN | Trạng thái lọc (status) | Giá trị ngoài tập cho phép | FR-TXN-13 | — | DC-TXN-15 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-16-01 | TXN | Khoảng thời gian lọc | Ngày kết thúc trước ngày bắt đầu | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-16-02 | TXN | Khoảng thời gian lọc | Bằng ngày bắt đầu | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-16-03 | TXN | Khoảng thời gian lọc | Sau ngày bắt đầu | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-17-01 | TXN | Trường sắp xếp (sort) | transaction_date, amount hoặc transaction_id | FR-TXN-14 | — | DC-TXN-17 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-17-02 | TXN | Trường sắp xếp (sort) | Giá trị hoặc thao tác vi phạm: transaction_date, amount hoặc transaction_id | FR-TXN-14 | — | DC-TXN-17 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-18-01 | TXN | Thứ tự sắp xếp (direction) | Giá trị asc | FR-TXN-14 | — | DC-TXN-18 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-18-02 | TXN | Thứ tự sắp xếp (direction) | Giá trị desc | FR-TXN-14 | — | DC-TXN-18 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-18-03 | TXN | Thứ tự sắp xếp (direction) | Giá trị ngoài tập cho phép | FR-TXN-14 | — | DC-TXN-18 | — | RSK-TXN-06 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-19-01 | TXN | Loại giao dịch khi cập nhật | Không gửi trường bị cấm | FR-TXN-10 | — | DC-TXN-19 | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-TXN-19-02 | TXN | Loại giao dịch khi cập nhật | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-TXN-10 | — | DC-TXN-19 | — | RSK-TXN-04 | P1 | Đơn vị; Tích hợp | Chức năng |

### REC

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-FR-REC-01-01 | REC | Tạo lịch giao dịch định kỳ — Thiết lập giao dịch lặp theo chu kỳ | Tạo lịch thu nhập hoặc chi tiêu theo ngày, tuần, tháng, năm | FR-REC-01 | BR-ACC-10, BR-REC-01, BR-REC-02, BR-REC-03, BR-REC-04 | DC-REC-01, DC-REC-02, DC-REC-03, DC-REC-04, DC-REC-05, DC-REC-06, DC-REC-07, DC-REC-08 | — | RSK-REC-01 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-01-02 | REC | Tạo lịch giao dịch định kỳ — Thiết lập giao dịch lặp theo chu kỳ | có hoặc không có ngày kết thúc hợp lệ. | FR-REC-01 | BR-ACC-10, BR-REC-01, BR-REC-02, BR-REC-03, BR-REC-04 | DC-REC-01, DC-REC-02, DC-REC-03, DC-REC-04, DC-REC-05, DC-REC-06, DC-REC-07, DC-REC-08 | — | RSK-REC-01 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-02-01 | REC | Tự động tạo kỳ giao dịch — Sinh kỳ giao dịch chờ xử lý theo lịch | Mỗi lịch sinh đúng một kỳ chờ mỗi ngày đến hạn | FR-REC-02 | BR-REC-05, BR-REC-06 | — | — | RSK-REC-01, RSK-REC-02 | P1 | Hệ thống | Chức năng |
| COND-FR-REC-02-02 | REC | Tự động tạo kỳ giao dịch — Sinh kỳ giao dịch chờ xử lý theo lịch | chưa đổi số dư. | FR-REC-02 | BR-REC-05, BR-REC-06 | — | — | RSK-REC-01, RSK-REC-02 | P1 | Hệ thống | Chức năng |
| COND-FR-REC-03-01 | REC | Xác nhận kỳ giao dịch — Ghi nhận giao dịch thực tế sau xác nhận | Xác nhận kỳ hợp lệ tạo đúng một giao dịch thực tế. | FR-REC-03 | BR-REC-07, BR-REC-08, BR-REC-14 | DC-REC-03, DC-REC-09, DC-REC-10, DC-REC-11 | — | RSK-REC-02, RSK-REC-03, RSK-REL-02 | P1 | Hệ thống | Chức năng |
| COND-FR-REC-04-01 | REC | Bỏ qua kỳ giao dịch — Bỏ qua kỳ mà không ảnh hưởng kỳ sau | Kỳ bỏ qua không tạo giao dịch và không ảnh hưởng kỳ sau. | FR-REC-04 | BR-REC-09 | — | — | RSK-REC-03 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-05-01 | REC | Mở lại kỳ giao dịch — Đưa kỳ bỏ qua về trạng thái chờ | Kỳ bỏ qua trở về chờ | FR-REC-05 | BR-REC-10 | — | — | RSK-REC-03 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-05-02 | REC | Mở lại kỳ giao dịch — Đưa kỳ bỏ qua về trạng thái chờ | không mở lại kỳ đã xác nhận. | FR-REC-05 | BR-REC-10 | — | — | RSK-REC-03 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-06-01 | REC | Cập nhật lịch giao dịch định kỳ — Sửa thông tin lịch định kỳ | Lịch mới áp dụng cho kỳ tương lai chưa xử lý | FR-REC-06 | BR-REC-01, BR-REC-02, BR-REC-04, BR-REC-11, BR-REC-16 | DC-REC-01, DC-REC-03, DC-REC-04, DC-REC-05, DC-REC-06, DC-REC-07, DC-REC-08, DC-REC-12 | — | RSK-REC-01, RSK-REC-04 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-06-02 | REC | Cập nhật lịch giao dịch định kỳ — Sửa thông tin lịch định kỳ | lịch sử giữ nguyên. | FR-REC-06 | BR-REC-01, BR-REC-02, BR-REC-04, BR-REC-11, BR-REC-16 | DC-REC-01, DC-REC-03, DC-REC-04, DC-REC-05, DC-REC-06, DC-REC-07, DC-REC-08, DC-REC-12 | — | RSK-REC-01, RSK-REC-04 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-07-01 | REC | Tạm dừng lịch giao dịch định kỳ — Tạm ngừng lịch lặp | Lịch tạm dừng không tạo kỳ mới. | FR-REC-07 | BR-REC-12, BR-REC-13 | — | — | RSK-REC-01 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-08-01 | REC | Tiếp tục lịch giao dịch định kỳ — Kích hoạt lại lịch đã dừng | Lịch tạm dừng được tiếp tục đúng chu kỳ. | FR-REC-08 | BR-REC-13 | — | — | RSK-REC-01 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-09-01 | REC | Xem danh sách lịch giao dịch định kỳ — Tra cứu các lịch lặp | Danh sách chỉ chứa lịch của người dùng. | FR-REC-09 | — | — | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-REC-10-01 | REC | Xem chi tiết lịch giao dịch định kỳ — Tra cứu chu kỳ và trạng thái lịch | Chi tiết đúng chu kỳ, thời hạn và trạng thái. | FR-REC-10 | — | — | — | RSK-SEC-01 | P1 | Hệ thống | Chức năng |
| COND-FR-REC-11-01 | REC | Tra cứu các kỳ giao dịch — Theo dõi kỳ và trạng thái xử lý | Danh sách kỳ khớp lịch và trạng thái xử lý. | FR-REC-11 | — | — | — | RSK-REC-03, RSK-USA-02 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-12-01 | REC | Dự báo giao dịch định kỳ — Dự kiến các khoản thu chi theo lịch | Dự báo phản ánh thu chi định kỳ dự kiến, không đổi số dư thực tế. | FR-REC-12 | BR-REC-15 | — | — | RSK-REC-05 | P2 | Hệ thống | Chức năng |
| COND-FR-REC-13-01 | REC | Cảnh báo thiếu hụt số dư — Cảnh báo thiếu tiền theo dự báo | Cảnh báo khi dự báo cho thấy thiếu hụt số dư. | FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | Hệ thống | Chức năng |
| COND-BR-REC-01-01 | REC | Chu kỳ giao dịch | Lịch định kỳ phải có chu kỳ xác định theo ngày, tuần, tháng hoặc năm. | FR-REC-01, FR-REC-06 | BR-REC-01 | — | — | RSK-REC-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-02-01 | REC | Thời hạn lịch định kỳ | Có thể có hoặc không có ngày kết thúc | FR-REC-01, FR-REC-06 | BR-REC-02 | — | — | RSK-REC-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-02-02 | REC | Thời hạn lịch định kỳ | nếu có, ngày kết thúc không trước ngày bắt đầu. | FR-REC-01, FR-REC-06 | BR-REC-02 | — | — | RSK-REC-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-03-01 | REC | Loại giao dịch định kỳ | Lịch định kỳ được thiết lập cho thu nhập hoặc chi tiêu. | FR-REC-01 | BR-REC-03 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-04-01 | REC | Nguồn tiền và danh mục định kỳ | Nguồn tiền và danh mục phải thuộc người dùng, đủ điều kiện sử dụng và phù hợp loại giao dịch. | FR-REC-01, FR-REC-06 | BR-REC-04 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-05-01 | REC | Tính duy nhất của kỳ giao dịch | Sinh kỳ lần đầu | FR-REC-02 | BR-REC-05 | — | — | RSK-REC-01, RSK-REC-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-05-02 | REC | Tính duy nhất của kỳ giao dịch | sinh lại cùng ngày | FR-REC-02 | BR-REC-05 | — | — | RSK-REC-01, RSK-REC-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-05-03 | REC | Tính duy nhất của kỳ giao dịch | xử lý lặp | FR-REC-02 | BR-REC-05 | — | — | RSK-REC-01, RSK-REC-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-06-01 | REC | Trạng thái kỳ giao dịch mới | Kỳ tự động tạo ở trạng thái chờ xử lý và chưa phát sinh giao dịch thực tế. | FR-REC-02 | BR-REC-06 | — | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-07-01 | REC | Xác nhận kỳ giao dịch | Giao dịch thực tế chỉ được ghi nhận khi người dùng xác nhận kỳ hợp lệ. | FR-REC-03 | BR-REC-07 | — | — | RSK-REC-02, RSK-REC-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-08-01 | REC | Không ghi nhận trùng giao dịch định kỳ | Mỗi kỳ chỉ liên kết với một giao dịch thực tế có hiệu lực tại cùng thời điểm. | FR-REC-03 | BR-REC-08 | — | — | RSK-REC-02, RSK-REL-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-09-01 | REC | Điều kiện bỏ qua kỳ giao dịch | Bỏ qua kỳ chờ | FR-REC-04 | BR-REC-09 | — | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-09-02 | REC | Điều kiện bỏ qua kỳ giao dịch | kỳ xác nhận | FR-REC-04 | BR-REC-09 | — | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-09-03 | REC | Điều kiện bỏ qua kỳ giao dịch | kỳ bị loại | FR-REC-04 | BR-REC-09 | — | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-10-01 | REC | Điều kiện mở lại kỳ giao dịch | Mở lại kỳ bỏ qua | FR-REC-05 | BR-REC-10 | — | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-10-02 | REC | Điều kiện mở lại kỳ giao dịch | kỳ chờ | FR-REC-05 | BR-REC-10 | — | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-10-03 | REC | Điều kiện mở lại kỳ giao dịch | kỳ xác nhận | FR-REC-05 | BR-REC-10 | — | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-11-01 | REC | Cập nhật lịch định kỳ | Thay đổi lịch phải điều chỉnh các kỳ tương lai chưa xử lý và không thay đổi giao dịch thực tế đã ghi nhận. | FR-REC-06 | BR-REC-11 | — | — | RSK-REC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-12-01 | REC | Tạm dừng lịch định kỳ | Lịch tạm dừng không tạo kỳ mới trong thời gian tạm dừng. | FR-REC-07 | BR-REC-12 | — | — | RSK-REC-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-13-01 | REC | Tiếp tục lịch định kỳ | Tạm dừng lịch hoạt động | FR-REC-07, FR-REC-08 | BR-REC-13 | — | — | RSK-REC-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-13-02 | REC | Tiếp tục lịch định kỳ | kích hoạt lịch tạm dừng | FR-REC-07, FR-REC-08 | BR-REC-13 | — | — | RSK-REC-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-13-03 | REC | Tiếp tục lịch định kỳ | tạm dừng lịch hoàn tất | FR-REC-07, FR-REC-08 | BR-REC-13 | — | — | RSK-REC-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-13-04 | REC | Tiếp tục lịch định kỳ | kích hoạt lịch hoàn tất | FR-REC-07, FR-REC-08 | BR-REC-13 | — | — | RSK-REC-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-14-01 | REC | Hủy giao dịch phát sinh từ kỳ định kỳ | Khi giao dịch thực tế liên kết bị hủy, kỳ tương ứng trở về trạng thái chờ xử lý. | FR-TXN-17, FR-REC-03 | BR-REC-14 | — | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-15-01 | REC | Dự báo giao dịch định kỳ | Khoản thu chi định kỳ dự kiến dùng đánh giá biến động số dư tương lai, không tính là giao dịch thực tế chưa xác nhận. | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-REC-16-01 | REC | Thay đổi loại giao dịch định kỳ | Không thay đổi loại giao dịch của lịch sau khi tạo. | FR-REC-06 | BR-REC-16 | — | — | RSK-REC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-01-01 | REC | Tên lịch (name) | Thiếu trường trong trường hợp bắt buộc | FR-REC-01, FR-REC-06 | — | DC-REC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-01-02 | REC | Tên lịch (name) | Có giá trị hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-01-03 | REC | Tên lịch (name) | Độ dài 99 ký tự | FR-REC-01, FR-REC-06 | — | DC-REC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-01-04 | REC | Tên lịch (name) | Độ dài 100 ký tự | FR-REC-01, FR-REC-06 | — | DC-REC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-01-05 | REC | Tên lịch (name) | Độ dài 101 ký tự | FR-REC-01, FR-REC-06 | — | DC-REC-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-02-01 | REC | Loại giao dịch (transaction_type) | Giá trị INCOME | FR-REC-01 | — | DC-REC-02 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-02-02 | REC | Loại giao dịch (transaction_type) | Giá trị EXPENSE | FR-REC-01 | — | DC-REC-02 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-02-03 | REC | Loại giao dịch (transaction_type) | Giá trị ngoài tập cho phép | FR-REC-01 | — | DC-REC-02 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-01 | REC | Số tiền (amount) | Thiếu trường trong trường hợp bắt buộc | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-02 | REC | Số tiền (amount) | Có giá trị hợp lệ | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-03 | REC | Số tiền (amount) | Giá trị âm | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-04 | REC | Số tiền (amount) | Bằng 0 | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-05 | REC | Số tiền (amount) | 0.01 | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-06 | REC | Số tiền (amount) | 9999999999999.98 | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-07 | REC | Số tiền (amount) | 9999999999999.99 | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-08 | REC | Số tiền (amount) | 10000000000000.00 | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-09 | REC | Số tiền (amount) | Một chữ số thập phân | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-10 | REC | Số tiền (amount) | Hai chữ số thập phân | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-03-11 | REC | Số tiền (amount) | Ba chữ số thập phân | FR-REC-01, FR-REC-03, FR-REC-06 | — | DC-REC-03 | — | RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-01 | REC | Nguồn tiền (account_id) | Thiếu trường trong trường hợp bắt buộc | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-02 | REC | Nguồn tiền (account_id) | Có giá trị hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-03 | REC | Nguồn tiền (account_id) | −1 | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-04 | REC | Nguồn tiền (account_id) | 0 | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-05 | REC | Nguồn tiền (account_id) | 1 | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-06 | REC | Nguồn tiền (account_id) | Số nguyên dương khác | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-07 | REC | Nguồn tiền (account_id) | Số thập phân | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-08 | REC | Nguồn tiền (account_id) | Sai kiểu dữ liệu | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-09 | REC | Nguồn tiền (account_id) | Tham chiếu tồn tại hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-04-10 | REC | Nguồn tiền (account_id) | Tham chiếu không tồn tại | FR-REC-01, FR-REC-06 | — | DC-REC-04 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-01 | REC | Danh mục (category_id) | Thiếu trường trong trường hợp bắt buộc | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-02 | REC | Danh mục (category_id) | Có giá trị hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-03 | REC | Danh mục (category_id) | −1 | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-04 | REC | Danh mục (category_id) | 0 | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-05 | REC | Danh mục (category_id) | 1 | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-06 | REC | Danh mục (category_id) | Số nguyên dương khác | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-07 | REC | Danh mục (category_id) | Số thập phân | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-08 | REC | Danh mục (category_id) | Sai kiểu dữ liệu | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-09 | REC | Danh mục (category_id) | Tham chiếu tồn tại hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-05-10 | REC | Danh mục (category_id) | Tham chiếu không tồn tại | FR-REC-01, FR-REC-06 | — | DC-REC-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-06-01 | REC | Chu kỳ (frequency) | Giá trị DAILY | FR-REC-01, FR-REC-06 | — | DC-REC-06 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-06-02 | REC | Chu kỳ (frequency) | Giá trị WEEKLY | FR-REC-01, FR-REC-06 | — | DC-REC-06 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-06-03 | REC | Chu kỳ (frequency) | Giá trị MONTHLY | FR-REC-01, FR-REC-06 | — | DC-REC-06 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-06-04 | REC | Chu kỳ (frequency) | Giá trị YEARLY | FR-REC-01, FR-REC-06 | — | DC-REC-06 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-06-05 | REC | Chu kỳ (frequency) | Giá trị ngoài tập cho phép | FR-REC-01, FR-REC-06 | — | DC-REC-06 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-07-01 | REC | Ngày bắt đầu (start_date) | Thiếu trường trong trường hợp bắt buộc | FR-REC-01, FR-REC-06 | — | DC-REC-07 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-07-02 | REC | Ngày bắt đầu (start_date) | Có giá trị hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-07 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-07-03 | REC | Ngày bắt đầu (start_date) | Ngày hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-07 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-07-04 | REC | Ngày bắt đầu (start_date) | Ngày không tồn tại | FR-REC-01, FR-REC-06 | — | DC-REC-07 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-07-05 | REC | Ngày bắt đầu (start_date) | Sai định dạng ngày | FR-REC-01, FR-REC-06 | — | DC-REC-07 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-08-01 | REC | Ngày kết thúc (end_date) | Thiếu trường trong trường hợp bắt buộc | FR-REC-01, FR-REC-06 | — | DC-REC-08 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-08-02 | REC | Ngày kết thúc (end_date) | Có giá trị hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-08 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-08-03 | REC | Ngày kết thúc (end_date) | Bỏ trống trường | FR-REC-01, FR-REC-06 | — | DC-REC-08 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-08-04 | REC | Ngày kết thúc (end_date) | Cung cấp giá trị hợp lệ | FR-REC-01, FR-REC-06 | — | DC-REC-08 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-08-05 | REC | Ngày kết thúc (end_date) | Ngày kết thúc trước ngày bắt đầu | FR-REC-01, FR-REC-06 | — | DC-REC-08 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-08-06 | REC | Ngày kết thúc (end_date) | Bằng ngày bắt đầu | FR-REC-01, FR-REC-06 | — | DC-REC-08 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-08-07 | REC | Ngày kết thúc (end_date) | Sau ngày bắt đầu | FR-REC-01, FR-REC-06 | — | DC-REC-08 | — | RSK-REC-01, RSK-REC-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-09-01 | REC | Ngày giao dịch (transaction_date) | Bỏ trống trường | FR-REC-03 | — | DC-REC-09 | — | RSK-REC-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-09-02 | REC | Ngày giao dịch (transaction_date) | Cung cấp giá trị hợp lệ | FR-REC-03 | — | DC-REC-09 | — | RSK-REC-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-09-03 | REC | Ngày giao dịch (transaction_date) | Ngày hợp lệ | FR-REC-03 | — | DC-REC-09 | — | RSK-REC-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-09-04 | REC | Ngày giao dịch (transaction_date) | Ngày không tồn tại | FR-REC-03 | — | DC-REC-09 | — | RSK-REC-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-09-05 | REC | Ngày giao dịch (transaction_date) | Sai định dạng ngày | FR-REC-03 | — | DC-REC-09 | — | RSK-REC-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-10-01 | REC | Ghi chú (note) | Bỏ trống trường | FR-REC-03 | — | DC-REC-10 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-10-02 | REC | Ghi chú (note) | Cung cấp giá trị hợp lệ | FR-REC-03 | — | DC-REC-10 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-11-01 | REC | Loại giao dịch và danh mục khi xác nhận | Không gửi trường bị cấm | FR-REC-03 | — | DC-REC-11 | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-11-02 | REC | Loại giao dịch và danh mục khi xác nhận | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-REC-03 | — | DC-REC-11 | — | RSK-REC-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-12-01 | REC | Loại giao dịch khi cập nhật | Không gửi trường bị cấm | FR-REC-06 | — | DC-REC-12 | — | RSK-REC-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-REC-12-02 | REC | Loại giao dịch khi cập nhật | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-REC-06 | — | DC-REC-12 | — | RSK-REC-04 | P2 | Đơn vị; Tích hợp | Chức năng |

### BUD

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-FR-BUD-01-01 | BUD | Thiết lập ngân sách theo kỳ — Thiết lập hạn mức trong thời gian xác định | Tạo ngân sách hạn mức dương, kỳ hợp lệ không chồng lấn ngân sách hoạt động. | FR-BUD-01 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-01, DC-BUD-02, DC-BUD-03, DC-BUD-04, DC-BUD-05, DC-BUD-06 | — | RSK-BUD-05 | P2 | Hệ thống | Chức năng |
| COND-FR-BUD-06-01 | BUD | Tính mức sử dụng ngân sách — Tính đã chi, còn lại và tỷ lệ dùng | Đã chi bằng tổng chi tiêu thực tế trong kỳ | FR-BUD-06 | BR-BUD-04, BR-BUD-05, BR-BUD-06, BR-BUD-07, BR-BUD-09 | DC-BUD-06 | — | RSK-BUD-01, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-BUD-06-02 | BUD | Tính mức sử dụng ngân sách — Tính đã chi, còn lại và tỷ lệ dùng | còn lại = hạn mức − đã chi | FR-BUD-06 | BR-BUD-04, BR-BUD-05, BR-BUD-06, BR-BUD-07, BR-BUD-09 | DC-BUD-06 | — | RSK-BUD-01, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-BUD-06-03 | BUD | Tính mức sử dụng ngân sách — Tính đã chi, còn lại và tỷ lệ dùng | tỷ lệ = đã chi / hạn mức × 100%. | FR-BUD-06 | BR-BUD-04, BR-BUD-05, BR-BUD-06, BR-BUD-07, BR-BUD-09 | DC-BUD-06 | — | RSK-BUD-01, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-BUD-07-01 | BUD | Xem danh sách ngân sách — Tra cứu các ngân sách | Danh sách đúng ngân sách của người dùng. | FR-BUD-07 | — | — | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-BUD-08-01 | BUD | Xem chi tiết ngân sách — Theo dõi kỳ, hạn mức và sử dụng | Chi tiết đúng hạn mức, kỳ, đã chi, còn lại và tỷ lệ. | FR-BUD-08 | BR-BUD-06, BR-BUD-07 | — | — | RSK-BUD-01, RSK-SEC-01 | P1 | Hệ thống | Chức năng |
| COND-FR-BUD-09-01 | BUD | Cảnh báo sử dụng ngân sách — Cảnh báo đạt ngưỡng hoặc vượt hạn mức | Cảnh báo khi đạt ngưỡng hoặc đạt/vượt 100% hạn mức. | FR-BUD-09 | BR-BUD-08 | DC-BUD-05 | — | RSK-BUD-04 | P3 | Hệ thống | Chức năng |
| COND-FR-BUD-10-01 | BUD | Cập nhật ngân sách — Thay đổi thông tin và hạn mức | Thông tin hợp lệ được cập nhật, không chồng lấn kỳ hoạt động. | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-01, DC-BUD-02, DC-BUD-03, DC-BUD-04, DC-BUD-05, DC-BUD-07 | — | RSK-BUD-05 | P2 | Hệ thống | Chức năng |
| COND-FR-BUD-11-01 | BUD | Xóa ngân sách — Loại bỏ ngân sách không dùng | Ngân sách bị loại bỏ nhưng giao dịch và số dư giữ nguyên. | FR-BUD-11 | BR-BUD-14 | — | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-BUD-12-01 | BUD | Xác định ngân sách khả dụng — Trừ phân bổ mục tiêu khỏi hạn mức khả dụng | Hạn mức khả dụng = hạn mức − phân bổ tiết kiệm | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02, RSK-SAV-04 | P1 | Hệ thống | Chức năng |
| COND-FR-BUD-12-02 | BUD | Xác định ngân sách khả dụng — Trừ phân bổ mục tiêu khỏi hạn mức khả dụng | còn lại khả dụng = hạn mức khả dụng − chi thực tế. | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02, RSK-SAV-04 | P1 | Hệ thống | Chức năng |
| COND-FR-BUD-13-01 | BUD | Xác định khả năng chi tiêu mỗi ngày — Tính khả năng chi theo số ngày còn lại | Khả năng chi mỗi ngày = (hạn mức − phân bổ tiết kiệm − chi thực tế) / số ngày còn lại, tính cả ngày cuối và từ max(hôm nay, ngày bắt đầu), múi giờ Asia/Ho_Chi_Minh | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-BUD-13-02 | BUD | Xác định khả năng chi tiêu mỗi ngày — Tính khả năng chi theo số ngày còn lại | làm tròn 2 chữ số, nửa đơn vị ra xa 0 | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-BUD-13-03 | BUD | Xác định khả năng chi tiêu mỗi ngày — Tính khả năng chi theo số ngày còn lại | hết kỳ trả null, giá trị âm giữ nguyên và cảnh báo. | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-BUD-14-01 | BUD | Cảnh báo kế hoạch ngân sách — Báo mất cân đối chi tiêu và tích lũy | Cảnh báo khi tổng phân bổ vượt hạn mức, khả dụng còn lại âm hoặc khả năng chi ngày âm. | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | Hệ thống | Chức năng |
| COND-BR-BUD-01-01 | BUD | Hạn mức ngân sách | Hạn mức chi tiêu phải lớn hơn 0. | FR-BUD-01, FR-BUD-10 | BR-BUD-01 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-02-01 | BUD | Thời gian áp dụng | Ngày kết thúc không trước ngày bắt đầu. | FR-BUD-01, FR-BUD-10 | BR-BUD-02 | — | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-03-01 | BUD | Không chồng lấn ngân sách | Hai kỳ không giao nhau | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-03-02 | BUD | Không chồng lấn ngân sách | giao một phần | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-03-03 | BUD | Không chồng lấn ngân sách | trùng toàn bộ | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-03-04 | BUD | Không chồng lấn ngân sách | bao chứa | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-03-05 | BUD | Không chồng lấn ngân sách | chung ngày biên | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-04-01 | BUD | Xác định chi tiêu ngân sách | Mức chi tiêu bằng tổng giao dịch chi tiêu thực tế có hiệu lực trong kỳ. | FR-BUD-06 | BR-BUD-04 | — | — | RSK-BUD-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-05-01 | BUD | Loại trừ giao dịch không phải chi tiêu | Thu nhập, chuyển tiền nội bộ và phân bổ tiết kiệm không tính là chi tiêu thực tế của ngân sách. | FR-BUD-06 | BR-BUD-05 | — | — | RSK-BUD-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-06-01 | BUD | Ngân sách còn lại | Ngân sách còn lại bằng hạn mức trừ chi tiêu thực tế trong kỳ. | FR-BUD-06, FR-BUD-08 | BR-BUD-06 | — | — | RSK-BUD-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-07-01 | BUD | Tỷ lệ sử dụng ngân sách | Tỷ lệ sử dụng bằng tỷ lệ tổng chi tiêu thực tế trên hạn mức. | FR-BUD-06, FR-BUD-08 | BR-BUD-07 | — | — | RSK-BUD-01, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-08-01 | BUD | Cảnh báo sử dụng ngân sách | Dưới ngưỡng | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-08-02 | BUD | Cảnh báo sử dụng ngân sách | bằng ngưỡng | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-08-03 | BUD | Cảnh báo sử dụng ngân sách | trên ngưỡng | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-08-04 | BUD | Cảnh báo sử dụng ngân sách | bằng hạn mức | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-08-05 | BUD | Cảnh báo sử dụng ngân sách | vượt hạn mức | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-09-01 | BUD | Cập nhật mức sử dụng ngân sách | Mức sử dụng phản ánh thay đổi khi giao dịch chi tiêu liên quan được tạo, sửa hoặc hủy. | FR-BUD-06 | BR-BUD-09 | — | — | RSK-BUD-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-10-01 | BUD | Hạn mức chi tiêu khả dụng | Hạn mức khả dụng bằng hạn mức ngân sách trừ phân bổ kế hoạch tiết kiệm trong kỳ. | FR-BUD-12 | BR-BUD-10 | — | — | RSK-BUD-02, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-11-01 | BUD | Ngân sách khả dụng còn lại | Ngân sách khả dụng còn lại bằng hạn mức khả dụng trừ chi tiêu thực tế. | FR-BUD-12 | BR-BUD-11 | — | — | RSK-BUD-02, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-12-01 | BUD | Khả năng chi tiêu mỗi ngày | Trước kỳ | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-12-02 | BUD | Khả năng chi tiêu mỗi ngày | trong kỳ | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-12-03 | BUD | Khả năng chi tiêu mỗi ngày | ngày cuối | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-12-04 | BUD | Khả năng chi tiêu mỗi ngày | hết kỳ | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-12-05 | BUD | Khả năng chi tiêu mỗi ngày | tử số âm | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-12-06 | BUD | Khả năng chi tiêu mỗi ngày | tử số bằng 0 | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-12-07 | BUD | Khả năng chi tiêu mỗi ngày | làm tròn nửa đơn vị dương | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-12-08 | BUD | Khả năng chi tiêu mỗi ngày | làm tròn nửa đơn vị âm | FR-BUD-13 | BR-BUD-12 | — | — | RSK-BUD-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-13-01 | BUD | Cảnh báo mất cân đối ngân sách | Cảnh báo khi phân bổ tiết kiệm vượt hạn mức hoặc ngân sách khả dụng còn lại không đủ đáp ứng kế hoạch chi tiêu. | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-BUD-14-01 | BUD | Ngừng sử dụng ngân sách | Loại bỏ ngân sách không làm mất hoặc thay đổi giao dịch tài chính đã phát sinh. | FR-BUD-11 | BR-BUD-14 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-01-01 | BUD | Tên ngân sách (name) | Thiếu trường trong trường hợp bắt buộc | FR-BUD-01, FR-BUD-10 | — | DC-BUD-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-01-02 | BUD | Tên ngân sách (name) | Có giá trị hợp lệ | FR-BUD-01, FR-BUD-10 | — | DC-BUD-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-01-03 | BUD | Tên ngân sách (name) | Độ dài 99 ký tự | FR-BUD-01, FR-BUD-10 | — | DC-BUD-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-01-04 | BUD | Tên ngân sách (name) | Độ dài 100 ký tự | FR-BUD-01, FR-BUD-10 | — | DC-BUD-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-01-05 | BUD | Tên ngân sách (name) | Độ dài 101 ký tự | FR-BUD-01, FR-BUD-10 | — | DC-BUD-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-01 | BUD | Hạn mức (limit_amount) | Thiếu trường trong trường hợp bắt buộc | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-02 | BUD | Hạn mức (limit_amount) | Có giá trị hợp lệ | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-03 | BUD | Hạn mức (limit_amount) | Giá trị âm | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-04 | BUD | Hạn mức (limit_amount) | Bằng 0 | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-05 | BUD | Hạn mức (limit_amount) | 0.01 | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-06 | BUD | Hạn mức (limit_amount) | 9999999999999.98 | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-07 | BUD | Hạn mức (limit_amount) | 9999999999999.99 | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-08 | BUD | Hạn mức (limit_amount) | 10000000000000.00 | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-09 | BUD | Hạn mức (limit_amount) | Một chữ số thập phân | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-10 | BUD | Hạn mức (limit_amount) | Hai chữ số thập phân | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-02-11 | BUD | Hạn mức (limit_amount) | Ba chữ số thập phân | FR-BUD-01, FR-BUD-10 | — | DC-BUD-02 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-03-01 | BUD | Ngày bắt đầu (start_date) | Thiếu trường trong trường hợp bắt buộc | FR-BUD-01, FR-BUD-10 | — | DC-BUD-03 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-03-02 | BUD | Ngày bắt đầu (start_date) | Có giá trị hợp lệ | FR-BUD-01, FR-BUD-10 | — | DC-BUD-03 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-03-03 | BUD | Ngày bắt đầu (start_date) | Ngày hợp lệ | FR-BUD-01, FR-BUD-10 | — | DC-BUD-03 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-03-04 | BUD | Ngày bắt đầu (start_date) | Ngày không tồn tại | FR-BUD-01, FR-BUD-10 | — | DC-BUD-03 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-03-05 | BUD | Ngày bắt đầu (start_date) | Sai định dạng ngày | FR-BUD-01, FR-BUD-10 | — | DC-BUD-03 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-04-01 | BUD | Ngày kết thúc (end_date) | Thiếu trường trong trường hợp bắt buộc | FR-BUD-01, FR-BUD-10 | — | DC-BUD-04 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-04-02 | BUD | Ngày kết thúc (end_date) | Có giá trị hợp lệ | FR-BUD-01, FR-BUD-10 | — | DC-BUD-04 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-04-03 | BUD | Ngày kết thúc (end_date) | Ngày kết thúc trước ngày bắt đầu | FR-BUD-01, FR-BUD-10 | — | DC-BUD-04 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-04-04 | BUD | Ngày kết thúc (end_date) | Bằng ngày bắt đầu | FR-BUD-01, FR-BUD-10 | — | DC-BUD-04 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-04-05 | BUD | Ngày kết thúc (end_date) | Sau ngày bắt đầu | FR-BUD-01, FR-BUD-10 | — | DC-BUD-04 | — | RSK-BUD-03, RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-01 | BUD | Ngưỡng cảnh báo (alert_threshold) | Thiếu trường trong trường hợp bắt buộc | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-02 | BUD | Ngưỡng cảnh báo (alert_threshold) | Có giá trị hợp lệ | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-03 | BUD | Ngưỡng cảnh báo (alert_threshold) | Bỏ trống trường | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-04 | BUD | Ngưỡng cảnh báo (alert_threshold) | Cung cấp giá trị hợp lệ | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-05 | BUD | Ngưỡng cảnh báo (alert_threshold) | −0.01 | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-06 | BUD | Ngưỡng cảnh báo (alert_threshold) | 0 | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-07 | BUD | Ngưỡng cảnh báo (alert_threshold) | 0.01 | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-08 | BUD | Ngưỡng cảnh báo (alert_threshold) | 99.99 | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-09 | BUD | Ngưỡng cảnh báo (alert_threshold) | 100 | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-10 | BUD | Ngưỡng cảnh báo (alert_threshold) | 100.01 | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-05-11 | BUD | Ngưỡng cảnh báo (alert_threshold) | Ba chữ số thập phân | FR-BUD-01, FR-BUD-09, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-06-01 | BUD | Số tiền đã chi (spent_amount) | Không gửi trường bị cấm | FR-BUD-01, FR-BUD-06 | — | DC-BUD-06 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-BUD-04, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-06-02 | BUD | Số tiền đã chi (spent_amount) | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-BUD-01, FR-BUD-06 | — | DC-BUD-06 | — | RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-BUD-04, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-07-01 | BUD | Trạng thái (status) | Giá trị ACTIVE | FR-BUD-10 | — | DC-BUD-07 | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-07-02 | BUD | Trạng thái (status) | Giá trị INACTIVE | FR-BUD-10 | — | DC-BUD-07 | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-BUD-07-03 | BUD | Trạng thái (status) | Giá trị ngoài tập cho phép | FR-BUD-10 | — | DC-BUD-07 | — | RSK-BUD-05 | P2 | Đơn vị; Tích hợp | Chức năng |

### SAV

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-FR-SAV-01-01 | SAV | Tạo mục tiêu tiết kiệm — Thiết lập đích tích lũy và thời hạn | Tạo mục tiêu số tiền dương, có hoặc không có hạn hợp lệ. | FR-SAV-01 | BR-SAV-01, BR-SAV-02, BR-SAV-03 | DC-SAV-01, DC-SAV-02, DC-SAV-03, DC-SAV-04, DC-SAV-05, DC-SAV-12 | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-SAV-02-01 | SAV | Ghi nhận khoản tích lũy — Phân bổ tiền vào mục tiêu | Đóng góp không vượt số dư khả dụng và mục tiêu | FR-SAV-02 | BR-ACC-10, BR-ACC-12, BR-SAV-04, BR-SAV-05, BR-SAV-06, BR-SAV-07, BR-SAV-08, BR-SAV-09 | DC-SAV-06, DC-SAV-07, DC-SAV-08, DC-SAV-09 | — | RSK-SAV-01, RSK-REL-02, RSK-USA-01 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-02-02 | SAV | Ghi nhận khoản tích lũy — Phân bổ tiền vào mục tiêu | tăng tiền dành riêng, không tăng chi tiêu. | FR-SAV-02 | BR-ACC-10, BR-ACC-12, BR-SAV-04, BR-SAV-05, BR-SAV-06, BR-SAV-07, BR-SAV-08, BR-SAV-09 | DC-SAV-06, DC-SAV-07, DC-SAV-08, DC-SAV-09 | — | RSK-SAV-01, RSK-REL-02, RSK-USA-01 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-03-01 | SAV | Giải phóng khoản tích lũy — Hoàn tiền phân bổ về số dư khả dụng | Giải phóng không vượt khoản dành riêng | FR-SAV-03 | BR-ACC-12, BR-SAV-10, BR-SAV-11, BR-SAV-12 | DC-SAV-08, DC-SAV-09, DC-SAV-10, DC-SAV-11 | — | RSK-SAV-02 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-03-02 | SAV | Giải phóng khoản tích lũy — Hoàn tiền phân bổ về số dư khả dụng | tăng khả dụng, không tăng thu nhập. | FR-SAV-03 | BR-ACC-12, BR-SAV-10, BR-SAV-11, BR-SAV-12 | DC-SAV-08, DC-SAV-09, DC-SAV-10, DC-SAV-11 | — | RSK-SAV-02 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-04-01 | SAV | Xem lịch sử tích lũy — Tra cứu đóng góp và hoàn tiền | Lịch sử hiển thị đúng đóng góp và giải phóng. | FR-SAV-04 | — | — | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-SAV-05-01 | SAV | Tính tiến độ tiết kiệm — Tính số tiền, tỷ lệ và phần còn thiếu | Tích lũy = đóng góp − giải phóng | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | — | RSK-SAV-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-SAV-05-02 | SAV | Tính tiến độ tiết kiệm — Tính số tiền, tỷ lệ và phần còn thiếu | còn thiếu = max(mục tiêu − tích lũy, 0) | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | — | RSK-SAV-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-SAV-05-03 | SAV | Tính tiến độ tiết kiệm — Tính số tiền, tỷ lệ và phần còn thiếu | tiến độ đúng tỷ lệ. | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | — | RSK-SAV-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-SAV-06-01 | SAV | Xem danh sách mục tiêu tiết kiệm — Tra cứu mục tiêu đã tạo | Danh sách đúng mục tiêu của người dùng. | FR-SAV-06 | — | — | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-SAV-07-01 | SAV | Xem chi tiết mục tiêu tiết kiệm — Theo dõi tiến độ và trạng thái | Chi tiết đúng số tiền, tiến độ, thời hạn và trạng thái. | FR-SAV-07 | BR-SAV-03 | — | — | RSK-SEC-01, RSK-USA-02 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-08-01 | SAV | Cập nhật mục tiêu tiết kiệm — Sửa mục tiêu, số tiền và thời hạn | Chỉ sửa mục tiêu đang thực hiện | FR-SAV-08 | BR-SAV-01, BR-SAV-02, BR-SAV-16, BR-SAV-17 | DC-SAV-01, DC-SAV-02, DC-SAV-03, DC-SAV-04, DC-SAV-05 | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-SAV-08-02 | SAV | Cập nhật mục tiêu tiết kiệm — Sửa mục tiêu, số tiền và thời hạn | mục tiêu mới không thấp hơn tích lũy. | FR-SAV-08 | BR-SAV-01, BR-SAV-02, BR-SAV-16, BR-SAV-17 | DC-SAV-01, DC-SAV-02, DC-SAV-03, DC-SAV-04, DC-SAV-05 | — | — | P3 | Hệ thống | Chức năng |
| COND-FR-SAV-09-01 | SAV | Hủy mục tiêu tiết kiệm — Kết thúc mục tiêu không tiếp tục | Hủy mục tiêu đang thực hiện giải phóng tiền dành riêng | FR-SAV-09 | BR-SAV-03, BR-SAV-24 | — | — | RSK-SAV-06 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-09-02 | SAV | Hủy mục tiêu tiết kiệm — Kết thúc mục tiêu không tiếp tục | không hủy mục tiêu hoàn thành. | FR-SAV-09 | BR-SAV-03, BR-SAV-24 | — | — | RSK-SAV-06 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-10-01 | SAV | Xác định mức tiết kiệm cần thiết — Tính khoản cần tích lũy theo kế hoạch | Mức tiết kiệm ngày = max(mục tiêu − tích lũy, 0) / số ngày từ hôm nay đến hạn tính cả hai đầu | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-SAV-10-02 | SAV | Xác định mức tiết kiệm cần thiết — Tính khoản cần tích lũy theo kế hoạch | làm tròn lên 2 chữ số | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-SAV-10-03 | SAV | Xác định mức tiết kiệm cần thiết — Tính khoản cần tích lũy theo kế hoạch | không hạn, quá hạn hoặc đã kết thúc trả null. | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Hệ thống | Chức năng |
| COND-FR-SAV-11-01 | SAV | Đánh giá tính khả thi của mục tiêu — Dựa trên ngân sách và tiến độ hiện tại | Đánh giá tiến độ, thời hạn, ngân sách, thu nhập dự kiến, chi phí định kỳ và mục tiêu khác. Tổng phân bổ vượt hạn mức: NOT_FEASIBLE | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-11-02 | SAV | Đánh giá tính khả thi của mục tiêu — Dựa trên ngân sách và tiến độ hiện tại | khả dụng còn lại âm: AT_RISK | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-11-03 | SAV | Đánh giá tính khả thi của mục tiêu — Dựa trên ngân sách và tiến độ hiện tại | nếu không: ON_TRACK theo ngân sách. Ưu tiên TARGET_REACHED, OVERDUE, NOT_FEASIBLE, AT_RISK, ON_TRACK. Thiếu ngân sách không bảo đảm khả thi dòng tiền. | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-12-01 | SAV | Cảnh báo rủi ro tiết kiệm — Cảnh báo không đạt hoặc mất cân đối | Cảnh báo tương ứng quá hạn, không khả thi hoặc có rủi ro | FR-SAV-12 | BR-SAV-20 | — | — | RSK-SAV-04 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-12-02 | SAV | Cảnh báo rủi ro tiết kiệm — Cảnh báo không đạt hoặc mất cân đối | không cảnh báo sai mục tiêu đã đạt. | FR-SAV-12 | BR-SAV-20 | — | — | RSK-SAV-04 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-13-01 | SAV | Đề xuất điều chỉnh kế hoạch tiết kiệm — Gợi ý điều chỉnh kế hoạch và thời hạn | Đề xuất điều chỉnh thời hạn, số tiền mục tiêu hoặc chi tiêu | FR-SAV-13 | — | — | — | RSK-SAV-07 | P2 | Hệ thống | Chức năng |
| COND-FR-SAV-13-02 | SAV | Đề xuất điều chỉnh kế hoạch tiết kiệm — Gợi ý điều chỉnh kế hoạch và thời hạn | ưu tiên giảm chi mong muốn trước thiết yếu. | FR-SAV-13 | — | — | — | RSK-SAV-07 | P2 | Hệ thống | Chức năng |
| COND-FR-SAV-14-01 | SAV | Hoàn thành mục tiêu tiết kiệm — Xác nhận hoàn thành khi đủ điều kiện | Chỉ hoàn thành khi đủ tiền | FR-SAV-14 | BR-TXN-20, BR-SAV-03, BR-SAV-21, BR-SAV-22, BR-SAV-23 | DC-SAV-13, DC-SAV-14, DC-SAV-15, DC-SAV-16, DC-SAV-17, DC-SAV-18 | — | RSK-SAV-05, RSK-REL-01 | P1 | Hệ thống | Chức năng |
| COND-FR-SAV-14-02 | SAV | Hoàn thành mục tiêu tiết kiệm — Xác nhận hoàn thành khi đủ điều kiện | chi thực tế không vượt tiền dành riêng từng nguồn và được ghi nhận thành chi tiêu. | FR-SAV-14 | BR-TXN-20, BR-SAV-03, BR-SAV-21, BR-SAV-22, BR-SAV-23 | DC-SAV-13, DC-SAV-14, DC-SAV-15, DC-SAV-16, DC-SAV-17, DC-SAV-18 | — | RSK-SAV-05, RSK-REL-01 | P1 | Hệ thống | Chức năng |
| COND-BR-SAV-01-01 | SAV | Giá trị mục tiêu | Số tiền mục tiêu phải lớn hơn 0. | FR-SAV-01, FR-SAV-08 | BR-SAV-01 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-02-01 | SAV | Thời hạn tiết kiệm | Mục tiêu có thể có hoặc không có thời hạn | FR-SAV-01, FR-SAV-08 | BR-SAV-02 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-02-02 | SAV | Thời hạn tiết kiệm | nếu có, thời hạn không trước ngày bắt đầu. | FR-SAV-01, FR-SAV-08 | BR-SAV-02 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-03-01 | SAV | Trạng thái mục tiêu | Mục tiêu thuộc trạng thái đang thực hiện, đã hoàn thành hoặc đã hủy. | FR-SAV-01, FR-SAV-07, FR-SAV-09, FR-SAV-14 | BR-SAV-03 | — | — | RSK-SAV-06 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-04-01 | SAV | Giá trị khoản tích lũy | Số tiền mỗi khoản đóng góp phải lớn hơn 0. | FR-SAV-02 | BR-SAV-04 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-05-01 | SAV | Điều kiện đóng góp | Chỉ mục tiêu đang thực hiện được tiếp nhận đóng góp. | FR-SAV-02 | BR-SAV-05 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-06-01 | SAV | Nguồn tiền đóng góp | Nguồn tiền đóng góp phải đang hoạt động và thuộc người dùng. | FR-SAV-02 | BR-SAV-06 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-07-01 | SAV | Giới hạn theo số dư khả dụng | Đóng góp dưới khả dụng | FR-SAV-02 | BR-SAV-07 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-07-02 | SAV | Giới hạn theo số dư khả dụng | bằng khả dụng | FR-SAV-02 | BR-SAV-07 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-07-03 | SAV | Giới hạn theo số dư khả dụng | vượt khả dụng | FR-SAV-02 | BR-SAV-07 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-08-01 | SAV | Giới hạn theo số tiền mục tiêu | Tổng dành riêng dưới mục tiêu | FR-SAV-02 | BR-SAV-08 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-08-02 | SAV | Giới hạn theo số tiền mục tiêu | bằng mục tiêu | FR-SAV-02 | BR-SAV-08 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-08-03 | SAV | Giới hạn theo số tiền mục tiêu | vượt mục tiêu | FR-SAV-02 | BR-SAV-08 | — | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-09-01 | SAV | Bản chất khoản tích lũy | Đóng góp là tiền dành riêng, không phải chi tiêu và không làm giảm tổng tài sản. | FR-ACC-05, FR-SAV-02 | BR-SAV-09 | — | — | RSK-ACC-02, RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-10-01 | SAV | Điều kiện giải phóng khoản tích lũy | Chỉ giải phóng riêng lẻ khoản tích lũy thuộc mục tiêu đang thực hiện. | FR-SAV-03 | BR-SAV-10 | — | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-11-01 | SAV | Giới hạn giải phóng khoản tích lũy | Giải phóng âm | FR-SAV-03 | BR-SAV-11 | — | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-11-02 | SAV | Giới hạn giải phóng khoản tích lũy | bằng 0 | FR-SAV-03 | BR-SAV-11 | — | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-11-03 | SAV | Giới hạn giải phóng khoản tích lũy | dưới khoản còn dành riêng | FR-SAV-03 | BR-SAV-11 | — | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-11-04 | SAV | Giới hạn giải phóng khoản tích lũy | bằng khoản còn dành riêng | FR-SAV-03 | BR-SAV-11 | — | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-11-05 | SAV | Giới hạn giải phóng khoản tích lũy | vượt khoản còn dành riêng | FR-SAV-03 | BR-SAV-11 | — | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-12-01 | SAV | Ảnh hưởng của giải phóng khoản tích lũy | Giải phóng làm tăng số dư khả dụng nguồn tương ứng, không phải thu nhập mới. | FR-SAV-03 | BR-SAV-12 | — | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-13-01 | SAV | Xác định số tiền tích lũy | Với mục tiêu đang thực hiện, tiền tích lũy bằng tổng đóng góp trừ tổng đã giải phóng. | FR-SAV-05 | BR-SAV-13 | — | — | RSK-SAV-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-14-01 | SAV | Xác định số tiền còn thiếu | Với mục tiêu đang thực hiện, tiền còn thiếu bằng số tiền mục tiêu trừ tiền tích lũy. | FR-SAV-05 | BR-SAV-14 | — | — | RSK-SAV-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-15-01 | SAV | Xác định tỷ lệ hoàn thành | Tỷ lệ mục tiêu đang thực hiện bằng tiền tích lũy trên số tiền mục tiêu | FR-SAV-05 | BR-SAV-15 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-15-02 | SAV | Xác định tỷ lệ hoàn thành | mục tiêu hoàn thành có tỷ lệ 100%. | FR-SAV-05 | BR-SAV-15 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-16-01 | SAV | Điều kiện cập nhật mục tiêu | Chỉ mục tiêu đang thực hiện được cập nhật. | FR-SAV-08 | BR-SAV-16 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-17-01 | SAV | Giới hạn điều chỉnh số tiền mục tiêu | Mục tiêu mới dưới tiền dành riêng | FR-SAV-08 | BR-SAV-17 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-17-02 | SAV | Giới hạn điều chỉnh số tiền mục tiêu | bằng tiền dành riêng | FR-SAV-08 | BR-SAV-17 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-17-03 | SAV | Giới hạn điều chỉnh số tiền mục tiêu | trên tiền dành riêng | FR-SAV-08 | BR-SAV-17 | — | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-18-01 | SAV | Xác định mức tiết kiệm cần thiết | Không hạn | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-18-02 | SAV | Xác định mức tiết kiệm cần thiết | quá hạn | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-18-03 | SAV | Xác định mức tiết kiệm cần thiết | đã kết thúc | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-18-04 | SAV | Xác định mức tiết kiệm cần thiết | đến hạn hôm nay | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-18-05 | SAV | Xác định mức tiết kiệm cần thiết | còn nhiều ngày | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-18-06 | SAV | Xác định mức tiết kiệm cần thiết | tiền thiếu bằng 0 | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-18-07 | SAV | Xác định mức tiết kiệm cần thiết | kết quả cần làm tròn lên | FR-SAV-10 | BR-SAV-18 | — | — | RSK-SAV-03, RSK-REL-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-01 | SAV | Đánh giá tính khả thi | Đã đạt | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-02 | SAV | Đánh giá tính khả thi | quá hạn chưa đạt | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-03 | SAV | Đánh giá tính khả thi | phân bổ vượt hạn mức | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-04 | SAV | Đánh giá tính khả thi | khả dụng âm | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-05 | SAV | Đánh giá tính khả thi | khả dụng bằng 0 | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-06 | SAV | Đánh giá tính khả thi | khả dụng dương | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-07 | SAV | Đánh giá tính khả thi | nhiều trạng thái đồng thời | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-08 | SAV | Đánh giá tính khả thi | thiếu ngân sách | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-09 | SAV | Đánh giá tính khả thi | có nhiều mục tiêu | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-19-10 | SAV | Đánh giá tính khả thi | có thu chi định kỳ | FR-SAV-11 | BR-SAV-19 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-20-01 | SAV | Cảnh báo rủi ro mục tiêu | Cảnh báo khi mục tiêu chưa đạt và quá hạn, tổng phân bổ vượt hạn mức hoặc ngân sách khả dụng còn lại âm. | FR-SAV-12 | BR-SAV-20 | — | — | RSK-SAV-04, RSK-SAV-07 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-21-01 | SAV | Điều kiện hoàn thành mục tiêu | Chưa đủ tiền | FR-SAV-14 | BR-SAV-21 | — | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-21-02 | SAV | Điều kiện hoàn thành mục tiêu | đủ tiền | FR-SAV-14 | BR-SAV-21 | — | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-21-03 | SAV | Điều kiện hoàn thành mục tiêu | mục tiêu hủy | FR-SAV-14 | BR-SAV-21 | — | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-21-04 | SAV | Điều kiện hoàn thành mục tiêu | mục tiêu hoàn thành | FR-SAV-14 | BR-SAV-21 | — | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-22-01 | SAV | Sử dụng tiền khi hoàn thành mục tiêu | Chi dưới tiền dành riêng từng nguồn | FR-SAV-14 | BR-SAV-22 | — | — | RSK-SAV-05, RSK-REL-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-22-02 | SAV | Sử dụng tiền khi hoàn thành mục tiêu | bằng tiền dành riêng | FR-SAV-14 | BR-SAV-22 | — | — | RSK-SAV-05, RSK-REL-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-22-03 | SAV | Sử dụng tiền khi hoàn thành mục tiêu | vượt tiền dành riêng | FR-SAV-14 | BR-SAV-22 | — | — | RSK-SAV-05, RSK-REL-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-23-01 | SAV | Ghi nhận chi tiêu khi hoàn thành mục tiêu | Tiền thực tế sử dụng khi hoàn thành phải được ghi nhận thành giao dịch chi tiêu tương ứng. | FR-SAV-14 | BR-SAV-23 | — | — | RSK-SAV-05, RSK-REL-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-24-01 | SAV | Hủy mục tiêu tiết kiệm | Không hủy mục tiêu đã hoàn thành | FR-SAV-09 | BR-SAV-24 | — | — | RSK-SAV-06 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-SAV-24-02 | SAV | Hủy mục tiêu tiết kiệm | khi hủy mục tiêu đang thực hiện, giải phóng tiền còn dành riêng về số dư khả dụng. | FR-SAV-09 | BR-SAV-24 | — | — | RSK-SAV-06 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-01-01 | SAV | Tên mục tiêu (name) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-01, FR-SAV-08 | — | DC-SAV-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-01-02 | SAV | Tên mục tiêu (name) | Có giá trị hợp lệ | FR-SAV-01, FR-SAV-08 | — | DC-SAV-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-01-03 | SAV | Tên mục tiêu (name) | Độ dài 99 ký tự | FR-SAV-01, FR-SAV-08 | — | DC-SAV-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-01-04 | SAV | Tên mục tiêu (name) | Độ dài 100 ký tự | FR-SAV-01, FR-SAV-08 | — | DC-SAV-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-01-05 | SAV | Tên mục tiêu (name) | Độ dài 101 ký tự | FR-SAV-01, FR-SAV-08 | — | DC-SAV-01 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-01 | SAV | Số tiền mục tiêu (target_amount) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-02 | SAV | Số tiền mục tiêu (target_amount) | Có giá trị hợp lệ | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-03 | SAV | Số tiền mục tiêu (target_amount) | Giá trị âm | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-04 | SAV | Số tiền mục tiêu (target_amount) | Bằng 0 | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-05 | SAV | Số tiền mục tiêu (target_amount) | 0.01 | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-06 | SAV | Số tiền mục tiêu (target_amount) | 9999999999999.98 | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-07 | SAV | Số tiền mục tiêu (target_amount) | 9999999999999.99 | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-08 | SAV | Số tiền mục tiêu (target_amount) | 10000000000000.00 | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-09 | SAV | Số tiền mục tiêu (target_amount) | Một chữ số thập phân | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-10 | SAV | Số tiền mục tiêu (target_amount) | Hai chữ số thập phân | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-02-11 | SAV | Số tiền mục tiêu (target_amount) | Ba chữ số thập phân | FR-SAV-01, FR-SAV-08 | — | DC-SAV-02 | — | RSK-SAV-03, RSK-SAV-04, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-03-01 | SAV | Ngày bắt đầu (start_date) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-01, FR-SAV-08 | — | DC-SAV-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-03-02 | SAV | Ngày bắt đầu (start_date) | Có giá trị hợp lệ | FR-SAV-01, FR-SAV-08 | — | DC-SAV-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-03-03 | SAV | Ngày bắt đầu (start_date) | Ngày hợp lệ | FR-SAV-01, FR-SAV-08 | — | DC-SAV-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-03-04 | SAV | Ngày bắt đầu (start_date) | Ngày không tồn tại | FR-SAV-01, FR-SAV-08 | — | DC-SAV-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-03-05 | SAV | Ngày bắt đầu (start_date) | Sai định dạng ngày | FR-SAV-01, FR-SAV-08 | — | DC-SAV-03 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-04-01 | SAV | Thời hạn (deadline) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-01, FR-SAV-08 | — | DC-SAV-04 | — | RSK-SAV-03, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-04-02 | SAV | Thời hạn (deadline) | Có giá trị hợp lệ | FR-SAV-01, FR-SAV-08 | — | DC-SAV-04 | — | RSK-SAV-03, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-04-03 | SAV | Thời hạn (deadline) | Bỏ trống trường | FR-SAV-01, FR-SAV-08 | — | DC-SAV-04 | — | RSK-SAV-03, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-04-04 | SAV | Thời hạn (deadline) | Cung cấp giá trị hợp lệ | FR-SAV-01, FR-SAV-08 | — | DC-SAV-04 | — | RSK-SAV-03, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-04-05 | SAV | Thời hạn (deadline) | Ngày kết thúc trước ngày bắt đầu | FR-SAV-01, FR-SAV-08 | — | DC-SAV-04 | — | RSK-SAV-03, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-04-06 | SAV | Thời hạn (deadline) | Bằng ngày bắt đầu | FR-SAV-01, FR-SAV-08 | — | DC-SAV-04 | — | RSK-SAV-03, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-04-07 | SAV | Thời hạn (deadline) | Sau ngày bắt đầu | FR-SAV-01, FR-SAV-08 | — | DC-SAV-04 | — | RSK-SAV-03, RSK-SAV-04 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-05-01 | SAV | Mô tả (description) | Bỏ trống trường | FR-SAV-01, FR-SAV-08 | — | DC-SAV-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-05-02 | SAV | Mô tả (description) | Cung cấp giá trị hợp lệ | FR-SAV-01, FR-SAV-08 | — | DC-SAV-05 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-01 | SAV | Nguồn đóng góp (account_id) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-02 | SAV | Nguồn đóng góp (account_id) | Có giá trị hợp lệ | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-03 | SAV | Nguồn đóng góp (account_id) | −1 | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-04 | SAV | Nguồn đóng góp (account_id) | 0 | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-05 | SAV | Nguồn đóng góp (account_id) | 1 | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-06 | SAV | Nguồn đóng góp (account_id) | Số nguyên dương khác | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-07 | SAV | Nguồn đóng góp (account_id) | Số thập phân | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-08 | SAV | Nguồn đóng góp (account_id) | Sai kiểu dữ liệu | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-09 | SAV | Nguồn đóng góp (account_id) | Tham chiếu tồn tại hợp lệ | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-06-10 | SAV | Nguồn đóng góp (account_id) | Tham chiếu không tồn tại | FR-SAV-02 | — | DC-SAV-06 | — | RSK-SAV-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-01 | SAV | Số tiền đóng góp (amount) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-02 | SAV | Số tiền đóng góp (amount) | Có giá trị hợp lệ | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-03 | SAV | Số tiền đóng góp (amount) | Giá trị âm | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-04 | SAV | Số tiền đóng góp (amount) | Bằng 0 | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-05 | SAV | Số tiền đóng góp (amount) | 0.01 | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-06 | SAV | Số tiền đóng góp (amount) | 9999999999999.98 | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-07 | SAV | Số tiền đóng góp (amount) | 9999999999999.99 | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-08 | SAV | Số tiền đóng góp (amount) | 10000000000000.00 | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-09 | SAV | Số tiền đóng góp (amount) | Một chữ số thập phân | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-10 | SAV | Số tiền đóng góp (amount) | Hai chữ số thập phân | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-07-11 | SAV | Số tiền đóng góp (amount) | Ba chữ số thập phân | FR-SAV-02 | — | DC-SAV-07 | — | RSK-SAV-01, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-08-01 | SAV | Ngày đóng góp hoặc giải phóng (contribution_date) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-02, FR-SAV-03 | — | DC-SAV-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-08-02 | SAV | Ngày đóng góp hoặc giải phóng (contribution_date) | Có giá trị hợp lệ | FR-SAV-02, FR-SAV-03 | — | DC-SAV-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-08-03 | SAV | Ngày đóng góp hoặc giải phóng (contribution_date) | Bỏ trống trường | FR-SAV-02, FR-SAV-03 | — | DC-SAV-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-08-04 | SAV | Ngày đóng góp hoặc giải phóng (contribution_date) | Cung cấp giá trị hợp lệ | FR-SAV-02, FR-SAV-03 | — | DC-SAV-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-08-05 | SAV | Ngày đóng góp hoặc giải phóng (contribution_date) | Ngày hợp lệ | FR-SAV-02, FR-SAV-03 | — | DC-SAV-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-08-06 | SAV | Ngày đóng góp hoặc giải phóng (contribution_date) | Ngày không tồn tại | FR-SAV-02, FR-SAV-03 | — | DC-SAV-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-08-07 | SAV | Ngày đóng góp hoặc giải phóng (contribution_date) | Sai định dạng ngày | FR-SAV-02, FR-SAV-03 | — | DC-SAV-08 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-09-01 | SAV | Ghi chú (note) | Bỏ trống trường | FR-SAV-02, FR-SAV-03 | — | DC-SAV-09 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-09-02 | SAV | Ghi chú (note) | Cung cấp giá trị hợp lệ | FR-SAV-02, FR-SAV-03 | — | DC-SAV-09 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-01 | SAV | Số tiền giải phóng (amount) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-02 | SAV | Số tiền giải phóng (amount) | Có giá trị hợp lệ | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-03 | SAV | Số tiền giải phóng (amount) | Giá trị âm | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-04 | SAV | Số tiền giải phóng (amount) | Bằng 0 | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-05 | SAV | Số tiền giải phóng (amount) | 0.01 | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-06 | SAV | Số tiền giải phóng (amount) | 9999999999999.98 | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-07 | SAV | Số tiền giải phóng (amount) | 9999999999999.99 | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-08 | SAV | Số tiền giải phóng (amount) | 10000000000000.00 | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-09 | SAV | Số tiền giải phóng (amount) | Một chữ số thập phân | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-10 | SAV | Số tiền giải phóng (amount) | Hai chữ số thập phân | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-10-11 | SAV | Số tiền giải phóng (amount) | Ba chữ số thập phân | FR-SAV-03 | — | DC-SAV-10 | — | RSK-SAV-02, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-11-01 | SAV | Nguồn tiền giải phóng | Không gửi trường bị cấm | FR-SAV-03 | — | DC-SAV-11 | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-11-02 | SAV | Nguồn tiền giải phóng | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-SAV-03 | — | DC-SAV-11 | — | RSK-SAV-02 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-12-01 | SAV | Số tiền tích lũy (saved_amount) | Không gửi trường bị cấm | FR-SAV-01, FR-SAV-05 | — | DC-SAV-12 | — | RSK-SAV-01, RSK-SAV-03, RSK-SAV-04, RSK-SAV-06, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-12-02 | SAV | Số tiền tích lũy (saved_amount) | Gửi trường bị cấm hoặc yêu cầu thay đổi | FR-SAV-01, FR-SAV-05 | — | DC-SAV-12 | — | RSK-SAV-01, RSK-SAV-03, RSK-SAV-04, RSK-SAV-06, RSK-REL-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-13-01 | SAV | Danh sách khoản chi (expenses) | Thiếu trường trong trường hợp bắt buộc | FR-SAV-14 | — | DC-SAV-13 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-13-02 | SAV | Danh sách khoản chi (expenses) | Có giá trị hợp lệ | FR-SAV-14 | — | DC-SAV-13 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-13-03 | SAV | Danh sách khoản chi (expenses) | Mảng rỗng | FR-SAV-14 | — | DC-SAV-13 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-13-04 | SAV | Danh sách khoản chi (expenses) | Một khoản chi | FR-SAV-14 | — | DC-SAV-13 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-13-05 | SAV | Danh sách khoản chi (expenses) | Nhiều khoản chi | FR-SAV-14 | — | DC-SAV-13 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-14-01 | SAV | Nguồn tiền khoản chi | Thiếu trường trong trường hợp bắt buộc | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-14-02 | SAV | Nguồn tiền khoản chi | Có giá trị hợp lệ | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-14-03 | SAV | Nguồn tiền khoản chi | −1 | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-14-04 | SAV | Nguồn tiền khoản chi | 0 | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-14-05 | SAV | Nguồn tiền khoản chi | 1 | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-14-06 | SAV | Nguồn tiền khoản chi | Số nguyên dương khác | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-14-07 | SAV | Nguồn tiền khoản chi | Số thập phân | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-14-08 | SAV | Nguồn tiền khoản chi | Sai kiểu dữ liệu | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-15-01 | SAV | Danh mục khoản chi | Thiếu trường trong trường hợp bắt buộc | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-15-02 | SAV | Danh mục khoản chi | Có giá trị hợp lệ | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-15-03 | SAV | Danh mục khoản chi | −1 | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-15-04 | SAV | Danh mục khoản chi | 0 | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-15-05 | SAV | Danh mục khoản chi | 1 | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-15-06 | SAV | Danh mục khoản chi | Số nguyên dương khác | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-15-07 | SAV | Danh mục khoản chi | Số thập phân | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-15-08 | SAV | Danh mục khoản chi | Sai kiểu dữ liệu | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-01 | SAV | Số tiền khoản chi | Thiếu trường trong trường hợp bắt buộc | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-02 | SAV | Số tiền khoản chi | Có giá trị hợp lệ | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-03 | SAV | Số tiền khoản chi | Giá trị âm | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-04 | SAV | Số tiền khoản chi | Bằng 0 | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-05 | SAV | Số tiền khoản chi | 0.01 | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-06 | SAV | Số tiền khoản chi | 9999999999999.98 | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-07 | SAV | Số tiền khoản chi | 9999999999999.99 | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-08 | SAV | Số tiền khoản chi | 10000000000000.00 | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-09 | SAV | Số tiền khoản chi | Một chữ số thập phân | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-10 | SAV | Số tiền khoản chi | Hai chữ số thập phân | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-16-11 | SAV | Số tiền khoản chi | Ba chữ số thập phân | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-17-01 | SAV | Ngày khoản chi | Thiếu trường trong trường hợp bắt buộc | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-17-02 | SAV | Ngày khoản chi | Có giá trị hợp lệ | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-17-03 | SAV | Ngày khoản chi | Bỏ trống trường | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-17-04 | SAV | Ngày khoản chi | Cung cấp giá trị hợp lệ | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-17-05 | SAV | Ngày khoản chi | Ngày hợp lệ | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-17-06 | SAV | Ngày khoản chi | Ngày không tồn tại | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-17-07 | SAV | Ngày khoản chi | Sai định dạng ngày | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SAV-05 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-18-01 | SAV | Ghi chú khoản chi | Bỏ trống trường | FR-SAV-14 | — | DC-SAV-18 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-SAV-18-02 | SAV | Ghi chú khoản chi | Cung cấp giá trị hợp lệ | FR-SAV-14 | — | DC-SAV-18 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |

### RPT

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-FR-RPT-01-01 | RPT | Xem tổng quan tài sản — Xem tài sản và số dư nguồn tiền | Tổng quan khớp tổng tài sản và số dư nguồn. | FR-RPT-01 | BR-RPT-01 | — | — | RSK-ACC-02, RSK-PER-01 | P1 | Hệ thống | Chức năng |
| COND-FR-RPT-02-01 | RPT | Thống kê thu nhập — Tổng hợp khoản thu theo kỳ | Tổng thu nhập đúng giao dịch thu nhập có hiệu lực trong kỳ. | FR-RPT-02 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-06 | — | — | RSK-RPT-01 | P2 | Hệ thống | Chức năng |
| COND-FR-RPT-03-01 | RPT | Thống kê chi tiêu — Tổng hợp khoản chi theo kỳ | Tổng chi tiêu đúng giao dịch chi tiêu có hiệu lực trong kỳ. | FR-RPT-03 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-05, BR-RPT-06 | — | — | RSK-RPT-01 | P2 | Hệ thống | Chức năng |
| COND-FR-RPT-04-01 | RPT | Tính dòng tiền thuần — Tính chênh lệch thu nhập và chi tiêu | Dòng tiền thuần = thu nhập − chi tiêu. | FR-RPT-04 | BR-RPT-01, BR-RPT-03, BR-RPT-06, BR-RPT-07 | — | — | RSK-RPT-01 | P2 | Hệ thống | Chức năng |
| COND-FR-RPT-05-01 | RPT | Xem biểu đồ thu chi — So sánh thu và chi theo thời gian | Biểu đồ thu chi khớp số liệu theo kỳ. | FR-RPT-05 | BR-RPT-01, BR-RPT-02, BR-RPT-03 | DC-RPT-03 | — | RSK-RPT-04 | P3 | Hệ thống | Chức năng |
| COND-FR-RPT-06-01 | RPT | Phân tích giao dịch theo danh mục — Xem cơ cấu và tỷ trọng theo danh mục | Phân tích danh mục khớp giao dịch, không cộng trùng cha con. | FR-RPT-06 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-08, BR-RPT-09 | DC-RPT-04 | — | RSK-RPT-02, RSK-RPT-04 | P2 | Hệ thống | Chức năng |
| COND-FR-RPT-08-01 | RPT | Lựa chọn kỳ báo cáo — Chọn ngày, tuần, tháng hoặc năm | Chọn kỳ ngày, tuần, tháng, năm | FR-RPT-08 | BR-RPT-01, BR-RPT-02 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | Hệ thống | Chức năng |
| COND-FR-RPT-08-02 | RPT | Lựa chọn kỳ báo cáo — Chọn ngày, tuần, tháng hoặc năm | số liệu đúng khoảng kỳ. | FR-RPT-08 | BR-RPT-01, BR-RPT-02 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | Hệ thống | Chức năng |
| COND-FR-RPT-09-01 | RPT | Xem tổng quan sử dụng ngân sách — Xem mức sử dụng hạn mức ngân sách | Tổng quan ngân sách khớp hạn mức, đã chi và tỷ lệ. | FR-RPT-09 | BR-RPT-01, BR-RPT-10 | — | — | RSK-RPT-04 | P3 | Hệ thống | Chức năng |
| COND-FR-RPT-10-01 | RPT | Xem tổng quan mục tiêu tiết kiệm — Xem tiến độ các mục tiêu | Tổng quan mục tiêu khớp tiến độ và trạng thái. | FR-RPT-10 | BR-RPT-01, BR-RPT-11 | — | — | RSK-RPT-04 | P3 | Hệ thống | Chức năng |
| COND-FR-RPT-11-01 | RPT | Xem biểu đồ tiến độ tiết kiệm — Trực quan hóa tiến độ tiết kiệm | Biểu đồ tiến độ khớp tỷ lệ từng mục tiêu. | FR-RPT-11 | BR-RPT-01, BR-RPT-11 | — | — | RSK-RPT-04 | P3 | Hệ thống | Chức năng |
| COND-BR-RPT-01-01 | RPT | Phạm vi dữ liệu báo cáo | Chỉ sử dụng dữ liệu thuộc người dùng đang tra cứu. | FR-RPT-01, FR-RPT-02, FR-RPT-03, FR-RPT-04, FR-RPT-05, FR-RPT-06, FR-RPT-08, FR-RPT-09, FR-RPT-10, FR-RPT-11 | BR-RPT-01 | — | — | RSK-RPT-01, RSK-SEC-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-02-01 | RPT | Kỳ báo cáo | Số liệu theo kỳ phải nằm trong khoảng thời gian báo cáo tương ứng. | FR-RPT-02, FR-RPT-03, FR-RPT-05, FR-RPT-06, FR-RPT-08 | BR-RPT-02 | — | — | RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-03-01 | RPT | Giao dịch được thống kê | Báo cáo thu chi thực tế chỉ dùng giao dịch có hiệu lực, không gồm giao dịch hủy hoặc tương lai chưa đến hạn. | FR-RPT-02, FR-RPT-03, FR-RPT-04, FR-RPT-05, FR-RPT-06 | BR-RPT-03 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-04-01 | RPT | Xác định tổng thu nhập | Tổng thu nhập bằng tổng giao dịch thu nhập có hiệu lực trong kỳ. | FR-RPT-02 | BR-RPT-04 | — | — | RSK-RPT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-05-01 | RPT | Xác định tổng chi tiêu | Tổng chi tiêu bằng tổng giao dịch chi tiêu có hiệu lực trong kỳ. | FR-RPT-03 | BR-RPT-05 | — | — | RSK-RPT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-06-01 | RPT | Loại trừ chuyển tiền nội bộ | Chuyển tiền nội bộ không tính vào tổng thu nhập hoặc chi tiêu. | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-06 | — | — | RSK-RPT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-07-01 | RPT | Xác định dòng tiền thuần | Dòng tiền thuần bằng tổng thu nhập trừ tổng chi tiêu trong kỳ. | FR-RPT-04 | BR-RPT-07 | — | — | RSK-RPT-01, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-08-01 | RPT | Tổng hợp theo danh mục | Chỉ giao dịch ở cha | FR-RPT-06 | BR-RPT-08 | — | — | RSK-RPT-02, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-08-02 | RPT | Tổng hợp theo danh mục | chỉ ở con | FR-RPT-06 | BR-RPT-08 | — | — | RSK-RPT-02, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-08-03 | RPT | Tổng hợp theo danh mục | giao dịch ở cả cha và con | FR-RPT-06 | BR-RPT-08 | — | — | RSK-RPT-02, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-09-01 | RPT | Tỷ trọng theo danh mục | Tỷ trọng bằng giá trị giao dịch thuộc danh mục trên tổng giao dịch cùng loại trong kỳ. | FR-RPT-06 | BR-RPT-09 | — | — | RSK-RPT-02, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-10-01 | RPT | Nhất quán số liệu ngân sách | Số liệu sử dụng ngân sách trong báo cáo phải nhất quán với nghiệp vụ quản lý ngân sách. | FR-RPT-09 | BR-RPT-10 | — | — | RSK-RPT-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-BR-RPT-11-01 | RPT | Nhất quán số liệu tiết kiệm | Số liệu tích lũy và tiến độ báo cáo phải nhất quán với nghiệp vụ quản lý mục tiêu tiết kiệm. | FR-RPT-10, FR-RPT-11 | BR-RPT-11 | — | — | RSK-RPT-04 | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-01-01 | RPT | Ngày bắt đầu (date_from) | Bỏ trống trường | FR-RPT-08 | — | DC-RPT-01 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-01-02 | RPT | Ngày bắt đầu (date_from) | Cung cấp giá trị hợp lệ | FR-RPT-08 | — | DC-RPT-01 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-01-03 | RPT | Ngày bắt đầu (date_from) | Ngày hợp lệ | FR-RPT-08 | — | DC-RPT-01 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-01-04 | RPT | Ngày bắt đầu (date_from) | Ngày không tồn tại | FR-RPT-08 | — | DC-RPT-01 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-01-05 | RPT | Ngày bắt đầu (date_from) | Sai định dạng ngày | FR-RPT-08 | — | DC-RPT-01 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-02-01 | RPT | Ngày kết thúc (date_to) | Bỏ trống trường | FR-RPT-08 | — | DC-RPT-02 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-02-02 | RPT | Ngày kết thúc (date_to) | Cung cấp giá trị hợp lệ | FR-RPT-08 | — | DC-RPT-02 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-02-03 | RPT | Ngày kết thúc (date_to) | Ngày hợp lệ | FR-RPT-08 | — | DC-RPT-02 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-02-04 | RPT | Ngày kết thúc (date_to) | Ngày không tồn tại | FR-RPT-08 | — | DC-RPT-02 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-02-05 | RPT | Ngày kết thúc (date_to) | Sai định dạng ngày | FR-RPT-08 | — | DC-RPT-02 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-02-06 | RPT | Ngày kết thúc (date_to) | Ngày kết thúc trước ngày bắt đầu | FR-RPT-08 | — | DC-RPT-02 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-02-07 | RPT | Ngày kết thúc (date_to) | Bằng ngày bắt đầu | FR-RPT-08 | — | DC-RPT-02 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-02-08 | RPT | Ngày kết thúc (date_to) | Sau ngày bắt đầu | FR-RPT-08 | — | DC-RPT-02 | — | RSK-RPT-01, RSK-RPT-03 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-03-01 | RPT | Đơn vị tổng hợp (group_by) | Giá trị day | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-03-02 | RPT | Đơn vị tổng hợp (group_by) | Giá trị month | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-03-03 | RPT | Đơn vị tổng hợp (group_by) | Giá trị year | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-03-04 | RPT | Đơn vị tổng hợp (group_by) | Giá trị ngoài tập cho phép | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03, RSK-RPT-04 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-04-01 | RPT | Loại giao dịch (type) | Giá trị INCOME | FR-RPT-06 | — | DC-RPT-04 | — | RSK-RPT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-04-02 | RPT | Loại giao dịch (type) | Giá trị EXPENSE | FR-RPT-06 | — | DC-RPT-04 | — | RSK-RPT-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-RPT-04-03 | RPT | Loại giao dịch (type) | Giá trị ngoài tập cho phép | FR-RPT-06 | — | DC-RPT-04 | — | RSK-RPT-01 | P2 | Đơn vị; Tích hợp | Chức năng |

### SEC

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-NFR-SEC-01-01 | SEC | Xác thực truy cập | 100% yêu cầu tài nguyên bảo vệ không có xác thực hợp lệ bị từ chối. | FR-AUT-05, FR-AUT-06 | — | — | NFR-SEC-01 | RSK-AUT-01, RSK-AUT-02, RSK-SEC-01 | P1 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-02-01 | SEC | Cô lập dữ liệu người dùng | Không đọc, sửa, xóa dữ liệu người dùng khác qua API. | FR-ACC-03, FR-TXN-11 | — | — | NFR-SEC-02 | RSK-SEC-01 | P1 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-03-01 | SEC | Bảo vệ mật khẩu | Mật khẩu lưu dưới dạng bcrypt, không lưu bản rõ. | FR-AUT-01, FR-AUT-12 | — | — | NFR-SEC-03 | RSK-AUT-01, RSK-SEC-02 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-04-01 | SEC | Mã hóa truyền tải | API triển khai sử dụng HTTPS/TLS hợp lệ. | FR-AUT-05 | — | — | NFR-SEC-04 | RSK-SEC-02 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-05-01 | SEC | Quản lý phiên | Token sai hoặc đã thu hồi không truy cập tài nguyên bảo vệ. | FR-AUT-11 | — | — | NFR-SEC-05 | RSK-AUT-02 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-06-01 | SEC | Kiểm tra đầu vào | Dữ liệu vi phạm DC bị từ chối, không thay đổi dữ liệu nghiệp vụ. | — | — | — | NFR-SEC-06 | RSK-ACC-04, RSK-CAT-01, RSK-CAT-02, RSK-BUD-05, RSK-SEC-03 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-07-01 | SEC | Chống SQL injection | Đầu vào thử nghiệm injection không thực thi truy vấn trái phép hoặc lộ dữ liệu. | — | — | — | NFR-SEC-07, NFR-SEC-06 | RSK-SEC-03 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-08-01 | SEC | Bảo vệ thông tin nhạy cảm | Response và lỗi không lộ mật khẩu, hash, bí mật máy chủ. | — | — | — | NFR-SEC-08, NFR-SEC-03 | RSK-SEC-02 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-09-01 | SEC | Xác thực Google | Token hợp lệ | FR-AUT-02, FR-AUT-06 | — | — | NFR-SEC-09 | RSK-AUT-03 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-09-02 | SEC | Xác thực Google | token sai | FR-AUT-02, FR-AUT-06 | — | — | NFR-SEC-09 | RSK-AUT-03 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-09-03 | SEC | Xác thực Google | token hết hạn | FR-AUT-02, FR-AUT-06 | — | — | NFR-SEC-09 | RSK-AUT-03 | P2 | Tích hợp; Hệ thống | Bảo mật |
| COND-NFR-SEC-09-04 | SEC | Xác thực Google | sai audience | FR-AUT-02, FR-AUT-06 | — | — | NFR-SEC-09 | RSK-AUT-03 | P2 | Tích hợp; Hệ thống | Bảo mật |

### PER

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-NFR-PER-01-01 | PER | Phản hồi thao tác thông thường | p95 ≤ 3 giây đầu cuối ở tải cơ sở. | FR-TXN-11 | — | — | NFR-PER-01 | RSK-PER-01 | P2 | Hệ thống | Hiệu năng |
| COND-NFR-PER-02-01 | PER | Phản hồi REST API thông thường | p95 ≤ 500 ms ở tải cơ sở. | FR-TXN-11 | — | — | NFR-PER-02 | RSK-PER-01 | P2 | Hệ thống | Hiệu năng |
| COND-NFR-PER-03-01 | PER | Tải tổng quan sau xác thực | p95 ≤ 2 giây từ xác thực thành công đến tổng quan đầy đủ. | FR-RPT-01 | — | — | NFR-PER-03 | RSK-PER-01 | P2 | Hệ thống | Hiệu năng |
| COND-NFR-PER-04-01 | PER | Làm mới số dư | ≤ 3 giây sau ghi nhận giao dịch thành công. | FR-TXN-04 | — | — | NFR-PER-04 | RSK-PER-01 | P2 | Hệ thống | Hiệu năng |
| COND-NFR-PER-05-01 | PER | Tải đồng thời | 10 người dùng đồng thời trong 5 phút, tỷ lệ lỗi ngoài dự kiến ≤ 1% | — | — | — | NFR-PER-05, NFR-REL-01 | RSK-PER-02 | P2 | Hệ thống | Hiệu năng |
| COND-NFR-PER-05-02 | PER | Tải đồng thời | không mất hoặc trùng dữ liệu. | — | — | — | NFR-PER-05, NFR-REL-01 | RSK-PER-02 | P2 | Hệ thống | Hiệu năng |
| COND-NFR-PER-06-01 | PER | Thời gian AI phân tích ảnh chuyển khoản | p95 ≤ 60 giây. | FR-TXN-07, FR-TXN-08 | — | — | NFR-PER-06 | RSK-PER-03 | P2 | Hệ thống | Hiệu năng |

### REL

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-NFR-REL-01-01 | REL | Tính nguyên tử chuyển tiền | Chuyển thành công | — | BR-TXN-12 | — | NFR-REL-01 | RSK-TXN-02, RSK-REL-01 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-01-02 | REL | Tính nguyên tử chuyển tiền | lỗi giữa cập nhật hai nguồn | — | BR-TXN-12 | — | NFR-REL-01 | RSK-TXN-02, RSK-REL-01 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-01-03 | REL | Tính nguyên tử chuyển tiền | đọc lại cả hai nguồn | — | BR-TXN-12 | — | NFR-REL-01 | RSK-TXN-02, RSK-REL-01 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-02-01 | REL | Nhất quán dữ liệu tài chính | Tạo giao dịch | FR-TXN-04, FR-BUD-06, FR-SAV-05 | — | — | NFR-REL-02 | RSK-ACC-01, RSK-ACC-02, RSK-TXN-01, RSK-TXN-03, RSK-TXN-04, RSK-TXN-05, RSK-REC-03, RSK-REC-05, RSK-BUD-01, RSK-BUD-02, RSK-BUD-04, RSK-SAV-01, RSK-SAV-02, RSK-SAV-04, RSK-SAV-05, RSK-SAV-06, RSK-RPT-01, RSK-RPT-02, RSK-RPT-03, RSK-RPT-04, RSK-REL-01 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-02-02 | REL | Nhất quán dữ liệu tài chính | sửa giao dịch | FR-TXN-04, FR-BUD-06, FR-SAV-05 | — | — | NFR-REL-02 | RSK-ACC-01, RSK-ACC-02, RSK-TXN-01, RSK-TXN-03, RSK-TXN-04, RSK-TXN-05, RSK-REC-03, RSK-REC-05, RSK-BUD-01, RSK-BUD-02, RSK-BUD-04, RSK-SAV-01, RSK-SAV-02, RSK-SAV-04, RSK-SAV-05, RSK-SAV-06, RSK-RPT-01, RSK-RPT-02, RSK-RPT-03, RSK-RPT-04, RSK-REL-01 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-02-03 | REL | Nhất quán dữ liệu tài chính | hủy giao dịch | FR-TXN-04, FR-BUD-06, FR-SAV-05 | — | — | NFR-REL-02 | RSK-ACC-01, RSK-ACC-02, RSK-TXN-01, RSK-TXN-03, RSK-TXN-04, RSK-TXN-05, RSK-REC-03, RSK-REC-05, RSK-BUD-01, RSK-BUD-02, RSK-BUD-04, RSK-SAV-01, RSK-SAV-02, RSK-SAV-04, RSK-SAV-05, RSK-SAV-06, RSK-RPT-01, RSK-RPT-02, RSK-RPT-03, RSK-RPT-04, RSK-REL-01 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-02-04 | REL | Nhất quán dữ liệu tài chính | đối chiếu số dư, ngân sách, mục tiêu và báo cáo | FR-TXN-04, FR-BUD-06, FR-SAV-05 | — | — | NFR-REL-02 | RSK-ACC-01, RSK-ACC-02, RSK-TXN-01, RSK-TXN-03, RSK-TXN-04, RSK-TXN-05, RSK-REC-03, RSK-REC-05, RSK-BUD-01, RSK-BUD-02, RSK-BUD-04, RSK-SAV-01, RSK-SAV-02, RSK-SAV-04, RSK-SAV-05, RSK-SAV-06, RSK-RPT-01, RSK-RPT-02, RSK-RPT-03, RSK-RPT-04, RSK-REL-01 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-03-01 | REL | Không ghi nhận trùng kỳ | Tạo và xác nhận lặp không sinh kỳ hoặc giao dịch trùng. | — | BR-REC-05, BR-REC-08 | — | NFR-REL-03 | RSK-REC-01, RSK-REC-02, RSK-REL-02 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-04-01 | REL | Bảo toàn lịch sử | Ngừng nguồn, danh mục hoặc ngân sách không xóa lịch sử giao dịch. | FR-ACC-07, FR-CAT-05, FR-BUD-11 | — | — | NFR-REL-04 | RSK-ACC-03, RSK-CAT-03, RSK-TXN-04, RSK-REC-04 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-05-01 | REL | Phục hồi lỗi mạng | Không báo thành công giả | FR-TXN-01 | — | — | NFR-REL-05 | RSK-REL-02 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-05-02 | REL | Phục hồi lỗi mạng | có thể thử lại và đọc trạng thái thực tế. | FR-TXN-01 | — | — | NFR-REL-05 | RSK-REL-02 | P1 | Hệ thống | Độ tin cậy |
| COND-NFR-REL-06-01 | REL | Độ chính xác tiền tệ | Tính toán khớp giá trị thập phân và quy tắc làm tròn đã đặc tả. | — | BR-BUD-12, BR-SAV-18 | — | NFR-REL-06 | RSK-ACC-01, RSK-ACC-02, RSK-TXN-01, RSK-BUD-01, RSK-BUD-02, RSK-BUD-03, RSK-SAV-01, RSK-SAV-02, RSK-SAV-03, RSK-SAV-05, RSK-RPT-01, RSK-REL-03 | P1 | Hệ thống | Độ tin cậy |

### USA

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-NFR-USA-01-01 | USA | Phản hồi trạng thái thao tác | Hiển thị trạng thái đang xử lý, thành công hoặc thất bại phù hợp. | FR-TXN-01 | — | — | NFR-USA-01 | RSK-USA-01 | P3 | Hệ thống | Khả dụng |
| COND-NFR-USA-02-01 | USA | Thông báo dữ liệu sai | Thông báo xác định trường hoặc nguyên nhân lỗi để người dùng sửa. | — | — | — | NFR-USA-02, NFR-SEC-06 | RSK-USA-01 | P3 | Hệ thống | Khả dụng |
| COND-NFR-USA-03-01 | USA | Nhất quán trình bày | Cùng giá trị tiền, ngày và trạng thái nghiệp vụ được hiển thị nhất quán giữa danh sách, chi tiết và báo cáo liên quan theo quy ước định dạng của ứng dụng | FR-RPT-01 | — | — | NFR-USA-03 | RSK-RPT-04, RSK-USA-02 | P3 | Hệ thống | Khả dụng |
| COND-NFR-USA-03-02 | USA | Nhất quán trình bày | không đổi giá trị, ngày hoặc ý nghĩa trạng thái khi chuyển màn hình. | FR-RPT-01 | — | — | NFR-USA-03 | RSK-RPT-04, RSK-USA-02 | P3 | Hệ thống | Khả dụng |
| COND-NFR-USA-04-01 | USA | Kiểm soát kết quả AI | 100% kết quả AI cần người dùng xác nhận trước ghi nhận. | — | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | Hệ thống | Khả dụng |

### COM

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-NFR-COM-01-01 | COM | Tương thích Android 7.0–16 (API 24–36) | API 24 | FR-AUT-05, FR-TXN-01 | — | — | NFR-COM-01 | RSK-COM-01 | P2 | Hệ thống | Tương thích |
| COND-NFR-COM-01-02 | COM | Tương thích Android 7.0–16 (API 24–36) | API 30 | FR-AUT-05, FR-TXN-01 | — | — | NFR-COM-01 | RSK-COM-01 | P2 | Hệ thống | Tương thích |
| COND-NFR-COM-01-03 | COM | Tương thích Android 7.0–16 (API 24–36) | API 33 | FR-AUT-05, FR-TXN-01 | — | — | NFR-COM-01 | RSK-COM-01 | P2 | Hệ thống | Tương thích |
| COND-NFR-COM-01-04 | COM | Tương thích Android 7.0–16 (API 24–36) | API 36 | FR-AUT-05, FR-TXN-01 | — | — | NFR-COM-01 | RSK-COM-01 | P2 | Hệ thống | Tương thích |
| COND-NFR-COM-01-05 | COM | Tương thích Android 7.0–16 (API 24–36) | API 23 từ chối cài đặt | FR-AUT-05, FR-TXN-01 | — | — | NFR-COM-01 | RSK-COM-01 | P2 | Hệ thống | Tương thích |
| COND-NFR-COM-02-01 | COM | Tương thích hợp đồng REST | Flutter gửi và nhận đúng hợp đồng API, xử lý lỗi hợp lệ. | FR-TXN-01 | — | — | NFR-COM-02 | RSK-COM-02 | P2 | Hệ thống | Tương thích |
| COND-DC-COM-01-01 | COM | Mã định danh tham chiếu | Tham chiếu tồn tại hợp lệ | — | — | DC-COM-01 | — | RSK-SEC-01, RSK-SEC-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-01-02 | COM | Mã định danh tham chiếu | Tham chiếu không tồn tại | — | — | DC-COM-01 | — | RSK-SEC-01, RSK-SEC-03 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-02-01 | COM | Mã người dùng (user_id) | Không gửi trường bị cấm | — | — | DC-COM-02 | — | RSK-SEC-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-02-02 | COM | Mã người dùng (user_id) | Gửi trường bị cấm hoặc yêu cầu thay đổi | — | — | DC-COM-02 | — | RSK-SEC-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-03-01 | COM | Mã đối tượng | Không gửi trường bị cấm | — | — | DC-COM-03 | — | RSK-SEC-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-03-02 | COM | Mã đối tượng | Gửi trường bị cấm hoặc yêu cầu thay đổi | — | — | DC-COM-03 | — | RSK-SEC-01 | P1 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-04-01 | COM | Số trang (page) | 0 | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-04-02 | COM | Số trang (page) | 1 | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-04-03 | COM | Số trang (page) | 2 | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-05-01 | COM | Số bản ghi (per_page) | 0 | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-05-02 | COM | Số bản ghi (per_page) | 1 | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-05-03 | COM | Số bản ghi (per_page) | 2 | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-05-04 | COM | Số bản ghi (per_page) | 99 | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-05-05 | COM | Số bản ghi (per_page) | 100 | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-05-06 | COM | Số bản ghi (per_page) | 101 | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03, RSK-PER-01 | P2 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-06-01 | COM | Trạng thái (status) | Không gửi trường bị cấm | — | — | DC-COM-06 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |
| COND-DC-COM-06-02 | COM | Trạng thái (status) | Gửi trường bị cấm hoặc yêu cầu thay đổi | — | — | DC-COM-06 | — | — | P3 | Đơn vị; Tích hợp | Chức năng |

### MAI

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-NFR-MAI-01-01 | MAI | Truy vết phiên bản | Xác định được commit, phiên bản APK và môi trường của mỗi đợt kiểm thử. | — | — | — | NFR-MAI-01, NFR-COM-01 | RSK-MAI-01 | P3 | Tích hợp | Bảo trì |
| COND-NFR-MAI-02-01 | MAI | Kiểm thử hồi quy | Bộ kiểm thử tự động chạy lại được và có kết quả lưu trữ. | — | — | — | NFR-MAI-02, NFR-REL-02 | RSK-MAI-02 | P2 | Tích hợp | Bảo trì |

### AIQ

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-NFR-AIQ-01-01 | AIQ | Độ chính xác trích xuất ảnh chuyển khoản | Độ chính xác số tiền | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-TXN-07, RSK-AIQ-01 | P2 | Hệ thống | Chất lượng AI |
| COND-NFR-AIQ-01-02 | AIQ | Độ chính xác trích xuất ảnh chuyển khoản | độ chính xác ngày | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-TXN-07, RSK-AIQ-01 | P2 | Hệ thống | Chất lượng AI |
| COND-NFR-AIQ-01-03 | AIQ | Độ chính xác trích xuất ảnh chuyển khoản | độ chính xác loại | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-TXN-07, RSK-AIQ-01 | P2 | Hệ thống | Chất lượng AI |
| COND-NFR-AIQ-01-04 | AIQ | Độ chính xác trích xuất ảnh chuyển khoản | độ chính xác nội dung | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-TXN-07, RSK-AIQ-01 | P2 | Hệ thống | Chất lượng AI |
| COND-NFR-AIQ-01-05 | AIQ | Độ chính xác trích xuất ảnh chuyển khoản | ảnh thiếu căn cứ | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-TXN-07, RSK-AIQ-01 | P2 | Hệ thống | Chất lượng AI |
| COND-NFR-AIQ-01-06 | AIQ | Độ chính xác trích xuất ảnh chuyển khoản | ảnh mờ | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-TXN-07, RSK-AIQ-01 | P2 | Hệ thống | Chất lượng AI |
| COND-NFR-AIQ-01-07 | AIQ | Độ chính xác trích xuất ảnh chuyển khoản | ảnh không liên quan | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-TXN-07, RSK-AIQ-01 | P2 | Hệ thống | Chất lượng AI |
| COND-NFR-AIQ-02-01 | AIQ | Độ chính xác phân loại danh mục | Danh mục đúng ≥ 85% trên ảnh có đủ căn cứ phân loại. | FR-TXN-08 | — | — | NFR-AIQ-02 | RSK-TXN-08, RSK-AIQ-01 | P2 | Hệ thống | Chất lượng AI |

## Đối soát

838 dòng điều kiện; 326/326 mã FR, BR, DC, NFR trong phạm vi; 56/56 mã rủi ro được liên kết trực tiếp. Đây là độ bao phủ mã, chưa chứng minh đầy đủ tình huống hoặc thực thi. Phân bổ mức và ưu tiên là dự thảo cần rà soát theo từng dòng. Các điều kiện tách từ mệnh đề nguồn cần kiểm tra lại ngữ cảnh và loại bỏ trùng lặp trước thiết kế ca.

Ngoài phạm vi: FR-AUT-03, FR-AUT-04, FR-AUT-07, FR-AUT-08, FR-ACC-09, FR-ACC-10, FR-TXN-18, FR-TXN-19, FR-TXN-20, FR-BUD-02, FR-RPT-07, BR-ACC-13, BR-TXN-21, BR-TXN-22.
