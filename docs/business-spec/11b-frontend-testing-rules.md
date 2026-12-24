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
