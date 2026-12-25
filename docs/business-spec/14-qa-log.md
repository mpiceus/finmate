# Q&A Log — Nghi vấn nghiệp vụ

[Chỉ mục](README.md) · [Test Cases](11-test-cases.md) · [RTM](12-traceability-matrix.md) · [Defect Report](13-defect-report.md)

Nguồn quản lý tập trung các nghi vấn phát sinh khi phân tích và thực thi kiểm thử. OPEN: chưa xác minh hoặc chưa thống nhất; CLOSED: đã giải quyết và có căn cứ. Trạng thái nghi vấn độc lập với PASS/FAIL/OBSERVED. Không xóa mã khi đóng; không coi nghi vấn là defect nếu chưa đủ căn cứ. Khi cập nhật, đồng bộ liên kết TC và RTM.

| Mã nghi vấn | TC liên quan | Căn cứ | Hành vi quan sát | Câu hỏi cần xác minh | Trạng thái |
|---|---|---|---|---|---|
| Q-REC-FORECAST-01 | TC-IT-REC-753,754 | BR-REC-15; FR-REC-12 | Kỳ PENDING quá hạn không được tính vào forecast. | Có tính khoản thu/chi quá hạn chưa xác nhận vào dự báo không? Nếu có, ghi nhận tại ngày nào? | OPEN — Chờ xác nhận nghiệp vụ |
| Q-REC-FORECAST-02 | TC-IT-REC-755–757 | BR-REC-15; BR-ACC-10; FR-REC-12 | Forecast vẫn tính kỳ trên nguồn INACTIVE, cả kỳ đã materialize và kỳ ảo. | Có loại các khoản dự kiến trên nguồn INACTIVE khỏi forecast không? Khi lọc riêng nguồn INACTIVE, hệ thống nên trả kết quả nào? | OPEN — Chờ xác nhận nghiệp vụ |
| Q-REC-FE-01 | TC-UT-REC-036–038 | DC-REC-01, DC-REC-03 | Khi nhập tên lịch dài 101 ký tự, số tiền âm hoặc bằng 0, ứng dụng vẫn gửi yêu cầu tới repository. Chưa chứng minh máy chủ lưu dữ liệu sai. | Ứng dụng có bắt buộc báo lỗi ngay khi nhập hay chỉ cần máy chủ từ chối và ứng dụng thông báo lỗi dễ hiểu? | OPEN — Chờ xác nhận nghiệp vụ |
| Q-REC-FE-02 | TC-IT-REC-780 | FR-REC-03, BR-REC-07 | Nếu mở màn hình xác nhận cũ của một kỳ đã bị vô hiệu hóa, nút xác nhận vẫn hoạt động và gửi một yêu cầu. Stub trả lỗi mạng; chưa chứng minh máy chủ tạo giao dịch. | Có yêu cầu chặn ngay tại route FE? Backend/ST cần xác minh không tạo giao dịch. | OPEN — Chờ xác nhận |
| Q-REC-FE-03 | TC-IT-REC-781 | FR-REC-01 | Ví dụ người dùng tạo lịch trả tiền thuê nhà, máy chủ có thể đã lưu nhưng phản hồi bị mất do lỗi mạng. Ứng dụng cảnh báo cần làm mới danh sách nhưng vẫn cho bấm tạo lại; spy ghi nhận hai yêu cầu. Nếu cả hai được lưu, có nguy cơ tạo hai lịch giống nhau và phát sinh kỳ thu chi ngoài ý muốn. Chưa kiểm chứng lưu trùng thực tế. | Có cần khóa nút tạo lại cho đến khi kiểm tra lịch đã được lưu hay có cơ chế chống tạo trùng? Ưu tiên xác minh vì ảnh hưởng các kỳ thu chi sau này. | OPEN — Chờ xác nhận nghiệp vụ |
| Q-REC-FE-04 | TC-IT-REC-785 | FR-REC-01, FR-REC-03 | Ví dụ tạo lịch bị mất mạng, sau đó mở màn hình xác nhận một kỳ khác. Khi mô phỏng trạng thái lỗi dùng chung, nút xác nhận kỳ mới bị khóa dù chưa gửi yêu cầu xác nhận nào. | Kiểm tra luồng điều hướng thực tế: lỗi của thao tác tạo lịch có cần được tách khỏi thao tác xác nhận kỳ khác không? | OPEN — Chờ xác minh luồng thực tế |
| Q-BUD-01 | TC-IT-BUD-088, TC-IT-BUD-109 | BR-BUD-18 | Mất snapshot: 1500000.00 thành 96774.20; không đổi sau PATCH goal | Yêu cầu phục hồi chính xác lịch sử khi mất snapshot | OPEN — chưa có quy tắc phục hồi |
| Q-BUD-02 | TC-IT-BUD-089, TC-IT-BUD-110 | BR-BUD-19, BR-BUD-20 | Rút kỳ 30 còn 15 ngày, snapshot giữ 3000000.00 | Ngày tham chiếu tính lại kỳ quá khứ; xác minh snapshot không còn tương ứng kỳ | OPEN — làm rõ một phần |
| Q-BUD-03 | TC-IT-BUD-090, TC-IT-BUD-111 | BR-BUD-20 | Mở lại kỳ: 3000000.00 thành 4000000.00, chốt lại 4000000.00 | Xác nhận assertion theo BR mới | CLOSED — TC-111 PASS, run 51510772373 |
| Q-SAV-FE-01 | TC-UT-SAV-002 | DC-SAV-03; goalDate | Ví dụ ứng dụng nhận ngày 30/02/2026, ngày không tồn tại. Đọc code cho thấy có khả năng tự chuyển thành 02/03/2026, khiến thời hạn tiết kiệm hiển thị sai mà người dùng không biết. Chưa chạy test. | Ứng dụng phải phát hiện và xử lý ngày không hợp lệ từ máy chủ như thế nào? | OPEN — NOT RUN |
| Q-SAV-FE-02 | TC-IT-SAV-144, TC-IT-SAV-145 | FR-SAV-09; BR-SAV-24; refresh providers | Ví dụ có 10 triệu, dành riêng 3 triệu mua laptop, khả dụng 7 triệu. Hủy mục tiêu thì khả dụng phải trở lại 10 triệu nếu không có thay đổi khác. Đọc code thấy hủy không phát tín hiệu cập nhật báo cáo như một số thao tác khác; nghi ngờ màn hình liên quan vẫn hiện số liệu cũ, khiến người dùng hiểu sai số tiền có thể sử dụng. Chưa chạy test. | Sau hủy hoặc đóng góp, màn hình nguồn tiền, ngân sách, báo cáo và trang chủ cần cập nhật ở đâu và khi nào? | OPEN — NOT RUN |
| Q-SAV-FE-03 | TC-IT-SAV-148 | FR-SAV-02; outcome unknown | Ví dụ người dùng dành 1 triệu mua laptop, máy chủ có thể đã ghi nhận nhưng điện thoại mất kết nối trước khi nhận phản hồi. Người dùng tưởng chưa thành công và bấm lại. Nếu cả hai yêu cầu được ghi nhận, tiền dành riêng tăng 2 triệu thay vì 1 triệu, làm giảm số tiền có thể sử dụng ngoài ý muốn. Chưa kiểm chứng. | Có cần kiểm tra kết quả lần đóng góp trước hoặc chống ghi nhận trùng trước khi cho gửi lại? | OPEN — NOT RUN |
| Q-SAV-FE-04 | TC-IT-SAV-146, TC-IT-SAV-147 | FR-SAV-02; isSubmitting; liên quan Q-TXN-FE-01, Q-CAT-FE-01 | Ví dụ người dùng xác nhận đóng góp 1 triệu; khi yêu cầu đầu còn đang xử lý, họ sửa số tiền hoặc bấm xác nhận tiếp. Đọc code nghi ngờ sửa dữ liệu nhập làm mất khóa gửi yêu cầu. Nếu cả hai yêu cầu được ghi nhận, tiền dành riêng có thể tăng ngoài ý muốn. Chưa kiểm chứng UI, số request hoặc DB. | Có bắt buộc giữ khóa xác nhận cho đến khi yêu cầu trước hoàn tất, kể cả khi người dùng sửa dữ liệu nhập? | OPEN — NOT RUN |

| Q-ACC-FE-01 | TC-IT-ACC-186 | FR-ACC-07; NV9 | Hai lần gọi repository PATCH INACTIVE khi request đầu pending | Có bắt buộc khóa thao tác trạng thái đến khi request hoàn tất không? | OPEN — chờ chốt tiêu chí |

| Q-AUT-FE-01 | TC-IT-AUT-097 | FR-AUT-02/06 | Nút Google chỉ thông báo chưa cấu hình | Google frontend có thuộc phạm vi bàn giao không? | OPEN — NC-03 |
| Q-AUT-FE-02 | TC-IT-AUT-100 | FR-AUT-12 | Flag mặc định false; widget test bật flag | APK bàn giao có bật flag không? | OPEN |
| Q-AUT-FE-03 | TC-UT-AUT-020 | NFR-SEC-11 | Storage.clear lỗi; RAM và storage vẫn giữ token | Chính sách fallback khi xóa token lỗi? | OPEN — OBSERVED |

| Q-CAT-FE-01 | TC-UT-CAT-039, TC-IT-CAT-189 | FR-CAT-02; NV-CAT-03 | updateDraft mất isSubmitting; hai POST giả lập khi request đầu pending | Có bắt buộc khóa submit khi sửa draft trong lúc pending không? | OPEN — chờ chốt oracle |

| Q-TXN-FE-01 | TC-UT-TXN-005, TC-IT-TXN-263 | NFR-REL-08 | Sửa draft trong khi POST pending làm isSubmitting=false; spy nhận 2 POST | Có bắt buộc khóa submit trong lúc pending và cơ chế chống tạo trùng phía BE không? | OPEN — chờ chốt oracle và xác minh DB |

## Quyết định và bằng chứng

Q-BUD-03: cho phép mở lại kỳ, tính theo kế hoạch hiện tại và chốt snapshot mới theo BR-BUD-20. TC-111 PASS theo log tổng hợp [run 51510772373](https://github.com/mpiceus/finmate/actions/runs/51510772373). Q-BUD-01/02 vẫn mở; bằng chứng khảo sát [run 51508409374](https://github.com/mpiceus/finmate/actions/runs/51508409374). REC: xem bằng chứng trong Test Cases và RTM.

Tổng: 15 nghi vấn, 14 OPEN, 1 CLOSED. Chỉ thống kê mã chính thức đã ghi nhận.

Q-ACC-FE-01: [CI](https://github.com/mpiceus/finmate/actions/runs/51589574058), assertion expected 1 actual 2; chưa chứng minh hậu quả backend, chưa cấp DEF-ACC-004.

AUT frontend: [CI #15](https://github.com/mpiceus/finmate/actions/runs/51700903680).

CI #17: [CI #17](https://github.com/mpiceus/finmate/actions/runs/51701482979); Q-AUT-FE-03 tái hiện RAM/storage còn token khi clear lỗi. Q-AUT-FE-01/02/03 vẫn OPEN.

Q-CAT-FE-01: [CI #8](https://github.com/mpiceus/finmate/actions/runs/51701255390), UT039 expected true actual false; IT189 expected 1 actual 2. Cùng nguyên nhân FE, liên quan Q-ACC-FE-01 nhưng khác luồng; chưa chứng minh giao dịch DB trùng, không cấp defect.


REC FE: bằng chứng Q-REC-FE-01–03 tại [run 51710953067](https://github.com/mpiceus/finmate/actions/runs/51710953067), lặp lại [run 51711242770](https://github.com/mpiceus/finmate/actions/runs/51711242770). Characterization không phải PASS nghiệp vụ. IT784 đã đăng ký DEF-REC-002, không tạo QA trùng.

Q-REC-FE-04: [run 51714925775](https://github.com/mpiceus/finmate/actions/runs/51714925775), REC785 unknown=true confirmEnabled=false posts=0; mô phỏng state, chưa thực hiện điều hướng đầy đủ.


### Đối chiếu source BE cho Q-REC-FE-01 và Q-REC-FE-03

- Q-REC-FE-01: `backend/app/Http/Requests/RecurringSchedule/StoreRecurringScheduleRequest.php` có max:100 cho name và gt:0 cho amount. FE gửi request không tự chứng minh dữ liệu sai được lưu. Cần kiểm tra thông báo lỗi thực tế nếu muốn đóng nghi vấn.
- Q-REC-FE-03: `backend/app/Http/Controllers/Api/V1/RecurringScheduleController.php::store` gọi `RecurringScheduleService::create`; service khóa user, validate references rồi tạo bản ghi mới, không thấy đối soát request lặp trong phương thức này. Migration `2026_10_23_000500_create_recurring_occurrences.php` chỉ chống trùng kỳ theo schedule_id và occurrence_date; không ngăn hai lịch khác ID sinh kỳ riêng. Ví dụ lịch tiền thuê nhà được lưu nhưng mất phản hồi, bấm tạo lại có thể tạo lịch thứ hai. Cần test hai POST hợp lệ trên DB test, kiểm tra hai schedule_id và kỳ tương ứng; không dùng production. Phân biệt hai lịch giống nhau do chủ ý với retry cùng một thao tác. Chưa có kết quả DB, chưa xác nhận bug mới. Giữ OPEN.


Q-TXN-FE-01: [CI #16](https://github.com/mpiceus/finmate/actions/runs/51715609864); UT005 expected true actual false; IT263 expected 1 actual 2. updateDraft tái tạo state và bỏ isSubmitting. Liên quan Q-CAT-FE-01 và Q-ACC-FE-01 nhưng luồng giao dịch riêng; nguy cơ tạo giao dịch trùng, ảnh hưởng số dư. Chưa chứng minh DB trùng; không cấp defect. Cần xác minh hai POST hợp lệ trên môi trường test và thống nhất tiêu chí chống lặp.
