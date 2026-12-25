# REC — Thiết kế UT/IT frontend

Phạm vi: 43 TC (18 UT, 25 IT); 8 ánh xạ từ 7 script hiện có. Không sửa feature. Baseline trước khi thêm script. Tất cả NOT RUN. Characterization không tự kết luận bug. Các ánh xạ COND chỉ bao phủ phần frontend, không thay thế backend.

## Tiền điều kiện và kỹ thuật
Flutter test, fixture cô lập, không gọi Render. UT model dùng fixture trực tiếp; widget dùng Stub Provider/Spy Repository; controller dùng Stub Repository/Completer và cô lập refresh dependency. IT dùng repository/controller thật và HTTP stub; UI mount router/provider thật phù hợp. Form hợp lệ mặc định Rent, EXPENSE, amount 1000000.00, account1, category2, MONTHLY, start 2027-01-01, end null. Kỹ thuật: phân vùng tương đương (parse/validation), biên (tên/tiền/ngày), bảng quyết định và chuyển trạng thái (lịch/kỳ), hộp trắng (race/refresh). Loại functional trừ kiểm chứng hành vi và lỗi mạng/recovery (reliability).

## Danh sách TC
| Mã | Đối tượng | Dữ liệu/tiền điều kiện riêng | Bước | Expected | FR | BR | DC | COND | Ưu tiên | Nguồn | Kết quả |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-UT-REC-031 | Parse snapshot | Fixture occurrence 9, schedule 3, PENDING, DUE, 1000000.00, transaction null | Parse model; so sánh ID, trạng thái, amount, liên kết | Khớp toàn bộ fixture | FR-REC-11 | BR-REC-06 | — | COND-REC-048, COND-REC-075 | P2 | Reuse+ | PASS (partial FE) |
| TC-UT-REC-032 | Enum lịch sai | Schedule status DELETED | Parse model | FormatException | FR-REC-10 | — | — | COND-REC-074 | P2 | Reuse | PASS |
| TC-UT-REC-033 | Tiền lớn và ngày | 9999999999999.99; 2028-02-29; 2028-03-31 | Parse schedule; so sánh chuỗi tiền và ngày đầy đủ | Không mất độ chính xác | FR-REC-01, FR-REC-10 | BR-REC-01 | DC-REC-03, DC-REC-07 | COND-REC-011, COND-REC-034 | P2 | Reuse+ | PASS |
| TC-UT-REC-034 | Tên rỗng | Form hợp lệ trừ name=' ' | Submit; spy repository | Không gọi create; thông báo trường bắt buộc | FR-REC-01 | — | DC-REC-01 | COND-REC-004 | P2 | New | PASS |
| TC-UT-REC-035 | Tiền rỗng | Form hợp lệ trừ amount='' | Submit; spy repository | Không gọi create; thông báo | FR-REC-01 | — | DC-REC-03 | COND-REC-016 | P2 | New | PASS |
| TC-UT-REC-036 | Tên quá dài | Tên 101 ký tự; các trường khác hợp lệ | Submit với spy repository | OBSERVED: ghi có gửi hay không; không tự yêu cầu chặn FE | FR-REC-01 | — | DC-REC-01 | COND-REC-005 | P3 | Characterization | OBSERVED — Q-REC-FE-01 |
| TC-UT-REC-037 | Tiền âm | amount=-1; form còn lại hợp lệ | Submit; spy repository | OBSERVED: ghi có gửi hay không | FR-REC-01 | — | DC-REC-03 | COND-REC-013 | P2 | Characterization | OBSERVED — Q-REC-FE-01 |
| TC-UT-REC-038 | Tiền zero | amount=0; form còn lại hợp lệ | Submit; spy repository | OBSERVED: ghi có gửi hay không | FR-REC-01 | — | DC-REC-03 | COND-REC-012 | P2 | Characterization | OBSERVED — Q-REC-FE-01 |
| TC-UT-REC-039 | Khoảng ngày sai | Start 2027-01-10; end 2027-01-09 | Chọn ngày; submit | Không gọi create; thông báo | FR-REC-01 | BR-REC-02 | DC-REC-08 | COND-REC-040 | P2 | New | PASS |
| TC-UT-REC-040 | Thiếu nguồn | account null; còn lại hợp lệ | Submit | Không gọi create | FR-REC-01 | BR-REC-04 | DC-REC-04 | COND-REC-021 | P2 | New | PASS |
| TC-UT-REC-041 | Thiếu danh mục | category null; còn lại hợp lệ | Submit | Không gọi create | FR-REC-01 | BR-REC-04 | DC-REC-05 | COND-REC-027 | P2 | New | PASS |
| TC-UT-REC-042 | Đổi loại | Expense category 2; chuyển Income | Chọn loại mới | Danh mục cũ bị xóa; chỉ cây income | FR-REC-01 | BR-REC-04 | DC-REC-02, DC-REC-05 | COND-REC-025 | P2 | New | PASS |
| TC-UT-REC-043 | Khóa loại khi sửa | Lịch expense 3 | Mở edit; thử đổi loại | Không đổi loại | FR-REC-06 | BR-REC-16 | DC-REC-12 | COND-REC-066 | P2 | New | PASS |
| TC-UT-REC-044 | Response cũ | Completer ACTIVE A và PAUSED B | load ACTIVE; load PAUSED; hoàn tất B rồi A | Chỉ B, filter PAUSED | FR-REC-09 | — | — | COND-REC-073 | P2 | New | PASS |
| TC-UT-REC-045 | Trùng trang lịch | Trang1 ID 3,4; trang2 ID4,5 | load; loadMore | ID 3,4,5 duy nhất | FR-REC-09 | — | — | COND-REC-101 | P2 | New | PASS |
| TC-UT-REC-046 | Mutation đồng thời | Action đầu chưa hoàn tất; spy counter | run hai lần; hoàn tất action đầu | Action thứ hai không chạy khi submitting; lần đầu hoàn tất | FR-REC-03 | BR-REC-08 | — | COND-REC-053 | P1 | New | PASS (partial FE) |
| TC-UT-REC-047 | Lỗi mạng mutation | Action throw NetworkApiException | run; đọc state | submitting false, unknown true, error giữ lại | FR-REC-03 | BR-REC-08 | — | COND-REC-052 | P1 | New | PASS |
| TC-UT-REC-048 | Enum kỳ sai | Occurrence status UNKNOWN | Parse model | FormatException | FR-REC-11 | — | — | COND-REC-075 | P2 | Reuse | PASS |
| TC-IT-REC-766 | Danh sách lịch | Stub HTTP schedules + pagination 1/2 | Repository.schedules; ghi request và response | GET đúng path/query page=1 per_page=15; active, hasMore | FR-REC-09 | — | — | COND-REC-073, COND-REC-087 | P2 | Reuse+ | PASS (partial FE) |
| TC-IT-REC-767 | Envelope sai | HTTP200 success true data schedule_id | Repository.schedule(1) | FormatException | FR-REC-10 | — | — | COND-REC-074 | P2 | Reuse | PASS |
| TC-IT-REC-768 | Xác nhận API | ID9; amount 900000.00 note Paid; response CONFIRMED txn77 | Repository.confirm; kiểm tra request và response | POST đúng endpoint/payload; occurrence confirmed, linked txn77; cần bổ sung assertion ngoài transaction ID của baseline | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-11 | COND-REC-051, COND-REC-054, COND-REC-055 | P1 | Reuse+ | PASS |
| TC-IT-REC-769 | Parse forecast | Fixture ACTUAL, materialized, virtual; warning account1 -1.00 | Repository.forecast; đối chiếu fixture | Giữ loại event, projected balance, warning account/date/deficit | FR-REC-12, FR-REC-13 | BR-REC-15, BR-REC-18 | — | COND-REC-080, COND-REC-084 | P2 | Reuse+ | PASS |
| TC-IT-REC-770 | Tạo lịch | Rent expense 1000000 account1 category2 MONTHLY start 2027-01-01 end null | Điền form; submit; stub HTTP201 | POST đúng payload, không end_date; refresh REC; không financial refresh | FR-REC-01 | BR-REC-01, BR-REC-02, BR-REC-03, BR-REC-04 | DC-REC-01, DC-REC-02, DC-REC-03, DC-REC-04, DC-REC-05, DC-REC-06, DC-REC-07, DC-REC-08 | COND-REC-007, COND-REC-017, COND-REC-022, COND-REC-030, COND-REC-034, COND-REC-037 | P1 | New | PASS (partial FE) |
| TC-IT-REC-771 | Validation API | Tên 101 ký tự; stub 422 | Submit form hoặc repository/controller nếu FE chặn; ghi đường thực thi | Không success; hiển thị lỗi có thể hiểu; không refresh thành công | FR-REC-01 | — | DC-REC-01 | COND-REC-005 | P2 | New | PASS (partial FE) |
| TC-IT-REC-772 | Sửa lịch | Lịch 3; đổi amount 1000000 thành 900000 | Edit; save; ghi PATCH | Chỉ amount thay đổi; không transaction_type; refresh chi tiết | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-03, DC-REC-12 | COND-REC-063, COND-REC-066 | P1 | New | PASS (partial FE) |
| TC-IT-REC-773 | Xóa end date | Lịch 3 end 2027-02-01 | Clear end date; save | PATCH end_date:null; không trường không đổi | FR-REC-06 | BR-REC-02, BR-REC-11 | DC-REC-08 | COND-REC-037 | P2 | New | PASS (partial FE) |
| TC-IT-REC-774 | Pause | Lịch ACTIVE 3; response PAUSED | Tap pause; xác nhận dialog | POST /recurring-schedules/3/pause; refresh; hiển thị PAUSED | FR-REC-07 | BR-REC-12 | — | COND-REC-068 | P1 | New | PASS (partial FE) |
| TC-IT-REC-775 | Resume | Lịch PAUSED 3; response ACTIVE | Tap resume; xác nhận dialog | POST /recurring-schedules/3/resume; refresh ACTIVE | FR-REC-08 | BR-REC-13 | — | COND-REC-070 | P1 | New | PASS (partial FE) |
| TC-IT-REC-776 | Completed schedule | Lịch COMPLETED | Mở detail | Không pause/resume | FR-REC-07, FR-REC-08 | BR-REC-13 | — | COND-REC-071, COND-REC-072 | P2 | New | PASS |
| TC-IT-REC-777 | Skip trên lịch paused | Lịch PAUSED; kỳ PENDING 9; response SKIPPED | Mở detail kỳ; skip; xác nhận | POST /recurring-occurrences/9/skip; refresh SKIPPED; không financial refresh | FR-REC-04 | BR-REC-09 | — | COND-REC-058 | P2 | New | PASS (partial FE) |
| TC-IT-REC-778 | Reopen trên completed | Lịch COMPLETED; kỳ SKIPPED 9; response PENDING | Mở detail; reopen | POST /recurring-occurrences/9/reopen; refresh PENDING | FR-REC-05 | BR-REC-10 | — | COND-REC-061 | P2 | New | PASS (partial FE) |
| TC-IT-REC-779 | Suppressed | Kỳ SUPPRESSED | Mở detail | Read-only; không confirm/skip/reopen | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | COND-REC-060 | P2 | New | PASS |
| TC-IT-REC-780 | Confirm stale | Mở route confirm; kỳ trả về SUPPRESSED | Kiểm tra nút; thử submit nếu có | Không ghi giao dịch; nếu gửi API thì stub từ chối; ghi hành vi FE riêng | FR-REC-03 | BR-REC-07 | — | COND-REC-051 | P1 | New | OBSERVED — Q-REC-FE-02 |
| TC-IT-REC-781 | Create unknown | POST create lỗi mạng sau khi gửi | Submit; kiểm tra nút và thử lại với stub | OBSERVED: ghi unknown, số request và khả năng gửi lại; chính sách retry cần xác minh | FR-REC-01 | — | — | — | P1 | Characterization | OBSERVED — Q-REC-FE-03 |
| TC-IT-REC-782 | Confirm unknown | POST confirm lỗi mạng | Submit; thử tap lại | Unknown hiển thị; nút confirm khóa; có Refresh Status | FR-REC-03 | BR-REC-08 | — | COND-REC-052 | P1 | New | PASS |
| TC-IT-REC-783 | Reconcile confirmed | Sau lỗi mạng GET kỳ CONFIRMED txn77 | Refresh Status | Đi detail; không POST lần hai | FR-REC-03 | BR-REC-08 | — | COND-REC-052 | P1 | New | PASS (partial FE) |
| TC-IT-REC-784 | Reconcile suppressed | Sau lỗi mạng GET kỳ SUPPRESSED | Refresh Status; quan sát UI | Không mô tả SUPPRESSED là PENDING; không ghi giao dịch; ghi nhận khả năng retry | FR-REC-03 | BR-REC-07 | — | COND-REC-051 | P1 | New | FAIL — DEF-REC-002 |
| TC-IT-REC-785 | Mutation qua màn hình | Create lỗi mạng; chuyển sang confirm kỳ khác | Quan sát state và thao tác | OBSERVED: ghi lỗi/unknown có lan sang màn hình khác; không đặt chính sách mới | FR-REC-01, FR-REC-03 | — | — | — | P2 | Characterization | OBSERVED — Q-REC-FE-04 |
| TC-IT-REC-786 | Refresh liên module | Confirm thành công txn77; spy provider | Chạy mutation financial true; ghi tín hiệu | REC list/detail/report/forecast, Home, TXN, ACC, BUD, RPT được refresh; không suy ra số dư thật | FR-REC-03 | BR-REC-07, BR-REC-08 | — | COND-REC-051 | P1 | New | PASS (partial FE) |
| TC-IT-REC-787 | UI warning | Forecast account1 projected -1.00 warning deficit1.00 | Mở forecast screen | Hiển thị đúng account, ngày, số thiếu; không mutation | FR-REC-13 | BR-REC-15 | — | COND-REC-084 | P2 | New | PASS (partial FE) |
| TC-IT-REC-788 | Confirmed read-only | Kỳ CONFIRMED txn77 | Mở detail | Không skip/reopen; có linked transaction | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | COND-REC-059, COND-REC-062 | P2 | New | PASS |
| TC-IT-REC-789 | Chi tiết lịch | GET schedule3 fixture Rent monthly active | Mở detail; đối chiếu trường | Đúng tên, chu kỳ, trạng thái, số tiền, ngày | FR-REC-10 | — | — | COND-REC-074 | P2 | New | NOT RUN — NC-05 (ST) |
| TC-IT-REC-790 | Phân trang kỳ | Trang1 kỳ9,10; trang2 kỳ10,11 | load; loadMore qua repository stub HTTP | Query trang2 đúng; danh sách ID9,10,11 duy nhất | FR-REC-11 | — | — | COND-REC-118 | P2 | New | NOT RUN — NC-01 |

## Điểm tích hợp và dữ liệu trao đổi
| IP | Thành phần | Dữ liệu | TC IT (tiền tố TC-IT-REC-) |
|---|---|---|---|
| FE-REC-IP01 | Form → repository → HTTP | name,type,amount,account_id,category_id,frequency,start/end date | 770–773,781 |
| FE-REC-IP02 | Form → lookup ACC/CAT | ID, tên, cây danh mục | 770,772 |
| FE-REC-IP03 | Schedule controller → repository | page,status,pagination | 766 |
| FE-REC-IP04 | Occurrence controller → repository | page,state,items | 790 |
| FE-REC-IP05 | Schedule detail → repository | ID, snapshot | 767,789 |
| FE-REC-IP06 | Mutation → repository | ID, pause/resume, status | 774–776 |
| FE-REC-IP07 | Occurrence detail → repository | ID, snapshot, linked transaction | 779,788 |
| FE-REC-IP08 | Confirm → repository | ID, amount, account, date, note | 768,780,782 |
| FE-REC-IP09 | Skip/reopen → repository | ID, status | 777,778 |
| FE-REC-IP10 | Reconcile → detail provider | ID, status, transaction | 783,784 |
| FE-REC-IP11 | Mutation → REC providers | refresh IDs, state | 772,774,775,777,778,785,786 |
| FE-REC-IP12 | Mutation → Home/TXN/ACC/BUD/RPT | refresh signals | 786 |
| FE-REC-IP13 | Forecast → repository | events, balances, warnings | 769,787 |
| FE-REC-IP14 | Overview → report/forecast | counts, warnings | ST: overview rendering; chưa TC riêng, NC-05 |

## RTM và giới hạn
Bảng TC là ánh xạ trực tiếp FR/BR/DC/COND. FR-REC-02 chỉ có kiểm tra gián tiếp parse snapshot UT031; chưa chứng minh hiển thị hoặc sinh kỳ, scheduler thuộc backend. FR01,03–13 có TC frontend, mức bao phủ từng COND chỉ một phần nếu phụ thuộc server. Không tính độ bao phủ backend mới. Phân quyền, sinh kỳ, tính toán số dư, lịch sử, idempotency DB và dự báo thực tế thuộc backend/ST; không chạy lặp bằng stub. ST kiểm tra APK, điều hướng thực tế, luồng end-to-end và dữ liệu liên module. Các COND không có trong bảng không được tuyên bố bao phủ frontend; biến thể API không nhập được từ UI thuộc backend; các tổ hợp mở rộng NC-05. NV01/02: UT036–038 và IT771; NV03: IT781; NV04: IT780; NV05: IT784; NV06: IT785. Chưa kết luận defect. IT786 chỉ xác nhận refresh, không chứng minh kết quả tài chính. IT780 expected nghiệp vụ không ghi giao dịch cần backend/ST; stub chỉ chứng minh xử lý FE. 


### REC FE — Đối soát thực thi 25/12/2026

Run [51714925775](https://github.com/mpiceus/finmate/actions/runs/51714925775), commit f4f854b: 40 script, 39 runner pass, 1 fail; 41/43 TC thực thi (UT032/048 dùng chung script). Kết quả TC: 20 PASS trong phạm vi expected FE, 14 PASS một phần, 6 OBSERVED, 1 FAIL, 2 NOT RUN. PASS FE không đồng nghĩa bao phủ đầy đủ FR/BR/DC/COND hoặc backend. Giữ nguyên ánh xạ thiết kế; IT771 chưa chứng minh COND-REC-005 vì fixture 422 là amount=0 thay vì name 101.

Giới hạn: UT031 chưa so toàn bộ snapshot; UT046 action đầu cố ý lỗi; IT766 chưa assert path/query; IT770/772/773/774/775/777/778 chỉ hợp đồng HTTP, chưa form/refresh hoặc trạng thái lịch cha; IT771 chỉ mapping lỗi 422 amount; IT783 dùng route detail giả và chưa xác minh txn77; IT786 chỉ refresh dispatch, chưa assert invalidate report/forecast/detail; IT787 chỉ assert tiêu đề/account/icon, chưa ngày/số tiền. UT042/043 kiểm tra widget/callback, không chứng minh thao tác end-to-end. IT780/781/785 và UT036–038 là quan sát, không PASS nghiệp vụ. IT789 NC-05 chuyển ST kiểm tra đủ trường chi tiết; IT790 NC-01 tạm không chạy do cơ chế tương tự UT045, vẫn chưa bao phủ phân trang kỳ. Hai quyết định không chạy là đề xuất phạm vi, cần duyệt. Bằng chứng log CI có sẵn, ảnh minh chứng chưa có. Không đóng QA hoặc sửa sản phẩm.
