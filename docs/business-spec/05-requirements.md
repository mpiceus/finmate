# FinMate — Yêu cầu hệ thống v0.06

[Giới thiệu hệ thống](00a-system-overview.md) · [Baseline thực thi](10b-test-baselines.md). Trạng thái triển khai trong bảng không xác nhận tính năng có mặt trên mọi baseline hoặc kết quả PASS; Google FE và AI BE/FE hoãn thực thi sang BL-02.


[Chỉ mục](README.md) · [Chức năng](02-function-list.md) · [Quy tắc nghiệp vụ](03-business-rules.md) · [Ràng buộc dữ liệu](04-data-constraints.md)

## 1. Quy ước

FR-[GROUP]-[NN] giữ nguyên nhóm và số của Function List; NFR-[GROUP]-[NN] phân nhóm chất lượng SEC (bảo mật), PER (hiệu năng), REL (độ tin cậy), USA (khả dụng), COM (tương thích), MAI (bảo trì), AIQ (chất lượng AI). Bắt buộc: điều kiện chấp nhận cốt lõi; Quan trọng: giá trị lớn, chỉ hoãn khi được thống nhất; Bổ sung: tiện ích; Mở rộng: ngoài phạm vi phiên bản. Trạng thái kiểm thử chưa đánh giá, độc lập với trạng thái triển khai. BR và DC được đặc tả trong các tài liệu liên kết.

## 2. Yêu cầu chức năng

### Quản lý người dùng (AUT)

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái triển khai |
|---|---|---|---|---|---|---|
| FR-AUT-01 | Đăng ký bằng email — Tạo tài khoản bằng email | Bắt buộc | Tạo tài khoản email hợp lệ; email trùng hoặc dữ liệu sai bị từ chối. | F-AUT-01, B-AUT-01, BR-AUT-01, DC-AUT-01, DC-AUT-02, DC-AUT-03, DC-AUT-04, DC-AUT-05, DC-AUT-06 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-AUT-02 | Đăng ký bằng Google — Tạo tài khoản qua Google | Bổ sung | Google token hợp lệ tạo tài khoản duy nhất; token sai bị từ chối. | F-AUT-02, B-AUT-01, BR-AUT-01, DC-AUT-11 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-AUT-03 | Đăng ký bằng Facebook — Tạo tài khoản qua Facebook | Bổ sung | Tài khoản Facebook hợp lệ tạo tài khoản duy nhất. | F-AUT-03, B-AUT-01 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-AUT-04 | Đăng ký bằng Apple ID — Tạo tài khoản qua Apple ID | Bổ sung | Apple ID hợp lệ tạo tài khoản duy nhất. | F-AUT-04, B-AUT-01 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-AUT-05 | Đăng nhập bằng email — Xác thực bằng email và mật khẩu | Bắt buộc | Thông tin đúng tạo phiên; thông tin sai không tạo phiên. | F-AUT-05, B-AUT-02, BR-AUT-02, DC-AUT-02, DC-AUT-04, DC-AUT-07 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-AUT-06 | Đăng nhập bằng Google — Xác thực qua Google | Bổ sung | Google token hợp lệ tạo phiên đúng người dùng; token sai bị từ chối. | F-AUT-06, B-AUT-02, BR-AUT-02, DC-AUT-11 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-AUT-07 | Đăng nhập bằng Facebook — Xác thực qua Facebook | Bổ sung | Facebook hợp lệ tạo phiên đúng người dùng. | F-AUT-07, B-AUT-02 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-AUT-08 | Đăng nhập bằng Apple ID — Xác thực qua Apple ID | Bổ sung | Apple ID hợp lệ tạo phiên đúng người dùng. | F-AUT-08, B-AUT-02 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-AUT-09 | Cập nhật thông tin cá nhân — Thay đổi hồ sơ người dùng | Quan trọng | Thông tin hợp lệ được cập nhật và đọc lại; email không đổi. | F-AUT-09, B-AUT-03, BR-AUT-04, DC-AUT-01, DC-AUT-10 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-AUT-10 | Xem thông tin cá nhân — Tra cứu hồ sơ cá nhân | Quan trọng | Hiển thị đúng hồ sơ của người đang đăng nhập. | F-AUT-10, B-AUT-04 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-AUT-11 | Đăng xuất — Kết thúc phiên sử dụng | Bắt buộc | Phiên đã đăng xuất không truy cập được tài nguyên bảo vệ. | F-AUT-11, B-AUT-05, BR-AUT-06 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-AUT-12 | Đổi mật khẩu — Thay đổi mật khẩu tài khoản | Quan trọng | Mật khẩu hiện tại đúng và mật khẩu mới hợp lệ được chấp nhận; mật khẩu cũ không đăng nhập được. | F-AUT-12, B-AUT-03, BR-AUT-05, DC-AUT-06, DC-AUT-08, DC-AUT-09 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |

### Quản lý nguồn tiền (ACC)

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái triển khai |
|---|---|---|---|---|---|---|
| FR-ACC-01 | Khởi tạo nguồn tiền mặt — Tạo nguồn tiền mặt mặc định | Bắt buộc | Mỗi người dùng có đúng một nguồn tiền mặt mặc định. | F-ACC-01, B-ACC-01, BR-ACC-01, BR-ACC-02, DC-ACC-02 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-ACC-02 | Tạo nguồn tiền ngân hàng — Tạo nguồn tiền ngân hàng thường hoặc tiết kiệm | Bắt buộc | Tạo được nguồn ngân hàng thường hoặc tiết kiệm; từ chối trùng ngân hàng và số tài khoản cùng người dùng. | F-ACC-02, B-ACC-01, BR-ACC-02, BR-ACC-03, BR-ACC-04, DC-ACC-01, DC-ACC-02, DC-ACC-03, DC-ACC-04, DC-ACC-05, DC-ACC-06, DC-ACC-07 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-ACC-03 | Xem danh sách nguồn tiền — Tra cứu các nguồn tiền | Bắt buộc | Danh sách chỉ chứa nguồn của người dùng. | F-ACC-03, B-ACC-02, BR-ACC-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-ACC-04 | Xem chi tiết nguồn tiền — Tra cứu thông tin và số dư nguồn tiền | Bắt buộc | Chi tiết và số dư khớp nguồn được chọn. | F-ACC-04, B-ACC-02, BR-ACC-05, BR-ACC-12 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-ACC-05 | Tính tổng tài sản — Tổng hợp số dư các nguồn tiền | Bắt buộc | Tổng tài sản bằng tổng số dư các nguồn thuộc phạm vi tính. | F-ACC-05, B-ACC-02, BR-ACC-06, BR-TXN-11, BR-SAV-09 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-ACC-06 | Cập nhật nguồn tiền — Thay đổi thông tin nguồn tiền | Bắt buộc | Thông tin hợp lệ được cập nhật; loại nguồn không đổi. | F-ACC-06, B-ACC-03, BR-ACC-03, BR-ACC-04, BR-ACC-07, BR-ACC-08, DC-ACC-01, DC-ACC-03, DC-ACC-04, DC-ACC-05, DC-ACC-06, DC-ACC-07, DC-ACC-08 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-ACC-07 | Ngừng sử dụng nguồn tiền — Ngừng sử dụng và giữ lịch sử | Quan trọng | Nguồn ngừng hoạt động không dùng cho giao dịch mới; lịch sử giữ nguyên. | F-ACC-07, B-ACC-04, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-ACC-08 | Khôi phục nguồn tiền — Kích hoạt lại nguồn tiền | Quan trọng | Nguồn được kích hoạt lại và dùng được. | F-ACC-08, B-ACC-04, BR-ACC-10, DC-ACC-09 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-ACC-09 | Kết nối tài khoản ngân hàng — Liên kết nguồn tiền với ngân hàng | Mở rộng | Liên kết đúng tài khoản ngân hàng được người dùng cho phép. | F-ACC-09, B-ACC-05, BR-ACC-13 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-ACC-10 | Đồng bộ số dư ngân hàng — Cập nhật số dư trực tiếp từ ngân hàng | Mở rộng | Số dư đồng bộ khớp dữ liệu ngân hàng. | F-ACC-10, B-ACC-05, BR-ACC-13 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |

### Quản lý danh mục (CAT)

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái triển khai |
|---|---|---|---|---|---|---|
| FR-CAT-01 | Khởi tạo danh mục mặc định — Cung cấp danh mục thu chi mặc định | Bắt buộc | Danh mục mặc định được tạo cho người dùng. | F-CAT-01, B-CAT-01, BR-CAT-01 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-CAT-02 | Tạo danh mục cha — Thêm danh mục cấp cha | Bắt buộc | Danh mục cha hợp lệ được tạo đúng loại. | F-CAT-02, B-CAT-01, BR-CAT-02, BR-CAT-05, DC-CAT-01, DC-CAT-02, DC-CAT-03, DC-CAT-04, DC-CAT-07 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-CAT-03 | Tạo danh mục con — Thêm danh mục thuộc danh mục cha | Bắt buộc | Danh mục con thuộc cha cùng người dùng và cùng loại. | F-CAT-03, B-CAT-01, BR-CAT-02, BR-CAT-03, BR-CAT-04, BR-CAT-09, BR-CAT-05, DC-CAT-01, DC-CAT-02, DC-CAT-03, DC-CAT-04, DC-CAT-05, DC-CAT-06, DC-CAT-07 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-CAT-04 | Cập nhật danh mục — Điều chỉnh tên, biểu tượng và tính chất | Bắt buộc | Tên, biểu tượng và tính chất hợp lệ được cập nhật; loại không đổi. | F-CAT-04, B-CAT-02, BR-CAT-03, BR-CAT-04, BR-CAT-09, BR-CAT-05, BR-CAT-08, DC-CAT-01, DC-CAT-03, DC-CAT-04, DC-CAT-05, DC-CAT-06, DC-CAT-07, DC-CAT-08 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-CAT-05 | Ngừng sử dụng danh mục — Ngừng dùng và giữ lịch sử | Bắt buộc | Danh mục ngừng sử dụng không chọn cho giao dịch mới; lịch sử giữ nguyên. | F-CAT-05, B-CAT-03, BR-CAT-06, BR-CAT-07, DC-CAT-09 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-CAT-06 | Xem danh sách danh mục — Tra cứu cấu trúc danh mục | Bắt buộc | Danh sách thể hiện đúng cấu trúc cha con và loại. | F-CAT-06, B-CAT-04 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-CAT-07 | Xem chi tiết danh mục — Tra cứu thông tin danh mục | Quan trọng | Chi tiết khớp danh mục được chọn. | F-CAT-07, B-CAT-04 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |

### Quản lý giao dịch (TXN)

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái triển khai |
|---|---|---|---|---|---|---|
| FR-TXN-01 | Tạo giao dịch thu nhập — Ghi nhận khoản tiền thu | Bắt buộc | Thu nhập hợp lệ được lưu; số dư tăng đúng số tiền khi có hiệu lực. | F-TXN-01, B-TXN-01, BR-ACC-10, BR-CAT-06, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-04, BR-TXN-06, BR-TXN-25, DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-05, DC-TXN-06 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-02 | Tạo giao dịch chi tiêu — Ghi nhận khoản tiền chi | Bắt buộc | Chi tiêu hợp lệ được lưu; số dư giảm đúng số tiền khi có hiệu lực. | F-TXN-02, B-TXN-02, BR-ACC-10, BR-CAT-06, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-05, BR-TXN-07, BR-TXN-25, DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-05, DC-TXN-06 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-03 | Tạo giao dịch chuyển tiền — Ghi nhận chuyển tiền giữa các nguồn | Bắt buộc | Nguồn đi giảm, nguồn đến tăng cùng số tiền khi có hiệu lực; tổng tài sản không đổi. Chuyển vượt số dư bị từ chối, không tạo giao dịch có hiệu lực và không đổi số dư. | F-TXN-03, B-TXN-03, BR-ACC-10, BR-TXN-01, BR-TXN-02, BR-TXN-03, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, BR-TXN-25, DC-TXN-01, DC-TXN-02, DC-TXN-03, DC-TXN-04, DC-TXN-07, DC-TXN-08 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-04 | Cập nhật số dư theo giao dịch — Phản ánh tác động giao dịch đến số dư | Bắt buộc | Số dư phản ánh đúng giao dịch có hiệu lực khi tạo, sửa, hủy hoặc đến hạn. | F-TXN-04, B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-04, B-TXN-07, BR-ACC-05, BR-TXN-06, BR-TXN-07, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-13, BR-TXN-15, BR-TXN-16 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-05 | Bổ sung thông tin giao dịch — Thêm ghi chú và địa điểm giao dịch | Bổ sung | Ghi chú và địa điểm hợp lệ được lưu và đọc lại. | F-TXN-05, B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-04, DC-TXN-09, DC-TXN-10 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-06 | Thêm hình ảnh giao dịch — Chụp hoặc chọn ảnh để hệ thống phân tích | Quan trọng | Chụp hoặc chọn ảnh chuyển khoản hợp lệ để phân tích; ảnh lỗi được xử lý không crash. | F-TXN-06, B-TXN-08, BR-TXN-18, DC-TXN-11, DC-TXN-12, DC-TXN-13 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-07 | Trích xuất thông tin giao dịch bằng AI — Nhận diện tiền, ngày, loại và nội dung từ ảnh | Quan trọng | Trích xuất số tiền, ngày, loại và nội dung từ ảnh chuyển khoản; trường thiếu không được coi là chắc chắn; đạt NFR-AIQ-01. | F-TXN-07, B-TXN-08, BR-TXN-18, DC-TXN-11, DC-TXN-12, DC-TXN-13 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-08 | Tự động phân loại giao dịch bằng AI — Đề xuất danh mục từ dữ liệu được phân tích | Quan trọng | Đề xuất danh mục khả dụng phù hợp loại giao dịch; đạt NFR-AIQ-02. | F-TXN-08, B-TXN-08, BR-TXN-18, BR-TXN-19 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-09 | Xác nhận kết quả phân tích — Kiểm tra, chỉnh sửa và xác nhận trước khi lưu | Quan trọng | Người dùng kiểm tra, sửa và xác nhận trước khi lưu; chưa xác nhận không đổi dữ liệu tài chính. | F-TXN-09, B-TXN-08, BR-TXN-18, BR-TXN-19 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-10 | Cập nhật giao dịch — Sửa thông tin giao dịch | Bắt buộc | Sửa dữ liệu hợp lệ và thay tác động tài chính cũ bằng mới; loại không đổi. | F-TXN-10, B-TXN-04, BR-TXN-02, BR-TXN-04, BR-TXN-05, BR-TXN-08, BR-TXN-09, BR-TXN-15, BR-TXN-17, BR-TXN-20, BR-TXN-23, BR-TXN-24, BR-TXN-25, DC-TXN-01, DC-TXN-03, DC-TXN-06, DC-TXN-08, DC-TXN-19 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-11 | Xem danh sách giao dịch — Tra cứu lịch sử giao dịch | Bắt buộc | Danh sách hiển thị đúng giao dịch thuộc người dùng. | F-TXN-11, B-TXN-05, DC-COM-04, DC-COM-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-12 | Xem chi tiết giao dịch — Tra cứu thông tin từng giao dịch | Bắt buộc | Chi tiết khớp giao dịch được chọn. | F-TXN-12, B-TXN-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-13 | Lọc giao dịch — Lọc theo thời gian, loại, danh mục và nguồn | Quan trọng | Kết quả thỏa điều kiện lọc thời gian, loại, danh mục, nguồn. | F-TXN-13, B-TXN-05, DC-TXN-14, DC-TXN-15, DC-TXN-16 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-14 | Sắp xếp giao dịch — Sắp xếp theo thời gian hoặc số tiền | Bổ sung | Kết quả đúng thứ tự ngày hoặc số tiền đã chọn. | F-TXN-14, B-TXN-05, DC-TXN-17, DC-TXN-18 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-15 | Tạo giao dịch tương lai — Ghi nhận giao dịch có ngày phát sinh tương lai | Quan trọng | Giao dịch tương lai được lưu nhưng chưa đổi số dư. | F-TXN-15, B-TXN-06, BR-TXN-13, BR-TXN-14, BR-TXN-25, DC-TXN-04 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-16 | Xử lý giao dịch tương lai đến hạn — Phản ánh số dư khi đến thời điểm có hiệu lực | Quan trọng | Giao dịch đến hạn được tính vào số dư đúng một lần. | F-TXN-16, B-TXN-06, BR-TXN-13, BR-TXN-14, BR-TXN-24 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-17 | Xóa giao dịch — Xóa và cập nhật lại dữ liệu tài chính | Bắt buộc | Giao dịch hủy không còn tính vào số dư, ngân sách và báo cáo. | F-TXN-17, B-TXN-07, BR-TXN-16, BR-TXN-17, BR-TXN-20, BR-REC-14 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-TXN-18 | Đồng bộ giao dịch ngân hàng — Nhận giao dịch trực tiếp từ ngân hàng | Mở rộng | Giao dịch đồng bộ khớp dữ liệu ngân hàng, không trùng. | F-TXN-18, B-TXN-09, BR-TXN-21 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-TXN-19 | Nhận diện giao dịch đồng bộ — Đánh dấu giao dịch có nguồn từ ngân hàng | Mở rộng | Giao dịch đồng bộ được phân biệt với nhập thủ công. | F-TXN-19, B-TXN-09, BR-TXN-21 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-TXN-20 | Bổ sung thông tin giao dịch đồng bộ — Bổ sung danh mục, ghi chú mà giữ dữ liệu gốc | Mở rộng | Cho phép bổ sung thông tin hợp lệ nhưng không sửa dữ liệu gốc. | F-TXN-20, B-TXN-09, BR-TXN-22 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |

### Quản lý giao dịch định kỳ (REC)

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái triển khai |
|---|---|---|---|---|---|---|
| FR-REC-01 | Tạo lịch giao dịch định kỳ — Thiết lập giao dịch lặp theo chu kỳ | Bắt buộc | Tạo lịch thu nhập hoặc chi tiêu theo ngày, tuần, tháng, năm; có hoặc không có ngày kết thúc hợp lệ. | F-REC-01, B-REC-01, BR-ACC-10, BR-REC-01, BR-REC-02, BR-REC-03, BR-REC-04, DC-REC-01, DC-REC-02, DC-REC-03, DC-REC-04, DC-REC-05, DC-REC-06, DC-REC-07, DC-REC-08 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-02 | Tự động tạo kỳ giao dịch — Sinh kỳ giao dịch chờ xử lý theo lịch | Bắt buộc | Mỗi lịch sinh đúng một kỳ chờ mỗi ngày đến hạn; chưa đổi số dư. | F-REC-02, B-REC-02, BR-REC-05, BR-REC-06, BR-REC-17 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-03 | Xác nhận kỳ giao dịch — Ghi nhận giao dịch thực tế sau xác nhận | Bắt buộc | Xác nhận kỳ hợp lệ tạo đúng một giao dịch thực tế. | F-REC-03, B-REC-02, BR-REC-07, BR-REC-08, BR-REC-14, BR-TXN-25, DC-REC-03, DC-REC-09, DC-REC-10, DC-REC-11 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-04 | Bỏ qua kỳ giao dịch — Bỏ qua kỳ mà không ảnh hưởng kỳ sau | Quan trọng | Kỳ bỏ qua không tạo giao dịch và không ảnh hưởng kỳ sau. | F-REC-04, B-REC-02, BR-REC-09 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-05 | Mở lại kỳ giao dịch — Đưa kỳ bỏ qua về trạng thái chờ | Quan trọng | Kỳ bỏ qua trở về chờ; không mở lại kỳ đã xác nhận. | F-REC-05, B-REC-02, BR-REC-10 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-06 | Cập nhật lịch giao dịch định kỳ — Sửa thông tin lịch định kỳ | Bắt buộc | Lịch mới áp dụng cho kỳ tương lai chưa xử lý; lịch sử giữ nguyên. | F-REC-06, B-REC-03, BR-REC-01, BR-REC-02, BR-REC-04, BR-REC-11, BR-REC-16, DC-REC-01, DC-REC-03, DC-REC-04, DC-REC-05, DC-REC-06, DC-REC-07, DC-REC-08, DC-REC-12 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-07 | Tạm dừng lịch giao dịch định kỳ — Tạm ngừng lịch lặp | Bắt buộc | Lịch tạm dừng không tạo kỳ mới. | F-REC-07, B-REC-04, BR-REC-12, BR-REC-13 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-08 | Tiếp tục lịch giao dịch định kỳ — Kích hoạt lại lịch đã dừng | Quan trọng | Lịch tạm dừng được tiếp tục đúng chu kỳ. | F-REC-08, B-REC-04, BR-REC-13 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-09 | Xem danh sách lịch giao dịch định kỳ — Tra cứu các lịch lặp | Bắt buộc | Danh sách chỉ chứa lịch của người dùng. | F-REC-09, B-REC-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-10 | Xem chi tiết lịch giao dịch định kỳ — Tra cứu chu kỳ và trạng thái lịch | Bắt buộc | Chi tiết đúng chu kỳ, thời hạn và trạng thái. | F-REC-10, B-REC-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-11 | Tra cứu các kỳ giao dịch — Theo dõi kỳ và trạng thái xử lý | Bắt buộc | Danh sách kỳ khớp lịch và trạng thái xử lý. | F-REC-11, B-REC-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-12 | Dự báo giao dịch định kỳ — Dự kiến các khoản thu chi theo lịch | Quan trọng | Dự báo phản ánh thu chi định kỳ dự kiến, không đổi số dư thực tế. | F-REC-12, B-REC-05, BR-REC-15, BR-REC-18 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-REC-13 | Cảnh báo thiếu hụt số dư — Cảnh báo thiếu tiền theo dự báo | Quan trọng | Cảnh báo khi dự báo cho thấy thiếu hụt số dư. | F-REC-13, B-REC-05, BR-REC-15, BR-REC-18 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |

### Quản lý ngân sách (BUD)

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái triển khai |
|---|---|---|---|---|---|---|
| FR-BUD-01 | Thiết lập ngân sách theo kỳ — Thiết lập hạn mức trong thời gian xác định | Bắt buộc | Tạo ngân sách hạn mức dương, kỳ hợp lệ không chồng lấn ngân sách hoạt động. | F-BUD-01, B-BUD-01, BR-BUD-01, BR-BUD-02, BR-BUD-03, BR-BUD-15, DC-BUD-01, DC-BUD-02, DC-BUD-03, DC-BUD-04, DC-BUD-05, DC-BUD-06 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-BUD-02 | Thiết lập ngân sách theo danh mục — Đặt hạn mức chi tiêu riêng từng danh mục | Bổ sung | Tạo hạn mức riêng theo danh mục; chỉ chi tiêu thuộc danh mục được tính. | F-BUD-02, B-BUD-01 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-BUD-06 | Tính mức sử dụng ngân sách — Tính đã chi, còn lại và tỷ lệ dùng | Bắt buộc | Đã chi bằng tổng chi tiêu thực tế trong kỳ; còn lại = hạn mức − đã chi; tỷ lệ = đã chi / hạn mức × 100%. | F-BUD-06, B-BUD-02, BR-BUD-04, BR-BUD-05, BR-BUD-06, BR-BUD-07, BR-BUD-09, DC-BUD-06 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-BUD-07 | Xem danh sách ngân sách — Tra cứu các ngân sách | Bắt buộc | Danh sách đúng ngân sách của người dùng. | F-BUD-07, B-BUD-02 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-BUD-08 | Xem chi tiết ngân sách — Theo dõi kỳ, hạn mức và sử dụng | Bắt buộc | Chi tiết đúng hạn mức, kỳ, đã chi, còn lại và tỷ lệ. | F-BUD-08, B-BUD-02, BR-BUD-06, BR-BUD-07 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-BUD-09 | Cảnh báo sử dụng ngân sách — Cảnh báo đạt ngưỡng hoặc vượt hạn mức | Quan trọng | Cảnh báo khi đạt ngưỡng hoặc đạt/vượt 100% hạn mức. | F-BUD-09, B-BUD-02, BR-BUD-08, BR-BUD-15, DC-BUD-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-BUD-10 | Cập nhật ngân sách — Thay đổi thông tin và hạn mức | Bắt buộc | Thông tin hợp lệ được cập nhật kể cả kỳ đã hết; không chồng lấn kỳ hoạt động; dữ liệu tài chính thực tế không đổi. | F-BUD-10, B-BUD-03, BR-BUD-01, BR-BUD-02, BR-BUD-03, BR-BUD-19, BR-BUD-20, BR-BUD-21, DC-BUD-01, DC-BUD-02, DC-BUD-03, DC-BUD-04, DC-BUD-05, DC-BUD-07 | Function List; Requirements gốc và phạm vi đã thống nhất | Cần xác minh bổ sung |
| FR-BUD-11 | Xóa ngân sách — Loại bỏ ngân sách không dùng | Bắt buộc | Ngân sách chuyển sang INACTIVE, vẫn tra cứu được tổng hợp lịch sử; giao dịch và số dư giữ nguyên. | F-BUD-11, B-BUD-04, BR-BUD-14 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-BUD-12 | Xác định ngân sách khả dụng — Trừ phân bổ mục tiêu khỏi hạn mức khả dụng | Quan trọng | Hạn mức khả dụng = hạn mức − phân bổ tiết kiệm; còn lại khả dụng = hạn mức khả dụng − chi thực tế. Khi sửa kỳ, phân bổ và snapshot nhất quán với kỳ mới; ngày tham chiếu cho kỳ quá khứ chưa chốt. | F-BUD-12, B-BUD-05, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18, BR-BUD-20 | Function List; Requirements gốc và phạm vi đã thống nhất | Cần xác minh bổ sung |
| FR-BUD-13 | Xác định khả năng chi tiêu mỗi ngày — Tính khả năng chi theo số ngày còn lại | Quan trọng | Khả năng chi mỗi ngày = (hạn mức − phân bổ tiết kiệm − chi thực tế) / số ngày còn lại, tính cả ngày cuối và từ max(hôm nay, ngày bắt đầu), múi giờ Asia/Ho_Chi_Minh; làm tròn 2 chữ số, nửa đơn vị ra xa 0; hết kỳ trả null, giá trị âm giữ nguyên và cảnh báo. | F-BUD-13, B-BUD-05, BR-BUD-12 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-BUD-14 | Cảnh báo kế hoạch ngân sách — Báo mất cân đối chi tiêu và tích lũy | Quan trọng | Cảnh báo khi tổng phân bổ vượt hạn mức, khả dụng còn lại âm hoặc khả năng chi ngày âm. | F-BUD-14, B-BUD-05, BR-BUD-13 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |

### Quản lý mục tiêu tiết kiệm (SAV)

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái triển khai |
|---|---|---|---|---|---|---|
| FR-SAV-01 | Tạo mục tiêu tiết kiệm — Thiết lập đích tích lũy và thời hạn | Bắt buộc | Tạo mục tiêu số tiền dương, có hoặc không có hạn hợp lệ. | F-SAV-01, B-SAV-01, BR-SAV-01, BR-SAV-02, BR-SAV-03, BR-SAV-34, DC-SAV-01, DC-SAV-02, DC-SAV-03, DC-SAV-04, DC-SAV-05, DC-SAV-12 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-02 | Ghi nhận khoản tích lũy — Phân bổ tiền vào mục tiêu | Bắt buộc | Đóng góp không vượt số dư khả dụng và mục tiêu; tăng tiền dành riêng, không tăng chi tiêu. | F-SAV-02, B-SAV-02, BR-ACC-10, BR-ACC-12, BR-SAV-04, BR-SAV-05, BR-SAV-06, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-30, BR-SAV-32, BR-SAV-33, DC-SAV-06, DC-SAV-07, DC-SAV-08, DC-SAV-09 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-03 | Giải phóng khoản tích lũy — Hoàn tiền phân bổ về số dư khả dụng | Quan trọng | Giải phóng không vượt khoản dành riêng; tăng khả dụng, không tăng thu nhập. | F-SAV-03, B-SAV-02, BR-ACC-12, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-30, BR-SAV-31, BR-SAV-32, BR-SAV-35, DC-SAV-08, DC-SAV-09, DC-SAV-10, DC-SAV-11 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-04 | Xem lịch sử tích lũy — Tra cứu đóng góp và hoàn tiền | Quan trọng | Lịch sử hiển thị đúng đóng góp và giải phóng. | F-SAV-04, B-SAV-02, BR-SAV-31 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-05 | Tính tiến độ tiết kiệm — Tính số tiền, tỷ lệ và phần còn thiếu | Bắt buộc | Tích lũy = đóng góp − giải phóng; còn thiếu = max(mục tiêu − tích lũy, 0); tiến độ đúng tỷ lệ. | F-SAV-05, B-SAV-03, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-06 | Xem danh sách mục tiêu tiết kiệm — Tra cứu mục tiêu đã tạo | Bắt buộc | Danh sách đúng mục tiêu của người dùng. | F-SAV-06, B-SAV-03 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-07 | Xem chi tiết mục tiêu tiết kiệm — Theo dõi tiến độ và trạng thái | Bắt buộc | Chi tiết đúng số tiền, tiến độ, thời hạn và trạng thái. | F-SAV-07, B-SAV-03, BR-SAV-03 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-08 | Cập nhật mục tiêu tiết kiệm — Sửa mục tiêu, số tiền và thời hạn | Bắt buộc | Chỉ sửa mục tiêu đang thực hiện; mục tiêu mới không thấp hơn tích lũy. | F-SAV-08, B-SAV-04, BR-SAV-01, BR-SAV-02, BR-SAV-16, BR-SAV-17, BR-SAV-34, DC-SAV-01, DC-SAV-02, DC-SAV-03, DC-SAV-04, DC-SAV-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-09 | Hủy mục tiêu tiết kiệm — Kết thúc mục tiêu không tiếp tục | Bắt buộc | Hủy mục tiêu đang thực hiện giải phóng tiền dành riêng; không hủy mục tiêu hoàn thành. | F-SAV-09, B-SAV-05, BR-SAV-03, BR-SAV-24, BR-SAV-28 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-10 | Xác định mức tiết kiệm cần thiết — Tính khoản cần tích lũy theo kế hoạch | Quan trọng | Tính mức tiết kiệm mỗi ngày theo BR-SAV-18, từ ngày muộn hơn giữa hôm nay và ngày bắt đầu mục tiêu đến hạn, tính cả hai đầu. | F-SAV-10, B-SAV-06, BR-SAV-18 | Function List; Requirements gốc và phạm vi đã thống nhất | Hoàn thành một phần |
| FR-SAV-11 | Đánh giá tính khả thi của mục tiêu — Dựa trên ngân sách và tiến độ hiện tại | Quan trọng | Đánh giá tiến độ, thời hạn, ngân sách, thu nhập dự kiến, chi phí định kỳ và mục tiêu khác. Tổng phân bổ vượt hạn mức: NOT_FEASIBLE; khả dụng còn lại âm: AT_RISK; nếu không: ON_TRACK theo ngân sách. Ưu tiên TARGET_REACHED, OVERDUE, NOT_FEASIBLE, AT_RISK, ON_TRACK. Thiếu ngân sách không bảo đảm khả thi dòng tiền. | F-SAV-11, B-SAV-06, BR-SAV-19 | Function List; Requirements gốc và phạm vi đã thống nhất | Hoàn thành một phần |
| FR-SAV-12 | Cảnh báo rủi ro tiết kiệm — Cảnh báo không đạt hoặc mất cân đối | Quan trọng | Cảnh báo tương ứng quá hạn, không khả thi hoặc có rủi ro; không cảnh báo sai mục tiêu đã đạt. | F-SAV-12, B-SAV-06, BR-SAV-20 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-SAV-13 | Đề xuất điều chỉnh kế hoạch tiết kiệm — Gợi ý điều chỉnh kế hoạch và thời hạn | Quan trọng | Đề xuất điều chỉnh thời hạn, số tiền mục tiêu hoặc chi tiêu; ưu tiên giảm chi mong muốn trước thiết yếu. | F-SAV-13, B-SAV-06 | Function List; Requirements gốc và phạm vi đã thống nhất | Hoàn thành một phần |
| FR-SAV-14 | Hoàn thành mục tiêu tiết kiệm — Xác nhận hoàn thành khi đủ điều kiện | Bắt buộc | Chỉ hoàn thành khi đủ tiền; chi thực tế không vượt tiền dành riêng từng nguồn và được ghi nhận thành chi tiêu; cho phép ngày chi tương lai hợp lệ, hoàn thành và giải phóng tiền dành riêng ngay, số dư thay đổi theo thời điểm hiệu lực. | F-SAV-14, B-SAV-07, BR-TXN-14, BR-TXN-25, BR-TXN-20, BR-SAV-03, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, DC-SAV-14, DC-SAV-15, DC-SAV-16, DC-SAV-17, DC-SAV-18 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |

### Theo dõi và phân tích tài chính (RPT)

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái triển khai |
|---|---|---|---|---|---|---|
| FR-RPT-01 | Xem tổng quan tài sản — Xem tài sản và số dư nguồn tiền | Bắt buộc | Tổng quan khớp tổng tài sản và số dư nguồn. | F-RPT-01, B-RPT-01, BR-RPT-01, BR-RPT-15, BR-RPT-16 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-02 | Thống kê thu nhập — Tổng hợp khoản thu theo kỳ | Bắt buộc | Tổng thu nhập đúng giao dịch thu nhập có hiệu lực trong kỳ. | F-RPT-02, B-RPT-02, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-06, BR-RPT-17 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-03 | Thống kê chi tiêu — Tổng hợp khoản chi theo kỳ | Bắt buộc | Tổng chi tiêu đúng giao dịch chi tiêu có hiệu lực trong kỳ. | F-RPT-03, B-RPT-02, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-05, BR-RPT-06, BR-RPT-17 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-04 | Tính dòng tiền thuần — Tính chênh lệch thu nhập và chi tiêu | Quan trọng | Dòng tiền thuần = thu nhập − chi tiêu. | F-RPT-04, B-RPT-02, BR-RPT-01, BR-RPT-03, BR-RPT-06, BR-RPT-07 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-05 | Xem biểu đồ thu chi — So sánh thu và chi theo thời gian | Quan trọng | Biểu đồ thu chi khớp số liệu theo kỳ. | F-RPT-05, B-RPT-02, BR-RPT-01, BR-RPT-02, BR-RPT-03, DC-RPT-03, BR-RPT-13, BR-RPT-14 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-06 | Phân tích giao dịch theo danh mục — Xem cơ cấu và tỷ trọng theo danh mục | Bắt buộc | Phân tích danh mục khớp giao dịch, không cộng trùng cha con. | F-RPT-06, B-RPT-02, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-08, BR-RPT-09, DC-RPT-04, BR-RPT-17 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-07 | Phân tích biến động số dư theo thời gian — Xem xu hướng số dư qua kỳ báo cáo | Bổ sung | Biểu đồ biến động số dư khớp số dư theo thời gian. | F-RPT-07, B-RPT-01, BR-RPT-01 | Function List; Requirements gốc và phạm vi đã thống nhất | Chưa thực hiện |
| FR-RPT-08 | Lựa chọn kỳ báo cáo — Chọn ngày, tuần, tháng hoặc năm | Quan trọng | Chọn kỳ ngày, tuần, tháng, năm; số liệu đúng khoảng kỳ. | F-RPT-08, B-RPT-02, BR-RPT-01, BR-RPT-02, DC-RPT-01, DC-RPT-02, BR-RPT-12, DC-RPT-05 | Function List; Requirements gốc và phạm vi đã thống nhất | Hoàn thành một phần |
| FR-RPT-09 | Xem tổng quan sử dụng ngân sách — Xem mức sử dụng hạn mức ngân sách | Quan trọng | Tổng quan ngân sách khớp hạn mức, đã chi và tỷ lệ. | F-RPT-09, B-RPT-01, BR-RPT-01, BR-RPT-10, BR-RPT-24 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-10 | Xem tổng quan mục tiêu tiết kiệm — Xem tiến độ các mục tiêu | Quan trọng | Tổng quan mục tiêu khớp tiến độ và trạng thái. | F-RPT-10, B-RPT-03, BR-RPT-01, BR-RPT-11 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-11 | Xem biểu đồ tiến độ tiết kiệm — Trực quan hóa tiến độ tiết kiệm | Quan trọng | Biểu đồ tiến độ khớp tỷ lệ từng mục tiêu. | F-RPT-11, B-RPT-03, BR-RPT-01, BR-RPT-11 | Function List; Requirements gốc và phạm vi đã thống nhất | Đã hoàn thành |
| FR-RPT-12 | Xem số dư dành riêng và khả dụng — Tổng hợp số dư hiện tại | Quan trọng | Tổng hợp số dư hiện tại. | F-RPT-12, B-RPT-01, BR-RPT-01, BR-RPT-15, BR-RPT-16 | Đối chiếu source nhánh feature | Đã hoàn thành |
| FR-RPT-13 | Xem giao dịch gần đây — Hiển thị tối đa năm giao dịch thực tế | Quan trọng | Hiển thị tối đa năm giao dịch thực tế. | F-RPT-13, B-RPT-01, BR-RPT-01, BR-RPT-18 | Đối chiếu source nhánh feature | Đã hoàn thành |
| FR-RPT-14 | Xem kỳ định kỳ trên trang chủ — Hiển thị tối đa ba kỳ hoặc dữ liệu dự báo | Quan trọng | Hiển thị tối đa ba kỳ hoặc dữ liệu dự báo. | F-RPT-14, B-RPT-01, BR-RPT-01, BR-RPT-19 | Đối chiếu source nhánh feature | Đã hoàn thành |
| FR-RPT-15 | Thống kê dòng tiền theo nguồn — Tách thu, chi, chuyển vào và ra | Quan trọng | Tách thu, chi, chuyển vào và ra. | F-RPT-15, B-RPT-02, BR-RPT-01, BR-RPT-20 | Đối chiếu source nhánh feature | Đã triển khai backend |
| FR-RPT-16 | Tổng hợp định kỳ thực tế và dự báo — Phân biệt thực tế và dự báo | Quan trọng | Phân biệt thực tế và dự báo. | F-RPT-16, B-RPT-02, BR-RPT-01, BR-RPT-21 | Đối chiếu source nhánh feature | Đã triển khai backend |
| FR-RPT-17 | Thống kê biến động tích lũy — Tổng hợp tích lũy theo thời gian | Quan trọng | Tổng hợp tích lũy theo thời gian. | F-RPT-17, B-RPT-03, BR-RPT-01, BR-RPT-22 | Đối chiếu source nhánh feature | Đã triển khai backend |
| FR-RPT-18 | Tổng hợp cảnh báo tài chính — Tổng hợp cảnh báo theo nhóm | Quan trọng | Tổng hợp cảnh báo theo nhóm. | F-RPT-18, B-RPT-01, BR-RPT-01, BR-RPT-23 | Đối chiếu source nhánh feature | Hoàn thành một phần |

## 3. Yêu cầu phi chức năng

| ID | Nội dung | Ưu tiên | Tiêu chí chấp nhận | ID liên quan | Căn cứ | Trạng thái kiểm thử |
|---|---|---|---|---|---|---|
| NFR-SEC-01 | Xác thực truy cập | Bắt buộc | 100% yêu cầu tài nguyên bảo vệ không có xác thực hợp lệ bị từ chối. | FR-AUT-05, FR-AUT-06 | TR-10 | Chưa đánh giá |
| NFR-SEC-02 | Cô lập dữ liệu người dùng | Bắt buộc | Không đọc, sửa, xóa dữ liệu người dùng khác qua API. | FR-ACC-03, FR-TXN-11 | TR-11 | Chưa đánh giá |
| NFR-SEC-03 | Bảo vệ mật khẩu | Bắt buộc | Mật khẩu lưu dưới dạng bcrypt, không lưu bản rõ. | FR-AUT-01, FR-AUT-12 | TR-09 | Chưa đánh giá |
| NFR-SEC-04 | Mã hóa truyền tải | Bắt buộc | API triển khai sử dụng HTTPS/TLS hợp lệ. | FR-AUT-05 | TR-12 | Chưa đánh giá |
| NFR-SEC-05 | Quản lý phiên | Bắt buộc | Token sai hoặc đã thu hồi không truy cập tài nguyên bảo vệ. | FR-AUT-11 | TR-10 | Chưa đánh giá |
| NFR-SEC-06 | Kiểm tra đầu vào | Bắt buộc | Dữ liệu vi phạm DC bị từ chối, không thay đổi dữ liệu nghiệp vụ. | 04-data-constraints.md | DC | Chưa đánh giá |
| NFR-SEC-07 | Chống SQL injection | Bắt buộc | Đầu vào thử nghiệm injection không thực thi truy vấn trái phép hoặc lộ dữ liệu. | NFR-SEC-06 | Nhóm đề xuất | Chưa đánh giá |
| NFR-SEC-08 | Bảo vệ thông tin nhạy cảm | Bắt buộc | Response và lỗi không lộ mật khẩu, hash, bí mật máy chủ. | NFR-SEC-03 | Nhóm đề xuất | Chưa đánh giá |
| NFR-SEC-09 | Xác thực Google | Bắt buộc | Token Google sai, hết hạn hoặc sai audience bị từ chối. | FR-AUT-02, FR-AUT-06 | Nhóm đề xuất | Chưa đánh giá |
| NFR-SEC-10 | Giới hạn tần suất xác thực | Bắt buộc | Tối đa 10 request/phút/IP dùng chung cho đăng ký, đăng nhập và Google. | FR-AUT-01, FR-AUT-05, FR-AUT-06 | Đối chiếu code | Chưa đánh giá |
| NFR-SEC-11 | Lưu trữ token an toàn | Bắt buộc | Token thiết bị lưu bằng Secure Storage; token máy chủ không lưu bản rõ; xóa phiên cục bộ khi đăng xuất thành công hoặc nhận 401. | NFR-SEC-05 | Đối chiếu code | Chưa đánh giá |
| NFR-SEC-12 | Phiên khi đổi mật khẩu | Bắt buộc | Thu hồi token phiên khác, giữ token phiên hiện tại. | FR-AUT-12 | Đối chiếu code | Chưa đánh giá |
| NFR-SEC-13 | Bảo vệ scheduler | Bắt buộc | Secret hợp lệ mới được thực thi; giới hạn 6 request/phút. | FR-REC-02 | Đối chiếu code | Chưa đánh giá |
| NFR-SEC-14 | Chống chỉ dẫn không tin cậy | Bắt buộc | Nội dung OCR và tên danh mục không ghi đè quy tắc xử lý AI. | FR-TXN-07, FR-TXN-08 | Đối chiếu code | Chưa đánh giá |
| NFR-SEC-15 | Bảo vệ dữ liệu phân tích | Bắt buộc | Giảm thiểu thông tin nhạy cảm gửi Gemini; log và lỗi không lộ bí mật hoặc dữ liệu nhạy cảm. | FR-TXN-07, NFR-SEC-08 | Đối chiếu code | Chưa đánh giá |
| NFR-SEC-16 | Giới hạn phân tích ảnh | Bắt buộc | Giới hạn độc lập theo người dùng, mặc định 5 lượt/phút; vượt giới hạn trả 429 và Retry-After. | FR-TXN-06 | Đối chiếu code | Chưa đánh giá |
| NFR-PER-01 | Phản hồi thao tác thông thường | Bắt buộc | p95 ≤ 3 giây đầu cuối ở tải cơ sở. | FR-TXN-11 | TR-06; p95 nhóm đề xuất, điều chỉnh 27/12/2026 | Chưa đánh giá |
| NFR-PER-02 | Phản hồi REST API thông thường | Quan trọng | p95 ≤ 2.000 ms ở tải cơ sở. | FR-TXN-11 | TR-06; p95 nhóm đề xuất | Chưa đánh giá |
| NFR-PER-03 | Tải tổng quan sau xác thực | Quan trọng | p95 ≤ 2 giây từ xác thực thành công đến tổng quan đầy đủ. | FR-RPT-01 | TR-07; p95 nhóm đề xuất | Chưa đánh giá |
| NFR-PER-04 | Làm mới số dư | Bắt buộc | ≤ 3 giây sau ghi nhận giao dịch thành công. | FR-TXN-04 | TR-08; ngưỡng nhóm đề xuất | Chưa đánh giá |
| NFR-PER-05 | Tải đồng thời | Quan trọng | 10 người dùng đồng thời trong 5 phút, tỷ lệ lỗi ngoài dự kiến ≤ 1%; không mất hoặc trùng dữ liệu. | NFR-REL-01 | Nhóm đề xuất | Chưa đánh giá |
| NFR-PER-06 | Thời gian AI phân tích ảnh chuyển khoản | Quan trọng | p95 ≤ 60 giây. | FR-TXN-07, FR-TXN-08 | Nhóm đề xuất | Chưa đánh giá |
| NFR-REL-01 | Tính nguyên tử chuyển tiền | Bắt buộc | Lỗi không làm thay đổi chỉ một phía; không ghi nhận một phần. | BR-TXN-12 | TR-13 | Chưa đánh giá |
| NFR-REL-02 | Nhất quán dữ liệu tài chính | Bắt buộc | Sau mỗi thao tác ghi nhận, sửa hoặc xóa giao dịch thành công, đọc lại số dư, ngân sách, mục tiêu và báo cáo liên quan; đối chiếu với dữ liệu kiểm thử đã xác định trước theo BR tương ứng, cùng kỳ và cùng người dùng; không có sai lệch tiền tệ. | FR-TXN-04, FR-BUD-06, FR-SAV-05 | Nhóm đề xuất | Chưa đánh giá |
| NFR-REL-03 | Không ghi nhận trùng kỳ | Bắt buộc | Tạo và xác nhận lặp không sinh kỳ hoặc giao dịch trùng. | BR-REC-05, BR-REC-08 | Nhóm đề xuất | Chưa đánh giá |
| NFR-REL-04 | Bảo toàn lịch sử | Bắt buộc | Ngừng nguồn, danh mục hoặc ngân sách không xóa lịch sử giao dịch. | FR-ACC-07, FR-CAT-05, FR-BUD-11 | TR-15 | Chưa đánh giá |
| NFR-REL-05 | Phục hồi lỗi mạng | Quan trọng | Không báo thành công giả; có thể thử lại và đọc trạng thái thực tế. | FR-TXN-01 | Nhóm đề xuất | Chưa đánh giá |
| NFR-REL-06 | Độ chính xác tiền tệ | Bắt buộc | Tính toán khớp giá trị thập phân và quy tắc làm tròn đã đặc tả. | BR-BUD-12, BR-SAV-18 | Nhóm đề xuất | Chưa đánh giá |
| NFR-REL-07 | Tính nguyên tử khi hoàn thành mục tiêu | Bắt buộc | Ghi nhận chi tiêu, giải phóng tiền dành riêng và chuyển trạng thái hoàn thành được thực hiện toàn bộ hoặc không thực hiện. | BR-SAV-29, FR-SAV-14 | Đối chiếu source và BR đã duyệt | Chưa đánh giá |
| NFR-REL-08 | An toàn khi xử lý đồng thời | Bắt buộc | Không phát sinh số dư âm, mất cập nhật hoặc dữ liệu tài chính không nhất quán. | NFR-REL-02 | Đối chiếu source | Chưa đánh giá |
| NFR-REL-09 | Phục hồi scheduler | Bắt buộc | Sinh đủ kỳ hợp lệ bị bỏ lỡ, không tạo kỳ trùng khi chạy lại. | NFR-REL-03 | Đối chiếu source | Chưa đánh giá |
| NFR-REL-10 | Bảo toàn dữ liệu nhập khi lỗi | Quan trọng | Giữ dữ liệu nhập khi request thất bại để kiểm tra và thử lại. | NFR-REL-05 | Đối chiếu source | Chưa đánh giá |
| NFR-REL-11 | An toàn khi lỗi AI | Bắt buộc | Lỗi phân tích, timeout hoặc phản hồi sai cấu trúc không đổi dữ liệu tài chính. | FR-TXN-09 | Đối chiếu code | Chưa đánh giá |
| NFR-USA-01 | Phản hồi trạng thái thao tác | Quan trọng | Hiển thị trạng thái đang xử lý, thành công hoặc thất bại phù hợp. | FR-TXN-01 | Nhóm đề xuất | Chưa đánh giá |
| NFR-USA-02 | Thông báo dữ liệu sai | Quan trọng | Thông báo xác định trường hoặc nguyên nhân lỗi để người dùng sửa. | NFR-SEC-06 | Nhóm đề xuất | Chưa đánh giá |
| NFR-USA-03 | Nhất quán trình bày | Quan trọng | Cùng giá trị tiền, ngày và trạng thái nghiệp vụ được hiển thị nhất quán giữa danh sách, chi tiết và báo cáo liên quan theo quy ước định dạng của ứng dụng; không đổi giá trị, ngày hoặc ý nghĩa trạng thái khi chuyển màn hình. | FR-RPT-01 | Nhóm đề xuất | Chưa đánh giá |
| NFR-USA-04 | Kiểm soát kết quả AI | Bắt buộc | 100% kết quả AI cần người dùng xác nhận trước ghi nhận. | BR-TXN-18 | Nhóm đề xuất | Chưa đánh giá |
| NFR-USA-05 | Xác nhận thao tác ảnh hưởng dữ liệu | Quan trọng | Hiển thị nội dung xác nhận và chỉ thực hiện khi người dùng đồng ý. | — | Đối chiếu source | Chưa đánh giá |
| NFR-USA-06 | Phân biệt trạng thái dữ liệu | Quan trọng | Phân biệt đang tải, không có dữ liệu và tải thất bại; hỗ trợ thử lại khi phù hợp. | — | Đối chiếu source | Chưa đánh giá |
| NFR-USA-07 | Nhất quán điều hướng | Quan trọng | Sau thao tác thành công hoặc quay lại, người dùng được đưa về màn hình phù hợp. | — | Đối chiếu source | Chưa đánh giá |
| NFR-USA-08 | Hướng dẫn khi kết quả chưa xác định | Quan trọng | Thông báo rõ kết quả chưa được xác nhận và hướng dẫn kiểm tra dữ liệu trước khi thử lại. | — | Đối chiếu source | Chưa đánh giá |
| NFR-COM-01 | Tương thích Android 7.0–16 (API 24–36) | Bắt buộc | APK cài đặt và khởi chạy trên API 24, 30, 33, 36; 100% ca tương thích bắt buộc đạt, không crash hoặc chặn nghiệp vụ cốt lõi; API 23 từ chối cài đặt. | FR-AUT-05, FR-TXN-01 | TR-16; APK 1.0.0 code 1, minSdk 24, targetSdk 36; nhóm thống nhất | Chưa đánh giá |
| NFR-COM-02 | Tương thích hợp đồng REST | Bắt buộc | Flutter gửi và nhận đúng hợp đồng API, xử lý lỗi hợp lệ. | FR-TXN-01 | TR-01, TR-02 | Chưa đánh giá |
| NFR-MAI-01 | Truy vết phiên bản | Quan trọng | Xác định được commit, phiên bản APK và môi trường của mỗi đợt kiểm thử. | NFR-COM-01 | Nhóm đề xuất | Chưa đánh giá |
| NFR-MAI-02 | Kiểm thử hồi quy | Quan trọng | Bộ kiểm thử tự động chạy lại được và có kết quả lưu trữ. | NFR-REL-02 | TR-17 | Chưa đánh giá |
| NFR-MAI-03 | Tái lập môi trường kiểm thử | Quan trọng | Có cấu hình, phiên bản công cụ, dependencies và dữ liệu kiểm thử để chạy lại. | — | Nhóm đề xuất | Chưa đánh giá |
| NFR-MAI-04 | Kiểm soát chất lượng mã nguồn | Quan trọng | Có công cụ kiểm tra mã nguồn; lỗi kiểm tra được phát hiện và báo cáo. | — | Nhóm đề xuất | Chưa đánh giá |
| NFR-MAI-05 | Cô lập môi trường kiểm thử | Bắt buộc | Kiểm thử tự động không ghi dữ liệu vào database production hoặc triển khai ứng dụng ngoài ý muốn. | — | Nhóm đề xuất | Chưa đánh giá |
| NFR-AIQ-01 | Độ chính xác trích xuất ảnh chuyển khoản | Quan trọng | Số tiền ≥ 95%; ngày ≥ 90%; loại giao dịch ≥ 90%; nội dung ≥ 85%. | FR-TXN-07 | Nhóm thống nhất | Chưa đánh giá |
| NFR-AIQ-02 | Độ chính xác phân loại danh mục | Quan trọng | Danh mục đúng ≥ 85% trên ảnh có đủ căn cứ phân loại. | FR-TXN-08 | Nhóm thống nhất | Chưa đánh giá |

## 4. Điều kiện đánh giá

### 4.1. AI
10 ảnh: 4 chuyển khoản đi, 3 nhận chuyển khoản, 1 ảnh chuyển khoản hợp lệ thiếu thông tin, 1 ảnh mờ và 1 ảnh không liên quan. Kết quả chỉ đại diện cho tập mẫu nhỏ; báo cáo số đúng và mẫu số từng trường, không suy rộng độ chính xác tổng thể. Xác định ground truth trước khi chạy, đa dạng ngân hàng và bố cục; tỷ lệ đúng từng trường = số kết quả đúng / số ảnh có căn cứ xác định trường × 100%. Bỏ sót trường có đủ thông tin tính sai. Số tiền và ngày khớp chính xác; loại theo bản chất giao dịch; nội dung đúng ngữ nghĩa; danh mục khớp đáp án đã định. 100% ảnh lỗi không gây crash, không tự ghi nhận giao dịch.

### 4.2. Hiệu năng
JMeter: 1, 5, 10 người dùng đồng thời; ramp-up 30 giây; duy trì 5 phút mỗi mức; 3 lần lặp; 1.000 giao dịch/tài khoản. Đo đầu cuối tối thiểu 30 lần mỗi thao tác trên từng môi trường. Ghi nhận p50, p95, p99, trung bình, lớn nhất, thông lượng, tỷ lệ lỗi; tách cold start và AI khỏi API thông thường. Ghi cấu hình backend, DB, thiết bị, APK và mạng; chỉ dùng môi trường được phép và dữ liệu kiểm thử riêng.

### 4.3. Android
APK com.finmate.finmate_app, versionName 1.0.0, versionCode 1, minSdk 24, targetSdk 36, compileSdk 36, ABI arm64-v8a, armeabi-v7a, x86_64 (aapt dump badging do nhóm cung cấp). Kiểm thử trên AVD Pixel 4, Pixel 7 và điện thoại thực; chọn system image phù hợp API đại diện. Target SDK không phải giới hạn cài đặt trên. Phạm vi yêu cầu chưa phải kết quả tương thích đã xác nhận.

## 5. Phạm vi kiểm thử và căn cứ đánh giá

- 86 FR đã hoàn thành: đưa vào phạm vi kiểm thử dự kiến; 1 FR hoàn thành một phần: kiểm thử phần khả dụng và ghi nhận sai lệch so với yêu cầu đầy đủ.
- 11 FR chưa thực hiện: phân loại theo phạm vi trong FL. Chức năng mở rộng hoặc tùy chọn chưa triển khai được ghi ngoài phạm vi đợt chạy; yêu cầu bắt buộc thuộc phiên bản hiện tại chưa triển khai phải ghi nhận thiếu chức năng, không loại bỏ khỏi mẫu số bao phủ yêu cầu.
- BR và DC áp dụng theo chức năng trong phạm vi; NFR áp dụng theo môi trường và điều kiện đánh giá. Không suy ra PASS từ trạng thái triển khai.
- Các ngưỡng hiệu năng (NFR-PER-01 đến 06) được giữ nguyên làm tiêu chí đánh giá của đợt kiểm thử; căn cứ là TR-06 đến TR-08 và điều kiện tải tại mục 4.2, không phải số đo thực tế. Các yêu cầu bảo mật và độ tin cậy đề xuất dựa trên rủi ro truy cập trái phép, mất hoặc trùng dữ liệu tài chính. Tiêu chí khả dụng dựa trên nhu cầu phản hồi và kiểm soát dữ liệu của người dùng. Các tiêu chí AI đã ghi nhóm thống nhất được giữ nguyên.
- Khi bắt đầu đợt chạy, ghi commit phần mềm, APK, môi trường và danh sách yêu cầu áp dụng trong Test Plan; các trường hợp chưa chạy hoặc bị chặn không được ghi PASS.

## 6. Tổng hợp

98 FR, 31 NFR, 123 BR, 95 DC: tổng 347 yêu cầu. Chưa thực hiện kiểm thử. Các yêu cầu chuyển vượt số dư và đánh giá đầy đủ dòng tiền tiết kiệm được giữ nguyên dù triển khai có thể chưa đáp ứng; ghi nhận sai lệch khi kiểm thử. Các yêu cầu mở rộng và bổ sung chưa triển khai giữ phạm vi theo Function List.
