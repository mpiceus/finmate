# FINMATE – RÀNG BUỘC DỮ LIỆU (DATA CONSTRAINTS)

**Phiên bản:** v0.07  
**Tham chiếu:** [BRS](00-brs.md), [BL](01-business-list.md), [FL](02-function-list.md), [BR](03-business-rules.md).

## 1. Mục đích

Xác định điều kiện hợp lệ của dữ liệu, làm cơ sở phân lớp tương đương, phân tích giá trị biên và thiết kế kiểm thử.

## 2. Quy ước

`DC-[GROUP]-[NN]`: DC là Data Constraint, GROUP là mã nhóm nghiệp vụ hoặc COM (dùng chung), NN là số thứ tự. Ràng buộc gồm tính bắt buộc, kiểu, định dạng, độ dài, miền giá trị, tính duy nhất, toàn vẹn tham chiếu và phụ thuộc dữ liệu.

Mức ưu tiên: Bắt buộc (điều kiện tối thiểu để chấp nhận), Quan trọng (ảnh hưởng đáng kể, có thể trì hoãn nếu được chấp thuận), Bổ sung (nâng cao tiện ích), Mở rộng (ngoài phạm vi hiện tại). Trường tùy chọn vẫn phải đáp ứng ràng buộc khi được cung cấp. Khi cập nhật từng phần, trường không gửi giữ nguyên giá trị hiện tại. Tiêu chí chấp nhận là kết quả mong đợi, không phải kết quả kiểm thử.

### 2.1. Quy ước kiểm thử dữ liệu

- Chuỗi bắt buộc: phân biệt trường thiếu, null, chuỗi rỗng, chuỗi chỉ có khoảng trắng và sai kiểu. Với giới hạn N ký tự, kiểm tra N-1, N, N+1; nếu bắt buộc kiểm tra 0 và 1. Quy tắc chuẩn hóa riêng của từng trường được ưu tiên. Chuỗi tùy chọn phân biệt không truyền, null và chuỗi rỗng; chưa mặc định chúng tương đương.
- Số tiền có tối đa 2 chữ số thập phân: bước biên 0,01; số tiền dương nhỏ nhất 0,01; số dư không âm nhỏ nhất 0; giá trị lớn nhất 9999999999999.99 theo các DC tương ứng. Kiểm tra sai kiểu, âm, 0, vượt biên và quá độ chính xác. Không tự suy ra quy tắc làm tròn đầu vào.
- Ngày tháng: lịch Gregorian; tháng 1–12, ngày 1 đến số ngày thực tế của tháng (28/29/30/31); năm nhuận chia hết cho 4, trừ năm chia hết cho 100 nhưng không chia hết cho 400. Kiểm tra ngày không tồn tại, ngày nhuận, thứ tự ngày bắt đầu/kết thúc. Định dạng dữ liệu trao đổi đề xuất ISO 8601 (YYYY-MM-DD đối với ngày); định dạng ngày giờ được xác nhận theo hợp đồng API. Múi giờ nghiệp vụ Asia/Ho_Chi_Minh đã được nêu tại FR-BUD-13; phạm vi áp dụng chung và giới hạn năm cần xác nhận, không tự đặt giới hạn quá khứ/tương lai.
- Enum: kiểm tra từng giá trị được liệt kê và giá trị ngoài tập; phân biệt chữ hoa/thường nếu hợp đồng quy định.
- Tham chiếu: kiểm tra mã 0, âm, sai kiểu, không tồn tại, thuộc người dùng khác và đối tượng hợp lệ; trạng thái hoặc loại đối tượng phải thỏa BR liên quan.
- Ràng buộc chưa xác định không được dùng làm expected định lượng; ghi nhận điểm chưa rõ và chỉ thiết kế TC cho phần đã xác định.

## 3. Danh sách ràng buộc

### AUT – Quản lý người dùng

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-AUT-01 | Họ tên (full_name) | Chuỗi | Bắt buộc khi đăng ký; sau loại bỏ khoảng trắng đầu cuối, độ dài từ 1 đến 100 ký tự | Bắt buộc | F-AUT-01, F-AUT-09 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-AUT-02 | Email (email) | Chuỗi | Bắt buộc; địa chỉ email hợp lệ theo RFC 5321/5322, phạm vi kiểm thử ASCII; toàn địa chỉ tối đa 254 octet, local-part tối đa 64 octet, mỗi nhãn tên miền tối đa 63 octet; chuẩn hóa theo DC-AUT-04 trước kiểm tra | Bắt buộc | F-AUT-01, F-AUT-05 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-AUT-03 | Email đăng ký | Chuỗi | Không trùng email đã tồn tại | Bắt buộc | F-AUT-01 | Từ chối email đã tồn tại; không tạo tài khoản trùng. |
| DC-AUT-04 | Chuẩn hóa email | Chuỗi | Loại bỏ khoảng trắng đầu cuối và chuyển chữ thường | Bắt buộc | F-AUT-01, F-AUT-05 | Email có chữ hoa hoặc khoảng trắng đầu cuối được chuẩn hóa trước xử lý. |
| DC-AUT-05 | Mật khẩu đăng ký (password) | Chuỗi | Bắt buộc; tối thiểu 8 ký tự | Bắt buộc | F-AUT-01 | Chấp nhận mật khẩu đăng ký (password) đáp ứng điều kiện: bắt buộc; tối thiểu 8 ký tự. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-AUT-06 | Xác nhận mật khẩu (password_confirmation) | Chuỗi | Trùng mật khẩu đăng ký hoặc mật khẩu mới | Bắt buộc | F-AUT-01, F-AUT-12 | Chấp nhận xác nhận mật khẩu (password_confirmation) đáp ứng điều kiện: trùng mật khẩu đăng ký hoặc mật khẩu mới. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-AUT-07 | Mật khẩu đăng nhập | Chuỗi | Bắt buộc; kiểu chuỗi | Bắt buộc | F-AUT-05 | Chấp nhận mật khẩu đăng nhập đáp ứng điều kiện: bắt buộc; kiểu chuỗi. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-AUT-08 | Mật khẩu hiện tại (current_password) | Chuỗi | Bắt buộc khi đổi mật khẩu | Bắt buộc | F-AUT-12 | Chấp nhận mật khẩu hiện tại (current_password) đáp ứng điều kiện: bắt buộc khi đổi mật khẩu. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-AUT-09 | Mật khẩu mới (password) | Chuỗi | Bắt buộc; tối thiểu 8 ký tự; khác mật khẩu hiện tại | Bắt buộc | F-AUT-12 | Chấp nhận mật khẩu mới (password) đáp ứng điều kiện: bắt buộc; tối thiểu 8 ký tự; khác mật khẩu hiện tại. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-AUT-10 | Email khi cập nhật hồ sơ | Chuỗi | Không được thay đổi qua yêu cầu cập nhật hồ sơ | Bắt buộc | F-AUT-09 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-AUT-11 | Token Google (id_token) | Chuỗi | Bắt buộc; tối đa 8192 ký tự | Bắt buộc | F-AUT-02, F-AUT-06 | Chấp nhận token google (id_token) đáp ứng điều kiện: bắt buộc; tối đa 8192 ký tự. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |

### ACC – Quản lý nguồn tiền

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-ACC-01 | Tên nguồn tiền (account_name) | Chuỗi | Bắt buộc khi tạo; chuỗi không rỗng, độ dài từ 1 đến 100 ký tự | Bắt buộc | F-ACC-02, F-ACC-06 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-ACC-02 | Loại nguồn tiền (account_type) | Enum | CASH, REGULAR hoặc SAVINGS | Bắt buộc | F-ACC-01, F-ACC-02 | Chấp nhận loại nguồn tiền (account_type) đáp ứng điều kiện: cash, regular hoặc savings. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-ACC-03 | Tên ngân hàng (bank_name) | Chuỗi | Bắt buộc với nguồn ngân hàng; tối đa 100 ký tự | Bắt buộc | F-ACC-02, F-ACC-06 | Chấp nhận tên ngân hàng (bank_name) đáp ứng điều kiện: bắt buộc với nguồn ngân hàng; tối đa 100 ký tự. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-ACC-04 | Số tài khoản (bank_account_number) | Chuỗi | Bắt buộc với nguồn ngân hàng; tối đa 50 ký tự | Bắt buộc | F-ACC-02, F-ACC-06 | Chấp nhận số tài khoản (bank_account_number) đáp ứng điều kiện: bắt buộc với nguồn ngân hàng; tối đa 50 ký tự. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-ACC-05 | Ngân hàng và số tài khoản | Tổ hợp | Không trùng trong phạm vi một người dùng | Bắt buộc | F-ACC-02, F-ACC-06 | Chấp nhận ngân hàng và số tài khoản đáp ứng điều kiện: không trùng trong phạm vi một người dùng. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-ACC-06 | Số dư ban đầu (initial_balance) | Số thập phân | Không bắt buộc khi tạo; không âm; tối đa 9999999999999.99; tối đa 2 chữ số thập phân | Bắt buộc | F-ACC-02, F-ACC-06 | Chấp nhận 0; từ chối số âm, sai kiểu, vượt 9999999999999.99 hoặc quá 2 chữ số thập phân. |
| DC-ACC-07 | Số dư hiện tại (current_balance) | Số thập phân | Không được tự gán trong yêu cầu tạo hoặc cập nhật | Bắt buộc | F-ACC-02, F-ACC-06 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-ACC-08 | Loại nguồn tiền khi cập nhật | Enum | Không được thay đổi sau khi tạo | Bắt buộc | F-ACC-06 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-ACC-09 | Trạng thái (status) | Enum | ACTIVE hoặc INACTIVE khi cập nhật | Bắt buộc | F-ACC-07, F-ACC-08 | Chấp nhận trạng thái (status) đáp ứng điều kiện: active hoặc inactive khi cập nhật. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |

### CAT – Quản lý danh mục

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-CAT-01 | Tên danh mục (category_name) | Chuỗi | Bắt buộc khi tạo; chuỗi không rỗng, độ dài từ 1 đến 100 ký tự | Bắt buộc | F-CAT-02, F-CAT-03, F-CAT-04 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-CAT-02 | Loại danh mục (category_type) | Enum | INCOME hoặc EXPENSE | Bắt buộc | F-CAT-02, F-CAT-03 | Chấp nhận loại danh mục (category_type) đáp ứng điều kiện: INCOME hoặc EXPENSE. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-CAT-03 | Biểu tượng (icon) | Chuỗi | Có thể bỏ trống; tối đa 100 ký tự | Bắt buộc | F-CAT-02, F-CAT-03, F-CAT-04 | Chấp nhận biểu tượng (icon) đáp ứng điều kiện: có thể bỏ trống; tối đa 100 ký tự. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-CAT-04 | Tính chất chi tiêu (need_type) | Enum | REQUIRED, ESSENTIAL, WANT hoặc NULL | Bắt buộc | F-CAT-02, F-CAT-03, F-CAT-04 | Chấp nhận tính chất chi tiêu (need_type) đáp ứng điều kiện: required, essential, want hoặc null. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-CAT-05 | Mã danh mục cha (parent_category_id) | Số nguyên | Có thể bỏ trống; nếu có giá trị phải lớn hơn hoặc bằng 1 | Bắt buộc | F-CAT-03, F-CAT-04 | Chấp nhận mã danh mục cha (parent_category_id) đáp ứng điều kiện: có thể bỏ trống; nếu có giá trị phải lớn hơn hoặc bằng 1. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-CAT-06 | Danh mục cha | Tham chiếu | Tồn tại, cùng người dùng và cùng loại danh mục | Bắt buộc | F-CAT-03, F-CAT-04 | Chấp nhận danh mục cha đáp ứng điều kiện: tồn tại, cùng người dùng và cùng loại danh mục. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-CAT-07 | Loại danh mục và tính chất chi tiêu | Phụ thuộc | Danh mục thu nhập không được gán tính chất chi tiêu | Bắt buộc | F-CAT-02, F-CAT-03, F-CAT-04 | Chấp nhận loại danh mục và tính chất chi tiêu đáp ứng điều kiện: danh mục thu nhập không được gán tính chất chi tiêu. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-CAT-08 | Loại danh mục khi cập nhật | Enum | Không được thay đổi sau khi tạo | Bắt buộc | F-CAT-04 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-CAT-09 | Trạng thái danh mục (status) | Enum | ACTIVE hoặc INACTIVE khi cập nhật | Bắt buộc | F-CAT-05 | Chấp nhận trạng thái danh mục (status) đáp ứng điều kiện: active hoặc inactive khi cập nhật. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |

### TXN – Quản lý giao dịch

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-TXN-01 | Mã nguồn tiền (account_id) | Số nguyên | Bắt buộc khi tạo; số nguyên >= 1; nguồn tiền tồn tại và thuộc người dùng thực hiện | Bắt buộc | F-TXN-01, F-TXN-02, F-TXN-03, F-TXN-10 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-02 | Loại giao dịch (transaction_type) | Enum | INCOME, EXPENSE hoặc TRANSFER | Bắt buộc | F-TXN-01, F-TXN-02, F-TXN-03 | Chấp nhận loại giao dịch (transaction_type) đáp ứng điều kiện: income, expense hoặc transfer. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-03 | Số tiền (amount) | Số thập phân | Bắt buộc khi tạo; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân | Bắt buộc | F-TXN-01, F-TXN-02, F-TXN-03, F-TXN-10 | Chấp nhận số tiền (amount) đáp ứng điều kiện: bắt buộc khi tạo; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-04 | Thời điểm giao dịch (transaction_date) | Ngày giờ | Bắt buộc khi tạo; ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2 | Bắt buộc | F-TXN-01, F-TXN-02, F-TXN-03, F-TXN-15 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-05 | Mã danh mục (category_id) | Số nguyên | Bắt buộc với thu nhập và chi tiêu; số nguyên dương nếu có giá trị | Bắt buộc | F-TXN-01, F-TXN-02 | Chấp nhận mã danh mục (category_id) đáp ứng điều kiện: bắt buộc với thu nhập và chi tiêu; số nguyên dương nếu có giá trị. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-06 | Danh mục giao dịch | Tham chiếu | Tồn tại, thuộc người dùng và phù hợp loại giao dịch | Bắt buộc | F-TXN-01, F-TXN-02, F-TXN-10 | Chấp nhận danh mục giao dịch đáp ứng điều kiện: tồn tại, thuộc người dùng và phù hợp loại giao dịch. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-07 | Nguồn tiền đích (destination_account_id) | Số nguyên | Bắt buộc với chuyển tiền; số nguyên dương | Bắt buộc | F-TXN-03 | Chấp nhận nguồn tiền đích (destination_account_id) đáp ứng điều kiện: bắt buộc với chuyển tiền; số nguyên dương. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-08 | Nguồn đi và nguồn đến | Phụ thuộc | Hai mã nguồn tiền khác nhau | Bắt buộc | F-TXN-03, F-TXN-10 | Chấp nhận nguồn đi và nguồn đến đáp ứng điều kiện: hai mã nguồn tiền khác nhau. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-09 | Ghi chú (note) | Chuỗi | Không bắt buộc; nếu có giá trị khác null phải là chuỗi; giới hạn độ dài chưa được đặc tả (xem mục 4) | Bắt buộc | F-TXN-05 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-10 | Địa điểm (location) | Chuỗi | Có thể bỏ trống; tối đa 255 ký tự | Bắt buộc | F-TXN-05 | Chấp nhận địa điểm (location) đáp ứng điều kiện: có thể bỏ trống; tối đa 255 ký tự. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-11 | Ảnh phân tích | Tệp | JPEG hoặc PNG; giải mã được | Bắt buộc | F-TXN-06, F-TXN-07 | Chấp nhận ảnh phân tích đáp ứng điều kiện: jpeg hoặc png; giải mã được. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-12 | Dung lượng ảnh gửi phân tích | Số nguyên | Tối đa 1000000 byte sau xử lý | Bắt buộc | F-TXN-06, F-TXN-07 | Ảnh sau xử lý không vượt 1000000 byte; nếu không thể đạt giới hạn thì không gửi. |
| DC-TXN-13 | Kích thước ảnh gửi phân tích | Số nguyên | Chiều rộng và cao dương; tối đa 12000000 pixel sau xử lý | Bắt buộc | F-TXN-06, F-TXN-07 | Ảnh gửi có chiều rộng và cao dương, không vượt 12000000 pixel. |
| DC-TXN-14 | Loại giao dịch lọc (type) | Enum | INCOME, EXPENSE hoặc TRANSFER | Bắt buộc | F-TXN-13 | Chấp nhận loại giao dịch lọc (type) đáp ứng điều kiện: income, expense hoặc transfer. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-15 | Trạng thái lọc (status) | Enum | COMPLETED hoặc CANCELLED | Bắt buộc | F-TXN-13 | Chấp nhận trạng thái lọc (status) đáp ứng điều kiện: completed hoặc cancelled. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-16 | Khoảng thời gian lọc | Ngày | Ngày kết thúc không trước ngày bắt đầu | Bắt buộc | F-TXN-13 | Chấp nhận khoảng thời gian lọc đáp ứng điều kiện: ngày kết thúc không trước ngày bắt đầu. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-17 | Trường sắp xếp (sort) | Enum | transaction_date, amount hoặc transaction_id | Bắt buộc | F-TXN-14 | Chấp nhận trường sắp xếp (sort) đáp ứng điều kiện: transaction_date, amount hoặc transaction_id. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-18 | Thứ tự sắp xếp (direction) | Enum | asc hoặc desc | Bắt buộc | F-TXN-14 | Chấp nhận thứ tự sắp xếp (direction) đáp ứng điều kiện: asc hoặc desc. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-TXN-19 | Loại giao dịch khi cập nhật | Enum | Không thay đổi sau khi tạo | Bắt buộc | F-TXN-10 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |

### REC – Quản lý giao dịch định kỳ

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-REC-01 | Tên lịch (name) | Chuỗi | Bắt buộc khi tạo; chuỗi không rỗng, độ dài từ 1 đến 100 ký tự | Bắt buộc | F-REC-01, F-REC-06 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-REC-02 | Loại giao dịch (transaction_type) | Enum | INCOME hoặc EXPENSE | Bắt buộc | F-REC-01 | Chấp nhận loại giao dịch (transaction_type) đáp ứng điều kiện: income hoặc expense. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-REC-03 | Số tiền (amount) | Số thập phân | Bắt buộc khi tạo; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân | Bắt buộc | F-REC-01, F-REC-03, F-REC-06 | Chấp nhận số tiền (amount) đáp ứng điều kiện: bắt buộc khi tạo; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-REC-04 | Nguồn tiền (account_id) | Số nguyên | Bắt buộc khi tạo; số nguyên >= 1; nguồn tiền tồn tại và thuộc người dùng thực hiện | Bắt buộc | F-REC-01, F-REC-06 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-REC-05 | Danh mục (category_id) | Số nguyên | Bắt buộc khi tạo; số nguyên >= 1; danh mục tồn tại, thuộc người dùng và cùng loại thu/chi của lịch | Bắt buộc | F-REC-01, F-REC-06 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-REC-06 | Chu kỳ (frequency) | Enum | DAILY, WEEKLY, MONTHLY hoặc YEARLY | Bắt buộc | F-REC-01, F-REC-06 | Chấp nhận chu kỳ (frequency) đáp ứng điều kiện: daily, weekly, monthly hoặc yearly. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-REC-07 | Ngày bắt đầu (start_date) | Ngày | Bắt buộc khi tạo; ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2 | Bắt buộc | F-REC-01, F-REC-06 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-REC-08 | Ngày kết thúc (end_date) | Ngày | Không bắt buộc; nếu có không trước ngày bắt đầu | Bắt buộc | F-REC-01, F-REC-06 | Chấp nhận ngày kết thúc (end_date) đáp ứng điều kiện: không bắt buộc; nếu có không trước ngày bắt đầu. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-REC-09 | Ngày giao dịch (transaction_date) | Ngày giờ | Nếu cung cấp khi xác nhận kỳ phải là ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2 | Bắt buộc | F-REC-03 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-REC-10 | Ghi chú (note) | Chuỗi | Không bắt buộc; nếu có giá trị khác null phải là chuỗi; giới hạn độ dài chưa được đặc tả (xem mục 4) | Bắt buộc | F-REC-03 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-REC-11 | Loại giao dịch và danh mục khi xác nhận | Phụ thuộc | Không được truyền giá trị thay thế | Bắt buộc | F-REC-03 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-REC-12 | Loại giao dịch khi cập nhật | Enum | Không thay đổi sau khi tạo lịch | Bắt buộc | F-REC-06 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |

### BUD – Quản lý ngân sách

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-BUD-01 | Tên ngân sách (name) | Chuỗi | Bắt buộc khi tạo; chuỗi không rỗng, độ dài từ 1 đến 100 ký tự | Bắt buộc | F-BUD-01, F-BUD-10 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-BUD-02 | Hạn mức (limit_amount) | Số thập phân | Bắt buộc khi tạo; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân | Bắt buộc | F-BUD-01, F-BUD-10 | Chấp nhận hạn mức (limit_amount) đáp ứng điều kiện: bắt buộc khi tạo; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-BUD-03 | Ngày bắt đầu (start_date) | Ngày | Bắt buộc khi tạo; ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2 | Bắt buộc | F-BUD-01, F-BUD-10 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-BUD-04 | Ngày kết thúc (end_date) | Ngày | Bắt buộc khi tạo; không trước ngày bắt đầu | Bắt buộc | F-BUD-01, F-BUD-10 | Chấp nhận ngày kết thúc (end_date) đáp ứng điều kiện: bắt buộc khi tạo; không trước ngày bắt đầu. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-BUD-05 | Ngưỡng cảnh báo (alert_threshold) | Số thập phân | Không bắt buộc; nếu truyền phải khác null, từ 0 đến 100; tối đa 2 chữ số thập phân | Bắt buộc | F-BUD-01, F-BUD-09, F-BUD-10 | Chấp nhận ngưỡng cảnh báo (alert_threshold) đáp ứng điều kiện: Không bắt buộc; nếu truyền phải khác null, từ 0 đến 100; tối đa 2 chữ số thập phân. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-BUD-06 | Số tiền đã chi (spent_amount) | Số thập phân | Không được tự gán | Bắt buộc | F-BUD-01, F-BUD-06 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-BUD-07 | Trạng thái (status) | Enum | ACTIVE hoặc INACTIVE khi cập nhật | Bắt buộc | F-BUD-10 | Chấp nhận trạng thái (status) đáp ứng điều kiện: active hoặc inactive khi cập nhật. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |

### SAV – Quản lý mục tiêu tiết kiệm

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-SAV-01 | Tên mục tiêu (name) | Chuỗi | Bắt buộc khi tạo; chuỗi không rỗng, độ dài từ 1 đến 100 ký tự | Bắt buộc | F-SAV-01, F-SAV-08 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-02 | Số tiền mục tiêu (target_amount) | Số thập phân | Bắt buộc khi tạo; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân | Bắt buộc | F-SAV-01, F-SAV-08 | Chấp nhận số tiền mục tiêu (target_amount) đáp ứng điều kiện: bắt buộc khi tạo; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-03 | Ngày bắt đầu (start_date) | Ngày | Bắt buộc khi tạo; ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2 | Bắt buộc | F-SAV-01, F-SAV-08 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-04 | Thời hạn (deadline) | Ngày | Không bắt buộc; nếu có không trước ngày bắt đầu | Bắt buộc | F-SAV-01, F-SAV-08 | Chấp nhận thời hạn (deadline) đáp ứng điều kiện: không bắt buộc; nếu có không trước ngày bắt đầu. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-05 | Mô tả (description) | Chuỗi | Không bắt buộc; nếu có giá trị khác null phải là chuỗi; giới hạn độ dài chưa được đặc tả (xem mục 4) | Bắt buộc | F-SAV-01, F-SAV-08 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-06 | Nguồn đóng góp (account_id) | Số nguyên | Bắt buộc; số nguyên >= 1; nguồn đóng góp tồn tại và thuộc người dùng thực hiện | Bắt buộc | F-SAV-02 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-07 | Số tiền đóng góp (amount) | Số thập phân | Bắt buộc; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân | Bắt buộc | F-SAV-02 | Chấp nhận số tiền đóng góp (amount) đáp ứng điều kiện: bắt buộc; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-08 | Ngày đóng góp hoặc giải phóng (contribution_date) | Ngày giờ | Không bắt buộc; nếu cung cấp phải là ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2 | Bắt buộc | F-SAV-02, F-SAV-03 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-09 | Ghi chú (note) | Chuỗi | Không bắt buộc; nếu có giá trị khác null phải là chuỗi; giới hạn độ dài chưa được đặc tả (xem mục 4) | Bắt buộc | F-SAV-02, F-SAV-03 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-10 | Số tiền giải phóng (amount) | Số thập phân | Bắt buộc; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân | Bắt buộc | F-SAV-03 | Chấp nhận số tiền giải phóng (amount) đáp ứng điều kiện: bắt buộc; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-11 | Nguồn tiền giải phóng | Tham chiếu | Không được truyền mã nguồn thay thế | Bắt buộc | F-SAV-03 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-SAV-12 | Số tiền tích lũy (saved_amount) | Số thập phân | Không được tự gán | Bắt buộc | F-SAV-01, F-SAV-05 | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-SAV-13 | Danh sách khoản chi (expenses) | Mảng | Bắt buộc; ít nhất một khoản chi | Bắt buộc | F-SAV-14 | Từ chối danh sách thiếu, rỗng hoặc sai kiểu mảng. |
| DC-SAV-14 | Nguồn tiền khoản chi | Số nguyên | Bắt buộc; số nguyên dương | Bắt buộc | F-SAV-14 | Chấp nhận nguồn tiền khoản chi đáp ứng điều kiện: bắt buộc; số nguyên dương. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-15 | Danh mục khoản chi | Số nguyên | Bắt buộc; số nguyên dương | Bắt buộc | F-SAV-14 | Chấp nhận danh mục khoản chi đáp ứng điều kiện: bắt buộc; số nguyên dương. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-16 | Số tiền khoản chi | Số thập phân | Bắt buộc; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân | Bắt buộc | F-SAV-14 | Chấp nhận số tiền khoản chi đáp ứng điều kiện: bắt buộc; lớn hơn 0; tối đa 9999999999999.99; tối đa 2 chữ số thập phân. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-17 | Ngày khoản chi | Ngày giờ | Không bắt buộc; nếu cung cấp phải là ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2 | Bắt buộc | F-SAV-14 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-SAV-18 | Ghi chú khoản chi | Chuỗi | Không bắt buộc; nếu có giá trị khác null phải là chuỗi; giới hạn độ dài chưa được đặc tả (xem mục 4) | Bắt buộc | F-SAV-14 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |

### RPT – Theo dõi và phân tích tài chính

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-RPT-01 | Ngày bắt đầu (date_from) | Ngày | Nếu cung cấp phải là ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2; mặc định đầu tháng hiện tại | Bắt buộc | F-RPT-08 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-RPT-02 | Ngày kết thúc (date_to) | Ngày | ngày/giờ hợp lệ theo quy ước ngày tháng tại mục 2 nếu cung cấp; mặc định ngày hiện tại; sau áp dụng mặc định không trước ngày bắt đầu | Bắt buộc | F-RPT-08 | Chấp nhận dữ liệu đáp ứng ràng buộc tại cột Ràng buộc và các BR liên quan; từ chối dữ liệu vi phạm, không ghi nhận thay đổi không hợp lệ. |
| DC-RPT-03 | Đơn vị tổng hợp (group_by) | Enum | Không bắt buộc; day, month hoặc year; mặc định day | Bắt buộc | F-RPT-05 | Chấp nhận đơn vị tổng hợp (group_by) đáp ứng điều kiện: day, month hoặc year. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-RPT-04 | Loại giao dịch (type) | Enum | Không bắt buộc; INCOME hoặc EXPENSE; mặc định EXPENSE | Bắt buộc | F-RPT-06 | Chấp nhận loại giao dịch (type) đáp ứng điều kiện: income hoặc expense. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-RPT-05 | Khoảng báo cáo | Khoảng ngày | Chênh lệch tối đa 3660 ngày sau áp dụng mặc định | Bắt buộc | F-RPT-08 | Từ chối khoảng vượt 3660 ngày. |

### COM – Ràng buộc dùng chung

| ID | Trường dữ liệu | Kiểu | Ràng buộc | Mức ưu tiên | ID chức năng | Tiêu chí chấp nhận |
|---|---|---|---|---|---|---|
| DC-COM-01 | Mã định danh tham chiếu | Số nguyên | Số nguyên dương tại các trường tham chiếu được kiểm tra | Bắt buộc | Các chức năng áp dụng | Chấp nhận mã định danh tham chiếu đáp ứng điều kiện: số nguyên dương tại các trường tham chiếu được kiểm tra. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-COM-02 | Mã người dùng (user_id) | Số nguyên | Không tự gán tại API có quy định cấm trường này | Bắt buộc | Các chức năng áp dụng | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-COM-03 | Mã đối tượng | Số nguyên | Không tự gán mã đối tượng mới tại API tạo tương ứng | Bắt buộc | Các chức năng áp dụng | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-COM-04 | Số trang (page) | Số nguyên | Lớn hơn hoặc bằng 1 tại API danh sách nguồn tiền, danh mục, giao dịch, lịch định kỳ, kỳ định kỳ, ngân sách và mục tiêu tiết kiệm | Bắt buộc | F-ACC-03, F-CAT-06, F-TXN-11, F-REC-09, F-REC-11, F-BUD-07, F-SAV-06 | Chấp nhận số trang (page) đáp ứng điều kiện: lớn hơn hoặc bằng 1 tại các API danh sách tương ứng. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-COM-05 | Số bản ghi (per_page) | Số nguyên | Từ 1 đến 100 tại API danh sách nguồn tiền, danh mục, giao dịch, lịch định kỳ, kỳ định kỳ, ngân sách và mục tiêu tiết kiệm | Bắt buộc | F-ACC-03, F-CAT-06, F-TXN-11, F-REC-09, F-REC-11, F-BUD-07, F-SAV-06 | Chấp nhận số bản ghi (per_page) đáp ứng điều kiện: từ 1 đến 100 tại các API danh sách tương ứng. Từ chối giá trị vi phạm; không ghi nhận thay đổi không hợp lệ. |
| DC-COM-06 | Trạng thái (status) | Enum | Không tự gán khi tạo nguồn tiền, danh mục, giao dịch, lịch, ngân sách và mục tiêu | Bắt buộc | Các chức năng áp dụng | Từ chối yêu cầu chứa giá trị bị cấm; giữ nguyên dữ liệu. |
| DC-COM-07 | Trường do hệ thống quản lý | Theo trường | Không tự gán trường tính toán hoặc liên kết do hệ thống quản lý tại API tạo có quy định cấm | Bắt buộc | Các chức năng áp dụng | Từ chối giá trị bị cấm; giữ nguyên dữ liệu. |

## 4. Ghi chú

REQUIRED: bắt buộc; ESSENTIAL: thiết yếu; WANT: mong muốn. Ảnh gốc vượt giới hạn có thể được thu nhỏ trước khi gửi phân tích. Đơn vị tổng hợp API khác bộ chọn kỳ báo cáo trên giao diện.

### 4.1. Điểm cần xác nhận trước khi thiết kế thêm TC biên

| DC | Nội dung chưa xác định | Cách xử lý |
|---|---|---|
| DC-AUT-05, DC-AUT-09 | Độ dài tối đa và tập ký tự mật khẩu | Giữ min 8; xác nhận chính sách mật khẩu, không suy từ hành vi code |
| DC-ACC-04 | Tập ký tự số tài khoản, số 0 đầu | Giữ max 50; xác nhận quy tắc nghiệp vụ ngân hàng |
| DC-CAT-03 | Tập biểu tượng hợp lệ | Giữ max 100; xác nhận danh mục/định dạng icon |
| DC-TXN-09, DC-REC-10, DC-SAV-05, DC-SAV-09, DC-SAV-18 | Giới hạn độ dài, null/rỗng | Xác nhận giới hạn nghiệp vụ hoặc tuyên bố không có giới hạn riêng |
| DC-TXN-04, DC-REC-07, DC-REC-09, DC-BUD-03, DC-SAV-03, DC-SAV-08, DC-SAV-17, DC-RPT-01, DC-RPT-02 | Định dạng API, miền năm, múi giờ, ngày tương lai/quá khứ | Áp dụng quy ước lịch; đối chiếu BR và hợp đồng API trước khi chốt |
| DC-SAV-13 | Số khoản chi tối đa | Giữ min 1; xác nhận có giới hạn nghiệp vụ hay không |
| DC-ACC-06, DC-BUD-05, DC-COM-04, DC-COM-05 | Giá trị mặc định | Xác nhận theo yêu cầu/hợp đồng API |
| DC-COM-01, DC-COM-02, DC-COM-03, DC-COM-07 | Danh sách trường và chức năng áp dụng | Lập ánh xạ cụ thể theo FL/BR/API; không suy rộng quy tắc cấm |

DC-AUT-02 được điều chỉnh theo quyết định sử dụng giới hạn tiêu chuẩn SMTP (RFC 5321, mục 4.5.3.1; RFC 5322 về cú pháp). Giới hạn 254 octet suy từ đường dẫn SMTP 256 octet gồm hai dấu bao. Không dùng hành vi Laravel/Egulias để thay đổi expected. Kết quả thực thi cũ được giữ nguyên; cần đồng bộ điều kiện kiểm thử và RTM.

## 5. Tổng hợp

| Nhóm | Số lượng |
|---|---:|
| AUT | 11 |
| ACC | 9 |
| CAT | 9 |
| TXN | 19 |
| REC | 12 |
| BUD | 7 |
| SAV | 18 |
| RPT | 5 |
| COM | 7 |
| **Tổng cộng** | **97** |
