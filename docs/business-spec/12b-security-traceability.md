# FinMate — Ma trận truy vết kiểm thử bảo mật

Ngày thiết kế: 27/12/2026. Baseline dự kiến BL-01 fbc98e7; SHA thực tế chưa xác minh. [Test cases](11-sec-test-cases.md) · [Điều kiện](10a-test-conditions.md) · [Yêu cầu](05-requirements.md) · [RTM chung](12-traceability-matrix.md) · [Defect](13-defect-report.md).

Các mã TC-SEC là hồ sơ thực thi theo chuyên đề; TC nghiệp vụ đã có giữ ID, kết quả, lịch sử và defect cũ. Không cộng trùng coverage tổng hoặc suy PASS từ TC gốc. FR/BR/DC/risk được truy vết từ condition; NFR Security là liên kết kiểm thử chuyên đề. Kết quả thực thi xem CSV và mục cuối. Chỉ liên kết TC gốc đã xác minh; dấu — nghĩa là ca chuyên đề mới hoặc chưa gắn TC gốc, không có nghĩa chưa từng kiểm thử nghiệp vụ.

| Yêu cầu bảo mật | Điều kiện | FR / BR / DC liên quan | Rủi ro | TC Security | TC gốc tham chiếu | Nhóm / ENV | Kết quả | Defect hiện có cần đối chiếu |
|---|---|---|---|---|---|---|---|---|
| NFR-SEC-01, NFR-SEC-05 | COND-AUT-031, COND-AUT-036 | FR-AUT-05, FR-AUT-09, FR-AUT-10; BR-AUT-02, BR-AUT-03, BR-AUT-04; DC-AUT-07, DC-AUT-10 | RSK-AUT-01, RSK-SEC-01 | TC-SEC-001 | TC-IT-AUT-016, TC-IT-AUT-020 | Core / API | PASS | DEF-AUT-006 nếu liên quan frontend (không suy từ API) |
| NFR-SEC-01 | COND-ACC-084, COND-TXN-156, COND-RPT-093 | FR-ACC-03, FR-TXN-11, FR-RPT-01 | RSK-SEC-01 | TC-SEC-002 | TC-IT-ACC-148, TC-IT-TXN-216, TC-IT-RPT-056 | Core / API | PASS | — |
| NFR-SEC-01, NFR-SEC-05 | COND-ACC-085, COND-TXN-157, COND-RPT-094 | FR-ACC-03, FR-TXN-11, FR-RPT-01 | RSK-SEC-01 | TC-SEC-003 | TC-IT-ACC-149, TC-IT-TXN-217, TC-IT-RPT-057 | Core / API | PASS | — |
| NFR-SEC-01 | COND-SEC-035 | FR-TXN-01, FR-TXN-17, FR-ACC-06; BR-AUT-02, BR-AUT-03 | RSK-SEC-01 | TC-SEC-004 | TC-IT-TXN-219, TC-IT-ACC-152, TC-IT-TXN-221 | Core / ISO | PASS | — |
| NFR-SEC-01 | COND-AUT-032 | FR-AUT-05; BR-AUT-02; DC-AUT-07 | RSK-AUT-01 | TC-SEC-005 | TC-IT-AUT-017 | Core / ISO | PASS | — |
| NFR-SEC-01, NFR-SEC-08 | COND-AUT-033, COND-SEC-027 | FR-AUT-05; BR-AUT-02; DC-AUT-07 | RSK-AUT-01, RSK-SEC-04 | TC-SEC-006 | TC-IT-AUT-018, TC-IT-AUT-017 | Core / ISO | PASS | — |
| NFR-SEC-05, NFR-SEC-11 | COND-AUT-051, COND-AUT-052, COND-ACC-086 | FR-AUT-11, FR-ACC-03; BR-AUT-06 | RSK-AUT-02, RSK-SEC-05, RSK-SEC-01 | TC-SEC-007 | TC-IT-AUT-028 | Core / ISO | PASS | — |
| NFR-SEC-02 | COND-SEC-028 | FR-ACC-03, FR-ACC-04, FR-ACC-06; BR-AUT-03 | RSK-SEC-01 | TC-SEC-008 | TC-IT-ACC-145, TC-IT-ACC-146 | Core / API | PASS | — |
| NFR-SEC-02 | COND-CAT-044 | FR-CAT-06, FR-CAT-07; BR-CAT-03, BR-CAT-09 | RSK-SEC-01 | TC-SEC-009 | TC-IT-CAT-168, TC-IT-CAT-169 | Core / API | PASS | — |
| NFR-SEC-02 | COND-TXN-085 | FR-TXN-11, FR-TXN-12; BR-TXN-03 | RSK-SEC-01 | TC-SEC-010 | TC-IT-TXN-144 | Core / API | PASS | — |
| NFR-SEC-04 | COND-SEC-004 | — | RSK-SEC-02 | TC-SEC-011 | — | Core / DEPLOY | PASS | — |
| NFR-SEC-08 | COND-SEC-005 | — | RSK-SEC-02 | TC-SEC-012 | — | Core / API | PASS | — |
| NFR-SEC-08 | COND-SEC-006 | — | RSK-SEC-02 | TC-SEC-013 | — | Core / API | PASS | — |
| NFR-SEC-03 | COND-SEC-001, COND-SEC-003 | — | RSK-SEC-02 | TC-SEC-014 | — | Core / ISO | PASS | DEF-AUT-001: chỉ đối chiếu nếu tái hiện cùng biểu hiện đăng ký |
| NFR-SEC-11 | COND-SEC-015 | — | RSK-SEC-05 | TC-SEC-015 | — | Core / ISO | PASS | — |
| NFR-SEC-02 | COND-SEC-029 | FR-TXN-11, FR-TXN-13; BR-TXN-03, BR-AUT-03 | RSK-SEC-01 | TC-SEC-016 | TC-IT-TXN-157, TC-IT-TXN-158 | Risk-based / API | PASS | — |
| NFR-SEC-02 | COND-SEC-028 | FR-ACC-03, FR-ACC-04, FR-ACC-06; BR-AUT-03 | RSK-SEC-01 | TC-SEC-017 | TC-IT-ACC-147 | Risk-based / ISO | PASS | — |
| NFR-SEC-02 | COND-SEC-030 | FR-CAT-04, FR-CAT-05; BR-CAT-03, BR-AUT-03 | RSK-SEC-01 | TC-SEC-018 | TC-IT-CAT-170, TC-IT-CAT-171 | Risk-based / ISO | PASS | — |
| NFR-SEC-02 | COND-TXN-086 | FR-TXN-11, FR-TXN-12; BR-TXN-03 | RSK-SEC-01 | TC-SEC-019 | TC-IT-TXN-145 | Risk-based / ISO | PASS | — |
| NFR-SEC-02 | COND-TXN-087 | FR-TXN-11, FR-TXN-12; BR-TXN-03 | RSK-SEC-01 | TC-SEC-020 | TC-IT-TXN-146 | Risk-based / ISO | PASS | — |
| NFR-SEC-02, NFR-SEC-06 | COND-TXN-022 | FR-TXN-01, FR-TXN-02, FR-TXN-03; BR-TXN-03; DC-TXN-01 | RSK-SEC-01 | TC-SEC-021 | TC-IT-TXN-078 | Risk-based / ISO | PASS | — |
| NFR-SEC-02, NFR-SEC-06 | COND-TXN-034 | FR-TXN-01, FR-TXN-02; BR-TXN-04, BR-TXN-05; DC-TXN-05, DC-TXN-06 | RSK-SEC-01 | TC-SEC-022 | — | Risk-based / ISO | PASS | — |
| NFR-SEC-02, NFR-SEC-06 | COND-TXN-041 | FR-TXN-03; BR-TXN-08; DC-TXN-07, DC-TXN-08 | RSK-SEC-01 | TC-SEC-023 | TC-IT-TXN-085 | Risk-based / ISO | PASS | — |
| NFR-SEC-02 | COND-BUD-111 | FR-BUD-07, FR-BUD-08 | RSK-SEC-01 | TC-SEC-024 | TC-IT-BUD-058, TC-IT-BUD-059 | Risk-based / API | PASS | — |
| NFR-SEC-02 | COND-BUD-148, COND-BUD-149 | FR-BUD-10, FR-BUD-11 | RSK-SEC-01 | TC-SEC-025 | TC-IT-BUD-060, TC-IT-BUD-061 | Risk-based / ISO | PASS | — |
| NFR-SEC-02 | COND-SAV-085, COND-SAV-076 | FR-SAV-06, FR-SAV-07, FR-SAV-04; BR-SAV-03, BR-SAV-31 | RSK-SEC-01 | TC-SEC-026 | TC-IT-SAV-053, TC-IT-SAV-054 | Risk-based / API | PASS | — |
| NFR-SEC-02 | COND-SEC-031 | FR-SAV-02, FR-SAV-03; BR-AUT-03 | RSK-SEC-01 | TC-SEC-027 | — | Risk-based / ISO | PASS | — |
| NFR-SEC-02 | COND-REC-076, COND-REC-077 | FR-REC-09, FR-REC-10, FR-REC-11; BR-REC-04 | RSK-SEC-01 | TC-SEC-028 | TC-IT-REC-560, TC-IT-REC-646 | Risk-based / API | PASS | — |
| NFR-SEC-02 | COND-SEC-032 | FR-REC-03, FR-REC-07; BR-REC-04, BR-AUT-03 | RSK-SEC-01 | TC-SEC-029 | — | Risk-based / ISO | PASS | — |
| NFR-SEC-02 | COND-RPT-015, COND-ACC-048 | FR-RPT-02, FR-RPT-03, FR-RPT-04, FR-ACC-05; BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17, BR-ACC-06 | RSK-SEC-01, RSK-ACC-02 | TC-SEC-030 | TC-IT-RPT-009, TC-IT-RPT-059, TC-IT-ACC-057 | Risk-based / API | PASS | — |
| NFR-SEC-06 | COND-TXN-147, COND-TXN-148, COND-TXN-150, COND-TXN-151 | FR-TXN-01, FR-TXN-02, FR-TXN-03; DC-COM-02, DC-COM-06, DC-COM-07 | RSK-SEC-03 | TC-SEC-031 | TC-IT-TXN-204, TC-IT-TXN-205, TC-IT-TXN-207, TC-IT-TXN-208 | Risk-based / ISO | PASS | — |
| NFR-SEC-06 | COND-TXN-011, COND-TXN-012, COND-TXN-013, COND-TXN-015 | FR-TXN-01, FR-TXN-02, FR-TXN-03; BR-TXN-02; DC-TXN-03 | RSK-TXN-01 | TC-SEC-032 | — | Risk-based / ISO | PASS | — |
| NFR-SEC-07 | COND-SEC-007 | — | RSK-SEC-03 | TC-SEC-033 | — | Risk-based / ISO | PASS | — |
| NFR-SEC-07 | COND-SEC-008 | — | RSK-SEC-03 | TC-SEC-034 | — | Risk-based / ISO | PASS | — |
| NFR-SEC-07, NFR-SEC-06 | COND-SEC-009 | — | RSK-SEC-03 | TC-SEC-035 | — | Risk-based / ISO | PASS | — |
| NFR-SEC-10 | COND-SEC-010, COND-SEC-011, COND-SEC-012 | — | RSK-SEC-04 | TC-SEC-036 | — | Risk-based / ISO | FAIL | — |
| NFR-SEC-10 | COND-SEC-014 | — | RSK-SEC-04 | TC-SEC-037 | — | Risk-based / ISO | FAIL | — |
| NFR-SEC-03, NFR-SEC-12 | COND-AUT-043 | FR-AUT-12; BR-AUT-05; DC-AUT-08 | RSK-AUT-01 | TC-SEC-038 | TC-IT-AUT-025 | Risk-based / ISO | PASS | — |
| NFR-SEC-03, NFR-SEC-05, NFR-SEC-12 | COND-SEC-002, COND-SEC-003, COND-SEC-019, COND-SEC-020, COND-AUT-049, COND-AUT-050 | FR-AUT-12; BR-AUT-05; DC-AUT-09 | RSK-SEC-02, RSK-SEC-05, RSK-AUT-01 | TC-SEC-039 | TC-IT-AUT-024 | Risk-based / ISO | PASS | — |
| NFR-SEC-10 | COND-SEC-013 | — | RSK-SEC-04 | TC-SEC-040 | — | Extended / LOCAL | PASS | — |
| NFR-SEC-09 | COND-AUT-027 | FR-AUT-02, FR-AUT-06; BR-AUT-01, BR-AUT-02; DC-AUT-11 | RSK-AUT-03 | TC-SEC-041 | TC-IT-AUT-013, TC-UT-AUT-002 | Extended / LOCAL | PASS | — |
| NFR-SEC-09 | COND-AUT-028, COND-AUT-029, COND-SEC-024, COND-SEC-025, COND-SEC-026 | FR-AUT-02, FR-AUT-06; BR-AUT-01, BR-AUT-02; DC-AUT-11 | RSK-AUT-03, RSK-AUT-01 | TC-SEC-042 | TC-UT-AUT-004, TC-UT-AUT-005, TC-UT-AUT-006, TC-UT-AUT-007, TC-UT-AUT-008 | Extended / LOCAL | PASS | — |
| NFR-SEC-11 | COND-SEC-016 | — | RSK-SEC-05 | TC-SEC-043 | — | Extended / FE | PARTIAL | — |
| NFR-SEC-11 | COND-SEC-017 | — | RSK-SEC-05 | TC-SEC-044 | — | Extended / FE | PARTIAL | — |
| NFR-SEC-02, NFR-SEC-11 | COND-SEC-018 | — | RSK-SEC-05 | TC-SEC-045 | TC-IT-AUT-095, TC-IT-AUT-096 | Extended / FE | FAIL | DEF-AUT-007, DEF-AUT-008; Q-AUT-FE-03 |
| NFR-SEC-13 | COND-SEC-021 | — | RSK-SEC-06 | TC-SEC-046 | TC-IT-REC-133 | Extended / LOCAL | PASS | — |
| NFR-SEC-13 | COND-SEC-022 | — | RSK-SEC-06 | TC-SEC-047 | TC-IT-REC-138, TC-IT-REC-139 | Extended / LOCAL | PASS | — |
| NFR-SEC-13 | COND-SEC-023 | — | RSK-SEC-06 | TC-SEC-048 | — | Extended / LOCAL | PASS | — |
| NFR-SEC-01, NFR-SEC-06 | COND-TXN-109, COND-TXN-110, COND-TXN-113, COND-TXN-115, COND-SEC-033 | FR-TXN-06, FR-TXN-07; DC-TXN-11, DC-TXN-12, DC-TXN-13 | RSK-TXN-07, RSK-SEC-03 | TC-SEC-049 | — | Extended / LOCAL | PARTIAL | — |
| NFR-SEC-02, NFR-SEC-14 | COND-TXN-121, COND-TXN-122, COND-TXN-174, COND-TXN-181 | FR-TXN-07, FR-TXN-08; BR-TXN-18, BR-TXN-19, BR-TXN-31, BR-TXN-26 | RSK-TXN-08, RSK-TXN-07, RSK-TXN-09, RSK-SEC-03 | TC-SEC-050 | — | Extended / LOCAL | PARTIAL | — |
| NFR-SEC-15, NFR-SEC-08 | COND-TXN-182, COND-TXN-183 | FR-TXN-07; BR-TXN-26 | RSK-SEC-02 | TC-SEC-051 | — | Extended / LOCAL | PARTIAL | — |
| NFR-SEC-16 | COND-TXN-188 | FR-TXN-06; BR-TXN-18 | RSK-SEC-03 | TC-SEC-052 | — | Extended / LOCAL | PARTIAL | — |
| NFR-SEC-04, NFR-SEC-08 | COND-SEC-004, COND-SEC-005, COND-SEC-006 | — | RSK-SEC-02 | TC-SEC-053 | — | Extended / DEPLOY | PARTIAL | — |
| NFR-SEC-13 | COND-SEC-034 | FR-REC-02 | RSK-SEC-06 | TC-SEC-054 | — | Extended / LOCAL | PASS | — |

## Bao phủ thiết kế theo NFR

| Requirement | TC chuyên đề | Tình trạng |
|---|---|---|
| NFR-SEC-01 | TC-SEC-001, TC-SEC-002, TC-SEC-003, TC-SEC-004, TC-SEC-005, TC-SEC-006, TC-SEC-049 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-02 | TC-SEC-008, TC-SEC-009, TC-SEC-010, TC-SEC-016, TC-SEC-017, TC-SEC-018, TC-SEC-019, TC-SEC-020, TC-SEC-021, TC-SEC-022, TC-SEC-023, TC-SEC-024, TC-SEC-025, TC-SEC-026, TC-SEC-027, TC-SEC-028, TC-SEC-029, TC-SEC-030, TC-SEC-045, TC-SEC-050 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-03 | TC-SEC-014, TC-SEC-038, TC-SEC-039 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-04 | TC-SEC-011, TC-SEC-053 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-05 | TC-SEC-001, TC-SEC-003, TC-SEC-007, TC-SEC-039 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-06 | TC-SEC-021, TC-SEC-022, TC-SEC-023, TC-SEC-031, TC-SEC-032, TC-SEC-035, TC-SEC-049 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-07 | TC-SEC-033, TC-SEC-034, TC-SEC-035 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-08 | TC-SEC-006, TC-SEC-012, TC-SEC-013, TC-SEC-051, TC-SEC-053 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-09 | TC-SEC-041, TC-SEC-042 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-10 | TC-SEC-036, TC-SEC-037, TC-SEC-040 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-11 | TC-SEC-007, TC-SEC-015, TC-SEC-043, TC-SEC-044, TC-SEC-045 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-12 | TC-SEC-038, TC-SEC-039 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-13 | TC-SEC-046, TC-SEC-047, TC-SEC-048, TC-SEC-054 | Có ca đại diện; xem kết quả CSV |
| NFR-SEC-14 | TC-SEC-050 | Có ca đại diện; xem kết quả CSV, giới hạn harness |
| NFR-SEC-15 | TC-SEC-051 | Có ca đại diện; xem kết quả CSV, giới hạn harness |
| NFR-SEC-16 | TC-SEC-052 | Có ca đại diện; xem kết quả CSV, giới hạn harness |

Tổng 54 TC chuyên đề, 44 PASS, 3 FAIL, 7 PARTIAL, 16/16 NFR có ánh xạ thiết kế đại diện, 27/27 COND-SEC cũ tham chiếu, 8 điều kiện bổ sung. Đây không là tỷ lệ bao phủ thực thi hay kết luận bảo mật. Sau run ghi Actual, Evidence, status, defect/QA và SHA thực tế ở nhật ký run, cập nhật liên kết thay vì ghi đè lịch sử TC gốc.

## Kết quả thực thi 27/12/2026

[CSV kết quả và evidence](security-results.csv). 54 ca đã thực thi ít nhất một phần: 44 PASS, 3 FAIL, 7 PARTIAL. Chốt phạm vi thực thi, không đồng nghĩa nghiệm thu bảo mật. BL-01 V1 cho 001–048, 053–054; BL-02 V2 cho 049–052 (workflow commit 83cf7aa). AI 117/117 runner tests PASS, 354 Laravel assertions; không cộng runner tests vào 54 TC. Mock không chứng minh trạng thái DB thật hoặc khả năng chống prompt injection của model thật. SEC-043/044 giữ PARTIAL do phạm vi mock. SEC-053: 4/4 HTTP đúng, 11 cảnh báo chưa xác minh đầy đủ, không tạo defect tự động. Không chạy thêm theo quyết định chốt phạm vi. SEC-045 tái hiện DEF-AUT-008; SEC-036/037 cùng nghi vấn limiter triển khai, local SEC-040 PASS. Google 041/042 rerun PASS do người thực thi xác nhận, run ID cuối chưa đối soát. Artifact AI: [Laravel](https://github.com/mpiceus/finmate/actions/runs/52104056021/artifacts/17974335683), [Python](https://github.com/mpiceus/finmate/actions/runs/52104056021/artifacts/17973762615); [ZAP](https://github.com/mpiceus/finmate/actions/runs/52101909674/artifacts/17972573752). Không lưu token, ảnh thật hoặc raw response nhạy cảm trong Git.
