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
| G3 | Phân tích diff theo FR/BR/DC/IP, chọn hồi quy Core + Risk-based + Extended |
| G4 | Thiết kế và thực thi Google FE, AI BE/FE, hồi quy, retest nếu có sửa lỗi |
| G5 | ST hồi quy theo ảnh hưởng và ST chức năng mới trên app thật và backend test; tổng hợp kết quả, RTM, defect |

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
