# 2.1. Phân tích yêu cầu kiểm thử

**Bản phân tích yêu cầu kiểm thử đã cập nhật; chưa thực thi kiểm thử.**

## 2.1.1. Căn cứ và phương pháp

Căn cứ: 00-brs.md, 01-business-list.md, 02-function-list.md, 03-business-rules.md, 04-data-constraints.md, 05-requirements.md và 10-test-plan.md trên nhánh docs/business-spec; đối chiếu source feature và migration đã thực hiện trong các phiên rà soát. Phạm vi Android Flutter, REST API, Laravel, PostgreSQL, scheduler và AI ảnh chuyển khoản. Không kiểm thử UI web, iOS hoặc thao tác phá hủy production. Không loại bỏ yêu cầu chỉ vì chưa triển khai.

Mã COND-[MODULE]-[NNN] đánh số trong từng nhóm. U: Unit, I: Integration, S: System; Tĩnh: đánh giá tài liệu/cấu hình. FUN: chức năng; SEC: bảo mật; PER: hiệu năng; REL: độ tin cậy; USA: khả năng sử dụng; COM: tương thích; MAI: bảo trì; AIQ: chất lượng AI. Priority theo điểm rủi ro cao nhất liên quan (P1 17–25, P2 10–16, P3 5–9, P4 1–4). Dấu — nghĩa là không có tham chiếu. Một điều kiện có thể có nhiều mức và loại kiểm thử.

## 2.1.2. Rà soát yêu cầu

| ID | Nội dung | Trạng thái rà soát | Kết luận và hướng kiểm thử |
|---|---|---|---|
| REV-01 | Chuyển tiền tương lai thiếu số dư | Đã làm rõ | Kiểm tra toàn bộ dòng thời gian; từ chối và rollback nếu âm; BR-TXN-14,24,25. |
| REV-02 | Khả thi mục tiêu | Chưa đáp ứng đầy đủ | Giữ FR-SAV-11; chưa xét đủ thu nhập dự kiến và chi định kỳ. |
| REV-03 | Đề xuất tiết kiệm | Chưa đáp ứng đầy đủ | Giữ FR-SAV-13 và các điều kiện đề xuất. |
| REV-04 | Hoàn thành với chi tương lai | Đã làm rõ | Cho phép chi tương lai hợp lệ; hoàn thành và giải phóng ngay, chi có hiệu lực theo ngày; BR-SAV-23. |
| REV-05 | Tích lũy và tiến độ khi hoàn thành | Đã làm rõ | Saved và remaining bằng 0, progress 100%; SAV-081. |
| REV-06 | Mốc tính tiết kiệm ngày | Chưa đáp ứng đầy đủ | Dùng max(hôm nay, ngày bắt đầu) cho cả hai phép tính; code tính mức ngày từ hôm nay; BR-SAV-18. |
| REV-07 | Cơ cấu thu nhập | Chưa đáp ứng đầy đủ | Giữ yêu cầu; phân biệt API và UI. |
| REV-08 | Ngày đóng góp và dành riêng | Đã làm rõ | Dành riêng có hiệu lực ngay; biểu đồ lọc ngày ghi nhận. |
| REV-09 | Làm mới dữ liệu | Cần thực thi | Đối chiếu dữ liệu liên màn hình và phản hồi cũ. |
| REV-10 | Giới hạn 3660 ngày | Chưa đáp ứng đầy đủ | Kiểm tra sau áp dụng mặc định; RPT-111,112. |
| REV-11 | Chu kỳ và scheduler | Đã làm rõ | Giữ ngày gốc, bù kỳ hợp lệ, không trùng; REC-128–134. |
| REV-12 | Sửa/hủy và khả dụng | Đã làm rõ | Tính lại dòng thời gian, rollback nếu âm; dành riêng và giải phóng không đổi tài sản. |

Giới hạn: mẫu AI 10 ảnh, mẫu số danh mục chỉ gồm ảnh đủ căn cứ; giữ nguyên ngưỡng. Đo hiệu năng theo Test Plan. Lỗi mạng phải đối chiếu trạng thái thực tế, không giả định retry tự động.

## 2.1.3. Điều kiện kiểm thử


### AUT

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-AUT-001 | AUT | Đăng ký email | Email mới hợp lệ tạo đúng một tài khoản | FR-AUT-01 | BR-AUT-01 | DC-AUT-03, DC-AUT-04 | — | RSK-AUT-01 | P2 | I,S | FUN |
| COND-AUT-002 | AUT | Đăng ký email | Email đã tồn tại bị từ chối | FR-AUT-01 | BR-AUT-01 | DC-AUT-03, DC-AUT-04 | — | RSK-AUT-01 | P2 | I,S | FUN |
| COND-AUT-003 | AUT | Đăng ký email | Email trùng sau chuẩn hóa chữ hoa thường bị từ chối | FR-AUT-01 | BR-AUT-01 | DC-AUT-03, DC-AUT-04 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-004 | AUT | Đăng ký email | Email trùng sau bỏ khoảng trắng bị từ chối | FR-AUT-01 | BR-AUT-01 | DC-AUT-03, DC-AUT-04 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-005 | AUT | Đăng ký email | Hai yêu cầu đăng ký đồng thời cùng email không tạo trùng | FR-AUT-01 | BR-AUT-01 | DC-AUT-03, DC-AUT-04 | — | RSK-AUT-01, RSK-REL-04 | P1 | I | FUN,REL |
| COND-AUT-006 | AUT | Kiểm tra Tên | Tên: 1 ký tự — chấp nhận | FR-AUT-01 | — | DC-AUT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-AUT-007 | AUT | Kiểm tra Tên | Tên: 100 ký tự — chấp nhận | FR-AUT-01 | — | DC-AUT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-AUT-008 | AUT | Kiểm tra Tên | Tên: thiếu — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-AUT-009 | AUT | Kiểm tra Tên | Tên: rỗng — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-AUT-010 | AUT | Kiểm tra Tên | Tên: 101 ký tự — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-AUT-011 | AUT | Kiểm tra Tên | Tên: số — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-AUT-012 | AUT | Kiểm tra Email | Email: đúng định dạng — chấp nhận | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-013 | AUT | Kiểm tra Email | Email: thiếu — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-014 | AUT | Kiểm tra Email | Email: rỗng — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-015 | AUT | Kiểm tra Email | Email: sai định dạng — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-016 | AUT | Kiểm tra Email | Email: 256 ký tự — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-017 | AUT | Kiểm tra Mật khẩu | Mật khẩu: 8 ký tự — chấp nhận | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-018 | AUT | Kiểm tra Mật khẩu | Mật khẩu: 9 ký tự — chấp nhận | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-019 | AUT | Kiểm tra Mật khẩu | Mật khẩu: thiếu — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-020 | AUT | Kiểm tra Mật khẩu | Mật khẩu: 7 ký tự — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-021 | AUT | Kiểm tra Mật khẩu | Mật khẩu: không phải chuỗi — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-022 | AUT | Kiểm tra Xác nhận mật khẩu | Xác nhận mật khẩu: khớp — chấp nhận | FR-AUT-01 | — | DC-AUT-06 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-023 | AUT | Kiểm tra Xác nhận mật khẩu | Xác nhận mật khẩu: không khớp — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-06 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-024 | AUT | Kiểm tra Xác nhận mật khẩu | Xác nhận mật khẩu: thiếu — từ chối, không đổi dữ liệu | FR-AUT-01 | — | DC-AUT-06 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-025 | AUT | Google | Token hợp lệ đăng ký tài khoản mới | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | RSK-AUT-03 | P2 | I,S | FUN |
| COND-AUT-026 | AUT | Google | Token hợp lệ đăng nhập đúng tài khoản | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | RSK-AUT-03 | P2 | I,S | FUN |
| COND-AUT-027 | AUT | Google | Token sai chữ ký bị từ chối | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | RSK-AUT-03 | P2 | I | FUN |
| COND-AUT-028 | AUT | Google | Token hết hạn bị từ chối | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | RSK-AUT-03 | P2 | I | FUN |
| COND-AUT-029 | AUT | Google | Token sai audience bị từ chối | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | RSK-AUT-03 | P2 | I | FUN |
| COND-AUT-030 | AUT | Google | Token vượt 8192 ký tự bị từ chối | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | RSK-AUT-03 | P2 | I | FUN |
| COND-AUT-031 | AUT | Đăng nhập email | Thông tin đúng tạo phiên | FR-AUT-05 | BR-AUT-02 | DC-AUT-07 | — | RSK-AUT-01 | P2 | I,S | FUN |
| COND-AUT-032 | AUT | Đăng nhập email | Sai mật khẩu không tạo phiên | FR-AUT-05 | BR-AUT-02 | DC-AUT-07 | — | RSK-AUT-01 | P2 | I,S | FUN |
| COND-AUT-033 | AUT | Đăng nhập email | Email không tồn tại không tạo phiên | FR-AUT-05 | BR-AUT-02 | DC-AUT-07 | — | RSK-AUT-01 | P2 | I,S | FUN |
| COND-AUT-034 | AUT | Đăng nhập email | Mật khẩu thiếu bị từ chối | FR-AUT-05 | BR-AUT-02 | DC-AUT-07 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-035 | AUT | Đăng nhập email | Mật khẩu không phải chuỗi bị từ chối | FR-AUT-05 | BR-AUT-02 | DC-AUT-07 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-036 | AUT | Hồ sơ | Đọc đúng hồ sơ bản thân | FR-AUT-09, FR-AUT-10 | BR-AUT-03, BR-AUT-04 | DC-AUT-10 | NFR-SEC-02 | RSK-SEC-01 | P1 | I,S | FUN,SEC |
| COND-AUT-037 | AUT | Hồ sơ | Cập nhật tên hợp lệ và đọc lại | FR-AUT-09, FR-AUT-10 | BR-AUT-03, BR-AUT-04 | DC-AUT-10 | NFR-SEC-02 | RSK-SEC-03 | P2 | I,S | FUN |
| COND-AUT-038 | AUT | Hồ sơ | Không cho đổi email | FR-AUT-09, FR-AUT-10 | BR-AUT-03, BR-AUT-04 | DC-AUT-10 | NFR-SEC-02 | RSK-SEC-01 | P1 | I,S | FUN |
| COND-AUT-039 | AUT | Hồ sơ | Không đọc hồ sơ người khác | FR-AUT-09, FR-AUT-10 | BR-AUT-03, BR-AUT-04 | DC-AUT-10 | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-AUT-040 | AUT | Hồ sơ | Không sửa hồ sơ người khác | FR-AUT-09, FR-AUT-10 | BR-AUT-03, BR-AUT-04 | DC-AUT-10 | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-AUT-041 | AUT | Kiểm tra Mật khẩu hiện tại | Mật khẩu hiện tại: đúng — chấp nhận | FR-AUT-12 | BR-AUT-05 | DC-AUT-08 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-042 | AUT | Kiểm tra Mật khẩu hiện tại | Mật khẩu hiện tại: thiếu — từ chối, không đổi dữ liệu | FR-AUT-12 | BR-AUT-05 | DC-AUT-08 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-043 | AUT | Kiểm tra Mật khẩu hiện tại | Mật khẩu hiện tại: sai — từ chối, không đổi dữ liệu | FR-AUT-12 | BR-AUT-05 | DC-AUT-08 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-044 | AUT | Kiểm tra Mật khẩu hiện tại | Mật khẩu hiện tại: không phải chuỗi — từ chối, không đổi dữ liệu | FR-AUT-12 | BR-AUT-05 | DC-AUT-08 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-045 | AUT | Kiểm tra Mật khẩu mới | Mật khẩu mới: 8 ký tự khác mật khẩu cũ — chấp nhận | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-046 | AUT | Kiểm tra Mật khẩu mới | Mật khẩu mới: 7 ký tự — từ chối, không đổi dữ liệu | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-047 | AUT | Kiểm tra Mật khẩu mới | Mật khẩu mới: trùng mật khẩu cũ — từ chối, không đổi dữ liệu | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-048 | AUT | Kiểm tra Mật khẩu mới | Mật khẩu mới: thiếu — từ chối, không đổi dữ liệu | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-049 | AUT | Đổi mật khẩu | Đổi thành công rồi đăng nhập bằng mật khẩu mới | FR-AUT-12 | BR-AUT-05 | DC-AUT-09 | — | RSK-AUT-01 | P2 | I,S | FUN |
| COND-AUT-050 | AUT | Đổi mật khẩu | Mật khẩu cũ không còn đăng nhập được | FR-AUT-12 | BR-AUT-05 | DC-AUT-09 | — | RSK-AUT-01 | P2 | I,S | FUN |
| COND-AUT-051 | AUT | Đăng xuất | Đăng xuất thu hồi token | FR-AUT-11 | BR-AUT-06 | — | NFR-SEC-05 | RSK-AUT-02, RSK-SEC-05 | P1 | I,S | FUN |
| COND-AUT-052 | AUT | Đăng xuất | Token đã thu hồi không truy cập tài nguyên bảo vệ | FR-AUT-11 | BR-AUT-06 | — | NFR-SEC-05 | RSK-AUT-02, RSK-SEC-05 | P1 | I | FUN |
| COND-AUT-053 | AUT | Đăng xuất | Đăng nhập lại tạo phiên hợp lệ | FR-AUT-11 | BR-AUT-06 | — | NFR-SEC-05 | RSK-AUT-02 | P2 | I,S | FUN |
| COND-AUT-054 | AUT | Chuẩn hóa tên đăng ký | Bỏ khoảng trắng đầu cuối của họ tên trước validation | FR-AUT-01 | — | DC-AUT-01 | — | RSK-AUT-01 | P2 | U | FUN |
| COND-AUT-055 | AUT | Kiểu dữ liệu tên | Không ép kiểu số thành chuỗi trước validation | FR-AUT-09 | — | DC-AUT-01 | — | RSK-AUT-01 | P2 | U | FUN |
| COND-AUT-056 | AUT | Xung đột Google | Email đã tồn tại với subject mới bị từ chối, không tự liên kết hoặc tạo token | FR-AUT-02 | BR-AUT-01 | — | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-057 | AUT | Đổi mật khẩu | Thu hồi phiên khác của cùng người dùng, giữ phiên hiện tại và phiên người khác | FR-AUT-12 | — | — | NFR-SEC-12 | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-058 | AUT | Đăng xuất | Đăng xuất phiên hiện tại không làm mất phiên khác | FR-AUT-11 | BR-AUT-06 | — | NFR-SEC-05 | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-059 | AUT | Google token | Thiếu token bị từ chối | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-060 | AUT | Google token | Token rỗng bị từ chối | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-061 | AUT | Google token | Token kiểu số bị từ chối | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-062 | AUT | Cập nhật hồ sơ | Tên 1 ký tự được lưu | FR-AUT-09 | — | DC-AUT-01 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-063 | AUT | Cập nhật hồ sơ | Tên 100 ký tự được lưu | FR-AUT-09 | — | DC-AUT-01 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-064 | AUT | Cập nhật hồ sơ | Tên 101 ký tự bị từ chối | FR-AUT-09 | — | DC-AUT-01 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-065 | AUT | Cập nhật hồ sơ | Tên rỗng bị từ chối | FR-AUT-09 | — | DC-AUT-01 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-066 | AUT | Cập nhật hồ sơ | Tên kiểu số bị từ chối | FR-AUT-09 | — | DC-AUT-01 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-067 | AUT | Đổi mật khẩu | Thiếu xác nhận mật khẩu mới bị từ chối | FR-AUT-12 | — | DC-AUT-06 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-068 | AUT | Đổi mật khẩu | Xác nhận mật khẩu mới không khớp bị từ chối | FR-AUT-12 | — | DC-AUT-06 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-069 | AUT | Đăng nhập email | Tài khoản Google không có mật khẩu không đăng nhập được bằng mật khẩu | FR-AUT-05 | BR-AUT-02 | — | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-070 | AUT | Biên email | Email ASCII 254 octet hợp lệ được chấp nhận | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-071 | AUT | Biên email | Email ASCII 253 octet hợp lệ được chấp nhận | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-072 | AUT | Biên email | Email ASCII 255 octet bị từ chối | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-073 | AUT | Đăng ký | Mật khẩu rỗng bị từ chối | FR-AUT-01 | — | DC-AUT-05 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-074 | AUT | Đăng nhập email | Email thiếu bị từ chối | FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-075 | AUT | Đăng nhập email | Email rỗng bị từ chối | FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-076 | AUT | Đăng nhập email | Email sai định dạng bị từ chối | FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-077 | AUT | Đăng nhập email | Email 256 octet bị từ chối | FR-AUT-05 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-078 | AUT | Đăng nhập | Mật khẩu rỗng bị từ chối | FR-AUT-05 | — | DC-AUT-07 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-079 | AUT | Đổi mật khẩu | Mật khẩu hiện tại rỗng bị từ chối | FR-AUT-12 | BR-AUT-05 | DC-AUT-08 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-080 | AUT | Đổi mật khẩu | Mật khẩu mới rỗng bị từ chối | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-081 | AUT | Đổi mật khẩu | Mật khẩu mới kiểu số bị từ chối | FR-AUT-12 | — | DC-AUT-09 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-082 | AUT | Google token | Token 8192 ký tự được chuyển tới verifier; identity hợp lệ giả lập được chấp nhận | FR-AUT-02, FR-AUT-06 | — | DC-AUT-11 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-083 | AUT | Biên email | Nhãn miền 62 octet hợp lệ được chấp nhận | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-084 | AUT | Biên email | Nhãn miền 63 octet hợp lệ được chấp nhận | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-085 | AUT | Biên email | Nhãn miền 64 octet bị từ chối | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-086 | AUT | Biên email | Local-part 63 octet hợp lệ được chấp nhận | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-087 | AUT | Biên email | Local-part 64 octet hợp lệ được chấp nhận | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-088 | AUT | Biên email | Local-part 65 octet bị từ chối | FR-AUT-01 | — | DC-AUT-02 | — | RSK-AUT-01 | P2 | I | FUN |
| COND-AUT-089 | AUT | Đăng ký thất bại | Lỗi cấp dữ liệu mặc định không để lại user, account, category hoặc token | FR-AUT-01 | — | — | — | RSK-AUT-01 | P2 | I | REL |
| COND-AUT-090 | AUT | Đổi mật khẩu | Tài khoản Google không có mật khẩu hiện tại bị từ chối đổi mật khẩu | FR-AUT-12 | BR-AUT-05 | DC-AUT-08 | — | RSK-AUT-01 | P2 | I | FUN |

### ACC

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-ACC-001 | ACC | Nguồn tiền mặc định | Tài khoản mới có đúng một nguồn CASH | FR-ACC-01 | BR-ACC-01, BR-ACC-02 | — | — | RSK-ACC-04 | P2 | I,S | FUN |
| COND-ACC-002 | ACC | Nguồn tiền mặc định | Đăng nhập lại không tạo thêm CASH | FR-ACC-01 | BR-ACC-01, BR-ACC-02 | — | — | RSK-ACC-04 | P2 | I,S | FUN |
| COND-ACC-003 | ACC | Nguồn tiền mặc định | Không tạo thêm CASH qua API | FR-ACC-01 | BR-ACC-01, BR-ACC-02 | — | — | RSK-ACC-04 | P2 | I | FUN |
| COND-ACC-004 | ACC | Kiểm tra Tên nguồn | Tên nguồn: 1 ký tự — chấp nhận | FR-ACC-02 | — | DC-ACC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-005 | ACC | Kiểm tra Tên nguồn | Tên nguồn: 100 ký tự — chấp nhận | FR-ACC-02 | — | DC-ACC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-006 | ACC | Kiểm tra Tên nguồn | Tên nguồn: thiếu — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-007 | ACC | Kiểm tra Tên nguồn | Tên nguồn: rỗng — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-008 | ACC | Kiểm tra Tên nguồn | Tên nguồn: 101 ký tự — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-009 | ACC | Kiểm tra Tên nguồn | Tên nguồn: số — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-010 | ACC | Kiểm tra Loại nguồn | Loại nguồn: REGULAR — chấp nhận | FR-ACC-02 | — | DC-ACC-02 | — | RSK-ACC-03 | P2 | I | FUN |
| COND-ACC-011 | ACC | Kiểm tra Loại nguồn | Loại nguồn: SAVINGS — chấp nhận | FR-ACC-02 | — | DC-ACC-02 | — | RSK-ACC-03 | P2 | I | FUN |
| COND-ACC-012 | ACC | Kiểm tra Loại nguồn | Loại nguồn: CASH bổ sung — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-02 | — | RSK-ACC-04 | P2 | I | FUN |
| COND-ACC-013 | ACC | Kiểm tra Loại nguồn | Loại nguồn: giá trị ngoài enum — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-02 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-014 | ACC | Kiểm tra Loại nguồn | Loại nguồn: thiếu — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-02 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-015 | ACC | Kiểm tra Tên ngân hàng | Tên ngân hàng: 1 ký tự — chấp nhận | FR-ACC-02 | BR-ACC-03 | DC-ACC-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-016 | ACC | Kiểm tra Tên ngân hàng | Tên ngân hàng: 100 ký tự — chấp nhận | FR-ACC-02 | BR-ACC-03 | DC-ACC-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-017 | ACC | Kiểm tra Tên ngân hàng | Tên ngân hàng: thiếu — từ chối, không đổi dữ liệu | FR-ACC-02 | BR-ACC-03 | DC-ACC-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-018 | ACC | Kiểm tra Tên ngân hàng | Tên ngân hàng: rỗng — từ chối, không đổi dữ liệu | FR-ACC-02 | BR-ACC-03 | DC-ACC-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-019 | ACC | Kiểm tra Tên ngân hàng | Tên ngân hàng: 101 ký tự — từ chối, không đổi dữ liệu | FR-ACC-02 | BR-ACC-03 | DC-ACC-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-020 | ACC | Kiểm tra Số tài khoản | Số tài khoản: 1 ký tự — chấp nhận | FR-ACC-02 | BR-ACC-03 | DC-ACC-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-021 | ACC | Kiểm tra Số tài khoản | Số tài khoản: 50 ký tự — chấp nhận | FR-ACC-02 | BR-ACC-03 | DC-ACC-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-022 | ACC | Kiểm tra Số tài khoản | Số tài khoản: thiếu — từ chối, không đổi dữ liệu | FR-ACC-02 | BR-ACC-03 | DC-ACC-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-023 | ACC | Kiểm tra Số tài khoản | Số tài khoản: rỗng — từ chối, không đổi dữ liệu | FR-ACC-02 | BR-ACC-03 | DC-ACC-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-024 | ACC | Kiểm tra Số tài khoản | Số tài khoản: 51 ký tự — từ chối, không đổi dữ liệu | FR-ACC-02 | BR-ACC-03 | DC-ACC-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-025 | ACC | Tính duy nhất | Trùng ngân hàng và số tài khoản cùng chủ bị từ chối | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | RSK-ACC-04 | P2 | I | FUN |
| COND-ACC-026 | ACC | Tính duy nhất | Cùng số tài khoản khác ngân hàng được chấp nhận | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | RSK-ACC-04 | P2 | I | FUN |
| COND-ACC-027 | ACC | Tính duy nhất | Cùng ngân hàng khác số tài khoản được chấp nhận | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | RSK-ACC-04 | P2 | I | FUN |
| COND-ACC-028 | ACC | Tính duy nhất | Cặp giống nhau của người khác được chấp nhận | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | RSK-ACC-04 | P2 | I | FUN |
| COND-ACC-029 | ACC | Tính duy nhất | Hai yêu cầu đồng thời không tạo trùng | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | RSK-ACC-04 | P2 | I | FUN,REL |
| COND-ACC-030 | ACC | Kiểm tra Số dư đầu | Số dư đầu: 0 — chấp nhận | FR-ACC-02 | — | DC-ACC-06 | — | RSK-ACC-01 | P1 | I | FUN |
| COND-ACC-031 | ACC | Kiểm tra Số dư đầu | Số dư đầu: 0.01 — chấp nhận | FR-ACC-02 | — | DC-ACC-06 | — | RSK-ACC-01 | P1 | I | FUN |
| COND-ACC-032 | ACC | Kiểm tra Số dư đầu | Số dư đầu: 9999999999999.99 — chấp nhận | FR-ACC-02 | — | DC-ACC-06 | — | RSK-ACC-01 | P1 | I | FUN |
| COND-ACC-033 | ACC | Kiểm tra Số dư đầu | Số dư đầu: -0.01 — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-06 | — | RSK-ACC-01 | P1 | I | FUN |
| COND-ACC-034 | ACC | Kiểm tra Số dư đầu | Số dư đầu: 10000000000000 — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-06 | — | RSK-ACC-01 | P1 | I | FUN |
| COND-ACC-035 | ACC | Kiểm tra Số dư đầu | Số dư đầu: 0.001 — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-06 | — | RSK-ACC-01 | P1 | I | FUN |
| COND-ACC-036 | ACC | Kiểm tra Số dư đầu | Số dư đầu: chuỗi không phải số — từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-ACC-06 | — | RSK-ACC-01 | P1 | I | FUN |
| COND-ACC-037 | ACC | Số dư hệ thống | Tự gán current_balance khi tạo bị từ chối | FR-ACC-02, FR-ACC-06 | BR-ACC-05 | DC-ACC-07 | — | RSK-ACC-01, RSK-SEC-03 | P1 | I | FUN |
| COND-ACC-038 | ACC | Số dư hệ thống | Tự gán current_balance khi sửa bị từ chối | FR-ACC-02, FR-ACC-06 | BR-ACC-05 | DC-ACC-07 | — | RSK-ACC-01, RSK-SEC-03 | P1 | I | FUN |
| COND-ACC-039 | ACC | Số dư nguồn | Nguồn chưa giao dịch bằng số dư đầu | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-040 | ACC | Số dư nguồn | Thu có hiệu lực tăng số dư | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-041 | ACC | Số dư nguồn | Chi có hiệu lực giảm số dư | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-042 | ACC | Số dư nguồn | Chuyển vào tăng số dư | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-043 | ACC | Số dư nguồn | Chuyển ra giảm số dư | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-044 | ACC | Số dư nguồn | Giao dịch tương lai chưa đổi số dư | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-045 | ACC | Số dư nguồn | Giao dịch hủy không còn hiệu lực | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-046 | ACC | Tổng tài sản | Tổng nhiều nguồn đúng số dư | FR-ACC-05 | BR-ACC-06 | — | — | RSK-ACC-02 | P1 | I,S | FUN |
| COND-ACC-047 | ACC | Tổng tài sản | Không cộng trùng chuyển nội bộ | FR-ACC-05 | BR-ACC-06 | — | — | RSK-ACC-02 | P1 | I,S | FUN |
| COND-ACC-048 | ACC | Tổng tài sản | Không cộng dữ liệu người khác | FR-ACC-05 | BR-ACC-06 | — | — | RSK-ACC-02 | P1 | I | FUN,SEC |
| COND-ACC-049 | ACC | Cập nhật nguồn | Sửa tên hợp lệ | FR-ACC-06 | BR-ACC-07, BR-ACC-08 | DC-ACC-08 | — | RSK-ACC-03 | P2 | I,S | FUN |
| COND-ACC-050 | ACC | Cập nhật nguồn | Đổi số dư đầu khi chưa có giao dịch | FR-ACC-06 | BR-ACC-07, BR-ACC-08 | DC-ACC-08 | — | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-051 | ACC | Cập nhật nguồn | Đổi số dư đầu sau khi có giao dịch bị từ chối | FR-ACC-06 | BR-ACC-07, BR-ACC-08 | DC-ACC-08 | — | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-052 | ACC | Cập nhật nguồn | Đổi loại nguồn bị từ chối | FR-ACC-06 | BR-ACC-07, BR-ACC-08 | DC-ACC-08 | — | RSK-ACC-03 | P2 | I | FUN |
| COND-ACC-053 | ACC | Trạng thái nguồn | Ngừng nguồn thường giữ lịch sử | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | I,S | FUN,REL |
| COND-ACC-054 | ACC | Trạng thái nguồn | Ngừng CASH bị từ chối | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | I,S | FUN |
| COND-ACC-055 | ACC | Trạng thái nguồn | Nguồn ngừng không dùng cho giao dịch mới | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | I,S | FUN |
| COND-ACC-056 | ACC | Trạng thái nguồn | Nguồn ngừng không dùng cho lịch mới | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | I,S | FUN |
| COND-ACC-057 | ACC | Trạng thái nguồn | Nguồn ngừng không dùng cho đóng góp mới | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | I,S | FUN |
| COND-ACC-058 | ACC | Trạng thái nguồn | Kích hoạt lại cho phép sử dụng | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | I,S | FUN |
| COND-ACC-059 | ACC | Khả dụng | Không dành riêng thì khả dụng bằng số dư | FR-ACC-04 | BR-ACC-12 | — | — | RSK-ACC-01 | P1 | U,I,S | FUN |
| COND-ACC-060 | ACC | Khả dụng | Dành riêng làm giảm khả dụng không giảm số dư | FR-ACC-04 | BR-ACC-12 | — | — | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-061 | ACC | Khả dụng | Giải phóng làm tăng khả dụng | FR-ACC-04 | BR-ACC-12 | — | — | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-062 | ACC | Khả dụng | Nhiều mục tiêu cùng nguồn được cộng đúng | FR-ACC-04 | BR-ACC-12 | — | — | RSK-ACC-01 | P1 | I,S | FUN |
| COND-ACC-063 | ACC | Kiểm tra page | page: bỏ trống — chấp nhận | FR-ACC-03 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-064 | ACC | Kiểm tra page | page: 1 — chấp nhận | FR-ACC-03 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-065 | ACC | Kiểm tra page | page: 0 — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-066 | ACC | Kiểm tra page | page: -1 — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-067 | ACC | Kiểm tra page | page: 1.5 — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-068 | ACC | Kiểm tra page | page: abc — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-069 | ACC | Kiểm tra per_page | per_page: bỏ trống — chấp nhận | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-070 | ACC | Kiểm tra per_page | per_page: 1 — chấp nhận | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-071 | ACC | Kiểm tra per_page | per_page: 50 — chấp nhận | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-072 | ACC | Kiểm tra per_page | per_page: 100 — chấp nhận | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-073 | ACC | Kiểm tra per_page | per_page: 0 — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-074 | ACC | Kiểm tra per_page | per_page: -1 — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-075 | ACC | Kiểm tra per_page | per_page: 101 — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-076 | ACC | Kiểm tra per_page | per_page: 1.5 — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-077 | ACC | Kiểm tra per_page | per_page: abc — từ chối, không đổi dữ liệu | FR-ACC-03 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-ACC-078 | ACC | Phân trang | Trang kế tiếp không trùng bản ghi | FR-ACC-03 | — | DC-COM-04, DC-COM-05 | — | RSK-ACC-02 | P1 | I | FUN |
| COND-ACC-079 | ACC | Phân trang | Trang vượt cuối không trả bản ghi sai | FR-ACC-03 | — | DC-COM-04, DC-COM-05 | — | RSK-ACC-02 | P1 | I | FUN |
| COND-ACC-080 | ACC | Trường hệ thống | Tạo đối tượng với user_id do client tự gán bị từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-COM-02 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-ACC-081 | ACC | Trường hệ thống | Tạo đối tượng với status do client tự gán bị từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-COM-06 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-ACC-082 | ACC | Trường hệ thống | Tạo đối tượng với account_id do client tự gán bị từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-COM-03 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-ACC-083 | ACC | Trường hệ thống | Tạo đối tượng với current_balance do client tự gán bị từ chối, không đổi dữ liệu | FR-ACC-02 | — | DC-COM-07 | NFR-SEC-06 | RSK-ACC-01, RSK-SEC-03 | P1 | I | SEC |
| COND-ACC-084 | ACC | Xác thực API | Không token bị từ chối | FR-ACC-03 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-ACC-085 | ACC | Xác thực API | Token không hợp lệ bị từ chối | FR-ACC-03 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-ACC-086 | ACC | Xác thực API | Token thu hồi bị từ chối | FR-ACC-03 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-ACC-087 | ACC | Chuẩn hóa số tài khoản khi tạo | Bỏ khoảng trắng hai đầu, giữ nguyên số 0 đầu và kiểu chuỗi trước validation | FR-ACC-02 | — | DC-ACC-04 | — | RSK-SEC-03 | P2 | U | FUN |
| COND-ACC-088 | ACC | Chuẩn hóa số tài khoản khi cập nhật | Bỏ khoảng trắng hai đầu, giữ nguyên số 0 đầu và kiểu chuỗi trước validation | FR-ACC-06 | — | DC-ACC-04 | — | RSK-SEC-03 | P2 | U | FUN |
| COND-ACC-089 | ACC | Chuẩn hóa trước validation | account_name:  BIDV — BIDV | FR-ACC-02 | — | DC-ACC-01 | — | — | P2 | U | FUN |
| COND-ACC-090 | ACC | Chuẩn hóa trước validation | bank_name:  VCB — VCB | FR-ACC-02 | — | DC-ACC-03 | — | — | P2 | U | FUN |
| COND-ACC-091 | ACC | Chuẩn hóa trước validation | account_name: số 123 — giữ kiểu số | FR-ACC-02 | — | DC-ACC-01 | — | — | P2 | U | FUN |
| COND-ACC-092 | ACC | Chuẩn hóa trước validation | bank_name: số 123 — giữ kiểu số | FR-ACC-02 | — | DC-ACC-03 | — | — | P2 | U | FUN |
| COND-ACC-093 | ACC | Chuẩn hóa trước validation | bank_account_number: số 123 — giữ kiểu số | FR-ACC-02 | — | DC-ACC-04 | — | — | P2 | U | FUN |
| COND-ACC-094 | ACC | Chuẩn hóa trước validation | account_name:  BIDV — BIDV | FR-ACC-06 | — | DC-ACC-01 | — | — | P2 | U | FUN |
| COND-ACC-095 | ACC | Chuẩn hóa trước validation | bank_name:  VCB — VCB | FR-ACC-06 | — | DC-ACC-03 | — | — | P2 | U | FUN |
| COND-ACC-096 | ACC | Chuẩn hóa trước validation | account_name: số 123 — giữ kiểu số | FR-ACC-06 | — | DC-ACC-01 | — | — | P2 | U | FUN |
| COND-ACC-097 | ACC | Chuẩn hóa trước validation | bank_name: số 123 — giữ kiểu số | FR-ACC-06 | — | DC-ACC-03 | — | — | P2 | U | FUN |
| COND-ACC-098 | ACC | Chuẩn hóa trước validation | bank_account_number: số 123 — giữ kiểu số | FR-ACC-06 | — | DC-ACC-04 | — | — | P2 | U | FUN |
| COND-ACC-099 | ACC | Tạo nguồn | bank_name = số 123 — 422 | FR-ACC-02 | — | DC-ACC-03 | — | — | P2 | I | FUN |
| COND-ACC-100 | ACC | Tạo nguồn | bank_account_number = số 123 — 422 | FR-ACC-02 | — | DC-ACC-04 | — | — | P2 | I | FUN |
| COND-ACC-101 | ACC | Tạo nguồn | bank_account_number = 001234 — 201; giữ số 0 đầu | FR-ACC-02 | — | DC-ACC-04 | — | — | P2 | I | FUN |
| COND-ACC-102 | ACC | Tạo nguồn | bank bidv cùng số — 409 | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | — | P2 | I | FUN |
| COND-ACC-103 | ACC | Tạo nguồn | bank có khoảng trắng cùng số — 409 | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | — | P2 | I | FUN |
| COND-ACC-104 | ACC | Tạo nguồn | cặp cũ INACTIVE — 409 | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | — | P2 | I | FUN |
| COND-ACC-105 | ACC | Tạo nguồn | SAVINGS trùng REGULAR — 409 | FR-ACC-02 | BR-ACC-04 | DC-ACC-05 | — | — | P2 | I | FUN |
| COND-ACC-106 | ACC | Tạo nguồn | initial_balance = thiếu — 201; 0.00 | FR-ACC-02 | — | DC-ACC-06 | — | — | P2 | I | FUN |
| COND-ACC-107 | ACC | Tính số dư | A đầu 0.30, chi 0.10 và 0.20 — A=0.00; timeline không exception | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | — | P2 | I | FUN |
| COND-ACC-108 | ACC | Tính số dư | A đầu 100, chi 0.01 x100 — A=99.00; timeline không exception | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | — | P2 | I | FUN |
| COND-ACC-109 | ACC | Cập nhật nguồn | gửi lại initial_balance cũ khi đã giao dịch — 200; không đổi (characterization) | FR-ACC-06 | BR-ACC-07 | — | — | — | P2 | I | FUN |
| COND-ACC-110 | ACC | Cập nhật nguồn | đổi bank và số sang cặp mới — 200 | FR-ACC-06 | BR-ACC-04 | — | — | — | P2 | I | FUN |
| COND-ACC-111 | ACC | Cập nhật nguồn | đổi sang cặp nguồn khác — 409 | FR-ACC-06 | BR-ACC-04 | — | — | — | P2 | I | FUN |
| COND-ACC-112 | ACC | Cập nhật nguồn | giữ cặp chính nguồn — 200 | FR-ACC-06 | BR-ACC-04 | — | — | — | P2 | I | FUN |
| COND-ACC-113 | ACC | Cập nhật nguồn | CASH thêm bank_name — 422 | FR-ACC-06 | BR-ACC-03 | — | — | — | P2 | I | FUN |
| COND-ACC-114 | ACC | Cập nhật nguồn | CASH thêm bank_account_number — 422 | FR-ACC-06 | BR-ACC-03 | — | — | — | P2 | I | FUN |
| COND-ACC-115 | ACC | Cập nhật nguồn | account_name = A — 200 | FR-ACC-06 | — | DC-ACC-01 | — | — | P2 | I | FUN |
| COND-ACC-116 | ACC | Cập nhật nguồn | account_name = A x100 — 200 | FR-ACC-06 | — | DC-ACC-01 | — | — | P2 | I | FUN |
| COND-ACC-117 | ACC | Cập nhật nguồn | account_name = A x101 — 422 | FR-ACC-06 | — | DC-ACC-01 | — | — | P2 | I | FUN |
| COND-ACC-118 | ACC | Cập nhật nguồn | account_name = rỗng — 422 | FR-ACC-06 | — | DC-ACC-01 | — | — | P2 | I | FUN |
| COND-ACC-119 | ACC | Cập nhật nguồn | account_name = số 123 — 422 | FR-ACC-06 | — | DC-ACC-01 | — | — | P2 | I | FUN |
| COND-ACC-120 | ACC | Cập nhật nguồn | bank_name = rỗng — 422 | FR-ACC-06 | — | DC-ACC-03 | — | — | P2 | I | FUN |
| COND-ACC-121 | ACC | Cập nhật nguồn | bank_name = A x101 — 422 | FR-ACC-06 | — | DC-ACC-03 | — | — | P2 | I | FUN |
| COND-ACC-122 | ACC | Cập nhật nguồn | bank_name = số 123 — 422 | FR-ACC-06 | — | DC-ACC-03 | — | — | P2 | I | FUN |
| COND-ACC-123 | ACC | Cập nhật nguồn | bank_account_number = rỗng — 422 | FR-ACC-06 | — | DC-ACC-04 | — | — | P2 | I | FUN |
| COND-ACC-124 | ACC | Cập nhật nguồn | bank_account_number = 1 x51 — 422 | FR-ACC-06 | — | DC-ACC-04 | — | — | P2 | I | FUN |
| COND-ACC-125 | ACC | Cập nhật nguồn | bank_account_number = số 123 — 422 | FR-ACC-06 | — | DC-ACC-04 | — | — | P2 | I | FUN |
| COND-ACC-126 | ACC | Cập nhật nguồn | initial_balance = 0 — 200 | FR-ACC-06 | — | DC-ACC-06 | — | — | P2 | I | FUN |
| COND-ACC-127 | ACC | Cập nhật nguồn | initial_balance = 0.01 — 200 | FR-ACC-06 | — | DC-ACC-06 | — | — | P2 | I | FUN |
| COND-ACC-128 | ACC | Cập nhật nguồn | initial_balance = 9999999999999.99 — 200 | FR-ACC-06 | — | DC-ACC-06 | — | — | P2 | I | FUN |
| COND-ACC-129 | ACC | Cập nhật nguồn | initial_balance = -0.01 — 422 | FR-ACC-06 | — | DC-ACC-06 | — | — | P2 | I | FUN |
| COND-ACC-130 | ACC | Cập nhật nguồn | initial_balance = 10000000000000 — 422 | FR-ACC-06 | — | DC-ACC-06 | — | — | P2 | I | FUN |
| COND-ACC-131 | ACC | Cập nhật nguồn | initial_balance = 0.001 — 422 | FR-ACC-06 | — | DC-ACC-06 | — | — | P2 | I | FUN |
| COND-ACC-132 | ACC | Cập nhật nguồn | initial_balance = abc — 422 | FR-ACC-06 | — | DC-ACC-06 | — | — | P2 | I | FUN |
| COND-ACC-133 | ACC | Cập nhật nguồn | status=DELETED — 422 | FR-ACC-06 | — | DC-ACC-09 | — | — | P2 | I | FUN |
| COND-ACC-134 | ACC | Cập nhật nguồn | user_id=B — 422 | FR-ACC-06 | — | — | NFR-SEC-06 | — | P2 | I | FUN |
| COND-ACC-135 | ACC | Cập nhật nguồn | account_id=ID khác — 422 | FR-ACC-06 | — | — | NFR-SEC-06 | — | P2 | I | FUN |
| COND-ACC-136 | ACC | Phân trang | page=3 per_page=50 — 5 records; total=105 | FR-ACC-03 | — | DC-COM-04, DC-COM-05 | — | — | P2 | I | FUN |
| COND-ACC-137 | ACC | Phân trang | fixture không nguồn — rỗng; total=0 | FR-ACC-03 | — | DC-COM-04, DC-COM-05 | — | — | P2 | I | FUN |
| COND-ACC-138 | ACC | Phân trang | cùng giá trị sort, đọc nhiều trang — ổn định, không trùng/mất ID | FR-ACC-03 | — | DC-COM-04, DC-COM-05 | — | — | P2 | I | FUN |
| COND-ACC-139 | ACC | Lọc danh sách | type=CASH — chỉ CASH | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-140 | ACC | Lọc danh sách | type=REGULAR — chỉ REGULAR | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-141 | ACC | Lọc danh sách | type=SAVINGS — chỉ SAVINGS | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-142 | ACC | Lọc danh sách | type=INVALID — 422 | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-143 | ACC | Lọc danh sách | status=ACTIVE — chỉ ACTIVE | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-144 | ACC | Lọc danh sách | status=INACTIVE — chỉ INACTIVE | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-145 | ACC | Lọc danh sách | status=INVALID — 422 | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-146 | ACC | Lọc danh sách | type=REGULAR&status=ACTIVE — thỏa cả hai | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-147 | ACC | Lọc danh sách | filter không khớp — rỗng | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-148 | ACC | Sắp xếp | sort=account_name&direction=asc — tên tăng | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-149 | ACC | Sắp xếp | sort=account_name&direction=desc — tên giảm | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-150 | ACC | Sắp xếp | sort=initial_balance&direction=asc — số tăng | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-151 | ACC | Sắp xếp | sort=initial_balance&direction=desc — số giảm | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-152 | ACC | Sắp xếp | sort=INVALID — 422 | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-153 | ACC | Sắp xếp | direction=INVALID — 422 | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-154 | ACC | Sắp xếp | không sort/direction — created_at giảm | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-155 | ACC | Sắp xếp | sort=account_type — loại giảm | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-156 | ACC | Sắp xếp | sort=status — status giảm | FR-ACC-03 | — | — | — | — | P2 | I | FUN |
| COND-ACC-157 | ACC | Cô lập dữ liệu | A list — không có B | FR-ACC-03 | — | — | NFR-SEC-02 | — | P2 | I | SEC |
| COND-ACC-158 | ACC | Cô lập dữ liệu | A GET ID B — 404 | FR-ACC-04 | — | — | NFR-SEC-02 | — | P2 | I | SEC |
| COND-ACC-159 | ACC | Cô lập dữ liệu | A PATCH ID B — 404; B không đổi | FR-ACC-06 | — | — | NFR-SEC-02 | — | P2 | I | SEC |
| COND-ACC-160 | ACC | Xác thực API | POST không token — 401 | FR-ACC-02 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-ACC-161 | ACC | Xác thực API | PATCH không token — 401 | FR-ACC-06 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-ACC-162 | ACC | Xác thực API | GET detail không token — 401 | FR-ACC-04 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-ACC-163 | ACC | Xác thực API | GET summary không token — 401 | FR-ACC-05 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-ACC-164 | ACC | Biên nghiệp vụ | initial 1000, reserved 800, không txn; patch initial 500 — characterization: nếu thành công available=-300 shortfall=300 | FR-ACC-04, FR-ACC-06 | BR-ACC-12 | — | — | — | P1 | I | FUN |
| COND-ACC-165 | ACC | Biên nghiệp vụ | A=1000; thu 10 trước t, 20 tại t, 40 sau t; đồng bộ PHP/DB — tại t current=1030, summary nhất quán | FR-ACC-04, FR-ACC-05 | BR-ACC-05 | — | — | — | P1 | I | FUN |
| COND-ACC-166 | ACC | Biên nghiệp vụ | hai nguồn 6000000000000 mỗi nguồn — characterization: ghi response và khả năng biểu diễn tổng 12000000000000; không mất dữ liệu | FR-ACC-05 | BR-ACC-06 | — | — | — | P1 | I | FUN |

### CAT

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-CAT-001 | CAT | Danh mục mặc định | Tài khoản mới có danh mục mặc định | FR-CAT-01 | BR-CAT-01 | — | — | RSK-CAT-01 | P2 | I,S | FUN |
| COND-CAT-002 | CAT | Danh mục mặc định | Đăng nhập lại không tạo trùng | FR-CAT-01 | BR-CAT-01 | — | — | RSK-CAT-01 | P2 | I,S | FUN,REL |
| COND-CAT-003 | CAT | Danh mục mặc định | Danh mục mặc định thuộc đúng người dùng | FR-CAT-01 | BR-CAT-01 | — | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-CAT-004 | CAT | Kiểm tra Tên danh mục | Tên danh mục: 1 ký tự — chấp nhận | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-005 | CAT | Kiểm tra Tên danh mục | Tên danh mục: 100 ký tự — chấp nhận | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-006 | CAT | Kiểm tra Tên danh mục | Tên danh mục: thiếu — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-007 | CAT | Kiểm tra Tên danh mục | Tên danh mục: rỗng — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-008 | CAT | Kiểm tra Tên danh mục | Tên danh mục: 101 ký tự — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-009 | CAT | Kiểm tra Tên danh mục | Tên danh mục: số — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-010 | CAT | Kiểm tra Loại danh mục | Loại danh mục: INCOME — chấp nhận | FR-CAT-02, FR-CAT-03 | BR-CAT-02 | DC-CAT-02 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-011 | CAT | Kiểm tra Loại danh mục | Loại danh mục: EXPENSE — chấp nhận | FR-CAT-02, FR-CAT-03 | BR-CAT-02 | DC-CAT-02 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-012 | CAT | Kiểm tra Loại danh mục | Loại danh mục: thiếu — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | BR-CAT-02 | DC-CAT-02 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-013 | CAT | Kiểm tra Loại danh mục | Loại danh mục: TRANSFER — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | BR-CAT-02 | DC-CAT-02 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-014 | CAT | Kiểm tra Loại danh mục | Loại danh mục: ngoài enum — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | BR-CAT-02 | DC-CAT-02 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-015 | CAT | Kiểm tra Biểu tượng | Biểu tượng: bỏ trống — chấp nhận | FR-CAT-02, FR-CAT-03 | — | DC-CAT-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-016 | CAT | Kiểm tra Biểu tượng | Biểu tượng: chuỗi 100 ký tự — chấp nhận | FR-CAT-02, FR-CAT-03 | — | DC-CAT-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-017 | CAT | Kiểm tra Biểu tượng | Biểu tượng: 101 ký tự — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | — | DC-CAT-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-018 | CAT | Kiểm tra Biểu tượng | Biểu tượng: số — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03 | — | DC-CAT-03 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-019 | CAT | Kiểm tra Mức cần thiết chi tiêu | Mức cần thiết chi tiêu: REQUIRED — chấp nhận | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-05 | DC-CAT-04 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-020 | CAT | Kiểm tra Mức cần thiết chi tiêu | Mức cần thiết chi tiêu: ESSENTIAL — chấp nhận | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-05 | DC-CAT-04 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-021 | CAT | Kiểm tra Mức cần thiết chi tiêu | Mức cần thiết chi tiêu: WANT — chấp nhận | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-05 | DC-CAT-04 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-022 | CAT | Kiểm tra Mức cần thiết chi tiêu | Mức cần thiết chi tiêu: null — chấp nhận | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-05 | DC-CAT-04 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-023 | CAT | Kiểm tra Mức cần thiết chi tiêu | Mức cần thiết chi tiêu: ngoài enum — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-05 | DC-CAT-04 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-024 | CAT | Kiểm tra Mức cần thiết chi tiêu | Mức cần thiết chi tiêu: số — từ chối, không đổi dữ liệu | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-05 | DC-CAT-04 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-025 | CAT | Cấu trúc cha con | Tạo danh mục gốc không có cha | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | I,S | FUN |
| COND-CAT-026 | CAT | Cấu trúc cha con | Tạo con cùng chủ cùng loại | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | I,S | FUN |
| COND-CAT-027 | CAT | Cấu trúc cha con | Cha khác chủ bị từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-SEC-01, RSK-CAT-02 | P1 | I | FUN,SEC |
| COND-CAT-028 | CAT | Cấu trúc cha con | Cha khác loại bị từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | I | FUN |
| COND-CAT-029 | CAT | Cấu trúc cha con | Cha không tồn tại bị từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | I | FUN |
| COND-CAT-030 | CAT | Cấu trúc cha con | Tự tham chiếu bị từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | I | FUN |
| COND-CAT-031 | CAT | Cấu trúc cha con | Tạo chu trình bị từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | U,I,S | FUN |
| COND-CAT-032 | CAT | Cấu trúc cha con | Tạo danh mục con thuộc một danh mục con khác khi quan hệ hợp lệ | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | I,S | FUN |
| COND-CAT-033 | CAT | Cấu trúc cha con | Chuyển danh mục gốc có danh mục con xuống dưới danh mục gốc khác nếu quan hệ hợp lệ và không tạo chu trình | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | I,S | FUN |
| COND-CAT-034 | CAT | Cấu trúc cha con | Giao diện chỉ cho chọn cha hợp lệ | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | I,S | FUN,USA |
| COND-CAT-035 | CAT | Danh mục thu nhập | Thu nhập không có need_type | FR-CAT-02, FR-CAT-04 | BR-CAT-05 | DC-CAT-07 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-036 | CAT | Danh mục thu nhập | Gán need_type cho thu nhập bị từ chối | FR-CAT-02, FR-CAT-04 | BR-CAT-05 | DC-CAT-07 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-CAT-037 | CAT | Cập nhật | Sửa tên và biểu tượng | FR-CAT-04 | BR-CAT-08 | DC-CAT-08 | — | RSK-SEC-03 | P2 | I,S | FUN |
| COND-CAT-038 | CAT | Cập nhật | Đổi loại bị từ chối | FR-CAT-04 | BR-CAT-08 | DC-CAT-08 | — | RSK-CAT-01 | P2 | I,S | FUN |
| COND-CAT-039 | CAT | Ngừng danh mục | Ngừng danh mục giữ giao dịch lịch sử | FR-CAT-05 | BR-CAT-06, BR-CAT-07 | DC-CAT-09 | NFR-REL-04 | RSK-CAT-03 | P2 | I,S | FUN,REL |
| COND-CAT-040 | CAT | Ngừng danh mục | Danh mục ngừng không dùng cho giao dịch mới | FR-CAT-05 | BR-CAT-06, BR-CAT-07 | DC-CAT-09 | NFR-REL-04 | RSK-CAT-01 | P2 | I,S | FUN |
| COND-CAT-041 | CAT | Ngừng danh mục | Danh mục sai loại không dùng cho giao dịch | FR-CAT-05 | BR-CAT-06, BR-CAT-07 | DC-CAT-09 | NFR-REL-04 | RSK-CAT-01 | P2 | I,S | FUN |
| COND-CAT-042 | CAT | Tra cứu | Danh sách hiển thị đúng cấu trúc cây danh mục nhiều cấp | FR-CAT-06, FR-CAT-07 | BR-CAT-03, BR-CAT-09 | — | — | RSK-CAT-02 | P3 | I,S | FUN |
| COND-CAT-043 | CAT | Tra cứu | Chi tiết đúng cha và loại | FR-CAT-06, FR-CAT-07 | BR-CAT-03, BR-CAT-09 | — | — | RSK-CAT-02 | P3 | I,S | FUN |
| COND-CAT-044 | CAT | Tra cứu | Không trả danh mục người khác | FR-CAT-06, FR-CAT-07 | BR-CAT-03, BR-CAT-09 | — | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-CAT-045 | CAT | Kiểm tra page | page: bỏ trống — chấp nhận | FR-CAT-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-046 | CAT | Kiểm tra page | page: 1 — chấp nhận | FR-CAT-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-047 | CAT | Kiểm tra page | page: 0 — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-048 | CAT | Kiểm tra page | page: -1 — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-049 | CAT | Kiểm tra page | page: 1.5 — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-050 | CAT | Kiểm tra page | page: abc — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-051 | CAT | Kiểm tra per_page | per_page: bỏ trống — chấp nhận | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-052 | CAT | Kiểm tra per_page | per_page: 1 — chấp nhận | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-053 | CAT | Kiểm tra per_page | per_page: 50 — chấp nhận | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-054 | CAT | Kiểm tra per_page | per_page: 100 — chấp nhận | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-055 | CAT | Kiểm tra per_page | per_page: 0 — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-056 | CAT | Kiểm tra per_page | per_page: -1 — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-057 | CAT | Kiểm tra per_page | per_page: 101 — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-058 | CAT | Kiểm tra per_page | per_page: 1.5 — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-059 | CAT | Kiểm tra per_page | per_page: abc — từ chối, không đổi dữ liệu | FR-CAT-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-CAT-060 | CAT | Phân trang | Trang kế tiếp không trùng bản ghi | FR-CAT-06 | — | DC-COM-04, DC-COM-05 | — | RSK-CAT-02 | P3 | I | FUN |
| COND-CAT-061 | CAT | Phân trang | Trang vượt cuối không trả bản ghi sai | FR-CAT-06 | — | DC-COM-04, DC-COM-05 | — | RSK-CAT-02 | P3 | I | FUN |
| COND-CAT-062 | CAT | Trường hệ thống | Tạo đối tượng với user_id do client tự gán bị từ chối, không đổi dữ liệu | FR-CAT-02 | — | DC-COM-02 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-CAT-063 | CAT | Trường hệ thống | Tạo đối tượng với status do client tự gán bị từ chối, không đổi dữ liệu | FR-CAT-02 | — | DC-COM-06 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-CAT-064 | CAT | Trường hệ thống | Tạo đối tượng với category_id do client tự gán bị từ chối, không đổi dữ liệu | FR-CAT-02 | — | DC-COM-03 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-CAT-065 | CAT | Xác thực API | Không token bị từ chối | FR-CAT-06 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-CAT-066 | CAT | Xác thực API | Token không hợp lệ bị từ chối | FR-CAT-06 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-CAT-067 | CAT | Xác thực API | Token thu hồi bị từ chối | FR-CAT-06 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-CAT-068 | CAT | Đường dẫn tổ tiên khả dụng | A ACTIVE gốc — [] | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-069 | CAT | Đường dẫn tổ tiên khả dụng | A INACTIVE — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-070 | CAT | Đường dẫn tổ tiên khả dụng | B ACTIVE dưới A ACTIVE — [A] | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-071 | CAT | Đường dẫn tổ tiên khả dụng | C ACTIVE dưới B,A ACTIVE — [A,B] | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-072 | CAT | Đường dẫn tổ tiên khả dụng | C INACTIVE — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-073 | CAT | Đường dẫn tổ tiên khả dụng | B INACTIVE, C ACTIVE — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-074 | CAT | Đường dẫn tổ tiên khả dụng | A INACTIVE, B,C ACTIVE — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-075 | CAT | Đường dẫn tổ tiên khả dụng | D nhánh khác INACTIVE; kiểm tra C — [A,B] | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-076 | CAT | Đường dẫn tổ tiên khả dụng | A ACTIVE có con — [] | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-077 | CAT | Đường dẫn tổ tiên khả dụng | ID không tồn tại — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-078 | CAT | Đường dẫn tổ tiên khả dụng | cha thiếu trong collection — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-079 | CAT | Đường dẫn tổ tiên khả dụng | A tự tham chiếu — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-080 | CAT | Đường dẫn tổ tiên khả dụng | A→B→A — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-081 | CAT | Đường dẫn tổ tiên khả dụng | A→B→C→A — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-082 | CAT | Đường dẫn tổ tiên khả dụng | collection rỗng — null | FR-CAT-06, FR-CAT-05 | BR-CAT-06 | — | — | — | P2 | U | FUN |
| COND-CAT-083 | CAT | Chuẩn hóa trước validation | name ' Ăn uống ' — Ăn uống | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | — | P2 | U | FUN |
| COND-CAT-084 | CAT | Chuẩn hóa trước validation | icon ' food ' — food | FR-CAT-02, FR-CAT-03 | — | DC-CAT-03 | — | — | P2 | U | FUN |
| COND-CAT-085 | CAT | Chuẩn hóa trước validation | name số — giữ số | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | — | P2 | U | FUN |
| COND-CAT-086 | CAT | Chuẩn hóa trước validation | icon số — giữ số | FR-CAT-02, FR-CAT-03 | — | DC-CAT-03 | — | — | P2 | U | FUN |
| COND-CAT-087 | CAT | Chuẩn hóa trước validation | icon null — null | FR-CAT-02, FR-CAT-03 | — | DC-CAT-03 | — | — | P2 | U | FUN |
| COND-CAT-088 | CAT | Chuẩn hóa trước validation | name ' Ăn uống ' — Ăn uống | FR-CAT-04 | — | DC-CAT-01 | — | — | P2 | U | FUN |
| COND-CAT-089 | CAT | Chuẩn hóa trước validation | icon ' food ' — food | FR-CAT-04 | — | DC-CAT-03 | — | — | P2 | U | FUN |
| COND-CAT-090 | CAT | Chuẩn hóa trước validation | name số — giữ số | FR-CAT-04 | — | DC-CAT-01 | — | — | P2 | U | FUN |
| COND-CAT-091 | CAT | Chuẩn hóa trước validation | icon số — giữ số | FR-CAT-04 | — | DC-CAT-03 | — | — | P2 | U | FUN |
| COND-CAT-092 | CAT | Chuẩn hóa trước validation | icon null — null | FR-CAT-04 | — | DC-CAT-03 | — | — | P2 | U | FUN |
| COND-CAT-093 | CAT | Chuẩn hóa tree | true — true | FR-CAT-06 | — | — | — | — | P2 | U | FUN |
| COND-CAT-094 | CAT | Chuẩn hóa tree | false — false | FR-CAT-06 | — | — | — | — | P2 | U | FUN |
| COND-CAT-095 | CAT | Chuẩn hóa tree | 'true' — true | FR-CAT-06 | — | — | — | — | P2 | U | FUN |
| COND-CAT-096 | CAT | Chuẩn hóa tree | 'false' — false | FR-CAT-06 | — | — | — | — | P2 | U | FUN |
| COND-CAT-097 | CAT | Chuẩn hóa tree | '1' — true | FR-CAT-06 | — | — | — | — | P2 | U | FUN |
| COND-CAT-098 | CAT | Chuẩn hóa tree | '0' — false | FR-CAT-06 | — | — | — | — | P2 | U | FUN |
| COND-CAT-099 | CAT | Chuẩn hóa tree | 'abc' — null | FR-CAT-06 | — | — | — | — | P2 | U | FUN |
| COND-CAT-100 | CAT | Chuẩn hóa tree | thiếu tree — không bổ sung | FR-CAT-06 | — | — | — | — | P2 | U | FUN |
| COND-CAT-101 | CAT | Tạo và cấu trúc danh mục | ngừng một danh mục mặc định — 57 bản ghi giữ nguyên, một INACTIVE | FR-CAT-01, FR-CAT-05 | BR-CAT-01 | — | — | — | P2 | I | FUN |
| COND-CAT-102 | CAT | Tạo và cấu trúc danh mục | name ' Ăn uống ' — 201; lưu Ăn uống | FR-CAT-02, FR-CAT-03 | — | DC-CAT-01 | — | — | P2 | I | FUN |
| COND-CAT-103 | CAT | Tạo và cấu trúc danh mục | cha ID 0 — 422 | FR-CAT-03 | — | DC-CAT-05 | — | — | P2 | I | FUN |
| COND-CAT-104 | CAT | Tạo và cấu trúc danh mục | cha ID -1 — 422 | FR-CAT-03 | — | DC-CAT-05 | — | — | P2 | I | FUN |
| COND-CAT-105 | CAT | Tạo và cấu trúc danh mục | cha ID 1.5 — 422 | FR-CAT-03 | — | DC-CAT-05 | — | — | P2 | I | FUN |
| COND-CAT-106 | CAT | Tạo và cấu trúc danh mục | cha ID abc — 422 | FR-CAT-03 | — | DC-CAT-05 | — | — | P2 | I | FUN |
| COND-CAT-107 | CAT | Tạo và cấu trúc danh mục | patch parent=null — 200; thành gốc | FR-CAT-04 | BR-CAT-09 | — | — | — | P2 | I | FUN |
| COND-CAT-108 | CAT | Nghi vấn nghiệp vụ chưa duyệt | hai gốc cùng tên loại chủ — từ chối bản ghi thứ hai | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-109 | CAT | Nghi vấn nghiệp vụ chưa duyệt | hai con cùng tên cùng cha — từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-110 | CAT | Nghi vấn nghiệp vụ chưa duyệt | khác hoa thường — từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-111 | CAT | Nghi vấn nghiệp vụ chưa duyệt | khác khoảng trắng đầu cuối — từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-112 | CAT | Nghi vấn nghiệp vụ chưa duyệt | trùng tên INACTIVE — từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-113 | CAT | Nghi vấn nghiệp vụ chưa duyệt | cùng tên khác cha — chấp nhận | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-114 | CAT | Nghi vấn nghiệp vụ chưa duyệt | cùng tên khác loại — chấp nhận | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-115 | CAT | Nghi vấn nghiệp vụ chưa duyệt | cùng tên khác user — chấp nhận | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-116 | CAT | Nghi vấn nghiệp vụ chưa duyệt | rename trùng — từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-117 | CAT | Nghi vấn nghiệp vụ chưa duyệt | reparent gây trùng — từ chối | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-118 | CAT | Nghi vấn nghiệp vụ chưa duyệt | giữ tên chính nó — chấp nhận | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-119 | CAT | Nghi vấn nghiệp vụ chưa duyệt | hai create đồng thời cùng tên — chỉ một bản ghi | FR-CAT-02, FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-120 | CAT | Nghi vấn nghiệp vụ chưa duyệt | tạo con dưới cha INACTIVE — từ chối | FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-121 | CAT | Nghi vấn nghiệp vụ chưa duyệt | tạo con dưới cha ACTIVE ông INACTIVE — từ chối | FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-122 | CAT | Nghi vấn nghiệp vụ chưa duyệt | reparent sang cha INACTIVE — từ chối | FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-123 | CAT | Nghi vấn nghiệp vụ chưa duyệt | reparent sang cha ACTIVE tổ tiên INACTIVE — từ chối | FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-124 | CAT | Nghi vấn nghiệp vụ chưa duyệt | reactivate toàn tổ tiên rồi tạo con — chấp nhận | FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-125 | CAT | Nghi vấn nghiệp vụ chưa duyệt | rename con dưới cha INACTIVE, không đổi cha — chấp nhận; vẫn unavailable | FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | FUN |
| COND-CAT-126 | CAT | Đồng thời | ngừng cha đồng thời tạo con — kết quả tương ứng một thứ tự hợp lệ | FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | REL |
| COND-CAT-127 | CAT | Đồng thời | ngừng cha đồng thời reparent — kết quả tương ứng một thứ tự hợp lệ | FR-CAT-03, FR-CAT-04 | — | — | — | — | P1 | I | REL |
| COND-CAT-128 | CAT | Đồng thời | ngừng danh mục đồng thời tạo giao dịch — kết quả nhất quán thứ tự, không mất dữ liệu | FR-CAT-05 | BR-CAT-06 | — | NFR-REL-04 | — | P1 | I | REL |
| COND-CAT-129 | CAT | Cập nhật và trạng thái | status INVALID — 422 | FR-CAT-04 | — | DC-CAT-09 | — | — | P2 | I | FUN |
| COND-CAT-130 | CAT | Cập nhật và trạng thái | user_id B — 422 | FR-CAT-04 | — | — | NFR-SEC-06 | — | P2 | I | FUN |
| COND-CAT-131 | CAT | Cập nhật và trạng thái | category_id khác — 422 | FR-CAT-04 | — | — | NFR-SEC-06 | — | P2 | I | FUN |
| COND-CAT-132 | CAT | Cập nhật và trạng thái | ngừng lại INACTIVE — 204; giữ bản ghi | FR-CAT-05 | BR-CAT-07 | — | — | — | P2 | I | FUN |
| COND-CAT-133 | CAT | Cập nhật và trạng thái | reactivate ACTIVE — 200; giữ trạng thái | FR-CAT-05 | — | DC-CAT-09 | — | — | P2 | I | FUN |
| COND-CAT-134 | CAT | Tra cứu cây | tree=abc — 422 | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-135 | CAT | Tra cứu cây | tree=true status=ACTIVE cha INACTIVE — ghi nhận con lên gốc kết quả; giữ parent ID, unavailable | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-136 | CAT | Tra cứu cây | tree=true parent_id=A — ghi nhận con trực tiếp, giữ parent ID | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-137 | CAT | Tra cứu cây | tree=true per_page=1 — ghi nhận bỏ qua pagination | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-138 | CAT | Phân trang | page3 per_page50 — 5 records total105 | FR-CAT-06 | — | DC-COM-05 | — | — | P2 | I | FUN |
| COND-CAT-139 | CAT | Phân trang | nhiều giá trị sort bằng nhau — ổn định, không trùng/mất ID | FR-CAT-06 | — | DC-COM-04 | — | — | P2 | I | FUN |
| COND-CAT-140 | CAT | Lọc danh sách | type=INCOME — chỉ INCOME | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-141 | CAT | Lọc danh sách | type=EXPENSE — chỉ EXPENSE | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-142 | CAT | Lọc danh sách | type=TRANSFER — 422 | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-143 | CAT | Lọc danh sách | status=ACTIVE — chỉ ACTIVE, gồm con unavailable | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-144 | CAT | Lọc danh sách | status=INACTIVE — chỉ INACTIVE | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-145 | CAT | Lọc danh sách | status=INVALID — 422 | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-146 | CAT | Lọc danh sách | parent_id=A — chỉ con trực tiếp | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-147 | CAT | Lọc danh sách | parent_id null (query rỗng chuẩn hóa null) — chỉ gốc | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-148 | CAT | Lọc danh sách | parent_id không tồn tại — rỗng | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-149 | CAT | Lọc danh sách | parent_id=0 — 422 | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-150 | CAT | Lọc danh sách | parent_id=abc — 422 | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-151 | CAT | Lọc danh sách | type=EXPENSE&status=ACTIVE — thỏa cả hai | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-152 | CAT | Sắp xếp | sort=category_name&direction=asc — tên tăng | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-153 | CAT | Sắp xếp | sort=category_name&direction=desc — tên giảm | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-154 | CAT | Sắp xếp | sort=category_id&direction=desc — ID giảm | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-155 | CAT | Sắp xếp | sort=category_type — loại tăng | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-156 | CAT | Sắp xếp | sort=status — status tăng | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-157 | CAT | Sắp xếp | sort=INVALID — 422 | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-158 | CAT | Sắp xếp | direction=INVALID — 422 | FR-CAT-06 | — | — | — | — | P2 | I | FUN |
| COND-CAT-159 | CAT | Cô lập dữ liệu | A PATCH B — 404; không đổi | FR-CAT-04 | — | — | NFR-SEC-02 | — | P2 | I | SEC |
| COND-CAT-160 | CAT | Cô lập dữ liệu | A DELETE B — 404; không đổi | FR-CAT-05 | — | — | NFR-SEC-02 | — | P2 | I | SEC |
| COND-CAT-161 | CAT | Xác thực API | POST không token — 401 | FR-CAT-02, FR-CAT-03 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-CAT-162 | CAT | Xác thực API | PATCH không token — 401 | FR-CAT-04 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-CAT-163 | CAT | Xác thực API | DELETE không token — 401 | FR-CAT-05 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-CAT-164 | CAT | Xác thực API | GET detail không token — 401 | FR-CAT-07 | — | — | NFR-SEC-01 | — | P2 | I | SEC |

### TXN

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-TXN-001 | TXN | Ghi nhận INCOME | INCOME hợp lệ tạo đúng một giao dịch | FR-TXN-01 | BR-TXN-01, BR-TXN-06 | DC-TXN-02 | — | RSK-TXN-01 | P1 | I,S | FUN |
| COND-TXN-002 | TXN | Ghi nhận INCOME | INCOME cập nhật đúng số dư nguồn liên quan | FR-TXN-01 | BR-TXN-01, BR-TXN-06 | DC-TXN-02 | — | RSK-TXN-01 | P1 | I,S | FUN |
| COND-TXN-003 | TXN | Ghi nhận EXPENSE | EXPENSE hợp lệ tạo đúng một giao dịch | FR-TXN-02 | BR-TXN-01, BR-TXN-07 | DC-TXN-02 | — | RSK-TXN-01 | P1 | I,S | FUN |
| COND-TXN-004 | TXN | Ghi nhận EXPENSE | EXPENSE cập nhật đúng số dư nguồn liên quan | FR-TXN-02 | BR-TXN-01, BR-TXN-07 | DC-TXN-02 | — | RSK-TXN-01 | P1 | I,S | FUN |
| COND-TXN-005 | TXN | Ghi nhận TRANSFER | TRANSFER hợp lệ tạo đúng một giao dịch | FR-TXN-03 | BR-TXN-01, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12 | DC-TXN-02 | — | RSK-TXN-02 | P1 | I,S | FUN |
| COND-TXN-006 | TXN | Ghi nhận TRANSFER | TRANSFER cập nhật đúng số dư nguồn liên quan | FR-TXN-03 | BR-TXN-01, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12 | DC-TXN-02 | — | RSK-TXN-02 | P1 | I,S | FUN |
| COND-TXN-007 | TXN | Kiểm tra Số tiền | Số tiền: 0.01 — chấp nhận | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-008 | TXN | Kiểm tra Số tiền | Số tiền: 1 — chấp nhận | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-009 | TXN | Kiểm tra Số tiền | Số tiền: 9999999999999.99 — chấp nhận | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-010 | TXN | Kiểm tra Số tiền | Số tiền: thiếu — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-011 | TXN | Kiểm tra Số tiền | Số tiền: 0 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-012 | TXN | Kiểm tra Số tiền | Số tiền: -0.01 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-013 | TXN | Kiểm tra Số tiền | Số tiền: 0.001 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-014 | TXN | Kiểm tra Số tiền | Số tiền: 10000000000000 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-015 | TXN | Kiểm tra Số tiền | Số tiền: chuỗi không phải số — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-016 | TXN | Kiểm tra Nguồn tiền | Nguồn tiền: ID nguyên dương hợp lệ — chấp nhận | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | DC-TXN-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-017 | TXN | Kiểm tra Nguồn tiền | Nguồn tiền: thiếu — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | DC-TXN-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-018 | TXN | Kiểm tra Nguồn tiền | Nguồn tiền: 0 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | DC-TXN-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-019 | TXN | Kiểm tra Nguồn tiền | Nguồn tiền: -1 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | DC-TXN-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-020 | TXN | Kiểm tra Nguồn tiền | Nguồn tiền: 1.5 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | DC-TXN-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-021 | TXN | Kiểm tra Nguồn tiền | Nguồn tiền: không tồn tại — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | DC-TXN-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-022 | TXN | Kiểm tra Nguồn tiền | Nguồn tiền: khác chủ — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | DC-TXN-01 | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-TXN-023 | TXN | Kiểm tra Nguồn tiền | Nguồn tiền: ngừng hoạt động — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-03 | DC-TXN-01 | — | RSK-ACC-03 | P2 | I | FUN |
| COND-TXN-024 | TXN | Kiểm tra Loại giao dịch | Loại giao dịch: INCOME — chấp nhận | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-025 | TXN | Kiểm tra Loại giao dịch | Loại giao dịch: EXPENSE — chấp nhận | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-026 | TXN | Kiểm tra Loại giao dịch | Loại giao dịch: TRANSFER — chấp nhận | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-027 | TXN | Kiểm tra Loại giao dịch | Loại giao dịch: thiếu — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-028 | TXN | Kiểm tra Loại giao dịch | Loại giao dịch: ngoài enum — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-029 | TXN | Kiểm tra Danh mục | Danh mục: đúng chủ và loại — chấp nhận | FR-TXN-01, FR-TXN-02 | BR-TXN-04, BR-TXN-05 | DC-TXN-05, DC-TXN-06 | — | RSK-TXN-01 | P1 | I | FUN,SEC |
| COND-TXN-030 | TXN | Kiểm tra Danh mục | Danh mục: thiếu — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02 | BR-TXN-04, BR-TXN-05 | DC-TXN-05, DC-TXN-06 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-031 | TXN | Kiểm tra Danh mục | Danh mục: 0 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02 | BR-TXN-04, BR-TXN-05 | DC-TXN-05, DC-TXN-06 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-032 | TXN | Kiểm tra Danh mục | Danh mục: -1 — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02 | BR-TXN-04, BR-TXN-05 | DC-TXN-05, DC-TXN-06 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-033 | TXN | Kiểm tra Danh mục | Danh mục: không tồn tại — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02 | BR-TXN-04, BR-TXN-05 | DC-TXN-05, DC-TXN-06 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-034 | TXN | Kiểm tra Danh mục | Danh mục: khác chủ — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02 | BR-TXN-04, BR-TXN-05 | DC-TXN-05, DC-TXN-06 | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-TXN-035 | TXN | Kiểm tra Danh mục | Danh mục: sai loại — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02 | BR-TXN-04, BR-TXN-05 | DC-TXN-05, DC-TXN-06 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-036 | TXN | Kiểm tra Danh mục | Danh mục: ngừng hoạt động — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02 | BR-TXN-04, BR-TXN-05 | DC-TXN-05, DC-TXN-06 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-TXN-037 | TXN | Kiểm tra Nguồn đích | Nguồn đích: khác nguồn đi và hợp lệ — chấp nhận | FR-TXN-03 | BR-TXN-08 | DC-TXN-07, DC-TXN-08 | — | RSK-TXN-02 | P1 | I | FUN |
| COND-TXN-038 | TXN | Kiểm tra Nguồn đích | Nguồn đích: thiếu — từ chối, không đổi dữ liệu | FR-TXN-03 | BR-TXN-08 | DC-TXN-07, DC-TXN-08 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-039 | TXN | Kiểm tra Nguồn đích | Nguồn đích: 0 — từ chối, không đổi dữ liệu | FR-TXN-03 | BR-TXN-08 | DC-TXN-07, DC-TXN-08 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-040 | TXN | Kiểm tra Nguồn đích | Nguồn đích: -1 — từ chối, không đổi dữ liệu | FR-TXN-03 | BR-TXN-08 | DC-TXN-07, DC-TXN-08 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-041 | TXN | Kiểm tra Nguồn đích | Nguồn đích: khác chủ — từ chối, không đổi dữ liệu | FR-TXN-03 | BR-TXN-08 | DC-TXN-07, DC-TXN-08 | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-TXN-042 | TXN | Kiểm tra Nguồn đích | Nguồn đích: ngừng hoạt động — từ chối, không đổi dữ liệu | FR-TXN-03 | BR-TXN-08 | DC-TXN-07, DC-TXN-08 | — | RSK-ACC-03 | P2 | I | FUN |
| COND-TXN-043 | TXN | Kiểm tra Nguồn đích | Nguồn đích: trùng nguồn đi — từ chối, không đổi dữ liệu | FR-TXN-03 | BR-TXN-08 | DC-TXN-07, DC-TXN-08 | — | RSK-TXN-02 | P1 | I | FUN |
| COND-TXN-044 | TXN | Chuyển tiền | Không gắn danh mục cho chuyển tiền | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-02 | P1 | I,S | FUN |
| COND-TXN-045 | TXN | Chuyển tiền | Chuyển bằng số dư nguồn hợp lệ | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-03 | P1 | I,S | FUN |
| COND-TXN-046 | TXN | Chuyển tiền | Chuyển vượt số dư 0.01 bị từ chối | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-03 | P1 | I,S | FUN |
| COND-TXN-047 | TXN | Chuyển tiền | Tổng tài sản không đổi | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-02 | P1 | I,S | FUN |
| COND-TXN-048 | TXN | Chuyển tiền | Chuyển tiền thất bại không tạo bản ghi giao dịch và không làm thay đổi số dư hai nguồn | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-02 | P1 | I,S | FUN,REL |
| COND-TXN-049 | TXN | Chuyển tiền | Hai chuyển đồng thời không chi vượt số dư | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-02, RSK-TXN-03, RSK-REL-04 | P1 | I | FUN,REL |
| COND-TXN-050 | TXN | Kiểm tra Ngày giao dịch | Ngày giao dịch: ngày hợp lệ — chấp nhận | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-04 | — | RSK-TXN-05 | P1 | I | FUN |
| COND-TXN-051 | TXN | Kiểm tra Ngày giao dịch | Ngày giao dịch: thiếu — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-04 | — | RSK-TXN-05 | P1 | I | FUN |
| COND-TXN-052 | TXN | Kiểm tra Ngày giao dịch | Ngày giao dịch: sai định dạng — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-04 | — | RSK-TXN-05 | P1 | I | FUN |
| COND-TXN-053 | TXN | Kiểm tra Ngày giao dịch | Ngày giao dịch: ngày không tồn tại — từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-04 | — | RSK-TXN-05 | P1 | I | FUN |
| COND-TXN-054 | TXN | Hiệu lực | Ngày quá khứ có hiệu lực | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | I,S | FUN |
| COND-TXN-055 | TXN | Hiệu lực | Ngày hiện tại có hiệu lực | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | I,S | FUN |
| COND-TXN-056 | TXN | Hiệu lực | Ngày tương lai chưa đổi số dư | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | I,S | FUN |
| COND-TXN-057 | TXN | Hiệu lực | Giao dịch tương lai được tính vào số dư khi đến thời điểm phát sinh | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | I,S | FUN |
| COND-TXN-058 | TXN | Hiệu lực | Truy vấn số dư nhiều lần sau thời điểm giao dịch có hiệu lực không làm tính trùng giá trị giao dịch | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | I | FUN,REL |
| COND-TXN-059 | TXN | Hiệu lực | Tạo giao dịch chuyển tiền tương lai làm âm số dư theo dòng thời gian bị từ chối; không tạo bản ghi và không thay đổi số dư | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24, BR-TXN-25 | — | — | RSK-TXN-03 | P1 | I | FUN |
| COND-TXN-060 | TXN | Kiểm tra Ghi chú | Ghi chú: bỏ trống — chấp nhận | FR-TXN-05 | — | DC-TXN-09 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-061 | TXN | Kiểm tra Ghi chú | Ghi chú: chuỗi — chấp nhận | FR-TXN-05 | — | DC-TXN-09 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-062 | TXN | Kiểm tra Ghi chú | Ghi chú: số — từ chối, không đổi dữ liệu | FR-TXN-05 | — | DC-TXN-09 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-063 | TXN | Kiểm tra Ghi chú | Ghi chú: mảng — từ chối, không đổi dữ liệu | FR-TXN-05 | — | DC-TXN-09 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-064 | TXN | Kiểm tra Địa điểm | Địa điểm: bỏ trống — chấp nhận | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-065 | TXN | Kiểm tra Địa điểm | Địa điểm: 255 ký tự — chấp nhận | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-066 | TXN | Kiểm tra Địa điểm | Địa điểm: 256 ký tự — từ chối, không đổi dữ liệu | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-067 | TXN | Kiểm tra Địa điểm | Địa điểm: số — từ chối, không đổi dữ liệu | FR-TXN-05 | — | DC-TXN-10 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-068 | TXN | Sửa giao dịch | Tăng số tiền thay thế hiệu lực cũ | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-069 | TXN | Sửa giao dịch | Giảm số tiền thay thế hiệu lực cũ | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-070 | TXN | Sửa giao dịch | Đổi nguồn cập nhật cả nguồn cũ và mới | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-071 | TXN | Sửa giao dịch | Đổi ngày từ thực tế sang tương lai | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-072 | TXN | Sửa giao dịch | Đổi ngày từ tương lai sang thực tế | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-073 | TXN | Sửa giao dịch | Đổi loại bị từ chối | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-074 | TXN | Sửa giao dịch | Sửa giao dịch đã hủy bị từ chối | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-075 | TXN | Sửa giao dịch | Sửa giao dịch hoàn thành mục tiêu bị từ chối | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-076 | TXN | Hủy giao dịch | Hủy thu hoàn lại hiệu lực | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-077 | TXN | Hủy giao dịch | Hủy chi hoàn lại hiệu lực | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-078 | TXN | Hủy giao dịch | Hủy chuyển hoàn lại hai nguồn | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-079 | TXN | Hủy giao dịch | Hủy tương lai không đổi số dư | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-080 | TXN | Hủy giao dịch | Hủy lần hai không đổi dữ liệu | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-081 | TXN | Hủy giao dịch | Hủy giao dịch hoàn thành mục tiêu bị từ chối | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-082 | TXN | Hủy giao dịch | Hủy giao dịch định kỳ đưa kỳ về pending | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | I,S | FUN |
| COND-TXN-083 | TXN | Tra cứu | Danh sách chỉ có giao dịch bản thân | FR-TXN-11, FR-TXN-12 | BR-TXN-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I,S | FUN,SEC |
| COND-TXN-084 | TXN | Tra cứu | Chi tiết đúng dữ liệu | FR-TXN-11, FR-TXN-12 | BR-TXN-03 | — | NFR-SEC-02 | RSK-TXN-06 | P3 | I,S | FUN |
| COND-TXN-085 | TXN | Tra cứu | Chi tiết ID người khác bị từ chối | FR-TXN-11, FR-TXN-12 | BR-TXN-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-TXN-086 | TXN | Tra cứu | Sửa ID người khác bị từ chối | FR-TXN-11, FR-TXN-12 | BR-TXN-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-TXN-087 | TXN | Tra cứu | Hủy ID người khác bị từ chối | FR-TXN-11, FR-TXN-12 | BR-TXN-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-TXN-088 | TXN | Kiểm tra Lọc loại | Lọc loại: INCOME — chấp nhận | FR-TXN-13 | — | DC-TXN-14 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-089 | TXN | Kiểm tra Lọc loại | Lọc loại: EXPENSE — chấp nhận | FR-TXN-13 | — | DC-TXN-14 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-090 | TXN | Kiểm tra Lọc loại | Lọc loại: TRANSFER — chấp nhận | FR-TXN-13 | — | DC-TXN-14 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-091 | TXN | Kiểm tra Lọc loại | Lọc loại: ngoài enum — từ chối, không đổi dữ liệu | FR-TXN-13 | — | DC-TXN-14 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-092 | TXN | Kiểm tra Lọc trạng thái | Lọc trạng thái: COMPLETED — chấp nhận | FR-TXN-13 | — | DC-TXN-15 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-093 | TXN | Kiểm tra Lọc trạng thái | Lọc trạng thái: CANCELLED — chấp nhận | FR-TXN-13 | — | DC-TXN-15 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-094 | TXN | Kiểm tra Lọc trạng thái | Lọc trạng thái: ngoài enum — từ chối, không đổi dữ liệu | FR-TXN-13 | — | DC-TXN-15 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-095 | TXN | Lọc ngày | Khoảng cùng ngày | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | I,S | FUN |
| COND-TXN-096 | TXN | Lọc ngày | Khoảng nhiều ngày | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | I,S | FUN |
| COND-TXN-097 | TXN | Lọc ngày | Ngày cuối trước ngày đầu bị từ chối | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | I,S | FUN |
| COND-TXN-098 | TXN | Lọc ngày | Kết hợp loại và khoảng ngày | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | I,S | FUN |
| COND-TXN-099 | TXN | Lọc ngày | Không có kết quả trả danh sách rỗng | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | I,S | FUN |
| COND-TXN-100 | TXN | Kiểm tra Trường sắp xếp | Trường sắp xếp: transaction_date — chấp nhận | FR-TXN-14 | — | DC-TXN-17 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-101 | TXN | Kiểm tra Trường sắp xếp | Trường sắp xếp: amount — chấp nhận | FR-TXN-14 | — | DC-TXN-17 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-102 | TXN | Kiểm tra Trường sắp xếp | Trường sắp xếp: transaction_id — chấp nhận | FR-TXN-14 | — | DC-TXN-17 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-103 | TXN | Kiểm tra Trường sắp xếp | Trường sắp xếp: ngoài enum — từ chối, không đổi dữ liệu | FR-TXN-14 | — | DC-TXN-17 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-104 | TXN | Kiểm tra Chiều sắp xếp | Chiều sắp xếp: asc — chấp nhận | FR-TXN-14 | — | DC-TXN-18 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-105 | TXN | Kiểm tra Chiều sắp xếp | Chiều sắp xếp: desc — chấp nhận | FR-TXN-14 | — | DC-TXN-18 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-106 | TXN | Kiểm tra Chiều sắp xếp | Chiều sắp xếp: ngoài enum — từ chối, không đổi dữ liệu | FR-TXN-14 | — | DC-TXN-18 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-107 | TXN | Kiểm tra Ảnh chọn thư viện | Ảnh chọn thư viện: JPEG — chấp nhận | FR-TXN-06 | — | DC-TXN-11 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-108 | TXN | Kiểm tra Ảnh chọn thư viện | Ảnh chọn thư viện: PNG — chấp nhận | FR-TXN-06 | — | DC-TXN-11 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-109 | TXN | Kiểm tra Ảnh chọn thư viện | Ảnh chọn thư viện: định dạng khác — từ chối, không đổi dữ liệu | FR-TXN-06 | — | DC-TXN-11 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-110 | TXN | Kiểm tra Ảnh chọn thư viện | Ảnh chọn thư viện: ảnh hỏng — từ chối, không đổi dữ liệu | FR-TXN-06 | — | DC-TXN-11 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-111 | TXN | Kiểm tra Kích thước sau xử lý | Kích thước sau xử lý: 999999 byte — chấp nhận | FR-TXN-06 | — | DC-TXN-12 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-112 | TXN | Kiểm tra Kích thước sau xử lý | Kích thước sau xử lý: 1000000 byte — chấp nhận | FR-TXN-06 | — | DC-TXN-12 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-113 | TXN | Kiểm tra Kích thước sau xử lý | Kích thước sau xử lý: 1000001 byte — từ chối, không đổi dữ liệu | FR-TXN-06 | — | DC-TXN-12 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-114 | TXN | Kiểm tra Số pixel | Số pixel: 12000000 — chấp nhận | FR-TXN-06 | — | DC-TXN-13 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-115 | TXN | Kiểm tra Số pixel | Số pixel: 12000001 — từ chối, không đổi dữ liệu | FR-TXN-06 | — | DC-TXN-13 | — | RSK-TXN-07, RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-116 | TXN | AI trích xuất | Trích xuất số tiền từ ảnh chuyển khoản | FR-TXN-07, FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | NFR-USA-04 | RSK-TXN-07 | P2 | I | FUN,AIQ |
| COND-TXN-117 | TXN | AI trích xuất | Trích xuất ngày | FR-TXN-07, FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | NFR-USA-04 | RSK-TXN-07 | P2 | I | FUN,AIQ |
| COND-TXN-118 | TXN | AI trích xuất | Trích xuất loại giao dịch | FR-TXN-07, FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | NFR-USA-04 | RSK-TXN-07 | P2 | I | FUN,AIQ |
| COND-TXN-119 | TXN | AI trích xuất | Trích xuất nội dung | FR-TXN-07, FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | NFR-USA-04 | RSK-TXN-07 | P2 | I | FUN,AIQ |
| COND-TXN-120 | TXN | AI trích xuất | Đề xuất danh mục đúng chủ đúng loại đang hoạt động | FR-TXN-07, FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | NFR-USA-04 | RSK-TXN-08 | P2 | I | FUN,SEC,AIQ |
| COND-TXN-121 | TXN | AI trích xuất | Không đề xuất danh mục người khác | FR-TXN-07, FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | NFR-USA-04 | RSK-TXN-08 | P2 | I | FUN,AIQ |
| COND-TXN-122 | TXN | AI trích xuất | Ảnh thiếu căn cứ không tự tạo giao dịch | FR-TXN-07, FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | NFR-USA-04 | RSK-TXN-07, RSK-TXN-09 | P2 | I | FUN |
| COND-TXN-123 | TXN | AI trích xuất | Lỗi AI không thay đổi dữ liệu | FR-TXN-07, FR-TXN-08 | BR-TXN-18, BR-TXN-19 | — | NFR-USA-04 | RSK-TXN-07, RSK-TXN-09 | P2 | I | FUN |
| COND-TXN-124 | TXN | Xác nhận AI | Xem đề xuất trước ghi nhận | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | S | FUN,USA |
| COND-TXN-125 | TXN | Xác nhận AI | Sửa số tiền đề xuất | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | S | FUN |
| COND-TXN-126 | TXN | Xác nhận AI | Sửa ngày đề xuất | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | S | FUN |
| COND-TXN-127 | TXN | Xác nhận AI | Sửa danh mục đề xuất | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | S | FUN |
| COND-TXN-128 | TXN | Xác nhận AI | Hủy đề xuất không tạo giao dịch | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | S | FUN |
| COND-TXN-129 | TXN | Xác nhận AI | Xác nhận hợp lệ tạo giao dịch | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | S | FUN |
| COND-TXN-130 | TXN | Kiểm tra page | page: bỏ trống — chấp nhận | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-131 | TXN | Kiểm tra page | page: 1 — chấp nhận | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-132 | TXN | Kiểm tra page | page: 0 — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-133 | TXN | Kiểm tra page | page: -1 — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-134 | TXN | Kiểm tra page | page: 1.5 — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-135 | TXN | Kiểm tra page | page: abc — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-136 | TXN | Kiểm tra per_page | per_page: bỏ trống — chấp nhận | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-137 | TXN | Kiểm tra per_page | per_page: 1 — chấp nhận | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-138 | TXN | Kiểm tra per_page | per_page: 50 — chấp nhận | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-139 | TXN | Kiểm tra per_page | per_page: 100 — chấp nhận | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-140 | TXN | Kiểm tra per_page | per_page: 0 — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-141 | TXN | Kiểm tra per_page | per_page: -1 — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-142 | TXN | Kiểm tra per_page | per_page: 101 — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-143 | TXN | Kiểm tra per_page | per_page: 1.5 — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-144 | TXN | Kiểm tra per_page | per_page: abc — từ chối, không đổi dữ liệu | FR-TXN-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-145 | TXN | Phân trang | Trang kế tiếp không trùng bản ghi | FR-TXN-11 | — | DC-COM-04, DC-COM-05 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-146 | TXN | Phân trang | Trang vượt cuối không trả bản ghi sai | FR-TXN-11 | — | DC-COM-04, DC-COM-05 | — | RSK-TXN-06 | P3 | I | FUN |
| COND-TXN-147 | TXN | Trường hệ thống | Tạo đối tượng với user_id do client tự gán bị từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-02 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-TXN-148 | TXN | Trường hệ thống | Tạo đối tượng với status do client tự gán bị từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-06 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-TXN-149 | TXN | Trường hệ thống | Tạo đối tượng với transaction_id do client tự gán bị từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-03 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-TXN-150 | TXN | Trường hệ thống | Tạo đối tượng với schedule_id do client tự gán bị từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-07 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-TXN-151 | TXN | Trường hệ thống | Tạo đối tượng với saving_goal_id do client tự gán bị từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-07 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-TXN-152 | TXN | Trường hệ thống | Tạo đối tượng với current_balance do client tự gán bị từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-07 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-TXN-153 | TXN | Mã tham chiếu | ID danh mục hoặc nguồn đích bằng 0 bị từ chối | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-154 | TXN | Mã tham chiếu | ID danh mục hoặc nguồn đích âm bị từ chối | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-155 | TXN | Mã tham chiếu | ID danh mục hoặc nguồn đích thập phân bị từ chối | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-TXN-156 | TXN | Xác thực API | Không token bị từ chối | FR-TXN-11 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-TXN-157 | TXN | Xác thực API | Token không hợp lệ bị từ chối | FR-TXN-11 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-TXN-158 | TXN | Xác thực API | Token thu hồi bị từ chối | FR-TXN-11 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-TXN-159 | TXN | Hiệu lực | Giao dịch tương lai hợp lệ được lưu với trạng thái COMPLETED ngay khi tạo | FR-TXN-15 | BR-TXN-14 | — | — | RSK-TXN-05 | P1 | I | FUN |
| COND-TXN-160 | TXN | Số dư theo dòng thời gian | Giao dịch quá khứ làm âm số dư tại thời điểm tiếp theo bị từ chối | FR-TXN-02, FR-TXN-03 | BR-TXN-25 | — | — | RSK-TXN-03 | P1 | I | FUN |
| COND-TXN-161 | TXN | Số dư theo dòng thời gian | Tạo khoản chi tương lai làm khoản chi tương lai đã tồn tại không đủ số dư bị từ chối | FR-TXN-02, FR-TXN-15 | BR-TXN-25 | — | — | RSK-TXN-03 | P1 | I | FUN |
| COND-TXN-162 | TXN | Sửa giao dịch | Sửa nguồn tiền của giao dịch làm nguồn mới âm số dư bị từ chối | FR-TXN-10 | BR-TXN-15, BR-TXN-25 | — | — | RSK-TXN-03, RSK-TXN-04 | P1 | I | FUN |
| COND-TXN-163 | TXN | Hủy giao dịch | Hủy khoản thu làm số dư âm tại thời điểm tiếp theo bị từ chối | FR-TXN-17 | BR-TXN-16, BR-TXN-25 | — | — | RSK-TXN-03, RSK-TXN-04 | P1 | I | FUN |
| COND-TXN-164 | TXN | Số dư theo dòng thời gian | Giao dịch cùng thời điểm được tính theo thứ tự transaction_id | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-25 | — | — | RSK-TXN-05 | P1 | I | FUN |
| COND-TXN-165 | TXN | Sửa giao dịch | Cập nhật số tiền hoặc ngày giao dịch làm âm số dư theo dòng thời gian bị từ chối | FR-TXN-10 | BR-TXN-15, BR-TXN-25 | — | — | RSK-TXN-03, RSK-TXN-04 | P1 | I | FUN |
| COND-TXN-166 | TXN | Trích xuất AI | Không nhầm phí, số dư, giảm giá với số tiền giao dịch | FR-TXN-07 | BR-TXN-26 | — | — | RSK-TXN-07 | P2 | U,I | FUN |
| COND-TXN-167 | TXN | Trích xuất AI | Số tiền mâu thuẫn: không tự chọn | FR-TXN-07 | BR-TXN-26 | — | — | RSK-TXN-07 | P2 | U,I | FUN |
| COND-TXN-168 | TXN | Trích xuất AI | Không điền số tiền thiếu căn cứ | FR-TXN-07 | BR-TXN-26 | — | — | RSK-TXN-07 | P2 | U,I | FUN |
| COND-TXN-169 | TXN | Trích xuất AI | Ngoại tệ không tự quy đổi VND | FR-TXN-07 | BR-TXN-27 | — | — | RSK-TXN-07 | P2 | U,I | FUN |
| COND-TXN-170 | TXN | Trích xuất AI | Ngày không hợp lệ không tự sửa | FR-TXN-07 | BR-TXN-28 | — | — | RSK-TXN-07 | P2 | U,I | FUN |
| COND-TXN-171 | TXN | Trích xuất AI | Chỉ có ngày không tự tạo giờ | FR-TXN-07 | BR-TXN-28 | — | — | RSK-TXN-07 | P2 | U,I | FUN |
| COND-TXN-172 | TXN | Trích xuất AI | UTC đúng ngày nghiệp vụ Việt Nam | FR-TXN-07 | BR-TXN-28 | — | — | RSK-TXN-07 | P2 | U,I | FUN |
| COND-TXN-173 | TXN | Trích xuất AI | Hướng dòng tiền thiếu căn cứ trả UNKNOWN | FR-TXN-07 | BR-TXN-29 | — | — | RSK-TXN-07 | P2 | U,I | FUN |
| COND-TXN-174 | TXN | Phân loại AI | Không chấp nhận category key tự tạo | FR-TXN-08 | BR-TXN-31 | — | — | RSK-TXN-08 | P2 | U,I | FUN |
| COND-TXN-175 | TXN | Phân loại AI | Danh mục trùng tên phân biệt theo key và ID | FR-TXN-08 | BR-TXN-31 | — | — | RSK-TXN-08 | P2 | U,I | FUN |
| COND-TXN-176 | TXN | Phân loại AI | Không đề xuất danh mục sai loại | FR-TXN-08 | BR-TXN-31 | — | — | RSK-TXN-08 | P2 | U,I | FUN |
| COND-TXN-177 | TXN | Phân loại AI | Tổ tiên INACTIVE không đề xuất | FR-TXN-08 | BR-TXN-31 | — | — | RSK-TXN-08 | P2 | I | FUN |
| COND-TXN-178 | TXN | Phân loại AI | Danh mục thay đổi hoặc xóa trong lúc phân tích được kiểm tra lại | FR-TXN-08 | BR-TXN-31 | — | — | RSK-TXN-08 | P2 | I | FUN |
| COND-TXN-179 | TXN | Phân loại AI | Danh mục rỗng vẫn trả trường có căn cứ | FR-TXN-08 | BR-TXN-32 | — | — | RSK-TXN-08 | P2 | U,I | FUN |
| COND-TXN-180 | TXN | Phân loại AI | Phân loại ngữ nghĩa không cần khớp nguyên văn tên | FR-TXN-08 | BR-TXN-30 | — | — | RSK-TXN-08 | P2 | U,I | FUN |
| COND-TXN-181 | TXN | An toàn phân tích AI | Chỉ dẫn trong ảnh không ghi đè quy tắc | FR-TXN-07 | BR-TXN-26 | — | NFR-SEC-14 | RSK-SEC-03 | P2 | U,I | FUN,SEC |
| COND-TXN-182 | TXN | An toàn phân tích AI | Giảm thiểu thông tin nhạy cảm trong văn bản gửi Gemini | FR-TXN-07 | BR-TXN-26 | — | NFR-SEC-15 | RSK-SEC-02 | P2 | U,I | SEC |
| COND-TXN-183 | TXN | An toàn phân tích AI | Log không lộ token, API key hoặc nội dung nhạy cảm | FR-TXN-07 | BR-TXN-26 | — | NFR-SEC-15 | RSK-SEC-02 | P2 | I | SEC |
| COND-TXN-184 | TXN | An toàn phân tích AI | OCR thất bại không gọi Gemini | FR-TXN-07 | BR-TXN-32 | — | NFR-REL-11 | RSK-TXN-07 | P2 | I | FUN,REL |
| COND-TXN-185 | TXN | An toàn phân tích AI | Gemini lỗi tạm thời trả trường đáng tin cậy nếu có | FR-TXN-07 | BR-TXN-32 | — | NFR-REL-11 | RSK-TXN-07 | P2 | I | FUN,REL |
| COND-TXN-186 | TXN | An toàn phân tích AI | Phản hồi AI sai cấu trúc bị từ chối | FR-TXN-07 | BR-TXN-32 | — | NFR-REL-11 | RSK-TXN-07 | P2 | I | FUN,REL |
| COND-TXN-187 | TXN | An toàn phân tích AI | Timeout không tạo giao dịch | FR-TXN-09 | BR-TXN-18 | — | NFR-REL-11 | RSK-PER-03, RSK-TXN-09 | P2 | I,S | FUN,REL |
| COND-TXN-188 | TXN | An toàn phân tích AI | Giới hạn lượt phân tích độc lập theo người dùng | FR-TXN-06 | BR-TXN-18 | — | NFR-SEC-16 | RSK-SEC-03 | P2 | I | SEC |
| COND-TXN-189 | TXN | Biên số dư | chi A 1000000 — A=0 | FR-TXN-02, FR-TXN-04 | BR-TXN-07, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-190 | TXN | Biên số dư | chi A 1000000.01 — 409 | FR-TXN-02, FR-TXN-04 | BR-TXN-07, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-191 | TXN | Trường nguồn đích | INCOME có destination_account_id — 422 | FR-TXN-01 | — | — | — | — | P2 | I | FUN |
| COND-TXN-192 | TXN | Trường nguồn đích | EXPENSE có destination_account_id — 422 | FR-TXN-02 | — | — | — | — | P2 | I | FUN |
| COND-TXN-193 | TXN | Chuỗi chuyển tiền | chuyển A B rồi B C mỗi lần 100000 — A=900000 B=500000 C=300000 | FR-TXN-03, FR-TXN-04 | BR-TXN-10, BR-TXN-11, BR-TXN-12 | — | — | — | P2 | I | FUN |
| COND-TXN-194 | TXN | Kiểm tra đầu vào | amount rỗng — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | — | P2 | I | FUN |
| COND-TXN-195 | TXN | Kiểm tra đầu vào | amount null — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | — | P2 | I | FUN |
| COND-TXN-196 | TXN | Kiểm tra đầu vào | amount mảng — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | BR-TXN-02 | DC-TXN-03 | — | — | P2 | I | FUN |
| COND-TXN-197 | TXN | Dòng thời gian | A=100 thu50 ngày10 thêm chi120 ngày11 — A=30 | FR-TXN-02, FR-TXN-15 | BR-TXN-13, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-198 | TXN | Dòng thời gian | A=100 chi tương lai80 thêm chi hiện tại20 — 201 | FR-TXN-02, FR-TXN-15 | BR-TXN-13, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-199 | TXN | Dòng thời gian | A=100 thu tương lai100 rồi chi150 sau thu — 201 hiện tại A=100 | FR-TXN-02, FR-TXN-15 | BR-TXN-13, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-200 | TXN | Dòng thời gian | A=100 thu tương lai100 rồi chi150 trước thu — 409 | FR-TXN-02, FR-TXN-15 | BR-TXN-13, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-201 | TXN | Sửa giao dịch | chuyển A B200000 đổi đích C — A=800000 B=500000 C=400000 | FR-TXN-10 | BR-TXN-15, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-202 | TXN | Sửa giao dịch | chi A200000 đổi danh mục hợp lệ — A=800000 danh mục mới | FR-TXN-10 | BR-TXN-15, BR-TXN-25 | DC-TXN-06 | — | — | P2 | I | FUN |
| COND-TXN-203 | TXN | Sửa giao dịch | chi A200000 sửa note — A=800000 note mới | FR-TXN-10 | BR-TXN-15, BR-TXN-25 | DC-TXN-09 | — | — | P2 | I | FUN |
| COND-TXN-204 | TXN | Hủy giao dịch | hủy rồi GET chi tiết — giữ lịch sử | FR-TXN-17 | BR-TXN-16, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-205 | TXN | Hủy giao dịch | hủy chi rồi GET báo cáo — không tính khoản chi | FR-TXN-17 | BR-TXN-16, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-206 | TXN | Hủy giao dịch | hủy chi rồi GET ngân sách — không tính khoản chi | FR-TXN-17 | BR-TXN-16, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-207 | TXN | Hủy giao dịch | A100 B0 chuyển100 B chi80 hủy chuyển — 409 A0 B20 | FR-TXN-17 | BR-TXN-16, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-208 | TXN | Hủy giao dịch | A100 B0 chuyển tương lai100 B chi tương lai80 hủy chuyển — 409 | FR-TXN-17 | BR-TXN-16, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-209 | TXN | Kiểm tra đầu vào | account_id abc — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-01 | — | — | P2 | I | FUN |
| COND-TXN-210 | TXN | Kiểm tra đầu vào | account_id null — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-01 | — | — | P2 | I | FUN |
| COND-TXN-211 | TXN | Kiểm tra đầu vào | đích không tồn tại — 422 | FR-TXN-03 | BR-TXN-08 | DC-TXN-07 | — | — | P2 | I | FUN |
| COND-TXN-212 | TXN | Kiểm tra đầu vào | đích abc — 422 | FR-TXN-03 | BR-TXN-08 | DC-TXN-07 | — | — | P2 | I | FUN |
| COND-TXN-213 | TXN | Kiểm tra đầu vào | đích null — 422 | FR-TXN-03 | BR-TXN-08 | DC-TXN-07 | — | — | P2 | I | FUN |
| COND-TXN-214 | TXN | Kiểm tra đầu vào | type null — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-02 | — | — | P2 | I | FUN |
| COND-TXN-215 | TXN | Kiểm tra đầu vào | category_id abc — 422 | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05, DC-TXN-06 | — | — | P2 | I | FUN |
| COND-TXN-216 | TXN | Kiểm tra đầu vào | EXPENSE category_id null — 422 | FR-TXN-01, FR-TXN-02 | — | DC-TXN-05, DC-TXN-06 | — | — | P2 | I | FUN |
| COND-TXN-217 | TXN | Nguồn hoặc danh mục ngừng | PATCH note nguồn INACTIVE — khảo sát 422 | FR-TXN-10 | — | — | — | — | P2 | I | FUN |
| COND-TXN-218 | TXN | Nguồn hoặc danh mục ngừng | PATCH note danh mục INACTIVE — khảo sát 422 | FR-TXN-10 | — | — | — | — | P2 | I | FUN |
| COND-TXN-219 | TXN | Nguồn hoặc danh mục ngừng | PATCH note tổ tiên INACTIVE — khảo sát 422 | FR-TXN-10 | — | — | — | — | P2 | I | FUN |
| COND-TXN-220 | TXN | Nguồn hoặc danh mục ngừng | PATCH thay nguồn INACTIVE bằng ACTIVE — khảo sát chấp nhận nếu timeline hợp lệ | FR-TXN-10 | — | — | — | — | P2 | I | FUN |
| COND-TXN-221 | TXN | Nguồn hoặc danh mục ngừng | PATCH thay danh mục INACTIVE bằng khả dụng — khảo sát chấp nhận | FR-TXN-10 | — | — | — | — | P2 | I | FUN |
| COND-TXN-222 | TXN | Hủy giao dịch lịch sử | DELETE giao dịch nguồn INACTIVE — chấp nhận nếu timeline hợp lệ | FR-TXN-17 | BR-TXN-16, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-223 | TXN | Hủy giao dịch lịch sử | DELETE giao dịch danh mục INACTIVE — chấp nhận nếu timeline hợp lệ | FR-TXN-17 | BR-TXN-16, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-TXN-224 | TXN | Lịch sử | GET giao dịch nguồn và danh mục INACTIVE — giữ lịch sử | FR-TXN-12 | — | — | NFR-REL-04 | — | P2 | I | FUN |
| COND-TXN-225 | TXN | Trường hệ thống | POST recurring_occurrence_id tự gán — không liên kết trái phép | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-COM-07 | — | — | P2 | I | FUN |
| COND-TXN-226 | TXN | Trường hệ thống | PATCH recurring_occurrence_id tự gán — không đổi liên kết | FR-TXN-10 | — | DC-COM-07 | — | — | P2 | I | FUN |
| COND-TXN-227 | TXN | Thời điểm | transaction_date null — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-04 | — | — | P2 | I | FUN |
| COND-TXN-228 | TXN | Thời điểm | hai biểu diễn timezone cùng thời điểm — hiệu lực giống nhau | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | DC-TXN-04 | — | — | P2 | I | FUN |
| COND-TXN-229 | TXN | Kiểm tra đầu vào | location mảng — 422 | FR-TXN-05 | — | DC-TXN-10 | — | — | P2 | I | FUN |
| COND-TXN-230 | TXN | Trường image API | image null — 201 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | — | — | — | P2 | I | FUN |
| COND-TXN-231 | TXN | Trường image API | image 2048 ký tự — 201 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | — | — | — | P2 | I | FUN |
| COND-TXN-232 | TXN | Trường image API | image 2049 ký tự — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | — | — | — | P2 | I | FUN |
| COND-TXN-233 | TXN | Trường image API | image số — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | — | — | — | P2 | I | FUN |
| COND-TXN-234 | TXN | Trường image API | image mảng — 422 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | — | — | — | P2 | I | FUN |
| COND-TXN-235 | TXN | Tra cứu chi tiết | GET ID không tồn tại — 404 | FR-TXN-12 | — | — | — | — | P2 | I | FUN |
| COND-TXN-236 | TXN | Lọc | account_id A — nguồn đi hoặc đến A | FR-TXN-13 | — | — | — | — | P2 | I | FUN |
| COND-TXN-237 | TXN | Lọc | category_id hợp lệ — chỉ danh mục đó | FR-TXN-13 | — | — | — | — | P2 | I | FUN |
| COND-TXN-238 | TXN | Lọc | account_id khác chủ — không lộ dữ liệu | FR-TXN-13 | — | — | NFR-SEC-02 | — | P2 | I | FUN |
| COND-TXN-239 | TXN | Lọc | category_id khác chủ — không lộ dữ liệu | FR-TXN-13 | — | — | NFR-SEC-02 | — | P2 | I | FUN |
| COND-TXN-240 | TXN | Lọc | account_id 0 — 422 | FR-TXN-13 | — | — | — | — | P2 | I | FUN |
| COND-TXN-241 | TXN | Lọc | category_id 0 — 422 | FR-TXN-13 | — | — | — | — | P2 | I | FUN |
| COND-TXN-242 | TXN | Lọc | ID lọc không tồn tại — rỗng | FR-TXN-13 | — | — | — | — | P2 | I | FUN |
| COND-TXN-243 | TXN | Lọc | date_from abc — 422 | FR-TXN-13 | — | DC-TXN-16 | — | — | P2 | I | FUN |
| COND-TXN-244 | TXN | Lọc | date_to abc — 422 | FR-TXN-13 | — | DC-TXN-16 | — | — | P2 | I | FUN |
| COND-TXN-245 | TXN | Lọc | chỉ date_from — đúng cận dưới | FR-TXN-13 | — | DC-TXN-16 | — | — | P2 | I | FUN |
| COND-TXN-246 | TXN | Lọc | chỉ date_to — đúng cận trên | FR-TXN-13 | — | DC-TXN-16 | — | — | P2 | I | FUN |
| COND-TXN-247 | TXN | Lọc | hai cận chỉ ngày — khảo sát cận cuối ngày | FR-TXN-13 | — | DC-TXN-16 | — | — | P2 | I | FUN |
| COND-TXN-248 | TXN | Sắp xếp | bỏ sort direction — ngày giảm ID giảm | FR-TXN-14 | — | DC-TXN-17, DC-TXN-18 | — | — | P2 | I | FUN |
| COND-TXN-249 | TXN | Sắp xếp | trùng ngày — thứ tự ID ổn định | FR-TXN-14 | — | DC-TXN-17, DC-TXN-18 | — | — | P2 | I | FUN |
| COND-TXN-250 | TXN | Sắp xếp | trùng amount — thứ tự ID ổn định | FR-TXN-14 | — | DC-TXN-17, DC-TXN-18 | — | — | P2 | I | FUN |
| COND-TXN-251 | TXN | Phân trang | page3 per_page50 — 5 bản ghi | FR-TXN-11 | — | DC-COM-04, DC-COM-05 | — | — | P2 | I | FUN |
| COND-TXN-252 | TXN | Phân trang | lọc rồi phân trang — total last_page đúng | FR-TXN-11 | — | DC-COM-04, DC-COM-05 | — | — | P2 | I | FUN |
| COND-TXN-253 | TXN | Xác thực | POST không token — 401 | FR-TXN-01, FR-TXN-02, FR-TXN-03 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-TXN-254 | TXN | Xác thực | PATCH không token — 401 | FR-TXN-10 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-TXN-255 | TXN | Xác thực | DELETE không token — 401 | FR-TXN-17 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-TXN-256 | TXN | Xác thực | GET detail không token — 401 | FR-TXN-12 | — | — | NFR-SEC-01 | — | P2 | I | SEC |
| COND-TXN-257 | TXN | Đồng thời và rollback | A100 hai chi60 — một thành công A40 | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-258 | TXN | Đồng thời và rollback | A100 hai chi50 — cả hai thành công A0 | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-259 | TXN | Đồng thời và rollback | A100 hai thu50 — cả hai thành công A200 | FR-TXN-01 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-260 | TXN | Đồng thời và rollback | A=B100 chuyển ngược chiều50 — A=B100 không deadlock | FR-TXN-03 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-261 | TXN | Đồng thời và rollback | A100 chi60 và chuyển60 — một thành công | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-262 | TXN | Đồng thời và rollback | hai hủy cùng giao dịch — một204 một409 | FR-TXN-17 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-263 | TXN | Đồng thời và rollback | sửa và hủy cùng giao dịch — kết quả tương ứng thứ tự hợp lệ | FR-TXN-10, FR-TXN-17 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-264 | TXN | Đồng thời và rollback | hai sửa cùng giao dịch — không tính trùng | FR-TXN-10 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-265 | TXN | Đồng thời và rollback | fault sau insert — rollback không còn bản ghi | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-266 | TXN | Đồng thời và rollback | advisory lock và row lock — có khóa khi ghi | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-267 | TXN | Đồng thời và rollback | hai kết nối tranh chấp khóa — giải phóng sau transaction | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-268 | TXN | Đồng thời và rollback | mất mạng trước commit rồi retry — chỉ một giao dịch | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-269 | TXN | Đồng thời và rollback | commit mất response rồi retry — khảo sát số bản ghi | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-270 | TXN | Đồng thời và rollback | chuyển commit mất response rồi retry — khảo sát hai số dư và số bản ghi | FR-TXN-04 | BR-TXN-25 | — | NFR-REL-08 | — | P1 | I | REL |
| COND-TXN-271 | TXN | Tiền dành riêng và thiếu hụt | chi300000 — A700000 khả dụng100000 thiếu0 | FR-TXN-02, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-272 | TXN | Tiền dành riêng và thiếu hụt | chi400000 — A600000 khả dụng0 thiếu0 | FR-TXN-02, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-273 | TXN | Tiền dành riêng và thiếu hụt | chi400000.01 — A599999.99 khả dụng-0.01 thiếu0.01 | FR-TXN-02, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-274 | TXN | Tiền dành riêng và thiếu hụt | chi800000 — A200000 khả dụng-400000 thiếu400000 | FR-TXN-02, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-275 | TXN | Tiền dành riêng và thiếu hụt | chi1000000.01 — 409 A1000000 khả dụng400000 thiếu0 | FR-TXN-02, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-276 | TXN | Tiền dành riêng và thiếu hụt | chuyển B800000 — A200000 B1300000 khả dụng-400000 thiếu400000 tổng không đổi | FR-TXN-03, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-277 | TXN | Tiền dành riêng và thiếu hụt | sửa chi300000 thành800000 — A200000 khả dụng-400000 thiếu400000 | FR-TXN-10, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-278 | TXN | Tiền dành riêng và thiếu hụt | hủy chi800000 — A1000000 khả dụng400000 thiếu0 | FR-TXN-17, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-279 | TXN | Tiền dành riêng và thiếu hụt | sau chi800000 thu400000 — A600000 khả dụng0 thiếu0 | FR-TXN-01, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |
| COND-TXN-280 | TXN | Tiền dành riêng và thiếu hụt | chi tương lai800000 rồi đến hạn — A1000000 khả dụng400000 thiếu0 rồi A200000 khả dụng-400000 thiếu400000 | FR-TXN-15, FR-TXN-16, FR-ACC-04 | BR-ACC-12, BR-SAV-33 | — | — | — | P1 | I | FUN |

### REC

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-REC-001 | REC | Kiểm tra Tên lịch | Tên lịch: 1 ký tự — chấp nhận | FR-REC-01 | — | DC-REC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-002 | REC | Kiểm tra Tên lịch | Tên lịch: 100 ký tự — chấp nhận | FR-REC-01 | — | DC-REC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-003 | REC | Kiểm tra Tên lịch | Tên lịch: thiếu — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-004 | REC | Kiểm tra Tên lịch | Tên lịch: rỗng — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-005 | REC | Kiểm tra Tên lịch | Tên lịch: 101 ký tự — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-006 | REC | Kiểm tra Loại lịch | Loại lịch: INCOME — chấp nhận | FR-REC-01 | BR-REC-03 | DC-REC-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-007 | REC | Kiểm tra Loại lịch | Loại lịch: EXPENSE — chấp nhận | FR-REC-01 | BR-REC-03 | DC-REC-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-008 | REC | Kiểm tra Loại lịch | Loại lịch: TRANSFER — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-03 | DC-REC-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-009 | REC | Kiểm tra Loại lịch | Loại lịch: thiếu — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-03 | DC-REC-02 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-010 | REC | Kiểm tra Số tiền | Số tiền: 0.01 — chấp nhận | FR-REC-01 | — | DC-REC-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-011 | REC | Kiểm tra Số tiền | Số tiền: 9999999999999.99 — chấp nhận | FR-REC-01 | — | DC-REC-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-012 | REC | Kiểm tra Số tiền | Số tiền: 0 — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-013 | REC | Kiểm tra Số tiền | Số tiền: -1 — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-014 | REC | Kiểm tra Số tiền | Số tiền: 0.001 — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-015 | REC | Kiểm tra Số tiền | Số tiền: 10000000000000 — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-016 | REC | Kiểm tra Số tiền | Số tiền: thiếu — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-03 | — | RSK-TXN-01 | P1 | I | FUN |
| COND-REC-017 | REC | Kiểm tra Nguồn | Nguồn: hợp lệ — chấp nhận | FR-REC-01 | BR-REC-04 | DC-REC-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-018 | REC | Kiểm tra Nguồn | Nguồn: 0 — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-019 | REC | Kiểm tra Nguồn | Nguồn: khác chủ — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-04 | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-REC-020 | REC | Kiểm tra Nguồn | Nguồn: ngừng hoạt động — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-04 | — | RSK-ACC-03 | P2 | I | FUN |
| COND-REC-021 | REC | Kiểm tra Nguồn | Nguồn: thiếu — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-022 | REC | Kiểm tra Danh mục | Danh mục: đúng chủ và loại — chấp nhận | FR-REC-01 | BR-REC-04 | DC-REC-05 | — | RSK-CAT-01 | P2 | I | FUN,SEC |
| COND-REC-023 | REC | Kiểm tra Danh mục | Danh mục: 0 — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-024 | REC | Kiểm tra Danh mục | Danh mục: khác chủ — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-05 | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-REC-025 | REC | Kiểm tra Danh mục | Danh mục: sai loại — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-05 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-REC-026 | REC | Kiểm tra Danh mục | Danh mục: ngừng hoạt động — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-05 | — | RSK-CAT-01 | P2 | I | FUN |
| COND-REC-027 | REC | Kiểm tra Danh mục | Danh mục: thiếu — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-04 | DC-REC-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-028 | REC | Kiểm tra Chu kỳ | Chu kỳ: daily — chấp nhận | FR-REC-01 | BR-REC-01 | DC-REC-06 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-029 | REC | Kiểm tra Chu kỳ | Chu kỳ: weekly — chấp nhận | FR-REC-01 | BR-REC-01 | DC-REC-06 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-030 | REC | Kiểm tra Chu kỳ | Chu kỳ: monthly — chấp nhận | FR-REC-01 | BR-REC-01 | DC-REC-06 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-031 | REC | Kiểm tra Chu kỳ | Chu kỳ: yearly — chấp nhận | FR-REC-01 | BR-REC-01 | DC-REC-06 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-032 | REC | Kiểm tra Chu kỳ | Chu kỳ: ngoài enum — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-01 | DC-REC-06 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-033 | REC | Kiểm tra Chu kỳ | Chu kỳ: thiếu — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-01 | DC-REC-06 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-034 | REC | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: ngày hợp lệ — chấp nhận | FR-REC-01 | — | DC-REC-07 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-035 | REC | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: thiếu — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-07 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-036 | REC | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: sai định dạng — từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-REC-07 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-037 | REC | Kiểm tra Ngày kết thúc | Ngày kết thúc: bỏ trống — chấp nhận | FR-REC-01 | BR-REC-02 | DC-REC-08 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-038 | REC | Kiểm tra Ngày kết thúc | Ngày kết thúc: bằng ngày bắt đầu — chấp nhận | FR-REC-01 | BR-REC-02 | DC-REC-08 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-039 | REC | Kiểm tra Ngày kết thúc | Ngày kết thúc: sau ngày bắt đầu — chấp nhận | FR-REC-01 | BR-REC-02 | DC-REC-08 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-040 | REC | Kiểm tra Ngày kết thúc | Ngày kết thúc: trước ngày bắt đầu — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-02 | DC-REC-08 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-041 | REC | Kiểm tra Ngày kết thúc | Ngày kết thúc: sai định dạng — từ chối, không đổi dữ liệu | FR-REC-01 | BR-REC-02 | DC-REC-08 | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-042 | REC | Sinh kỳ | Sinh kỳ ngày đúng ngày đến hạn | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-01 | P2 | U,I | FUN |
| COND-REC-043 | REC | Sinh kỳ | Sinh kỳ tuần đúng chu kỳ | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-01 | P2 | U,I | FUN |
| COND-REC-044 | REC | Sinh kỳ | Sinh kỳ tháng đúng chu kỳ | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-01 | P2 | U,I | FUN |
| COND-REC-045 | REC | Sinh kỳ | Sinh kỳ năm đúng chu kỳ | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-01 | P2 | U,I | FUN |
| COND-REC-046 | REC | Sinh kỳ | Không sinh trước ngày bắt đầu | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-01 | P2 | U,I | FUN |
| COND-REC-047 | REC | Sinh kỳ | Không sinh sau ngày kết thúc | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-01 | P2 | U,I | FUN |
| COND-REC-048 | REC | Sinh kỳ | Kỳ mới pending không tạo giao dịch thực tế | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-049 | REC | Sinh kỳ | Scheduler chạy lặp không tạo trùng | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-02 | P1 | I | FUN,REL |
| COND-REC-050 | REC | Sinh kỳ | Scheduler đồng thời không tạo trùng | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-02, RSK-REL-05 | P1 | I | FUN,REL |
| COND-REC-051 | REC | Xác nhận kỳ | Xác nhận pending tạo đúng một giao dịch | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-REC-02 | P1 | I,S | FUN |
| COND-REC-052 | REC | Xác nhận kỳ | Xác nhận lại không tạo trùng | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-REC-02 | P1 | I,S | FUN,REL |
| COND-REC-053 | REC | Xác nhận kỳ | Xác nhận đồng thời không tạo trùng | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-REC-02 | P1 | I | FUN,REL |
| COND-REC-054 | REC | Xác nhận kỳ | Không thay loại khi xác nhận | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-REC-03 | P2 | I | FUN |
| COND-REC-055 | REC | Xác nhận kỳ | Không thay danh mục khi xác nhận | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-REC-03 | P2 | I | FUN |
| COND-REC-056 | REC | Xác nhận kỳ | Ngày xác nhận sai bị từ chối | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-057 | REC | Xác nhận kỳ | Ghi chú không phải chuỗi bị từ chối | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-058 | REC | Bỏ qua và mở lại | Bỏ qua pending không tạo giao dịch | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-059 | REC | Bỏ qua và mở lại | Không bỏ qua kỳ đã xác nhận | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-060 | REC | Bỏ qua và mở lại | Không bỏ qua kỳ đã loại trừ | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-061 | REC | Bỏ qua và mở lại | Mở lại skipped về pending | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-062 | REC | Bỏ qua và mở lại | Không mở lại kỳ confirmed | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | I | FUN |
| COND-REC-063 | REC | Sửa lịch | Sửa số tiền cho kỳ tương lai chưa xử lý | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | I,S | FUN |
| COND-REC-064 | REC | Sửa lịch | Sửa chu kỳ không thay lịch sử | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | I,S | FUN |
| COND-REC-065 | REC | Sửa lịch | Sửa nguồn hợp lệ không thay giao dịch đã ghi | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | I,S | FUN |
| COND-REC-066 | REC | Sửa lịch | Đổi loại bị từ chối | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | I,S | FUN |
| COND-REC-067 | REC | Sửa lịch | Không ghi đè kỳ đã xác nhận | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | I,S | FUN |
| COND-REC-068 | REC | Tạm dừng và tiếp tục | Tạm dừng lịch đang chạy | FR-REC-07, FR-REC-08 | BR-REC-12, BR-REC-13 | — | — | RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-069 | REC | Tạm dừng và tiếp tục | Không sinh kỳ mới khi tạm dừng | FR-REC-07, FR-REC-08 | BR-REC-12, BR-REC-13 | — | — | RSK-REC-01 | P2 | I | FUN |
| COND-REC-070 | REC | Tạm dừng và tiếp tục | Tiếp tục lịch tạm dừng | FR-REC-07, FR-REC-08 | BR-REC-12, BR-REC-13 | — | — | RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-071 | REC | Tạm dừng và tiếp tục | Không tạm dừng lịch hoàn thành | FR-REC-07, FR-REC-08 | BR-REC-12, BR-REC-13 | — | — | RSK-REC-03 | P2 | I | FUN |
| COND-REC-072 | REC | Tạm dừng và tiếp tục | Không tiếp tục lịch hoàn thành | FR-REC-07, FR-REC-08 | BR-REC-12, BR-REC-13 | — | — | RSK-REC-03 | P2 | I | FUN |
| COND-REC-073 | REC | Tra cứu | Danh sách lịch đúng chủ | FR-REC-09, FR-REC-10, FR-REC-11 | BR-REC-04 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I,S | FUN,SEC |
| COND-REC-074 | REC | Tra cứu | Chi tiết lịch đúng chủ | FR-REC-09, FR-REC-10, FR-REC-11 | BR-REC-04 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I,S | FUN,SEC |
| COND-REC-075 | REC | Tra cứu | Danh sách kỳ đúng lịch | FR-REC-09, FR-REC-10, FR-REC-11 | BR-REC-04 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I,S | FUN |
| COND-REC-076 | REC | Tra cứu | Không đọc lịch người khác | FR-REC-09, FR-REC-10, FR-REC-11 | BR-REC-04 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-REC-077 | REC | Tra cứu | Không đọc kỳ người khác | FR-REC-09, FR-REC-10, FR-REC-11 | BR-REC-04 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-REC-078 | REC | Hủy giao dịch liên kết | Hủy giao dịch thực tế đưa kỳ về pending | FR-REC-03 | BR-REC-14 | — | — | RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-079 | REC | Hủy giao dịch liên kết | Xác nhận lại kỳ sau hủy không có hai giao dịch hiệu lực | FR-REC-03 | BR-REC-14 | — | — | RSK-REC-02 | P1 | I,S | FUN,REL |
| COND-REC-080 | REC | Dự báo | Dự báo thu riêng chi | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-REC-081 | REC | Dự báo | Kỳ chưa xác nhận không tính vào thực tế | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-REC-082 | REC | Dự báo | Dự báo không cộng trùng kỳ đã xác nhận hoặc kỳ đã materialize | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-REC-083 | REC | Dự báo | Dự báo không đổi số dư | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-REC-084 | REC | Dự báo | Cảnh báo thiếu hụt khi dòng tiền dự kiến không đủ | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-REC-085 | REC | Dự báo | Không cảnh báo thiếu hụt khi dự kiến đủ | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-REC-086 | REC | Kiểm tra page | Danh sách lịch định kỳ: page: bỏ trống — chấp nhận | FR-REC-09 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-087 | REC | Kiểm tra page | Danh sách lịch định kỳ: page: 1 — chấp nhận | FR-REC-09 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-088 | REC | Kiểm tra page | Danh sách lịch định kỳ: page: 0 — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-089 | REC | Kiểm tra page | Danh sách lịch định kỳ: page: -1 — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-090 | REC | Kiểm tra page | Danh sách lịch định kỳ: page: 1.5 — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-091 | REC | Kiểm tra page | Danh sách lịch định kỳ: page: abc — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-092 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: bỏ trống — chấp nhận | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-093 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: 1 — chấp nhận | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-094 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: 50 — chấp nhận | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-095 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: 100 — chấp nhận | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-096 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: 0 — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-097 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: -1 — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-098 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: 101 — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-099 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: 1.5 — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-100 | REC | Kiểm tra per_page | Danh sách lịch định kỳ: per_page: abc — từ chối, không đổi dữ liệu | FR-REC-09 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-101 | REC | Phân trang | Danh sách lịch định kỳ: Trang kế tiếp không trùng bản ghi | FR-REC-09 | — | DC-COM-04, DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-102 | REC | Phân trang | Danh sách lịch định kỳ: Trang vượt cuối không trả bản ghi sai | FR-REC-09 | — | DC-COM-04, DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-103 | REC | Kiểm tra page | Danh sách kỳ phát sinh: page: bỏ trống — chấp nhận | FR-REC-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-104 | REC | Kiểm tra page | Danh sách kỳ phát sinh: page: 1 — chấp nhận | FR-REC-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-105 | REC | Kiểm tra page | Danh sách kỳ phát sinh: page: 0 — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-106 | REC | Kiểm tra page | Danh sách kỳ phát sinh: page: -1 — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-107 | REC | Kiểm tra page | Danh sách kỳ phát sinh: page: 1.5 — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-108 | REC | Kiểm tra page | Danh sách kỳ phát sinh: page: abc — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-109 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: bỏ trống — chấp nhận | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-110 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: 1 — chấp nhận | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-111 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: 50 — chấp nhận | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-112 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: 100 — chấp nhận | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-113 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: 0 — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-114 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: -1 — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-115 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: 101 — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-116 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: 1.5 — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-117 | REC | Kiểm tra per_page | Danh sách kỳ phát sinh: per_page: abc — từ chối, không đổi dữ liệu | FR-REC-11 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-118 | REC | Phân trang | Danh sách kỳ phát sinh: Trang kế tiếp không trùng bản ghi | FR-REC-11 | — | DC-COM-04, DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-119 | REC | Phân trang | Danh sách kỳ phát sinh: Trang vượt cuối không trả bản ghi sai | FR-REC-11 | — | DC-COM-04, DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-REC-120 | REC | Trường hệ thống | Tạo đối tượng với user_id do client tự gán bị từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-COM-02 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-REC-121 | REC | Trường hệ thống | Tạo đối tượng với status do client tự gán bị từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-COM-06 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-REC-122 | REC | Trường hệ thống | Tạo đối tượng với schedule_id do client tự gán bị từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-COM-03 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-REC-123 | REC | Trường hệ thống | Tạo đối tượng với next_occurrence do client tự gán bị từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-COM-07 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-REC-124 | REC | Trường hệ thống | Tạo đối tượng với revision do client tự gán bị từ chối, không đổi dữ liệu | FR-REC-01 | — | DC-COM-07 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-REC-125 | REC | Xác thực API | Không token bị từ chối | FR-REC-09 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-REC-126 | REC | Xác thực API | Token không hợp lệ bị từ chối | FR-REC-09 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-REC-127 | REC | Xác thực API | Token thu hồi bị từ chối | FR-REC-09 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-REC-128 | REC | Sinh kỳ | Kỳ tháng thiếu ngày gốc dùng cuối tháng và kỳ sau giữ ngày gốc | FR-REC-02 | BR-REC-01 | — | — | RSK-REC-01 | P2 | U,I | FUN |
| COND-REC-129 | REC | Sinh kỳ | Kỳ năm ngày nhuận dùng cuối tháng Hai năm thường và trở lại ngày gốc năm nhuận | FR-REC-02 | BR-REC-01 | — | — | RSK-REC-01 | P2 | U,I | FUN |
| COND-REC-130 | REC | Sinh kỳ | Scheduler chạy trễ tạo bù kỳ đến hạn còn thiếu không trùng | FR-REC-02 | BR-REC-17 | — | — | RSK-REC-01, RSK-REC-02, RSK-REL-05 | P1 | I | FUN,REL |
| COND-REC-131 | REC | Tạm dừng | Tạm dừng giữ kỳ đến hạn và quá hạn | FR-REC-07 | BR-REC-12 | — | — | RSK-REC-01, RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-132 | REC | Tạm dừng | Tạm dừng chuyển kỳ PENDING sau hôm nay sang SUPPRESSED | FR-REC-07 | BR-REC-12 | — | — | RSK-REC-01, RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-133 | REC | Tiếp tục | Tiếp tục không tạo bù kỳ trong khoảng tạm dừng | FR-REC-08 | BR-REC-13 | — | — | RSK-REC-01, RSK-REC-03 | P2 | I,S | FUN |
| COND-REC-134 | REC | Sửa lịch | Sửa lịch giữ snapshot kỳ đến hạn và quá hạn | FR-REC-06 | BR-REC-11 | — | — | RSK-REC-04 | P2 | I,S | FUN |
| COND-REC-135 | REC | Xác nhận | Xác nhận lại với dữ liệu khác bị từ chối | FR-REC-03 | BR-REC-08 | — | — | RSK-REC-02 | P1 | I | FUN |
| COND-REC-136 | REC | Xác nhận | Xác nhận thiếu số dư bị từ chối, kỳ vẫn PENDING và không tạo giao dịch | FR-REC-03 | BR-REC-07, BR-TXN-25 | — | — | RSK-TXN-03, RSK-REC-03 | P1 | I,S | FUN |
| COND-REC-137 | REC | Dự báo | Dự báo loại kỳ SKIPPED | FR-REC-12 | BR-REC-15 | — | — | RSK-REC-05 | P2 | I | FUN |
| COND-REC-138 | REC | Dự báo | Cảnh báo thiếu hụt dự kiến không ngăn giao dịch thực tế hợp lệ | FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | I | FUN |
| COND-REC-139 | REC | Dự báo | Cùng ngày xử lý giao dịch thực tế tương lai trước, rồi thu dự kiến trước chi dự kiến | FR-REC-12 | BR-REC-18 | — | — | RSK-REC-05 | P2 | I | FUN |
| COND-REC-140 | REC | Khảo sát hành vi | nextOnOrAfter HOURLY anchor 2026-01-01, from 2025-12-31 — Characterization: ghi nhận trả anchor hay exception; chưa có contract nội bộ | FR-REC-02 | — | — | — | — | P2 | U | FUN |
| COND-REC-141 | REC | Khảo sát hành vi | nextOnOrAfter HOURLY anchor 2026-01-01, from 2026-01-02 — Characterization: ghi nhận InvalidArgumentException hay kết quả khác | FR-REC-02 | — | — | — | — | P2 | U | FUN |
| COND-REC-142 | REC | Kiểm tra bổ sung | category_id=C2 (chi hợp lệ của A) — Kỳ tương lai hợp lệ dùng C2 | FR-REC-06 | BR-REC-11 | — | — | — | P2 | I | FUN |
| COND-REC-143 | REC | Kiểm tra bổ sung | name=Lịch B — Kỳ tương lai hợp lệ dùng Lịch B | FR-REC-06 | BR-REC-11 | — | — | — | P2 | I | FUN |
| COND-REC-144 | REC | Kiểm tra bổ sung | end_date=2026-11-25 — Không có PENDING sau 25/11 | FR-REC-06 | BR-REC-11 | — | — | — | P2 | I | FUN |
| COND-REC-145 | REC | Khảo sát hành vi | Tạo lịch DAILY bắt đầu/kết thúc 20/11, horizon 30 — C: ghi nhận COMPLETED khi kỳ vẫn PENDING | FR-REC-01, FR-REC-02 | — | — | — | — | P2 | I | FUN |
| COND-REC-146 | REC | Khảo sát hành vi | Fixture 146, pause trước 20/11 — C: ghi nhận 409 hay cho pause; không mất kỳ | FR-REC-01, FR-REC-02 | — | — | — | — | P2 | I | FUN |
| COND-REC-147 | REC | Khảo sát hành vi | Fixture 146, confirm kỳ 20/11 — C: ghi nhận khả năng confirm và số giao dịch | FR-REC-01, FR-REC-02 | — | — | — | — | P2 | I | FUN |
| COND-REC-148 | REC | Khảo sát hành vi | Tạo DAILY anchor 01/11 tại 15/11 — C: ghi nhận có sinh kỳ 01–14/11 hay không | FR-REC-01, FR-REC-02 | — | — | — | — | P2 | I | FUN |
| COND-REC-149 | REC | Khảo sát hành vi | Tạo DAILY anchor 01/11 end 10/11 tại 15/11 — C: ghi nhận trạng thái và tập kỳ | FR-REC-01, FR-REC-02 | — | — | — | — | P2 | I | FUN |
| COND-REC-150 | REC | Khảo sát hành vi | PATCH name trên lịch COMPLETED — C: ghi nhận trạng thái và tập kỳ trước/sau | FR-REC-06 | — | — | — | — | P2 | I | FUN |
| COND-REC-151 | REC | Khảo sát hành vi | PATCH end_date=null trên lịch COMPLETED — C: ghi nhận tái kích hoạt và tập kỳ | FR-REC-06 | — | — | — | — | P2 | I | FUN |
| COND-REC-152 | REC | Khảo sát hành vi | PATCH end_date=2026-12-31 trên lịch COMPLETED — C: ghi nhận tái kích hoạt và tập kỳ | FR-REC-06 | — | — | — | — | P2 | I | FUN |
| COND-REC-153 | REC | Khảo sát hành vi | PATCH {} trên lịch ACTIVE revision=1 — C: ghi nhận revision và snapshot trước/sau | FR-REC-06 | — | — | — | — | P2 | I | FUN |
| COND-REC-154 | REC | Khảo sát hành vi | PATCH amount bằng 100000 hiện tại — C: ghi nhận revision và snapshot trước/sau | FR-REC-06 | — | — | — | — | P2 | I | FUN |
| COND-REC-155 | REC | Khảo sát hành vi | PATCH unknown_field=1 — C: ghi nhận response, revision, snapshot | FR-REC-06 | — | — | — | — | P2 | I | FUN |
| COND-REC-156 | REC | Khảo sát hành vi | Sau 492 confirm kỳ 21/11 — C: ghi nhận response, số dư và transaction | FR-REC-03 | — | — | — | — | P2 | I | FUN |
| COND-REC-157 | REC | Khảo sát hành vi | Sau 492 PATCH amount=200000 — C: ghi nhận trạng thái kỳ và snapshot | FR-REC-06 | — | — | — | — | P2 | I | FUN |
| COND-REC-158 | REC | Khảo sát hành vi | Sau 498 đọc trạng thái lịch — C: ghi nhận COMPLETED hay trạng thái khác | FR-REC-07, FR-REC-08 | — | — | — | — | P2 | I | FUN |
| COND-REC-159 | REC | Khảo sát hành vi | ACTIVE cursor 15/11 end 15/11, pause 15/11 — C: ghi nhận trạng thái cuối; giữ kỳ 15/11 | FR-REC-07, FR-REC-08 | — | — | — | — | P2 | I | FUN |
| COND-REC-160 | REC | Khảo sát hành vi | ACTIVE cursor 14/11 end 14/11, pause 15/11 — C: ghi nhận trạng thái cuối; giữ kỳ 14/11 | FR-REC-07, FR-REC-08 | — | — | — | — | P2 | I | FUN |
| COND-REC-161 | REC | Khảo sát hành vi | Sau 502 resume 20/11 — C: ghi nhận response; không sinh kỳ sau end | FR-REC-07, FR-REC-08 | — | — | — | — | P2 | I | FUN |
| COND-REC-162 | REC | Khảo sát hành vi | GET occurrences?date_to=2026-11-15 không date_from — C: ghi nhận 200 lọc đến 15/11 hay 422 | FR-REC-11 | — | — | — | — | P2 | I | FUN |
| COND-REC-163 | REC | Khảo sát hành vi | Scheduler trễ, GET occurrences trước materialize — C: ghi nhận kỳ thiếu; GET không thay đổi DB | FR-REC-11 | — | — | — | — | P2 | I | FUN |
| COND-REC-164 | REC | Kiểm tra bổ sung | GET occurrences hai lần — Không thay đổi DB, tập kết quả ổn định | FR-REC-11 | — | — | — | — | P2 | I | FUN |
| COND-REC-165 | REC | Khảo sát hành vi | Hai giao dịch ACTUAL cùng ngày, ID ngược thứ tự giờ — C: ghi nhận thứ tự và số dư trung gian | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-166 | REC | Khảo sát hành vi | Đảo ID fixture 751 — C: so sánh thứ tự, tổng cuối ngày không đổi | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-167 | REC | Khảo sát hành vi | PENDING expense quá hạn 100000 ngày 14/11 — C: ghi nhận có tính vào dự báo hay không | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-168 | REC | Khảo sát hành vi | PENDING income quá hạn 100000 ngày 14/11 — C: ghi nhận có tính vào dự báo hay không | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-169 | REC | Khảo sát hành vi | PENDING trên nguồn inactive — C: ghi nhận event và warning | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-170 | REC | Khảo sát hành vi | Lọc forecast theo nguồn inactive của A — C: ghi nhận response và event | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-171 | REC | Khảo sát hành vi | ACTIVE schedule trên nguồn inactive, kỳ chưa materialize — C: ghi nhận virtual event | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-172 | REC | Khảo sát hành vi | Hai chi cùng ngày 600000 và 500000, balance 1000000, trước materialize — C: ghi nhận event nào mang warning; tổng -100000 | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-173 | REC | Khảo sát hành vi | Materialize fixture 758 rồi forecast — C: so sánh warning attribution; tổng -100000 | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-174 | REC | Khảo sát hành vi | Đảo thứ tự tạo lịch fixture 758 — C: so sánh warning attribution; tổng -100000 | FR-REC-12, FR-REC-13 | — | — | — | — | P2 | I | FUN |
| COND-REC-175 | REC | Kiểm tra bổ sung | Confirm income 100000 trên nguồn 0; chi 100000 sau đó; cancel income — 409, income vẫn hiệu lực, occurrence CONFIRMED, balance 0 | FR-REC-03 | BR-REC-14, BR-TXN-25 | — | — | — | P2 | I | FUN |
| COND-REC-176 | REC | Kiểm tra bổ sung | Confirm override account_id thuộc B — Từ chối, không transaction, PENDING, số dư A/B không đổi | FR-REC-03 | BR-REC-04 | — | — | — | P2 | I | FUN |
| COND-REC-177 | REC | Kiểm tra bổ sung | Confirm override account_id inactive A — Từ chối, không transaction, PENDING | FR-REC-03 | BR-REC-04 | — | — | — | P2 | I | FUN |
| COND-REC-178 | REC | Kiểm tra bổ sung | Confirm không override khi snapshot account inactive — Từ chối, không transaction, PENDING | FR-REC-03 | BR-REC-04 | — | — | — | P2 | I | FUN |
| COND-REC-179 | REC | Kiểm tra bổ sung | Confirm khi snapshot category unavailable — Từ chối, không transaction, PENDING | FR-REC-03 | BR-REC-04 | — | — | — | P2 | I | FUN |
| COND-REC-180 | REC | Kiểm tra bổ sung | B gọi skip kỳ của A — 404, kỳ và số dư không đổi | FR-REC-04 | — | — | — | — | P2 | I | FUN |
| COND-REC-181 | REC | Kiểm tra bổ sung | Skip PENDING trên lịch PAUSED — 200 SKIPPED, lịch PAUSED không đổi | FR-REC-04 | BR-REC-09 | — | — | — | P2 | I | FUN |
| COND-REC-182 | REC | Kiểm tra bổ sung | Skip PENDING trên lịch COMPLETED — 200 SKIPPED, lịch COMPLETED không đổi | FR-REC-04 | BR-REC-09 | — | — | — | P2 | I | FUN |
| COND-REC-183 | REC | Kiểm tra bổ sung | DAILY amount 100000 rev1; PATCH amount 200000 ngày 15/11 — Kỳ 15/11 giữ 100000 rev1 | FR-REC-06 | BR-REC-11 | — | — | — | P2 | I | FUN |

### BUD

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-BUD-001 | BUD | Kiểm tra Tên ngân sách | Tên ngân sách: 1 ký tự — chấp nhận | FR-BUD-01 | — | DC-BUD-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-002 | BUD | Kiểm tra Tên ngân sách | Tên ngân sách: 100 ký tự — chấp nhận | FR-BUD-01 | — | DC-BUD-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-003 | BUD | Kiểm tra Tên ngân sách | Tên ngân sách: thiếu — từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-BUD-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-004 | BUD | Kiểm tra Tên ngân sách | Tên ngân sách: rỗng — từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-BUD-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-005 | BUD | Kiểm tra Tên ngân sách | Tên ngân sách: 101 ký tự — từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-BUD-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-006 | BUD | Kiểm tra Hạn mức | Hạn mức: 0.01 — chấp nhận | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-007 | BUD | Kiểm tra Hạn mức | Hạn mức: 9999999999999.99 — chấp nhận | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-008 | BUD | Kiểm tra Hạn mức | Hạn mức: 0 — từ chối, không đổi dữ liệu | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-009 | BUD | Kiểm tra Hạn mức | Hạn mức: -1 — từ chối, không đổi dữ liệu | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-010 | BUD | Kiểm tra Hạn mức | Hạn mức: 0.001 — từ chối, không đổi dữ liệu | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-011 | BUD | Kiểm tra Hạn mức | Hạn mức: 10000000000000 — từ chối, không đổi dữ liệu | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-012 | BUD | Kiểm tra Hạn mức | Hạn mức: thiếu — từ chối, không đổi dữ liệu | FR-BUD-01 | BR-BUD-01 | DC-BUD-02 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-013 | BUD | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: ngày hợp lệ — chấp nhận | FR-BUD-01 | — | DC-BUD-03 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-014 | BUD | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: thiếu — từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-BUD-03 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-015 | BUD | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: sai định dạng — từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-BUD-03 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-016 | BUD | Kiểm tra Ngày kết thúc | Ngày kết thúc: bằng ngày bắt đầu — chấp nhận | FR-BUD-01 | BR-BUD-02 | DC-BUD-04 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-017 | BUD | Kiểm tra Ngày kết thúc | Ngày kết thúc: sau ngày bắt đầu — chấp nhận | FR-BUD-01 | BR-BUD-02 | DC-BUD-04 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-018 | BUD | Kiểm tra Ngày kết thúc | Ngày kết thúc: thiếu — từ chối, không đổi dữ liệu | FR-BUD-01 | BR-BUD-02 | DC-BUD-04 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-019 | BUD | Kiểm tra Ngày kết thúc | Ngày kết thúc: trước ngày bắt đầu — từ chối, không đổi dữ liệu | FR-BUD-01 | BR-BUD-02 | DC-BUD-04 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-020 | BUD | Kiểm tra Ngày kết thúc | Ngày kết thúc: sai định dạng — từ chối, không đổi dữ liệu | FR-BUD-01 | BR-BUD-02 | DC-BUD-04 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-021 | BUD | Chồng kỳ | Trùng toàn kỳ bị từ chối | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I,S | FUN |
| COND-BUD-022 | BUD | Chồng kỳ | Kỳ nằm trong kỳ khác bị từ chối | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-023 | BUD | Chồng kỳ | Kỳ bao phủ kỳ khác bị từ chối | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-024 | BUD | Chồng kỳ | Giao một phần đầu bị từ chối | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-025 | BUD | Chồng kỳ | Giao một phần cuối bị từ chối | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-026 | BUD | Chồng kỳ | Trùng ngày biên bị từ chối | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-027 | BUD | Chồng kỳ | Kỳ liền kề không giao được chấp nhận | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I,S | FUN |
| COND-BUD-028 | BUD | Chồng kỳ | Kỳ người khác không gây xung đột | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-029 | BUD | Chồng kỳ | Kỳ inactive không gây xung đột | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-030 | BUD | Chồng kỳ | Cập nhật không tự xung đột | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-031 | BUD | Chồng kỳ | Hai tạo đồng thời không chồng kỳ | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05, RSK-REL-04 | P1 | I | FUN,REL |
| COND-BUD-032 | BUD | Kiểm tra Ngưỡng cảnh báo | Ngưỡng cảnh báo: 0 — chấp nhận | FR-BUD-01, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-033 | BUD | Kiểm tra Ngưỡng cảnh báo | Ngưỡng cảnh báo: 80 — chấp nhận | FR-BUD-01, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-034 | BUD | Kiểm tra Ngưỡng cảnh báo | Ngưỡng cảnh báo: 100 — chấp nhận | FR-BUD-01, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-035 | BUD | Kiểm tra Ngưỡng cảnh báo | Ngưỡng cảnh báo: 80.01 — chấp nhận | FR-BUD-01, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-036 | BUD | Kiểm tra Ngưỡng cảnh báo | Ngưỡng cảnh báo: -0.01 — từ chối, không đổi dữ liệu | FR-BUD-01, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-037 | BUD | Kiểm tra Ngưỡng cảnh báo | Ngưỡng cảnh báo: 100.01 — từ chối, không đổi dữ liệu | FR-BUD-01, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-038 | BUD | Kiểm tra Ngưỡng cảnh báo | Ngưỡng cảnh báo: 80.001 — từ chối, không đổi dữ liệu | FR-BUD-01, FR-BUD-10 | — | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-039 | BUD | Ngưỡng mặc định | Không nhập ngưỡng sử dụng 80% | FR-BUD-01, FR-BUD-09 | BR-BUD-15 | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-040 | BUD | Ngưỡng mặc định | Ngưỡng cảnh báo null bị từ chối, không tạo ngân sách | FR-BUD-01, FR-BUD-09 | BR-BUD-15 | DC-BUD-05 | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-041 | BUD | Chi thực tế | Một khoản chi có hiệu lực trong kỳ được tính | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-042 | BUD | Chi thực tế | Nhiều khoản chi nhiều nguồn được cộng | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-043 | BUD | Chi thực tế | Chi ngày đầu được tính | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-044 | BUD | Chi thực tế | Chi ngày cuối được tính | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-045 | BUD | Chi thực tế | Chi trước kỳ bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-046 | BUD | Chi thực tế | Chi sau kỳ bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-047 | BUD | Chi thực tế | Thu bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-048 | BUD | Chi thực tế | Chuyển tiền bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-049 | BUD | Chi thực tế | Dành riêng tiết kiệm bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-050 | BUD | Chi thực tế | Chi tương lai chưa đến hạn bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-051 | BUD | Chi thực tế | Chi hủy bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-052 | BUD | Chi thực tế | Kỳ định kỳ pending bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-053 | BUD | Chi thực tế | Kỳ xác nhận có hiệu lực tính một lần | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-054 | BUD | Chi thực tế | Chi người khác bị loại | FR-BUD-06 | BR-BUD-04, BR-BUD-05 | — | — | RSK-BUD-01, RSK-SEC-01 | P1 | I | FUN |
| COND-BUD-055 | BUD | Mức sử dụng | Không chi thì còn toàn hạn mức và tỷ lệ 0 | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | U,I,S | FUN |
| COND-BUD-056 | BUD | Mức sử dụng | Chi dưới hạn mức | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | U,I,S | FUN |
| COND-BUD-057 | BUD | Mức sử dụng | Chi bằng hạn mức | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | U,I,S | FUN |
| COND-BUD-058 | BUD | Mức sử dụng | Chi vượt hạn mức | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | U,I,S | FUN |
| COND-BUD-059 | BUD | Mức sử dụng | Tỷ lệ cắt phần dư sau hai chữ số thập phân | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | U,I | FUN |
| COND-BUD-060 | BUD | Cập nhật chi | Tạo chi cập nhật ngân sách | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | I,S | FUN |
| COND-BUD-061 | BUD | Cập nhật chi | Tăng chi cập nhật mức sử dụng | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | I,S | FUN |
| COND-BUD-062 | BUD | Cập nhật chi | Giảm chi cập nhật mức sử dụng | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | I,S | FUN |
| COND-BUD-063 | BUD | Cập nhật chi | Chuyển ngày chi ra ngoài kỳ | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | I,S | FUN |
| COND-BUD-064 | BUD | Cập nhật chi | Chuyển ngày chi vào kỳ | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | I,S | FUN |
| COND-BUD-065 | BUD | Cập nhật chi | Hủy chi cập nhật mức sử dụng | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | I,S | FUN |
| COND-BUD-066 | BUD | Cập nhật chi | Chi tương lai đến hạn được tính | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-067 | BUD | Cập nhật chi | Không cho tự gán spent_amount | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01, RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-068 | BUD | Cảnh báo | Dưới ngưỡng không cảnh báo | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | U,I,S | FUN |
| COND-BUD-069 | BUD | Cảnh báo | Bằng ngưỡng cảnh báo | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | U,I,S | FUN |
| COND-BUD-070 | BUD | Cảnh báo | Trên ngưỡng cảnh báo | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | U,I,S | FUN |
| COND-BUD-071 | BUD | Cảnh báo | Bằng 100% cảnh báo vượt | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | U,I,S | FUN |
| COND-BUD-072 | BUD | Cảnh báo | Trên 100% cảnh báo vượt | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | U,I,S | FUN |
| COND-BUD-073 | BUD | Cảnh báo | So sánh tỷ lệ đã cắt phần dư | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | U,I | FUN |
| COND-BUD-074 | BUD | Phân bổ tiết kiệm | Không mục tiêu thì phân bổ 0 | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-075 | BUD | Phân bổ tiết kiệm | Mục tiêu không deadline không phân bổ | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-076 | BUD | Phân bổ tiết kiệm | Mục tiêu hết hạn không phân bổ | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-077 | BUD | Phân bổ tiết kiệm | Mục tiêu đã đủ tiền không phân bổ | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-078 | BUD | Phân bổ tiết kiệm | Phân bổ phần còn thiếu theo ngày giao với kỳ | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-079 | BUD | Phân bổ tiết kiệm | Nhiều mục tiêu cộng đúng | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-080 | BUD | Phân bổ tiết kiệm | Phần dư cent phân bổ ngày sớm nhất | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-081 | BUD | Phân bổ tiết kiệm | Ngân sách kết thúc giữ snapshot | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-082 | BUD | Phân bổ tiết kiệm | Thay đổi mục tiêu sau kỳ không đổi snapshot đã chốt | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-083 | BUD | Phân bổ tiết kiệm | Chi tương lai không giảm khả dụng | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-084 | BUD | Phân bổ tiết kiệm | Kỳ định kỳ pending không giảm khả dụng | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-085 | BUD | Phân bổ tiết kiệm | Phân bổ vượt hạn mức vẫn giữ giá trị âm | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | U,I,S | FUN |
| COND-BUD-086 | BUD | Khả dụng | Hạn mức khả dụng bằng hạn mức trừ phân bổ | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02 | P2 | U,I,S | FUN |
| COND-BUD-087 | BUD | Khả dụng | Còn khả dụng bằng hạn mức trừ phân bổ và chi | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02 | P2 | U,I,S | FUN |
| COND-BUD-088 | BUD | Khả dụng | Ngân sách khả dụng còn lại tính bằng 0 | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02 | P2 | U,I,S | FUN |
| COND-BUD-089 | BUD | Khả dụng | Ngân sách khả dụng còn lại tính ra giá trị âm | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02 | P2 | U,I,S | FUN |
| COND-BUD-090 | BUD | Mức chi mỗi ngày | Trước kỳ tính từ ngày bắt đầu | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-091 | BUD | Mức chi mỗi ngày | Ngày đầu kỳ tính cả ngày hiện tại | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-092 | BUD | Mức chi mỗi ngày | Giữa kỳ tính số ngày còn lại bao gồm hôm nay | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-093 | BUD | Mức chi mỗi ngày | Ngày cuối còn một ngày | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-094 | BUD | Mức chi mỗi ngày | Sau kỳ trả null | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-095 | BUD | Mức chi mỗi ngày | Kỳ qua tháng | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-096 | BUD | Mức chi mỗi ngày | Kỳ qua năm | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-097 | BUD | Mức chi mỗi ngày | Kỳ có ngày nhuận | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-098 | BUD | Mức chi mỗi ngày | Làm tròn nửa ra xa 0 với số dương | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-099 | BUD | Mức chi mỗi ngày | Làm tròn nửa ra xa 0 với số âm | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | U,I | FUN |
| COND-BUD-100 | BUD | Mức chi mỗi ngày | Giữ giá trị âm | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | I | FUN |
| COND-BUD-101 | BUD | Mức chi mỗi ngày | Thay đổi chi cập nhật mức mỗi ngày | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | I,S | FUN |
| COND-BUD-102 | BUD | Mất cân đối | Phân bổ vượt hạn mức | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-103 | BUD | Mất cân đối | Phân bổ bằng hạn mức không vượt | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-104 | BUD | Mất cân đối | Cảnh báo mất cân đối khi ngân sách khả dụng còn lại âm | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | U,I,S | FUN |
| COND-BUD-105 | BUD | Mất cân đối | Không cảnh báo mất cân đối chỉ vì ngân sách khả dụng còn lại bằng 0 | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | U,I,S | FUN |
| COND-BUD-106 | BUD | Mất cân đối | Mức chi mỗi ngày âm | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-107 | BUD | Mất cân đối | Không có điều kiện mất cân đối | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-108 | BUD | Mất cân đối | Nhiều cảnh báo đồng thời | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | I | FUN |
| COND-BUD-109 | BUD | Tra cứu | Danh sách đúng chủ | FR-BUD-07, FR-BUD-08 | — | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I,S | FUN,SEC |
| COND-BUD-110 | BUD | Tra cứu | Chi tiết đúng ngân sách | FR-BUD-07, FR-BUD-08 | — | — | NFR-SEC-02 | RSK-BUD-01 | P2 | I,S | FUN |
| COND-BUD-111 | BUD | Tra cứu | Không đọc ngân sách người khác | FR-BUD-07, FR-BUD-08 | — | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-BUD-112 | BUD | Sửa ngân sách | Sửa tên | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-SEC-03 | P2 | I,S | FUN |
| COND-BUD-113 | BUD | Sửa ngân sách | Sửa hạn mức hợp lệ | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-BUD-01 | P2 | I,S | FUN |
| COND-BUD-114 | BUD | Sửa ngân sách | Sửa kỳ hợp lệ | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-BUD-05 | P2 | I,S | FUN |
| COND-BUD-115 | BUD | Sửa ngân sách | Sửa trạng thái ACTIVE hoặc INACTIVE | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-BUD-05 | P2 | I,S | FUN |
| COND-BUD-116 | BUD | Sửa ngân sách | Trạng thái ngoài enum bị từ chối | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-117 | BUD | Ngừng ngân sách | Ngừng ngân sách giữ giao dịch | FR-BUD-11 | BR-BUD-14 | — | NFR-REL-04 | RSK-REL-01 | P1 | I,S | FUN,REL |
| COND-BUD-118 | BUD | Ngừng ngân sách | Ngừng ngân sách không đổi số dư | FR-BUD-11 | BR-BUD-14 | — | NFR-REL-04 | RSK-ACC-01 | P1 | I,S | FUN |
| COND-BUD-119 | BUD | Kiểm tra page | page: bỏ trống — chấp nhận | FR-BUD-07 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-120 | BUD | Kiểm tra page | page: 1 — chấp nhận | FR-BUD-07 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-121 | BUD | Kiểm tra page | page: 0 — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-122 | BUD | Kiểm tra page | page: -1 — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-123 | BUD | Kiểm tra page | page: 1.5 — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-124 | BUD | Kiểm tra page | page: abc — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-125 | BUD | Kiểm tra per_page | per_page: bỏ trống — chấp nhận | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-126 | BUD | Kiểm tra per_page | per_page: 1 — chấp nhận | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-127 | BUD | Kiểm tra per_page | per_page: 50 — chấp nhận | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-128 | BUD | Kiểm tra per_page | per_page: 100 — chấp nhận | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-129 | BUD | Kiểm tra per_page | per_page: 0 — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-130 | BUD | Kiểm tra per_page | per_page: -1 — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-131 | BUD | Kiểm tra per_page | per_page: 101 — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-132 | BUD | Kiểm tra per_page | per_page: 1.5 — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-133 | BUD | Kiểm tra per_page | per_page: abc — từ chối, không đổi dữ liệu | FR-BUD-07 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-BUD-134 | BUD | Phân trang | Trang kế tiếp không trùng bản ghi | FR-BUD-07 | — | DC-COM-04, DC-COM-05 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-135 | BUD | Phân trang | Trang vượt cuối không trả bản ghi sai | FR-BUD-07 | — | DC-COM-04, DC-COM-05 | — | RSK-BUD-01 | P2 | I | FUN |
| COND-BUD-136 | BUD | Trường hệ thống | Tạo đối tượng với user_id do client tự gán bị từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-COM-02 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-BUD-137 | BUD | Trường hệ thống | Tạo đối tượng với status do client tự gán bị từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-COM-06 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-BUD-138 | BUD | Trường hệ thống | Tạo đối tượng với budget_id do client tự gán bị từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-COM-03 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-BUD-139 | BUD | Trường hệ thống | Tạo đối tượng với spent_amount do client tự gán bị từ chối, không đổi dữ liệu | FR-BUD-01 | — | DC-COM-07 | NFR-SEC-06 | RSK-BUD-01, RSK-SEC-03 | P2 | I | SEC |
| COND-BUD-140 | BUD | Xác thực API | Không token bị từ chối | FR-BUD-07 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-BUD-141 | BUD | Xác thực API | Token không hợp lệ bị từ chối | FR-BUD-07 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-BUD-142 | BUD | Xác thực API | Token thu hồi bị từ chối | FR-BUD-07 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-BUD-143 | BUD | Chồng kỳ | Kích hoạt lại ngân sách INACTIVE có kỳ chồng lấn với ngân sách ACTIVE bị từ chối | FR-BUD-10 | BR-BUD-03 | DC-BUD-07 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-144 | BUD | Phân bổ tiết kiệm | Đóng góp vào mục tiêu tiết kiệm làm giảm phần phân bổ còn thiếu | FR-BUD-12 | BR-BUD-16 | — | — | RSK-BUD-02 | P2 | I,S | FUN |
| COND-BUD-145 | BUD | Phân bổ tiết kiệm | Giải phóng khoản đóng góp làm tăng phần phân bổ còn thiếu | FR-BUD-12 | BR-BUD-16 | — | — | RSK-BUD-02 | P2 | I,S | FUN |
| COND-BUD-146 | BUD | Phân bổ tiết kiệm | Thay đổi số tiền mục tiêu làm cập nhật phân bổ ngân sách | FR-BUD-12 | BR-BUD-16 | — | — | RSK-BUD-02 | P2 | I,S | FUN |
| COND-BUD-147 | BUD | Snapshot | Chạy lại lệnh tạo snapshot không sinh bản ghi trùng lặp | FR-BUD-12 | BR-BUD-18 | — | — | RSK-BUD-02 | P2 | I | FUN,REL |
| COND-BUD-148 | BUD | Phân quyền | Người dùng không được sửa ngân sách của người khác | FR-BUD-10 | — | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | SEC |
| COND-BUD-149 | BUD | Phân quyền | Người dùng không được ngừng ngân sách của người khác | FR-BUD-11 | — | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | SEC |
| COND-BUD-150 | BUD | Tra cứu | Ngân sách INACTIVE vẫn cho phép tra cứu thông tin tổng hợp lịch sử | FR-BUD-08, FR-BUD-11 | BR-BUD-14 | — | — | RSK-BUD-01, RSK-REL-01 | P1 | I,S | FUN |
| COND-BUD-151 | BUD | Sửa kỳ đã hết | Chấp nhận kỳ mới hợp lệ | FR-BUD-10 | BR-BUD-19 | DC-BUD-03, DC-BUD-04 | — | RSK-BUD-05 | P2 | I | FUN |
| COND-BUD-152 | BUD | Snapshot | Snapshot tương ứng kỳ mới; ngày tham chiếu kỳ quá khứ chưa chốt | FR-BUD-10, FR-BUD-12 | BR-BUD-20 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-153 | BUD | Snapshot | Kỳ mở lại tính động và chốt lại đúng phân bổ | FR-BUD-12 | BR-BUD-20 | — | — | RSK-BUD-02 | P2 | I | FUN |
| COND-BUD-154 | BUD | Toàn vẹn | Sửa kỳ không đổi giao dịch, số dư, tiền tiết kiệm thực tế | FR-BUD-10 | BR-BUD-21 | — | NFR-REL-02 | RSK-REL-01 | P2 | I | FUN,REL |
| COND-BUD-155 | BUD | Kiểm tra bổ sung | còn khả dụng 100, 3 ngày — daily 33.33 | FR-BUD-13 | BR-BUD-12 | — | — | — | P2 | U | FUN |
| COND-BUD-156 | BUD | Kiểm tra bổ sung | name 101 ký tự — 422; errors.name | FR-BUD-10 | BR-BUD-01 | DC-BUD-01 | — | — | P2 | I | FUN |
| COND-BUD-157 | BUD | Kiểm tra bổ sung | limit 10000000000000 — 422; errors.limit_amount | FR-BUD-10 | BR-BUD-01 | DC-BUD-02 | — | — | P2 | I | FUN |
| COND-BUD-158 | BUD | Kiểm tra bổ sung | end trước start hiện tại — 422; errors.end_date | FR-BUD-10 | BR-BUD-02 | DC-BUD-04 | — | — | P2 | I | FUN |
| COND-BUD-159 | BUD | Kiểm tra bổ sung | start 20/12, end 10/12 — 422 | FR-BUD-10 | BR-BUD-02 | DC-BUD-04 | — | — | P2 | I | FUN |
| COND-BUD-160 | BUD | Kiểm tra bổ sung | G1 của B — allocation 0 | FR-BUD-12 | — | — | — | — | P2 | I | FUN |
| COND-BUD-161 | BUD | Kiểm tra bổ sung | budget 21–31/12 — allocation 0 | FR-BUD-12 | BR-BUD-10 | — | — | — | P2 | I | FUN |
| COND-BUD-162 | BUD | Khảo sát hành vi | budget hết kỳ thiếu snapshot; thay đổi goal — Characterization: ghi allocation trước/sau, snapshot DB; chưa có oracle | FR-BUD-12 | BR-BUD-18 | — | — | — | P2 | I | FUN |
| COND-BUD-163 | BUD | Khảo sát hành vi | rút ngắn kỳ đã chốt — Characterization: ghi kỳ và snapshot trước/sau | FR-BUD-10, FR-BUD-12 | — | — | — | — | P2 | I | FUN |
| COND-BUD-164 | BUD | Khảo sát hành vi | kéo dài kỳ đã chốt sang hiện tại — Characterization: ghi kỳ, historical flag, snapshot trước/sau | FR-BUD-10, FR-BUD-12 | BR-BUD-20 | — | — | — | P2 | I | FUN |
| COND-BUD-165 | BUD | Kiểm tra bổ sung | lọc ACTIVE rồi INACTIVE — 200; đúng trạng thái | FR-BUD-07 | — | — | — | — | P2 | I | FUN |
| COND-BUD-166 | BUD | Kiểm tra bổ sung | lọc 15–25/12; budget 01–20 và 01–10 — 200; chỉ 01–20 | FR-BUD-07 | — | — | — | — | P2 | I | FUN |
| COND-BUD-167 | BUD | Kiểm tra bổ sung | sort limit_amount asc; 100,2,10 — 200; 2,10,100 | FR-BUD-07 | — | — | — | — | P2 | I | FUN |
| COND-BUD-168 | BUD | Khảo sát hành vi | start 2026-12-01, end 12/31/2026 — Characterization: ghi HTTP, validation, ngày lưu | FR-BUD-01 | — | — | — | — | P2 | I | FUN |
| COND-BUD-169 | BUD | Khảo sát hành vi | end 12/31/2026 — Characterization: ghi HTTP, ngày lưu, overlap | FR-BUD-10 | — | — | — | — | P2 | I | FUN |
| COND-BUD-170 | BUD | Kiểm tra bổ sung | limit 9999999999999.99; hai chi 6000000000000 từ hai nguồn đủ tiền; 10 ngày — spent 12000000000000; remaining -2000000000000.01; usage 120.00; EXCEEDED; daily -200000000000.00 | FR-BUD-06, FR-BUD-13 | BR-BUD-12 | — | — | — | P2 | I | FUN |
| COND-BUD-171 | BUD | Kiểm tra bổ sung | kỳ 01–30/11, goal 3 triệu đến 30/12; xóa snapshot sau hết kỳ — Phân bổ ngay trước/sau PATCH bằng nhau; snapshot được chốt; ghi sai lệch so với 1,5 triệu ban đầu | FR-BUD-12 | BR-BUD-18 | — | — | — | P2 | I | FUN |

### SAV

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-SAV-001 | SAV | Kiểm tra Tên mục tiêu | Tên mục tiêu: 1 ký tự — chấp nhận | FR-SAV-01 | — | DC-SAV-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-002 | SAV | Kiểm tra Tên mục tiêu | Tên mục tiêu: 100 ký tự — chấp nhận | FR-SAV-01 | — | DC-SAV-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-003 | SAV | Kiểm tra Tên mục tiêu | Tên mục tiêu: thiếu — từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-SAV-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-004 | SAV | Kiểm tra Tên mục tiêu | Tên mục tiêu: rỗng — từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-SAV-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-005 | SAV | Kiểm tra Tên mục tiêu | Tên mục tiêu: 101 ký tự — từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-SAV-01 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-006 | SAV | Kiểm tra Số tiền mục tiêu | Số tiền mục tiêu: 0.01 — chấp nhận | FR-SAV-01 | BR-SAV-01 | DC-SAV-02 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-007 | SAV | Kiểm tra Số tiền mục tiêu | Số tiền mục tiêu: 9999999999999.99 — chấp nhận | FR-SAV-01 | BR-SAV-01 | DC-SAV-02 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-008 | SAV | Kiểm tra Số tiền mục tiêu | Số tiền mục tiêu: 0 — từ chối, không đổi dữ liệu | FR-SAV-01 | BR-SAV-01 | DC-SAV-02 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-009 | SAV | Kiểm tra Số tiền mục tiêu | Số tiền mục tiêu: -1 — từ chối, không đổi dữ liệu | FR-SAV-01 | BR-SAV-01 | DC-SAV-02 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-010 | SAV | Kiểm tra Số tiền mục tiêu | Số tiền mục tiêu: 0.001 — từ chối, không đổi dữ liệu | FR-SAV-01 | BR-SAV-01 | DC-SAV-02 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-011 | SAV | Kiểm tra Số tiền mục tiêu | Số tiền mục tiêu: 10000000000000 — từ chối, không đổi dữ liệu | FR-SAV-01 | BR-SAV-01 | DC-SAV-02 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-012 | SAV | Kiểm tra Số tiền mục tiêu | Số tiền mục tiêu: thiếu — từ chối, không đổi dữ liệu | FR-SAV-01 | BR-SAV-01 | DC-SAV-02 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-013 | SAV | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: ngày hợp lệ — chấp nhận | FR-SAV-01 | — | DC-SAV-03 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-014 | SAV | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: thiếu — từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-SAV-03 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-015 | SAV | Kiểm tra Ngày bắt đầu | Ngày bắt đầu: sai định dạng — từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-SAV-03 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-016 | SAV | Kiểm tra Hạn mục tiêu | Hạn mục tiêu: bỏ trống — chấp nhận | FR-SAV-01 | BR-SAV-02 | DC-SAV-04 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-017 | SAV | Kiểm tra Hạn mục tiêu | Hạn mục tiêu: bằng ngày bắt đầu — chấp nhận | FR-SAV-01 | BR-SAV-02 | DC-SAV-04 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-018 | SAV | Kiểm tra Hạn mục tiêu | Hạn mục tiêu: sau ngày bắt đầu — chấp nhận | FR-SAV-01 | BR-SAV-02 | DC-SAV-04 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-019 | SAV | Kiểm tra Hạn mục tiêu | Hạn mục tiêu: trước ngày bắt đầu — từ chối, không đổi dữ liệu | FR-SAV-01 | BR-SAV-02 | DC-SAV-04 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-020 | SAV | Kiểm tra Hạn mục tiêu | Hạn mục tiêu: sai định dạng — từ chối, không đổi dữ liệu | FR-SAV-01 | BR-SAV-02 | DC-SAV-04 | — | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-021 | SAV | Kiểm tra Mô tả | Mô tả: bỏ trống — chấp nhận | FR-SAV-01 | — | DC-SAV-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-022 | SAV | Kiểm tra Mô tả | Mô tả: chuỗi — chấp nhận | FR-SAV-01 | — | DC-SAV-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-023 | SAV | Kiểm tra Mô tả | Mô tả: số — từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-SAV-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-024 | SAV | Kiểm tra Mô tả | Mô tả: mảng — từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-SAV-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-025 | SAV | Kiểm tra Nguồn đóng góp | Nguồn đóng góp: hợp lệ — chấp nhận | FR-SAV-02 | BR-SAV-06 | DC-SAV-06 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-026 | SAV | Kiểm tra Nguồn đóng góp | Nguồn đóng góp: thiếu — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-06 | DC-SAV-06 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-027 | SAV | Kiểm tra Nguồn đóng góp | Nguồn đóng góp: 0 — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-06 | DC-SAV-06 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-028 | SAV | Kiểm tra Nguồn đóng góp | Nguồn đóng góp: khác chủ — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-06 | DC-SAV-06 | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-SAV-029 | SAV | Kiểm tra Nguồn đóng góp | Nguồn đóng góp: ngừng hoạt động — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-06 | DC-SAV-06 | — | RSK-ACC-03 | P2 | I | FUN |
| COND-SAV-030 | SAV | Kiểm tra Số tiền đóng góp | Số tiền đóng góp: 0.01 — chấp nhận | FR-SAV-02 | BR-SAV-04 | DC-SAV-07 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-031 | SAV | Kiểm tra Số tiền đóng góp | Số tiền đóng góp: 9999999999999.99 — chấp nhận | FR-SAV-02 | BR-SAV-04 | DC-SAV-07 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-032 | SAV | Kiểm tra Số tiền đóng góp | Số tiền đóng góp: thiếu — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-04 | DC-SAV-07 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-033 | SAV | Kiểm tra Số tiền đóng góp | Số tiền đóng góp: 0 — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-04 | DC-SAV-07 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-034 | SAV | Kiểm tra Số tiền đóng góp | Số tiền đóng góp: -1 — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-04 | DC-SAV-07 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-035 | SAV | Kiểm tra Số tiền đóng góp | Số tiền đóng góp: 0.001 — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-04 | DC-SAV-07 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-036 | SAV | Kiểm tra Số tiền đóng góp | Số tiền đóng góp: 10000000000000 — từ chối, không đổi dữ liệu | FR-SAV-02 | BR-SAV-04 | DC-SAV-07 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-037 | SAV | Đóng góp | Đóng góp bằng khả dụng | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-038 | SAV | Đóng góp | Vượt khả dụng 0.01 bị từ chối | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-039 | SAV | Đóng góp | Đóng góp bằng phần còn thiếu | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-040 | SAV | Đóng góp | Vượt mục tiêu 0.01 bị từ chối | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-041 | SAV | Đóng góp | Đóng góp vào mục tiêu hoàn thành bị từ chối | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-042 | SAV | Đóng góp | Đóng góp vào mục tiêu hủy bị từ chối | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-043 | SAV | Đóng góp | Đóng góp giảm khả dụng không giảm số dư | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-044 | SAV | Đóng góp | Đủ tiền vẫn đang thực hiện | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-045 | SAV | Đóng góp | Đóng góp đồng thời không vượt giới hạn | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01, RSK-REL-04 | P1 | I | FUN,REL |
| COND-SAV-046 | SAV | Kiểm tra Ngày tích lũy | Ngày tích lũy: bỏ trống — chấp nhận | FR-SAV-02, FR-SAV-03 | BR-SAV-30 | DC-SAV-08 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-047 | SAV | Kiểm tra Ngày tích lũy | Ngày tích lũy: ngày hợp lệ — chấp nhận | FR-SAV-02, FR-SAV-03 | BR-SAV-30 | DC-SAV-08 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-048 | SAV | Kiểm tra Ngày tích lũy | Ngày tích lũy: sai định dạng — từ chối, không đổi dữ liệu | FR-SAV-02, FR-SAV-03 | BR-SAV-30 | DC-SAV-08 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-049 | SAV | Kiểm tra Ghi chú tích lũy | Ghi chú tích lũy: bỏ trống — chấp nhận | FR-SAV-02, FR-SAV-03 | — | DC-SAV-09 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-050 | SAV | Kiểm tra Ghi chú tích lũy | Ghi chú tích lũy: chuỗi — chấp nhận | FR-SAV-02, FR-SAV-03 | — | DC-SAV-09 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-051 | SAV | Kiểm tra Ghi chú tích lũy | Ghi chú tích lũy: số — từ chối, không đổi dữ liệu | FR-SAV-02, FR-SAV-03 | — | DC-SAV-09 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-052 | SAV | Kiểm tra Ghi chú tích lũy | Ghi chú tích lũy: mảng — từ chối, không đổi dữ liệu | FR-SAV-02, FR-SAV-03 | — | DC-SAV-09 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-053 | SAV | Thời điểm tích lũy | Không nhập ngày dùng ngày nghiệp vụ | FR-SAV-02, FR-SAV-03 | BR-SAV-30, BR-SAV-32 | DC-SAV-08 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-054 | SAV | Thời điểm tích lũy | Đóng góp ngày tương lai có hiệu lực ngay | FR-SAV-02, FR-SAV-03 | BR-SAV-30, BR-SAV-32 | DC-SAV-08 | — | RSK-SAV-01 | P1 | I | FUN |
| COND-SAV-055 | SAV | Thời điểm tích lũy | Giải phóng ngày tương lai có hiệu lực ngay | FR-SAV-02, FR-SAV-03 | BR-SAV-30, BR-SAV-32 | DC-SAV-08 | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-056 | SAV | Kiểm tra Số tiền giải phóng | Số tiền giải phóng: 0.01 — chấp nhận | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-057 | SAV | Kiểm tra Số tiền giải phóng | Số tiền giải phóng: 9999999999999.99 — chấp nhận | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-058 | SAV | Kiểm tra Số tiền giải phóng | Số tiền giải phóng: thiếu — từ chối, không đổi dữ liệu | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-059 | SAV | Kiểm tra Số tiền giải phóng | Số tiền giải phóng: 0 — từ chối, không đổi dữ liệu | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-060 | SAV | Kiểm tra Số tiền giải phóng | Số tiền giải phóng: -1 — từ chối, không đổi dữ liệu | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-061 | SAV | Kiểm tra Số tiền giải phóng | Số tiền giải phóng: 0.001 — từ chối, không đổi dữ liệu | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-062 | SAV | Kiểm tra Số tiền giải phóng | Số tiền giải phóng: 10000000000000 — từ chối, không đổi dữ liệu | FR-SAV-03 | BR-SAV-11 | DC-SAV-10 | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-063 | SAV | Giải phóng | Giải phóng một phần khoản gốc | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-064 | SAV | Giải phóng | Giải phóng đúng phần còn lại | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-065 | SAV | Giải phóng | Giải phóng vượt phần còn lại 0.01 bị từ chối | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-066 | SAV | Giải phóng | Giải phóng nhiều lần tổng bằng khoản gốc | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-067 | SAV | Giải phóng | Giải phóng nhiều lần tổng vượt khoản gốc bị từ chối | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-068 | SAV | Giải phóng | Không thay nguồn giải phóng | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-069 | SAV | Giải phóng | Giải phóng mục tiêu hoàn thành bị từ chối | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-070 | SAV | Giải phóng | Giải phóng mục tiêu hủy bị từ chối | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-071 | SAV | Giải phóng | Giải phóng tăng khả dụng không tạo thu nhập | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-072 | SAV | Giải phóng | Giữ nguyên khoản đóng góp gốc | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-073 | SAV | Giải phóng | Giải phóng đồng thời không vượt khoản gốc | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02, RSK-REL-04 | P1 | I | FUN,REL |
| COND-SAV-074 | SAV | Lịch sử | Hiển thị khoản đóng góp gốc | FR-SAV-04 | BR-SAV-31 | — | — | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-075 | SAV | Lịch sử | Hiển thị từng khoản giải phóng liên kết đúng khoản gốc | FR-SAV-04 | BR-SAV-31 | — | — | RSK-SAV-02 | P1 | I,S | FUN |
| COND-SAV-076 | SAV | Lịch sử | Không đọc lịch sử mục tiêu người khác | FR-SAV-04 | BR-SAV-31 | — | — | RSK-SEC-01 | P1 | I,S | FUN,SEC |
| COND-SAV-077 | SAV | Tiến độ | Chưa đóng góp thì tích lũy 0 | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03 | P2 | I,S | FUN |
| COND-SAV-078 | SAV | Tiến độ | Tích lũy bằng đóng góp trừ giải phóng | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03 | P2 | I,S | FUN |
| COND-SAV-079 | SAV | Tiến độ | Thiếu bằng mục tiêu trừ tích lũy | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03 | P2 | U,I,S | FUN |
| COND-SAV-080 | SAV | Tiến độ | Tỷ lệ cắt phần dư hai chữ số | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03 | P2 | U,I,S | FUN |
| COND-SAV-081 | SAV | Tiến độ | Hoàn thành có saved_amount và remaining_amount bằng 0, tiến độ 100% | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03, RSK-SAV-05 | P1 | U,I,S | FUN |
| COND-SAV-082 | SAV | Tiến độ | Không tự gán saved_amount | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-01, RSK-SEC-03 | P1 | I | FUN |
| COND-SAV-083 | SAV | Tra cứu | Danh sách đúng chủ | FR-SAV-06, FR-SAV-07 | BR-SAV-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I,S | FUN,SEC |
| COND-SAV-084 | SAV | Tra cứu | Chi tiết đúng mục tiêu | FR-SAV-06, FR-SAV-07 | BR-SAV-03 | — | NFR-SEC-02 | RSK-SAV-03 | P2 | I,S | FUN |
| COND-SAV-085 | SAV | Tra cứu | Không đọc mục tiêu người khác | FR-SAV-06, FR-SAV-07 | BR-SAV-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-SAV-086 | SAV | Sửa mục tiêu | Sửa mục tiêu đang thực hiện | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-SAV-087 | SAV | Sửa mục tiêu | Tăng số tiền mục tiêu | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-SAV-088 | SAV | Sửa mục tiêu | Giảm mục tiêu bằng tích lũy | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-SAV-089 | SAV | Sửa mục tiêu | Giảm dưới tích lũy bị từ chối | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-090 | SAV | Sửa mục tiêu | Không sửa mục tiêu hoàn thành | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-091 | SAV | Sửa mục tiêu | Không sửa mục tiêu hủy | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-06 | P1 | I,S | FUN |
| COND-SAV-092 | SAV | Hủy mục tiêu | Hủy đang thực hiện giải phóng toàn bộ | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06 | P1 | I,S | FUN |
| COND-SAV-093 | SAV | Hủy mục tiêu | Hủy nhiều nguồn giải phóng đúng từng nguồn | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06 | P1 | I,S | FUN |
| COND-SAV-094 | SAV | Hủy mục tiêu | Hủy lại không giải phóng trùng | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06, RSK-REL-01 | P1 | I,S | FUN,REL |
| COND-SAV-095 | SAV | Hủy mục tiêu | Không hủy mục tiêu hoàn thành | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06 | P1 | I,S | FUN |
| COND-SAV-096 | SAV | Hủy mục tiêu | Hủy không tạo thu nhập | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06 | P1 | I,S | FUN |
| COND-SAV-097 | SAV | Mức tiết kiệm mỗi ngày | Tính phần thiếu chia số ngày từ max(hôm nay, ngày bắt đầu mục tiêu) đến hạn, tính cả hai đầu | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | I,S | FUN |
| COND-SAV-098 | SAV | Mức tiết kiệm mỗi ngày | Hạn hôm nay tính một ngày | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | I,S | FUN |
| COND-SAV-099 | SAV | Mức tiết kiệm mỗi ngày | Không deadline trả null | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | U,I | FUN |
| COND-SAV-100 | SAV | Mức tiết kiệm mỗi ngày | Quá hạn trả null | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | U,I | FUN |
| COND-SAV-101 | SAV | Mức tiết kiệm mỗi ngày | Đã kết thúc trả null | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | U,I | FUN |
| COND-SAV-102 | SAV | Mức tiết kiệm mỗi ngày | Làm tròn lên hai chữ số | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | I | FUN |
| COND-SAV-103 | SAV | Khả thi | Đạt mục tiêu ưu tiên TARGET_REACHED | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | U,I,S | FUN |
| COND-SAV-104 | SAV | Khả thi | Chưa đủ và quá hạn OVERDUE | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | U,I,S | FUN |
| COND-SAV-105 | SAV | Khả thi | Phân bổ vượt hạn mức NOT_FEASIBLE | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-SAV-106 | SAV | Khả thi | Ngân sách khả dụng còn lại âm thì đánh giá AT_RISK nếu không có điều kiện NOT_FEASIBLE | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-SAV-107 | SAV | Khả thi | Phân bổ bằng hạn mức và ngân sách khả dụng còn lại bằng 0 thì không đánh giá NOT_FEASIBLE hoặc AT_RISK chỉ vì hai giá trị này | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-SAV-108 | SAV | Khả thi | Nhiều ngân sách ưu tiên NOT_FEASIBLE | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I | FUN |
| COND-SAV-109 | SAV | Khả thi | Nhiều ngân sách ưu tiên AT_RISK nếu không có NOT_FEASIBLE | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I | FUN |
| COND-SAV-110 | SAV | Khả thi | Không ngân sách không suy diễn khả thi dòng tiền | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I | FUN |
| COND-SAV-111 | SAV | Khả thi | Đánh giá có xét thu nhập dự kiến | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I | FUN |
| COND-SAV-112 | SAV | Khả thi | Đánh giá có xét chi phí định kỳ | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I | FUN |
| COND-SAV-113 | SAV | Khả thi | Cảnh báo quá hạn | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-SAV-114 | SAV | Khả thi | Cảnh báo không khả thi | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-SAV-115 | SAV | Khả thi | Cảnh báo rủi ro | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-SAV-116 | SAV | Đề xuất | Đề xuất phù hợp trạng thái | FR-SAV-13 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-07 | P2 | I,S | FUN |
| COND-SAV-117 | SAV | Đề xuất | Đề xuất điều chỉnh hạn hoặc mục tiêu | FR-SAV-13 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-07 | P2 | I,S | FUN |
| COND-SAV-118 | SAV | Đề xuất | Ưu tiên giảm WANT trước ESSENTIAL | FR-SAV-13 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-07 | P2 | I,S | FUN |
| COND-SAV-119 | SAV | Hoàn thành | Chưa đủ tiền bị từ chối | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-120 | SAV | Hoàn thành | Đủ tiền xác nhận hoàn thành | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-121 | SAV | Hoàn thành | Thiếu mảng expenses bị từ chối | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-122 | SAV | Hoàn thành | Mảng expenses rỗng bị từ chối | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-123 | SAV | Hoàn thành | Một khoản chi hợp lệ | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-124 | SAV | Hoàn thành | Nhiều khoản chi hợp lệ | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-125 | SAV | Hoàn thành | Chi đúng bằng tích lũy | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-126 | SAV | Hoàn thành | Chi ít hơn tích lũy giải phóng dư | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-127 | SAV | Hoàn thành | Tổng chi cùng nguồn vượt dành riêng bị từ chối | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-128 | SAV | Hoàn thành | Chi nhiều nguồn đúng từng nguồn | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN |
| COND-SAV-129 | SAV | Hoàn thành | Xác nhận lại không tạo trùng | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN,REL |
| COND-SAV-130 | SAV | Hoàn thành | Xác nhận đồng thời không tạo trùng | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05, RSK-REL-04 | P1 | I | FUN,REL |
| COND-SAV-131 | SAV | Hoàn thành | Lỗi một khoản chi rollback toàn bộ | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05, RSK-REL-01 | P1 | I | FUN,REL |
| COND-SAV-132 | SAV | Hoàn thành | Lỗi giải phóng rollback toàn bộ | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05, RSK-REL-01 | P1 | I | FUN,REL |
| COND-SAV-133 | SAV | Kiểm tra Nguồn chi hoàn thành | Nguồn chi hoàn thành: hợp lệ — chấp nhận | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-134 | SAV | Kiểm tra Nguồn chi hoàn thành | Nguồn chi hoàn thành: thiếu — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-135 | SAV | Kiểm tra Nguồn chi hoàn thành | Nguồn chi hoàn thành: 0 — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-136 | SAV | Kiểm tra Nguồn chi hoàn thành | Nguồn chi hoàn thành: khác chủ — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-14 | — | RSK-SAV-05, RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-SAV-137 | SAV | Kiểm tra Danh mục chi hoàn thành | Danh mục chi hoàn thành: danh mục chi hợp lệ — chấp nhận | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-138 | SAV | Kiểm tra Danh mục chi hoàn thành | Danh mục chi hoàn thành: thiếu — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-139 | SAV | Kiểm tra Danh mục chi hoàn thành | Danh mục chi hoàn thành: 0 — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-140 | SAV | Kiểm tra Danh mục chi hoàn thành | Danh mục chi hoàn thành: khác chủ — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05, RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-SAV-141 | SAV | Kiểm tra Danh mục chi hoàn thành | Danh mục chi hoàn thành: sai loại — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-15 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-142 | SAV | Kiểm tra Số tiền chi hoàn thành | Số tiền chi hoàn thành: 0.01 — chấp nhận | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-143 | SAV | Kiểm tra Số tiền chi hoàn thành | Số tiền chi hoàn thành: 9999999999999.99 — chấp nhận | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-144 | SAV | Kiểm tra Số tiền chi hoàn thành | Số tiền chi hoàn thành: thiếu — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-145 | SAV | Kiểm tra Số tiền chi hoàn thành | Số tiền chi hoàn thành: 0 — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-146 | SAV | Kiểm tra Số tiền chi hoàn thành | Số tiền chi hoàn thành: -1 — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-147 | SAV | Kiểm tra Số tiền chi hoàn thành | Số tiền chi hoàn thành: 0.001 — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-148 | SAV | Kiểm tra Số tiền chi hoàn thành | Số tiền chi hoàn thành: 10000000000000 — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-16 | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-149 | SAV | Kiểm tra Ngày chi hoàn thành | Ngày chi hoàn thành: bỏ trống — chấp nhận | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-150 | SAV | Kiểm tra Ngày chi hoàn thành | Ngày chi hoàn thành: ngày hợp lệ — chấp nhận | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-151 | SAV | Kiểm tra Ngày chi hoàn thành | Ngày chi hoàn thành: sai định dạng — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-17 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-152 | SAV | Kiểm tra Ghi chú chi hoàn thành | Ghi chú chi hoàn thành: bỏ trống — chấp nhận | FR-SAV-14 | — | DC-SAV-18 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-153 | SAV | Kiểm tra Ghi chú chi hoàn thành | Ghi chú chi hoàn thành: chuỗi — chấp nhận | FR-SAV-14 | — | DC-SAV-18 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-154 | SAV | Kiểm tra Ghi chú chi hoàn thành | Ghi chú chi hoàn thành: số — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-18 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-155 | SAV | Kiểm tra Ghi chú chi hoàn thành | Ghi chú chi hoàn thành: mảng — từ chối, không đổi dữ liệu | FR-SAV-14 | — | DC-SAV-18 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-156 | SAV | Kiểm tra page | page: bỏ trống — chấp nhận | FR-SAV-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-157 | SAV | Kiểm tra page | page: 1 — chấp nhận | FR-SAV-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-158 | SAV | Kiểm tra page | page: 0 — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-159 | SAV | Kiểm tra page | page: -1 — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-160 | SAV | Kiểm tra page | page: 1.5 — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-161 | SAV | Kiểm tra page | page: abc — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-04 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-162 | SAV | Kiểm tra per_page | per_page: bỏ trống — chấp nhận | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-163 | SAV | Kiểm tra per_page | per_page: 1 — chấp nhận | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-164 | SAV | Kiểm tra per_page | per_page: 50 — chấp nhận | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-165 | SAV | Kiểm tra per_page | per_page: 100 — chấp nhận | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-166 | SAV | Kiểm tra per_page | per_page: 0 — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-167 | SAV | Kiểm tra per_page | per_page: -1 — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-168 | SAV | Kiểm tra per_page | per_page: 101 — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-169 | SAV | Kiểm tra per_page | per_page: 1.5 — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-170 | SAV | Kiểm tra per_page | per_page: abc — từ chối, không đổi dữ liệu | FR-SAV-06 | — | DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-171 | SAV | Phân trang | Trang kế tiếp không trùng bản ghi | FR-SAV-06 | — | DC-COM-04, DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-172 | SAV | Phân trang | Trang vượt cuối không trả bản ghi sai | FR-SAV-06 | — | DC-COM-04, DC-COM-05 | — | RSK-SEC-03 | P2 | I | FUN |
| COND-SAV-173 | SAV | Trường hệ thống | Tạo đối tượng với user_id do client tự gán bị từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-COM-02 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-SAV-174 | SAV | Trường hệ thống | Tạo đối tượng với status do client tự gán bị từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-COM-06 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-SAV-175 | SAV | Trường hệ thống | Tạo đối tượng với goal_id do client tự gán bị từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-COM-03 | NFR-SEC-06 | RSK-SEC-03 | P2 | I | SEC |
| COND-SAV-176 | SAV | Trường hệ thống | Tạo đối tượng với saved_amount do client tự gán bị từ chối, không đổi dữ liệu | FR-SAV-01 | — | DC-COM-07 | NFR-SEC-06 | RSK-SAV-01, RSK-SEC-03 | P1 | I | SEC |
| COND-SAV-177 | SAV | Trường hệ thống | Tự gán entry_type khi đóng góp bị từ chối | FR-SAV-02 | — | DC-COM-07 | — | RSK-SAV-01, RSK-SEC-03 | P1 | I | FUN |
| COND-SAV-178 | SAV | Trường hệ thống | Tự gán source_contribution_id khi đóng góp bị từ chối | FR-SAV-02 | — | DC-COM-07 | — | RSK-SAV-01, RSK-SEC-03 | P1 | I | FUN |
| COND-SAV-179 | SAV | Trường hệ thống | Tự gán goal_id trong body đóng góp bị từ chối | FR-SAV-02 | — | DC-COM-07 | — | RSK-SAV-01, RSK-SEC-03 | P1 | I | FUN |
| COND-SAV-180 | SAV | Xác thực API | Không token bị từ chối | FR-SAV-06 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-SAV-181 | SAV | Xác thực API | Token không hợp lệ bị từ chối | FR-SAV-06 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-SAV-182 | SAV | Xác thực API | Token thu hồi bị từ chối | FR-SAV-06 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-SAV-183 | SAV | Thiếu hụt | Chi tiêu hợp lệ gây thiếu hụt nhưng không giảm đóng góp | FR-SAV-02, FR-ACC-04 | BR-SAV-33 | — | — | RSK-SAV-01 | P1 | I,S | FUN |
| COND-SAV-184 | SAV | Thiếu hụt | Khả dụng âm được giữ nguyên và tính đúng thiếu hụt | FR-ACC-04, FR-SAV-02 | BR-SAV-33 | — | — | RSK-ACC-01, RSK-SAV-01 | P1 | U,I,S | FUN |
| COND-SAV-185 | SAV | Khả thi | Tạo mục tiêu không khả thi vẫn thành công | FR-SAV-01 | BR-SAV-34 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-SAV-186 | SAV | Khả thi | Cập nhật mục tiêu không khả thi vẫn thành công nếu hợp lệ | FR-SAV-08 | BR-SAV-34 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-SAV-187 | SAV | Hoàn thành | Xác nhận lại với payload hợp lệ khác trả về giao dịch cũ | FR-SAV-14 | BR-SAV-27 | — | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-188 | SAV | Giải phóng | Giải phóng từ bản ghi RELEASE bị từ chối | FR-SAV-03 | BR-SAV-35 | — | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-189 | SAV | Giải phóng | Giải phóng khoản đóng góp thuộc mục tiêu khác bị từ chối | FR-SAV-03 | BR-SAV-35 | — | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-190 | SAV | Phân bổ | Mục tiêu đã hủy hoặc hoàn thành không còn phân bổ kế hoạch tương lai | FR-SAV-11, FR-BUD-12 | BR-SAV-19, BR-BUD-16 | — | — | RSK-BUD-02, RSK-SAV-05, RSK-SAV-06 | P1 | I | FUN |
| COND-SAV-191 | SAV | Lịch sử | Lịch sử sắp xếp theo ngày rồi contribution_id | FR-SAV-04 | BR-SAV-31 | — | — | RSK-SAV-02 | P1 | I | FUN |
| COND-SAV-192 | SAV | Hoàn thành | Hoàn thành mục tiêu đã hủy bị từ chối | FR-SAV-14 | BR-SAV-21 | — | — | RSK-SAV-05 | P1 | I | FUN |
| COND-SAV-193 | SAV | Hoàn thành | Hoàn thành với chi tương lai hợp lệ: trạng thái COMPLETED, giải phóng toàn bộ tiền dành riêng ngay, số dư hiện tại chưa giảm và giảm đúng khi đến thời điểm chi | FR-SAV-14 | BR-SAV-23, BR-TXN-14, BR-TXN-25 | — | NFR-REL-07 | RSK-SAV-05 | P1 | I,S | FUN,REL |
| COND-SAV-194 | SAV | Mức tiết kiệm mỗi ngày | Mục tiêu bắt đầu trong tương lai: số ngày tính từ ngày bắt đầu đến hạn, không tính các ngày trước ngày bắt đầu | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | I,S | FUN |

### RPT

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-RPT-001 | RPT | Tổng quan | Tổng số dư nguồn ACTIVE | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | I,S | FUN |
| COND-RPT-002 | RPT | Tổng quan | Tổng dành riêng đúng nguồn ACTIVE | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | I,S | FUN |
| COND-RPT-003 | RPT | Tổng quan | Tổng khả dụng bằng số dư trừ dành riêng | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | I,S | FUN |
| COND-RPT-004 | RPT | Tổng quan | Đổi kỳ không đổi snapshot hiện tại | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | I,S | FUN |
| COND-RPT-005 | RPT | Tổng quan | Không có nguồn phù hợp trả 0 | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | I,S | FUN |
| COND-RPT-006 | RPT | Thu chi thực tế | Thu trong kỳ được cộng | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-007 | RPT | Thu chi thực tế | Chi trong kỳ được cộng | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-008 | RPT | Thu chi thực tế | Thu ngoài kỳ bị loại | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-009 | RPT | Thu chi thực tế | Chi ngoài kỳ bị loại | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-010 | RPT | Thu chi thực tế | Loại giao dịch hủy khỏi tổng hợp thu chi thực tế | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-011 | RPT | Thu chi thực tế | Loại giao dịch tương lai khỏi tổng hợp thu chi thực tế | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-012 | RPT | Thu chi thực tế | Chuyển nội bộ bị loại | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-013 | RPT | Thu chi thực tế | Giao dịch nguồn ngừng vẫn được tính | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-014 | RPT | Thu chi thực tế | Giao dịch danh mục ngừng vẫn được tính | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-015 | RPT | Thu chi thực tế | Dữ liệu người khác bị loại | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-SEC-01 | P1 | I | FUN,SEC |
| COND-RPT-016 | RPT | Thu chi thực tế | Dòng tiền thuần dương | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-017 | RPT | Thu chi thực tế | Dòng tiền thuần âm | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-018 | RPT | Thu chi thực tế | Dòng tiền thuần bằng 0 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-019 | RPT | Biểu đồ | Kỳ ngày tổng hợp theo ngày | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-020 | RPT | Biểu đồ | Kỳ tuần tổng hợp theo ngày | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-021 | RPT | Biểu đồ | Kỳ tháng tổng hợp theo ngày | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-022 | RPT | Biểu đồ | Kỳ năm tổng hợp theo tháng | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-023 | RPT | Biểu đồ | Ngày không giao dịch có điểm 0 | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-024 | RPT | Biểu đồ | Kỳ rỗng có chuỗi 0 | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-025 | RPT | Cơ cấu danh mục | Chỉ có giao dịch cha | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I,S | FUN |
| COND-RPT-026 | RPT | Cơ cấu danh mục | Chỉ có giao dịch con | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I,S | FUN |
| COND-RPT-027 | RPT | Cơ cấu danh mục | Có cả cha và con không cộng trùng | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I,S | FUN |
| COND-RPT-028 | RPT | Cơ cấu danh mục | Nhiều con cùng cha | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I,S | FUN |
| COND-RPT-029 | RPT | Cơ cấu danh mục | Tách giá trị trực tiếp và tổng hợp | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I,S | FUN |
| COND-RPT-030 | RPT | Cơ cấu danh mục | Tỷ trọng cắt phần dư hai chữ số | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I,S | FUN |
| COND-RPT-031 | RPT | Cơ cấu danh mục | Tổng bằng 0 trả tỷ trọng 0 | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I,S | FUN |
| COND-RPT-032 | RPT | Cơ cấu danh mục | API thống kê thu nhập | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-033 | RPT | Cơ cấu danh mục | API thống kê chi tiêu | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-034 | RPT | Kỳ báo cáo | Ngày theo múi giờ nghiệp vụ | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-035 | RPT | Kỳ báo cáo | Tuần thứ Hai đến Chủ nhật | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-036 | RPT | Kỳ báo cáo | Tháng 28 ngày | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-037 | RPT | Kỳ báo cáo | Tháng nhuận 29 ngày | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-038 | RPT | Kỳ báo cáo | Tháng 30 ngày | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-039 | RPT | Kỳ báo cáo | Tháng 31 ngày | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-040 | RPT | Kỳ báo cáo | Năm qua ranh giới tháng 12 | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-041 | RPT | Kỳ báo cáo | Giao dịch đúng đầu kỳ | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-042 | RPT | Kỳ báo cáo | Giao dịch đúng cuối kỳ | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-043 | RPT | Kỳ báo cáo | Không nhập ngày bắt đầu mặc định đầu tháng | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-044 | RPT | Kỳ báo cáo | Không nhập ngày kết thúc mặc định hôm nay | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-045 | RPT | Kỳ báo cáo | Ngày kết thúc trước bắt đầu bị từ chối | FR-RPT-08 | BR-RPT-12 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-046 | RPT | Kiểm tra group_by | group_by: day — chấp nhận | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-047 | RPT | Kiểm tra group_by | group_by: month — chấp nhận | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-048 | RPT | Kiểm tra group_by | group_by: year — chấp nhận | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-049 | RPT | Kiểm tra group_by | Không truyền group_by sử dụng mặc định day | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-050 | RPT | Kiểm tra group_by | group_by: ngoài enum — từ chối, không đổi dữ liệu | FR-RPT-05 | — | DC-RPT-03 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-051 | RPT | Kiểm tra type | type: INCOME — chấp nhận | FR-RPT-06 | — | DC-RPT-04 | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-052 | RPT | Kiểm tra type | type: EXPENSE — chấp nhận | FR-RPT-06 | — | DC-RPT-04 | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-053 | RPT | Kiểm tra type | Không truyền type sử dụng mặc định EXPENSE | FR-RPT-06 | — | DC-RPT-04 | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-054 | RPT | Kiểm tra type | type: TRANSFER — từ chối, không đổi dữ liệu | FR-RPT-06 | — | DC-RPT-04 | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-055 | RPT | Kiểm tra type | type: ngoài enum — từ chối, không đổi dữ liệu | FR-RPT-06 | — | DC-RPT-04 | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-056 | RPT | Kiểm tra Khoảng ngày đủ hai mốc | Khoảng ngày đủ hai mốc: 3659 ngày — chấp nhận | FR-RPT-08 | — | DC-RPT-05 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-057 | RPT | Kiểm tra Khoảng ngày đủ hai mốc | Khoảng ngày đủ hai mốc: 3660 ngày — chấp nhận | FR-RPT-08 | — | DC-RPT-05 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-058 | RPT | Kiểm tra Khoảng ngày đủ hai mốc | Khoảng ngày đủ hai mốc: 3661 ngày — từ chối, không đổi dữ liệu | FR-RPT-08 | — | DC-RPT-05 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-059 | RPT | Báo cáo ngân sách | Ngân sách giao với kỳ được đưa vào | FR-RPT-09 | BR-RPT-10, BR-RPT-24 | — | — | RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-060 | RPT | Báo cáo ngân sách | Ngân sách ngoài kỳ bị loại | FR-RPT-09 | BR-RPT-10, BR-RPT-24 | — | — | RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-061 | RPT | Báo cáo ngân sách | Số liệu theo kỳ riêng của ngân sách | FR-RPT-09 | BR-RPT-10, BR-RPT-24 | — | — | RSK-BUD-01 | P2 | I,S | FUN |
| COND-RPT-062 | RPT | Báo cáo ngân sách | Số liệu khớp màn hình ngân sách | FR-RPT-09 | BR-RPT-10, BR-RPT-24 | — | — | RSK-BUD-01 | P2 | I,S | FUN |
| COND-RPT-063 | RPT | Báo cáo mục tiêu | Tiến độ từng mục tiêu khớp nghiệp vụ | FR-RPT-10, FR-RPT-11 | BR-RPT-11 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-RPT-064 | RPT | Báo cáo mục tiêu | Biểu đồ khớp tỷ lệ | FR-RPT-10, FR-RPT-11 | BR-RPT-11 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-RPT-065 | RPT | Báo cáo mục tiêu | Trạng thái khớp chi tiết | FR-RPT-10, FR-RPT-11 | BR-RPT-11 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-RPT-066 | RPT | Giao dịch gần đây | Không giao dịch hiển thị rỗng | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-04 | P3 | I,S | FUN,USA |
| COND-RPT-067 | RPT | Giao dịch gần đây | Một giao dịch hiển thị đúng | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-04 | P3 | I,S | FUN |
| COND-RPT-068 | RPT | Giao dịch gần đây | Hơn năm giao dịch chỉ hiện tối đa năm | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-04 | P3 | I,S | FUN |
| COND-RPT-069 | RPT | Giao dịch gần đây | Loại giao dịch tương lai khỏi danh sách giao dịch gần đây | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-070 | RPT | Giao dịch gần đây | Loại giao dịch hủy khỏi danh sách giao dịch gần đây | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-071 | RPT | Kỳ sắp tới | Có kỳ sắp tới hiển thị đúng | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-072 | RPT | Kỳ sắp tới | Có kỳ đến hạn hiển thị đúng | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-073 | RPT | Kỳ sắp tới | Có kỳ quá hạn hiển thị đúng | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-074 | RPT | Kỳ sắp tới | Hơn ba kỳ chỉ hiển thị tối đa ba | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-075 | RPT | Kỳ sắp tới | Không có kỳ đã tạo sử dụng dự báo | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-076 | RPT | Dòng tiền nguồn | Thu đúng nguồn | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-077 | RPT | Dòng tiền nguồn | Chi đúng nguồn | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-078 | RPT | Dòng tiền nguồn | Chuyển vào đúng nguồn đích | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-079 | RPT | Dòng tiền nguồn | Chuyển ra đúng nguồn đi | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-080 | RPT | Dòng tiền nguồn | Không trộn chuyển với thu chi | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-081 | RPT | Định kỳ thực tế và dự báo | Kỳ xác nhận có hiệu lực thuộc thực tế | FR-RPT-16 | BR-RPT-21 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-082 | RPT | Định kỳ thực tế và dự báo | Kỳ chưa thực hiện không thuộc thực tế | FR-RPT-16 | BR-RPT-21 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-083 | RPT | Định kỳ thực tế và dự báo | Dự báo tách khỏi thực tế | FR-RPT-16 | BR-RPT-21 | — | — | RSK-RPT-01 | P2 | I,S | FUN |
| COND-RPT-084 | RPT | Biến động tích lũy | Có số tích lũy trước kỳ | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-RPT-085 | RPT | Biến động tích lũy | Đóng góp trong kỳ tăng chuỗi | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-RPT-086 | RPT | Biến động tích lũy | Giải phóng trong kỳ giảm chuỗi | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-RPT-087 | RPT | Biến động tích lũy | Không phát sinh giữ giá trị trước đó | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03 | P2 | I,S | FUN |
| COND-RPT-088 | RPT | Cảnh báo | Cảnh báo ngân sách | FR-RPT-18 | BR-RPT-23 | — | — | RSK-BUD-04 | P3 | I,S | FUN |
| COND-RPT-089 | RPT | Cảnh báo | Cảnh báo mục tiêu | FR-RPT-18 | BR-RPT-23 | — | — | RSK-SAV-04 | P1 | I,S | FUN |
| COND-RPT-090 | RPT | Cảnh báo | Cảnh báo thiếu hụt định kỳ | FR-RPT-18 | BR-RPT-23 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-091 | RPT | Cảnh báo | Cảnh báo thiếu hụt dành riêng | FR-RPT-18 | BR-RPT-23 | — | — | RSK-SAV-01 | P1 | I,S | FUN |
| COND-RPT-092 | RPT | Cảnh báo | Không có cảnh báo thì số lượng từng nhóm bằng 0 | FR-RPT-18 | BR-RPT-23 | — | — | RSK-RPT-04 | P3 | I,S | FUN |
| COND-RPT-093 | RPT | Xác thực API | Không token bị từ chối | FR-RPT-01 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-RPT-094 | RPT | Xác thực API | Token không hợp lệ bị từ chối | FR-RPT-01 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-RPT-095 | RPT | Xác thực API | Token thu hồi bị từ chối | FR-RPT-01 | — | — | NFR-SEC-01, NFR-SEC-05 | RSK-SEC-01 | P1 | I | SEC |
| COND-RPT-96 | RPT | Danh mục | Tổng hợp danh mục từ ba cấp trở lên không cộng trùng | FR-RPT-06 | BR-RPT-08 | — | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-97 | RPT | Danh mục | Danh mục không phát sinh giao dịch có giá trị bằng 0 | FR-RPT-06 | BR-RPT-08 | — | — | RSK-RPT-02 | P2 | I | FUN |
| COND-RPT-98 | RPT | Thu chi | Kỳ hoàn toàn trong tương lai có thu chi thực tế bằng 0 | FR-RPT-02, FR-RPT-03 | BR-RPT-03 | — | — | RSK-RPT-01 | P2 | I | FUN |
| COND-RPT-99 | RPT | Thu chi | Đếm riêng giao dịch thu chi tương lai chưa có hiệu lực | FR-RPT-02, FR-RPT-03 | BR-RPT-03 | — | — | RSK-RPT-01 | P2 | I | FUN |
| COND-RPT-100 | RPT | Nguồn | Báo cáo theo nguồn bao gồm nguồn INACTIVE | FR-RPT-15 | BR-RPT-20 | — | — | RSK-ACC-01 | P1 | I,S | FUN |
| COND-RPT-101 | RPT | Nguồn | Đổi kỳ báo cáo nguồn không làm thay đổi số dư hiện tại | FR-RPT-15 | BR-RPT-20 | — | — | RSK-ACC-01 | P1 | I,S | FUN |
| COND-RPT-102 | RPT | Ngân sách | Báo cáo bao gồm ngân sách INACTIVE giao với kỳ chọn | FR-RPT-09 | BR-RPT-24 | — | — | RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-103 | RPT | Định kỳ | Đổi kỳ không làm thay đổi số kỳ đến hạn và quá hạn hiện tại | FR-RPT-16 | BR-RPT-21 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-104 | RPT | Định kỳ | Đổi kỳ không làm thay đổi dự báo định kỳ hiện tại | FR-RPT-16 | BR-RPT-21 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-105 | RPT | Tích lũy | Đóng góp ngày tương lai tính vào tích lũy hiện tại nhưng không xuất hiện trước ngày ghi nhận trên biểu đồ | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03, RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-106 | RPT | Giao diện | Phản hồi kỳ cũ không ghi đè dữ liệu kỳ mới | FR-RPT-08 | BR-RPT-02 | — | — | RSK-RPT-03 | P2 | I,S | FUN |
| COND-RPT-107 | RPT | Validation | Ngày báo cáo không hợp lệ bị từ chối | FR-RPT-08 | BR-RPT-02 | DC-RPT-01, DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-108 | RPT | Trang chủ | Không bỏ sót giao dịch gần đây hợp lệ ở trang tiếp theo | FR-RPT-13 | BR-RPT-18 | — | — | RSK-TXN-06 | P3 | I,S | FUN |
| COND-RPT-109 | RPT | Trang chủ | Không bỏ sót kỳ định kỳ hợp lệ ở trang tiếp theo | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | I,S | FUN |
| COND-RPT-110 | RPT | Cảnh báo | Tổng hợp đầy đủ cảnh báo ngưỡng chi tiêu ngân sách | FR-RPT-18 | BR-RPT-23 | — | — | RSK-BUD-04 | P3 | I,S | FUN |
| COND-RPT-111 | RPT | Validation | Khoảng ngày sau áp dụng mặc định phải hợp lệ | FR-RPT-08 | BR-RPT-02 | DC-RPT-02 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-112 | RPT | Validation | Khoảng ngày sau áp dụng mặc định không vượt giới hạn | FR-RPT-08 | BR-RPT-02 | DC-RPT-05 | — | RSK-RPT-03 | P2 | I | FUN |
| COND-RPT-113 | RPT | Thu chi | Tổng nhiều giao dịch vượt giới hạn một giao dịch vẫn xử lý chính xác | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-04, BR-RPT-05, BR-RPT-07 | — | — | RSK-RPT-01, RSK-REL-03 | P2 | I | FUN |
| COND-RPT-114 | RPT | Tích lũy | Phân biệt tiến độ hoàn thành 100% và số tiền đang tích lũy bằng 0 | FR-RPT-10, FR-RPT-17 | BR-RPT-11, BR-RPT-22 | — | — | RSK-SAV-03, RSK-SAV-05 | P1 | I,S | FUN |

### SEC

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-SEC-001 | SEC | Bảo vệ thông tin | Mật khẩu đăng ký lưu bcrypt | — | — | — | NFR-SEC-03 | RSK-SEC-02 | P2 | I | SEC |
| COND-SEC-002 | SEC | Bảo vệ thông tin | Mật khẩu đổi lưu bcrypt | — | — | — | NFR-SEC-03 | RSK-SEC-02 | P2 | I | SEC |
| COND-SEC-003 | SEC | Bảo vệ thông tin | Không lưu mật khẩu bản rõ | — | — | — | NFR-SEC-03 | RSK-SEC-02 | P2 | I | SEC |
| COND-SEC-004 | SEC | Bảo vệ thông tin | API sử dụng HTTPS và chứng chỉ hợp lệ | — | — | — | NFR-SEC-04 | RSK-SEC-02 | P2 | I | SEC |
| COND-SEC-005 | SEC | Bảo vệ thông tin | Response thành công không lộ bí mật | — | — | — | NFR-SEC-08 | RSK-SEC-02 | P2 | I | SEC |
| COND-SEC-006 | SEC | Bảo vệ thông tin | Response lỗi không lộ bí mật | — | — | — | NFR-SEC-08 | RSK-SEC-02 | P2 | I | SEC |
| COND-SEC-007 | SEC | Đầu vào độc hại | Chuỗi injection tại email không thực thi truy vấn trái phép | — | — | — | NFR-SEC-07 | RSK-SEC-03 | P2 | I | SEC |
| COND-SEC-008 | SEC | Đầu vào độc hại | Chuỗi injection tại ghi chú không thực thi truy vấn trái phép | — | — | — | NFR-SEC-07 | RSK-SEC-03 | P2 | I | SEC |
| COND-SEC-009 | SEC | Đầu vào độc hại | Chuỗi injection tại bộ lọc không lộ dữ liệu | — | — | — | NFR-SEC-07 | RSK-SEC-03 | P2 | I | SEC |
| COND-SEC-010 | SEC | Rate limiting | 10 request xác thực trong cửa sổ giới hạn được xử lý theo kết quả xác thực | — | — | — | NFR-SEC-10 | RSK-SEC-04 | P2 | I | SEC |
| COND-SEC-011 | SEC | Rate limiting | Request xác thực thứ 11 trả 429 | — | — | — | NFR-SEC-10 | RSK-SEC-04 | P2 | I | SEC |
| COND-SEC-012 | SEC | Rate limiting | Hết cửa sổ giới hạn có thể gửi lại request | — | — | — | NFR-SEC-10 | RSK-SEC-04 | P2 | I | SEC |
| COND-SEC-013 | SEC | Rate limiting | Giới hạn độc lập theo IP | — | — | — | NFR-SEC-10 | RSK-SEC-04 | P2 | I | SEC |
| COND-SEC-014 | SEC | Rate limiting | Đăng ký, đăng nhập và Google dùng chung giới hạn | — | — | — | NFR-SEC-10 | RSK-SEC-04 | P2 | I | SEC |
| COND-SEC-015 | SEC | Phiên | Access token trong cơ sở dữ liệu không lưu bản rõ | — | — | — | NFR-SEC-11 | RSK-SEC-05 | P1 | I | SEC |
| COND-SEC-016 | SEC | Phiên | Token thiết bị lưu bằng Secure Storage | — | — | — | NFR-SEC-11 | RSK-SEC-05 | P1 | S | SEC |
| COND-SEC-017 | SEC | Phiên | Xóa token cục bộ sau đăng xuất thành công | — | — | — | NFR-SEC-11 | RSK-SEC-05 | P1 | S | SEC |
| COND-SEC-018 | SEC | Phiên | API trả 401 khiến ứng dụng xóa phiên không hợp lệ | — | — | — | NFR-SEC-11 | RSK-SEC-05 | P1 | I,S | SEC |
| COND-SEC-019 | SEC | Phiên | Đổi mật khẩu thu hồi token phiên khác | — | — | — | NFR-SEC-12 | RSK-SEC-05 | P1 | I | SEC |
| COND-SEC-020 | SEC | Phiên | Token phiên đổi mật khẩu vẫn sử dụng được | — | — | — | NFR-SEC-12 | RSK-SEC-05 | P1 | I | SEC |
| COND-SEC-021 | SEC | Scheduler | Scheduler chưa cấu hình secret hợp lệ trả 503 | — | — | — | NFR-SEC-13 | RSK-SEC-06 | P1 | I | SEC |
| COND-SEC-022 | SEC | Scheduler | Scheduler thiếu hoặc sai secret trả 401, không sinh kỳ | — | — | — | NFR-SEC-13 | RSK-SEC-06 | P1 | I | SEC |
| COND-SEC-023 | SEC | Scheduler | Scheduler vượt giới hạn tần suất trả 429 | — | — | — | NFR-SEC-13 | RSK-SEC-06 | P1 | I | SEC |
| COND-SEC-024 | SEC | Xác thực | Google token có issuer không hợp lệ bị từ chối | — | — | — | NFR-SEC-09 | RSK-AUT-03, RSK-AUT-01 | P2 | I | SEC |
| COND-SEC-025 | SEC | Xác thực | Google token có email chưa xác minh bị từ chối | — | — | — | NFR-SEC-09 | RSK-AUT-03, RSK-AUT-01 | P2 | I | SEC |
| COND-SEC-026 | SEC | Xác thực | Google token thiếu subject hợp lệ bị từ chối | — | — | — | NFR-SEC-09 | RSK-AUT-03, RSK-AUT-01 | P2 | I | SEC |
| COND-SEC-027 | SEC | Xác thực | Sai mật khẩu và email không tồn tại trả thông báo giống nhau | — | — | — | NFR-SEC-01 | RSK-SEC-04 | P2 | I | SEC |

### PER

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-PER-001 | PER | Thời gian đầu cuối | p95 thao tác thông thường không quá 3 giây | — | — | — | NFR-PER-01 | RSK-PER-01 | P2 | S | PER |
| COND-PER-002 | PER | Thời gian REST | p95 API thông thường không quá 2.000 ms | — | — | — | NFR-PER-02 | RSK-PER-01 | P2 | I | PER |
| COND-PER-003 | PER | Tải tổng quan | p95 từ xác thực thành công đến tổng quan đầy đủ không quá 2 giây | — | — | — | NFR-PER-03 | RSK-PER-01 | P2 | S | PER |
| COND-PER-004 | PER | Làm mới số dư | Số dư cập nhật trong 3 giây sau giao dịch thành công | — | — | — | NFR-PER-04 | RSK-PER-01 | P2 | S | PER |
| COND-PER-005 | PER | Tải đồng thời | 10 người dùng trong 5 phút, lỗi ngoài dự kiến không quá 1%, không mất hoặc trùng dữ liệu | — | — | — | NFR-PER-05 | RSK-PER-02 | P2 | I | PER |
| COND-PER-006 | PER | Thời gian AI | p95 phân tích ảnh chuyển khoản không quá 60 giây | — | — | — | NFR-PER-06 | RSK-PER-03 | P2 | I,S | PER |
| COND-PER-007 | PER | Tải danh sách giao dịch | p95 tải danh sách giao dịch không quá 3 giây | — | — | — | NFR-PER-01 | RSK-PER-01 | P2 | S | PER |
| COND-PER-008 | PER | Ghi giao dịch | p95 ghi nhận giao dịch không quá 3 giây | — | — | — | NFR-PER-01 | RSK-PER-01 | P2 | S | PER |
| COND-PER-009 | PER | Tải báo cáo | p95 tải báo cáo thu chi không quá 3 giây | — | — | — | NFR-PER-01 | RSK-PER-01 | P2 | S | PER |
| COND-PER-010 | PER | API đọc | p95 API đọc danh sách giao dịch không quá 2.000 ms | — | — | — | NFR-PER-02 | RSK-PER-01 | P2 | I | PER |
| COND-PER-011 | PER | API ghi | p95 API tạo giao dịch không quá 2.000 ms | — | — | — | NFR-PER-02 | RSK-PER-01 | P2 | I | PER |
| COND-PER-012 | PER | API báo cáo | p95 API tổng hợp báo cáo không quá 2.000 ms | — | — | — | NFR-PER-02 | RSK-PER-01 | P2 | I | PER |
| COND-PER-013 | PER | API ngân sách | p95 API tổng hợp ngân sách không quá 2.000 ms | — | — | — | NFR-PER-02 | RSK-PER-01 | P2 | I | PER |
| COND-PER-014 | PER | API định kỳ | p95 API dự báo định kỳ không quá 2.000 ms | — | — | — | NFR-PER-02 | RSK-PER-01 | P2 | I | PER |
| COND-PER-015 | PER | API mục tiêu | p95 API tổng hợp mục tiêu tiết kiệm không quá 2.000 ms | — | — | — | NFR-PER-02 | RSK-PER-01 | P2 | I | PER |
| COND-PER-016 | PER | Tải đồng thời | Tỷ lệ lỗi ngoài dự kiến không quá 1% khi 10 người dùng đồng thời | — | — | — | NFR-PER-05 | RSK-PER-02 | P2 | I | PER |
| COND-PER-017 | PER | Toàn vẹn | Không mất giao dịch đã ghi nhận thành công khi chịu tải | — | — | — | NFR-PER-05 | RSK-PER-02, RSK-REL-01 | P1 | I | PER |
| COND-PER-018 | PER | Toàn vẹn | Không phát sinh giao dịch trùng ngoài dự kiến khi chịu tải | — | — | — | NFR-PER-05 | RSK-PER-02, RSK-REL-04 | P1 | I | PER |
| COND-PER-019 | PER | Toàn vẹn | Số dư sau kiểm thử tải khớp dữ liệu giao dịch | — | — | — | NFR-PER-05 | RSK-PER-02, RSK-ACC-01 | P1 | I | PER |

### REL

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-REL-001 | REL | Lỗi mạng | Mất mạng trước server ghi nhận không báo thành công giả | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | I,S | REL |
| COND-REL-002 | REL | Lỗi mạng | Mất mạng sau server ghi nhận trước response không báo sai trạng thái | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | I,S | REL |
| COND-REL-003 | REL | Lỗi mạng | Kết nối lại đọc trạng thái thực tế | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | I,S | REL |
| COND-REL-004 | REL | Lỗi mạng | Thử lại sau lỗi mạng đối chiếu dữ liệu không mất hoặc trùng | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | I,S | REL |
| COND-REL-005 | REL | Nhất quán liên module | Sau tạo giao dịch đối chiếu số dư ngân sách mục tiêu báo cáo | FR-TXN-04, FR-BUD-06, FR-SAV-05, FR-RPT-01 | — | — | NFR-REL-02 | RSK-REL-01 | P1 | I | REL |
| COND-REL-006 | REL | Nhất quán liên module | Sau sửa giao dịch đối chiếu các chỉ tiêu liên quan | FR-TXN-04, FR-BUD-06, FR-SAV-05, FR-RPT-01 | — | — | NFR-REL-02 | RSK-REL-01 | P1 | I | REL |
| COND-REL-007 | REL | Nhất quán liên module | Sau hủy giao dịch đối chiếu các chỉ tiêu liên quan | FR-TXN-04, FR-BUD-06, FR-SAV-05, FR-RPT-01 | — | — | NFR-REL-02 | RSK-REL-01 | P1 | I | REL |
| COND-REL-008 | REL | Đồng thời | Hai giao dịch chi tiêu đồng thời vượt tổng số dư không được cùng thành công | — | — | — | NFR-REL-08 | RSK-REL-04 | P1 | I | REL |
| COND-REL-009 | REL | Đồng thời | Hai giao dịch chuyển tiền đồng thời không làm sai số dư nguồn và đích | — | — | — | NFR-REL-08 | RSK-REL-04 | P1 | I | REL |
| COND-REL-010 | REL | Đồng thời | Ghi nhận giao dịch đồng thời với đóng góp tiết kiệm không làm sai dữ liệu tài chính | — | — | — | NFR-REL-08 | RSK-REL-04 | P1 | I | REL |
| COND-REL-011 | REL | Đồng thời | Các giao dịch đồng thời hợp lệ không làm mất bản ghi | — | — | — | NFR-REL-08 | RSK-REL-04 | P1 | I | REL |
| COND-REL-012 | REL | Đồng thời | Nhấn lưu liên tục trong lúc request đang xử lý không gửi thêm request | — | — | — | NFR-REL-08 | RSK-REL-04, RSK-USA-06 | P1 | I,S | REL |
| COND-REL-013 | REL | Phục hồi | Giữ dữ liệu nhập khi mất kết nối | — | — | — | NFR-REL-10 | RSK-REL-06 | P3 | I,S | REL |
| COND-REL-014 | REL | Phục hồi | Giữ dữ liệu nhập khi request timeout | — | — | — | NFR-REL-10 | RSK-REL-06 | P3 | I,S | REL |
| COND-REL-015 | REL | Phục hồi | Giữ dữ liệu nhập khi backend trả lỗi 500 | — | — | — | NFR-REL-10 | RSK-REL-06 | P3 | I,S | REL |
| COND-REL-016 | REL | Phục hồi | Backend hoạt động trở lại, ứng dụng đọc được trạng thái dữ liệu thực tế | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | I,S | REL |
| COND-REL-017 | REL | Scheduler | Scheduler lỗi giữa quá trình xử lý nhiều người dùng, chạy lại sinh đủ kỳ và không trùng | — | — | — | NFR-REL-09 | RSK-REL-05 | P1 | I | REL |
| COND-REL-018 | REL | Scheduler | Hai lượt scheduler chạy đồng thời không sinh kỳ trùng | — | — | — | NFR-REL-09 | RSK-REL-05 | P1 | I | REL |
| COND-REL-019 | REL | Tiền tệ | Cộng trừ nhiều khoản tiền thập phân không tích lũy sai số | — | — | — | NFR-REL-06 | RSK-REL-03 | P2 | I | REL |
| COND-REL-020 | REL | Tiền tệ | Giá trị tiền tệ nhất quán giữa PostgreSQL, API và Flutter | — | — | — | NFR-REL-06 | RSK-REL-03 | P2 | I,S | REL |

### USA

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-USA-001 | USA | Phản hồi thao tác | Hiển thị đang xử lý | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | S | USA |
| COND-USA-002 | USA | Phản hồi thao tác | Hiển thị thành công | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | S | USA |
| COND-USA-003 | USA | Phản hồi thao tác | Hiển thị thất bại | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | S | USA |
| COND-USA-004 | USA | Phản hồi thao tác | Thông báo xác định trường sai | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | S | USA |
| COND-USA-005 | USA | Phản hồi thao tác | Thông báo xác định nguyên nhân nghiệp vụ | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | S | USA |
| COND-USA-006 | USA | Nhất quán trình bày | Tiền nhất quán giữa danh sách và chi tiết | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | S | USA |
| COND-USA-007 | USA | Nhất quán trình bày | Ngày nhất quán giữa chi tiết và báo cáo | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | S | USA |
| COND-USA-008 | USA | Nhất quán trình bày | Trạng thái nhất quán giữa các màn hình | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | S | USA |
| COND-USA-009 | USA | Nhất quán trình bày | Giá trị báo cáo không đổi do định dạng | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | S | USA |
| COND-USA-010 | USA | Xác nhận | Hiển thị xác nhận trước khi hủy giao dịch | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | S | USA |
| COND-USA-011 | USA | Xác nhận | Từ chối xác nhận hủy không làm thay đổi giao dịch | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | S | USA |
| COND-USA-012 | USA | Xác nhận | Hiển thị xác nhận trước khi hủy mục tiêu | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | S | USA |
| COND-USA-013 | USA | Xác nhận | Từ chối xác nhận hủy không làm thay đổi mục tiêu | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | S | USA |
| COND-USA-014 | USA | Xác nhận | Hiển thị xác nhận trước khi giải phóng tiền dành riêng | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | S | USA |
| COND-USA-015 | USA | Xác nhận | Từ chối xác nhận không giải phóng tiền dành riêng | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | S | USA |
| COND-USA-016 | USA | Trạng thái dữ liệu | Hiển thị trạng thái danh sách không có dữ liệu | — | — | — | NFR-USA-06 | RSK-USA-04 | P2 | S | USA |
| COND-USA-017 | USA | Trạng thái dữ liệu | Không hiển thị lỗi tải dưới dạng danh sách rỗng | — | — | — | NFR-USA-06 | RSK-USA-04 | P2 | S | USA |
| COND-USA-018 | USA | Trạng thái dữ liệu | Thử lại sau lỗi tải hiển thị dữ liệu khi request thành công | — | — | — | NFR-USA-06 | RSK-USA-04 | P2 | S | USA |
| COND-USA-019 | USA | Điều hướng | Lưu giao dịch thành công điều hướng về danh sách | — | — | — | NFR-USA-07 | RSK-USA-05 | P3 | S | USA |
| COND-USA-020 | USA | Điều hướng | Quay lại từ chi tiết giao dịch về màn hình phù hợp | — | — | — | NFR-USA-07 | RSK-USA-05 | P3 | S | USA |
| COND-USA-021 | USA | Điều hướng | Điều hướng giữa năm mục chính hoạt động đúng | — | — | — | NFR-USA-07 | RSK-USA-05 | P3 | S | USA |
| COND-USA-022 | USA | Kết quả chưa xác định | Thông báo kết quả chưa xác định khi mất response | — | — | — | NFR-USA-08 | RSK-USA-06 | P1 | S | USA |
| COND-USA-023 | USA | Kết quả chưa xác định | Hướng dẫn kiểm tra dữ liệu trước khi gửi lại giao dịch | — | — | — | NFR-USA-08 | RSK-USA-06 | P1 | S | USA |
| COND-USA-024 | USA | Định dạng tiền | Định dạng số tiền chính xác, nhất quán tại các giá trị biên | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | U,S | USA |

### COM

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-COM-001 | COM | Android | Cài và khởi chạy API 24 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-002 | COM | Android | Cài và khởi chạy API 30 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-003 | COM | Android | Cài và khởi chạy API 33 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-004 | COM | Android | Cài và khởi chạy API 36 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-005 | COM | Android | API 23 từ chối cài | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-006 | COM | Android | Nghiệp vụ cốt lõi trên từng API được chọn không crash hoặc bị chặn | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-007 | COM | Hợp đồng REST | Flutter gửi đúng hợp đồng request | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | I | COM |
| COND-COM-008 | COM | Hợp đồng REST | Flutter nhận response hợp lệ | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | I | COM |
| COND-COM-009 | COM | Hợp đồng REST | Flutter xử lý response sai cấu trúc | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | I | COM |
| COND-COM-010 | COM | Hợp đồng REST | Flutter xử lý lỗi HTTP | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | I | COM |
| COND-COM-011 | COM | Hợp đồng REST | Flutter xử lý trường sai kiểu | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | I | COM |
| COND-COM-012 | COM | Android | APK có minSdk đúng yêu cầu | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | Tĩnh | COM |
| COND-COM-013 | COM | Android | APK có targetSdk đúng yêu cầu | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | Tĩnh | COM |
| COND-COM-014 | COM | Android | APK cài và chạy trên thiết bị ARM64 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-015 | COM | Android | APK cài và chạy trên emulator x86_64 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-016 | COM | Kích thước giao diện | Giao diện xác thực không tràn trên kích thước 360×800 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-017 | COM | Kích thước giao diện | Giao diện xác thực không tràn trên kích thước 393×852 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-018 | COM | Kích thước giao diện | Giao diện xác thực không tràn trên kích thước 412×917 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | S | COM |
| COND-COM-019 | COM | Hợp đồng REST | Flutter xử lý đúng trường nullable theo hợp đồng API | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | U,I | COM |
| COND-COM-020 | COM | Hợp đồng REST | Flutter xử lý đúng giá trị enum theo hợp đồng API | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | U,I | COM |
| COND-COM-021 | COM | Hợp đồng REST | Flutter xử lý đúng cấu trúc phân trang | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | U,I | COM |
| COND-COM-022 | COM | Hợp đồng REST | Flutter và Laravel tương thích khi kết nối API thực tế | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | I | COM |
| COND-COM-023 | COM | Parse tiền | Parse số tiền lớn và số thập phân không mất độ chính xác | — | — | — | NFR-COM-02, NFR-REL-06 | RSK-COM-02, RSK-REL-03 | P2 | U | COM |
| COND-COM-024 | COM | Ngày nghiệp vụ | Chuyển đổi ngày giao dịch đúng múi giờ nghiệp vụ | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | U | COM |
| COND-COM-025 | COM | Payload | Payload tạo mới không chứa trường bị cấm | — | — | — | NFR-COM-02, NFR-SEC-06 | RSK-COM-02, RSK-SEC-03 | P2 | U,I | COM |
| COND-COM-026 | COM | Payload | Payload cập nhật chỉ chứa trường được phép thay đổi | — | — | — | NFR-COM-02, NFR-SEC-06 | RSK-COM-02, RSK-SEC-03 | P2 | U,I | COM |
| COND-COM-027 | COM | Kỳ báo cáo | Xác định chính xác ranh giới ngày, tuần, tháng, năm của kỳ báo cáo | — | — | — | NFR-COM-02 | RSK-COM-02 | P2 | U | COM |

### MAI

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-MAI-001 | MAI | Truy vết | Xác định commit kiểm thử | — | — | — | NFR-MAI-01 | RSK-MAI-01 | P3 | Tĩnh | MAI |
| COND-MAI-002 | MAI | Truy vết | Xác định phiên bản APK | — | — | — | NFR-MAI-01 | RSK-MAI-01 | P3 | Tĩnh | MAI |
| COND-MAI-003 | MAI | Truy vết | Xác định môi trường kiểm thử | — | — | — | NFR-MAI-01 | RSK-MAI-01 | P3 | Tĩnh | MAI |
| COND-MAI-004 | MAI | Khả năng chạy lại | Bộ kiểm thử tự động chạy lại được | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | Tĩnh | MAI |
| COND-MAI-005 | MAI | Khả năng chạy lại | Kết quả được lưu | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | Tĩnh | MAI |
| COND-MAI-006 | MAI | Khả năng chạy lại | Kết quả liên kết phiên bản | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | Tĩnh | MAI |
| COND-MAI-007 | MAI | CI | CI có thể khởi chạy thủ công trên nhánh kiểm thử | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | I | MAI |
| COND-MAI-008 | MAI | CI | CI khởi chạy theo sự kiện push thuộc phạm vi cấu hình | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | I | MAI |
| COND-MAI-009 | MAI | CI | CI khởi chạy khi tạo hoặc cập nhật Pull Request phù hợp | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | I | MAI |
| COND-MAI-010 | MAI | CI | CI báo thất bại khi có test FAIL | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | I | MAI |
| COND-MAI-011 | MAI | Tái lập | Cài đặt dependencies theo lock file | — | — | — | NFR-MAI-03 | RSK-MAI-03 | P2 | Tĩnh | MAI |
| COND-MAI-012 | MAI | Tái lập | Xác định phiên bản PHP, Flutter và PostgreSQL của đợt kiểm thử | — | — | — | NFR-MAI-03 | RSK-MAI-03 | P2 | Tĩnh | MAI |
| COND-MAI-013 | MAI | Cô lập | Chạy migration trên database kiểm thử riêng | — | — | — | NFR-MAI-05 | RSK-MAI-05 | P1 | I | MAI |
| COND-MAI-014 | MAI | Cô lập | Kiểm thử tự động không sử dụng database production | — | — | — | NFR-MAI-05 | RSK-MAI-05 | P1 | Tĩnh,I | MAI |
| COND-MAI-015 | MAI | Chất lượng mã | Kiểm tra mã nguồn PHP bằng Laravel Pint | — | — | — | NFR-MAI-04 | RSK-MAI-04 | P3 | Tĩnh | MAI |
| COND-MAI-016 | MAI | Chất lượng mã | Kiểm tra mã nguồn Dart bằng Flutter Analyze | — | — | — | NFR-MAI-04 | RSK-MAI-04 | P3 | Tĩnh | MAI |
| COND-MAI-017 | MAI | Khả năng chạy lại | Docker image backend build thành công | — | — | — | NFR-MAI-03 | RSK-MAI-03 | P2 | I | MAI |
| COND-MAI-018 | MAI | Khả năng chạy lại | Chạy lại bộ test trên cùng commit và cấu hình | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | I | MAI |
| COND-MAI-019 | MAI | Khả năng chạy lại | Báo cáo kiểm thử có commit, thời gian và kết quả thực thi | — | — | — | NFR-MAI-02 | RSK-MAI-02 | P2 | Tĩnh | MAI |
| COND-MAI-020 | MAI | Cô lập | Workflow kiểm thử không tự triển khai lên production | — | — | — | NFR-MAI-05 | RSK-MAI-05 | P1 | Tĩnh | MAI |

### AIQ

| Condition ID | Module | Test Requirement | Test Condition | FR ID | BR ID | DC ID | NFR ID | Risk ID | Priority | Test Level | Test Type |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-AIQ-001 | AIQ | Độ chính xác | Số tiền đúng ít nhất 95% | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-AIQ-01 | P2 | I | AIQ |
| COND-AIQ-002 | AIQ | Độ chính xác | Ngày đúng ít nhất 90% | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-AIQ-01 | P2 | I | AIQ |
| COND-AIQ-003 | AIQ | Độ chính xác | Loại đúng ít nhất 90% | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-AIQ-01 | P2 | I | AIQ |
| COND-AIQ-004 | AIQ | Độ chính xác | Nội dung đúng ít nhất 85% | FR-TXN-07 | — | — | NFR-AIQ-01 | RSK-AIQ-01 | P2 | I | AIQ |
| COND-AIQ-005 | AIQ | Phân loại | Danh mục đúng ít nhất 85% trên ảnh đủ căn cứ | FR-TXN-08 | — | — | NFR-AIQ-02 | RSK-AIQ-01 | P2 | I | AIQ |

## 2.1.4. Đối soát độ bao phủ

Tổng số điều kiện duy nhất: 1110. Số lượng không phải tiêu chí chấp nhận.

| Nhóm | Số điều kiện |
|---|---:|
| AUT | 53 |
| ACC | 86 |
| CAT | 67 |
| TXN | 165 |
| REC | 139 |
| BUD | 150 |
| SAV | 194 |
| RPT | 114 |
| SEC | 27 |
| PER | 19 |
| REL | 20 |
| USA | 24 |
| COM | 27 |
| MAI | 20 |
| AIQ | 5 |

| Loại (có thể trùng) | Số điều kiện |
|---|---:|
| FUN | 919 |
| REL | 45 |
| SEC | 108 |
| USA | 27 |
| AIQ | 11 |
| PER | 19 |
| COM | 27 |
| MAI | 20 |

| Tổ hợp mức | Số điều kiện |
|---|---:|
| I,S | 284 |
| I | 707 |
| U,I,S | 24 |
| S | 48 |
| U,I | 28 |
| U,S | 1 |
| Tĩnh | 14 |
| U | 3 |
| Tĩnh,I | 1 |

| Priority | Số điều kiện |
|---|---:|
| P2 | 696 |
| P1 | 329 |
| P3 | 85 |

Loại trừ: BR-ACC-13, BR-TXN-21, BR-TXN-22, FR-ACC-09, FR-ACC-10, FR-AUT-03, FR-AUT-04, FR-AUT-07, FR-AUT-08, FR-BUD-02, FR-RPT-07, FR-TXN-18, FR-TXN-19, FR-TXN-20.

Giới hạn: chưa xác nhận độ bao phủ ngữ nghĩa tuyệt đối hoặc kết quả thực thi; AI hoãn thiết kế chi tiết, không loại khỏi phạm vi.

### Độ bao phủ tham chiếu theo phạm vi

| Loại | Tổng mã | Loại trừ | Có điều kiện |
|---|---:|---:|---:|
| FR | 105 | 11 | 94 |
| BR | 148 | 3 | 145 |
| DC | 97 | 0 | 97 |
| NFR | 46 | 0 | 46 |
| RSK | 69 | 0 | 69 |
| Tổng | 465 | 14 | 451 |

Độ bao phủ tham chiếu trong phạm vi: 451/451. Không đồng nghĩa với độ bao phủ test case hoặc kết quả thực thi.


### Rà soát điều kiện có thể dùng chung ca kiểm thử

Giữ nguyên Condition ID để bảo toàn truy vết. Khi thiết kế ca kiểm thử, đối chiếu tiền điều kiện, dữ liệu và kết quả mong đợi; nếu tương đương, dùng chung Test Case ID cho các cặp sau, không tính trùng kết quả thực thi.

| Điều kiện | Điều kiện liên quan | Nội dung |
|---|---|---|
| COND-ACC-003 | COND-ACC-012 | Không tạo thêm CASH |
| COND-ACC-037 | COND-ACC-083 | Không tự gán current_balance khi tạo nguồn |
| COND-SAV-082 | COND-SAV-176 | Không tự gán saved_amount khi tạo mục tiêu |


## Bổ sung điều kiện Security Testing — 27/12/2026

Ca thực thi tại [11-sec-test-cases.md](11-sec-test-cases.md); chỉ bổ sung condition cho khoảng trống truy vết của các ca đại diện, không đổi condition cũ. Căn cứ NFR-SEC-01/02/06/13 và BR/DC tương ứng; chưa thực thi.

| Mã điều kiện | Module | Nhóm kiểm tra | Điều kiện kiểm thử | FR | BR | DC | NFR | Risk | Priority | Mức | Loại |
|---|---|---|---|---|---|---|---|---|---|---|---|
| COND-SEC-028 | SEC | Cô lập nguồn tiền | Danh sách/chi tiết chỉ thuộc chủ; sửa ID khác chủ bị từ chối | FR-ACC-03, FR-ACC-04, FR-ACC-06 | BR-AUT-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | SEC |
| COND-SEC-029 | SEC | Cô lập giao dịch khi lọc | Bộ lọc bằng account/category của người khác không trả dữ liệu người khác | FR-TXN-11, FR-TXN-13 | BR-TXN-03, BR-AUT-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | SEC |
| COND-SEC-030 | SEC | Cô lập danh mục khi ghi | Sửa/xóa danh mục khác chủ bị từ chối, không thay đổi dữ liệu | FR-CAT-04, FR-CAT-05 | BR-CAT-03, BR-AUT-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | SEC |
| COND-SEC-031 | SEC | Cô lập mục tiêu tiết kiệm khi ghi | Đóng góp/giải phóng tiền vào mục tiêu của người khác bị từ chối, không đổi dữ liệu và số dư | FR-SAV-02, FR-SAV-03 | BR-AUT-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | SEC |
| COND-SEC-032 | SEC | Cô lập lịch định kỳ khi ghi | Tạm dừng lịch/xác nhận kỳ người khác bị từ chối, không sinh giao dịch | FR-REC-03, FR-REC-07 | BR-REC-04, BR-AUT-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | I | SEC |
| COND-SEC-033 | SEC | Bảo vệ đầu vào AI | Không xác thực hoặc cấu trúc multipart/file sai bị từ chối trước khi gọi upstream | FR-TXN-06, FR-TXN-07 | — | DC-TXN-11, DC-TXN-12, DC-TXN-13 | NFR-SEC-01, NFR-SEC-06 | RSK-SEC-03 | RSK-SEC-01, RSK-SEC-03 | I | SEC |
| COND-SEC-034 | SEC | Scheduler đối chứng | Secret hợp lệ cho phép đi tới service materialization; secret sai/thiếu không thực thi | FR-REC-02 | — | — | NFR-SEC-13 | RSK-SEC-06 | P1 | I | SEC |
| COND-SEC-035 | SEC | Xác thực API ghi | Request tạo/sửa/hủy tài nguyên bảo vệ thiếu Bearer Token bị từ chối, không đổi dữ liệu | FR-TXN-01, FR-TXN-17, FR-ACC-06 | BR-AUT-02, BR-AUT-03 | — | NFR-SEC-01 | RSK-SEC-01 | P1 | I | SEC |
