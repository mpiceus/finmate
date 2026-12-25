# FinMate — DANH SÁCH CHỨC NĂNG (FUNCTION LIST) v0.06

[Giới thiệu hệ thống](00a-system-overview.md) · [Baseline thực thi](10b-test-baselines.md). Trạng thái triển khai trong bảng không xác nhận tính năng có mặt trên mọi baseline hoặc kết quả PASS; Google FE và AI BE/FE hoãn thực thi sang BL-02.


**Dự án:** FinMate – App quản lý chi tiêu cá nhân  
**Phiên bản:** v0.06  
**Ngày cập nhật:** 22/12/2026  
**Căn cứ:** [BRS](00-brs.md), [Business List](01-business-list.md), Requirements gốc và rà soát code nhánh frontend.

## 1. Mục đích

Danh sách chức năng của FinMate được phân nhóm theo Business List, nhằm xác định phạm vi, ưu tiên, trạng thái triển khai và khả năng truy vết khi xây dựng yêu cầu và kiểm thử. Trạng thái triển khai không phải kết quả kiểm thử PASS.

## 2. Quy ước

- **Mã chức năng:** `F-[GROUP]-[NN]`; `GROUP` = AUT, ACC, CAT, TXN, REC, BUD, SAV, RPT theo Business List; `NN` là số định danh trong từng nhóm. Ví dụ `F-TXN-06` là thêm hình ảnh giao dịch. Giữ mã đã sử dụng; không cấp lại mã của các mục loại khỏi bản dự thảo.
- **Mức độ ưu tiên:** Bắt buộc (cốt lõi), Quan trọng (giá trị lớn nhưng không bắt buộc), Bổ sung (tiện ích), Mở rộng (tương lai).
- **Phạm vi:** Triển khai; Triển khai nếu khả thi (tùy nguồn lực, công nghệ, thời gian); Chưa triển khai (ngoài phạm vi phiên bản).
- **Trạng thái:** Đã hoàn thành; Hoàn thành một phần; Đang thực hiện; Chưa thực hiện. Đây là trạng thái xây dựng chức năng, không phải xác nhận chất lượng kiểm thử.
- **Đối tượng:** Người dùng hoặc Hệ thống.

## 3. Danh sách chức năng

### 3.1. Quản lý người dùng (AUT)

| ID | Phân loại chức năng | Tên chức năng | Tổng quan | ID nghiệp vụ liên quan | Đối tượng thực hiện | Mức độ ưu tiên | Phạm vi triển khai | Trạng thái thực hiện | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| F-AUT-01 | Quản lý người dùng | Đăng ký bằng email | Tạo tài khoản bằng email | B-AUT-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-AUT-02 | Quản lý người dùng | Đăng ký bằng Google | Tạo tài khoản qua Google | B-AUT-01 | Người dùng | Bổ sung | Triển khai nếu khả thi | Đã hoàn thành | — |
| F-AUT-03 | Quản lý người dùng | Đăng ký bằng Facebook | Tạo tài khoản qua Facebook | B-AUT-01 | Người dùng | Bổ sung | Triển khai nếu khả thi | Chưa thực hiện | — |
| F-AUT-04 | Quản lý người dùng | Đăng ký bằng Apple ID | Tạo tài khoản qua Apple ID | B-AUT-01 | Người dùng | Bổ sung | Triển khai nếu khả thi | Chưa thực hiện | — |
| F-AUT-05 | Quản lý người dùng | Đăng nhập bằng email | Xác thực bằng email và mật khẩu | B-AUT-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-AUT-06 | Quản lý người dùng | Đăng nhập bằng Google | Xác thực qua Google | B-AUT-02 | Người dùng | Bổ sung | Triển khai nếu khả thi | Đã hoàn thành | — |
| F-AUT-07 | Quản lý người dùng | Đăng nhập bằng Facebook | Xác thực qua Facebook | B-AUT-02 | Người dùng | Bổ sung | Triển khai nếu khả thi | Chưa thực hiện | — |
| F-AUT-08 | Quản lý người dùng | Đăng nhập bằng Apple ID | Xác thực qua Apple ID | B-AUT-02 | Người dùng | Bổ sung | Triển khai nếu khả thi | Chưa thực hiện | — |
| F-AUT-09 | Quản lý người dùng | Cập nhật thông tin cá nhân | Thay đổi hồ sơ người dùng | B-AUT-03 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-AUT-10 | Quản lý người dùng | Xem thông tin cá nhân | Tra cứu hồ sơ cá nhân | B-AUT-04 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-AUT-11 | Quản lý người dùng | Đăng xuất | Kết thúc phiên sử dụng | B-AUT-05 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-AUT-12 | Quản lý người dùng | Đổi mật khẩu | Thay đổi mật khẩu tài khoản | B-AUT-03 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |

### 3.2. Quản lý nguồn tiền (ACC)

| ID | Phân loại chức năng | Tên chức năng | Tổng quan | ID nghiệp vụ liên quan | Đối tượng thực hiện | Mức độ ưu tiên | Phạm vi triển khai | Trạng thái thực hiện | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| F-ACC-01 | Quản lý nguồn tiền | Khởi tạo nguồn tiền mặt | Tạo nguồn tiền mặt mặc định | B-ACC-01 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-ACC-02 | Quản lý nguồn tiền | Tạo nguồn tiền ngân hàng | Tạo nguồn tiền ngân hàng thường hoặc tiết kiệm | B-ACC-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-ACC-03 | Quản lý nguồn tiền | Xem danh sách nguồn tiền | Tra cứu các nguồn tiền | B-ACC-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-ACC-04 | Quản lý nguồn tiền | Xem chi tiết nguồn tiền | Tra cứu thông tin và số dư nguồn tiền | B-ACC-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-ACC-05 | Quản lý nguồn tiền | Tính tổng tài sản | Tổng hợp số dư các nguồn tiền | B-ACC-02 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-ACC-06 | Quản lý nguồn tiền | Cập nhật nguồn tiền | Thay đổi thông tin nguồn tiền | B-ACC-03 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-ACC-07 | Quản lý nguồn tiền | Ngừng sử dụng nguồn tiền | Ngừng sử dụng và giữ lịch sử | B-ACC-04 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-ACC-08 | Quản lý nguồn tiền | Khôi phục nguồn tiền | Kích hoạt lại nguồn tiền | B-ACC-04 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-ACC-09 | Quản lý nguồn tiền | Kết nối tài khoản ngân hàng | Liên kết nguồn tiền với ngân hàng | B-ACC-05 | Người dùng | Mở rộng | Chưa triển khai | Chưa thực hiện | — |
| F-ACC-10 | Quản lý nguồn tiền | Đồng bộ số dư ngân hàng | Cập nhật số dư trực tiếp từ ngân hàng | B-ACC-05 | Hệ thống | Mở rộng | Chưa triển khai | Chưa thực hiện | — |

### 3.3. Quản lý danh mục (CAT)

| ID | Phân loại chức năng | Tên chức năng | Tổng quan | ID nghiệp vụ liên quan | Đối tượng thực hiện | Mức độ ưu tiên | Phạm vi triển khai | Trạng thái thực hiện | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| F-CAT-01 | Quản lý danh mục | Khởi tạo danh mục mặc định | Cung cấp danh mục thu chi mặc định | B-CAT-01 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-CAT-02 | Quản lý danh mục | Tạo danh mục cha | Thêm danh mục cấp cha | B-CAT-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-CAT-03 | Quản lý danh mục | Tạo danh mục con | Thêm danh mục thuộc danh mục cha | B-CAT-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-CAT-04 | Quản lý danh mục | Cập nhật danh mục | Điều chỉnh tên, biểu tượng và tính chất | B-CAT-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-CAT-05 | Quản lý danh mục | Ngừng sử dụng danh mục | Ngừng dùng và giữ lịch sử | B-CAT-03 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-CAT-06 | Quản lý danh mục | Xem danh sách danh mục | Tra cứu cấu trúc danh mục | B-CAT-04 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-CAT-07 | Quản lý danh mục | Xem chi tiết danh mục | Tra cứu thông tin danh mục | B-CAT-04 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |

### 3.4. Quản lý giao dịch (TXN)

| ID | Phân loại chức năng | Tên chức năng | Tổng quan | ID nghiệp vụ liên quan | Đối tượng thực hiện | Mức độ ưu tiên | Phạm vi triển khai | Trạng thái thực hiện | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| F-TXN-01 | Quản lý giao dịch | Tạo giao dịch thu nhập | Ghi nhận khoản tiền thu | B-TXN-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-TXN-02 | Quản lý giao dịch | Tạo giao dịch chi tiêu | Ghi nhận khoản tiền chi | B-TXN-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-TXN-03 | Quản lý giao dịch | Tạo giao dịch chuyển tiền | Ghi nhận chuyển tiền giữa các nguồn | B-TXN-03 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-TXN-04 | Quản lý giao dịch | Cập nhật số dư theo giao dịch | Phản ánh tác động giao dịch đến số dư | B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-04, B-TXN-07 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-TXN-05 | Quản lý giao dịch | Bổ sung thông tin giao dịch | Thêm ghi chú và địa điểm giao dịch | B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-04 | Người dùng | Bổ sung | Triển khai nếu khả thi | Đã hoàn thành | — |
| F-TXN-06 | Quản lý giao dịch | Thêm hình ảnh giao dịch | Chụp hoặc chọn ảnh để hệ thống phân tích | B-TXN-08 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | Ảnh là đầu vào cho AI, không phải yêu cầu lưu ảnh độc lập. |
| F-TXN-07 | Quản lý giao dịch | Trích xuất thông tin giao dịch bằng AI | Nhận diện tiền, ngày, loại và nội dung từ ảnh | B-TXN-08 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-TXN-08 | Quản lý giao dịch | Tự động phân loại giao dịch bằng AI | Đề xuất danh mục từ dữ liệu được phân tích | B-TXN-08 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | Thay phương án phân loại từ khóa ban đầu bằng AI. |
| F-TXN-09 | Quản lý giao dịch | Xác nhận kết quả phân tích | Kiểm tra, chỉnh sửa và xác nhận trước khi lưu | B-TXN-08 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-TXN-10 | Quản lý giao dịch | Cập nhật giao dịch | Sửa thông tin giao dịch | B-TXN-04 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-TXN-11 | Quản lý giao dịch | Xem danh sách giao dịch | Tra cứu lịch sử giao dịch | B-TXN-05 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-TXN-12 | Quản lý giao dịch | Xem chi tiết giao dịch | Tra cứu thông tin từng giao dịch | B-TXN-05 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-TXN-13 | Quản lý giao dịch | Lọc giao dịch | Lọc theo thời gian, loại, danh mục và nguồn | B-TXN-05 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-TXN-14 | Quản lý giao dịch | Sắp xếp giao dịch | Sắp xếp theo thời gian hoặc số tiền | B-TXN-05 | Người dùng | Bổ sung | Triển khai nếu khả thi | Đã hoàn thành | — |
| F-TXN-15 | Quản lý giao dịch | Tạo giao dịch tương lai | Ghi nhận giao dịch có ngày phát sinh tương lai | B-TXN-06 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-TXN-16 | Quản lý giao dịch | Xử lý giao dịch tương lai đến hạn | Phản ánh số dư khi đến thời điểm có hiệu lực | B-TXN-06 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | Ảnh hưởng số dư theo thời điểm phát sinh, không phải xử lý lịch định kỳ. |
| F-TXN-17 | Quản lý giao dịch | Xóa giao dịch | Xóa và cập nhật lại dữ liệu tài chính | B-TXN-07 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-TXN-18 | Quản lý giao dịch | Đồng bộ giao dịch ngân hàng | Nhận giao dịch trực tiếp từ ngân hàng | B-TXN-09 | Hệ thống | Mở rộng | Chưa triển khai | Chưa thực hiện | — |
| F-TXN-19 | Quản lý giao dịch | Nhận diện giao dịch đồng bộ | Đánh dấu giao dịch có nguồn từ ngân hàng | B-TXN-09 | Hệ thống | Mở rộng | Chưa triển khai | Chưa thực hiện | — |
| F-TXN-20 | Quản lý giao dịch | Bổ sung thông tin giao dịch đồng bộ | Bổ sung danh mục, ghi chú mà giữ dữ liệu gốc | B-TXN-09 | Người dùng | Mở rộng | Chưa triển khai | Chưa thực hiện | — |

### 3.5. Quản lý giao dịch định kỳ (REC)

| ID | Phân loại chức năng | Tên chức năng | Tổng quan | ID nghiệp vụ liên quan | Đối tượng thực hiện | Mức độ ưu tiên | Phạm vi triển khai | Trạng thái thực hiện | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| F-REC-01 | Quản lý giao dịch định kỳ | Tạo lịch giao dịch định kỳ | Thiết lập giao dịch lặp theo chu kỳ | B-REC-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-REC-02 | Quản lý giao dịch định kỳ | Tự động tạo kỳ giao dịch | Sinh kỳ giao dịch chờ xử lý theo lịch | B-REC-02 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | Tạo kỳ chờ; chỉ ghi nhận giao dịch thực tế khi người dùng xác nhận. |
| F-REC-03 | Quản lý giao dịch định kỳ | Xác nhận kỳ giao dịch | Ghi nhận giao dịch thực tế sau xác nhận | B-REC-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-REC-04 | Quản lý giao dịch định kỳ | Bỏ qua kỳ giao dịch | Bỏ qua kỳ mà không ảnh hưởng kỳ sau | B-REC-02 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-REC-05 | Quản lý giao dịch định kỳ | Mở lại kỳ giao dịch | Đưa kỳ bỏ qua về trạng thái chờ | B-REC-02 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-REC-06 | Quản lý giao dịch định kỳ | Cập nhật lịch giao dịch định kỳ | Sửa thông tin lịch định kỳ | B-REC-03 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-REC-07 | Quản lý giao dịch định kỳ | Tạm dừng lịch giao dịch định kỳ | Tạm ngừng lịch lặp | B-REC-04 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-REC-08 | Quản lý giao dịch định kỳ | Tiếp tục lịch giao dịch định kỳ | Kích hoạt lại lịch đã dừng | B-REC-04 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-REC-09 | Quản lý giao dịch định kỳ | Xem danh sách lịch giao dịch định kỳ | Tra cứu các lịch lặp | B-REC-05 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-REC-10 | Quản lý giao dịch định kỳ | Xem chi tiết lịch giao dịch định kỳ | Tra cứu chu kỳ và trạng thái lịch | B-REC-05 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-REC-11 | Quản lý giao dịch định kỳ | Tra cứu các kỳ giao dịch | Theo dõi kỳ và trạng thái xử lý | B-REC-05 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-REC-12 | Quản lý giao dịch định kỳ | Dự báo giao dịch định kỳ | Dự kiến các khoản thu chi theo lịch | B-REC-05 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-REC-13 | Quản lý giao dịch định kỳ | Cảnh báo thiếu hụt số dư | Cảnh báo thiếu tiền theo dự báo | B-REC-05 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |

### 3.6. Quản lý ngân sách (BUD)

| ID | Phân loại chức năng | Tên chức năng | Tổng quan | ID nghiệp vụ liên quan | Đối tượng thực hiện | Mức độ ưu tiên | Phạm vi triển khai | Trạng thái thực hiện | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| F-BUD-01 | Quản lý ngân sách | Thiết lập ngân sách theo kỳ | Thiết lập hạn mức trong thời gian xác định | B-BUD-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-BUD-02 | Quản lý ngân sách | Thiết lập ngân sách theo danh mục | Đặt hạn mức chi tiêu riêng từng danh mục | B-BUD-01 | Người dùng | Bổ sung | Triển khai nếu khả thi | Chưa thực hiện | — |
| F-BUD-06 | Quản lý ngân sách | Tính mức sử dụng ngân sách | Tính đã chi, còn lại và tỷ lệ dùng | B-BUD-02 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-BUD-07 | Quản lý ngân sách | Xem danh sách ngân sách | Tra cứu các ngân sách | B-BUD-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-BUD-08 | Quản lý ngân sách | Xem chi tiết ngân sách | Theo dõi kỳ, hạn mức và sử dụng | B-BUD-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-BUD-09 | Quản lý ngân sách | Cảnh báo sử dụng ngân sách | Cảnh báo đạt ngưỡng hoặc vượt hạn mức | B-BUD-02 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-BUD-10 | Quản lý ngân sách | Cập nhật ngân sách | Thay đổi thông tin và hạn mức | B-BUD-03 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-BUD-11 | Quản lý ngân sách | Xóa ngân sách | Loại bỏ ngân sách không dùng | B-BUD-04 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-BUD-12 | Quản lý ngân sách | Xác định ngân sách khả dụng | Trừ phân bổ mục tiêu khỏi hạn mức khả dụng | B-BUD-05 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-BUD-13 | Quản lý ngân sách | Xác định khả năng chi tiêu mỗi ngày | Tính khả năng chi theo số ngày còn lại | B-BUD-05 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-BUD-14 | Quản lý ngân sách | Cảnh báo kế hoạch ngân sách | Báo mất cân đối chi tiêu và tích lũy | B-BUD-05 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |

### 3.7. Quản lý mục tiêu tiết kiệm (SAV)

| ID | Phân loại chức năng | Tên chức năng | Tổng quan | ID nghiệp vụ liên quan | Đối tượng thực hiện | Mức độ ưu tiên | Phạm vi triển khai | Trạng thái thực hiện | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| F-SAV-01 | Quản lý mục tiêu tiết kiệm | Tạo mục tiêu tiết kiệm | Thiết lập đích tích lũy và thời hạn | B-SAV-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-SAV-02 | Quản lý mục tiêu tiết kiệm | Ghi nhận khoản tích lũy | Phân bổ tiền vào mục tiêu | B-SAV-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-SAV-03 | Quản lý mục tiêu tiết kiệm | Giải phóng khoản tích lũy | Hoàn tiền phân bổ về số dư khả dụng | B-SAV-02 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-SAV-04 | Quản lý mục tiêu tiết kiệm | Xem lịch sử tích lũy | Tra cứu đóng góp và hoàn tiền | B-SAV-02 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-SAV-05 | Quản lý mục tiêu tiết kiệm | Tính tiến độ tiết kiệm | Tính số tiền, tỷ lệ và phần còn thiếu | B-SAV-03 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-SAV-06 | Quản lý mục tiêu tiết kiệm | Xem danh sách mục tiêu tiết kiệm | Tra cứu mục tiêu đã tạo | B-SAV-03 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-SAV-07 | Quản lý mục tiêu tiết kiệm | Xem chi tiết mục tiêu tiết kiệm | Theo dõi tiến độ và trạng thái | B-SAV-03 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-SAV-08 | Quản lý mục tiêu tiết kiệm | Cập nhật mục tiêu tiết kiệm | Sửa mục tiêu, số tiền và thời hạn | B-SAV-04 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-SAV-09 | Quản lý mục tiêu tiết kiệm | Hủy mục tiêu tiết kiệm | Kết thúc mục tiêu không tiếp tục | B-SAV-05 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-SAV-10 | Quản lý mục tiêu tiết kiệm | Xác định mức tiết kiệm cần thiết | Tính khoản cần tích lũy theo kế hoạch | B-SAV-06 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-SAV-11 | Quản lý mục tiêu tiết kiệm | Đánh giá tính khả thi của mục tiêu | Dựa trên ngân sách và tiến độ hiện tại | B-SAV-06 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-SAV-12 | Quản lý mục tiêu tiết kiệm | Cảnh báo rủi ro tiết kiệm | Cảnh báo không đạt hoặc mất cân đối | B-SAV-06 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-SAV-13 | Quản lý mục tiêu tiết kiệm | Đề xuất điều chỉnh kế hoạch tiết kiệm | Gợi ý điều chỉnh kế hoạch và thời hạn | B-SAV-06 | Hệ thống | Quan trọng | Triển khai | Hoàn thành một phần | Chưa đủ toàn bộ phương án điều chỉnh của yêu cầu gốc. |
| F-SAV-14 | Quản lý mục tiêu tiết kiệm | Hoàn thành mục tiêu tiết kiệm | Xác nhận hoàn thành khi đủ điều kiện | B-SAV-07 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |

### 3.8. Theo dõi và phân tích tài chính (RPT)

| ID | Phân loại chức năng | Tên chức năng | Tổng quan | ID nghiệp vụ liên quan | Đối tượng thực hiện | Mức độ ưu tiên | Phạm vi triển khai | Trạng thái thực hiện | Ghi chú |
|---|---|---|---|---|---|---|---|---|---|
| F-RPT-01 | Theo dõi và phân tích tài chính | Xem tổng quan tài sản | Xem tài sản và số dư nguồn tiền | B-RPT-01 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-RPT-02 | Theo dõi và phân tích tài chính | Thống kê thu nhập | Tổng hợp khoản thu theo kỳ | B-RPT-02 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-RPT-03 | Theo dõi và phân tích tài chính | Thống kê chi tiêu | Tổng hợp khoản chi theo kỳ | B-RPT-02 | Hệ thống | Bắt buộc | Triển khai | Đã hoàn thành | — |
| F-RPT-04 | Theo dõi và phân tích tài chính | Tính dòng tiền thuần | Tính chênh lệch thu nhập và chi tiêu | B-RPT-02 | Hệ thống | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-RPT-05 | Theo dõi và phân tích tài chính | Xem biểu đồ thu chi | So sánh thu và chi theo thời gian | B-RPT-02 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-RPT-06 | Theo dõi và phân tích tài chính | Phân tích giao dịch theo danh mục | Xem cơ cấu và tỷ trọng theo danh mục | B-RPT-02 | Người dùng | Bắt buộc | Triển khai | Đã hoàn thành | Trạng thái theo xác nhận của nhóm. |
| F-RPT-07 | Theo dõi và phân tích tài chính | Phân tích biến động số dư theo thời gian | Xem xu hướng số dư qua kỳ báo cáo | B-RPT-01 | Người dùng | Bổ sung | Triển khai nếu khả thi | Chưa thực hiện | — |
| F-RPT-08 | Theo dõi và phân tích tài chính | Lựa chọn kỳ báo cáo | Chọn ngày, tuần, tháng hoặc năm | B-RPT-02 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-RPT-09 | Theo dõi và phân tích tài chính | Xem tổng quan sử dụng ngân sách | Xem mức sử dụng hạn mức ngân sách | B-RPT-01 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | Trạng thái theo xác nhận của nhóm. |
| F-RPT-10 | Theo dõi và phân tích tài chính | Xem tổng quan mục tiêu tiết kiệm | Xem tiến độ các mục tiêu | B-RPT-03 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-RPT-11 | Theo dõi và phân tích tài chính | Xem biểu đồ tiến độ tiết kiệm | Trực quan hóa tiến độ tiết kiệm | B-RPT-03 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | — |
| F-RPT-12 | Theo dõi và phân tích tài chính | Xem số dư dành riêng và khả dụng | Tổng hợp số dư hiện tại | B-RPT-01 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | Backend và Android |
| F-RPT-13 | Theo dõi và phân tích tài chính | Xem giao dịch gần đây | Hiển thị tối đa năm giao dịch thực tế | B-RPT-01 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | Backend và Android |
| F-RPT-14 | Theo dõi và phân tích tài chính | Xem kỳ định kỳ trên trang chủ | Hiển thị tối đa ba kỳ hoặc dữ liệu dự báo | B-RPT-01 | Người dùng | Quan trọng | Triển khai | Đã hoàn thành | Backend và Android |
| F-RPT-15 | Theo dõi và phân tích tài chính | Thống kê dòng tiền theo nguồn | Tách thu, chi, chuyển vào và ra | B-RPT-02 | Người dùng | Quan trọng | Triển khai | Đã triển khai backend | Kiểm thử API; chưa xác nhận giao diện riêng |
| F-RPT-16 | Theo dõi và phân tích tài chính | Tổng hợp định kỳ thực tế và dự báo | Phân biệt thực tế và dự báo | B-RPT-02 | Người dùng | Quan trọng | Triển khai | Đã triển khai backend | Kiểm thử API; chưa xác nhận giao diện riêng |
| F-RPT-17 | Theo dõi và phân tích tài chính | Thống kê biến động tích lũy | Tổng hợp tích lũy theo thời gian | B-RPT-03 | Người dùng | Quan trọng | Triển khai | Đã triển khai backend | Kiểm thử API; chưa xác nhận giao diện riêng |
| F-RPT-18 | Theo dõi và phân tích tài chính | Tổng hợp cảnh báo tài chính | Tổng hợp cảnh báo theo nhóm | B-RPT-01 | Người dùng | Quan trọng | Triển khai | Đã triển khai backend | Kiểm thử API; chưa xác nhận giao diện riêng |

## 4. Tổng hợp tình trạng thực hiện

| Nhóm | Tổng số | Đã hoàn thành | Hoàn thành một phần | Chưa thực hiện |
|---|---:|---:|---:|---:|
| AUT | 12 | 8 | 0 | 4 |
| ACC | 10 | 8 | 0 | 2 |
| CAT | 7 | 7 | 0 | 0 |
| TXN | 20 | 17 | 0 | 3 |
| REC | 13 | 13 | 0 | 0 |
| BUD | 11 | 10 | 0 | 1 |
| SAV | 14 | 13 | 1 | 0 |
| RPT | 11 | 10 | 0 | 1 |
| **Tổng cộng** | **98** | **86** | **1** | **11** |

Đăng nhập Google và phân tích ảnh bằng AI đã triển khai. Đồng bộ ngân hàng thuộc phạm vi mở rộng chưa thực hiện. Các chức năng đã triển khai vẫn cần được kiểm thử thực tế trên Android.
