# ACC Frontend — đợt kiểm thử rủi ro 1

[Quy ước kết quả theo phiên bản](10b-test-baselines.md). Cột KQ V1 phản ánh trạng thái hiện có trong tài liệu, chưa audit SHA từng run; trạng thái gốc và evidence được giữ nguyên. Chưa tổng hợp/Chờ đối soát không phải kết quả thực thi. KQ V2 NOT RUN; phương án hồi quy chưa chốt.

Mã tiếp nối ACC backend (UT đến 012, IT đến 157 tại thời điểm rà soát). Fixture độc lập, fake repository, không gọi backend. Trạng thái tất cả NOT RUN trước thực thi. Đây là phần bổ sung, không phải RTM toàn module.
| TC | Căn cứ | Tiền điều kiện / dữ liệu | Bước | Expected | Kỹ thuật / ưu tiên | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|
| TC-UT-ACC-013 | FR-ACC-03, COND-ACC-078/079; NV1 | ACTIVE trang 1/2; trang 2 pending; INACTIVE trang 1/2 | load, loadMore, đổi filter, hoàn tất response cũ | chỉ dữ liệu INACTIVE, không còn loadingMore, có thể tải trang tiếp | WB/ST P2 | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-014 | FR-ACC-05; NV2 | summary pending, danh sách ACTIVE đã tải | đổi filter INACTIVE, hoàn tất summary | summary hoàn tất, không loading vô hạn | WB/ST P2 | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-158 | FR-ACC-02, DC-ACC-06; NV8 | form tạo REGULAR, tên A, Bank, 00123, số dư trống | nhập, lưu | form không từ chối vì số dư trống; gọi repository một lần, payload bỏ initial_balance hoặc 0 hợp lệ | EP P2 | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-015 | DC-ACC-08, FR-ACC-06 | nguồn hợp lệ, draft không đổi | edit | trả nguồn cũ, không PATCH | WB P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-016 | DC-ACC-04/07, FR-ACC-02 | số tài khoản 00123 | createPayload | giữ chuỗi 00123; không có current_balance, user_id, status, account_id | WB P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
## Điểm tích hợp
IP-FE-ACC-01: AccountFormScreen → AccountMutationController → AccountsRepository; dữ liệu AccountDraft, payload tạo, kết quả Account/lỗi; TC-IT-ACC-158. Fake tại repository; không xác nhận DB/API thực.
## Nghi vấn và giới hạn
NV1/NV2: accounts_controller.dart load/changeFilter/loadMore/unawaitedSummary; oracle khả năng hoàn tất thao tác và tải dữ liệu theo FR, không tạo BR mới. NV8: account_form_screen.dart _money; DC-ACC-06 cho phép không nhập khi tạo. NV4/NV10/NV11 chưa chốt oracle giao diện. Các ca khác tiếp tục thiết kế; chưa tuyên bố bao phủ đầy đủ.

## Đợt 2 — IT form
Fixture form REGULAR, A/Bank/00123/0; thay đúng dữ liệu nêu, nhấn Add Account, kiểm tra repository và UI. Fake 422 chỉ xác nhận xử lý frontend, không xác nhận backend validation. IP-FE-ACC-01. Tất cả NOT RUN.
| TC | Căn cứ | Dữ liệu | Expected | Kỹ thuật / ưu tiên | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|
| TC-IT-ACC-159 | DC-ACC-01 | Tên rỗng | Không request | EP/BVA/WB P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-160 | DC-ACC-03 | Ngân hàng rỗng | Không request | EP/BVA/WB P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-161 | DC-ACC-04 | Số tài khoản rỗng | Không request | EP/BVA/WB P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-162 | DC-ACC-06 | 0 | Payload giữ 0 | EP/BVA/WB P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-163 | DC-ACC-06 | 0.01 | Payload giữ 0.01 | EP/BVA/WB P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-164 | DC-ACC-06 | 9999999999999.99 | Payload giữ chính xác | EP/BVA/WB P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-165 | DC-ACC-06 | -0.01 | Không request | EP/BVA/WB P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-166 | DC-ACC-06 | 10000000000000 | Không request | EP/BVA/WB P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-167 | DC-ACC-06 | 0.001 | Không request | EP/BVA/WB P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-168 | DC-ACC-06 | abc | Không request | EP/BVA/WB P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-169 | FR-ACC-02 / NV3 | Hai tap khi request pending | Một request | EP/BVA/WB P1 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-170 | DC-ACC-01 | Tên 101 ký tự; fake 422 | Lỗi đúng trường, giữ form | EP/BVA/WB P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-171 | DC-ACC-03 | Ngân hàng 101 ký tự; fake 422 | Lỗi đúng trường, giữ form | EP/BVA/WB P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-172 | DC-ACC-04 | Số tài khoản 51 ký tự; fake 422 | Lỗi đúng trường, giữ form | EP/BVA/WB P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

## Đợt 3 — IT hợp đồng và cập nhật
Fixture HTTP interceptor trả envelope giả lập, không kết nối mạng; gọi repository thật và kiểm tra request/response. TC 180–181 dùng controller/provider thật và fake repository. Tất cả NOT RUN.
| TC | Căn cứ | Dữ liệu | Expected | Ưu tiên | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|
| TC-IT-ACC-173 | FR-ACC-03 | ACTIVE page 2 | GET /accounts; status ACTIVE, page 2, per_page 15 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-174 | FR-ACC-03 | INACTIVE page 1 | GET /accounts; status INACTIVE | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-175 | FR-ACC-03 | ALL page 1 per_page 100 | GET /accounts; omit status | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-176 | FR-ACC-05 | summary active 100 all 150 | GET /accounts/summary; preserve both totals | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-177 | FR-ACC-04 | id 7 | GET /accounts/7; response id 7 | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-178 | FR-ACC-02 | REGULAR payload | POST /accounts; exact payload and response | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-179 | FR-ACC-06 | id 7 rename | PATCH /accounts/7; only name | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-180 | FR-ACC-08, BR-ACC-10 | INACTIVE source 3 | PATCH ACTIVE; list reload; detail invalidation; Home signal | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-181 | FR-ACC-07, BR-ACC-11 | 409 on deactivate | No success result or Home refresh; preserve error | P2 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
IP-FE-ACC-02: Repository → ApiClient → Dio, method/path/query/payload → envelope JSON → Account/AccountPage/AccountSummary (173–179).
IP-FE-ACC-03: MutationController → Repository → AccountsController/detail provider/HomeRefreshSignal, status payload → Account/error → refresh state (180–181).

## Đợt 4 — IT giao diện trạng thái
Fixture detail REGULAR ACTIVE id 1 hoặc INACTIVE id 3; fake repository, summary hoàn tất. Mỗi ca mở detail, chọn thao tác, xác nhận/hủy theo bảng, kiểm tra payload và UI. P2, ST/WB, NOT RUN.
| TC | Căn cứ | Thao tác | Expected | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|
| TC-IT-ACC-182 | FR-ACC-07 | Deactivate rồi Cancel | Không PATCH, giữ ACTIVE | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-183 | FR-ACC-07, BR-ACC-11 | Xác nhận Deactivate | PATCH INACTIVE một lần; UI Reactivate | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-184 | FR-ACC-08 | Xác nhận Reactivate | PATCH ACTIVE một lần; UI Deactivate | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-185 | BR-ACC-09 | Detail CASH | Không có nút đổi trạng thái | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-186 | FR-ACC-07, NV9 | Xác nhận hai lần khi PATCH đầu pending | Tối đa một PATCH; kiểm chứng rủi ro đồng thời, chưa kết luận defect nếu oracle chưa duyệt | FAIL | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-187 | FR-ACC-07 | PATCH lỗi mạng | Cảnh báo kết quả chưa rõ, không báo thành công | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
IP-FE-ACC-04: AccountDetailScreen → dialog → MutationController → Repository → detail provider → UI; Account/status, xác nhận boolean, payload status, Account/error.

## Đợt 5 — danh sách và lookup
Fixture repository giả lập; mỗi ca độc lập. P2, EP/ST/WB, NOT RUN.
| TC | Căn cứ | Dữ liệu / bước | Expected | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|
| TC-IT-ACC-188 | FR-ACC-03 | ACTIVE có id 1; đổi INACTIVE có id 3 | UI chỉ hiện id 3 | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-189 | FR-ACC-03 | INACTIVE rỗng; Show Active | Hiện empty state rồi danh sách ACTIVE | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-190 | FR-ACC-03 | GET lỗi mạng một lần; Try Again | Hiện lỗi rồi danh sách thành công | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-191 | FR-ACC-03 | ACTIVE trang 1/2; Load More | Hiện cả hai nguồn; hết nút tải thêm | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-ACC-017 | FR-ACC-03 | Trang 2 lỗi lần đầu; gọi loadMore lại | Giữ trang 1, giải phóng loading, retry thành công | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-ACC-192 | FR-ACC-03, BR-ACC-10/11 | Lookup ALL hai trang, ACTIVE và INACTIVE | Map đủ ID, yêu cầu per_page 100; không suy diễn picker cho phép INACTIVE | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
IP-FE-ACC-05: AccountsScreen → AccountsController → Repository → AccountPage → AccountCard/empty/error; filter, page, danh sách, lỗi.
IP-FE-ACC-06: accountLookupProvider → Repository → map ID/Account cho consumer liên module; chỉ kiểm tra lookup, chưa kiểm tra picker thực tế.

## Kết quả thực thi 24/12/2026
Build 09532dabf89dc2c59a7a4d2087b491ae46e4beae; [run 51589574058](https://github.com/mpiceus/finmate/actions/runs/51589574058). 66 tests: 62 PASS, 4 FAIL; baseline 26 PASS; bổ sung UT 3/5 PASS, IT 33/35 PASS. Kết quả dưới đây thay thế trạng thái NOT RUN lúc thiết kế.
| TC | Kết quả | Liên kết |
|---|---|---|
| TC-UT-ACC-013 | FAIL | DEF-ACC-002 |
| TC-UT-ACC-014 | FAIL | DEF-ACC-002 |
| TC-UT-ACC-015 | PASS | — |
| TC-UT-ACC-016 | PASS | — |
| TC-UT-ACC-017 | PASS | — |
| TC-IT-ACC-158 | FAIL | DEF-ACC-003 |
| TC-IT-ACC-159 | PASS | — |
| TC-IT-ACC-160 | PASS | — |
| TC-IT-ACC-161 | PASS | — |
| TC-IT-ACC-162 | PASS | — |
| TC-IT-ACC-163 | PASS | — |
| TC-IT-ACC-164 | PASS | — |
| TC-IT-ACC-165 | PASS | — |
| TC-IT-ACC-166 | PASS | — |
| TC-IT-ACC-167 | PASS | — |
| TC-IT-ACC-168 | PASS | — |
| TC-IT-ACC-169 | PASS | — |
| TC-IT-ACC-170 | PASS | — |
| TC-IT-ACC-171 | PASS | — |
| TC-IT-ACC-172 | PASS | — |
| TC-IT-ACC-173 | PASS | — |
| TC-IT-ACC-174 | PASS | — |
| TC-IT-ACC-175 | PASS | — |
| TC-IT-ACC-176 | PASS | — |
| TC-IT-ACC-177 | PASS | — |
| TC-IT-ACC-178 | PASS | — |
| TC-IT-ACC-179 | PASS | — |
| TC-IT-ACC-180 | PASS | — |
| TC-IT-ACC-181 | PASS | — |
| TC-IT-ACC-182 | PASS | — |
| TC-IT-ACC-183 | PASS | — |
| TC-IT-ACC-184 | PASS | — |
| TC-IT-ACC-185 | PASS | — |
| TC-IT-ACC-186 | FAIL | Q-ACC-FE-01 (oracle chưa chốt) |
| TC-IT-ACC-187 | PASS | — |
| TC-IT-ACC-188 | PASS | — |
| TC-IT-ACC-189 | PASS | — |
| TC-IT-ACC-190 | PASS | — |
| TC-IT-ACC-191 | PASS | — |
| TC-IT-ACC-192 | PASS | — |
Không sửa sản phẩm; không xác nhận backend thực. RTM tập trung và mapping baseline còn cần rà soát.
