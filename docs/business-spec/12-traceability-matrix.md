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

FR-AUT-03, FR-AUT-04, FR-AUT-07, FR-AUT-08: chưa bao phủ (NC-03, chưa triển khai). 48/53 đầy đủ, 5/53 một phần ở phạm vi thiết kế backend; chưa thực thi. System Test theo dõi riêng.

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
