# AIQ — Kiểm thử tích hợp AI V2 (BL-02)

[Phương pháp](ai-v2-evaluation-method.md). 11 ca độc lập, mỗi ca một request; không nhân request theo trường. Tiền điều kiện chung: DB cô lập, seed User A/B, token A, ảnh và nhãn riêng đã kiểm chứng, quyền gửi provider. Bước chung: gửi multipart image tới POST /api/v1/transactions/scan, lưu raw response, đối chiếu amount, currency, transaction_date, observed_date, transaction_type, category ID/tên, note, requires_confirmation, warnings và missing_fields theo oracle đã duyệt. Kỹ thuật: phân vùng tương đương, kiểm thử dựa trên dữ liệu và rủi ro; mức IT vì dependency thật. Core: trích xuất và phân loại; Risk-based: thiếu căn cứ phân loại, danh mục gần nghĩa, múi giờ. Không tự sửa oracle sau khi chạy.

| TC | Dataset | Đặc trưng | Expected | Ưu tiên | BL-02 |
|---|---|---|---|---|---|
| TC-IT-AIQ-001 | AI-IMG-001 | Gym | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-002 | AI-IMG-002 | Không rõ ngành nghề | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-003 | AI-IMG-003 | Siêu thị | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-004 | AI-IMG-004 | Ăn uống | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-005 | AI-IMG-005 | Trái cây | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-006 | AI-IMG-006 | Cà phê | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-007 | AI-IMG-007 | Cà phê | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-008 | AI-IMG-008 | Ăn uống | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-009 | AI-IMG-009 | Nhà hàng | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-010 | AI-IMG-010 | Đặt cọc mơ hồ | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |
| TC-IT-AIQ-011 | AI-IMG-011 | Gym | Ground Truth riêng đã duyệt; so sánh toàn bộ trường | P2 | NOT RUN |

## Tiêu chí nghiệm thu theo 05-requirements.md
NFR-AIQ-01: số tiền >=95%, ngày >=90%, loại >=90%, nội dung >=85%. Với 11 ảnh đánh giá đủ: lần lượt tối thiểu 11, 10, 10, 10 ảnh đúng. Ngày nghiệp vụ dùng observed_date; timestamp UTC báo cáo riêng. NFR-AIQ-02: danh mục >=85% trên ảnh đủ căn cứ; loại 002 và 010 khỏi mẫu số chính vì thiếu/mơ hồ căn cứ, báo cáo riêng khả năng từ chối hoặc lựa chọn hợp lý. Với 9 ảnh đủ căn cứ cần ít nhất 8 đúng. Không kết luận đạt nếu còn mẫu chưa đánh giá trong phạm vi nghiệm thu. Không thay đổi nhãn gốc.

## Truy vết
Tất cả TC ánh xạ COND-AIQ-001..004, FR-TXN-07, NFR-AIQ-01; COND-AIQ-005, FR-TXN-08, NFR-AIQ-02 áp dụng tập đủ căn cứ (001,003–009,011). COND-TXN-116..120,172 được bao phủ một phần qua dữ liệu thực; 121 chỉ kiểm tra ID thuộc A, chưa kiểm thử cách ly chủ động. Các điều kiện lỗi provider, ảnh thiếu số tiền, ngoại tệ, ngày sai, danh mục inactive/trùng tên/xóa đồng thời, không ghi DB và UI chưa được bộ 11 ảnh chứng minh; giữ trạng thái chưa bao phủ tương ứng.

## Bằng chứng công cụ
CI offline [51952603057](https://github.com/mpiceus/finmate/actions/runs/51952603057), commit 6d9396c75de12b5b1696767facf525d33e2bd81b: PASS compileall và unittest runner/evaluator. Không tính vào kết quả sản phẩm. SHA ảnh gốc, seed và chạy provider chưa xác minh.
