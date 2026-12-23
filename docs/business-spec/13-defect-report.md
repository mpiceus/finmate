# DEF-AUT-001 — Đăng ký chấp nhận họ tên kiểu số

- Trạng thái: Open; TC-IT-AUT-006 FAIL; P2 theo TC.
- Yêu cầu: FR-AUT-01, DC-AUT-01; COND-AUT-011.
- Build: 4d308af866c5aea99d34206410ccb37fcea04cc2; testing/backend.
- Môi trường: GitHub Actions Ubuntu 24.04, PHP 8.2.37, PostgreSQL test độc lập; 23/12/2026.
- Tái hiện: fixture R, POST /api/v1/auth/register với email mới hợp lệ, mật khẩu và xác nhận hợp lệ, full_name là JSON number 123.
- Expected: HTTP 422, lỗi full_name.
- Actual: HTTP 201; assertion HTTP thất bại trước khi kiểm tra DB, chưa xác minh trực tiếp dữ liệu lưu.
- Nguyên nhân: RegisterRequest::prepareForValidation ép (string) trước rule string; số 123 thành chuỗi "123".
- Ảnh hưởng: chấp nhận sai kiểu dữ liệu đầu vào; chưa đánh giá trên production.
- Đề xuất: chỉ chuẩn hóa chuỗi khi is_string, giữ kiểu gốc để validation; chưa sửa sản phẩm.
- Minh chứng: [log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [artifact HTML/JUnit/PNG](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321); ảnh đã tạo theo workflow, chưa xem trực quan; hết hạn 22/01/2027.
- Retest: chưa thực hiện.
