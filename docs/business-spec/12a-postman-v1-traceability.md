# Postman V1 — đối soát TC và minh chứng

80 ID duy nhất từ collection testing/api; tất cả tồn tại trong tài liệu TC. 61 ID xuất hiện trực tiếp trong RTM trung tâm, 19 chưa xuất hiện trực tiếp; bảng bổ sung này nối về TC gốc, không tự suy diễn coverage condition. Tags lấy từ dòng TC chính xác, không có tag ghi —. PASS HTTP chỉ trong phạm vi HTTP, PARTIAL không thay verdict PHPUnit. V2 NOT RUN.

| TC | Yêu cầu/condition từ dòng TC | RTM trung tâm trước bổ sung | KQ HTTP | DEF |
|---|---|---|---|---|
| TC-IT-AUT-001 | FR-AUT-01, BR-AUT-01, DC-AUT-03, DC-AUT-04, DC-AUT-02, DC-AUT-06, COND-AUT-001, COND-AUT-012, COND-AUT-022 | Có | PARTIAL | — |
| TC-IT-AUT-006 | FR-AUT-01, DC-AUT-01, COND-AUT-011 | Có | FAIL | DEF-AUT-001 |
| TC-IT-AUT-016 | FR-AUT-05, BR-AUT-02, DC-AUT-07, COND-AUT-031 | Có | PASS HTTP | — |
| TC-IT-AUT-017 | FR-AUT-05, BR-AUT-02, DC-AUT-07, COND-AUT-032 | Có | PARTIAL | — |
| TC-IT-AUT-020 | FR-AUT-09, FR-AUT-10, BR-AUT-03, BR-AUT-04, DC-AUT-10, FR-SEC-02, COND-AUT-036, COND-AUT-039 | Có | PASS HTTP | — |
| TC-IT-AUT-028 | FR-AUT-11, BR-AUT-06, FR-SEC-05, COND-AUT-051, COND-AUT-052 | Có | PARTIAL | — |
| TC-IT-ACC-003 | FR-ACC-02, DC-ACC-02, COND-ACC-010 | Có | PARTIAL | — |
| TC-IT-ACC-025 | DC-ACC-04 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-ACC-004 | FR-ACC-02, DC-ACC-02, COND-ACC-011 | Có | PARTIAL | — |
| TC-IT-ACC-012 | FR-ACC-02, DC-ACC-01, COND-ACC-009 | Có | PARTIAL | — |
| TC-IT-ACC-026 | FR-ACC-02, BR-ACC-04, DC-ACC-05, COND-ACC-025 | Có | PARTIAL | — |
| TC-IT-ACC-038 | FR-ACC-02, DC-ACC-06, COND-ACC-033 | Có | PARTIAL | — |
| TC-IT-ACC-043 | FR-ACC-02, FR-ACC-06, BR-ACC-05, DC-ACC-07, DC-COM-07, FR-SEC-06, COND-ACC-037, COND-ACC-083 | Có | PARTIAL | — |
| TC-IT-ACC-061 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08, COND-ACC-049 | Có | PARTIAL | — |
| TC-IT-ACC-062 | FR-ACC-06, BR-ACC-07, BR-ACC-08, DC-ACC-08, COND-ACC-050 | Có | PARTIAL | — |
| TC-IT-ACC-146 | FR-SEC-02 | Bổ sung liên kết TC gốc | PASS HTTP | — |
| TC-IT-ACC-147 | FR-SEC-02 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-CAT-002 | FR-CAT-01, BR-CAT-01, COND-CAT-003 | Có | PARTIAL | — |
| TC-IT-CAT-009 | FR-CAT-02, FR-CAT-03, DC-CAT-01, COND-CAT-009 | Có | PARTIAL | — |
| TC-IT-CAT-012 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07, COND-CAT-010, COND-CAT-035 | Có | PARTIAL | — |
| TC-IT-CAT-013 | FR-CAT-02, FR-CAT-03, BR-CAT-02, DC-CAT-02, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06, COND-CAT-011, COND-CAT-025 | Có | PARTIAL | — |
| TC-IT-CAT-029 | FR-CAT-02, FR-CAT-04, BR-CAT-05, DC-CAT-07, COND-CAT-036 | Có | PARTIAL | — |
| TC-IT-CAT-032 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06, COND-CAT-026 | Có | PARTIAL | — |
| TC-IT-CAT-033 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06, COND-CAT-027 | Có | PARTIAL | — |
| TC-IT-CAT-042 | FR-CAT-02, FR-CAT-03, FR-CAT-04, BR-CAT-03, BR-CAT-04, BR-CAT-09, DC-CAT-05, DC-CAT-06, COND-CAT-031 | Có | PARTIAL | — |
| TC-IT-CAT-086 | FR-CAT-04, BR-CAT-08, DC-CAT-08, COND-CAT-038 | Có | PARTIAL | — |
| TC-IT-CAT-092 | FR-CAT-04, BR-CAT-08, DC-CAT-08, COND-CAT-037 | Có | PASS HTTP | — |
| TC-IT-CAT-093 | FR-CAT-05, BR-CAT-06, BR-CAT-07, DC-CAT-09, FR-REL-04, COND-CAT-039 | Có | PASS HTTP | — |
| TC-IT-TXN-001 | FR-TXN-01, BR-TXN-01, BR-TXN-06, DC-TXN-02, FR-TXN-02, FR-TXN-03, COND-TXN-001, COND-TXN-002, COND-TXN-024 | Có | PARTIAL | — |
| TC-IT-TXN-007 | — | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-TXN-016 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-02, DC-TXN-03, COND-TXN-011 | Có | PARTIAL | — |
| TC-IT-TXN-002 | FR-TXN-02, BR-TXN-01, BR-TXN-07, DC-TXN-02, FR-TXN-01, FR-TXN-03, BR-TXN-03, DC-TXN-01, COND-TXN-003, COND-TXN-004, COND-TXN-025, COND-TXN-016 | Có | PARTIAL | — |
| TC-IT-TXN-008 | FR-TXN-03, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24, FR-REL-01, COND-TXN-044 | Có | PARTIAL | — |
| TC-IT-TXN-003 | FR-TXN-03, BR-TXN-01, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, DC-TXN-02, FR-TXN-01, FR-TXN-02, DC-TXN-07, DC-TXN-08, BR-TXN-24, FR-REL-01, COND-TXN-005, COND-TXN-006, COND-TXN-026, COND-TXN-037, COND-TXN-047 | Có | PARTIAL | — |
| TC-IT-TXN-037 | FR-TXN-10, BR-TXN-15, BR-TXN-23, DC-TXN-19, FR-REL-02, COND-TXN-068 | Có | PARTIAL | — |
| TC-IT-TXN-051 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, FR-REL-02, COND-TXN-078 | Có | PARTIAL | — |
| TC-IT-TXN-055 | FR-TXN-17, BR-TXN-16, BR-TXN-17, BR-TXN-20, FR-REL-02, COND-TXN-080 | Có | PARTIAL | — |
| TC-IT-TXN-078 | FR-TXN-01, FR-TXN-02, FR-TXN-03, BR-TXN-03, DC-TXN-01, COND-TXN-022 | Có | PARTIAL | — |
| TC-IT-TXN-144 | FR-TXN-11, FR-TXN-12, BR-TXN-03, FR-SEC-02, COND-TXN-085 | Có | PASS HTTP | — |
| TC-IT-REC-013 | COND-REC-008, FR-REC-01, BR-REC-03, DC-REC-02 | Có | PARTIAL | — |
| TC-IT-REC-022 | COND-REC-012, FR-REC-01, DC-REC-03 | Có | PARTIAL | — |
| TC-IT-REC-039 | COND-REC-019, FR-REC-01, BR-REC-04, DC-REC-04 | Có | PARTIAL | — |
| TC-IT-REC-012 | COND-REC-007, FR-REC-01, BR-REC-03, DC-REC-02 | Có | PARTIAL | — |
| TC-IT-REC-266 | COND-REC-058, FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | Có | PARTIAL | — |
| TC-IT-REC-278 | COND-REC-061, FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | Có | PARTIAL | — |
| TC-IT-REC-151 | COND-REC-051, FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, FR-REL-03 | Có | PARTIAL | — |
| TC-IT-REC-230 | COND-REC-052, FR-REC-03, BR-REC-07, BR-REC-08, DC-REC-09, DC-REC-10, DC-REC-11, FR-REL-03 | Có | PASS HTTP | — |
| TC-IT-REC-270 | COND-REC-059, FR-REC-04, FR-REC-05, BR-REC-09, BR-REC-10 | Có | PASS HTTP | — |
| TC-IT-REC-251 | COND-REC-078, FR-REC-03, BR-REC-14 | Có | PASS HTTP | — |
| TC-IT-REC-253 | COND-REC-079, FR-REC-03, BR-REC-14 | Có | PASS HTTP | — |
| TC-IT-BUD-010 | COND-BUD-008, FR-BUD-01, BR-BUD-01, DC-BUD-02 | Có | PARTIAL | — |
| TC-IT-BUD-052 | COND-BUD-067, COND-BUD-139, FR-BUD-06, BR-BUD-09, DC-BUD-06, FR-REL-02, FR-BUD-01, DC-COM-07, FR-SEC-06 | Có | PARTIAL | — |
| TC-IT-BUD-053 | COND-BUD-067, FR-BUD-06, BR-BUD-09, DC-BUD-06, FR-REL-02 | Có | FAIL | DEF-BUD-001 |
| TC-IT-BUD-054 | COND-BUD-067, FR-BUD-06, BR-BUD-09, DC-BUD-06, FR-REL-02 | Có | FAIL | DEF-BUD-001 |
| TC-IT-BUD-069 | COND-BUD-041, COND-BUD-060, COND-BUD-061, COND-BUD-062, COND-BUD-063, COND-BUD-064, COND-BUD-065, COND-BUD-070, COND-BUD-101, FR-BUD-06, BR-BUD-04, BR-BUD-05, BR-BUD-09, DC-BUD-06, FR-REL-02, FR-BUD-09, BR-BUD-08, FR-BUD-13, BR-BUD-12, FR-REL-06 | Có | PASS HTTP | — |
| TC-IT-BUD-065 | COND-BUD-048, FR-BUD-06, BR-BUD-04, BR-BUD-05 | Có | PASS HTTP | — |
| TC-IT-BUD-068 | COND-BUD-054, FR-BUD-06, BR-BUD-04, BR-BUD-05 | Có | PASS HTTP | — |
| TC-IT-BUD-071 | COND-BUD-052, COND-BUD-053, COND-BUD-084, FR-BUD-06, BR-BUD-04, BR-BUD-05, FR-BUD-12, BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | Có | PASS HTTP | — |
| TC-IT-BUD-062 | COND-BUD-042, COND-BUD-047, COND-BUD-051, FR-BUD-06, BR-BUD-04, BR-BUD-05 | Có | PARTIAL | — |
| TC-IT-BUD-048 | COND-BUD-117, COND-BUD-118, COND-BUD-150, FR-BUD-11, BR-BUD-14, FR-REL-04, FR-BUD-08 | Có | PARTIAL | — |
| TC-IT-SAV-001 | COND-SAV-097, COND-SAV-194, FR-SAV-10, BR-SAV-18, FR-REL-06 | Bổ sung liên kết TC gốc | FAIL | DEF-SAV-001 |
| TC-IT-SAV-004 | COND-SAV-016, COND-SAV-099, COND-SAV-021, FR-SAV-01, BR-SAV-02, DC-SAV-04, FR-SAV-10, BR-SAV-18, FR-REL-06, DC-SAV-05 | Bổ sung liên kết TC gốc | PASS HTTP | — |
| TC-IT-SAV-007 | COND-SAV-043, COND-SAV-025, COND-SAV-046, COND-SAV-049, COND-SAV-053, FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, FR-REL-02, BR-SAV-06, DC-SAV-06, FR-SAV-03, BR-SAV-30, DC-SAV-08, DC-SAV-09, BR-SAV-32 | Có | PARTIAL | — |
| TC-IT-SAV-009 | COND-SAV-038, FR-SAV-02, BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25, FR-REL-02 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-SAV-011 | COND-SAV-028, FR-SAV-02, BR-SAV-06, DC-SAV-06 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-SAV-016 | COND-SAV-063, COND-SAV-064, COND-SAV-066, COND-SAV-068, COND-SAV-071, COND-SAV-072, COND-SAV-053, FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, FR-REL-02, FR-SAV-02, BR-SAV-30, BR-SAV-32, DC-SAV-08 | Có | PARTIAL | — |
| TC-IT-SAV-017 | COND-SAV-065, COND-SAV-067, FR-SAV-03, BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31, DC-SAV-11, FR-REL-02 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-SAV-025 | COND-SAV-120, COND-SAV-123, COND-SAV-125, COND-SAV-133, COND-SAV-137, COND-SAV-149, COND-SAV-152, COND-SAV-081, COND-SAV-101, FR-SAV-14, BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29, DC-SAV-13, FR-REL-07, DC-SAV-14, DC-SAV-15, DC-SAV-17, DC-SAV-18, FR-SAV-05, BR-SAV-13, BR-SAV-14, BR-SAV-15, DC-SAV-12, FR-REL-06, FR-SAV-10, BR-SAV-18 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-SAV-035 | COND-SAV-092, COND-SAV-093, COND-SAV-094, COND-SAV-096, COND-SAV-101, FR-SAV-09, BR-SAV-24, BR-SAV-28, FR-REL-02, FR-SAV-10, BR-SAV-18, FR-REL-06 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-SAV-053 | COND-SAV-085, FR-SAV-06, FR-SAV-07, BR-SAV-03, FR-SEC-02 | Bổ sung liên kết TC gốc | PASS HTTP | — |
| TC-IT-RPT-001 | COND-RPT-112, FR-RPT-08, BR-RPT-02, DC-RPT-05 | Có | FAIL | DEF-RPT-001 |
| TC-IT-RPT-009 | COND-RPT-006, COND-RPT-007, COND-RPT-010, COND-RPT-011, COND-RPT-012, COND-RPT-015, COND-RPT-016, COND-RPT-023, COND-RPT-99, FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17, FR-RPT-05, BR-RPT-13, BR-RPT-14 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-RPT-015 | COND-RPT-027, COND-RPT-029, COND-RPT-033, COND-RPT-052, FR-RPT-06, BR-RPT-08, BR-RPT-09, DC-RPT-04 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-RPT-022 | COND-RPT-034, COND-RPT-041, COND-RPT-042, FR-RPT-08, BR-RPT-12, DC-RPT-01, DC-RPT-02 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-RPT-039 | COND-RPT-076, COND-RPT-077, COND-RPT-078, COND-RPT-079, COND-RPT-080, FR-RPT-15, BR-RPT-20 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-RPT-047 | COND-RPT-084, COND-RPT-085, COND-RPT-086, COND-RPT-087, FR-RPT-17, BR-RPT-22 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-RPT-045 | COND-RPT-061, COND-RPT-062, FR-RPT-09, BR-RPT-10, BR-RPT-24 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-RPT-005 | COND-RPT-088, COND-RPT-110, FR-RPT-18, BR-RPT-23 | Có | FAIL | DEF-RPT-004 |
| TC-IT-RPT-050 | COND-RPT-081, COND-RPT-082, COND-RPT-083, FR-RPT-16, BR-RPT-21 | Bổ sung liên kết TC gốc | PARTIAL | — |
| TC-IT-RPT-003 | COND-RPT-113, FR-RPT-02, FR-RPT-03, FR-RPT-04, BR-RPT-04, BR-RPT-05, BR-RPT-07 | Có | FAIL | DEF-RPT-002 |

Nguồn TC: [chung](11-test-cases.md), [SAV](11-sav-test-cases.md), [RPT](11-rpt-test-cases.md). [Run và giới hạn](10e-postman-testing.md). Các dòng chưa có tag cần audit condition riêng; không tăng coverage thiết kế hoặc thực thi toàn hệ thống. 16 PASS HTTP, 57 PARTIAL, 7 FAIL; phân loại bảo thủ, cần giữ nguyên verdict gốc. XML local chưa audit lại toàn bộ 8 file trong lượt này.

## Chỉ mục minh chứng local theo TC
Không upload XML/metadata/ảnh lên Git. Run ID lấy từ lịch sử thực thi đã ghi nhận; đường dẫn theo quy ước runner, không xác nhận tồn tại trên ổ D: từ xa. Mỗi thư mục chứa `<Run ID>.xml` và `metadata.json`; ảnh nếu có lưu cùng run, chưa xác minh tên ảnh. Tìm testsuite trong XML theo tên request bên dưới; setup/teardown và diagnostic liên quan xem toàn bộ XML của run. Không coi tên request là xác nhận từng assertion đã chạy nếu chưa mở XML.

| Module | Run ID | Thư mục local |
|---|---|---|
| AUT | AUT-V1-20261227-091959-960-1574e382 | `D:/finmate-evidence/V1/API/AUT/AUT-V1-20261227-091959-960-1574e382/` |
| ACC | ACC-V1-20261227-092732-446-01bb328d | `D:/finmate-evidence/V1/API/ACC/ACC-V1-20261227-092732-446-01bb328d/` |
| CAT | CAT-V1-20261227-093622-868-e6834df4 | `D:/finmate-evidence/V1/API/CAT/CAT-V1-20261227-093622-868-e6834df4/` |
| TXN | TXN-V1-20261227-094908-729-5ea10ff5 | `D:/finmate-evidence/V1/API/TXN/TXN-V1-20261227-094908-729-5ea10ff5/` |
| REC | REC-V1-20261227-100704-355-e16ef569 | `D:/finmate-evidence/V1/API/REC/REC-V1-20261227-100704-355-e16ef569/` |
| BUD | BUD-V1-20261227-105924-346-67f2bf6d | `D:/finmate-evidence/V1/API/BUD/BUD-V1-20261227-105924-346-67f2bf6d/` |
| SAV | SAV-V1-20261227-130149-374-c2e8630d | `D:/finmate-evidence/V1/API/SAV/SAV-V1-20261227-130149-374-c2e8630d/` |
| RPT | RPT-V1-20261227-132511-353-e74295c7 | `D:/finmate-evidence/V1/API/RPT/RPT-V1-20261227-132511-353-e74295c7/` |

| TC | Run (tra bảng trên) | Tên request trong collection để tìm testsuite XML |
|---|---|---|
| TC-IT-AUT-001 | AUT | `AUT / TC-IT-AUT-001 \| register A (HTTP partial)` |
| TC-IT-AUT-006 | AUT | `AUT / TC-IT-AUT-006 \| numeric name (HTTP partial)` |
| TC-IT-AUT-016 | AUT | `AUT / TC-IT-AUT-016 \| login A`; `AUT / TC-IT-AUT-016 \| verify login token` |
| TC-IT-AUT-017 | AUT | `AUT / TC-IT-AUT-017 \| wrong password (HTTP partial)` |
| TC-IT-AUT-020 | AUT | `AUT / TC-IT-AUT-020 \| users/me`; `AUT / TC-IT-AUT-020 \| auth/me` |
| TC-IT-AUT-028 | AUT | `AUT / TC-IT-AUT-028 \| logout (HTTP partial)`; `AUT / TC-IT-AUT-028 \| revoked token (HTTP partial)` |
| TC-IT-ACC-003 | ACC | `ACC / TC-IT-ACC-003 \| create regular` |
| TC-IT-ACC-025 | ACC | `ACC / TC-IT-ACC-025 \| leading zero` |
| TC-IT-ACC-004 | ACC | `ACC / TC-IT-ACC-004 \| create savings` |
| TC-IT-ACC-012 | ACC | `ACC / TC-IT-ACC-012 \| numeric name` |
| TC-IT-ACC-026 | ACC | `ACC / TC-IT-ACC-026 \| duplicate` |
| TC-IT-ACC-038 | ACC | `ACC / TC-IT-ACC-038 \| negative balance` |
| TC-IT-ACC-043 | ACC | `ACC / TC-IT-ACC-043 \| injected balance` |
| TC-IT-ACC-061 | ACC | `ACC / TC-IT-ACC-061 \| rename` |
| TC-IT-ACC-062 | ACC | `ACC / TC-IT-ACC-062 \| update initial balance` |
| TC-IT-ACC-146 | ACC | `ACC / TC-IT-ACC-146 \| A reads B` |
| TC-IT-ACC-147 | ACC | `ACC / TC-IT-ACC-147 \| A patches B`; `ACC / TC-IT-ACC-147 \| B verifies unchanged` |
| TC-IT-CAT-002 | CAT | `CAT / TC-IT-CAT-002 \| defaults A`; `CAT / TC-IT-CAT-002 \| defaults B` |
| TC-IT-CAT-009 | CAT | `CAT / TC-IT-CAT-009 \| numeric name` |
| TC-IT-CAT-012 | CAT | `CAT / TC-IT-CAT-012 \| income` |
| TC-IT-CAT-013 | CAT | `CAT / TC-IT-CAT-013 \| expense root` |
| TC-IT-CAT-029 | CAT | `CAT / TC-IT-CAT-029 \| income need` |
| TC-IT-CAT-032 | CAT | `CAT / TC-IT-CAT-032 \| child` |
| TC-IT-CAT-033 | CAT | `CAT / TC-IT-CAT-033 \| foreign parent` |
| TC-IT-CAT-042 | CAT | `CAT / TC-IT-CAT-042 \| cycle` |
| TC-IT-CAT-086 | CAT | `CAT / TC-IT-CAT-086 \| change type` |
| TC-IT-CAT-092 | CAT | `CAT / TC-IT-CAT-092 \| rename and icon`; `CAT / TC-IT-CAT-092 \| read back` |
| TC-IT-CAT-093 | CAT | `CAT / TC-IT-CAT-093 \| deactivate`; `CAT / TC-IT-CAT-093 \| read inactive` |
| TC-IT-TXN-001 | TXN | `TXN / TC-IT-TXN-001 \| income`; `TXN / TC-IT-TXN-001 \| balance txIncomeAcc` |
| TC-IT-TXN-007 | TXN | `TXN / TC-IT-TXN-007 \| insufficient`; `TXN / TC-IT-TXN-007 \| balance txExpenseAcc` |
| TC-IT-TXN-016 | TXN | `TXN / TC-IT-TXN-016 \| zero` |
| TC-IT-TXN-002 | TXN | `TXN / TC-IT-TXN-002 \| expense`; `TXN / TC-IT-TXN-002 \| balance txExpenseAcc` |
| TC-IT-TXN-008 | TXN | `TXN / TC-IT-TXN-008 \| transfer category` |
| TC-IT-TXN-003 | TXN | `TXN / TC-IT-TXN-003 \| transfer`; `TXN / TC-IT-TXN-003 \| balance txA`; `TXN / TC-IT-TXN-003 \| balance txB` |
| TC-IT-TXN-037 | TXN | `TXN / TC-IT-TXN-037 \| update transfer`; `TXN / TC-IT-TXN-037 \| balance txA`; `TXN / TC-IT-TXN-037 \| balance txB` |
| TC-IT-TXN-051 | TXN | `TXN / TC-IT-TXN-051 \| cancel`; `TXN / TC-IT-TXN-051 \| balance txA`; `TXN / TC-IT-TXN-051 \| balance txB` |
| TC-IT-TXN-055 | TXN | `TXN / TC-IT-TXN-055 \| cancel again` |
| TC-IT-TXN-078 | TXN | `TXN / TC-IT-TXN-078 \| foreign account` |
| TC-IT-TXN-144 | TXN | `TXN / TC-IT-TXN-144 \| B reads A` |
| TC-IT-REC-013 | REC | `REC / TC-IT-REC-013 \| transfer` |
| TC-IT-REC-022 | REC | `REC / TC-IT-REC-022 \| zero` |
| TC-IT-REC-039 | REC | `REC / TC-IT-REC-039 \| foreign account` |
| TC-IT-REC-012 | REC | `REC / TC-IT-REC-012 \| create`; `REC / TC-IT-REC-012 \| balance`; `REC / TC-IT-REC-012 \| no transaction` |
| TC-IT-REC-266 | REC | `REC / TC-IT-REC-266 \| skip`; `REC / TC-IT-REC-266 \| balance` |
| TC-IT-REC-278 | REC | `REC / TC-IT-REC-278 \| reopen`; `REC / TC-IT-REC-278 \| balance` |
| TC-IT-REC-151 | REC | `REC / TC-IT-REC-151 \| confirm`; `REC / TC-IT-REC-151 \| balance` |
| TC-IT-REC-230 | REC | `REC / TC-IT-REC-230 \| repeat`; `REC / TC-IT-REC-230 \| balance`; `REC / TC-IT-REC-230 \| single transaction` |
| TC-IT-REC-270 | REC | `REC / TC-IT-REC-270 \| skip confirmed`; `REC / TC-IT-REC-270 \| unchanged`; `REC / TC-IT-REC-270 \| balance` |
| TC-IT-REC-251 | REC | `REC / TC-IT-REC-251 \| cancel transaction`; `REC / TC-IT-REC-251 \| cancelled`; `REC / TC-IT-REC-251 \| pending`; `REC / TC-IT-REC-251 \| balance` |
| TC-IT-REC-253 | REC | `REC / TC-IT-REC-253 \| reconfirm`; `REC / TC-IT-REC-253 \| balance`; `REC / TC-IT-REC-253 \| history` |
| TC-IT-BUD-010 | BUD | `BUD / TC-IT-BUD-010 \| zero` |
| TC-IT-BUD-052 | BUD | `BUD / TC-IT-BUD-052 \| supplied spent` |
| TC-IT-BUD-053 | BUD | `BUD / TC-IT-BUD-053 \| null spent` |
| TC-IT-BUD-054 | BUD | `BUD / TC-IT-BUD-054 \| patch null` |
| TC-IT-BUD-069 | BUD | `BUD / TC-IT-BUD-069 \| create`; `BUD / TC-IT-BUD-069 \| summary 500000`; `BUD / TC-IT-BUD-069 \| increase`; `BUD / TC-IT-BUD-069 \| summary 4500000`; `BUD / TC-IT-BUD-069 \| decrease`; `BUD / TC-IT-BUD-069 \| summary 200000`; `BUD / TC-IT-BUD-069 \| outside`; `BUD / TC-IT-BUD-069 \| summary 0`; `BUD / TC-IT-BUD-069 \| inside`; `BUD / TC-IT-BUD-069 \| summary 200000`; `BUD / TC-IT-BUD-069 \| cancel`; `BUD / TC-IT-BUD-069 \| summary 0` |
| TC-IT-BUD-065 | BUD | `BUD / TC-IT-BUD-065 \| transfer`; `BUD / TC-IT-BUD-065 \| summary 0` |
| TC-IT-BUD-068 | BUD | `BUD / TC-IT-BUD-068 \| foreign expense`; `BUD / TC-IT-BUD-068 \| summary 0` |
| TC-IT-BUD-071 | BUD | `BUD / TC-IT-BUD-071 \| schedule`; `BUD / TC-IT-BUD-071 \| due`; `BUD / TC-IT-BUD-071 \| summary 0`; `BUD / TC-IT-BUD-071 \| confirm`; `BUD / TC-IT-BUD-071 \| summary 100000`; `BUD / TC-IT-BUD-071 repeat \| summary 100000` |
| TC-IT-BUD-062 | BUD | `BUD / TC-IT-BUD-062 \| expense A`; `BUD / TC-IT-BUD-062 \| expense B`; `BUD / TC-IT-BUD-062 \| income`; `BUD / TC-IT-BUD-062 \| expense to cancel`; `BUD / TC-IT-BUD-062 \| cancel`; `BUD / TC-IT-BUD-062 \| summary 1000000` |
| TC-IT-BUD-048 | BUD | `BUD / SETUP TC-IT-BUD-048 \| extra expense`; `BUD / TC-IT-BUD-048 \| before balance`; `BUD / TC-IT-BUD-048 before \| summary 2000000`; `BUD / TC-IT-BUD-048 \| deactivate`; `BUD / TC-IT-BUD-048 \| inactive`; `BUD / TC-IT-BUD-048 after \| summary 2000000`; `BUD / TC-IT-BUD-048 \| unchanged balance`; `BUD / TC-IT-BUD-048 \| retained transaction` |
| TC-IT-SAV-001 | SAV | `SAV / TC-IT-SAV-001 \| create \| svFuture`; `SAV / TC-IT-SAV-001 \| summary` |
| TC-IT-SAV-004 | SAV | `SAV / TC-IT-SAV-004 \| no deadline`; `SAV / TC-IT-SAV-004 \| summary` |
| TC-IT-SAV-007 | SAV | `SAV / TC-IT-SAV-007 \| before`; `SAV / TC-IT-SAV-007 \| contribute`; `SAV / TC-IT-SAV-007 \| after`; `SAV / TC-IT-SAV-007 \| history` |
| TC-IT-SAV-009 | SAV | `SAV / TC-IT-SAV-009 \| over available`; `SAV / TC-IT-SAV-009 \| unchanged`; `SAV / TC-IT-SAV-009 \| history` |
| TC-IT-SAV-011 | SAV | `SAV / TC-IT-SAV-011 \| foreign account`; `SAV / TC-IT-SAV-011 \| foreign unchanged`; `SAV / TC-IT-SAV-011 \| history` |
| TC-IT-SAV-016 | SAV | `SAV / TC-IT-SAV-016 \| release 200`; `SAV / TC-IT-SAV-016 \| after 200`; `SAV / TC-IT-SAV-016 \| release 300`; `SAV / TC-IT-SAV-016 \| after 300`; `SAV / TC-IT-SAV-016 \| history` |
| TC-IT-SAV-017 | SAV | `SAV / TC-IT-SAV-017 \| over release`; `SAV / TC-IT-SAV-017 \| unchanged`; `SAV / TC-IT-SAV-017 \| balance` |
| TC-IT-SAV-025 | SAV | `SAV / TC-IT-SAV-025 \| complete`; `SAV / TC-IT-SAV-025 \| balance`; `SAV / TC-IT-SAV-025 \| summary` |
| TC-IT-SAV-035 | SAV | `SAV / TC-IT-SAV-035 \| cancel 1`; `SAV / TC-IT-SAV-035 \| cancel 2`; `SAV / TC-IT-SAV-035 \| A`; `SAV / TC-IT-SAV-035 \| B`; `SAV / TC-IT-SAV-035 \| no duplicate release`; `SAV / TC-IT-SAV-035 \| summary` |
| TC-IT-SAV-053 | SAV | `SAV / TC-IT-SAV-053 \| foreign detail` |
| TC-IT-RPT-001 | RPT | `RPT / TC-IT-RPT-001 \| missing end` |
| TC-IT-RPT-009 | RPT | `RPT / TC-IT-RPT-009 \| historical flow` |
| TC-IT-RPT-015 | RPT | `RPT / TC-IT-RPT-015 \| category hierarchy` |
| TC-IT-RPT-022 | RPT | `RPT / TC-IT-RPT-022 \| UTC boundaries` |
| TC-IT-RPT-039 | RPT | `RPT / TC-IT-RPT-039 \| account report` |
| TC-IT-RPT-047 | RPT | `RPT / TC-IT-RPT-047 \| saving series` |
| TC-IT-RPT-045 | RPT | `RPT / TC-IT-RPT-045 \| budget overlap`; `RPT / TC-IT-RPT-045 \| detail comparison` |
| TC-IT-RPT-005 | RPT | `RPT / TC-IT-RPT-005 \| overview warning` |
| TC-IT-RPT-050 | RPT | `RPT / TC-IT-RPT-050 \| actual vs pending` |
| TC-IT-RPT-003 | RPT | `RPT / TC-IT-RPT-003 \| large total` |

Tên testsuite dự kiến theo collection; XML gốc là nguồn xác nhận cuối cùng. AUT-016 PASS HTTP, AUT-017 PARTIAL theo bảng kết quả AUT trong 10e; sửa nhầm phân loại ở bảng phụ, không đổi tổng.
