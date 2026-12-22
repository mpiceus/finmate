# Kế hoạch kiểm thử FinMate

[Chỉ mục](README.md) · [Ca kiểm thử](11-test-cases.md)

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
| RSK-CAT-02 | Sai phân cấp | Kiểm tra tham chiếu thiếu | Sai cấu trúc tổng hợp | FR-CAT-03, FR-CAT-04, FR-CAT-06 | BR-CAT-03, BR-CAT-04 | DC-CAT-05, DC-CAT-06 | NFR-SEC-06 | 3 | 3 | 9 | P3 |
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
| RSK-BUD-02 | Sai ngân sách khả dụng | Bỏ sót hoặc trùng phân bổ | Sai khả năng chi tiêu | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | DC-BUD-02, DC-BUD-06 | NFR-REL-02, NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-BUD-03 | Sai khả năng chi mỗi ngày | Sai số ngày hoặc công thức | Mức chi không phù hợp | FR-BUD-13 | BR-BUD-12 | DC-BUD-02, DC-BUD-03, DC-BUD-04, DC-BUD-06 | NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-BUD-04 | Sai cảnh báo | Sai so sánh ngưỡng | Không nhận biết vượt hạn mức | FR-BUD-09, FR-BUD-14 | BR-BUD-08, BR-BUD-13 | DC-BUD-05, DC-BUD-06 | NFR-REL-02 | 3 | 3 | 9 | P3 |
| RSK-BUD-05 | Ngân sách chồng lấn | Kiểm tra giao khoảng thiếu | Sai phạm vi tính | FR-BUD-01, FR-BUD-10 | BR-BUD-02, BR-BUD-03 | DC-BUD-03, DC-BUD-04, DC-BUD-07 | NFR-SEC-06 | 4 | 3 | 12 | P2 |
| RSK-SAV-01 | Tích lũy vượt giới hạn | Kiểm tra đóng góp thiếu | Sai tiền dành riêng | FR-SAV-02 | BR-ACC-12, BR-SAV-04, BR-SAV-05, BR-SAV-06, BR-SAV-07, BR-SAV-08, BR-SAV-09 | DC-SAV-06, DC-SAV-07, DC-SAV-12 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-SAV-02 | Giải phóng sai | Sai khoản còn lại hoặc nguồn | Sai số dư khả dụng | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12 | DC-SAV-10, DC-SAV-11 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-SAV-03 | Sai tiến độ và mức tiết kiệm | Sai công thức thời hạn hoặc làm tròn | Sai đánh giá tiến độ | FR-SAV-05, FR-SAV-10 | BR-SAV-13, BR-SAV-14, BR-SAV-15, BR-SAV-18 | DC-SAV-02, DC-SAV-04, DC-SAV-12 | NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-SAV-04 | Sai đánh giá khả thi | Thiếu dự báo thu chi và phân bổ | Kế hoạch không phù hợp | FR-SAV-11, FR-SAV-12, FR-BUD-12 | BR-SAV-19, BR-SAV-20, BR-BUD-10, BR-BUD-11 | DC-SAV-02, DC-SAV-04, DC-SAV-12, DC-BUD-02, DC-BUD-06 | NFR-REL-02 | 4 | 5 | 20 | P1 |
| RSK-SAV-05 | Hoàn thành sai | Thiếu kiểm tra điều kiện và giới hạn chi | Sai tích lũy và chi tiêu | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-TXN-20 | DC-SAV-13, DC-SAV-14, DC-SAV-15, DC-SAV-16, DC-SAV-17 | NFR-REL-02, NFR-REL-06 | 5 | 4 | 20 | P1 |
| RSK-SAV-06 | Hủy không giải phóng đúng | Sai trạng thái hoặc tiền dành riêng | Sai số dư khả dụng | FR-SAV-09 | BR-SAV-03, BR-SAV-24 | DC-SAV-12 | NFR-REL-02 | 5 | 4 | 20 | P1 |
| RSK-SAV-07 | Đề xuất điều chỉnh sai | Thiếu điều kiện và thứ tự ưu tiên | Giảm hiệu quả kế hoạch | FR-SAV-13 | BR-SAV-19, BR-SAV-20, BR-CAT-05 | DC-CAT-04, DC-CAT-07 | — | 3 | 4 | 12 | P2 |
| RSK-RPT-01 | Sai thu chi dòng tiền | Sai loại trạng thái hoặc phạm vi | Sai tình hình tài chính | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07 | DC-RPT-01, DC-RPT-02, DC-RPT-04 | NFR-REL-02, NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-RPT-02 | Cộng trùng cha con | Tổng hợp không loại trùng | Sai cơ cấu thu chi | FR-RPT-06 | BR-RPT-08, BR-RPT-09, BR-CAT-03 | DC-CAT-05, DC-CAT-06 | NFR-REL-02 | 4 | 4 | 16 | P2 |
| RSK-RPT-03 | Sai kỳ báo cáo | Sai ranh giới thời gian | Thống kê sai kỳ | FR-RPT-08 | BR-RPT-02, BR-RPT-03 | DC-RPT-01, DC-RPT-02, DC-RPT-03 | NFR-REL-02 | 4 | 3 | 12 | P2 |
| RSK-RPT-04 | Biểu đồ sai dữ liệu | Sai ánh xạ hoặc cập nhật | Hiểu sai thống kê | FR-RPT-05, FR-RPT-06, FR-RPT-09, FR-RPT-10, FR-RPT-11 | BR-RPT-07, BR-RPT-08, BR-RPT-09, BR-RPT-10, BR-RPT-11 | DC-RPT-03 | NFR-REL-02, NFR-USA-03 | 3 | 3 | 9 | P3 |
| RSK-SEC-01 | Truy cập dữ liệu người khác | Thiếu kiểm tra sở hữu | Vi phạm riêng tư | FR-AUT-10, FR-ACC-04, FR-TXN-12, FR-REC-10, FR-BUD-08, FR-SAV-07 | BR-AUT-03, BR-TXN-03, BR-RPT-01 | DC-COM-01, DC-COM-02, DC-COM-03 | NFR-SEC-01, NFR-SEC-02 | 5 | 4 | 20 | P1 |
| RSK-SEC-02 | Rò rỉ dữ liệu nhạy cảm | Lưu trữ hoặc truyền tải không an toàn | Mất an toàn tài khoản | FR-AUT-01, FR-AUT-05, FR-AUT-06, FR-AUT-12 | BR-AUT-02, BR-AUT-05 | DC-AUT-05, DC-AUT-07, DC-AUT-08, DC-AUT-09, DC-AUT-11 | NFR-SEC-03, NFR-SEC-04, NFR-SEC-08 | 5 | 3 | 15 | P2 |
| RSK-SEC-03 | Khai thác đầu vào | Kiểm tra hoặc truy vấn không an toàn | Thay đổi trái phép | FR-AUT-05, FR-TXN-01, FR-TXN-13 | — | DC-AUT-02, DC-TXN-09, DC-TXN-10, DC-TXN-14, DC-COM-01, DC-COM-04, DC-COM-05 | NFR-SEC-06, NFR-SEC-07 | 5 | 3 | 15 | P2 |
| RSK-PER-01 | Phản hồi chậm | Truy vấn lớn hoặc độ trễ mạng | Gián đoạn sử dụng | FR-TXN-04, FR-TXN-11, FR-RPT-01 | — | DC-COM-04, DC-COM-05 | NFR-PER-01, NFR-PER-02, NFR-PER-03, NFR-PER-04 | 3 | 4 | 12 | P2 |
| RSK-PER-02 | Không đáp ứng tải | Giới hạn tài nguyên | Gián đoạn dịch vụ | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | — | NFR-PER-05 | 4 | 3 | 12 | P2 |
| RSK-PER-03 | AI timeout | Tiền xử lý hoặc dịch vụ chậm | Không phân tích được | FR-TXN-06, FR-TXN-07, FR-TXN-08 | — | DC-TXN-11, DC-TXN-12, DC-TXN-13 | NFR-PER-06 | 3 | 4 | 12 | P2 |
| RSK-REL-01 | Mất hoặc ghi một phần dữ liệu | Thiếu nguyên tử và phục hồi | Sai dữ liệu tài chính | FR-TXN-03, FR-TXN-04, FR-SAV-14 | BR-TXN-12, BR-SAV-22, BR-SAV-23 | — | NFR-REL-01, NFR-REL-02 | 5 | 4 | 20 | P1 |
| RSK-REL-02 | Mất kết nối khi ghi nhận | Trạng thái không đồng nhất hoặc gửi lại | Thiếu hoặc trùng dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03, FR-REC-03, FR-SAV-02 | BR-REC-08 | — | NFR-REL-03, NFR-REL-05 | 5 | 4 | 20 | P1 |
| RSK-REL-03 | Sai độ chính xác tiền | Kiểu dữ liệu hoặc làm tròn sai | Sai tính toán | FR-ACC-05, FR-BUD-06, FR-BUD-13, FR-SAV-05, FR-SAV-10 | BR-ACC-05, BR-ACC-06, BR-BUD-07, BR-BUD-12, BR-SAV-15, BR-SAV-18 | DC-ACC-06, DC-ACC-07, DC-TXN-03, DC-BUD-02, DC-SAV-02, DC-SAV-07, DC-SAV-10, DC-SAV-12 | NFR-REL-06 | 4 | 4 | 16 | P2 |
| RSK-USA-01 | Thông báo lỗi không rõ | Ánh xạ lỗi thiếu | Không biết cách khắc phục | FR-AUT-01, FR-TXN-01, FR-SAV-02 | — | — | NFR-USA-01, NFR-USA-02 | 2 | 3 | 6 | P3 |
| RSK-USA-02 | Trình bày không nhất quán | Định dạng khác nhau | Hiểu sai thông tin | FR-ACC-04, FR-TXN-12, FR-REC-11, FR-SAV-07 | — | — | NFR-USA-03 | 3 | 3 | 9 | P3 |
| RSK-COM-01 | APK không tương thích | Khác API Level hoặc CPU | Không cài hoặc sử dụng được | — | — | — | NFR-COM-01 | 4 | 3 | 12 | P2 |
| RSK-COM-02 | Sai hợp đồng REST | Thay đổi cấu trúc hoặc kiểu dữ liệu | Chức năng lỗi | — | — | — | NFR-COM-02 | 4 | 4 | 16 | P2 |
| RSK-MAI-01 | Không truy vết phiên bản | Thiếu commit APK cấu hình | Không tái hiện kết quả | — | — | — | NFR-MAI-01 | 3 | 2 | 6 | P3 |
| RSK-MAI-02 | Không phát hiện hồi quy | Thiếu bộ kiểm thử lặp lại | Lỗi sau thay đổi | — | — | — | NFR-MAI-02 | 4 | 3 | 12 | P2 |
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

Chưa hoàn thiện: mục tiêu; chiến lược (mức, loại, thủ công và tự động); môi trường, công cụ và dữ liệu; phân công và tiến độ; điều kiện bắt đầu, kết thúc, tạm dừng và tiếp tục; quy trình quản lý lỗi và kiểm thử lại.
