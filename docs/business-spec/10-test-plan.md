# Kế hoạch kiểm thử FinMate

Tham chiếu [Giới thiệu hệ thống được kiểm thử](00a-system-overview.md) để đối chiếu nguồn gốc, phiên bản, thành phần và quy trình nghiệp vụ.


[Chỉ mục](README.md) · [Ca kiểm thử](11-test-cases.md)

## Quản lý phiên bản thực thi

Áp dụng [baseline BL-01/BL-02](10b-test-baselines.md). BL-01 thực thi UT/IT hiện có, gồm Google BE; hoãn Google FE và AI cả BE/FE sang BL-02. BL-01 thực thi ST nghiệp vụ hiện có sau gate; BL-02 thực thi chức năng mới và hồi quy UT/IT/ST theo ảnh hưởng sau khi xác nhận tích hợp. Phạm vi thiết kế bên dưới không bị thu hẹp; không ghi đè kết quả lịch sử.

## 1. Phạm vi và rủi ro kiểm thử

### 1.1. Phạm vi kiểm thử

Căn cứ [BRS](00-brs.md), [BL](01-business-list.md), [FL](02-function-list.md), [BR](03-business-rules.md), [DC](04-data-constraints.md) và [FR/NFR](05-requirements.md).

| Phạm vi BRS | Nhóm yêu cầu |
|---|---|
| SC-01 Quản lý người dùng | FR-AUT |
| SC-02 Quản lý nguồn tiền | FR-ACC |
| SC-03 Quản lý danh mục | FR-CAT |
| SC-04 Quản lý giao dịch | FR-TXN, bao gồm AI từ ảnh chuyển khoản |
| SC-05 Giao dịch tương lai và định kỳ | FR-TXN-15, FR-TXN-16, FR-REC |
| SC-06 Ngân sách | FR-BUD |
| SC-07 Mục tiêu tiết kiệm | FR-SAV |
| SC-08 Báo cáo | FR-RPT |

Kiểm thử các yêu cầu bắt buộc và quan trọng kể cả khi chưa triển khai đầy đủ; các chức năng bổ sung đã triển khai thuộc phạm vi. Kiểm tra BR, DC và NFR thuộc các nhóm SEC, PER, REL, USA, COM, MAI, AIQ. Nền tảng Android API 24–36 và Backend REST API.

### 1.2. Phạm vi loại trừ

| Nội dung | Lý do |
|---|---|
| EX-01, EX-02: đồng bộ số dư và giao dịch ngân hàng | Hướng mở rộng |
| EX-03, EX-04: thanh toán/chuyển tiền thực tế và đầu tư | Ngoài phạm vi sản phẩm |
| FR-AUT-03, 04, 07, 08; FR-BUD-02; FR-RPT-07 | Chức năng bổ sung chưa triển khai |
| iOS, Web UI | Không thuộc nền tảng kiểm thử; REST API vẫn thuộc phạm vi |
| Trích xuất hóa đơn và ảnh không phải ảnh chuyển khoản | Ngoài mục đích AI; vẫn kiểm tra đầu vào không hợp lệ |
| Nội bộ mô hình AI của nhà cung cấp | Đánh giá đầu ra dịch vụ |
| Toàn bộ tổ hợp thiết bị Android | Chọn cấu hình đại diện |

### 1.3. Nhận diện và đánh giá rủi ro

Mã RSK-[GROUP]-[NN] gồm nhóm nghiệp vụ hoặc chất lượng và số thứ tự hai chữ số. I (ảnh hưởng) và L (khả năng xảy ra) được đánh giá định tính từ 1 đến 5.

| Điểm | I | L |
|---|---|---|
| 5 | Mất dữ liệu tài chính, truy cập trái phép hoặc sai số dư nghiêm trọng | Khoảng trống đã nhận diện hoặc bằng chứng xảy ra thường xuyên |
| 4 | Chức năng chính sai hoặc không hoạt động | Xử lý phức tạp, nhiều phụ thuộc |
| 3 | Ảnh hưởng một phần, có thể khắc phục | Nhiều điều kiện hoặc trạng thái |
| 2 | Chức năng bổ sung, có cách thay thế | Xử lý tương đối đơn giản |
| 1 | Ảnh hưởng trình bày nhỏ | Xử lý đơn giản, ổn định |

R = I × L. P1: 17–25; P2: 10–16; P3: 5–9; P4: 1–4.

### Risk Register

| ID | Rủi ro | Nguyên nhân | Hậu quả | FR | BR | DC | NFR | I | L | R | Ưu tiên |
|---|---|---|---|---|---|---|---|---:|---:|---:|---|
| RSK-AUT-01 | Xác thực sai | Kiểm tra thông tin xác thực thiếu | Truy cập trái phép | FR-AUT-01, FR-AUT-05, FR-AUT-12 | BR-AUT-01, BR-AUT-02, BR-AUT-05 | DC-AUT-02, DC-AUT-03, DC-AUT-05, DC-AUT-06, DC-AUT-07, DC-AUT-08, DC-AUT-09 | NFR-SEC-01, NFR-SEC-03 | 5 | 3 | 15 | P2 |
| RSK-AUT-02 | Phiên không hợp lệ | Kiểm tra hoặc thu hồi token sai | Truy cập trái phép | FR-AUT-05, FR-AUT-06, FR-AUT-11 | BR-AUT-02, BR-AUT-06 | — | NFR-SEC-01, NFR-SEC-05 | 5 | 3 | 15 | P2 |
| RSK-AUT-03 | Google xác thực thất bại | Sai cấu hình OAuth hoặc token | Không đăng ký hoặc đăng nhập được | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | 3 | 4 | 12 | P2 |
| RSK-ACC-01 | Sai số dư | Tổng hợp biến động sai | Sai dữ liệu tài chính | FR-ACC-04, FR-ACC-06, FR-TXN-04 | BR-ACC-05, BR-ACC-07, BR-ACC-12 | DC-ACC-06, DC-ACC-07, DC-TXN-03, DC-TXN-04 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-ACC-02 | Sai tổng tài sản | Bỏ sót hoặc cộng trùng nguồn | Sai tình hình tài chính | FR-ACC-05, FR-RPT-01 | BR-ACC-06, BR-TXN-11, BR-SAV-09 | DC-ACC-07 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-ACC-03 | Sai trạng thái nguồn | Kiểm tra điều kiện sử dụng thiếu | Dùng nguồn không hợp lệ | FR-ACC-07, FR-ACC-08, FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09, DC-TXN-01, DC-TXN-07 | NFR-REL-04 | 4 | 3 | 12 | P2 |
| RSK-ACC-04 | Trùng nguồn tiền | Kiểm tra duy nhất thiếu | Trùng tài sản | FR-ACC-01, FR-ACC-02 | BR-ACC-01, BR-ACC-04 | DC-ACC-02, DC-ACC-03, DC-ACC-04, DC-ACC-05 | NFR-SEC-06 | 4 | 3 | 12 | P2 |
| RSK-CAT-01 | Sai loại danh mục | Kiểm tra tương thích thiếu | Sai phân loại thu chi | FR-CAT-02, FR-CAT-03, FR-CAT-04, FR-TXN-01, FR-TXN-02 | BR-CAT-02, BR-CAT-05, BR-CAT-06, BR-CAT-08, BR-TXN-04, BR-TXN-05 | DC-CAT-02, DC-CAT-04, DC-CAT-07, DC-CAT-08, DC-TXN-06 | NFR-SEC-06 | 4 | 3 | 12 | P2 |
| RSK-CAT-02 | Sai phân cấp | Kiểm tra tham chiếu thiếu | Sai cấu trúc tổng hợp | FR-CAT-03, FR-CAT-04, FR-CAT-06 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | NFR-SEC-06 | 3 | 3 | 9 | P3 |
| RSK-CAT-03 | Mất lịch sử danh mục | Ngừng sử dụng làm mất liên kết | Mất dữ liệu giao dịch | FR-CAT-05, FR-TXN-11, FR-TXN-12 | BR-CAT-07 | DC-CAT-09 | NFR-REL-04 | 5 | 3 | 15 | P2 |
| RSK-TXN-01 | Sai số tiền hoặc loại | Kiểm tra và xử lý biến động sai | Sai số dư và báo cáo | FR-TXN-01, FR-TXN-02, FR-TXN-04 | BR-TXN-01, BR-TXN-02, BR-TXN-04, BR-TXN-05, BR-TXN-06, BR-TXN-07 | DC-TXN-02, DC-TXN-03, DC-TXN-06 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-TXN-02 | Chuyển tiền không nguyên tử | Cập nhật hai nguồn thiếu đồng bộ | Sai tổng tài sản | FR-TXN-03, FR-TXN-04 | BR-TXN-08, BR-TXN-10, BR-TXN-11, BR-TXN-12 | DC-TXN-07, DC-TXN-08 | NFR-REL-01 | 5 | 4 | 20 | P1 |
| RSK-TXN-03 | Chuyển vượt số dư | Thiếu kiểm tra số dư | Vi phạm nghiệp vụ | FR-TXN-03, FR-TXN-10, FR-TXN-16 | BR-TXN-24 | DC-TXN-03, DC-ACC-07 | NFR-REL-02 | 5 | 5 | 25 | P1 |
| RSK-TXN-04 | Sửa xóa sai số dư | Không loại bỏ tác động cũ | Sai dữ liệu tài chính | FR-TXN-04, FR-TXN-10, FR-TXN-17 | BR-TXN-15, BR-TXN-16, BR-TXN-17, BR-TXN-20, BR-TXN-23 | DC-TXN-19 | NFR-REL-02, NFR-REL-04 | 5 | 4 | 20 | P1 |
| RSK-TXN-05 | Sai thời điểm hiệu lực | Sai so sánh thời gian hoặc múi giờ | Sai số dư hiện tại | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14 | DC-TXN-04 | NFR-REL-02 | 5 | 4 | 20 | P1 |
| RSK-TXN-06 | Lọc sắp xếp sai | Sai truy vấn hoặc thứ tự | Tra cứu sai | FR-TXN-11, FR-TXN-13, FR-TXN-14 | — | DC-TXN-14, DC-TXN-15, DC-TXN-16, DC-TXN-17, DC-TXN-18 | — | 3 | 3 | 9 | P3 |
| RSK-TXN-07 | AI trích xuất sai | Ảnh kém hoặc bố cục khác biệt | Sai thông tin giao dịch | FR-TXN-06, FR-TXN-07, FR-TXN-09 | BR-TXN-18 | DC-TXN-11, DC-TXN-12, DC-TXN-13 | NFR-AIQ-01 | 4 | 4 | 16 | P2 |
| RSK-TXN-08 | AI đề xuất sai danh mục | Nội dung mơ hồ hoặc ánh xạ sai | Sai cơ cấu thu chi | FR-TXN-08, FR-TXN-09 | BR-TXN-19 | DC-TXN-05, DC-TXN-06 | NFR-AIQ-02 | 3 | 4 | 12 | P2 |
| RSK-TXN-09 | AI lưu khi chưa xác nhận | Không tách phân tích và ghi nhận | Giao dịch ngoài ý muốn | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | 5 | 3 | 15 | P2 |
| RSK-REC-01 | Bỏ sót hoặc sai chu kỳ | Sai thuật toán ngày hoặc scheduler | Thiếu khoản dự kiến | FR-REC-01, FR-REC-02, FR-REC-06, FR-REC-07, FR-REC-08 | BR-REC-01, BR-REC-02, BR-REC-05, BR-REC-12, BR-REC-13 | DC-REC-06, DC-REC-07, DC-REC-08 | NFR-REL-03 | 4 | 4 | 16 | P2 |
| RSK-REC-02 | Trùng kỳ hoặc giao dịch | Thiếu kiểm tra duy nhất | Ghi nhận nhiều lần | FR-REC-02, FR-REC-03 | BR-REC-05, BR-REC-07, BR-REC-08 | DC-REC-09 | NFR-REL-03 | 5 | 4 | 20 | P1 |
| RSK-REC-03 | Sai trạng thái kỳ | Kiểm tra chuyển trạng thái thiếu | Ghi nhận hoặc bỏ qua sai | FR-REC-03, FR-REC-04, FR-REC-05, FR-REC-11, FR-TXN-17 | BR-REC-06, BR-REC-07, BR-REC-09, BR-REC-10, BR-REC-14 | DC-REC-11 | NFR-REL-02 | 4 | 4 | 16 | P2 |
| RSK-REC-04 | Sửa lịch làm sai lịch sử | Không phân biệt kỳ đã xác nhận | Sai lịch sử tài chính | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | NFR-REL-04 | 5 | 3 | 15 | P2 |
| RSK-REC-05 | Sai dự báo | Bỏ sót hoặc cộng trùng khoản dự kiến | Không nhận biết thiếu hụt | FR-REC-12, FR-REC-13 | BR-REC-15 | DC-REC-03, DC-REC-06, DC-REC-07, DC-REC-08 | NFR-REL-02 | 4 | 4 | 16 | P2 |
| RSK-BUD-01 | Sai mức sử dụng | Sai tổng hợp hoặc tỷ lệ | Đánh giá sai chi tiêu | FR-BUD-06, FR-BUD-08 | BR-BUD-04, BR-BUD-05, BR-BUD-06, BR-BUD-07, BR-BUD-09 | DC-BUD-02, DC-BUD-06 | NFR-REL-02, NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-BUD-02 | Sai ngân sách khả dụng | Bỏ sót hoặc trùng phân bổ | Sai khả năng chi tiêu | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | DC-BUD-02, DC-BUD-06 | NFR-REL-02, NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-BUD-03 | Sai khả năng chi mỗi ngày | Sai số ngày hoặc công thức | Mức chi không phù hợp | FR-BUD-13 | BR-BUD-12 | DC-BUD-02, DC-BUD-03, DC-BUD-04, DC-BUD-06 | NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-BUD-04 | Sai cảnh báo | Sai so sánh ngưỡng | Không nhận biết vượt hạn mức | FR-BUD-09, FR-BUD-14 | BR-BUD-08, BR-BUD-13, BR-BUD-15 | DC-BUD-05, DC-BUD-06 | NFR-REL-02 | 3 | 3 | 9 | P3 |
| RSK-BUD-05 | Ngân sách chồng lấn | Kiểm tra giao khoảng thiếu | Sai phạm vi tính | FR-BUD-01, FR-BUD-10 | BR-BUD-02, BR-BUD-03 | DC-BUD-03, DC-BUD-04, DC-BUD-07 | NFR-SEC-06 | 4 | 3 | 12 | P2 |
| RSK-SAV-01 | Tích lũy vượt giới hạn | Kiểm tra đóng góp thiếu | Sai tiền dành riêng | FR-SAV-02 | BR-ACC-12, BR-SAV-04, BR-SAV-05, BR-SAV-06, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-32 | DC-SAV-06, DC-SAV-07, DC-SAV-12 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-SAV-02 | Giải phóng sai | Sai khoản còn lại hoặc nguồn | Sai số dư khả dụng | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, BR-SAV-32 | DC-SAV-10, DC-SAV-11 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-SAV-03 | Sai tiến độ và mức tiết kiệm | Sai công thức thời hạn hoặc làm tròn | Sai đánh giá tiến độ | FR-SAV-05, FR-SAV-10 | BR-SAV-13, BR-SAV-14, BR-SAV-15, BR-SAV-18 | DC-SAV-02, DC-SAV-04, DC-SAV-12 | NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-SAV-04 | Sai đánh giá khả thi | Thiếu dự báo thu chi và phân bổ | Kế hoạch không phù hợp | FR-SAV-11, FR-SAV-12, FR-BUD-12 | BR-SAV-19, BR-SAV-20, BR-BUD-10, BR-BUD-11 | DC-SAV-02, DC-SAV-04, DC-SAV-12, DC-BUD-02, DC-BUD-06 | NFR-REL-02 | 4 | 5 | 20 | P1 |
| RSK-SAV-05 | Hoàn thành sai | Thiếu kiểm tra điều kiện và giới hạn chi | Sai tích lũy và chi tiêu | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, BR-TXN-20 | DC-SAV-13, DC-SAV-14, DC-SAV-15, DC-SAV-16, DC-SAV-17 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-SAV-06 | Hủy không giải phóng đúng | Sai trạng thái hoặc tiền dành riêng | Sai số dư khả dụng | FR-SAV-09 | BR-SAV-03, BR-SAV-24, BR-SAV-28 | DC-SAV-12 | NFR-REL-02 | 5 | 4 | 20 | P1 |
| RSK-SAV-07 | Đề xuất điều chỉnh sai | Thiếu điều kiện và thứ tự ưu tiên | Giảm hiệu quả kế hoạch | FR-SAV-13 | BR-SAV-19, BR-SAV-20, BR-CAT-05 | DC-CAT-04, DC-CAT-07 | — | 3 | 4 | 12 | P2 |
| RSK-RPT-01 | Sai thu chi dòng tiền | Sai loại trạng thái hoặc phạm vi | Sai tình hình tài chính | FR-RPT-02, FR-RPT-03, FR-RPT-04, FR-RPT-15, FR-RPT-16 | BR-RPT-01, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17, BR-RPT-20, BR-RPT-21 | DC-RPT-01, DC-RPT-02, DC-RPT-04 | NFR-REL-02, NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-RPT-02 | Cộng trùng cha con | Tổng hợp không loại trùng | Sai cơ cấu thu chi | FR-RPT-06 | BR-RPT-08, BR-RPT-09, BR-CAT-03 | DC-CAT-05, DC-CAT-06 | NFR-REL-02 | 4 | 4 | 16 | P2 |
| RSK-RPT-03 | Sai kỳ báo cáo | Sai ranh giới thời gian | Thống kê sai kỳ | FR-RPT-08 | BR-RPT-02, BR-RPT-03, BR-RPT-12 | DC-RPT-01, DC-RPT-02, DC-RPT-03, DC-RPT-05 | NFR-REL-02 | 4 | 3 | 12 | P2 |
| RSK-RPT-04 | Biểu đồ sai dữ liệu | Sai ánh xạ hoặc cập nhật | Hiểu sai thống kê | FR-RPT-05, FR-RPT-06, FR-RPT-09, FR-RPT-10, FR-RPT-11, FR-RPT-12, FR-RPT-13, FR-RPT-14, FR-RPT-17, FR-RPT-18 | BR-RPT-07, BR-RPT-08, BR-RPT-09, BR-RPT-10, BR-RPT-11, BR-RPT-13, BR-RPT-14, BR-RPT-15, BR-RPT-16, BR-RPT-18, BR-RPT-19, BR-RPT-22, BR-RPT-23, BR-RPT-24 | DC-RPT-03 | NFR-REL-02, NFR-USA-03 | 3 | 3 | 9 | P3 |
| RSK-SEC-01 | Truy cập dữ liệu người khác | Thiếu kiểm tra sở hữu | Vi phạm riêng tư | FR-AUT-10, FR-ACC-04, FR-TXN-12, FR-REC-10, FR-BUD-08, FR-SAV-07 | BR-AUT-03, BR-TXN-03, BR-RPT-01 | DC-COM-01, DC-COM-02, DC-COM-03 | NFR-SEC-01, NFR-SEC-02 | 5 | 4 | 20 | P1 |
| RSK-SEC-02 | Rò rỉ dữ liệu nhạy cảm | Lưu trữ hoặc truyền tải không an toàn | Mất an toàn tài khoản | FR-AUT-01, FR-AUT-05, FR-AUT-06, FR-AUT-12 | BR-AUT-02, BR-AUT-05 | DC-AUT-05, DC-AUT-07, DC-AUT-08, DC-AUT-09, DC-AUT-11 | NFR-SEC-03, NFR-SEC-04, NFR-SEC-08 | 5 | 3 | 15 | P2 |
| RSK-SEC-03 | Khai thác đầu vào | Kiểm tra hoặc truy vấn không an toàn | Thay đổi trái phép | FR-AUT-05, FR-TXN-01, FR-TXN-13 | — | DC-AUT-02, DC-TXN-09, DC-TXN-10, DC-TXN-14, DC-COM-01, DC-COM-04, DC-COM-05, DC-COM-07 | NFR-SEC-06, NFR-SEC-07 | 5 | 3 | 15 | P2 |
| RSK-SEC-04 | Lạm dụng xác thực | Giới hạn tần suất không hiệu lực | Quá tải hoặc dò mật khẩu | FR-AUT-05, FR-AUT-06 | — | — | NFR-SEC-10 | 5 | 3 | 15 | P2 |
| RSK-SEC-05 | Lộ hoặc tái sử dụng token | Lưu trữ hoặc thu hồi phiên không an toàn | Truy cập trái phép | FR-AUT-11, FR-AUT-12 | — | — | NFR-SEC-11, NFR-SEC-12 | 5 | 4 | 20 | P1 |
| RSK-SEC-06 | Scheduler bị gọi trái phép | Secret hoặc giới hạn tần suất không hiệu lực | Sinh kỳ trái phép hoặc quá tải | FR-REC-02 | — | — | NFR-SEC-13 | 5 | 4 | 20 | P1 |
| RSK-PER-01 | Phản hồi chậm | Truy vấn lớn hoặc độ trễ mạng | Gián đoạn sử dụng | FR-TXN-04, FR-TXN-11, FR-RPT-01 | — | DC-COM-04, DC-COM-05 | NFR-PER-01, NFR-PER-02, NFR-PER-03, NFR-PER-04 | 3 | 4 | 12 | P2 |
| RSK-PER-02 | Không đáp ứng tải | Giới hạn tài nguyên | Gián đoạn dịch vụ | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | — | NFR-PER-05 | 4 | 3 | 12 | P2 |
| RSK-PER-03 | AI timeout | Tiền xử lý hoặc dịch vụ chậm | Không phân tích được | FR-TXN-06, FR-TXN-07, FR-TXN-08 | — | DC-TXN-11, DC-TXN-12, DC-TXN-13 | NFR-PER-06 | 3 | 4 | 12 | P2 |
| RSK-REL-01 | Mất hoặc ghi một phần dữ liệu | Thiếu nguyên tử và phục hồi | Sai dữ liệu tài chính | FR-TXN-03, FR-TXN-04, FR-SAV-14 | BR-TXN-12, BR-SAV-22, BR-SAV-23, BR-SAV-29 | — | NFR-REL-01, NFR-REL-02, NFR-REL-07 | 5 | 4 | 20 | P1 |
| RSK-REL-02 | Mất kết nối khi ghi nhận | Trạng thái không đồng nhất hoặc gửi lại | Thiếu hoặc trùng dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-REC-03, FR-SAV-02 | BR-REC-08 | — | NFR-REL-03, NFR-REL-05 | 5 | 4 | 20 | P1 |
| RSK-REL-03 | Sai độ chính xác tiền | Kiểu dữ liệu hoặc làm tròn sai | Sai tính toán | FR-ACC-05, FR-BUD-06, FR-BUD-13, FR-SAV-05, FR-SAV-10 | BR-ACC-05, BR-ACC-06, BR-BUD-07, BR-BUD-12, BR-SAV-15, BR-SAV-18 | DC-ACC-06, DC-ACC-07, DC-TXN-03, DC-BUD-02, DC-SAV-02, DC-SAV-07, DC-SAV-10, DC-SAV-12 | NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-REL-04 | Xung đột ghi đồng thời | Khóa hoặc kiểm tra số dư không hiệu lực | Sai số dư hoặc mất cập nhật | FR-TXN-01, FR-TXN-03 | — | — | NFR-REL-08 | 5 | 4 | 20 | P1 |
| RSK-REL-05 | Bỏ lỡ hoặc trùng kỳ | Scheduler gián đoạn hoặc chạy đồng thời | Thiếu hoặc trùng kỳ | FR-REC-02 | — | — | NFR-REL-09 | 5 | 4 | 20 | P1 |
| RSK-REL-06 | Mất dữ liệu nhập | Request thất bại | Người dùng phải nhập lại | FR-TXN-01 | — | — | NFR-REL-10 | 3 | 3 | 9 | P3 |
| RSK-USA-01 | Thông báo lỗi không rõ | Ánh xạ lỗi thiếu | Không biết cách khắc phục | FR-AUT-01, FR-TXN-01, FR-SAV-02 | — | — | NFR-USA-01, NFR-USA-02 | 2 | 3 | 6 | P3 |
| RSK-USA-02 | Trình bày không nhất quán | Định dạng khác nhau | Hiểu sai thông tin | FR-ACC-04, FR-TXN-12, FR-REC-11, FR-SAV-07 | — | — | NFR-USA-03 | 3 | 3 | 9 | P3 |
| RSK-USA-03 | Thao tác ngoài ý muốn | Thiếu xác nhận | Thay đổi dữ liệu tài chính ngoài ý muốn | — | — | — | NFR-USA-05 | 5 | 4 | 20 | P1 |
| RSK-USA-04 | Nhầm trạng thái dữ liệu | Không phân biệt lỗi và rỗng | Hiểu sai dữ liệu | — | — | — | NFR-USA-06 | 4 | 3 | 12 | P2 |
| RSK-USA-05 | Điều hướng sai | Điều hướng không nhất quán | Gián đoạn thao tác | — | — | — | NFR-USA-07 | 3 | 3 | 9 | P3 |
| RSK-USA-06 | Gửi lại khi chưa rõ kết quả | Thiếu hướng dẫn kiểm tra | Giao dịch trùng | — | — | — | NFR-USA-08, NFR-REL-05 | 5 | 4 | 20 | P1 |
| RSK-COM-01 | APK không tương thích | Khác API Level hoặc CPU | Không cài hoặc sử dụng được | — | — | — | NFR-COM-01 | 4 | 3 | 12 | P2 |
| RSK-COM-02 | Sai hợp đồng REST | Thay đổi cấu trúc hoặc kiểu dữ liệu | Chức năng lỗi | — | — | — | NFR-COM-02 | 4 | 4 | 16 | P2 |
| RSK-MAI-01 | Không truy vết phiên bản | Thiếu commit APK cấu hình | Không tái hiện kết quả | — | — | — | NFR-MAI-01 | 3 | 2 | 6 | P3 |
| RSK-MAI-02 | Không phát hiện hồi quy | Thiếu bộ kiểm thử lặp lại | Lỗi sau thay đổi | — | — | — | NFR-MAI-02 | 4 | 3 | 12 | P2 |
| RSK-MAI-03 | Không tái lập môi trường | Thiếu phiên bản hoặc cấu hình | Kết quả không tái hiện được | — | — | — | NFR-MAI-03 | 4 | 3 | 12 | P2 |
| RSK-MAI-04 | Lỗi chất lượng mã nguồn | Thiếu kiểm tra tự động | Khó bảo trì | — | — | — | NFR-MAI-04 | 3 | 3 | 9 | P3 |
| RSK-MAI-05 | Kiểm thử ảnh hưởng production | Cấu hình môi trường hoặc triển khai sai | Mất hoặc thay đổi dữ liệu thật | — | — | — | NFR-MAI-05 | 5 | 4 | 20 | P1 |
| RSK-AIQ-01 | AI không đạt độ chính xác | Bố cục ảnh và giới hạn mô hình | Giảm độ tin cậy | FR-TXN-06, FR-TXN-07, FR-TXN-08, FR-TXN-09 | BR-TXN-18, BR-TXN-19 | DC-TXN-11, DC-TXN-12, DC-TXN-13 | NFR-AIQ-01, NFR-AIQ-02 | 4 | 4 | 16 | P2 |

### 1.4. Ưu tiên kiểm thử theo rủi ro

| Mức | Định hướng |
|---|---|
| P1 | Kiểm thử trước, bao phủ nghiệp vụ, biên, ngoại lệ, trạng thái và toàn vẹn dữ liệu |
| P2 | Luồng chính, đầu vào không hợp lệ và ngoại lệ đáng kể |
| P3 | Luồng chính và ngoại lệ đại diện |
| P4 | Kiểm thử cơ bản sau các mức cao hơn |

Cùng mức ưu tiên, ưu tiên ảnh hưởng cao hơn. Yêu cầu bắt buộc vẫn phải kiểm thử bất kể điểm rủi ro. Một yêu cầu liên quan nhiều rủi ro được ưu tiên theo mức cao nhất. Các mã liên kết là yêu cầu trực tiếp; rủi ro toàn hệ thống có thể truy vết qua NFR. Điểm số là đánh giá trước kiểm thử, không phải kết quả thực thi. Cập nhật khi yêu cầu, triển khai hoặc phát hiện kiểm thử thay đổi.

## 2. Kế hoạch kiểm thử

### 2.1. Mục tiêu kiểm thử

- Đánh giá mức đáp ứng FR, BR, DC và NFR trong phạm vi đã xác định.
- Xác minh tính đúng đắn của nghiệp vụ, số dư, chuyển tiền, ngân sách, tính khả thi của mục tiêu tiết kiệm và báo cáo; bảo đảm toàn vẹn dữ liệu.
- Đánh giá xác thực, phân quyền, bảo mật, hiệu năng, độ tin cậy, khả dụng, tương thích và khả năng bảo trì.
- Đánh giá chất lượng trích xuất thông tin và phân loại danh mục từ ảnh chuyển khoản bằng AI.
- Cung cấp bằng chứng và xác định hạn chế của phần mềm. Trạng thái triển khai không đồng nghĩa PASS.

### 2.2. Chiến lược kiểm thử

**a. Mức kiểm thử**

| Mức | Đối tượng và mục đích |
|---|---|
| Đơn vị | Logic độc lập của Laravel và Flutter, phép tính, nhánh xử lý và ngoại lệ |
| Tích hợp | Flutter – REST API, Laravel – PostgreSQL, Backend – AI và các thành phần nghiệp vụ |
| Hệ thống | Quy trình nghiệp vụ hoàn chỉnh trên Android và đối chiếu kết quả API, dữ liệu |

**b. Loại kiểm thử**

| Loại | Nội dung |
|---|---|
| Chức năng | Luồng hợp lệ, không hợp lệ, biên, ngoại lệ và trạng thái theo FR, BR, DC |
| Bảo mật | Xác thực, phân quyền, phiên, đầu vào, bảo vệ dữ liệu |
| Hiệu năng | Thời gian phản hồi, tải đồng thời, thông lượng, tỷ lệ lỗi |
| Độ tin cậy | Toàn vẹn, nhất quán, mất kết nối, tránh ghi nhận trùng |
| Khả dụng và tương thích | Tương tác, hiển thị, thiết bị Android và hợp đồng API |
| Khả năng bảo trì | Truy vết phiên bản, khả năng chạy lại bộ kiểm thử |
| Chất lượng AI | Độ chính xác từng trường, danh mục và xử lý đầu vào không hợp lệ |
| Hồi quy | Kiểm tra ảnh hưởng của thay đổi và sửa lỗi |

**c. Phương pháp**

Kết hợp hộp đen và hộp trắng; thủ công cho luồng xuyên suốt, giao diện và tình huống cần quan sát; tự động cho logic, API, phép tính và luồng ổn định cần lặp lại. Ưu tiên P1 đến P4 theo mục 1.4 của tài liệu này. Không loại bỏ yêu cầu bắt buộc hoặc quan trọng vì chưa triển khai. Thiết kế ca, lựa chọn ca tự động hóa và RTM thuộc Chương 2 của báo cáo.

**Phân bổ kiểm thử tự động và thủ công**

Ưu tiên tự động hóa các ca có kết quả kỳ vọng xác định được, có khả năng lặp lại và kiểm soát dữ liệu; không đặt mục tiêu tự động hóa 100%. Lựa chọn ca theo Core + Risk-based + Extended, giữ các ca cơ bản và ưu tiên rủi ro cao.

| Phạm vi | Phương pháp | Công cụ |
|---|---|---|
| Backend Unit, Integration, REST API, database, tính toán tài chính và phân quyền | Tự động | PHPUnit, Laravel Testing, PostgreSQL |
| AI Service và tích hợp Backend–AI | Kết hợp tự động và đánh giá đầu ra theo đáp án tham chiếu | Pytest, PHPUnit; đánh giá thủ công khi cần |
| Frontend Unit và Widget | Tự động | Flutter Test |
| Frontend Integration và System/E2E Android | Kết hợp | Flutter Integration Test, AVD, thiết bị thật |
| UI/UX, khả dụng, quyền camera/thư viện, tương tác và tương thích thiết bị | Chủ yếu thủ công, tự động hóa phần ổn định nếu khả thi | Android Studio, AVD, ADB, thiết bị thật |
| Hiệu năng và hồi quy | Ưu tiên tự động; bổ sung kiểm tra thủ công khi cần | Công cụ đo tải trên môi trường riêng, các bộ test tương ứng |
| Kiểm thử chấp nhận | Chủ yếu thủ công theo kịch bản nghiệp vụ | APK Android, thiết bị thật |

Web UI vẫn ngoài phạm vi. Playwright chỉ hỗ trợ chụp báo cáo HTML của kiểm thử backend, không thực thi ca nghiệp vụ Android hoặc backend. Kiểm thử trên emulator không mặc nhiên là thủ công. Các bộ Flutter và AI tự động là phương án dự kiến, cần xác minh riêng trước khi ghi nhận kết quả.

**d. Áp dụng CI/CD**

CI (Continuous Integration – tích hợp liên tục) tự động kiểm tra mã nguồn và thực thi bộ kiểm thử khi tích hợp thay đổi. CD có hai nghĩa: Continuous Delivery (chuyển giao liên tục, chuẩn bị bản phát hành để triển khai khi được phê duyệt) và Continuous Deployment (triển khai liên tục, tự động đưa bản đạt điều kiện lên môi trường đích).

Theo `.github/workflows/ci.yml` trên nhánh `feature`, GitHub Actions chạy khi push hoặc pull request vào main, develop, feature, frontend, hoặc được kích hoạt thủ công (workflow_dispatch). CI gồm kiểm tra repository, kiểm thử Laravel 12/PHP 8.2 với PostgreSQL 18 độc lập, kiểm tra định dạng Pint và xác minh build Docker backend (không push image). Workflow thực hiện checkout, cài Composer dependencies, tạo cấu hình Laravel, migrate database và chạy `php artisan test`. Chưa có job Flutter hoặc AI trong workflow này; không mặc định các bộ kiểm thử đó đã được tự động hóa trên CI.

Theo `render.yaml` trên nhánh feature, backend triển khai bằng Docker trên Render, có health check /api/health và autoDeployTrigger đặt off. Vì vậy không khẳng định CI thành công sẽ tự động triển khai; việc triển khai cần được kiểm soát riêng. Sau triển khai, thực hiện smoke test, API, tích hợp và kiểm thử hệ thống theo phạm vi. CI không thay thế kiểm thử trên APK và môi trường triển khai thực tế.

**Workflow kiểm thử và thu thập bằng chứng riêng**

Nhánh `testing/backend` có workflow `.github/workflows/backend-testing.yml`, tự kích hoạt khi thay đổi workflow hoặc backend/tests trên nhánh này; có thể kích hoạt thủ công. Job giới hạn đúng nhánh, quyền contents: read, sử dụng PostgreSQL độc lập, không deploy, không push image, không gọi scheduler production và không sửa CI gốc. Runner của workflow riêng được cố định Ubuntu 24.04 để tương thích Playwright; CI gốc giữ nguyên. PHPUnit xuất log và JUnit XML; Python tạo HTML; Playwright chụp ảnh báo cáo; GitHub Artifacts lưu bằng chứng 30 ngày kể cả khi test thất bại. Baseline CI gốc đã thành công; lần đầu workflow riêng thực thi PHPUnit và upload thành công nhưng bước chụp ảnh lỗi do Ubuntu 26.04 không tương thích. Bản sửa runner đã commit, cần xác minh lượt chạy tiếp theo trước khi kết luận cơ chế chụp ảnh hoạt động.

**e. Tổ chức kiểm thử song song theo nhóm chức năng**

Kiểm thử song song (parallel testing) là tổ chức nhiều nhóm ca kiểm thử độc lập để thực thi đồng thời trên các GitHub Actions runner riêng, thay vì chờ hoàn thành toàn bộ một nhóm mới bắt đầu nhóm tiếp theo. Mục tiêu là rút ngắn thời gian thực thi và phân tích, không giảm phạm vi hoặc thay đổi expected đã duyệt. Áp dụng Core + Risk-based + Extended cho từng nhóm; các ca liên chức năng vẫn cần kiểm thử tích hợp và hồi quy chung.

| Nhóm | Nhánh dự kiến | Phạm vi |
|---|---|---|
| AUT | testing/backend | Xác thực và quản lý người dùng |
| ACC | testing/backend-acc | Nguồn tiền |
| CAT | testing/backend-cat | Danh mục |
| TXN | testing/backend-txn | Giao dịch |
| BUD | testing/backend-budget | Ngân sách |
| AI | testing/ai | AI phân tích ảnh chuyển khoản |

Các nhánh ngoài AUT là phương án dự kiến, chưa xác nhận đã tạo hoặc chạy. Ưu tiên AUT, ACC, CAT và AI khi thiết kế đã sẵn sàng. Các nhóm REC, SAV, RPT triển khai tương tự khi đủ điều kiện.

- Baseline: xác định SHA mã nguồn sản phẩm chung trước khi tách nhánh; ghi SHA baseline và SHA thực thi của từng run. Không lấy kết quả từ các phiên bản khác nhau làm một kết quả hồi quy chung.
- Cô lập: mỗi job backend có runner, PostgreSQL service và fixture riêng; dùng cấu hình testing, không dùng production secrets, không deploy, không merge vào feature/main. AI dùng môi trường và dữ liệu kiểm thử riêng. Không chia sẻ trạng thái DB giữa các job.
- Workflow: hiện backend-testing.yml chỉ hỗ trợ testing/backend; cần mở rộng trigger và điều kiện job bằng danh sách nhánh kiểm thử được phép trước khi chạy các nhóm khác. Dùng quyền read-only, upload artifact kể cả khi test FAIL. Có thể dùng filter PHPUnit theo nhóm nếu đã xác minh ánh xạ test; vẫn chạy full suite khi hồi quy tổng hợp. Số job đồng thời phụ thuộc quota runner; job có thể xếp hàng.
- Phân công: mỗi phiên phụ trách file test và TC ID của nhóm mình; không sửa logic sản phẩm hoặc expected. Khi cần sửa file dùng chung, phối hợp tuần tự để tránh xung đột. Không tự động merge các nhánh kiểm thử.
- Kết quả: lưu execution record, evidence và defect theo nhóm/run; một đầu mối tổng hợp 11-test-cases.md, 12-traceability-matrix.md và defect report, đọc phiên bản mới nhất trước khi commit. Giữ lịch sử retest, không ghi đè kết quả cũ; dùng mã TC và DEF duy nhất. Artifact có thời hạn 30 ngày; lưu minh chứng quan trọng trước khi hết hạn.
- Đánh giá: workflow đỏ do một assertion FAIL không có nghĩa toàn bộ TC thất bại. Phân biệt lỗi sản phẩm, lỗi hạ tầng và BLOCKED; ghi trạng thái theo từng TC. Chỉ công bố đã thực thi song song khi có run ID và thời gian thực thi xác nhận. Sau các đợt riêng, tổng hợp và chạy hồi quy trên baseline thống nhất có các test đã tích hợp, không suy diễn độ bao phủ từ số job thành công.

Kiểm thử song song theo nhóm khác với kiểm thử concurrency nghiệp vụ (ví dụ hai request đăng ký cùng email): concurrency phải được thiết kế riêng với các request đồng thời trên cùng dữ liệu kiểm thử để đánh giá tính nhất quán.

### 2.3. Môi trường, công cụ và dữ liệu

**a. Môi trường**

| Môi trường | Cấu hình và phạm vi |
|---|---|
| Local | PHP/Composer, Flutter SDK, database kiểm thử riêng; Unit, Widget, Integration và kiểm thử Android |
| CI | GitHub-hosted runner ubuntu-latest; Laravel 12, PHP 8.2, Composer 2, PostgreSQL 18 service, APP_ENV=testing, database finmate_auth_test; kiểm thử backend và hồi quy tự động |
| Deployed | Backend và AI Service trên Render, PostgreSQL/Neon, APK Android; API, tích hợp, System và E2E với tài khoản kiểm thử riêng |

Môi trường CI độc lập với database triển khai. Có thể xem kết quả hoặc kích hoạt workflow qua trình duyệt mà không cần pull code hay cài SDK trên máy công ty, nếu được cấp quyền. Chỉ sử dụng API triển khai với dữ liệu giả lập và thao tác được phép; kiểm thử tải hoặc phá hoại cần môi trường riêng. Không gọi môi trường triển khai là staging khi chưa xác nhận có staging độc lập.

**Cấu hình đối tượng kiểm thử**

| Thành phần | Cấu hình |
|---|---|
| APK | FinMate 1.0.0, versionCode 1, com.finmate.finmate_app |
| Android | minSdk 24, targetSdk 36, compileSdk 36; targetSdk không phải giới hạn cài đặt trên |
| ABI | arm64-v8a, armeabi-v7a, x86_64 |
| Giả lập | AVD Pixel 4, Pixel 7 với API đại diện |
| Thiết bị vật lý | Điện thoại Android kết nối máy tính qua USB Debugging và ADB |
| Frontend / Backend | Flutter / Laravel REST API |
| Database / Hạ tầng | PostgreSQL / Render và Neon |
| AI | Dịch vụ phân tích ảnh chuyển khoản tích hợp Backend |

Ghi nhận commit phần mềm, APK, model điện thoại, API Level, cấu hình AVD, máy tính, mạng, backend và DB trước đợt chạy. Chỉ sử dụng môi trường được phép và dữ liệu riêng; không kiểm thử tải, phá hoại hoặc xâm nhập gây ảnh hưởng production. Thiết bị thật dùng đánh giá cảm ứng, quyền thiết bị, chọn ảnh, mạng và hiển thị.

**b. Công cụ dự kiến**

| Công cụ | Mục đích |
|---|---|
| PHPUnit | Kiểm thử đơn vị, tích hợp Laravel |
| Pytest | Kiểm thử AI Service dự kiến; chưa xác minh thực thi CI |
| Python / JUnit XML / HTML | Tổng hợp báo cáo kiểm thử tự động |
| Playwright | Chụp ảnh báo cáo HTML, không kiểm thử Web UI |
| GitHub Artifacts | Lưu log, XML, HTML và ảnh theo lần chạy; lưu 30 ngày |
| Flutter Test | Logic Dart và widget |
| Flutter Integration Test | Tự động hóa luồng Android |
| Postman | HTTP request, trạng thái, phản hồi và xác thực API |
| Apache JMeter | Tải đồng thời, độ trễ, thông lượng, tỷ lệ lỗi |
| Android Studio / AVD | Giả lập cấu hình Android |
| ADB | Kết nối thiết bị thật và giả lập, cài APK, log, ảnh và video màn hình |
| Logcat | Phân tích ngoại lệ và nhật ký Android |
| Neon SQL Editor hoặc công cụ PostgreSQL | Đối chiếu dữ liệu khi được cấp quyền |
| Git / GitHub | Quản lý phiên bản và tài liệu |
| GitHub Actions | Điều phối CI, thực thi Laravel test, lưu log và truy vết kết quả theo commit/workflow run |
| Laravel Pint | Kiểm tra định dạng mã backend trên CI |
| Docker Buildx | Xác minh khả năng build image backend trên CI |
| Render Dashboard | Theo dõi triển khai, trạng thái và log dịch vụ |
| Postman Web / Cloud Agent | Gọi API công khai qua trình duyệt nếu được phép, không cần cài đặt local |
| GitHub Issues (đề xuất) | Theo dõi lỗi |

Xác nhận công cụ và phiên bản thực tế trước khi chạy; danh sách không chứng minh đã triển khai tự động hóa. Khi chạy CI, ghi mã Test Case tương ứng, commit SHA, nhánh, workflow run/job, thời điểm, môi trường, kết quả thực tế và log hoặc báo cáo nếu có. Không suy ra mọi Test Case đều PASS chỉ từ trạng thái workflow thành công; đối chiếu từng ca đã thực thi. Phân biệt lỗi sản phẩm với lỗi hạ tầng, cấu hình hoặc dịch vụ ngoài; ca bị chặn ghi Blocked và lý do, chạy lại khi điều kiện được khôi phục. Không lưu token, mật khẩu hoặc dữ liệu nhạy cảm trong repository và bằng chứng.

**Quy tắc thu thập bằng chứng**

Mọi ca đã thực thi phải có kết quả và bằng chứng truy xuất được. Baseline, ca FAIL, BLOCKED, lỗi phát hiện, retest và ca quan trọng (đặc biệt P1/P2, xác thực, phân quyền, số dư, rollback, concurrency, toàn vẹn dữ liệu) lưu ảnh minh chứng khi cần; quay video khi cần tái hiện luồng giao diện hoặc trạng thái thay đổi. PASS thông thường lưu log/kết quả; hồi quy lưu báo cáo tổng hợp. Có thể dùng chung ảnh nếu truy vết rõ từng TC. Với backend, ảnh báo cáo tự động không phải ảnh giao diện sản phẩm; log và XML là bằng chứng chính. Workflow hiện tạo ảnh tổng hợp, chưa xác minh ảnh riêng từng TC. Với Android, ưu tiên tự động thu ảnh/video nếu công cụ hỗ trợ; bổ sung thủ công khi cần.

Đặt tên EV-{TC-ID}-{RUN}-{RESULT}-{STT}.{ext}; baseline dùng BASELINE thay TC-ID. Liên kết TC, commit, run/job, kết quả thực tế và DEF-ID nếu có. Không ghi đè bằng chứng retest, không lưu bí mật hoặc dữ liệu cá nhân. Lưu lâu dài minh chứng cần nộp trước khi Artifacts hết hạn; tài liệu kết quả được commit riêng sau đối chiếu, không cấp quyền ghi cho workflow. Không ghi PASS chỉ từ trạng thái CI; phân biệt lỗi sản phẩm, cảnh báo và lỗi môi trường.

**c. Dữ liệu kiểm thử**

| Nhóm | Dữ liệu chuẩn bị |
|---|---|
| Người dùng | Tài khoản độc lập để kiểm tra xác thực và phân quyền |
| Nguồn tiền | Tiền mặt, ngân hàng, tiết kiệm; nhiều mức số dư |
| Danh mục | Thu, chi, cha và con |
| Giao dịch | Thu, chi, chuyển tiền, quá khứ và tương lai |
| Định kỳ | Chu kỳ, thời điểm và trạng thái khác nhau |
| Ngân sách | Hạn mức, kỳ và mức sử dụng |
| Tiết kiệm | Mục tiêu, thời hạn, tích lũy và dòng tiền dự kiến |
| Báo cáo | Dữ liệu nhiều kỳ |
| AI | 10 ảnh có đáp án tham chiếu |
| Hiệu năng | 1.000 giao dịch/tài khoản; tải 1, 5, 10 người dùng |

Chuẩn bị dữ liệu hợp lệ, không hợp lệ, biên, thiếu và có quan hệ phụ thuộc. Dùng dữ liệu giả lập hoặc đã loại bỏ thông tin nhạy cảm; xác định kết quả kỳ vọng độc lập, cô lập và tái tạo trạng thái trước mỗi lần chạy.

Tập AI gồm 4 ảnh chuyển khoản đi, 3 ảnh nhận chuyển khoản, 1 ảnh hợp lệ thiếu thông tin, 1 ảnh mờ và 1 ảnh không liên quan. Đa dạng ngân hàng và bố cục; xác định đáp án trước khi chạy. Báo cáo số đúng và mẫu số từng trường; không suy rộng kết quả từ mẫu nhỏ.

**d. Điều kiện và tiêu chí đo**

Theo [FR/NFR](05-requirements.md), mục 4:

| Mã | Ngưỡng |
|---|---|
| NFR-PER-01 | p95 đầu cuối ≤ 3 giây |
| NFR-PER-02 | p95 REST API ≤ 2.000 ms |
| NFR-PER-03 | p95 tải tổng quan sau xác thực ≤ 2 giây |
| NFR-PER-04 | Làm mới số dư ≤ 3 giây |
| NFR-PER-05 | 10 người dùng đồng thời trong 5 phút; lỗi ngoài dự kiến ≤ 1%; không mất hoặc trùng dữ liệu |
| NFR-PER-06 | p95 AI ≤ 60 giây |
| NFR-AIQ-01 | Số tiền ≥ 95%; ngày ≥ 90%; loại giao dịch ≥ 90%; nội dung ≥ 85% |
| NFR-AIQ-02 | Danh mục đúng ≥ 85% trên ảnh đủ căn cứ |

p95 là phân vị thứ 95: ngưỡng thời gian phản hồi mà ít nhất 95% số quan sát không vượt quá theo phương pháp nearest-rank. JMeter: ramp-up 30 giây, duy trì 5 phút mỗi mức tải, 3 lần lặp; đo đầu cuối tối thiểu 30 lần/thao tác/môi trường. Ghi p50, p95, p99, trung bình, lớn nhất, thông lượng và tỷ lệ lỗi; tách AI khỏi API thông thường. Độ chính xác AI tính trên ảnh đủ căn cứ từng trường; bỏ sót trường có căn cứ tính sai. 100% đầu vào lỗi không gây crash hoặc tự ghi nhận giao dịch.

**Giả lập phụ thuộc bên ngoài (Mock) trong kiểm thử xác thực Google**

Mock là đối tượng thay thế phụ thuộc thật trong môi trường kiểm thử, cho phép kiểm soát dữ liệu trả về, ngoại lệ và số lần gọi mà không cần gửi yêu cầu tới dịch vụ Google thực tế. Mục đích là kiểm thử logic xử lý của FinMate một cách lặp lại được, không phụ thuộc mạng, tài khoản Google hoặc token thật.

| Mức kiểm thử | Đối tượng giả lập | Phạm vi xác minh |
|---|---|---|
| Integration Test | Interface GoogleIdTokenVerifier, thay thế qua Laravel service container | API, validation, tạo người dùng, dữ liệu mặc định, token phiên và xử lý lỗi xác thực |
| Unit Test | Google SDK Client::verifyIdToken | Logic GoogleTokenVerifier xử lý payload và ngoại lệ SDK |

GoogleTokenVerifier.php hiện khởi tạo trực tiếp new Google\\Client(...) bên trong verify(), không nhận SDK qua constructor. Vì vậy việc thay thế interface GoogleIdTokenVerifier chỉ phù hợp với kiểm thử tích hợp API, không đủ để xác minh logic bên trong GoogleTokenVerifier. Đối với TC-UT-AUT-001 đến TC-UT-AUT-008, ưu tiên thử mock overload của Mockery trong tiến trình PHP cô lập, trước khi class Google\\Client được nạp; kiểm soát cấu hình client_id, fixture payload, thời hạn exp và kỳ vọng lời gọi verifyIdToken. Không sửa mã nguồn sản phẩm để tạo điểm tiêm phụ thuộc chỉ nhằm làm test chạy được.

Các fixture gồm payload hợp lệ, SDK trả false, SDK ném RuntimeException, audience không khớp, token hết hạn, issuer không hợp lệ, email chưa xác minh và thiếu subject. Đối chiếu GoogleIdentity hoặc InvalidGoogleToken theo expected từng TC. Không sử dụng token, thông tin tài khoản hoặc secret thật. Ghi rõ phương pháp mock, dữ liệu đầu vào, kết quả thực tế, run ID và giới hạn trong execution record. Nếu mock không thể cô lập do class đã được nạp hoặc hạn chế môi trường, ghi BLOCKED sau khi xác minh nguyên nhân; không thay expected, không ghi PASS giả định. Lỗi assertion do logic sản phẩm phải được phân tích riêng, không tự động coi là BLOCKED.

Mock SDK không chứng minh chữ ký token thật, kết nối Google hay luồng đăng nhập trên thiết bị hoạt động end-to-end. Các nội dung này cần minh chứng riêng khi thực thi kiểm thử tích hợp thực tế. Phương án mock SDK cho tám UT trên hiện là kế hoạch kỹ thuật, chưa xác nhận thực thi thành công.

**Điều chỉnh phương pháp và môi trường trong quá trình thực thi kiểm thử**

Trong quá trình kiểm thử tự động FinMate, một số phương pháp ban đầu chưa thực thi thành công do hạn chế của môi trường hoặc mã kiểm thử. Nhóm phân tích nguyên nhân, điều chỉnh cách thực hiện và chạy lại trên môi trường cô lập, không thay đổi yêu cầu, kết quả mong đợi hoặc logic sản phẩm để đạt PASS.

| Nội dung | Phương pháp ban đầu và khó khăn | Phương pháp điều chỉnh | Kết quả xác minh |
| --- | --- | --- | --- |
| Thu thập bằng chứng tự động | PHPUnit chạy thành công nhưng Playwright 1.58.2 không hỗ trợ runner Ubuntu 26.04, nên không tạo được ảnh báo cáo. | Cố định runner Ubuntu 24.04; PHPUnit vẫn thực thi test, Playwright chỉ chụp báo cáo HTML. | Run [51251085854](https://github.com/mpiceus/finmate/actions/runs/51251085854): bước chụp ảnh và tải artifact thành công. Chưa kiểm tra trực quan ảnh. |
| UT-AUT-001 đến 008: xác minh Google ID token | Dùng Mockery Overload để thay thế Google Client. SDK đã được nạp trước khi mock, khiến cả 8 UT báo ERROR; chưa kiểm tra được logic cần đánh giá. | Dùng Test Stub kết hợp Process Isolation: mỗi ca chạy trong tiến trình PHP riêng, khai báo Google Client giả lập trước Composer, trả payload hoặc exception theo fixture; gọi GoogleTokenVerifier thật và kiểm tra SDK được gọi đúng một lần. Không gửi request Google thật. | Run [51260242722](https://github.com/mpiceus/finmate/actions/runs/51260242722): cả 8 UT không còn lỗi và không có assertion thất bại. Không chứng minh xác thực chữ ký token thật hoặc kết nối Google thực tế. |
| IT-AUT-004: đăng ký đồng thời | Hai tiến trình PHP độc lập được giải phóng qua barrier để gửi request cùng email. Các assertion số lượng dữ liệu không báo lỗi nhưng cleanup xóa user trước dữ liệu phụ thuộc, vi phạm khóa ngoại. | Giữ phương pháp hai tiến trình; bổ sung kiểm tra môi trường và xóa token, account, category trước user, chỉ với fixture của TC. | Run 51260242722: không còn ERROR; assertion một user, một CASH và 57 danh mục đạt. Hai HTTP status là 500 và 201; cần điều tra 500 riêng, chưa kết luận toàn bộ hành vi concurrency đạt. Barrier không bảo đảm hai thao tác ghi DB thực sự chồng lấn. |
| IT-AUT-038, 061, 066: biên độ dài email | Fixture ban đầu chưa đúng độ dài cần kiểm tra; kết quả không đủ chứng minh biên 255/256 ký tự. | Điều chỉnh chuỗi fixture và kiểm tra độ dài, giữ expected đã duyệt. | AUT-038 không còn thất bại; AUT-061 vẫn nhận 422 thay vì 201 trong run 51260242722. Cần đối chiếu quy tắc email hợp lệ với đặc tả, không tự sửa expected. AUT-066 cần đối soát fixture riêng trước khi chốt. |

Kết quả chạy lại ngày 23/12/2026, run 51260242722, commit a0c0206: 242 phương thức PHPUnit, 1.712 assertions, 0 ERROR, 2 FAIL (AUT-006 và AUT-061). So với attempt 2 của run 51258056155 (242 phương thức, 1.689 assertions, 9 ERROR, 3 FAIL), các lỗi thực thi đã được loại bỏ trong lần chạy mới. Lỗi TXN không tái hiện ở lần chạy mới, chưa đủ căn cứ kết luận đã được khắc phục. Đây là thống kê toàn backend, không phải tỷ lệ PASS của 83 TC AUT. Kết quả chính thức từng TC phải được đối soát và ghi vào Test Execution/RTM.

Bài học: khi kiểm thử không thực thi được, cần phân biệt lỗi môi trường, lỗi fixture, lỗi mã kiểm thử và sai lệch nghiệp vụ. Chỉ điều chỉnh phương pháp hoặc dữ liệu kiểm thử để kiểm tra đúng mục tiêu ban đầu; không thay đổi expected nhằm hợp thức hóa kết quả. Lưu bằng chứng cả lần chưa thành công và lần chạy lại để truy vết.

**Giải thích chuyên sâu các kỹ thuật kiểm thử áp dụng cho AUT**

**a. Test Double và Process Isolation (UT-AUT-001 đến 008)**

Test Double là đối tượng thay thế thành phần phụ thuộc trong kiểm thử. Mock giả lập và kiểm tra tương tác; Stub cung cấp phản hồi định trước; Process Isolation là kỹ thuật cô lập trạng thái thực thi bằng tiến trình độc lập. Với GoogleTokenVerifier, nhóm cần kiểm tra logic xử lý phản hồi SDK mà không phụ thuộc mạng, token thật hoặc dịch vụ Google. Ban đầu dùng Mockery Overload để thay thế Google Client được khởi tạo trực tiếp trong sản phẩm. Tuy nhiên lớp SDK đã được nạp khi bootstrap Laravel, Mockery không thể khai báo lại lớp; cả 8 UT báo ERROR trước khi kiểm tra được logic.

Phương pháp thay thế: PHPUnit tạo tiến trình PHP riêng cho mỗi fixture bằng Symfony Process; khai báo lớp Google Client Stub trước Composer autoload; bootstrap Laravel; gọi GoogleTokenVerifier thật; Stub trả payload hoặc exception định trước; trả kết quả về PHPUnit để đối chiếu expected và kiểm tra SDK được gọi đúng một lần. Các tình huống gồm token hợp lệ (GoogleIdentity), SDK trả false, SDK ném exception, sai audience, hết hạn, sai issuer, email chưa xác minh, thiếu subject (InvalidGoogleToken). Không thay đổi logic sản phẩm hoặc expected. Run 51260242722 xác nhận 8 UT không còn ERROR/FAIL. Ưu điểm: kiểm soát dữ liệu, tái lập, cô lập trạng thái, không cần request Google thật. Giới hạn: không xác minh chữ ký token thật, mạng hoặc luồng Google Sign-in trên thiết bị; không thay thế E2E thực tế.

**b. Concurrency Testing, Parallel Processes và Synchronization Barrier (IT-AUT-004)**

Concurrency Testing đánh giá hành vi khi nhiều tác vụ cùng truy cập tài nguyên dùng chung, nhằm phát hiện race condition, dữ liệu trùng hoặc mất tính toàn vẹn. Với hai request đăng ký cùng email, kiểm thử tuần tự chỉ chứng minh kiểm tra trùng sau khi request đầu hoàn thành, không đánh giá được khả năng cả hai cùng kiểm tra email trước khi một request ghi dữ liệu.

Quy trình: PHPUnit tạo hai worker PHP bằng Symfony Process, mỗi worker khởi tạo Laravel HTTP kernel và kết nối PostgreSQL độc lập; cùng dùng email fixture duy nhất; mỗi worker báo ready và chờ barrier (điểm đồng bộ); tiến trình điều khiển chờ cả hai ready rồi phát tín hiệu go; hai worker xử lý request qua HTTP kernel gần đồng thời; PHPUnit chờ kết quả, ghi HTTP status và truy vấn DB kiểm tra một user, một account CASH và 57 danh mục. Đây là kiểm thử tích hợp qua HTTP kernel, không phải hai kết nối HTTP qua mạng. Không dùng DatabaseTransactions bao quanh hai worker vì cần quan sát dữ liệu commit từ các kết nối độc lập.

Lần đầu các assertion dữ liệu không báo lỗi nhưng cleanup vi phạm khóa ngoại do xóa user trước account. Nhóm giữ phương pháp concurrency, sửa thứ tự dọn token, account, category rồi user, giới hạn theo fixture và kiểm tra môi trường testing. Run 51260242722 xác nhận không còn ERROR/FAIL ở phương thức này; HTTP status 500 và 201, các assertion dữ liệu đạt. Cần điều tra 500 riêng; không tự bổ sung expected HTTP status vào TC. Barrier giúp khởi chạy gần đồng thời nhưng chưa chứng minh thao tác ghi DB chồng lấn; một lần chạy đạt không chứng minh không có race condition. Khác với chạy nhiều nhóm test song song để tiết kiệm thời gian, concurrency ở đây chủ động tạo cạnh tranh trên cùng tài nguyên để đánh giá tính đúng đắn.

**Ghi nhận môi trường ST thực tế ngày 25/12/2026 (nguồn: log PowerShell và PostgreSQL của người kiểm thử)**

| Thành phần | Cấu hình thực tế |
|---|---|
| Hệ điều hành | Windows, PowerShell |
| Nhánh local | testing/system |
| Commit nền | fbc98e78f0f35935d60596e8051456f697c251f5 |
| Flutter / Dart / DevTools | 3.50.4 stable / 3.14.4 / 2.61.0 |
| Thiết bị | Pixel 7 AVD, emulator-5554, API 37 |
| Backend / API | Laravel local; http://10.0.2.2:8000/api/v1 |
| DB | PostgreSQL local, finmate_test, 13 bảng |
| Dữ liệu | Hai user giả lập finmate.st.a@example.com và finmate.st.b@example.com, xác minh bằng SELECT email FROM users |
| Tự động hóa | integration_test và flutter_driver từ Flutter SDK, đã cài dependency |
| Ghi hình | ADB screenrecord v1.4; hỗ trợ --time-limit 0 |
| Minh chứng local | D:/finmate-evidence/system |

Đã mở ứng dụng trên emulator, đăng ký hai tài khoản và xác minh dữ liệu trong DB local. Đây là xác minh môi trường ban đầu, không phải kết quả PASS của TC-ST chính thức. Chưa xác nhận video phát được, chưa chạy script ST. API 37 nằm ngoài phạm vi tương thích API 24–36 dự kiến; ghi nhận là môi trường bổ sung, không thay thế phạm vi đã lập kế hoạch.

Working tree chưa sạch: backend/tests/TestCase.php, frontend/android/settings.gradle.kts, frontend/pubspec.lock, frontend/pubspec.yaml có thay đổi local phục vụ thiết lập. Commit nền không đại diện đầy đủ bản chạy thực tế; cần lưu diff/commit script và cấu hình trước đợt chạy chính thức. Không đưa secret, thư mục build hoặc video vào Git. Dùng chung finmate_test cho UT/IT/ST theo thứ tự, không chạy đồng thời; dừng backend trước UT/IT có thao tác DB và xác minh fixture trước ST. Không dùng DB production. Nhánh testing/system hiện được xác nhận ở local, chưa xác nhận push.

### 2.4. Phân công và tiến độ

**a. Phân công**

| Công việc | Phụ trách chính | Phối hợp |
|---|---|---|
| Rà soát yêu cầu, Test Plan | Nguyễn Gia Linh | Nguyễn Gia Nhi |
| Unit Backend, API, DB, bảo mật, hiệu năng | Nguyễn Gia Linh | Nguyễn Gia Nhi |
| Unit Frontend, Android giả lập và thật, khả dụng, tương thích | Nguyễn Gia Nhi | Nguyễn Gia Linh |
| Test Conditions, Test Cases, RTM, nghiệp vụ xuyên suốt, AI, tự động hóa, quản lý lỗi, hồi quy, báo cáo | Cả hai | Rà soát chéo |

**b. Tiến độ dự kiến (22–30/12/2026)**

| ID | Công việc | Bắt đầu | Kết thúc | Số ngày | Phụ trách | Tiền nhiệm |
|---|---|---|---|---:|---|---|
| TP-01 | Rà soát yêu cầu | 22/12 | 22/12 | 1 | Gia Linh | — |
| TP-02 | Test Plan | 22/12 | 22/12 | 1 | Gia Linh | TP-01 |
| TP-03 | Test Conditions | 22/12 | 23/12 | 2 | Cả hai | TP-02 |
| TP-04 | Test Cases | 23/12 | 24/12 | 2 | Cả hai | TP-03 theo nhóm |
| TP-05 | RTM | 24/12 | 25/12 | 2 | Cả hai | TP-04 theo nhóm |
| TP-06 | Môi trường, dữ liệu | 22/12 | 24/12 | 3 | Cả hai | TP-02 |
| TP-07 | Bộ kiểm thử tự động | 24/12 | 26/12 | 3 | Cả hai | TP-04, TP-06 theo nhóm |
| TP-08 | Thực hiện kiểm thử | 25/12 | 28/12 | 4 | Cả hai | TP-04, TP-06 |
| TP-09 | Ghi nhận, xử lý lỗi | 25/12 | 29/12 | 5 | Cả hai | Song song TP-08 |
| TP-10 | Kiểm thử lại, hồi quy | 28/12 | 29/12 | 2 | Cả hai | Sau từng đợt sửa |
| TP-11 | Tổng hợp báo cáo | 29/12 | 30/12 | 2 | Cả hai | TP-05, TP-07, TP-08; hoàn tất sau TP-10 |

Số ngày tính theo lịch, gồm cuối tuần. Các công việc chồng lấn được thực hiện theo nhóm đã sẵn sàng. Đây là kế hoạch, không phải tiến độ thực tế.

### 2.5. Điều kiện bắt đầu, kết thúc, tạm dừng và tiếp tục

**Bắt đầu:** yêu cầu và tiêu chí rõ; ca của đợt chạy đã rà soát; phiên bản, môi trường, công cụ, dữ liệu và quyền truy cập sẵn sàng; bảo đảm an toàn dữ liệu.

**Kết thúc:**

| Tiêu chí | Mục tiêu |
|---|---|
| Bao phủ yêu cầu trong phạm vi bằng ca kiểm thử | 100% |
| Bao phủ rủi ro P1, P2 bằng ca kiểm thử | 100% |
| Ca ưu tiên P1 được thực thi | 100% |
| Lỗi S1 chưa khắc phục | 0 để kết luận đạt |
| Lỗi S2 chưa khắc phục | Đánh giá ảnh hưởng và quyết định rõ ràng |
| Lỗi đã sửa | 100% được kiểm thử lại |
| NFR | Đối chiếu ngưỡng tương ứng |
| Ca chưa chạy hoặc bị chặn | Ghi rõ lý do, không tính PASS |

Các ca còn lại được thực hiện hoặc ghi lý do chưa thực hiện; tổng hợp kết quả, độ bao phủ, lỗi tồn đọng và giới hạn. Có thể kết thúc đợt chạy để báo cáo dù chưa đạt tiêu chí chất lượng; phải nêu rõ tiêu chí không đạt và rủi ro còn lại. Không kết luận đạt khi yêu cầu bắt buộc chưa đáp ứng.

**Tạm dừng:** môi trường không khả dụng, lỗi chặn, dữ liệu sai lệch, nguy cơ bảo mật hoặc mất dữ liệu, thay đổi yêu cầu đáng kể. Phần độc lập và an toàn có thể tiếp tục.

**Tiếp tục:** nguyên nhân được khắc phục hoặc kiểm soát, xác minh lại phiên bản, môi trường và dữ liệu; xác định ca bị ảnh hưởng cần chạy lại.

### 2.6. Quản lý lỗi và kiểm thử lại

**a. Biểu mẫu Defect Register**

Mỗi dòng là một lỗi. Mã DEF-[GROUP]-[NNN], GROUP kế thừa nhóm nghiệp vụ hoặc chất lượng, NNN là số thứ tự ba chữ số trong nhóm.

| STT | Trường | Nội dung |
|---:|---|---|
| 1 | Defect ID | Mã duy nhất |
| 2 | Summary | Tiêu đề |
| 3 | Module | Phân hệ |
| 4 | Requirement ID | Yêu cầu liên quan |
| 5 | Test Case ID | Ca phát hiện lỗi |
| 6 | Environment | Môi trường |
| 7 | Build/Version | Phiên bản |
| 8 | Preconditions | Điều kiện ban đầu |
| 9 | Test Data | Dữ liệu |
| 10 | Steps to Reproduce | Bước tái hiện |
| 11 | Expected Result | Kỳ vọng |
| 12 | Actual Result | Thực tế |
| 13 | Evidence | Bằng chứng |
| 14 | Severity | Mức nghiêm trọng |
| 15 | Priority | Ưu tiên sửa |
| 16 | Status | Trạng thái |
| 17 | Reported By | Người phát hiện |
| 18 | Assigned To | Người xử lý |
| 19 | Reported Date | Ngày ghi nhận |
| 20 | Resolved Date | Ngày khắc phục |
| 21 | Retest Result | Kết quả kiểm thử lại |
| 22 | Closed Date | Ngày đóng |
| 23 | Notes | Ghi chú |

**b. Phân loại**

| Severity | Tiêu chí |
|---|---|
| S1 Critical | Mất dữ liệu, truy cập trái phép, sai lệch tài chính nghiêm trọng hoặc hệ thống không thể sử dụng |
| S2 Major | Chức năng quan trọng không hoạt động hoặc xử lý sai nghiệp vụ |
| S3 Minor | Ảnh hưởng một phần nhưng vẫn sử dụng được |
| S4 Trivial | Lỗi trình bày nhỏ, không ảnh hưởng đáng kể nghiệp vụ |

| Priority | Tiêu chí |
|---|---|
| P1 Urgent | Xử lý ngay |
| P2 High | Xử lý trong đợt hiện tại |
| P3 Medium | Xử lý theo kế hoạch |
| P4 Low | Có thể trì hoãn sau đánh giá |

Severity và Priority được đánh giá riêng. Defect Priority không đồng nhất với ưu tiên Risk Register.

**c. Quy trình**

New → Open → In Progress → Fixed → Retest → Closed. Người kiểm thử ghi nhận, xác minh tái hiện, phân loại và chuyển người phụ trách. Sau sửa lỗi, kiểm thử lại trên phiên bản xác định và thực hiện hồi quy các phần bị ảnh hưởng. Nếu không đạt, chuyển Reopened rồi xử lý lại. Các trạng thái Rejected, Duplicate, Deferred, Cannot Reproduce phải có lý do. Chỉ đóng lỗi đã sửa khi xác nhận đạt tiêu chí liên quan. Bảng lỗi thực tế, bằng chứng và kết quả thuộc Chương 3 của báo cáo.


### Giao thức đo hiệu năng (PER)

- Môi trường kiểm thử riêng: Laravel, PostgreSQL với dữ liệu giả lập; Flutter release trên Android Emulator hoặc thiết bị Android. Không chạy tải trên production. Môi trường riêng chưa được xác nhận.
- Tải cơ sở: 1 người dùng. Tải đồng thời: 10 người dùng, tăng tải 30 giây, duy trì 5 phút, giảm tải 30 giây; 3 lần chạy mỗi kịch bản.
- Đo đầu cuối tối thiểu 30 lần mỗi kịch bản; ghi p95, trung bình, throughput, tỷ lệ lỗi và đối soát dữ liệu. Ghi rõ thiết bị, cấu hình, phiên bản, dữ liệu, mạng và thời điểm đo.
- Công cụ dự kiến: k6, Flutter DevTools, Flutter Integration Test. Chưa có script tải hoặc integration test riêng trong repo tại thời điểm rà soát.
- không tự ý loại kết quả hoặc thay đổi ngưỡng NFR. Dùng token cấp trước cho tải nghiệp vụ; không tính request chuẩn bị vào cửa sổ đo.
- PER-001, PER-002, PER-005 là điều kiện tổng quát; liên kết các điều kiện chi tiết để tránh thực thi trùng. PER-006 tạm hoãn cùng AI.


### Lưu ý kiểm thử độ tin cậy

Giao dịch thường chưa thấy cơ chế idempotency key trong đường xử lý đã rà soát; mất response sau commit và gửi lại có nguy cơ tạo trùng. Giữ yêu cầu REL-05, xác minh bằng kiểm thử trên môi trường riêng. Script sao lưu migration không chứng minh khả năng khôi phục định kỳ; RPO/RTO chưa được đặc tả.


### Danh mục yêu cầu loại trừ khỏi kiểm thử phiên bản hiện tại

| Mã | Lý do |
|---|---|
| FR-AUT-03, FR-AUT-04, FR-AUT-07, FR-AUT-08 | Xác thực Facebook và Apple ID: chức năng bổ sung chưa triển khai. |
| FR-ACC-09, FR-ACC-10, FR-TXN-18, FR-TXN-19, FR-TXN-20 | Kết nối và đồng bộ ngân hàng: chức năng mở rộng chưa triển khai. |
| FR-BUD-02 | Ngân sách theo danh mục: chức năng bổ sung chưa triển khai. |
| FR-RPT-07 | Biến động số dư theo thời gian: chức năng bổ sung chưa triển khai. |
| BR-ACC-13, BR-TXN-21, BR-TXN-22 | Quy tắc thuộc chức năng đồng bộ ngân hàng ngoài phạm vi. |

AI vẫn thuộc phạm vi đặc tả; thiết kế chi tiết và thực thi AI được tạm hoãn.


### Nghiên cứu tình huống thực thi AUT: kiểm thử biên email và phân tích nguyên nhân gốc (23/12/2026)

Mục tiêu: xác minh DC-AUT-02 theo RFC 5321/5322 và giới hạn nhãn DNS, không lấy hành vi thư viện làm oracle. Giới hạn SMTP 254 octet, local-part 64, nhãn DNS 63; dùng ASCII để số ký tự bằng số octet.

| Giai đoạn | Kỹ thuật và cách thực hiện | Kết quả và quyết định |
|---|---|---|
| 1 | Kiểm thử hộp đen, phân tích giá trị biên (BVA): gửi email gần giới hạn vào API đăng ký, so sánh HTTP và DB với expected. | Fixture ban đầu sai độ dài, sửa dữ liệu đo bằng strlen; sau khi thống nhất chuẩn 254, email 253/254 vẫn trả 422. Không hạ giới hạn để đạt PASS. |
| 2 | Kiểm thử chẩn đoán và cô lập lỗi (fault isolation): kiểm tra độc lập Egulias RFCValidation, Laravel email và max:255; thay đổi tổng độ dài và local-part. | Rule email từ chối trong khi max:255 đạt; mã lỗi 245 LabelTooLong dù từng nhãn không vượt 63. Run 51263397832. |
| 3 | Thí nghiệm đối chứng (controlled experiment): cố định tổng 254 và local-part 64, thay đổi độ dài từng nhãn, ký tự giống/khác. | 63,63,57,3 bị từ chối; 63,62,58,3 được chấp nhận. Không phải giới hạn tổng thấp hơn 254. Run 51266154049. |
| 4 | Phân tích hộp trắng hỗ trợ RCA: đọc parser thực tế trên CI bằng ReflectionClass, đối chiếu luồng xử lý với kết quả đối chứng. | DomainPart.php 293–313: reset label rồi nối dấu chấm ở dòng 301, khiến nhãn tiếp theo 63 thành 64 (off-by-one). Các cấu trúc 62,63,58,3 và 63,57,63,3 cũng bị từ chối. Run 51268324786. |
| 5 | Kiểm tra giả thuyết ngược, cô lập biên tổng: dùng nhãn không kích hoạt lỗi parser, so sánh 254/255/256. | Laravel email chấp nhận 255 và 256 ở tầng cú pháp; max:255 chặn 256 nhưng không chặn 255. TC 073 cũ từ chối 255 vì lỗi nhãn, chưa chứng minh biên tổng đúng. |
| 6 | Integration Test đối chứng: POST đăng ký 254 và 255 với nhãn 63,62,58/59,3, kiểm tra HTTP và tồn tại người dùng. | Commit 884b8b7, run 51270637308 hoàn tất: 254 PASS (201, DB có user); 255 FAIL (201 thay vì 422, persisted=1). |

Kết luận: một lỗi từ chối dữ liệu hợp lệ đã được xác nhận ở API và truy đến thư viện (DEF-AUT-002); lỗi chấp nhận quá giới hạn đã xác nhận ở validation, API và DB (DEF-AUT-003). Hai lỗi có nguyên nhân độc lập. BVA cần kiểm soát các ràng buộc đồng thời để tránh một lỗi che khuất lỗi khác. Các thí nghiệm chẩn đoán không tự động tính là TC chính thức hoặc tăng độ bao phủ RTM; cần cập nhật thiết kế và kết quả sau đối soát. Không sửa logic sản phẩm, không xóa FAIL lịch sử. Severity S3 (Minor), Priority P3 (Medium) của DEF-AUT-002/003 đã được duyệt ngày 23/12/2026. Xem 13-defect-report.md và các run liên kết.

Bằng chứng xác nhận cuối: [run 51270637308](https://github.com/mpiceus/finmate/actions/runs/51270637308), [artifact](https://github.com/mpiceus/finmate/actions/runs/51270637308/artifacts/17636552490). 247 tests, 1725 assertions, 4 failures; không execution error. Không sửa sản phẩm.

Quyết định đánh giá ảnh hưởng: hai lỗi email được phân loại S3/P3 do phạm vi dữ liệu biên hẹp, không có bằng chứng ảnh hưởng diện rộng. Giá trị của nghiên cứu tình huống là phát hiện defect masking và phân biệt lỗi cú pháp nhãn với lỗi giới hạn tổng; không đánh đồng số test FAIL với số defect. Giữ nguyên sản phẩm và lịch sử thực thi; đồng bộ TC/RTM sau khi chuẩn hóa DC và thống nhất mã TC bổ sung.


## Kế hoạch theo phiên bản

| Hạng mục | V1 | V2 |
|---|---|---|
| UT/IT BE | Trừ AI; gồm Google BE | AI lần đầu và hồi quy theo ảnh hưởng |
| UT/IT FE | Trừ Google và AI | Google/AI lần đầu và hồi quy |
| ST | Thực thi sau smoke | Hồi quy theo ảnh hưởng và chức năng mới |
| Retest | Khi có sửa lỗi | Khi có sửa lỗi |
| Nhánh | testing/backend, testing/frontend | Dự kiến testing/system |
| Báo cáo | Kết quả V1 và evidence | Kết quả V2 riêng, không ghi đè V1 |

Mẫu bảng, revision và cách thống kê: [baseline](10b-test-baselines.md).


### Quy tắc lưu kết quả thực thi và minh chứng chung
Áp dụng [10d-execution-log-rules.md](10d-execution-log-rules.md): XML gốc theo Run ID là minh chứng tự động chính; bảng TC lưu verdict chính thức, metadata dùng chung theo run. Không bắt buộc bảng Execution Log riêng; giữ lịch sử cũ, không ghi đè minh chứng, không suy PASS từ thiếu đối chứng.


### Quy tắc định danh và truy vết ST liên chức năng

- Mã `TC-ST-{Nhóm chức năng chính}-{STT}` theo mục tiêu kiểm thử nghiệp vụ trọng tâm, không theo màn hình bắt đầu hoặc số nhóm tham gia. Ghi riêng nhóm chính và các nhóm phối hợp trong thiết kế chi tiết.
- Một TC có thể ánh xạ nhiều BP/FR/BR/DC và nhiều nhóm chức năng trong RTM. Thống kê TC và kết quả đúng một lần theo nhóm chính; độ bao phủ ghi nhận mọi điều kiện thực sự được kiểm chứng.
- Defect phân nhóm theo chức năng xảy ra lỗi đã xác minh, có thể khác nhóm chính của TC; liên kết mã TC với defect hiện có nếu trùng nguyên nhân, không nhân bản defect.
- Ví dụ: TC-ST-TXN-002 ghi nhận khoản chi, phối hợp ACC/BUD/RPT; TC-ST-REC-005 xác nhận kỳ, phối hợp TXN/ACC/RPT. Các ánh xạ chỉ được xác nhận theo oracle thực tế, không suy diễn từ tên nhóm.
- Giữ nguyên mã, kết quả, minh chứng AUT/ACC/CAT/TXN đã thiết kế hoặc đang chạy. Không yêu cầu dừng TXN hay chạy lại chỉ vì chuẩn hóa tài liệu. Nếu mở rộng mục tiêu/luồng, quản lý revision hoặc TC mới phù hợp và không kế thừa PASS chưa kiểm chứng.

Chi tiết thiết kế: [System Test](11b-system-test-cases.md).

### Bổ sung môi trường ST Android thật — 27/12/2026

| Môi trường | Thiết bị | Kết nối backend local | Trạng thái |
|---|---|---|---|
| ENV-ST-V1-LOCAL (emulator) | Pixel 7 AVD, API37 | http://10.0.2.2:8000/api/v1 | Giữ nguyên |
| ENV-ST-V1-USB | Samsung Galaxy S7 Edge SM-G935F, Android 8.0 API26, ARM64 | USB debugging, adb reverse tcp:8000 tcp:8000; http://127.0.0.1:8000/api/v1 | Đã thực thi TXN: 9 PASS/1 FAIL tích lũy |

Windows PowerShell, Flutter integration_test, Laravel local cổng 8000, PostgreSQL finmate_test dự kiến (metadata DB chưa xác minh). Kiểm tra adb devices -l, flutter devices, health check và fixture trước chạy. Runner testing/system tự chọn URL theo -Device và thiết lập reverse; ví dụ .\\scripts\\run-st.ps1 -Module TXN -Device <device-id>. Không dùng production, không reset DB, không gỡ app cá nhân. Cài đặt công cụ API có thể song song; thực thi API/ST cần cô lập backend/DB hoặc chạy tuần tự. Lỗi kết nối TXN đã vượt qua retest, nguyên nhân chưa xác minh. Không suy tương thích mọi Android từ một model.

Minh chứng UT/IT/ST/API lưu local và sao lưu Drive theo [10d](10d-execution-log-rules.md); Git chỉ lưu tài liệu/script/chỉ mục, không bắt buộc raw XML. Backup chưa xác nhận.


## Tổng kết ST chức năng V1 — 27/12/2026
Đóng đợt thực thi chức năng BL-01, không đồng nghĩa nghiệm thu sản phẩm hoặc hoàn tất V2. Đếm TC duy nhất theo bảng thiết kế và kết quả cuối, không đếm retest. PARTIAL gồm script PASS nhưng thiếu oracle thiết kế.

| Nhóm | Thiết kế | Thực thi | PASS | FAIL | PARTIAL | NOT RUN |
|---|---:|---:|---:|---:|---:|---:|
| AUT | 12 | 8 | 5 | 0 | 3 | 4 |
| ACC | 10 | 8 | 5 | 3 | 0 | 2 |
| CAT | 7 | 7 | 2 | 5 | 0 | 0 |
| TXN | 39 | 10 | 9 | 1 | 0 | 29 |
| REC | 24 | 6 | 5 | 0 | 1 | 18 |
| BUD | 16 | 10 | 7 | 2 | 1 | 6 |
| SAV | 34 | 8 | 6 | 2 | 0 | 26 |
| RPT | 25 | 8 | 6 | 0 | 2 | 17 |
| Tổng chức năng | 167 | 65 | 45 | 13 | 7 | 102 |
| REL/USA/COM | 27 | 0 | 0 | 0 | 0 | 27 |
| Tổng danh mục ST | 194 | 65 | 45 | 13 | 7 | 129 |

PASS đầy đủ 45/65 = 69.23%; FAIL 13/65 = 20%; PARTIAL 7/65 = 10.77%; không còn ERROR/BLOCKED cuối trong 65 TC. Phạm vi thực thi 65/167 = 38.92% thiết kế chức năng; 65/194 = 33.51% toàn danh mục. NOT RUN gồm không chọn và hoãn V2, không phải FAIL. PARTIAL: AUT-001/002/008 thiếu DB, REC-007 thiếu bổ sung tiền và xác nhận lại, BUD-015 thiếu UI, RPT-003/009 thiếu oracle tương lai trong kỳ/tỷ trọng tổng 0. REL/USA/COM chưa thực thi theo bảng ST; AI V2 và kiểm thử phi chức năng riêng không cộng vào đây. 13 FAIL liên kết 9 defect duy nhất: DEF-ACC-003/004, DEF-CAT-001/003/004, DEF-TXN-002, DEF-BUD-005/006, DEF-SAV-003. Giữ Open, không tạo trùng. SAV-023 PASS cuối XML 205719-892. Không sửa sản phẩm. Minh chứng theo nhật ký từng nhóm; XML local và artifact CI có giới hạn lưu trữ, chưa xác minh backup toàn bộ. V2 cần phân tích ảnh hưởng và retest defect; không tuyên bố đạt tiêu chí nghiệm thu khi còn lỗi mở.


## Kế hoạch kiểm thử hồi quy — 28/12/2026
Chi tiết thiết kế, phân tích diff, TC gốc và script ứng viên: [15-regression-testing.md](15-regression-testing.md).

| Đợt | Mục tiêu | Phạm vi | Điều kiện bắt đầu | Điều kiện kết thúc |
|---|---|---|---|---|
| A (đề xuất cũ, không chọn) | Hồi quy BL-01 → BL-02 sau bổ sung Google/AI | IT AUT/TXN và thành phần ảnh hưởng; Google BE hồi quy, Google FE/AI BE/FE kiểm thử lần đầu nếu chưa có evidence IT | Chốt SHA tích hợp, môi trường test, smoke, ánh xạ TC/script | Đối soát XML, verdict từng TC, RTM, defect, rủi ro còn lại |
| B (phạm vi hiện tại) | Xác nhận sửa defect và hồi quy lân cận | Một defect đã xác nhận, nhóm chức năng chịu ảnh hưởng | Chọn defect, tái hiện FAIL, xác định diff sửa | Retest và regression có evidence; cập nhật defect |

Đợt A là phương án lịch sử, không triển khai riêng theo phạm vi hiện tại; ưu tiên đợt B. Dùng nhánh test riêng, không merge production. CI PHP 8.2/PostgreSQL 18 và Flutter khi cần; Google fake verifier, AI HTTP fake, không gọi dịch vụ thật. Không chạy lại bộ ảnh AI thật hoặc ST trong đợt IT này; ghi rõ giới hạn, không tuyên bố coverage ST hồi quy. Giữ TC gốc và lịch sử V1; thống kê riêng kiểm thử lần đầu, hồi quy và retest. Không đặt số ca cố định trước khi đối chiếu assertion và rủi ro. Hiện chưa nhận evidence hồi quy từ nhóm phụ trách; PR #5 đã tích hợp FE trên nhánh testing/regression-v2, chưa xác nhận SHA thực thi của nhóm. Không thay đổi logic sản phẩm trong đợt A.

## Quyết định chuẩn hóa phạm vi — 28/12/2026
Áp dụng thay cho các đề xuất hồi quy V1 → V2 và ST V2 ở các mục lịch sử phía trên. BL-01 (V1): UT/IT/ST chức năng cơ bản, Google BE đã thuộc phạm vi V1; ST V1 đã đóng đợt thực thi theo 11b, không đồng nghĩa nghiệm thu. BL-02 (V2): Google FE và AI là phạm vi chức năng nâng cao; AIQ giữ nhãn IT gốc, bảo mật và hiệu năng theo evidence riêng. Không mặc định tất cả Google/AI IT đã chạy. Không bố trí đợt hồi quy nâng cấp riêng V1 → V2 trong phạm vi hiện tại; rủi ro ảnh hưởng chức năng cũ chưa được chứng minh đầy đủ, ghi giới hạn báo cáo. BL-03 (V2.1, nhãn kiểm thử dự kiến): V2 sau sửa defect; nhóm phụ trách gom script/sửa lỗi/thực thi hồi quy, chưa xác nhận nhánh, SHA, defect hoặc kết quả. Tái hiện trên V2, lấy đối chứng TC liên quan trước sửa, retest và regression sau sửa; phạm vi cuối theo diff, evidence và yêu cầu giảng viên. Không sửa lịch sử V1/V2, không suy PASS, không tạo mã TC trùng. Mốc tích hợp tham khảo PR #5 ab7fa3a654b6e4424af4c41008161dc21feae782 không mặc định là SHA chạy thực tế của nhóm. Kế hoạch có thể cập nhật nếu giảng viên yêu cầu hồi quy toàn bộ.
