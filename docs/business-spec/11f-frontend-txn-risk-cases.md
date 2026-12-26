# TXN — Thiết kế UT/IT Frontend

[Quy ước kết quả theo phiên bản](10b-test-baselines.md). Cột KQ V1 phản ánh trạng thái hiện có trong tài liệu, chưa audit SHA từng run; trạng thái gốc và evidence được giữ nguyên. Chưa tổng hợp/Chờ đối soát không phải kết quả thực thi. KQ V2 NOT RUN; phương án hồi quy chưa chốt.


Trạng thái: thiết kế, toàn bộ NOT RUN. Nhánh sản phẩm feature; thực thi sau duyệt trên testing/frontend-txn. Tuân thủ 11-test-cases.md và 11b-frontend-testing-rules.md. Không sửa sản phẩm. Mã UT001–006, IT249–277; đối chiếu tài liệu chính và 11b frontend không có mã TXN trùng. Core + Risk-based; extended chỉ refresh và phục hồi. Baseline transactions_test.dart tái sử dụng API contracts, model, BusinessDate, pagination/dedup, stale filter, 409/422/network draft, cancelled DELETE guard, responsive, transfer picker, account picker, category search, create navigation, detail back, immutable type. Chưa gán PASS hoặc đếm baseline vào TC mới; rà assertion khi thực thi. TC-IT-CAT-194 tái sử dụng kiểm tra availability cây, không nhân bản.

## Fixture và cách thực thi
Mỗi dòng độc lập, ProviderScope override repository, fake ApiClient khi kiểm tra HTTP, Completer khi pending, GoRouter thật khi kiểm tra điều hướng. A=1 B=2 C=3 ACTIVE, D=4 INACTIVE; I=11 INCOME, E=12 EXPENSE khả dụng; T=2026-12-20 ngày nghiệp vụ VN; id10 EXPENSE amount100 nguồn A danh mục E, note Lunch location HN. Form hợp lệ mặc định amount100000, A, E, T, đổi trường theo dòng; spy ghi method/id/payload/count, response fake thành công trừ khi nêu khác. Đối chiếu ngày serialize theo BusinessDate và contract; không kiểm tra DB qua fake. Với lỗi kiểm tra UI và không báo thành công. Không tự sửa expected khi FAIL; QA nếu oracle chưa rõ. P1/P2 lưu report/log, screenshot khi phù hợp.

## Điểm tích hợp
| IP-FE-TXN | Thành phần | Dữ liệu trao đổi / kiểm tra |
|---|---|---|
| 01 | Form → Draft → Mutation → Repository | type, amount, IDs, date, optional; validate, payload, pending |
| 02 | Repository ↔ ApiClient ↔ Model/UI | HTTP method, path, JSON, 409/422/network; decode/error |
| 03 | Account lookup → Form → Picker | account id/status, excludedId; nguồn hợp lệ |
| 04 | Category lookup → Form → Picker | tree/type/availability, selected ID; reset khi đổi loại |
| 05 | List controller ↔ Repository ↔ Screen | filter/page/items; baseline, retry |
| 06 | Detail → Dialog → Mutation → Repository | id/status, confirm, DELETE, error, detail refresh |
| 07 | Mutation → ACC/REC/BUD/RPT/Home/TXN providers | id, occurrence, type, refresh signals, dữ liệu đọc lại |
| 08 | Mutation result → Warning dialog → Router | accountId/current/reserved/available, acknowledge |

## Test cases và truy vết thiết kế
| TC | FR/BR/NFR | Điều kiện (partial FE) | Dữ liệu và bước | Expected | Kỹ thuật | Priority | IP-FE-TXN | Status | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-UT-TXN-001 | FR-TXN-10 | COND-TXN-068 | Draft: amount 100→200; changedPayload | Chỉ amount='200', không gửi type | WB | P1 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-TXN-002 | FR-TXN-05, FR-TXN-10 | COND-TXN-060 | Draft: note='Lunch'→rỗng; changedPayload | PATCH chứa note:null; không bỏ key note | WB | P2 | — | FAIL | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-TXN-003 | FR-TXN-05, FR-TXN-10 | COND-TXN-064 | Draft: location='HN'→rỗng; changedPayload | PATCH chứa location:null; không bỏ key location | WB | P2 | — | FAIL | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-TXN-004 | FR-TXN-10 | — | Draft không đổi; edit fixture id=10 | Không PATCH, trả giao dịch gốc | WB | P3 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-TXN-005 | NFR-REL-08 | — | POST pending Completer; updateDraft amount 100→200 | isSubmitting vẫn true; oracle an toàn cần duyệt | ST | P1 | — | FAIL | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-TXN-006 | FR-TXN-11 | — | Page1 id10; page2 lỗi mạng rồi retry id11 | Giữ id10, bỏ loading, retry ra [10,11] | ST | P2 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-249 | FR-TXN-01 | COND-TXN-001 | Form thu 100000, nguồn A, danh mục I, ngày T; Save | Một POST INCOME đúng ID, tiền, ngày; không destination | EP | P1 | 01 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-250 | FR-TXN-02 | COND-TXN-003 | Form chi 100000, A, E, T; Save | Một POST EXPENSE đúng payload | EP | P1 | 01 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-251 | FR-TXN-03 | COND-TXN-005, COND-TXN-044 | Form chuyển 100000 A→B, T; Save | Một POST TRANSFER đúng nguồn đích, không category_id | DT | P1 | 01 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-252 | FR-TXN-02 | COND-TXN-007 | Form hợp lệ, amount 0.01; Save | Một POST amount='0.01' | BVA | P1 | 01 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-253 | FR-TXN-02 | COND-TXN-011 | Form hợp lệ, amount 0; Save | Lỗi amount, không POST | BVA | P1 | 01 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-254 | FR-TXN-02 | COND-TXN-013 | Form hợp lệ, amount 0.001; Save | Lỗi amount, không POST | BVA | P1 | 01 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-255 | FR-TXN-02 | COND-TXN-014 | Form hợp lệ, amount 10000000000000; Save; fake API 422 nếu gửi | Không báo thành công; nếu gửi, hiển thị lỗi 422; ghi nhận thiếu validation local nếu chưa có yêu cầu chặn | BVA | P2 | 01,02 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-256 | FR-TXN-02 | COND-TXN-017 | Form hợp lệ trừ nguồn; Save | Thông báo thiếu trường, không POST | EP | P1 | 01,03 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-257 | FR-TXN-02 | COND-TXN-030 | Form hợp lệ trừ danh mục; Save | Thông báo thiếu trường, không POST | EP | P1 | 01,04 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-258 | FR-TXN-03 | COND-TXN-038 | Form chuyển thiếu đích; Save | Thông báo thiếu trường, không POST | DT | P1 | 01,03 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-259 | FR-TXN-01, FR-TXN-02 | COND-TXN-035 | Chọn E khi chi; đổi sang thu; mở picker | Xóa E, chỉ danh mục thu; không gửi E | ST | P1 | 01,04 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-260 | FR-TXN-03 | COND-TXN-043 | Chọn A→B; đổi nguồn sang C; mở đích | Không có C trong lựa chọn đích, payload không trùng | DT | P1 | 03 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-261 | FR-TXN-02 | COND-TXN-023 | Lookup A ACTIVE, D INACTIVE; mở nguồn | D không chọn được, A chọn được | DT | P1 | 03 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-262 | FR-TXN-10 | COND-TXN-068 | Edit id10 amount 100→200; Save | PATCH id10 amount 200, không type; response mới hiển thị | EP | P1 | 01,02 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-263 | NFR-REL-08 | — | POST A pending; sửa amount; Save lần hai | Tối đa một request pending; oracle cần duyệt, không kết luận DB | ST | P1 | 01 | FAIL | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-264 | NFR-REL-05, NFR-REL-10 | — | POST network error; xem form | Giữ draft, cảnh báo chưa xác định kết quả, không báo thành công; khảo sát retry | ST | P1 | 01,02 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-265 | FR-TXN-17 | COND-TXN-077 | Detail expense id10; mở dialog; Keep Transaction | Không DELETE, trạng thái giữ nguyên | ST | P1 | 06 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-266 | FR-TXN-17 | COND-TXN-077 | Detail expense id10; xác nhận; fake DELETE204 rồi GET CANCELLED | Một DELETE đúng ID; CANCELLED, không còn edit/cancel | ST | P1 | 06 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-267 | FR-TXN-17 | COND-TXN-077 | Xác nhận hủy; fake 409 | Thông báo thất bại, giữ trạng thái cũ, không báo thành công | EP | P1 | 06,02 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-268 | FR-TXN-10 | COND-TXN-075 | Detail giao dịch hoàn thành goal; thử Edit; fake API từ chối nếu gọi | Không sửa thành công; ghi nhận khả năng truy cập UI; không tự đặt yêu cầu ẩn nút | DT | P2 | 06,02 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-269 | FR-TXN-12, FR-TXN-15 | COND-TXN-056, COND-TXN-084 | Detail fixture ngày hiện tại + 30 ngày, chưa hủy | Hiển thị ID10, amount100, note Lunch, location HN, A, E, ngày đúng và cảnh báo chưa tác động số dư, không nhầm định kỳ | EP | P2 | 06 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-270 | BR-ACC-12, BR-SAV-33 | — | POST thành công có warning A current200000 reserved600000 available-400000 | Dialog đúng A và số tiền theo các trường thực tế được hiển thị; Done rồi điều hướng; không POST lại | DT | P1 | 08 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-271 | FR-TXN-04, FR-TXN-10, NFR-REL-02 | COND-TXN-070 | Prime accountDetailProvider(1/2) và giữ listener; A=900 B=500; edit expense100 từ A→B; fake sau PATCH A=1000 B=400 | Đọc lại A=1000 B=400, repository GET cả hai sau PATCH; không gọi invalidate/load thủ công; không tự tính DB | WB | P1 | 07 | FAIL | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-272 | FR-TXN-04, FR-TXN-17, NFR-REL-02 | COND-TXN-077 | Prime list/detail/ACC/BUD/RPT/Home; hủy chi thành công | Tín hiệu refresh và dữ liệu mới từ fake, không giữ giao dịch cũ có hiệu lực | WB | P1 | 07 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-273 | FR-TXN-17, BR-REC-14 | COND-TXN-082 | Hủy giao dịch có occurrence id7; prime REC | Refresh occurrence/list/forecast/report, đọc PENDING từ fake | WB | P1 | 07 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-274 | FR-TXN-13, FR-TXN-14 | COND-TXN-098, COND-TXN-101, COND-TXN-104 | ApiTransactionsRepository.getTransactions với EXPENSE, account=1, category=12, COMPLETED, dateFrom=dateTo=2026-12-20, sort=amount asc, page=1; interceptor trả hai ID theo amount tăng | GET /transactions; query đúng type/status/account/category, date_from=2026-12-19T17:00:00.000Z, date_to=2026-12-20T16:59:59.999999Z, sort=amount, direction=asc, page=1, per_page=15; model giữ thứ tự response | DT/WB | P2 | 02,05 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-275 | FR-TXN-13 | COND-TXN-099 | Controller đang có id10; đổi filter sang INCOME; fake trả page rỗng | Request page1 đúng filter; state empty, không còn id10; UI empty nếu gắn screen | ST | P2 | 05 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-TXN-276 | FR-TXN-17 | COND-TXN-081 | Detail fixture giao dịch hoàn thành goal; xác nhận hủy nếu UI cho phép; fake 409 | Không báo hủy thành công, giữ dữ liệu; ghi nhận khả năng truy cập UI, không tự yêu cầu ẩn nút | DT | P2 | 06,02 | PASS (partial FE) | PASS (partial FE) | Chờ phân tích ảnh hưởng | NOT RUN |

| TC-IT-TXN-277 | FR-TXN-02 | COND-TXN-010 | Form chi hợp lệ A,E,T, xóa toàn bộ amount; Save | Hiển thị lỗi trường số tiền, không POST, giữ các trường khác | EP | P1 | 01 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

## Rà soát baseline và oracle (lần 2)
- Baseline create navigation chỉ xác nhận điều hướng, không thay thế kiểm tra chính xác payload IT249–251. Baseline transfer test chỉ kiểm tra hiện đích/ẩn danh mục, không chứng minh nguồn đích loại trừ nguồn đi; giữ IT260. Baseline BusinessDate kiểm tra hàm ngày, chưa kiểm tra query HTTP; bổ sung IT274. Baseline stale filter và dedup không thay thế empty state IT275 hoặc retry UT006.
- UpdateTransactionRequest: note/location/image sometimes nullable; TransactionService::update dùng array_merge và update($data), nên explicit null xóa giá trị, thiếu key giữ nguyên. UT002/003 expected null; không sửa expected theo lỗi draft hiện tại. Ảnh URL xóa cùng cơ chế, hoãn NC-05 vì đại diện note/location; không đánh dấu bao phủ.
- TransactionService::update/cancel từ chối saving_goal_id khác null; IT268/276 dùng 409, không suy ra phải ẩn nút nếu chưa có yêu cầu UI. Cần xác minh model/response có saving_goal_id trước dựng fixture.
- IT274 kiểm tra giao tiếp, không chứng minh backend lọc/sort đúng; IT275 kiểm tra state và UI. IT255 giữ oracle từ chối toàn hệ thống, không bắt buộc validation client khi spec chưa nêu.
- IT271 cần prime provider nguồn A/B và quan sát dữ liệu tự refresh trước mọi thao tác load thủ công; nếu không có cơ chế tự refresh, ghi nhận trạng thái cũ và xác minh màn hình tiêu thụ. IT272/273 cũng không gọi load thủ công để che lỗi.
- UT005/IT263 vẫn oracle pending, không chốt defect chỉ từ mock; IT264 cảnh báo mạng là oracle xác định, retry là characterization. Không gộp các TC khác dataset thành một ID.

## Giới hạn và nghi vấn
UT002/003 đã xác minh API nullable qua UpdateTransactionRequest và TransactionService::update; null được truyền vào update, bỏ key giữ giá trị cũ. AI FR06–09 bàn giao AI. UT005/IT263 cùng nghi vấn pending, đối chiếu QA CAT/ACC và NFR trước kết luận. IT255 không tự yêu cầu client chặn nếu spec chỉ yêu cầu hệ thống từ chối. IT264 retry sau mất response cần oracle idempotency, không tự kết luận. IT268 không tự yêu cầu ẩn nút; kiểm tra contract và fixture goal. IT271/272/273 chỉ kiểm tra refresh phía FE, không chứng minh số dư/DB đúng. FR16 đến hạn, concurrency, ownership, rollback, timeline, tính toán tài chính: BE/ST; FR18–20 NC-03. Biến thể input dư thừa NC-05; lọc/sort rà baseline và bổ sung nếu thiếu core. RTM chính cập nhật sau audit, bảng này là ánh xạ thiết kế partial, không tính coverage hoàn chỉnh. Loại kiểm thử FUN trừ UT005/006, IT263/264/271/272/273 REL; IT267 FUN/REL. UT006 liên quan IP05 nhưng UT không phải IT. Chưa xác nhận toàn bộ script baseline hoặc mã sản phẩm chạy được.

## Audit lần 3 — truy vết và khả thi fixture
- UT001 amount là String theo TransactionDraft; UT002/003 COND060/064 chỉ liên quan nullable, không phải bao phủ đầy đủ điều kiện tạo. UT001/IT262 COND068 chỉ payload, không chứng minh hiệu lực tài chính. IT265/267 COND077 liên quan luồng hủy, không chứng minh hoàn số dư. IT269 COND056 chỉ cảnh báo UI. IT271/272/273 chỉ refresh và đọc fake; không đánh dấu full coverage.
- IT271: accountDetailProvider là FutureProvider.family độc lập, _invalidate(result.transaction) chỉ invalidate nguồn mới và đích mới. Prime A/B, giữ listener, cập nhật fake sau PATCH, đọc lại không gọi load/invalidate; spy GET theo ID. Nghi vấn stale A, NFR-REL-02/FR-TXN-10. ACC list load không thay thế account detail. IT272 prime từng provider bằng fake repo; IT273 occurrence id7 và các repo REC; tách kết quả từng assertion trong evidence.
- UT005/IT263: _mutate có guard isSubmitting, updateDraft dựng state mới làm mất guard; dùng Completer giữ POST đầu chưa xong, ghi request count; NFR-REL-08 không trực tiếp quy định một POST, giữ QA nếu FAIL, không kết luận trùng DB. IT264 kiểm tra giữ draft và cảnh báo theo REL05/10; retry characterization.
- IT268/276: Transaction model không có savingGoalId, fromJson bỏ saving_goal_id. Dựng response JSON có saving_goal_id=7 qua ApiTransactionsRepository và fake interceptor trả 409 cho PATCH/DELETE; không thêm field giả vào model. Không suy ra bug ẩn nút; backend bảo vệ đã xác minh tĩnh.
- FR-TXN-12: baseline detail back chỉ điều hướng; IT266/269 kiểm tra status/ngày, chưa bao phủ đầy đủ chi tiết. Mở rộng IT269 fixture id10, amount100, note Lunch, location HN, source A, category E; assert đúng ID, amount, note, location, source/category và ngày theo fixture. Không tăng ID. COND084 partial. FR-TXN-11 ownership chỉ BE/ST; FR13/14 IT274/275 + baseline, sort thực tế BE/ST. FR05 UT002/003 + baseline note PATCH, không chứng minh lưu DB. FR01–03 IT249–261; FR04 IT271/272; FR10 UT001–004 IT262/268/271; FR15 IT269; FR17 IT265–267/272/273/276. FR06–09 AI, FR16 BE/ST, FR18–20 NC03.
- Các điều kiện số tiền max hợp lệ, thiếu, âm, nonnumeric và location length chưa có TC FE riêng: max/âm/kiểu dữ liệu chủ yếu BE; thiếu amount là core cần bổ sung nếu baseline không có; không tuyên bố coverage. RTM tập trung chưa cập nhật; bảng thiết kế và audit là partial, chưa thực thi.

## Audit cuối
Baseline không có submit amount rỗng; bổ sung IT277 core. Tổng 35 TC (6 UT, 29 IT). Không thêm biến thể âm/non-numeric/max hợp lệ ở FE do BE đã có điều kiện và UI số tiền có các đại diện rỗng/0/precision/overflow; NC-05 cho biến thể FE, không tuyên bố full. Các dòng IT274–277 đã nối lại cùng bảng Markdown. IT268/276 kiểm tra xử lý 409 qua fake, không chứng minh backend bảo vệ thực tế. IT275 phải gắn screen nếu tuyên bố kiểm tra UI. RTM tập trung cần ghi partial và NOT RUN; không thay đổi dòng backend.


## Kết quả thực thi và đối soát 25/12/2026

[CI #16](https://github.com/mpiceus/finmate/actions/runs/51715609864), commit 6baa7d1, testing/frontend-txn. 55 runner tests: 50 PASS, 5 FAIL (90.91%); baseline 20/20; UT bổ sung 3/6; IT bổ sung 27/29. 35/35 TC bổ sung đã chạy; 0 NOT RUN, 0 BLOCKED. Trong 30 runner PASS bổ sung, 12 partial FE và 18 PASS theo phạm vi script. Các ghi chú NOT RUN/RTM pending phía trên là lịch sử thiết kế, kết quả hiện hành theo bảng và mục này.

| TC FAIL | Expected / actual | Ánh xạ |
|---|---|---|
| UT002,003 | null key / {} | DEF-TXN-001 |
| UT005 | true / false | Q-TXN-FE-01 |
| IT263 | 1 POST / 2 POST | Q-TXN-FE-01 |
| IT271 | A=1000 / A=900 | DEF-TXN-002 |

Giới hạn: IT249–252/262 hợp đồng draft–HTTP, chưa toàn bộ UI; IT268/276 fake rejection, không chứng minh BE; IT269 chưa assert đủ trường chi tiết; IT270 chưa assert chính xác mọi giá trị tiền; IT272/273 đã assert ngân sách 100→0 và kỳ CONFIRMED→PENDING, tín hiệu Home/RPT nhưng chưa đọc dữ liệu report/forecast; IT275 controller, chưa UI. IT264/266/267/276 lỗi script trước đây đã xử lý, không tạo defect. CI15 lỗi compile enum, CI16 đã chạy đủ. Không sửa logic sản phẩm. Log CI là bằng chứng, ảnh chưa tạo. ST/BE bổ sung phần còn thiếu.
