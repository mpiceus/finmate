# FINMATE – QUY TẮC NGHIỆP VỤ (BUSINESS RULES)

**Dự án:** FinMate – App quản lý chi tiêu cá nhân  
**Phiên bản:** v0.06  
**Tài liệu tham chiếu:** [BRS](00-brs.md), [Business List](01-business-list.md), [Function List](02-function-list.md) v0.06, Requirements.

## 1. Mục đích

Tài liệu xác định các nguyên tắc, điều kiện và ràng buộc cần tuân thủ khi thực hiện nghiệp vụ FinMate, nhằm đảm bảo tính chính xác, nhất quán và toàn vẹn của thông tin tài chính cá nhân. Đây là cơ sở đặc tả yêu cầu chức năng, xác định điều kiện xử lý, kết quả mong đợi và xây dựng trường hợp kiểm thử.

## 2. Quy ước

### 2.1. Quy tắc đánh mã

`BR-[GROUP]-[NN]`: BR là Business Rule; GROUP là mã nhóm nghiệp vụ tương ứng trong BL; NN là số thứ tự quy tắc trong nhóm. Ví dụ BR-TXN-01 là quy tắc số 01 thuộc nhóm giao dịch.

| Mã nhóm | Phân loại nghiệp vụ |
|---|---|
| AUT | Quản lý người dùng |
| ACC | Quản lý nguồn tiền |
| CAT | Quản lý danh mục |
| TXN | Quản lý giao dịch |
| REC | Quản lý giao dịch định kỳ |
| BUD | Quản lý ngân sách |
| SAV | Quản lý mục tiêu tiết kiệm |
| RPT | Theo dõi và phân tích tài chính |

### 2.2. Phạm vi áp dụng

Quy tắc được xác định theo phạm vi chức năng trong FL. Quy tắc mở rộng được ghi nhận riêng. Quy tắc nghiệp vụ không phải kết quả kiểm thử.

### Mức độ ưu tiên

| Mức | Ý nghĩa |
|---|---|
| Bắt buộc | Điều kiện tối thiểu để chấp nhận nghiệp vụ, bảo mật và toàn vẹn dữ liệu. |
| Quan trọng | Ảnh hưởng đáng kể đến giá trị sử dụng; có thể trì hoãn nếu được chấp thuận. |
| Bổ sung | Nâng cao tiện ích và trải nghiệm. |
| Mở rộng | Ngoài phạm vi phiên bản hiện tại. |

Tiêu chí chấp nhận là kết quả mong đợi có thể kiểm chứng, không phải kết quả kiểm thử thực tế. Mức ưu tiên của quy tắc hoặc ràng buộc không nhất thiết trùng mức ưu tiên của chức năng.

## 3. Danh sách quy tắc nghiệp vụ

### 3.1. Quản lý người dùng (AUT)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-AUT-01 | Tính duy nhất của tài khoản | Mỗi email chỉ định danh một tài khoản. | B-AUT-01 | F-AUT-01, F-AUT-02 | Bắt buộc | Từ chối đăng ký email trùng; không tạo tài khoản. |
| BR-AUT-02 | Điều kiện đăng nhập | Thông tin xác thực phải hợp lệ. | B-AUT-02 | F-AUT-05, F-AUT-06 | Bắt buộc | Thông tin hợp lệ tạo phiên truy cập; thông tin sai bị từ chối. |
| BR-AUT-03 | Quyền sở hữu dữ liệu | Người dùng chỉ truy cập và xử lý dữ liệu thuộc quyền sở hữu của mình. | B-AUT-02 | Toàn bộ chức năng yêu cầu xác thực | Bắt buộc | Từ chối truy cập hoặc thay đổi dữ liệu của người khác. |
| BR-AUT-04 | Điều kiện cập nhật hồ sơ | Người dùng chỉ cập nhật hồ sơ của chính mình. | B-AUT-03 | F-AUT-09 | Bắt buộc | Chỉ hồ sơ chính chủ được cập nhật. |
| BR-AUT-05 | Xác thực khi đổi mật khẩu | Tài khoản sử dụng mật khẩu phải xác thực mật khẩu hiện tại trước khi đổi. | B-AUT-03 | F-AUT-12 | Bắt buộc | Từ chối mật khẩu hiện tại sai; giữ nguyên mật khẩu cũ. |
| BR-AUT-06 | Kết thúc phiên truy cập | Phiên đã đăng xuất không còn được dùng để thực hiện nghiệp vụ yêu cầu xác thực. | B-AUT-05 | F-AUT-11 | Bắt buộc | Phiên đã đăng xuất không truy cập được tài nguyên yêu cầu xác thực. |

### 3.2. Quản lý nguồn tiền (ACC)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-ACC-01 | Nguồn tiền mặt mặc định | Mỗi người dùng có duy nhất một nguồn tiền mặt được tự động khởi tạo. | B-ACC-01 | F-ACC-01 | Bắt buộc | Sau đăng ký có đúng một nguồn tiền mặt; từ chối tạo thêm. |
| BR-ACC-02 | Phân loại nguồn tiền | Nguồn tiền gồm tiền mặt, tài khoản ngân hàng thông thường và tài khoản tiết kiệm. | B-ACC-01 | F-ACC-01, F-ACC-02 | Bắt buộc | Nguồn tiền được ghi nhận đúng loại đã chọn. |
| BR-ACC-03 | Thông tin nguồn tiền ngân hàng | Nguồn tiền ngân hàng phải có thông tin ngân hàng và số tài khoản. | B-ACC-01, B-ACC-03 | F-ACC-02, F-ACC-06 | Bắt buộc | Từ chối thiếu tên ngân hàng hoặc số tài khoản. |
| BR-ACC-04 | Tính duy nhất của nguồn tiền ngân hàng | Một người dùng không được tạo nhiều nguồn tiền có cùng ngân hàng và số tài khoản. | B-ACC-01, B-ACC-03 | F-ACC-02, F-ACC-06 | Bắt buộc | Từ chối tạo hoặc sửa trùng ngân hàng và số tài khoản cùng người dùng. |
| BR-ACC-05 | Xác định số dư | Số dư bằng số dư ban đầu cộng các biến động tăng giảm do giao dịch có hiệu lực. | B-ACC-02 | F-ACC-03, F-ACC-04, F-TXN-04 | Bắt buộc | Số dư bằng số dư ban đầu cộng biến động giao dịch có hiệu lực. |
| BR-ACC-06 | Xác định tổng tài sản | Tổng tài sản bằng tổng số dư các nguồn tiền thuộc người dùng. | B-ACC-02 | F-ACC-05 | Bắt buộc | Tổng tài sản bằng tổng số dư các nguồn tiền. |
| BR-ACC-07 | Điều chỉnh số dư ban đầu | Không thay đổi số dư ban đầu của nguồn tiền đã phát sinh giao dịch. | B-ACC-03 | F-ACC-06 | Bắt buộc | Từ chối sửa số dư ban đầu sau khi phát sinh giao dịch. |
| BR-ACC-08 | Thay đổi loại nguồn tiền | Không thay đổi loại nguồn tiền sau khi tạo. | B-ACC-03 | F-ACC-06 | Bắt buộc | Từ chối thay đổi loại nguồn tiền. |
| BR-ACC-09 | Ngừng sử dụng nguồn tiền mặt | Nguồn tiền mặt mặc định không được ngừng sử dụng. | B-ACC-04 | F-ACC-07 | Bắt buộc | Từ chối ngừng sử dụng tiền mặt. |
| BR-ACC-10 | Sử dụng nguồn tiền | Chỉ nguồn tiền đang hoạt động được dùng để tạo giao dịch, lịch định kỳ hoặc đóng góp tiết kiệm. | B-ACC-04, B-TXN-01, B-TXN-02, B-TXN-03, B-REC-01, B-SAV-02 | F-ACC-07, F-ACC-08, F-TXN-01, F-TXN-02, F-TXN-03, F-REC-01, F-SAV-02 | Bắt buộc | Từ chối tạo giao dịch, lịch hoặc đóng góp từ nguồn không hoạt động. |
| BR-ACC-11 | Bảo toàn lịch sử nguồn tiền | Ngừng sử dụng nguồn tiền không làm mất lịch sử giao dịch. | B-ACC-04 | F-ACC-07 | Bắt buộc | Lịch sử giao dịch vẫn tra cứu được sau khi ngừng nguồn tiền. |
| BR-ACC-12 | Số dư khả dụng | Số dư khả dụng bằng số dư hiện tại trừ tiền dành riêng cho mục tiêu tiết kiệm. | B-ACC-02, B-SAV-02 | F-ACC-04, F-SAV-02, F-SAV-03 | Bắt buộc | Số dư khả dụng bằng số dư hiện tại trừ tiền dành riêng. |

### 3.3. Quản lý danh mục (CAT)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-CAT-01 | Danh mục mặc định | Người dùng được cung cấp bộ danh mục thu nhập và chi tiêu mặc định khi khởi tạo tài khoản. | B-CAT-01 | F-CAT-01 | Bắt buộc | Sau đăng ký có bộ danh mục thu nhập và chi tiêu mặc định. |
| BR-CAT-02 | Phân loại danh mục | Mỗi danh mục thuộc loại thu nhập hoặc chi tiêu. | B-CAT-01 | F-CAT-02, F-CAT-03 | Bắt buộc | Chỉ chấp nhận INCOME hoặc EXPENSE. |
| BR-CAT-03 | Quan hệ cha – con | Danh mục cha và con phải cùng người dùng và cùng loại thu nhập hoặc chi tiêu. | B-CAT-01, B-CAT-02 | F-CAT-03, F-CAT-04 | Bắt buộc | Từ chối cha khác loại hoặc khác chủ sở hữu. |
| BR-CAT-04 | Tính hợp lệ của cấu trúc phân cấp | Danh mục không được là cha của chính nó; quan hệ phân cấp không tạo chu trình. | B-CAT-01, B-CAT-02 | F-CAT-03, F-CAT-04 | Bắt buộc | Từ chối tự tham chiếu hoặc tạo chu trình. |
| BR-CAT-05 | Phân loại theo tính chất chi tiêu | Chỉ danh mục chi tiêu mới được gán tính chất chi tiêu. Danh mục thu nhập không được gán tính chất này. | B-CAT-01, B-CAT-02 | F-CAT-02, F-CAT-03, F-CAT-04 | Bắt buộc | Từ chối tính chất chi tiêu trên danh mục thu nhập; chấp nhận giá trị hợp lệ trên danh mục chi tiêu. |
| BR-CAT-06 | Điều kiện sử dụng danh mục | Chỉ danh mục khả dụng và phù hợp loại giao dịch được dùng để ghi nhận giao dịch mới. | B-CAT-03, B-TXN-01, B-TXN-02 | F-CAT-05, F-TXN-01, F-TXN-02 | Bắt buộc | Từ chối giao dịch mới dùng danh mục không khả dụng hoặc sai loại. |
| BR-CAT-07 | Bảo toàn lịch sử danh mục | Ngừng sử dụng danh mục không làm mất thông tin phân loại giao dịch đã ghi nhận. | B-CAT-03 | F-CAT-05 | Bắt buộc | Lịch sử phân loại vẫn được bảo toàn sau khi ngừng danh mục. |
| BR-CAT-08 | Thay đổi loại danh mục | Không thay đổi loại danh mục sau khi tạo. | B-CAT-02 | F-CAT-04 | Bắt buộc | Từ chối thay đổi loại danh mục đã tạo. |
| BR-CAT-09 | Phân cấp danh mục nhiều cấp | Danh mục được tổ chức theo cấu trúc phân cấp nhiều cấp. Danh mục con có thể làm danh mục cha của danh mục khác nếu thỏa mãn BR-CAT-03 và BR-CAT-04. | B-CAT-01, B-CAT-02 | F-CAT-03, F-CAT-04 | Bắt buộc | Chấp nhận tạo hoặc cập nhật danh mục ở nhiều cấp nếu quan hệ phân cấp hợp lệ. |

### 3.4. Quản lý giao dịch (TXN)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-TXN-01 | Phân loại giao dịch | Mỗi giao dịch thuộc loại thu nhập, chi tiêu hoặc chuyển tiền nội bộ. | B-TXN-01, B-TXN-02, B-TXN-03 | F-TXN-01, F-TXN-02, F-TXN-03 | Bắt buộc | Chỉ chấp nhận thu nhập, chi tiêu hoặc chuyển tiền. |
| BR-TXN-02 | Giá trị giao dịch | Số tiền giao dịch phải lớn hơn 0. | B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-04 | F-TXN-01, F-TXN-02, F-TXN-03, F-TXN-10 | Bắt buộc | Từ chối số tiền không dương; số dư không đổi. |
| BR-TXN-03 | Quyền sở hữu nguồn tiền | Tất cả nguồn tiền trong giao dịch phải thuộc người dùng thực hiện. | B-TXN-01, B-TXN-02, B-TXN-03 | F-TXN-01, F-TXN-02, F-TXN-03 | Bắt buộc | Từ chối nguồn tiền khác chủ sở hữu; dữ liệu không đổi. |
| BR-TXN-04 | Danh mục giao dịch thu nhập | Giao dịch thu nhập phải có danh mục thu nhập hợp lệ. | B-TXN-01 | F-TXN-01, F-TXN-10 | Bắt buộc | Từ chối thu nhập dùng danh mục sai loại hoặc không hợp lệ. |
| BR-TXN-05 | Danh mục giao dịch chi tiêu | Giao dịch chi tiêu phải có danh mục chi tiêu hợp lệ. | B-TXN-02 | F-TXN-02, F-TXN-10 | Bắt buộc | Từ chối chi tiêu dùng danh mục sai loại hoặc không hợp lệ. |
| BR-TXN-06 | Ảnh hưởng của giao dịch thu nhập | Giao dịch thu nhập có hiệu lực làm tăng số dư nguồn nhận bằng giá trị giao dịch. | B-TXN-01 | F-TXN-01, F-TXN-04 | Bắt buộc | Thu nhập có hiệu lực tăng số dư đúng số tiền. |
| BR-TXN-07 | Ảnh hưởng của giao dịch chi tiêu | Giao dịch chi tiêu có hiệu lực làm giảm số dư nguồn chi bằng giá trị giao dịch. | B-TXN-02 | F-TXN-02, F-TXN-04 | Bắt buộc | Chi tiêu có hiệu lực giảm số dư đúng số tiền. |
| BR-TXN-08 | Nguồn tiền chuyển tiền nội bộ | Nguồn đi và đến phải khác nhau, cùng thuộc người dùng và đủ điều kiện sử dụng. | B-TXN-03 | F-TXN-03, F-TXN-10 | Bắt buộc | Từ chối nguồn đi và đến trùng nhau, không khả dụng hoặc khác chủ sở hữu. |
| BR-TXN-09 | Danh mục giao dịch chuyển tiền | Chuyển tiền nội bộ không sử dụng danh mục thu nhập hoặc chi tiêu. | B-TXN-03 | F-TXN-03, F-TXN-10 | Bắt buộc | Từ chối chuyển tiền có danh mục. |
| BR-TXN-10 | Ảnh hưởng của chuyển tiền nội bộ | Khi có hiệu lực, nguồn đi giảm và nguồn đến tăng cùng giá trị giao dịch. | B-TXN-03 | F-TXN-03, F-TXN-04 | Bắt buộc | Nguồn đi giảm và nguồn đến tăng cùng số tiền. |
| BR-TXN-11 | Bảo toàn tổng tài sản | Chuyển tiền nội bộ không làm thay đổi tổng tài sản. | B-TXN-03 | F-TXN-03, F-TXN-04, F-ACC-05 | Bắt buộc | Tổng tài sản trước và sau chuyển tiền bằng nhau. |
| BR-TXN-12 | Tính toàn vẹn của chuyển tiền | Biến động tại nguồn đi và đến phải được ghi nhận đồng thời, không chỉ một phía. | B-TXN-03 | F-TXN-03, F-TXN-04 | Bắt buộc | Khi chuyển tiền thất bại không có biến động chỉ ở một phía. |
| BR-TXN-13 | Thời điểm có hiệu lực | Giao dịch chỉ ảnh hưởng số dư khi thời điểm phát sinh không vượt quá hiện tại và chưa bị hủy. | B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-06 | F-TXN-04, F-TXN-15, F-TXN-16 | Bắt buộc | Chỉ giao dịch chưa hủy và đã đến hạn được tính vào số dư. |
| BR-TXN-14 | Giao dịch trong tương lai | Giao dịch tương lai được ghi nhận ngay khi hợp lệ nhưng chỉ được tính vào số dư hiện tại khi đến thời điểm phát sinh và chưa bị hủy. | B-TXN-06 | F-TXN-15, F-TXN-16 | Bắt buộc | Giao dịch tương lai không ảnh hưởng số dư trước hạn; được tính khi đến hạn. |
| BR-TXN-15 | Cập nhật giao dịch | Tác động tài chính của dữ liệu cũ phải được thay thế bằng tác động dữ liệu mới. | B-TXN-04 | F-TXN-04, F-TXN-10 | Bắt buộc | Số dư phản ánh dữ liệu mới, không tính trùng tác động cũ. |
| BR-TXN-16 | Xóa giao dịch | Giao dịch bị xóa hoặc hủy không còn được tính vào số dư, ngân sách và thống kê có hiệu lực. | B-TXN-07 | F-TXN-04, F-TXN-17 | Bắt buộc | Giao dịch hủy không còn tính vào số dư, ngân sách và báo cáo. |
| BR-TXN-17 | Giao dịch đã hủy | Giao dịch đã hủy không được chỉnh sửa hoặc hủy lại. | B-TXN-04, B-TXN-07 | F-TXN-10, F-TXN-17 | Bắt buộc | Từ chối sửa hoặc hủy lại giao dịch đã hủy. |
| BR-TXN-18 | Xác nhận dữ liệu phân tích | Thông tin trích xuất và phân loại từ ảnh chỉ là đề xuất cho đến khi người dùng kiểm tra và xác nhận ghi nhận. | B-TXN-08 | F-TXN-06, F-TXN-07, F-TXN-08, F-TXN-09 | Bắt buộc | Chưa xác nhận thì kết quả AI không tạo giao dịch hay đổi số dư. |
| BR-TXN-19 | Tính hợp lệ của danh mục đề xuất | Danh mục đề xuất phải thuộc tập danh mục khả dụng của người dùng và phù hợp loại giao dịch được xác nhận. | B-TXN-08 | F-TXN-08, F-TXN-09 | Bắt buộc | Danh mục đề xuất thuộc người dùng, khả dụng và đúng loại; không ghi nhận danh mục sai. |
| BR-TXN-20 | Giao dịch hoàn thành mục tiêu tiết kiệm | Giao dịch phát sinh khi hoàn thành mục tiêu không được chỉnh sửa hoặc hủy riêng lẻ. | B-TXN-04, B-TXN-07, B-SAV-07 | F-TXN-10, F-TXN-17, F-SAV-14 | Bắt buộc | Từ chối sửa hoặc hủy riêng giao dịch hoàn thành mục tiêu. |
| BR-TXN-23 | Thay đổi loại giao dịch | Không thay đổi loại giao dịch sau khi ghi nhận. | B-TXN-04 | F-TXN-10 | Bắt buộc | Từ chối thay đổi loại giao dịch đã ghi nhận. |
| BR-TXN-24 | Giới hạn số dư chuyển tiền | Số tiền chuyển nội bộ không được làm số dư nguồn đi âm tại thời điểm phát sinh hoặc tại bất kỳ thời điểm tiếp theo nào trong dòng thời gian giao dịch. | B-TXN-03 | F-TXN-03, F-TXN-10, F-TXN-16 | Bắt buộc | Từ chối chuyển vượt số dư; không tạo giao dịch có hiệu lực và không thay đổi số dư hai nguồn. |
| BR-TXN-25 | Số dư không âm theo dòng thời gian | Việc tạo, cập nhật hoặc hủy giao dịch không được làm số dư của bất kỳ nguồn tiền nào âm tại bất kỳ thời điểm nào trong dòng thời gian, bao gồm cả giao dịch tương lai. Nếu vi phạm, toàn bộ thao tác bị từ chối và dữ liệu được bảo toàn. | B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-04, B-TXN-06, B-TXN-07 | F-TXN-01, F-TXN-02, F-TXN-03, F-TXN-10, F-TXN-15, F-TXN-17 | Bắt buộc | Từ chối thao tác làm âm số dư theo dòng thời gian; không thay đổi dữ liệu. |

### 3.5. Quản lý giao dịch định kỳ (REC)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-REC-01 | Chu kỳ giao dịch | Lịch định kỳ có chu kỳ ngày, tuần, tháng hoặc năm. Nếu tháng hoặc năm không có ngày gốc thì dùng ngày cuối tháng, giữ ngày gốc cho kỳ tiếp theo. | B-REC-01 | F-REC-01, F-REC-06 | Bắt buộc | Chấp nhận ngày, tuần, tháng, năm; kỳ phát sinh đúng chu kỳ. |
| BR-REC-02 | Thời hạn lịch định kỳ | Có thể có hoặc không có ngày kết thúc; nếu có, ngày kết thúc không trước ngày bắt đầu. | B-REC-01, B-REC-03 | F-REC-01, F-REC-06 | Bắt buộc | Chấp nhận không có ngày kết thúc hoặc ngày kết thúc không trước ngày bắt đầu; từ chối khoảng sai. |
| BR-REC-03 | Loại giao dịch định kỳ | Lịch định kỳ được thiết lập cho thu nhập hoặc chi tiêu. | B-REC-01 | F-REC-01 | Bắt buộc | Chỉ chấp nhận lịch thu nhập hoặc chi tiêu. |
| BR-REC-04 | Nguồn tiền và danh mục định kỳ | Nguồn tiền và danh mục phải thuộc người dùng, đủ điều kiện sử dụng và phù hợp loại giao dịch. | B-REC-01, B-REC-03 | F-REC-01, F-REC-06 | Bắt buộc | Từ chối nguồn hoặc danh mục không hợp lệ, không khả dụng hoặc khác chủ sở hữu. |
| BR-REC-05 | Tính duy nhất của kỳ giao dịch | Mỗi lịch chỉ tạo một kỳ tương ứng với mỗi ngày phát sinh theo chu kỳ. | B-REC-02 | F-REC-02 | Bắt buộc | Tạo kỳ nhiều lần không sinh kỳ trùng ngày cùng lịch. |
| BR-REC-06 | Trạng thái kỳ giao dịch mới | Kỳ tự động tạo ở trạng thái chờ xử lý và chưa phát sinh giao dịch thực tế. | B-REC-02 | F-REC-02 | Bắt buộc | Kỳ mới chờ xử lý, chưa tạo giao dịch hoặc đổi số dư. |
| BR-REC-07 | Xác nhận kỳ giao dịch | Giao dịch thực tế chỉ được ghi nhận khi người dùng xác nhận kỳ hợp lệ. | B-REC-02 | F-REC-03 | Bắt buộc | Xác nhận kỳ hợp lệ tạo giao dịch; kỳ chưa xác nhận không tính thực tế. |
| BR-REC-08 | Không ghi nhận trùng giao dịch định kỳ | Mỗi kỳ chỉ liên kết một giao dịch có hiệu lực. Xác nhận lại với dữ liệu giống nhau không tạo thêm giao dịch; dữ liệu khác bị từ chối. | B-REC-02 | F-REC-03 | Bắt buộc | Xác nhận lặp không tạo thêm giao dịch có hiệu lực. |
| BR-REC-09 | Điều kiện bỏ qua kỳ giao dịch | Không bỏ qua kỳ đã xác nhận hoặc đã bị loại khỏi lịch xử lý. Thao tác không phụ thuộc vào trạng thái của lịch định kỳ và không làm thay đổi trạng thái lịch. | B-REC-02 | F-REC-04 | Bắt buộc | Từ chối bỏ qua kỳ đã xác nhận hoặc bị loại. Kiểm chứng trên lịch ACTIVE, PAUSED và COMPLETED; trạng thái lịch giữ nguyên. |
| BR-REC-10 | Điều kiện mở lại kỳ giao dịch | Chỉ kỳ đã bỏ qua được chuyển về trạng thái chờ thông qua nghiệp vụ mở lại. Thao tác không phụ thuộc vào trạng thái của lịch định kỳ và không làm thay đổi trạng thái lịch. | B-REC-02 | F-REC-05 | Bắt buộc | Kỳ bỏ qua trở về chờ; kỳ đã xác nhận hoặc bị loại không được mở lại. Kiểm chứng trên lịch ACTIVE, PAUSED và COMPLETED; trạng thái lịch giữ nguyên. |
| BR-REC-11 | Cập nhật lịch định kỳ | Thay đổi lịch điều chỉnh kỳ tương lai chưa xử lý, giữ snapshot kỳ đến hạn hoặc quá hạn và giao dịch thực tế đã ghi nhận. | B-REC-03 | F-REC-06 | Bắt buộc | Kỳ tương lai chưa xử lý phản ánh lịch mới; giao dịch thực tế giữ nguyên. |
| BR-REC-12 | Tạm dừng lịch định kỳ | Tạm dừng giữ kỳ đến hạn và quá hạn, chuyển kỳ PENDING sau hôm nay sang SUPPRESSED và không sinh kỳ mới trong thời gian tạm dừng. | B-REC-04 | F-REC-07 | Bắt buộc | Không tạo kỳ mới trong thời gian tạm dừng. |
| BR-REC-13 | Tiếp tục lịch định kỳ | Tiếp tục lịch tạm dừng từ ngày hiện tại, không tạo bù kỳ trong khoảng tạm dừng; lịch hoàn tất không được tạm dừng hoặc tiếp tục. | B-REC-04 | F-REC-07, F-REC-08 | Bắt buộc | Lịch tạm dừng có thể tiếp tục; lịch hoàn tất không được tạm dừng hoặc tiếp tục. |
| BR-REC-14 | Hủy giao dịch phát sinh từ kỳ định kỳ | Khi giao dịch thực tế liên kết bị hủy, kỳ tương ứng trở về trạng thái chờ xử lý. | B-REC-02, B-TXN-07 | F-REC-03, F-TXN-17 | Bắt buộc | Hủy giao dịch liên kết đưa kỳ về chờ xử lý. |
| BR-REC-15 | Dự báo giao dịch định kỳ | Dự báo không thay đổi số dư thực tế, loại kỳ SKIPPED và SUPPRESSED, không tính trùng kỳ đã xác nhận; cảnh báo dự báo không ngăn giao dịch thực tế hợp lệ. | B-REC-05 | F-REC-12, F-REC-13 | Quan trọng | Dự báo phản ánh khoản dự kiến nhưng không đổi số dư thực tế chưa xác nhận. |
| BR-REC-16 | Thay đổi loại giao dịch định kỳ | Không thay đổi loại giao dịch của lịch sau khi tạo. | B-REC-03 | F-REC-06 | Bắt buộc | Từ chối thay đổi loại giao dịch của lịch đã tạo. |
| BR-REC-17 | Khôi phục kỳ đến hạn | Lịch ACTIVE tạo bù các kỳ còn thiếu từ next_occurrence khi bộ lập lịch chạy trễ, không tạo trùng. | B-REC-02 | F-REC-02 | Bắt buộc | Kỳ đến hạn còn thiếu được tạo đúng một lần. |
| BR-REC-18 | Thứ tự dự báo cùng ngày | Trong cùng ngày, giao dịch thực tế tương lai được xử lý trước, sau đó khoản thu dự kiến rồi khoản chi dự kiến. | B-REC-05 | F-REC-12, F-REC-13 | Quan trọng | Dự báo xử lý đúng thứ tự nhóm sự kiện. |

### 3.6. Quản lý ngân sách (BUD)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-BUD-01 | Hạn mức ngân sách | Hạn mức chi tiêu phải lớn hơn 0. | B-BUD-01, B-BUD-03 | F-BUD-01, F-BUD-10 | Bắt buộc | Từ chối hạn mức không dương. |
| BR-BUD-02 | Thời gian áp dụng | Ngày kết thúc không trước ngày bắt đầu. | B-BUD-01, B-BUD-03 | F-BUD-01, F-BUD-10 | Bắt buộc | Từ chối ngày kết thúc trước ngày bắt đầu. |
| BR-BUD-03 | Không chồng lấn ngân sách | Ngân sách đang hoạt động của cùng người dùng không được chồng lấn thời gian áp dụng. | B-BUD-01, B-BUD-03 | F-BUD-01, F-BUD-10 | Bắt buộc | Từ chối ngân sách hoạt động chồng lấn cùng người dùng. |
| BR-BUD-04 | Xác định chi tiêu ngân sách | Mức chi tiêu bằng tổng giao dịch chi tiêu thực tế có hiệu lực trong kỳ, xác định theo Asia/Ho_Chi_Minh; không tính chi tiêu tương lai chưa có hiệu lực hoặc kỳ định kỳ chưa xác nhận. | B-BUD-02 | F-BUD-06 | Bắt buộc | Chi tiêu bằng tổng chi tiêu có hiệu lực trong kỳ. |
| BR-BUD-05 | Loại trừ giao dịch không phải chi tiêu | Thu nhập, chuyển tiền nội bộ và phân bổ tiết kiệm không tính là chi tiêu thực tế của ngân sách. | B-BUD-02 | F-BUD-06 | Bắt buộc | Thu nhập, chuyển tiền và phân bổ tiết kiệm không tăng chi tiêu thực tế. |
| BR-BUD-06 | Ngân sách còn lại | Ngân sách còn lại bằng hạn mức trừ chi tiêu thực tế trong kỳ. | B-BUD-02 | F-BUD-06, F-BUD-08 | Bắt buộc | Còn lại bằng hạn mức trừ chi tiêu thực tế. |
| BR-BUD-07 | Tỷ lệ sử dụng ngân sách | Tỷ lệ sử dụng bằng tỷ lệ tổng chi tiêu thực tế trên hạn mức, biểu diễn theo phần trăm và cắt phần dư sau hai chữ số thập phân. | B-BUD-02 | F-BUD-06, F-BUD-08 | Bắt buộc | Tỷ lệ sử dụng bằng chi tiêu chia hạn mức nhân 100%. |
| BR-BUD-08 | Cảnh báo sử dụng ngân sách | Cảnh báo khi tỷ lệ sử dụng đã tính đạt ngưỡng thiết lập hoặc đạt/vượt 100%. | B-BUD-02 | F-BUD-09 | Quan trọng | Hiển thị cảnh báo khi đạt ngưỡng hoặc vượt hạn mức. |
| BR-BUD-09 | Cập nhật mức sử dụng ngân sách | Mức sử dụng phản ánh thay đổi khi giao dịch chi tiêu liên quan được tạo, sửa hoặc hủy. | B-BUD-02 | F-BUD-06 | Bắt buộc | Số liệu phản ánh đúng khi tạo, sửa hoặc hủy chi tiêu. |
| BR-BUD-10 | Hạn mức chi tiêu khả dụng | Hạn mức khả dụng bằng hạn mức ngân sách trừ phân bổ kế hoạch tiết kiệm trong kỳ. | B-BUD-05 | F-BUD-12 | Quan trọng | Hạn mức khả dụng bằng hạn mức trừ phân bổ tiết kiệm trong kỳ. |
| BR-BUD-11 | Ngân sách khả dụng còn lại | Ngân sách khả dụng còn lại bằng hạn mức khả dụng trừ chi tiêu thực tế; không trừ riêng chi tiêu tương lai chưa có hiệu lực hoặc kỳ định kỳ chưa xác nhận. | B-BUD-05 | F-BUD-12 | Quan trọng | Khả dụng còn lại bằng hạn mức khả dụng trừ chi tiêu thực tế. |
| BR-BUD-12 | Khả năng chi tiêu mỗi ngày | Khả năng chi mỗi ngày = (hạn mức − phân bổ tiết kiệm − chi thực tế) / số ngày còn lại, tính cả ngày cuối kỳ và từ ngày lớn hơn giữa hôm nay và ngày bắt đầu (Asia/Ho_Chi_Minh). Hết kỳ không tính; giữ giá trị âm; làm tròn 2 chữ số thập phân, nửa đơn vị làm tròn ra xa 0. | B-BUD-05 | F-BUD-13 | Quan trọng | Kết quả đúng công thức; trước kỳ tính toàn kỳ, ngày cuối tính 1 ngày, sau kỳ trả null; ngân sách âm cho kết quả âm và cảnh báo. |
| BR-BUD-13 | Cảnh báo mất cân đối ngân sách | Cảnh báo khi phân bổ tiết kiệm vượt hạn mức hoặc ngân sách khả dụng còn lại không đủ đáp ứng kế hoạch chi tiêu. | B-BUD-05 | F-BUD-14 | Quan trọng | Hiển thị cảnh báo khi phân bổ vượt hạn mức hoặc khả dụng thiếu hụt. |
| BR-BUD-14 | Ngừng sử dụng ngân sách | Ngừng ngân sách chuyển trạng thái sang INACTIVE, giữ bản ghi và cho phép tra cứu tổng hợp lịch sử; không làm mất hoặc thay đổi giao dịch tài chính đã phát sinh. | B-BUD-04 | F-BUD-11 | Bắt buộc | Ngừng ngân sách không làm mất giao dịch hay đổi số dư. |
| BR-BUD-15 | Ngưỡng cảnh báo mặc định | Khi không truyền trường ngưỡng cảnh báo lúc tạo ngân sách, sử dụng 80%; nếu truyền giá trị null thì từ chối. | B-BUD-01, B-BUD-02 | F-BUD-01, F-BUD-09 | Quan trọng | Ngưỡng mặc định bằng 80%. |
| BR-BUD-16 | Xác định phân bổ tiết kiệm | Phân bổ trong kỳ được xác định từ số tiền còn thiếu của các mục tiêu đang thực hiện có thời hạn, tương ứng số ngày giao nhau giữa thời gian tích lũy còn lại và kỳ ngân sách. | B-BUD-05 | F-BUD-12 | Quan trọng | Chỉ tính phần phân bổ thuộc kỳ. |
| BR-BUD-17 | Độ chính xác phân bổ tiết kiệm | Số tiền còn thiếu được phân bổ đều theo ngày với độ chính xác hai chữ số thập phân; phần dư được phân bổ lần lượt vào các ngày đầu của thời gian tích lũy. | B-BUD-05 | F-BUD-12 | Quan trọng | Tổng phân bổ toàn thời gian bằng số tiền còn thiếu. |
| BR-BUD-18 | Bảo toàn phân bổ lịch sử | Phân bổ đã chốt không thay đổi do cập nhật mục tiêu tiết kiệm nếu thời gian áp dụng ngân sách không đổi. | B-BUD-05 | F-BUD-12 | Quan trọng | Phân bổ lịch sử giữ nguyên khi chỉ thay đổi mục tiêu. |
| BR-BUD-19 | Chỉnh sửa kỳ đã kết thúc | Cho phép sửa ngày bắt đầu hoặc kết thúc của ngân sách đã hết kỳ, tuân thủ BR-BUD-02 và BR-BUD-03. | B-BUD-03 | F-BUD-10 | Bắt buộc | Chấp nhận kỳ hợp lệ, từ chối kỳ vi phạm. |
| BR-BUD-20 | Nhất quán khi sửa kỳ | Khi thay đổi kỳ, tính lại chỉ tiêu phụ thuộc thời gian theo kỳ mới và dữ liệu mục tiêu tiết kiệm hiện tại; snapshot phải tương ứng kỳ mới. Kỳ mở lại được tính động và chốt lại khi hết kỳ. Ngày tham chiếu tính lại cho kỳ vẫn nằm trong quá khứ cần xác nhận riêng. | B-BUD-03, B-BUD-05 | F-BUD-10, F-BUD-12 | Quan trọng | Không sử dụng snapshot không tương ứng kỳ mới; chưa xác định oracle số tiền cho kỳ quá khứ. |
| BR-BUD-21 | Toàn vẹn dữ liệu khi sửa ngân sách | Chỉnh sửa ngân sách không làm thay đổi giao dịch, số dư nguồn tiền hoặc số tiền thực tế đã tiết kiệm. | B-BUD-03 | F-BUD-10 | Bắt buộc | Dữ liệu tài chính thực tế trước và sau không đổi. |

### 3.7. Quản lý mục tiêu tiết kiệm (SAV)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-SAV-01 | Giá trị mục tiêu | Số tiền mục tiêu phải lớn hơn 0. | B-SAV-01, B-SAV-04 | F-SAV-01, F-SAV-08 | Bắt buộc | Từ chối số tiền mục tiêu không dương. |
| BR-SAV-02 | Thời hạn tiết kiệm | Mục tiêu có thể có hoặc không có thời hạn; nếu có, thời hạn không trước ngày bắt đầu. | B-SAV-01, B-SAV-04 | F-SAV-01, F-SAV-08 | Bắt buộc | Chấp nhận không có thời hạn hoặc thời hạn không trước ngày bắt đầu. |
| BR-SAV-03 | Trạng thái mục tiêu | Mục tiêu thuộc trạng thái đang thực hiện, đã hoàn thành hoặc đã hủy. | B-SAV-01, B-SAV-03, B-SAV-05, B-SAV-07 | F-SAV-01, F-SAV-07, F-SAV-09, F-SAV-14 | Bắt buộc | Trạng thái phản ánh đúng đang thực hiện, hoàn thành hoặc hủy. |
| BR-SAV-04 | Giá trị khoản tích lũy | Số tiền mỗi khoản đóng góp phải lớn hơn 0. | B-SAV-02 | F-SAV-02 | Bắt buộc | Từ chối đóng góp không dương. |
| BR-SAV-05 | Điều kiện đóng góp | Chỉ mục tiêu đang thực hiện được tiếp nhận đóng góp. | B-SAV-02 | F-SAV-02 | Bắt buộc | Từ chối đóng góp vào mục tiêu đã kết thúc. |
| BR-SAV-06 | Nguồn tiền đóng góp | Nguồn tiền đóng góp phải đang hoạt động và thuộc người dùng. | B-SAV-02 | F-SAV-02 | Bắt buộc | Từ chối nguồn không hoạt động hoặc khác chủ sở hữu. |
| BR-SAV-07 | Giới hạn theo số dư khả dụng | Khoản đóng góp không vượt số dư khả dụng của nguồn tại thời điểm thực hiện. | B-SAV-02 | F-SAV-02 | Bắt buộc | Từ chối đóng góp vượt số dư khả dụng; dữ liệu không đổi. |
| BR-SAV-08 | Giới hạn theo số tiền mục tiêu | Tổng tiền dành riêng sau đóng góp không vượt số tiền mục tiêu. | B-SAV-02 | F-SAV-02 | Bắt buộc | Từ chối đóng góp làm tiền dành riêng vượt mục tiêu. |
| BR-SAV-09 | Bản chất khoản tích lũy | Đóng góp là tiền dành riêng, không phải chi tiêu và không làm giảm tổng tài sản. | B-SAV-02 | F-SAV-02, F-ACC-05 | Bắt buộc | Đóng góp tăng tiền dành riêng, giảm khả dụng tương ứng, không giảm tài sản hay tăng chi tiêu. |
| BR-SAV-10 | Điều kiện giải phóng khoản tích lũy | Chỉ giải phóng riêng lẻ khoản tích lũy thuộc mục tiêu đang thực hiện. | B-SAV-02 | F-SAV-03 | Bắt buộc | Từ chối giải phóng riêng khoản tích lũy của mục tiêu đã kết thúc. |
| BR-SAV-11 | Giới hạn giải phóng khoản tích lũy | Số tiền giải phóng phải lớn hơn 0 và không vượt phần còn dành riêng của khoản đóng góp tương ứng; tổng giải phóng lũy kế không vượt khoản đóng góp gốc. | B-SAV-02 | F-SAV-03 | Bắt buộc | Từ chối giải phóng không dương hoặc vượt phần còn dành riêng. |
| BR-SAV-12 | Ảnh hưởng của giải phóng khoản tích lũy | Giải phóng làm tăng số dư khả dụng nguồn tương ứng, không phải thu nhập mới. | B-SAV-02 | F-SAV-03 | Bắt buộc | Giải phóng tăng khả dụng tương ứng, không tăng thu nhập. |
| BR-SAV-13 | Xác định số tiền tích lũy | Với mục tiêu đang thực hiện, tiền tích lũy bằng tổng đóng góp trừ tổng đã giải phóng. | B-SAV-03 | F-SAV-05 | Bắt buộc | Tiền tích lũy đang thực hiện bằng đóng góp trừ giải phóng. |
| BR-SAV-14 | Xác định số tiền còn thiếu | Với mục tiêu đang thực hiện, tiền còn thiếu bằng số tiền mục tiêu trừ tiền tích lũy. | B-SAV-03 | F-SAV-05 | Bắt buộc | Còn thiếu bằng mục tiêu trừ tích lũy. |
| BR-SAV-15 | Xác định tỷ lệ hoàn thành | Tỷ lệ mục tiêu đang thực hiện bằng tiền tích lũy trên số tiền mục tiêu, biểu diễn theo phần trăm và cắt phần dư sau hai chữ số thập phân; mục tiêu hoàn thành có tỷ lệ 100%. | B-SAV-03 | F-SAV-05 | Bắt buộc | Tiến độ bằng tích lũy trên mục tiêu; hoàn thành hiển thị 100%. |
| BR-SAV-16 | Điều kiện cập nhật mục tiêu | Chỉ mục tiêu đang thực hiện được cập nhật. | B-SAV-04 | F-SAV-08 | Bắt buộc | Từ chối sửa mục tiêu đã hoàn thành hoặc hủy. |
| BR-SAV-17 | Giới hạn điều chỉnh số tiền mục tiêu | Số tiền mục tiêu mới không thấp hơn tiền đang dành riêng. | B-SAV-04 | F-SAV-08 | Bắt buộc | Từ chối giảm mục tiêu dưới tiền dành riêng. |
| BR-SAV-18 | Xác định mức tiết kiệm cần thiết | Tiền thiếu = max(mục tiêu − tích lũy, 0). Mức tiết kiệm ngày = tiền thiếu / số ngày từ ngày muộn hơn giữa hôm nay và ngày bắt đầu mục tiêu đến hạn, tính cả hai đầu, làm tròn lên 2 chữ số thập phân; không tính khi không có hạn, quá hạn hoặc mục tiêu đã kết thúc. | B-SAV-06 | F-SAV-10 | Quan trọng | Kết quả đúng công thức và mốc bắt đầu kế hoạch; ngày đến hạn tính 1 ngày; quá hạn hoặc không có hạn trả null. |
| BR-SAV-19 | Đánh giá tính khả thi | Đánh giá theo tiến độ, thời hạn, ngân sách liên quan, thu nhập dự kiến, chi phí định kỳ và các mục tiêu khác. Với ngân sách hoạt động giao kỳ kế hoạch, không khả thi nếu tổng phân bổ vượt hạn mức; có rủi ro nếu ngân sách khả dụng còn lại âm; nếu không thì đúng tiến độ theo ngân sách. Ưu tiên đạt mục tiêu, quá hạn, không khả thi, có rủi ro, đúng tiến độ. Nếu có nhiều ngân sách liên quan, ưu tiên NOT_FEASIBLE nếu ít nhất một ngân sách không khả thi, sau đó AT_RISK nếu ít nhất một ngân sách có rủi ro. Không có ngân sách không đủ căn cứ khẳng định khả thi dòng tiền. Phạm vi hiện triển khai chỉ dựa trên ngân sách và tiến độ; thu nhập dự kiến và chi phí định kỳ chưa được đáp ứng. | B-SAV-06 | F-SAV-11 | Quan trọng | Phân loại đúng các điều kiện và thứ tự ưu tiên; đánh giá cả thu nhập dự kiến và chi phí định kỳ; không coi thiếu dữ liệu là bảo đảm khả thi. |
| BR-SAV-20 | Cảnh báo rủi ro mục tiêu | Cảnh báo khi mục tiêu chưa đạt và quá hạn, tổng phân bổ vượt hạn mức hoặc ngân sách khả dụng còn lại âm. | B-SAV-06 | F-SAV-12 | Quan trọng | Hiển thị cảnh báo tương ứng OVERDUE, NOT_FEASIBLE hoặc AT_RISK; không cảnh báo sai cho mục tiêu đã đạt. |
| BR-SAV-21 | Điều kiện hoàn thành mục tiêu | Chỉ mục tiêu đang thực hiện và đã tích lũy đủ số tiền mục tiêu được xác nhận hoàn thành. | B-SAV-07 | F-SAV-14 | Bắt buộc | Từ chối hoàn thành mục tiêu chưa đủ tiền hoặc đã hủy; chấp nhận mục tiêu đủ điều kiện. |
| BR-SAV-22 | Sử dụng tiền khi hoàn thành mục tiêu | Tiền sử dụng từ mỗi nguồn không vượt tiền đang dành riêng tại nguồn đó. | B-SAV-07 | F-SAV-14 | Bắt buộc | Từ chối chi vượt tiền dành riêng tại từng nguồn. |
| BR-SAV-23 | Ghi nhận chi tiêu khi hoàn thành mục tiêu | Tiền thực tế sử dụng khi hoàn thành phải được ghi nhận thành giao dịch chi tiêu tương ứng; cho phép ngày giao dịch tương lai nếu hợp lệ theo BR-TXN-14 và BR-TXN-25. Mục tiêu hoàn thành và toàn bộ tiền dành riêng được giải phóng ngay; chi tiêu ảnh hưởng số dư theo thời điểm hiệu lực. | B-SAV-07 | F-SAV-14 | Bắt buộc | Tiền sử dụng được ghi nhận thành chi tiêu; khoản chi tương lai chưa giảm số dư hiện tại, mục tiêu hoàn thành và tiền dành riêng được giải phóng ngay. |
| BR-SAV-24 | Hủy mục tiêu tiết kiệm | Không hủy mục tiêu đã hoàn thành; khi hủy mục tiêu đang thực hiện, giải phóng tiền còn dành riêng về số dư khả dụng. | B-SAV-05 | F-SAV-09 | Bắt buộc | Hủy mục tiêu đang thực hiện giải phóng toàn bộ tiền dành riêng; từ chối hủy mục tiêu hoàn thành. |
| BR-SAV-25 | Xác nhận hoàn thành | Đạt đủ tiền không tự động hoàn thành; cần người dùng xác nhận. | B-SAV-07 | F-SAV-14 | Bắt buộc | Đạt đủ tiền vẫn đang thực hiện. |
| BR-SAV-26 | Giải phóng tiền dư | Khi hoàn thành, phần tiền dành riêng không sử dụng trở về khả dụng của nguồn tương ứng. | B-SAV-07 | F-SAV-14 | Bắt buộc | Tiền dư được giải phóng đúng nguồn. |
| BR-SAV-27 | Không hoàn thành trùng | Xác nhận lại mục tiêu đã hoàn thành với payload vượt qua validation trả về giao dịch cũ, không tạo hoặc sửa giao dịch, kể cả payload khác lần đầu. | B-SAV-07 | F-SAV-14 | Bắt buộc | Không tạo giao dịch trùng. |
| BR-SAV-28 | Không giải phóng trùng | Hủy lại mục tiêu đã hủy không thay đổi số dư hoặc tạo khoản giải phóng mới. | B-SAV-05 | F-SAV-09 | Bắt buộc | Không giải phóng trùng. |
| BR-SAV-29 | Tính toàn vẹn khi hoàn thành | Ghi nhận chi tiêu, giải phóng tiền dành riêng và chuyển trạng thái hoàn thành phải thực hiện toàn bộ hoặc không thực hiện. | B-SAV-07 | F-SAV-14 | Bắt buộc | Lỗi bất kỳ bước nào không để lại thay đổi một phần. |
| BR-SAV-30 | Ngày tích lũy mặc định | Nếu không cung cấp ngày đóng góp hoặc giải phóng, sử dụng ngày hiện tại theo múi giờ nghiệp vụ. | B-SAV-02 | F-SAV-02, F-SAV-03 | Bắt buộc | Ngày mặc định đúng ngày nghiệp vụ. |
| BR-SAV-31 | Bảo toàn lịch sử tích lũy | Giải phóng được ghi nhận riêng và liên kết khoản đóng góp gốc, không ghi đè khoản gốc. | B-SAV-02 | F-SAV-03, F-SAV-04 | Bắt buộc | Lịch sử giữ khoản gốc và các khoản giải phóng. |
| BR-SAV-32 | Thời điểm ghi nhận tích lũy | Đóng góp và giải phóng có hiệu lực ngay khi ghi nhận thành công, kể cả khi ngày được chọn nằm trong tương lai. | B-SAV-02 | F-SAV-02, F-SAV-03 | Bắt buộc | Tiền dành riêng và khả dụng cập nhật ngay. |
| BR-SAV-33 | Thiếu hụt tiền dành riêng | Chi tiêu hợp lệ có thể làm khả dụng âm; ghi nhận thiếu hụt, không tự giảm đóng góp. | B-SAV-02 | F-SAV-02, F-ACC-05 | Bắt buộc | Giữ nguyên đóng góp và tính đúng thiếu hụt. |
| BR-SAV-34 | Cảnh báo không chặn mục tiêu | Mục tiêu có rủi ro hoặc không khả thi vẫn được tạo và cập nhật nếu thỏa điều kiện khác. | B-SAV-01, B-SAV-04 | F-SAV-01, F-SAV-08 | Quan trọng | Không từ chối chỉ vì trạng thái khả thi. |
| BR-SAV-35 | Khoản gốc giải phóng | Chỉ giải phóng từ bản ghi CONTRIBUTION thuộc đúng mục tiêu, không từ RELEASE. | B-SAV-02 | F-SAV-03 | Bắt buộc | Từ chối bản ghi không hợp lệ. |

### 3.8. Theo dõi và phân tích tài chính (RPT)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-RPT-01 | Phạm vi dữ liệu báo cáo | Chỉ sử dụng dữ liệu thuộc người dùng đang tra cứu. | B-RPT-01, B-RPT-02, B-RPT-03 | F-RPT-01, F-RPT-02, F-RPT-03, F-RPT-04, F-RPT-05, F-RPT-06, F-RPT-07, F-RPT-08, F-RPT-09, F-RPT-10, F-RPT-11 | Bắt buộc | Báo cáo không chứa dữ liệu người khác. |
| BR-RPT-02 | Kỳ báo cáo | Số liệu theo kỳ phải nằm trong khoảng thời gian báo cáo tương ứng. | B-RPT-02 | F-RPT-02, F-RPT-03, F-RPT-05, F-RPT-06, F-RPT-08 | Bắt buộc | Không tính giao dịch ngoài kỳ chọn. |
| BR-RPT-03 | Giao dịch được thống kê | Báo cáo thu chi thực tế chỉ dùng giao dịch có hiệu lực, không gồm giao dịch hủy hoặc tương lai chưa đến hạn. | B-RPT-02 | F-RPT-02, F-RPT-03, F-RPT-04, F-RPT-05, F-RPT-06 | Bắt buộc | Không tính giao dịch hủy hoặc tương lai chưa đến hạn vào thu chi thực tế. |
| BR-RPT-04 | Xác định tổng thu nhập | Tổng thu nhập bằng tổng giao dịch thu nhập có hiệu lực trong kỳ. | B-RPT-02 | F-RPT-02 | Bắt buộc | Tổng thu nhập bằng tổng thu nhập có hiệu lực trong kỳ. |
| BR-RPT-05 | Xác định tổng chi tiêu | Tổng chi tiêu bằng tổng giao dịch chi tiêu có hiệu lực trong kỳ. | B-RPT-02 | F-RPT-03 | Bắt buộc | Tổng chi tiêu bằng tổng chi tiêu có hiệu lực trong kỳ. |
| BR-RPT-06 | Loại trừ chuyển tiền nội bộ | Chuyển tiền nội bộ không tính vào tổng thu nhập hoặc chi tiêu. | B-RPT-02 | F-RPT-02, F-RPT-03, F-RPT-04 | Bắt buộc | Chuyển tiền không tăng tổng thu nhập hoặc chi tiêu. |
| BR-RPT-07 | Xác định dòng tiền thuần | Dòng tiền thuần bằng tổng thu nhập trừ tổng chi tiêu trong kỳ. | B-RPT-02 | F-RPT-04 | Quan trọng | Dòng tiền thuần bằng thu nhập trừ chi tiêu. |
| BR-RPT-08 | Tổng hợp theo danh mục | Tổng hợp danh mục qua mọi cấp tổ tiên hợp lệ; không cộng trùng giao dịch trong tổng báo cáo; phân biệt giá trị trực tiếp và tổng hợp. | B-RPT-02 | F-RPT-06 | Bắt buộc | Không cộng trùng giao dịch danh mục con khi tổng hợp cha. |
| BR-RPT-09 | Tỷ trọng theo danh mục | Tỷ trọng bằng giá trị giao dịch thuộc danh mục trên tổng giao dịch cùng loại trong kỳ, biểu diễn phần trăm cắt phần dư sau hai chữ số thập phân; tổng bằng 0 thì tỷ trọng bằng 0. | B-RPT-02 | F-RPT-06 | Quan trọng | Tỷ trọng bằng giá trị danh mục trên tổng cùng loại. |
| BR-RPT-10 | Nhất quán số liệu ngân sách | Số liệu sử dụng ngân sách trong báo cáo phải nhất quán với nghiệp vụ quản lý ngân sách. | B-RPT-01 | F-RPT-09 | Quan trọng | Số liệu ngân sách khớp nghiệp vụ quản lý ngân sách. |
| BR-RPT-11 | Nhất quán số liệu tiết kiệm | Số liệu tích lũy và tiến độ báo cáo phải nhất quán với nghiệp vụ quản lý mục tiêu tiết kiệm. | B-RPT-03 | F-RPT-10, F-RPT-11 | Quan trọng | Số liệu tích lũy và tiến độ khớp quản lý mục tiêu. |
| BR-RPT-12 | Ranh giới kỳ | Tuần từ thứ Hai đến Chủ nhật; tháng và năm theo lịch; ranh giới ngày theo múi giờ nghiệp vụ. | B-RPT-02 | F-RPT-08 | Quan trọng | Tuần từ thứ Hai đến Chủ nhật; tháng và năm theo lịch; ranh giới ngày theo múi giờ nghiệp vụ. |
| BR-RPT-13 | Đơn vị biểu đồ | Giao diện tổng hợp ngày, tuần, tháng theo ngày; năm theo tháng. | B-RPT-02 | F-RPT-05 | Quan trọng | Giao diện tổng hợp ngày, tuần, tháng theo ngày; năm theo tháng. |
| BR-RPT-14 | Kỳ không có giao dịch | Khoảng không phát sinh giao dịch có giá trị thu chi bằng 0. | B-RPT-02 | F-RPT-05 | Quan trọng | Khoảng không phát sinh giao dịch có giá trị thu chi bằng 0. |
| BR-RPT-15 | Tổng quan tài sản hiện tại | Tổng số dư, dành riêng và khả dụng từ nguồn ACTIVE tại thời điểm tra cứu. | B-RPT-01 | F-RPT-01, F-RPT-12 | Quan trọng | Tổng số dư, dành riêng và khả dụng từ nguồn ACTIVE tại thời điểm tra cứu. |
| BR-RPT-16 | Số liệu hiện tại và theo kỳ | Đổi kỳ không thay đổi thời điểm xác định chỉ tiêu tổng quan hiện tại. | B-RPT-01 | F-RPT-01, F-RPT-12 | Quan trọng | Đổi kỳ không thay đổi thời điểm xác định chỉ tiêu tổng quan hiện tại. |
| BR-RPT-17 | Thống kê lịch sử | Giao dịch của nguồn hoặc danh mục ngừng hoạt động vẫn được thống kê nếu đáp ứng điều kiện báo cáo. | B-RPT-02 | F-RPT-02, F-RPT-03, F-RPT-06 | Quan trọng | Giao dịch của nguồn hoặc danh mục ngừng hoạt động vẫn được thống kê nếu đáp ứng điều kiện báo cáo. |
| BR-RPT-18 | Giao dịch gần đây | Trang chủ hiển thị tối đa năm giao dịch thực tế đã hoàn thành, không gồm giao dịch tương lai. | B-RPT-01 | F-RPT-13 | Quan trọng | Trang chủ hiển thị tối đa năm giao dịch thực tế đã hoàn thành, không gồm giao dịch tương lai. |
| BR-RPT-19 | Kỳ định kỳ trang chủ | Hiển thị tối đa ba kỳ sắp tới, đến hạn hoặc quá hạn đã tạo; nếu không có thì dùng dự báo. | B-RPT-01 | F-RPT-14 | Quan trọng | Hiển thị tối đa ba kỳ sắp tới, đến hạn hoặc quá hạn đã tạo; nếu không có thì dùng dự báo. |
| BR-RPT-20 | Dòng tiền theo nguồn | Thống kê riêng thu, chi, chuyển vào và chuyển ra từng nguồn ACTIVE hoặc INACTIVE theo kỳ; số dư hiện tại, dành riêng và khả dụng lấy tại thời điểm tra cứu. | B-RPT-02 | F-RPT-15 | Quan trọng | Thống kê riêng thu, chi, chuyển vào và chuyển ra từng nguồn. |
| BR-RPT-21 | Thực tế và dự báo định kỳ | Giao dịch định kỳ đã xác nhận có hiệu lực được thống kê theo kỳ; kỳ đến hạn, quá hạn và dự báo xác định tại thời điểm hiện tại. | B-RPT-02 | F-RPT-16 | Quan trọng | Thống kê riêng giao dịch định kỳ đã xác nhận có hiệu lực với kỳ chưa thực hiện và dự báo. |
| BR-RPT-22 | Biến động tích lũy | Tích lũy trước kỳ cộng đóng góp trừ giải phóng đến từng mốc theo ngày ghi nhận; phân biệt với tích lũy và tiến độ hiện tại. | B-RPT-03 | F-RPT-17 | Quan trọng | Tích lũy trước kỳ cộng đóng góp trừ giải phóng đến từng mốc theo ngày ghi nhận. |
| BR-RPT-23 | Tổng hợp cảnh báo | Tổng hợp cảnh báo ngân sách, mục tiêu, thiếu hụt dự báo định kỳ và tiền dành riêng. | B-RPT-01 | F-RPT-18 | Quan trọng | Tổng hợp cảnh báo ngân sách, mục tiêu, thiếu hụt dự báo định kỳ và tiền dành riêng. |
| BR-RPT-24 | Phạm vi ngân sách báo cáo | Ngân sách ACTIVE hoặc INACTIVE giao với kỳ báo cáo được đưa vào báo cáo; số liệu tính theo kỳ riêng của ngân sách. | B-RPT-01 | F-RPT-09 | Quan trọng | Ngân sách giao với kỳ báo cáo được đưa vào báo cáo; số liệu tính theo kỳ riêng của ngân sách. |

## 4. Quy tắc nghiệp vụ thuộc phạm vi mở rộng

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng | Mức ưu tiên | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| BR-ACC-13 | Điều kiện đồng bộ ngân hàng | Chỉ nguồn tiền liên kết hợp lệ với tài khoản ngân hàng mới được đồng bộ số dư. | B-ACC-05 | F-ACC-09, F-ACC-10 | Mở rộng | Nguồn chưa liên kết hợp lệ không được đồng bộ. |
| BR-TXN-21 | Nguồn gốc giao dịch đồng bộ | Giao dịch tiếp nhận từ ngân hàng phải được phân biệt với giao dịch nhập thủ công. | B-TXN-09 | F-TXN-18, F-TXN-19 | Mở rộng | Giao dịch đồng bộ có thông tin nhận diện khác giao dịch thủ công. |
| BR-TXN-22 | Bảo toàn dữ liệu giao dịch đồng bộ | Không thay đổi dữ liệu gốc đồng bộ; có thể bổ sung danh mục, ghi chú và hình ảnh. | B-TXN-09 | F-TXN-20 | Mở rộng | Từ chối sửa dữ liệu gốc; cho phép bổ sung thông tin hợp lệ. |
| BR-TXN-26 | Căn cứ trích xuất | Không tự suy diễn dữ liệu thiếu căn cứ hoặc mâu thuẫn. | B-TXN-08 | F-TXN-07 | Bắt buộc | Không tự suy diễn dữ liệu thiếu căn cứ hoặc mâu thuẫn. |
| BR-TXN-27 | Đơn vị tiền tệ | Không tự quy đổi ngoại tệ thành VND để điền số tiền. | B-TXN-08 | F-TXN-07 | Bắt buộc | Không tự quy đổi ngoại tệ thành VND để điền số tiền. |
| BR-TXN-28 | Ngày giờ | Không tự tạo giờ khi chỉ có ngày; không tự sửa ngày không hợp lệ. | B-TXN-08 | F-TXN-07 | Bắt buộc | Không tự tạo giờ khi chỉ có ngày; không tự sửa ngày không hợp lệ. |
| BR-TXN-29 | Loại giao dịch | Trả UNKNOWN nếu không đủ căn cứ xác định hướng dòng tiền. | B-TXN-08 | F-TXN-07 | Bắt buộc | Trả UNKNOWN nếu không đủ căn cứ xác định hướng dòng tiền. |
| BR-TXN-30 | Phân loại ngữ nghĩa | Đề xuất danh mục khả dụng theo ngữ nghĩa, không bắt buộc khớp nguyên văn tên. | B-TXN-08 | F-TXN-08 | Bắt buộc | Đề xuất danh mục khả dụng theo ngữ nghĩa, không bắt buộc khớp nguyên văn tên. |
| BR-TXN-31 | Kiểm tra lại danh mục | Kiểm tra lại quyền sở hữu, loại và khả dụng trước khi trả đề xuất. | B-TXN-08 | F-TXN-08 | Bắt buộc | Kiểm tra lại quyền sở hữu, loại và khả dụng trước khi trả đề xuất. |
| BR-TXN-32 | Kết quả một phần | Cho phép trả trường có căn cứ; trường chưa xác định để người dùng bổ sung. | B-TXN-08 | F-TXN-07 | Bắt buộc | Cho phép trả trường có căn cứ; trường chưa xác định để người dùng bổ sung. |

Các quy tắc trên chưa áp dụng vào phạm vi kiểm thử chức năng phiên bản hiện tại.

## 5. Tổng hợp quy tắc nghiệp vụ

| Nhóm | Phiên bản hiện tại | Mở rộng | Tổng số |
|---|---:|---:|---:|
| AUT – Quản lý người dùng | 6 | 0 | 6 |
| ACC – Quản lý nguồn tiền | 12 | 1 | 13 |
| CAT – Quản lý danh mục | 8 | 0 | 8 |
| TXN – Quản lý giao dịch | 22 | 2 | 24 |
| REC – Quản lý giao dịch định kỳ | 16 | 0 | 16 |
| BUD – Quản lý ngân sách | 21 | 0 | 21 |
| SAV – Quản lý mục tiêu tiết kiệm | 24 | 0 | 24 |
| RPT – Theo dõi và phân tích tài chính | 11 | 0 | 11 |
| **Tổng cộng** | **120** | **3** | **123** |
