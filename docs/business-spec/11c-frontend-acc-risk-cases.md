# ACC Frontend — đợt kiểm thử rủi ro 1
Mã tiếp nối ACC backend (UT đến 012, IT đến 157 tại thời điểm rà soát). Fixture độc lập, fake repository, không gọi backend. Trạng thái tất cả NOT RUN trước thực thi. Đây là phần bổ sung, không phải RTM toàn module.
| TC | Căn cứ | Tiền điều kiện / dữ liệu | Bước | Expected | Kỹ thuật / ưu tiên |
|---|---|---|---|---|---|
| TC-UT-ACC-013 | FR-ACC-03, COND-ACC-078/079; NV1 | ACTIVE trang 1/2; trang 2 pending; INACTIVE trang 1/2 | load, loadMore, đổi filter, hoàn tất response cũ | chỉ dữ liệu INACTIVE, không còn loadingMore, có thể tải trang tiếp | WB/ST P2 |
| TC-UT-ACC-014 | FR-ACC-05; NV2 | summary pending, danh sách ACTIVE đã tải | đổi filter INACTIVE, hoàn tất summary | summary hoàn tất, không loading vô hạn | WB/ST P2 |
| TC-IT-ACC-158 | FR-ACC-02, DC-ACC-06; NV8 | form tạo REGULAR, tên A, Bank, 00123, số dư trống | nhập, lưu | form không từ chối vì số dư trống; gọi repository một lần, payload bỏ initial_balance hoặc 0 hợp lệ | EP P2 |
| TC-UT-ACC-015 | DC-ACC-08, FR-ACC-06 | nguồn hợp lệ, draft không đổi | edit | trả nguồn cũ, không PATCH | WB P2 |
| TC-UT-ACC-016 | DC-ACC-04/07, FR-ACC-02 | số tài khoản 00123 | createPayload | giữ chuỗi 00123; không có current_balance, user_id, status, account_id | WB P2 |
## Điểm tích hợp
IP-FE-ACC-01: AccountFormScreen → AccountMutationController → AccountsRepository; dữ liệu AccountDraft, payload tạo, kết quả Account/lỗi; TC-IT-ACC-158. Fake tại repository; không xác nhận DB/API thực.
## Nghi vấn và giới hạn
NV1/NV2: accounts_controller.dart load/changeFilter/loadMore/unawaitedSummary; oracle khả năng hoàn tất thao tác và tải dữ liệu theo FR, không tạo BR mới. NV8: account_form_screen.dart _money; DC-ACC-06 cho phép không nhập khi tạo. NV4/NV10/NV11 chưa chốt oracle giao diện. Các ca khác tiếp tục thiết kế; chưa tuyên bố bao phủ đầy đủ.

## Đợt 2 — IT form
Fixture form REGULAR, A/Bank/00123/0; thay đúng dữ liệu nêu, nhấn Add Account, kiểm tra repository và UI. Fake 422 chỉ xác nhận xử lý frontend, không xác nhận backend validation. IP-FE-ACC-01. Tất cả NOT RUN.
| TC | Căn cứ | Dữ liệu | Expected | Kỹ thuật / ưu tiên |
|---|---|---|---|---|
| TC-IT-ACC-159 | DC-ACC-01 | Tên rỗng | Không request | EP/BVA/WB P2 |
| TC-IT-ACC-160 | DC-ACC-03 | Ngân hàng rỗng | Không request | EP/BVA/WB P2 |
| TC-IT-ACC-161 | DC-ACC-04 | Số tài khoản rỗng | Không request | EP/BVA/WB P2 |
| TC-IT-ACC-162 | DC-ACC-06 | 0 | Payload giữ 0 | EP/BVA/WB P1 |
| TC-IT-ACC-163 | DC-ACC-06 | 0.01 | Payload giữ 0.01 | EP/BVA/WB P1 |
| TC-IT-ACC-164 | DC-ACC-06 | 9999999999999.99 | Payload giữ chính xác | EP/BVA/WB P1 |
| TC-IT-ACC-165 | DC-ACC-06 | -0.01 | Không request | EP/BVA/WB P1 |
| TC-IT-ACC-166 | DC-ACC-06 | 10000000000000 | Không request | EP/BVA/WB P1 |
| TC-IT-ACC-167 | DC-ACC-06 | 0.001 | Không request | EP/BVA/WB P1 |
| TC-IT-ACC-168 | DC-ACC-06 | abc | Không request | EP/BVA/WB P1 |
| TC-IT-ACC-169 | FR-ACC-02 / NV3 | Hai tap khi request pending | Một request | EP/BVA/WB P1 |
| TC-IT-ACC-170 | DC-ACC-01 | Tên 101 ký tự; fake 422 | Lỗi đúng trường, giữ form | EP/BVA/WB P2 |
| TC-IT-ACC-171 | DC-ACC-03 | Ngân hàng 101 ký tự; fake 422 | Lỗi đúng trường, giữ form | EP/BVA/WB P2 |
| TC-IT-ACC-172 | DC-ACC-04 | Số tài khoản 51 ký tự; fake 422 | Lỗi đúng trường, giữ form | EP/BVA/WB P2 |
