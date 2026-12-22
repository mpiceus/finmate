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

## 3. Danh sách quy tắc nghiệp vụ

### 3.1. Quản lý người dùng (AUT)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-AUT-01 | Tính duy nhất của tài khoản | Mỗi email chỉ định danh một tài khoản. | B-AUT-01 | F-AUT-01, F-AUT-02 |
| BR-AUT-02 | Điều kiện đăng nhập | Thông tin xác thực phải hợp lệ. | B-AUT-02 | F-AUT-05, F-AUT-06 |
| BR-AUT-03 | Quyền sở hữu dữ liệu | Người dùng chỉ truy cập và xử lý dữ liệu thuộc quyền sở hữu của mình. | B-AUT-02 | Toàn bộ chức năng yêu cầu xác thực |
| BR-AUT-04 | Điều kiện cập nhật hồ sơ | Người dùng chỉ cập nhật hồ sơ của chính mình. | B-AUT-03 | F-AUT-09 |
| BR-AUT-05 | Xác thực khi đổi mật khẩu | Tài khoản sử dụng mật khẩu phải xác thực mật khẩu hiện tại trước khi đổi. | B-AUT-03 | F-AUT-12 |
| BR-AUT-06 | Kết thúc phiên truy cập | Phiên đã đăng xuất không còn được dùng để thực hiện nghiệp vụ yêu cầu xác thực. | B-AUT-05 | F-AUT-11 |

### 3.2. Quản lý nguồn tiền (ACC)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-ACC-01 | Nguồn tiền mặt mặc định | Mỗi người dùng có duy nhất một nguồn tiền mặt được tự động khởi tạo. | B-ACC-01 | F-ACC-01 |
| BR-ACC-02 | Phân loại nguồn tiền | Nguồn tiền gồm tiền mặt, tài khoản ngân hàng thông thường và tài khoản tiết kiệm. | B-ACC-01 | F-ACC-01, F-ACC-02 |
| BR-ACC-03 | Thông tin nguồn tiền ngân hàng | Nguồn tiền ngân hàng phải có thông tin ngân hàng và số tài khoản. | B-ACC-01, B-ACC-03 | F-ACC-02, F-ACC-06 |
| BR-ACC-04 | Tính duy nhất của nguồn tiền ngân hàng | Một người dùng không được tạo nhiều nguồn tiền có cùng ngân hàng và số tài khoản. | B-ACC-01, B-ACC-03 | F-ACC-02, F-ACC-06 |
| BR-ACC-05 | Xác định số dư | Số dư bằng số dư ban đầu cộng các biến động tăng giảm do giao dịch có hiệu lực. | B-ACC-02 | F-ACC-03, F-ACC-04, F-TXN-04 |
| BR-ACC-06 | Xác định tổng tài sản | Tổng tài sản bằng tổng số dư các nguồn tiền thuộc người dùng. | B-ACC-02 | F-ACC-05 |
| BR-ACC-07 | Điều chỉnh số dư ban đầu | Không thay đổi số dư ban đầu của nguồn tiền đã phát sinh giao dịch. | B-ACC-03 | F-ACC-06 |
| BR-ACC-08 | Thay đổi loại nguồn tiền | Không thay đổi loại nguồn tiền sau khi tạo. | B-ACC-03 | F-ACC-06 |
| BR-ACC-09 | Ngừng sử dụng nguồn tiền mặt | Nguồn tiền mặt mặc định không được ngừng sử dụng. | B-ACC-04 | F-ACC-07 |
| BR-ACC-10 | Sử dụng nguồn tiền | Chỉ nguồn tiền đang hoạt động được dùng để tạo giao dịch, lịch định kỳ hoặc đóng góp tiết kiệm. | B-ACC-04, B-TXN-01, B-TXN-02, B-TXN-03, B-REC-01, B-SAV-02 | F-ACC-07, F-ACC-08, F-TXN-01, F-TXN-02, F-TXN-03, F-REC-01, F-SAV-02 |
| BR-ACC-11 | Bảo toàn lịch sử nguồn tiền | Ngừng sử dụng nguồn tiền không làm mất lịch sử giao dịch. | B-ACC-04 | F-ACC-07 |
| BR-ACC-12 | Số dư khả dụng | Số dư khả dụng bằng số dư hiện tại trừ tiền dành riêng cho mục tiêu tiết kiệm. | B-ACC-02, B-SAV-02 | F-ACC-04, F-SAV-02, F-SAV-03 |

### 3.3. Quản lý danh mục (CAT)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-CAT-01 | Danh mục mặc định | Người dùng được cung cấp bộ danh mục thu nhập và chi tiêu mặc định khi khởi tạo tài khoản. | B-CAT-01 | F-CAT-01 |
| BR-CAT-02 | Phân loại danh mục | Mỗi danh mục thuộc loại thu nhập hoặc chi tiêu. | B-CAT-01 | F-CAT-02, F-CAT-03 |
| BR-CAT-03 | Quan hệ cha – con | Danh mục cha và con phải cùng người dùng và cùng loại thu nhập hoặc chi tiêu. | B-CAT-01, B-CAT-02 | F-CAT-03, F-CAT-04 |
| BR-CAT-04 | Tính hợp lệ của cấu trúc phân cấp | Danh mục không được là cha của chính nó; quan hệ phân cấp không tạo chu trình. | B-CAT-01, B-CAT-02 | F-CAT-03, F-CAT-04 |
| BR-CAT-05 | Phân loại theo tính chất chi tiêu | Chỉ danh mục chi tiêu mới được gán tính chất chi tiêu. Danh mục thu nhập không được gán tính chất này. | B-CAT-01, B-CAT-02 | F-CAT-02, F-CAT-03, F-CAT-04 |
| BR-CAT-06 | Điều kiện sử dụng danh mục | Chỉ danh mục khả dụng và phù hợp loại giao dịch được dùng để ghi nhận giao dịch mới. | B-CAT-03, B-TXN-01, B-TXN-02 | F-CAT-05, F-TXN-01, F-TXN-02 |
| BR-CAT-07 | Bảo toàn lịch sử danh mục | Ngừng sử dụng danh mục không làm mất thông tin phân loại giao dịch đã ghi nhận. | B-CAT-03 | F-CAT-05 |

### 3.4. Quản lý giao dịch (TXN)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-TXN-01 | Phân loại giao dịch | Mỗi giao dịch thuộc loại thu nhập, chi tiêu hoặc chuyển tiền nội bộ. | B-TXN-01, B-TXN-02, B-TXN-03 | F-TXN-01, F-TXN-02, F-TXN-03 |
| BR-TXN-02 | Giá trị giao dịch | Số tiền giao dịch phải lớn hơn 0. | B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-04 | F-TXN-01, F-TXN-02, F-TXN-03, F-TXN-10 |
| BR-TXN-03 | Quyền sở hữu nguồn tiền | Tất cả nguồn tiền trong giao dịch phải thuộc người dùng thực hiện. | B-TXN-01, B-TXN-02, B-TXN-03 | F-TXN-01, F-TXN-02, F-TXN-03 |
| BR-TXN-04 | Danh mục giao dịch thu nhập | Giao dịch thu nhập phải có danh mục thu nhập hợp lệ. | B-TXN-01 | F-TXN-01, F-TXN-10 |
| BR-TXN-05 | Danh mục giao dịch chi tiêu | Giao dịch chi tiêu phải có danh mục chi tiêu hợp lệ. | B-TXN-02 | F-TXN-02, F-TXN-10 |
| BR-TXN-06 | Ảnh hưởng của giao dịch thu nhập | Giao dịch thu nhập có hiệu lực làm tăng số dư nguồn nhận bằng giá trị giao dịch. | B-TXN-01 | F-TXN-01, F-TXN-04 |
| BR-TXN-07 | Ảnh hưởng của giao dịch chi tiêu | Giao dịch chi tiêu có hiệu lực làm giảm số dư nguồn chi bằng giá trị giao dịch. | B-TXN-02 | F-TXN-02, F-TXN-04 |
| BR-TXN-08 | Nguồn tiền chuyển tiền nội bộ | Nguồn đi và đến phải khác nhau, cùng thuộc người dùng và đủ điều kiện sử dụng. | B-TXN-03 | F-TXN-03, F-TXN-10 |
| BR-TXN-09 | Danh mục giao dịch chuyển tiền | Chuyển tiền nội bộ không sử dụng danh mục thu nhập hoặc chi tiêu. | B-TXN-03 | F-TXN-03, F-TXN-10 |
| BR-TXN-10 | Ảnh hưởng của chuyển tiền nội bộ | Khi có hiệu lực, nguồn đi giảm và nguồn đến tăng cùng giá trị giao dịch. | B-TXN-03 | F-TXN-03, F-TXN-04 |
| BR-TXN-11 | Bảo toàn tổng tài sản | Chuyển tiền nội bộ không làm thay đổi tổng tài sản. | B-TXN-03 | F-TXN-03, F-TXN-04, F-ACC-05 |
| BR-TXN-12 | Tính toàn vẹn của chuyển tiền | Biến động tại nguồn đi và đến phải được ghi nhận đồng thời, không chỉ một phía. | B-TXN-03 | F-TXN-03, F-TXN-04 |
| BR-TXN-13 | Thời điểm có hiệu lực | Giao dịch chỉ ảnh hưởng số dư khi thời điểm phát sinh không vượt quá hiện tại và chưa bị hủy. | B-TXN-01, B-TXN-02, B-TXN-03, B-TXN-06 | F-TXN-04, F-TXN-15, F-TXN-16 |
| BR-TXN-14 | Giao dịch trong tương lai | Giao dịch tương lai không thay đổi số dư hiện tại trước khi đến hạn. | B-TXN-06 | F-TXN-15, F-TXN-16 |
| BR-TXN-15 | Cập nhật giao dịch | Tác động tài chính của dữ liệu cũ phải được thay thế bằng tác động dữ liệu mới. | B-TXN-04 | F-TXN-04, F-TXN-10 |
| BR-TXN-16 | Xóa giao dịch | Giao dịch bị xóa hoặc hủy không còn được tính vào số dư, ngân sách và thống kê có hiệu lực. | B-TXN-07 | F-TXN-04, F-TXN-17 |
| BR-TXN-17 | Giao dịch đã hủy | Giao dịch đã hủy không được chỉnh sửa hoặc hủy lại. | B-TXN-04, B-TXN-07 | F-TXN-10, F-TXN-17 |
| BR-TXN-18 | Xác nhận dữ liệu phân tích | Thông tin trích xuất và phân loại từ ảnh chỉ là đề xuất cho đến khi người dùng kiểm tra và xác nhận ghi nhận. | B-TXN-08 | F-TXN-06, F-TXN-07, F-TXN-08, F-TXN-09 |
| BR-TXN-19 | Tính hợp lệ của danh mục đề xuất | Danh mục đề xuất phải thuộc tập danh mục khả dụng của người dùng và phù hợp loại giao dịch được xác nhận. | B-TXN-08 | F-TXN-08, F-TXN-09 |
| BR-TXN-20 | Giao dịch hoàn thành mục tiêu tiết kiệm | Giao dịch phát sinh khi hoàn thành mục tiêu không được chỉnh sửa hoặc hủy riêng lẻ. | B-TXN-04, B-TXN-07, B-SAV-07 | F-TXN-10, F-TXN-17, F-SAV-14 |

### 3.5. Quản lý giao dịch định kỳ (REC)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-REC-01 | Chu kỳ giao dịch | Lịch định kỳ phải có chu kỳ xác định theo ngày, tuần hoặc tháng. | B-REC-01 | F-REC-01, F-REC-06 |
| BR-REC-02 | Thời hạn lịch định kỳ | Có thể có hoặc không có ngày kết thúc; nếu có, ngày kết thúc không trước ngày bắt đầu. | B-REC-01, B-REC-03 | F-REC-01, F-REC-06 |
| BR-REC-03 | Loại giao dịch định kỳ | Lịch định kỳ được thiết lập cho thu nhập hoặc chi tiêu. | B-REC-01 | F-REC-01 |
| BR-REC-04 | Nguồn tiền và danh mục định kỳ | Nguồn tiền và danh mục phải thuộc người dùng, đủ điều kiện sử dụng và phù hợp loại giao dịch. | B-REC-01, B-REC-03 | F-REC-01, F-REC-06 |
| BR-REC-05 | Tính duy nhất của kỳ giao dịch | Mỗi lịch chỉ tạo một kỳ tương ứng với mỗi ngày phát sinh theo chu kỳ. | B-REC-02 | F-REC-02 |
| BR-REC-06 | Trạng thái kỳ giao dịch mới | Kỳ tự động tạo ở trạng thái chờ xử lý và chưa phát sinh giao dịch thực tế. | B-REC-02 | F-REC-02 |
| BR-REC-07 | Xác nhận kỳ giao dịch | Giao dịch thực tế chỉ được ghi nhận khi người dùng xác nhận kỳ hợp lệ. | B-REC-02 | F-REC-03 |
| BR-REC-08 | Không ghi nhận trùng giao dịch định kỳ | Mỗi kỳ chỉ liên kết với một giao dịch thực tế có hiệu lực tại cùng thời điểm. | B-REC-02 | F-REC-03 |
| BR-REC-09 | Điều kiện bỏ qua kỳ giao dịch | Không bỏ qua kỳ đã xác nhận hoặc đã bị loại khỏi lịch xử lý. | B-REC-02 | F-REC-04 |
| BR-REC-10 | Điều kiện mở lại kỳ giao dịch | Chỉ kỳ đã bỏ qua được chuyển về trạng thái chờ thông qua nghiệp vụ mở lại. | B-REC-02 | F-REC-05 |
| BR-REC-11 | Cập nhật lịch định kỳ | Thay đổi lịch phải điều chỉnh các kỳ tương lai chưa xử lý và không thay đổi giao dịch thực tế đã ghi nhận. | B-REC-03 | F-REC-06 |
| BR-REC-12 | Tạm dừng lịch định kỳ | Lịch tạm dừng không tạo kỳ mới trong thời gian tạm dừng. | B-REC-04 | F-REC-07 |
| BR-REC-13 | Tiếp tục lịch định kỳ | Lịch tạm dừng có thể kích hoạt lại; lịch hoàn tất không được tạm dừng hoặc kích hoạt lại. | B-REC-04 | F-REC-07, F-REC-08 |
| BR-REC-14 | Hủy giao dịch phát sinh từ kỳ định kỳ | Khi giao dịch thực tế liên kết bị hủy, kỳ tương ứng trở về trạng thái chờ xử lý. | B-REC-02, B-TXN-07 | F-REC-03, F-TXN-17 |
| BR-REC-15 | Dự báo giao dịch định kỳ | Khoản thu chi định kỳ dự kiến dùng đánh giá biến động số dư tương lai, không tính là giao dịch thực tế chưa xác nhận. | B-REC-05 | F-REC-12, F-REC-13 |

### 3.6. Quản lý ngân sách (BUD)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-BUD-01 | Hạn mức ngân sách | Hạn mức chi tiêu phải lớn hơn 0. | B-BUD-01, B-BUD-03 | F-BUD-01, F-BUD-10 |
| BR-BUD-02 | Thời gian áp dụng | Ngày kết thúc không trước ngày bắt đầu. | B-BUD-01, B-BUD-03 | F-BUD-01, F-BUD-10 |
| BR-BUD-03 | Không chồng lấn ngân sách | Ngân sách đang hoạt động của cùng người dùng không được chồng lấn thời gian áp dụng. | B-BUD-01, B-BUD-03 | F-BUD-01, F-BUD-10 |
| BR-BUD-04 | Xác định chi tiêu ngân sách | Mức chi tiêu bằng tổng giao dịch chi tiêu thực tế có hiệu lực trong kỳ. | B-BUD-02 | F-BUD-06 |
| BR-BUD-05 | Loại trừ giao dịch không phải chi tiêu | Thu nhập, chuyển tiền nội bộ và phân bổ tiết kiệm không tính là chi tiêu thực tế của ngân sách. | B-BUD-02 | F-BUD-06 |
| BR-BUD-06 | Ngân sách còn lại | Ngân sách còn lại bằng hạn mức trừ chi tiêu thực tế trong kỳ. | B-BUD-02 | F-BUD-06, F-BUD-08 |
| BR-BUD-07 | Tỷ lệ sử dụng ngân sách | Tỷ lệ sử dụng bằng tỷ lệ tổng chi tiêu thực tế trên hạn mức. | B-BUD-02 | F-BUD-06, F-BUD-08 |
| BR-BUD-08 | Cảnh báo sử dụng ngân sách | Cảnh báo khi mức sử dụng đạt ngưỡng thiết lập hoặc vượt hạn mức. | B-BUD-02 | F-BUD-09 |
| BR-BUD-09 | Cập nhật mức sử dụng ngân sách | Mức sử dụng phản ánh thay đổi khi giao dịch chi tiêu liên quan được tạo, sửa hoặc hủy. | B-BUD-02 | F-BUD-06 |
| BR-BUD-10 | Hạn mức chi tiêu khả dụng | Hạn mức khả dụng bằng hạn mức ngân sách trừ phân bổ kế hoạch tiết kiệm trong kỳ. | B-BUD-05 | F-BUD-12 |
| BR-BUD-11 | Ngân sách khả dụng còn lại | Ngân sách khả dụng còn lại bằng hạn mức khả dụng trừ chi tiêu thực tế. | B-BUD-05 | F-BUD-12 |
| BR-BUD-12 | Khả năng chi tiêu mỗi ngày | Mức chi tiêu khả dụng mỗi ngày dựa trên ngân sách khả dụng còn lại và số ngày còn lại trong kỳ. | B-BUD-05 | F-BUD-13 |
| BR-BUD-13 | Cảnh báo mất cân đối ngân sách | Cảnh báo khi phân bổ tiết kiệm vượt hạn mức hoặc ngân sách khả dụng còn lại không đủ đáp ứng kế hoạch chi tiêu. | B-BUD-05 | F-BUD-14 |
| BR-BUD-14 | Ngừng sử dụng ngân sách | Loại bỏ ngân sách không làm mất hoặc thay đổi giao dịch tài chính đã phát sinh. | B-BUD-04 | F-BUD-11 |

### 3.7. Quản lý mục tiêu tiết kiệm (SAV)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-SAV-01 | Giá trị mục tiêu | Số tiền mục tiêu phải lớn hơn 0. | B-SAV-01, B-SAV-04 | F-SAV-01, F-SAV-08 |
| BR-SAV-02 | Thời hạn tiết kiệm | Mục tiêu có thể có hoặc không có thời hạn; nếu có, thời hạn không trước ngày bắt đầu. | B-SAV-01, B-SAV-04 | F-SAV-01, F-SAV-08 |
| BR-SAV-03 | Trạng thái mục tiêu | Mục tiêu thuộc trạng thái đang thực hiện, đã hoàn thành hoặc đã hủy. | B-SAV-01, B-SAV-03, B-SAV-05, B-SAV-07 | F-SAV-01, F-SAV-07, F-SAV-09, F-SAV-14 |
| BR-SAV-04 | Giá trị khoản tích lũy | Số tiền mỗi khoản đóng góp phải lớn hơn 0. | B-SAV-02 | F-SAV-02 |
| BR-SAV-05 | Điều kiện đóng góp | Chỉ mục tiêu đang thực hiện được tiếp nhận đóng góp. | B-SAV-02 | F-SAV-02 |
| BR-SAV-06 | Nguồn tiền đóng góp | Nguồn tiền đóng góp phải đang hoạt động và thuộc người dùng. | B-SAV-02 | F-SAV-02 |
| BR-SAV-07 | Giới hạn theo số dư khả dụng | Khoản đóng góp không vượt số dư khả dụng của nguồn tại thời điểm thực hiện. | B-SAV-02 | F-SAV-02 |
| BR-SAV-08 | Giới hạn theo số tiền mục tiêu | Tổng tiền dành riêng sau đóng góp không vượt số tiền mục tiêu. | B-SAV-02 | F-SAV-02 |
| BR-SAV-09 | Bản chất khoản tích lũy | Đóng góp là tiền dành riêng, không phải chi tiêu và không làm giảm tổng tài sản. | B-SAV-02 | F-SAV-02, F-ACC-05 |
| BR-SAV-10 | Điều kiện giải phóng khoản tích lũy | Chỉ giải phóng riêng lẻ khoản tích lũy thuộc mục tiêu đang thực hiện. | B-SAV-02 | F-SAV-03 |
| BR-SAV-11 | Giới hạn giải phóng khoản tích lũy | Số tiền giải phóng phải lớn hơn 0 và không vượt phần còn dành riêng của khoản đóng góp tương ứng. | B-SAV-02 | F-SAV-03 |
| BR-SAV-12 | Ảnh hưởng của giải phóng khoản tích lũy | Giải phóng làm tăng số dư khả dụng nguồn tương ứng, không phải thu nhập mới. | B-SAV-02 | F-SAV-03 |
| BR-SAV-13 | Xác định số tiền tích lũy | Với mục tiêu đang thực hiện, tiền tích lũy bằng tổng đóng góp trừ tổng đã giải phóng. | B-SAV-03 | F-SAV-05 |
| BR-SAV-14 | Xác định số tiền còn thiếu | Với mục tiêu đang thực hiện, tiền còn thiếu bằng số tiền mục tiêu trừ tiền tích lũy. | B-SAV-03 | F-SAV-05 |
| BR-SAV-15 | Xác định tỷ lệ hoàn thành | Tỷ lệ mục tiêu đang thực hiện bằng tiền tích lũy trên số tiền mục tiêu; mục tiêu hoàn thành có tỷ lệ 100%. | B-SAV-03 | F-SAV-05 |
| BR-SAV-16 | Điều kiện cập nhật mục tiêu | Chỉ mục tiêu đang thực hiện được cập nhật. | B-SAV-04 | F-SAV-08 |
| BR-SAV-17 | Giới hạn điều chỉnh số tiền mục tiêu | Số tiền mục tiêu mới không thấp hơn tiền đang dành riêng. | B-SAV-04 | F-SAV-08 |
| BR-SAV-18 | Xác định mức tiết kiệm cần thiết | Với mục tiêu có thời hạn, mức tích lũy cần thiết dựa trên tiền còn thiếu và thời gian còn lại. | B-SAV-06 | F-SAV-10 |
| BR-SAV-19 | Đánh giá tính khả thi | Đánh giá dựa trên tiến độ, thời hạn và khả năng phân bổ ngân sách liên quan. | B-SAV-06 | F-SAV-11 |
| BR-SAV-20 | Cảnh báo rủi ro mục tiêu | Nhận diện nguy cơ không đạt, không khả thi theo ngân sách hoặc quá hạn để cảnh báo. | B-SAV-06 | F-SAV-12 |
| BR-SAV-21 | Điều kiện hoàn thành mục tiêu | Chỉ mục tiêu đang thực hiện và đã tích lũy đủ số tiền mục tiêu được xác nhận hoàn thành. | B-SAV-07 | F-SAV-14 |
| BR-SAV-22 | Sử dụng tiền khi hoàn thành mục tiêu | Tiền sử dụng từ mỗi nguồn không vượt tiền đang dành riêng tại nguồn đó. | B-SAV-07 | F-SAV-14 |
| BR-SAV-23 | Ghi nhận chi tiêu khi hoàn thành mục tiêu | Tiền thực tế sử dụng khi hoàn thành phải được ghi nhận thành giao dịch chi tiêu tương ứng. | B-SAV-07 | F-SAV-14 |
| BR-SAV-24 | Hủy mục tiêu tiết kiệm | Không hủy mục tiêu đã hoàn thành; khi hủy mục tiêu đang thực hiện, giải phóng tiền còn dành riêng về số dư khả dụng. | B-SAV-05 | F-SAV-09 |

### 3.8. Theo dõi và phân tích tài chính (RPT)

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-RPT-01 | Phạm vi dữ liệu báo cáo | Chỉ sử dụng dữ liệu thuộc người dùng đang tra cứu. | B-RPT-01, B-RPT-02, B-RPT-03 | F-RPT-01, F-RPT-02, F-RPT-03, F-RPT-04, F-RPT-05, F-RPT-06, F-RPT-07, F-RPT-08, F-RPT-09, F-RPT-10, F-RPT-11 |
| BR-RPT-02 | Kỳ báo cáo | Số liệu theo kỳ phải nằm trong khoảng thời gian báo cáo tương ứng. | B-RPT-02 | F-RPT-02, F-RPT-03, F-RPT-05, F-RPT-06, F-RPT-08 |
| BR-RPT-03 | Giao dịch được thống kê | Báo cáo thu chi thực tế chỉ dùng giao dịch có hiệu lực, không gồm giao dịch hủy hoặc tương lai chưa đến hạn. | B-RPT-02 | F-RPT-02, F-RPT-03, F-RPT-04, F-RPT-05, F-RPT-06 |
| BR-RPT-04 | Xác định tổng thu nhập | Tổng thu nhập bằng tổng giao dịch thu nhập có hiệu lực trong kỳ. | B-RPT-02 | F-RPT-02 |
| BR-RPT-05 | Xác định tổng chi tiêu | Tổng chi tiêu bằng tổng giao dịch chi tiêu có hiệu lực trong kỳ. | B-RPT-02 | F-RPT-03 |
| BR-RPT-06 | Loại trừ chuyển tiền nội bộ | Chuyển tiền nội bộ không tính vào tổng thu nhập hoặc chi tiêu. | B-RPT-02 | F-RPT-02, F-RPT-03, F-RPT-04 |
| BR-RPT-07 | Xác định dòng tiền thuần | Dòng tiền thuần bằng tổng thu nhập trừ tổng chi tiêu trong kỳ. | B-RPT-02 | F-RPT-04 |
| BR-RPT-08 | Tổng hợp theo danh mục | Khi tổng hợp danh mục cha – con, giá trị một giao dịch không được tính trùng trong tổng báo cáo. | B-RPT-02 | F-RPT-06 |
| BR-RPT-09 | Tỷ trọng theo danh mục | Tỷ trọng bằng giá trị giao dịch thuộc danh mục trên tổng giao dịch cùng loại trong kỳ. | B-RPT-02 | F-RPT-06 |
| BR-RPT-10 | Nhất quán số liệu ngân sách | Số liệu sử dụng ngân sách trong báo cáo phải nhất quán với nghiệp vụ quản lý ngân sách. | B-RPT-01 | F-RPT-09 |
| BR-RPT-11 | Nhất quán số liệu tiết kiệm | Số liệu tích lũy và tiến độ báo cáo phải nhất quán với nghiệp vụ quản lý mục tiêu tiết kiệm. | B-RPT-03 | F-RPT-10, F-RPT-11 |

## 4. Quy tắc nghiệp vụ thuộc phạm vi mở rộng

| ID | Tên quy tắc | Nội dung quy tắc | ID nghiệp vụ | ID chức năng |
|---|---|---|---|---|
| BR-ACC-13 | Điều kiện đồng bộ ngân hàng | Chỉ nguồn tiền liên kết hợp lệ với tài khoản ngân hàng mới được đồng bộ số dư. | B-ACC-05 | F-ACC-09, F-ACC-10 |
| BR-TXN-21 | Nguồn gốc giao dịch đồng bộ | Giao dịch tiếp nhận từ ngân hàng phải được phân biệt với giao dịch nhập thủ công. | B-TXN-09 | F-TXN-18, F-TXN-19 |
| BR-TXN-22 | Bảo toàn dữ liệu giao dịch đồng bộ | Không thay đổi dữ liệu gốc đồng bộ; có thể bổ sung danh mục, ghi chú và hình ảnh. | B-TXN-09 | F-TXN-20 |

Các quy tắc trên chưa áp dụng vào phạm vi kiểm thử chức năng phiên bản hiện tại.

## 5. Tổng hợp quy tắc nghiệp vụ

| Nhóm | Phiên bản hiện tại | Mở rộng | Tổng số |
|---|---:|---:|---:|
| AUT – Quản lý người dùng | 6 | 0 | 6 |
| ACC – Quản lý nguồn tiền | 12 | 1 | 13 |
| CAT – Quản lý danh mục | 7 | 0 | 7 |
| TXN – Quản lý giao dịch | 20 | 2 | 22 |
| REC – Quản lý giao dịch định kỳ | 15 | 0 | 15 |
| BUD – Quản lý ngân sách | 14 | 0 | 14 |
| SAV – Quản lý mục tiêu tiết kiệm | 24 | 0 | 24 |
| RPT – Theo dõi và phân tích tài chính | 11 | 0 | 11 |
| **Tổng cộng** | **109** | **3** | **112** |
