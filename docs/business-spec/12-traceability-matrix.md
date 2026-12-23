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
