# FinMate — ĐẶC TẢ YÊU CẦU NGHIỆP VỤ (BRS) v0.06

Tham chiếu [Giới thiệu hệ thống được kiểm thử](00a-system-overview.md) để đối chiếu nguồn gốc, phiên bản, thành phần và quy trình nghiệp vụ.


**Dự án:** FinMate – Ứng dụng quản lý chi tiêu và lập kế hoạch tài chính cá nhân  
**Loại tài liệu:** Business Requirements Specification  
**Phiên bản:** v0.06 — cập nhật nhất quán với BL và FL  
**Ngày cập nhật:** 22/12/2026

## 1. Giới thiệu

### 1.1. Bối cảnh

Quản lý tài chính cá nhân đòi hỏi người dùng nắm được các nguồn tiền hiện có, các khoản thu nhập, chi tiêu và kế hoạch sử dụng tiền. Khi thông tin nằm rải rác trong ghi chép thủ công, bảng tính hoặc nhiều công cụ khác nhau, người dùng khó đối chiếu biến động, kiểm soát chi tiêu và đánh giá tiến độ đạt mục tiêu tài chính.

FinMate hướng tới hỗ trợ cá nhân quản lý tập trung dữ liệu tài chính do chính mình ghi nhận, hình thành thói quen theo dõi và lập kế hoạch tài chính chủ động hơn. FinMate là công cụ quản lý thông tin tài chính cá nhân, **không phải ngân hàng hay dịch vụ thực hiện thanh toán**.

### 1.2. Mục đích của BRS

Tài liệu xác định:
- Vấn đề, nhu cầu và mục tiêu nghiệp vụ của sản phẩm.
- Những nhóm nghiệp vụ nằm trong phạm vi của phiên bản hiện tại.
- Những nhu cầu được ghi nhận cho định hướng phát triển sau này.
- Các bên liên quan, giá trị mong đợi và nguyên tắc nghiệp vụ chung.

BRS là cơ sở thống nhất yêu cầu nghiệp vụ của FinMate và làm căn cứ đối chiếu với các tài liệu đặc tả nghiệp vụ, yêu cầu phần mềm ở những bước tiếp theo.

### 1.3. Căn cứ xây dựng

- Tài liệu báo cáo dự án `Nhóm 1_J05_App quản lý chi tiêu.docx`: mục tiêu sản phẩm, các nhóm nghiệp vụ và giới hạn phạm vi.
- Business List v0.06 đã xây dựng trong dự án: 43 nghiệp vụ thuộc 8 nhóm (41 hiện tại, 2 mở rộng), được dùng để **đối chiếu tính đầy đủ**, không thay thế yêu cầu nghiệp vụ cấp cao.

Phạm vi và các yêu cầu cấp cao được trình bày thống nhất trong tài liệu này. Những đặc tả chi tiết thuộc các tài liệu phân tích và thiết kế tiếp theo.

### 1.4. Quy ước định danh

Để nhận diện và truy vết thống nhất các nội dung trong tài liệu, mỗi mục được gán mã theo cấu trúc `[TIỀN TỐ]-[SỐ THỨ TỰ]`. Tiền tố biểu thị loại thông tin, số thứ tự gồm hai chữ số bắt đầu từ `01` và tăng dần trong từng loại.

| Tiền tố | Diễn giải | Phạm vi áp dụng | Ví dụ |
|---|---|---|---|
| `BG` | Business Goal – Mục tiêu nghiệp vụ | Mục tiêu và giá trị kinh doanh mong đợi | `BG-03` – Kiểm soát chi tiêu theo kế hoạch |
| `SC` | Scope – Phạm vi triển khai | Nhóm nghiệp vụ thuộc phiên bản hiện tại | `SC-04` – Quản lý giao dịch |
| `EX` | Exclusion / Extension – Loại trừ hoặc mở rộng | Nội dung ngoài phạm vi hiện tại, bao gồm định hướng phát triển tiếp theo | `EX-01` – Đồng bộ số dư ngân hàng |
| `BR` | Business Requirement – Yêu cầu nghiệp vụ | Yêu cầu nghiệp vụ cấp cao | `BR-07` – Lập kế hoạch chi tiêu |
| `BQ` | Business Quality – Chất lượng nghiệp vụ | Nguyên tắc chất lượng liên quan đến nghiệp vụ | `BQ-02` – Tính chính xác và nhất quán |

Mỗi mã chỉ được sử dụng cho một nội dung trong cùng loại. Khi cập nhật diễn đạt mà không thay đổi bản chất, mã được giữ nguyên; mã đã ngừng sử dụng không được gán lại cho nội dung khác. Các nhóm mã có số thứ tự độc lập, vì vậy `BG-01` và `BR-01` là hai định danh khác nhau.

Mã yêu cầu nghiệp vụ của BRS được phân biệt với mã nghiệp vụ trong Business List. Chẳng hạn, `BR-02` mô tả nhu cầu quản lý tập trung nguồn tiền; nhu cầu này có thể được cụ thể hóa thành `B-ACC-01` (Tạo nguồn tiền), `B-ACC-02` (Theo dõi số dư nguồn tiền) và các nghiệp vụ liên quan khác. Việc liên kết giữa các yêu cầu và nghiệp vụ không bắt buộc là quan hệ một-một.

## 2. Bài toán và nhu cầu nghiệp vụ

### 2.1. Bài toán

Người dùng cá nhân thường gặp các khó khăn:
- Không có cái nhìn thống nhất về tiền đang nắm giữ ở nhiều nguồn.
- Khó theo dõi chính xác thu nhập, chi tiêu, chuyển dịch tiền và lịch sử phát sinh.
- Không nhận biết kịp thời nhóm chi tiêu lớn hoặc khoản chi ngoài kế hoạch.
- Khó xác định mức ngân sách đã sử dụng và phần còn được phép chi.
- Thiếu công cụ theo dõi việc tích lũy cho những mục tiêu cụ thể.
- Dễ bỏ sót các khoản thu chi có tính lặp lại hoặc dự kiến phát sinh.
- Khó đánh giá tình hình tài chính để điều chỉnh hành vi chi tiêu.

### 2.2. Nhu cầu của người dùng

Người dùng cần một không gian quản lý tài chính riêng, có khả năng tập hợp dữ liệu thu chi, phân loại rõ ràng, phản ánh số dư, hỗ trợ lập kế hoạch ngân sách và tiết kiệm, đồng thời cung cấp thông tin tổng hợp dễ hiểu để ra quyết định. Việc ghi nhận dữ liệu cần thuận tiện nhưng vẫn bảo đảm người dùng kiểm soát được thông tin của mình.

### 2.3. Mục tiêu nghiệp vụ

| ID | Mục tiêu | Giá trị mong đợi |
|---|---|---|
| BG-01 | Quản lý tập trung tài chính cá nhân | Người dùng nắm được bức tranh tổng thể về các nguồn tiền và biến động tài chính. |
| BG-02 | Nâng cao khả năng ghi nhận và tra cứu thu chi | Giảm bỏ sót thông tin, tăng khả năng đối chiếu các khoản phát sinh. |
| BG-03 | Kiểm soát chi tiêu theo kế hoạch | Người dùng chủ động điều chỉnh chi tiêu khi ngân sách có nguy cơ vượt mức. |
| BG-04 | Hỗ trợ mục tiêu tích lũy | Người dùng biết mức độ tiến triển và khả năng hoàn thành mục tiêu tiết kiệm. |
| BG-05 | Chủ động với dòng tiền tương lai | Người dùng nhận biết các khoản dự kiến hoặc có tính định kỳ để chuẩn bị nguồn lực. |
| BG-06 | Hỗ trợ đánh giá tình hình tài chính | Thông tin tổng hợp giúp người dùng nhận diện xu hướng thu chi và đưa ra quyết định. |
| BG-07 | Bảo vệ thông tin tài chính cá nhân | Mỗi người dùng kiểm soát dữ liệu riêng và có sự tin tưởng khi sử dụng sản phẩm. |
| BG-08 | Giảm công sức ghi nhận dữ liệu | Người dùng có thể ghi nhận và bổ sung thông tin tài chính thuận tiện, hạn chế thao tác không cần thiết. |



## 3. Các bên liên quan

| Bên liên quan | Vai trò và mối quan tâm |
|---|---|
| Người dùng cá nhân | Chủ thể quản lý dữ liệu tài chính, sử dụng thông tin để lập kế hoạch và kiểm soát chi tiêu. |
| Nhóm thực hiện dự án | Xác định phạm vi, xây dựng giải pháp đáp ứng nhu cầu và duy trì sự nhất quán của sản phẩm. |
| Nhóm kiểm thử, đánh giá | Đánh giá mức độ đáp ứng yêu cầu của phiên bản được đưa vào kiểm thử. |
| Người hướng dẫn/đánh giá đồ án | Đánh giá tính phù hợp của bài toán, phạm vi và kết quả thực hiện. |

## 4. Phạm vi nghiệp vụ

### 4.1. Trong phạm vi phiên bản hiện tại

| ID | Nhóm nghiệp vụ | Phạm vi và nhu cầu được đáp ứng |
|---|---|---|
| SC-01 | Quản lý người dùng | Bảo đảm mỗi cá nhân có không gian dữ liệu riêng và có thể quản lý thông tin cá nhân. |
| SC-02 | Quản lý nguồn tiền | Quản lý các nguồn tiền do cá nhân tự khai báo; nắm được số dư và tình hình phân bổ tiền. |
| SC-03 | Quản lý danh mục | Tổ chức, phân loại các khoản thu nhập và chi tiêu theo mục đích quản lý. |
| SC-04 | Quản lý giao dịch | Ghi nhận, điều chỉnh và tra cứu các khoản thu, chi và chuyển dịch tiền giữa nguồn tiền nội bộ. |
| SC-05 | Quản lý giao dịch tương lai và định kỳ | Theo dõi nghĩa vụ và dòng tiền dự kiến, hạn chế bỏ sót khoản phát sinh có tính lặp lại. |
| SC-06 | Quản lý ngân sách | Lập kế hoạch và theo dõi mức sử dụng ngân sách để kiểm soát chi tiêu. |
| SC-07 | Quản lý mục tiêu tiết kiệm | Lập kế hoạch tích lũy và theo dõi tiến độ đạt mục tiêu tài chính. |
| SC-08 | Thống kê, báo cáo tài chính | Tổng hợp tình hình thu chi, nguồn tiền, dòng tiền và tiến độ thực hiện kế hoạch tài chính. |

Các nhóm nghiệp vụ thuộc phạm vi hiện tại được cụ thể hóa trong Business List.

### 4.2. Ngoài phạm vi phiên bản hiện tại và định hướng mở rộng

| ID | Nội dung | Phân loại | Ranh giới nghiệp vụ |
|---|---|---|---|
| EX-01 | Đồng bộ tự động số dư tài khoản ngân hàng | **Định hướng mở rộng — Không** | Hiện tại người dùng tự khai báo nguồn tiền; chưa kết nối ngân hàng để lấy số dư thực tế. |
| EX-02 | Đồng bộ tự động lịch sử giao dịch ngân hàng | **Định hướng mở rộng — Không** | Chưa tự nhận dữ liệu phát sinh từ tài khoản ngân hàng của người dùng. |
| EX-03 | Chuyển tiền ngân hàng, thanh toán hoặc thực hiện giao dịch tài chính thật | **Ngoài phạm vi — Không** | FinMate ghi nhận và quản lý thông tin, không trực tiếp luân chuyển tiền thực. |
| EX-04 | Hoạt động đầu tư và đặt lệnh giao dịch tài sản | **Ngoài phạm vi — Không** | Không thuộc mục tiêu của công cụ quản lý chi tiêu cá nhân giai đoạn hiện tại. |

**Phân biệt quan trọng:** Việc người dùng tự tạo một nguồn tiền mang tên ngân hàng trong FinMate **không đồng nghĩa** sản phẩm có tích hợp hoặc đồng bộ với ngân hàng.



### 4.3. Giả định và phụ thuộc nghiệp vụ

- Người dùng chủ động khai báo và duy trì dữ liệu tài chính của mình.
- Độ hữu ích của số dư và báo cáo phụ thuộc vào tính đầy đủ, chính xác của dữ liệu được ghi nhận.
- Mỗi khoản biến động cần được hiểu nhất quán về bản chất thu nhập, chi tiêu, chuyển dịch tiền hay khoản dự kiến.
- Khi cân nhắc mở rộng sang kết nối ngân hàng, dự án cần làm rõ nguồn cung cấp dữ liệu, quyền truy cập, bảo mật và tính khả thi trước khi đưa vào phạm vi triển khai.

## 5. Yêu cầu nghiệp vụ cấp cao

| ID | Yêu cầu nghiệp vụ | Giá trị nghiệp vụ | Phạm vi |
|---|---|---|---|
| BR-01 | Cá nhân cần có không gian quản lý thông tin tài chính riêng và kiểm soát quyền tiếp cận dữ liệu của mình. | Bảo vệ quyền riêng tư và tạo sự tin cậy. | Có |
| BR-02 | Cá nhân cần có thông tin tập trung về các nguồn tiền đang sở hữu hoặc quản lý. | Nắm được tài sản tiền tệ và khả năng sử dụng tiền. | Có |
| BR-03 | Cá nhân cần phản ánh được các khoản thu nhập, chi tiêu và sự dịch chuyển tiền giữa những nguồn tiền của mình. | Theo dõi biến động tài chính đúng bản chất. | Có |
| BR-04 | Cá nhân cần tổ chức dữ liệu thu chi thành các nhóm có ý nghĩa để quan sát thói quen tài chính. | Nhận diện cơ cấu thu chi và điểm cần điều chỉnh. | Có |
| BR-05 | Cá nhân cần tra cứu và điều chỉnh thông tin đã ghi nhận khi phát hiện sai sót hoặc thay đổi thực tế. | Bảo đảm dữ liệu phục vụ quản lý luôn có thể đối chiếu. | Có |
| BR-06 | Cá nhân cần nhận diện các nghĩa vụ và dòng tiền dự kiến, đặc biệt với các khoản lặp lại. | Chủ động chuẩn bị tiền và hạn chế bỏ sót. | Có |
| BR-07 | Cá nhân cần lập kế hoạch chi tiêu và đánh giá mức độ tuân thủ kế hoạch theo thời gian. | Kiểm soát ngân sách, hạn chế chi vượt khả năng. | Có |
| BR-08 | Cá nhân cần lập kế hoạch tích lũy cho mục tiêu tương lai và biết mức độ hoàn thành. | Chủ động điều chỉnh tốc độ tiết kiệm. | Có |
| BR-09 | Cá nhân cần có thông tin tổng hợp về thu chi, dòng tiền và tình hình thực hiện kế hoạch. | Hỗ trợ quyết định tài chính dựa trên dữ liệu. | Có |
| BR-10 | Cá nhân cần quá trình ghi nhận dữ liệu dễ hiểu, thuận tiện và có thể kiểm soát nội dung trước khi sử dụng. | Giảm công sức, hạn chế nhầm lẫn. | Có |
| BR-11 | Trong giai đoạn phát triển tiếp theo, cá nhân có nhu cầu giảm nhập liệu thủ công bằng việc tự động cập nhật số dư ngân hàng. | Nâng cao mức độ cập nhật của thông tin nguồn tiền. | **Không — mở rộng** |
| BR-12 | Trong giai đoạn phát triển tiếp theo, cá nhân có nhu cầu tự động tiếp nhận lịch sử giao dịch từ ngân hàng. | Giảm bỏ sót giao dịch và công sức nhập tay. | **Không — mở rộng** |

**Nguyên tắc phạm vi:** “Có” nghĩa là yêu cầu nghiệp vụ thuộc phiên bản hiện tại; không xác nhận rằng phần mềm đã triển khai hoàn chỉnh hoặc kiểm thử đạt. “Không — mở rộng” nghĩa là ghi nhận nhu cầu tương lai, không bắt buộc hiện thực trong phiên bản này.

## 6. Các nguyên tắc chất lượng nghiệp vụ

| ID | Nguyên tắc | Ý nghĩa đối với người dùng |
|---|---|---|
| BQ-01 | Riêng tư và bảo vệ dữ liệu | Thông tin tài chính của cá nhân không được hiển thị hoặc sử dụng trái quyền. |
| BQ-02 | Tính chính xác và nhất quán | Số dư, tổng thu chi và các báo cáo phản ánh nhất quán cùng một dữ liệu nền. |
| BQ-03 | Phân biệt bản chất dòng tiền | Chuyển tiền nội bộ không làm tăng thu nhập hay chi tiêu tổng thể một cách sai lệch. |
| BQ-04 | Phân biệt dữ liệu thực tế và dự kiến | Kế hoạch, khoản đến hạn và giao dịch đã xảy ra phải được hiểu khác nhau. |
| BQ-05 | Khả năng điều chỉnh và đối chiếu | Người dùng có thể xử lý dữ liệu sai và hiểu được tác động của việc thay đổi. |
| BQ-06 | Dễ tiếp cận, dễ sử dụng | Người dùng phổ thông không cần kiến thức chuyên môn vẫn có thể quản lý tài chính. |
| BQ-07 | Thông tin hữu ích và kịp thời | Báo cáo và cảnh báo đủ rõ ràng để hỗ trợ hành động, không gây hiểu nhầm. |

Ngưỡng hiệu năng, quy tắc xác thực, định dạng dữ liệu, xử lý ngoại lệ và các tiêu chí đo lường cụ thể được làm rõ trong **Requirements/SRS, Business Rules, Data Constraints và Test Plan**.

## 7. Giá trị kỳ vọng và tiêu chí đánh giá cấp nghiệp vụ

| Mục tiêu | Dấu hiệu cho thấy nhu cầu được đáp ứng |
|---|---|
| Quản lý tập trung | Người dùng có thể tổng hợp thông tin nguồn tiền và biến động vào cùng một nơi. |
| Theo dõi thu chi | Người dùng có thể xem và đối chiếu các khoản đã ghi nhận theo ngữ cảnh phù hợp. |
| Kiểm soát ngân sách | Người dùng nhận biết mức sử dụng so với kế hoạch và xác định nhóm chi cần điều chỉnh. |
| Tiết kiệm có mục tiêu | Người dùng hiểu được tiến độ và phần giá trị còn cần tích lũy. |
| Chủ động với khoản định kỳ | Người dùng nhận biết những khoản dự kiến phát sinh và có thể chuẩn bị trước. |
| Hỗ trợ ra quyết định | Người dùng có thông tin tổng hợp dễ hiểu về tình hình tài chính và xu hướng thu chi. |

Các tiêu chí được xác định ở mức định tính và là cơ sở để xác lập các chỉ số đánh giá chi tiết trong quá trình triển khai dự án.

## 8. Quan hệ với các tài liệu tiếp theo

- **Business List:** Cụ thể hóa các nhóm nghiệp vụ thuộc phạm vi và xác định những nghiệp vụ người dùng/hệ thống thực hiện.
- **Requirements/SRS:** Chuyển nhu cầu nghiệp vụ thành yêu cầu phần mềm rõ ràng, có thể kiểm chứng.
- **Function List:** Phân rã chức năng từ yêu cầu, liên kết với nghiệp vụ và đánh dấu phạm vi triển khai Có/Không.
- **Business Rules / Data Constraints:** Làm rõ các điều kiện, ràng buộc và quy tắc nghiệp vụ.
- **Test Plan / Test Cases / Traceability Matrix:** Chọn nội dung cần kiểm thử, thiết kế tình huống và truy vết từ yêu cầu đến bằng chứng kiểm thử.

---

**Kết luận:** BRS xác định nhu cầu cốt lõi của FinMate là hỗ trợ cá nhân quản lý nguồn tiền, theo dõi thu chi, lập ngân sách, tiết kiệm và ra quyết định trên cơ sở dữ liệu tài chính. **Tự động đồng bộ tài khoản ngân hàng là định hướng mở rộng, chưa thuộc phạm vi phiên bản hiện tại.** Tài liệu ghi nhận phạm vi và yêu cầu nghiệp vụ cấp cao, làm căn cứ đối chiếu Business List và phát triển yêu cầu phần mềm.


## Phụ lục — Đối chiếu phạm vi v0.06 (22/12/2026)

FinMate đáp ứng nhu cầu ghi nhận giao dịch thuận tiện, hỗ trợ người dùng cung cấp hình ảnh giao dịch, tiếp nhận thông tin được đề xuất và xác nhận trước khi lưu. Hệ thống hỗ trợ theo dõi ngân sách trong quan hệ với mục tiêu tiết kiệm; đánh giá mức độ khả thi của kế hoạch tích lũy; dự kiến thu chi theo chu kỳ.

Liên kết ngân hàng, đồng bộ số dư và đồng bộ giao dịch ngân hàng là định hướng mở rộng, chưa nằm trong phạm vi triển khai phiên bản này. Các phương thức truy cập tài khoản bổ sung được xem xét theo nguồn lực, thời gian và điều kiện khả thi. Đối chiếu chi tiết tại [Function List v0.06](02-function-list.md).
