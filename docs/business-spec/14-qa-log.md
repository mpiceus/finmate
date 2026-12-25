# Q&A Log — Nghi vấn nghiệp vụ

[Chỉ mục](README.md) · [Test Cases](11-test-cases.md) · [RTM](12-traceability-matrix.md) · [Defect Report](13-defect-report.md)

Nguồn quản lý tập trung các nghi vấn phát sinh khi phân tích và thực thi kiểm thử. OPEN: chưa xác minh hoặc chưa thống nhất; CLOSED: đã giải quyết và có căn cứ. Trạng thái nghi vấn độc lập với PASS/FAIL/OBSERVED. Không xóa mã khi đóng; không coi nghi vấn là defect nếu chưa đủ căn cứ. Khi cập nhật, đồng bộ liên kết TC và RTM.

| Mã nghi vấn | TC liên quan | Căn cứ | Hành vi quan sát | Câu hỏi cần xác minh | Trạng thái |
|---|---|---|---|---|---|
| Q-REC-FORECAST-01 | TC-IT-REC-753,754 | BR-REC-15; FR-REC-12 | Kỳ PENDING quá hạn không được tính vào forecast. | Có tính khoản thu/chi quá hạn chưa xác nhận vào dự báo không? Nếu có, ghi nhận tại ngày nào? | OPEN — Chờ xác nhận nghiệp vụ |
| Q-REC-FORECAST-02 | TC-IT-REC-755–757 | BR-REC-15; BR-ACC-10; FR-REC-12 | Forecast vẫn tính kỳ trên nguồn INACTIVE, cả kỳ đã materialize và kỳ ảo. | Có loại các khoản dự kiến trên nguồn INACTIVE khỏi forecast không? Khi lọc riêng nguồn INACTIVE, hệ thống nên trả kết quả nào? | OPEN — Chờ xác nhận nghiệp vụ |
| Q-BUD-01 | TC-IT-BUD-088, TC-IT-BUD-109 | BR-BUD-18 | Mất snapshot: 1500000.00 thành 96774.20; không đổi sau PATCH goal | Yêu cầu phục hồi chính xác lịch sử khi mất snapshot | OPEN — chưa có quy tắc phục hồi |
| Q-BUD-02 | TC-IT-BUD-089, TC-IT-BUD-110 | BR-BUD-19, BR-BUD-20 | Rút kỳ 30 còn 15 ngày, snapshot giữ 3000000.00 | Ngày tham chiếu tính lại kỳ quá khứ; xác minh snapshot không còn tương ứng kỳ | OPEN — làm rõ một phần |
| Q-BUD-03 | TC-IT-BUD-090, TC-IT-BUD-111 | BR-BUD-20 | Mở lại kỳ: 3000000.00 thành 4000000.00, chốt lại 4000000.00 | Xác nhận assertion theo BR mới | CLOSED — TC-111 PASS, run 51510772373 |

| Q-ACC-FE-01 | TC-IT-ACC-186 | FR-ACC-07; NV9 | Hai lần gọi repository PATCH INACTIVE khi request đầu pending | Có bắt buộc khóa thao tác trạng thái đến khi request hoàn tất không? | OPEN — chờ chốt tiêu chí |

| Q-AUT-FE-01 | TC-IT-AUT-097 | FR-AUT-02/06 | Nút Google chỉ thông báo chưa cấu hình | Google frontend có thuộc phạm vi bàn giao không? | OPEN — NC-03 |
| Q-AUT-FE-02 | TC-IT-AUT-100 | FR-AUT-12 | Flag mặc định false; widget test bật flag | APK bàn giao có bật flag không? | OPEN |
| Q-AUT-FE-03 | TC-UT-AUT-020 | NFR-SEC-11 | Storage.clear lỗi; RAM và storage vẫn giữ token | Chính sách fallback khi xóa token lỗi? | OPEN — OBSERVED |

| Q-CAT-FE-01 | TC-UT-CAT-039, TC-IT-CAT-189 | FR-CAT-02; NV-CAT-03 | updateDraft mất isSubmitting; hai POST giả lập khi request đầu pending | Có bắt buộc khóa submit khi sửa draft trong lúc pending không? | OPEN — chờ chốt oracle |

## Quyết định và bằng chứng

Q-BUD-03: cho phép mở lại kỳ, tính theo kế hoạch hiện tại và chốt snapshot mới theo BR-BUD-20. TC-111 PASS theo log tổng hợp [run 51510772373](https://github.com/mpiceus/finmate/actions/runs/51510772373). Q-BUD-01/02 vẫn mở; bằng chứng khảo sát [run 51508409374](https://github.com/mpiceus/finmate/actions/runs/51508409374). REC: xem bằng chứng trong Test Cases và RTM.

Tổng: 10 nghi vấn, 9 OPEN, 1 CLOSED. Chỉ thống kê mã chính thức đã ghi nhận.

Q-ACC-FE-01: [CI](https://github.com/mpiceus/finmate/actions/runs/51589574058), assertion expected 1 actual 2; chưa chứng minh hậu quả backend, chưa cấp DEF-ACC-004.

AUT frontend: [CI #15](https://github.com/mpiceus/finmate/actions/runs/51700903680).

CI #17: [CI #17](https://github.com/mpiceus/finmate/actions/runs/51701482979); Q-AUT-FE-03 tái hiện RAM/storage còn token khi clear lỗi. Q-AUT-FE-01/02/03 vẫn OPEN.

Q-CAT-FE-01: [CI #8](https://github.com/mpiceus/finmate/actions/runs/51701255390), UT039 expected true actual false; IT189 expected 1 actual 2. Cùng nguyên nhân FE, liên quan Q-ACC-FE-01 nhưng khác luồng; chưa chứng minh giao dịch DB trùng, không cấp defect.
