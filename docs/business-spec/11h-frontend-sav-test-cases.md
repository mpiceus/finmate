# SAV — Thiết kế UT/IT frontend

[Quy ước kết quả theo phiên bản](10b-test-baselines.md). Cột KQ V1 phản ánh trạng thái hiện có trong tài liệu, chưa audit SHA từng run; trạng thái gốc và evidence được giữ nguyên. Chưa tổng hợp/Chờ đối soát không phải kết quả thực thi. KQ V2 NOT RUN; phương án hồi quy chưa chốt.


Nhánh feature chỉ đọc; thực thi testing/frontend-sav. Core + Risk-based + Extended; 4 UT và 16 IT chọn bổ sung, ngoài baseline. Tất cả NOT RUN. Không gọi production. Fixture độc lập: goal1 Mua laptop, target 20000000.00, saved 5000000.00, remaining 15000000.00, progress 25%, IN_PROGRESS, start 2026-12-01, deadline 2027-12-31; account4 current 12000000, reserved 5000000, available 7000000; contribution2 5000000; expense category3. Completion fixture reserved 20000000. UT gọi model/draft trực tiếp; IT ProviderScope, controller/repository thật, Dio interceptor stub HTTP, spy method/path/payload/count, Completer cho pending. Fake repository chỉ ở ranh giới. Các giá trị response là fixture, không chứng minh backend. FUN trừ IT146–148 REL. Mọi ca chọn đều NOT RUN.

| TC | Đối tượng | Dữ liệu | Bước | Expected | FR | BR | DC | COND | Kỹ thuật | Ưu tiên | Nguồn | IP | Kết quả | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-UT-SAV-001 | Model | target 9999999999999.99 | Parse; compare decimal | Exact value | FR-SAV-01, FR-SAV-07 | BR-SAV-01 | DC-SAV-02 | COND-SAV-007 | BVA | P2 | Reuse+ | — | PASS | CHỌN | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-SAV-002 | Date parser | 2026-02-30 | Parse response; record result | Characterization; confirm response oracle Q-SAV-FE-01 | FR-SAV-07 | — | DC-SAV-03 | — | BVA | P2 | New | — | OBSERVED | CHỌN | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-SAV-003 | Draft | Existing deadline and description; clear both | Build changed payload | deadline:null and description:null; verify clear semantics | FR-SAV-08 | BR-SAV-02 | DC-SAV-04, DC-SAV-05 | COND-SAV-016, COND-SAV-021 | EP | P2 | New | — | PASS | CHỌN | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-SAV-004 | Model | COMPLETED | Read canMutate | false | FR-SAV-08 | BR-SAV-16 | — | COND-SAV-090 | STT | P2 | New | — | PASS | CHỌN | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-133 | Create | Default draft; saved=0 in response | Submit form; spy request; refresh list | POST correct draft; no saved_amount; show created goal | FR-SAV-01 | BR-SAV-01, BR-SAV-02 | DC-SAV-01, DC-SAV-02, DC-SAV-03, DC-SAV-04, DC-SAV-12 | COND-SAV-013, COND-SAV-018, COND-SAV-082 | EP | P2 | New | 01,02,03 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-134 | Validation | Name 101 characters | Submit; if sent stub 422 | No success; understandable error; retain draft | FR-SAV-01 | — | DC-SAV-01 | COND-SAV-005 | BVA | P2 | New | 01,03 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-135 | Edit | Goal1 target 21000000 | Save; spy PATCH | Correct ID and changed field; refresh detail | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | DC-SAV-02 | COND-SAV-086, COND-SAV-087 | STT | P2 | New | 01,02,03 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-136 | Contribution | Account4 amount 7000000 | Submit; stub updated goal and balances | Correct payload; saved 12000000; available 0; current unchanged in fixture | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09 | DC-SAV-06, DC-SAV-07 | COND-SAV-037, COND-SAV-043 | BVA | P1 | New | 01,03,04 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-137 | Contribution | 7000000.01 | Submit; if sent stub rejection | No success; retain draft and previous displayed balance | FR-SAV-02 | BR-SAV-07 | DC-SAV-07 | COND-SAV-038 | BVA | P1 | New | 01,03,04 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-138 | Release | Original2 amount 1000000 | Confirm; stub release and refreshed history | Correct original ID; no alternate account; saved 4000000; show separate release | FR-SAV-03, FR-SAV-04 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-10, DC-SAV-11 | COND-SAV-063, COND-SAV-071, COND-SAV-075 | EP | P1 | New | 01,03,04 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-139 | Release | Original2 remaining 5000000; release 5000000.01 | Submit; if sent stub rejection | No success; no false balance update | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | COND-SAV-065 | BVA | P1 | New | 01,03 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-140 | Detail | IN_PROGRESS saved=target=20000000 | Mount detail | 100%; still IN_PROGRESS; completion action available | FR-SAV-02, FR-SAV-14 | BR-SAV-25 | — | COND-SAV-044 | STT | P1 | New | 01,02 | PASS | CHỌN | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-141 | Detail | COMPLETED saved=0 remaining=0 progress=100 | Mount detail | No edit action; display completed and 100% | FR-SAV-05, FR-SAV-08 | BR-SAV-15, BR-SAV-16 | — | COND-SAV-081, COND-SAV-090 | STT | P1 | New | 01,02 | PASS | CHỌN | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-142 | Completion | Reserved 20000000; expenses 12000000 and 7000000 account4 category3 | Confirm; spy payload; stub COMPLETED and transaction IDs | Two correct expenses; completed UI; refresh dependent providers | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-26 | DC-SAV-13, DC-SAV-14, DC-SAV-15, DC-SAV-16 | COND-SAV-124, COND-SAV-126 | DT | P1 | New | 01,03,05,07 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-143 | Completion | Same source expenses 12000000 and 9000000 | Confirm; if sent stub rejection | No completion success; retain allocations | FR-SAV-14 | BR-SAV-22 | DC-SAV-13, DC-SAV-16 | COND-SAV-127 | BVA | P1 | New | 01,03,05 | PARTIAL | CHỌN | PARTIAL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-144 | Cancel | IN_PROGRESS goal1 | Confirm cancel; stub CANCELLED; spy refresh | Correct ID; canceled UI; record RPT refresh separately Q-SAV-FE-02 | FR-SAV-09 | BR-SAV-24 | — | COND-SAV-092 | STT | P1 | New | 01,03,04,07 | OBSERVED | CHỌN | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-145 | Refresh | Successful contribution fixture | Submit; observe ACC/BUD/Home/RPT providers | Record refresh and new fixture values; no claim of actual server balance; uncertain dependencies Q-SAV-FE-02 | FR-SAV-02 | BR-SAV-07, BR-SAV-09 | — | COND-SAV-043 | WB | P1 | New | 04,06,07 | PASS | CHỌN | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-146 | Pending | Contribution pending Completer | Submit twice before completion | One request while pending | FR-SAV-02 | — | — | COND-SAV-045 (partial FE) | WB | P1 | New | 01,02 | PASS | CHỌN | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-147 | Pending edit | Contribution pending Completer | Submit; change draft; submit again | One request while pending; if UI locks edits verify lock; controller characterization separately | FR-SAV-02 | — | — | COND-SAV-045 (partial FE) | WB | P1 | New | 01,02 | FAIL — DEF-SAV-002 | CHỌN | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-SAV-148 | Timeout | Contribution request timeout | Submit; inspect state and retry availability | No false success or automatic retry; retain draft; record manual retry policy Q-SAV-FE-03 | FR-SAV-02 | — | — | — | STT | P1 | Reuse+ | 01,03 | OBSERVED | CHỌN | OBSERVED | Chờ phân tích ảnh hưởng | NOT RUN |

## Điểm tích hợp và dữ liệu trao đổi
| IP-FE-SAV | Thành phần | Dữ liệu | IT (TC-IT-SAV-) |
|---|---|---|---|
| 01 | Screen / controller | draft, validation, submitting, error | 133–144,146–148 |
| 02 | Controller / repository | goal ID, filter, mutation, response | 133,135,140,141,146,147 |
| 03 | Repository / ApiClient / model | method, path, JSON, decimal, status | 133–139,142–144,148 |
| 04 | SAV / ACC | account ID, current/reserved/available | 136–138,144,145 |
| 05 | SAV / TXN / CAT | expenses, account/category IDs, transaction IDs | 142,143 |
| 06 | SAV / BUD | refresh signal, allocation fixture | 145 |
| 07 | SAV / RPT / Home | refresh signal | 142,144,145 |

## Baseline và phạm vi không chọn
Đọc và chạy frontend/test/saving_goals_test.dart trước. Parse model, enum, nullable, payload, repository response, malformed envelope, pagination, stale filter, ACC merge, validation/conflict/timeout: tái sử dụng assertion thực tế; chưa cấp PASS. Các biến thể biên phân trang, ngày nhuận, tên hợp lệ 1/100 ký tự, kiểu dữ liệu không nhập được từ UI, DB rollback/locking và quyền truy cập: NOT RUN — NC-05 (đại diện hoặc backend/ST). Các luồng cảnh báo, kế hoạch và đề xuất FR10–13: ưu tiên baseline nếu assertion đủ, nếu không ghi NOT RUN — NC-05/ST; không tuyên bố bao phủ đầy đủ. FR06–07 và FR04–05 cần đối chiếu baseline/IT138,140,141. Không tính bao phủ backend mới. Không suy diễn PASS từ CI xanh.

## Nghi vấn
- Q-SAV-FE-01: response ngày không tồn tại; UT002, xác nhận hợp đồng parse.
- Q-SAV-FE-02: refresh RPT khi hủy và dependency liên module; IT144–145, xác nhận trách nhiệm refresh.
- Q-SAV-FE-03: manual retry khi outcome unknown; IT148, xác nhận chính sách reconcile.
- IT147 kiểm chứng mất khóa pending; chưa kết luận defect. Đối chiếu bug hiện có trước khi tạo mới.

RTM cục bộ là các cột FR/BR/DC/COND; ánh xạ chỉ phần FE. Cần đối soát baseline theo từng dataset, chỉ mục và RTM chung trước khi chốt thiết kế.

## Baseline — ánh xạ ứng viên tái sử dụng
Mỗi dòng là nhóm assertion baseline, không phải bằng chứng PASS; khi thực thi tách dataset độc lập nếu cần. Không viết lại script. Controller mutation error baseline chỉ hỗ trợ IT148 một phần.

| TC | Script/nhóm | Assertion cần đối chiếu | FR-SAV | COND-SAV (một phần FE) | Trạng thái |
|---|---|---|---|---|---|
| TC-UT-SAV-005 | nullable dates exact decimals lifecycle | deadline null; target 1000.00; progress 25%; CANCELLED; ACTIVE throws | 07,05 | 084,080 | PASS — Reuse; V1 CI 51874915729 |
| TC-UT-SAV-006 | draft payloads | changed name only; contribution and release payload; prohibited fields | 01,02,03,08 | 082,068 | PASS — Reuse; V1 CI 51874915729 |
| TC-IT-SAV-149 | API contracts read | list ID1; detail name New Home; summary saved 250.00; forecast/reservations/history assertions | 04,05,06,07,10,11 | 074,075,084 | PASS — Reuse; V1 CI 51874915729 |
| TC-IT-SAV-150 | API mutation unwrap | contribution ID2; release isRelease; completion response assertion | 02,03,14 | 063,120 | PASS — Reuse; V1 CI 51874915729 |
| TC-IT-SAV-151 | malformed envelope | HTTP200 invalid envelope rejected | 07 | — | PASS — Reuse; V1 CI 51874915729 |
| TC-IT-SAV-152 | pagination | deduplicated goal IDs | 06 | — | PASS — Reuse; V1 CI 51874915729 |
| TC-IT-SAV-153 | filter race | latest response ID2 | 06 | — | PASS — Reuse; V1 CI 51874915729 |
| TC-IT-SAV-154 | ACC join widget | BIDV identity; masked number; 1000/200/800 values; no exception | 02 | 025 | PASS — Reuse; V1 CI 51874915729 |
| TC-IT-SAV-155 | responsive card widget | entry key; 25.00% saved; no exception | 05,06 | 080 | PASS — Reuse; V1 CI 51874915729 |

Tổng tạm: 29 nhóm TC (6 UT, 23 IT), 20 nhóm bổ sung và 9 nhóm baseline; chưa tách dataset. IT149–151 IP03; IT152–153 IP02; IT154 IP04; IT155 IP01. Không coi nhóm assertion là kết quả từng dataset.

## Đồng bộ QA
[14-qa-log.md](14-qa-log.md): Q-SAV-FE-01 → UT002; Q-SAV-FE-02 → IT144–145; Q-SAV-FE-03 → IT148; Q-SAV-FE-04 → IT146–147. Q-SAV-FE-04 CLOSED — DEF-SAV-002; ba nghi vấn còn lại OPEN.

## Kiểm tra đồng bộ 25/12/2026
29/29 mã nhóm TC xuất hiện trong RTM SAV FE; không trùng nội bộ hoặc bảng SAV backend; 4 QA OPEN; chỉ mục và IP đã liên kết. Chưa audit đầy đủ từng assertion/COND, chưa tách dataset baseline, chưa chạy. Trước thực thi cần chốt SHA nguồn FE thực tế, đối chiếu feature/frontend và nhánh test chung, kiểm tra baseline CI; không merge vào production. Các oracle QA chưa chốt chỉ characterization, không cấp defect tự động.

## Chốt phiên bản thực thi V1
Theo yêu cầu thống nhất toàn bộ FE, dùng `testing/frontend-sav-v1` từ `feature` commit `fbc98e78f0f35935d60596e8051456f697c251f5`. Đối chiếu blob/tree SAV, AUT, pubspec.yaml, pubspec.lock và baseline SAV giống các nhánh test BUD/TXN/REC. Workflow commit `0957bddcb03cee212da3cae5c79be96955e7ae17`. Nhánh `testing/frontend-sav` từ frontend không dùng làm bằng chứng V1; giữ nguyên để tránh reset lịch sử. Google Auth và AI bổ sung thuộc phạm vi hồi quy V2. Chưa ghi nhận kết quả thực thi.


## Evidence V1 — xác minh pending edit

CI [51874915729](https://github.com/mpiceus/finmate/actions/runs/51874915729), job 160380507745, commit 4d7de4e8110b899669f352a7cc599aad15548c62, testing/frontend-sav-v1: 33 script chạy thành công. TC146 PASS (1 request khi bấm lặp không sửa); TC147 FAIL (widget sửa 100.00 thành 200.00 khi pending, unlocked=true requests=2). DEF-SAV-002, Q-SAV-FE-04 CLOSED. Fake repository, chưa xác nhận DB. Các dòng NOT RUN khác là trạng thái tài liệu chưa đối soát, không phải kết luận chưa thực thi. V2 NOT RUN.


### Kết quả thực thi V1 (đối soát 26/12/2026)

- CI [51874915729](https://github.com/mpiceus/finmate/actions/runs/51874915729), commit `4d7de4e8110b899669f352a7cc599aad15548c62`: 33 script hoàn tất thành công; không đồng nghĩa mọi TC nghiệp vụ PASS.
- 29 nhóm TC: 16 PASS (trong phạm vi assertion FE), 9 PARTIAL, 3 OBSERVED, 1 FAIL (DEF-SAV-002). V2 chưa chạy. Các nhóm baseline tái sử dụng, không tính số script thành số TC độc lập.
- PARTIAL: 133/135/136/138/142 kiểm tra payload và response giả lập, chưa xác nhận toàn bộ UI/refresh; 134/137/139/143 kiểm tra phản hồi từ chối giả lập và trạng thái controller, chưa xác nhận toàn bộ UI hoặc DB. Không suy diễn PASS toàn bộ expected.
- IT145: PASS phạm vi cập nhật SAV reservations, Home, BUD và tín hiệu RPT; ACC không cần tải lại chỉ vì số tiền dành riêng thay đổi, model Account chỉ có currentBalance.
- UT002: API giả lập 30/02/2026 bị chuẩn hóa thành 02/03/2026; Q-SAV-FE-01 mở, đề xuất chấp nhận rủi ro thấp vì resource backend xuất ngày bằng toDateString.
- IT144: thiếu tín hiệu RPT sau hủy; router giữ tab bằng indexedStack. Script UI bổ sung commit fbddc045 đang chờ kết quả [CI 51879893357](https://github.com/mpiceus/finmate/actions/runs/51879893357); chưa cấp defect mới.
- IT148: giữ draft, không tự retry; retry thủ công tạo lần gọi thứ hai; Q-SAV-FE-03 mở, chưa xác minh DB và oracle chống lặp.
- IT147: widget xác nhận mở khóa khi sửa draft đang gửi, hai lần gọi repository; FAIL dù script characterization xanh. Không khẳng định DB ghi trùng.
- IT144 fixture dùng trạng thái CANCELLED (không phải CANCELED). Không sửa logic sản phẩm.
