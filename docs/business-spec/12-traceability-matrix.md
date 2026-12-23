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
| COND-AUT-003 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | TC-IT-AUT-060, TC-UT-AUT-009 | Đầy đủ (backend) | — |
| COND-AUT-004 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04 | TC-IT-AUT-003, TC-UT-AUT-009 | Đầy đủ (backend) | — |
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
| COND-ACC-059 | FR-ACC-04, BR-ACC-12 | — | Chờ ánh xạ liên module | SAV; chưa cấp TC chính thức |
| COND-ACC-060 | FR-ACC-04, BR-ACC-12 | — | Chờ ánh xạ liên module | SAV; chưa cấp TC chính thức |
| COND-ACC-061 | FR-ACC-04, BR-ACC-12 | — | Chờ ánh xạ liên module | SAV; chưa cấp TC chính thức |
| COND-ACC-062 | FR-ACC-04, BR-ACC-12 | — | Chờ ánh xạ liên module | SAV; chưa cấp TC chính thức |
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
| COND-CAT-007 | FR-CAT-02, FR-CAT-03, DC-CAT-01 | TC-IT-CAT-007, TC-IT-CAT-074 | Đã ánh xạ | — |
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
| COND-CAT-022 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-05, DC-CAT-04 | TC-IT-CAT-025, TC-IT-CAT-083 | Đã ánh xạ | — |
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

66/67 ánh xạ backend, 1 chờ System Test. Chưa thực thi. Các quy tắc CAT-01/02 chưa đồng bộ BR/DC không tính thêm vào mẫu số 67.

### AUT — Truy vết thực thi đợt 51260242722

Kết quả tạm thời theo Test Execution: 69 PASS, 2 FAIL, 12 chờ đối soát fixture test cũ. Không thay đổi ánh xạ yêu cầu thiết kế. [Bằng chứng](https://github.com/mpiceus/finmate/actions/runs/51260242722/artifacts/17632590768).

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
| TC-IT-AUT-001 | Chờ đối soát fixture | — |
| TC-IT-AUT-002 | PASS | — |
| TC-IT-AUT-003 | PASS | — |
| TC-IT-AUT-004 | PASS | Assertion dữ liệu đạt; HTTP 500 cần điều tra |
| TC-IT-AUT-005 | PASS | — |
| TC-IT-AUT-006 | FAIL | DEF-AUT-001 |
| TC-IT-AUT-007 | PASS | — |
| TC-IT-AUT-008 | PASS | — |
| TC-IT-AUT-009 | PASS | — |
| TC-IT-AUT-010 | Chờ đối soát fixture | — |
| TC-IT-AUT-011 | Chờ đối soát fixture | — |
| TC-IT-AUT-012 | Chờ đối soát fixture | — |
| TC-IT-AUT-013 | Chờ đối soát fixture | — |
| TC-IT-AUT-014 | Chờ đối soát fixture | — |
| TC-IT-AUT-015 | PASS | — |
| TC-IT-AUT-016 | Chờ đối soát fixture | — |
| TC-IT-AUT-017 | PASS | — |
| TC-IT-AUT-018 | PASS | — |
| TC-IT-AUT-019 | PASS | — |
| TC-IT-AUT-020 | Chờ đối soát fixture | — |
| TC-IT-AUT-021 | Chờ đối soát fixture | — |
| TC-IT-AUT-022 | PASS | — |
| TC-IT-AUT-023 | PASS | — |
| TC-IT-AUT-024 | PASS | — |
| TC-IT-AUT-025 | PASS | — |
| TC-IT-AUT-026 | PASS | — |
| TC-IT-AUT-027 | PASS | — |
| TC-IT-AUT-028 | Chờ đối soát fixture | — |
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
| TC-IT-AUT-048 | Chờ đối soát fixture | — |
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
| TC-IT-AUT-059 | Chờ đối soát fixture | — |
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
