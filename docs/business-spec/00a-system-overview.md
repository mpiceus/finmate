# FinMate — Giới thiệu bài toán và hệ thống được kiểm thử (SUT)

Ngày cập nhật: 25/12/2026. Tài liệu nguồn cho mục 1.1 Chương 1 báo cáo Kiểm thử phần mềm. [Chỉ mục](README.md) · [BRS](00-brs.md) · [Baseline kiểm thử](10b-test-baselines.md). Đây là mô tả tổng quan, không thay thế đặc tả hoặc xác nhận kết quả kiểm thử.

## 1. Bối cảnh và mục tiêu

Quản lý tài chính cá nhân đòi hỏi theo dõi tiền ở nhiều nguồn, các khoản thu chi, nghĩa vụ định kỳ và kế hoạch tích lũy. Ghi chép rời rạc bằng sổ tay hoặc bảng tính khiến việc đối chiếu số dư, nhận diện khoản chi lớn và đánh giá tiến độ tài chính khó khăn. FinMate – ứng dụng quản lý chi tiêu và lập kế hoạch tài chính cá nhân – hỗ trợ người dùng tập trung dữ liệu do chính mình ghi nhận, theo dõi biến động và chủ động lập kế hoạch.

Theo BG-01 đến BG-08 trong BRS, hệ thống hướng đến quản lý tập trung nguồn tiền, ghi nhận và tra cứu thu chi, kiểm soát ngân sách, theo dõi tiết kiệm, dự kiến dòng tiền, cung cấp báo cáo, bảo vệ dữ liệu cá nhân và giảm thao tác nhập liệu. FinMate không phải ngân hàng, không thực hiện thanh toán hay chuyển tiền thật. Số dư và báo cáo phụ thuộc dữ liệu người dùng khai báo; nguồn tiền mang tên ngân hàng không đồng nghĩa đồng bộ ngân hàng.

## 2. Nhóm người dùng và bên liên quan

| Đối tượng | Nhu cầu / vai trò |
|---|---|
| Người dùng cá nhân | Quản lý nguồn tiền, ghi nhận thu chi, lập kế hoạch và xem báo cáo của chính mình |
| Nhóm thực hiện dự án | Phân tích yêu cầu, xây dựng và duy trì sản phẩm |
| Nhóm kiểm thử | Thiết kế, thực thi, đánh giá mức đáp ứng yêu cầu và ghi nhận sai lệch |
| Người hướng dẫn/đánh giá | Đánh giá phạm vi, phương pháp và kết quả thực hiện |

Người dùng cá nhân là tác nhân nghiệp vụ chính; hệ thống tự thực hiện các tác vụ như khởi tạo dữ liệu mặc định, tổng hợp số dư và xử lý kỳ đến hạn. Không giả định có phân hệ quản trị riêng. Căn cứ: BRS mục 3 và Business List.

## 3. Nguồn gốc và phiên bản

FinMate là sản phẩm của dự án App quản lý chi tiêu, được mô tả trong báo cáo Nhóm 1_J05_App quản lý chi tiêu.docx (nguồn được BRS dẫn chiếu). Mã nguồn tại [mpiceus/finmate](https://github.com/mpiceus/finmate). Bộ đặc tả nghiệp vụ v0.06 ngày 22/12/2026 chưa xác nhận phê duyệt chính thức; nhánh tài liệu docs/business-spec. Phiên bản đặc tả không đồng nhất với phiên bản mã nguồn.

| Nội dung | V1 (BL-01) | V2 (BL-02) |
|---|---|---|
| Mã nguồn | feature, mốc tham chiếu fbc98e78f0f35935d60596e8051456f697c251f5 | Dự kiến tích hợp V1 với thay đổi frontend, mốc nguồn ed61ce1e45bb9494c0bd0807051466da09745c86 |
| Google | Backend có xử lý; FE chưa tích hợp tại mốc V1 | Dự kiến tích hợp FE |
| AI | Backend và ai-service có mã nguồn; FE chưa tích hợp scan tại mốc V1 | Dự kiến tích hợp FE scan, giữ BE AI |
| Thực thi | UT/IT BE và FE, gồm Google BE; hoãn AI BE/FE và Google FE | Kiểm thử chức năng mới, hồi quy theo ảnh hưởng, ST |
| Trạng thái | Đang kiểm thử | Chưa tích hợp, chưa có SHA hay kết quả |

Các nhãn V1/V2 chỉ phục vụ kiểm thử, không phải phiên bản phát hành. SHA thực tế từng lần chạy phải lấy từ evidence. README ghi mốc đặc tả cũ fbc7c9410be9c78f96c80bd42381ffb5c97ef0e3; đây không phải mốc thực thi mặc định. Function List và Requirements mô tả phạm vi sản phẩm, có tham chiếu nhánh frontend; trạng thái Đã hoàn thành tại đó không chứng minh chức năng có mặt trên mọi baseline hoặc đã PASS. Quyết định thực thi lấy từ [10b](10b-test-baselines.md).

## 4. Thành phần và kiến trúc

Ứng dụng di động Flutter/Dart giao tiếp REST API với Laravel/PHP; backend xử lý xác thực, kiểm tra dữ liệu, quy tắc nghiệp vụ và truy cập PostgreSQL. AI là dịch vụ hỗ trợ phân tích ảnh chuyển khoản; Google là nhà cung cấp danh tính bên ngoài. Sơ đồ mức logic, không mô tả topology triển khai production.

```mermaid
flowchart LR
 U[Người dùng] --> FE[Flutter Android]
 FE -->|HTTP JSON / Bearer token| BE[Laravel REST API]
 BE --> DB[(PostgreSQL)]
 S[Scheduler] --> BE
 FE -. Google Sign-In V2 .-> G[Google Identity]
 BE -->|Xác minh ID token| G
 FE -. Ảnh multipart V2 .-> BE
 BE --> AI[AI service]
 AI --> M[Nhà cung cấp mô hình AI]
```

| Thành phần | Vai trò | Dữ liệu / điểm kiểm thử |
|---|---|---|
| Frontend | Màn hình, nhập liệu, điều hướng, trạng thái và session | Form, token, JSON, cache, lỗi và kết quả hiển thị |
| Backend | API, xác thực Sanctum, validation, nghiệp vụ | Request/response, quyền sở hữu, tính toán, giao dịch DB |
| PostgreSQL | Lưu dữ liệu người dùng và nghiệp vụ | Khóa, ràng buộc, tính nguyên tử, nhất quán và cô lập dữ liệu |
| Scheduler | Xử lý kỳ định kỳ | Lịch, kỳ chờ, trạng thái, thời điểm |
| Google Identity | Cung cấp danh tính xác thực | ID token, xác minh và ánh xạ tài khoản |
| AI service | Trích xuất và đề xuất từ ảnh | Ảnh, dữ liệu trích xuất, danh mục gợi ý, lỗi dịch vụ |

Nguồn: [Kiến trúc](06-architecture.md), [Database](07-database.md), [API](08-api-specification.md), [Integration Points](11a-integration-points.md), [feature](https://github.com/mpiceus/finmate/tree/feature), [frontend](https://github.com/mpiceus/finmate/tree/frontend). Chi tiết phiên bản công cụ, cấu hình và môi trường kiểm thử thuộc Test Plan và evidence; không giả định cấu hình production.

## 5. Chức năng chính

| Phạm vi BRS | Nhóm | Chức năng |
|---|---|---|
| SC-01 | AUT | Đăng ký, đăng nhập, hồ sơ, đổi mật khẩu, đăng xuất |
| SC-02 | ACC | Khởi tạo tiền mặt, quản lý nguồn tiền, số dư và tổng tài sản |
| SC-03 | CAT | Tạo, cập nhật, tra cứu và ngừng sử dụng danh mục |
| SC-04 | TXN | Ghi nhận thu, chi, chuyển nội bộ; sửa, xóa, tra cứu; hỗ trợ ảnh |
| SC-05 | TXN/REC | Giao dịch tương lai, lịch định kỳ và xác nhận kỳ |
| SC-06 | BUD | Tạo, cập nhật, theo dõi ngân sách và mức sử dụng |
| SC-07 | SAV | Mục tiêu tiết kiệm, tích lũy, theo dõi tiến độ |
| SC-08 | RPT | Tổng hợp thu chi, nguồn tiền và tình hình tài chính |

AI là nhóm kiểm thử chuyên biệt thuộc TXN (FR-TXN-07/08, NFR-AIQ-01/02), không phải nhóm nghiệp vụ thứ chín trong BRS. Google thuộc AUT (FR-AUT-02/06). Facebook/Apple chưa triển khai; đồng bộ ngân hàng, thanh toán thật và đầu tư ngoài phạm vi. Chi tiết tại [BL](01-business-list.md), [FL](02-function-list.md), [BR](03-business-rules.md), [DC](04-data-constraints.md), [FR/NFR](05-requirements.md).

## 6. Quy trình nghiệp vụ chính

BP01–BP15 giữ nguyên mã trong tài liệu ST. Các mã BP16–BP23 bổ sung ở mức tổng quan sản phẩm, gộp các nghiệp vụ gần nhau theo BL/FL; không mặc định là phạm vi ST đã thiết kế hoặc thực thi. Expected chi tiết theo BR/DC/FR và TC.

| BP | Quy trình | Thành phần / trọng tâm |
|---|---|---|
| BP01 | Khởi tạo tài khoản | AUT–ACC–CAT: user, CASH và danh mục mặc định duy nhất |
| BP02 | Hồ sơ và phiên | AUT: đúng chủ, xác thực và kết thúc phiên |
| BP03 | Ghi nhận thu | TXN–ACC–RPT: số dư và tổng thu |
| BP04 | Ghi nhận chi ngân sách | TXN–ACC–BUD–RPT: số dư, mức sử dụng và báo cáo |
| BP05 | Chuyển nội bộ | TXN–ACC–RPT: hai nguồn, không tính sai thu chi |
| BP06 | Sửa/hủy giao dịch | TXN–ACC–BUD–RPT: cập nhật nhất quán |
| BP07 | Ngừng nguồn/danh mục | ACC–CAT–TXN–REC–SAV: giữ lịch sử, hạn chế lựa chọn không hợp lệ |
| BP08 | Giao dịch tương lai | TXN–ACC–RPT: phân biệt thực tế và dự kiến |
| BP09 | Xác nhận kỳ định kỳ | REC–TXN–ACC: ghi nhận đúng một lần |
| BP10 | Vòng đời lịch | REC: cập nhật, dừng và trạng thái kỳ |
| BP11 | Ngân sách | BUD–TXN: giới hạn, mức sử dụng và cảnh báo |
| BP12 | Tích lũy | SAV–ACC: tiến độ, tiền khả dụng và dự trữ |
| BP13 | Hoàn thành/hủy mục tiêu | SAV–ACC: trạng thái và xử lý dự trữ |
| BP14 | Báo cáo | RPT–TXN–ACC: tổng hợp và đối chiếu dữ liệu |
| BP15 | AI | TXN–AI–ACC–CAT: trích xuất, gợi ý, người dùng kiểm tra trước khi ghi nhận |

| BP16 | Xác thực Google | AUT: đăng ký/đăng nhập Google (F-AUT-02, F-AUT-06), giao diện V2 |
| BP17 | Cập nhật hồ sơ và mật khẩu | AUT: B-AUT-03, B-AUT-04; F-AUT-09, F-AUT-10, F-AUT-12 |
| BP18 | Khai báo, tra cứu và điều chỉnh nguồn tiền | ACC: B-ACC-01–04; F-ACC-02–08 |
| BP19 | Xây dựng và tra cứu danh mục | CAT: B-CAT-01–04; F-CAT-02–07 |
| BP20 | Tra cứu lịch sử giao dịch | TXN: B-TXN-05; F-TXN-11–14 |
| BP21 | Thiết lập lịch, xử lý kỳ và dự báo định kỳ | REC–ACC–RPT: B-REC-01, B-REC-02, B-REC-05; F-REC-01, F-REC-04–05, F-REC-09–13 |
| BP22 | Điều chỉnh ngân sách và lập kế hoạch chi tiêu | BUD–SAV–TXN: B-BUD-03–05; F-BUD-10–14 |
| BP23 | Lập và đánh giá kế hoạch tiết kiệm | SAV–ACC–BUD: B-SAV-01–06; F-SAV-01–13 (F-SAV-13 hoàn thành một phần theo FL) |

BP14 bao gồm phân tích dòng tiền, cơ cấu thu chi và tiến độ tiết kiệm (B-RPT-01–03); BP23 bao gồm giải phóng khoản tích lũy. Các nghiệp vụ đồng bộ ngân hàng chưa triển khai không nằm trong bảng.

Nguồn: [Business List v0.06](01-business-list.md), [Function List](02-function-list.md), [System Test Cases](11b-system-test-cases.md). Không đổi mã BP01–BP15 hoặc TC hiện có; xem [RTM BP ↔ TC-ST](11b-system-test-cases.md#rtm-bổ-sung--bp--tc-st-28122026) để đối chiếu ánh xạ thiết kế; chưa xác nhận bao phủ thực thi từng BP.

Ví dụ quy trình chi tiêu:

```mermaid
flowchart TD
 A[Người dùng nhập giao dịch chi] --> B[FE gửi dữ liệu]
 B --> C[BE xác thực và kiểm tra BR/DC]
 C -->|Không hợp lệ| D[Từ chối; không thay đổi dữ liệu]
 C -->|Hợp lệ| E[Ghi giao dịch]
 E --> F[Đối chiếu số dư nguồn]
 E --> G[Đối chiếu mức sử dụng ngân sách nếu áp dụng]
 E --> H[Đối chiếu báo cáo]
 F --> I[Kiểm tra UI và dữ liệu]
 G --> I
 H --> I
```

Các mũi tên sau ghi giao dịch thể hiện quan hệ dữ liệu nghiệp vụ, không khẳng định cập nhật vật lý hoặc gọi service trực tiếp. Xem [ST](11b-system-test-cases.md) và [IP](11a-integration-points.md).

## 7. Định hướng kiểm thử và truy vết

Ưu tiên xác thực, phân quyền, tính chính xác tài chính, toàn vẹn dữ liệu, nhất quán giữa các phân hệ, xử lý ngoại lệ và khả dụng. UT kiểm tra đơn vị cô lập; IT kiểm tra thành phần phối hợp và dữ liệu trao đổi; ST kiểm tra luồng nghiệp vụ trên hệ thống tích hợp. Kiểm thử hồi quy V2 dựa trên phân tích ảnh hưởng, giữ TC gốc và lịch sử V1. Phạm vi chi tiết, rủi ro, môi trường và tiêu chí kết thúc thuộc [Test Plan](10-test-plan.md); phiên bản thực thi thuộc [Baseline](10b-test-baselines.md); thiết kế và kết quả thuộc [TC](11-test-cases.md), [ST](11b-system-test-cases.md), [RTM](12-traceability-matrix.md), [Defect](13-defect-report.md) và [Q&A](14-qa-log.md).

Tài liệu này không công bố số lượng PASS/FAIL hoặc xác nhận chất lượng V2. Mọi sai lệch giữa đặc tả và mã nguồn phải được ghi nhận, không tự thay đổi yêu cầu.
