# Quản lý baseline và lịch sử kiểm thử FinMate

Tham chiếu [Giới thiệu hệ thống được kiểm thử](00a-system-overview.md) để đối chiếu nguồn gốc, phiên bản, thành phần và quy trình nghiệp vụ.


Quyết định phạm vi ngày 25/12/2026. Áp dụng cho mọi phiên thiết kế và thực thi. [Test Plan](10-test-plan.md) · [Test Cases](11-test-cases.md) · [ST](11b-system-test-cases.md) · [Defect](13-defect-report.md).

## 1. Phiên bản kiểm thử

| Mã | Phiên bản | Mã nguồn cơ sở | Trạng thái |
|---|---|---|---|
| BL-01 | V1 | feature; mốc tham chiếu fbc98e78f0f35935d60596e8051456f697c251f5 | ST đã đóng đợt thực thi; UT/IT theo evidence từng nhóm |
| BL-02 | V2 | BL-01 tích hợp thay đổi frontend (mốc tham chiếu ed61ce1e45bb9494c0bd0807051466da09745c86), giữ backend AI | Có mốc tích hợp tham khảo PR #5; SHA từng run theo evidence |
| BL-03 | V2.1 | V2 sau sửa defect | bb494b41; run 52214152187, phạm vi chọn lọc |

Mốc tham chiếu không thay thế SHA thực tế từng lần chạy. Xác minh source SHA, test commit SHA và phiên bản đặc tả từ evidence; nếu thiếu ghi chưa xác minh, không suy diễn. V1/V2 là nhãn kiểm thử, không phải bản phát hành production. Không merge vào feature/frontend/main hoặc triển khai production. ST V1 trên testing/system; tích hợp V2 trên testing/v2 sau kiểm tra CI/CD, xung đột và cấu hình test.

## 2. Phạm vi thực thi

| Bộ kiểm thử | BL-01 | BL-02 |
|---|---|---|
| Google Auth BE | Thực thi chính | Hồi quy theo ảnh hưởng |
| Google Auth FE | Hoãn sang BL-02 | Kiểm thử chức năng |
| AI BE (kể cả AIQ và tích hợp dịch vụ scan) | Hoãn sang BL-02 | Kiểm thử chức năng |
| AI FE | Hoãn sang BL-02 | Kiểm thử chức năng |
| UT/IT BE và FE còn lại | Thực thi chính | Hồi quy theo ảnh hưởng |
| ST | Thực thi nghiệp vụ V1 sau gate | Hồi quy theo ảnh hưởng; kiểm thử lần đầu phần mới |
| SEC/PER và NFR khác | Theo kế hoạch và phạm vi áp dụng | Theo ảnh hưởng và kế hoạch |

Hoãn thực thi không loại bỏ yêu cầu, điều kiện, TC hoặc coverage thiết kế. TC chưa chạy thuộc phạm vi hoãn ghi NOT RUN, lý do Deferred to BL-02; không ghi FAIL/BLOCKED chỉ vì hoãn. Nếu đã chạy, bảo toàn kết quả và evidence lịch sử, không đổi thành NOT RUN. Google BE vẫn thuộc BL-01. Không gọi dịch vụ AI thật trên BL-01; BL-02 chọn ca đại diện, kiểm soát chi phí, dùng fixture và tiêu chí AIQ đã duyệt.

## 3. Lịch sử thực thi và truy vết

Mỗi lần chạy lưu: Run ID, TC ID gốc, baseline, source SHA, test SHA, revision đặc tả/TC, môi trường, thời gian, mục đích (ban đầu/chức năng mới/hồi quy/retest), kết quả, evidence, defect/QA ID nếu có. Thiếu dữ liệu lịch sử ghi chưa xác minh. Không ghi đè lần chạy cũ; không tạo ID TC mới chỉ vì đổi baseline. RTM giữ liên kết yêu cầu–condition–TC và tham chiếu kết quả theo baseline. Defect giữ phiên bản phát hiện, lịch sử tái hiện/retest, phiên bản sửa nếu có; không tạo trùng defect. Không suy ra PASS V2 từ V1. Báo cáo số TC thiết kế, chọn, thực thi, PASS/FAIL/BLOCKED/NOT RUN theo baseline; không cộng trùng TC hồi quy vào tổng TC duy nhất.

## 4. Cổng chuyển BL-02

Chốt kết quả V1; kiểm tra workflow và cô lập môi trường; tích hợp trên nhánh test; xác nhận SHA, build, API test, DB test và smoke; phân tích diff theo FR/BR/DC/condition/TC; chọn hồi quy Core + Risk-based + Extended, ghi lý do không chọn. Kiểm thử chức năng mới phân biệt với hồi quy chức năng cũ; retest defect phân biệt với hồi quy. ST chỉ thực thi sau khi baseline và môi trường được xác nhận. Không sửa expected/đặc tả để phù hợp code. Chưa có kết quả BL-02.


## 5. Trình bày bảng và quản lý revision

Bảng TC giữ một mã chính, thêm KQ V1, Phương án V2, KQ V2. Trạng thái cũ được bảo toàn; chưa tổng hợp hoặc chờ đối soát không phải kết quả. KQ V1 hiện có cần xác minh SHA thực tế. NOT RUN — Deferred to BL-02 là lý do hoãn; BLOCKED chỉ khi trở ngại ngăn thực thi ca đã chọn. N/A và Not Selected không tính vào số ca đã chạy. V2 chưa chạy, chưa chọn hồi quy chính thức.

| Phương án V2 | Xử lý |
|---|---|
| Tái sử dụng | Giữ TC và thiết kế |
| Điều chỉnh | Giữ TC nếu mục tiêu không đổi; lưu revision V1 và V2, lý do |
| Kiểm thử lần đầu | Google FE, AI BE/FE hoặc TC chưa chạy |
| Không chọn | Ghi lý do và rủi ro |
| Thiết kế mới | Cấp mã mới khi có mục tiêu/tình huống mới |

XML và metadata giữ minh chứng mỗi lần chạy riêng; bảng TC hiển thị kết quả đã đối soát theo phiên bản, liên kết evidence và defect. Không bắt buộc bảng Execution Log riêng. Regression ghi TC gốc, thay đổi, FR/BR/DC ảnh hưởng, lý do chọn, revision, kết quả V2. Không nhân bản RTM/defect. Tổng hợp riêng số chọn, PASS, FAIL, BLOCKED, NOT RUN; tỷ lệ PASS = PASS/(PASS+FAIL), báo riêng mức hoàn thành.


## Cập nhật nhánh V2 (26/12/2026)
Nhánh testing/v2 đã tạo để chuẩn bị, thay cho dự kiến testing/system làm nhánh chung. Chưa tích hợp BL-02. Xem [quy trình V2](10c-v2-testing-workflow.md). Giữ các nhánh V1 theo nhóm chức năng.

## Quyết định ST V1 — 26/12/2026
Thực thi ST V1 trước, sau gate môi trường và fixture; Google FE và AI hoãn BL-02. ST V2 từng được đề xuất; không bố trí riêng theo phạm vi hiện tại. Không suy PASS từ demo UT FE.


### Quy tắc lưu kết quả thực thi và minh chứng chung
Áp dụng [10d-execution-log-rules.md](10d-execution-log-rules.md): XML gốc theo Run ID là minh chứng tự động chính; bảng TC lưu verdict chính thức, metadata dùng chung theo run. Không bắt buộc bảng Execution Log riêng; giữ lịch sử cũ, không ghi đè minh chứng, không suy PASS từ thiếu đối chứng.

### ST V1 — thiết bị Android thật (27/12/2026)
TXN chạy Samsung Galaxy S7 Edge SM-G935F, Android 8.0 API26 ARM64 qua USB; adb reverse tcp:8000 tcp:8000; API http://127.0.0.1:8000/api/v1. Emulator vẫn dùng 10.0.2.2. Runner testing/system tham chiếu a36061a; metadata SHA thực tế chưa cung cấp. 10 ca chọn, 9 PASS/1 FAIL DEF-TXN-002; xem 11b. Không reset DB; DB finmate_test dự kiến, chưa xác minh metadata. Lỗi kết nối setup đã vượt qua khi retest; nguyên nhân chưa xác minh. V2 chưa chạy.

### Lưu trữ minh chứng và định danh môi trường ST
Áp dụng 10d mục 6: raw evidence lưu local và sao lưu Drive, Git lưu chỉ mục; không bắt buộc commit XML. ENV-ST-V1-USB là biến thể thiết bị thật của ST V1 local, không phải baseline mới. Ghi nhận thiết bị và URL theo từng run; không thay đổi expected hoặc kết quả V1 khi chuyển thiết bị. Backup và metadata TXN chưa xác nhận.

Sao lưu Drive tập trung cuối mỗi đợt V1/V2 theo quyết định người kiểm thử; không là điều kiện đóng từng nhóm. Giữ raw local và chỉ mục Git trong quá trình thực thi.

### ST-BUD V1 — kết thúc 27/12/2026
ENV-ST-V1-USB; viewport 360x640 xác nhận trong XML. 10/16 thực thi: 7 PASS, 2 FAIL, 1 PARTIAL; 6 Not Selected. DEF-BUD-005/006 Open. 015 API PASS, UI chưa xác minh; không chạy lại V1. Metadata SHA/DB và backup Drive chưa xác minh; sao lưu cuối baseline. Run IDs tại 11b; V2 chưa chạy.

### ST REC V1 — thực thi kết hợp CI và USB 27/12/2026
CI #10/#11: runner Ubuntu, PostgreSQL 18 riêng từng job, PHP 8.2 development server 4 workers, Android API35 x86_64 Pixel 6 profile, API 10.0.2.2:8000/api/v1; ST_DEMO=false. 004/006/007/008 script PASS; 003/005 ERROR CI, retest USB PASS. USB XML và run IDs tại 11b; SHA local, DB metadata và backup chưa xác minh. CI artifacts retention 30 ngày. Không xác nhận nguyên nhân gốc lỗi CI. 5 PASS đầy đủ, 1 PARTIAL thiết kế, 18 Not Selected; đóng thực thi phạm vi đã chọn, giữ rủi ro chưa kiểm chứng.

## Quyết định chuẩn hóa phạm vi — 28/12/2026
Áp dụng thay cho các đề xuất hồi quy V1 → V2 và ST V2 ở các mục lịch sử phía trên. BL-01 (V1): UT/IT/ST chức năng cơ bản, Google BE đã thuộc phạm vi V1; ST V1 đã đóng đợt thực thi theo 11b, không đồng nghĩa nghiệm thu. BL-02 (V2): Google FE và AI là phạm vi chức năng nâng cao; AIQ giữ nhãn IT gốc, bảo mật và hiệu năng theo evidence riêng. Không mặc định tất cả Google/AI IT đã chạy. Không bố trí đợt hồi quy nâng cấp riêng V1 → V2 trong phạm vi hiện tại; rủi ro ảnh hưởng chức năng cũ chưa được chứng minh đầy đủ, ghi giới hạn báo cáo. BL-03 (V2.1, nhãn kiểm thử dự kiến): V2 sau sửa defect; nhóm phụ trách gom script/sửa lỗi/thực thi hồi quy, chưa xác nhận nhánh, SHA, defect hoặc kết quả. Tái hiện trên V2, lấy đối chứng TC liên quan trước sửa, retest và regression sau sửa; phạm vi cuối theo diff, evidence và yêu cầu giảng viên. Không sửa lịch sử V1/V2, không suy PASS, không tạo mã TC trùng. Mốc tích hợp tham khảo PR #5 ab7fa3a654b6e4424af4c41008161dc21feae782 không mặc định là SHA chạy thực tế của nhóm. Kế hoạch có thể cập nhật nếu giảng viên yêu cầu hồi quy toàn bộ.

## Baseline hồi quy chọn lọc đã xác minh — 28/12/2026
| Baseline | Nhánh / SHA thực thi | Evidence |
|---|---|---|
| BL-02 V2 trước sửa | testing/regression-defect-fix / 4c05d527d6d851bbfd7e76bbdf1e71f0934aca94 | [Run 52213187697](https://github.com/mpiceus/finmate/actions/runs/52213187697), 12 PASS/3 FAIL |
| BL-03 V2.1 sau sửa | testing/regression-defect-fix / bb494b41a66e3589d0f58e33a92b32792c8360a1 | [Run 52214152187](https://github.com/mpiceus/finmate/actions/runs/52214152187), 15 PASS |
Hai SHA là baseline riêng của đợt hồi quy AUT/BUD, không thay thế baseline của AIQ, hiệu năng, bảo mật hoặc ST V1. Cùng môi trường GitHub Actions, PHP 8.2.37, PHPUnit 11.5.57, PostgreSQL 18 test DB; không Render. BL-03 đã xác minh trong phạm vi chọn lọc, chưa merge/deploy. Thay thế trạng thái chưa nhận SHA/evidence của BL-03 tại phần lịch sử. Chi tiết [15-regression-testing.md](15-regression-testing.md).
