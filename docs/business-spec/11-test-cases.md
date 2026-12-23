# Ca kiểm thử

[Chỉ mục](README.md) · [Kế hoạch](10-test-plan.md)

## Phương pháp thiết kế và lựa chọn ca kiểm thử

Áp dụng kiểm thử dựa trên yêu cầu kết hợp kiểm thử dựa trên rủi ro. Không đặt hạn mức số lượng TC cho từng module hoặc toàn hệ thống. Số lượng xuất phát từ yêu cầu, điều kiện kiểm thử và kỹ thuật thiết kế.

| Nhóm | Phạm vi | Nguyên tắc |
|---|---|---|
| Core | Luồng thành công, thất bại, trường bắt buộc (thiếu/rỗng), kiểu dữ liệu, định dạng, giá trị biên có ý nghĩa, BR và DC | Thiết kế đầy đủ các điều kiện cơ bản áp dụng được |
| Risk-based | Bảo mật, phân quyền, tính toán tài chính, toàn vẹn dữ liệu, rollback, đồng thời, nghi vấn lỗi | Ưu tiên theo Risk Register và P1–P4 trong danh sách điều kiện |
| Extended | Tổ hợp dư thừa, biến thể tương đương, ngoại lệ hiếm | Lựa chọn đại diện; ghi lý do phần chưa bao phủ |

Sử dụng phân vùng tương đương, giá trị biên, bảng quyết định, chuyển đổi trạng thái và hộp trắng phù hợp. Thu gọn bằng loại trùng và tái sử dụng test hiện có, không bỏ validation cơ bản chỉ để đạt số lượng mục tiêu. Không cần kiểm thử mọi tổ hợp đầu vào hoặc thực thi toàn bộ TC nếu nguồn lực không cho phép.

## Quy tắc quản lý TC và truy vết

- Giữ nguyên danh sách điều kiện kiểm thử và đặc tả đã duyệt. Không tự sửa BR, DC, FR, NFR hoặc logic sản phẩm.
- Mỗi TC chính thức có một ID duy nhất theo dạng TC-UT-MODULE-NNN, TC-IT-MODULE-NNN hoặc mức kiểm thử tương ứng. Không dùng alias hay ID phụ. Một TC có thể ánh xạ nhiều yêu cầu và điều kiện; các dataset độc lập có ID riêng.
- Mỗi TC ghi đối tượng, tiền điều kiện, dữ liệu, bước thực hiện, expected có thể kiểm chứng, kỹ thuật, mức/loại, ưu tiên, mã yêu cầu và điều kiện liên quan. Phân loại UT/IT theo dependency thực tế, không theo tên thư mục.
- Expected dựa trên đặc tả đã duyệt; đối chiếu source để phát hiện sai lệch, không sửa expected để test PASS. Hành vi chưa được đặc tả được ghi riêng là kiểm chứng hành vi, không tự đặt BR mới.
- Rà soát test có sẵn trước khi viết mới; chỉ ghi bao phủ nếu assertion thực sự kiểm tra điều kiện. Mock không chứng minh hành vi dependency thật.
- RTM phân biệt bao phủ đầy đủ, một phần, chưa bao phủ; ghi rõ lý do và phần còn thiếu. Phân biệt độ bao phủ phân tích, thiết kế, tỷ lệ thực thi và kết quả PASS/FAIL/BLOCKED/NOT RUN; không suy diễn kết quả chưa chạy.

| Mã | Lý do chưa bao phủ |
|---|---|
| NC-01 | Rủi ro thấp hơn, có căn cứ từ Risk Register |
| NC-02 | Giới hạn thời gian hoặc nguồn lực |
| NC-03 | Chức năng chưa triển khai |
| NC-04 | Thiếu điều kiện môi trường kiểm thử |
| NC-05 | Phạm vi kiểm thử mở rộng |

Không sử dụng các lý do trên để loại bỏ máy móc ca Core. Điều kiện được TC module khác bao phủ phải tham chiếu ID TC đó, không tính là chưa bao phủ.

## Quy trình bàn giao và thực thi

Hoàn thiện từng module: thiết kế TC, loại trùng, đối chiếu test hiện có, cập nhật RTM, duyệt và commit tài liệu trước khi bàn giao module cho session thực thi. Các module có thể thực hiện song song sau khi bàn giao. Tài liệu trên docs/business-spec; PHPUnit và cấu hình kiểm thử trên testing/backend; không sửa hoặc merge vào feature phục vụ demo. Session thực thi đọc bản tài liệu đã duyệt, chạy baseline trước khi thêm test mới, dùng DB kiểm thử cô lập và GitHub Actions; không kiểm thử phá hoại trên production/Render. Ghi nhận kết quả và bằng chứng thực tế, lập bug khi xác nhận sai lệch; không tự sửa logic sản phẩm. Các thay đổi đặc tả hoặc expected cần được duyệt riêng.

## Danh sách ca kiểm thử

| TC | ID yêu cầu | Mức/loại | Điều kiện | Dữ liệu | Bước | Kết quả mong đợi | Ưu tiên |
|---|---|---|---|---|---|---|---|

## Lần thực thi

| Run ID | TC | ENV | Build | Kết quả thực tế | Trạng thái | Minh chứng | BUG |
|---|---|---|---|---|---|---|---|
