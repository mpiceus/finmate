# Quy trình kiểm thử V2 — FinMate

Trạng thái: PREPARATION; chưa tích hợp V2, chưa chạy kiểm thử V2.

## 1. Nhánh và baseline
- testing/v2 tạo từ feature fbc98e78f0f35935d60596e8051456f697c251f5. Nguồn FE dự kiến frontend ed61ce1e45bb9494c0bd0807051466da09745c86.
- Giữ tất cả testing/backend* và testing/frontend*; chốt SHA từng nhánh sau khi V1 hoàn tất. Không force push, không merge vào main/develop/feature/frontend.
- Tích hợp có kiểm soát thay đổi FE và script BE/FE/ST từ các nhánh thực tế; không ghi đè backend AI hoặc workflow an toàn. Kiểm tra diff, xung đột, dependency và mã TC trùng. Không tự sửa logic sản phẩm.
- Chỉ xác nhận BL-02 khi mã nguồn tích hợp, script, môi trường và smoke được kiểm chứng. Ghi SHA thực tế.

## 2. Cổng kiểm thử
| Bước | Điều kiện hoàn thành |
|---|---|
| G0 | Chốt UT/IT và ST V1, đối soát TC/RTM/defect, lưu evidence |
| G1 | Tích hợp mã nguồn và script, audit workflow và cấu hình |
| G2 | Build BE/FE, DB test độc lập, smoke đăng nhập và giao dịch |
| G3 | Phân tích diff theo FR/BR/DC/IP, ghi rủi ro nâng cấp; chọn hồi quy theo diff sửa lỗi BL-03 |
| G4 | Kiểm thử chức năng nâng cao V2 theo evidence; retest và hồi quy sau sửa lỗi BL-03 |
| G5 | Tổng hợp kết quả theo baseline, RTM, defect; ST V2 không bố trí riêng |

## 3. Quy tắc thực thi
- Đọc docs/business-spec/11-test-cases.md, 10b-test-baselines.md và tài liệu nhóm chức năng mới nhất trước khi làm.
- Giữ mã TC khi mục tiêu không đổi; nếu điều chỉnh bước/dữ liệu/expected theo yêu cầu đã duyệt thì lưu revision cũ/mới. Tình huống mới mới cấp mã mới. Không sửa expected để PASS.
- Mỗi TC ghi KQ V1, phương án V2, KQ V2; ghi lý do không chọn, rủi ro và giới hạn. Không suy PASS V2 từ V1.
- Mỗi run ghi baseline, source/test SHA, revision, TC, môi trường, actual, status, evidence, defect. PASS/FAIL phải có assertion; BLOCKED khi ca đã chọn bị cản trở; NOT RUN khi chưa chạy. OBSERVED/PARTIAL không tính PASS toàn ca.
- Đối chiếu defect hiện có trước khi tạo mới; nghi vấn nghiệp vụ đưa QA, không tự đổi đặc tả.
- AI dùng mock trước, request thật chỉ theo bộ ảnh và ngân sách được duyệt; kiểm tra số tiền/ngày/nguồn chính xác, danh mục theo tập chấp nhận.
- Google thật và ST chạy local/emulator với tài khoản test; không dùng production. Reset fixture độc lập, không chạy đồng thời trên cùng DB; lưu log và video FAIL/BLOCKED.
- Không sử dụng secret production, không deploy, không gọi scheduler production. Workflow scheduler trên testing/v2 đã được thay bằng no-op; kiểm tra lại sau mỗi lần tích hợp.
- CI V2 chỉ chạy thủ công, có guard nhánh và cổng readiness; không kích hoạt test trước khi G1 hoàn tất. Không coi CI chuẩn bị là kết quả TC.

## 4. Báo cáo
Tài liệu chính ở docs/business-spec; cập nhật theo phiên bản, không ghi đè lịch sử. Chốt kết quả theo từng nhóm, đối soát SHA/evidence, RTM và defect trước khi đóng.

## Quyết định chuẩn hóa phạm vi — 28/12/2026
Áp dụng thay cho các đề xuất hồi quy V1 → V2 và ST V2 ở các mục lịch sử phía trên. BL-01 (V1): UT/IT/ST chức năng cơ bản, Google BE đã thuộc phạm vi V1; ST V1 đã đóng đợt thực thi theo 11b, không đồng nghĩa nghiệm thu. BL-02 (V2): Google FE và AI là phạm vi chức năng nâng cao; AIQ giữ nhãn IT gốc, bảo mật và hiệu năng theo evidence riêng. Không mặc định tất cả Google/AI IT đã chạy. Không bố trí đợt hồi quy nâng cấp riêng V1 → V2 trong phạm vi hiện tại; rủi ro ảnh hưởng chức năng cũ chưa được chứng minh đầy đủ, ghi giới hạn báo cáo. BL-03 (V2.1, nhãn kiểm thử dự kiến): V2 sau sửa defect; nhóm phụ trách gom script/sửa lỗi/thực thi hồi quy, chưa xác nhận nhánh, SHA, defect hoặc kết quả. Tái hiện trên V2, lấy đối chứng TC liên quan trước sửa, retest và regression sau sửa; phạm vi cuối theo diff, evidence và yêu cầu giảng viên. Không sửa lịch sử V1/V2, không suy PASS, không tạo mã TC trùng. Mốc tích hợp tham khảo PR #5 ab7fa3a654b6e4424af4c41008161dc21feae782 không mặc định là SHA chạy thực tế của nhóm. Kế hoạch có thể cập nhật nếu giảng viên yêu cầu hồi quy toàn bộ.
