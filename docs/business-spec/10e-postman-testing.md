# Kiểm thử REST API bằng Postman/Newman

Áp dụng [Test Plan](10-test-plan.md), [TC](11-test-cases.md), [baseline](10b-test-baselines.md), [quy tắc minh chứng](10d-execution-log-rules.md).

## Mục tiêu và kiến trúc
Postman/Newman gửi HTTP thật tới Laravel REST API, qua routing, middleware, xác thực, validation, controller, service và database. Không cần Flutter. Đây là phương thức thực thi bổ sung cho IT, không phải mức kiểm thử độc lập. Tái sử dụng TC gốc; không cộng trùng số TC. Assertion DB hoặc mock không được suy ra từ response HTTP.

## Môi trường
Nhánh testing/api xuất phát từ mốc BL-01 fbc98e78f0f35935d60596e8051456f697c251f5. Xác minh SHA backend thực tế trước mỗi run. Chỉ dùng backend local và DB kiểm thử. Tài khoản API riêng với ST; ưu tiên instance, DB và port riêng nếu có reset, scheduler hoặc thay đổi thời gian. Không gọi production, không migrate fresh trên DB dùng chung. AI hoãn BL-02 theo baseline hiện hành.

## Lựa chọn AUT ban đầu
| TC gốc | Request | Expected HTTP | Giới hạn đối chứng | Trạng thái Postman |
|---|---|---|---|---|
| TC-IT-AUT-001 | POST auth/register | 201, user và token | Kiểm tra provisioning qua API nếu có; không chứng minh số bản ghi DB | PARTIAL |
| TC-IT-AUT-006 | POST auth/register với full_name số 123 | 422 full_name | Không chứng minh DB không đổi | FAIL – DEF-AUT-001 |
| TC-IT-AUT-016 | POST auth/login | 200, token đúng user | Kiểm tra token qua GET me | PASS |
| TC-IT-AUT-017 | POST auth/login sai mật khẩu | 401 | Không chứng minh số token DB | PARTIAL |
| TC-IT-AUT-020 | GET users/me và auth/me | 200, chỉ dữ liệu A | Cần fixture B để đối chứng | PASS |
| TC-IT-AUT-028 | POST auth/logout rồi GET users/me với token cũ | 204 rồi 401 | Không chứng minh xóa vật lý token DB | PARTIAL |

Danh sách ban đầu, không phải giới hạn số lượng. Các module còn lại lựa chọn theo Core + Risk-based + Extended, ghi lý do không chọn. Không thay đổi expected hoặc kết quả PHPUnit hiện có.

## Minh chứng
Mỗi run lưu XML gốc, metadata Run ID, baseline, source SHA, test SHA, revision đặc tả, môi trường, thời gian. JSON nếu xuất phải che token, mật khẩu và dữ liệu nhạy cảm. Ảnh báo cáo cho ca quan trọng/FAIL/BLOCKED theo quy tắc chung. Không commit secret. Đối chiếu DEF-ID trước khi lập lỗi mới; phân biệt lỗi fixture, HTTP transport và sản phẩm. Kết quả Postman chưa chạy không được ghi PASS. Không ghi đè kết quả UT/IT/ST.

## Kết quả AUT – 27/12/2026

Run ID: AUT-V1-20261227-091959-960-1574e382. Local Newman 6.2.3; 09:19:59–09:20:27 UTC+7; API 127.0.0.1:8000. Source checkout a36061a; test c039936. Hai checkout sạch; chưa xác minh tiến trình server thuộc checkout này.

12 request gồm setup/teardown; 20 assertion, 18 đạt, 2 fail cùng TC-IT-AUT-006 (201 thay vì 422). Tái hiện DEF-AUT-001, không tạo bug mới. Hai TC PASS đầy đủ phạm vi HTTP, ba TC PARTIAL do chưa đối chứng DB, một TC FAIL. Không cộng trùng TC IT. Exit code 1. XML và metadata lưu local tại D:/finmate-evidence/V1/API/AUT/AUT-V1-20261227-091959-960-1574e382/. Chưa xác nhận ảnh minh chứng hoặc bản XML trên Git. Chỉ thực thi local, không dùng GitHub Actions. Không cần chạy lại chỉ để cập nhật tài liệu.

## ACC – thiết kế và kết quả 27/12/2026

Run ID ACC-V1-20261227-092732-446-01bb328d; BL-01; Newman 6.2.3 local; source a36061ab915dfc01edc7b09d64243c3a583027ae; test 4847cb6446585b855b7ed75e8bff282b24dfd6e6; spec bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad; 09:27:32–09:28:07 UTC+7. Checkout sạch, server checkout chưa xác minh. Fixture A/B riêng, không reset DB.

| TC-IT-ACC | Expected | Actual | Phạm vi |
|---|---|---|---|
| 003 | 201 REGULAR | 201, đúng loại và số dư 1000 | PARTIAL |
| 004 | 201 SAVINGS | 201, đúng loại | PARTIAL |
| 012 | 422 tên kiểu số | 422 | PARTIAL |
| 025 | 201, giữ số 0 đầu | POST 201, GET giữ 001234 | PARTIAL |
| 026 | 409 trùng cặp | 409 | PARTIAL |
| 038 | 422 số dư âm | 422 | PARTIAL |
| 043 | 422 current_balance | 422 | PARTIAL |
| 061 | 200, lưu tên | 200, response đúng tên | PARTIAL |
| 062 | 200, current=1500 | 200, current=1500 | PARTIAL |
| 146 | 404 đọc ID B | 404 | PASS HTTP |
| 147 | 404, B không đổi | 404, GET B tên không đổi | PARTIAL |

17 request, 26 assertion đạt, 0 fail; exit 0. PARTIAL không phải lỗi: chưa đối chứng đầy đủ DB hoặc toàn bộ trạng thái B. Không tạo bug mới. Không chọn ACC-001 vì ưu tiên phân quyền 146/147; các biến thể biên và giao dịch còn lại giữ trong IT, không cộng trùng. XML và metadata đối chiếu từ local D:/finmate-evidence/V1/API/ACC/ACC-V1-20261227-092732-446-01bb328d/. Chưa xác nhận ảnh hoặc đồng bộ XML lên Git.

## CAT – thiết kế Postman V1

TC-IT-CAT-002, 009, 012, 013, 029, 032, 033, 042, 086, 092, 093: NOT RUN. Kiểm tra bộ mặc định A/B, kiểu tên, tạo thu/chi, need của thu, quan hệ cha con và khác chủ, chu trình, đổi loại, sửa tên/icon và DELETE rồi GET INACTIVE. 19 request gồm fixture và teardown. Không chọn các ca nghi vấn CAT-01/02 chưa thống nhất quy tắc, các biến thể khác giữ trong IT. Chỉ kết luận phạm vi HTTP, không suy ra DB. Collection bc4eeeb, runner 0022f5f; chạy local -Module CAT.

### CAT – kết quả 27/12/2026

Run CAT-V1-20261227-093622-868-e6834df4; BL-01; Newman 6.2.3 local; source 95968d86a67ec4efbc5a8e410f40cc35454a7c73; test 0022f5f00369cf82a7a8baaedd1140c0283bee1e; metadata spec bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad (runner chưa cập nhật revision CAT); checkout sạch, preflight backend V1 đạt, server checkout chưa xác minh. 09:36:22–09:37:11 UTC+7. 19 request, 30 assertion đạt, 0 fail, exit 0, tổng thời gian request XML 24.482s.

| TC-IT-CAT | Actual | Phạm vi |
|---|---|---|
| 002 | Hai bộ 57 danh mục, đủ thu chi, ID không giao nhau | PARTIAL (không kiểm tra trực tiếp chủ sở hữu DB) |
| 009 | 422 | PARTIAL |
| 012 | 201, INCOME, need null | PARTIAL |
| 013 | 201, EXPENSE, parent null | PARTIAL |
| 029 | 422 | PARTIAL |
| 032 | 201, đúng ID cha | PARTIAL |
| 033 | 422 | PARTIAL |
| 042 | 422 | PARTIAL |
| 086 | 422 | PARTIAL |
| 092 | 200, GET xác nhận tên và icon | PASS HTTP |
| 093 | 204, GET 200 cùng ID INACTIVE | PASS HTTP |

Không có lỗi chức năng mới trong assertion. Các ca PARTIAL chưa đối chứng đầy đủ DB/trạng thái sau từ chối. Quan sát thời gian CAT-042 6.040s, CAT-086 4.115s; chưa đủ căn cứ kết luận defect hiệu năng, không tạo DEF. XML và metadata đã đối chiếu từ local D:/finmate-evidence/V1/API/CAT/CAT-V1-20261227-093622-868-e6834df4/. Chưa xác nhận ảnh hoặc đồng bộ XML lên Git.

## TXN – thiết kế Postman V1

11 TC gốc: TC-IT-TXN-001,002,003,007,008,016,037,051,055,078,144; NOT RUN. Hai luồng đối chứng DEF-TXN-001 (PATCH null note/location rồi GET), DEF-TXN-002 (đổi nguồn chi rồi GET số dư nguồn cũ/mới), không cộng thành TC mới hoặc đóng defect FE. 39 HTTP request gồm setup/teardown. Fixture riêng thu/chi/chuyển, số dư ban đầu 1 triệu và đích 500 nghìn. GET đối chứng số dư; sau sửa chuyển 300 nghìn khôi phục 200 nghìn trước TC-051 để giữ expected gốc. Ngày giao dịch lấy giờ local runner trừ 60 giây (ISO UTC), không đổi đồng hồ. Không kiểm thử concurrency hoặc đến hạn trong bộ này; không reset DB. Negative status chưa đủ chứng minh không đổi DB; đánh dấu PARTIAL khi cần. TC-003 expected tổng 1700000 trong bảng TC không nhất quán với A=800000 B=700000; script kiểm hai số dư riêng, không tự sửa đặc tả hoặc kết luận PASS toàn TC. Collection 2081210, runner 4d5ac2c. Chạy local -Module TXN.

### TXN – kết quả 27/12/2026
Run TXN-V1-20261227-094908-729-5ea10ff5; BL-01; Newman 6.2.3 local; source 95968d86a67ec4efbc5a8e410f40cc35454a7c73; test 4d5ac2cc8897b2f200a25b00c8f9a931e627e0ce; metadata spec bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad (revision cũ); checkout sạch, server checkout chưa xác minh. 09:49:08–09:50:29 UTC+7. 39 request, 69/69 assertion đạt, exit 0, XML time 35.195s. 11 TC đạt assertion HTTP, không đồng nghĩa PASS toàn bộ expected DB. 001/002 số dư 1200000/800000; 003 A800000 B700000 (expected tổng mâu thuẫn, PARTIAL); 007 409 số dư 1000000; 008/016/078 422; 037 A700000 B800000; 051 204 A1000000 B500000; 055 409; 144 404 (PASS HTTP). Các TC còn lại PARTIAL do chưa kiểm toàn bộ expected/trạng thái DB. DEF-TXN-001 PATCH null và GET null đạt; DEF-TXN-002 đổi nguồn và GET cũ 1000000 mới 300000 đạt. Giữ hai defect FE Open, không tạo defect mới. XML/metadata local D:/finmate-evidence/V1/API/TXN/TXN-V1-20261227-094908-729-5ea10ff5/; chưa xác nhận ảnh hoặc XML trên Git.

## REC – thiết kế Postman V1

11 TC: TC-IT-REC-012,013,022,039,151,230,266,278,270,251,253; NOT RUN. 33 request gồm setup/teardown. Tạo A/B riêng, nguồn A 1000000, lịch MONTHLY chi 100000 bắt đầu ngày hiện tại UTC+7; lấy kỳ DUE từ API (không đổi đồng hồ, không gọi scheduler toàn hệ thống). Kiểm tra không phát sinh giao dịch khi tạo lịch; skip/reopen, confirm, confirm lại cùng ID và một COMPLETED, skip confirmed 409, hủy transaction và kỳ PENDING, confirm lại ID mới, lịch sử một CANCELLED một COMPLETED. Đối chứng số dư qua GET. Không chạy đồng thời hoặc forecast chuyên biệt, DEF-REC-001/002 giữ Open. Không reset DB; lịch fixture còn tồn tại. Giới hạn: ngày động giả định timezone nghiệp vụ UTC+7; chưa thực thi, không suy ra PASS toàn DB. Collection 067727a, runner 774d886. Chạy local -Module REC.

### REC – kết quả 27/12/2026
Run REC-V1-20261227-100704-355-e16ef569; BL-01; Newman 6.2.3 local; source 94d4ba6e3f0a1dfa67160a0d74b06ff464024f5e; test 774d8862ae8506e2cc8faa06f8d23055e8bd410e; spec metadata bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad (revision cũ); checkout sạch, server checkout chưa xác minh. 10:07:04–10:08:08 UTC+7; 33 request, 62/62 assertion đạt, exit 0, XML time 24.834s. 11/11 TC đạt assertion HTTP. 012/013/022/039 PARTIAL (chưa kiểm toàn bộ số lượng lịch/kỳ và DB); 151 PARTIAL (chưa kiểm riêng count ngay sau confirm); 266/278 PARTIAL (chưa kiểm count giao dịch riêng sau từng bước); 230/270/251/253 PASS phạm vi HTTP (không khẳng định kiểm trực tiếp DB). Số dư 1000000 khi tạo/skip/reopen, 900000 confirm và confirm lại, 1000000 sau cancel, 900000 reconfirm; ID mới và lịch sử 1 COMPLETED + 1 CANCELLED. Không phát hiện defect mới; DEF-REC-001/002 giữ Open, không kiểm điều kiện chuyên biệt. XML/metadata local D:/finmate-evidence/V1/API/REC/REC-V1-20261227-100704-355-e16ef569/; chưa xác nhận ảnh hoặc XML trên Git. Không cần rerun hiện tại.

## BUD – thiết kế Postman V1
10 TC-IT-BUD-010,048,052,053,054,062,065,068,069,071; NOT RUN. 54 HTTP request gồm fixture, readback, teardown và 2 diagnostic ngày sai/overlap; đối chiếu ID summary và số liệu sau TXN. Fixture A/B riêng, hai nguồn A và một nguồn B, mỗi nguồn 10 triệu; budget 5 triệu, start hôm nay-5, end hôm nay+9 UTC+7, threshold 80, không goal; giao dịch ngoài kỳ hôm nay-6. Kiểm spent, remaining, usage, warning, remaining days=10, allocation=0, remaining effective và daily capacity. 053 dùng kỳ riêng không chồng lấn; 054 PATCH budget chính, expected 422 không đổi. 048 dùng số dư thực tế trước/sau thay vì fixture số dư cố định 8 triệu do tái sử dụng luồng, chỉ kiểm một giao dịch còn tồn tại; PARTIAL. Không xác minh DB trực tiếp, không chạy đồng thời; diagnostic overlap tuần tự không đóng DEF-BUD-003. Không reset DB. Collection 08335a1, runner 0c77630; chạy local -Module BUD. Chưa thực thi.

### BUD – kết quả 27/12/2026
Run BUD-V1-20261227-105924-346-67f2bf6d; BL-01; Newman 6.2.3 local; source e80691b541226dbf8538a31f2d30121e4c32d439; test 0c77630b2b43b054095315cd3884c3ee224da315; spec metadata bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad (revision cũ); checkout sạch, server checkout chưa xác minh. 10:59:24–11:01:06 UTC+7; 54 request, 95/97 assertion đạt, 2 fail, exit 1, XML time 39.289s. 053 FAIL actual 201, 054 FAIL actual 200, expected 422, cùng DEF-BUD-001. 065/068/069/071 PASS phạm vi HTTP; 010/048/052/062 PARTIAL do chưa kiểm toàn bộ DB/fixture hoặc điều kiện độc lập. 8/10 TC đạt HTTP; diagnostic ngày sai 422 và overlap tuần tự 409 đạt, không đóng defect FE. Không bug mới. XML/metadata local D:/finmate-evidence/V1/API/BUD/BUD-V1-20261227-105924-346-67f2bf6d/; chưa xác nhận XML/ảnh Git. Không cần rerun hiện tại.

### SAV – thiết kế Postman V1
10 TC tái sử dụng 11-sav-test-cases.md: 001,004,007,009,011,016,017,025,035,053. Collection commit 465cd57978e16f047cd010ca0719f182722a6163; 51 request; NOT RUN. Fixture A/B riêng, ngày UTC+7 động (001 start hôm nay+10, deadline +19; expected 10 ngày, 200000/ngày). 007/009 dùng chung fixture, 009 còn target 1600 thay vì 1000 nhưng vẫn cô lập biên available 600. 016/017 dùng chung khoản góp; 035 hai nguồn cùng chủ A. Kiểm tra reservations, summary, ledger và completion response; không truy vấn DB trực tiếp, không kiểm concurrency, không kiểm đầy đủ ngày/note hoặc toàn bộ TXN ledger: đánh dấu PARTIAL nếu thiếu oracle. DEF-SAV-001 giữ expected; DEF-SAV-002 FE không kết luận từ HTTP tuần tự. Chạy local, không reset DB; lưu XML/metadata.

### SAV – kết quả HTTP V1 ngày 27/12/2026
Run SAV-V1-20261227-130149-374-c2e8630d; XML local do người kiểm thử cung cấp; 51 requests, 93 assertions, 92 đạt, 1 fail, 0 errors; XML 41.653s. Newman 6.2.3; source b25e293bff04d6b14d70e6dcfa0074bb1b7a2fda; test 96ca2626cd6bf1dcbbe7440d195bde52e923f900; hai checkout clean, runner kiểm diff backend V1 nhưng server_checkout_verified=false; spec_revision metadata cũ bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad; exit 1. TC-IT-SAV-001 FAIL: GET summary HTTP 200, expected remaining_days=10, actual=20; assertion daily chưa chạy do fail trước; DEF-SAV-001 tái hiện, Open, không tạo defect mới. 004,053 PASS HTTP; 007,009,011,016,017,025,035 PARTIAL (thiếu oracle DB/ledger chi tiết hoặc fixture khác; mọi assertion đã chạy đều đạt). 009 remaining target 1600 thay vì 1000; 035 không kiểm riêng TXN thu nhập; 025 chưa GET TXN ledger độc lập. DEF-SAV-002 không được xác minh bằng HTTP tuần tự. Tổng 70 TC, 66 đạt kiểm tra HTTP (gồm PARTIAL), 4 FAIL, 225 requests, 392/397 assertions đạt; 3 defect cũ tái hiện, 0 mới. SAV chốt phạm vi đã chọn, RPT còn lại.

### RPT – thiết kế HTTP V1
Collection ed6736eaa6990dd9314cce9bf0b5bff381d32589, 59 requests, 10 TC 001/003/005/009/015/022/039/045/047/050, NOT RUN. 001 dùng group_by=year để giảm kích thước response; 003 hai nguồn riêng, chạy cuối, kỳ riêng; 005 kiểm warning_status trước overview; 009 PARTIAL không tạo giao dịch tương lai, kiểm zero fill, transfer/cancelled/foreign; 022 đổi tháng 10 để cô lập fixture, giữ biên UTC; 050 PARTIAL chỉ due hôm nay và confirmed, không tạo overdue hoặc kiểm chi tiết forecast; 039/047 kiểm response báo cáo không DB trực tiếp. DEF-RPT-003 không chọn vì cần clock cố định. Không reset DB, không đổi clock, local only. Các fixture lịch sử tháng 10/11/2026 yêu cầu server sau 20/11/2026; ngân sách cảnh báo dùng ngày chạy UTC+7, không chạy trước thời điểm này hoặc khi trùng kỳ lịch sử. Kết quả setup fail phải điều tra trước khi kết luận product fail.

### RPT – kết quả HTTP V1 ngày 27/12/2026
Run RPT-V1-20261227-132511-353-e74295c7; 59 requests, 114 assertions, 110 đạt, 4 fail, 0 errors; XML 54.067s. Newman 6.2.3; source 17563b8174a212f7f9f4a7c84eca5368f33c6af0; test e895bf67a5f0046e5d398402b74f0bd292517aa7; clean; server_checkout_verified=false; spec_revision metadata cũ bc9aa4d9f328f79e600c9dcfadc81aca606fe6ad; exit 1. Setup/teardown đều đạt. 001 FAIL 200 vs 422 DEF-RPT-001; 003 FAIL 500 vs 200 (hai assertion cùng nguyên nhân) DEF-RPT-002, hai giao dịch 6e12 tạo thành công, nguyên nhân phù hợp cast numeric(15,2), chưa có server log; 005 FAIL warning 0 vs 1 DEF-RPT-004, setup WARNING đạt. 009/015/022/039/045/047/050 PARTIAL bảo thủ do chưa đối soát toàn bộ oracle gốc; mọi assertion đã chạy đạt. Không tạo defect mới. Tổng 8/8 nhóm, 80 TC, 73 đạt kiểm tra HTTP gồm PARTIAL, 7 FAIL, 284 requests, 502/511 assertions đạt, 6 defect cũ tái hiện, 0 mới. AI/Google external ngoài phạm vi HTTP đã chọn; không tuyên bố bao phủ toàn bộ RTM. XML/metadata local do người kiểm thử cung cấp.

### Chốt phạm vi Postman V1
[Đối soát 80 TC](12a-postman-v1-traceability.md): 16 PASS HTTP, 57 PARTIAL, 7 FAIL; 73 đạt assertion trong phạm vi thực thi. 284 request, 502/511 assertion (98.24%). 6 defect cũ, không mới. Không cộng 80 vào tổng TC thiết kế. Đóng thực thi có ngoại lệ: chưa audit lại toàn bộ XML/ảnh, server checkout chưa xác minh độc lập, metadata spec_revision cũ, condition-level coverage chưa audit đầy đủ. Không yêu cầu rerun chỉ vì thiếu audit; lưu minh chứng gốc local. V2 NOT RUN. Kiến trúc: PowerShell gọi Newman chạy collection JSON và environment loopback; HTTP đến Laravel API, Laravel truy cập PostgreSQL test DB; JS assertions -> JUnit XML, metadata JSON. GUI Postman dùng cùng collection, không phải CI.

## Bàn giao minh chứng và kết luận chính thức
Trạng thái CLOSED WITH EXCEPTIONS (phạm vi thực thi V1 đã chọn). Không upload XML, metadata hoặc ảnh lên GitHub; chỉ commit tài liệu, script và chỉ mục. [Chỉ mục minh chứng 80 TC](12a-postman-v1-traceability.md) nối TC → Run ID → thư mục → tên testsuite XML. File gốc `<Run ID>.xml` và `metadata.json` nằm cùng thư mục local; ảnh nếu có giữ cùng run. Khi viết báo cáo, tìm TC trong bảng, mở XML theo run, đối chiếu assertion expected/actual và metadata SHA; nếu thiếu file ghi thiếu minh chứng, không dựng lại hoặc suy PASS. Không yêu cầu chạy lại V1 chỉ để bàn giao. Không đếm Postman thành mức kiểm thử độc lập hay cộng trùng với IT.

| Nhóm | TC | PASS HTTP | PARTIAL | FAIL | Request | Assertion đạt/tổng |
|---|---:|---:|---:|---:|---:|---:|
| AUT | 6 | 2 | 3 | 1 | 12 | 18/20 |
| ACC | 11 | 1 | 10 | 0 | 17 | 26/26 |
| CAT | 11 | 2 | 9 | 0 | 19 | 30/30 |
| TXN | 11 | 1 | 10 | 0 | 39 | 69/69 |
| REC | 11 | 4 | 7 | 0 | 33 | 62/62 |
| BUD | 10 | 4 | 4 | 2 | 54 | 95/97 |
| SAV | 10 | 2 | 7 | 1 | 51 | 92/93 |
| RPT | 10 | 0 | 7 | 3 | 59 | 110/114 |
| Tổng | 80 | 16 | 57 | 7 | 284 | 502/511 |

Defect tái hiện: DEF-AUT-001, DEF-BUD-001 (2 TC), DEF-SAV-001, DEF-RPT-001/002/004. Xem [báo cáo lỗi](13-defect-report.md). Các ngoại lệ audit vẫn giữ nguyên; không xác nhận tồn tại file trên máy local từ xa. V2 NOT RUN.
