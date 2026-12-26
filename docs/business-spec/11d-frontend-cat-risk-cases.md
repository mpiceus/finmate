# CAT Frontend — thiết kế UT/IT bổ sung

[Quy ước kết quả theo phiên bản](10b-test-baselines.md). Cột KQ V1 phản ánh trạng thái hiện có trong tài liệu, chưa audit SHA từng run; trạng thái gốc và evidence được giữ nguyên. Chưa tổng hợp/Chờ đối soát không phải kết quả thực thi. KQ V2 NOT RUN; phương án hồi quy chưa chốt.


Phạm vi Core + Risk-based + Extended; feature là nguồn sản phẩm, testing/frontend-cat đã thực thi. Fixture độc lập, fake repository/HTTP, không gọi backend. UT cô lập draft/controller; IT phối hợp thành phần thật tại FE. Mã tiếp nối UT033 và IT181 theo 11-test-cases.md. Không thay đổi đặc tả.

| TC | Căn cứ | Tiền điều kiện, dữ liệu và bước | Expected | Kỹ thuật / ưu tiên | Điểm tích hợp | Trạng thái | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|---|
| TC-UT-CAT-034 | FR-CAT-04; DC-CAT-04; COND-CAT-022 | Draft gốc WANT; clearNeedType; changedPayload | need_type:null | WB P2 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-035 | FR-CAT-04; DC-CAT-05; COND-CAT-025 (liên quan) | Gốc parentId=2; clearParent; changedPayload | parent_category_id:null | WB P2 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-036 | FR-CAT-04 | Draft giống gốc id=5; edit | Không PATCH; trả gốc | WB P3 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-037 | FR-CAT-06 | EXPENSE trang 1/2; trang 2 pending; đổi INCOME; hoàn tất response cũ | Chỉ INCOME; không loadingMore | ST P2 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-038 | FR-CAT-06 | Trang 2 lỗi mạng một lần; retry | Giữ trang 1; retry thành công | ST P2 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-039 | FR-CAT-02; NV-CAT-03 | POST pending; updateDraft tên B | isSubmitting vẫn true; oracle độ tin cậy cần chốt nếu FAIL | WB P2 | — | FAIL — Q-CAT-FE-01 | FAIL — Q-CAT-FE-01 | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-UT-CAT-040 | FR-CAT-06; COND-CAT-042 | Cây 1→2→3; openChildren 1,2; goToDepth(0) | visible lần lượt 2,3,1 | ST P2 | — | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-182 | FR-CAT-02; DC-CAT-01; COND-CAT-007 | Form tên rỗng; submit | Lỗi required; 0 POST | EP P2 | IP-FE-CAT-01 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-183 | FR-CAT-02; DC-CAT-01; COND-CAT-005 | Tên 100 ký tự A; submit | POST tên đủ 100 | BVA P2 | IP-FE-CAT-01 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-184 | FR-CAT-02; DC-CAT-01; COND-CAT-008 | Nhập 101 ký tự A; submit | Không gửi tên >100; cho phép giới hạn input | BVA P2 | IP-FE-CAT-01 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-185 | FR-CAT-02; COND-CAT-011/021/025 | Tên Food; EXPENSE; WANT; không cha; submit | POST đúng tên/type/need_type, không parent | DT P2 | IP-FE-CAT-01 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-186 | FR-CAT-02; COND-CAT-010/035 | Tên Salary; INCOME; submit | POST đúng type; không need_type | DT P2 | IP-FE-CAT-01 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-187 | FR-CAT-03; COND-CAT-034 | EXPENSE chọn cha 2; đổi INCOME | parentId null; không giữ cha cũ | ST P2 | IP-FE-CAT-06 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-188 | FR-CAT-04; COND-CAT-037; NV-CAT-01 | Edit icon food; tìm thao tác đổi sang transport; lưu | Có thao tác đổi icon và PATCH giá trị mới; key hợp lệ theo fixture | EP P2 | IP-FE-CAT-01 | FAIL — DEF-CAT-001 | FAIL — DEF-CAT-001 | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-189 | FR-CAT-02; NV-CAT-03 | POST pending; sửa tên; thử submit lần 2 | Chỉ 1 POST; oracle chống lặp cần chốt nếu FAIL | ST P2 | IP-FE-CAT-01 | FAIL — Q-CAT-FE-01 | FAIL — Q-CAT-FE-01 | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-190 | FR-CAT-03; COND-CAT-032 | Cha id2 thuộc id1; tạo con tên C | POST parent_category_id=2, cùng type | EP P2 | IP-FE-CAT-06 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-191 | FR-CAT-04; COND-CAT-030/031/034 | Edit id1; hậu duệ 2,3; gốc khác 4; mở chọn cha | Không có 1,2,3; có 4 | DT P2 | IP-FE-CAT-06 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-192 | FR-CAT-06; COND-CAT-042 | Picker cây A→B→C; mở A,B; chọn C | Callback id3; breadcrumb A > B > C khi rebuild | ST P2 | IP-FE-CAT-07 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-193 | FR-CAT-06 | Picker cây A→B→Coffee, nhánh X; tìm coffee | Có nhánh A/B/Coffee; không X | EP P3 | IP-FE-CAT-07 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-194 | FR-CAT-05; BR-CAT-06; COND-CAT-040 | Picker nhận cây có node unavailable; thử chọn | Không chọn node unavailable; characterization cho tới khi xác minh consumer | DT P1 | IP-FE-CAT-07 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-195 | FR-CAT-06 | getTree INCOME ACTIVE; HTTP giả lập | GET /categories type=INCOME,status=ACTIVE,tree=true | WB P2 | IP-FE-CAT-02 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-196 | FR-CAT-06 | getTree EXPENSE ALL; HTTP giả lập | GET /categories type=EXPENSE,tree=true; không status | WB P2 | IP-FE-CAT-02 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-197 | FR-CAT-05; COND-CAT-039 (liên quan) | Detail id5 ACTIVE; confirm deactivate; HTTP 204 | DELETE /categories/5; không lỗi parse | ST P2 | IP-FE-CAT-05 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-198 | FR-CAT-04 | Edit id5; provider detail/tree/selector/paged đã có cache; thành công | Invalidate cache liên quan; refresh list; dữ liệu mới khi đọc lại | WB P2 | IP-FE-CAT-05 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-199 | FR-CAT-07; COND-CAT-043; NV-CAT-04 | Detail id3 parentId2; tree lỗi mạng | Không khẳng định No parent; báo chưa tải được cha | EP P2 | IP-FE-CAT-04 | FAIL — DEF-CAT-002 | FAIL — DEF-CAT-002 | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-200 | FR-CAT-05 | Detail ACTIVE; mở confirm; Cancel | 0 DELETE | ST P2 | IP-FE-CAT-04 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-201 | FR-CAT-05; BR-CAT-06/07 | Detail cha có con; mở confirm | Cảnh báo con có thể không khả dụng; không đổi dữ liệu trước confirm | DT P2 | IP-FE-CAT-04 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-202 | FR-CAT-05; COND-CAT-040 | Confirm DELETE; fake detail sau mutation INACTIVE/unavailable | UI hiện INACTIVE và Unavailable | ST P2 | IP-FE-CAT-05 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |
| TC-IT-CAT-203 | FR-CAT-05; DC-CAT-09 | Detail INACTIVE; Reactivate; fake response ACTIVE | PATCH status ACTIVE; UI theo response | ST P2 | IP-FE-CAT-05 | PASS | PASS | Chờ phân tích ảnh hưởng | NOT RUN |

## Điểm tích hợp
| ID | Thành phần | Dữ liệu |
|---|---|---|
| IP-FE-CAT-01 | Form → Draft → Mutation → Repository | name/type/icon/need_type/parent_id, payload, lỗi |
| IP-FE-CAT-02 | Repository → ApiClient → Model | method/path/query/JSON/error |
| IP-FE-CAT-03 | Controller → Repository → Screen | tree/filter/path/load state |
| IP-FE-CAT-04 | Detail + Tree provider → DetailScreen | id/parent/children/status/availability |
| IP-FE-CAT-05 | Mutation → Repository → provider invalidation | payload/result/cache refresh |
| IP-FE-CAT-06 | TreeProvider → Form → parent selector | same-type tree/excluded IDs/parent ID |
| IP-FE-CAT-07 | Tree/selector → hierarchical picker → consumer | category ID/type/availability/breadcrumb |

## Tái sử dụng và giới hạn
categories_test.dart: model/envelope, draft, descendants, stale tree, pagination dedup, selector filtering, typed errors, mutation payloads, responsive, detail availability, type lock, income switch, nested create, icon fallback. Không chạy lại bằng script trùng; baseline chạy cùng bộ mới. IT197 mở rộng DELETE baseline bằng luồng xác nhận UI; IT191 mở rộng loại trừ hậu duệ nhiều cấp. Không xác nhận DB/ownership/history, seed mặc định, auth, validation JSON sai kiểu tại FE; backend/AUT/ST phụ trách. NV-CAT-05/06 chưa chốt oracle, không kết luận lỗi. IT194 đã dùng TransactionCategoryDropdown thực, PASS CI #8; chỉ xác nhận FE. Các điều kiện liên quan chỉ bao phủ phần FE. Đã thực thi; kết quả CI #8 dưới đây thay thế trạng thái thiết kế.

## Chốt thực thi CAT — 25/12/2026
CI #8 [run 51701255390](https://github.com/mpiceus/finmate/actions/runs/51701255390), build 71c9b58b773825238e4ac1f0b54dbc4d24473d66, [log](https://github.com/mpiceus/finmate/actions/runs/51701255390/artifacts/17815071772). 55 tests, 51 PASS, 4 FAIL, 0 BLOCKED; baseline 26/26, UT 6/7, IT 19/22. IT198 PASS sau sửa assertion kiểm tra dữ liệu/cache thay vì identity notifier; không defect. UT039/IT189 cùng QA pending; IT188/199 defect FE, không chứng minh DB. IT188 log không thấy transport; source edit chỉ hiển thị icon tĩnh, không có control đổi icon. IT199 tree lỗi nhưng parentId=2, UI No parent. Không sửa sản phẩm. Không chạy thêm trong phạm vi đã chọn; ST kiểm tra luồng thật liên module. Severity/Priority đề xuất S3/P2.
