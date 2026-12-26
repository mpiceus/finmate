# Quy tắc kiểm thử tự động Frontend FinMate

## Nhánh và môi trường
- Tách testing/frontend-<module> từ feature; ACC dùng testing/frontend-acc. Không ghi vào feature/main/develop, không merge hoặc deploy.
- Tài liệu chính thức trên docs/business-spec; đọc 11-test-cases.md trước khi thiết kế. Mỗi phiên chỉ phụ trách module được giao; không ghi đè tài liệu phiên khác.
- GitHub Actions chạy Flutter Test trên runner riêng; dùng SDK tương thích pubspec và lockfile. Không gọi production, không dùng dữ liệu hoặc token thật.
## Thiết kế
- Core + Risk-based + Extended; giữ ca cơ bản, ưu tiên rủi ro và nghi vấn; tái sử dụng assertion hiện có.
- UT cô lập đơn vị; widget test phân loại UT/IT theo dependency thực tế. IT phối hợp nhiều thành phần thực, fake tại ranh giới; không tuyên bố đã kiểm thử backend thực nếu dùng fake.
- Mỗi TC có mã duy nhất, căn cứ FR/BR/DC/điều kiện, tiền điều kiện, dữ liệu, bước, expected, mức, ưu tiên, kỹ thuật và trạng thái. Kiểm tra quy ước mã chung trước khi cấp mã; không trùng backend.
- IT ghi thành phần phối hợp, dữ liệu vào/ra, điểm tích hợp và ánh xạ TC. Cập nhật RTM; không nhân bản TC liên module.
## Thực thi
- Chạy baseline trước, sau đó bổ sung script theo ưu tiên. Dùng fake repository, HTTP interceptor, ProviderScope và dữ liệu xác định; dùng Completer cho race condition.
- Không sửa sản phẩm, đặc tả hoặc expected để ép PASS. Không thay đổi SDK constraint để che lỗi môi trường.
- Mỗi dataset độc lập có kết quả truy vết; không suy diễn PASS từ CI xanh nếu thiếu assertion.
- Lưu log, commit SHA, run URL, phiên bản SDK, kết quả thực tế. Ca chưa chạy ghi NOT RUN và lý do; BLOCKED chỉ khi có trở ngại thực tế. Nghi vấn chưa có oracle đưa vào bảng cần xác minh, không kết luận bug.
- FAIL: đối chiếu expected, script, môi trường và bug hiện có. Nếu trùng bug, bổ sung mã TC vào bug cũ; nếu mới và có bằng chứng, lập defect. Không tự sửa logic.
- Tổng kết số thiết kế, thực thi, PASS/FAIL/NOT RUN/BLOCKED, phạm vi và hạn chế; đối chiếu RTM và tài liệu điểm tích hợp.

## Kiểm soát nhiều lớp FE/BE (Defense in Depth) – FinMate V1
- FE và BE đều có trách nhiệm kiểm soát dữ liệu tại ranh giới của mình. FE kiểm tra đầu vào theo ràng buộc áp dụng cho giao diện, ngăn gửi trùng khi đang xử lý, xử lý lỗi API, kiểm tra tính hợp lệ và tính nhất quán của dữ liệu response trước khi hiển thị hoặc sử dụng. BE vẫn là lớp quyết định tính hợp lệ nghiệp vụ, phân quyền và toàn vẹn dữ liệu; không tin cậy FE.
- Khi thiết kế TC, xác định rõ lớp chịu trách nhiệm, oracle và cơ chế bảo vệ ở lớp còn lại. Ưu tiên Core + Risk-based; không nhân đôi toàn bộ TC BE ở FE. Chọn đại diện ràng buộc, biên, lỗi nghi vấn và tình huống có ảnh hưởng thực tế.
- BE đã chặn dữ liệu sai không tự động biến thiếu sót FE thành PASS. Nếu yêu cầu kiểm soát FE đã được xác lập và assertion chứng minh vi phạm, ghi defect FE kể cả khi BE giảm hậu quả. Nếu chỉ có yêu cầu nghiệp vụ chung mà chưa xác lập trách nhiệm FE cụ thể, ghi nghi vấn QA hoặc đề xuất cải tiến phòng vệ; không tự sửa expected hay đặc tả để hợp thức hóa defect.
- Phân biệt lỗi kiểm tra input FE với lỗi xử lý response: mock response sai ngày, sai ID hoặc sai định dạng chỉ chứng minh khả năng phòng vệ FE; không chứng minh BE thực tế trả sai dữ liệu, không suy diễn mất dữ liệu hoặc lộ dữ liệu.
- Với thao tác gửi trùng, cache cũ, phân trang, điều hướng và hiển thị, đối chiếu trách nhiệm FE độc lập; kiểm chứng hậu quả thực tế, cơ chế khóa/chống trùng/validation BE nếu có. Không kết luận lỗi sản phẩm khi lỗi nằm ở script hoặc môi trường.
- Mỗi defect/QA ghi rõ TC, expected, actual, nguồn oracle, vị trí mã, điều kiện tái hiện, lớp FE/BE, cơ chế bảo vệ lớp còn lại (đã kiểm chứng bằng mã/test hay chưa), ảnh hưởng thực tế, rủi ro còn lại, severity và minh chứng. Thiếu phòng vệ với response ngoài hợp đồng thường đánh giá Low nếu BE đã bảo đảm dữ liệu và chưa chứng minh hậu quả lớn; không mặc định mọi lỗi đều Low.
- Giữ nguyên log và kết quả assertion gốc. Phân loại defect/QA độc lập với kết quả chạy; không đổi FAIL thành PASS chỉ vì BE có kiểm soát. Đối chiếu defect hiện có theo nguyên nhân và phạm vi; trùng thì bổ sung TC vào mã cũ. Không tạo bug mới chỉ vì một TC khác thất bại.
- Ca phụ thuộc thời điểm/múi giờ phải ghi điều kiện chạy và timezone; SKIP không tính PASS, ánh xạ NOT RUN hoặc BLOCKED theo lý do thực tế. Phân biệt số script CI (gồm baseline) với số TC chính thức; chỉ chốt PASS TC khi đủ assertion theo thiết kế.
