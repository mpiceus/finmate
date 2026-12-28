# Tổng quan các lỗi AUT

Quản lý phiên bản phát hiện và retest theo [baseline BL-01/BL-02](10b-test-baselines.md). Giữ lịch sử và evidence gốc; ghi SHA/baseline thực tế từng lần tái hiện, không tạo defect trùng khi hồi quy. Nếu chưa xác minh SHA, ghi rõ chưa xác minh.


Các mô tả dưới đây giải thích biểu hiện, kết quả mong đợi, kết quả thực tế và ảnh hưởng bằng ngôn ngữ dễ hiểu. Chi tiết kỹ thuật, lịch sử thực thi và bằng chứng được giữ ở các mục tiếp theo.

| Mã lỗi | Mô tả dễ hiểu | Mong đợi | Thực tế | Nguyên nhân và ảnh hưởng |
|---|---|---|---|---|
| DEF-AUT-001 | Gửi họ tên kiểu số (JSON number 123) qua API đăng ký | Từ chối kiểu số, HTTP 422 | HTTP 201 | Ép số thành chuỗi trước validation; chấp nhận sai kiểu dữ liệu. Không đồng nghĩa cấm chuỗi chứa chữ số. |
| DEF-AUT-002 | Email hợp lệ có nhãn tên miền dài 63 octet sau dấu chấm bị từ chối. Ví dụ user@mail.example.com có các nhãn mail, example, com. | HTTP 201 | HTTP 422 | Egulias tính thừa dấu chấm vào nhãn tiếp theo (Off-by-one); cản đăng ký bằng email hợp lệ. |
| DEF-AUT-003 | Email có tổng độ dài 255 octet vượt giới hạn SMTP 254 octet | HTTP 422 | HTTP 201, DB có user | max:255 cho phép vượt chuẩn; rủi ro dữ liệu email không phù hợp để gửi thư. Chưa kiểm thử gửi thư thực tế. |
| DEF-AUT-004 | Hai yêu cầu đăng ký cùng email gửi đồng thời | Một HTTP 201, một HTTP 422 lỗi email | Một HTTP 201, một HTTP 500 | Tranh chấp giữa kiểm tra và ghi, PostgreSQL báo 23505; ngoại lệ chưa được xử lý thành lỗi nghiệp vụ. DB vẫn chỉ có một user, một CASH, 57 danh mục. |
| DEF-AUT-005 (đề xuất) | Phần trước dấu @ (local-part, ví dụ nguyenvana trong nguyenvana@gmail.com) dài 65 octet, vượt giới hạn 64 | HTTP 422 | HTTP 201 | Chưa xác minh nguyên nhân gốc hoặc persistence trực tiếp; chấp nhận email vượt giới hạn thành phần. S3/P3 đề xuất, chưa duyệt. Rủi ro: có thể chấp nhận email không đúng chuẩn, ảnh hưởng khả năng liên lạc; chưa kiểm chứng gửi thư. |

Ba lỗi email kiểm tra các ràng buộc độc lập: độ dài nhãn tên miền, tổng độ dài địa chỉ, độ dài local-part. Với fixture ASCII, số ký tự bằng số octet. Không suy diễn khả năng gửi nhận thư hoặc tần suất xảy ra trên production từ các test này.

# Báo cáo lỗi (Defect Report)

## 1. Tổng hợp

| Tổng | Open | Closed | S2 | S3 |
|---|---|---|---|---|
| 23 | 23 | 0 | 8 | 15 |

## 2. Defect Register

| Defect ID | Module | Tên lỗi | Test Case | Severity | Priority | Status | Rủi ro/Ảnh hưởng nghiệp vụ |
|---|---|---|---|---|---|---| --- |
| DEF-AUT-001 | AUT | Đăng ký chấp nhận họ tên kiểu số | TC-IT-AUT-006 | S2 Major | P2 High | Fixed/Verified BL-03 (nhánh riêng) | Hồ sơ sai kiểu dữ liệu, giảm tính toàn vẹn thông tin. |
| DEF-AUT-002 | AUT | Từ chối email hợp lệ có nhãn DNS 63 octet sau dấu chấm | TC-IT-AUT-061, TC-IT-AUT-072 | S3 Minor | P3 Medium | Open | Người có email hợp lệ ở biên không thể đăng ký. |
| DEF-AUT-003 | AUT | Validation chấp nhận email vượt 254 octet | TC-IT-AUT-073 | S3 Minor | P3 Medium | Open | Có thể lưu email vượt chuẩn SMTP; chưa kiểm chứng gửi thư. |
| DEF-AUT-004 | AUT | HTTP 500 khi đăng ký đồng thời cùng email | TC-IT-AUT-074 | S3 Minor | P3 Medium | Open | Đăng ký đồng thời nhận lỗi máy chủ thay vì thông báo email trùng; dữ liệu vẫn duy nhất. |
| DEF-AUT-006 | AUT | Chấp nhận token rỗng | TC-UT-AUT-016 | S3 Minor (đề xuất) | P3 Medium (đề xuất) | Open | Có thể báo đăng nhập thành công nhưng phiên không hợp lệ. |
| DEF-AUT-007 | AUT | Cache hồ sơ cũ sau 401 | TC-IT-AUT-095 | S2 Major (đề xuất) | P1 (đề xuất) | Open | Nguy cơ lộ hồ sơ tài khoản trước trên cùng thiết bị. |
| DEF-AUT-008 | AUT | 401 phiên cũ xóa phiên mới | TC-IT-AUT-096 | S2 Major (đề xuất) | P2 High (đề xuất) | Open | Người dùng có thể bị đăng xuất ngoài ý muốn, gián đoạn thao tác. |
| DEF-ACC-001 | ACC | Tràn kiểu dữ liệu khi tổng hợp số dư | TC-IT-ACC-157 | S3 Minor | P3 Medium | Open | Tổng số dư lớn có thể không hiển thị, cản trở theo dõi tài sản. |
| DEF-ACC-002 | ACC | Treo trạng thái tải khi đổi bộ lọc | TC-UT-ACC-013, TC-UT-ACC-014 | S2 Major | P2 High | Open | Người dùng bị kẹt ở trạng thái tải, không xem được dữ liệu theo bộ lọc. |
| DEF-ACC-003 | ACC | Bắt buộc nhập số dư ban đầu | TC-IT-ACC-158, TC-ST-ACC-010 | S3 Minor | P3 Medium | Open | Không thể tạo nguồn tiền khi bỏ trống số dư ban đầu theo quy tắc cho phép. |
| DEF-ACC-004 | ACC | Danh sách chọn nguồn tiền không đồng bộ sau tạo hoặc đổi trạng thái | TC-ST-ACC-005, TC-ST-ACC-006 | S2 Major | P2 High | Open | Nguồn đã ngừng vẫn được hiển thị; nguồn mới hoặc đã kích hoạt lại không chọn được trong phiên hiện tại. |
| DEF-CAT-001 | CAT | Không có thao tác đổi icon khi sửa danh mục | TC-IT-CAT-188, TC-ST-CAT-004 | S3 Minor (đề xuất) | P2 High (đề xuất) | Open | Không thể cập nhật icon theo FR-CAT-04. |
| DEF-CAT-002 | CAT | Hiển thị No parent khi tải cây lỗi | TC-IT-CAT-199 | S3 Minor (đề xuất) | P2 High (đề xuất) | Open | Người dùng hiểu nhầm danh mục con là danh mục gốc. |
| DEF-CAT-003 | CAT | Ô chọn danh mục cha tràn ngang | TC-ST-CAT-001, TC-ST-CAT-002, TC-ST-CAT-005 | S3 Minor (đề xuất) | P2 High (đề xuất) | Open | Nội dung ô chọn cha bị tràn, có thể che khuất thông tin khi tạo/sửa danh mục. |
| DEF-CAT-004 | CAT | Thẻ danh mục tràn dọc | TC-ST-CAT-002, TC-ST-CAT-005, TC-ST-CAT-006 | S3 Minor (đề xuất) | P3 Medium (đề xuất) | Open | Nội dung thẻ danh mục vượt vùng hiển thị, giảm khả năng đọc. |
| DEF-REC-001 | REC | Dự báo sai số dư khi xác nhận/hủy kỳ đồng thời | TC-IT-REC-761–764 | S2 Major (đề xuất) | P1 | Open | Dự báo số dư sai có thể dẫn đến quyết định chi tiêu không phù hợp. |
| DEF-REC-002 | REC | Hiển thị sai trạng thái kỳ sau khi khôi phục kết quả xác nhận | TC-IT-REC-784 | S2 Major (đề xuất) | P1 (đề xuất) | Open | Người dùng tưởng kỳ đã bị vô hiệu hóa vẫn đang chờ xác nhận và có thể bấm xác nhận lại; chưa chứng minh phát sinh giao dịch sai. |
| DEF-BUD-001 | BUD | API chấp nhận spent_amount=null | TC-IT-BUD-053, TC-IT-BUD-054 | S3 Minor (đề xuất) | P2 High (đề xuất) | Fixed/Verified BL-03 (nhánh riêng) | Giá trị chi tiêu null có thể làm dữ liệu ngân sách thiếu nhất quán. |
| DEF-BUD-002 | BUD | FE chấp nhận ngày không tồn tại | TC-UT-BUD-020 | S3 Minor (đề xuất) | P2 (đề xuất) | Open | Ngày sai có thể bị chuẩn hóa thành ngày khác; BE validate ngày, chỉ mock response. |
| DEF-BUD-003 | BUD | FE mất khóa gửi khi sửa draft | TC-IT-BUD-148 | S3 Minor (đề xuất) | P2 (đề xuất) | Open | Hai request; BE khóa và chặn trùng kỳ, chưa chứng minh ghi trùng. |
| DEF-BUD-004 | BUD | FE không đối chiếu ID summary | TC-IT-BUD-174 | S3 Minor (đề xuất) | P2 (đề xuất) | Open | Có thể hiển thị nhầm số liệu nếu response sai; BE truy vấn đúng ID. |
| DEF-BUD-005 | BUD | Chi tiết ngân sách tràn màn hình nhỏ | TC-IT-BUD-175, TC-ST-BUD-001 | S2 Major (đề xuất) | P2 (đề xuất) | Open | Chỉ số bị che, overflow 43–81 px ở 360x800. |
| DEF-BUD-006 | BUD | Cache ngân sách ngoài danh sách không cập nhật | TC-IT-BUD-179, TC-ST-BUD-004 | S2 Major (đề xuất) | P2 (đề xuất) | Open | Chi hiển thị 1250 thay vì 1350; không chứng minh DB sai. |
| DEF-BUD-007 | BUD | HOME bỏ sót ngân sách trang sau | TC-IT-BUD-184 | S3 Minor (đề xuất) | P2 (đề xuất) | Open | Chỉ tải 100 ACTIVE, ngân sách hiện tại có thể không hiện; hiếm. |

| DEF-RPT-001 | RPT | Bỏ qua kiểm tra kỳ khi thiếu ngày kết thúc | TC-IT-RPT-001, TC-IT-RPT-002 | S3 Minor | P3 Medium | Open | Kỳ không hợp lệ có thể làm sai phạm vi phân tích hoặc tăng tải truy vấn. |
| DEF-RPT-002 | RPT | Tràn số tổng thu | TC-IT-RPT-003 | S3 Minor | P3 Medium | Open | Báo cáo tổng thu lớn có thể lỗi và không cung cấp số liệu. |
| DEF-RPT-003 | RPT | Giao dịch đúng hiện tại bị tính là tương lai | TC-IT-RPT-004 | S3 Minor | P3 Medium | Open | Sai số lượng giao dịch dự kiến do tính giao dịch hiện tại vào tương lai. |
| DEF-RPT-004 | RPT | Tổng quan bỏ sót cảnh báo ngân sách | TC-IT-RPT-005 | S3 Minor | P3 Medium | Open | Người dùng có thể bỏ lỡ cảnh báo và tiếp tục chi tiêu vượt ngưỡng. |

| DEF-SAV-001 | SAV | Tính ngày tiết kiệm trước ngày bắt đầu mục tiêu | TC-IT-SAV-001 | S3 Minor (đề xuất) | P2 (đề xuất) | Open | Tính ngày ngoài thời gian mục tiêu có thể làm sai đánh giá tiến độ. |
| DEF-SAV-002 | SAV | Sửa số tiền khi đang gửi làm mở khóa nút đóng góp | TC-IT-SAV-147 | S2 Major (đề xuất) | P1 (đề xuất) | Open | Có thể gửi hai yêu cầu khi yêu cầu đầu chưa hoàn tất; tiền dành riêng có thể tăng ngoài ý muốn nếu cả hai được backend chấp nhận. |
| DEF-SAV-003 | SAV | Màn hình hoàn thành mục tiêu lỗi bố cục dropdown nguồn tiền | TC-ST-SAV-016, TC-ST-SAV-017 | S2 Major (đề xuất) | P2 (đề xuất) | Open | Có thể không hiển thị hoặc thao tác được màn hình hoàn thành; đã tái hiện qua luồng thông thường TC-ST-SAV-017. |

| DEF-TXN-001 | TXN | Không xóa được ghi chú và địa điểm khi sửa giao dịch | TC-UT-TXN-002, TC-UT-TXN-003 | S3 Minor (đề xuất) | P2 High (đề xuất) | Open | Thông tin cũ có thể tiếp tục tồn tại dù người dùng đã xóa. |
| DEF-TXN-002 | TXN | Không làm mới số dư nguồn tiền cũ khi đổi nguồn giao dịch | TC-IT-TXN-271, TC-ST-TXN-011 | S2 Major (đề xuất) | P1 (đề xuất) | Open | Hiển thị số dư cũ, có thể dẫn đến quyết định chi tiêu sai; chưa chứng minh DB sai. |

## 3. Chi tiết lỗi và lịch sử phân tích


### DEF-AUT-001 — Đăng ký chấp nhận họ tên kiểu số

| Trường thông tin | Nội dung |
|---|---|
| Trạng thái | Open; TC-IT-AUT-006 FAIL; P2 theo TC.; Severity S2 (Major), Priority P2 (High), đã duyệt 23/12/2026. |
| Yêu cầu | FR-AUT-01, DC-AUT-01; COND-AUT-011. |
| Build | 4d308af866c5aea99d34206410ccb37fcea04cc2; testing/backend. |
| Môi trường | GitHub Actions Ubuntu 24.04, PHP 8.2.37, PostgreSQL test độc lập; 23/12/2026. |
| Tái hiện | fixture R, POST /api/v1/auth/register với email mới hợp lệ, mật khẩu và xác nhận hợp lệ, full_name là JSON number 123. |
| Expected | HTTP 422, lỗi full_name. |
| Actual | HTTP 201; assertion HTTP thất bại trước khi kiểm tra DB, chưa xác minh trực tiếp dữ liệu lưu. |
| Nguyên nhân | RegisterRequest::prepareForValidation ép (string) trước rule string; số 123 thành chuỗi "123". |
| Ảnh hưởng | chấp nhận sai kiểu dữ liệu đầu vào; chưa đánh giá trên production. |
| Đề xuất | chỉ chuẩn hóa chuỗi khi is_string, giữ kiểu gốc để validation; chưa sửa sản phẩm. |
| Minh chứng | [log](https://github.com/mpiceus/finmate/actions/runs/51252386506/job/158314631768), [artifact HTML/JUnit/PNG](https://github.com/mpiceus/finmate/actions/runs/51252386506/artifacts/17629625321); ảnh đã tạo theo workflow, chưa xem trực quan; hết hạn 22/01/2027. |
| Chạy lại trên build a0c0206 (chưa sửa sản phẩm) | vẫn HTTP 201 thay vì 422; [run 51260242722](https://github.com/mpiceus/finmate/actions/runs/51260242722). Chưa retest sau sửa lỗi. |

### Sai lệch chờ phân tích AUT

| Trường thông tin | Nội dung |
|---|---|
| TC-IT-AUT-061 | lịch sử fixture 255 ký tự thuộc đặc tả cũ; sau quyết định DC-AUT-02 v0.07, fixture 254 ký tự vẫn bị từ chối. Xem DEF-AUT-002 và DEF-AUT-003; giữ nguyên lịch sử thực thi. |
| TC-IT-AUT-004 | hai worker trả 500 và 201, assertion một user, một CASH, 57 danh mục đạt; cleanup thành công. Đã xác nhận UniqueConstraintViolationException (SQLSTATE 23505); xem phân tích AUT-004 bên dưới. Đã duyệt expected phản hồi đồng thời và DEF-AUT-004. |
| Bằng chứng chung | [run 51260242722](https://github.com/mpiceus/finmate/actions/runs/51260242722), [artifact](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768). |

### DEF-AUT-002 — Từ chối email hợp lệ có nhãn DNS 63 octet sau dấu chấm

| Trường thông tin | Nội dung |
|---|---|
| Trạng thái | Open; Severity S3 (Minor), Priority P3 (Medium), đã duyệt 23/12/2026; người xử lý chưa phân công; ngày 23/12/2026. |
| Yêu cầu | FR-AUT-01, DC-AUT-02 v0.07; TC-IT-AUT-061, TC-IT-AUT-072. |
| Môi trường | CI testing/backend, Ubuntu 24.04, PHP 8.2, Laravel 12.70.1, Egulias 4.0.4, PostgreSQL test; build e5b1750. |
| Tái hiện | POST /api/v1/auth/register với fixture đăng ký hợp lệ, email ASCII local-part 64 ký tự, các nhãn domain 63,63,57,3 ký tự (tổng 254); email mới. |
| Expected | HTTP 201, người dùng được tạo. Actual: HTTP 422, lỗi email; TC 061/072 thất bại trước assertion lưu DB. |
| Đối chứng | cùng tổng 254, nhãn 63,62,58,3 được validator chấp nhận; nhãn 62,63,58,3 hoặc 63,57,63,3 bị từ chối. Egulias trả LabelTooLong, code 245. |
| RCA | DomainPart.php dòng 293–313; sau khi kiểm tra nhãn tại dấu chấm và reset label ở dòng 299, dòng 301 nối token hiện tại (dấu chấm) vào label. Nhãn ASCII tiếp theo dài 63 bị tính thành 64. Điều kiện strlen(label)>63 tự nó đúng, lỗi nằm ở tích lũy dấu phân cách. Kết luận từ mã nguồn cài đặt trên CI và đối chứng, không phải giới hạn tổng chiều dài. |
| Ảnh hưởng | từ chối dữ liệu hợp lệ, người dùng bị cản đăng ký; chưa đo tần suất thực tế. |
| Đề xuất | đánh giá phiên bản thư viện đã khắc phục hoặc giải pháp validation phù hợp tiêu chuẩn; không sửa vendor trực tiếp trong sản phẩm; retest cả nhãn đầu/sau dấu chấm 62/63/64 và tổng 253/254/255. |
| Bằng chứng | [run 51262172942](https://github.com/mpiceus/finmate/actions/runs/51262172942), [run 51266154049](https://github.com/mpiceus/finmate/actions/runs/51266154049), [run 51268324786](https://github.com/mpiceus/finmate/actions/runs/51268324786), log EMAIL-CONTROL, EMAIL-SOURCE. Chưa sửa, chưa retest sau sửa. |

### DEF-AUT-003 — Validation chấp nhận email vượt 254 octet

| Trường thông tin | Nội dung |
|---|---|
| Trạng thái | Open (đã xác nhận tại API và DB); Severity S3 (Minor), Priority P3 (Medium), đã duyệt 23/12/2026; ngày 23/12/2026; chưa phân công. |
| Yêu cầu | DC-AUT-02 v0.07, FR-AUT-01; liên quan TC-IT-AUT-073. |
| Môi trường/build | như DEF-AUT-002. |
| Dữ liệu | local-part 64 ASCII, nhãn domain 63,62,59,3 (tổng 255); đối chứng 63,62,58,3 (254). |
| Expected | 255 bị từ chối. Actual: Egulias RFCValidation và Laravel rule email chấp nhận 255; rule max:255 cho phép độ dài này. API trả HTTP 201 và truy vấn DB xác nhận user tồn tại (EMAIL-API-255 status=201 persisted=1). |
| Nguyên nhân | giới hạn max:255 của RegisterRequest không tương ứng giới hạn SMTP 254 octet đã thống nhất. TC 073 cũ dùng hai nhãn 63 nên bị từ chối vì DEF-AUT-002, không chứng minh kiểm tra tổng độ dài đúng. |
| Đề xuất | kiểm tra giới hạn octet độc lập với cú pháp; kiểm thử lại cả đăng ký/đăng nhập theo DC; không thay đổi expected. |
| Bằng chứng | [run 51268324786](https://github.com/mpiceus/finmate/actions/runs/51268324786), EMAIL-CONTROL; [run API 51270637308](https://github.com/mpiceus/finmate/actions/runs/51270637308) đã hoàn tất. Chưa sửa, chưa retest sau sửa. |

### Xác nhận thực thi email — run 51270637308

| Trường thông tin | Nội dung |
|---|---|
| Build 884b8b7e611f8ccef723ab5acdcff9d353000cb9 | 247 tests, 1725 assertions, 4 failures, không execution error. AUT006,061,072 và diagnostic API 255 FAIL; diagnostic API 254 không kích hoạt lỗi parser PASS. DEF-AUT-003 xác nhận HTTP 201 và persisted=1. [Log](https://github.com/mpiceus/finmate/actions/runs/51270637308/job/158374318504), [artifact](https://github.com/mpiceus/finmate/actions/runs/51270637308/artifacts/17636552490) hết hạn 22/01/2027; screenshot step thành công, chưa xem ảnh trực quan. Diagnostic chưa cấp TC ID chính thức; giữ lịch sử và chờ đồng bộ RTM. |

### Quyết định phân loại lỗi email (23/12/2026)

| Trường thông tin | Nội dung |
|---|---|
| DEF-AUT-002 và DEF-AUT-003 | Severity S3 (Minor), Priority P3 (Medium), đã thống nhất. Dữ liệu sát giới hạn SMTP 254 octet hiếm gặp; chưa có số liệu tần suất người dùng thực tế. DEF-AUT-002 cản đăng ký bằng địa chỉ hợp lệ ở biên; DEF-AUT-003 cho phép lưu địa chỉ vượt chuẩn SMTP, không chứng minh khả năng gửi nhận thư. Hai lỗi ảnh hưởng tính đúng đắn của validation và toàn vẹn dữ liệu, chưa có bằng chứng mất dữ liệu hoặc gián đoạn diện rộng. Giữ Open, chưa sửa sản phẩm; bảo toàn kết quả FAIL và bằng chứng. Retest sau sửa với các biên tổng 253/254/255/256 và nhãn 62/63/64 ở vị trí đầu và sau dấu chấm; kiểm tra HTTP và DB. |

### AUT-004 — Xác nhận ngoại lệ khi đăng ký đồng thời (23/12/2026)

| Trường thông tin | Nội dung |
|---|---|
| Build 0f117c7, run 51277795383 | hai worker trả [201,500]; log AUT-RACE-EXCEPTION ghi Illuminate\\Database\\UniqueConstraintViolationException, SQLSTATE 23505. Các assertion một user, một CASH, 57 danh mục đạt. RegisterRequest kiểm tra unique:users,email trước khi AuthController gọi provisioning; controller không bắt ngoại lệ unique tại register. Bằng chứng phù hợp tranh chấp giữa kiểm tra và ghi; chưa ghi nhận tên constraint cụ thể. TC-IT-AUT-004 vẫn PASS theo expected dữ liệu hiện hành. TC-IT-AUT-002 yêu cầu 422 email cho email đã tồn tại, nhưng chưa quy định rõ phản hồi đồng thời. Đề xuất bổ sung điều kiện riêng: một request 201, request còn lại 422 email, không 500, dữ liệu mặc định duy nhất; đã duyệt, không đổi expected hồi tố. Cấp DEF-AUT-004. [Log](https://github.com/mpiceus/finmate/actions/runs/51277795383/job/158397769295), [artifact](https://github.com/mpiceus/finmate/actions/runs/51277795383/artifacts/17638364067), hết hạn 22/01/2027. Toàn suite 247 tests, 1720 assertions, 5 failures (4 lỗi test email/họ tên đã biết, 1 TXN cần điều tra riêng). Không sửa sản phẩm. |

### DEF-AUT-004 — HTTP 500 khi đăng ký đồng thời cùng email

| Trường thông tin | Nội dung |
|---|---|
| Ghi nhận | Open; S3 Minor / P3 Medium, duyệt 23/12/2026. FR-AUT-01, BR-AUT-01, DC-AUT-03/04; TC-IT-AUT-074. Expected một 201, một 422 lỗi email; actual 201/500 (diagnostic run 51277795383, SQLSTATE 23505). Dữ liệu vẫn duy nhất; ngoại lệ tranh chấp chưa được chuyển thành lỗi nghiệp vụ. Đề xuất xử lý riêng vi phạm unique email sau rollback; không bắt chung mọi lỗi DB. Chưa sửa sản phẩm. TC mới commit 401c5bf, đã thực thi chính thức và FAIL tại run 51280425636. Bằng chứng diagnostic ở mục AUT-004 trên. |

### Xác nhận DEF-AUT-004 bằng TC chính thức

| Trường thông tin | Nội dung |
|---|---|
| Ghi nhận | 23/12/2026, build 401c5bfd3c39b247b5b09c29af7dc3e0778bcfe6. TC-IT-AUT-074 FAIL: expected [201,422], actual [201,500]; SQLSTATE 23505. TC-IT-AUT-004 PASS. [Log](https://github.com/mpiceus/finmate/actions/runs/51280425636/job/158406473669), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51280425636/artifacts/17640378385). Artifact hết hạn 22/01/2027; chưa kiểm tra trực quan ảnh. Open S3/P3, chưa sửa và chưa retest sau sửa. Toàn suite 248 tests, 1732 assertions, 5 failures, không execution error; TXN không tái hiện lần này. |

## 4. Lịch sử thực thi tiêu biểu

| Defect ID | Build | Run ID | Kết quả | Ghi chú |
|---|---|---|---|---|
| DEF-AUT-001 | 4d308af | 51252386506 | FAIL | Phát hiện |
| DEF-AUT-001 | a0c0206 | 51260242722 | FAIL | Tái hiện |
| DEF-AUT-002 | e5b1750 | 51268324786 | Đối chứng | Chi tiết tại mục 3 |
| DEF-AUT-003 | 884b8b7 | 51270637308 | FAIL | Diagnostic API 255; xác nhận DB |
| DEF-AUT-004 | 0f117c7 | 51277795383 | Tái hiện | Diagnostic; AUT-004 PASS |
| DEF-AUT-004 | 401c5bf | 51280425636 | FAIL | TC-IT-AUT-074 chính thức |

Chưa sửa sản phẩm; chưa retest sau sửa. Các bằng chứng và lịch sử chi tiết được giữ tại mục 3.

## 5. Quyết định phân loại DEF-AUT-001

| Trường | Nội dung |
|---|---|
| Ngày duyệt | 23/12/2026 |
| Severity / Priority | S2 Major / P2 High |
| Căn cứ | Vi phạm DC-AUT-01 tại chức năng đăng ký; tái hiện được qua API; chưa xác minh trực tiếp dữ liệu lưu DB, chưa có bằng chứng mất dữ liệu hoặc vượt quyền. |

## Sai lệch mới AUT-083 — local-part 65 octet

Run 51285050019, build 81072b5: TC-IT-AUT-083 expected HTTP 422 email, actual HTTP 201. DC-AUT-02 giới hạn local-part 64 octet. Đề xuất DEF-AUT-005, S3/P3 chờ duyệt. Assertion HTTP thất bại trước kiểm tra DB; chưa xác nhận persistence trực tiếp hoặc RCA thư viện. AUT-079 tái hiện DEF-AUT-002; AUT-073 tái hiện DEF-AUT-003. AUT-061/072 PASS với fixture mới, không phải retest sau sửa. [Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610). 255 tests, 1755 assertions, 5 failures; artifact hết hạn 22/01/2027, ảnh chưa xem trực quan.

## DEF-ACC-001 — Tràn kiểu dữ liệu khi tổng hợp số dư

| Trường | Nội dung |
|---|---|
| Trạng thái | Open; TC-IT-ACC-157 FAIL; S3 Minor / P3 Medium đã duyệt 23/12/2026. |
| Build | df8318a010cdd6195dccb1b1183ca9ec302f836e; testing/backend-acc. |
| Môi trường | GitHub Actions, PostgreSQL finmate_auth_test độc lập; 23/12/2026. |
| Tái hiện | Hai nguồn tiền ACTIVE cùng người dùng, mỗi nguồn initial_balance 6000000000000.00; GET /api/v1/accounts/summary. |
| Expected | Assertion kiểm tra HTTP 200 và tổng active/all 12000000000000.00; TC thiết kế dạng characterization, ghi nhận khả năng biểu diễn tổng. |
| Actual | HTTP 500; SQLSTATE 22003 numeric field overflow; active/all không trả về. |
| RCA | Truy vấn ép SUM(balance) về numeric(15,2), chỉ biểu diễn tối đa 9999999999999.99. Hai số dư riêng hợp lệ nhưng tổng vượt giới hạn. |
| Ảnh hưởng | Không truy xuất được tổng số dư trong tình huống biên; chưa có bằng chứng mất dữ liệu hoặc ảnh hưởng production. |
| Đề xuất | Mở rộng kiểu biểu diễn tổng và kiểm tra tính nhất quán CSDL/backend/API; chưa sửa sản phẩm, chưa retest sau sửa. |
| Evidence | [Run 51271139690](https://github.com/mpiceus/finmate/actions/runs/51271139690), [log](https://github.com/mpiceus/finmate/actions/runs/51271139690/job/158375988384), [artifact](https://github.com/mpiceus/finmate/actions/runs/51271139690/artifacts/17637050492), hết hạn 22/01/2027; ảnh chưa kiểm tra trực quan. |

Phân loại S3/P3 dựa trên lỗi tổng hợp ở điều kiện biên hiếm, không suy diễn tần suất production. Suite 400 tests, 2600 assertions, 4 failures (1 ACC, 3 AUT); chưa đối chiếu JUnit từng TC.


## DEF-REC-001 — Dự báo sai số dư khi xác nhận/hủy kỳ đồng thời

| Trường | Nội dung |
|---|---|
| Trạng thái | Open; S2 Major đề xuất, P1 theo thiết kế TC; chưa sửa sản phẩm. |
| Yêu cầu | FR-REC-12, FR-REC-13, BR-REC-15; TC-IT-REC-761–764. |
| Môi trường | GitHub Actions PostgreSQL độc lập, hai kết nối riêng, barrier sau truy vấn đọc; 23/12/2026. |
| Tái hiện | Nguồn 1.000.000 đồng, kỳ 100.000 đồng; dừng forecast sau đọc balance hoặc ACTUAL, commit confirm/cancel từ kết nối khác rồi tiếp tục forecast. |
| Expected/Actual | 761: 900000/1000000; 762: 1100000/1000000; 763: 900000/1000000; 764: 900000/800000. |
| RCA | RecurringForecastService::forecast đọc balance, ACTUAL và projected bằng các truy vấn riêng không có snapshot nhất quán; mutation xen giữa làm bỏ sót hoặc tính trùng kỳ. |
| Ảnh hưởng | Dự báo sai 100.000 đồng trong fixture; có thể làm sai quyết định chi tiêu. Chưa chứng minh sai số dư lưu trữ hoặc ảnh hưởng production. |
| Đề xuất | Đọc trong snapshot nhất quán PostgreSQL (ví dụ REPEATABLE READ), kiểm chứng cả bốn interleaving; chưa sửa code. |
| Minh chứng | [Lần đầu](https://github.com/mpiceus/finmate/actions/runs/51316253506), [Retest](https://github.com/mpiceus/finmate/actions/runs/51317964085/job/158533544814). HTML/JUnit/PNG đã upload; ảnh chưa xem trực quan. |


## DEF-BUD-001 — API chấp nhận trường tổng chi không được phép truyền

| Trường | Nội dung |
|---|---|
| Trạng thái | Open; S3 Minor / P2 High đề xuất, chưa duyệt phân loại. |
| Yêu cầu | DC-BUD-06, FR-BUD-06, BR-BUD-09; COND-BUD-067; TC-IT-BUD-053/054. |
| Tái hiện | Người dùng hợp lệ gửi POST /api/v1/budgets với payload hợp lệ kèm spent_amount=null; PATCH /api/v1/budgets/{id} với spent_amount=null. |
| Expected | Cả hai HTTP 422; không thay đổi DB hoặc tổng chi. |
| Actual | POST 201, PATCH 200; tái hiện tại run #95 và #100. Assertion HTTP thất bại trước assertion DB. |
| RCA | StoreBudgetRequest và UpdateBudgetRequest dùng prohibited, cho phép null. BudgetService chỉ ghi các trường được phép; tổng chi được tính từ giao dịch. |
| Ảnh hưởng | Vi phạm validation/hợp đồng API; chưa chứng minh sửa trực tiếp tổng chi hoặc mất dữ liệu. |
| Đề xuất | Dùng missing nếu trường phải hoàn toàn vắng mặt; retest POST/PATCH với null và giá trị khác null, đối chiếu DB. Chưa sửa sản phẩm. |
| Minh chứng | [Run #95](https://github.com/mpiceus/finmate/actions/runs/51321579965), [Run #100](https://github.com/mpiceus/finmate/actions/runs/51323344054/job/158551878826), build d467d810bff75d69fe2562dee7405d71063531ad, PostgreSQL test độc lập. |


## BUD — Phát hiện nghi vấn trong thực thi và thiết kế kiểm thử bổ sung (24/12/2026)

Trong quá trình thực thi bộ TC BUD ban đầu, run [#101](https://github.com/mpiceus/finmate/actions/runs/51506840943) ghi nhận các hành vi chưa có oracle tại TC-IT-BUD-088/089/090. Đối chiếu BR-BUD-16/18 và mã nguồn snapshot cho thấy rủi ro bảo toàn lịch sử. Nhóm quyết định bổ sung TC xác minh theo hướng risk-based, không sửa expected hồi tố và không kết luận defect chỉ từ characterization.

| TC phát hiện | Nghi vấn | TC bổ sung dự kiến | Tiêu chí |
|---|---|---|---|
| TC-IT-BUD-088 | Thiếu snapshot, tái dựng lịch sử từ mục tiêu hiện tại | TC-IT-BUD-109 | Đối chứng phân bổ trước/sau thay đổi mục tiêu theo BR-BUD-18 |
| TC-IT-BUD-089 | Rút ngắn kỳ đã chốt nhưng giữ phân bổ cũ | TC-IT-BUD-110 | Characterization: đối chiếu kỳ và phân bổ |
| TC-IT-BUD-090 | Mở lại kỳ đã chốt, tính lại snapshot | TC-IT-BUD-111 | Characterization: kiểm tra snapshot sau khi kỳ kết thúc lần nữa |

Ba TC bổ sung đã được đồng ý về phạm vi; chưa hoàn thiện fixture/script và chưa thực thi. Kết quả xác minh sẽ được cập nhật cùng bằng chứng và quyết định phân loại. Không thay đổi logic sản phẩm.

### Kết quả thực thi bổ sung BUD-109–111

Bằng chứng: [workflow](https://github.com/mpiceus/finmate/actions/runs/51508409374), commit script 86ed0d1f6f278b1428b93ef854825371aa1ca30f. Toàn suite: 357 tests, 2362 assertions, 5 failures (3 AUT và 2 BUD-053/054), không có failure mới.

| TC | Kết quả thực tế | Phân loại |
|---|---|---|
| TC-IT-BUD-109 | Phân bổ ban đầu 1500000.00; chủ động xóa snapshot; đọc lại 96774.20; sau PATCH mục tiêu vẫn 96774.20, snapshot được chốt | PASS assertion bảo toàn trước/sau PATCH; rủi ro phục hồi khi mất snapshot, không xác nhận defect luồng thông thường |
| TC-IT-BUD-110 | PATCH 200, kỳ 01–30/11 rút còn 01–15/11, phân bổ giữ 3000000.00 thay vì tham chiếu kế hoạch gốc 1500000.00 | Characterization; cần quyết định nghiệp vụ |
| TC-IT-BUD-111 | PATCH 200, kéo dài đến 20/12; snapshot 3000000.00 thành 4000000.00, finalized_at null; chốt lại 21/12 giữ 4000000.00, giá trị cũ bị ghi đè | Characterization; cần quyết định nghiệp vụ |

Không mở thêm defect từ ba ca này khi chưa thống nhất quy tắc sửa kỳ đã chốt và phục hồi snapshot. Không thay đổi expected cũ. Kết quả trên thay thế trạng thái chưa thực thi của mục thiết kế bổ sung trước đó.


### BUD — Xác minh sau làm rõ nghiệp vụ

Run [51510772373](https://github.com/mpiceus/finmate/actions/runs/51510772373), commit test 9f8c968: 358 tests, 2394 assertions, 5 failures (3 AUT, 2 BUD-053/054). TC-111 và 112 PASS theo log tổng hợp. Q-BUD-03 CLOSED; Q-BUD-01 và Q-BUD-02 OPEN, xem bảng nghi vấn trong Test Cases. DEF-BUD-001 vẫn Open. Không sửa sản phẩm. Tổng BUD 127 TC: 119 PASS, 2 FAIL, 6 OBSERVED, 0 NOT RUN; chưa đối chiếu JUnit từng ca.


## RPT — Defect xác nhận 24/12/2026

Người dùng duyệt 4 defect, mức Medium; ánh xạ S3/P3 theo quy ước register. Run #9 và #11 tái hiện cùng 5 failure. Build 022882b9da428755dc579b27bae30f2afa0d1f5a, nhánh testing/backend-rpt, PHP 8.3/PostgreSQL test độc lập. [Run #11](https://github.com/mpiceus/finmate/actions/runs/51519212615). Không sửa sản phẩm.

| Defect | Yêu cầu | Tái hiện | Expected | Actual | RCA | Đề xuất |
|---|---|---|---|---|---|---|
| DEF-RPT-001 | DC-RPT-02, DC-RPT-05 | Cash-flow, date_from=2010-01-01 hoặc 2026-11-11, bỏ date_to; clock 10/11/2026 | 422 | 200 | ShowReportRequest chỉ kiểm tra độ dài khi có cả hai ngày; date_to sometimes; ActualTransactionReportService::period gán mặc định sau validation. | Kiểm tra kỳ đã chuẩn hóa trước truy vấn; IT-036 đối chứng PASS. |
| DEF-RPT-002 | BR-RPT-04, BR-RPT-07 | Hai nguồn, mỗi nguồn thu 6000000000000.00 | 200; tổng 12000000000000.00 | 500; SQLSTATE 22003 | ActualTransactionReportService::totals ép SUM về numeric(15,2). | Dùng miền tổng đủ lớn, giữ decimal; retest tổng thu/chi. |
| DEF-RPT-003 | BR-RPT-03 | Thu 100000 đúng 10/11/2026 12:00 ICT, kỳ 01–11/11 | Thu 100000, future count 0 | Future count 1 | ActualTransactionReportService dùng <= now cho thực tế và >= now cho tương lai. | Tách biên tương lai > now, vẫn giữ biên đầu kỳ. |
| DEF-RPT-004 | BR-RPT-23, BR-BUD-08 | Ngân sách 5000000, ngưỡng 80%, chi 4250000, không mục tiêu | 1 cảnh báo | 0 cảnh báo | BudgetSummaryService trả warning_status WARNING; ReportService::overview chỉ đếm planning_warnings. | Tổng hợp cảnh báo ngưỡng và kế hoạch, tránh đếm trùng theo quy tắc thống nhất. |


## Quy tắc chống trùng defect khi thực thi kiểm thử

- Trước khi tạo DEF mới, bắt buộc đọc phiên bản mới nhất của `13-defect-report.md`, đối chiếu toàn bộ module, kể cả defect Closed, theo hành vi sai, yêu cầu vi phạm, điều kiện tái hiện và nguyên nhân gốc (RCA). Không chỉ so tên lỗi hoặc mã module.
- Nếu cùng defect đã tồn tại, giữ nguyên mã DEF; bổ sung mã TC duy nhất vào register và chi tiết lỗi, cập nhật bằng chứng run/build, expected/actual, phạm vi ảnh hưởng và ánh xạ TC/RTM. Không tạo DEF mới, không tăng tổng số defect. Nếu lỗi đã Closed nhưng tái hiện, ghi nhận regression và đề xuất Reopen kèm bằng chứng.
- Nếu biểu hiện giống nhau nhưng RCA khác hoặc vi phạm độc lập, chỉ tạo DEF mới khi có căn cứ phân biệt. Nếu chưa đủ bằng chứng xác định trùng, ghi nghi vấn trong `14-qa-log.md`, liên kết DEF ứng viên và TC; không tự gộp hoặc tạo lỗi xác nhận.
- FAIL do script, fixture, môi trường hoặc expected sai không được ghi thành defect sản phẩm. Không sửa expected để che lỗi. Một defect có thể liên kết nhiều TC/module; một TC có thể liên kết nhiều defect độc lập nếu có bằng chứng.
- Ví dụ: TC-IT-RPT-001 và 002 cùng DEF-RPT-001 vì validation bỏ qua kỳ sau áp dụng mặc định. Lỗi tràn tổng thu RPT và tràn tổng số dư ACC phải đối chiếu vị trí RCA trước khi quyết định gộp, không gộp chỉ vì cùng SQLSTATE.


### DEF-SAV-001 — Tính ngày tiết kiệm trước ngày bắt đầu mục tiêu

| Trường | Nội dung |
|---|---|
| Trạng thái | Open; FAIL xác nhận; S3/P2 đề xuất, chưa duyệt |
| Ánh xạ | TC-IT-SAV-001; FR-SAV-10; BR-SAV-18; NFR-REL-06; COND-SAV-097, COND-SAV-194 |
| Tái hiện | Ngày nghiệp vụ 01/12/2026; tạo goal start 11/12, deadline 20/12, target 2000000; GET summary |
| Expected | 10 ngày; daily 200000 |
| Actual | 20 ngày (assertion FAIL); daily 100000 suy ra từ code, chưa xác nhận độc lập |
| RCA | GoalPlanningService::goalProjection dùng today thay vì max(today,start_date); khác mốc phân bổ budget |
| Ảnh hưởng | Đề xuất mức tiết kiệm mỗi ngày thấp hơn cần thiết; không có bằng chứng mất tiền |
| Đề xuất | Đồng nhất mốc bắt đầu với BR-SAV-18; retest ngày tương lai và ngày hiện tại; chưa sửa sản phẩm |
| Build / evidence | testing/backend-sav, 0d884f0281e1ded26a8a22916ab447611adadc63; [CI](https://github.com/mpiceus/finmate/actions/runs/51521411194) |

SAV-043 không phải defect: fixture 10:00 UTC nằm sau thời điểm giả lập 12:00 ICT; sửa thành 03:00 UTC, giữ expected AT_RISK; retest PASS cùng run trên.

### DEF-ACC-002 — Treo trạng thái tải khi đổi bộ lọc
| Trường | Nội dung |
|---|---|
| Trạng thái | Open; S2/P2 duyệt 24/12/2026 |
| TC / yêu cầu | TC-UT-ACC-013/014; FR-ACC-03/05 |
| Tái hiện | Tải trang tiếp hoặc summary đang pending, đổi filter rồi hoàn tất response cũ |
| Expected | Giải phóng loading, tiếp tục tải được dữ liệu |
| Actual | isLoadingMore hoặc isSummaryLoading vẫn true |
| RCA | AccountsController dùng chung generation; bỏ response cũ nhưng không reset cờ loading khi đổi filter |
| Ảnh hưởng | Không tải thêm được hoặc summary không hoàn tất đến khi refresh phù hợp; không chứng minh mất dữ liệu |
| Đề xuất | Quản lý vòng đời request và reset cờ tương ứng; retest cả hai TC |
| Evidence | testing/frontend-acc 09532da; [CI](https://github.com/mpiceus/finmate/actions/runs/51589574058); fake repository |

### DEF-ACC-003 — Bắt buộc nhập số dư ban đầu
| Trường | Nội dung |
|---|---|
| Trạng thái | Open; S3/P3 duyệt 24/12/2026 |
| TC / yêu cầu | TC-IT-ACC-158; FR-ACC-02, DC-ACC-06 |
| Tái hiện | Tạo REGULAR với tên, ngân hàng, số tài khoản hợp lệ; xóa số dư mặc định 0; lưu |
| Expected | Cho tạo khi không nhập số dư; bỏ trường hoặc gửi 0 hợp lệ |
| Actual | Không gọi repository |
| RCA | _money trong account_form_screen.dart yêu cầu ít nhất một chữ số |
| Ảnh hưởng | Phải nhập 0 thủ công; không chứng minh lỗi backend |
| Đề xuất | Cho phép bỏ trống khi tạo và chuẩn hóa payload; không nới validation giá trị sai |
| Evidence | testing/frontend-acc 09532da; [CI](https://github.com/mpiceus/finmate/actions/runs/51589574058); widget test |

## AUT frontend — xác nhận sai lệch 25/12/2026

[CI #15](https://github.com/mpiceus/finmate/actions/runs/51700903680); tái hiện từ CI #14, build f684473. Không trùng defect backend hiện có. Severity/Priority chờ duyệt; chưa sửa sản phẩm.

| Defect | Expected | Actual | Nguyên nhân | Phạm vi |
|---|---|---|---|---|
| DEF-AUT-006 | Từ chối token rỗng | Repository trả chuỗi rỗng | Chỉ kiểm tra kiểu String | UT; ảnh hưởng controller suy ra từ code, chưa test UI |
| DEF-AUT-007 | B nhận hồ sơ B | B nhận user_id=1 của A | 401 clear session nhưng không invalidate currentUserProvider | IT frontend, HTTP Stub; chưa chứng minh APK thật |
| DEF-AUT-008 | Token B còn nguyên | Token B thành null | Interceptor không đối chiếu token request cũ với phiên hiện tại | IT frontend, HTTP Stub |

094 lỗi harness ở #14, #15 đạt assertion profile B và bearer B; không cấp defect. 020 OBSERVED, xem Q-AUT-FE-03.

CI #17: [CI #17](https://github.com/mpiceus/finmate/actions/runs/51701482979); DEF-AUT-006/007/008 tái hiện, không defect mới; Open, chưa sửa sản phẩm. 49 runner PASS, 3 FAIL.

## CAT frontend — CI #8
[Run](https://github.com/mpiceus/finmate/actions/runs/51701255390), [artifact](https://github.com/mpiceus/finmate/actions/runs/51701255390/artifacts/17815071772). Không trùng defect register hiện có. DEF-CAT-001: mở edit icon food, expected có control đổi icon theo FR-CAT-04; actual không tìm thấy transport, đối chiếu source icon tĩnh không có control sửa; chưa gửi PATCH. DEF-CAT-002: detail parentId=2, fake tree lỗi mạng; expected không khẳng định No parent, actual No parent; lookup không phân biệt lỗi tải và không có cha. Widget test, fake boundary; chưa xác nhận APK/DB. S3/P2 đề xuất; Open. IT198 PASS sau sửa assertion, không defect. UT039/IT189 xem QA. Tổng register tính 19 mã chính thức, không tính DEF-AUT-005 đề xuất chưa duyệt.


## DEF-REC-002 — Hiển thị sai trạng thái kỳ sau khi khôi phục kết quả xác nhận

| Nội dung | Chi tiết |
|---|---|
| Yêu cầu | FR-REC-03, BR-REC-07, COND-REC-051; TC-IT-REC-784 |
| Tiền điều kiện | Kỳ 9 PENDING; stub confirm trả NetworkApiException; lần GET tiếp theo trả SUPPRESSED. |
| Tái hiện | Người dùng mở màn hình xác nhận một kỳ chi định kỳ, bấm xác nhận nhưng mất kết nối. Sau đó bấm Refresh Status; máy chủ trả về kỳ đã bị vô hiệu hóa (SUPPRESSED). |
| Expected | Không thông báo SUPPRESSED là PENDING. |
| Actual | Ứng dụng lại báo kỳ vẫn đang chờ xác nhận (Still pending. Review the details before retrying.), khiến người dùng hiểu sai tình trạng. Log REC784 posts=1 pendingMessage=1. |
| Nguyên nhân | reconcile() trong recurring_screens.dart chỉ phân nhánh CONFIRMED và tất cả trạng thái khác; nhánh còn lại reset mutation và báo pending. |
| Rủi ro | Hiểu sai trạng thái, thử xác nhận lại; chưa xác minh backend tạo giao dịch sai. |
| Bằng chứng | [Run 51710953067](https://github.com/mpiceus/finmate/actions/runs/51710953067), [run 51711242770](https://github.com/mpiceus/finmate/actions/runs/51711242770); widget test dùng stub, chưa có ảnh minh chứng. |
| Trạng thái | Open; không sửa sản phẩm; severity/priority đề xuất. |


## TXN frontend — Chi tiết lỗi 25/12/2026

| Mã | Căn cứ / tái hiện | Expected | Actual | Nguyên nhân | Rủi ro / giới hạn |
|---|---|---|---|---|---|
| DEF-TXN-001 | FR-TXN-05/10; COND-TXN-060/064; sửa giao dịch có Lunch/HN rồi xóa từng trường | PATCH note:null hoặc location:null | changedPayload trả {} | TransactionDraft.createPayload bỏ chuỗi rỗng, changedPayload chỉ duyệt key hiện có; BE update chỉ cập nhật key được gửi | Không xóa được thông tin cũ; UT và đối chiếu source BE, chưa xác minh DB thực tế |
| DEF-TXN-002 | FR-TXN-04/10; NFR-REL-02; COND-TXN-070; đổi nguồn A sang B, prime accountDetail cả hai | A=1000, B=400 sau PATCH | A vẫn 900; assertion dừng trước B | _invalidate chỉ invalidate accountId/destinationAccountId của kết quả mới, bỏ nguồn cũ | Số dư hiển thị cũ; fake repository, không kết luận số dư DB sai |

Bằng chứng cả hai: [CI #16](https://github.com/mpiceus/finmate/actions/runs/51715609864), commit 6baa7d1, testing/frontend-txn. Open, severity/priority đề xuất; không sửa sản phẩm. UT005/IT263 xem Q-TXN-FE-01, không cấp defect trùng. Ảnh minh chứng chưa tạo.


## Phiên bản phát hiện và retest

Mỗi defect giữ mã gốc, ghi baseline phát hiện và SHA theo evidence, baseline retest, kết quả retest và Run ID. Các lỗi lịch sử chưa audit SHA không mặc định xác nhận BL-01. V2 chưa retest. Không tạo defect mới chỉ vì lỗi tái hiện trên V2.


### DEF-SAV-002 — Mất khóa gửi yêu cầu đóng góp khi sửa số tiền

| Thuộc tính | Nội dung |
|---|---|
| Ánh xạ | TC-IT-SAV-147; FR-SAV-02; COND-SAV-045 (phần FE); Q-SAV-FE-04 |
| Tiền điều kiện | Mục tiêu đang hoạt động; nguồn Cash ID4; repository giả lập giữ yêu cầu đầu chưa hoàn tất. |
| Tái hiện | Nhập 100.00, bấm Reserve for Goal, thấy Reserving…; sửa thành 200.00 khi yêu cầu đầu còn pending; bấm Reserve for Goal lần nữa. |
| Expected | Nút vẫn khóa; chỉ một yêu cầu được gửi. |
| Actual | Nút mở khóa; hai lần gọi repository. Log: Q-SAV-FE-04 UI unlocked=true requests=2. |
| RCA | GoalContributionScreen._sync gọi setContributionDraft; GoalMutationController tạo GoalMutationState mới không giữ isSubmitting. |
| Rủi ro | Nếu backend chấp nhận cả hai, tiền dành riêng tăng ngoài ý muốn; chưa chứng minh DB ghi hai khoản. |
| Phạm vi | Widget/controller V1, fake repository; không phải APK hoặc API thật. TC146 PASS khi không sửa draft. |
| Evidence | [CI 51874915729](https://github.com/mpiceus/finmate/actions/runs/51874915729), job 160380507745, testing/frontend-sav-v1, commit 4d7de4e8110b899669f352a7cc599aad15548c62; runner 33/33 vì script thu thập quan sát. TC147 FAIL theo expected nghiệp vụ. |
| Baseline | V1 feature fbc98e78f0f35935d60596e8051456f697c251f5; V2 NOT RUN. |
| Đề xuất | Giữ khóa khi sửa draft hoặc khóa các trường trong lúc gửi; retest widget và controller. Chưa sửa sản phẩm. |
| Chống trùng | DEF-SAV-001 khác nguyên nhân; Q-TXN-FE-01 và Q-CAT-FE-01 là nghi vấn liên quan, chưa xác nhận cùng defect. |

## BUD frontend V1 — 26/12/2026
Evidence chung [run 51880069388](https://github.com/mpiceus/finmate/actions/runs/51880069388), commit test 81032092; fake repository/HTTP, không APK/DB thật. DEF-BUD-002: parse 2026-02-30 không throw (DateTime.parse); 003: setDraft reset isSubmitting, 2 calls thay vì 1; 004: summary ID khác request không throw, repository chỉ kiểm kiểu int; 005: BudgetMetric Column dòng 272 overflow; 006: TXN invalidate chỉ knownBudgets, summary cache 1250 thay vì 1350; 007: HomeController._currentBudget chỉ trang 1, expected id101 actual null. 002/004 lỗi phòng vệ theo quy tắc FE/BE đã thống nhất, không khẳng định BE trả sai. 003 khác DEF-SAV-002 về controller; 006 khác DEF-TXN-002 về cache đích. 007 cần lưu ý BE sort start_date desc mặc định, fixture trang 2 chưa chứng minh tình huống thực tế. Severity đề xuất; V2 NOT RUN. Tổng hợp toàn hệ thống ở đầu file chưa audit lại.


### Quy tắc nhật ký thực thi và minh chứng chung
Áp dụng [10d-execution-log-rules.md](10d-execution-log-rules.md) cho mọi lần chạy mới và đối soát lịch sử: Run ID, phiên bản/SHA thực tế, môi trường, fixture, actual, runner result, verdict, nguyên nhân, evidence, defect/QA và liên kết retest. Không ghi đè lịch sử, không đếm trùng tự động/hồi quy, không suy PASS từ lỗi script hoặc thiếu đối chứng. Căn cứ Mau_BaoCao_Testing.pdf mục 1.4, 2.7, 3.1–3.4.


### CAT ST V1 — 26/12/2026

DEF-CAT-001: tái hiện ST CAT-004 R01, bổ sung TC, không tạo trùng. DEF-CAT-003/004: XML `CAT-V1-20261226-100538-577.xml`, R02 local. 003: đăng nhập A, mở tạo/sửa danh mục có danh sách cha, expected ô chọn vừa vùng hiển thị, actual DropdownButtonFormField tại category_widgets.dart:192 tràn phải 50px (R01 35px). 004: mở lưới danh mục có fixture, expected thẻ vừa vùng hiển thị, actual Column tại dòng 91 tràn dưới 2.9px, vùng 110.5x153.4. Hai vị trí độc lập; lỗi inspector phụ không tạo mã riêng. Severity/priority đề xuất, Open; chưa sửa sản phẩm, chưa kiểm chứng release APK/thiết bị khác. Retest các TC liên quan sau sửa, giữ evidence R01/R02.

### DEF-TXN-002 — xác nhận ST V1 trên điện thoại thật (27/12/2026)
TC-ST-TXN-011, COND-TXN-070; XML TXN-V1-20261227-090658-419.xml, 84.683s, TestFailure dòng 306. Đổi khoản chi 500.000 từ BANK sang CASH; cache BANK expected 10.000.000, actual 9.500.000. Assertion dừng tại BANK, không kết luận CASH hoặc DB sai từ XML. Cùng nguyên nhân đã ghi nhận ở IT FE: invalidate nguồn mới bỏ nguồn cũ. Rủi ro người dùng đánh giá sai tiền khả dụng. Giữ Open, S2/P1 đề xuất, V2 NOT RUN; không tạo defect mới. XML gốc do người kiểm thử cung cấp, chưa commit raw.

Bổ sung đối soát script TC-ST-TXN-011: trước assertion cache BANK dòng 306, API getTransaction xác nhận accountId CASH, getAccount BANK=10.000.000 và CASH=1.500.000 đều đã qua (suy từ thứ tự assertion và vị trí TestFailure). Cache CASH chưa được kiểm tra do dừng ở BANK. Bằng chứng hỗ trợ lỗi cache FE, không chứng minh DB trực tiếp hoặc ảnh UI hiển thị sai. Giữ defect Open.

### Đối chứng HTTP DEF-TXN-001 và DEF-TXN-002 – 27/12/2026
Newman local BL-01, run TXN-V1-20261227-094908-729-5ea10ff5, source checkout 95968d8, test 4d5ac2c, server checkout chưa xác minh. DEF-TXN-001: PATCH note/location null trả 200, GET xác nhận cả hai null. DEF-TXN-002: PATCH đổi nguồn chi trả 200, GET nguồn cũ 1000000 và nguồn mới 300000 đúng expected. Kết quả củng cố phân loại FE, không chứng minh mọi tình huống backend đúng; giữ Open cả hai, không tạo DEF mới. Minh chứng XML local, xem 10e-postman-testing.md.


### DEF-ACC-004 — Danh sách chọn nguồn tiền không đồng bộ sau tạo hoặc đổi trạng thái

| Thuộc tính | Nội dung |
|---|---|
| Phiên bản / môi trường | V1, 27/12/2026, Android thật SM-G935F API 26, Laravel local; SHA sản phẩm thực tế chưa đối chiếu metadata. Script 905d2e4. |
| Tái hiện | Đăng nhập, tạo hai nguồn tiền qua UI (131 đối chứng ACTIVE, 132 mục tiêu), vô hiệu hóa 132, mở form chuyển khoản trong cùng phiên. |
| Expected | Nguồn tiền đối chứng ACTIVE 131 xuất hiện trong danh sách nguồn chuyển. |
| Actual | Danh sách [130,129,96,94,93,92,91,90,89,88,13,12,11,4] thiếu 131; assertion tiền điều kiện thất bại. |
| Nguyên nhân | AccountMutationController làm mới chi tiết, danh sách ACC và Home nhưng không invalidate accountLookupProvider; transactionLookupsProvider đọc cache này. Phù hợp evidence; chưa thử bản sửa. |
| Evidence | XML ACC-006 timestamp 03:37:11 UTC (tên file chưa xác minh), TC-ST-ACC-006, 230.47s, ERROR, _primePicker dòng 487. XML gốc lưu local. |
| Trạng thái | Open; S2 Major/P2 High. Chưa sửa sản phẩm. Chưa xác nhận riêng lỗi kích hoạt lại hoặc ảnh hưởng REC/SAV. |
| Retest | Xác minh nguồn mới xuất hiện trong picker cùng phiên; tách kiểm thử kích hoạt lại bằng fixture đã có trước phiên, không xóa cache giữa các bước nghiệp vụ. |


#### DEF-ACC-003 — Tái hiện ST V1 ngày 27/12/2026

TC-ST-ACC-010: FAIL nghiệp vụ (XML ERROR do assertion Flutter), 48.541 giây. Expected: bỏ trống số dư ban đầu được phép, tạo nguồn tiền số dư 0 theo DC-ACC-06. Actual: UI hiển thị “Enter a non-negative amount with up to 2 decimals.” và chặn lưu; assertion dòng 63 thất bại. Evidence local: ACC-V1-20261227-103909-007.xml; Android thật SM-G935F API 26; script 905d2e4; SHA sản phẩm thực tế chưa đối chiếu metadata. Giữ Open, S3 Minor/P3 Medium; không tạo defect trùng, không sửa sản phẩm. Retest sau sửa trên V2.

### Bổ sung minh chứng Postman BUD V1 – 27/12/2026
DEF-BUD-001: run BUD-V1-20261227-105924-346-67f2bf6d, TC-IT-BUD-053 POST spent_amount=null actual 201, TC-IT-BUD-054 PATCH spent_amount=null actual 200, expected 422. Tái hiện qua HTTP local Newman, không tạo defect trùng. Giữ Open, severity/priority hiện có; chưa chứng minh tổng chi sai. DEF-BUD-002: diagnostic ngày sai 422; DEF-BUD-003: overlap tuần tự 409, không kiểm concurrency; DEF-BUD-004/006: summary đúng ID và cập nhật sau TXN trong fixture này. Không đóng defect FE. Minh chứng XML local, xem 10e-postman-testing.md.


### Minh chứng ST-BUD V1 (27/12/2026)
- DEF-BUD-005: TC-ST-BUD-001, BUD-V1-20261227-095348-681.xml, viewport logic 360x640, BudgetMetric Column budget_widgets.dart:272, overflow 1.9 px (3 lần), 21 px (1 lần). Nguy cơ che chỉ số. Giữ Open; không tạo defect mới.
- DEF-BUD-006: TC-ST-BUD-004, cùng XML, API spent=3000000, cache=0. Script giữ summary provider bằng listener và lọc danh sách INACTIVE qua controller; đây là minh chứng hybrid về invalidation, không chứng minh người dùng có thể tái hiện đúng chuỗi UI thuần. Không chứng minh DB sai. Giữ Open.
- 002 lỗi script đã PASS; 015 lỗi fixture đã sửa, API PASS, UI chưa xác minh do locator không cuộn. Không ghi bug mới; V2 chưa chạy.

### Bổ sung minh chứng DEF-SAV-001 – Postman V1
Run SAV-V1-20261227-130149-374-c2e8630d, TC-IT-SAV-001, GET summary HTTP 200, expected 10 ngày, actual 20 ngày (XML assertion failure). Daily saving chưa xác nhận độc lập do assertion dừng. Source b25e293bff04d6b14d70e6dcfa0074bb1b7a2fda, test 96ca2626cd6bf1dcbbe7440d195bde52e923f900; XML local, server checkout chưa xác minh độc lập. Giữ Open, severity/priority hiện có; không tạo defect trùng.


#### DEF-ACC-004 — Xác nhận ST V1 sau đổi trạng thái (27/12/2026)

| TC | Expected | Actual | Evidence |
|---|---|---|---|
| TC-ST-ACC-005 | Nguồn INACTIVE không được chọn | Nguồn 145 vẫn có trong picker nguồn chuyển; đối chứng 144 có mặt. API từ chối giao dịch, lịch sử giữ nguyên. | ACC-V1-20261227-111220-473.xml; 268.396s; script b25e293; FAIL nghiệp vụ, XML ERROR |
| TC-ST-ACC-006 | Nguồn ACTIVE chọn được trở lại | API ACTIVE và số dư đúng; picker thiếu nguồn 162, đối chứng 156 có mặt. Chưa chuyển khoản. | ACC-V1-20261227-131859-450.xml; 429.112s; script 17563b8; FAIL nghiệp vụ, XML ERROR |

Cùng defect hiện có; không tạo trùng. Phù hợp nguyên nhân cache accountLookupProvider không được invalidate sau mutation. S2 Major/P2 High/Open. Phạm vi xác nhận TXN nguồn chuyển; REC/SAV và picker nguồn nhận chưa xác minh. Retest V2 sau sửa. Android SM-G935F API 26; SHA sản phẩm thực tế chưa xác minh metadata.

### Minh chứng Postman RPT V1 – defect hiện có

### RPT – kết quả HTTP V1 ngày 27/12/2026
Run RPT-V1-20261227-132511-353-e74295c7; 59 requests, 114 assertions, 110 đạt, 4 fail, 0 errors; XML 54.067s. Newman 6.2.3; source 17563b8174a212f7f9f4a7c84eca5368f33c6af0; test e895bf67a5f0046e5d398402b74f0bd292517aa7; clean; server_checkout_verified=false; spec_revision metadata cũ bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad; exit 1. Setup/teardown đều đạt. 001 FAIL 200 vs 422 DEF-RPT-001; 003 FAIL 500 vs 200 (hai assertion cùng nguyên nhân) DEF-RPT-002, hai giao dịch 6e12 tạo thành công, nguyên nhân phù hợp cast numeric(15,2), chưa có server log; 005 FAIL warning 0 vs 1 DEF-RPT-004, setup WARNING đạt. 009/015/022/039/045/047/050 PARTIAL bảo thủ do chưa đối soát toàn bộ oracle gốc; mọi assertion đã chạy đạt. Không tạo defect mới. Tổng 8/8 nhóm, 80 TC, 73 đạt kiểm tra HTTP gồm PARTIAL, 7 FAIL, 284 requests, 502/511 assertions đạt, 6 defect cũ tái hiện, 0 mới. AI/Google external ngoài phạm vi HTTP đã chọn; không tuyên bố bao phủ toàn bộ RTM. XML/metadata local do người kiểm thử cung cấp.
Giữ nguyên Open và severity/priority hiện có của DEF-RPT-001/002/004. DEF-RPT-003 không chạy Postman do cần clock cố định.


## Security Testing — 27/12/2026

- DEF-AUT-008: TC-SEC-045 tái hiện trên BL-01, [run 52100718316](https://github.com/mpiceus/finmate/actions/runs/52100718316), late 401 của C xóa phiên A mới; expected authenticated=true, actual=false. Giữ Open và severity/priority hiện có, không tạo defect trùng. Không chứng minh rò rỉ dữ liệu.
- DEF-SEC-001 (đề xuất, Open, S2/P1 đề xuất): TC-SEC-036 và TC-SEC-037, BL-01, [run 52098427847](https://github.com/mpiceus/finmate/actions/runs/52098427847). Expected request thứ 11 HTTP 429; actual lần lượt 401 và 422. Bộ đếm auth không nhất quán trên Render; local TC-SEC-040 PASS. Rủi ro giảm hiệu quả giới hạn thử xác thực. Nguyên nhân gốc chưa xác minh, không khẳng định bypass trên mọi môi trường. Minh chứng artifact 17972136300. Ghi nhận đề xuất riêng, chưa cộng vào thống kê defect đã duyệt.
- ZAP SEC-053: 11 alerts, gồm cảnh báo phiên bản PHP cần xác minh, thiếu header và thông tin cache; chưa đủ căn cứ tạo defect xác nhận. Giữ PARTIAL, không tuyên bố hệ thống không có lỗ hổng.
- AI V2: 117 runner tests PASS trong harness, không tạo defect bảo mật mới từ kết quả này. Giới hạn và evidence xem [security-results.csv](security-results.csv).


### DEF-SAV-003 — Lỗi layout màn hình hoàn thành mục tiêu

- BL-01, CI Android API 35 pixel_6, 27/12/2026; checkout test 59305ede9dc23926ea610a888707cc6062fd4163; gate sản phẩm V1 đạt. [Run 52108064779](https://github.com/mpiceus/finmate/actions/runs/52108064779/job/161124395239), artifact 17976083217.
- TC-ST-SAV-016: tạo mục tiêu 3 triệu, góp 1 triệu, truy cập trực tiếp route hoàn thành bằng router trong script (không phải thao tác người dùng thông thường). Expected màn hình không lỗi và từ chối hoàn thành sớm; actual RenderFlex children have non-zero flex but incoming width constraints are unbounded, account_identity.dart:50. GoalCompletionScreen dùng AccountIdentityTile có Expanded trong DropdownButtonFormField không isExpanded. Không xác nhận oracle từ chối nghiệp vụ do lỗi layout xảy ra trước.
- DEF-SAV-001/002 khác nguyên nhân; chưa thấy defect cùng nguyên nhân trong register. SAV-017/023 batch ERROR, chưa ánh xạ defect cho đến khi có kết quả độc lập. Không sửa sản phẩm V1; retest V2 sau sửa. Severity/priority đề xuất; bảng tổng hợp đầu file chưa audit toàn bộ nên chưa cập nhật số tổng.


DEF-SAV-003 — tái hiện local 27/12/2026: TC-ST-SAV-017, `SAV-V1-20261227-201904-017.xml`, 153.238s, 1 ERROR runner. Fixture bank 204, CASH 203; đạt bước mở màn hình hoàn thành qua nút Complete sau tích lũy đủ. RenderFlex unbounded width tại account_identity.dart:50, DropdownMenuItem tại goal_completion_screen.dart:192. Lỗi guarded pump/pumpWidget và expectingFrame xuất hiện sau lỗi render; không lập defect riêng. Verdict nghiệp vụ ST FAIL do lỗi UI đã xác nhận; chưa kiểm chứng tạo expense và số dư cuối. Giữ Open, retest V2; không sửa sản phẩm V1. XML local ngoài Git; SHA thực tế không có trong XML.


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

## Xác nhận sửa lỗi BL-03 — 28/12/2026
Cập nhật trạng thái theo phiên bản, giữ nguyên lịch sử phát hiện V1. Hai lỗi dưới đây Fixed/Verified trên nhánh testing/regression-defect-fix, chưa merge/deploy; không tuyên bố đóng trên production.
| Defect | TC gốc | BL-02 trước sửa | BL-03 sau sửa | Trạng thái |
|---|---|---|---|---|
| DEF-AUT-001 | TC-IT-AUT-006 | 201 thay vì 422, FAIL | 422, assertion đạt, PASS | Fixed/Verified BL-03 |
| DEF-BUD-001 | TC-IT-BUD-053/054 | 201/200 thay vì 422, FAIL | 422 cả hai, assertion đạt, PASS | Fixed/Verified BL-03 |
[Run trước](https://github.com/mpiceus/finmate/actions/runs/52213187697), [commit sửa](https://github.com/mpiceus/finmate/commit/bb494b41a66e3589d0f58e33a92b32792c8360a1), [run sau](https://github.com/mpiceus/finmate/actions/runs/52214152187), [artifact sau](https://github.com/mpiceus/finmate/actions/runs/52214152187/artifacts/18017746999). 3 retest và 12 regression PASS sau sửa. Quy trình, môi trường, giới hạn và ảnh minh chứng: [15-regression-testing.md](15-regression-testing.md). Trạng thái này thay thế Open đối với BL-03 riêng, không sửa verdict lịch sử.
