# FinMate — ĐẶC TẢ YÊU CẦU NGHIỆP VỤ (BRS) v0.01

**Tên dự án:** FinMate – Ứng dụng di động quản lý chi tiêu và lập kế hoạch tài chính cá nhân  
**Loại tài liệu:** Business Requirements Specification (BRS)  
**Trạng thái:** Dự thảo để nhóm rà soát, xác nhận phạm vi  
**Ngày lập:** 18/12/2026  
**Phạm vi phiên bản:** Ứng dụng Android và dịch vụ hỗ trợ quản lý tài chính cá nhân; không thực hiện giao dịch ngân hàng thực tế.

> **Phân biệt tài liệu:** BRS trình bày nhu cầu, mục tiêu, phạm vi và yêu cầu **nghiệp vụ ở mức cao**. Business List mô tả các nghiệp vụ cụ thể; SRS/Requirements quy định hành vi phần mềm; Function List phân rã chức năng; Business Rules và Data Constraints quy định chi tiết xử lý. Việc tồn tại màn hình Figma hay endpoint không tự động chứng minh chức năng đã hoàn tất.

## 1. Giới thiệu

### 1.1. Bối cảnh

Việc quản lý thu nhập, chi tiêu và tiết kiệm của cá nhân thường được thực hiện qua ghi chép thủ công, bảng tính hoặc nhiều nguồn dữ liệu rời rạc. Cách làm này gây khó khăn khi cần đối chiếu số dư, xem dòng tiền theo thời gian, xác định khoản chi vượt kế hoạch hoặc theo dõi tiến độ tiết kiệm.

FinMate được đề xuất như một công cụ tập trung để người dùng **tự ghi nhận và quản lý dữ liệu tài chính cá nhân**, từ đó có thông tin phục vụ kiểm soát chi tiêu, lập ngân sách và xây dựng mục tiêu tài chính. Ứng dụng không phải hệ thống ngân hàng, ví điện tử hay đơn vị thực hiện thanh toán.

### 1.2. Mục đích tài liệu

BRS này được dùng để:

- Thống nhất bài toán và nhu cầu nghiệp vụ của FinMate.
- Xác định ranh giới giữa **phạm vi triển khai hiện tại** và **định hướng mở rộng**.
- Làm căn cứ rà soát Business List v0.05, xây dựng Requirements/SRS và Function List.
- Cung cấp chuẩn tham chiếu cấp cao cho việc lựa chọn phạm vi kiểm thử; **không thay thế Test Plan hoặc kết quả kiểm thử**.

### 1.3. Nguồn căn cứ và giới hạn xác minh

1. **Báo cáo nhóm:** `Nhóm 1_J05_App quản lý chi tiêu.docx`, phần báo cáo đề xuất dự án và tổng quan hệ thống, đặc biệt mục tiêu, phạm vi thực hiện/ngoài phạm vi và định hướng tích hợp Banking API.
2. **Business List v0.05:** `docs/business-spec/01-business-list.md` gồm 37 nghiệp vụ thuộc 8 nhóm, đã lưu trên nhánh `docs/business-spec`.
3. **Mã nguồn tham khảo:** `frontend/lib/app/router.dart`, `backend/routes/api.php`, `backend/app/Http/Controllers/Api/V1/TransactionScanController.php` tại nhánh `main` vào thời điểm rà soát.
4. **Figma tham khảo:** FinMate – Copy, trang Light Mode. Figma hỗ trợ nhận diện giao diện và luồng, không dùng làm căn cứ duy nhất để khẳng định chức năng thuộc phạm vi hay đã hoàn thành.

**Quy ước bằng chứng:** Một yêu cầu được đánh dấu *Có* là thuộc **phạm vi dự án**, không có nghĩa đã vượt qua kiểm thử. Tình trạng triển khai thực tế phải được kiểm tra riêng ở Function List/Test Plan. Những chi tiết chưa được nguồn xác nhận được ghi là **cần chốt**, không tự giả định.

## 2. Tổng quan yêu cầu kinh doanh

### 2.1. Vấn đề cần giải quyết

- Người dùng thiếu một nơi thống nhất để theo dõi số dư ở nhiều nguồn tiền.
- Thu nhập, chi tiêu và chuyển tiền dễ bị ghi chép thiếu, sai hoặc khó tra cứu.
- Thiếu khả năng phân nhóm khoản thu/chi để phân tích thói quen tài chính.
- Khó theo dõi mức sử dụng ngân sách và phát hiện nguy cơ vượt hạn mức.
- Khó xác định tiến độ mục tiêu tiết kiệm và số tiền thực sự còn khả dụng.
- Giao dịch lặp lại mất thời gian nhập liệu; nhu cầu tài chính tương lai khó dự tính.
- Dữ liệu rời rạc làm giảm khả năng nhìn nhận tình hình tài chính tổng thể.

### 2.2. Mục tiêu nghiệp vụ

| ID | Mục tiêu | Kết quả mong đợi về mặt nghiệp vụ |
|---|---|---|
| BG-01 | Tập trung dữ liệu tài chính cá nhân | Người dùng có thể quản lý các nguồn tiền và giao dịch trong cùng ứng dụng. |
| BG-02 | Cải thiện tính đầy đủ và nhất quán của ghi nhận thu chi | Giao dịch được phân loại, lưu và tra cứu theo từng người dùng. |
| BG-03 | Hỗ trợ kiểm soát ngân sách | Người dùng so sánh được mức chi tiêu với kế hoạch và nhận biết rủi ro vượt ngân sách. |
| BG-04 | Hỗ trợ thực hiện mục tiêu tiết kiệm | Người dùng theo dõi số đã tích lũy, tiến độ, phần tiền còn cần và tác động tới tiền khả dụng. |
| BG-05 | Hỗ trợ dự tính và lập kế hoạch | Lịch giao dịch định kỳ, giao dịch dự kiến và thông tin báo cáo hỗ trợ nhìn trước dòng tiền. |
| BG-06 | Giảm thao tác nhập liệu và nâng cao khả năng quan sát | Giao diện di động và hỗ trợ phân tích ảnh chứng từ (trong phạm vi tính năng AI đã thống nhất) giúp ghi nhận thuận tiện hơn. |
| BG-07 | Bảo vệ dữ liệu tài chính cá nhân | Dữ liệu của từng người dùng được tách biệt và chỉ được truy cập bởi người có quyền. |

Các mục tiêu trên là kết quả mong muốn; tài liệu nguồn chưa chốt các ngưỡng KPI định lượng, nên **không tự đặt** tỷ lệ sử dụng, thời gian phản hồi hoặc độ chính xác AI.

### 2.3. Đối tượng và bên liên quan

| Nhóm | Vai trò và nhu cầu |
|---|---|
| Người dùng cá nhân | Đăng ký/đăng nhập, nhập và tra cứu dữ liệu tài chính, lập ngân sách, tiết kiệm, xem phân tích. |
| Nhóm phát triển FinMate | Làm rõ yêu cầu, triển khai, duy trì tính đúng đắn của logic tài chính và dữ liệu. |
| Nhóm kiểm thử/đánh giá | Kiểm tra mức độ đáp ứng yêu cầu đã chốt, phát hiện sai lệch và truy vết lỗi. |
| Người hướng dẫn/đánh giá đồ án | Đánh giá tính đầy đủ, phù hợp phạm vi và bằng chứng triển khai/kiểm thử. |
| Hệ thống tác vụ tự động | Xử lý các công việc định kỳ theo quy tắc đã được cấu hình; không phải người dùng độc lập. |

## 3. Phạm vi nghiệp vụ

### 3.1. Phạm vi triển khai hiện tại — Có

1. **Quản lý người dùng:** đăng ký, đăng nhập, xem và cập nhật thông tin cá nhân, đăng xuất.
2. **Quản lý nguồn tiền:** tạo và quản lý nguồn tiền do người dùng khai báo (tiền mặt, tài khoản thường, tài khoản tiết kiệm), theo dõi số dư và trạng thái sử dụng.
3. **Quản lý danh mục:** tổ chức danh mục thu/chi, xem, tạo, cập nhật và ngừng sử dụng.
4. **Quản lý giao dịch:** ghi nhận thu nhập, chi tiêu, chuyển tiền **nội bộ giữa các nguồn tiền đã khai báo**; chỉnh sửa, tra cứu và hủy giao dịch.
5. **Quản lý giao dịch tương lai/định kỳ:** khai báo lịch lặp lại, theo dõi kỳ đến hạn và dự báo trên cơ sở dữ liệu đã ghi nhận; phân biệt giao dịch dự kiến với giao dịch thực tế.
6. **Quản lý ngân sách:** thiết lập kế hoạch/hạn mức chi tiêu, theo dõi sử dụng và cảnh báo theo dữ liệu thực tế.
7. **Quản lý mục tiêu tiết kiệm:** tạo mục tiêu, ghi nhận khoản tích lũy, theo dõi tiến độ, điều chỉnh và kết thúc mục tiêu theo điều kiện nghiệp vụ.
8. **Thống kê, báo cáo và cảnh báo:** quan sát tổng quan tài chính, dòng tiền, cơ cấu thu chi, ngân sách, mục tiêu tiết kiệm và nguy cơ thiếu hụt theo dữ liệu hệ thống.
9. **Hỗ trợ nhập giao dịch bằng AI từ ảnh:** yêu cầu bổ sung được nhận diện từ mã nguồn hiện tại; phục vụ **gợi ý dữ liệu để người dùng kiểm tra, xác nhận**. Không coi AI là nguồn quyết định cuối cùng, không mặc nhiên tự lưu giao dịch.

### 3.2. Phạm vi không triển khai hiện tại — Không / định hướng mở rộng

| ID | Nội dung | Phạm vi triển khai | Lý do / ranh giới |
|---|---|---|---|
| EX-01 | Kết nối Banking API để **tự động đồng bộ số dư tài khoản ngân hàng** | Không | Báo cáo dự án nêu rõ chỉ là định hướng mở rộng; phiên bản hiện tại dùng dữ liệu khai báo. |
| EX-02 | Kết nối Banking API để **tự động đồng bộ lịch sử giao dịch ngân hàng** | Không | Phụ thuộc API ngân hàng, quyền truy cập, bảo mật và điều kiện hợp tác; không phải chức năng đã bàn giao. |
| EX-03 | Thực hiện chuyển tiền liên ngân hàng, thanh toán hóa đơn hoặc giao dịch tài chính thật | Không | FinMate chỉ ghi nhận biến động trong sổ quản lý cá nhân. |
| EX-04 | Kết nối dịch vụ đầu tư, đặt lệnh chứng khoán | Không | Không thuộc bài toán quản lý chi tiêu cá nhân giai đoạn này. |
| EX-05 | Ứng dụng iOS riêng trong phạm vi bàn giao | Không | Phạm vi sản phẩm bàn giao tập trung Android. |
| EX-06 | AI phức tạp để dự báo thu nhập/chi tiêu hoặc tư vấn đầu tư | Không | Báo cáo xác định ngoài phạm vi; phân biệt với AI trích xuất thông tin ảnh hỗ trợ nhập liệu. |
| EX-07 | Phát hành chính thức trên Google Play, vận hành thương mại quy mô lớn | Không | Không thuộc phạm vi nghiệm thu đồ án hiện tại. |

**Lưu ý về ngân hàng:** “Thêm nguồn tiền loại tài khoản ngân hàng” nghĩa là **người dùng khai báo thủ công** một nguồn tiền trong FinMate. Đây không phải kết nối tài khoản thực qua ngân hàng; không được gọi là tự động đồng bộ số dư.

**Không tự đưa vào danh sách mở rộng:** quên mật khẩu, đăng nhập vân tay, Facebook, Apple ID hoặc hỗ trợ trực tuyến chỉ vì một thiết kế mẫu có thể hiện. Nếu nhóm muốn đưa các mục này vào BRS, phải có quyết định phạm vi rõ ràng. Đăng nhập Google có contract backend nhưng trạng thái tích hợp frontend cần đối chiếu phiên bản được nghiệm thu trước khi xác định là yêu cầu bàn giao hoàn chỉnh.

### 3.3. Giả định và phụ thuộc

- Dữ liệu giao dịch và nguồn tiền chủ yếu do người dùng nhập, điều chỉnh và xác nhận.
- Báo cáo và cảnh báo phụ thuộc vào tính đầy đủ, chính xác của dữ liệu người dùng.
- Tác vụ định kỳ cần cơ chế vận hành phù hợp; có endpoint hoặc lịch chạy trong mã nguồn không tự chứng minh tác vụ đã chạy trên môi trường thực.
- Việc hỗ trợ AI phụ thuộc cấu hình dịch vụ, chất lượng ảnh và khả năng nhận diện; người dùng vẫn chịu trách nhiệm rà soát dự thảo.
- Tích hợp ngân hàng, nếu triển khai về sau, phụ thuộc khả năng cấp API, chấp thuận truy cập và các yêu cầu pháp lý/bảo mật.

## 4. Danh sách yêu cầu nghiệp vụ cấp cao

**Quy ước:** `BR-[NHÓM]-[STT]`; “Có” = thuộc phạm vi triển khai hiện tại. Bảng dưới đây là **business requirements**, không phải danh sách màn hình, endpoint hay test case.

| ID | Nhóm | Yêu cầu nghiệp vụ | Giá trị mong đợi | Phạm vi triển khai | Business List liên quan |
|---|---|---|---|---|---|
| BR-AUT-01 | Người dùng | Người dùng có thể khởi tạo và sử dụng một hồ sơ tài chính cá nhân riêng biệt. | Dữ liệu gắn đúng chủ sở hữu. | Có | B-AUT-01, B-AUT-02 |
| BR-AUT-02 | Người dùng | Người dùng có thể xem, cập nhật thông tin hồ sơ và kết thúc phiên sử dụng. | Chủ động quản lý thông tin và quyền truy cập. | Có | B-AUT-03–05 |
| BR-ACC-01 | Nguồn tiền | Người dùng có thể khai báo và duy trì các nguồn tiền đang sở hữu/quản lý. | Thống nhất danh mục nguồn tiền. | Có | B-ACC-01, B-ACC-03–04 |
| BR-ACC-02 | Nguồn tiền | Người dùng có thể theo dõi số dư từng nguồn và số dư tổng hợp. | Hiểu trạng thái tiền hiện có. | Có | B-ACC-02 |
| BR-CAT-01 | Danh mục | Người dùng có thể xây dựng và tra cứu hệ thống phân loại thu/chi phù hợp. | Dữ liệu thu chi có cấu trúc. | Có | B-CAT-01–04 |
| BR-TXN-01 | Giao dịch | Người dùng có thể ghi nhận các khoản thu nhập và chi tiêu. | Phản ánh biến động tài chính. | Có | B-TXN-01–02 |
| BR-TXN-02 | Giao dịch | Người dùng có thể ghi nhận chuyển tiền giữa các nguồn tiền nội bộ mà không coi đó là thu nhập/chi tiêu mới. | Không bóp méo tổng dòng tiền. | Có | B-TXN-03 |
| BR-TXN-03 | Giao dịch | Người dùng có thể tra cứu, điều chỉnh, hủy các giao dịch đã nhập theo quy tắc hệ thống. | Chỉnh sai sót và giữ lịch sử nhất quán. | Có | B-TXN-04–05, B-TXN-07 |
| BR-TXN-04 | Giao dịch | Người dùng có thể ghi nhận các khoản dự kiến trong tương lai. | Chủ động nhận diện nghĩa vụ/dòng tiền sắp tới. | Có | B-TXN-06 |
| BR-TXN-05 | Hỗ trợ nhập liệu | Người dùng có thể nhận gợi ý thông tin giao dịch từ ảnh, kiểm tra và quyết định có lưu hay không. | Giảm thời gian nhập thủ công nhưng duy trì quyền xác nhận. | Có — bổ sung từ mã nguồn, cần chốt phạm vi nghiệm thu | B-TXN-02 |
| BR-REC-01 | Định kỳ | Người dùng có thể tạo, thay đổi, tạm dừng và theo dõi lịch thu/chi lặp lại. | Giảm bỏ sót nghĩa vụ định kỳ. | Có | B-REC-01, B-REC-03–05 |
| BR-REC-02 | Định kỳ | Hệ thống có thể xác định các kỳ dự kiến; việc xác nhận phải tuân thủ cơ chế chống ghi nhận trùng. | Không nhân đôi giao dịch trong cùng kỳ. | Có | B-REC-02 |
| BR-BUD-01 | Ngân sách | Người dùng có thể lập và điều chỉnh ngân sách chi tiêu theo phạm vi/kỳ phù hợp. | Thiết lập giới hạn tài chính có chủ đích. | Có | B-BUD-01, B-BUD-03–04 |
| BR-BUD-02 | Ngân sách | Người dùng có thể theo dõi mức đã sử dụng, phần còn lại và dấu hiệu vượt hạn mức. | Kiểm soát việc chi tiêu theo kế hoạch. | Có | B-BUD-02 |
| BR-SAV-01 | Tiết kiệm | Người dùng có thể tạo và quản lý mục tiêu tiết kiệm. | Có kế hoạch tích lũy xác định. | Có | B-SAV-01, B-SAV-04–05 |
| BR-SAV-02 | Tiết kiệm | Người dùng có thể phân bổ tiền vào mục tiêu và theo dõi tiến độ, số còn thiếu. | Kiểm soát tiến độ và nguồn lực tài chính. | Có | B-SAV-02–03 |
| BR-RPT-01 | Phân tích | Người dùng có thể xem tổng quan thu/chi, nguồn tiền và biến động tài chính theo thời gian. | Có cơ sở đánh giá sức khỏe tài chính. | Có | B-RPT-01–02 |
| BR-RPT-02 | Phân tích | Người dùng có thể xem cơ cấu thu/chi và tình hình mục tiêu tiết kiệm qua thông tin tổng hợp. | Hỗ trợ điều chỉnh thói quen và kế hoạch. | Có | B-RPT-02–03 |
| BR-EXT-01 | Mở rộng | Đồng bộ số dư các tài khoản ngân hàng bằng tích hợp Banking API. | Giảm nhập số dư thủ công trong tương lai. | **Không** | Chưa thuộc 37 nghiệp vụ v0.05 |
| BR-EXT-02 | Mở rộng | Đồng bộ lịch sử giao dịch ngân hàng bằng tích hợp Banking API. | Tự nhận giao dịch từ ngân hàng trong tương lai. | **Không** | Chưa thuộc 37 nghiệp vụ v0.05 |

**Phạm vi kiểm thử:** Các yêu cầu *Có* là ứng viên để lập kế hoạch kiểm thử; phạm vi kiểm thử thực tế còn phụ thuộc mức ưu tiên, rủi ro và điều kiện môi trường. `BR-EXT-01/02` **không thiết kế test case thực thi** trong giai đoạn hiện tại, nhưng được ghi nhận để quản lý phạm vi.

## 5. Yêu cầu chất lượng và các nguyên tắc nghiệp vụ xuyên suốt

| ID | Yêu cầu cấp cao | Ý nghĩa |
|---|---|---|
| BQ-01 | **Bảo mật và riêng tư:** người dùng chỉ truy cập dữ liệu thuộc quyền của mình. | Tránh lộ dữ liệu tài chính cá nhân. |
| BQ-02 | **Toàn vẹn số dư:** các biến động ghi nhận phải phản ánh nhất quán vào nguồn tiền liên quan. | Tránh lệch số dư, cộng trùng hay mất dữ liệu. |
| BQ-03 | **Nhất quán phân loại:** giao dịch, danh mục, ngân sách và báo cáo dùng chung ý nghĩa thu/chi/chuyển tiền. | Đảm bảo báo cáo đúng bản chất giao dịch. |
| BQ-04 | **Truy vết và điều chỉnh:** có cơ chế xử lý thông tin sai, ngừng sử dụng hoặc hủy theo quy tắc bảo toàn lịch sử. | Hạn chế mất khả năng đối chiếu. |
| BQ-05 | **Tính dễ sử dụng:** người dùng không cần kiến thức kế toán/chuyên môn ngân hàng vẫn có thể ghi nhận và quan sát dữ liệu. | Phù hợp người dùng phổ thông. |
| BQ-06 | **Hiệu năng và khả dụng:** các thao tác tra cứu, nhập liệu và báo cáo cần có trải nghiệm hợp lý trong điều kiện mạng bình thường. | Giảm gián đoạn sử dụng; ngưỡng định lượng để SRS/Test Plan xác định. |
| BQ-07 | **Rõ ràng giữa dự kiến và thực tế:** giao dịch tương lai, kỳ định kỳ chưa xác nhận, tiền dự trữ mục tiêu và giao dịch đã phát sinh không được đánh đồng. | Hạn chế tính toán sai và hiểu nhầm số dư khả dụng. |
| BQ-08 | **Kiểm soát gợi ý AI:** dữ liệu trích xuất không tự trở thành giao dịch có hiệu lực khi chưa được người dùng kiểm tra/xác nhận. | Giảm rủi ro phân loại sai ngày, số tiền và danh mục. |

Chi tiết các ràng buộc (kiểu dữ liệu, điều kiện hợp lệ, ngưỡng số tiền, xóa mềm, quy tắc cập nhật trạng thái và thông báo lỗi) sẽ thuộc **SRS, Business Rules và Data Constraints**; chưa đặt ra trong BRS khi tài liệu nguồn chưa chốt.

## 6. Luồng nghiệp vụ tổng quan

1. Người dùng tạo tài khoản, đăng nhập và có không gian dữ liệu tài chính cá nhân.
2. Người dùng khai báo nguồn tiền và lựa chọn hoặc bổ sung danh mục thu/chi.
3. Người dùng ghi nhận thu nhập, chi tiêu, chuyển tiền nội bộ; có thể nhận gợi ý từ ảnh để giảm nhập tay trước khi xác nhận.
4. Người dùng lập giao dịch dự kiến hoặc lịch lặp lại, xem các kỳ cần theo dõi/xác nhận.
5. Người dùng thiết lập ngân sách và mục tiêu tiết kiệm, phân bổ khoản tích lũy khi phù hợp.
6. Hệ thống tổng hợp dữ liệu thành số dư, báo cáo, mức sử dụng ngân sách, tiến độ tiết kiệm và tín hiệu cảnh báo.
7. Người dùng sử dụng thông tin đó để điều chỉnh giao dịch, ngân sách hoặc mục tiêu.

Đây là **luồng nghiệp vụ khái quát**, không áp đặt một thứ tự bắt buộc cho tất cả người dùng và không thay thế sơ đồ use case/sequence.

## 7. Nguyên tắc xác định phạm vi triển khai và nghiệm thu

### 7.1. Tiêu chí phân loại Có/Không

- **Có:** nằm trong phạm vi nghiệp vụ của phiên bản FinMate được nhóm phê duyệt; cần có mô tả trong Requirements/SRS, được ánh xạ xuống Function List và được xem xét cho Test Plan.
- **Không:** định hướng mở rộng hoặc nội dung được loại trừ có chủ đích; không coi là thiếu sót của phiên bản hiện tại và không bắt buộc kiểm thử chức năng đang chạy.
- **Trạng thái kỹ thuật** như “đã có backend”, “đã có Flutter”, “đang cấu hình”, “chưa xác minh” là **thuộc tính khác**, không thay thế Có/Không.

### 7.2. Điều kiện đánh giá đáp ứng BRS

Việc đánh giá cần dựa vào: (i) phạm vi được nhóm xác nhận; (ii) các yêu cầu phần mềm và quy tắc nghiệp vụ chi tiết; (iii) bằng chứng thực thi và kết quả kiểm thử đối với chức năng thuộc phạm vi. Không được suy diễn “đã đáp ứng” chỉ dựa vào thiết kế hoặc sự hiện diện của route trong mã nguồn.

### 7.3. Quản lý thay đổi

Mọi đề xuất thêm/bỏ chức năng sau khi chốt BRS (ví dụ Google Login, AI Scan hoặc Banking API) cần ghi rõ: nguồn đề xuất, tác động đến nghiệp vụ, bản phát hành áp dụng và tài liệu liên quan cần cập nhật. Đặc biệt, **không tự đưa Banking API sang phạm vi Có** nếu chưa có quyết định chính thức.

## 8. Liên kết với các tài liệu tiếp theo

| Tài liệu | Cách sử dụng BRS |
|---|---|
| `01-business-list.md` | Kiểm tra 37 nghiệp vụ hiện tại bao phủ các nhu cầu cấp cao; nghiệp vụ ngân hàng tích hợp được nhận diện riêng là mở rộng. |
| `05-requirements.md` / SRS | Chuyển từng yêu cầu nghiệp vụ thành yêu cầu chức năng, phi chức năng có điều kiện kiểm chứng cụ thể. |
| `02-function-list.md` | Liệt kê chức năng phần mềm, Business ID và cột **Phạm vi triển khai (Có/Không)** theo BRS. |
| `03-business-rules.md` | Nêu điều kiện xử lý, quyết định nghiệp vụ, trường hợp ngoại lệ. |
| `04-data-constraints.md` | Quy định dữ liệu hợp lệ, ràng buộc và cách xử lý sai lệch. |
| `10-test-plan.md`, `11-test-cases.md`, `12-traceability-matrix.md` | Xác định phạm vi kiểm thử, testcase, chứng cứ và liên kết yêu cầu → chức năng → kiểm thử. |

## 9. Các vấn đề cần nhóm xác nhận trước khi chốt v1.0

1. **Google Login:** thuộc phạm vi nghiệm thu phiên bản nào? Mã nguồn backend có route `/auth/google`, trong khi nút Google của Flutter `main` được đọc vẫn thông báo chưa cấu hình. Không đánh đồng tình trạng cấu hình với phạm vi sản phẩm.
2. **AI quét ảnh:** chốt phạm vi kiểm thử là trích xuất dữ liệu nào (số tiền, ngày, loại, danh mục, ghi chú), phương án ảnh đầu vào và bước người dùng duyệt. Backend có `transactions/scan`, nhưng cần xác minh Flutter ở nhánh/bản APK dùng nghiệm thu.
3. **Giao dịch định kỳ:** chốt phạm vi kỳ đến hạn được hệ thống tự sinh và việc xác nhận thành giao dịch thực tế; kiểm chứng tác vụ chạy trên môi trường kiểm thử.
4. **Ngân sách và tiết kiệm:** xác nhận các tình huống cảnh báo, dự trữ/giải phóng tiền và hoàn thành mục tiêu được đưa vào phạm vi kiểm thử.
5. **Chỉ tiêu chất lượng:** chưa có ngưỡng KPI/hiệu năng định lượng được phê duyệt trong nguồn đã rà soát; bổ sung sau ở SRS/Test Plan, không tạo số liệu giả.
6. **Các nền tảng/phương thức đăng nhập mở rộng:** chỉ thêm Facebook, Apple ID, iOS, fingerprint hoặc quên mật khẩu nếu có quyết định yêu cầu rõ ràng; không lấy prototype làm căn cứ.
7. **Business List:** BRS cấp cao này không tự thay đổi mã 37 nghiệp vụ hiện có. Nếu chốt AI là nghiệp vụ độc lập hoặc mở rộng Banking API cần Business ID riêng, phải chỉnh Business List trong phiên bản kế tiếp có kiểm soát.

---

**Kết luận:** FinMate tập trung quản lý tài chính cá nhân từ dữ liệu người dùng tự nhập và xác nhận, với các nhóm nghiệp vụ về người dùng, nguồn tiền, danh mục, giao dịch, giao dịch định kỳ, ngân sách, tiết kiệm và báo cáo. **Đồng bộ ngân hàng bằng Banking API không thuộc phạm vi hiện tại**. BRS v0.01 là baseline nghiệp vụ dự thảo phục vụ thống nhất phạm vi và thiết kế kiểm thử; không phải biên bản nghiệm thu tính năng.
