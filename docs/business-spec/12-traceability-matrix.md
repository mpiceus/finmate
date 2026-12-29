# Ma trận truy vết

[Chỉ mục](README.md)

| B | F | BR | DR | REQ/NFR | SCR/API | ADR | TC | Trạng thái bao phủ |
|---|---|---|---|---|---|---|---|---|

Không đánh dấu bao phủ khi chưa có ca kiểm thử tương ứng.

## AUT — Truy vết điều kiện backend

| Condition | Yêu cầu | TC | Bao phủ thiết kế | Lý do |
|---|---|---|---|---|
| COND-AUT-001 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | TC-IT-AUT-001 | Đầy đủ (backend) | — |
| COND-AUT-002 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | TC-IT-AUT-002 | Đầy đủ (backend) | — |
| COND-AUT-003 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | TC-IT-AUT-060, TC-UT-AUT-009 | Đầy đủ (backend) | TC-UT-AUT-009 chỉ kiểm tra chuẩn hóa; bao phủ từ chối trùng phụ thuộc TC Integration. |
| COND-AUT-004 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | TC-IT-AUT-003, TC-UT-AUT-009 | Đầy đủ (backend) | TC-UT-AUT-009 chỉ kiểm tra chuẩn hóa; bao phủ từ chối trùng phụ thuộc TC Integration. |
| COND-AUT-005 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | TC-IT-AUT-004 | Đầy đủ (backend) | — |
| COND-AUT-006 | FR-AUT-01, DC-AUT-01 | TC-IT-AUT-031 | Đầy đủ (backend) | — |
| COND-AUT-007 | FR-AUT-01, DC-AUT-01 | TC-IT-AUT-032 | Đầy đủ (backend) | — |
| COND-AUT-008 | FR-AUT-01, DC-AUT-01 | TC-IT-AUT-033 | Đầy đủ (backend) | — |
| COND-AUT-009 | FR-AUT-01, DC-AUT-01 | TC-IT-AUT-034 | Đầy đủ (backend) | — |
| COND-AUT-010 | FR-AUT-01, DC-AUT-01 | TC-IT-AUT-005 | Đầy đủ (backend) | — |
| COND-AUT-011 | FR-AUT-01, DC-AUT-01 | TC-IT-AUT-006 | Đầy đủ (backend) | — |
| COND-AUT-012 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-001 | Đầy đủ (backend) | — |
| COND-AUT-013 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-035 | Đầy đủ (backend) | — |
| COND-AUT-014 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-036 | Đầy đủ (backend) | — |
| COND-AUT-015 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-037 | Đầy đủ (backend) | — |
| COND-AUT-016 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-038 | Đầy đủ (backend) | — |
| COND-AUT-017 | FR-AUT-01, DC-AUT-05 | TC-IT-AUT-008 | Đầy đủ (backend) | — |
| COND-AUT-018 | FR-AUT-01, DC-AUT-05 | TC-IT-AUT-039 | Đầy đủ (backend) | — |
| COND-AUT-019 | FR-AUT-01, DC-AUT-05 | TC-IT-AUT-040 | Đầy đủ (backend) | — |
| COND-AUT-020 | FR-AUT-01, DC-AUT-05 | TC-IT-AUT-007 | Đầy đủ (backend) | — |
| COND-AUT-021 | FR-AUT-01, DC-AUT-05 | TC-IT-AUT-041 | Đầy đủ (backend) | — |
| COND-AUT-022 | FR-AUT-01, DC-AUT-06 | TC-IT-AUT-001 | Đầy đủ (backend) | — |
| COND-AUT-023 | FR-AUT-01, DC-AUT-06 | TC-IT-AUT-009 | Đầy đủ (backend) | — |
| COND-AUT-024 | FR-AUT-01, DC-AUT-06 | TC-IT-AUT-042 | Đầy đủ (backend) | — |
| COND-AUT-025 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | TC-IT-AUT-011, TC-UT-AUT-001 | Một phần | NC-04: mock, chưa kiểm tra token thật |
| COND-AUT-026 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | TC-IT-AUT-012, TC-UT-AUT-001 | Một phần | NC-04: mock, chưa kiểm tra token thật |
| COND-AUT-027 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | TC-IT-AUT-013, TC-UT-AUT-002, TC-UT-AUT-003 | Một phần | NC-04: mock, chưa kiểm tra token thật |
| COND-AUT-028 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | TC-UT-AUT-005 | Một phần | NC-04: mock, chưa kiểm tra token thật |
| COND-AUT-029 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | TC-UT-AUT-004 | Một phần | NC-04: mock, chưa kiểm tra token thật |
| COND-AUT-030 | FR-AUT-02, FR-AUT-06, BR-AUT-01, BR-AUT-02, DC-AUT-11, NFR-SEC-09 | TC-IT-AUT-015 | Đầy đủ (backend) | — |
| COND-AUT-031 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | TC-IT-AUT-016, TC-UT-AUT-011 | Đầy đủ (backend) | — |
| COND-AUT-032 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | TC-IT-AUT-017 | Đầy đủ (backend) | — |
| COND-AUT-033 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | TC-IT-AUT-018 | Đầy đủ (backend) | — |
| COND-AUT-034 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | TC-IT-AUT-043 | Đầy đủ (backend) | — |
| COND-AUT-035 | FR-AUT-05, BR-AUT-02, DC-AUT-07 | TC-IT-AUT-019 | Đầy đủ (backend) | — |
| COND-AUT-036 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | TC-IT-AUT-020 | Đầy đủ (backend) | — |
| COND-AUT-037 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | TC-IT-AUT-021 | Đầy đủ (backend) | — |
| COND-AUT-038 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | TC-IT-AUT-022 | Đầy đủ (backend) | — |
| COND-AUT-039 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | TC-IT-AUT-020 | Đầy đủ (backend) | — |
| COND-AUT-040 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, NFR-SEC-02 | TC-IT-AUT-023 | Đầy đủ (backend) | — |
| COND-AUT-041 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | TC-IT-AUT-024 | Đầy đủ (backend) | — |
| COND-AUT-042 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | TC-IT-AUT-044 | Đầy đủ (backend) | — |
| COND-AUT-043 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | TC-IT-AUT-025 | Đầy đủ (backend) | — |
| COND-AUT-044 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | TC-IT-AUT-045 | Đầy đủ (backend) | — |
| COND-AUT-045 | FR-AUT-12, DC-AUT-09 | TC-IT-AUT-024 | Đầy đủ (backend) | — |
| COND-AUT-046 | FR-AUT-12, DC-AUT-09 | TC-IT-AUT-046 | Đầy đủ (backend) | — |
| COND-AUT-047 | FR-AUT-12, DC-AUT-09 | TC-IT-AUT-026 | Đầy đủ (backend) | — |
| COND-AUT-048 | FR-AUT-12, DC-AUT-09 | TC-IT-AUT-047 | Đầy đủ (backend) | — |
| COND-AUT-049 | FR-AUT-12, BR-AUT-05, DC-AUT-09 | TC-IT-AUT-024 | Đầy đủ (backend) | — |
| COND-AUT-050 | FR-AUT-12, BR-AUT-05, DC-AUT-09 | TC-IT-AUT-024 | Đầy đủ (backend) | — |
| COND-AUT-051 | FR-AUT-11, BR-AUT-06, NFR-SEC-05 | TC-IT-AUT-028 | Đầy đủ (backend) | — |
| COND-AUT-052 | FR-AUT-11, BR-AUT-06, NFR-SEC-05 | TC-IT-AUT-028 | Đầy đủ (backend) | — |
| COND-AUT-053 | FR-AUT-11, BR-AUT-06, NFR-SEC-05 | TC-IT-AUT-030 | Đầy đủ (backend) | — |
| COND-AUT-054 | FR-AUT-01, DC-AUT-01 | TC-UT-AUT-010 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-055 | FR-AUT-09, DC-AUT-01 | TC-UT-AUT-012 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-056 | FR-AUT-02, BR-AUT-01 | TC-IT-AUT-014 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-057 | FR-AUT-12, NFR-SEC-12 | TC-IT-AUT-027 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-058 | FR-AUT-11, BR-AUT-06, NFR-SEC-05 | TC-IT-AUT-029 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-059 | FR-AUT-02, FR-AUT-06, DC-AUT-11 | TC-IT-AUT-048 | Đã ánh xạ thiết kế | Phương thức test_google_login_requires_an_id_token kiểm tra 422; chưa đối soát lịch sử. |
| COND-AUT-060 | FR-AUT-02, FR-AUT-06, DC-AUT-11 | TC-IT-AUT-049 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-061 | FR-AUT-02, FR-AUT-06, DC-AUT-11 | TC-IT-AUT-050 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-062 | FR-AUT-09, DC-AUT-01 | TC-IT-AUT-051 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-063 | FR-AUT-09, DC-AUT-01 | TC-IT-AUT-052 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-064 | FR-AUT-09, DC-AUT-01 | TC-IT-AUT-053 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-065 | FR-AUT-09, DC-AUT-01 | TC-IT-AUT-054 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-066 | FR-AUT-09, DC-AUT-01 | TC-IT-AUT-055 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-067 | FR-AUT-12, DC-AUT-06 | TC-IT-AUT-056 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-068 | FR-AUT-12, DC-AUT-06 | TC-IT-AUT-057 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-069 | FR-AUT-05, BR-AUT-02 | TC-IT-AUT-058 | Chỉ thiết kế; script lệch | Script mang mã này kiểm tra Google token 8192, không chứng minh đăng nhập mật khẩu. |
| COND-AUT-070 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-061 | Chỉ thiết kế; script lệch | Script hiện dùng 255 octet và kỳ vọng 201; không chứng minh biên 254. |
| COND-AUT-071 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-072 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-072 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-073 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-073 | FR-AUT-01, DC-AUT-05 | TC-IT-AUT-062 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-074 | FR-AUT-05, DC-AUT-02 | TC-IT-AUT-063 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-075 | FR-AUT-05, DC-AUT-02 | TC-IT-AUT-064 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-076 | FR-AUT-05, DC-AUT-02 | TC-IT-AUT-065 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-077 | FR-AUT-05, DC-AUT-02 | TC-IT-AUT-066 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-078 | FR-AUT-05, DC-AUT-07 | TC-IT-AUT-067 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-079 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | TC-IT-AUT-068 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-080 | FR-AUT-12, DC-AUT-09 | TC-IT-AUT-069 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-081 | FR-AUT-12, DC-AUT-09 | TC-IT-AUT-070 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-082 | FR-AUT-02, FR-AUT-06, DC-AUT-11 | TC-IT-AUT-071 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-083 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-075, TC-IT-AUT-078 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-084 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-076, TC-IT-AUT-079 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-085 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-077, TC-IT-AUT-080 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-086 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-081 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-087 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-082 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-088 | FR-AUT-01, DC-AUT-02 | TC-IT-AUT-083 | Đã ánh xạ thiết kế | Ánh xạ theo thiết kế; giữ nguyên kết quả lịch sử; không suy ra PASS. |
| COND-AUT-089 | FR-AUT-01 | TC-IT-AUT-010 | Bao phủ một phần | Assertion 500, không còn user/account; chưa assert category/token. NFR-REL-02 không áp dụng; giữ kết quả lịch sử. Điều kiện mở rộng độ tin cậy của đăng ký. |
| COND-AUT-090 | FR-AUT-12, BR-AUT-05, DC-AUT-08 | TC-IT-AUT-059 | Đã ánh xạ thiết kế | UserProfileApiTest::test_password_capability_reflects_the_account_even_when_google_is_linked; giữ kết quả lịch sử. |

FR-AUT-03, FR-AUT-04, FR-AUT-07, FR-AUT-08: chưa bao phủ (NC-03, chưa triển khai). 48/53 đầy đủ, 5/53 một phần ở phạm vi thiết kế backend; kết quả thực thi theo dõi riêng bên dưới. System Test theo dõi riêng.


### AUT — Truy vết thực thi đợt 1

Run [51252386506-1](https://github.com/mpiceus/finmate/actions/runs/51252386506), build `4d308af`. Bao phủ thiết kế không đồng nghĩa PASS. Kết quả chi tiết tại [Test Execution](11-test-cases.md#lần-thực-thi).

| TC | Status | Test method | Defect |
|---|---|---|---|
| TC-IT-AUT-002 | PASS | AuthCoreCasesTest::test_tc_it_aut_002 | — |
| TC-IT-AUT-003 | PASS | AuthCoreCasesTest::test_tc_it_aut_003 | — |
| TC-IT-AUT-005 | PASS | AuthCoreCasesTest::test_tc_it_aut_005 | — |
| TC-IT-AUT-006 | FAIL | AuthCoreCasesTest::test_tc_it_aut_006 | [DEF-AUT-001](13-defect-report.md) |
| TC-IT-AUT-007 | PASS | AuthCoreCasesTest::test_tc_it_aut_007 | — |
| TC-IT-AUT-009 | PASS | AuthCoreCasesTest::test_tc_it_aut_009 | — |
| TC-IT-AUT-033 | PASS | AuthCoreCasesTest::test_tc_it_aut_033 | — |
| TC-IT-AUT-034 | PASS | AuthCoreCasesTest::test_tc_it_aut_034 | — |
| TC-IT-AUT-035 | PASS | AuthCoreCasesTest::test_tc_it_aut_035 | — |
| TC-IT-AUT-036 | PASS | AuthCoreCasesTest::test_tc_it_aut_036 | — |
| TC-IT-AUT-037 | PASS | AuthCoreCasesTest::test_tc_it_aut_037 | — |
| TC-IT-AUT-040 | PASS | AuthCoreCasesTest::test_tc_it_aut_040 | — |
| TC-IT-AUT-041 | PASS | AuthCoreCasesTest::test_tc_it_aut_041 | — |
| TC-IT-AUT-042 | PASS | AuthCoreCasesTest::test_tc_it_aut_042 | — |
| TC-IT-AUT-060 | PASS | AuthCoreCasesTest::test_tc_it_aut_060 | — |
| TC-IT-AUT-062 | PASS | AuthCoreCasesTest::test_tc_it_aut_062 | — |

| TC-IT-AUT-021 | PASS | UserProfileApiTest::test_user_can_patch_only_own_full_name | — |
| TC-IT-AUT-022 | PASS | UserProfileApiTest::test_tc_it_aut_022 | — |
| TC-IT-AUT-023 | PASS | UserProfileApiTest::test_tc_it_aut_023 | — |
| TC-IT-AUT-024 | PASS | UserProfileApiTest::test_tc_it_aut_024 | — |
| TC-IT-AUT-017 | PASS | AuthApiTest::test_tc_it_aut_017 | — |
| TC-IT-AUT-018 | PASS | AuthApiTest::test_tc_it_aut_018 | — |
| TC-IT-AUT-019 | PASS | AuthApiTest::test_tc_it_aut_019 | — |
| TC-IT-AUT-029 | PASS | AuthApiTest::test_tc_it_aut_029 | — |
| TC-IT-AUT-030 | PASS | AuthApiTest::test_tc_it_aut_030 | — |

25/83 TC đã ghi nhận: 24 PASS, 1 FAIL; 58 TC chưa chốt. Đợt 2 và 3: run 51254536910, 51254773410. Không suy diễn trạng thái từ tổng 187 PHPUnit tests.

## ACC — Truy vết backend

| Condition | Yêu cầu | TC | Bao phủ thiết kế | Lý do |
|---|---|---|---|---|
| COND-ACC-001 | FR-ACC-01, BR-ACC-01, BR-ACC-02 | TC-IT-AUT-001 | Đã ánh xạ | — |
| COND-ACC-002 | FR-ACC-01, BR-ACC-01, BR-ACC-02 | TC-IT-ACC-001 | Đã ánh xạ | — |
| COND-ACC-003 | FR-ACC-01, BR-ACC-01, BR-ACC-02 | TC-IT-ACC-002 | Đã ánh xạ | — |
| COND-ACC-004 | FR-ACC-02, DC-ACC-01 | TC-IT-ACC-007 | Đã ánh xạ | — |
| COND-ACC-005 | FR-ACC-02, DC-ACC-01 | TC-IT-ACC-008 | Đã ánh xạ | — |
| COND-ACC-006 | FR-ACC-02, DC-ACC-01 | TC-IT-ACC-009 | Đã ánh xạ | — |
| COND-ACC-007 | FR-ACC-02, DC-ACC-01 | TC-IT-ACC-010 | Đã ánh xạ | — |
| COND-ACC-008 | FR-ACC-02, DC-ACC-01 | TC-IT-ACC-011 | Đã ánh xạ | — |
| COND-ACC-009 | FR-ACC-02, DC-ACC-01 | TC-IT-ACC-012 | Đã ánh xạ | — |
| COND-ACC-010 | FR-ACC-02, DC-ACC-02 | TC-IT-ACC-003 | Đã ánh xạ | — |
| COND-ACC-011 | FR-ACC-02, DC-ACC-02 | TC-IT-ACC-004 | Đã ánh xạ | — |
| COND-ACC-012 | FR-ACC-02, DC-ACC-02 | TC-IT-ACC-002 | Đã ánh xạ | — |
| COND-ACC-013 | FR-ACC-02, DC-ACC-02 | TC-IT-ACC-005 | Đã ánh xạ | — |
| COND-ACC-014 | FR-ACC-02, DC-ACC-02 | TC-IT-ACC-006 | Đã ánh xạ | — |
| COND-ACC-015 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | TC-IT-ACC-013 | Đã ánh xạ | — |
| COND-ACC-016 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | TC-IT-ACC-014 | Đã ánh xạ | — |
| COND-ACC-017 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | TC-IT-ACC-015 | Đã ánh xạ | — |
| COND-ACC-018 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | TC-IT-ACC-016 | Đã ánh xạ | — |
| COND-ACC-019 | FR-ACC-02, BR-ACC-03, DC-ACC-03 | TC-IT-ACC-017 | Đã ánh xạ | — |
| COND-ACC-020 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | TC-IT-ACC-019 | Đã ánh xạ | — |
| COND-ACC-021 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | TC-IT-ACC-020 | Đã ánh xạ | — |
| COND-ACC-022 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | TC-IT-ACC-021 | Đã ánh xạ | — |
| COND-ACC-023 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | TC-IT-ACC-022 | Đã ánh xạ | — |
| COND-ACC-024 | FR-ACC-02, BR-ACC-03, DC-ACC-04 | TC-IT-ACC-023 | Đã ánh xạ | — |
| COND-ACC-025 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-026 | Đã ánh xạ | — |
| COND-ACC-026 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-027 | Đã ánh xạ | — |
| COND-ACC-027 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-028 | Đã ánh xạ | — |
| COND-ACC-028 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-029 | Đã ánh xạ | — |
| COND-ACC-029 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-030 | Đã ánh xạ | — |
| COND-ACC-030 | FR-ACC-02, DC-ACC-06 | TC-IT-ACC-035 | Đã ánh xạ | — |
| COND-ACC-031 | FR-ACC-02, DC-ACC-06 | TC-IT-ACC-036 | Đã ánh xạ | — |
| COND-ACC-032 | FR-ACC-02, DC-ACC-06 | TC-IT-ACC-037 | Đã ánh xạ | — |
| COND-ACC-033 | FR-ACC-02, DC-ACC-06 | TC-IT-ACC-038 | Đã ánh xạ | — |
| COND-ACC-034 | FR-ACC-02, DC-ACC-06 | TC-IT-ACC-039 | Đã ánh xạ | — |
| COND-ACC-035 | FR-ACC-02, DC-ACC-06 | TC-IT-ACC-040 | Đã ánh xạ | — |
| COND-ACC-036 | FR-ACC-02, DC-ACC-06 | TC-IT-ACC-041 | Đã ánh xạ | — |
| COND-ACC-037 | FR-ACC-02, FR-ACC-06, BR-ACC-05, DC-ACC-07 | TC-IT-ACC-043 | Đã ánh xạ | — |
| COND-ACC-038 | FR-ACC-02, FR-ACC-06, BR-ACC-05, DC-ACC-07 | TC-IT-ACC-071 | Đã ánh xạ | — |
| COND-ACC-039 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-047 | Đã ánh xạ | — |
| COND-ACC-040 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-048 | Đã ánh xạ | — |
| COND-ACC-041 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-049 | Đã ánh xạ | — |
| COND-ACC-042 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-050 | Đã ánh xạ | — |
| COND-ACC-043 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-050 | Đã ánh xạ | — |
| COND-ACC-044 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-051, TC-IT-ACC-052 | Đã ánh xạ | — |
| COND-ACC-045 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-053, TC-IT-ACC-054, TC-IT-ACC-055 | Đã ánh xạ | — |
| COND-ACC-046 | FR-ACC-05, BR-ACC-06 | TC-IT-ACC-056, TC-IT-ACC-058 | Đã ánh xạ | — |
| COND-ACC-047 | FR-ACC-05, BR-ACC-06 | TC-IT-ACC-050 | Đã ánh xạ | — |
| COND-ACC-048 | FR-ACC-05, BR-ACC-06 | TC-IT-ACC-057 | Đã ánh xạ | — |
| COND-ACC-049 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | TC-IT-ACC-061 | Đã ánh xạ | — |
| COND-ACC-050 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | TC-IT-ACC-062 | Đã ánh xạ | — |
| COND-ACC-051 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | TC-IT-ACC-063, TC-IT-ACC-064, TC-IT-ACC-065, TC-IT-ACC-066, TC-IT-ACC-067, TC-IT-ACC-068 | Đã ánh xạ | — |
| COND-ACC-052 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08 | TC-IT-ACC-070 | Đã ánh xạ | — |
| COND-ACC-053 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | TC-IT-ACC-098 | Đã ánh xạ | — |
| COND-ACC-054 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | TC-IT-ACC-099 | Đã ánh xạ | — |
| COND-ACC-055 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | TC-IT-ACC-100, TC-IT-ACC-101, TC-IT-ACC-102, TC-IT-ACC-103 | Đã ánh xạ | — |
| COND-ACC-056 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | TC-IT-ACC-104 | Đã ánh xạ | — |
| COND-ACC-057 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | TC-IT-ACC-105 | Đã ánh xạ | — |
| COND-ACC-058 | FR-ACC-07, FR-ACC-08, BR-ACC-09, BR-ACC-10, BR-ACC-11, DC-ACC-09, NFR-REL-04 | TC-IT-ACC-106, TC-IT-ACC-107 | Đã ánh xạ | — |
| COND-ACC-059 | FR-ACC-04, BR-ACC-12 | TC-IT-SAV-007 | Đã ánh xạ thiết kế | NOT RUN |
| COND-ACC-060 | FR-ACC-04, BR-ACC-12 | TC-IT-SAV-007 | Đã ánh xạ thiết kế | NOT RUN |
| COND-ACC-061 | FR-ACC-04, BR-ACC-12 | TC-IT-SAV-016 | Đã ánh xạ thiết kế | NOT RUN |
| COND-ACC-062 | FR-ACC-04, BR-ACC-12 | TC-IT-SAV-062 | Đã ánh xạ thiết kế | NOT RUN |
| COND-ACC-063 | FR-ACC-03, DC-COM-04 | TC-IT-ACC-108 | Đã ánh xạ | — |
| COND-ACC-064 | FR-ACC-03, DC-COM-04 | TC-IT-ACC-109 | Đã ánh xạ | — |
| COND-ACC-065 | FR-ACC-03, DC-COM-04 | TC-IT-ACC-110 | Đã ánh xạ | — |
| COND-ACC-066 | FR-ACC-03, DC-COM-04 | TC-IT-ACC-111 | Đã ánh xạ | — |
| COND-ACC-067 | FR-ACC-03, DC-COM-04 | TC-IT-ACC-112 | Đã ánh xạ | — |
| COND-ACC-068 | FR-ACC-03, DC-COM-04 | TC-IT-ACC-113 | Đã ánh xạ | — |
| COND-ACC-069 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-108 | Đã ánh xạ | — |
| COND-ACC-070 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-114 | Đã ánh xạ | — |
| COND-ACC-071 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-115 | Đã ánh xạ | — |
| COND-ACC-072 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-116 | Đã ánh xạ | — |
| COND-ACC-073 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-117 | Đã ánh xạ | — |
| COND-ACC-074 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-118 | Đã ánh xạ | — |
| COND-ACC-075 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-119 | Đã ánh xạ | — |
| COND-ACC-076 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-120 | Đã ánh xạ | — |
| COND-ACC-077 | FR-ACC-03, DC-COM-05 | TC-IT-ACC-121 | Đã ánh xạ | — |
| COND-ACC-078 | FR-ACC-03, DC-COM-04, DC-COM-05 | TC-IT-ACC-122 | Đã ánh xạ | — |
| COND-ACC-079 | FR-ACC-03, DC-COM-04, DC-COM-05 | TC-IT-ACC-123 | Đã ánh xạ | — |
| COND-ACC-080 | FR-ACC-02, DC-COM-02, NFR-SEC-06 | TC-IT-ACC-044 | Đã ánh xạ | — |
| COND-ACC-081 | FR-ACC-02, DC-COM-06, NFR-SEC-06 | TC-IT-ACC-045 | Đã ánh xạ | — |
| COND-ACC-082 | FR-ACC-02, DC-COM-03, NFR-SEC-06 | TC-IT-ACC-046 | Đã ánh xạ | — |
| COND-ACC-083 | FR-ACC-02, DC-COM-07, NFR-SEC-06 | TC-IT-ACC-043 | Đã ánh xạ | — |
| COND-ACC-084 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | TC-IT-ACC-148 | Đã ánh xạ | — |
| COND-ACC-085 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | TC-IT-ACC-149 | Đã ánh xạ | — |
| COND-ACC-086 | FR-ACC-03, NFR-SEC-01, NFR-SEC-05 | TC-IT-ACC-150 | Đã ánh xạ | — |
| COND-ACC-087 | FR-ACC-02, DC-ACC-04 | TC-UT-ACC-003 | Đầy đủ ở mức Unit | Assertion assertSame chuỗi 00123; không chứng minh lưu DB; kết quả thực thi chưa tổng hợp |
| COND-ACC-088 | FR-ACC-06, DC-ACC-04 | TC-UT-ACC-009 | Đầy đủ ở mức Unit | Assertion assertSame chuỗi 00123; không chứng minh lưu DB; kết quả thực thi chưa tổng hợp |
| COND-ACC-089 | FR-ACC-02, DC-ACC-01 | TC-UT-ACC-001 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-090 | FR-ACC-02, DC-ACC-03 | TC-UT-ACC-002 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-091 | FR-ACC-02, DC-ACC-01 | TC-UT-ACC-004 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-092 | FR-ACC-02, DC-ACC-03 | TC-UT-ACC-005 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-093 | FR-ACC-02, DC-ACC-04 | TC-UT-ACC-006 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-094 | FR-ACC-06, DC-ACC-01 | TC-UT-ACC-007 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-095 | FR-ACC-06, DC-ACC-03 | TC-UT-ACC-008 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-096 | FR-ACC-06, DC-ACC-01 | TC-UT-ACC-010 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-097 | FR-ACC-06, DC-ACC-03 | TC-UT-ACC-011 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-098 | FR-ACC-06, DC-ACC-04 | TC-UT-ACC-012 | Đã ánh xạ thiết kế | Kiểm tra ở mức Unit trước validation; không chứng minh lưu DB. |
| COND-ACC-099 | FR-ACC-02, DC-ACC-03 | TC-IT-ACC-018 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-100 | FR-ACC-02, DC-ACC-04 | TC-IT-ACC-024 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-101 | FR-ACC-02, DC-ACC-04 | TC-IT-ACC-025 | Đã ánh xạ thiết kế | Giữ số 0 đầu theo thiết kế kiểu chuỗi; chính sách ký tự ngân hàng còn mở. |
| COND-ACC-102 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-031 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-103 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-032 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-104 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-033 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-105 | FR-ACC-02, BR-ACC-04, DC-ACC-05 | TC-IT-ACC-034 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-106 | FR-ACC-02, DC-ACC-06 | TC-IT-ACC-042 | Đã ánh xạ thiết kế | Mặc định 0 theo thiết kế TC; DC-ACC-06 chỉ quy định không bắt buộc. |
| COND-ACC-107 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-059 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-108 | FR-ACC-03, FR-ACC-04, BR-ACC-05, NFR-REL-02 | TC-IT-ACC-060 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-109 | FR-ACC-06, BR-ACC-07 | TC-IT-ACC-069 | Characterization | Characterization: ghi nhận hành vi, không xác lập quy tắc mới. |
| COND-ACC-110 | FR-ACC-06, BR-ACC-04 | TC-IT-ACC-072 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-111 | FR-ACC-06, BR-ACC-04 | TC-IT-ACC-073 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-112 | FR-ACC-06, BR-ACC-04 | TC-IT-ACC-074 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-113 | FR-ACC-06, BR-ACC-03 | TC-IT-ACC-075 | Đã ánh xạ thiết kế | Thiết kế từ chối trường ngân hàng trên CASH; BR-ACC-03 chỉ quy định nguồn ngân hàng phải có thông tin. |
| COND-ACC-114 | FR-ACC-06, BR-ACC-03 | TC-IT-ACC-076 | Đã ánh xạ thiết kế | Thiết kế từ chối trường ngân hàng trên CASH; BR-ACC-03 chỉ quy định nguồn ngân hàng phải có thông tin. |
| COND-ACC-115 | FR-ACC-06, DC-ACC-01 | TC-IT-ACC-077 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-116 | FR-ACC-06, DC-ACC-01 | TC-IT-ACC-078 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-117 | FR-ACC-06, DC-ACC-01 | TC-IT-ACC-079 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-118 | FR-ACC-06, DC-ACC-01 | TC-IT-ACC-080 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-119 | FR-ACC-06, DC-ACC-01 | TC-IT-ACC-081 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-120 | FR-ACC-06, DC-ACC-03 | TC-IT-ACC-082 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-121 | FR-ACC-06, DC-ACC-03 | TC-IT-ACC-083 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-122 | FR-ACC-06, DC-ACC-03 | TC-IT-ACC-084 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-123 | FR-ACC-06, DC-ACC-04 | TC-IT-ACC-085 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-124 | FR-ACC-06, DC-ACC-04 | TC-IT-ACC-086 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-125 | FR-ACC-06, DC-ACC-04 | TC-IT-ACC-087 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-126 | FR-ACC-06, DC-ACC-06 | TC-IT-ACC-088 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-127 | FR-ACC-06, DC-ACC-06 | TC-IT-ACC-089 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-128 | FR-ACC-06, DC-ACC-06 | TC-IT-ACC-090 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-129 | FR-ACC-06, DC-ACC-06 | TC-IT-ACC-091 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-130 | FR-ACC-06, DC-ACC-06 | TC-IT-ACC-092 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-131 | FR-ACC-06, DC-ACC-06 | TC-IT-ACC-093 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-132 | FR-ACC-06, DC-ACC-06 | TC-IT-ACC-094 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-133 | FR-ACC-06, DC-ACC-09 | TC-IT-ACC-095 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-134 | FR-ACC-06, NFR-SEC-06 | TC-IT-ACC-096 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-135 | FR-ACC-06, NFR-SEC-06 | TC-IT-ACC-097 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-136 | FR-ACC-03, DC-COM-04, DC-COM-05 | TC-IT-ACC-124 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-137 | FR-ACC-03, DC-COM-04, DC-COM-05 | TC-IT-ACC-125 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-138 | FR-ACC-03, DC-COM-04, DC-COM-05 | TC-IT-ACC-126 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-139 | FR-ACC-03 | TC-IT-ACC-127 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-140 | FR-ACC-03 | TC-IT-ACC-128 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-141 | FR-ACC-03 | TC-IT-ACC-129 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-142 | FR-ACC-03 | TC-IT-ACC-130 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-143 | FR-ACC-03 | TC-IT-ACC-131 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-144 | FR-ACC-03 | TC-IT-ACC-132 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-145 | FR-ACC-03 | TC-IT-ACC-133 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-146 | FR-ACC-03 | TC-IT-ACC-134 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-147 | FR-ACC-03 | TC-IT-ACC-135 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-148 | FR-ACC-03 | TC-IT-ACC-136 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-149 | FR-ACC-03 | TC-IT-ACC-137 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-150 | FR-ACC-03 | TC-IT-ACC-138 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-151 | FR-ACC-03 | TC-IT-ACC-139 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-152 | FR-ACC-03 | TC-IT-ACC-140 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-153 | FR-ACC-03 | TC-IT-ACC-141 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-154 | FR-ACC-03 | TC-IT-ACC-142 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-155 | FR-ACC-03 | TC-IT-ACC-143 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-156 | FR-ACC-03 | TC-IT-ACC-144 | Đã ánh xạ thiết kế | Chi tiết hành vi lọc/sort theo thiết kế TC; FR-ACC-03 chỉ đặc tả danh sách thuộc người dùng. |
| COND-ACC-157 | FR-ACC-03, NFR-SEC-02 | TC-IT-ACC-145 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-158 | FR-ACC-04, NFR-SEC-02 | TC-IT-ACC-146 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-159 | FR-ACC-06, NFR-SEC-02 | TC-IT-ACC-147 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-160 | FR-ACC-02, NFR-SEC-01 | TC-IT-ACC-151 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-161 | FR-ACC-06, NFR-SEC-01 | TC-IT-ACC-152 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-162 | FR-ACC-04, NFR-SEC-01 | TC-IT-ACC-153 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-163 | FR-ACC-05, NFR-SEC-01 | TC-IT-ACC-154 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-164 | FR-ACC-04, FR-ACC-06, BR-ACC-12 | TC-IT-ACC-155 | Characterization | Characterization: ghi nhận hành vi, không xác lập quy tắc mới. |
| COND-ACC-165 | FR-ACC-04, FR-ACC-05, BR-ACC-05 | TC-IT-ACC-156 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-ACC-166 | FR-ACC-05, BR-ACC-06 | TC-IT-ACC-157 | Characterization | Characterization: ghi nhận hành vi, không xác lập quy tắc mới. |

82/86 đã ánh xạ, 4/86 chờ SAV. Chưa thực thi. Không coi ánh xạ là PASS. System Test theo dõi riêng.

## CAT — Truy vết backend

| Condition | Yêu cầu | TC | Bao phủ thiết kế | Lý do |
|---|---|---|---|---|
| COND-CAT-001 | FR-CAT-01, BR-CAT-01 | TC-IT-AUT-001 | Đã ánh xạ | — |
| COND-CAT-002 | FR-CAT-01, BR-CAT-01 | TC-IT-CAT-001 | Đã ánh xạ | — |
| COND-CAT-003 | FR-CAT-01, BR-CAT-01 | TC-IT-CAT-002 | Đã ánh xạ | — |
| COND-CAT-004 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-IT-CAT-004, TC-IT-CAT-071 | Đã ánh xạ | — |
| COND-CAT-005 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-IT-CAT-005, TC-IT-CAT-072 | Đã ánh xạ | — |
| COND-CAT-006 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-IT-CAT-006 | Đã ánh xạ | — |
| COND-CAT-007 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-IT-CAT-007, TC-IT-CAT-074, TC-IT-CAT-010 | Đã ánh xạ | — |
| COND-CAT-008 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-IT-CAT-008, TC-IT-CAT-073 | Đã ánh xạ | — |
| COND-CAT-009 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-IT-CAT-009, TC-IT-CAT-075 | Đã ánh xạ | — |
| COND-CAT-010 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | TC-IT-CAT-012 | Đã ánh xạ | — |
| COND-CAT-011 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | TC-IT-CAT-013 | Đã ánh xạ | — |
| COND-CAT-012 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | TC-IT-CAT-014 | Đã ánh xạ | — |
| COND-CAT-013 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | TC-IT-CAT-015 | Đã ánh xạ | — |
| COND-CAT-014 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02 | TC-IT-CAT-016 | Đã ánh xạ | — |
| COND-CAT-015 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | TC-IT-CAT-017, TC-IT-CAT-018, TC-IT-CAT-079 | Đã ánh xạ | — |
| COND-CAT-016 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | TC-IT-CAT-019, TC-IT-CAT-076 | Đã ánh xạ | — |
| COND-CAT-017 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | TC-IT-CAT-020, TC-IT-CAT-077 | Đã ánh xạ | — |
| COND-CAT-018 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | TC-IT-CAT-021, TC-IT-CAT-078 | Đã ánh xạ | — |
| COND-CAT-019 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | TC-IT-CAT-022, TC-IT-CAT-080 | Đã ánh xạ | — |
| COND-CAT-020 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | TC-IT-CAT-023, TC-IT-CAT-081 | Đã ánh xạ | — |
| COND-CAT-021 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | TC-IT-CAT-024, TC-IT-CAT-082 | Đã ánh xạ | — |
| COND-CAT-022 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | TC-IT-CAT-025, TC-IT-CAT-083, TC-IT-CAT-026 | Đã ánh xạ | — |
| COND-CAT-023 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | TC-IT-CAT-027, TC-IT-CAT-084 | Đã ánh xạ | — |
| COND-CAT-024 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | TC-IT-CAT-028, TC-IT-CAT-085 | Đã ánh xạ | — |
| COND-CAT-025 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-013 | Đã ánh xạ | — |
| COND-CAT-026 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-032 | Đã ánh xạ | — |
| COND-CAT-027 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-033, TC-IT-CAT-045 | Đã ánh xạ | — |
| COND-CAT-028 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-034, TC-IT-CAT-046 | Đã ánh xạ | — |
| COND-CAT-029 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-035, TC-IT-CAT-048 | Đã ánh xạ | — |
| COND-CAT-030 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-041 | Đã ánh xạ | — |
| COND-CAT-031 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-042, TC-IT-CAT-043, TC-IT-CAT-069 | Đã ánh xạ | — |
| COND-CAT-032 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-040 | Đã ánh xạ | — |
| COND-CAT-033 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | TC-IT-CAT-044, TC-IT-CAT-104 | Đã ánh xạ | — |
| COND-CAT-034 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06 | — | Chờ System Test | Giao diện chọn cha; backend không chứng minh UI |
| COND-CAT-035 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | TC-IT-CAT-012 | Đã ánh xạ | — |
| COND-CAT-036 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07 | TC-IT-CAT-029, TC-IT-CAT-030, TC-IT-CAT-031, TC-IT-CAT-088 | Đã ánh xạ | — |
| COND-CAT-037 | FR-CAT-04, BR-CAT-08, DC-CAT-08 | TC-IT-CAT-092 | Đã ánh xạ | — |
| COND-CAT-038 | FR-CAT-04, BR-CAT-08, DC-CAT-08 | TC-IT-CAT-086, TC-IT-CAT-087 | Đã ánh xạ | — |
| COND-CAT-039 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | TC-IT-CAT-093, TC-IT-CAT-094, TC-IT-CAT-118, TC-IT-CAT-119 | Đã ánh xạ | — |
| COND-CAT-040 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | TC-IT-CAT-095, TC-IT-CAT-096, TC-IT-CAT-097, TC-IT-CAT-098, TC-IT-CAT-099, TC-IT-CAT-100, TC-IT-CAT-106, TC-IT-CAT-107, TC-IT-CAT-108, TC-IT-CAT-111, TC-IT-CAT-112, TC-IT-CAT-113, TC-IT-CAT-116, TC-IT-CAT-117 | Đã ánh xạ | — |
| COND-CAT-041 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, NFR-REL-04 | TC-IT-CAT-105, TC-IT-CAT-109, TC-IT-CAT-110 | Đã ánh xạ | — |
| COND-CAT-042 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | TC-IT-CAT-120, TC-IT-CAT-121, TC-IT-CAT-122, TC-IT-CAT-124, TC-IT-CAT-125, TC-IT-CAT-126 | Đã ánh xạ | — |
| COND-CAT-043 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | TC-IT-CAT-103, TC-IT-CAT-123 | Đã ánh xạ | — |
| COND-CAT-044 | FR-CAT-06, FR-CAT-07, BR-CAT-03, BR-CAT-09 | TC-IT-CAT-168, TC-IT-CAT-169 | Đã ánh xạ | — |
| COND-CAT-045 | FR-CAT-06, DC-COM-04 | TC-IT-CAT-131 | Đã ánh xạ | — |
| COND-CAT-046 | FR-CAT-06, DC-COM-04 | TC-IT-CAT-132 | Đã ánh xạ | — |
| COND-CAT-047 | FR-CAT-06, DC-COM-04 | TC-IT-CAT-133 | Đã ánh xạ | — |
| COND-CAT-048 | FR-CAT-06, DC-COM-04 | TC-IT-CAT-134 | Đã ánh xạ | — |
| COND-CAT-049 | FR-CAT-06, DC-COM-04 | TC-IT-CAT-135 | Đã ánh xạ | — |
| COND-CAT-050 | FR-CAT-06, DC-COM-04 | TC-IT-CAT-136 | Đã ánh xạ | — |
| COND-CAT-051 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-131 | Đã ánh xạ | — |
| COND-CAT-052 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-137 | Đã ánh xạ | — |
| COND-CAT-053 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-138 | Đã ánh xạ | — |
| COND-CAT-054 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-139 | Đã ánh xạ | — |
| COND-CAT-055 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-140 | Đã ánh xạ | — |
| COND-CAT-056 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-141 | Đã ánh xạ | — |
| COND-CAT-057 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-142 | Đã ánh xạ | — |
| COND-CAT-058 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-143 | Đã ánh xạ | — |
| COND-CAT-059 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-144 | Đã ánh xạ | — |
| COND-CAT-060 | FR-CAT-06, DC-COM-04, DC-COM-05 | TC-IT-CAT-145 | Đã ánh xạ | — |
| COND-CAT-061 | FR-CAT-06, DC-COM-04, DC-COM-05 | TC-IT-CAT-146 | Đã ánh xạ | — |
| COND-CAT-062 | FR-CAT-02, DC-COM-02, NFR-SEC-06 | TC-IT-CAT-172 | Đã ánh xạ | — |
| COND-CAT-063 | FR-CAT-02, DC-COM-06, NFR-SEC-06 | TC-IT-CAT-173 | Đã ánh xạ | — |
| COND-CAT-064 | FR-CAT-02, DC-COM-03, NFR-SEC-06 | TC-IT-CAT-174 | Đã ánh xạ | — |
| COND-CAT-065 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | TC-IT-CAT-175 | Đã ánh xạ | — |
| COND-CAT-066 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | TC-IT-CAT-176 | Đã ánh xạ | — |
| COND-CAT-067 | FR-CAT-06, NFR-SEC-01, NFR-SEC-05 | TC-IT-CAT-177 | Đã ánh xạ | — |
| COND-CAT-068 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-001 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-069 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-002 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-070 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-003 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-071 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-004 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-072 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-005 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-073 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-006 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-074 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-007 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-075 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-008 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-076 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-009 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-077 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-010 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-078 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-011 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-079 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-012 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-080 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-013 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-081 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-014 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-082 | FR-CAT-06, FR-CAT-05, BR-CAT-06 | TC-UT-CAT-015 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-083 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-UT-CAT-016 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-084 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | TC-UT-CAT-017 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-085 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-UT-CAT-018 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-086 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | TC-UT-CAT-019 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-087 | FR-CAT-02, FR-CAT-03, DC-CAT-03 | TC-UT-CAT-020 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-088 | FR-CAT-04, DC-CAT-01 | TC-UT-CAT-021 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-089 | FR-CAT-04, DC-CAT-03 | TC-UT-CAT-022 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-090 | FR-CAT-04, DC-CAT-01 | TC-UT-CAT-023 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-091 | FR-CAT-04, DC-CAT-03 | TC-UT-CAT-024 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-092 | FR-CAT-04, DC-CAT-03 | TC-UT-CAT-025 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-093 | FR-CAT-06 | TC-UT-CAT-026 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-094 | FR-CAT-06 | TC-UT-CAT-027 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-095 | FR-CAT-06 | TC-UT-CAT-028 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-096 | FR-CAT-06 | TC-UT-CAT-029 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-097 | FR-CAT-06 | TC-UT-CAT-030 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-098 | FR-CAT-06 | TC-UT-CAT-031 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-099 | FR-CAT-06 | TC-UT-CAT-032 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-100 | FR-CAT-06 | TC-UT-CAT-033 | Đã ánh xạ thiết kế | Thiết kế Unit; chưa xác minh assertion riêng, không suy ra bao phủ API. |
| COND-CAT-101 | FR-CAT-01, FR-CAT-05, BR-CAT-01 | TC-IT-CAT-003 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-102 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-IT-CAT-011 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-103 | FR-CAT-03, DC-CAT-05 | TC-IT-CAT-036 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-104 | FR-CAT-03, DC-CAT-05 | TC-IT-CAT-037 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-105 | FR-CAT-03, DC-CAT-05 | TC-IT-CAT-038 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-106 | FR-CAT-03, DC-CAT-05 | TC-IT-CAT-039 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-107 | FR-CAT-04, BR-CAT-09 | TC-IT-CAT-047 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-108 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-049 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-109 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-050 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-110 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-051 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-111 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-052 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-112 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-053 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-113 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-054 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-114 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-055 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-115 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-056 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-116 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-057 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-117 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-058 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-118 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-059 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-119 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | TC-IT-CAT-060 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-01; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-120 | FR-CAT-03, FR-CAT-04 | TC-IT-CAT-061 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-02; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-121 | FR-CAT-03, FR-CAT-04 | TC-IT-CAT-062 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-02; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-122 | FR-CAT-03, FR-CAT-04 | TC-IT-CAT-063 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-02; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-123 | FR-CAT-03, FR-CAT-04 | TC-IT-CAT-064 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-02; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-124 | FR-CAT-03, FR-CAT-04 | TC-IT-CAT-065 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-02; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-125 | FR-CAT-03, FR-CAT-04 | TC-IT-CAT-066 | Chờ duyệt nghiệp vụ | Nghi vấn CAT-02; điều kiện thiết kế chờ duyệt, không tính bao phủ BR/DC đã duyệt. |
| COND-CAT-126 | FR-CAT-03, FR-CAT-04 | TC-IT-CAT-067 | Characterization | Characterization; không xác lập quy tắc nghiệp vụ mới. |
| COND-CAT-127 | FR-CAT-03, FR-CAT-04 | TC-IT-CAT-068 | Characterization | Characterization; không xác lập quy tắc nghiệp vụ mới. |
| COND-CAT-128 | FR-CAT-05, BR-CAT-06, NFR-REL-04 | TC-IT-CAT-070 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-129 | FR-CAT-04, DC-CAT-09 | TC-IT-CAT-089 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-130 | FR-CAT-04, NFR-SEC-06 | TC-IT-CAT-090 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-131 | FR-CAT-04, NFR-SEC-06 | TC-IT-CAT-091 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-132 | FR-CAT-05, BR-CAT-07 | TC-IT-CAT-101 | Characterization | Characterization; không xác lập quy tắc nghiệp vụ mới. |
| COND-CAT-133 | FR-CAT-05, DC-CAT-09 | TC-IT-CAT-102 | Characterization | Characterization; không xác lập quy tắc nghiệp vụ mới. |
| COND-CAT-134 | FR-CAT-06 | TC-IT-CAT-127 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-135 | FR-CAT-06 | TC-IT-CAT-128 | Characterization | Characterization; không xác lập quy tắc nghiệp vụ mới. |
| COND-CAT-136 | FR-CAT-06 | TC-IT-CAT-129 | Characterization | Characterization; không xác lập quy tắc nghiệp vụ mới. |
| COND-CAT-137 | FR-CAT-06 | TC-IT-CAT-130 | Characterization | Characterization; không xác lập quy tắc nghiệp vụ mới. |
| COND-CAT-138 | FR-CAT-06, DC-COM-05 | TC-IT-CAT-147 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-139 | FR-CAT-06, DC-COM-04 | TC-IT-CAT-148 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-140 | FR-CAT-06 | TC-IT-CAT-149 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-141 | FR-CAT-06 | TC-IT-CAT-150 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-142 | FR-CAT-06 | TC-IT-CAT-151 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-143 | FR-CAT-06 | TC-IT-CAT-152 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-144 | FR-CAT-06 | TC-IT-CAT-153 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-145 | FR-CAT-06 | TC-IT-CAT-154 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-146 | FR-CAT-06 | TC-IT-CAT-155 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-147 | FR-CAT-06 | TC-IT-CAT-156 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-148 | FR-CAT-06 | TC-IT-CAT-157 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-149 | FR-CAT-06 | TC-IT-CAT-158 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-150 | FR-CAT-06 | TC-IT-CAT-159 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-151 | FR-CAT-06 | TC-IT-CAT-160 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-152 | FR-CAT-06 | TC-IT-CAT-161 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-153 | FR-CAT-06 | TC-IT-CAT-162 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-154 | FR-CAT-06 | TC-IT-CAT-163 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-155 | FR-CAT-06 | TC-IT-CAT-164 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-156 | FR-CAT-06 | TC-IT-CAT-165 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-157 | FR-CAT-06 | TC-IT-CAT-166 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-158 | FR-CAT-06 | TC-IT-CAT-167 | Đã ánh xạ thiết kế | Chi tiết lọc/sort theo thiết kế TC; chưa xác minh assertion riêng. |
| COND-CAT-159 | FR-CAT-04, NFR-SEC-02 | TC-IT-CAT-170 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-160 | FR-CAT-05, NFR-SEC-02 | TC-IT-CAT-171 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-161 | FR-CAT-02, FR-CAT-03, NFR-SEC-01 | TC-IT-CAT-178 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-162 | FR-CAT-04, NFR-SEC-01 | TC-IT-CAT-179 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-163 | FR-CAT-05, NFR-SEC-01 | TC-IT-CAT-180 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-CAT-164 | FR-CAT-07, NFR-SEC-01 | TC-IT-CAT-181 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |

66/67 ánh xạ backend, 1 chờ System Test. Chưa thực thi. Các quy tắc CAT-01/02 chưa đồng bộ BR/DC không tính thêm vào mẫu số 67.

### AUT — Truy vết thực thi đợt 51260242722

Kết quả tạm thời theo Test Execution: 81 PASS, 2 FAIL; 12 test cũ đã đối chiếu assertion. Không thay đổi ánh xạ yêu cầu thiết kế. [Bằng chứng](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768).

| TC | Trạng thái | Ghi chú |
|---|---|---|
| TC-UT-AUT-001 | PASS | — |
| TC-UT-AUT-002 | PASS | — |
| TC-UT-AUT-003 | PASS | — |
| TC-UT-AUT-004 | PASS | — |
| TC-UT-AUT-005 | PASS | — |
| TC-UT-AUT-006 | PASS | — |
| TC-UT-AUT-007 | PASS | — |
| TC-UT-AUT-008 | PASS | — |
| TC-UT-AUT-009 | PASS | — |
| TC-UT-AUT-010 | PASS | — |
| TC-UT-AUT-011 | PASS | — |
| TC-UT-AUT-012 | PASS | — |
| TC-IT-AUT-001 | PASS | — |
| TC-IT-AUT-002 | PASS | — |
| TC-IT-AUT-003 | PASS | — |
| TC-IT-AUT-004 | PASS | Assertion dữ liệu đạt; HTTP 500 cần điều tra |
| TC-IT-AUT-005 | PASS | — |
| TC-IT-AUT-006 | FAIL | DEF-AUT-001 |
| TC-IT-AUT-007 | PASS | — |
| TC-IT-AUT-008 | PASS | — |
| TC-IT-AUT-009 | PASS | — |
| TC-IT-AUT-010 | PASS | — |
| TC-IT-AUT-011 | PASS | — |
| TC-IT-AUT-012 | PASS | — |
| TC-IT-AUT-013 | PASS | — |
| TC-IT-AUT-014 | PASS | — |
| TC-IT-AUT-015 | PASS | — |
| TC-IT-AUT-016 | PASS | — |
| TC-IT-AUT-017 | PASS | — |
| TC-IT-AUT-018 | PASS | — |
| TC-IT-AUT-019 | PASS | — |
| TC-IT-AUT-020 | PASS | — |
| TC-IT-AUT-021 | PASS | — |
| TC-IT-AUT-022 | PASS | — |
| TC-IT-AUT-023 | PASS | — |
| TC-IT-AUT-024 | PASS | — |
| TC-IT-AUT-025 | PASS | — |
| TC-IT-AUT-026 | PASS | — |
| TC-IT-AUT-027 | PASS | — |
| TC-IT-AUT-028 | PASS | — |
| TC-IT-AUT-029 | PASS | — |
| TC-IT-AUT-030 | PASS | — |
| TC-IT-AUT-031 | PASS | — |
| TC-IT-AUT-032 | PASS | — |
| TC-IT-AUT-033 | PASS | — |
| TC-IT-AUT-034 | PASS | — |
| TC-IT-AUT-035 | PASS | — |
| TC-IT-AUT-036 | PASS | — |
| TC-IT-AUT-037 | PASS | — |
| TC-IT-AUT-038 | PASS | — |
| TC-IT-AUT-039 | PASS | — |
| TC-IT-AUT-040 | PASS | — |
| TC-IT-AUT-041 | PASS | — |
| TC-IT-AUT-042 | PASS | — |
| TC-IT-AUT-043 | PASS | — |
| TC-IT-AUT-044 | PASS | — |
| TC-IT-AUT-045 | PASS | — |
| TC-IT-AUT-046 | PASS | — |
| TC-IT-AUT-047 | PASS | — |
| TC-IT-AUT-048 | PASS | — |
| TC-IT-AUT-049 | PASS | — |
| TC-IT-AUT-050 | PASS | — |
| TC-IT-AUT-051 | PASS | — |
| TC-IT-AUT-052 | PASS | — |
| TC-IT-AUT-053 | PASS | — |
| TC-IT-AUT-054 | PASS | — |
| TC-IT-AUT-055 | PASS | — |
| TC-IT-AUT-056 | PASS | — |
| TC-IT-AUT-057 | PASS | — |
| TC-IT-AUT-058 | PASS | — |
| TC-IT-AUT-059 | PASS | — |
| TC-IT-AUT-060 | PASS | — |
| TC-IT-AUT-061 | FAIL | Chờ đối chiếu đặc tả email |
| TC-IT-AUT-062 | PASS | — |
| TC-IT-AUT-063 | PASS | — |
| TC-IT-AUT-064 | PASS | — |
| TC-IT-AUT-065 | PASS | — |
| TC-IT-AUT-066 | PASS | — |
| TC-IT-AUT-067 | PASS | — |
| TC-IT-AUT-068 | PASS | — |
| TC-IT-AUT-069 | PASS | — |
| TC-IT-AUT-070 | PASS | — |
| TC-IT-AUT-071 | PASS | — |

## TXN — Truy vết backend

| Condition | Yêu cầu | TC | Bao phủ thiết kế | Lý do |
|---|---|---|---|---|
| COND-TXN-001 | FR-TXN-01, BR-TXN-01, BR-TXN-06, DC-TXN-02, — | TC-IT-TXN-001 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-002 | FR-TXN-01, BR-TXN-01, BR-TXN-06, DC-TXN-02, — | TC-IT-TXN-001 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-003 | FR-TXN-02, BR-TXN-01, BR-TXN-07, DC-TXN-02, — | TC-IT-TXN-002 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-004 | FR-TXN-02, BR-TXN-01, BR-TXN-07, DC-TXN-02, — | TC-IT-TXN-002 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-005 | FR-TXN-03, BR-TXN-01, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, DC-TXN-02, — | TC-IT-TXN-003 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-006 | FR-TXN-03, BR-TXN-01, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, DC-TXN-02, — | TC-IT-TXN-003 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-007 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-012 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-008 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-013 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-009 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-014 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-010 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-015 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-011 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-016 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-012 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-017 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-013 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-018 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-014 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-019 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-015 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, — | TC-IT-TXN-020 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-016 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, — | TC-IT-TXN-002 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-017 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, — | TC-IT-TXN-073 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-018 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, — | TC-IT-TXN-074 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-019 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, — | TC-IT-TXN-075 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-020 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, — | TC-IT-TXN-076 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-021 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, — | TC-IT-TXN-077 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-022 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, — | TC-IT-TXN-078 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-023 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, — | TC-IT-TXN-079 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-024 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-02, — | TC-IT-TXN-001 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-025 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-02, — | TC-IT-TXN-002 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-026 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-02, — | TC-IT-TXN-003 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-027 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-02, — | TC-IT-TXN-092 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-028 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-02, — | TC-IT-TXN-093 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-029 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, — | TC-IT-CAT-105, TC-IT-CAT-106 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-030 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, — | TC-IT-TXN-095, TC-IT-TXN-096 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-031 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, — | TC-IT-TXN-097 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-032 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, — | TC-IT-TXN-098 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-033 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, — | TC-IT-CAT-115 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-034 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, — | TC-IT-CAT-114 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-035 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, — | TC-IT-CAT-109, TC-IT-CAT-110 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-036 | FR-TXN-01, FR-TXN-02, BR-TXN-04, BR-TXN-05, DC-TXN-05, DC-TXN-06, — | TC-IT-CAT-111, TC-IT-CAT-112, TC-IT-CAT-113 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-037 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, — | TC-IT-TXN-003 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-038 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, — | TC-IT-TXN-082 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-039 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, — | TC-IT-TXN-083 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-040 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, — | TC-IT-TXN-084 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-041 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, — | TC-IT-TXN-085 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-042 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, — | TC-IT-TXN-086 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-043 | FR-TXN-03, BR-TXN-08, DC-TXN-07, DC-TXN-08, — | TC-IT-TXN-087 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-044 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, —, NFR-REL-01 | TC-IT-TXN-008 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-045 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, —, NFR-REL-01 | TC-IT-TXN-004 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-046 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, —, NFR-REL-01 | TC-IT-TXN-005 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-047 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, —, NFR-REL-01 | TC-IT-TXN-003 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-048 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, —, NFR-REL-01 | TC-IT-TXN-005 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-049 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, —, NFR-REL-01 | TC-IT-TXN-226, TC-IT-TXN-227 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-050 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-04, — | TC-IT-TXN-112, TC-IT-TXN-122 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-051 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-04, — | TC-IT-TXN-119 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-052 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-04, — | TC-IT-TXN-120 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-053 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-TXN-04, — | TC-IT-TXN-121, TC-IT-TXN-123 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-054 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, —, — | TC-IT-TXN-112 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-055 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, —, — | TC-IT-TXN-113 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-056 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, —, — | TC-IT-TXN-114, TC-IT-TXN-117, TC-IT-TXN-118 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-057 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, —, — | TC-IT-TXN-115, TC-IT-TXN-117, TC-IT-TXN-118 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-058 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, —, — | TC-IT-TXN-116 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-059 | FR-TXN-04, FR-TXN-15, FR-TXN-16, BR-TXN-13, BR-TXN-14, BR-TXN-24, BR-TXN-25, —, — | TC-IT-TXN-028 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-060 | FR-TXN-05, —, DC-TXN-09, — | TC-IT-TXN-126, TC-IT-TXN-127 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-061 | FR-TXN-05, —, DC-TXN-09, — | TC-IT-TXN-128 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-062 | FR-TXN-05, —, DC-TXN-09, — | TC-IT-TXN-129 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-063 | FR-TXN-05, —, DC-TXN-09, — | TC-IT-TXN-130 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-064 | FR-TXN-05, —, DC-TXN-10, — | TC-IT-TXN-131, TC-IT-TXN-132 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-065 | FR-TXN-05, —, DC-TXN-10, — | TC-IT-TXN-133 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-066 | FR-TXN-05, —, DC-TXN-10, — | TC-IT-TXN-134 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-067 | FR-TXN-05, —, DC-TXN-10, — | TC-IT-TXN-135 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-068 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | TC-IT-TXN-031, TC-IT-TXN-033, TC-IT-TXN-037 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-069 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | TC-IT-TXN-032, TC-IT-TXN-034, TC-IT-TXN-038 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-070 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | TC-IT-TXN-035, TC-IT-TXN-036, TC-IT-TXN-040 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-071 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | TC-IT-TXN-045 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-072 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | TC-IT-TXN-046 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-073 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | TC-IT-TXN-043 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-074 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | TC-IT-TXN-047 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-075 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, NFR-REL-02 | TC-IT-TXN-048 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-076 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, —, NFR-REL-02 | TC-IT-TXN-049 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-077 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, —, NFR-REL-02 | TC-IT-TXN-050 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-078 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, —, NFR-REL-02 | TC-IT-TXN-051 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-079 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, —, NFR-REL-02 | TC-IT-TXN-052, TC-IT-TXN-053, TC-IT-TXN-054 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-080 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, —, NFR-REL-02 | TC-IT-TXN-055 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-081 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, —, NFR-REL-02 | TC-IT-TXN-056 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-082 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, —, NFR-REL-02 | TC-IT-TXN-057 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-083 | FR-TXN-11, FR-TXN-12, BR-TXN-03, —, NFR-SEC-02 | TC-IT-TXN-142 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-084 | FR-TXN-11, FR-TXN-12, BR-TXN-03, —, NFR-SEC-02 | TC-IT-TXN-143 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-085 | FR-TXN-11, FR-TXN-12, BR-TXN-03, —, NFR-SEC-02 | TC-IT-TXN-144 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-086 | FR-TXN-11, FR-TXN-12, BR-TXN-03, —, NFR-SEC-02 | TC-IT-TXN-145 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-087 | FR-TXN-11, FR-TXN-12, BR-TXN-03, —, NFR-SEC-02 | TC-IT-TXN-146 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-088 | FR-TXN-13, —, DC-TXN-14, — | TC-IT-TXN-148 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-089 | FR-TXN-13, —, DC-TXN-14, — | TC-IT-TXN-149 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-090 | FR-TXN-13, —, DC-TXN-14, — | TC-IT-TXN-150 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-091 | FR-TXN-13, —, DC-TXN-14, — | TC-IT-TXN-151 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-092 | FR-TXN-13, —, DC-TXN-15, — | TC-IT-TXN-152 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-093 | FR-TXN-13, —, DC-TXN-15, — | TC-IT-TXN-153 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-094 | FR-TXN-13, —, DC-TXN-15, — | TC-IT-TXN-154 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-095 | FR-TXN-13, —, DC-TXN-16, — | TC-IT-TXN-163, TC-IT-TXN-171, TC-IT-TXN-172 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-096 | FR-TXN-13, —, DC-TXN-16, — | TC-IT-TXN-164 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-097 | FR-TXN-13, —, DC-TXN-16, — | TC-IT-TXN-165 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-098 | FR-TXN-13, —, DC-TXN-16, — | TC-IT-TXN-162 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-099 | FR-TXN-13, —, DC-TXN-16, — | TC-IT-TXN-166 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-100 | FR-TXN-14, —, DC-TXN-17, — | TC-IT-TXN-177 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-101 | FR-TXN-14, —, DC-TXN-17, — | TC-IT-TXN-175 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-102 | FR-TXN-14, —, DC-TXN-17, — | TC-IT-TXN-178 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-103 | FR-TXN-14, —, DC-TXN-17, — | TC-IT-TXN-174, TC-IT-TXN-176, TC-IT-TXN-179 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-104 | FR-TXN-14, —, DC-TXN-18, — | TC-IT-TXN-180 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-105 | FR-TXN-14, —, DC-TXN-18, — | TC-IT-TXN-181 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-106 | FR-TXN-14, —, DC-TXN-18, — | TC-IT-TXN-182 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-107 | FR-TXN-06, —, DC-TXN-11, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-108 | FR-TXN-06, —, DC-TXN-11, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-109 | FR-TXN-06, —, DC-TXN-11, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-110 | FR-TXN-06, —, DC-TXN-11, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-111 | FR-TXN-06, —, DC-TXN-12, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-112 | FR-TXN-06, —, DC-TXN-12, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-113 | FR-TXN-06, —, DC-TXN-12, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-114 | FR-TXN-06, —, DC-TXN-13, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-115 | FR-TXN-06, —, DC-TXN-13, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-116 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, —, NFR-USA-04 | TC-IT-AIQ-001–TC-IT-AIQ-011 | Một phần (BL-02, NOT RUN) | Bộ 11 ảnh; chưa bao phủ mọi biến thể |
| COND-TXN-117 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, —, NFR-USA-04 | TC-IT-AIQ-001–TC-IT-AIQ-011 | Một phần (BL-02, NOT RUN) | Bộ 11 ảnh; chưa bao phủ mọi biến thể |
| COND-TXN-118 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, —, NFR-USA-04 | TC-IT-AIQ-001–TC-IT-AIQ-011 | Một phần (BL-02, NOT RUN) | Bộ 11 ảnh; chưa bao phủ mọi biến thể |
| COND-TXN-119 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, —, NFR-USA-04 | TC-IT-AIQ-001–TC-IT-AIQ-011 | Một phần (BL-02, NOT RUN) | Bộ 11 ảnh; chưa bao phủ mọi biến thể |
| COND-TXN-120 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, —, NFR-USA-04 | TC-IT-AIQ-001–TC-IT-AIQ-011 | Một phần (BL-02, NOT RUN) | Bộ 11 ảnh; chưa bao phủ mọi biến thể |
| COND-TXN-121 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, —, NFR-USA-04 | TC-IT-AIQ-001–TC-IT-AIQ-011 | Một phần (BL-02, NOT RUN) | Chỉ kiểm tra ID thuộc A; chưa thử cách ly chủ động |
| COND-TXN-122 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, —, NFR-USA-04 | — | Chờ AI | Phạm vi AI |
| COND-TXN-123 | FR-TXN-07, FR-TXN-08, BR-TXN-18, BR-TXN-19, —, NFR-USA-04 | — | Chờ AI | Phạm vi AI |
| COND-TXN-124 | FR-TXN-09, BR-TXN-18, —, NFR-USA-04 | — | Chờ AI | Phạm vi AI |
| COND-TXN-125 | FR-TXN-09, BR-TXN-18, —, NFR-USA-04 | — | Chờ AI | Phạm vi AI |
| COND-TXN-126 | FR-TXN-09, BR-TXN-18, —, NFR-USA-04 | — | Chờ AI | Phạm vi AI |
| COND-TXN-127 | FR-TXN-09, BR-TXN-18, —, NFR-USA-04 | — | Chờ AI | Phạm vi AI |
| COND-TXN-128 | FR-TXN-09, BR-TXN-18, —, NFR-USA-04 | — | Chờ AI | Phạm vi AI |
| COND-TXN-129 | FR-TXN-09, BR-TXN-18, —, NFR-USA-04 | — | Chờ AI | Phạm vi AI |
| COND-TXN-130 | FR-TXN-11, —, DC-COM-04, — | TC-IT-TXN-186 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-131 | FR-TXN-11, —, DC-COM-04, — | TC-IT-TXN-187 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-132 | FR-TXN-11, —, DC-COM-04, — | TC-IT-TXN-188 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-133 | FR-TXN-11, —, DC-COM-04, — | TC-IT-TXN-189 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-134 | FR-TXN-11, —, DC-COM-04, — | TC-IT-TXN-190 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-135 | FR-TXN-11, —, DC-COM-04, — | TC-IT-TXN-191 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-136 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-186 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-137 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-192 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-138 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-193 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-139 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-194 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-140 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-195 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-141 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-196 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-142 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-197 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-143 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-198 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-144 | FR-TXN-11, —, DC-COM-05, — | TC-IT-TXN-199 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-145 | FR-TXN-11, —, DC-COM-04, DC-COM-05, — | TC-IT-TXN-200 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-146 | FR-TXN-11, —, DC-COM-04, DC-COM-05, — | TC-IT-TXN-201 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-147 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-02, NFR-SEC-06 | TC-IT-TXN-204, TC-IT-TXN-210 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-148 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-06, NFR-SEC-06 | TC-IT-TXN-205, TC-IT-TXN-211 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-149 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-03, NFR-SEC-06 | TC-IT-TXN-206, TC-IT-TXN-212 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-150 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-07, NFR-SEC-06 | TC-IT-TXN-207, TC-IT-TXN-213 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-151 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-07, NFR-SEC-06 | TC-IT-TXN-208, TC-IT-TXN-214 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-152 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-07, NFR-SEC-06 | TC-IT-TXN-209, TC-IT-TXN-215 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-153 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-01, — | TC-IT-TXN-083, TC-IT-TXN-097 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-154 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-01, — | TC-IT-TXN-084, TC-IT-TXN-098 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-155 | FR-TXN-01, FR-TXN-02, FR-TXN-03, —, DC-COM-01, — | TC-IT-TXN-089, TC-IT-TXN-099 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-156 | FR-TXN-11, —, —, NFR-SEC-01, NFR-SEC-05 | TC-IT-TXN-216 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-157 | FR-TXN-11, —, —, NFR-SEC-01, NFR-SEC-05 | TC-IT-TXN-217 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-158 | FR-TXN-11, —, —, NFR-SEC-01, NFR-SEC-05 | TC-IT-TXN-218 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-159 | FR-TXN-15, BR-TXN-14, —, — | TC-IT-TXN-114, TC-IT-TXN-117, TC-IT-TXN-118 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-160 | FR-TXN-02, FR-TXN-03, BR-TXN-25, —, — | TC-IT-TXN-024 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-161 | FR-TXN-02, FR-TXN-15, BR-TXN-25, —, — | TC-IT-TXN-026 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-162 | FR-TXN-10, BR-TXN-15, BR-TXN-25, —, — | TC-IT-TXN-065 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-163 | FR-TXN-17, BR-TXN-16, BR-TXN-25, —, — | TC-IT-TXN-061, TC-IT-TXN-068 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-164 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-25, —, — | TC-IT-TXN-070, TC-IT-TXN-071, TC-IT-TXN-072 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-165 | FR-TXN-10, BR-TXN-15, BR-TXN-25, —, — | TC-IT-TXN-063, TC-IT-TXN-064, TC-IT-TXN-066, TC-IT-TXN-067, TC-IT-TXN-044 | Đã ánh xạ | Chưa thực thi |
| COND-TXN-166 | FR-TXN-07, BR-TXN-26, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-167 | FR-TXN-07, BR-TXN-26, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-168 | FR-TXN-07, BR-TXN-26, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-169 | FR-TXN-07, BR-TXN-27, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-170 | FR-TXN-07, BR-TXN-28, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-171 | FR-TXN-07, BR-TXN-28, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-172 | FR-TXN-07, BR-TXN-28, —, — | TC-IT-AIQ-001–TC-IT-AIQ-011 | Một phần (BL-02, NOT RUN) | Bộ 11 ảnh; chưa bao phủ mọi biến thể |
| COND-TXN-173 | FR-TXN-07, BR-TXN-29, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-174 | FR-TXN-08, BR-TXN-31, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-175 | FR-TXN-08, BR-TXN-31, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-176 | FR-TXN-08, BR-TXN-31, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-177 | FR-TXN-08, BR-TXN-31, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-178 | FR-TXN-08, BR-TXN-31, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-179 | FR-TXN-08, BR-TXN-32, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-180 | FR-TXN-08, BR-TXN-30, —, — | — | Chờ AI | Phạm vi AI |
| COND-TXN-181 | FR-TXN-07, BR-TXN-26, —, NFR-SEC-14 | — | Chờ AI | Phạm vi AI |
| COND-TXN-182 | FR-TXN-07, BR-TXN-26, —, NFR-SEC-15 | — | Chờ AI | Phạm vi AI |
| COND-TXN-183 | FR-TXN-07, BR-TXN-26, —, NFR-SEC-15 | — | Chờ AI | Phạm vi AI |
| COND-TXN-184 | FR-TXN-07, BR-TXN-32, —, NFR-REL-11 | — | Chờ AI | Phạm vi AI |
| COND-TXN-185 | FR-TXN-07, BR-TXN-32, —, NFR-REL-11 | — | Chờ AI | Phạm vi AI |
| COND-TXN-186 | FR-TXN-07, BR-TXN-32, —, NFR-REL-11 | — | Chờ AI | Phạm vi AI |
| COND-TXN-187 | FR-TXN-09, BR-TXN-18, —, NFR-REL-11 | — | Chờ AI | Phạm vi AI |
| COND-TXN-188 | FR-TXN-06, BR-TXN-18, —, NFR-SEC-16 | — | Chờ AI | Phạm vi AI |
| COND-TXN-189 | FR-TXN-02, FR-TXN-04, BR-TXN-07, BR-TXN-25 | TC-IT-TXN-006 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-190 | FR-TXN-02, FR-TXN-04, BR-TXN-07, BR-TXN-25 | TC-IT-TXN-007 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-191 | FR-TXN-01 | TC-IT-TXN-009 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-192 | FR-TXN-02 | TC-IT-TXN-010 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-193 | FR-TXN-03, FR-TXN-04, BR-TXN-10, BR-TXN-11, BR-TXN-12 | TC-IT-TXN-011 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-194 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | TC-IT-TXN-021 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-195 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | TC-IT-TXN-022 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-196 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03 | TC-IT-TXN-023 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-197 | FR-TXN-02, FR-TXN-15, BR-TXN-13, BR-TXN-25 | TC-IT-TXN-025 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-198 | FR-TXN-02, FR-TXN-15, BR-TXN-13, BR-TXN-25 | TC-IT-TXN-027 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-199 | FR-TXN-02, FR-TXN-15, BR-TXN-13, BR-TXN-25 | TC-IT-TXN-029 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-200 | FR-TXN-02, FR-TXN-15, BR-TXN-13, BR-TXN-25 | TC-IT-TXN-030 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-201 | FR-TXN-10, BR-TXN-15, BR-TXN-25 | TC-IT-TXN-039 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-202 | FR-TXN-10, BR-TXN-15, BR-TXN-25, DC-TXN-06 | TC-IT-TXN-041 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-203 | FR-TXN-10, BR-TXN-15, BR-TXN-25, DC-TXN-09 | TC-IT-TXN-042 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-204 | FR-TXN-17, BR-TXN-16, BR-TXN-25 | TC-IT-TXN-058 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-205 | FR-TXN-17, BR-TXN-16, BR-TXN-25 | TC-IT-TXN-059 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-206 | FR-TXN-17, BR-TXN-16, BR-TXN-25 | TC-IT-TXN-060 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-207 | FR-TXN-17, BR-TXN-16, BR-TXN-25 | TC-IT-TXN-062 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-208 | FR-TXN-17, BR-TXN-16, BR-TXN-25 | TC-IT-TXN-069 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-209 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-01 | TC-IT-TXN-080 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-210 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-01 | TC-IT-TXN-081 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-211 | FR-TXN-03, BR-TXN-08, DC-TXN-07 | TC-IT-TXN-088 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-212 | FR-TXN-03, BR-TXN-08, DC-TXN-07 | TC-IT-TXN-090 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-213 | FR-TXN-03, BR-TXN-08, DC-TXN-07 | TC-IT-TXN-091 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-214 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-02 | TC-IT-TXN-094 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-215 | FR-TXN-01, FR-TXN-02, DC-TXN-05, DC-TXN-06 | TC-IT-TXN-100 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-216 | FR-TXN-01, FR-TXN-02, DC-TXN-05, DC-TXN-06 | TC-IT-TXN-101 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-217 | FR-TXN-10 | TC-IT-TXN-102 | Characterization | Characterization: khảo sát hành vi; không xác lập quy tắc mới. |
| COND-TXN-218 | FR-TXN-10 | TC-IT-TXN-103 | Characterization | Characterization: khảo sát hành vi; không xác lập quy tắc mới. |
| COND-TXN-219 | FR-TXN-10 | TC-IT-TXN-104 | Characterization | Characterization: khảo sát hành vi; không xác lập quy tắc mới. |
| COND-TXN-220 | FR-TXN-10 | TC-IT-TXN-105 | Characterization | Characterization: khảo sát hành vi; không xác lập quy tắc mới. |
| COND-TXN-221 | FR-TXN-10 | TC-IT-TXN-106 | Characterization | Characterization: khảo sát hành vi; không xác lập quy tắc mới. |
| COND-TXN-222 | FR-TXN-17, BR-TXN-16, BR-TXN-25 | TC-IT-TXN-107 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-223 | FR-TXN-17, BR-TXN-16, BR-TXN-25 | TC-IT-TXN-108 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-224 | FR-TXN-12, NFR-REL-04 | TC-IT-TXN-109 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-225 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-COM-07 | TC-IT-TXN-110 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-226 | FR-TXN-10, DC-COM-07 | TC-IT-TXN-111 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-227 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-04 | TC-IT-TXN-124 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-228 | FR-TXN-01, FR-TXN-02, FR-TXN-03, DC-TXN-04 | TC-IT-TXN-125 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-229 | FR-TXN-05, DC-TXN-10 | TC-IT-TXN-136 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-230 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | TC-IT-TXN-137 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-231 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | TC-IT-TXN-138 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-232 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | TC-IT-TXN-139 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-233 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | TC-IT-TXN-140 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-234 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | TC-IT-TXN-141 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-235 | FR-TXN-12 | TC-IT-TXN-147 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-236 | FR-TXN-13 | TC-IT-TXN-155 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-237 | FR-TXN-13 | TC-IT-TXN-156 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-238 | FR-TXN-13, NFR-SEC-02 | TC-IT-TXN-157 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-239 | FR-TXN-13, NFR-SEC-02 | TC-IT-TXN-158 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-240 | FR-TXN-13 | TC-IT-TXN-159 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-241 | FR-TXN-13 | TC-IT-TXN-160 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-242 | FR-TXN-13 | TC-IT-TXN-161 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-243 | FR-TXN-13, DC-TXN-16 | TC-IT-TXN-167 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-244 | FR-TXN-13, DC-TXN-16 | TC-IT-TXN-168 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-245 | FR-TXN-13, DC-TXN-16 | TC-IT-TXN-169 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-246 | FR-TXN-13, DC-TXN-16 | TC-IT-TXN-170 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-247 | FR-TXN-13, DC-TXN-16 | TC-IT-TXN-173 | Characterization | Characterization: khảo sát hành vi; không xác lập quy tắc mới. |
| COND-TXN-248 | FR-TXN-14, DC-TXN-17, DC-TXN-18 | TC-IT-TXN-183 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-249 | FR-TXN-14, DC-TXN-17, DC-TXN-18 | TC-IT-TXN-184 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-250 | FR-TXN-14, DC-TXN-17, DC-TXN-18 | TC-IT-TXN-185 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-251 | FR-TXN-11, DC-COM-04, DC-COM-05 | TC-IT-TXN-202 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-252 | FR-TXN-11, DC-COM-04, DC-COM-05 | TC-IT-TXN-203 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-253 | FR-TXN-01, FR-TXN-02, FR-TXN-03, NFR-SEC-01 | TC-IT-TXN-219 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-254 | FR-TXN-10, NFR-SEC-01 | TC-IT-TXN-220 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-255 | FR-TXN-17, NFR-SEC-01 | TC-IT-TXN-221 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-256 | FR-TXN-12, NFR-SEC-01 | TC-IT-TXN-222 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-257 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-223 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-258 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-224 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-259 | FR-TXN-01, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-225 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-260 | FR-TXN-03, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-228 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-261 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-229 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-262 | FR-TXN-17, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-230 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-263 | FR-TXN-10, FR-TXN-17, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-231 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-264 | FR-TXN-10, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-232 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-265 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-233 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-266 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-234 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-267 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-235 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-268 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-236 | Chi tiết thiết kế; cần đối chiếu | Chi tiết hợp đồng API hoặc kỹ thuật theo thiết kế TC; chưa xác nhận thành BR/DC riêng. |
| COND-TXN-269 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-237 | Characterization | Characterization: khảo sát hành vi; không xác lập quy tắc mới. |
| COND-TXN-270 | FR-TXN-04, BR-TXN-25, NFR-REL-08 | TC-IT-TXN-238 | Characterization | Characterization: khảo sát hành vi; không xác lập quy tắc mới. |
| COND-TXN-271 | FR-TXN-02, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-239 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-272 | FR-TXN-02, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-240 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-273 | FR-TXN-02, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-241 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-274 | FR-TXN-02, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-242 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-275 | FR-TXN-02, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-243 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-276 | FR-TXN-03, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-244 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-277 | FR-TXN-10, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-245 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-278 | FR-TXN-17, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-246 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-279 | FR-TXN-01, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-247 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-TXN-280 | FR-TXN-15, FR-TXN-16, FR-ACC-04, BR-ACC-12, BR-SAV-33 | TC-IT-TXN-248 | Đã ánh xạ thiết kế | Liên kết theo thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |

### Bổ sung truy vết AUT-074 (23/12/2026)

| TC ID | FR | BR | DC | Điều kiện | Status | Defect |
|---|---|---|---|---|---|---|
| TC-IT-AUT-074 | FR-AUT-01 | BR-AUT-01 | DC-AUT-03, DC-AUT-04 | COND-AUT-005 (phản hồi đồng thời) | FAIL — run 51280425636 | DEF-AUT-004 (đã xác nhận bằng TC chính thức) |

AUT-004 giữ PASS theo assertion dữ liệu; chưa tổng hợp lại toàn AUT do DC đang chuẩn hóa.

Bằng chứng AUT-074: [Log](https://github.com/mpiceus/finmate/actions/runs/51280425636/job/158406473669), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51280425636/artifacts/17640378385). AUT-004 PASS theo dữ liệu; AUT-074 FAIL theo response. Chưa chốt tổng AUT do DC/TC email chưa đồng bộ.

### Truy vết biên email độc lập — run 51285050019

| TC ID | DC | Status | Defect |
|---|---|---|---|
| TC-IT-AUT-038 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-061 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-066 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-072 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-073 | DC-AUT-02 | FAIL | DEF-AUT-003 |
| TC-IT-AUT-075 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-076 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-077 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-078 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-079 | DC-AUT-02 | FAIL | DEF-AUT-002 |
| TC-IT-AUT-080 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-081 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-082 | DC-AUT-02 | PASS | — |
| TC-IT-AUT-083 | DC-AUT-02 | FAIL | DEF-AUT-005 (đề xuất) |
[Log](https://github.com/mpiceus/finmate/actions/runs/51285050019/job/158421824591), [Artifact](https://github.com/mpiceus/finmate/actions/runs/51285050019/artifacts/17641639610)


## REC — Truy vết thiết kế backend

| Condition | Yêu cầu | TC | Bao phủ thiết kế | Lý do |
|---|---|---|---|---|
| COND-REC-001 | FR-REC-01, DC-REC-01 | TC-IT-REC-001 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-002 | FR-REC-01, DC-REC-01 | TC-IT-REC-002 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-003 | FR-REC-01, DC-REC-01 | TC-IT-REC-003 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-004 | FR-REC-01, DC-REC-01 | TC-IT-REC-004 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-005 | FR-REC-01, DC-REC-01 | TC-IT-REC-005 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-006 | FR-REC-01, BR-REC-03, DC-REC-02 | TC-IT-REC-011 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-007 | FR-REC-01, BR-REC-03, DC-REC-02 | TC-IT-REC-012 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-008 | FR-REC-01, BR-REC-03, DC-REC-02 | TC-IT-REC-013 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-009 | FR-REC-01, BR-REC-03, DC-REC-02 | TC-IT-REC-014 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-010 | FR-REC-01, DC-REC-03 | TC-IT-REC-020 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-011 | FR-REC-01, DC-REC-03 | TC-IT-REC-021 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-012 | FR-REC-01, DC-REC-03 | TC-IT-REC-022 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-013 | FR-REC-01, DC-REC-03 | TC-IT-REC-023 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-014 | FR-REC-01, DC-REC-03 | TC-IT-REC-024 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-015 | FR-REC-01, DC-REC-03 | TC-IT-REC-025 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-016 | FR-REC-01, DC-REC-03 | TC-IT-REC-026 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-017 | FR-REC-01, BR-REC-04, DC-REC-04 | TC-IT-REC-037 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-018 | FR-REC-01, BR-REC-04, DC-REC-04 | TC-IT-REC-038 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-019 | FR-REC-01, BR-REC-04, DC-REC-04 | TC-IT-REC-039 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-020 | FR-REC-01, BR-REC-04, DC-REC-04 | TC-IT-REC-040 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-021 | FR-REC-01, BR-REC-04, DC-REC-04 | TC-IT-REC-041 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-022 | FR-REC-01, BR-REC-04, DC-REC-05 | TC-IT-REC-049 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-023 | FR-REC-01, BR-REC-04, DC-REC-05 | TC-IT-REC-050 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-024 | FR-REC-01, BR-REC-04, DC-REC-05 | TC-IT-REC-051 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-025 | FR-REC-01, BR-REC-04, DC-REC-05 | TC-IT-REC-052 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-026 | FR-REC-01, BR-REC-04, DC-REC-05 | TC-IT-REC-053 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-027 | FR-REC-01, BR-REC-04, DC-REC-05 | TC-IT-REC-054 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-028 | FR-REC-01, BR-REC-01, DC-REC-06 | TC-IT-REC-062 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-029 | FR-REC-01, BR-REC-01, DC-REC-06 | TC-IT-REC-063 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-030 | FR-REC-01, BR-REC-01, DC-REC-06 | TC-IT-REC-064 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-031 | FR-REC-01, BR-REC-01, DC-REC-06 | TC-IT-REC-065 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-032 | FR-REC-01, BR-REC-01, DC-REC-06 | TC-IT-REC-066 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-033 | FR-REC-01, BR-REC-01, DC-REC-06 | TC-IT-REC-067 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-034 | FR-REC-01, DC-REC-07 | TC-IT-REC-072 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-035 | FR-REC-01, DC-REC-07 | TC-IT-REC-073 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-036 | FR-REC-01, DC-REC-07 | TC-IT-REC-074 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-037 | FR-REC-01, BR-REC-02, DC-REC-08 | TC-IT-REC-082 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-038 | FR-REC-01, BR-REC-02, DC-REC-08 | TC-IT-REC-084 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-039 | FR-REC-01, BR-REC-02, DC-REC-08 | TC-IT-REC-085 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-040 | FR-REC-01, BR-REC-02, DC-REC-08 | TC-IT-REC-086 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-041 | FR-REC-01, BR-REC-02, DC-REC-08 | TC-IT-REC-087 | Đầy đủ (backend) | Payload, HTTP và DB assertion đã xác định; NOT RUN |
| COND-REC-042 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-098, TC-UT-REC-001 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-043 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-099, TC-UT-REC-002, TC-UT-REC-003 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-044 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-100, TC-UT-REC-005, TC-UT-REC-007 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-045 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-101, TC-UT-REC-008 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-046 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-102, TC-UT-REC-010 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-047 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-103, TC-UT-REC-024 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-048 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-107 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-049 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-113, TC-IT-REC-114 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-050 | FR-REC-02, BR-REC-01, BR-REC-05, BR-REC-06, NFR-REL-03 | TC-IT-REC-121, TC-IT-REC-122 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-051 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | TC-IT-REC-151, TC-IT-REC-157, TC-IT-REC-228 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-052 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | TC-IT-REC-230 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-053 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | TC-IT-REC-239, TC-IT-REC-240 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-054 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | TC-IT-REC-207, TC-IT-REC-261, TC-IT-REC-263 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-055 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | TC-IT-REC-208, TC-IT-REC-260, TC-IT-REC-262 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-056 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | TC-IT-REC-194 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-057 | FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, NFR-REL-03 | TC-IT-REC-201 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-058 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | TC-IT-REC-266 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-059 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | TC-IT-REC-270, TC-IT-REC-302 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-060 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | TC-IT-REC-271 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-061 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | TC-IT-REC-278, TC-IT-REC-315, TC-IT-REC-316, TC-IT-REC-492 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-062 | FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | TC-IT-REC-282 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-063 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | TC-IT-REC-320, TC-IT-REC-333, TC-IT-REC-350, TC-IT-REC-415, TC-IT-REC-407 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-064 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | TC-IT-REC-344, TC-IT-REC-349, TC-IT-REC-351, TC-IT-REC-419 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-065 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | TC-IT-REC-321, TC-IT-REC-416 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-066 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | TC-IT-REC-392 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-067 | FR-REC-06, BR-REC-11, BR-REC-16, DC-REC-12 | TC-IT-REC-334 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-068 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | TC-IT-REC-427, TC-IT-REC-429 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-069 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | TC-IT-REC-448, TC-IT-REC-493 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-070 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | TC-IT-REC-453, TC-IT-REC-455 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-071 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | TC-IT-REC-440 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-072 | FR-REC-07, FR-REC-08, BR-REC-12, BR-REC-13 | TC-IT-REC-466 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-073 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | TC-IT-REC-504 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-074 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | TC-IT-REC-557 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-075 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | TC-IT-REC-579 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-076 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | TC-IT-REC-560 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-077 | FR-REC-09, FR-REC-10, FR-REC-11, BR-REC-04, NFR-SEC-02 | TC-IT-REC-646 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-078 | FR-REC-03, BR-REC-14 | TC-IT-REC-251 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-079 | FR-REC-03, BR-REC-14 | TC-IT-REC-253 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-080 | FR-REC-12, FR-REC-13, BR-REC-15 | TC-IT-REC-659 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-081 | FR-REC-12, FR-REC-13, BR-REC-15 | TC-IT-REC-694, TC-IT-REC-695 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-082 | FR-REC-12, FR-REC-13, BR-REC-15 | TC-IT-REC-696, TC-IT-REC-698, TC-IT-REC-761, TC-IT-REC-762, TC-IT-REC-763, TC-IT-REC-764 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-083 | FR-REC-12, FR-REC-13, BR-REC-15 | TC-IT-REC-725 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-084 | FR-REC-12, FR-REC-13, BR-REC-15 | TC-IT-REC-672 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-085 | FR-REC-12, FR-REC-13, BR-REC-15 | TC-IT-REC-671 | Một phần | IT đã cụ thể hóa; còn mức S theo test conditions |
| COND-REC-086 | FR-REC-09, DC-COM-04 | TC-IT-REC-537 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-087 | FR-REC-09, DC-COM-04 | TC-IT-REC-538 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-088 | FR-REC-09, DC-COM-04 | TC-IT-REC-539 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-089 | FR-REC-09, DC-COM-04 | TC-IT-REC-540 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-090 | FR-REC-09, DC-COM-04 | TC-IT-REC-541 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-091 | FR-REC-09, DC-COM-04 | TC-IT-REC-542 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-092 | FR-REC-09, DC-COM-05 | TC-IT-REC-543 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-093 | FR-REC-09, DC-COM-05 | TC-IT-REC-544 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-094 | FR-REC-09, DC-COM-05 | TC-IT-REC-545 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-095 | FR-REC-09, DC-COM-05 | TC-IT-REC-546 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-096 | FR-REC-09, DC-COM-05 | TC-IT-REC-547 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-097 | FR-REC-09, DC-COM-05 | TC-IT-REC-548 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-098 | FR-REC-09, DC-COM-05 | TC-IT-REC-549 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-099 | FR-REC-09, DC-COM-05 | TC-IT-REC-550 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-100 | FR-REC-09, DC-COM-05 | TC-IT-REC-551 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-101 | FR-REC-09, DC-COM-04, DC-COM-05 | TC-IT-REC-552 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-102 | FR-REC-09, DC-COM-04, DC-COM-05 | TC-IT-REC-553 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-103 | FR-REC-11, DC-COM-04 | TC-IT-REC-621 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-104 | FR-REC-11, DC-COM-04 | TC-IT-REC-622 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-105 | FR-REC-11, DC-COM-04 | TC-IT-REC-623 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-106 | FR-REC-11, DC-COM-04 | TC-IT-REC-624 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-107 | FR-REC-11, DC-COM-04 | TC-IT-REC-625 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-108 | FR-REC-11, DC-COM-04 | TC-IT-REC-626 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-109 | FR-REC-11, DC-COM-05 | TC-IT-REC-627 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-110 | FR-REC-11, DC-COM-05 | TC-IT-REC-628 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-111 | FR-REC-11, DC-COM-05 | TC-IT-REC-629 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-112 | FR-REC-11, DC-COM-05 | TC-IT-REC-630 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-113 | FR-REC-11, DC-COM-05 | TC-IT-REC-631 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-114 | FR-REC-11, DC-COM-05 | TC-IT-REC-632 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-115 | FR-REC-11, DC-COM-05 | TC-IT-REC-633 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-116 | FR-REC-11, DC-COM-05 | TC-IT-REC-634 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-117 | FR-REC-11, DC-COM-05 | TC-IT-REC-635 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-118 | FR-REC-11, DC-COM-04, DC-COM-05 | TC-IT-REC-636 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-119 | FR-REC-11, DC-COM-04, DC-COM-05 | TC-IT-REC-637 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-120 | FR-REC-01, DC-COM-02, NFR-SEC-06 | TC-IT-REC-095 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-121 | FR-REC-01, DC-COM-06, NFR-SEC-06 | TC-IT-REC-091 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-122 | FR-REC-01, DC-COM-03, NFR-SEC-06 | TC-IT-REC-094 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-123 | FR-REC-01, DC-COM-07, NFR-SEC-06 | TC-IT-REC-092 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-124 | FR-REC-01, DC-COM-07, NFR-SEC-06 | TC-IT-REC-093 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-125 | FR-REC-09, NFR-SEC-01, NFR-SEC-05 | TC-IT-REC-096 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-126 | FR-REC-09, NFR-SEC-01, NFR-SEC-05 | TC-IT-REC-097 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-127 | FR-REC-09, NFR-SEC-01, NFR-SEC-05 | TC-IT-REC-765 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-128 | FR-REC-02, BR-REC-01 | TC-IT-REC-105, TC-UT-REC-012, TC-UT-REC-013, TC-UT-REC-014, TC-UT-REC-015, TC-UT-REC-020, TC-UT-REC-027 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-129 | FR-REC-02, BR-REC-01 | TC-IT-REC-106, TC-UT-REC-016, TC-UT-REC-017 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-130 | FR-REC-02, BR-REC-17 | TC-IT-REC-117, TC-IT-REC-123, TC-IT-REC-656 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-131 | FR-REC-07, BR-REC-12 | TC-IT-REC-428, TC-IT-REC-429 | Một phần | Backend đã cụ thể hóa; còn System Test |
| COND-REC-132 | FR-REC-07, BR-REC-12 | TC-IT-REC-430, TC-IT-REC-482 | Một phần | Backend đã cụ thể hóa; còn System Test |
| COND-REC-133 | FR-REC-08, BR-REC-13 | TC-IT-REC-454, TC-IT-REC-455, TC-IT-REC-489, TC-IT-REC-496, TC-IT-REC-497, TC-IT-REC-498, TC-IT-REC-499 | Một phần | Backend đã cụ thể hóa; còn System Test |
| COND-REC-134 | FR-REC-06, BR-REC-11 | TC-IT-REC-331, TC-IT-REC-332 | Một phần | Backend đã cụ thể hóa; còn System Test |
| COND-REC-135 | FR-REC-03, BR-REC-08 | TC-IT-REC-233, TC-IT-REC-264, TC-IT-REC-265 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-136 | FR-REC-03, BR-REC-07, BR-TXN-25 | TC-IT-REC-221 | Một phần | Backend đã cụ thể hóa; còn System Test |
| COND-REC-137 | FR-REC-12, BR-REC-15 | TC-IT-REC-699 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-138 | FR-REC-13, BR-REC-15 | TC-IT-REC-731 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-139 | FR-REC-12, BR-REC-18 | TC-IT-REC-680 | Đầy đủ (backend) | Fixture và oracle backend đã cụ thể hóa; NOT RUN |
| COND-REC-140 | FR-REC-02 | TC-UT-REC-029 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-141 | FR-REC-02 | TC-UT-REC-030 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-142 | FR-REC-06, BR-REC-11 | TC-IT-REC-417 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-143 | FR-REC-06, BR-REC-11 | TC-IT-REC-418 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-144 | FR-REC-06, BR-REC-11 | TC-IT-REC-420 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-145 | FR-REC-01, FR-REC-02 | TC-IT-REC-146 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-146 | FR-REC-01, FR-REC-02 | TC-IT-REC-147 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-147 | FR-REC-01, FR-REC-02 | TC-IT-REC-148 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-148 | FR-REC-01, FR-REC-02 | TC-IT-REC-149 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-149 | FR-REC-01, FR-REC-02 | TC-IT-REC-150 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-150 | FR-REC-06 | TC-IT-REC-421 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-151 | FR-REC-06 | TC-IT-REC-422 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-152 | FR-REC-06 | TC-IT-REC-423 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-153 | FR-REC-06 | TC-IT-REC-424 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-154 | FR-REC-06 | TC-IT-REC-425 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-155 | FR-REC-06 | TC-IT-REC-426 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-156 | FR-REC-03 | TC-IT-REC-494 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-157 | FR-REC-06 | TC-IT-REC-495 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-158 | FR-REC-07, FR-REC-08 | TC-IT-REC-500 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-159 | FR-REC-07, FR-REC-08 | TC-IT-REC-501 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-160 | FR-REC-07, FR-REC-08 | TC-IT-REC-502 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-161 | FR-REC-07, FR-REC-08 | TC-IT-REC-503 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-162 | FR-REC-11 | TC-IT-REC-593 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-163 | FR-REC-11 | TC-IT-REC-655 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-164 | FR-REC-11 | TC-IT-REC-657 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-165 | FR-REC-12, FR-REC-13 | TC-IT-REC-751 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-166 | FR-REC-12, FR-REC-13 | TC-IT-REC-752 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-167 | FR-REC-12, FR-REC-13 | TC-IT-REC-753 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-168 | FR-REC-12, FR-REC-13 | TC-IT-REC-754 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-169 | FR-REC-12, FR-REC-13 | TC-IT-REC-755 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-170 | FR-REC-12, FR-REC-13 | TC-IT-REC-756 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-171 | FR-REC-12, FR-REC-13 | TC-IT-REC-757 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-172 | FR-REC-12, FR-REC-13 | TC-IT-REC-758 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-173 | FR-REC-12, FR-REC-13 | TC-IT-REC-759 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-174 | FR-REC-12, FR-REC-13 | TC-IT-REC-760 | Characterization | Không xác lập quy tắc mới; giữ kết quả lịch sử. |
| COND-REC-175 | FR-REC-03, BR-REC-14, BR-TXN-25 | TC-IT-REC-255 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-176 | FR-REC-03, BR-REC-04 | TC-IT-REC-188 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-177 | FR-REC-03, BR-REC-04 | TC-IT-REC-189 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-178 | FR-REC-03, BR-REC-04 | TC-IT-REC-190 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-179 | FR-REC-03, BR-REC-04 | TC-IT-REC-192 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-180 | FR-REC-04 | TC-IT-REC-274 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-181 | FR-REC-04, BR-REC-09 | TC-IT-REC-317 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-182 | FR-REC-04, BR-REC-09 | TC-IT-REC-318 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-REC-183 | FR-REC-06, BR-REC-11 | TC-IT-REC-332 | Đã ánh xạ thiết kế | Chưa xác minh assertion riêng; giữ kết quả lịch sử. |


### REC — Truy vết bổ sung theo rủi ro và characterization

Các liên kết dưới đây không làm tăng số điều kiện bao phủ. Characterization chưa có oracle đặc tả đầy đủ; không tự kết luận defect. Các ca SEC dùng chung ID REC, không nhân bản.

| Căn cứ | TC | Mục đích |
|---|---|---|
| BR-REC-01 / RecurrenceCalculator | TC-UT-REC-029, TC-UT-REC-030 | Characterization / kiểm tra điểm chưa rõ |
| BR-REC-02,13 / trạng thái hoàn tất | TC-IT-REC-146, TC-IT-REC-147, TC-IT-REC-148, TC-IT-REC-149, TC-IT-REC-150, TC-IT-REC-421, TC-IT-REC-422, TC-IT-REC-423, TC-IT-REC-500, TC-IT-REC-501, TC-IT-REC-502, TC-IT-REC-503 | Characterization / kiểm tra điểm chưa rõ |
| BR-REC-11 / PATCH không đổi | TC-IT-REC-424, TC-IT-REC-425, TC-IT-REC-426 | Characterization / kiểm tra điểm chưa rõ |
| BR-REC-07,11 / lịch paused | TC-IT-REC-494, TC-IT-REC-495 | Characterization / kiểm tra điểm chưa rõ |
| FR-REC-10 / lọc ngày và read-only | TC-IT-REC-593, TC-IT-REC-655, TC-IT-REC-657 | Characterization / kiểm tra điểm chưa rõ |
| BR-REC-15 / forecast | TC-IT-REC-751, TC-IT-REC-752, TC-IT-REC-753, TC-IT-REC-754, TC-IT-REC-755, TC-IT-REC-756, TC-IT-REC-757, TC-IT-REC-758, TC-IT-REC-759, TC-IT-REC-760 | Characterization / kiểm tra điểm chưa rõ |
| COND-SEC-021 | TC-IT-REC-133 | Risk-based security |
| COND-SEC-022 | TC-IT-REC-138, TC-IT-REC-139 | Risk-based security |


## ACC — Truy vết kết quả thực thi backend 23/12/2026

Giữ nguyên ánh xạ thiết kế và mức bao phủ yêu cầu hiện có. Run 51271139690, build df8318a; 169 TC triển khai, 168 không có failure theo thống kê sơ bộ, 1 FAIL. Chưa đối chiếu JUnit từng dòng; không chuyển toàn bộ trạng thái thiết kế thành PASS.

| Yêu cầu | Điều kiện | TC | Kết quả thực thi | Defect |
|---|---|---|---|---|
| FR-ACC-02, BR-ACC-04, DC-ACC-05 | COND-ACC-029 | TC-IT-ACC-030 | PASS theo log; HTTP [201,409] | — |
| BR-ACC-12 | — | TC-IT-ACC-155 | PASS characterization; available -300, shortfall 300 | — |
| BR-ACC-06 | — | TC-IT-ACC-157 | FAIL assertion; HTTP 500, SQLSTATE 22003 | DEF-ACC-001 Open |

Evidence: [log](https://github.com/mpiceus/finmate/actions/runs/51271139690/job/158375988384), [artifact](https://github.com/mpiceus/finmate/actions/runs/51271139690/artifacts/17637050492). Kết thúc đợt backend ACC; không khẳng định bao phủ System Test hoặc đóng defect.

## BUD — Truy vết thiết kế backend

| Condition | Yêu cầu | TC | Bao phủ thiết kế | Lý do |
|---|---|---|---|---|
| COND-BUD-001 | FR-BUD-01, DC-BUD-01 | TC-IT-BUD-003 | Đầy đủ (thiết kế) | — |
| COND-BUD-002 | FR-BUD-01, DC-BUD-01 | TC-IT-BUD-004 | Đầy đủ (thiết kế) | — |
| COND-BUD-003 | FR-BUD-01, DC-BUD-01 | TC-IT-BUD-006 | Đầy đủ (thiết kế) | — |
| COND-BUD-004 | FR-BUD-01, DC-BUD-01 | TC-IT-BUD-007 | Đầy đủ (thiết kế) | — |
| COND-BUD-005 | FR-BUD-01, DC-BUD-01 | TC-IT-BUD-005 | Đầy đủ (thiết kế) | — |
| COND-BUD-006 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | TC-IT-BUD-008 | Đầy đủ (thiết kế) | — |
| COND-BUD-007 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | TC-IT-BUD-009 | Đầy đủ (thiết kế) | — |
| COND-BUD-008 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | TC-IT-BUD-010 | Đầy đủ (thiết kế) | — |
| COND-BUD-009 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | TC-IT-BUD-011 | Đầy đủ (thiết kế) | — |
| COND-BUD-010 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | TC-IT-BUD-012 | Đầy đủ (thiết kế) | — |
| COND-BUD-011 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | TC-IT-BUD-013 | Đầy đủ (thiết kế) | — |
| COND-BUD-012 | FR-BUD-01, BR-BUD-01, DC-BUD-02 | TC-IT-BUD-014 | Đầy đủ (thiết kế) | — |
| COND-BUD-013 | FR-BUD-01, DC-BUD-03 | TC-IT-BUD-001 | Đầy đủ (thiết kế) | — |
| COND-BUD-014 | FR-BUD-01, DC-BUD-03 | TC-IT-BUD-015 | Đầy đủ (thiết kế) | — |
| COND-BUD-015 | FR-BUD-01, DC-BUD-03 | TC-IT-BUD-016 | Đầy đủ (thiết kế) | — |
| COND-BUD-016 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | TC-IT-BUD-002 | Đầy đủ (thiết kế) | — |
| COND-BUD-017 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | TC-IT-BUD-001 | Đầy đủ (thiết kế) | — |
| COND-BUD-018 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | TC-IT-BUD-017 | Đầy đủ (thiết kế) | — |
| COND-BUD-019 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | TC-IT-BUD-018 | Đầy đủ (thiết kế) | — |
| COND-BUD-020 | FR-BUD-01, BR-BUD-02, DC-BUD-04 | TC-IT-BUD-019 | Đầy đủ (thiết kế) | — |
| COND-BUD-021 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-027 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-022 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-028 | Đầy đủ (thiết kế) | — |
| COND-BUD-023 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-024 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-029 | Đầy đủ (thiết kế) | — |
| COND-BUD-025 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-026 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-030, TC-IT-BUD-043 | Đầy đủ (thiết kế) | — |
| COND-BUD-027 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-031 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-028 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-032 | Đầy đủ (thiết kế) | — |
| COND-BUD-029 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-033 | Đầy đủ (thiết kế) | — |
| COND-BUD-030 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-035 | Đầy đủ (thiết kế) | — |
| COND-BUD-031 | FR-BUD-01, FR-BUD-10, BR-BUD-03 | TC-IT-BUD-108, TC-IT-BUD-034 | Đầy đủ (thiết kế) | — |
| COND-BUD-032 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | TC-IT-BUD-020 | Đầy đủ (thiết kế) | — |
| COND-BUD-033 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | TC-IT-BUD-038 | Đầy đủ (thiết kế) | — |
| COND-BUD-034 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | TC-IT-BUD-021 | Đầy đủ (thiết kế) | — |
| COND-BUD-035 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | TC-IT-BUD-022 | Đầy đủ (thiết kế) | — |
| COND-BUD-036 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | TC-IT-BUD-023 | Đầy đủ (thiết kế) | — |
| COND-BUD-037 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | TC-IT-BUD-024 | Đầy đủ (thiết kế) | — |
| COND-BUD-038 | FR-BUD-01, FR-BUD-10, DC-BUD-05 | TC-IT-BUD-025 | Đầy đủ (thiết kế) | — |
| COND-BUD-039 | FR-BUD-01, FR-BUD-09, BR-BUD-15, DC-BUD-05 | TC-IT-BUD-001 | Đầy đủ (thiết kế) | — |
| COND-BUD-040 | FR-BUD-01, FR-BUD-09, BR-BUD-15, DC-BUD-05 | TC-IT-BUD-026 | Đầy đủ (thiết kế) | — |
| COND-BUD-041 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-069 | Đầy đủ (thiết kế) | — |
| COND-BUD-042 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-062 | Đầy đủ (thiết kế) | — |
| COND-BUD-043 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-063 | Đầy đủ (thiết kế) | — |
| COND-BUD-044 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-064 | Đầy đủ (thiết kế) | — |
| COND-BUD-045 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-063 | Đầy đủ (thiết kế) | — |
| COND-BUD-046 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-064 | Đầy đủ (thiết kế) | — |
| COND-BUD-047 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-062 | Đầy đủ (thiết kế) | — |
| COND-BUD-048 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-065 | Đầy đủ (thiết kế) | — |
| COND-BUD-049 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-066 | Đầy đủ (thiết kế) | — |
| COND-BUD-050 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-067 | Đầy đủ (thiết kế) | — |
| COND-BUD-051 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-062 | Đầy đủ (thiết kế) | — |
| COND-BUD-052 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-071 | Đầy đủ (thiết kế) | — |
| COND-BUD-053 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-071 | Đầy đủ (thiết kế) | — |
| COND-BUD-054 | FR-BUD-06, BR-BUD-04, BR-BUD-05 | TC-IT-BUD-068 | Đầy đủ (thiết kế) | — |
| COND-BUD-055 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06 | TC-UT-BUD-001 | Một phần | Chưa có I, S; không tính đủ mọi mức |
| COND-BUD-056 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06 | TC-UT-BUD-002 | Một phần | Chưa có I, S; không tính đủ mọi mức |
| COND-BUD-057 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06 | TC-UT-BUD-004 | Một phần | Chưa có I, S; không tính đủ mọi mức |
| COND-BUD-058 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06 | TC-UT-BUD-005, TC-IT-BUD-074 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-059 | FR-BUD-06, BR-BUD-06, BR-BUD-07, NFR-REL-06 | TC-UT-BUD-002, TC-IT-BUD-072 | Đầy đủ (thiết kế) | — |
| COND-BUD-060 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-069 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-061 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-069 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-062 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-069 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-063 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-069 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-064 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-069 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-065 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-069 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-066 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-070 | Đầy đủ (thiết kế) | — |
| COND-BUD-067 | FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-052, TC-IT-BUD-053, TC-IT-BUD-054 | Đầy đủ (thiết kế) | — |
| COND-BUD-068 | FR-BUD-09, BR-BUD-08 | TC-UT-BUD-002, TC-IT-BUD-072 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-069 | FR-BUD-09, BR-BUD-08 | TC-UT-BUD-003, TC-UT-BUD-006, TC-IT-BUD-073 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-070 | FR-BUD-09, BR-BUD-08 | TC-IT-BUD-069 | Một phần | Chưa có U, S; không tính đủ mọi mức |
| COND-BUD-071 | FR-BUD-09, BR-BUD-08 | TC-UT-BUD-004 | Một phần | Chưa có I, S; không tính đủ mọi mức |
| COND-BUD-072 | FR-BUD-09, BR-BUD-08 | TC-UT-BUD-005, TC-IT-BUD-074 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-073 | FR-BUD-09, BR-BUD-08 | TC-UT-BUD-002, TC-IT-BUD-072 | Đầy đủ (thiết kế) | — |
| COND-BUD-074 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-075 | Đầy đủ (thiết kế) | — |
| COND-BUD-075 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-076 | Đầy đủ (thiết kế) | — |
| COND-BUD-076 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-077 | Đầy đủ (thiết kế) | — |
| COND-BUD-077 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-078 | Đầy đủ (thiết kế) | — |
| COND-BUD-078 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-080 | Đầy đủ (thiết kế) | — |
| COND-BUD-079 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-081 | Đầy đủ (thiết kế) | — |
| COND-BUD-080 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-083, TC-IT-BUD-084 | Đầy đủ (thiết kế) | — |
| COND-BUD-081 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-086 | Đầy đủ (thiết kế) | — |
| COND-BUD-082 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-086 | Đầy đủ (thiết kế) | — |
| COND-BUD-083 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-067 | Đầy đủ (thiết kế) | — |
| COND-BUD-084 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-IT-BUD-071 | Đầy đủ (thiết kế) | — |
| COND-BUD-085 | FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | TC-UT-BUD-010, TC-IT-BUD-092 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-086 | FR-BUD-12, BR-BUD-10, BR-BUD-11 | TC-UT-BUD-007, TC-IT-BUD-091 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-087 | FR-BUD-12, BR-BUD-10, BR-BUD-11 | TC-UT-BUD-007, TC-IT-BUD-091 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-088 | FR-BUD-12, BR-BUD-10, BR-BUD-11 | TC-UT-BUD-008, TC-IT-BUD-091 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-089 | FR-BUD-12, BR-BUD-10, BR-BUD-11 | TC-UT-BUD-009, TC-IT-BUD-092 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-090 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-IT-BUD-093 | Một phần | Chưa có U; không tính đủ mọi mức |
| COND-BUD-091 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-IT-BUD-093 | Một phần | Chưa có U; không tính đủ mọi mức |
| COND-BUD-092 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-IT-BUD-091 | Một phần | Chưa có U; không tính đủ mọi mức |
| COND-BUD-093 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-IT-BUD-094 | Một phần | Chưa có U; không tính đủ mọi mức |
| COND-BUD-094 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-IT-BUD-095 | Một phần | Chưa có U; không tính đủ mọi mức |
| COND-BUD-095 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-UT-BUD-011 | Một phần | Chưa có I; không tính đủ mọi mức |
| COND-BUD-096 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-097 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-UT-BUD-012 | Một phần | Chưa có I; không tính đủ mọi mức |
| COND-BUD-098 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-UT-BUD-013 | Một phần | Chưa có I; không tính đủ mọi mức |
| COND-BUD-099 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-UT-BUD-014 | Một phần | Chưa có I; không tính đủ mọi mức |
| COND-BUD-100 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-IT-BUD-092 | Đầy đủ (thiết kế) | — |
| COND-BUD-101 | FR-BUD-13, BR-BUD-12, NFR-REL-06 | TC-IT-BUD-069 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-102 | FR-BUD-14, BR-BUD-13 | TC-IT-BUD-092 | Đầy đủ (thiết kế) | — |
| COND-BUD-103 | FR-BUD-14, BR-BUD-13 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-104 | FR-BUD-14, BR-BUD-13 | TC-UT-BUD-009, TC-IT-BUD-092 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-105 | FR-BUD-14, BR-BUD-13 | TC-UT-BUD-008, TC-IT-BUD-091 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-106 | FR-BUD-14, BR-BUD-13 | TC-IT-BUD-092 | Đầy đủ (thiết kế) | — |
| COND-BUD-107 | FR-BUD-14, BR-BUD-13 | TC-IT-BUD-091 | Đầy đủ (thiết kế) | — |
| COND-BUD-108 | FR-BUD-14, BR-BUD-13 | TC-IT-BUD-092 | Đầy đủ (thiết kế) | — |
| COND-BUD-109 | FR-BUD-07, FR-BUD-08, NFR-SEC-02 | TC-IT-BUD-100 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-110 | FR-BUD-07, FR-BUD-08, NFR-SEC-02 | TC-IT-BUD-001 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-111 | FR-BUD-07, FR-BUD-08, NFR-SEC-02 | TC-IT-BUD-058, TC-IT-BUD-059 | Đầy đủ (thiết kế) | — |
| COND-BUD-112 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | TC-IT-BUD-035 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-113 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | TC-IT-BUD-036, TC-IT-BUD-038 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-114 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | TC-IT-BUD-037 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-115 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | TC-IT-BUD-044, TC-IT-BUD-045 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-116 | FR-BUD-10, BR-BUD-01, BR-BUD-02, BR-BUD-03, DC-BUD-07 | TC-IT-BUD-047 | Đầy đủ (thiết kế) | — |
| COND-BUD-117 | FR-BUD-11, BR-BUD-14, NFR-REL-04 | TC-IT-BUD-048 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-118 | FR-BUD-11, BR-BUD-14, NFR-REL-04 | TC-IT-BUD-048 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-119 | FR-BUD-07, DC-COM-04 | TC-IT-BUD-096 | Đầy đủ (thiết kế) | — |
| COND-BUD-120 | FR-BUD-07, DC-COM-04 | TC-IT-BUD-100 | Đầy đủ (thiết kế) | — |
| COND-BUD-121 | FR-BUD-07, DC-COM-04 | TC-IT-BUD-097 | Đầy đủ (thiết kế) | — |
| COND-BUD-122 | FR-BUD-07, DC-COM-04 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-123 | FR-BUD-07, DC-COM-04 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-124 | FR-BUD-07, DC-COM-04 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-125 | FR-BUD-07, DC-COM-05 | TC-IT-BUD-096 | Đầy đủ (thiết kế) | — |
| COND-BUD-126 | FR-BUD-07, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-127 | FR-BUD-07, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-128 | FR-BUD-07, DC-COM-05 | TC-IT-BUD-098 | Đầy đủ (thiết kế) | — |
| COND-BUD-129 | FR-BUD-07, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-130 | FR-BUD-07, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-131 | FR-BUD-07, DC-COM-05 | TC-IT-BUD-099 | Đầy đủ (thiết kế) | — |
| COND-BUD-132 | FR-BUD-07, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-133 | FR-BUD-07, DC-COM-05 | — | Chưa bao phủ | NC-05: biến thể đại diện chưa kiểm tra trực tiếp |
| COND-BUD-134 | FR-BUD-07, DC-COM-04, DC-COM-05 | TC-IT-BUD-100 | Đầy đủ (thiết kế) | — |
| COND-BUD-135 | FR-BUD-07, DC-COM-04, DC-COM-05 | TC-IT-BUD-100 | Đầy đủ (thiết kế) | — |
| COND-BUD-136 | FR-BUD-01, DC-COM-02, NFR-SEC-06 | TC-IT-BUD-049 | Đầy đủ (thiết kế) | — |
| COND-BUD-137 | FR-BUD-01, DC-COM-06, NFR-SEC-06 | TC-IT-BUD-051 | Đầy đủ (thiết kế) | — |
| COND-BUD-138 | FR-BUD-01, DC-COM-03, NFR-SEC-06 | TC-IT-BUD-050 | Đầy đủ (thiết kế) | — |
| COND-BUD-139 | FR-BUD-01, DC-COM-07, NFR-SEC-06 | TC-IT-BUD-052 | Đầy đủ (thiết kế) | — |
| COND-BUD-140 | FR-BUD-07, NFR-SEC-01, NFR-SEC-05 | TC-IT-BUD-055 | Đầy đủ (thiết kế) | — |
| COND-BUD-141 | FR-BUD-07, NFR-SEC-01, NFR-SEC-05 | TC-IT-BUD-056 | Đầy đủ (thiết kế) | — |
| COND-BUD-142 | FR-BUD-07, NFR-SEC-01, NFR-SEC-05 | TC-IT-BUD-057 | Đầy đủ (thiết kế) | — |
| COND-BUD-143 | FR-BUD-10, BR-BUD-03, DC-BUD-07 | TC-IT-BUD-046, TC-IT-BUD-107 | Đầy đủ (thiết kế) | — |
| COND-BUD-144 | FR-BUD-12, BR-BUD-16 | TC-IT-BUD-085 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-145 | FR-BUD-12, BR-BUD-16 | TC-IT-BUD-085 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-146 | FR-BUD-12, BR-BUD-16 | TC-IT-BUD-085 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-147 | FR-BUD-12, BR-BUD-18 | TC-IT-BUD-087 | Đầy đủ (thiết kế) | — |
| COND-BUD-148 | FR-BUD-10, NFR-SEC-02 | TC-IT-BUD-060 | Đầy đủ (thiết kế) | — |
| COND-BUD-149 | FR-BUD-11, NFR-SEC-02 | TC-IT-BUD-061 | Đầy đủ (thiết kế) | — |
| COND-BUD-150 | FR-BUD-08, FR-BUD-11, BR-BUD-14 | TC-IT-BUD-048 | Một phần | Chưa có S; không tính đủ mọi mức |
| COND-BUD-151 | FR-BUD-10, BR-BUD-19 | TC-IT-BUD-110, TC-IT-BUD-111 | Một phần | Kỳ hợp lệ; kiểm tra từ chối chồng kỳ dùng ca hiện có nhưng chưa riêng kỳ đã hết |
| COND-BUD-152 | FR-BUD-10, FR-BUD-12, BR-BUD-20 | TC-IT-BUD-110 | Một phần | Chưa có oracle số tiền cho kỳ quá khứ |
| COND-BUD-153 | FR-BUD-12, BR-BUD-20 | TC-IT-BUD-111 | Đầy đủ (thiết kế) | PASS theo log tổng hợp run 51510772373 |
| COND-BUD-154 | FR-BUD-10, BR-BUD-21, NFR-REL-02 | TC-IT-BUD-112 | Đầy đủ (thiết kế) | PASS theo log tổng hợp run 51510772373 |
| COND-BUD-155 | FR-BUD-13, BR-BUD-12 | TC-UT-BUD-015 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-156 | FR-BUD-10, BR-BUD-01, DC-BUD-01 | TC-IT-BUD-039 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-157 | FR-BUD-10, BR-BUD-01, DC-BUD-02 | TC-IT-BUD-040 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-158 | FR-BUD-10, BR-BUD-02, DC-BUD-04 | TC-IT-BUD-041 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-159 | FR-BUD-10, BR-BUD-02, DC-BUD-04 | TC-IT-BUD-042 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-160 | FR-BUD-12 | TC-IT-BUD-079 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-161 | FR-BUD-12, BR-BUD-10 | TC-IT-BUD-082 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-162 | FR-BUD-12, BR-BUD-18 | TC-IT-BUD-088 | Characterization | Characterization; giữ trạng thái nghi vấn và kết quả OBSERVED; không xác lập oracle mới. |
| COND-BUD-163 | FR-BUD-10, FR-BUD-12 | TC-IT-BUD-089 | Characterization | Characterization; giữ trạng thái nghi vấn và kết quả OBSERVED; không xác lập oracle mới. |
| COND-BUD-164 | FR-BUD-10, FR-BUD-12, BR-BUD-20 | TC-IT-BUD-090 | Characterization | Characterization; giữ trạng thái nghi vấn và kết quả OBSERVED; không xác lập oracle mới. |
| COND-BUD-165 | FR-BUD-07 | TC-IT-BUD-101 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-166 | FR-BUD-07 | TC-IT-BUD-102 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-167 | FR-BUD-07 | TC-IT-BUD-103 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-168 | FR-BUD-01 | TC-IT-BUD-104 | Characterization | Characterization; giữ trạng thái nghi vấn và kết quả OBSERVED; không xác lập oracle mới. |
| COND-BUD-169 | FR-BUD-10 | TC-IT-BUD-105 | Characterization | Characterization; giữ trạng thái nghi vấn và kết quả OBSERVED; không xác lập oracle mới. |
| COND-BUD-170 | FR-BUD-06, FR-BUD-13, BR-BUD-12 | TC-IT-BUD-106 | Đã ánh xạ thiết kế | Liên kết thiết kế; chưa xác minh assertion riêng; giữ kết quả lịch sử. |
| COND-BUD-171 | FR-BUD-12, BR-BUD-18 | TC-IT-BUD-109 | Một phần | PASS assertion ổn định sau phục hồi; Q-BUD-01 OPEN, không chứng minh khôi phục đúng giá trị gốc. |

123 TC (15 UT, 108 IT), 150 điều kiện: 91 đầy đủ, 46 một phần, 13 chưa bao phủ; 5 characterization ngoài coverage. NOT RUN toàn bộ.


## REC — Truy vết thực thi

Xem bảng từng mã TC tại [kết quả REC](11-test-cases.md#rec--kết-quả-thực-thi-backend-23122026). 230/242 mã có script, 12 NOT RUN (NC-05); 189 PASS theo JUnit, 37 OBSERVED, 4 FAIL (TC-IT-REC-761–764 → [DEF-REC-001](13-defect-report.md)). Đã đối chiếu từng dòng JUnit: 230 ID duy nhất, không trùng; 19 legacy PASS. Không thay đổi coverage thiết kế. [Run cuối](https://github.com/mpiceus/finmate/actions/runs/51318943799).


REC — xác nhận cuối: [artifact JUnit/HTML/PNG](https://github.com/mpiceus/finmate/actions/runs/51318943799/artifacts/17655762908), hết hạn 22/01/2027. Đóng đợt thực thi backend, DEF-REC-001 vẫn Open; 12 NC-05 NOT RUN, 37 OBSERVED không tính PASS. Không merge sản phẩm.


## REC — Quyết định phạm vi retest ưu tiên

Đợt trước đã chạy đủ 242/242 TC tại [run 51320313517](https://github.com/mpiceus/finmate/actions/runs/51320313517): 201 PASS, 4 FAIL, 37 OBSERVED theo log/script; 12 ca phân trang trước đây NOT RUN đều PASS. Không còn NOT RUN lần đầu. Retest ưu tiên theo quyết định người dùng: 11 ca 147,148,500–503,751,752,758–760 đã bổ sung assertion; 7 ca 264,265,753–757 bổ sung kiểm tra bất biến tài chính. Build 373cccf; chờ CI xác nhận. BR-REC-08 không xác định mốc so sánh retry sau sửa; kiểm tra không tạo trùng, không đổi số tiền/ID, số dư đúng. BR-REC-15/BR-ACC-10 chưa quy định inclusion forecast quá hạn/INACTIVE; 5 ca vẫn OBSERVED về chính sách inclusion, không tự đặt oracle.

| TC-REC | Trạng thái retest sâu | Lý do không chọn |
|---|---|---|
| UT-029,030 | NOT SELECTED (đã chạy khảo sát) | Hàm nội bộ; API đã kiểm tra enum. |
| IT-146,149,150 | NOT SELECTED (đã chạy khảo sát) | Chưa rõ quy tắc sinh kỳ khi tạo lịch quá khứ/hoàn tất. |
| IT-260–263 | NOT SELECTED (đã chạy khảo sát) | Null/rỗng không đổi snapshot; ưu tiên thấp. |
| IT-421–426 | NOT SELECTED (đã chạy khảo sát) | Chưa rõ contract sửa lịch hoàn tất/no-op; ưu tiên thấp. |
| IT-494,495 | NOT SELECTED (đã chạy khảo sát) | Đã khảo sát mở lại kỳ; không mở rộng kiểm tra. |
| IT-593,655 | NOT SELECTED (đã chạy khảo sát) | Đã khảo sát truy vấn; ưu tiên thấp. |

19 ca trên giữ OBSERVED ở lượt thực thi trước; chưa thực hiện retest sâu, không tính PASS/FAIL. Không thay đổi thiết kế hoặc logic sản phẩm.


### REC — Kết quả cuối phạm vi retest

Run [51322081207](https://github.com/mpiceus/finmate/actions/runs/51322081207), commit `373cccf9f998a356beb9b5bcbd4e2c7502f9b02c`: PHPUnit 261 lượt (19 legacy), 2212 assertions, 4 failures (761–764), 24 incomplete, không có error. Theo ánh xạ script/log tổng hợp: 242 TC chính thức, 214 PASS, 4 FAIL, 24 OBSERVED, 0 NOT RUN. 13/37 ca khảo sát đã chuyển PASS (147,148,264,265,500–503,751,752,758–760); 753–757 vượt qua assertion bất biến nhưng thiếu oracle inclusion; 19 ca không chọn retest sâu như bảng trên. DEF-REC-001 vẫn Open. CI tạo report, screenshot và upload evidence thành công. Số liệu này thay thế các tổng hợp REC trước; chưa kiểm tra độc lập từng dòng JUnit hoặc ảnh, không coi các tuyên bố kiểm tra JUnit trước đó là đã xác minh. Kết thúc phạm vi thực thi ưu tiên, không sửa sản phẩm.


### REC — Truy vết điểm nghi vấn yêu cầu

| Mã nghi vấn | Yêu cầu | TC | Trạng thái |
|---|---|---|---|
| Q-REC-FORECAST-01 | BR-REC-15; FR-REC-12 | TC-IT-REC-753, TC-IT-REC-754 | OBSERVED; OPEN |
| Q-REC-FORECAST-02 | BR-REC-15; BR-ACC-10; FR-REC-12 | TC-IT-REC-755, TC-IT-REC-756, TC-IT-REC-757 | OBSERVED; OPEN |

Xem câu hỏi tại [Test Cases](11-test-cases.md#rec--điểm-nghi-vấn-nghiệp-vụ-cần-hỏi-lại). Không tính defect hoặc coverage đầy đủ từ characterization. 242 mã TC duy nhất khớp Test Cases; kết quả hiện hành 214 PASS, 4 FAIL, 24 OBSERVED, 0 NOT RUN theo log tổng hợp. Không thay đổi ánh xạ thiết kế.


### BUD — Ánh xạ nghi vấn đang mở

| Mã nghi vấn | Căn cứ | TC liên quan | Trạng thái |
|---|---|---|---|
| Q-BUD-01 | BR-BUD-18 | TC-IT-BUD-088, TC-IT-BUD-109 | OPEN; OBSERVED / PASS assertion |
| Q-BUD-02 | BR-BUD-19, BR-BUD-20; COND-BUD-152 | TC-IT-BUD-089, TC-IT-BUD-110 | OPEN; OBSERVED |
| Q-BUD-03 | BR-BUD-20; COND-BUD-153 | TC-IT-BUD-090, TC-IT-BUD-111 | CLOSED; OBSERVED / PASS (run 51510772373) |

Chi tiết tại [Test Cases](11-test-cases.md#bud--điểm-nghi-vấn-nghiệp-vụ-cần-xác-minh). Không tính OPEN là FAIL hoặc coverage đầy đủ.


### BUD — Đối soát mã và kết quả

127 mã TC duy nhất (15 UT, 112 IT); mọi ánh xạ TC → COND-BUD trong Test Cases có ánh xạ ngược trong RTM. 154 điều kiện: 93 đầy đủ thiết kế, 48 một phần, 13 chưa bao phủ; 141/154 = 91.56% có ánh xạ. Không đồng nhất coverage thiết kế với coverage thực thi.

| TC | Kết quả | Liên kết |
|---|---|---|
| TC-IT-BUD-053, TC-IT-BUD-054 | FAIL | DEF-BUD-001 |
| TC-IT-BUD-088, TC-IT-BUD-109 | OBSERVED / PASS assertion | Q-BUD-01 OPEN |
| TC-IT-BUD-089, TC-IT-BUD-110 | OBSERVED | Q-BUD-02 OPEN |
| TC-IT-BUD-090, TC-IT-BUD-111 | OBSERVED / PASS | Q-BUD-03 CLOSED |
| TC-IT-BUD-112 | PASS | COND-BUD-154; BR-BUD-21 |

Run [51510772373](https://github.com/mpiceus/finmate/actions/runs/51510772373): 119 PASS, 2 FAIL, 6 OBSERVED, 0 NOT RUN theo log tổng hợp; chưa audit JUnit/assertion từng ca.


## RPT — Báo cáo

[RTM chi tiết 114 điều kiện RPT](11-rpt-test-cases.md#rtm-rpt-thiết-kế-không-phải-thực-thi). 96 điều kiện có IT liên quan (13 đầy đủ ở mức thiết kế, 83 một phần); 18 chưa bao phủ IT backend. Không suy diễn tỷ lệ thực thi.


Nguồn quản lý tập trung nghi vấn: [Q&A Log](14-qa-log.md). Giữ mã và ánh xạ tại tài liệu này; đồng bộ trạng thái khi có quyết định mới.


### Điểm tích hợp (IP)

Xem [11a-integration-points.md](11a-integration-points.md) để truy vết TC-IT ↔ IP, thành phần phối hợp, dữ liệu gửi/nhận và nội dung kiểm tra giao tiếp, nhất quán, xử lý lỗi. Mã TC mới phải có ánh xạ IP; không thay đổi expected hay kết quả chỉ vì bổ sung IP. Ánh xạ hồi cứu AUT/ACC/CAT/TXN/REC/BUD là mức thiết kế, chưa audit từng assertion.


## SAV — Mục tiêu tiết kiệm

[Thiết kế và RTM SAV](11-sav-test-cases.md): 132 IT, 0 UT mới, 194 điều kiện (168 đầy đủ thiết kế, 13 một phần, 13 chưa bao phủ theo phân loại ban đầu; cần audit oracle/fixture trước thực thi). NOT RUN. Không phải coverage thực thi.


### RPT — Tổng kết thực thi ưu tiên 24/12/2026

Run [#11](https://github.com/mpiceus/finmate/actions/runs/51519212615), build 022882b9da428755dc579b27bae30f2afa0d1f5a: 38 lượt PHPUnit, 33 pass, 5 fail, 185 assertions. 40 TC chọn, 27 không chọn; không đồng nhất lượt PHPUnit với TC. Kết quả PASS dưới đây là assertion đã chạy, không khẳng định bao phủ toàn bộ expected/điều kiện; chưa audit JUnit từng dòng. Bốn ca có thiếu assertion/khác fixture đã biết giữ NOT RUN cho toàn bộ thiết kế, dù assertion đại diện PASS. 4 defect Open, không sửa sản phẩm.

| TC | Defect |
|---|---|
| TC-IT-RPT-001, TC-IT-RPT-002 | DEF-RPT-001 |
| TC-IT-RPT-003 | DEF-RPT-002 |
| TC-IT-RPT-004 | DEF-RPT-003 |
| TC-IT-RPT-005 | DEF-RPT-004 |

Trạng thái chi tiết: [11-rpt-test-cases.md](11-rpt-test-cases.md#lựa-chọn-thực-thi-utit-core--risk-based--extended). Giữ nguyên coverage thiết kế 13 đầy đủ, 83 một phần, 18 chưa bao phủ; chưa tính coverage thực thi.


### RPT — Audit mã hai chiều hoàn tất

114 điều kiện nguồn và 114 dòng RTM, 67 TC duy nhất; 107 cặp TC–COND hai chiều, thiếu 0, thừa 0 sau bổ sung 8 ánh xạ UT. Kết quả TC: 31 PASS theo assertion, 5 FAIL, 31 NOT RUN (27 không chọn, 4 chưa đủ expected). Xem commit [1544eeb](https://github.com/mpiceus/finmate/commit/1544eeb8a4e3246ff8e3f90ea3f03f47bae9cb44). Không nâng coverage thiết kế hoặc tuyên bố audit JUnit toàn bộ.

## ACC — Truy vết frontend bổ sung
Nguồn [TC và kết quả](11c-frontend-acc-risk-cases.md), [CI #7](https://github.com/mpiceus/finmate/actions/runs/51589574058). Mọi mapping là phần frontend, không thay thế backend. Dấu — ở condition nghĩa là chưa có condition riêng phù hợp; truy vết trực tiếp yêu cầu, không gán mã sai. Các condition liên quan không đồng nghĩa đã kiểm tra toàn bộ expected backend.
| TC | Yêu cầu | Condition | Bao phủ | Kết quả | Defect/QA |
|---|---|---|---|---|---|
| TC-UT-ACC-013 | FR-ACC-03 | COND-ACC-078/079 (liên quan) | Một phần (FE) | FAIL | DEF-ACC-002 |
| TC-UT-ACC-014 | FR-ACC-05 | — | Một phần (FE) | FAIL | DEF-ACC-002 |
| TC-UT-ACC-015 | FR-ACC-06 | — | Một phần (FE) | PASS | — |
| TC-UT-ACC-016 | DC-ACC-04/07 | COND-ACC-037/080–083 (liên quan) | Một phần (FE) | PASS | — |
| TC-UT-ACC-017 | FR-ACC-03 | COND-ACC-078 (liên quan) | Một phần (FE) | PASS | — |
| TC-IT-ACC-158 | FR-ACC-02; DC-ACC-06 | — | Một phần (FE) | FAIL | DEF-ACC-003 |
| TC-IT-ACC-159 | DC-ACC-01 | COND-ACC-007 | Một phần (FE) | PASS | — |
| TC-IT-ACC-160 | DC-ACC-03 | COND-ACC-018 | Một phần (FE) | PASS | — |
| TC-IT-ACC-161 | DC-ACC-04 | COND-ACC-023 | Một phần (FE) | PASS | — |
| TC-IT-ACC-162 | DC-ACC-06 | COND-ACC-030 | Một phần (FE) | PASS | — |
| TC-IT-ACC-163 | DC-ACC-06 | COND-ACC-031 | Một phần (FE) | PASS | — |
| TC-IT-ACC-164 | DC-ACC-06 | COND-ACC-032 | Một phần (FE) | PASS | — |
| TC-IT-ACC-165 | DC-ACC-06 | COND-ACC-033 | Một phần (FE) | PASS | — |
| TC-IT-ACC-166 | DC-ACC-06 | COND-ACC-034 | Một phần (FE) | PASS | — |
| TC-IT-ACC-167 | DC-ACC-06 | COND-ACC-035 | Một phần (FE) | PASS | — |
| TC-IT-ACC-168 | DC-ACC-06 | COND-ACC-036 | Một phần (FE) | PASS | — |
| TC-IT-ACC-169 | FR-ACC-02 | COND-ACC-029 (liên quan) | Một phần (FE) | PASS | — |
| TC-IT-ACC-170 | DC-ACC-01 | COND-ACC-008 | Một phần (FE) | PASS | — |
| TC-IT-ACC-171 | DC-ACC-03 | COND-ACC-019 | Một phần (FE) | PASS | — |
| TC-IT-ACC-172 | DC-ACC-04 | COND-ACC-024 | Một phần (FE) | PASS | — |
| TC-IT-ACC-173 | FR-ACC-03; DC-COM-04 | COND-ACC-078 (liên quan) | Một phần (FE) | PASS | — |
| TC-IT-ACC-174 | FR-ACC-03 | COND-ACC-064 | Một phần (FE) | PASS | — |
| TC-IT-ACC-175 | FR-ACC-03; DC-COM-05 | COND-ACC-072 | Một phần (FE) | PASS | — |
| TC-IT-ACC-176 | FR-ACC-05; BR-ACC-06 | COND-ACC-046 | Một phần (FE) | PASS | — |
| TC-IT-ACC-177 | FR-ACC-04 | — | Một phần (FE) | PASS | — |
| TC-IT-ACC-178 | FR-ACC-02 | COND-ACC-010 | Một phần (FE) | PASS | — |
| TC-IT-ACC-179 | FR-ACC-06 | COND-ACC-049 | Một phần (FE) | PASS | — |
| TC-IT-ACC-180 | FR-ACC-08 | COND-ACC-058 | Một phần (FE) | PASS | — |
| TC-IT-ACC-181 | FR-ACC-07 | COND-ACC-053 (liên quan) | Một phần (FE) | PASS | — |
| TC-IT-ACC-182 | FR-ACC-07 | — | Một phần (FE) | PASS | — |
| TC-IT-ACC-183 | FR-ACC-07 | COND-ACC-053 | Một phần (FE) | PASS | — |
| TC-IT-ACC-184 | FR-ACC-08 | COND-ACC-058 | Một phần (FE) | PASS | — |
| TC-IT-ACC-185 | BR-ACC-09 | COND-ACC-054 | Một phần (FE) | PASS | — |
| TC-IT-ACC-186 | FR-ACC-07 | — | Một phần (FE) | FAIL | Q-ACC-FE-01 |
| TC-IT-ACC-187 | FR-ACC-07 | — | Một phần (FE) | PASS | — |
| TC-IT-ACC-188 | FR-ACC-03 | — | Một phần (FE) | PASS | — |
| TC-IT-ACC-189 | FR-ACC-03 | — | Một phần (FE) | PASS | — |
| TC-IT-ACC-190 | FR-ACC-03 | — | Một phần (FE) | PASS | — |
| TC-IT-ACC-191 | FR-ACC-03 | COND-ACC-078/079 (liên quan) | Một phần (FE) | PASS | — |
| TC-IT-ACC-192 | FR-ACC-03; BR-ACC-10/11 | COND-ACC-072 | Một phần (FE) | PASS | — |

### Baseline tái sử dụng và giới hạn
26 test runner PASS trong accounts_test.dart; chưa cấp mã TC riêng, không cộng vào 40 TC chính thức. Nhóm contract: FR-ACC-02/03/04/05/06, DC-ACC-02/07/08; controller: FR-ACC-03/05/07, BR-ACC-09; responsive/list/detail: FR-ACC-03/04; form: FR-ACC-02/06, DC-ACC-02/08. Mapping nhóm, chưa xác nhận từng assertion theo condition.
Không lặp kiểm tra kiểu JSON sai, auth, uniqueness DB, tính toán số dư và persistence ở FE (phân bổ backend); FR-ACC-09/10 NC-03 chưa triển khai; picker thực TXN/REC/SAV và số dư khả dụng chuyển ST/kiểm thử module liên quan, chưa xác nhận; NV4/10/11 chưa chốt oracle. Không tính các mục này PASS. Không công bố tỷ lệ bao phủ yêu cầu toàn module từ tỷ lệ PASS runner.


## AUT — Truy vết frontend

Xem [RTM frontend và ánh xạ từng TC](11b-frontend-test-cases.md#rtm-frontend). 48 TC thiết kế; 48 TC: 36 PASS đầy đủ, 7 PASS phần UT/IT (expected UI/ST còn mở), 3 FAIL, 1 OBSERVED, 1 NOT RUN. 47 TC thực thi/ánh xạ baseline. Runner 49 PASS, 3 FAIL trên 52 lượt. [CI #17](https://github.com/mpiceus/finmate/actions/runs/51701482979); build 5ad054d68866ccfb72bb2cb27faaf58eb16f9208. Giữ nguyên thống kê backend.

Ánh xạ kết quả từng TC AUT frontend (bao phủ hệ thống một phần do HTTP Stub):

| TC | Yêu cầu | Condition | Kết quả | Defect/QA hoặc giới hạn |
|---|---|---|---|---|
| TC-UT-AUT-013 | FR-AUT-05, DC-AUT-04 | COND-AUT-031 | PASS | — |
| TC-UT-AUT-014 | FR-AUT-01, DC-AUT-01/04 | COND-AUT-001, COND-AUT-004 | PASS | — |
| TC-UT-AUT-015 | FR-AUT-05 | — | PASS | — |
| TC-UT-AUT-016 | FR-AUT-05, BR-AUT-02 | — | FAIL | DEF-AUT-006 |
| TC-UT-AUT-017 | NFR-SEC-11 | — | PASS | — |
| TC-UT-AUT-018 | NFR-SEC-01/11 | — | PASS | — |
| TC-UT-AUT-019 | NFR-SEC-11 | — | PASS | — |
| TC-UT-AUT-020 | NFR-SEC-11 | — | OBSERVED | Q-AUT-FE-03; RAM/storage vẫn có token |
| TC-UT-AUT-021 | NFR-USA-02 | COND-AUT-002 | PASS | — |
| TC-UT-AUT-022 | FR-AUT-05 | — | PASS | — |
| TC-UT-AUT-023 | FR-AUT-01, DC-AUT-01 | COND-AUT-009 | PASS | — |
| TC-UT-AUT-024 | FR-AUT-01, DC-AUT-02 | COND-AUT-015 | PASS | — |
| TC-UT-AUT-025 | DC-AUT-05 | COND-AUT-020 | PASS | — |
| TC-UT-AUT-026 | DC-AUT-05 | COND-AUT-017 | PASS | — |
| TC-UT-AUT-027 | DC-AUT-06 | COND-AUT-023 | PASS | — |
| TC-UT-AUT-028 | FR-AUT-05 | — | PASS | — |
| TC-UT-AUT-029 | DC-AUT-07 | COND-AUT-034 | PASS | — |
| TC-UT-AUT-030 | FR-AUT-05 | — | PASS | — |
| TC-UT-AUT-031 | FR-AUT-09, DC-AUT-01 | COND-AUT-037 | PASS | — |
| TC-UT-AUT-032 | DC-AUT-10 | COND-AUT-038 | PASS | — |
| TC-UT-AUT-033 | DC-AUT-08 | COND-AUT-042 | PASS | — |
| TC-UT-AUT-034 | DC-AUT-09 | COND-AUT-046 | PASS | — |
| TC-UT-AUT-035 | DC-AUT-06 | — | PASS | — |
| TC-UT-AUT-036 | FR-AUT-10 | — | PASS | — |
| TC-UT-AUT-037 | FR-AUT-10 | COND-AUT-036 | PASS | — |
| TC-IT-AUT-084 | FR-AUT-01 | COND-AUT-001 | PASS (phần UT/IT) | Payload đầy đủ PASS; route Home chuyển ST |
| TC-IT-AUT-085 | FR-AUT-01, BR-AUT-01 | COND-AUT-002 | PASS | — |
| TC-IT-AUT-086 | FR-AUT-05 | COND-AUT-031 | PASS (phần UT/IT) | Session PASS; route Home chuyển ST |
| TC-IT-AUT-087 | BR-AUT-02 | COND-AUT-032 | PASS | — |
| TC-IT-AUT-088 | NFR-SEC-10 | — | PASS | — |
| TC-IT-AUT-089 | FR-AUT-05 | — | PASS | — |
| TC-IT-AUT-090 | NFR-SEC-11 | — | PASS | — |
| TC-IT-AUT-091 | NFR-SEC-01 | — | PASS | — |
| TC-IT-AUT-092 | NFR-SEC-01 | — | PASS | — |
| TC-IT-AUT-093 | NFR-SEC-05/11 | COND-AUT-052 | PASS (phần UT/IT) | Clear RAM/storage PASS; redirect chuyển ST |
| TC-IT-AUT-094 | FR-AUT-11, NFR-SEC-02/11 | COND-AUT-051, COND-AUT-053 | PASS (phần UT/IT) | Profile B và bearer B PASS; các màn hình khác chuyển ST |
| TC-IT-AUT-095 | NFR-SEC-02/11 | — | FAIL | DEF-AUT-007 |
| TC-IT-AUT-096 | NFR-SEC-02/11 | — | FAIL | DEF-AUT-008 |
| TC-IT-AUT-097 | FR-AUT-02/06 | COND-AUT-025, COND-AUT-026 | NOT RUN | NC-03; Q-AUT-FE-01 |
| TC-IT-AUT-098 | FR-AUT-09/10 | COND-AUT-037, COND-AUT-038 | PASS (phần UT/IT) | Tên/email và 2 GET PASS; UI chuyển ST |
| TC-IT-AUT-099 | FR-AUT-09, NFR-USA-02 | — | PASS | — |
| TC-IT-AUT-100 | FR-AUT-12, NFR-SEC-12 | COND-AUT-041, COND-AUT-045, COND-AUT-049 | PASS (phần UT/IT) | Payload/token PASS; flag APK và thông báo UI chuyển ST; Q-AUT-FE-02 |
| TC-IT-AUT-101 | BR-AUT-05 | COND-AUT-043 | PASS (phần UT/IT) | Controller fieldErrors PASS; hiển thị UI chuyển ST |
| TC-IT-AUT-102 | FR-AUT-10 | COND-AUT-036 | PASS | — |
| TC-IT-AUT-103 | FR-AUT-10 | — | PASS | — |
| TC-IT-AUT-104 | FR-AUT-09, DC-AUT-01/10 | COND-AUT-037, COND-AUT-038 | PASS | — |
| TC-IT-AUT-105 | FR-AUT-12 | COND-AUT-041, COND-AUT-045 | PASS | Equality toàn payload đúng fixture PASS |
| TC-IT-AUT-106 | NFR-SEC-11 | — | PASS | — |


## TXN — Frontend UT/IT (design)

Nguồn: 11f-frontend-txn-risk-cases.md. 35 TC mới, 6 UT/29 IT, NOT RUN. Điều kiện chỉ partial FE hoặc liên quan; không tính full coverage, không thay thế BE/ST. Baseline transactions_test.dart tái sử dụng theo nhóm, chưa chạy. AI FR06–09 bàn giao AI; FR16 BE/ST; FR18–20 NC-03. Các biến thể FE dư thừa NC-05.

| TC | FR/BR/NFR | Điều kiện liên quan | IP-FE-TXN | Coverage | Result |
|---|---|---|---|---|---|
| TC-UT-TXN-001 | FR-TXN-10 | COND-TXN-068 | — | Partial FE | PASS |
| TC-UT-TXN-002 | FR-TXN-05, FR-TXN-10 | COND-TXN-060 | — | Partial FE | FAIL |
| TC-UT-TXN-003 | FR-TXN-05, FR-TXN-10 | COND-TXN-064 | — | Partial FE | FAIL |
| TC-UT-TXN-004 | FR-TXN-10 | — | — | Partial FE | PASS |
| TC-UT-TXN-005 | NFR-REL-08 | — | — | Partial FE | FAIL |
| TC-UT-TXN-006 | FR-TXN-11 | — | — | Partial FE | PASS |
| TC-IT-TXN-249 | FR-TXN-01 | COND-TXN-001 | 01 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-250 | FR-TXN-02 | COND-TXN-003 | 01 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-251 | FR-TXN-03 | COND-TXN-005, COND-TXN-044 | 01 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-252 | FR-TXN-02 | COND-TXN-007 | 01 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-253 | FR-TXN-02 | COND-TXN-011 | 01 | Partial FE | PASS |
| TC-IT-TXN-254 | FR-TXN-02 | COND-TXN-013 | 01 | Partial FE | PASS |
| TC-IT-TXN-255 | FR-TXN-02 | COND-TXN-014 | 01,02 | Partial FE | PASS |
| TC-IT-TXN-256 | FR-TXN-02 | COND-TXN-017 | 01,03 | Partial FE | PASS |
| TC-IT-TXN-257 | FR-TXN-02 | COND-TXN-030 | 01,04 | Partial FE | PASS |
| TC-IT-TXN-258 | FR-TXN-03 | COND-TXN-038 | 01,03 | Partial FE | PASS |
| TC-IT-TXN-259 | FR-TXN-01, FR-TXN-02 | COND-TXN-035 | 01,04 | Partial FE | PASS |
| TC-IT-TXN-260 | FR-TXN-03 | COND-TXN-043 | 03 | Partial FE | PASS |
| TC-IT-TXN-261 | FR-TXN-02 | COND-TXN-023 | 03 | Partial FE | PASS |
| TC-IT-TXN-262 | FR-TXN-10 | COND-TXN-068 | 01,02 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-263 | NFR-REL-08 | — | 01 | Partial FE | FAIL |
| TC-IT-TXN-264 | NFR-REL-05, NFR-REL-10 | — | 01,02 | Partial FE | PASS |
| TC-IT-TXN-265 | FR-TXN-17 | COND-TXN-077 | 06 | Partial FE | PASS |
| TC-IT-TXN-266 | FR-TXN-17 | COND-TXN-077 | 06 | Partial FE | PASS |
| TC-IT-TXN-267 | FR-TXN-17 | COND-TXN-077 | 06,02 | Partial FE | PASS |
| TC-IT-TXN-268 | FR-TXN-10 | COND-TXN-075 | 06,02 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-269 | FR-TXN-12, FR-TXN-15 | COND-TXN-056, COND-TXN-084 | 06 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-270 | BR-ACC-12, BR-SAV-33 | — | 08 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-271 | FR-TXN-04, FR-TXN-10, NFR-REL-02 | COND-TXN-070 | 07 | Partial FE | FAIL |
| TC-IT-TXN-272 | FR-TXN-04, FR-TXN-17, NFR-REL-02 | COND-TXN-077 | 07 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-273 | FR-TXN-17, BR-REC-14 | COND-TXN-082 | 07 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-274 | FR-TXN-13, FR-TXN-14 | COND-TXN-098, COND-TXN-101, COND-TXN-104 | 02,05 | Partial FE | PASS |
| TC-IT-TXN-275 | FR-TXN-13 | COND-TXN-099 | 05 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-276 | FR-TXN-17 | COND-TXN-081 | 06,02 | Partial FE | PASS (partial FE) |
| TC-IT-TXN-277 | FR-TXN-02 | COND-TXN-010 | 01 | Partial FE | PASS |

### Chốt phạm vi AUT frontend — CI #17

[CI #17](https://github.com/mpiceus/finmate/actions/runs/51701482979). 084/086/093: ST điều hướng sau đăng ký/login/401; 094: ST đổi tài khoản và kiểm tra các màn hình; 098: ST hiển thị hồ sơ sau lưu; 100/101: ST đổi mật khẩu, thông báo thành công/lỗi và cấu hình APK. Đây là các mục bàn giao ST theo TC nguồn, chưa cấp mã ST mới hoặc tuyên bố đã chạy ST. 105 PASS đầy đủ. Không thay đổi expected gốc; 7 ca chỉ PASS phần UT/IT. 097 NOT RUN NC-03; 020 OBSERVED. Không bổ sung script ngoài phạm vi đã chọn.


## CAT — Frontend UT/IT kết quả

[CI #8](https://github.com/mpiceus/finmate/actions/runs/51701255390), 29 TC bổ sung; 25 PASS, 4 FAIL; baseline 26 PASS. Partial FE, không thay thế backend/ST.

| TC | Căn cứ/điều kiện | IP | Coverage | Result | Link |
|---|---|---|---|---|---|
| TC-UT-CAT-034 | FR-CAT-04; DC-CAT-04; COND-CAT-022 | — | Partial FE | PASS | — |
| TC-UT-CAT-035 | FR-CAT-04; DC-CAT-05; COND-CAT-025 (liên quan) | — | Partial FE | PASS | — |
| TC-UT-CAT-036 | FR-CAT-04 | — | Partial FE | PASS | — |
| TC-UT-CAT-037 | FR-CAT-06 | — | Partial FE | PASS | — |
| TC-UT-CAT-038 | FR-CAT-06 | — | Partial FE | PASS | — |
| TC-UT-CAT-039 | FR-CAT-02; NV-CAT-03 | — | Partial FE | FAIL | Q-CAT-FE-01 |
| TC-UT-CAT-040 | FR-CAT-06; COND-CAT-042 | — | Partial FE | PASS | — |
| TC-IT-CAT-182 | FR-CAT-02; DC-CAT-01; COND-CAT-007 | IP-FE-CAT-01 | Partial FE | PASS | — |
| TC-IT-CAT-183 | FR-CAT-02; DC-CAT-01; COND-CAT-005 | IP-FE-CAT-01 | Partial FE | PASS | — |
| TC-IT-CAT-184 | FR-CAT-02; DC-CAT-01; COND-CAT-008 | IP-FE-CAT-01 | Partial FE | PASS | — |
| TC-IT-CAT-185 | FR-CAT-02; COND-CAT-011/021/025 | IP-FE-CAT-01 | Partial FE | PASS | — |
| TC-IT-CAT-186 | FR-CAT-02; COND-CAT-010/035 | IP-FE-CAT-01 | Partial FE | PASS | — |
| TC-IT-CAT-187 | FR-CAT-03; COND-CAT-034 | IP-FE-CAT-06 | Partial FE | PASS | — |
| TC-IT-CAT-188 | FR-CAT-04; COND-CAT-037; NV-CAT-01 | IP-FE-CAT-01 | Partial FE | FAIL | DEF-CAT-001 |
| TC-IT-CAT-189 | FR-CAT-02; NV-CAT-03 | IP-FE-CAT-01 | Partial FE | FAIL | Q-CAT-FE-01 |
| TC-IT-CAT-190 | FR-CAT-03; COND-CAT-032 | IP-FE-CAT-06 | Partial FE | PASS | — |
| TC-IT-CAT-191 | FR-CAT-04; COND-CAT-030/031/034 | IP-FE-CAT-06 | Partial FE | PASS | — |
| TC-IT-CAT-192 | FR-CAT-06; COND-CAT-042 | IP-FE-CAT-07 | Partial FE | PASS | — |
| TC-IT-CAT-193 | FR-CAT-06 | IP-FE-CAT-07 | Partial FE | PASS | — |
| TC-IT-CAT-194 | FR-CAT-05; BR-CAT-06; COND-CAT-040 | IP-FE-CAT-07 | Partial FE | PASS | — |
| TC-IT-CAT-195 | FR-CAT-06 | IP-FE-CAT-02 | Partial FE | PASS | — |
| TC-IT-CAT-196 | FR-CAT-06 | IP-FE-CAT-02 | Partial FE | PASS | — |
| TC-IT-CAT-197 | FR-CAT-05; COND-CAT-039 (liên quan) | IP-FE-CAT-05 | Partial FE | PASS | — |
| TC-IT-CAT-198 | FR-CAT-04 | IP-FE-CAT-05 | Partial FE | PASS | — |
| TC-IT-CAT-199 | FR-CAT-07; COND-CAT-043; NV-CAT-04 | IP-FE-CAT-04 | Partial FE | FAIL | DEF-CAT-002 |
| TC-IT-CAT-200 | FR-CAT-05 | IP-FE-CAT-04 | Partial FE | PASS | — |
| TC-IT-CAT-201 | FR-CAT-05; BR-CAT-06/07 | IP-FE-CAT-04 | Partial FE | PASS | — |
| TC-IT-CAT-202 | FR-CAT-05; COND-CAT-040 | IP-FE-CAT-05 | Partial FE | PASS | — |
| TC-IT-CAT-203 | FR-CAT-05; DC-CAT-09 | IP-FE-CAT-05 | Partial FE | PASS | — |


## REC frontend — thiết kế

[Chi tiết TC](11c-rec-frontend-test-cases.md). 43 TC, NOT RUN. Không cộng coverage backend. Partial FE chỉ là phạm vi thiết kế client; Characterization không phải coverage xác nhận.

| TC | FR | BR | DC | COND | Coverage | Execution |
|---|---|---|---|---|---|---|
| TC-UT-REC-031 | FR-REC-11 | BR-REC-06 | — | COND-REC-048, COND-REC-075 | Partial FE (design) | PASS (partial FE) |
| TC-UT-REC-032 | FR-REC-10 | — | — | COND-REC-074 | Partial FE (design) | PASS |
| TC-UT-REC-033 | FR-REC-01, FR-REC-10 | BR-REC-01 | DC-REC-03, DC-REC-07 | COND-REC-011, COND-REC-034 | Partial FE (design) | PASS |
| TC-UT-REC-034 | FR-REC-01 | — | DC-REC-01 | COND-REC-004 | Partial FE (design) | PASS |
| TC-UT-REC-035 | FR-REC-01 | — | DC-REC-03 | COND-REC-016 | Partial FE (design) | PASS |
| TC-UT-REC-036 | FR-REC-01 | — | DC-REC-01 | COND-REC-005 | Characterization | OBSERVED — Q-REC-FE-01 |
| TC-UT-REC-037 | FR-REC-01 | — | DC-REC-03 | COND-REC-013 | Characterization | OBSERVED — Q-REC-FE-01 |
| TC-UT-REC-038 | FR-REC-01 | — | DC-REC-03 | COND-REC-012 | Characterization | OBSERVED — Q-REC-FE-01 |
| TC-UT-REC-039 | FR-REC-01 | BR-REC-02 | DC-REC-08 | COND-REC-040 | Partial FE (design) | PASS |
| TC-UT-REC-040 | FR-REC-01 | BR-REC-04 | DC-REC-04 | COND-REC-021 | Partial FE (design) | PASS |
| TC-UT-REC-041 | FR-REC-01 | BR-REC-04 | DC-REC-05 | COND-REC-027 | Partial FE (design) | PASS |
| TC-UT-REC-042 | FR-REC-01 | BR-REC-04 | DC-REC-02, DC-REC-05 | COND-REC-025 | Partial FE (design) | PASS |
| TC-UT-REC-043 | FR-REC-06 | BR-REC-16 | DC-REC-12 | COND-REC-066 | Partial FE (design) | PASS |
| TC-UT-REC-044 | FR-REC-09 | — | — | COND-REC-073 | Partial FE (design) | PASS |
| TC-UT-REC-045 | FR-REC-09 | — | — | COND-REC-101 | Partial FE (design) | PASS |
| TC-UT-REC-046 | FR-REC-03 | BR-REC-08 | — | COND-REC-053 | Partial FE (design) | PASS (partial FE) |
| TC-UT-REC-047 | FR-REC-03 | BR-REC-08 | — | COND-REC-052 | Partial FE (design) | PASS |
| TC-UT-REC-048 | FR-REC-11 | — | — | COND-REC-075 | Partial FE (design) | PASS |
| TC-IT-REC-766 | FR-REC-09 | — | — | COND-REC-073, COND-REC-087 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-767 | FR-REC-10 | — | — | COND-REC-074 | Partial FE (design) | PASS |
| TC-IT-REC-768 | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-11 | COND-REC-051, COND-REC-054, COND-REC-055 | Partial FE (design) | PASS |
| TC-IT-REC-769 | FR-REC-12, FR-REC-13 | BR-REC-15, BR-REC-18 | — | COND-REC-080, COND-REC-084 | Partial FE (design) | PASS |
| TC-IT-REC-770 | FR-REC-01 | BR-REC-01, BR-REC-02, BR-REC-03, BR-REC-04 | DC-REC-01, DC-REC-02, DC-REC-03, DC-REC-04, DC-REC-05, DC-REC-06, DC-REC-07, DC-REC-08 | COND-REC-007, COND-REC-017, COND-REC-022, COND-REC-030, COND-REC-034, COND-REC-037 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-771 | FR-REC-01 | — | DC-REC-01 | COND-REC-005 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-772 | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-03, DC-REC-12 | COND-REC-063, COND-REC-066 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-773 | FR-REC-06 | BR-REC-02, BR-REC-11 | DC-REC-08 | COND-REC-037 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-774 | FR-REC-07 | BR-REC-12 | — | COND-REC-068 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-775 | FR-REC-08 | BR-REC-13 | — | COND-REC-070 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-776 | FR-REC-07, FR-REC-08 | BR-REC-13 | — | COND-REC-071, COND-REC-072 | Partial FE (design) | PASS |
| TC-IT-REC-777 | FR-REC-04 | BR-REC-09 | — | COND-REC-058 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-778 | FR-REC-05 | BR-REC-10 | — | COND-REC-061 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-779 | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | COND-REC-060 | Partial FE (design) | PASS |
| TC-IT-REC-780 | FR-REC-03 | BR-REC-07 | — | COND-REC-051 | Partial FE (design) | OBSERVED — Q-REC-FE-02 |
| TC-IT-REC-781 | FR-REC-01 | — | — | — | Characterization | OBSERVED — Q-REC-FE-03 |
| TC-IT-REC-782 | FR-REC-03 | BR-REC-08 | — | COND-REC-052 | Partial FE (design) | PASS |
| TC-IT-REC-783 | FR-REC-03 | BR-REC-08 | — | COND-REC-052 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-784 | FR-REC-03 | BR-REC-07 | — | COND-REC-051 | Partial FE (design) | FAIL — DEF-REC-002 |
| TC-IT-REC-785 | FR-REC-01, FR-REC-03 | — | — | — | Characterization | OBSERVED — Q-REC-FE-04 |
| TC-IT-REC-786 | FR-REC-03 | BR-REC-07, BR-REC-08 | — | COND-REC-051 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-787 | FR-REC-13 | BR-REC-15 | — | COND-REC-084 | Partial FE (design) | PASS (partial FE) |
| TC-IT-REC-788 | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | COND-REC-059, COND-REC-062 | Partial FE (design) | PASS |
| TC-IT-REC-789 | FR-REC-10 | — | — | COND-REC-074 | Partial FE (design) | NOT RUN — NC-05 (ST) |
| TC-IT-REC-790 | FR-REC-11 | — | — | COND-REC-118 | Partial FE (design) | NOT RUN — NC-01 |


### REC FE — Đối soát thực thi 25/12/2026

Run [51714925775](https://github.com/mpiceus/finmate/actions/runs/51714925775), commit f4f854b: 40 script, 39 runner pass, 1 fail; 41/43 TC thực thi (UT032/048 dùng chung script). Kết quả TC: 20 PASS trong phạm vi expected FE, 14 PASS một phần, 6 OBSERVED, 1 FAIL, 2 NOT RUN. PASS FE không đồng nghĩa bao phủ đầy đủ FR/BR/DC/COND hoặc backend. Giữ nguyên ánh xạ thiết kế; IT771 chưa chứng minh COND-REC-005 vì fixture 422 là amount=0 thay vì name 101.

Giới hạn: UT031 chưa so toàn bộ snapshot; UT046 action đầu cố ý lỗi; IT766 chưa assert path/query; IT770/772/773/774/775/777/778 chỉ hợp đồng HTTP, chưa form/refresh hoặc trạng thái lịch cha; IT771 chỉ mapping lỗi 422 amount; IT783 dùng route detail giả và chưa xác minh txn77; IT786 chỉ refresh dispatch, chưa assert invalidate report/forecast/detail; IT787 chỉ assert tiêu đề/account/icon, chưa ngày/số tiền. UT042/043 kiểm tra widget/callback, không chứng minh thao tác end-to-end. IT780/781/785 và UT036–038 là quan sát, không PASS nghiệp vụ. IT789 NC-05 chuyển ST kiểm tra đủ trường chi tiết; IT790 NC-01 tạm không chạy do cơ chế tương tự UT045, vẫn chưa bao phủ phân trang kỳ. Hai quyết định không chạy là đề xuất phạm vi, cần duyệt. Bằng chứng log CI có sẵn, ảnh minh chứng chưa có. Không đóng QA hoặc sửa sản phẩm.


### TXN FE — Đối soát thực thi 25/12/2026

[CI #16](https://github.com/mpiceus/finmate/actions/runs/51715609864), commit 6baa7d1: baseline 20/20, bổ sung 30/35 runner PASS, 5 FAIL; 12 PASS partial FE, 18 PASS theo phạm vi script. Không đồng nghĩa full FR/BR/DC/COND. DEF-TXN-001 ↔ UT002/003; DEF-TXN-002 ↔ IT271; Q-TXN-FE-01 ↔ UT005/IT263. IT272/273 chưa xác minh dữ liệu report/forecast, IT269/270 chưa đủ trường/giá trị, IT249–252/262 hợp đồng HTTP, IT268/276 fake rejection, IT275 controller. Chi tiết [TXN FE](11f-frontend-txn-risk-cases.md). Không thay đổi kết quả backend.


## BUD frontend — truy vết thiết kế

[TC BUD FE](11g-frontend-bud-test-cases.md). 93 TC, 68 chọn, 25 NC-05. Tất cả NOT RUN. BR/DC/COND là căn cứ liên quan, partial FE; không thay đổi coverage backend hoặc ST.

| TC | FR | BR liên quan | DC | COND | Bao phủ | Thực thi |
|---|---|---|---|---|---|---|
| TC-UT-BUD-016 | FR-BUD-08 | BR-BUD-02 | DC-BUD-03, DC-BUD-04 | COND-BUD-013, COND-BUD-017 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-017 | FR-BUD-06, FR-BUD-08 | BR-BUD-06, BR-BUD-07 | — | COND-BUD-058 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-018 | FR-BUD-13 | BR-BUD-12 | — | COND-BUD-094 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-019 | FR-BUD-08 | — | — | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-020 | FR-BUD-08 | — | DC-BUD-03 | COND-BUD-015 | Partial FE (V1; mock) | FAIL — V1; run 51880069388 |
| TC-UT-BUD-021 | FR-BUD-11 | — | DC-BUD-07 | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-022 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-UT-BUD-023 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-UT-BUD-024 | FR-BUD-01 | BR-BUD-15, BR-BUD-09 | DC-BUD-05, DC-BUD-06 | COND-BUD-039, COND-BUD-067 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-025 | FR-BUD-10 | — | DC-BUD-02 | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-026 | FR-BUD-10 | BR-BUD-03 | — | COND-BUD-030 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-UT-BUD-027 | FR-BUD-10 | — | DC-BUD-05 | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-UT-BUD-028 | FR-BUD-01 | — | DC-BUD-03 | COND-BUD-013 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-UT-BUD-029 | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | COND-BUD-087 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-030 | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | COND-BUD-074 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-UT-BUD-031 | FR-BUD-14 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | COND-BUD-085, COND-BUD-089 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-032 | FR-BUD-12 | BR-BUD-01 | DC-BUD-02 | COND-BUD-007 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-UT-BUD-033 | FR-BUD-08 | — | — | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-UT-BUD-034 | FR-BUD-13 | BR-BUD-12 | — | COND-BUD-094 | Partial FE (V1; mock) | NOT RUN — V1; run 51880069388 |
| TC-IT-BUD-113 | FR-BUD-01 | — | DC-BUD-01 | COND-BUD-001 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-114 | FR-BUD-01 | — | DC-BUD-01 | COND-BUD-002 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-115 | FR-BUD-01 | — | DC-BUD-01 | COND-BUD-003, COND-BUD-004 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-116 | FR-BUD-01 | — | DC-BUD-01 | COND-BUD-005 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-117 | FR-BUD-01 | — | DC-BUD-01 | COND-BUD-004 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-118 | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | COND-BUD-006 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-119 | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | COND-BUD-007 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-120 | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | COND-BUD-008 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-121 | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | COND-BUD-009 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-122 | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | COND-BUD-010 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-123 | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | COND-BUD-011 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-124 | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | COND-BUD-012 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-125 | FR-BUD-01 | — | DC-BUD-02 | — | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-126 | FR-BUD-01 | — | DC-BUD-03 | COND-BUD-014 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-127 | FR-BUD-01 | BR-BUD-02 | DC-BUD-04 | COND-BUD-018 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-128 | FR-BUD-01 | BR-BUD-02 | DC-BUD-04 | COND-BUD-016 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-129 | FR-BUD-01 | BR-BUD-02 | DC-BUD-04 | COND-BUD-019 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-130 | FR-BUD-01 | — | DC-BUD-05 | COND-BUD-032 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-131 | FR-BUD-01 | — | DC-BUD-05 | COND-BUD-034 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-132 | FR-BUD-01 | — | DC-BUD-05 | COND-BUD-035 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-133 | FR-BUD-01 | — | DC-BUD-05 | COND-BUD-036 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-134 | FR-BUD-01 | — | DC-BUD-05 | COND-BUD-037 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-135 | FR-BUD-01 | — | DC-BUD-05 | COND-BUD-038 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-136 | FR-BUD-01 | — | DC-BUD-05 | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-137 | FR-BUD-01 | BR-BUD-15, BR-BUD-09 | DC-BUD-05, DC-BUD-06 | COND-BUD-039, COND-BUD-067 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-138 | FR-BUD-01 | BR-BUD-03 | — | COND-BUD-021 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-139 | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-02 | COND-BUD-113 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-140 | FR-BUD-10 | BR-BUD-19, BR-BUD-20 | DC-BUD-04 | COND-BUD-151, COND-BUD-152 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-141 | FR-BUD-10 | BR-BUD-03 | — | COND-BUD-021 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-142 | FR-BUD-10 | — | — | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-143 | FR-BUD-11 | BR-BUD-01, BR-BUD-02, BR-BUD-03, BR-BUD-14 | DC-BUD-07 | COND-BUD-115, COND-BUD-150 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-144 | FR-BUD-11 | — | DC-BUD-07 | — | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-145 | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | COND-BUD-115 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-146 | FR-BUD-10 | BR-BUD-03 | DC-BUD-07 | COND-BUD-143 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-147 | FR-BUD-01 | — | — | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-148 | FR-BUD-01 | — | — | — | Partial FE (V1; mock) | FAIL — V1; run 51880069388 |
| TC-IT-BUD-149 | FR-BUD-01 | — | DC-BUD-01 | COND-BUD-005 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-150 | FR-BUD-01 | — | — | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-151 | FR-BUD-01 | — | DC-BUD-01 | COND-BUD-005 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-152 | FR-BUD-07 | — | — | COND-BUD-120 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-153 | FR-BUD-07 | — | DC-BUD-07 | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-154 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-155 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-156 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-157 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-158 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-159 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-160 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-161 | FR-BUD-08, FR-BUD-12, FR-BUD-13 | BR-BUD-06, BR-BUD-07, BR-BUD-08, BR-BUD-10, BR-BUD-11, BR-BUD-12 | — | COND-BUD-056, COND-BUD-068, COND-BUD-086, COND-BUD-087, COND-BUD-092, COND-BUD-110 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-162 | FR-BUD-09 | BR-BUD-08 | — | COND-BUD-068 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-163 | FR-BUD-09 | BR-BUD-08 | — | COND-BUD-069 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-164 | FR-BUD-09 | BR-BUD-08 | — | COND-BUD-071 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-165 | FR-BUD-08, FR-BUD-09 | BR-BUD-06, BR-BUD-07, BR-BUD-08 | — | COND-BUD-058, COND-BUD-072 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-166 | FR-BUD-12, FR-BUD-13, FR-BUD-14 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18, BR-BUD-12, BR-BUD-13 | — | COND-BUD-085, COND-BUD-089, COND-BUD-100, COND-BUD-102, COND-BUD-104, COND-BUD-106 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-167 | FR-BUD-13 | BR-BUD-12 | — | COND-BUD-094 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-168 | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | COND-BUD-079 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-169 | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | COND-BUD-081 | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-170 | FR-BUD-08 | — | — | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-171 | FR-BUD-08 | — | — | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-172 | FR-BUD-08 | — | — | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-173 | FR-BUD-08 | — | — | — | Partial FE (V1; mock) | PASS — V1; run 51880069388 |
| TC-IT-BUD-174 | FR-BUD-08 | — | — | — | Partial FE (V1; mock) | FAIL — V1; run 51880069388 |
| TC-IT-BUD-175 | FR-BUD-08 | BR-BUD-01 | DC-BUD-02 | COND-BUD-007 | Partial FE (V1; mock) | FAIL — V1; run 51880069388 |
| TC-IT-BUD-176 | FR-BUD-08 | BR-BUD-01 | DC-BUD-02 | COND-BUD-010 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-177 | FR-BUD-06 | BR-BUD-09 | — | COND-BUD-060 | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-178 | FR-BUD-06 | BR-BUD-09 | — | COND-BUD-061 | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-179 | FR-BUD-06 | BR-BUD-09 | — | COND-BUD-060 | Partial FE (V1; mock) | FAIL — V1; run 51880069388 |
| TC-IT-BUD-180 | FR-BUD-12 | BR-BUD-16 | — | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-181 | FR-BUD-12 | BR-BUD-16 | — | — | Partial FE (V1; mock) | OBSERVED — V1; run 51880069388 |
| TC-IT-BUD-182 | FR-BUD-12 | BR-BUD-16 | — | — | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-183 | FR-BUD-12 | BR-BUD-16 | — | — | Partial FE (V1; mock) | NOT RUN — NC-05 |
| TC-IT-BUD-184 | FR-BUD-07 | — | — | — | Partial FE (V1; mock) | FAIL — V1; run 51880069388 |
| TC-IT-BUD-185 | FR-BUD-13 | — | — | — | Partial FE (V1; mock) | NOT RUN — V1; run 51880069388 |
| TC-IT-BUD-186 | FR-BUD-07, FR-BUD-08, FR-BUD-10 | — | — | COND-BUD-110 | Partial FE (V1; mock) | PASS — V1; run 51880669151 |


## SAV frontend — truy vết thiết kế

[Chi tiết](11h-frontend-sav-test-cases.md). Chỉ bao phủ một phần FE; không cộng coverage backend. Các nhóm baseline chưa tách dataset; COND chỉ là ánh xạ phần FE, không khẳng định toàn bộ điều kiện.

| TC | FR | BR | DC | COND | Coverage | Trạng thái |
|---|---|---|---|---|---|---|
| TC-UT-SAV-001 | FR-SAV-01, FR-SAV-07 | BR-SAV-01 | DC-SAV-02 | COND-SAV-007 | Partial FE (design) | PASS V1 — CI 51874915729 |
| TC-UT-SAV-002 | FR-SAV-07 | — | DC-SAV-03 | — | Partial FE (design) | OBSERVED V1 — CI 51874915729 |
| TC-UT-SAV-003 | FR-SAV-08 | BR-SAV-02 | DC-SAV-04, DC-SAV-05 | COND-SAV-016, COND-SAV-021 | Partial FE (design) | PASS V1 — CI 51874915729 |
| TC-UT-SAV-004 | FR-SAV-08 | BR-SAV-16 | — | COND-SAV-090 | Partial FE (design) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-133 | FR-SAV-01 | BR-SAV-01, BR-SAV-02 | DC-SAV-01, DC-SAV-02, DC-SAV-03, DC-SAV-04, DC-SAV-12 | COND-SAV-013, COND-SAV-018, COND-SAV-082 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-134 | FR-SAV-01 | — | DC-SAV-01 | COND-SAV-005 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-135 | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | DC-SAV-02 | COND-SAV-086, COND-SAV-087 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-136 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09 | DC-SAV-06, DC-SAV-07 | COND-SAV-037, COND-SAV-043 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-137 | FR-SAV-02 | BR-SAV-07 | DC-SAV-07 | COND-SAV-038 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-138 | FR-SAV-03, FR-SAV-04 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-10, DC-SAV-11 | COND-SAV-063, COND-SAV-071, COND-SAV-075 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-139 | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | COND-SAV-065 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-140 | FR-SAV-02, FR-SAV-14 | BR-SAV-25 | — | COND-SAV-044 | Partial FE (design) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-141 | FR-SAV-05, FR-SAV-08 | BR-SAV-15, BR-SAV-16 | — | COND-SAV-081, COND-SAV-090 | Partial FE (design) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-142 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-26 | DC-SAV-13, DC-SAV-14, DC-SAV-15, DC-SAV-16 | COND-SAV-124, COND-SAV-126 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-143 | FR-SAV-14 | BR-SAV-22 | DC-SAV-13, DC-SAV-16 | COND-SAV-127 | Partial FE (design) | PARTIAL V1 — CI 51874915729 |
| TC-IT-SAV-144 | FR-SAV-09 | BR-SAV-24 | — | COND-SAV-092 | Partial FE (design) | OBSERVED V1 — CI 51874915729 |
| TC-IT-SAV-145 | FR-SAV-02 | BR-SAV-07, BR-SAV-09 | — | COND-SAV-043 | Partial FE (design) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-146 | FR-SAV-02 | — | — | COND-SAV-045 (partial FE) | Partial FE (design) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-147 | FR-SAV-02 | — | — | COND-SAV-045 (partial FE) | Partial FE (design) | FAIL V1 — DEF-SAV-002; Q-SAV-FE-04 CLOSED |
| TC-IT-SAV-148 | FR-SAV-02 | — | — | — | Partial FE (design) | OBSERVED V1 — CI 51874915729 |
| TC-UT-SAV-005 | FR-SAV-07, FR-SAV-05 | — | — | COND-SAV-084, COND-SAV-080 | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |
| TC-UT-SAV-006 | FR-SAV-01, FR-SAV-02, FR-SAV-03, FR-SAV-08 | — | — | COND-SAV-082, COND-SAV-068 | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-149 | FR-SAV-04, FR-SAV-05, FR-SAV-06, FR-SAV-07, FR-SAV-10, FR-SAV-11 | — | — | COND-SAV-074, COND-SAV-075, COND-SAV-084 | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-150 | FR-SAV-02, FR-SAV-03, FR-SAV-14 | — | — | COND-SAV-063, COND-SAV-120 | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-151 | FR-SAV-07 | — | — | — | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-152 | FR-SAV-06 | — | — | — | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-153 | FR-SAV-06 | — | — | — | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-154 | FR-SAV-02 | — | — | COND-SAV-025 | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |
| TC-IT-SAV-155 | FR-SAV-05, FR-SAV-06 | — | — | COND-SAV-080 | Partial FE (baseline candidate) | PASS V1 — CI 51874915729 |


## Truy vết theo phiên bản

Giữ nguyên ánh xạ yêu cầu–condition–TC. Kết quả lịch sử trong RTM không tự động áp dụng V2; tra cột KQ V1/V2 trong tài liệu TC tương ứng và evidence theo [baseline](10b-test-baselines.md). Chưa xác minh SHA từng run; không suy diễn coverage thực thi V2.


BUD FE V1 — chốt bổ sung: [run 51880669151](https://github.com/mpiceus/finmate/actions/runs/51880669151), commit c1813f8, 73 PASS / 6 FAIL / 2 SKIP trên 81 script. IT186 PASS sau sửa finder Edit Budget; không phải defect. Thống kê TC cuối: 93 thiết kế, 68 chọn, 41 PASS, 6 FAIL, 19 OBSERVED, 27 NOT RUN (25 NC-05, 2 timezone). Thay thế thống kê tạm trước đó. Đóng đợt V1 có ngoại lệ; defect/QA mở, V2 NOT RUN.


## AIQ — BL-02

[TC AIQ](11-aiq-test-cases.md). Đã thực thi 11/11 trên V2, run 20261227T104021441519Z; 4 FAIL, 7 REVIEW REQUIRED.

| Condition | Yêu cầu | TC | Bao phủ thiết kế | Lý do |
|---|---|---|---|---|
| COND-AIQ-001 | FR-TXN-07, NFR-AIQ-01 | TC-IT-AIQ-001, TC-IT-AIQ-002, TC-IT-AIQ-003, TC-IT-AIQ-004, TC-IT-AIQ-005, TC-IT-AIQ-006, TC-IT-AIQ-007, TC-IT-AIQ-008, TC-IT-AIQ-009, TC-IT-AIQ-010, TC-IT-AIQ-011 | Đầy đủ trong mẫu | Đã thực thi; xem kết quả theo trường tại 11-aiq-test-cases.md |
| COND-AIQ-002 | FR-TXN-07, NFR-AIQ-01 | TC-IT-AIQ-001, TC-IT-AIQ-002, TC-IT-AIQ-003, TC-IT-AIQ-004, TC-IT-AIQ-005, TC-IT-AIQ-006, TC-IT-AIQ-007, TC-IT-AIQ-008, TC-IT-AIQ-009, TC-IT-AIQ-010, TC-IT-AIQ-011 | Đầy đủ trong mẫu | Đã thực thi; xem kết quả theo trường tại 11-aiq-test-cases.md |
| COND-AIQ-003 | FR-TXN-07, NFR-AIQ-01 | TC-IT-AIQ-001, TC-IT-AIQ-002, TC-IT-AIQ-003, TC-IT-AIQ-004, TC-IT-AIQ-005, TC-IT-AIQ-006, TC-IT-AIQ-007, TC-IT-AIQ-008, TC-IT-AIQ-009, TC-IT-AIQ-010, TC-IT-AIQ-011 | Đầy đủ trong mẫu | Đã thực thi; xem kết quả theo trường tại 11-aiq-test-cases.md |
| COND-AIQ-004 | FR-TXN-07, NFR-AIQ-01 | TC-IT-AIQ-001, TC-IT-AIQ-002, TC-IT-AIQ-003, TC-IT-AIQ-004, TC-IT-AIQ-005, TC-IT-AIQ-006, TC-IT-AIQ-007, TC-IT-AIQ-008, TC-IT-AIQ-009, TC-IT-AIQ-010, TC-IT-AIQ-011 | Đầy đủ trong mẫu | Đã thực thi; xem kết quả theo trường tại 11-aiq-test-cases.md |
| COND-AIQ-005 | FR-TXN-08, NFR-AIQ-02 | TC-IT-AIQ-001, TC-IT-AIQ-003, TC-IT-AIQ-004, TC-IT-AIQ-005, TC-IT-AIQ-006, TC-IT-AIQ-007, TC-IT-AIQ-008, TC-IT-AIQ-009, TC-IT-AIQ-011 | Đầy đủ trong mẫu | Đã thực thi; xem kết quả theo trường tại 11-aiq-test-cases.md |


## PER — Hiệu năng V2

Chi tiết tại [thiết kế PER V2](14-performance-v2-design.md), baseline fbc98e7. Bao phủ thiết kế không đồng nghĩa đã thực thi.

| Yêu cầu | TC | Bao phủ thiết kế | Giới hạn |
|---|---|---|---|
| NFR-PER-02 | TC-PER-AUT-001, TC-PER-RPT-001, TC-PER-TXN-001, TC-PER-TXN-002, TC-PER-RPT-002, TC-PER-SYS-001, TC-PER-SYS-002 | Một phần | API đại diện; p95 ≤ 2.000 ms ở tải cơ sở; tải mở rộng chỉ khảo sát |
| NFR-PER-01 | — | Chưa bao phủ | JMeter không đo hiển thị đầu cuối Flutter |
| NFR-PER-03 | TC-PER-RPT-001 | Một phần | Chỉ đo API tổng quan; chưa đo đầy đủ luồng giao diện |
| NFR-PER-06 | TC-PER-AIQ-001 | Một phần | Executed V2: 33 mẫu, p95 35075 ms đạt ngưỡng API; TC FAIL 1 HTTP 504 OCR timeout; chưa đo UI |


### Đối chiếu thực thi ST-BUD V1 — 27/12/2026
Ánh xạ bổ sung theo oracle thực tế, không thay đổi trạng thái UT/IT hoặc tự tính lại tỷ lệ bao phủ tổng thể.
| Condition | ST | Kết quả oracle |
|---|---|---|
| COND-BUD-021 | TC-ST-BUD-002 | PASS |
| COND-BUD-039, COND-BUD-055 | TC-ST-BUD-001 | PASS nghiệp vụ; TC FAIL layout |
| COND-BUD-056, COND-BUD-060, COND-BUD-068 | TC-ST-BUD-004 | API PASS; cache FAIL DEF-BUD-006, UI cuối chưa tới |
| COND-BUD-056, COND-BUD-060, COND-BUD-069 | TC-ST-BUD-005 | PASS |
| COND-BUD-057, COND-BUD-060, COND-BUD-071 | TC-ST-BUD-007 | PASS |
| COND-BUD-058, COND-BUD-060, COND-BUD-072 | TC-ST-BUD-008 | PASS |
| COND-BUD-112, COND-BUD-113 | TC-ST-BUD-009 | PASS |
| COND-BUD-114 | TC-ST-BUD-010 | PASS |
| COND-BUD-115, COND-BUD-117, COND-BUD-118 | TC-ST-BUD-011 | PASS |
| COND-BUD-086, COND-BUD-087, COND-BUD-089, COND-BUD-104 | TC-ST-BUD-015 | API PASS; cảnh báo UI chưa xác minh, TC PARTIAL |

DEF-BUD-005 là rủi ro responsive, không đánh đồng với COND-BUD-007 (giới hạn số tiền). Không gán PASS cho condition chưa có assertion. Run IDs xem 11b-system-test-cases.md.

## Postman V1 — truy vết bổ sung
[Đối soát 80 TC HTTP](12a-postman-v1-traceability.md): 80/80 ID có TC gốc, 61 có chuỗi ID trực tiếp trong RTM trung tâm trước bổ sung, 19 nối qua bảng phụ. Không đổi verdict UT/IT gốc, không cộng trùng TC hoặc suy coverage condition từ PARTIAL.


## SEC — Security Testing chuyên đề (thiết kế ngày 27/12/2026)

[Ma trận truy vết Security](12b-security-traceability.md) · [Test cases bảo mật](11-sec-test-cases.md). 54 ca đại diện (15 Core, 24 Risk-based, 15 Extended), 16/16 NFR-SEC có liên kết thiết kế, tất cả NOT RUN. Bao gồm liên kết tới TC gốc và condition/module; không cộng trùng coverage nghiệp vụ, không ghi đè trạng thái thực thi cũ. Chỉ chạy sau khi PER kết thúc với môi trường đã xác minh; ca mutation/token/rate dùng DB security tách biệt.

## REC ST V1 — truy vết thực thi 27/12/2026

| Condition | TC | Assertion thực tế |
|---|---|---|
| COND-REC-048 | TC-ST-REC-003 | PENDING, không TXN, số dư 2 triệu — PASS |
| COND-REC-051 | TC-ST-REC-004, TC-ST-REC-005 | CONFIRMED, số tiền, nguồn, danh mục, số lượng TXN và số dư — PASS |
| COND-REC-052 | TC-ST-REC-008 | Replay API cùng ID TXN, số lượng 1, số dư 1,5 triệu — PASS trong kịch bản đã chạy |

TC-ST-REC-006: số tiền TXN 300k, lịch gốc 500k, số dư 1,7 triệu, một TXN. TC-ST-REC-007: PARTIAL thiết kế, từ chối giữ PENDING, không TXN, 100k; chưa bổ sung tiền/xác nhận lại. Không suy diễn coverage condition ngoài assertion; 006 ánh xạ COND-REC-051 (tạo đúng một TXN); 007 ánh xạ COND-REC-136 (đạt đầy đủ condition từ chối thiếu số dư, dù PARTIAL ở cấp TC). Không gán condition sửa lịch cho điều chỉnh khi xác nhận. Các ca 009/011/015/019/021 chuyển Not Selected theo quyết định chốt V1; không xác nhận coverage. Chi tiết 11b.

| Condition | TC | Kết quả assertion |
|---|---|---|
| COND-REC-051 | TC-ST-REC-006 | PASS: một TXN 300k, lịch giữ 500k, số dư 1,7 triệu |
| COND-REC-136 | TC-ST-REC-007 | PASS: từ chối thiếu số dư, PENDING, không TXN, số dư 100k; TC tổng thể PARTIAL |


## RPT ST V1 — truy vết thực thi 27/12/2026

| Condition | TC | Assertion thực tế |
|---|---|---|
| COND-RPT-001, 002, 003 | TC-ST-RPT-001 | PASS: tổng ACTIVE 12 triệu, dành riêng 1 triệu, khả dụng 11 triệu |
| COND-RPT-004 | TC-ST-RPT-002 | PASS: snapshot không đổi khi đổi ngày |
| COND-RPT-006, 007, 008, 009, 010, 012, 016 | TC-ST-RPT-003 | PASS: thu 8 triệu, chi 2 triệu, net 6 triệu; loại ngoài kỳ, hủy, chuyển |
| COND-RPT-017 | TC-ST-RPT-004 | PASS: net âm 2 triệu |
| COND-RPT-024 | TC-ST-RPT-009 | PASS: chuỗi kỳ rỗng toàn 0 |
| COND-RPT-013 | TC-ST-RPT-012 | PASS: lịch sử nguồn INACTIVE vẫn tính |
| COND-RPT-063, 065, 114 | TC-ST-RPT-015 | PASS: COMPLETED, 100%, saved 0; summary và UI % |
| COND-RPT-081, 082 | TC-ST-RPT-018 | PASS: một kỳ xác nhận 500k; kỳ chưa xác nhận không cộng thực tế |

8/8 script PASS; 17/25 TC Not Selected. Không xác nhận đầy đủ COND-RPT-011 (tương lai trong kỳ), 031 (tỷ trọng), 064 (biểu đồ), 083 (forecast đầy đủ), 100/101 (báo cáo riêng nguồn), 103/104 (đổi kỳ REC). Không cộng trùng với UT/IT, không đổi verdict defect cũ. Evidence và lịch sử xem [ST RPT V1](11b-system-test-cases.md). V2 NOT RUN.

Đối soát cuối: TC-ST-RPT-003 và 009 PARTIAL ở cấp thiết kế (script PASS), 6 TC PASS theo expected tóm tắt, 17 Not Selected. Các assertion PASS trong bảng trên giữ nguyên; không chuyển condition chưa kiểm chứng thành PASS.

### SAV ST V1 — kết quả cuối
TC-ST-SAV-001/005/007/009/012/023 PASS; 016/017 FAIL DEF-SAV-003; 26 Not Selected. 023 xác nhận hủy nhiều nguồn, giải phóng và giữ lịch sử, không TXN theo assertion; XML SAV-V1-20261227-205719-892.xml. Thay thế trạng thái ERROR tạm. Không suy rộng sang condition chưa có assertion; guard hoàn thành chưa xác nhận. V2 NOT RUN. Xem 11b nhật ký cuối.


## Tổng kết ST chức năng V1 — 27/12/2026
Đóng đợt thực thi chức năng BL-01, không đồng nghĩa nghiệm thu sản phẩm hoặc hoàn tất V2. Đếm TC duy nhất theo bảng thiết kế và kết quả cuối, không đếm retest. PARTIAL gồm script PASS nhưng thiếu oracle thiết kế.

| Nhóm | Thiết kế | Thực thi | PASS | FAIL | PARTIAL | NOT RUN |
|---|---:|---:|---:|---:|---:|---:|
| AUT | 12 | 8 | 5 | 0 | 3 | 4 |
| ACC | 10 | 8 | 5 | 3 | 0 | 2 |
| CAT | 7 | 7 | 2 | 5 | 0 | 0 |
| TXN | 39 | 10 | 9 | 1 | 0 | 29 |
| REC | 24 | 6 | 5 | 0 | 1 | 18 |
| BUD | 16 | 10 | 7 | 2 | 1 | 6 |
| SAV | 34 | 8 | 6 | 2 | 0 | 26 |
| RPT | 25 | 8 | 6 | 0 | 2 | 17 |
| Tổng chức năng | 167 | 65 | 45 | 13 | 7 | 102 |
| REL/USA/COM | 27 | 0 | 0 | 0 | 0 | 27 |
| Tổng danh mục ST | 194 | 65 | 45 | 13 | 7 | 129 |

PASS đầy đủ 45/65 = 69.23%; FAIL 13/65 = 20%; PARTIAL 7/65 = 10.77%; không còn ERROR/BLOCKED cuối trong 65 TC. Phạm vi thực thi 65/167 = 38.92% thiết kế chức năng; 65/194 = 33.51% toàn danh mục. NOT RUN gồm không chọn và hoãn V2, không phải FAIL. PARTIAL: AUT-001/002/008 thiếu DB, REC-007 thiếu bổ sung tiền và xác nhận lại, BUD-015 thiếu UI, RPT-003/009 thiếu oracle tương lai trong kỳ/tỷ trọng tổng 0. REL/USA/COM chưa thực thi theo bảng ST; AI V2 và kiểm thử phi chức năng riêng không cộng vào đây. 13 FAIL liên kết 9 defect duy nhất: DEF-ACC-003/004, DEF-CAT-001/003/004, DEF-TXN-002, DEF-BUD-005/006, DEF-SAV-003. Giữ Open, không tạo trùng. SAV-023 PASS cuối XML 205719-892. Không sửa sản phẩm. Minh chứng theo nhật ký từng nhóm; XML local và artifact CI có giới hạn lưu trữ, chưa xác minh backup toàn bộ. V2 cần phân tích ảnh hưởng và retest defect; không tuyên bố đạt tiêu chí nghiệm thu khi còn lỗi mở.

## Truy vết hồi quy chọn lọc BL-02 → BL-03 — 28/12/2026
| Điều kiện / yêu cầu | TC gốc | Defect / mục đích | BL-02 | BL-03 |
|---|---|---|---|---|
| COND-AUT-011, FR-AUT-01, DC-AUT-01 | TC-IT-AUT-006 | DEF-AUT-001 retest | FAIL | PASS |
| COND-BUD-067, FR-BUD-06, BR-BUD-09, DC-BUD-06, NFR-REL-02 | TC-IT-BUD-053, TC-IT-BUD-054 | DEF-BUD-001 retest | FAIL cả hai | PASS cả hai |
| AUT — giữ ánh xạ điều kiện/yêu cầu gốc ở trên | TC-IT-AUT-001, 002, 003, 005, 011, 016 | Regression DEF-AUT-001 | 6 PASS | 6 PASS |
| BUD — giữ ánh xạ điều kiện/yêu cầu gốc ở trên | TC-IT-BUD-001, 035, 036, 037, 038, 052 | Regression DEF-BUD-001 | 6 PASS | 6 PASS |
Mã viết tắt trong từng nhóm có cùng tiền tố TC-IT-AUT-/TC-IT-BUD-. Không tạo TC mới, không ghi đè verdict V1. [Thiết kế và ma trận từng TC](15-regression-testing.md), [Defect Report](13-defect-report.md), [run BL-02](https://github.com/mpiceus/finmate/actions/runs/52213187697), [run BL-03](https://github.com/mpiceus/finmate/actions/runs/52214152187). Chỉ xác nhận phạm vi 15 TC IT Backend; ST/FE/AI không được xác minh lại.


## Truy vết quy trình nghiệp vụ ST — 28/12/2026

[RTM bổ sung BP ↔ TC-ST](11b-system-test-cases.md#rtm-bổ-sung--bp--tc-st-28122026) là bảng truy vết hai chiều cho 194 TC danh mục ST và BP01–BP23. 167 TC chức năng có BP; 6 TC phi chức năng có BP cụ thể, 21 TC phi chức năng còn lại truy vết theo NFR. Đây là ánh xạ thiết kế theo thao tác/expected, không thay thế RTM FR/BR/DC/NFR/condition hiện hành hoặc xác nhận bao phủ thực thi. Không đổi verdict hay số lượng TC.


## Đồng bộ liên kết từ RTM riêng SAV/RPT — 29/12/2026

Các dòng dưới đây đồng bộ tham chiếu thiết kế đã ghi tại RTM riêng, không phải đánh giá độc lập về độ bao phủ. Trạng thái nguồn được giữ nguyên để đối chiếu; không suy ra FULL theo từng mức hoặc kết quả thực thi. Xem bảng nguồn để biết lý do và verdict lịch sử.

| Condition | TC | Trạng thái thiết kế tại nguồn | Nguồn |
|---|---|---|---|
| COND-SAV-001 | TC-IT-SAV-063 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-002 | TC-IT-SAV-064 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-003 | TC-IT-SAV-065 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-004 | TC-IT-SAV-066 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-005 | TC-IT-SAV-067 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-006 | TC-IT-SAV-068 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-007 | TC-IT-SAV-069 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-008 | TC-IT-SAV-070 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-009 | TC-IT-SAV-071 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-010 | TC-IT-SAV-072 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-011 | TC-IT-SAV-073 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-012 | TC-IT-SAV-074 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-013 | TC-IT-SAV-075 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-014 | TC-IT-SAV-076 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-015 | TC-IT-SAV-077 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-016 | TC-IT-SAV-004 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-017 | TC-IT-SAV-002 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-018 | TC-IT-SAV-078 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-019 | TC-IT-SAV-079 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-020 | TC-IT-SAV-080 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-021 | TC-IT-SAV-004 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-022 | TC-IT-SAV-081 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-023 | TC-IT-SAV-082 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-025 | TC-IT-SAV-007 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-026 | TC-IT-SAV-083 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-027 | TC-IT-SAV-084 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-028 | TC-IT-SAV-011 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-029 | TC-IT-SAV-012 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-030 | TC-IT-SAV-085 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-031 | TC-IT-SAV-086 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-032 | TC-IT-SAV-087 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-033 | TC-IT-SAV-088 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-034 | TC-IT-SAV-089 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-035 | TC-IT-SAV-090 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-036 | TC-IT-SAV-091 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-037 | TC-IT-SAV-008 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-038 | TC-IT-SAV-009 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-039 | TC-IT-SAV-006 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-040 | TC-IT-SAV-010 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-041 | TC-IT-SAV-055 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-042 | TC-IT-SAV-056 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-043 | TC-IT-SAV-007, TC-IT-SAV-062 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-044 | TC-IT-SAV-006 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-045 | TC-IT-SAV-013, TC-IT-SAV-014 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-046 | TC-IT-SAV-007 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-047 | TC-IT-SAV-022 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-048 | TC-IT-SAV-092 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-049 | TC-IT-SAV-007 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-050 | TC-IT-SAV-022 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-051 | TC-IT-SAV-093 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-053 | TC-IT-SAV-007, TC-IT-SAV-016 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-054 | TC-IT-SAV-022 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-055 | TC-IT-SAV-022 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-056 | TC-IT-SAV-094 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-057 | TC-IT-SAV-095 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-058 | TC-IT-SAV-096 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-059 | TC-IT-SAV-097 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-060 | TC-IT-SAV-098 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-061 | TC-IT-SAV-099 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-062 | TC-IT-SAV-100 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-063 | TC-IT-SAV-016 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-064 | TC-IT-SAV-016 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-065 | TC-IT-SAV-017 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-066 | TC-IT-SAV-016 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-067 | TC-IT-SAV-017 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-068 | TC-IT-SAV-016, TC-IT-SAV-019 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-069 | TC-IT-SAV-057 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-070 | TC-IT-SAV-058 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-071 | TC-IT-SAV-016 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-072 | TC-IT-SAV-016 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-073 | TC-IT-SAV-018 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-074 | TC-IT-SAV-023 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-075 | TC-IT-SAV-023 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-076 | TC-IT-SAV-054 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-077 | TC-IT-SAV-002 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-078 | TC-IT-SAV-003 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-079 | TC-IT-SAV-003 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-080 | TC-IT-SAV-003 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-081 | TC-IT-SAV-025 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-082 | TC-IT-SAV-129 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-083 | TC-IT-SAV-050 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-084 | TC-IT-SAV-052 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-085 | TC-IT-SAV-053 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-086 | TC-IT-SAV-037 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-087 | TC-IT-SAV-037 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-088 | TC-IT-SAV-038 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-089 | TC-IT-SAV-039 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-090 | TC-IT-SAV-040 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-091 | TC-IT-SAV-041 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-092 | TC-IT-SAV-035 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-093 | TC-IT-SAV-035 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-094 | TC-IT-SAV-035 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-095 | TC-IT-SAV-036 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-096 | TC-IT-SAV-035 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-097 | TC-IT-SAV-001, TC-IT-SAV-003 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-098 | TC-IT-SAV-002 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-099 | TC-IT-SAV-004 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-100 | TC-IT-SAV-005 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-101 | TC-IT-SAV-025, TC-IT-SAV-035 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-102 | TC-IT-SAV-003 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-103 | TC-IT-SAV-006 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-104 | TC-IT-SAV-005 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-105 | TC-IT-SAV-042 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-106 | TC-IT-SAV-043 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-107 | TC-IT-SAV-044 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-108 | TC-IT-SAV-045 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-109 | TC-IT-SAV-046 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-110 | TC-IT-SAV-047 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-113 | TC-IT-SAV-005 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-114 | TC-IT-SAV-042 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-115 | TC-IT-SAV-043 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-119 | TC-IT-SAV-024 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-120 | TC-IT-SAV-025 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-121 | TC-IT-SAV-101 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-122 | TC-IT-SAV-102 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-123 | TC-IT-SAV-025 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-124 | TC-IT-SAV-027 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-125 | TC-IT-SAV-025 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-126 | TC-IT-SAV-026 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-127 | TC-IT-SAV-028 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-128 | TC-IT-SAV-027 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-129 | TC-IT-SAV-029 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-130 | TC-IT-SAV-030 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-131 | TC-IT-SAV-031 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-132 | TC-IT-SAV-032 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-133 | TC-IT-SAV-025 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-134 | TC-IT-SAV-103 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-135 | TC-IT-SAV-104 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-136 | TC-IT-SAV-105 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-137 | TC-IT-SAV-025 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-138 | TC-IT-SAV-106 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-139 | TC-IT-SAV-107 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-140 | TC-IT-SAV-108 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-141 | TC-IT-SAV-109 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-142 | TC-IT-SAV-110 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-143 | TC-IT-SAV-111 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-144 | TC-IT-SAV-112 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-145 | TC-IT-SAV-113 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-146 | TC-IT-SAV-114 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-147 | TC-IT-SAV-115 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-148 | TC-IT-SAV-116 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-149 | TC-IT-SAV-025 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-150 | TC-IT-SAV-033 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-151 | TC-IT-SAV-117 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-152 | TC-IT-SAV-025 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-153 | TC-IT-SAV-033 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-154 | TC-IT-SAV-118 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-156 | TC-IT-SAV-050 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-157 | TC-IT-SAV-051 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-158 | TC-IT-SAV-119 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-160 | TC-IT-SAV-120 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-162 | TC-IT-SAV-050 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-163 | TC-IT-SAV-121 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-165 | TC-IT-SAV-122 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-166 | TC-IT-SAV-123 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-168 | TC-IT-SAV-124 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-169 | TC-IT-SAV-125 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-171 | TC-IT-SAV-051 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-172 | TC-IT-SAV-051 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-173 | TC-IT-SAV-126 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-174 | TC-IT-SAV-127 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-175 | TC-IT-SAV-128 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-176 | TC-IT-SAV-129 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-177 | TC-IT-SAV-130 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-178 | TC-IT-SAV-131 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-179 | TC-IT-SAV-132 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-180 | TC-IT-SAV-059 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-181 | TC-IT-SAV-060 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-182 | TC-IT-SAV-061 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-183 | TC-IT-SAV-015 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-184 | TC-IT-SAV-015 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-185 | TC-IT-SAV-042 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-186 | TC-IT-SAV-048 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-187 | TC-IT-SAV-029 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-188 | TC-IT-SAV-020 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-189 | TC-IT-SAV-021 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-190 | TC-IT-SAV-049 | Một phần | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-191 | TC-IT-SAV-023 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-192 | TC-IT-SAV-034 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-193 | TC-IT-SAV-033 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-SAV-194 | TC-IT-SAV-001 | Đầy đủ thiết kế | [RTM riêng](11-sav-test-cases.md) |
| COND-RPT-001 | TC-IT-RPT-006 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-002 | TC-IT-RPT-006 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-003 | TC-IT-RPT-006 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-005 | TC-IT-RPT-008 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-006 | TC-IT-RPT-009 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-007 | TC-IT-RPT-009 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-008 | TC-IT-RPT-010 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-009 | TC-IT-RPT-010 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-010 | TC-IT-RPT-009 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-011 | TC-UT-RPT-003, TC-UT-RPT-004, TC-IT-RPT-009 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-012 | TC-IT-RPT-009 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-014 | TC-IT-RPT-011 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-015 | TC-IT-RPT-009, TC-IT-RPT-059 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-016 | TC-IT-RPT-009 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-018 | TC-IT-RPT-013 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-019 | TC-IT-RPT-025 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-020 | TC-IT-RPT-060 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-021 | TC-IT-RPT-061 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-022 | TC-IT-RPT-023 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-023 | TC-IT-RPT-009 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-025 | TC-IT-RPT-017 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-026 | TC-IT-RPT-018 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-027 | TC-IT-RPT-015 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-028 | TC-IT-RPT-016 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-029 | TC-IT-RPT-015 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-030 | TC-IT-RPT-019 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-031 | TC-IT-RPT-020 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-032 | TC-IT-RPT-021 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-033 | TC-IT-RPT-015 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-034 | TC-IT-RPT-022 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-037 | TC-IT-RPT-038 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-040 | TC-IT-RPT-024 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-041 | TC-UT-RPT-002, TC-IT-RPT-022 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-042 | TC-UT-RPT-002, TC-IT-RPT-022 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-043 | TC-UT-RPT-001, TC-UT-RPT-006, TC-IT-RPT-037 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-044 | TC-UT-RPT-001, TC-UT-RPT-005, TC-IT-RPT-037 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-045 | TC-IT-RPT-026 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-046 | TC-IT-RPT-025 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-047 | TC-IT-RPT-023 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-048 | TC-IT-RPT-024 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-049 | TC-IT-RPT-030 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-050 | TC-IT-RPT-029 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-051 | TC-IT-RPT-021 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-052 | TC-IT-RPT-015 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-053 | TC-IT-RPT-033 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-054 | TC-IT-RPT-031 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-055 | TC-IT-RPT-032 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-056 | TC-IT-RPT-034 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-057 | TC-IT-RPT-035 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-058 | TC-IT-RPT-036 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-059 | TC-IT-RPT-042 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-060 | TC-IT-RPT-043 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-061 | TC-IT-RPT-045 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-062 | TC-IT-RPT-045 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-063 | TC-IT-RPT-046 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-065 | TC-IT-RPT-046 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-076 | TC-IT-RPT-039 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-077 | TC-IT-RPT-039 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-078 | TC-IT-RPT-039 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-079 | TC-IT-RPT-039 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-080 | TC-IT-RPT-039 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-081 | TC-IT-RPT-050 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-082 | TC-IT-RPT-050 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-083 | TC-IT-RPT-050 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-084 | TC-IT-RPT-047 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-085 | TC-IT-RPT-047 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-086 | TC-IT-RPT-047 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-087 | TC-IT-RPT-047 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-088 | TC-IT-RPT-005 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-089 | TC-IT-RPT-052 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-090 | TC-IT-RPT-053 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-091 | TC-IT-RPT-054 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-092 | TC-IT-RPT-055 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-093 | TC-IT-RPT-056 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-094 | TC-IT-RPT-057 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-095 | TC-IT-RPT-058 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-96 | TC-IT-RPT-016 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-97 | TC-IT-RPT-020 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-98 | TC-IT-RPT-014 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-99 | TC-IT-RPT-004, TC-IT-RPT-009 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-100 | TC-IT-RPT-040 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-101 | TC-IT-RPT-041 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-102 | TC-IT-RPT-044 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-103 | TC-IT-RPT-051 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-104 | TC-IT-RPT-051 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-105 | TC-IT-RPT-048 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-107 | TC-IT-RPT-027, TC-IT-RPT-028 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-110 | TC-IT-RPT-005 | Một phần | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-111 | TC-IT-RPT-002 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-112 | TC-IT-RPT-001 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-113 | TC-IT-RPT-003 | Đầy đủ (thiết kế) | [RTM riêng](11-rpt-test-cases.md) |
| COND-RPT-114 | TC-IT-RPT-049 | Một phần | [RTM riêng](11-rpt-test-cases.md) |


## Bổ sung truy vết tường minh từ bảng thiết kế TC — 29/12/2026

Các liên kết dưới đây được trích từ dòng TC có trường điều kiện/căn cứ và expected. Đây là liên kết thiết kế khai báo, chưa xác nhận mức bao phủ ngữ nghĩa hoặc assertion thực thi; không tính FULL chỉ vì có liên kết. Không thay đổi verdict.

| Condition | TC | Trạng thái rà soát | Nguồn |
|---|---|---|---|
| COND-SEC-024 | TC-UT-AUT-006, TC-SEC-042 | Có liên kết khai báo; cần xác minh coverage | [TC-UT-AUT-006](11-test-cases.md#L102), [TC-SEC-042](11-sec-test-cases.md#L125) |
| COND-SEC-025 | TC-UT-AUT-007, TC-SEC-042 | Có liên kết khai báo; cần xác minh coverage | [TC-UT-AUT-007](11-test-cases.md#L103), [TC-SEC-042](11-sec-test-cases.md#L125) |
| COND-SEC-026 | TC-UT-AUT-008, TC-SEC-042 | Có liên kết khai báo; cần xác minh coverage | [TC-UT-AUT-008](11-test-cases.md#L104), [TC-SEC-042](11-sec-test-cases.md#L125) |
| COND-SEC-035 | TC-SEC-004 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-004](11-sec-test-cases.md#L77) |
| COND-SEC-027 | TC-SEC-006 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-006](11-sec-test-cases.md#L79) |
| COND-SEC-028 | TC-SEC-008, TC-SEC-017 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-008](11-sec-test-cases.md#L81), [TC-SEC-017](11-sec-test-cases.md#L95) |
| COND-SEC-004 | TC-SEC-011, TC-SEC-053 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-011](11-sec-test-cases.md#L84), [TC-SEC-053](11-sec-test-cases.md#L136) |
| COND-SEC-005 | TC-SEC-012, TC-SEC-053 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-012](11-sec-test-cases.md#L85), [TC-SEC-053](11-sec-test-cases.md#L136) |
| COND-SEC-006 | TC-SEC-013, TC-SEC-053 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-013](11-sec-test-cases.md#L86), [TC-SEC-053](11-sec-test-cases.md#L136) |
| COND-SEC-001 | TC-SEC-014 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-014](11-sec-test-cases.md#L87) |
| COND-SEC-003 | TC-SEC-014, TC-SEC-039 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-014](11-sec-test-cases.md#L87), [TC-SEC-039](11-sec-test-cases.md#L117) |
| COND-SEC-015 | TC-SEC-015 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-015](11-sec-test-cases.md#L88) |
| COND-SEC-029 | TC-SEC-016 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-016](11-sec-test-cases.md#L94) |
| COND-SEC-030 | TC-SEC-018 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-018](11-sec-test-cases.md#L96) |
| COND-SEC-031 | TC-SEC-027 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-027](11-sec-test-cases.md#L105) |
| COND-SEC-032 | TC-SEC-029 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-029](11-sec-test-cases.md#L107) |
| COND-SEC-007 | TC-SEC-033 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-033](11-sec-test-cases.md#L111) |
| COND-SEC-008 | TC-SEC-034 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-034](11-sec-test-cases.md#L112) |
| COND-SEC-009 | TC-SEC-035 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-035](11-sec-test-cases.md#L113) |
| COND-SEC-010 | TC-SEC-036 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-036](11-sec-test-cases.md#L114) |
| COND-SEC-011 | TC-SEC-036 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-036](11-sec-test-cases.md#L114) |
| COND-SEC-012 | TC-SEC-036 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-036](11-sec-test-cases.md#L114) |
| COND-SEC-014 | TC-SEC-037 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-037](11-sec-test-cases.md#L115) |
| COND-SEC-002 | TC-SEC-039 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-039](11-sec-test-cases.md#L117) |
| COND-SEC-019 | TC-SEC-039 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-039](11-sec-test-cases.md#L117) |
| COND-SEC-020 | TC-SEC-039 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-039](11-sec-test-cases.md#L117) |
| COND-SEC-013 | TC-SEC-040 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-040](11-sec-test-cases.md#L123) |
| COND-SEC-016 | TC-SEC-043 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-043](11-sec-test-cases.md#L126) |
| COND-SEC-017 | TC-SEC-044 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-044](11-sec-test-cases.md#L127) |
| COND-SEC-018 | TC-SEC-045 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-045](11-sec-test-cases.md#L128) |
| COND-SEC-023 | TC-SEC-048 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-048](11-sec-test-cases.md#L131) |
| COND-TXN-109 | TC-SEC-049 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-049](11-sec-test-cases.md#L132) |
| COND-TXN-110 | TC-SEC-049 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-049](11-sec-test-cases.md#L132) |
| COND-TXN-113 | TC-SEC-049 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-049](11-sec-test-cases.md#L132) |
| COND-TXN-115 | TC-SEC-049 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-049](11-sec-test-cases.md#L132) |
| COND-SEC-033 | TC-SEC-049 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-049](11-sec-test-cases.md#L132) |
| COND-TXN-122 | TC-SEC-050 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-050](11-sec-test-cases.md#L133) |
| COND-TXN-174 | TC-SEC-050 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-050](11-sec-test-cases.md#L133) |
| COND-TXN-181 | TC-SEC-050 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-050](11-sec-test-cases.md#L133) |
| COND-TXN-182 | TC-SEC-051 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-051](11-sec-test-cases.md#L134) |
| COND-TXN-183 | TC-SEC-051 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-051](11-sec-test-cases.md#L134) |
| COND-TXN-188 | TC-SEC-052 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-052](11-sec-test-cases.md#L135) |
| COND-SEC-034 | TC-SEC-054 | Có liên kết khai báo; cần xác minh coverage | [TC-SEC-054](11-sec-test-cases.md#L137) |
| COND-CAT-034 | TC-IT-CAT-187 | Có liên kết khai báo; cần xác minh coverage | [TC-IT-CAT-187](11d-frontend-cat-risk-cases.md#L22) |


## Đối soát điều kiện hiệu năng — 29/12/2026

Căn cứ [thiết kế hiệu năng V2](14-performance-v2-design.md), bảng expected và điều kiện chung. FULL/PARTIAL/UNCOVERED ở đây chỉ là thiết kế cho phạm vi phép đo ghi rõ, không phải PASS hay xác nhận toàn bộ mức UT/IT/ST. Không suy từ API sang UI; không đổi verdict lịch sử. Các khoảng trống giữ trong mẫu số.

| Condition | TC | Bao phủ thiết kế | Lý do / giới hạn |
|---|---|---|---|
| COND-PER-001 | — | UNCOVERED | Chưa đo đầu cuối Flutter |
| COND-PER-002 | TC-PER-AUT-001, TC-PER-RPT-001, TC-PER-TXN-001, TC-PER-TXN-002, TC-PER-RPT-002, TC-PER-SYS-001 | PARTIAL | Chỉ các API đã chọn; chưa có ngân sách, định kỳ, tiết kiệm |
| COND-PER-003 | — | UNCOVERED | API overview không chứng minh thời gian từ xác thực tới UI đầy đủ |
| COND-PER-004 | — | UNCOVERED | Chưa đo thời gian cập nhật số dư trên UI |
| COND-PER-005 | TC-PER-SYS-001, TC-PER-TXN-002 | PARTIAL | Có tải 10 user/300s và đối soát; chưa thấy oracle tường minh lỗi ≤1% trong expected |
| COND-PER-006 | TC-PER-AIQ-001 | FULL | Oracle p95 ≤60s; verdict lịch sử độc lập |
| COND-PER-007 | — | UNCOVERED | Chỉ đo API danh sách, không đo UI |
| COND-PER-008 | — | UNCOVERED | Chỉ đo API ghi, không đo UI |
| COND-PER-009 | — | UNCOVERED | Chỉ đo API báo cáo, không đo UI |
| COND-PER-010 | TC-PER-TXN-001 | FULL | GET transactions; p95 ≤2000ms |
| COND-PER-011 | TC-PER-TXN-002 | FULL | POST transactions; p95 ≤2000ms |
| COND-PER-012 | TC-PER-RPT-001, TC-PER-RPT-002 | FULL | Overview và cash-flow; p95 ≤2000ms |
| COND-PER-013 | — | UNCOVERED | Chưa có TC latency API ngân sách |
| COND-PER-014 | — | UNCOVERED | Chưa có TC latency API định kỳ |
| COND-PER-015 | — | UNCOVERED | Chưa có TC latency API mục tiêu |
| COND-PER-016 | TC-PER-SYS-001 | PARTIAL | Ghi lỗi nhưng expected chưa nêu ngưỡng 1% |
| COND-PER-017 | TC-PER-TXN-002, TC-PER-SYS-001 | FULL | Đối soát số lượng giao dịch thành công |
| COND-PER-018 | TC-PER-TXN-002 | FULL | ID duy nhất và số lượng khớp |
| COND-PER-019 | TC-PER-TXN-002 | FULL | Expected số dư tăng đúng tổng ghi thành công; chưa đủ evidence thực thi |


## Đối soát thiết kế ST phi chức năng REL/USA/COM — 29/12/2026

Đối chiếu nội dung điều kiện với thao tác và expected trong [danh mục ST](11b-system-test-cases.md). Chỉ đánh giá mức ST cho các dòng này; không suy ra UT/IT hoặc kết quả thực thi. Các điều kiện khác tiếp tục rà soát ở bộ TC chức năng và FE/BE.

| Condition | TC | Bao phủ thiết kế ST | Căn cứ |
|---|---|---|---|
| COND-REL-001 | TC-ST-REL-001 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-002 | TC-ST-REL-002 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-003 | TC-ST-REL-003 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-004 | TC-ST-REL-003 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-012 | TC-ST-REL-004 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-013 | TC-ST-REL-005 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-014 | TC-ST-REL-006 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-015 | TC-ST-REL-007 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-016 | TC-ST-REL-008 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-REL-020 | TC-ST-REL-009 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-USA-013 | TC-ST-USA-001 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-USA-015 | TC-ST-USA-002 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-USA-017 | TC-ST-USA-003 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-USA-018 | TC-ST-USA-004 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-USA-020 | TC-ST-USA-005 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-USA-021 | TC-ST-USA-006 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-USA-024 | TC-ST-USA-007 | PARTIAL | Expected chưa nêu đủ tiêu chí hiển thị/nhất quán |
| COND-USA-012 | TC-ST-USA-001 | PARTIAL | Expected chưa nêu đủ tiêu chí hiển thị/nhất quán |
| COND-USA-014 | TC-ST-USA-002 | PARTIAL | Expected chưa nêu đủ tiêu chí hiển thị/nhất quán |
| COND-COM-001 | TC-ST-COM-001 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-002 | TC-ST-COM-002 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-003 | TC-ST-COM-003 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-004 | TC-ST-COM-004 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-005 | TC-ST-COM-005 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-014 | TC-ST-COM-006 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-015 | TC-ST-COM-007 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-016 | TC-ST-COM-008 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-017 | TC-ST-COM-009 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-COM-018 | TC-ST-COM-010 | FULL | Thao tác và expected ST trực tiếp kiểm tra điều kiện |
| COND-USA-022 | TC-ST-REL-002 | FULL | Expected UI thông báo chưa xác định |
| COND-USA-023 | TC-ST-REL-002, TC-ST-REL-003 | FULL | Hướng dẫn đối chiếu trước gửi lại |


## Rà soát minh chứng khả năng bảo trì MAI — 29/12/2026

Các điều kiện MAI dưới đây cần kiểm tra tài liệu/cấu hình hoặc tái lập thực nghiệm. Chưa tìm được TC có ID tương ứng trong lượt này; không tạo ID giả. Cột trạng thái là mức bằng chứng tài liệu, không phải verdict TC hoặc FULL/PARTIAL thiết kế. OBSERVED là quan sát được trong tài liệu tổng kết, chưa xác minh raw artifact; DOCUMENTED là mô tả cấu hình; PARTIAL là thiếu một phần bằng chứng; UNVERIFIED là chưa xác minh. Giữ tất cả trong mẫu số điều kiện.

| Condition | TC | Minh chứng | Nguồn | Giới hạn |
|---|---|---|---|---|
| COND-MAI-001 | — | OBSERVED | [Tài liệu](10b-test-baselines.md) | SHA BL-02/03 ghi rõ; một số ST local thiếu SHA |
| COND-MAI-002 | — | PARTIAL | [Tài liệu](10-test-plan.md) | APK 1.0.0 versionCode 1; chưa đối soát từng run |
| COND-MAI-003 | — | OBSERVED | [Tài liệu](15-regression-testing.md) | Môi trường hồi quy ghi rõ |
| COND-MAI-004 | — | OBSERVED | [Tài liệu](15-regression-testing.md) | 15 TC chạy trước/sau; không chứng minh toàn bộ suite |
| COND-MAI-005 | — | OBSERVED | [Tài liệu](15-regression-testing.md) | Có chỉ mục XML/log/artifact |
| COND-MAI-006 | — | OBSERVED | [Tài liệu](15-regression-testing.md) | Run gắn baseline |
| COND-MAI-007 | — | DOCUMENTED | [Tài liệu](10-test-plan.md) | workflow_dispatch được mô tả; chưa kiểm tra event run |
| COND-MAI-008 | — | DOCUMENTED | [Tài liệu](10-test-plan.md) | push trigger được mô tả |
| COND-MAI-009 | — | DOCUMENTED | [Tài liệu](10-test-plan.md) | pull_request trigger được mô tả |
| COND-MAI-010 | — | PARTIAL | [Tài liệu](15-regression-testing.md) | Có 3 failures; chưa kiểm tra conclusion của job trực tiếp |
| COND-MAI-011 | — | PARTIAL | [Tài liệu](15-regression-testing.md) | Composer/Flutter lockfile được mô tả; chưa kiểm tra lệnh thực tế |
| COND-MAI-012 | — | PARTIAL | [Tài liệu](15-regression-testing.md) | PHP/PostgreSQL rõ; Flutter version chưa đủ |
| COND-MAI-013 | — | OBSERVED | [Tài liệu](15-regression-testing.md) | Migration test DB thành công theo log tóm tắt |
| COND-MAI-014 | — | OBSERVED | [Tài liệu](15-regression-testing.md) | DB độc lập, APP_ENV testing trong đợt hồi quy |
| COND-MAI-015 | — | DOCUMENTED | [Tài liệu](10-test-plan.md) | Pint trong CI gốc; chưa kiểm tra log riêng |
| COND-MAI-016 | — | UNVERIFIED | [Tài liệu](10-test-plan.md) | CI gốc không có job Flutter; cần kiểm tra nhánh FE |
| COND-MAI-017 | — | DOCUMENTED | [Tài liệu](10-test-plan.md) | CI gốc mô tả build Docker và thành công; chưa kiểm tra log build |
| COND-MAI-018 | — | PARTIAL | [Tài liệu](15-regression-testing.md) | Hai lần chạy khác SHA; chưa chứng minh lặp cùng SHA |
| COND-MAI-019 | — | OBSERVED | [Tài liệu](15-regression-testing.md) | Run ID, SHA, kết quả; cần đối chiếu timestamp artifact |
| COND-MAI-020 | — | DOCUMENTED | [Tài liệu](10-test-plan.md) | Workflow không deploy theo tài liệu; chưa kiểm tra YAML trực tiếp |


## Đồng bộ liên kết ST dự kiến còn thiếu — 29/12/2026

Nguồn [RTM ST riêng](11b-system-test-cases.md). Giữ nguyên trạng thái dự kiến, không tính FULL hoặc PASS nếu chưa kiểm chứng expected/assertion.

| Condition | TC | Trạng thái nguồn |
|---|---|---|
| COND-TXN-124 | TC-ST-TXN-034 | Dự kiến; cần xác nhận assertion |
| COND-TXN-125 | TC-ST-TXN-035 | Dự kiến; cần xác nhận assertion |
| COND-TXN-126 | TC-ST-TXN-036 | Dự kiến; cần xác nhận assertion |
| COND-TXN-127 | TC-ST-TXN-036 | Dự kiến; cần xác nhận assertion |
| COND-TXN-128 | TC-ST-TXN-037 | Dự kiến; cần xác nhận assertion |
| COND-TXN-129 | TC-ST-TXN-038 | Dự kiến; cần xác nhận assertion |
| COND-TXN-187 | TC-ST-TXN-039 | Dự kiến; cần xác nhận assertion |
| COND-SAV-116 | TC-ST-SAV-033 | Dự kiến; cần xác nhận assertion |
| COND-SAV-117 | TC-ST-SAV-033 | Dự kiến; cần xác nhận assertion |
| COND-SAV-118 | TC-ST-SAV-033 | Dự kiến; cần xác nhận assertion |
| COND-RPT-064 | TC-ST-RPT-015 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-066 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-067 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-068 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-069 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-070 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-071 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-072 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-073 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-074 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-075 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-106 | TC-ST-RPT-023 | Dự kiến; cần xác nhận assertion |
| COND-RPT-108 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-109 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-USA-001 | TC-ST-REL-004 | Dự kiến; cần xác nhận assertion |
| COND-USA-002 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-USA-003 | TC-ST-REL-007 | Dự kiến; cần xác nhận assertion |
| COND-USA-004 | TC-ST-AUT-010 | Dự kiến; cần xác nhận assertion |
| COND-USA-005 | TC-ST-TXN-017 | Dự kiến; cần xác nhận assertion |
| COND-USA-006 | TC-ST-TXN-029 | Dự kiến; cần xác nhận assertion |
| COND-USA-007 | TC-ST-RPT-003 | Dự kiến; cần xác nhận assertion |
| COND-USA-008 | TC-ST-REC-009 | Dự kiến; cần xác nhận assertion |
| COND-USA-009 | TC-ST-REL-009 | Dự kiến; cần xác nhận assertion |
| COND-USA-010 | TC-ST-TXN-015 | Dự kiến; cần xác nhận assertion |
| COND-USA-011 | TC-ST-TXN-018 | Dự kiến; cần xác nhận assertion |
| COND-USA-016 | TC-ST-TXN-033 | Dự kiến; cần xác nhận assertion |
| COND-USA-019 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-COM-006 | TC-ST-COM-001, TC-ST-COM-002, TC-ST-COM-003, TC-ST-COM-004 | Dự kiến; cần xác nhận assertion |


## Danh sách điều kiện còn thiếu liên kết xác nhận — 29/12/2026

Đây là kết quả rà soát sơ bộ phần còn lại: PARTIAL khi có oracle trực tiếp cho một phần; REVIEW_REQUIRED khi chưa tìm được TC đủ căn cứ trong các bảng đã đọc. REVIEW_REQUIRED không đồng nghĩa UNCOVERED cuối cùng; giữ trong mẫu số và không tính FULL. Không tự tạo TC hoặc verdict. Cần tiếp tục kiểm tra script và các tài liệu riêng.

| Condition | TC | Trạng thái | Nội dung điều kiện | Căn cứ / việc còn thiếu |
|---|---|---|---|---|
| COND-TXN-107 | — | REVIEW_REQUIRED | Ảnh chọn thư viện: JPEG — chấp nhận | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-108 | — | REVIEW_REQUIRED | Ảnh chọn thư viện: PNG — chấp nhận | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-111 | — | REVIEW_REQUIRED | Kích thước sau xử lý: 999999 byte — chấp nhận | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-112 | — | REVIEW_REQUIRED | Kích thước sau xử lý: 1000000 byte — chấp nhận | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-114 | — | REVIEW_REQUIRED | Số pixel: 12000000 — chấp nhận | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-123 | — | REVIEW_REQUIRED | Lỗi AI không thay đổi dữ liệu | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-166 | — | REVIEW_REQUIRED | Không nhầm phí, số dư, giảm giá với số tiền giao dịch | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-167 | — | REVIEW_REQUIRED | Số tiền mâu thuẫn: không tự chọn | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-168 | — | REVIEW_REQUIRED | Không điền số tiền thiếu căn cứ | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-169 | — | REVIEW_REQUIRED | Ngoại tệ không tự quy đổi VND | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-170 | — | REVIEW_REQUIRED | Ngày không hợp lệ không tự sửa | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-171 | — | REVIEW_REQUIRED | Chỉ có ngày không tự tạo giờ | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-173 | — | REVIEW_REQUIRED | Hướng dòng tiền thiếu căn cứ trả UNKNOWN | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-175 | — | REVIEW_REQUIRED | Danh mục trùng tên phân biệt theo key và ID | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-176 | — | REVIEW_REQUIRED | Không đề xuất danh mục sai loại | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-177 | — | REVIEW_REQUIRED | Tổ tiên INACTIVE không đề xuất | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-178 | — | REVIEW_REQUIRED | Danh mục thay đổi hoặc xóa trong lúc phân tích được kiểm tra lại | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-179 | — | REVIEW_REQUIRED | Danh mục rỗng vẫn trả trường có căn cứ | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-180 | — | REVIEW_REQUIRED | Phân loại ngữ nghĩa không cần khớp nguyên văn tên | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-184 | — | REVIEW_REQUIRED | OCR thất bại không gọi Gemini | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-185 | — | REVIEW_REQUIRED | Gemini lỗi tạm thời trả trường đáng tin cậy nếu có | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-TXN-186 | — | REVIEW_REQUIRED | Phản hồi AI sai cấu trúc bị từ chối | Chưa xác định fixture và oracle riêng cho biến thể ảnh/AI này; 11 mẫu AI không tự chứng minh điều kiện |
| COND-BUD-023 | — | REVIEW_REQUIRED | Kỳ bao phủ kỳ khác bị từ chối | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-025 | — | REVIEW_REQUIRED | Giao một phần cuối bị từ chối | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-096 | — | REVIEW_REQUIRED | Kỳ qua năm | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-103 | — | REVIEW_REQUIRED | Phân bổ bằng hạn mức không vượt | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-122 | — | REVIEW_REQUIRED | page: -1 — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-123 | — | REVIEW_REQUIRED | page: 1.5 — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-124 | — | REVIEW_REQUIRED | page: abc — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-126 | — | REVIEW_REQUIRED | per_page: 1 — chấp nhận | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-127 | — | REVIEW_REQUIRED | per_page: 50 — chấp nhận | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-129 | — | REVIEW_REQUIRED | per_page: 0 — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-130 | — | REVIEW_REQUIRED | per_page: -1 — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-132 | — | REVIEW_REQUIRED | per_page: 1.5 — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-BUD-133 | — | REVIEW_REQUIRED | per_page: abc — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-024 | — | REVIEW_REQUIRED | Mô tả: mảng — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-052 | — | REVIEW_REQUIRED | Ghi chú tích lũy: mảng — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-111 | — | REVIEW_REQUIRED | Đánh giá có xét thu nhập dự kiến | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-112 | — | REVIEW_REQUIRED | Đánh giá có xét chi phí định kỳ | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-155 | — | REVIEW_REQUIRED | Ghi chú chi hoàn thành: mảng — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-159 | — | REVIEW_REQUIRED | page: -1 — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-161 | — | REVIEW_REQUIRED | page: abc — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-164 | — | REVIEW_REQUIRED | per_page: 50 — chấp nhận | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-167 | — | REVIEW_REQUIRED | per_page: -1 — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-SAV-170 | — | REVIEW_REQUIRED | per_page: abc — từ chối, không đổi dữ liệu | Chưa xác định TC cùng module có dữ liệu và expected đúng biến thể; không dùng TC module khác thay thế |
| COND-RPT-035 | — | REVIEW_REQUIRED | Tuần thứ Hai đến Chủ nhật | Chưa xác định oracle đúng ranh giới lịch này trong bảng thiết kế RPT |
| COND-RPT-036 | — | REVIEW_REQUIRED | Tháng 28 ngày | Chưa xác định oracle đúng ranh giới lịch này trong bảng thiết kế RPT |
| COND-RPT-038 | — | REVIEW_REQUIRED | Tháng 30 ngày | Chưa xác định oracle đúng ranh giới lịch này trong bảng thiết kế RPT |
| COND-RPT-039 | — | REVIEW_REQUIRED | Tháng 31 ngày | Chưa xác định oracle đúng ranh giới lịch này trong bảng thiết kế RPT |
| COND-REL-005 | — | REVIEW_REQUIRED | Sau tạo giao dịch đối chiếu số dư ngân sách mục tiêu báo cáo | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-REL-006 | — | REVIEW_REQUIRED | Sau sửa giao dịch đối chiếu các chỉ tiêu liên quan | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-REL-007 | — | REVIEW_REQUIRED | Sau hủy giao dịch đối chiếu các chỉ tiêu liên quan | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-REL-008 | — | REVIEW_REQUIRED | Hai giao dịch chi tiêu đồng thời vượt tổng số dư không được cùng thành công | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-REL-009 | — | REVIEW_REQUIRED | Hai giao dịch chuyển tiền đồng thời không làm sai số dư nguồn và đích | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-REL-010 | — | REVIEW_REQUIRED | Ghi nhận giao dịch đồng thời với đóng góp tiết kiệm không làm sai dữ liệu tài chính | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-REL-011 | TC-PER-TXN-002 | PARTIAL | Các giao dịch đồng thời hợp lệ không làm mất bản ghi | Đối soát ghi đồng thời INCOME; chưa bao quát loại giao dịch khác |
| COND-REL-017 | — | REVIEW_REQUIRED | Scheduler lỗi giữa quá trình xử lý nhiều người dùng, chạy lại sinh đủ kỳ và không trùng | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-REL-018 | — | REVIEW_REQUIRED | Hai lượt scheduler chạy đồng thời không sinh kỳ trùng | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-REL-019 | — | REVIEW_REQUIRED | Cộng trừ nhiều khoản tiền thập phân không tích lũy sai số | Chưa xác định kịch bản đồng thời/khôi phục/đối soát đầy đủ theo điều kiện |
| COND-COM-007 | TC-IT-AUT-084, TC-IT-TXN-250, TC-IT-TXN-274 | PARTIAL | Flutter gửi đúng hợp đồng request | Có oracle payload/query cụ thể; chưa bao quát hợp đồng REST |
| COND-COM-008 | — | REVIEW_REQUIRED | Flutter nhận response hợp lệ | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-009 | TC-UT-AUT-015 | PARTIAL | Flutter xử lý response sai cấu trúc | Thiếu token bị FormatException; chưa bao quát cấu trúc sai khác |
| COND-COM-010 | — | REVIEW_REQUIRED | Flutter xử lý lỗi HTTP | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-011 | — | REVIEW_REQUIRED | Flutter xử lý trường sai kiểu | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-012 | — | REVIEW_REQUIRED | APK có minSdk đúng yêu cầu | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-013 | — | REVIEW_REQUIRED | APK có targetSdk đúng yêu cầu | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-019 | — | REVIEW_REQUIRED | Flutter xử lý đúng trường nullable theo hợp đồng API | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-020 | — | REVIEW_REQUIRED | Flutter xử lý đúng giá trị enum theo hợp đồng API | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-021 | — | REVIEW_REQUIRED | Flutter xử lý đúng cấu trúc phân trang | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-022 | — | REVIEW_REQUIRED | Flutter và Laravel tương thích khi kết nối API thực tế | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-023 | — | REVIEW_REQUIRED | Parse số tiền lớn và số thập phân không mất độ chính xác | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-024 | TC-IT-TXN-274 | PARTIAL | Chuyển đổi ngày giao dịch đúng múi giờ nghiệp vụ | Có oracle chuyển ranh giới ngày lọc TXN sang UTC; chưa chứng minh mọi thao tác ngày nghiệp vụ |
| COND-COM-025 | — | REVIEW_REQUIRED | Payload tạo mới không chứa trường bị cấm | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |
| COND-COM-026 | TC-UT-TXN-001, TC-IT-AUT-104, TC-IT-TXN-262 | PARTIAL | Payload cập nhật chỉ chứa trường được phép thay đổi | Kiểm tra payload cập nhật TXN/profile; chưa bao quát mọi endpoint |
| COND-COM-027 | — | REVIEW_REQUIRED | Xác định chính xác ranh giới ngày, tuần, tháng, năm của kỳ báo cáo | Cần kiểm tra TC FE hoặc cấu hình APK tương ứng; chưa xác định oracle đầy đủ |

## Đồng bộ thiết kế bổ sung 29/12/2026

Các liên kết dưới đây là thiết kế mới, NOT RUN, chưa có script; chưa xác nhận FULL theo từng mức. Thay thế trạng thái REVIEW_REQUIRED về thiếu liên kết, không thay đổi kết quả lịch sử.

| Condition | TC | Design | Execution | Source |
|---|---|---|---|---|
| COND-SAV-111 | — | UNCOVERED | NOT RUN | NOT_IMPLEMENTED: BR-SAV-19 chưa xét thu nhập dự kiến |
| COND-SAV-112 | — | UNCOVERED | NOT RUN | NOT_IMPLEMENTED: BR-SAV-19 chưa xét chi phí định kỳ |

## Đối soát yêu cầu chưa có Condition — 29/12/2026

11 FR được 05-requirements.md ghi Chưa thực hiện; 3 BR mở rộng phụ thuộc trực tiếp các FR ngân hàng tương ứng. Không tạo Condition giả, giữ trong mẫu số toàn bộ yêu cầu; không tính vào mẫu số phạm vi đã triển khai nếu phạm vi được xác nhận. Không có rủi ro riêng thiếu Condition trong danh sách 14 mục này.

| Requirement | Condition | Design | Scope | Lý do |
|---|---|---|---|---|
| BR-ACC-13 | — | UNCOVERED | NOT_IMPLEMENTED | Đồng bộ ngân hàng chưa triển khai; FR-ACC-09/10 |
| BR-TXN-21 | — | UNCOVERED | NOT_IMPLEMENTED | Đồng bộ và nhận diện giao dịch ngân hàng chưa triển khai; FR-TXN-18/19 |
| BR-TXN-22 | — | UNCOVERED | NOT_IMPLEMENTED | Bổ sung thông tin giao dịch đồng bộ chưa triển khai; FR-TXN-20 |
| FR-AUT-03 | — | UNCOVERED | NOT_IMPLEMENTED | Đăng ký Facebook |
| FR-AUT-04 | — | UNCOVERED | NOT_IMPLEMENTED | Đăng ký Apple ID |
| FR-AUT-07 | — | UNCOVERED | NOT_IMPLEMENTED | Đăng nhập Facebook |
| FR-AUT-08 | — | UNCOVERED | NOT_IMPLEMENTED | Đăng nhập Apple ID |
| FR-ACC-09 | — | UNCOVERED | NOT_IMPLEMENTED | Kết nối ngân hàng |
| FR-ACC-10 | — | UNCOVERED | NOT_IMPLEMENTED | Đồng bộ số dư ngân hàng |
| FR-TXN-18 | — | UNCOVERED | NOT_IMPLEMENTED | Đồng bộ giao dịch ngân hàng |
| FR-TXN-19 | — | UNCOVERED | NOT_IMPLEMENTED | Nhận diện giao dịch đồng bộ |
| FR-TXN-20 | — | UNCOVERED | NOT_IMPLEMENTED | Bổ sung thông tin giao dịch đồng bộ |
| FR-BUD-02 | — | UNCOVERED | NOT_IMPLEMENTED | Ngân sách theo danh mục |
| FR-RPT-07 | — | UNCOVERED | NOT_IMPLEMENTED | Biểu đồ biến động số dư theo thời gian |

## Kiểm tra tồn tại mã TC đích — 29/12/2026

Đối chiếu danh mục chính thức: 1.411 mã TC đích duy nhất trong RTM, tất cả tìm thấy trong danh mục lịch sử. Không tính 97 đề xuất lưu trữ. Kiểm tra tồn tại mã không đồng nghĩa xác nhận oracle hoặc thực thi.

## Phạm vi RTM chính thức — 29/12/2026

Theo quyết định nhóm, không bổ sung TC mới trong đợt rà soát. 97 đề xuất trong 11i được lưu tham khảo, loại khỏi bộ TC chính thức và mọi thống kê. Các điều kiện dưới đây chưa có liên kết TC lịch sử xác nhận; tiếp tục đối chiếu bộ hiện có, không mặc định đã bao phủ.

| Condition | TC | Status | Priority | Lý do |
|---|---|---|---|---|
| COND-BUD-122 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-123 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-124 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-126 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-127 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-129 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-130 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-132 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-133 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-SAV-159 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể validation/phân trang chưa có TC đúng dữ liệu |
| COND-SAV-161 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể validation/phân trang chưa có TC đúng dữ liệu |
| COND-SAV-164 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể validation/phân trang chưa có TC đúng dữ liệu |
| COND-SAV-167 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể validation/phân trang chưa có TC đúng dữ liệu |
| COND-SAV-170 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể validation/phân trang chưa có TC đúng dữ liệu |
| COND-BUD-023 | TC-IT-BUD-028, TC-IT-BUD-029 | PARTIAL | P2 | Cùng quy tắc overlap nhưng không có kỳ bao phủ |
| COND-BUD-025 | TC-IT-BUD-029, TC-IT-BUD-030 | PARTIAL | P2 | Overlap đầu và chạm cuối; thiếu giao phần cuối |
| COND-BUD-096 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-BUD-103 | — | UNCOVERED_NO_CONFIRMED_TC | P3 | Biến thể biên hoặc phân trang chưa có TC đúng dữ liệu; không suy từ endpoint khác |
| COND-SAV-024 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể validation/phân trang chưa có TC đúng dữ liệu |
| COND-SAV-052 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể validation/phân trang chưa có TC đúng dữ liệu |
| COND-SAV-155 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Biến thể validation/phân trang chưa có TC đúng dữ liệu |
| COND-RPT-035 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận đúng kỳ lịch cụ thể |
| COND-RPT-036 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận đúng kỳ lịch cụ thể |
| COND-RPT-038 | TC-IT-RPT-061 | FULL_IT_DESIGN | P2 | 01–30/10; 30 điểm ngày, NOT RUN |
| COND-RPT-039 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận đúng kỳ lịch cụ thể |
| COND-TXN-107 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-108 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-111 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-112 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-114 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-123 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-166 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-167 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-168 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-169 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-170 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-171 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-173 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-175 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-176 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-177 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-178 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-179 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-180 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-184 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-185 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-TXN-186 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận oracle đúng biến thể ảnh/AI; giữ giới hạn kiểm thử lịch sử |
| COND-PER-001 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-PER-003 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-PER-004 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-PER-007 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-PER-008 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-PER-009 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-PER-013 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-PER-014 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-PER-015 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa đo đúng endpoint hoặc thời gian UI đầu cuối |
| COND-REL-005 | TC-ST-TXN-009, TC-IT-BUD-069 | PARTIAL | P1 | Có số dư, ngân sách, báo cáo; thiếu mục tiêu |
| COND-REL-006 | TC-ST-TXN-009, TC-IT-BUD-069 | PARTIAL | P1 | Có sửa và đối chiếu số dư, ngân sách, báo cáo; thiếu mục tiêu |
| COND-REL-007 | TC-IT-BUD-069 | PARTIAL | P1 | Hủy và kiểm tra spent; thiếu đối chiếu đầy đủ liên module |
| COND-REL-008 | — | UNCOVERED_NO_CONFIRMED_TC | P1 | Chưa xác nhận kịch bản đồng thời/đối soát tương ứng |
| COND-REL-009 | — | UNCOVERED_NO_CONFIRMED_TC | P1 | Chưa xác nhận kịch bản đồng thời/đối soát tương ứng |
| COND-REL-010 | — | UNCOVERED_NO_CONFIRMED_TC | P1 | Chưa xác nhận kịch bản đồng thời/đối soát tương ứng |
| COND-REL-017 | — | UNCOVERED_NO_CONFIRMED_TC | P1 | Chưa xác nhận kịch bản đồng thời/đối soát tương ứng |
| COND-REL-018 | — | UNCOVERED_NO_CONFIRMED_TC | P1 | Chưa xác nhận kịch bản đồng thời/đối soát tương ứng |
| COND-REL-019 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận kịch bản đồng thời/đối soát tương ứng |
| COND-COM-008 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận hợp đồng hoặc cấu hình cụ thể |
| COND-COM-010 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận hợp đồng hoặc cấu hình cụ thể |
| COND-COM-011 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận hợp đồng hoặc cấu hình cụ thể |
| COND-COM-012 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận hợp đồng hoặc cấu hình cụ thể |
| COND-COM-013 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận hợp đồng hoặc cấu hình cụ thể |
| COND-COM-019 | TC-UT-SAV-005 | PARTIAL | P2 | deadline null; chưa đủ trường nullable |
| COND-COM-020 | TC-UT-BUD-021 | PARTIAL | P2 | Enum status DELETED bị từ chối; chưa đủ các enum |
| COND-COM-021 | TC-IT-TXN-274, TC-IT-BUD-157 | PARTIAL | P2 | Query phân trang và dedup; chưa đủ metadata |
| COND-COM-022 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận hợp đồng hoặc cấu hình cụ thể |
| COND-COM-023 | TC-UT-SAV-001 | PARTIAL | P2 | Parse giá trị tiền lớn chính xác; chưa đủ biến thể |
| COND-COM-025 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận hợp đồng hoặc cấu hình cụ thể |
| COND-COM-027 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Chưa xác nhận hợp đồng hoặc cấu hình cụ thể |
| COND-MAI-001 | — | UNCOVERED_NO_CONFIRMED_TC | P3 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-002 | — | UNCOVERED_NO_CONFIRMED_TC | P3 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-003 | — | UNCOVERED_NO_CONFIRMED_TC | P3 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-004 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-005 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-006 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-007 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-008 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-009 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-010 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-011 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-012 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-013 | — | UNCOVERED_NO_CONFIRMED_TC | P1 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-014 | — | UNCOVERED_NO_CONFIRMED_TC | P1 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-015 | — | UNCOVERED_NO_CONFIRMED_TC | P3 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-016 | — | UNCOVERED_NO_CONFIRMED_TC | P3 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-017 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-018 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-019 | — | UNCOVERED_NO_CONFIRMED_TC | P2 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |
| COND-MAI-020 | — | UNCOVERED_NO_CONFIRMED_TC | P1 | Đánh giá bằng tài liệu/cấu hình/minh chứng riêng; chưa có TC chính thức |

## Số liệu cấu trúc RTM chính thức — 29/12/2026

Danh mục lịch sử: 1.878 mã duy nhất (182 UT, 1.440 IT, 194 ST theo mã; 54 SEC và 8 PER chưa phân mức theo nội dung). 1.411 mã có liên kết Condition trong RTM trung tâm; 467 chưa có liên kết theo phép trích xuất này. Không cộng Postman, regression hoặc retesting như TC mới.

| Mức | Condition yêu cầu mức | Có liên kết cùng mức theo mã | Chưa có liên kết cùng mức |
|---|---:|---:|---:|
| UT | 121 | 83 | 38 |
| IT | 1393 | 1228 | 165 |
| ST | 358 | 79 | 279 |

| Loại yêu cầu | Tổng ID danh mục | Có Condition | Có TC |
|---|---:|---:|---:|
| FR | 105 | 94 | 94 |
| NFR | 50 | 50 | 41 |
| BR | 158 | 155 | 151 |
| DC | 97 | 97 | 97 |

Tổng Condition: 1512; có liên kết: 1423; chưa có: 89. Các số liệu trên là độ truy vết cấu trúc, không phải FULL thiết kế hay PASS thực thi. Chưa đủ dữ liệu chuẩn hóa để xác nhận tỷ lệ FULL hoặc thực thi theo mức; không suy diễn từ mã TC hay kết quả tổng hợp.

## Quy ước chốt mẫu số và giới hạn báo cáo 2.8

Đếm mã duy nhất ở bảng danh mục chi tiết 05-requirements, 03-business-rules, 04-data-constraints: 105 FR + 50 NFR + 158 BR + 97 DC = 410. Số 347 trong đoạn tổng hợp 05 là số cũ, không dùng làm mẫu số RTM. Không thay đổi yêu cầu gốc. 383/410 mã có ít nhất một liên kết TC (93,41%); 27 chưa có liên kết. Đây là tỷ lệ truy vết, không phải bao phủ đầy đủ. Các yêu cầu chưa triển khai vẫn nằm trong mẫu số.

Không công bố tỷ lệ FULL/PARTIAL hoặc thực thi theo mức khi chưa có đối soát oracle và minh chứng từng cặp. Các kết quả V1/V2/V2.1 lịch sử giữ nguyên. Không suy PASS từ liên kết. Số liệu cấu trúc ở mục ngay trên là số liệu chính thức cho phạm vi rà soát liên kết; 97 đề xuất 11i không thuộc phạm vi.

## Đối soát ngược thiết kế lịch sử — đợt 2.8

Mức IT tại biên API/DB; SEC giữ loại bảo mật. FULL chỉ áp dụng nội dung Condition tại IT, không suy kết quả thực thi. Google mock và endpoint có điều kiện giữ PARTIAL.

| Condition | TC | Mức | Thiết kế | Căn cứ | Nguồn |
|---|---|---|---|---|---|
| COND-AUT-005 | TC-IT-AUT-074 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-test-cases.md:113 |
| COND-AUT-031 | TC-SEC-001 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:74 |
| COND-AUT-036 | TC-SEC-001 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:74 |
| COND-ACC-084 | TC-SEC-002 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:75 |
| COND-TXN-156 | TC-SEC-002 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:75 |
| COND-RPT-093 | TC-SEC-002 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:75 |
| COND-ACC-085 | TC-SEC-003 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:76 |
| COND-TXN-157 | TC-SEC-003 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:76 |
| COND-RPT-094 | TC-SEC-003 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:76 |
| COND-AUT-032 | TC-SEC-005 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:78 |
| COND-AUT-051 | TC-SEC-007 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:80 |
| COND-AUT-052 | TC-SEC-007 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:80 |
| COND-ACC-086 | TC-SEC-007 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:80 |
| COND-CAT-044 | TC-SEC-009 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:82 |
| COND-TXN-085 | TC-SEC-010 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:83 |
| COND-TXN-086 | TC-SEC-019 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:97 |
| COND-TXN-087 | TC-SEC-020 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:98 |
| COND-TXN-022 | TC-SEC-021 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:99 |
| COND-TXN-034 | TC-SEC-022 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:100 |
| COND-TXN-041 | TC-SEC-023 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:101 |
| COND-BUD-111 | TC-SEC-024 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:102 |
| COND-BUD-148 | TC-SEC-025 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:103 |
| COND-BUD-149 | TC-SEC-025 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:103 |
| COND-SAV-085 | TC-SEC-026 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:104 |
| COND-SAV-076 | TC-SEC-026 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:104 |
| COND-REC-076 | TC-SEC-028 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:106 |
| COND-REC-077 | TC-SEC-028 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:106 |
| COND-RPT-015 | TC-SEC-030 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:108 |
| COND-ACC-048 | TC-SEC-030 | IT | PARTIAL | Mock verifier hoặc endpoint có điều kiện; chưa đủ phạm vi | 11-sec-test-cases.md:108 |
| COND-TXN-147 | TC-SEC-031 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:109 |
| COND-TXN-148 | TC-SEC-031 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:109 |
| COND-TXN-150 | TC-SEC-031 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:109 |
| COND-TXN-151 | TC-SEC-031 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:109 |
| COND-TXN-011 | TC-SEC-032 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:110 |
| COND-TXN-012 | TC-SEC-032 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:110 |
| COND-TXN-013 | TC-SEC-032 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:110 |
| COND-TXN-015 | TC-SEC-032 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:110 |
| COND-AUT-043 | TC-SEC-038 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:116 |
| COND-AUT-027 | TC-SEC-041 | IT | PARTIAL | Mock verifier hoặc endpoint có điều kiện; chưa đủ phạm vi | 11-sec-test-cases.md:124 |
| COND-SEC-021 | TC-SEC-046 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:129 |
| COND-SEC-022 | TC-SEC-047 | IT | FULL | Dữ liệu, thao tác và expected khớp điều kiện | 11-sec-test-cases.md:130 |

## Đối soát Frontend AUT — truy vết ngược

Các liên kết dưới đây xác nhận phần FE; PARTIAL là đánh giá đóng góp của TC, không hạ trạng thái tổng hợp của bộ TC. TC-UT-AUT-031 không liên kết COND-AUT-037 vì dữ liệu tên rỗng; TC-IT-AUT-100 không liên kết COND-AUT-049 vì không đăng nhập lại.

| Condition | TC | Mức | Đóng góp | Căn cứ (11b-frontend-test-cases.md) |
|---|---|---|---|---|
| COND-AUT-031 | TC-UT-AUT-013 | UT | PARTIAL | Payload chuẩn hóa, chưa tạo phiên |
| COND-AUT-001 | TC-UT-AUT-014 | UT | PARTIAL | Payload chuẩn hóa, chưa kiểm tra DB hoặc email trùng |
| COND-AUT-004 | TC-UT-AUT-014 | UT | PARTIAL | Payload chuẩn hóa, chưa kiểm tra DB hoặc email trùng |
| COND-AUT-002 | TC-UT-AUT-021 | UT | PARTIAL | Mapping lỗi email từ repository giả lập |
| COND-AUT-009 | TC-UT-AUT-023 | UT | PARTIAL | Chặn submit tên rỗng |
| COND-AUT-015 | TC-UT-AUT-024 | UT | PARTIAL | Chặn submit email sai |
| COND-AUT-020 | TC-UT-AUT-025 | UT | PARTIAL | Chặn submit mật khẩu 7 ký tự |
| COND-AUT-017 | TC-UT-AUT-026 | UT | PARTIAL | Chấp nhận biên 8 ký tự tại form |
| COND-AUT-023 | TC-UT-AUT-027 | UT | PARTIAL | Chặn submit confirmation sai |
| COND-AUT-034 | TC-UT-AUT-029 | UT | PARTIAL | Chặn submit mật khẩu thiếu |
| COND-AUT-038 | TC-UT-AUT-032 | UT | PARTIAL | Email không chỉnh sửa trên UI |
| COND-AUT-042 | TC-UT-AUT-033 | UT | PARTIAL | Chặn mutation khi thiếu mật khẩu hiện tại |
| COND-AUT-046 | TC-UT-AUT-034 | UT | PARTIAL | Chặn mật khẩu mới 7 ký tự |
| COND-AUT-036 | TC-UT-AUT-037 | UT | PARTIAL | Hiển thị hồ sơ từ provider giả lập |
| COND-AUT-002 | TC-IT-AUT-085 | IT | PARTIAL | Mapping HTTP 422, không tạo phiên |
| COND-AUT-031 | TC-IT-AUT-086 | IT | PARTIAL | Lưu token và điều hướng với HTTP giả lập |
| COND-AUT-032 | TC-IT-AUT-087 | IT | PARTIAL | HTTP 401 giả lập, không tạo phiên |
| COND-AUT-052 | TC-IT-AUT-093 | IT | PARTIAL | Xử lý 401 và xóa token, không xác minh thu hồi server |
| COND-AUT-051 | TC-IT-AUT-094 | IT | PARTIAL | Logout/login giả lập, kiểm tra cache và token |
| COND-AUT-053 | TC-IT-AUT-094 | IT | PARTIAL | Logout/login giả lập, kiểm tra cache và token |
| COND-AUT-025 | TC-IT-AUT-097 | IT | PARTIAL | Chỉ wiring, không xác minh Google thật |
| COND-AUT-026 | TC-IT-AUT-097 | IT | PARTIAL | Chỉ wiring, không xác minh Google thật |
| COND-AUT-037 | TC-IT-AUT-098 | IT | PARTIAL | PATCH/GET giả lập, tên mới và email giữ nguyên |
| COND-AUT-038 | TC-IT-AUT-098 | IT | PARTIAL | PATCH/GET giả lập, tên mới và email giữ nguyên |
| COND-AUT-041 | TC-IT-AUT-100 | IT | PARTIAL | PATCH giả lập, payload và phiên |
| COND-AUT-045 | TC-IT-AUT-100 | IT | PARTIAL | PATCH giả lập, payload và phiên |
| COND-AUT-043 | TC-IT-AUT-101 | IT | PARTIAL | Mapping 422, phiên giữ nguyên |
| COND-AUT-036 | TC-IT-AUT-102 | IT | PARTIAL | Parse hồ sơ từ envelope |
| COND-AUT-041 | TC-IT-AUT-105 | IT | PARTIAL | Chỉ payload đổi mật khẩu |
| COND-AUT-045 | TC-IT-AUT-105 | IT | PARTIAL | Chỉ payload đổi mật khẩu |

## Đối soát Frontend ACC/CAT — truy vết ngược

Nguồn 11c-frontend-acc-risk-cases.md và 11d-frontend-cat-risk-cases.md. PARTIAL là đóng góp FE, không phải kết luận tổng hợp. Không liên kết ACC-013 với ACC-078 vì kiểm tra response cũ sau đổi filter, không kiểm tra trùng bản ghi; CAT-035 với CAT-025 vì sửa cha không phải tạo gốc; CAT-197 với CAT-039 vì DELETE 204 không kiểm tra lịch sử giao dịch.

| Condition | TC | Mức | Đóng góp | Căn cứ |
|---|---|---|---|---|
| COND-CAT-022 | TC-UT-CAT-034 | UT | PARTIAL | Payload need_type null |
| COND-CAT-042 | TC-UT-CAT-040 | UT | PARTIAL | Điều hướng cây ba cấp |
| COND-CAT-007 | TC-IT-CAT-182 | IT | PARTIAL | Chặn POST tên rỗng |
| COND-CAT-005 | TC-IT-CAT-183 | IT | PARTIAL | POST tên 100 ký tự |
| COND-CAT-008 | TC-IT-CAT-184 | IT | PARTIAL | Giới hạn input 101 ký tự |
| COND-CAT-011 | TC-IT-CAT-185 | IT | PARTIAL | POST EXPENSE WANT không cha |
| COND-CAT-021 | TC-IT-CAT-185 | IT | PARTIAL | POST EXPENSE WANT không cha |
| COND-CAT-025 | TC-IT-CAT-185 | IT | PARTIAL | POST EXPENSE WANT không cha |
| COND-CAT-010 | TC-IT-CAT-186 | IT | PARTIAL | POST INCOME không need_type |
| COND-CAT-035 | TC-IT-CAT-186 | IT | PARTIAL | POST INCOME không need_type |
| COND-CAT-037 | TC-IT-CAT-188 | IT | PARTIAL | Chỉ đổi icon, thiếu đổi tên; FAIL lịch sử |
| COND-CAT-032 | TC-IT-CAT-190 | IT | PARTIAL | POST cha cấp hai cùng type |
| COND-CAT-030 | TC-IT-CAT-191 | IT | PARTIAL | Loại bản thân và hậu duệ khỏi picker |
| COND-CAT-031 | TC-IT-CAT-191 | IT | PARTIAL | Loại bản thân và hậu duệ khỏi picker |
| COND-CAT-034 | TC-IT-CAT-191 | IT | PARTIAL | Loại bản thân và hậu duệ khỏi picker |
| COND-CAT-042 | TC-IT-CAT-192 | IT | PARTIAL | Picker và breadcrumb ba cấp |
| COND-CAT-040 | TC-IT-CAT-194 | IT | PARTIAL | Picker không chọn unavailable; consumer chưa xác minh |
| COND-CAT-043 | TC-IT-CAT-199 | IT | PARTIAL | Xử lý lỗi tải cha, thiếu oracle loại; FAIL lịch sử |
| COND-CAT-040 | TC-IT-CAT-202 | IT | PARTIAL | Hiển thị INACTIVE/unavailable, thiếu thử tạo giao dịch |

## Đối soát Frontend TXN/REC — truy vết ngược (lô 1)

Nguồn 11f-frontend-txn-risk-cases.md và 11c-rec-frontend-test-cases.md. Đóng góp FE không đồng nghĩa FULL. Không chấp nhận TXN-265/267 cho hoàn lại hiệu lực (không hủy thành công); REC-032/044/048/767 cho đúng chủ/lịch (không kiểm tra ownership); REC-036/037/038 chỉ OBSERVED; REC-047 không kiểm tra retry tạo trùng; REC-766 không kiểm tra owner; REC-768 không có biến thể đổi loại/danh mục. Các liên kết này cần tìm Condition phù hợp khác nếu có.

| Condition | TC | Mức | Đóng góp | Căn cứ |
|---|---|---|---|---|
| COND-TXN-060 | TC-UT-TXN-002 | UT | PARTIAL | PATCH note null |
| COND-TXN-064 | TC-UT-TXN-003 | UT | PARTIAL | PATCH location null |
| COND-TXN-001 | TC-IT-TXN-249 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-005 | TC-IT-TXN-251 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-044 | TC-IT-TXN-251 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-007 | TC-IT-TXN-252 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-011 | TC-IT-TXN-253 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-013 | TC-IT-TXN-254 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-014 | TC-IT-TXN-255 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-017 | TC-IT-TXN-256 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-030 | TC-IT-TXN-257 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-038 | TC-IT-TXN-258 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-035 | TC-IT-TXN-259 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-043 | TC-IT-TXN-260 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-023 | TC-IT-TXN-261 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-077 | TC-IT-TXN-266 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-075 | TC-IT-TXN-268 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-056 | TC-IT-TXN-269 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-084 | TC-IT-TXN-269 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-070 | TC-IT-TXN-271 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-077 | TC-IT-TXN-272 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-082 | TC-IT-TXN-273 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-099 | TC-IT-TXN-275 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-081 | TC-IT-TXN-276 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-TXN-010 | TC-IT-TXN-277 | IT | PARTIAL | Kiểm tra payload, validation hoặc state FE; không xác minh DB thật |
| COND-REC-048 | TC-UT-REC-031 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-075 | TC-UT-REC-031 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-011 | TC-UT-REC-033 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-034 | TC-UT-REC-033 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-004 | TC-UT-REC-034 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-016 | TC-UT-REC-035 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-040 | TC-UT-REC-039 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-021 | TC-UT-REC-040 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-027 | TC-UT-REC-041 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-025 | TC-UT-REC-042 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-066 | TC-UT-REC-043 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-101 | TC-UT-REC-045 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-053 | TC-UT-REC-046 | UT | PARTIAL | Kiểm tra model, form hoặc controller; không xác minh nghiệp vụ server |
| COND-REC-087 | TC-IT-REC-766 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-051 | TC-IT-REC-768 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-080 | TC-IT-REC-769 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-084 | TC-IT-REC-769 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-007 | TC-IT-REC-770 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-017 | TC-IT-REC-770 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-022 | TC-IT-REC-770 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-030 | TC-IT-REC-770 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-034 | TC-IT-REC-770 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-037 | TC-IT-REC-770 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-005 | TC-IT-REC-771 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-063 | TC-IT-REC-772 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |
| COND-REC-066 | TC-IT-REC-772 | IT | PARTIAL | Kiểm tra hợp đồng request/response giả lập; chưa xác minh DB |

## Đối soát Frontend BUD/SAV — truy vết ngược (lô 1)

Nguồn 11g-frontend-bud-test-cases.md và 11h-frontend-sav-test-cases.md. Đóng góp FE, không kết luận FULL. Không chấp nhận BUD-020/026/034 cho Condition gốc vì oracle khác; SAV-142 không xác minh giải phóng dư, SAV-144 không xác minh giải phóng toàn bộ. BUD-016/031/032 và SAV-133/138 (071) cần xác minh thêm fixture/oracle. NOT RUN không loại khỏi thiết kế.

| Condition | TC | Mức | Đóng góp | Căn cứ |
|---|---|---|---|---|
| COND-BUD-058 | TC-UT-BUD-017 | UT | PARTIAL | Giữ dấu âm và tỷ lệ vượt hạn mức |
| COND-BUD-094 | TC-UT-BUD-018 | UT | PARTIAL | Parse daily null, chưa xác minh thời điểm |
| COND-BUD-039 | TC-UT-BUD-024 | UT | PARTIAL | Bỏ threshold và spent_amount trong payload |
| COND-BUD-067 | TC-UT-BUD-024 | UT | PARTIAL | Bỏ threshold và spent_amount trong payload |
| COND-BUD-013 | TC-UT-BUD-028 | UT | PARTIAL | Serialize ngày nhuận |
| COND-BUD-087 | TC-UT-BUD-029 | UT | PARTIAL | Phân đoạn từ summary có remaining 500 |
| COND-BUD-074 | TC-UT-BUD-030 | UT | PARTIAL | Phân đoạn allocation zero từ fixture |
| COND-BUD-001 | TC-IT-BUD-113 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-002 | TC-IT-BUD-114 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-004 | TC-IT-BUD-115 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-005 | TC-IT-BUD-116 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-004 | TC-IT-BUD-117 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-006 | TC-IT-BUD-118 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-007 | TC-IT-BUD-119 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-008 | TC-IT-BUD-120 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-009 | TC-IT-BUD-121 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-010 | TC-IT-BUD-122 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-011 | TC-IT-BUD-123 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-012 | TC-IT-BUD-124 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-014 | TC-IT-BUD-126 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-018 | TC-IT-BUD-127 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-016 | TC-IT-BUD-128 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-019 | TC-IT-BUD-129 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-032 | TC-IT-BUD-130 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-BUD-034 | TC-IT-BUD-131 | IT | PARTIAL | Form và spy HTTP; chưa xác minh lưu trữ server |
| COND-SAV-016 | TC-UT-SAV-003 | UT | PARTIAL | Payload xóa deadline và description |
| COND-SAV-021 | TC-UT-SAV-003 | UT | PARTIAL | Payload xóa deadline và description |
| COND-SAV-090 | TC-UT-SAV-004 | UT | PARTIAL | canMutate false với COMPLETED |
| COND-SAV-005 | TC-IT-SAV-134 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-086 | TC-IT-SAV-135 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-087 | TC-IT-SAV-135 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-037 | TC-IT-SAV-136 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-043 | TC-IT-SAV-136 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-038 | TC-IT-SAV-137 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-063 | TC-IT-SAV-138 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-075 | TC-IT-SAV-138 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-065 | TC-IT-SAV-139 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-044 | TC-IT-SAV-140 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-081 | TC-IT-SAV-141 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-090 | TC-IT-SAV-141 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-124 | TC-IT-SAV-142 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-127 | TC-IT-SAV-143 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-043 | TC-IT-SAV-145 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-045 | TC-IT-SAV-146 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |
| COND-SAV-045 | TC-IT-SAV-147 | IT | PARTIAL | Payload/state hoặc fixture FE; chưa xác minh nghiệp vụ DB |

## Đối soát Frontend BUD/REC — lô 2

Nguồn 11g-frontend-bud-test-cases.md và 11c-rec-frontend-test-cases.md. Chỉ xác nhận đóng góp FE. Không dùng BUD-138/141/146 để xác nhận biến thể chồng kỳ cụ thể vì fixture chỉ có 409; BUD-149/151 không nêu tên 101 ký tự; BUD-152 không nêu page 1; BUD-168 chỉ hiển thị hai goal, không cộng; BUD-176 chỉ quan sát response; REC-780/784 là SUPPRESSED, không phải PENDING; REC-789 không kiểm tra owner. BUD-161/175/178 và REC-786 chưa đủ oracle cụ thể. Không thay đổi kết quả lịch sử.

| Condition | TC | Mức | Đóng góp | Căn cứ |
|---|---|---|---|---|
| COND-BUD-035 | TC-IT-BUD-132 | IT | PARTIAL | Chấp nhận 80.01 |
| COND-BUD-036 | TC-IT-BUD-133 | IT | PARTIAL | Chặn -0.01 |
| COND-BUD-037 | TC-IT-BUD-134 | IT | PARTIAL | Chặn 100.01 |
| COND-BUD-038 | TC-IT-BUD-135 | IT | PARTIAL | Lỗi 80.001 |
| COND-BUD-039 | TC-IT-BUD-137 | IT | PARTIAL | Response giả lập 80% |
| COND-BUD-113 | TC-IT-BUD-139 | IT | PARTIAL | PATCH hạn mức và refresh |
| COND-BUD-151 | TC-IT-BUD-140 | IT | PARTIAL | Sửa kỳ hợp lệ |
| COND-BUD-115 | TC-IT-BUD-143 | IT | PARTIAL | DELETE và refresh trạng thái |
| COND-BUD-115 | TC-IT-BUD-145 | IT | PARTIAL | PATCH ACTIVE |
| COND-BUD-068 | TC-IT-BUD-162 | IT | PARTIAL | Render NORMAL 40% |
| COND-BUD-069 | TC-IT-BUD-163 | IT | PARTIAL | Render WARNING 80% |
| COND-BUD-071 | TC-IT-BUD-164 | IT | PARTIAL | Render EXCEEDED 100% |
| COND-BUD-058 | TC-IT-BUD-165 | IT | PARTIAL | Render 125% và số âm |
| COND-BUD-072 | TC-IT-BUD-165 | IT | PARTIAL | Render 125% và số âm |
| COND-BUD-085 | TC-IT-BUD-166 | IT | PARTIAL | Render allocation vượt và daily âm |
| COND-BUD-089 | TC-IT-BUD-166 | IT | PARTIAL | Render allocation vượt và daily âm |
| COND-BUD-100 | TC-IT-BUD-166 | IT | PARTIAL | Render allocation vượt và daily âm |
| COND-BUD-102 | TC-IT-BUD-166 | IT | PARTIAL | Render allocation vượt và daily âm |
| COND-BUD-104 | TC-IT-BUD-166 | IT | PARTIAL | Render allocation vượt và daily âm |
| COND-BUD-106 | TC-IT-BUD-166 | IT | PARTIAL | Render allocation vượt và daily âm |
| COND-BUD-094 | TC-IT-BUD-167 | IT | PARTIAL | Render null kỳ hết |
| COND-BUD-081 | TC-IT-BUD-169 | IT | PARTIAL | Hiển thị snapshot giả lập |
| COND-BUD-060 | TC-IT-BUD-177 | IT | PARTIAL | Refresh summary sau expense |
| COND-BUD-060 | TC-IT-BUD-179 | IT | PARTIAL | Kiểm tra cache sau expense |
| COND-REC-037 | TC-IT-REC-773 | IT | PARTIAL | PATCH end_date null |
| COND-REC-068 | TC-IT-REC-774 | IT | PARTIAL | Pause và refresh PAUSED |
| COND-REC-070 | TC-IT-REC-775 | IT | PARTIAL | Resume và refresh ACTIVE |
| COND-REC-071 | TC-IT-REC-776 | IT | PARTIAL | Không pause/resume COMPLETED |
| COND-REC-072 | TC-IT-REC-776 | IT | PARTIAL | Không pause/resume COMPLETED |
| COND-REC-058 | TC-IT-REC-777 | IT | PARTIAL | Skip và không financial refresh |
| COND-REC-061 | TC-IT-REC-778 | IT | PARTIAL | Reopen và refresh PENDING |
| COND-REC-060 | TC-IT-REC-779 | IT | PARTIAL | SUPPRESSED read-only |
| COND-REC-052 | TC-IT-REC-782 | IT | PARTIAL | Khóa confirm sau lỗi mạng |
| COND-REC-052 | TC-IT-REC-783 | IT | PARTIAL | Refresh CONFIRMED không POST lại |
| COND-REC-084 | TC-IT-REC-787 | IT | PARTIAL | Hiển thị thiếu hụt đúng fixture |
| COND-REC-059 | TC-IT-REC-788 | IT | PARTIAL | CONFIRMED không skip/reopen |
| COND-REC-062 | TC-IT-REC-788 | IT | PARTIAL | CONFIRMED không skip/reopen |
| COND-REC-118 | TC-IT-REC-790 | IT | PARTIAL | Hai trang trùng ID được dedup |

## Đối soát ST liên chức năng — AUT (thiết kế)

Nguồn 11b-system-test-cases.md, bảng danh mục ST. FULL ở đây là oracle thiết kế, không phải PASS. AUT-001/002/008 có kết quả PARTIAL chờ DB; AUT-005/011/012 NOT RUN. Không suy ACC-002 từ mô tả chung không nhân bản dữ liệu.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-AUT-001 | TC-ST-AUT-001 | ST | FULL | Một user và CASH mặc định |
| COND-ACC-001 | TC-ST-AUT-001 | ST | FULL | Một user và CASH mặc định |
| COND-AUT-002 | TC-ST-AUT-002 | ST | FULL | Từ chối email trùng, không nhân bản |
| COND-AUT-031 | TC-ST-AUT-003 | ST | FULL | Phiên hợp lệ và hồ sơ đúng |
| COND-AUT-036 | TC-ST-AUT-003 | ST | FULL | Phiên hợp lệ và hồ sơ đúng |
| COND-AUT-032 | TC-ST-AUT-004 | ST | FULL | Sai mật khẩu không phiên |
| COND-AUT-033 | TC-ST-AUT-005 | ST | FULL | Email chưa đăng ký không phiên |
| COND-AUT-037 | TC-ST-AUT-006 | ST | FULL | Tên mới và email giữ nguyên |
| COND-AUT-038 | TC-ST-AUT-006 | ST | FULL | Tên mới và email giữ nguyên |
| COND-AUT-049 | TC-ST-AUT-007 | ST | FULL | Đăng nhập lại bằng mật khẩu mới, cũ không dùng được |
| COND-AUT-050 | TC-ST-AUT-007 | ST | FULL | Đăng nhập lại bằng mật khẩu mới, cũ không dùng được |
| COND-AUT-051 | TC-ST-AUT-008 | ST | FULL | Thu hồi phiên cũ, đăng nhập lại |
| COND-AUT-053 | TC-ST-AUT-008 | ST | FULL | Thu hồi phiên cũ, đăng nhập lại |
| COND-AUT-025 | TC-ST-AUT-011 | ST | FULL | Google đăng ký đúng một user |
| COND-AUT-026 | TC-ST-AUT-012 | ST | FULL | Google login đúng user |

## Đối soát ST ACC/CAT — thiết kế

Nguồn 11b-system-test-cases.md. FULL là oracle thiết kế; ACC-005 thực thi dừng ở picker TXN, REC/SAV chưa thực thi; ACC-006 và CAT FAIL giữ nguyên. Không suy số dư tổng, chuyển khoản hoặc dành riêng từ ca tạo nguồn.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-ACC-039 | TC-ST-ACC-001 | ST | FULL | Số dư đầu và khả dụng 10 triệu |
| COND-ACC-059 | TC-ST-ACC-001 | ST | FULL | Số dư đầu và khả dụng 10 triệu |
| COND-ACC-049 | TC-ST-ACC-002 | ST | FULL | Sửa tên và số dư trước giao dịch |
| COND-ACC-050 | TC-ST-ACC-002 | ST | FULL | Sửa tên và số dư trước giao dịch |
| COND-ACC-051 | TC-ST-ACC-003 | ST | FULL | Từ chối sửa số dư sau giao dịch |
| COND-ACC-054 | TC-ST-ACC-004 | ST | FULL | Từ chối ngừng CASH |
| COND-ACC-053 | TC-ST-ACC-005 | ST | FULL | Expected giữ lịch sử và không dùng TXN REC SAV mới; thực thi dừng ở picker TXN |
| COND-ACC-055 | TC-ST-ACC-005 | ST | FULL | Expected giữ lịch sử và không dùng TXN REC SAV mới; thực thi dừng ở picker TXN |
| COND-ACC-056 | TC-ST-ACC-005 | ST | FULL | Expected giữ lịch sử và không dùng TXN REC SAV mới; thực thi dừng ở picker TXN |
| COND-ACC-057 | TC-ST-ACC-005 | ST | FULL | Expected giữ lịch sử và không dùng TXN REC SAV mới; thực thi dừng ở picker TXN |
| COND-ACC-058 | TC-ST-ACC-006 | ST | FULL | Kích hoạt lại và sử dụng; FAIL lịch sử |
| COND-ACC-039 | TC-ST-ACC-007 | ST | FULL | Số dư và khả dụng 5 triệu |
| COND-ACC-059 | TC-ST-ACC-007 | ST | FULL | Số dư và khả dụng 5 triệu |
| COND-CAT-032 | TC-ST-CAT-001 | ST | FULL | Tạo cây ba cấp đúng cha và cây |
| COND-CAT-042 | TC-ST-CAT-001 | ST | FULL | Tạo cây ba cấp đúng cha và cây |
| COND-CAT-026 | TC-ST-CAT-001 | ST | PARTIAL | Đúng cha và loại, không nêu kiểm tra chủ |
| COND-CAT-033 | TC-ST-CAT-002 | ST | FULL | Chuyển gốc dưới gốc khác giữ cây con |
| COND-CAT-031 | TC-ST-CAT-003 | ST | FULL | Từ chối chu trình |
| COND-CAT-034 | TC-ST-CAT-003 | ST | PARTIAL | Chặn cha tạo chu trình, chưa đủ mọi cha không hợp lệ |
| COND-CAT-037 | TC-ST-CAT-004 | ST | FULL | Lưu tên và icon |
| COND-CAT-038 | TC-ST-CAT-005 | ST | FULL | Từ chối đổi loại |
| COND-CAT-039 | TC-ST-CAT-006 | ST | FULL | Giữ lịch sử và không dùng mới |
| COND-CAT-040 | TC-ST-CAT-006 | ST | FULL | Giữ lịch sử và không dùng mới |
| COND-CAT-041 | TC-ST-CAT-007 | ST | FULL | Chặn danh mục sai loại |

## Đối soát ST TXN liên chức năng — lô 1

Nguồn 11b-system-test-cases.md, TC-ST-TXN-001–025. Chỉ đánh giá expected thiết kế; NOT RUN và FAIL giữ nguyên. Không suy số bản ghi từ số dư, không suy kiểm tra SAV từ BUD/RPT.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-ACC-040 | TC-ST-TXN-001 | ST | FULL | Thu 8 triệu, bank 18 triệu, một giao dịch |
| COND-TXN-001 | TC-ST-TXN-001 | ST | FULL | Thu 8 triệu, bank 18 triệu, một giao dịch |
| COND-TXN-002 | TC-ST-TXN-001 | ST | FULL | Thu 8 triệu, bank 18 triệu, một giao dịch |
| COND-ACC-041 | TC-ST-TXN-002 | ST | FULL | Chi 500k, bank 9.5 triệu, BUD/RPT tăng 500k |
| COND-TXN-004 | TC-ST-TXN-002 | ST | FULL | Chi 500k, bank 9.5 triệu, BUD/RPT tăng 500k |
| COND-BUD-060 | TC-ST-TXN-002 | ST | FULL | Chi 500k, bank 9.5 triệu, BUD/RPT tăng 500k |
| COND-RPT-007 | TC-ST-TXN-002 | ST | FULL | Chi 500k, bank 9.5 triệu, BUD/RPT tăng 500k |
| COND-TXN-003 | TC-ST-TXN-002 | ST | PARTIAL | Có hiệu lực chi nhưng không nêu đếm bản ghi |
| COND-ACC-042 | TC-ST-TXN-003 | ST | FULL | Hai số dư, tổng không đổi, không danh mục |
| COND-ACC-043 | TC-ST-TXN-003 | ST | FULL | Hai số dư, tổng không đổi, không danh mục |
| COND-ACC-047 | TC-ST-TXN-003 | ST | FULL | Hai số dư, tổng không đổi, không danh mục |
| COND-TXN-006 | TC-ST-TXN-003 | ST | FULL | Hai số dư, tổng không đổi, không danh mục |
| COND-TXN-044 | TC-ST-TXN-003 | ST | FULL | Hai số dư, tổng không đổi, không danh mục |
| COND-TXN-047 | TC-ST-TXN-003 | ST | FULL | Hai số dư, tổng không đổi, không danh mục |
| COND-TXN-005 | TC-ST-TXN-003 | ST | PARTIAL | Không nêu đếm bản ghi |
| COND-TXN-045 | TC-ST-TXN-004 | ST | FULL | Chuyển hết, nguồn đi 0 |
| COND-TXN-046 | TC-ST-TXN-005 | ST | FULL | Vượt 0.01 bị từ chối |
| COND-TXN-048 | TC-ST-TXN-005 | ST | PARTIAL | Hai nguồn không đổi, chưa nêu đếm bản ghi |
| COND-TXN-048 | TC-ST-TXN-007 | ST | FULL | Không TXN, số dư không đổi khi cùng nguồn |
| COND-TXN-068 | TC-ST-TXN-009 | ST | FULL | Sửa 500k thành 800k, số dư và mức mỗi ngày |
| COND-BUD-061 | TC-ST-TXN-009 | ST | FULL | Sửa 500k thành 800k, số dư và mức mỗi ngày |
| COND-BUD-101 | TC-ST-TXN-009 | ST | FULL | Sửa 500k thành 800k, số dư và mức mỗi ngày |
| COND-TXN-069 | TC-ST-TXN-010 | ST | FULL | Giảm chi còn 200k, bank và BUD/RPT đúng |
| COND-BUD-062 | TC-ST-TXN-010 | ST | FULL | Giảm chi còn 200k, bank và BUD/RPT đúng |
| COND-TXN-070 | TC-ST-TXN-011 | ST | FULL | Đổi nguồn, cả hai số dư đúng |
| COND-TXN-073 | TC-ST-TXN-012 | ST | FULL | Từ chối đổi loại |
| COND-TXN-074 | TC-ST-TXN-013 | ST | FULL | Từ chối sửa giao dịch hủy |
| COND-TXN-076 | TC-ST-TXN-014 | ST | FULL | Hủy thu, hoàn số dư |
| COND-ACC-045 | TC-ST-TXN-014 | ST | FULL | Hủy thu, hoàn số dư |
| COND-TXN-077 | TC-ST-TXN-015 | ST | FULL | Hủy chi, bank và BUD/RPT về 0 |
| COND-BUD-065 | TC-ST-TXN-015 | ST | FULL | Hủy chi, bank và BUD/RPT về 0 |
| COND-RPT-010 | TC-ST-TXN-015 | ST | FULL | Hủy chi, bank và BUD/RPT về 0 |
| COND-TXN-078 | TC-ST-TXN-016 | ST | FULL | Hủy chuyển, hoàn hai nguồn |
| COND-TXN-080 | TC-ST-TXN-019 | ST | FULL | Hủy lần hai không đổi |
| COND-TXN-054 | TC-ST-TXN-020 | ST | FULL | Thu quá khứ có hiệu lực |
| COND-TXN-056 | TC-ST-TXN-021 | ST | FULL | Thu tương lai không đổi số dư |
| COND-ACC-044 | TC-ST-TXN-021 | ST | FULL | Thu tương lai không đổi số dư |
| COND-TXN-056 | TC-ST-TXN-022 | ST | FULL | Chi tương lai không đổi số dư |
| COND-ACC-044 | TC-ST-TXN-022 | ST | FULL | Chi tương lai không đổi số dư |
| COND-TXN-057 | TC-ST-TXN-023 | ST | FULL | Đến hạn chi, giảm đúng một lần |
| COND-TXN-071 | TC-ST-TXN-024 | ST | FULL | Đổi ngày ra tương lai ngoài kỳ, hoàn hiệu lực |
| COND-BUD-063 | TC-ST-TXN-024 | ST | FULL | Đổi ngày ra tương lai ngoài kỳ, hoàn hiệu lực |
| COND-TXN-072 | TC-ST-TXN-025 | ST | FULL | Đổi ngày vào hiện tại trong kỳ, áp dụng hiệu lực |
| COND-BUD-064 | TC-ST-TXN-025 | ST | FULL | Đổi ngày vào hiện tại trong kỳ, áp dụng hiệu lực |

### Rà soát ST TXN 026–039

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-TXN-079 | TC-ST-TXN-026 | ST | FULL | Hủy chi tương lai, số dư không đổi |
| COND-TXN-083 | TC-ST-TXN-028 | ST | FULL | Hai user chỉ thấy dữ liệu bản thân |
| COND-TXN-084 | TC-ST-TXN-029 | ST | PARTIAL | Đúng dữ liệu nhưng chưa nêu trường và giá trị đối chiếu |
| COND-TXN-095 | TC-ST-TXN-030 | ST | PARTIAL | Lọc cùng ngày, chưa nêu tập bản ghi kỳ vọng |
| COND-TXN-096 | TC-ST-TXN-031 | ST | PARTIAL | Lọc nhiều ngày kết hợp loại, chưa cô lập khoảng ngày |
| COND-TXN-097 | TC-ST-TXN-032 | ST | FULL | Ngày cuối trước ngày đầu bị từ chối |
| COND-TXN-098 | TC-ST-TXN-031 | ST | PARTIAL | Kết hợp loại và ngày, chưa nêu tập kỳ vọng |
| COND-TXN-099 | TC-ST-TXN-033 | ST | FULL | Không kết quả, danh sách rỗng |
| COND-TXN-124 | TC-ST-TXN-034 | ST | FULL | Đề xuất chưa tạo TXN |
| COND-TXN-125 | TC-ST-TXN-035 | ST | FULL | Lưu số tiền đã sửa |
| COND-TXN-126 | TC-ST-TXN-036 | ST | FULL | Lưu ngày đã sửa |
| COND-TXN-127 | TC-ST-TXN-036 | ST | FULL | Lưu danh mục đã sửa |
| COND-TXN-128 | TC-ST-TXN-037 | ST | FULL | Hủy đề xuất không tạo TXN |
| COND-TXN-129 | TC-ST-TXN-038 | ST | FULL | Xác nhận tạo một TXN, cập nhật số dư báo cáo |
| COND-TXN-187 | TC-ST-TXN-039 | ST | FULL | Timeout báo lỗi, không tạo TXN |

TC 027 chưa kết luận truy vết bổ sung; cần đối chiếu điều kiện khả dụng. Các ca 026, 028–039 chưa chạy theo catalog; không suy diễn PASS từ thiết kế.

### Rà soát ST REC và TXN-027

Nguồn: 11b-system-test-cases.md. FULL/PARTIAL chỉ về thiết kế. REC-009,011,015,019,021,024 chưa chạy; REC-007 thực thi PARTIAL. Không suy quyền sở hữu thành kiểm tra đúng lịch cùng chủ.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-REC-078 | TC-ST-REC-009 | ST | FULL | Hủy hoàn số dư, PENDING, xác nhận lại đúng một TXN hiệu lực |
| COND-REC-079 | TC-ST-REC-009 | ST | FULL | Hủy hoàn số dư, PENDING, xác nhận lại đúng một TXN hiệu lực |
| COND-TXN-082 | TC-ST-REC-009 | ST | FULL | Hủy hoàn số dư, PENDING, xác nhận lại đúng một TXN hiệu lực |
| COND-REC-079 | TC-ST-REC-010 | ST | FULL | Một TXN hiệu lực sau xác nhận lại |
| COND-REC-058 | TC-ST-REC-011 | ST | FULL | SKIPPED không TXN, mở lại PENDING |
| COND-REC-061 | TC-ST-REC-011 | ST | FULL | SKIPPED không TXN, mở lại PENDING |
| COND-REC-059 | TC-ST-REC-012 | ST | FULL | Không skip CONFIRMED |
| COND-REC-060 | TC-ST-REC-013 | ST | FULL | Không skip SUPPRESSED |
| COND-REC-061 | TC-ST-REC-014 | ST | FULL | Mở lại SKIPPED về PENDING |
| COND-REC-063 | TC-ST-REC-015 | ST | FULL | Kỳ tương lai phản ánh sửa lịch, giữ snapshot đến hạn và lịch sử |
| COND-REC-064 | TC-ST-REC-015 | ST | FULL | Kỳ tương lai phản ánh sửa lịch, giữ snapshot đến hạn và lịch sử |
| COND-REC-134 | TC-ST-REC-015 | ST | FULL | Kỳ tương lai phản ánh sửa lịch, giữ snapshot đến hạn và lịch sử |
| COND-REC-065 | TC-ST-REC-015 | ST | PARTIAL | Giữ lịch sử nhưng không nêu đối chiếu giao dịch đã ghi hoặc snapshot CONFIRMED cụ thể |
| COND-REC-067 | TC-ST-REC-015 | ST | PARTIAL | Giữ lịch sử nhưng không nêu đối chiếu giao dịch đã ghi hoặc snapshot CONFIRMED cụ thể |
| COND-REC-066 | TC-ST-REC-015 | ST | PARTIAL | Kiểm tra loại nếu UI cho thử |
| COND-REC-066 | TC-ST-REC-016 | ST | FULL | Đổi loại không cho phép |
| COND-REC-068 | TC-ST-REC-017 | ST | FULL | Pause giữ kỳ đến hạn quá hạn |
| COND-REC-131 | TC-ST-REC-017 | ST | FULL | Pause giữ kỳ đến hạn quá hạn |
| COND-REC-132 | TC-ST-REC-017 | ST | PARTIAL | Suppress tương lai, chưa nêu riêng trạng thái PENDING |
| COND-REC-070 | TC-ST-REC-018 | ST | FULL | Resume không tạo bù |
| COND-REC-133 | TC-ST-REC-018 | ST | FULL | Resume không tạo bù |
| COND-REC-073 | TC-ST-REC-019 | ST | FULL | Danh sách B không chứa A, truy cập trực tiếp bị từ chối |
| COND-REC-074 | TC-ST-REC-019 | ST | FULL | Danh sách B không chứa A, truy cập trực tiếp bị từ chối |
| COND-REC-075 | TC-ST-REC-019 | ST | PARTIAL | Kiểm tra chủ nhưng chưa phân biệt hai lịch cùng chủ |
| COND-REC-080 | TC-ST-REC-020 | ST | FULL | Thu chi riêng, không đổi số dư |
| COND-REC-083 | TC-ST-REC-020 | ST | FULL | Thu chi riêng, không đổi số dư |
| COND-REC-082 | TC-ST-REC-021 | ST | FULL | Không trùng kỳ và TXN, cảnh báo đúng nguồn, số dư thật không đổi |
| COND-REC-083 | TC-ST-REC-021 | ST | FULL | Không trùng kỳ và TXN, cảnh báo đúng nguồn, số dư thật không đổi |
| COND-REC-084 | TC-ST-REC-021 | ST | FULL | Không trùng kỳ và TXN, cảnh báo đúng nguồn, số dư thật không đổi |
| COND-REC-085 | TC-ST-REC-021 | ST | FULL | Không trùng kỳ và TXN, cảnh báo đúng nguồn, số dư thật không đổi |
| COND-REC-084 | TC-ST-REC-022 | ST | FULL | Thiếu tiền cảnh báo |
| COND-REC-085 | TC-ST-REC-023 | ST | FULL | Đủ tiền không cảnh báo |
| COND-REC-081 | TC-ST-REC-003 | ST | FULL | PENDING, không TXN, số dư giữ nguyên |
| COND-REC-082 | TC-ST-REC-024 | ST | FULL | Forecast nhất quán theo commit, không cộng trùng |
| COND-SAV-183 | TC-ST-TXN-027 | ST | FULL | Chi 5 triệu, dành riêng giữ 6 triệu |
| COND-SAV-184 | TC-ST-TXN-027 | ST | FULL | Khả dụng âm 1 triệu từ số dư 5 triệu trừ dành riêng 6 triệu |

### Rà soát ST BUD

Nguồn: 11b-system-test-cases.md. FULL/PARTIAL về thiết kế; BUD-001/004 FAIL, BUD-015 PARTIAL (API PASS, UI chưa xác minh). BUD-110/144–146/150 chưa đủ oracle từ nhóm này; giữ để đối chiếu SAV và các luồng khác.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-BUD-055 | TC-ST-BUD-001 | ST | FULL | Còn 5 triệu, tỷ lệ 0% |
| COND-BUD-027 | TC-ST-BUD-003 | ST | FULL | Kỳ liền kề thành công |
| COND-BUD-056 | TC-ST-BUD-004 | ST | FULL | Chi 3 triệu, 60%, còn 2 triệu, không cảnh báo |
| COND-BUD-068 | TC-ST-BUD-004 | ST | FULL | Chi 3 triệu, 60%, còn 2 triệu, không cảnh báo |
| COND-BUD-069 | TC-ST-BUD-005 | ST | FULL | 80% cảnh báo |
| COND-BUD-070 | TC-ST-BUD-006 | ST | FULL | 90% cảnh báo |
| COND-BUD-057 | TC-ST-BUD-007 | ST | FULL | 100% cảnh báo vượt |
| COND-BUD-071 | TC-ST-BUD-007 | ST | FULL | 100% cảnh báo vượt |
| COND-BUD-058 | TC-ST-BUD-008 | ST | FULL | 120%, còn âm 1 triệu |
| COND-BUD-072 | TC-ST-BUD-008 | ST | PARTIAL | 120% nhưng expected không nêu cảnh báo |
| COND-BUD-112 | TC-ST-BUD-009 | ST | PARTIAL | Sửa tên hạn mức, expected chỉ nêu giữ chi thực tế |
| COND-BUD-113 | TC-ST-BUD-009 | ST | PARTIAL | Sửa tên hạn mức, expected chỉ nêu giữ chi thực tế |
| COND-BUD-115 | TC-ST-BUD-011 | ST | FULL | INACTIVE giữ lịch sử và số dư |
| COND-BUD-117 | TC-ST-BUD-011 | ST | FULL | INACTIVE giữ lịch sử và số dư |
| COND-BUD-118 | TC-ST-BUD-011 | ST | FULL | INACTIVE giữ lịch sử và số dư |
| COND-BUD-086 | TC-ST-BUD-012 | ST | FULL | Phân bổ 2 triệu, chi 1 triệu, khả dụng 3 triệu còn 2 triệu |
| COND-BUD-087 | TC-ST-BUD-012 | ST | FULL | Phân bổ 2 triệu, chi 1 triệu, khả dụng 3 triệu còn 2 triệu |
| COND-BUD-085 | TC-ST-BUD-013 | ST | FULL | Phân bổ 6 triệu, khả dụng âm 1 triệu |
| COND-BUD-088 | TC-ST-BUD-014 | ST | FULL | Còn 0, không cảnh báo mất cân đối chỉ vì 0 |
| COND-BUD-105 | TC-ST-BUD-014 | ST | FULL | Còn 0, không cảnh báo mất cân đối chỉ vì 0 |
| COND-BUD-089 | TC-ST-BUD-015 | ST | FULL | Còn âm 1 triệu, cảnh báo |
| COND-BUD-104 | TC-ST-BUD-015 | ST | FULL | Còn âm 1 triệu, cảnh báo |
| COND-BUD-109 | TC-ST-BUD-016 | ST | PARTIAL | Hai user tra cứu đúng chủ, chưa nêu tập danh sách cụ thể |

### Rà soát ST SAV

Nguồn: 11b-system-test-cases.md. Đánh giá oracle thiết kế, không suy PASS; SAV-016/017 FAIL. Không suy BUD-144/145 từ thay đổi khả dụng nguồn tiền; SAV-033 chưa nêu trạng thái cụ thể. SAV-080 không đủ phân biệt truncate và round.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-SAV-077 | TC-ST-SAV-001 | ST | FULL | Tích lũy 0 |
| COND-SAV-185 | TC-ST-SAV-002 | ST | FULL | Tạo không khả thi thành công và cảnh báo |
| COND-SAV-114 | TC-ST-SAV-002 | ST | FULL | Tạo không khả thi thành công và cảnh báo |
| COND-SAV-087 | TC-ST-SAV-003 | ST | FULL | Tăng mục tiêu cập nhật thiếu và phân bổ |
| COND-BUD-146 | TC-ST-SAV-003 | ST | FULL | Tăng mục tiêu cập nhật thiếu và phân bổ |
| COND-SAV-088 | TC-ST-SAV-004 | ST | FULL | Giảm bằng tích lũy, thiếu 0 |
| COND-SAV-089 | TC-ST-SAV-005 | ST | FULL | Giảm dưới tích lũy bị từ chối |
| COND-SAV-194 | TC-ST-SAV-006 | ST | FULL | Ngày bắt đầu tương lai đến hạn inclusive |
| COND-SAV-097 | TC-ST-SAV-006 | ST | PARTIAL | Chỉ kiểm tra số ngày, không kiểm tra phép chia |
| COND-SAV-043 | TC-ST-SAV-007 | ST | FULL | Bank không đổi, khả dụng giảm |
| COND-ACC-060 | TC-ST-SAV-007 | ST | FULL | Bank không đổi, khả dụng giảm |
| COND-SAV-080 | TC-ST-SAV-007 | ST | PARTIAL | 33.33% không phân biệt cắt và làm tròn |
| COND-SAV-037 | TC-ST-SAV-008 | ST | FULL | Đóng góp bằng khả dụng, còn 0 |
| COND-SAV-038 | TC-ST-SAV-009 | ST | FULL | Vượt 0.01 bị từ chối, dữ liệu không đổi |
| COND-SAV-039 | TC-ST-SAV-010 | ST | FULL | Đúng phần thiếu, 100% vẫn ACTIVE |
| COND-SAV-044 | TC-ST-SAV-010 | ST | FULL | Đúng phần thiếu, 100% vẫn ACTIVE |
| COND-SAV-040 | TC-ST-SAV-011 | ST | FULL | Vượt mục tiêu 0.01 bị từ chối |
| COND-SAV-063 | TC-ST-SAV-012 | ST | FULL | Giải phóng một phần, tăng khả dụng, không thu nhập, giữ gốc |
| COND-SAV-071 | TC-ST-SAV-012 | ST | FULL | Giải phóng một phần, tăng khả dụng, không thu nhập, giữ gốc |
| COND-SAV-072 | TC-ST-SAV-012 | ST | FULL | Giải phóng một phần, tăng khả dụng, không thu nhập, giữ gốc |
| COND-ACC-061 | TC-ST-SAV-012 | ST | FULL | Giải phóng một phần, tăng khả dụng, không thu nhập, giữ gốc |
| COND-SAV-075 | TC-ST-SAV-012 | ST | PARTIAL | Giữ liên kết nhưng chưa nêu hiển thị từng khoản |
| COND-SAV-064 | TC-ST-SAV-013 | ST | FULL | Giải phóng nhiều lần đến hết, tổng đúng gốc |
| COND-SAV-066 | TC-ST-SAV-013 | ST | FULL | Giải phóng nhiều lần đến hết, tổng đúng gốc |
| COND-SAV-065 | TC-ST-SAV-014 | ST | FULL | Vượt phần còn lại 0.01 sau lần trước bị từ chối |
| COND-SAV-067 | TC-ST-SAV-014 | ST | FULL | Vượt phần còn lại 0.01 sau lần trước bị từ chối |
| COND-ACC-062 | TC-ST-SAV-015 | ST | FULL | Hai mục tiêu cùng nguồn, tổng dành riêng đúng |
| COND-SAV-119 | TC-ST-SAV-016 | ST | FULL | Chưa đủ bị từ chối |
| COND-SAV-120 | TC-ST-SAV-017 | ST | FULL | Hoàn thành chi đúng 3 triệu, COMPLETED |
| COND-SAV-125 | TC-ST-SAV-017 | ST | FULL | Hoàn thành chi đúng 3 triệu, COMPLETED |
| COND-SAV-081 | TC-ST-SAV-017 | ST | PARTIAL | Tích lũy 0, tiến độ 100%, chưa nêu remaining_amount |
| COND-SAV-126 | TC-ST-SAV-018 | ST | FULL | Chi 2.5 triệu, dành riêng 0 |
| COND-SAV-124 | TC-ST-SAV-019 | ST | FULL | Nhiều khoản nhiều nguồn, đúng từng nguồn |
| COND-SAV-128 | TC-ST-SAV-019 | ST | FULL | Nhiều khoản nhiều nguồn, đúng từng nguồn |
| COND-SAV-127 | TC-ST-SAV-020 | ST | FULL | Vượt dành riêng một nguồn, rollback |
| COND-SAV-129 | TC-ST-SAV-021 | ST | FULL | Xác nhận lại không trùng |
| COND-SAV-193 | TC-ST-SAV-022 | ST | FULL | COMPLETED, giải phóng ngay, chi hiệu lực đúng ngày |
| COND-SAV-092 | TC-ST-SAV-023 | ST | FULL | Hủy nhiều nguồn giải phóng hết, không thu nhập |
| COND-SAV-096 | TC-ST-SAV-023 | ST | FULL | Hủy nhiều nguồn giải phóng hết, không thu nhập |
| COND-SAV-093 | TC-ST-SAV-023 | ST | PARTIAL | Chưa nêu số tiền từng nguồn |
| COND-SAV-094 | TC-ST-SAV-024 | ST | FULL | Hủy lại không trùng |
| COND-SAV-041 | TC-ST-SAV-025 | ST | FULL | COMPLETED không đóng góp sửa hủy |
| COND-SAV-090 | TC-ST-SAV-025 | ST | FULL | COMPLETED không đóng góp sửa hủy |
| COND-SAV-095 | TC-ST-SAV-025 | ST | FULL | COMPLETED không đóng góp sửa hủy |
| COND-SAV-042 | TC-ST-SAV-026 | ST | FULL | CANCELLED không đóng góp sửa |
| COND-SAV-091 | TC-ST-SAV-026 | ST | FULL | CANCELLED không đóng góp sửa |
| COND-TXN-075 | TC-ST-SAV-027 | ST | FULL | Không sửa hủy TXN hoàn thành |
| COND-TXN-081 | TC-ST-SAV-027 | ST | FULL | Không sửa hủy TXN hoàn thành |
| COND-SAV-104 | TC-ST-SAV-028 | ST | FULL | Quá hạn chưa đủ, OVERDUE cảnh báo |
| COND-SAV-113 | TC-ST-SAV-028 | ST | FULL | Quá hạn chưa đủ, OVERDUE cảnh báo |
| COND-SAV-106 | TC-ST-SAV-029 | ST | FULL | Khả dụng ngân sách âm, AT_RISK nếu không NOT_FEASIBLE |
| COND-SAV-107 | TC-ST-SAV-030 | ST | PARTIAL | Không cảnh báo chỉ vì 0, chưa nêu hai trạng thái cụ thể |
| COND-SAV-186 | TC-ST-SAV-031 | ST | FULL | Sửa không khả thi vẫn thành công nếu hợp lệ |
| COND-SAV-098 | TC-ST-SAV-032 | ST | FULL | Hạn hôm nay một ngày |
| COND-SAV-076 | TC-ST-SAV-034 | ST | FULL | Hai user xem danh sách chi tiết lịch sử đúng chủ |
| COND-SAV-083 | TC-ST-SAV-034 | ST | FULL | Hai user xem danh sách chi tiết lịch sử đúng chủ |
| COND-SAV-084 | TC-ST-SAV-034 | ST | PARTIAL | Đúng chủ chưa chứng minh đúng mục tiêu cùng chủ |

### Rà soát ST RPT

Nguồn: 11b-system-test-cases.md. FULL/PARTIAL về thiết kế, không suy PASS. RPT-003/009 catalog ghi PARTIAL dù script PASS; giữ nguyên. RPT-025 cần đối chiếu điều kiện thời điểm T ngoài danh sách ST hiện tại. RPT-025/026/028 (Condition) chưa có fixture riêng cha/con/nhiều con; RPT-062/101/103/104 chưa có oracle cụ thể.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-RPT-001 | TC-ST-RPT-001 | ST | FULL | Tổng ACTIVE đúng số dư, dành riêng, khả dụng |
| COND-RPT-002 | TC-ST-RPT-001 | ST | FULL | Tổng ACTIVE đúng số dư, dành riêng, khả dụng |
| COND-RPT-003 | TC-ST-RPT-001 | ST | FULL | Tổng ACTIVE đúng số dư, dành riêng, khả dụng |
| COND-RPT-004 | TC-ST-RPT-002 | ST | FULL | Đổi kỳ snapshot không đổi |
| COND-RPT-006 | TC-ST-RPT-003 | ST | FULL | Fixture thu 8 triệu chi 2 triệu chuyển 2 triệu, ngoài kỳ, hủy, tương lai; net 6 triệu |
| COND-RPT-007 | TC-ST-RPT-003 | ST | FULL | Fixture thu 8 triệu chi 2 triệu chuyển 2 triệu, ngoài kỳ, hủy, tương lai; net 6 triệu |
| COND-RPT-008 | TC-ST-RPT-003 | ST | FULL | Fixture thu 8 triệu chi 2 triệu chuyển 2 triệu, ngoài kỳ, hủy, tương lai; net 6 triệu |
| COND-RPT-009 | TC-ST-RPT-003 | ST | FULL | Fixture thu 8 triệu chi 2 triệu chuyển 2 triệu, ngoài kỳ, hủy, tương lai; net 6 triệu |
| COND-RPT-010 | TC-ST-RPT-003 | ST | FULL | Fixture thu 8 triệu chi 2 triệu chuyển 2 triệu, ngoài kỳ, hủy, tương lai; net 6 triệu |
| COND-RPT-011 | TC-ST-RPT-003 | ST | FULL | Fixture thu 8 triệu chi 2 triệu chuyển 2 triệu, ngoài kỳ, hủy, tương lai; net 6 triệu |
| COND-RPT-012 | TC-ST-RPT-003 | ST | FULL | Fixture thu 8 triệu chi 2 triệu chuyển 2 triệu, ngoài kỳ, hủy, tương lai; net 6 triệu |
| COND-RPT-016 | TC-ST-RPT-003 | ST | FULL | Fixture thu 8 triệu chi 2 triệu chuyển 2 triệu, ngoài kỳ, hủy, tương lai; net 6 triệu |
| COND-RPT-017 | TC-ST-RPT-004 | ST | FULL | Net âm |
| COND-RPT-018 | TC-ST-RPT-005 | ST | FULL | Net 0 |
| COND-RPT-019 | TC-ST-RPT-006 | ST | FULL | Ngày tuần tháng nhóm theo ngày |
| COND-RPT-020 | TC-ST-RPT-006 | ST | FULL | Ngày tuần tháng nhóm theo ngày |
| COND-RPT-021 | TC-ST-RPT-006 | ST | FULL | Ngày tuần tháng nhóm theo ngày |
| COND-RPT-022 | TC-ST-RPT-007 | ST | FULL | Năm nhóm theo tháng |
| COND-RPT-023 | TC-ST-RPT-008 | ST | FULL | Ngày trống điểm 0 |
| COND-RPT-024 | TC-ST-RPT-009 | ST | FULL | Kỳ rỗng chuỗi 0 tỷ trọng 0 |
| COND-RPT-031 | TC-ST-RPT-009 | ST | FULL | Kỳ rỗng chuỗi 0 tỷ trọng 0 |
| COND-RPT-027 | TC-ST-RPT-010 | ST | FULL | Cha con không trùng, trực tiếp tổng hợp, tỷ trọng cắt hai chữ số |
| COND-RPT-029 | TC-ST-RPT-010 | ST | FULL | Cha con không trùng, trực tiếp tổng hợp, tỷ trọng cắt hai chữ số |
| COND-RPT-030 | TC-ST-RPT-010 | ST | FULL | Cha con không trùng, trực tiếp tổng hợp, tỷ trọng cắt hai chữ số |
| COND-RPT-076 | TC-ST-RPT-011 | ST | FULL | Theo nguồn thu chi chuyển vào ra đúng |
| COND-RPT-077 | TC-ST-RPT-011 | ST | FULL | Theo nguồn thu chi chuyển vào ra đúng |
| COND-RPT-078 | TC-ST-RPT-011 | ST | FULL | Theo nguồn thu chi chuyển vào ra đúng |
| COND-RPT-079 | TC-ST-RPT-011 | ST | FULL | Theo nguồn thu chi chuyển vào ra đúng |
| COND-RPT-080 | TC-ST-RPT-011 | ST | PARTIAL | Chưa nêu tách chuyển khỏi tổng thu chi |
| COND-RPT-013 | TC-ST-RPT-012 | ST | FULL | Nguồn ngừng lịch sử vẫn tính |
| COND-RPT-100 | TC-ST-RPT-012 | ST | PARTIAL | Chưa nêu báo cáo theo nguồn riêng |
| COND-RPT-014 | TC-ST-RPT-013 | ST | FULL | Danh mục ngừng lịch sử vẫn tính |
| COND-RPT-059 | TC-ST-RPT-014 | ST | FULL | Giao kỳ ngoài kỳ ACTIVE INACTIVE, chọn đúng, tính kỳ riêng |
| COND-RPT-060 | TC-ST-RPT-014 | ST | FULL | Giao kỳ ngoài kỳ ACTIVE INACTIVE, chọn đúng, tính kỳ riêng |
| COND-RPT-061 | TC-ST-RPT-014 | ST | FULL | Giao kỳ ngoài kỳ ACTIVE INACTIVE, chọn đúng, tính kỳ riêng |
| COND-RPT-102 | TC-ST-RPT-014 | ST | FULL | Giao kỳ ngoài kỳ ACTIVE INACTIVE, chọn đúng, tính kỳ riêng |
| COND-RPT-063 | TC-ST-RPT-015 | ST | FULL | Khớp chi tiết, hoàn thành 100% tích lũy 0 |
| COND-RPT-064 | TC-ST-RPT-015 | ST | FULL | Khớp chi tiết, hoàn thành 100% tích lũy 0 |
| COND-RPT-114 | TC-ST-RPT-015 | ST | FULL | Khớp chi tiết, hoàn thành 100% tích lũy 0 |
| COND-RPT-065 | TC-ST-RPT-015 | ST | PARTIAL | Chưa nêu đối chiếu trạng thái ngoài hoàn thành |
| COND-RPT-066 | TC-ST-RPT-016 | ST | PARTIAL | Fixture 0,1 và phân trang nhưng expected chỉ tối đa 5 hợp lệ |
| COND-RPT-067 | TC-ST-RPT-016 | ST | PARTIAL | Fixture 0,1 và phân trang nhưng expected chỉ tối đa 5 hợp lệ |
| COND-RPT-108 | TC-ST-RPT-016 | ST | PARTIAL | Fixture 0,1 và phân trang nhưng expected chỉ tối đa 5 hợp lệ |
| COND-RPT-068 | TC-ST-RPT-016 | ST | FULL | Hơn 5 chỉ tối đa 5 |
| COND-RPT-069 | TC-ST-RPT-016 | ST | PARTIAL | Hợp lệ chưa nêu riêng tương lai và hủy |
| COND-RPT-070 | TC-ST-RPT-016 | ST | PARTIAL | Hợp lệ chưa nêu riêng tương lai và hủy |
| COND-RPT-071 | TC-ST-RPT-017 | ST | PARTIAL | Fixture có các trạng thái và fallback nhưng expected chỉ tối đa 3 phù hợp |
| COND-RPT-072 | TC-ST-RPT-017 | ST | PARTIAL | Fixture có các trạng thái và fallback nhưng expected chỉ tối đa 3 phù hợp |
| COND-RPT-073 | TC-ST-RPT-017 | ST | PARTIAL | Fixture có các trạng thái và fallback nhưng expected chỉ tối đa 3 phù hợp |
| COND-RPT-075 | TC-ST-RPT-017 | ST | PARTIAL | Fixture có các trạng thái và fallback nhưng expected chỉ tối đa 3 phù hợp |
| COND-RPT-109 | TC-ST-RPT-017 | ST | PARTIAL | Fixture có các trạng thái và fallback nhưng expected chỉ tối đa 3 phù hợp |
| COND-RPT-074 | TC-ST-RPT-017 | ST | FULL | Hơn 3 chỉ tối đa 3 |
| COND-RPT-081 | TC-ST-RPT-018 | ST | PARTIAL | Không trộn trùng, chưa nêu riêng trạng thái xác nhận và chưa thực hiện |
| COND-RPT-082 | TC-ST-RPT-018 | ST | PARTIAL | Không trộn trùng, chưa nêu riêng trạng thái xác nhận và chưa thực hiện |
| COND-RPT-083 | TC-ST-RPT-018 | ST | FULL | Thực tế và forecast không trộn |
| COND-RPT-084 | TC-ST-RPT-019 | ST | FULL | Đúng đầu kỳ, tăng giảm và ngày trống |
| COND-RPT-085 | TC-ST-RPT-019 | ST | FULL | Đúng đầu kỳ, tăng giảm và ngày trống |
| COND-RPT-086 | TC-ST-RPT-019 | ST | FULL | Đúng đầu kỳ, tăng giảm và ngày trống |
| COND-RPT-087 | TC-ST-RPT-019 | ST | FULL | Đúng đầu kỳ, tăng giảm và ngày trống |
| COND-RPT-105 | TC-ST-RPT-020 | ST | FULL | Đóng góp tương lai tăng tích lũy hiện tại, biểu đồ đúng ngày |
| COND-RPT-088 | TC-ST-RPT-021 | ST | FULL | Fixture đủ nhóm cảnh báo, không đếm trùng |
| COND-RPT-089 | TC-ST-RPT-021 | ST | FULL | Fixture đủ nhóm cảnh báo, không đếm trùng |
| COND-RPT-090 | TC-ST-RPT-021 | ST | FULL | Fixture đủ nhóm cảnh báo, không đếm trùng |
| COND-RPT-091 | TC-ST-RPT-021 | ST | FULL | Fixture đủ nhóm cảnh báo, không đếm trùng |
| COND-RPT-110 | TC-ST-RPT-021 | ST | PARTIAL | Chỉ kiểm tra 85%, chưa đủ các ngưỡng |
| COND-RPT-092 | TC-ST-RPT-022 | ST | FULL | Từng nhóm 0 |
| COND-RPT-106 | TC-ST-RPT-023 | ST | FULL | Response cũ không ghi đè |
| COND-RPT-005 | TC-ST-RPT-024 | ST | FULL | Không nguồn phù hợp tổng 0 |

### Rà soát khoảng trống ST liên chức năng

Nguồn: 11b-system-test-cases.md, gồm bảng thiết kế chi tiết AUT. Không suy PASS từ thiết kế. AUT-001/008 thực thi PARTIAL; RPT-025 NOT RUN. Các khoảng trống còn lại giữ UNVERIFIED cho đến khi rà đủ nguồn SEC/PER và oracle chi tiết.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-ACC-002 | TC-ST-AUT-008 | ST | FULL | Đếm CASH trước sau đăng nhập lại |
| COND-CAT-001 | TC-ST-AUT-001 | ST | FULL | DB bộ danh mục mặc định theo seed |
| COND-CAT-002 | TC-ST-AUT-008 | ST | FULL | Số danh mục không tăng |
| COND-ACC-046 | TC-ST-RPT-001 | ST | PARTIAL | Tổng ACTIVE; catalog không nêu fixture nhiều nguồn |
| COND-CAT-043 | TC-ST-CAT-001 | ST | PARTIAL | Đúng cha loại và cây; chưa nêu màn chi tiết |
| COND-TXN-055 | TC-ST-RPT-025 | ST | FULL | Thu tại clock T thuộc thực tế, future count 0 |
| COND-SAV-086 | TC-ST-SAV-003 | ST | FULL | Sửa tăng mục tiêu cập nhật thiếu và phân bổ |
| COND-SAV-079 | TC-ST-SAV-004 | ST | PARTIAL | Biên mục tiêu bằng tích lũy, thiếu 0 |
| COND-SAV-123 | TC-ST-SAV-017 | ST | FULL | Hoàn thành chi đúng 3 triệu |
| COND-SAV-074 | TC-ST-SAV-012 | ST | PARTIAL | Giữ gốc và liên kết, chưa nêu hiển thị |
| COND-SAV-115 | TC-ST-SAV-029 | ST | PARTIAL | AT_RISK, chưa nêu hiển thị cảnh báo |

### Khoảng trống ST bảo mật và hiệu năng

Nguồn: 11-sec-test-cases.md và 14-performance-v2-design.md. Không thêm cặp ST khi chưa đủ ranh giới hệ thống. UNCOVERED ở đây chỉ mức ST, không phủ nhận thiết kế API/IT. SEC giữ UNVERIFIED chờ đối chiếu script và môi trường; không đổi kết quả lịch sử.

| Condition | Đánh giá ST | Lý do |
|---|---|---|
| COND-SEC-016 | UNVERIFIED | SEC-043 source/mock; chưa xác minh thiết kế và minh chứng trên thiết bị thật |
| COND-SEC-017 | UNVERIFIED | SEC-044 thiết kế thiết bị nhưng evidence Flutter PARTIAL; cần xác minh ranh giới test script |
| COND-SEC-018 | UNVERIFIED | SEC-045 Flutter integration stub/API ISO; chưa xác minh ST toàn hệ thống |
| COND-PER-001 | UNCOVERED | SYS-001 chỉ API; không đo đầu cuối |
| COND-PER-003 | UNCOVERED | RPT-001 chỉ API overview; không đo từ xác thực đến UI |
| COND-PER-004 | UNCOVERED | TXN-002 chỉ API; không đo refresh UI |
| COND-PER-006 | UNCOVERED | AIQ-001 chỉ API; không đo UI ST |
| COND-PER-007 | UNCOVERED | TXN-001 chỉ API danh sách |
| COND-PER-008 | UNCOVERED | TXN-002 chỉ API ghi |
| COND-PER-009 | UNCOVERED | RPT-002 chỉ API cash-flow |

### Rà soát 15 khoảng trống ST chức năng

Nguồn 11b-system-test-cases.md, danh mục và bảng BP. Các liên kết PARTIAL chỉ đóng góp thiết kế. 10 khoảng trống còn lại UNVERIFIED vì chưa đối chiếu hết oracle chi tiết/script; không kết luận không có TC.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-BUD-150 | TC-ST-BUD-011 | ST | PARTIAL | Giữ lịch sử nhưng chưa nêu thao tác tra cứu tổng hợp |
| COND-SAV-078 | TC-ST-SAV-013 | ST | PARTIAL | Tổng giải phóng đúng gốc, chưa nêu assertion tích lũy |
| COND-SAV-103 | TC-ST-SAV-010 | ST | PARTIAL | 100% vẫn ACTIVE, chưa xác minh ưu tiên TARGET_REACHED |
| COND-SAV-105 | TC-ST-SAV-029 | ST | PARTIAL | Expected AT_RISK nếu không NOT_FEASIBLE, chưa cô lập vượt phân bổ |
| COND-RPT-101 | TC-ST-RPT-002 | ST | PARTIAL | Snapshot hiện tại không đổi, chưa nêu riêng báo cáo theo nguồn |

| Condition | Lý do chưa liên kết |
|---|---|
| COND-CAT-025 | Cây ba cấp không nêu oracle parent=null |
| COND-BUD-110 | Đúng chủ không chứng minh đúng ngân sách cùng chủ |
| COND-BUD-144 | Đóng góp giảm khả dụng nguồn, không đo phần phân bổ thiếu |
| COND-BUD-145 | Giải phóng tăng khả dụng nguồn, không đo phần phân bổ thiếu |
| COND-RPT-025 | Fixture cha và con cùng có chi, không cô lập chỉ cha |
| COND-RPT-026 | Không cô lập chỉ con |
| COND-RPT-028 | Không xác định nhiều con cùng cha |
| COND-RPT-062 | Không đối chiếu trực tiếp màn hình ngân sách |
| COND-RPT-103 | Không đo số kỳ đến hạn/quá hạn trước sau đổi kỳ |
| COND-RPT-104 | Không đối chiếu forecast trước sau đổi kỳ |

### Chuẩn hóa mức thiết kế SEC-043–045

Giữ loại SEC và ID lịch sử. SEC-043 là kiểm tra source + UT mock (không xác minh mã hóa vật lý); SEC-044 thiết kế ST trên thiết bị và API sau logout; SEC-045 IT Frontend với stub/API ISO. Không nâng kết quả thực thi PARTIAL/PARTIAL/FAIL. Chưa xác minh script thiết bị thật; ST SEC-016/018 vẫn UNVERIFIED.

| Condition | Mức | TC | Thiết kế | Căn cứ |
|---|---|---|---|---|---|
| COND-SEC-017 | ST | TC-SEC-044 | FULL | Thiết kế logout trên thiết bị, xóa token, mở lại app, API phiên cũ 401; thực thi PARTIAL |
| COND-SEC-018 | IT | TC-SEC-045 | FULL | Stub/API ISO, 401 phiên hiện tại và phản hồi muộn; thực thi FAIL |

### Rà ngược Frontend ACC — 40 TC

Nguồn 11c-frontend-acc-risk-cases.md và 10a-test-conditions.md. Chỉ đóng góp PARTIAL FE, không xác nhận server. Chưa liên kết UT013/014/015/017 và IT169/176/177/178/181/182/186/187/190/191: oracle về race, retry, no-op, transport hoặc trạng thái UI chưa tương ứng điều kiện nghiệp vụ cụ thể; cần rà yêu cầu/rủi ro riêng. Không suy một request thành chống trùng DB.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-ACC-106 | TC-IT-ACC-158 | IT | PARTIAL | Form chấp nhận số dư trống, chưa xác minh 201/DB |
| COND-ACC-007 | TC-IT-ACC-159 | IT | PARTIAL | Tên rỗng không request |
| COND-ACC-018 | TC-IT-ACC-160 | IT | PARTIAL | Ngân hàng rỗng không request |
| COND-ACC-023 | TC-IT-ACC-161 | IT | PARTIAL | Số tài khoản rỗng không request |
| COND-ACC-030 | TC-IT-ACC-162 | IT | PARTIAL | Payload 0 |
| COND-ACC-031 | TC-IT-ACC-163 | IT | PARTIAL | Payload 0.01 |
| COND-ACC-032 | TC-IT-ACC-164 | IT | PARTIAL | Payload biên trên |
| COND-ACC-033 | TC-IT-ACC-165 | IT | PARTIAL | Không request với -0.01 |
| COND-ACC-034 | TC-IT-ACC-166 | IT | PARTIAL | Không request vượt biên |
| COND-ACC-035 | TC-IT-ACC-167 | IT | PARTIAL | Không request 0.001 |
| COND-ACC-036 | TC-IT-ACC-168 | IT | PARTIAL | Không request abc |
| COND-ACC-008 | TC-IT-ACC-170 | IT | PARTIAL | Fake 422 đúng trường |
| COND-ACC-019 | TC-IT-ACC-171 | IT | PARTIAL | Fake 422 đúng trường |
| COND-ACC-024 | TC-IT-ACC-172 | IT | PARTIAL | Fake 422 đúng trường |
| COND-ACC-143 | TC-IT-ACC-173 | IT | PARTIAL | Query ACTIVE, chưa kiểm tra lọc server |
| COND-ACC-144 | TC-IT-ACC-174 | IT | PARTIAL | Query INACTIVE page 1 |
| COND-ACC-064 | TC-IT-ACC-174 | IT | PARTIAL | Query INACTIVE page 1 |
| COND-ACC-072 | TC-IT-ACC-175 | IT | PARTIAL | Query per_page 100 page 1 |
| COND-ACC-064 | TC-IT-ACC-175 | IT | PARTIAL | Query per_page 100 page 1 |
| COND-ACC-049 | TC-IT-ACC-179 | IT | PARTIAL | PATCH chỉ tên |
| COND-ACC-058 | TC-IT-ACC-180 | IT | PARTIAL | PATCH ACTIVE và refresh |
| COND-ACC-053 | TC-IT-ACC-183 | IT | PARTIAL | PATCH INACTIVE, chưa kiểm tra lịch sử |
| COND-ACC-058 | TC-IT-ACC-184 | IT | PARTIAL | PATCH ACTIVE, chưa thử sử dụng |
| COND-ACC-054 | TC-IT-ACC-185 | IT | PARTIAL | Ẩn nút CASH |
| COND-ACC-144 | TC-IT-ACC-188 | IT | PARTIAL | UI chỉ id INACTIVE |
| COND-ACC-147 | TC-IT-ACC-189 | IT | PARTIAL | Empty state khi filter INACTIVE rỗng |
| COND-ACC-072 | TC-IT-ACC-192 | IT | PARTIAL | Lookup per_page 100 |
| COND-ACC-087 | TC-UT-ACC-016 | UT | PARTIAL | Giữ chuỗi 00123, chưa thử trim |

### Rà ngược BUD Frontend

Nguồn 11g-frontend-bud-test-cases.md. Chỉ đóng góp FE; không suy stub thành oracle server. UT026 không chứng minh tự xung đột; UT034 không đo daily null; IT138/141 không cô lập trùng toàn kỳ; IT149/151 không nêu độ dài 101; IT176 response sai không tương đương từ chối input. Các TC còn lại chưa đủ căn cứ Condition cụ thể.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-BUD-013 | TC-UT-BUD-016 | UT | PARTIAL | Parse ngày hợp lệ, không kiểm tra tạo |
| COND-BUD-017 | TC-UT-BUD-016 | UT | PARTIAL | Parse ngày hợp lệ, không kiểm tra tạo |
| COND-BUD-015 | TC-UT-BUD-020 | UT | PARTIAL | Parse ngày không tồn tại |
| COND-BUD-113 | TC-UT-BUD-025 | UT | PARTIAL | Payload chỉ hạn mức |
| COND-BUD-089 | TC-UT-BUD-031 | UT | PARTIAL | Segment overAllocated với spent 800 goal 400 limit 1000 |
| COND-BUD-104 | TC-UT-BUD-031 | UT | PARTIAL | Segment overAllocated với spent 800 goal 400 limit 1000 |
| COND-BUD-007 | TC-UT-BUD-032 | UT | PARTIAL | Hiển thị biên tiền không overflow |
| COND-BUD-143 | TC-IT-BUD-146 | IT | PARTIAL | Stub 409 khi reactivate |
| COND-BUD-120 | TC-IT-BUD-152 | IT | PARTIAL | GET filter ACTIVE và ID |
| COND-BUD-165 | TC-IT-BUD-152 | IT | PARTIAL | GET filter ACTIVE và ID |
| COND-BUD-165 | TC-IT-BUD-153 | IT | PARTIAL | GET INACTIVE và ID |
| COND-BUD-056 | TC-IT-BUD-161 | IT | PARTIAL | Render fixture metric và ID, không tính server |
| COND-BUD-068 | TC-IT-BUD-161 | IT | PARTIAL | Render fixture metric và ID, không tính server |
| COND-BUD-086 | TC-IT-BUD-161 | IT | PARTIAL | Render fixture metric và ID, không tính server |
| COND-BUD-087 | TC-IT-BUD-161 | IT | PARTIAL | Render fixture metric và ID, không tính server |
| COND-BUD-092 | TC-IT-BUD-161 | IT | PARTIAL | Render fixture metric và ID, không tính server |
| COND-BUD-110 | TC-IT-BUD-161 | IT | PARTIAL | Render fixture metric và ID, không tính server |
| COND-BUD-079 | TC-IT-BUD-168 | IT | PARTIAL | Hiển thị hai mục tiêu, chưa xác minh tổng |
| COND-BUD-110 | TC-IT-BUD-174 | IT | PARTIAL | Response ID sai không được hiển thị |
| COND-BUD-007 | TC-IT-BUD-175 | IT | PARTIAL | Render tiền tối đa |
| COND-BUD-061 | TC-IT-BUD-178 | IT | PARTIAL | Refresh sau sửa chi, stub summary |
| COND-BUD-146 | TC-IT-BUD-181 | IT | PARTIAL | Refresh sau sửa goal, stub allocation |
| COND-BUD-110 | TC-IT-BUD-186 | IT | PARTIAL | Route đúng ID |

### Rà ngược AUT, REC, SAV Frontend

Nguồn 11b-frontend-test-cases.md, 11c-rec-frontend-test-cases.md, 11h-frontend-sav-test-cases.md. Chỉ đóng góp PARTIAL; characterization REC không xác nhận oracle từ chối. CAT/TXN còn lại chưa đủ Condition tương ứng; không suy hủy dialog thành hủy giao dịch, refresh thành tính toán nghiệp vụ.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-AUT-068 | TC-UT-AUT-035 | UT | PARTIAL | Confirmation khác password, không mutation |
| COND-SEC-016 | TC-UT-AUT-017 | UT | PARTIAL | Restore từ storage mock, không chứng minh secure storage vật lý |
| COND-SEC-018 | TC-IT-AUT-095 | IT | PARTIAL | 401 rồi login B, kiểm tra cache A và token B |
| COND-REC-005 | TC-UT-REC-036 | UT | PARTIAL | 101 ký tự, characterization không oracle chặn |
| COND-REC-013 | TC-UT-REC-037 | UT | PARTIAL | Âm, characterization |
| COND-REC-012 | TC-UT-REC-038 | UT | PARTIAL | Zero, characterization |
| COND-REC-074 | TC-IT-REC-789 | IT | PARTIAL | Hiển thị fixture chi tiết, không chứng minh đúng chủ |
| COND-SAV-082 | TC-IT-SAV-133 | IT | PARTIAL | POST không saved_amount |
| COND-SAV-092 | TC-IT-SAV-144 | IT | PARTIAL | Cancel đúng ID và UI, chưa xác minh giải phóng |
| COND-SAV-084 | TC-IT-SAV-149 | IT | PARTIAL | Detail fixture đúng tên |
| COND-SAV-171 | TC-IT-SAV-152 | IT | PARTIAL | Deduplicate goal IDs trên FE |
| COND-SAV-025 | TC-IT-SAV-154 | IT | PARTIAL | Join nguồn và giá trị fixture |

### Đối soát cuối các liên kết rõ ràng

Nguồn 11b-system-test-cases.md và 11-rpt-test-cases.md. FULL chỉ thiết kế; không thay đổi thực thi.

| Condition | TC | Mức | Thiết kế | Căn cứ |
|---|---|---|---|---|
| COND-ACC-025 | TC-ST-ACC-008 | ST | FULL | Trùng ngân hàng và số tài khoản, chỉ một nguồn |
| COND-TXN-011 | TC-ST-TXN-008 | ST | FULL | Chi 0 bị từ chối, không đổi dữ liệu |
| COND-AUT-005 | TC-ST-REL-010 | ST | PARTIAL | Nhấn liên tục, không trùng user; chưa xác minh hai request đồng thời |
| COND-RPT-004 | TC-IT-RPT-007 | IT | FULL | Đổi kỳ, ba chỉ tiêu snapshot không đổi |
| COND-RPT-017 | TC-IT-RPT-012 | IT | FULL | Thu 200 chi 500, net -300 |
