# System Test — FinMate

Trạng thái: thiết kế và thực thi theo từng nhóm; xem verdict V1/V2 và nhật ký bên dưới. Đã có môi trường ST emulator và Android thật. Không thay thế UT/IT. Phạm vi Android Flutter + Laravel + PostgreSQL, scheduler và AI khi có cấu hình. SEC/PER riêng. Core + Risk-based + Extended. Fixture độc lập, không reset/xóa DB chung; không chạy production. Bank 10 triệu, CASH 2 triệu, ngân sách 5 triệu ngưỡng 80%, mục tiêu 3 triệu mặc định; thay đổi theo ca. Hai user A/B, danh mục thu lương, chi ăn uống. Mỗi ca: chuẩn bị fixture, mở app thật, thực hiện thao tác nêu, kiểm tra UI và đọc lại API/DB được phép, lưu evidence. Ca từ chối kiểm tra không đổi dữ liệu. Dữ liệu độc lập trong ca tổng hợp cần tách ID trước bàn giao nếu không thể chạy như một kịch bản liên tục. Không sửa expected để PASS.

## Baseline thực thi ST

Theo [quản lý baseline](10b-test-baselines.md), ST nghiệp vụ hiện có thực thi trên BL-01 sau gate môi trường và fixture. BL-02 hồi quy theo ảnh hưởng và kiểm thử lần đầu chức năng mới. Nhãn ứng viên chạy baseline chỉ là lựa chọn sơ bộ, không phải kết quả. Google và AI vẫn thuộc phạm vi thiết kế; chưa chạy không đồng nghĩa FAIL.

## Quy trình
BP01 khởi tạo; BP02 hồ sơ phiên; BP03 thu; BP04 chi ngân sách; BP05 chuyển; BP06 sửa hủy; BP07 ngừng nguồn danh mục; BP08 tương lai; BP09 xác nhận định kỳ; BP10 vòng đời lịch; BP11 ngân sách; BP12 tích lũy; BP13 hoàn thành hủy mục tiêu; BP14 báo cáo; BP15 AI.

## Quy tắc thiết kế ST theo luồng nghiệp vụ (26/12/2026)

- Mỗi TC ST phải có mô tả luồng nghiệp vụ riêng: bối cảnh, hành động người dùng, chức năng phối hợp và kết quả cuối luồng. Tách khỏi dữ liệu, bước thực hiện và expected. Ghi rõ BP/FR/BR/DC, tiền điều kiện, dữ liệu, các bước, expected, actual, kết quả V1/V2, ngày/môi trường/thiết bị, minh chứng và defect; có thể liên kết bảng chi tiết thay vì lặp nội dung.
- Ưu tiên luồng xuyên suốt UI–API–DB và các chức năng phối hợp; khoảng 5–10 kịch bản thực thi mỗi nhóm là định hướng, không phải hạn mức cứng. Giữ core và rủi ro tài chính, bảo mật, bug đã biết; không lặp máy móc UT/IT. Có thể dùng fixture API nhưng phải phân biệt thao tác UI với kiểm tra API/DB.
- AUT giữ nguyên kết quả đã chạy và phần DB còn chờ. ACC/TXN đang thực hiện: không đổi ID, expected, script hay verdict của phiên khác. TXN cần rà soát gộp luồng trước khi mở rộng script; các ca AI thuộc BL-02. Mọi gộp/không chọn phải ghi lý do và ánh xạ TC/RTM; không xóa lịch sử hoặc chuyển PASS từ ca cũ sang luồng mở rộng chưa chạy.
- Mô tả AUT/ACC/TXN trong danh mục là diễn giải thiết kế hiện có, không phải xác nhận đã chạy đủ luồng mở rộng. TXN cần hoàn thiện mô tả chi tiết và chốt lựa chọn cùng phiên phụ trách.

### Quy tắc định danh và truy vết ST liên chức năng

- Mã `TC-ST-{Nhóm chức năng chính}-{STT}` theo mục tiêu kiểm thử nghiệp vụ trọng tâm, không theo màn hình bắt đầu hoặc số nhóm tham gia. Ghi riêng nhóm chính và các nhóm phối hợp trong thiết kế chi tiết.
- Một TC có thể ánh xạ nhiều BP/FR/BR/DC và nhiều nhóm chức năng trong RTM. Thống kê TC và kết quả đúng một lần theo nhóm chính; độ bao phủ ghi nhận mọi điều kiện thực sự được kiểm chứng.
- Defect phân nhóm theo chức năng xảy ra lỗi đã xác minh, có thể khác nhóm chính của TC; liên kết mã TC với defect hiện có nếu trùng nguyên nhân, không nhân bản defect.
- Ví dụ: TC-ST-TXN-002 ghi nhận khoản chi, phối hợp ACC/BUD/RPT; TC-ST-REC-005 xác nhận kỳ, phối hợp TXN/ACC/RPT. Các ánh xạ chỉ được xác nhận theo oracle thực tế, không suy diễn từ tên nhóm.
- Giữ nguyên mã, kết quả, minh chứng AUT/ACC/CAT/TXN đã thiết kế hoặc đang chạy. Không yêu cầu dừng TXN hay chạy lại chỉ vì chuẩn hóa tài liệu. Nếu mở rộng mục tiêu/luồng, quản lý revision hoặc TC mới phù hợp và không kế thừa PASS chưa kiểm chứng.

## Danh mục

### AUT
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 | Ngày chạy V1 | Môi trường V1 | Thiết bị V1 | Mô tả luồng nghiệp vụ |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-ST-AUT-001 | register email mới | một user, CASH và danh mục mặc định | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | PARTIAL — script PASS, chờ DB | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (Android API 37) | Người dùng mới đăng ký tài khoản, vào ứng dụng và kiểm tra nguồn tiền mặt cùng danh mục mặc định. |
| TC-ST-AUT-002 | register email trùng | từ chối không tạo thêm | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | PARTIAL — script PASS, chờ DB | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (Android API 37) | Người dùng đăng ký bằng email đã tồn tại; kiểm tra từ chối và dữ liệu không bị nhân bản. |
| TC-ST-AUT-003 | login đúng | phiên hợp lệ và hồ sơ đúng | P1 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (Android API 37) | Người dùng đăng nhập bằng thông tin hợp lệ rồi mở hồ sơ để kiểm tra đúng danh tính và phiên. |
| TC-ST-AUT-004 | login sai mật khẩu | không phiên | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (Android API 37) | Người dùng nhập sai mật khẩu; kiểm tra không được vào vùng đã xác thực. |
| TC-ST-AUT-005 | login email không tồn tại | không phiên | P2 | Hybrid/Auto | Không chọn V1 — tương đồng sai thông tin xác thực; giữ IT | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — | Người dùng nhập email chưa đăng ký; kiểm tra không tạo phiên. |
| TC-ST-AUT-006 | sửa tên và thử đổi email | tên mới, email giữ nguyên | P1 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (Android API 37) | Người dùng đăng nhập, sửa tên hồ sơ và kiểm tra email không thể thay đổi. |
| TC-ST-AUT-007 | đổi mật khẩu | mật khẩu mới dùng được, cũ không | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (Android API 37) | Người dùng đổi mật khẩu, đăng xuất và kiểm tra đăng nhập bằng mật khẩu cũ và mới. |
| TC-ST-AUT-008 | logout rồi login | phiên cũ thu hồi, không nhân bản dữ liệu | P1 | Hybrid/Auto | Chọn V1 — Core/Risk | PARTIAL — script PASS, chờ DB | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (Android API 37) | Người dùng đăng xuất rồi đăng nhập lại; kiểm tra phiên cũ bị thu hồi và dữ liệu không nhân bản. |
| TC-ST-AUT-009 | User A đã login; nhập mật khẩu hiện tại sai, mật khẩu mới hợp lệ và xác nhận đúng | Không đổi mật khẩu; đăng nhập lại bằng mật khẩu cũ thành công | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (Android API 37) | Người dùng thử đổi mật khẩu bằng mật khẩu hiện tại sai, sau đó kiểm tra vẫn đăng nhập được bằng mật khẩu cũ. |
| TC-ST-AUT-010 | Đăng ký email mới, mật khẩu hợp lệ nhưng xác nhận khác | Không tạo user/CASH/danh mục; báo trường xác nhận | P2 | Hybrid/Auto | Không chọn V1 — UT-AUT-027 đã kiểm tra validation | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — | Người dùng đăng ký với xác nhận mật khẩu không khớp; kiểm tra không tạo dữ liệu. |
| TC-ST-AUT-011 | Google đăng ký | đúng một user | P2 | Manual/Hybrid | Hoãn V2 — Google FE | NOT RUN — Deferred to BL-02 | Kiểm thử lần đầu | NOT RUN | — | — | — | Người dùng mới đăng ký qua Google và kiểm tra tài khoản được tạo duy nhất. |
| TC-ST-AUT-012 | Google login | đúng user | P2 | Manual/Hybrid | Hoãn V2 — Google FE | NOT RUN — Deferred to BL-02 | Kiểm thử lần đầu | NOT RUN | — | — | — | Người dùng đăng nhập qua Google và kiểm tra đúng danh tính. |

### ACC
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 | Mô tả luồng nghiệp vụ |
|---|---|---|---|---|---|---|---|---|---|
| TC-ST-ACC-001 | tạo REGULAR số dư 10 triệu | số dư và khả dụng 10 triệu | P1 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng tạo nguồn ngân hàng với số dư đầu 10 triệu rồi kiểm tra số dư và khả dụng. |
| TC-ST-ACC-002 | sửa tên và số dư đầu trước giao dịch | lưu đúng, loại không đổi | P1 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng sửa tên và số dư đầu của nguồn chưa có giao dịch, kiểm tra dữ liệu lưu và loại nguồn giữ nguyên. |
| TC-ST-ACC-003 | sửa số dư đầu sau giao dịch | không cho phép | P1 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng có nguồn đã phát sinh giao dịch, thử sửa số dư đầu và kiểm tra hệ thống từ chối. |
| TC-ST-ACC-004 | ngừng CASH | không cho phép | P2 | Hybrid/Auto | Không chọn V1 — trùng phạm vi UT/IT | NOT RUN — Not Selected (đã phủ UT/IT) | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thử ngừng nguồn tiền mặt mặc định và kiểm tra nguồn vẫn hoạt động. |
| TC-ST-ACC-005 | ngừng nguồn thường | giữ lịch sử, không dùng cho TXN REC SAV mới | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | FAIL — DEF-ACC-004 | Retest sau sửa DEF-ACC-004 | NOT RUN | Người dùng ngừng nguồn thường đã có lịch sử, kiểm tra lịch sử còn nguyên và nguồn không dùng được cho nghiệp vụ mới. |
| TC-ST-ACC-006 | kích hoạt lại | dùng được | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | FAIL — DEF-ACC-004 | Retest sau sửa DEF-ACC-004 | NOT RUN | Người dùng kích hoạt lại nguồn đã ngừng và kiểm tra có thể sử dụng trở lại. |
| TC-ST-ACC-007 | tạo SAVINGS số dư 5 triệu | số dư và khả dụng đúng | P1 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng tạo nguồn tiết kiệm với số dư 5 triệu và kiểm tra số dư, khả dụng. |
| TC-ST-ACC-008 | Tạo nguồn A ngân hàng X số tài khoản 123456789; tạo nguồn B cùng ngân hàng và số tài khoản | Từ chối nguồn B; chỉ một nguồn tồn tại | P2 | Hybrid/Auto | Không chọn V1 — trùng phạm vi UT/IT | NOT RUN — Not Selected (đã phủ UT/IT) | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng tạo hai nguồn trùng ngân hàng và số tài khoản; kiểm tra nguồn thứ hai bị từ chối. |
| TC-ST-ACC-009 | Có nguồn ACTIVE và INACTIVE; trì hoãn response bộ lọc đầu, đổi sang bộ lọc cuối rồi trả response đầu | Loading kết thúc; chỉ hiển thị tập nguồn đúng bộ lọc cuối | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng đổi bộ lọc nguồn khi phản hồi trước chưa về; kiểm tra danh sách cuối đúng bộ lọc hiện hành. |
| TC-ST-ACC-010 | Tạo REGULAR với tên, ngân hàng, số tài khoản hợp lệ; xóa số dư mặc định 0 rồi lưu | Tạo thành công, số dư và khả dụng 0 | P3 | Hybrid/Auto | Chọn V1 — Core/Risk | FAIL — DEF-ACC-003 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng tạo nguồn ngân hàng, xóa giá trị số dư mặc định rồi lưu; kiểm tra nguồn có số dư bằng 0. |

### CAT
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 | Ngày chạy V1 | Môi trường V1 | Thiết bị V1 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-ST-CAT-001 | tạo cây ba cấp | đúng cha, loại và cây | P3 | Hybrid/Auto | Chọn V1 — Core/Risk | FAIL — DEF-CAT-003 | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (API 37) |
| TC-ST-CAT-002 | chuyển gốc có con dưới gốc khác | giữ cây con | P3 | Hybrid/Auto | Chọn V1 — Core/Risk | FAIL — DEF-CAT-003, DEF-CAT-004 | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (API 37) |
| TC-ST-CAT-003 | thử tạo chu trình | không cho chọn cha sai | P3 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (API 37) |
| TC-ST-CAT-004 | sửa tên icon spending nature | lưu đúng | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | FAIL — DEF-CAT-001 | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (API 37) |
| TC-ST-CAT-005 | thử đổi loại | không cho phép | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | FAIL — DEF-CAT-003, DEF-CAT-004 | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (API 37) |
| TC-ST-CAT-006 | ngừng danh mục | giữ lịch sử, không dùng mới | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | FAIL — DEF-CAT-004 | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (API 37) |
| TC-ST-CAT-007 | chọn danh mục sai loại | không cho phép | P2 | Hybrid/Auto | Chọn V1 — Core/Risk | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN | 26/12/2026 | ENV-ST-V1-LOCAL | emulator-5554 (API 37) |

### TXN
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 | Mô tả luồng nghiệp vụ |
|---|---|---|---|---|---|---|---|---|---|
| TC-ST-TXN-001 | thu 8 triệu | bank 18 triệu, một giao dịch | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 084814-361 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: thu 8 triệu; sau thao tác kiểm tra kết quả: bank 18 triệu, một giao dịch. |
| TC-ST-TXN-002 | chi 500k | bank 9.5 triệu, BUD RPT tăng 500k | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 084814-361 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: chi 500k; sau thao tác kiểm tra kết quả: bank 9.5 triệu, BUD RPT tăng 500k. |
| TC-ST-TXN-003 | chuyển 2 triệu | bank 8 triệu CASH 4 triệu, tổng 12 triệu, không danh mục | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 084814-361 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: chuyển 2 triệu; sau thao tác kiểm tra kết quả: bank 8 triệu CASH 4 triệu, tổng 12 triệu, không danh mục. |
| TC-ST-TXN-004 | chuyển hết 10 triệu | nguồn đi 0 | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: chuyển hết 10 triệu; sau thao tác kiểm tra kết quả: nguồn đi 0. |
| TC-ST-TXN-005 | chuyển 10000000.01 | từ chối, hai nguồn không đổi | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: chuyển 10000000.01; sau thao tác kiểm tra kết quả: từ chối, hai nguồn không đổi. |
| TC-ST-TXN-006 | Bank 10 triệu; chi 11 triệu hôm nay | Từ chối; không TXN, bank 10 triệu, BUD/RPT không đổi | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 084814-361 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: Bank 10 triệu; chi 11 triệu hôm nay; sau thao tác kiểm tra kết quả: Từ chối; không TXN, bank 10 triệu, BUD/RPT không đổi. |
| TC-ST-TXN-007 | Chọn bank làm nguồn đi và thử chọn chính bank làm đích | Không cho chuyển; không TXN, số dư không đổi | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 084814-361 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: Chọn bank làm nguồn đi và thử chọn chính bank làm đích; sau thao tác kiểm tra kết quả: Không cho chuyển; không TXN, số dư không đổi. |
| TC-ST-TXN-008 | Chi 0 từ bank hôm nay | Không cho lưu; không TXN, số dư không đổi | P2 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: Chi 0 từ bank hôm nay; sau thao tác kiểm tra kết quả: Không cho lưu; không TXN, số dư không đổi. |
| TC-ST-TXN-009 | Ngân sách 5 triệu, không phân bổ, còn 10 ngày inclusive; tạo chi 500k rồi sửa thành 800k | Bank 9.2 triệu, BUD/RPT 800k; mức mỗi ngày 450k trước sửa và 420k sau sửa | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 090450-212 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: Ngân sách 5 triệu, không phân bổ, còn 10 ngày inclusive; tạo chi 500k rồi sửa thành 800k; sau thao tác kiểm tra kết quả: Bank 9.2 triệu, BUD/RPT 800k; mức mỗi ngày 450k trước sửa và 420k sau sửa. |
| TC-ST-TXN-010 | sửa chi 500k thành 200k | bank 9.8 triệu, BUD RPT 200k | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: sửa chi 500k thành 200k; sau thao tác kiểm tra kết quả: bank 9.8 triệu, BUD RPT 200k. |
| TC-ST-TXN-011 | đổi nguồn chi 500k sang CASH | bank 10 triệu CASH 1.5 triệu | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | FAIL — DEF-TXN-002 — 090658-419 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: đổi nguồn chi 500k sang CASH; sau thao tác kiểm tra kết quả: bank 10 triệu CASH 1.5 triệu. |
| TC-ST-TXN-012 | thử đổi loại | không cho phép | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: thử đổi loại; sau thao tác kiểm tra kết quả: không cho phép. |
| TC-ST-TXN-013 | sửa giao dịch đã hủy | không cho phép | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: sửa giao dịch đã hủy; sau thao tác kiểm tra kết quả: không cho phép. |
| TC-ST-TXN-014 | hủy thu 8 triệu | bank về 10 triệu | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: hủy thu 8 triệu; sau thao tác kiểm tra kết quả: bank về 10 triệu. |
| TC-ST-TXN-015 | hủy chi 500k | bank 10 triệu BUD RPT về 0 | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 090911-936 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: hủy chi 500k; sau thao tác kiểm tra kết quả: bank 10 triệu BUD RPT về 0. |
| TC-ST-TXN-016 | hủy chuyển 2 triệu | bank 10 triệu CASH 2 triệu | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: hủy chuyển 2 triệu; sau thao tác kiểm tra kết quả: bank 10 triệu CASH 2 triệu. |
| TC-ST-TXN-017 | hủy thu 5 triệu khi đầu kỳ 2 triệu và chi 6 triệu | từ chối, số dư 1 triệu | P3 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 091114-558 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: hủy thu 5 triệu khi đầu kỳ 2 triệu và chi 6 triệu; sau thao tác kiểm tra kết quả: từ chối, số dư 1 triệu. |
| TC-ST-TXN-018 | từ chối xác nhận hủy | không đổi | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: từ chối xác nhận hủy; sau thao tác kiểm tra kết quả: không đổi. |
| TC-ST-TXN-019 | hủy lần hai | không đổi | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: hủy lần hai; sau thao tác kiểm tra kết quả: không đổi. |
| TC-ST-TXN-020 | thu ngày quá khứ | có hiệu lực | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: thu ngày quá khứ; sau thao tác kiểm tra kết quả: có hiệu lực. |
| TC-ST-TXN-021 | thu tương lai | số dư hiện tại không đổi | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: thu tương lai; sau thao tác kiểm tra kết quả: số dư hiện tại không đổi. |
| TC-ST-TXN-022 | chi tương lai | số dư hiện tại không đổi | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: chi tương lai; sau thao tác kiểm tra kết quả: số dư hiện tại không đổi. |
| TC-ST-TXN-023 | đến thời điểm chi tương lai | giảm đúng một lần | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: đến thời điểm chi tương lai; sau thao tác kiểm tra kết quả: giảm đúng một lần. |
| TC-ST-TXN-024 | đổi chi thực tế ra tương lai ngoài kỳ BUD | hoàn hiệu lực | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: đổi chi thực tế ra tương lai ngoài kỳ BUD; sau thao tác kiểm tra kết quả: hoàn hiệu lực. |
| TC-ST-TXN-025 | đổi chi tương lai vào hiện tại trong kỳ BUD | áp dụng hiệu lực | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: đổi chi tương lai vào hiện tại trong kỳ BUD; sau thao tác kiểm tra kết quả: áp dụng hiệu lực. |
| TC-ST-TXN-026 | hủy chi tương lai | số dư hiện tại không đổi | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: hủy chi tương lai; sau thao tác kiểm tra kết quả: số dư hiện tại không đổi. |
| TC-ST-TXN-027 | chi 5 triệu khi bank 10 triệu dành riêng 6 triệu | bank 5 triệu, dành riêng 6 triệu, khả dụng âm 1 triệu | P1 | Hybrid/Auto | Chọn V1 — Core/Risk-based | PASS — 091331-662 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: chi 5 triệu khi bank 10 triệu dành riêng 6 triệu; sau thao tác kiểm tra kết quả: bank 5 triệu, dành riêng 6 triệu, khả dụng âm 1 triệu. |
| TC-ST-TXN-028 | hai user xem danh sách | chỉ dữ liệu bản thân | P1 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: hai user xem danh sách; sau thao tác kiểm tra kết quả: chỉ dữ liệu bản thân. |
| TC-ST-TXN-029 | xem chi tiết | đúng dữ liệu | P3 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: xem chi tiết; sau thao tác kiểm tra kết quả: đúng dữ liệu. |
| TC-ST-TXN-030 | lọc cùng ngày | đúng tập | P3 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: lọc cùng ngày; sau thao tác kiểm tra kết quả: đúng tập. |
| TC-ST-TXN-031 | lọc nhiều ngày và loại | đúng tập | P3 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: lọc nhiều ngày và loại; sau thao tác kiểm tra kết quả: đúng tập. |
| TC-ST-TXN-032 | ngày cuối trước ngày đầu | từ chối | P3 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: ngày cuối trước ngày đầu; sau thao tác kiểm tra kết quả: từ chối. |
| TC-ST-TXN-033 | lọc không kết quả | rỗng | P2 | Hybrid/Auto | Không chọn V1 — giới hạn phạm vi | NOT RUN — xem lý do TXN V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: lọc không kết quả; sau thao tác kiểm tra kết quả: rỗng. |
| TC-ST-TXN-034 | phân tích ảnh | đề xuất chưa tạo TXN | P2 | Manual/Hybrid | Hoãn BL-02 — AI | NOT RUN — Deferred to BL-02 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: phân tích ảnh; sau thao tác kiểm tra kết quả: đề xuất chưa tạo TXN. |
| TC-ST-TXN-035 | sửa số tiền đề xuất và xác nhận | lưu số tiền sửa | P2 | Manual/Hybrid | Hoãn BL-02 — AI | NOT RUN — Deferred to BL-02 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: sửa số tiền đề xuất và xác nhận; sau thao tác kiểm tra kết quả: lưu số tiền sửa. |
| TC-ST-TXN-036 | sửa ngày và danh mục đề xuất và xác nhận | lưu đúng | P2 | Manual/Hybrid | Hoãn BL-02 — AI | NOT RUN — Deferred to BL-02 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: sửa ngày và danh mục đề xuất và xác nhận; sau thao tác kiểm tra kết quả: lưu đúng. |
| TC-ST-TXN-037 | hủy đề xuất | không tạo TXN | P2 | Manual/Hybrid | Hoãn BL-02 — AI | NOT RUN — Deferred to BL-02 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: hủy đề xuất; sau thao tác kiểm tra kết quả: không tạo TXN. |
| TC-ST-TXN-038 | xác nhận đề xuất | một TXN và cập nhật số dư báo cáo | P2 | Manual/Hybrid | Hoãn BL-02 — AI | NOT RUN — Deferred to BL-02 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: xác nhận đề xuất; sau thao tác kiểm tra kết quả: một TXN và cập nhật số dư báo cáo. |
| TC-ST-TXN-039 | AI timeout | báo lỗi không tạo TXN | P2 | Manual/Hybrid | Hoãn BL-02 — AI | NOT RUN — Deferred to BL-02 | Chờ phân tích ảnh hưởng V2 | NOT RUN | Người dùng thực hiện nghiệp vụ: AI timeout; sau thao tác kiểm tra kết quả: báo lỗi không tạo TXN. |

### REC
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 | Mô tả luồng nghiệp vụ | Nhóm phối hợp | Oracle luồng mở rộng |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-ST-REC-001 | tạo lịch thu 8 triệu | lịch đúng | Chờ đối chiếu | Hybrid/Auto | Không chạy riêng — gộp REC-004 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-002 | tạo lịch chi 500k | lịch đúng | Chờ đối chiếu | Hybrid/Auto | Không chạy riêng — gộp REC-005 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-003 | đến hạn | PENDING không TXN | P2 | Hybrid/Auto | Không chạy riêng — gộp REC-004 và REC-005 | Chọn V1 — thực thi thực tế | PASS — USB | NOT RUN | — | Xem kỳ đến hạn và màn hình xác nhận nhưng không xác nhận. | REC, TXN, ACC | Kỳ PENDING, không TXN, nguồn giữ 2 triệu. 
| TC-ST-REC-004 | xác nhận thu | một TXN, bank tăng 8 triệu | P1 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Chọn V1 — thực thi thực tế | PASS — CI | NOT RUN | Người dùng tạo lịch nhận lương 8 triệu, xem kỳ đến hạn chưa ghi nhận tiền, xác nhận đã nhận lương rồi kiểm tra giao dịch và số dư. | REC, TXN, ACC | Nguồn 2 triệu; kỳ thu hôm nay 8 triệu. Trước xác nhận PENDING, 0 TXN, 2 triệu; sau xác nhận CONFIRMED, đúng một TXN thu, 10 triệu. |
| TC-ST-REC-005 | xác nhận chi | một TXN, bank giảm 500k | P1 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Chọn V1 — thực thi thực tế | PASS — USB | NOT RUN | Người dùng tạo lịch thanh toán 500k, xem kỳ đến hạn, xác nhận thanh toán rồi kiểm tra giao dịch và số dư. | REC, TXN, ACC | Nguồn 2 triệu; trước xác nhận PENDING, 0 TXN; sau xác nhận CONFIRMED, một TXN chi 500k, còn 1,5 triệu. |
| TC-ST-REC-006 | điều chỉnh số tiền khi xác nhận | TXN đúng số sửa | Chờ đối chiếu | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Chọn V1 — thực thi thực tế | PASS — CI | NOT RUN | Người dùng xác nhận hóa đơn có số tiền thực tế khác dự kiến; kiểm tra giao dịch và lịch gốc. | REC, TXN, ACC | Lịch 500k, sửa khi xác nhận thành 300k; một TXN 300k, lịch vẫn 500k, nguồn 2 triệu còn 1,7 triệu. |
| TC-ST-REC-007 | Kỳ chi PENDING 500k, nguồn chỉ có 100k; xác nhận | Từ chối; kỳ PENDING, không TXN, số dư 100k | P1 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Chọn V1 — thực thi thực tế | PARTIAL — script PASS, chưa bổ sung tiền/xác nhận lại | NOT RUN | Người dùng thanh toán khi thiếu tiền, nhận thông báo từ chối, bổ sung tiền rồi xác nhận lại. | REC, TXN, ACC | Nguồn 100k, kỳ 500k; từ chối giữ PENDING và 100k; bổ sung 600k rồi xác nhận, còn 200k, đúng một TXN liên kết kỳ. |
| TC-ST-REC-008 | xác nhận lại | không trùng | P1 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Chọn V1 — thực thi thực tế | PASS — CI | NOT RUN | Người dùng xác nhận kỳ chi rồi gửi lại yêu cầu cùng kỳ để kiểm tra không thanh toán hai lần. | REC, TXN, ACC | Nguồn 2 triệu, kỳ 500k; cùng ID TXN khi replay, chỉ một TXN hiệu lực, còn 1,5 triệu. |
| TC-ST-REC-009 | hủy TXN liên kết | PENDING, hoàn số dư và BUD | P1 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Không chọn thực thi V1 — Luồng hủy và xác nhận lại chưa thực thi ST; giữ rủi ro hồi quy | NOT RUN — Not Selected | NOT RUN | Người dùng xác nhận khoản chi, hủy giao dịch liên kết do nhầm lẫn, sau đó xác nhận lại kỳ. | REC, TXN, ACC, BUD | Nguồn 2 triệu, kỳ 500k; xác nhận còn 1,5 triệu; hủy hoàn 2 triệu, kỳ PENDING và ngân sách hoàn hiệu lực; xác nhận lại còn 1,5 triệu, đúng một TXN hiệu lực. |
| TC-ST-REC-010 | xác nhận lại sau hủy | một TXN hiệu lực | P1 | Hybrid/Auto | Không chạy riêng — gộp REC-009 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-011 | skip pending | không TXN | P2 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Không chọn thực thi V1 — Luồng skip/reopen chưa thực thi ST; giữ rủi ro trạng thái | NOT RUN — Not Selected | NOT RUN | Người dùng bỏ qua kỳ chưa thanh toán, đổi quyết định, mở lại và xác nhận. | REC, TXN, ACC | SKIPPED không TXN, mở lại PENDING, xác nhận CONFIRMED một TXN chi 500k, nguồn 2 triệu còn 1,5 triệu. |
| TC-ST-REC-012 | skip confirmed | không cho phép | P2 | Hybrid/Auto | Không chọn ST V1 — kiểm tra trạng thái ở IT | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-013 | skip suppressed | không cho phép | P2 | Hybrid/Auto | Không chọn ST V1 — kiểm tra trạng thái ở IT | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-014 | reopen skipped | PENDING | P2 | Hybrid/Auto | Không chạy riêng — gộp REC-011 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-015 | sửa số tiền chu kỳ nguồn | giữ snapshot đến hạn quá hạn và lịch sử | P2 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Không chọn thực thi V1 — Luồng sửa/pause/resume chưa thực thi ST; giữ rủi ro snapshot | NOT RUN — Not Selected | NOT RUN | Người dùng sửa lịch, tạm dừng rồi tiếp tục; kiểm tra kỳ đã đến hạn và kỳ tương lai. | REC, ACC | Giữ snapshot kỳ đến hạn và lịch sử; kỳ tương lai phản ánh sửa lịch, pause SUPPRESSED, resume không sinh bù; kiểm tra loại không đổi nếu UI cho thử. |
| TC-ST-REC-016 | đổi loại | không cho phép | P2 | Hybrid/Auto | Không chạy riêng — gộp REC-015 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-017 | pause | giữ kỳ đến hạn quá hạn, suppress tương lai | P2 | Hybrid/Auto | Không chạy riêng — gộp REC-015 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-018 | resume | không tạo bù | P2 | Hybrid/Auto | Không chạy riêng — gộp REC-015 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-019 | hai user xem lịch chi tiết và kỳ | đúng chủ và lịch | P1 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Không chọn thực thi V1 — Ưu tiên kiểm tra quyền sở hữu ở SEC; chưa xác nhận kết quả | NOT RUN — Not Selected | NOT RUN | Người dùng A tạo lịch, đăng xuất; B đăng nhập và kiểm tra không xem hay thao tác được lịch và kỳ của A. | AUT, REC | Danh sách B không chứa dữ liệu A; truy cập trực tiếp bị từ chối; dữ liệu A không đổi. |
| TC-ST-REC-020 | xem forecast | thu chi riêng, không đổi số dư | P2 | Hybrid/Auto | Không chạy riêng — gộp REC-021 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-021 | xác nhận kỳ rồi forecast | không trùng | P2 | Hybrid/Auto | Chọn V1 — luồng nghiệp vụ | Không chọn thực thi V1 — Forecast chưa thực thi ST; giữ rủi ro dự báo | NOT RUN — Not Selected | NOT RUN | Người dùng tạo lịch thu chi, xem dự báo đủ/thiếu tiền, xác nhận kỳ rồi xem lại dự báo. | REC, ACC, TXN | Dự báo không đổi số dư thật; cảnh báo đúng nguồn thiếu tiền, không cảnh báo nguồn đủ; sau xác nhận không tính trùng kỳ và TXN. |
| TC-ST-REC-022 | forecast thiếu tiền | cảnh báo | P2 | Hybrid/Auto | Không chạy riêng — gộp REC-021 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-023 | forecast đủ tiền | không cảnh báo | P2 | Hybrid/Auto | Không chạy riêng — gộp REC-021 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |
| TC-ST-REC-024 | Kỳ chi 500k PENDING; hai client cùng user, điều phối confirm/cancel và đọc forecast trong các trạng thái commit | Forecast tương ứng trạng thái nhất quán, không cộng trùng kỳ và TXN; lưu thứ tự request/commit | P1 | Hybrid/Auto | Không chọn ST V1 — giữ IT đồng thời, rủi ro DEF-REC-001 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN | — | — | — |


REC: 10 luồng chọn V1, 14 ca giữ lịch sử không chạy riêng. Oracle mở rộng là yêu cầu thiết kế bổ sung, không thay thế expected cũ. Chưa có kết quả thực thi; script 003–008 cần sửa theo phạm vi mới. REC-024 giữ rủi ro đồng thời ở IT, không coi forecast tuần tự là minh chứng thay thế. RTM cần đối soát điều kiện thực sự được kiểm chứng trước khi đóng nhóm.

### BUD
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|
| TC-ST-BUD-001 | tạo ngân sách 5 triệu | còn 5 triệu, 0% | P2 | Hybrid/Auto | Chọn V1 — Core; responsive risk DEF-BUD-005 | FAIL — DEF-BUD-005 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-002 | tạo trùng kỳ | từ chối | P2 | Hybrid/Auto | Chọn V1 — Core; overlap | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-003 | tạo kỳ liền kề | thành công | P2 | Hybrid/Auto | Không chọn V1 — IT kiểm tra kỳ liền kề; ưu tiên trùng kỳ | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-004 | chi 3 triệu | 60% còn 2 triệu không cảnh báo | P2 | Hybrid/Auto | Chọn V1 — Core/Risk; DEF-BUD-006 | FAIL — DEF-BUD-006 (hybrid diagnostic) | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-005 | chi 4 triệu | 80% cảnh báo | P3 | Hybrid/Auto | Chọn V1 — Core; threshold | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-006 | chi 4.5 triệu | 90% cảnh báo | P3 | Hybrid/Auto | Không chọn V1 — 90% cùng lớp cảnh báo với 005 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-007 | chi 5 triệu | 100% cảnh báo vượt | P2 | Hybrid/Auto | Chọn V1 — Core; exact limit | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-008 | chi 6 triệu | 120% còn âm 1 triệu | P2 | Hybrid/Auto | Chọn V1 — Risk; overspend | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-009 | sửa tên hạn mức | giữ chi thực tế | P2 | Hybrid/Auto | Chọn V1 — Core; edit | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-010 | sửa kỳ | tính lại chi đúng kỳ | P2 | Hybrid/Auto | Chọn V1 — Risk; period recalculation | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-011 | ngừng ngân sách | INACTIVE giữ lịch sử và số dư | P1 | Hybrid/Auto | Chọn V1 — Core; deactivate | PASS | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-012 | phân bổ 2 triệu chi 1 triệu | khả dụng 3 triệu còn 2 triệu | P2 | Hybrid/Auto | Không chọn V1 — Ưu tiên mất cân đối 015 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-013 | phân bổ 6 triệu | khả dụng âm 1 triệu | P2 | Hybrid/Auto | Không chọn V1 — IT kiểm tra phân bổ vượt hạn mức; ưu tiên 015 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-014 | phân bổ 2 triệu chi 3 triệu | còn 0 không cảnh báo mất cân đối chỉ vì 0 | P2 | Hybrid/Auto | Không chọn V1 — IT kiểm tra biên 0; ưu tiên 015 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-015 | phân bổ 2 triệu chi 4 triệu | còn âm 1 triệu cảnh báo | P2 | Hybrid/Auto | Chọn V1 — Risk; SAV allocation | PARTIAL — API PASS; UI chưa xác minh | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-BUD-016 | hai user tra cứu | đúng chủ | P1 | Hybrid/Auto | Không chọn V1 — Phân quyền đã có IT; chờ rà phạm vi V2 | NOT RUN — Not Selected | Chờ phân tích ảnh hưởng V2 | NOT RUN |

### SAV
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|
| TC-ST-SAV-001 | tạo mục tiêu 3 triệu | IN_PROGRESS, tích lũy 0 | P2 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký SAV | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-002 | tạo không khả thi | thành công và cảnh báo | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-003 | tăng mục tiêu | cập nhật thiếu và phân bổ | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-004 | giảm mục tiêu bằng tích lũy | thiếu 0 | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-005 | giảm dưới tích lũy | từ chối | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký SAV | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-006 | bắt đầu tương lai | số ngày từ ngày bắt đầu đến hạn inclusive | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-007 | đóng góp 1 triệu | tích lũy 1 triệu, bank không đổi khả dụng giảm, tỷ lệ 33.33% | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký SAV | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-008 | đóng góp bằng khả dụng | khả dụng 0 | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-009 | Mục tiêu thiếu 3 triệu, nguồn khả dụng 1 triệu; đóng góp 1000000.01 | Từ chối; tích lũy, dành riêng, khả dụng và lịch sử không đổi | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký SAV | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-010 | đóng góp đúng phần thiếu | 100% vẫn ACTIVE | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-011 | Mục tiêu thiếu 1 triệu, nguồn khả dụng 10 triệu; đóng góp 1000000.01 | Từ chối; không thêm đóng góp, số dư và dành riêng không đổi | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-012 | giải phóng một phần | tăng khả dụng không thu nhập, giữ gốc và liên kết | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký SAV | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-013 | giải phóng nhiều lần đến hết | tổng đúng gốc | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-014 | Đóng góp gốc 1 triệu, đã giải phóng 400k; thử giải phóng 600000.01 | Từ chối; tổng giải phóng vẫn 400k, còn dành riêng 600k | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-015 | hai mục tiêu cùng nguồn | tổng dành riêng đúng | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-016 | hoàn thành chưa đủ | từ chối | P1 | Hybrid/Auto | Đã chọn V1 | FAIL — DEF-SAV-003 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-017 | hoàn thành chi đúng 3 triệu | COMPLETED, bank 7 triệu, dành riêng 0, tiến độ 100%, tích lũy 0 | P1 | Hybrid/Auto | Đã chọn V1 | FAIL — DEF-SAV-003 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-018 | hoàn thành chi 2.5 triệu | bank 7.5 triệu, dành riêng 0, BUD RPT chi 2.5 triệu | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-019 | hoàn thành nhiều khoản nhiều nguồn | đúng từng nguồn | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-020 | chi vượt dành riêng một nguồn | rollback toàn bộ | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-021 | xác nhận hoàn thành lại | không trùng | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-022 | hoàn thành chi tương lai | COMPLETED và giải phóng ngay, chi hiệu lực đúng ngày | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-023 | hủy mục tiêu nhiều nguồn | giải phóng hết, không thu nhập | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký SAV | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-024 | hủy lại | không trùng | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-025 | mục tiêu COMPLETED | không đóng góp sửa hủy | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-026 | mục tiêu CANCELLED | không đóng góp sửa | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-027 | sửa hủy TXN hoàn thành | không cho phép | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-028 | quá hạn chưa đủ | OVERDUE cảnh báo | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-029 | khả dụng ngân sách âm | AT_RISK nếu không NOT_FEASIBLE | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-030 | phân bổ bằng hạn mức còn 0 | không cảnh báo chỉ vì 0 | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-031 | sửa thành không khả thi | vẫn thành công nếu hợp lệ | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-032 | hạn hôm nay | một ngày | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-033 | xem đề xuất | đúng trạng thái, WANT trước ESSENTIAL | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-SAV-034 | hai user xem danh sách chi tiết lịch sử | đúng chủ | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — không chọn | Chờ phân tích ảnh hưởng V2 | NOT RUN |

### RPT
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|
| TC-ST-RPT-001 | tổng tài sản ACTIVE | đúng tổng số dư dành riêng khả dụng | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký RPT V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-002 | đổi kỳ | snapshot hiện tại không đổi | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký RPT V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-003 | thu 8 triệu chi 2 triệu chuyển 2 triệu, thêm thu chi ngoài kỳ, chi hủy và tương lai | tổng thu 8 triệu chi 2 triệu net 6 triệu | P2 | Hybrid/Auto | Đã chọn V1 | PARTIAL thiết kế — script PASS; xem giới hạn RPT V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-004 | thu nhỏ hơn chi | net âm đúng | P2 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký RPT V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-005 | thu bằng chi | net 0 | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-006 | chọn ngày tuần tháng | nhóm theo ngày | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-007 | chọn năm | nhóm theo tháng | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-008 | ngày không giao dịch | điểm 0 | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-009 | kỳ rỗng | chuỗi 0 tỷ trọng 0 | P2 | Hybrid/Auto | Đã chọn V1 | PARTIAL thiết kế — script PASS; xem giới hạn RPT V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-010 | cha và con có chi | không trùng, trực tiếp và tổng hợp đúng, tỷ trọng cắt 2 chữ số | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-011 | báo cáo theo nguồn | thu chi chuyển vào ra đúng | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-012 | nguồn ngừng | lịch sử vẫn tính | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký RPT V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-013 | danh mục ngừng | lịch sử vẫn tính | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-014 | ngân sách giao kỳ và ngoài kỳ, ACTIVE INACTIVE | chọn đúng và tính theo kỳ riêng | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-015 | tiến độ mục tiêu | khớp chi tiết, hoàn thành 100% tích lũy 0 | P1 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký RPT V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-016 | giao dịch gần đây 0,1, hơn 5 và dữ liệu phân trang | tối đa 5 hợp lệ | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-017 | kỳ sắp tới đến hạn quá hạn hơn 3 và fallback | tối đa 3 phù hợp | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-018 | thực tế và forecast REC | không trộn trùng | P2 | Hybrid/Auto | Đã chọn V1 | PASS — xem nhật ký RPT V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-019 | biểu đồ tích lũy | đúng đầu kỳ, tăng giảm và ngày trống | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-020 | đóng góp tương lai | tích lũy hiện tại tăng, biểu đồ đúng ngày | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-021 | Ngân sách 5 triệu ngưỡng 80%, chi 4.25 triệu, không mục tiêu; sau đó fixture có cảnh báo mục tiêu, REC, dành riêng | Fixture đầu có đúng 1 cảnh báo ngân sách; fixture sau đủ nhóm theo dữ liệu, không đếm trùng | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-022 | không cảnh báo | từng nhóm 0 | P3 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-023 | đổi kỳ liên tục | response cũ không ghi đè | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-024 | không nguồn phù hợp | tổng 0 | P1 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-RPT-025 | Clock kiểm thử cố định T; tạo thu 100k có thời điểm T, đọc báo cáo tại T | Thu thực tế 100k, future count 0 | P2 | Hybrid/Auto | Not Selected V1 | NOT RUN — ngoài phạm vi chọn V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |

### REL
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|
| TC-ST-REL-001 | mất mạng trước commit | không báo thành công giả | P1 | Hybrid/Auto | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-002 | Chi 500k; proxy chuyển request đến backend, xác nhận DB commit rồi ngắt response | UI thông báo chưa xác định, hướng dẫn đối chiếu; DB đúng một TXN, bank 9.5 triệu | P1 | Hybrid/Auto | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-003 | Tái hiện mất response sau commit; kết nối lại và kiểm tra danh sách trước khi gửi lại | Đọc đúng TXN đã lưu, không gửi trùng; nếu chưa commit thì retry tạo đúng một TXN | P1 | Hybrid/Auto | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-004 | nhấn lưu liên tục | một request | P1 | Hybrid/Auto | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-005 | mất mạng khi nhập và lưu | giữ form | P3 | Hybrid/Auto | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-006 | timeout | giữ form | P3 | Hybrid/Auto | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-007 | HTTP 500 | giữ form và báo lỗi | P3 | Hybrid/Auto | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-008 | backend phục hồi | đọc đúng trạng thái | P1 | Hybrid/Auto | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-009 | đối chiếu tiền DB API UI | nhất quán | P2 | Hybrid/Auto | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-REL-010 | nhấn đăng ký liên tục | không tạo trùng user CASH danh mục | P1 | Hybrid/Auto | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |

### USA
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|
| TC-ST-USA-001 | từ chối xác nhận hủy mục tiêu | không đổi | P1 | Manual/Hybrid | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-USA-002 | từ chối xác nhận giải phóng | không đổi | P1 | Manual/Hybrid | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-USA-003 | lỗi tải | không giả rỗng | P2 | Manual/Hybrid | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-USA-004 | retry tải | đúng dữ liệu | P2 | Manual/Hybrid | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-USA-005 | back từ chi tiết TXN | đúng màn hình | P3 | Manual/Hybrid | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-USA-006 | điều hướng 5 tab | đúng màn hình | P3 | Manual/Hybrid | Ứng viên chạy baseline | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-USA-007 | tiền giá trị biên | không sai chữ số | P3 | Manual/Hybrid | Ứng viên chạy baseline | NOT RUN — chờ rà soát phạm vi BL-02 | Chờ phân tích ảnh hưởng V2 | NOT RUN |

### COM
| TC | Thao tác / dữ liệu riêng | Expected | Ưu tiên theo condition | Phương thức dự kiến | Lựa chọn | KQ V1 | Phương án V2 | KQ V2 |
|---|---|---|---|---|---|---|---|---|
| TC-ST-COM-001 | API24 cài chạy smoke | không crash | P2 | Manual/Hybrid | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-002 | API30 cài chạy smoke | không crash | P2 | Manual/Hybrid | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-003 | API33 cài chạy smoke | không crash | P2 | Manual/Hybrid | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-004 | API36 cài chạy smoke | không crash | P2 | Manual/Hybrid | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-005 | API23 cài APK | bị từ chối | P2 | Manual/Hybrid | Ứng viên hoãn; chưa duyệt | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-006 | ARM64 cài chạy | thành công | P2 | Manual/Hybrid | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-007 | x86_64 cài chạy | thành công | P2 | Manual/Hybrid | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-008 | 360x800 xác thực | không tràn | P2 | Manual/Hybrid | Ứng viên hoãn; chưa duyệt | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-009 | 393x852 xác thực | không tràn | P2 | Manual/Hybrid | Chờ năng lực môi trường | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |
| TC-ST-COM-010 | 412x917 xác thực | không tràn | P2 | Manual/Hybrid | Ứng viên hoãn; chưa duyệt | NOT RUN — chuẩn bị V1 | Chờ phân tích ảnh hưởng V2 | NOT RUN |

## RTM bổ sung — BP ↔ TC-ST (28/12/2026)

Nguồn BP: [tổng quan](00a-system-overview.md#6-quy-trình-nghiệp-vụ-chính), [BL](01-business-list.md), [FL](02-function-list.md). Ánh xạ dưới đây theo thao tác và expected của danh mục thiết kế, không phải xác nhận oracle thực thi. Mỗi TC có thể kiểm tra một phần BP; không suy rộng PASS sang toàn BP. TC phi chức năng không có nghiệp vụ cụ thể trong thiết kế ghi — (truy vết NFR tại RTM điều kiện). Giữ nguyên ID, verdict, evidence và phạm vi BL-01; Google FE/AI ST chưa chạy, IT V2 quản lý riêng. Không yêu cầu chạy thêm chỉ vì mở rộng danh mục BP.

| TC | BP liên quan theo thiết kế | Căn cứ (thao tác → expected) |
|---|---|---|
| TC-ST-AUT-001 | BP01 | register email mới → một user, CASH và danh mục mặc định |
| TC-ST-AUT-002 | BP01 | register email trùng → từ chối không tạo thêm |
| TC-ST-AUT-003 | BP02 | login đúng → phiên hợp lệ và hồ sơ đúng |
| TC-ST-AUT-004 | BP02 | login sai mật khẩu → không phiên |
| TC-ST-AUT-005 | BP02 | login email không tồn tại → không phiên |
| TC-ST-AUT-006 | BP17 | sửa tên và thử đổi email → tên mới, email giữ nguyên |
| TC-ST-AUT-007 | BP02, BP17 | đổi mật khẩu → mật khẩu mới dùng được, cũ không |
| TC-ST-AUT-008 | BP02 | logout rồi login → phiên cũ thu hồi, không nhân bản dữ liệu |
| TC-ST-AUT-009 | BP02, BP17 | User A đã login; nhập mật khẩu hiện tại sai, mật khẩu mới hợp lệ và xác nhận đúng → Không đổi mật khẩu; đăng nhập lại bằng mật khẩu cũ thành công |
| TC-ST-AUT-010 | BP01 | Đăng ký email mới, mật khẩu hợp lệ nhưng xác nhận khác → Không tạo user/CASH/danh mục; báo trường xác nhận |
| TC-ST-AUT-011 | BP16 | Google đăng ký → đúng một user |
| TC-ST-AUT-012 | BP16 | Google login → đúng user |
| TC-ST-ACC-001 | BP18 | tạo REGULAR số dư 10 triệu → số dư và khả dụng 10 triệu |
| TC-ST-ACC-002 | BP18 | sửa tên và số dư đầu trước giao dịch → lưu đúng, loại không đổi |
| TC-ST-ACC-003 | BP18 | sửa số dư đầu sau giao dịch → không cho phép |
| TC-ST-ACC-004 | BP07 | ngừng CASH → không cho phép |
| TC-ST-ACC-005 | BP07 | ngừng nguồn thường → giữ lịch sử, không dùng cho TXN REC SAV mới |
| TC-ST-ACC-006 | BP18, BP07 | kích hoạt lại → dùng được |
| TC-ST-ACC-007 | BP18 | tạo SAVINGS số dư 5 triệu → số dư và khả dụng đúng |
| TC-ST-ACC-008 | BP18 | Tạo nguồn A ngân hàng X số tài khoản 123456789; tạo nguồn B cùng ngân hàng và số tài khoản → Từ chối nguồn B; chỉ một nguồn tồn tại |
| TC-ST-ACC-009 | BP18 | Có nguồn ACTIVE và INACTIVE; trì hoãn response bộ lọc đầu, đổi sang bộ lọc cuối rồi trả response đầu → Loading kết thúc; chỉ hiển thị tập nguồn đúng bộ lọc cuối |
| TC-ST-ACC-010 | BP18 | Tạo REGULAR với tên, ngân hàng, số tài khoản hợp lệ; xóa số dư mặc định 0 rồi lưu → Tạo thành công, số dư và khả dụng 0 |
| TC-ST-CAT-001 | BP19 | tạo cây ba cấp → đúng cha, loại và cây |
| TC-ST-CAT-002 | BP19 | chuyển gốc có con dưới gốc khác → giữ cây con |
| TC-ST-CAT-003 | BP19 | thử tạo chu trình → không cho chọn cha sai |
| TC-ST-CAT-004 | BP19 | sửa tên icon spending nature → lưu đúng |
| TC-ST-CAT-005 | BP19 | thử đổi loại → không cho phép |
| TC-ST-CAT-006 | BP07 | ngừng danh mục → giữ lịch sử, không dùng mới |
| TC-ST-CAT-007 | BP04 | chọn danh mục sai loại → không cho phép |
| TC-ST-TXN-001 | BP03 | thu 8 triệu → bank 18 triệu, một giao dịch |
| TC-ST-TXN-002 | BP04 | chi 500k → bank 9.5 triệu, BUD RPT tăng 500k |
| TC-ST-TXN-003 | BP05 | chuyển 2 triệu → bank 8 triệu CASH 4 triệu, tổng 12 triệu, không danh mục |
| TC-ST-TXN-004 | BP05 | chuyển hết 10 triệu → nguồn đi 0 |
| TC-ST-TXN-005 | BP05 | chuyển 10000000.01 → từ chối, hai nguồn không đổi |
| TC-ST-TXN-006 | BP04 | Bank 10 triệu; chi 11 triệu hôm nay → Từ chối; không TXN, bank 10 triệu, BUD/RPT không đổi |
| TC-ST-TXN-007 | BP05 | Chọn bank làm nguồn đi và thử chọn chính bank làm đích → Không cho chuyển; không TXN, số dư không đổi |
| TC-ST-TXN-008 | BP04 | Chi 0 từ bank hôm nay → Không cho lưu; không TXN, số dư không đổi |
| TC-ST-TXN-009 | BP04, BP06, BP22 | Ngân sách 5 triệu, không phân bổ, còn 10 ngày inclusive; tạo chi 500k rồi sửa thành 800k → Bank 9.2 triệu, BUD/RPT 800k; mức mỗi ngày 450k trước sửa và 420k sau sửa |
| TC-ST-TXN-010 | BP06 | sửa chi 500k thành 200k → bank 9.8 triệu, BUD RPT 200k |
| TC-ST-TXN-011 | BP06 | đổi nguồn chi 500k sang CASH → bank 10 triệu CASH 1.5 triệu |
| TC-ST-TXN-012 | BP06 | thử đổi loại → không cho phép |
| TC-ST-TXN-013 | BP06 | sửa giao dịch đã hủy → không cho phép |
| TC-ST-TXN-014 | BP06 | hủy thu 8 triệu → bank về 10 triệu |
| TC-ST-TXN-015 | BP06 | hủy chi 500k → bank 10 triệu BUD RPT về 0 |
| TC-ST-TXN-016 | BP06 | hủy chuyển 2 triệu → bank 10 triệu CASH 2 triệu |
| TC-ST-TXN-017 | BP06 | hủy thu 5 triệu khi đầu kỳ 2 triệu và chi 6 triệu → từ chối, số dư 1 triệu |
| TC-ST-TXN-018 | BP06 | từ chối xác nhận hủy → không đổi |
| TC-ST-TXN-019 | BP06 | hủy lần hai → không đổi |
| TC-ST-TXN-020 | BP03 | thu ngày quá khứ → có hiệu lực |
| TC-ST-TXN-021 | BP08 | thu tương lai → số dư hiện tại không đổi |
| TC-ST-TXN-022 | BP08 | chi tương lai → số dư hiện tại không đổi |
| TC-ST-TXN-023 | BP08 | đến thời điểm chi tương lai → giảm đúng một lần |
| TC-ST-TXN-024 | BP06, BP08 | đổi chi thực tế ra tương lai ngoài kỳ BUD → hoàn hiệu lực |
| TC-ST-TXN-025 | BP06, BP08 | đổi chi tương lai vào hiện tại trong kỳ BUD → áp dụng hiệu lực |
| TC-ST-TXN-026 | BP06, BP08 | hủy chi tương lai → số dư hiện tại không đổi |
| TC-ST-TXN-027 | BP04 | chi 5 triệu khi bank 10 triệu dành riêng 6 triệu → bank 5 triệu, dành riêng 6 triệu, khả dụng âm 1 triệu |
| TC-ST-TXN-028 | BP20 | hai user xem danh sách → chỉ dữ liệu bản thân |
| TC-ST-TXN-029 | BP20 | xem chi tiết → đúng dữ liệu |
| TC-ST-TXN-030 | BP20 | lọc cùng ngày → đúng tập |
| TC-ST-TXN-031 | BP20 | lọc nhiều ngày và loại → đúng tập |
| TC-ST-TXN-032 | BP20 | ngày cuối trước ngày đầu → từ chối |
| TC-ST-TXN-033 | BP20 | lọc không kết quả → rỗng |
| TC-ST-TXN-034 | BP15 | phân tích ảnh → đề xuất chưa tạo TXN |
| TC-ST-TXN-035 | BP15 | sửa số tiền đề xuất và xác nhận → lưu số tiền sửa |
| TC-ST-TXN-036 | BP15 | sửa ngày và danh mục đề xuất và xác nhận → lưu đúng |
| TC-ST-TXN-037 | BP15 | hủy đề xuất → không tạo TXN |
| TC-ST-TXN-038 | BP15 | xác nhận đề xuất → một TXN và cập nhật số dư báo cáo |
| TC-ST-TXN-039 | BP15 | AI timeout → báo lỗi không tạo TXN |
| TC-ST-REC-001 | BP21 | tạo lịch thu 8 triệu → lịch đúng |
| TC-ST-REC-002 | BP21 | tạo lịch chi 500k → lịch đúng |
| TC-ST-REC-003 | BP09 | đến hạn → PENDING không TXN |
| TC-ST-REC-004 | BP09 | xác nhận thu → một TXN, bank tăng 8 triệu |
| TC-ST-REC-005 | BP09 | xác nhận chi → một TXN, bank giảm 500k |
| TC-ST-REC-006 | BP09 | điều chỉnh số tiền khi xác nhận → TXN đúng số sửa |
| TC-ST-REC-007 | BP09 | Kỳ chi PENDING 500k, nguồn chỉ có 100k; xác nhận → Từ chối; kỳ PENDING, không TXN, số dư 100k |
| TC-ST-REC-008 | BP09 | xác nhận lại → không trùng |
| TC-ST-REC-009 | BP09, BP06 | hủy TXN liên kết → PENDING, hoàn số dư và BUD |
| TC-ST-REC-010 | BP09 | xác nhận lại sau hủy → một TXN hiệu lực |
| TC-ST-REC-011 | BP21 | skip pending → không TXN |
| TC-ST-REC-012 | BP21 | skip confirmed → không cho phép |
| TC-ST-REC-013 | BP21 | skip suppressed → không cho phép |
| TC-ST-REC-014 | BP21 | reopen skipped → PENDING |
| TC-ST-REC-015 | BP10 | sửa số tiền chu kỳ nguồn → giữ snapshot đến hạn quá hạn và lịch sử |
| TC-ST-REC-016 | BP10 | đổi loại → không cho phép |
| TC-ST-REC-017 | BP10 | pause → giữ kỳ đến hạn quá hạn, suppress tương lai |
| TC-ST-REC-018 | BP10 | resume → không tạo bù |
| TC-ST-REC-019 | BP21 | hai user xem lịch chi tiết và kỳ → đúng chủ và lịch |
| TC-ST-REC-020 | BP21 | xem forecast → thu chi riêng, không đổi số dư |
| TC-ST-REC-021 | BP21 | xác nhận kỳ rồi forecast → không trùng |
| TC-ST-REC-022 | BP21 | forecast thiếu tiền → cảnh báo |
| TC-ST-REC-023 | BP21 | forecast đủ tiền → không cảnh báo |
| TC-ST-REC-024 | BP21 | Kỳ chi 500k PENDING; hai client cùng user, điều phối confirm/cancel và đọc forecast trong các trạng thái commit → Forecast tương ứng trạng thái nhất quán, không cộng trùng kỳ và TXN; lưu thứ tự request/commit |
| TC-ST-BUD-001 | BP11 | tạo ngân sách 5 triệu → còn 5 triệu, 0% |
| TC-ST-BUD-002 | BP11 | tạo trùng kỳ → từ chối |
| TC-ST-BUD-003 | BP11 | tạo kỳ liền kề → thành công |
| TC-ST-BUD-004 | BP11 | chi 3 triệu → 60% còn 2 triệu không cảnh báo |
| TC-ST-BUD-005 | BP11 | chi 4 triệu → 80% cảnh báo |
| TC-ST-BUD-006 | BP11 | chi 4.5 triệu → 90% cảnh báo |
| TC-ST-BUD-007 | BP11 | chi 5 triệu → 100% cảnh báo vượt |
| TC-ST-BUD-008 | BP11 | chi 6 triệu → 120% còn âm 1 triệu |
| TC-ST-BUD-009 | BP22 | sửa tên hạn mức → giữ chi thực tế |
| TC-ST-BUD-010 | BP22 | sửa kỳ → tính lại chi đúng kỳ |
| TC-ST-BUD-011 | BP22 | ngừng ngân sách → INACTIVE giữ lịch sử và số dư |
| TC-ST-BUD-012 | BP22 | phân bổ 2 triệu chi 1 triệu → khả dụng 3 triệu còn 2 triệu |
| TC-ST-BUD-013 | BP22 | phân bổ 6 triệu → khả dụng âm 1 triệu |
| TC-ST-BUD-014 | BP22 | phân bổ 2 triệu chi 3 triệu → còn 0 không cảnh báo mất cân đối chỉ vì 0 |
| TC-ST-BUD-015 | BP22 | phân bổ 2 triệu chi 4 triệu → còn âm 1 triệu cảnh báo |
| TC-ST-BUD-016 | BP11 | hai user tra cứu → đúng chủ |
| TC-ST-SAV-001 | BP23 | tạo mục tiêu 3 triệu → IN_PROGRESS, tích lũy 0 |
| TC-ST-SAV-002 | BP23 | tạo không khả thi → thành công và cảnh báo |
| TC-ST-SAV-003 | BP23 | tăng mục tiêu → cập nhật thiếu và phân bổ |
| TC-ST-SAV-004 | BP23 | giảm mục tiêu bằng tích lũy → thiếu 0 |
| TC-ST-SAV-005 | BP23 | giảm dưới tích lũy → từ chối |
| TC-ST-SAV-006 | BP23 | bắt đầu tương lai → số ngày từ ngày bắt đầu đến hạn inclusive |
| TC-ST-SAV-007 | BP12 | đóng góp 1 triệu → tích lũy 1 triệu, bank không đổi khả dụng giảm, tỷ lệ 33.33% |
| TC-ST-SAV-008 | BP12 | đóng góp bằng khả dụng → khả dụng 0 |
| TC-ST-SAV-009 | BP12 | Mục tiêu thiếu 3 triệu, nguồn khả dụng 1 triệu; đóng góp 1000000.01 → Từ chối; tích lũy, dành riêng, khả dụng và lịch sử không đổi |
| TC-ST-SAV-010 | BP12 | đóng góp đúng phần thiếu → 100% vẫn ACTIVE |
| TC-ST-SAV-011 | BP12 | Mục tiêu thiếu 1 triệu, nguồn khả dụng 10 triệu; đóng góp 1000000.01 → Từ chối; không thêm đóng góp, số dư và dành riêng không đổi |
| TC-ST-SAV-012 | BP23, BP12 | giải phóng một phần → tăng khả dụng không thu nhập, giữ gốc và liên kết |
| TC-ST-SAV-013 | BP23, BP12 | giải phóng nhiều lần đến hết → tổng đúng gốc |
| TC-ST-SAV-014 | BP23, BP12 | Đóng góp gốc 1 triệu, đã giải phóng 400k; thử giải phóng 600000.01 → Từ chối; tổng giải phóng vẫn 400k, còn dành riêng 600k |
| TC-ST-SAV-015 | BP12 | hai mục tiêu cùng nguồn → tổng dành riêng đúng |
| TC-ST-SAV-016 | BP13 | hoàn thành chưa đủ → từ chối |
| TC-ST-SAV-017 | BP13 | hoàn thành chi đúng 3 triệu → COMPLETED, bank 7 triệu, dành riêng 0, tiến độ 100%, tích lũy 0 |
| TC-ST-SAV-018 | BP13 | hoàn thành chi 2.5 triệu → bank 7.5 triệu, dành riêng 0, BUD RPT chi 2.5 triệu |
| TC-ST-SAV-019 | BP13 | hoàn thành nhiều khoản nhiều nguồn → đúng từng nguồn |
| TC-ST-SAV-020 | BP13 | chi vượt dành riêng một nguồn → rollback toàn bộ |
| TC-ST-SAV-021 | BP13 | xác nhận hoàn thành lại → không trùng |
| TC-ST-SAV-022 | BP13 | hoàn thành chi tương lai → COMPLETED và giải phóng ngay, chi hiệu lực đúng ngày |
| TC-ST-SAV-023 | BP13 | hủy mục tiêu nhiều nguồn → giải phóng hết, không thu nhập |
| TC-ST-SAV-024 | BP13 | hủy lại → không trùng |
| TC-ST-SAV-025 | BP13 | mục tiêu COMPLETED → không đóng góp sửa hủy |
| TC-ST-SAV-026 | BP13 | mục tiêu CANCELLED → không đóng góp sửa |
| TC-ST-SAV-027 | BP13 | sửa hủy TXN hoàn thành → không cho phép |
| TC-ST-SAV-028 | BP23 | quá hạn chưa đủ → OVERDUE cảnh báo |
| TC-ST-SAV-029 | BP23 | khả dụng ngân sách âm → AT_RISK nếu không NOT_FEASIBLE |
| TC-ST-SAV-030 | BP23 | phân bổ bằng hạn mức còn 0 → không cảnh báo chỉ vì 0 |
| TC-ST-SAV-031 | BP23 | sửa thành không khả thi → vẫn thành công nếu hợp lệ |
| TC-ST-SAV-032 | BP23 | hạn hôm nay → một ngày |
| TC-ST-SAV-033 | BP23 | xem đề xuất → đúng trạng thái, WANT trước ESSENTIAL |
| TC-ST-SAV-034 | BP23 | hai user xem danh sách chi tiết lịch sử → đúng chủ |
| TC-ST-RPT-001 | BP14, BP18 | tổng tài sản ACTIVE → đúng tổng số dư dành riêng khả dụng |
| TC-ST-RPT-002 | BP14 | đổi kỳ → snapshot hiện tại không đổi |
| TC-ST-RPT-003 | BP14 | thu 8 triệu chi 2 triệu chuyển 2 triệu, thêm thu chi ngoài kỳ, chi hủy và tương lai → tổng thu 8 triệu chi 2 triệu net 6 triệu |
| TC-ST-RPT-004 | BP14 | thu nhỏ hơn chi → net âm đúng |
| TC-ST-RPT-005 | BP14 | thu bằng chi → net 0 |
| TC-ST-RPT-006 | BP14 | chọn ngày tuần tháng → nhóm theo ngày |
| TC-ST-RPT-007 | BP14 | chọn năm → nhóm theo tháng |
| TC-ST-RPT-008 | BP14 | ngày không giao dịch → điểm 0 |
| TC-ST-RPT-009 | BP14 | kỳ rỗng → chuỗi 0 tỷ trọng 0 |
| TC-ST-RPT-010 | BP14 | cha và con có chi → không trùng, trực tiếp và tổng hợp đúng, tỷ trọng cắt 2 chữ số |
| TC-ST-RPT-011 | BP14 | báo cáo theo nguồn → thu chi chuyển vào ra đúng |
| TC-ST-RPT-012 | BP14 | nguồn ngừng → lịch sử vẫn tính |
| TC-ST-RPT-013 | BP14 | danh mục ngừng → lịch sử vẫn tính |
| TC-ST-RPT-014 | BP14 | ngân sách giao kỳ và ngoài kỳ, ACTIVE INACTIVE → chọn đúng và tính theo kỳ riêng |
| TC-ST-RPT-015 | BP14 | tiến độ mục tiêu → khớp chi tiết, hoàn thành 100% tích lũy 0 |
| TC-ST-RPT-016 | BP14 | giao dịch gần đây 0,1, hơn 5 và dữ liệu phân trang → tối đa 5 hợp lệ |
| TC-ST-RPT-017 | BP14 | kỳ sắp tới đến hạn quá hạn hơn 3 và fallback → tối đa 3 phù hợp |
| TC-ST-RPT-018 | BP14 | thực tế và forecast REC → không trộn trùng |
| TC-ST-RPT-019 | BP14 | biểu đồ tích lũy → đúng đầu kỳ, tăng giảm và ngày trống |
| TC-ST-RPT-020 | BP14 | đóng góp tương lai → tích lũy hiện tại tăng, biểu đồ đúng ngày |
| TC-ST-RPT-021 | BP14 | Ngân sách 5 triệu ngưỡng 80%, chi 4.25 triệu, không mục tiêu; sau đó fixture có cảnh báo mục tiêu, REC, dành riêng → Fixture đầu có đúng 1 cảnh báo ngân sách; fixture sau đủ nhóm theo dữ liệu, không đếm trùng |
| TC-ST-RPT-022 | BP14 | không cảnh báo → từng nhóm 0 |
| TC-ST-RPT-023 | BP14 | đổi kỳ liên tục → response cũ không ghi đè |
| TC-ST-RPT-024 | BP14, BP18 | không nguồn phù hợp → tổng 0 |
| TC-ST-RPT-025 | BP14 | Clock kiểm thử cố định T; tạo thu 100k có thời điểm T, đọc báo cáo tại T → Thu thực tế 100k, future count 0 |
| TC-ST-REL-001 | — | mất mạng trước commit → không báo thành công giả |
| TC-ST-REL-002 | BP04 | Chi 500k; proxy chuyển request đến backend, xác nhận DB commit rồi ngắt response → UI thông báo chưa xác định, hướng dẫn đối chiếu; DB đúng một TXN, bank 9.5 triệu |
| TC-ST-REL-003 | BP04 | Tái hiện mất response sau commit; kết nối lại và kiểm tra danh sách trước khi gửi lại → Đọc đúng TXN đã lưu, không gửi trùng; nếu chưa commit thì retry tạo đúng một TXN |
| TC-ST-REL-004 | — | nhấn lưu liên tục → một request |
| TC-ST-REL-005 | — | mất mạng khi nhập và lưu → giữ form |
| TC-ST-REL-006 | — | timeout → giữ form |
| TC-ST-REL-007 | — | HTTP 500 → giữ form và báo lỗi |
| TC-ST-REL-008 | — | backend phục hồi → đọc đúng trạng thái |
| TC-ST-REL-009 | — | đối chiếu tiền DB API UI → nhất quán |
| TC-ST-REL-010 | BP01 | nhấn đăng ký liên tục → không tạo trùng user CASH danh mục |
| TC-ST-USA-001 | BP13 | từ chối xác nhận hủy mục tiêu → không đổi |
| TC-ST-USA-002 | BP23 | từ chối xác nhận giải phóng → không đổi |
| TC-ST-USA-003 | — | lỗi tải → không giả rỗng |
| TC-ST-USA-004 | — | retry tải → đúng dữ liệu |
| TC-ST-USA-005 | BP20 | back từ chi tiết TXN → đúng màn hình |
| TC-ST-USA-006 | — | điều hướng 5 tab → đúng màn hình |
| TC-ST-USA-007 | — | tiền giá trị biên → không sai chữ số |
| TC-ST-COM-001 | — | API24 cài chạy smoke → không crash |
| TC-ST-COM-002 | — | API30 cài chạy smoke → không crash |
| TC-ST-COM-003 | — | API33 cài chạy smoke → không crash |
| TC-ST-COM-004 | — | API36 cài chạy smoke → không crash |
| TC-ST-COM-005 | — | API23 cài APK → bị từ chối |
| TC-ST-COM-006 | — | ARM64 cài chạy → thành công |
| TC-ST-COM-007 | — | x86_64 cài chạy → thành công |
| TC-ST-COM-008 | — | 360x800 xác thực → không tràn |
| TC-ST-COM-009 | — | 393x852 xác thực → không tràn |
| TC-ST-COM-010 | — | 412x917 xác thực → không tràn |

### Đối chiếu ngược BP → TC

| BP | TC thiết kế (không đồng nghĩa đã chạy) |
|---|---|
| BP01 | TC-ST-AUT-001, TC-ST-AUT-002, TC-ST-AUT-010, TC-ST-REL-010 |
| BP02 | TC-ST-AUT-003, TC-ST-AUT-004, TC-ST-AUT-005, TC-ST-AUT-007, TC-ST-AUT-008, TC-ST-AUT-009 |
| BP03 | TC-ST-TXN-001, TC-ST-TXN-020 |
| BP04 | TC-ST-CAT-007, TC-ST-TXN-002, TC-ST-TXN-006, TC-ST-TXN-008, TC-ST-TXN-009, TC-ST-TXN-027, TC-ST-REL-002, TC-ST-REL-003 |
| BP05 | TC-ST-TXN-003, TC-ST-TXN-004, TC-ST-TXN-005, TC-ST-TXN-007 |
| BP06 | TC-ST-TXN-009, TC-ST-TXN-010, TC-ST-TXN-011, TC-ST-TXN-012, TC-ST-TXN-013, TC-ST-TXN-014, TC-ST-TXN-015, TC-ST-TXN-016, TC-ST-TXN-017, TC-ST-TXN-018, TC-ST-TXN-019, TC-ST-TXN-024, TC-ST-TXN-025, TC-ST-TXN-026, TC-ST-REC-009 |
| BP07 | TC-ST-ACC-006, TC-ST-ACC-004, TC-ST-ACC-005, TC-ST-CAT-006 |
| BP08 | TC-ST-TXN-024, TC-ST-TXN-025, TC-ST-TXN-026, TC-ST-TXN-021, TC-ST-TXN-022, TC-ST-TXN-023 |
| BP09 | TC-ST-REC-003, TC-ST-REC-004, TC-ST-REC-005, TC-ST-REC-006, TC-ST-REC-007, TC-ST-REC-008, TC-ST-REC-009, TC-ST-REC-010 |
| BP10 | TC-ST-REC-015, TC-ST-REC-016, TC-ST-REC-017, TC-ST-REC-018 |
| BP11 | TC-ST-BUD-001, TC-ST-BUD-002, TC-ST-BUD-003, TC-ST-BUD-004, TC-ST-BUD-005, TC-ST-BUD-006, TC-ST-BUD-007, TC-ST-BUD-008, TC-ST-BUD-016 |
| BP12 | TC-ST-SAV-012, TC-ST-SAV-013, TC-ST-SAV-014, TC-ST-SAV-007, TC-ST-SAV-008, TC-ST-SAV-009, TC-ST-SAV-010, TC-ST-SAV-011, TC-ST-SAV-015 |
| BP13 | TC-ST-SAV-016, TC-ST-SAV-017, TC-ST-SAV-018, TC-ST-SAV-019, TC-ST-SAV-020, TC-ST-SAV-021, TC-ST-SAV-022, TC-ST-SAV-023, TC-ST-SAV-024, TC-ST-SAV-025, TC-ST-SAV-026, TC-ST-SAV-027, TC-ST-USA-001 |
| BP14 | TC-ST-RPT-001, TC-ST-RPT-002, TC-ST-RPT-003, TC-ST-RPT-004, TC-ST-RPT-005, TC-ST-RPT-006, TC-ST-RPT-007, TC-ST-RPT-008, TC-ST-RPT-009, TC-ST-RPT-010, TC-ST-RPT-011, TC-ST-RPT-012, TC-ST-RPT-013, TC-ST-RPT-014, TC-ST-RPT-015, TC-ST-RPT-016, TC-ST-RPT-017, TC-ST-RPT-018, TC-ST-RPT-019, TC-ST-RPT-020, TC-ST-RPT-021, TC-ST-RPT-022, TC-ST-RPT-023, TC-ST-RPT-024, TC-ST-RPT-025 |
| BP15 | TC-ST-TXN-034, TC-ST-TXN-035, TC-ST-TXN-036, TC-ST-TXN-037, TC-ST-TXN-038, TC-ST-TXN-039 |
| BP16 | TC-ST-AUT-011, TC-ST-AUT-012 |
| BP17 | TC-ST-AUT-007, TC-ST-AUT-009, TC-ST-AUT-006 |
| BP18 | TC-ST-ACC-001, TC-ST-ACC-002, TC-ST-ACC-003, TC-ST-ACC-006, TC-ST-ACC-007, TC-ST-ACC-008, TC-ST-ACC-009, TC-ST-ACC-010, TC-ST-RPT-001, TC-ST-RPT-024 |
| BP19 | TC-ST-CAT-001, TC-ST-CAT-002, TC-ST-CAT-003, TC-ST-CAT-004, TC-ST-CAT-005 |
| BP20 | TC-ST-TXN-028, TC-ST-TXN-029, TC-ST-TXN-030, TC-ST-TXN-031, TC-ST-TXN-032, TC-ST-TXN-033, TC-ST-USA-005 |
| BP21 | TC-ST-REC-001, TC-ST-REC-002, TC-ST-REC-011, TC-ST-REC-012, TC-ST-REC-013, TC-ST-REC-014, TC-ST-REC-019, TC-ST-REC-020, TC-ST-REC-021, TC-ST-REC-022, TC-ST-REC-023, TC-ST-REC-024 |
| BP22 | TC-ST-TXN-009, TC-ST-BUD-009, TC-ST-BUD-010, TC-ST-BUD-011, TC-ST-BUD-012, TC-ST-BUD-013, TC-ST-BUD-014, TC-ST-BUD-015 |
| BP23 | TC-ST-SAV-001, TC-ST-SAV-002, TC-ST-SAV-003, TC-ST-SAV-004, TC-ST-SAV-005, TC-ST-SAV-006, TC-ST-SAV-012, TC-ST-SAV-013, TC-ST-SAV-014, TC-ST-SAV-028, TC-ST-SAV-029, TC-ST-SAV-030, TC-ST-SAV-031, TC-ST-SAV-032, TC-ST-SAV-033, TC-ST-SAV-034, TC-ST-USA-002 |

Khoảng trống: BP20 chưa có ca sắp xếp riêng trong danh mục; BP16 và BP15 có thiết kế ST nhưng hoãn V2, không có kết quả ST; BP23 đề xuất điều chỉnh chỉ hoàn thành một phần theo FL. Các BP khác có TC thiết kế liên quan, không khẳng định đủ mọi nhánh BL/FL. Các kết quả thực thi xem tổng kết cuối tài liệu; cần kiểm tra assertion/evidence từng ca để xác nhận độ bao phủ thực tế.

## RTM — điều kiện ST
Ánh xạ dự kiến, chưa xác nhận bao phủ thực thi. Các dòng có TC chỉ là ứng viên truy vết; cần assertion cụ thể. Không coi điều kiện bị chặn UI là chứng minh API từ chối. FR/BR/DC/NFR lấy nguyên từ bảng điều kiện hiện hành.

| Condition | FR | BR | DC | NFR | Risk | P | TC dự kiến | Trạng thái thiết kế |
|---|---|---|---|---|---|---|---|---|
| COND-AUT-001 | FR-AUT-01 | BR-AUT-01 | DC-AUT-03, DC-AUT-04 | — | RSK-AUT-01 | P2 | TC-ST-AUT-001 | Dự kiến; cần xác nhận assertion |
| COND-AUT-002 | FR-AUT-01 | BR-AUT-01 | DC-AUT-03, DC-AUT-04 | — | RSK-AUT-01 | P2 | TC-ST-AUT-002 | Dự kiến; cần xác nhận assertion |
| COND-AUT-025 | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | RSK-AUT-03 | P2 | TC-ST-AUT-011 | Dự kiến; cần xác nhận assertion |
| COND-AUT-026 | FR-AUT-02, FR-AUT-06 | BR-AUT-01, BR-AUT-02 | DC-AUT-11 | NFR-SEC-09 | RSK-AUT-03 | P2 | TC-ST-AUT-012 | Dự kiến; cần xác nhận assertion |
| COND-AUT-031 | FR-AUT-05 | BR-AUT-02 | DC-AUT-07 | — | RSK-AUT-01 | P2 | TC-ST-AUT-003 | Dự kiến; cần xác nhận assertion |
| COND-AUT-032 | FR-AUT-05 | BR-AUT-02 | DC-AUT-07 | — | RSK-AUT-01 | P2 | TC-ST-AUT-004 | Dự kiến; cần xác nhận assertion |
| COND-AUT-033 | FR-AUT-05 | BR-AUT-02 | DC-AUT-07 | — | RSK-AUT-01 | P2 | TC-ST-AUT-005 | Dự kiến; cần xác nhận assertion |
| COND-AUT-036 | FR-AUT-09, FR-AUT-10 | BR-AUT-03, BR-AUT-04 | DC-AUT-10 | NFR-SEC-02 | RSK-SEC-01 | P1 | TC-ST-AUT-003 | Dự kiến; cần xác nhận assertion |
| COND-AUT-037 | FR-AUT-09, FR-AUT-10 | BR-AUT-03, BR-AUT-04 | DC-AUT-10 | NFR-SEC-02 | RSK-SEC-03 | P2 | TC-ST-AUT-006 | Dự kiến; cần xác nhận assertion |
| COND-AUT-038 | FR-AUT-09, FR-AUT-10 | BR-AUT-03, BR-AUT-04 | DC-AUT-10 | NFR-SEC-02 | RSK-SEC-01 | P1 | TC-ST-AUT-006 | Dự kiến; cần xác nhận assertion |
| COND-AUT-049 | FR-AUT-12 | BR-AUT-05 | DC-AUT-09 | — | RSK-AUT-01 | P2 | TC-ST-AUT-007 | Dự kiến; cần xác nhận assertion |
| COND-AUT-050 | FR-AUT-12 | BR-AUT-05 | DC-AUT-09 | — | RSK-AUT-01 | P2 | TC-ST-AUT-007 | Dự kiến; cần xác nhận assertion |
| COND-AUT-051 | FR-AUT-11 | BR-AUT-06 | — | NFR-SEC-05 | RSK-AUT-02, RSK-SEC-05 | P1 | TC-ST-AUT-008 | Dự kiến; cần xác nhận assertion |
| COND-AUT-053 | FR-AUT-11 | BR-AUT-06 | — | NFR-SEC-05 | RSK-AUT-02 | P2 | TC-ST-AUT-008 | Dự kiến; cần xác nhận assertion |
| COND-ACC-001 | FR-ACC-01 | BR-ACC-01, BR-ACC-02 | — | — | RSK-ACC-04 | P2 | TC-ST-AUT-001 | Dự kiến; cần xác nhận assertion |
| COND-ACC-002 | FR-ACC-01 | BR-ACC-01, BR-ACC-02 | — | — | RSK-ACC-04 | P2 | TC-ST-AUT-008 | Dự kiến; cần xác nhận assertion |
| COND-ACC-039 | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | TC-ST-ACC-001, TC-ST-ACC-007 | Dự kiến; cần xác nhận assertion |
| COND-ACC-040 | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | TC-ST-TXN-001 | Dự kiến; cần xác nhận assertion |
| COND-ACC-041 | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-ACC-042 | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | TC-ST-TXN-003 | Dự kiến; cần xác nhận assertion |
| COND-ACC-043 | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | TC-ST-TXN-003 | Dự kiến; cần xác nhận assertion |
| COND-ACC-044 | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | TC-ST-TXN-021 | Dự kiến; cần xác nhận assertion |
| COND-ACC-045 | FR-ACC-03, FR-ACC-04 | BR-ACC-05 | — | NFR-REL-02 | RSK-ACC-01 | P1 | TC-ST-TXN-015 | Dự kiến; cần xác nhận assertion |
| COND-ACC-046 | FR-ACC-05 | BR-ACC-06 | — | — | RSK-ACC-02 | P1 | TC-ST-RPT-001 | Dự kiến; cần xác nhận assertion |
| COND-ACC-047 | FR-ACC-05 | BR-ACC-06 | — | — | RSK-ACC-02 | P1 | TC-ST-TXN-003 | Dự kiến; cần xác nhận assertion |
| COND-ACC-049 | FR-ACC-06 | BR-ACC-07, BR-ACC-08 | DC-ACC-08 | — | RSK-ACC-03 | P2 | TC-ST-ACC-002 | Dự kiến; cần xác nhận assertion |
| COND-ACC-050 | FR-ACC-06 | BR-ACC-07, BR-ACC-08 | DC-ACC-08 | — | RSK-ACC-01 | P1 | TC-ST-ACC-002 | Dự kiến; cần xác nhận assertion |
| COND-ACC-051 | FR-ACC-06 | BR-ACC-07, BR-ACC-08 | DC-ACC-08 | — | RSK-ACC-01 | P1 | TC-ST-ACC-003 | Một phần; cần đối chiếu API |
| COND-ACC-053 | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | TC-ST-ACC-005 | Một phần; cần đối chiếu API |
| COND-ACC-054 | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | TC-ST-ACC-004 | Một phần; cần đối chiếu API |
| COND-ACC-055 | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | TC-ST-ACC-005 | Một phần; cần đối chiếu API |
| COND-ACC-056 | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | TC-ST-ACC-005 | Một phần; cần đối chiếu API |
| COND-ACC-057 | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | TC-ST-ACC-005 | Một phần; cần đối chiếu API |
| COND-ACC-058 | FR-ACC-07, FR-ACC-08 | BR-ACC-09, BR-ACC-10, BR-ACC-11 | DC-ACC-09 | NFR-REL-04 | RSK-ACC-03 | P2 | TC-ST-ACC-006 | Đã thực thi V1; FAIL picker sau kích hoạt, DEF-ACC-004; chưa chuyển khoản |
| COND-ACC-059 | FR-ACC-04 | BR-ACC-12 | — | — | RSK-ACC-01 | P1 | TC-ST-ACC-001, TC-ST-ACC-007 | Dự kiến; cần xác nhận assertion |
| COND-ACC-060 | FR-ACC-04 | BR-ACC-12 | — | — | RSK-ACC-01 | P1 | TC-ST-SAV-007 | Dự kiến; cần xác nhận assertion |
| COND-ACC-061 | FR-ACC-04 | BR-ACC-12 | — | — | RSK-ACC-01 | P1 | TC-ST-SAV-012 | Dự kiến; cần xác nhận assertion |
| COND-ACC-062 | FR-ACC-04 | BR-ACC-12 | — | — | RSK-ACC-01 | P1 | TC-ST-SAV-015 | Dự kiến; cần xác nhận assertion |
| COND-CAT-001 | FR-CAT-01 | BR-CAT-01 | — | — | RSK-CAT-01 | P2 | TC-ST-AUT-001 | Dự kiến; cần xác nhận assertion |
| COND-CAT-002 | FR-CAT-01 | BR-CAT-01 | — | — | RSK-CAT-01 | P2 | TC-ST-AUT-008 | Dự kiến; cần xác nhận assertion |
| COND-CAT-025 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | TC-ST-CAT-001 | Dự kiến; cần xác nhận assertion |
| COND-CAT-026 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | TC-ST-CAT-001 | Dự kiến; cần xác nhận assertion |
| COND-CAT-031 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | TC-ST-CAT-003 | Một phần; cần đối chiếu API |
| COND-CAT-032 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | TC-ST-CAT-001 | Dự kiến; cần xác nhận assertion |
| COND-CAT-033 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | TC-ST-CAT-002 | Dự kiến; cần xác nhận assertion |
| COND-CAT-034 | FR-CAT-02, FR-CAT-03, FR-CAT-04 | BR-CAT-03, BR-CAT-04, BR-CAT-09 | DC-CAT-05, DC-CAT-06 | — | RSK-CAT-02 | P3 | TC-ST-CAT-003 | Một phần; cần đối chiếu API |
| COND-CAT-037 | FR-CAT-04 | BR-CAT-08 | DC-CAT-08 | — | RSK-SEC-03 | P2 | TC-ST-CAT-004 | Dự kiến; cần xác nhận assertion |
| COND-CAT-038 | FR-CAT-04 | BR-CAT-08 | DC-CAT-08 | — | RSK-CAT-01 | P2 | TC-ST-CAT-005 | Một phần; cần đối chiếu API |
| COND-CAT-039 | FR-CAT-05 | BR-CAT-06, BR-CAT-07 | DC-CAT-09 | NFR-REL-04 | RSK-CAT-03 | P2 | TC-ST-CAT-006 | Một phần; cần đối chiếu API |
| COND-CAT-040 | FR-CAT-05 | BR-CAT-06, BR-CAT-07 | DC-CAT-09 | NFR-REL-04 | RSK-CAT-01 | P2 | TC-ST-CAT-006 | Một phần; cần đối chiếu API |
| COND-CAT-041 | FR-CAT-05 | BR-CAT-06, BR-CAT-07 | DC-CAT-09 | NFR-REL-04 | RSK-CAT-01 | P2 | TC-ST-CAT-007 | Một phần; cần đối chiếu API |
| COND-CAT-042 | FR-CAT-06, FR-CAT-07 | BR-CAT-03, BR-CAT-09 | — | — | RSK-CAT-02 | P3 | TC-ST-CAT-001 | Dự kiến; cần xác nhận assertion |
| COND-CAT-043 | FR-CAT-06, FR-CAT-07 | BR-CAT-03, BR-CAT-09 | — | — | RSK-CAT-02 | P3 | TC-ST-CAT-001 | Dự kiến; cần xác nhận assertion |
| COND-TXN-001 | FR-TXN-01 | BR-TXN-01, BR-TXN-06 | DC-TXN-02 | — | RSK-TXN-01 | P1 | TC-ST-TXN-001 | Dự kiến; cần xác nhận assertion |
| COND-TXN-002 | FR-TXN-01 | BR-TXN-01, BR-TXN-06 | DC-TXN-02 | — | RSK-TXN-01 | P1 | TC-ST-TXN-001 | Dự kiến; cần xác nhận assertion |
| COND-TXN-003 | FR-TXN-02 | BR-TXN-01, BR-TXN-07 | DC-TXN-02 | — | RSK-TXN-01 | P1 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-TXN-004 | FR-TXN-02 | BR-TXN-01, BR-TXN-07 | DC-TXN-02 | — | RSK-TXN-01 | P1 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-TXN-005 | FR-TXN-03 | BR-TXN-01, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12 | DC-TXN-02 | — | RSK-TXN-02 | P1 | TC-ST-TXN-003 | Dự kiến; cần xác nhận assertion |
| COND-TXN-006 | FR-TXN-03 | BR-TXN-01, BR-TXN-08, BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12 | DC-TXN-02 | — | RSK-TXN-02 | P1 | TC-ST-TXN-003 | Dự kiến; cần xác nhận assertion |
| COND-TXN-044 | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-02 | P1 | TC-ST-TXN-003 | Dự kiến; cần xác nhận assertion |
| COND-TXN-045 | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-03 | P1 | TC-ST-TXN-004 | Dự kiến; cần xác nhận assertion |
| COND-TXN-046 | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-03 | P1 | TC-ST-TXN-005 | Dự kiến; cần xác nhận assertion |
| COND-TXN-047 | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-02 | P1 | TC-ST-TXN-003 | Dự kiến; cần xác nhận assertion |
| COND-TXN-048 | FR-TXN-03 | BR-TXN-09, BR-TXN-10, BR-TXN-11, BR-TXN-12, BR-TXN-24 | — | NFR-REL-01 | RSK-TXN-02 | P1 | TC-ST-TXN-005 | Dự kiến; cần xác nhận assertion |
| COND-TXN-054 | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | TC-ST-TXN-020 | Dự kiến; cần xác nhận assertion |
| COND-TXN-055 | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-TXN-056 | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | TC-ST-TXN-021, TC-ST-TXN-022 | Dự kiến; cần xác nhận assertion |
| COND-TXN-057 | FR-TXN-04, FR-TXN-15, FR-TXN-16 | BR-TXN-13, BR-TXN-14, BR-TXN-24 | — | — | RSK-TXN-05 | P1 | TC-ST-TXN-023 | Dự kiến; cần xác nhận assertion |
| COND-TXN-068 | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-009 | Dự kiến; cần xác nhận assertion |
| COND-TXN-069 | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-010 | Dự kiến; cần xác nhận assertion |
| COND-TXN-070 | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-011 | Dự kiến; cần xác nhận assertion |
| COND-TXN-071 | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-024 | Dự kiến; cần xác nhận assertion |
| COND-TXN-072 | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-025 | Dự kiến; cần xác nhận assertion |
| COND-TXN-073 | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-012 | Một phần; cần đối chiếu API |
| COND-TXN-074 | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-013 | Một phần; cần đối chiếu API |
| COND-TXN-075 | FR-TXN-10 | BR-TXN-15, BR-TXN-23 | DC-TXN-19 | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-SAV-027 | Một phần; cần đối chiếu API |
| COND-TXN-076 | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-014 | Dự kiến; cần xác nhận assertion |
| COND-TXN-077 | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-015 | Dự kiến; cần xác nhận assertion |
| COND-TXN-078 | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-016 | Dự kiến; cần xác nhận assertion |
| COND-TXN-079 | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-026 | Dự kiến; cần xác nhận assertion |
| COND-TXN-080 | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-TXN-019 | Một phần; cần đối chiếu API |
| COND-TXN-081 | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-SAV-027 | Một phần; cần đối chiếu API |
| COND-TXN-082 | FR-TXN-17 | BR-TXN-16, BR-TXN-17, BR-TXN-20 | — | NFR-REL-02 | RSK-TXN-04 | P1 | TC-ST-REC-009 | Dự kiến; cần xác nhận assertion |
| COND-TXN-083 | FR-TXN-11, FR-TXN-12 | BR-TXN-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | TC-ST-TXN-028 | Dự kiến; cần xác nhận assertion |
| COND-TXN-084 | FR-TXN-11, FR-TXN-12 | BR-TXN-03 | — | NFR-SEC-02 | RSK-TXN-06 | P3 | TC-ST-TXN-029 | Dự kiến; cần xác nhận assertion |
| COND-TXN-095 | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | TC-ST-TXN-030 | Dự kiến; cần xác nhận assertion |
| COND-TXN-096 | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | TC-ST-TXN-031 | Dự kiến; cần xác nhận assertion |
| COND-TXN-097 | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | TC-ST-TXN-032 | Dự kiến; cần xác nhận assertion |
| COND-TXN-098 | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | TC-ST-TXN-031 | Dự kiến; cần xác nhận assertion |
| COND-TXN-099 | FR-TXN-13 | — | DC-TXN-16 | — | RSK-TXN-06 | P3 | TC-ST-TXN-033 | Dự kiến; cần xác nhận assertion |
| COND-TXN-124 | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | TC-ST-TXN-034 | Dự kiến; cần xác nhận assertion |
| COND-TXN-125 | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | TC-ST-TXN-035 | Dự kiến; cần xác nhận assertion |
| COND-TXN-126 | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | TC-ST-TXN-036 | Dự kiến; cần xác nhận assertion |
| COND-TXN-127 | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | TC-ST-TXN-036 | Dự kiến; cần xác nhận assertion |
| COND-TXN-128 | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | TC-ST-TXN-037 | Dự kiến; cần xác nhận assertion |
| COND-TXN-129 | FR-TXN-09 | BR-TXN-18 | — | NFR-USA-04 | RSK-TXN-09 | P2 | TC-ST-TXN-038 | Dự kiến; cần xác nhận assertion |
| COND-TXN-187 | FR-TXN-09 | BR-TXN-18 | — | NFR-REL-11 | RSK-PER-03, RSK-TXN-09 | P2 | TC-ST-TXN-039 | Dự kiến; cần xác nhận assertion |
| COND-REC-048 | FR-REC-02 | BR-REC-01, BR-REC-05, BR-REC-06 | — | NFR-REL-03 | RSK-REC-03 | P2 | TC-ST-REC-003 | Đã thực thi — đạt assertion trong phạm vi kịch bản |
| COND-REC-051 | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-REC-02 | P1 | TC-ST-REC-004, TC-ST-REC-005 | Đã thực thi — đạt assertion trong phạm vi kịch bản |
| COND-REC-052 | FR-REC-03 | BR-REC-07, BR-REC-08 | DC-REC-09, DC-REC-10, DC-REC-11 | NFR-REL-03 | RSK-REC-02 | P1 | TC-ST-REC-008 | Đã thực thi — đạt assertion trong phạm vi kịch bản |
| COND-REC-058 | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | TC-ST-REC-011 | Dự kiến; cần xác nhận assertion |
| COND-REC-059 | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | TC-ST-REC-012 | Một phần; cần đối chiếu API |
| COND-REC-060 | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | TC-ST-REC-013 | Một phần; cần đối chiếu API |
| COND-REC-061 | FR-REC-04, FR-REC-05 | BR-REC-09, BR-REC-10 | — | — | RSK-REC-03 | P2 | TC-ST-REC-014 | Dự kiến; cần xác nhận assertion |
| COND-REC-063 | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | TC-ST-REC-015 | Dự kiến; cần xác nhận assertion |
| COND-REC-064 | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | TC-ST-REC-015 | Dự kiến; cần xác nhận assertion |
| COND-REC-065 | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | TC-ST-REC-015 | Dự kiến; cần xác nhận assertion |
| COND-REC-066 | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | TC-ST-REC-016 | Một phần; cần đối chiếu API |
| COND-REC-067 | FR-REC-06 | BR-REC-11, BR-REC-16 | DC-REC-12 | — | RSK-REC-04 | P2 | TC-ST-REC-015 | Dự kiến; cần xác nhận assertion |
| COND-REC-068 | FR-REC-07, FR-REC-08 | BR-REC-12, BR-REC-13 | — | — | RSK-REC-03 | P2 | TC-ST-REC-017 | Dự kiến; cần xác nhận assertion |
| COND-REC-070 | FR-REC-07, FR-REC-08 | BR-REC-12, BR-REC-13 | — | — | RSK-REC-03 | P2 | TC-ST-REC-018 | Dự kiến; cần xác nhận assertion |
| COND-REC-073 | FR-REC-09, FR-REC-10, FR-REC-11 | BR-REC-04 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | TC-ST-REC-019 | Dự kiến; cần xác nhận assertion |
| COND-REC-074 | FR-REC-09, FR-REC-10, FR-REC-11 | BR-REC-04 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | TC-ST-REC-019 | Dự kiến; cần xác nhận assertion |
| COND-REC-075 | FR-REC-09, FR-REC-10, FR-REC-11 | BR-REC-04 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | TC-ST-REC-019 | Dự kiến; cần xác nhận assertion |
| COND-REC-078 | FR-REC-03 | BR-REC-14 | — | — | RSK-REC-03 | P2 | TC-ST-REC-009 | Dự kiến; cần xác nhận assertion |
| COND-REC-079 | FR-REC-03 | BR-REC-14 | — | — | RSK-REC-02 | P1 | TC-ST-REC-010 | Dự kiến; cần xác nhận assertion |
| COND-REC-080 | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | TC-ST-REC-020 | Dự kiến; cần xác nhận assertion |
| COND-REC-081 | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | TC-ST-REC-020 | Dự kiến; cần xác nhận assertion |
| COND-REC-082 | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | TC-ST-REC-021, TC-ST-REC-024 | Dự kiến; cần xác nhận assertion |
| COND-REC-083 | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | TC-ST-REC-020 | Dự kiến; cần xác nhận assertion |
| COND-REC-084 | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | TC-ST-REC-022 | Dự kiến; cần xác nhận assertion |
| COND-REC-085 | FR-REC-12, FR-REC-13 | BR-REC-15 | — | — | RSK-REC-05 | P2 | TC-ST-REC-023 | Dự kiến; cần xác nhận assertion |
| COND-REC-131 | FR-REC-07 | BR-REC-12 | — | — | RSK-REC-01, RSK-REC-03 | P2 | TC-ST-REC-017 | Dự kiến; cần xác nhận assertion |
| COND-REC-132 | FR-REC-07 | BR-REC-12 | — | — | RSK-REC-01, RSK-REC-03 | P2 | TC-ST-REC-017 | Dự kiến; cần xác nhận assertion |
| COND-REC-133 | FR-REC-08 | BR-REC-13 | — | — | RSK-REC-01, RSK-REC-03 | P2 | TC-ST-REC-018 | Dự kiến; cần xác nhận assertion |
| COND-REC-134 | FR-REC-06 | BR-REC-11 | — | — | RSK-REC-04 | P2 | TC-ST-REC-015 | Dự kiến; cần xác nhận assertion |
| COND-REC-136 | FR-REC-03 | BR-REC-07, BR-TXN-25 | — | — | RSK-TXN-03, RSK-REC-03 | P1 | TC-ST-REC-007 | Dự kiến; cần xác nhận assertion |
| COND-BUD-021 | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | TC-ST-BUD-002 | Dự kiến; cần xác nhận assertion |
| COND-BUD-027 | FR-BUD-01, FR-BUD-10 | BR-BUD-03 | — | — | RSK-BUD-05 | P2 | TC-ST-BUD-003 | Dự kiến; cần xác nhận assertion |
| COND-BUD-055 | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | TC-ST-BUD-001 | Dự kiến; cần xác nhận assertion |
| COND-BUD-056 | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | TC-ST-BUD-004 | Dự kiến; cần xác nhận assertion |
| COND-BUD-057 | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | TC-ST-BUD-007 | Dự kiến; cần xác nhận assertion |
| COND-BUD-058 | FR-BUD-06 | BR-BUD-06, BR-BUD-07 | — | NFR-REL-06 | RSK-BUD-01 | P2 | TC-ST-BUD-008 | Dự kiến; cần xác nhận assertion |
| COND-BUD-060 | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-BUD-061 | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | TC-ST-TXN-009 | Dự kiến; cần xác nhận assertion |
| COND-BUD-062 | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | TC-ST-TXN-010 | Dự kiến; cần xác nhận assertion |
| COND-BUD-063 | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | TC-ST-TXN-024 | Dự kiến; cần xác nhận assertion |
| COND-BUD-064 | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | TC-ST-TXN-025 | Dự kiến; cần xác nhận assertion |
| COND-BUD-065 | FR-BUD-06 | BR-BUD-09 | DC-BUD-06 | NFR-REL-02 | RSK-BUD-01 | P2 | TC-ST-TXN-015 | Dự kiến; cần xác nhận assertion |
| COND-BUD-068 | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | TC-ST-BUD-004 | Dự kiến; cần xác nhận assertion |
| COND-BUD-069 | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | TC-ST-BUD-005 | Dự kiến; cần xác nhận assertion |
| COND-BUD-070 | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | TC-ST-BUD-006 | Dự kiến; cần xác nhận assertion |
| COND-BUD-071 | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | TC-ST-BUD-007 | Dự kiến; cần xác nhận assertion |
| COND-BUD-072 | FR-BUD-09 | BR-BUD-08 | — | — | RSK-BUD-04 | P3 | TC-ST-BUD-008 | Dự kiến; cần xác nhận assertion |
| COND-BUD-085 | FR-BUD-12 | BR-BUD-10, BR-BUD-11, BR-BUD-16, BR-BUD-17, BR-BUD-18 | — | — | RSK-BUD-02 | P2 | TC-ST-BUD-013 | Dự kiến; cần xác nhận assertion |
| COND-BUD-086 | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02 | P2 | TC-ST-BUD-012 | Dự kiến; cần xác nhận assertion |
| COND-BUD-087 | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02 | P2 | TC-ST-BUD-012 | Dự kiến; cần xác nhận assertion |
| COND-BUD-088 | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02 | P2 | TC-ST-BUD-014 | Dự kiến; cần xác nhận assertion |
| COND-BUD-089 | FR-BUD-12 | BR-BUD-10, BR-BUD-11 | — | — | RSK-BUD-02 | P2 | TC-ST-BUD-015 | Dự kiến; cần xác nhận assertion |
| COND-BUD-101 | FR-BUD-13 | BR-BUD-12 | — | NFR-REL-06 | RSK-BUD-03 | P2 | TC-ST-TXN-009 | Dự kiến; cần xác nhận assertion |
| COND-BUD-104 | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | TC-ST-BUD-015 | Dự kiến; cần xác nhận assertion |
| COND-BUD-105 | FR-BUD-14 | BR-BUD-13 | — | — | RSK-BUD-04 | P3 | TC-ST-BUD-014 | Dự kiến; cần xác nhận assertion |
| COND-BUD-109 | FR-BUD-07, FR-BUD-08 | — | — | NFR-SEC-02 | RSK-SEC-01 | P1 | TC-ST-BUD-016 | Dự kiến; cần xác nhận assertion |
| COND-BUD-110 | FR-BUD-07, FR-BUD-08 | — | — | NFR-SEC-02 | RSK-BUD-01 | P2 | TC-ST-BUD-016 | Dự kiến; cần xác nhận assertion |
| COND-BUD-112 | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-SEC-03 | P2 | TC-ST-BUD-009 | Dự kiến; cần xác nhận assertion |
| COND-BUD-113 | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-BUD-01 | P2 | TC-ST-BUD-009 | Dự kiến; cần xác nhận assertion |
| COND-BUD-114 | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-BUD-05 | P2 | TC-ST-BUD-010 | Dự kiến; cần xác nhận assertion |
| COND-BUD-115 | FR-BUD-10 | BR-BUD-01, BR-BUD-02, BR-BUD-03 | DC-BUD-07 | — | RSK-BUD-05 | P2 | TC-ST-BUD-011 | Dự kiến; cần xác nhận assertion |
| COND-BUD-117 | FR-BUD-11 | BR-BUD-14 | — | NFR-REL-04 | RSK-REL-01 | P1 | TC-ST-BUD-011 | Dự kiến; cần xác nhận assertion |
| COND-BUD-118 | FR-BUD-11 | BR-BUD-14 | — | NFR-REL-04 | RSK-ACC-01 | P1 | TC-ST-BUD-011 | Dự kiến; cần xác nhận assertion |
| COND-BUD-144 | FR-BUD-12 | BR-BUD-16 | — | — | RSK-BUD-02 | P2 | TC-ST-SAV-007 | Dự kiến; cần xác nhận assertion |
| COND-BUD-145 | FR-BUD-12 | BR-BUD-16 | — | — | RSK-BUD-02 | P2 | TC-ST-SAV-012 | Dự kiến; cần xác nhận assertion |
| COND-BUD-146 | FR-BUD-12 | BR-BUD-16 | — | — | RSK-BUD-02 | P2 | TC-ST-SAV-003 | Dự kiến; cần xác nhận assertion |
| COND-BUD-150 | FR-BUD-08, FR-BUD-11 | BR-BUD-14 | — | — | RSK-BUD-01, RSK-REL-01 | P1 | TC-ST-BUD-011 | Dự kiến; cần xác nhận assertion |
| COND-SAV-037 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | TC-ST-SAV-008 | Dự kiến; cần xác nhận assertion |
| COND-SAV-038 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | TC-ST-SAV-009 | Dự kiến; cần xác nhận assertion |
| COND-SAV-039 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | TC-ST-SAV-010 | Dự kiến; cần xác nhận assertion |
| COND-SAV-040 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | TC-ST-SAV-011 | Dự kiến; cần xác nhận assertion |
| COND-SAV-041 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | TC-ST-SAV-025 | Một phần; cần đối chiếu API |
| COND-SAV-042 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | TC-ST-SAV-026 | Một phần; cần đối chiếu API |
| COND-SAV-043 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | TC-ST-SAV-007 | Dự kiến; cần xác nhận assertion |
| COND-SAV-044 | FR-SAV-02 | BR-SAV-05, BR-SAV-07, BR-SAV-08, BR-SAV-09, BR-SAV-25 | — | NFR-REL-02 | RSK-SAV-01 | P1 | TC-ST-SAV-010 | Dự kiến; cần xác nhận assertion |
| COND-SAV-063 | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | TC-ST-SAV-012 | Dự kiến; cần xác nhận assertion |
| COND-SAV-064 | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | TC-ST-SAV-013 | Dự kiến; cần xác nhận assertion |
| COND-SAV-065 | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | TC-ST-SAV-014 | Dự kiến; cần xác nhận assertion |
| COND-SAV-066 | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | TC-ST-SAV-013 | Dự kiến; cần xác nhận assertion |
| COND-SAV-067 | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | TC-ST-SAV-014 | Dự kiến; cần xác nhận assertion |
| COND-SAV-071 | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | TC-ST-SAV-012 | Dự kiến; cần xác nhận assertion |
| COND-SAV-072 | FR-SAV-03 | BR-SAV-10, BR-SAV-11, BR-SAV-12, BR-SAV-31 | DC-SAV-11 | NFR-REL-02 | RSK-SAV-02 | P1 | TC-ST-SAV-012 | Dự kiến; cần xác nhận assertion |
| COND-SAV-074 | FR-SAV-04 | BR-SAV-31 | — | — | RSK-SAV-02 | P1 | TC-ST-SAV-012 | Dự kiến; cần xác nhận assertion |
| COND-SAV-075 | FR-SAV-04 | BR-SAV-31 | — | — | RSK-SAV-02 | P1 | TC-ST-SAV-012 | Dự kiến; cần xác nhận assertion |
| COND-SAV-076 | FR-SAV-04 | BR-SAV-31 | — | — | RSK-SEC-01 | P1 | TC-ST-SAV-034 | Dự kiến; cần xác nhận assertion |
| COND-SAV-077 | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03 | P2 | TC-ST-SAV-001 | Dự kiến; cần xác nhận assertion |
| COND-SAV-078 | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03 | P2 | TC-ST-SAV-007 | Dự kiến; cần xác nhận assertion |
| COND-SAV-079 | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03 | P2 | TC-ST-SAV-007 | Dự kiến; cần xác nhận assertion |
| COND-SAV-080 | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03 | P2 | TC-ST-SAV-007 | Dự kiến; cần xác nhận assertion |
| COND-SAV-081 | FR-SAV-05 | BR-SAV-13, BR-SAV-14, BR-SAV-15 | DC-SAV-12 | NFR-REL-06 | RSK-SAV-03, RSK-SAV-05 | P1 | TC-ST-SAV-017 | Dự kiến; cần xác nhận assertion |
| COND-SAV-083 | FR-SAV-06, FR-SAV-07 | BR-SAV-03 | — | NFR-SEC-02 | RSK-SEC-01 | P1 | TC-ST-SAV-034 | Dự kiến; cần xác nhận assertion |
| COND-SAV-084 | FR-SAV-06, FR-SAV-07 | BR-SAV-03 | — | NFR-SEC-02 | RSK-SAV-03 | P2 | TC-ST-SAV-034 | Dự kiến; cần xác nhận assertion |
| COND-SAV-086 | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-03 | P2 | TC-ST-SAV-003 | Dự kiến; cần xác nhận assertion |
| COND-SAV-087 | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-03 | P2 | TC-ST-SAV-003 | Dự kiến; cần xác nhận assertion |
| COND-SAV-088 | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-03 | P2 | TC-ST-SAV-004 | Dự kiến; cần xác nhận assertion |
| COND-SAV-089 | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-01 | P1 | TC-ST-SAV-005 | Dự kiến; cần xác nhận assertion |
| COND-SAV-090 | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-05 | P1 | TC-ST-SAV-025 | Một phần; cần đối chiếu API |
| COND-SAV-091 | FR-SAV-08 | BR-SAV-16, BR-SAV-17 | — | — | RSK-SAV-06 | P1 | TC-ST-SAV-026 | Một phần; cần đối chiếu API |
| COND-SAV-092 | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06 | P1 | TC-ST-SAV-023 | Dự kiến; cần xác nhận assertion |
| COND-SAV-093 | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06 | P1 | TC-ST-SAV-023 | Dự kiến; cần xác nhận assertion |
| COND-SAV-094 | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06, RSK-REL-01 | P1 | TC-ST-SAV-024 | Một phần; cần đối chiếu API |
| COND-SAV-095 | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06 | P1 | TC-ST-SAV-025 | Một phần; cần đối chiếu API |
| COND-SAV-096 | FR-SAV-09 | BR-SAV-24, BR-SAV-28 | — | NFR-REL-02 | RSK-SAV-06 | P1 | TC-ST-SAV-023 | Dự kiến; cần xác nhận assertion |
| COND-SAV-097 | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | TC-ST-SAV-006 | Dự kiến; cần xác nhận assertion |
| COND-SAV-098 | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | TC-ST-SAV-032 | Dự kiến; cần xác nhận assertion |
| COND-SAV-103 | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-010 | Dự kiến; cần xác nhận assertion |
| COND-SAV-104 | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-028 | Dự kiến; cần xác nhận assertion |
| COND-SAV-105 | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-002 | Dự kiến; cần xác nhận assertion |
| COND-SAV-106 | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-029 | Dự kiến; cần xác nhận assertion |
| COND-SAV-107 | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-030 | Dự kiến; cần xác nhận assertion |
| COND-SAV-113 | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-028 | Dự kiến; cần xác nhận assertion |
| COND-SAV-114 | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-002 | Dự kiến; cần xác nhận assertion |
| COND-SAV-115 | FR-SAV-11, FR-SAV-12 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-029 | Dự kiến; cần xác nhận assertion |
| COND-SAV-116 | FR-SAV-13 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-07 | P2 | TC-ST-SAV-033 | Dự kiến; cần xác nhận assertion |
| COND-SAV-117 | FR-SAV-13 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-07 | P2 | TC-ST-SAV-033 | Dự kiến; cần xác nhận assertion |
| COND-SAV-118 | FR-SAV-13 | BR-SAV-19, BR-SAV-20 | — | — | RSK-SAV-07 | P2 | TC-ST-SAV-033 | Dự kiến; cần xác nhận assertion |
| COND-SAV-119 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-016 | Dự kiến; cần xác nhận assertion |
| COND-SAV-120 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-017 | Dự kiến; cần xác nhận assertion |
| COND-SAV-123 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-017 | Dự kiến; cần xác nhận assertion |
| COND-SAV-124 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-019 | Dự kiến; cần xác nhận assertion |
| COND-SAV-125 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-017 | Dự kiến; cần xác nhận assertion |
| COND-SAV-126 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-018 | Dự kiến; cần xác nhận assertion |
| COND-SAV-127 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-020 | Dự kiến; cần xác nhận assertion |
| COND-SAV-128 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-019 | Dự kiến; cần xác nhận assertion |
| COND-SAV-129 | FR-SAV-14 | BR-SAV-21, BR-SAV-22, BR-SAV-23, BR-SAV-25, BR-SAV-26, BR-SAV-27, BR-SAV-29 | DC-SAV-13 | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-021 | Một phần; cần đối chiếu API |
| COND-SAV-183 | FR-SAV-02, FR-ACC-04 | BR-SAV-33 | — | — | RSK-SAV-01 | P1 | TC-ST-TXN-027 | Dự kiến; cần xác nhận assertion |
| COND-SAV-184 | FR-ACC-04, FR-SAV-02 | BR-SAV-33 | — | — | RSK-ACC-01, RSK-SAV-01 | P1 | TC-ST-TXN-027 | Dự kiến; cần xác nhận assertion |
| COND-SAV-185 | FR-SAV-01 | BR-SAV-34 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-002 | Dự kiến; cần xác nhận assertion |
| COND-SAV-186 | FR-SAV-08 | BR-SAV-34 | — | — | RSK-SAV-04 | P1 | TC-ST-SAV-031 | Dự kiến; cần xác nhận assertion |
| COND-SAV-193 | FR-SAV-14 | BR-SAV-23, BR-TXN-14, BR-TXN-25 | — | NFR-REL-07 | RSK-SAV-05 | P1 | TC-ST-SAV-022 | Dự kiến; cần xác nhận assertion |
| COND-SAV-194 | FR-SAV-10 | BR-SAV-18 | — | NFR-REL-06 | RSK-SAV-03 | P2 | TC-ST-SAV-006 | Dự kiến; cần xác nhận assertion |
| COND-RPT-001 | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | TC-ST-RPT-001 | PASS V1 — assertion đối soát |
| COND-RPT-002 | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | TC-ST-RPT-001 | PASS V1 — assertion đối soát |
| COND-RPT-003 | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | TC-ST-RPT-001 | PASS V1 — assertion đối soát |
| COND-RPT-004 | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | TC-ST-RPT-002 | PASS V1 — assertion đối soát |
| COND-RPT-005 | FR-RPT-01, FR-RPT-12 | BR-RPT-15, BR-RPT-16 | — | — | RSK-ACC-02 | P1 | TC-ST-RPT-024 | Dự kiến; cần xác nhận assertion |
| COND-RPT-006 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-003 | PASS V1 — assertion đối soát |
| COND-RPT-007 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-003 | PASS V1 — assertion đối soát |
| COND-RPT-008 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-003 | PASS V1 — assertion đối soát |
| COND-RPT-009 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-003 | PASS V1 — assertion đối soát |
| COND-RPT-010 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-003 | PASS V1 — assertion đối soát |
| COND-RPT-011 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-003 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-012 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-003 | PASS V1 — assertion đối soát |
| COND-RPT-013 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-012 | PASS V1 — assertion đối soát |
| COND-RPT-014 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-013 | Dự kiến; cần xác nhận assertion |
| COND-RPT-016 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-003 | PASS V1 — assertion đối soát |
| COND-RPT-017 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-004 | PASS V1 — assertion đối soát |
| COND-RPT-018 | FR-RPT-02, FR-RPT-03, FR-RPT-04 | BR-RPT-01, BR-RPT-02, BR-RPT-03, BR-RPT-04, BR-RPT-05, BR-RPT-06, BR-RPT-07, BR-RPT-17 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-005 | Dự kiến; cần xác nhận assertion |
| COND-RPT-019 | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | TC-ST-RPT-006 | Dự kiến; cần xác nhận assertion |
| COND-RPT-020 | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | TC-ST-RPT-006 | Dự kiến; cần xác nhận assertion |
| COND-RPT-021 | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | TC-ST-RPT-006 | Dự kiến; cần xác nhận assertion |
| COND-RPT-022 | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | TC-ST-RPT-007 | Dự kiến; cần xác nhận assertion |
| COND-RPT-023 | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | TC-ST-RPT-008 | Dự kiến; cần xác nhận assertion |
| COND-RPT-024 | FR-RPT-05 | BR-RPT-13, BR-RPT-14 | — | — | RSK-RPT-01, RSK-RPT-03 | P2 | TC-ST-RPT-009 | PASS V1 — assertion đối soát |
| COND-RPT-025 | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | TC-ST-RPT-010 | Dự kiến; cần xác nhận assertion |
| COND-RPT-026 | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | TC-ST-RPT-010 | Dự kiến; cần xác nhận assertion |
| COND-RPT-027 | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | TC-ST-RPT-010 | Dự kiến; cần xác nhận assertion |
| COND-RPT-028 | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | TC-ST-RPT-010 | Dự kiến; cần xác nhận assertion |
| COND-RPT-029 | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | TC-ST-RPT-010 | Dự kiến; cần xác nhận assertion |
| COND-RPT-030 | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | TC-ST-RPT-010 | Dự kiến; cần xác nhận assertion |
| COND-RPT-031 | FR-RPT-06 | BR-RPT-08, BR-RPT-09 | — | — | RSK-RPT-02 | P2 | TC-ST-RPT-009 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-059 | FR-RPT-09 | BR-RPT-10, BR-RPT-24 | — | — | RSK-RPT-03 | P2 | TC-ST-RPT-014 | Dự kiến; cần xác nhận assertion |
| COND-RPT-060 | FR-RPT-09 | BR-RPT-10, BR-RPT-24 | — | — | RSK-RPT-03 | P2 | TC-ST-RPT-014 | Dự kiến; cần xác nhận assertion |
| COND-RPT-061 | FR-RPT-09 | BR-RPT-10, BR-RPT-24 | — | — | RSK-BUD-01 | P2 | TC-ST-RPT-014 | Dự kiến; cần xác nhận assertion |
| COND-RPT-062 | FR-RPT-09 | BR-RPT-10, BR-RPT-24 | — | — | RSK-BUD-01 | P2 | TC-ST-RPT-014 | Dự kiến; cần xác nhận assertion |
| COND-RPT-063 | FR-RPT-10, FR-RPT-11 | BR-RPT-11 | — | — | RSK-SAV-03 | P2 | TC-ST-RPT-015 | PASS V1 — assertion đối soát |
| COND-RPT-064 | FR-RPT-10, FR-RPT-11 | BR-RPT-11 | — | — | RSK-SAV-03 | P2 | TC-ST-RPT-015 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-065 | FR-RPT-10, FR-RPT-11 | BR-RPT-11 | — | — | RSK-SAV-04 | P1 | TC-ST-RPT-015 | PASS V1 — assertion đối soát |
| COND-RPT-066 | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-04 | P3 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-067 | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-04 | P3 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-068 | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-04 | P3 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-069 | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-070 | FR-RPT-13 | BR-RPT-18 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-071 | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-072 | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-073 | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-074 | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-075 | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-076 | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-011 | Dự kiến; cần xác nhận assertion |
| COND-RPT-077 | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-011 | Dự kiến; cần xác nhận assertion |
| COND-RPT-078 | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-011 | Dự kiến; cần xác nhận assertion |
| COND-RPT-079 | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-011 | Dự kiến; cần xác nhận assertion |
| COND-RPT-080 | FR-RPT-15 | BR-RPT-20 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-011 | Dự kiến; cần xác nhận assertion |
| COND-RPT-081 | FR-RPT-16 | BR-RPT-21 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-018 | PASS V1 — assertion đối soát |
| COND-RPT-082 | FR-RPT-16 | BR-RPT-21 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-018 | PASS V1 — assertion đối soát |
| COND-RPT-083 | FR-RPT-16 | BR-RPT-21 | — | — | RSK-RPT-01 | P2 | TC-ST-RPT-018 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-084 | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03 | P2 | TC-ST-RPT-019 | Dự kiến; cần xác nhận assertion |
| COND-RPT-085 | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03 | P2 | TC-ST-RPT-019 | Dự kiến; cần xác nhận assertion |
| COND-RPT-086 | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03 | P2 | TC-ST-RPT-019 | Dự kiến; cần xác nhận assertion |
| COND-RPT-087 | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03 | P2 | TC-ST-RPT-019 | Dự kiến; cần xác nhận assertion |
| COND-RPT-088 | FR-RPT-18 | BR-RPT-23 | — | — | RSK-BUD-04 | P3 | TC-ST-RPT-021 | Dự kiến; cần xác nhận assertion |
| COND-RPT-089 | FR-RPT-18 | BR-RPT-23 | — | — | RSK-SAV-04 | P1 | TC-ST-RPT-021 | Dự kiến; cần xác nhận assertion |
| COND-RPT-090 | FR-RPT-18 | BR-RPT-23 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-021 | Dự kiến; cần xác nhận assertion |
| COND-RPT-091 | FR-RPT-18 | BR-RPT-23 | — | — | RSK-SAV-01 | P1 | TC-ST-RPT-021 | Dự kiến; cần xác nhận assertion |
| COND-RPT-092 | FR-RPT-18 | BR-RPT-23 | — | — | RSK-RPT-04 | P3 | TC-ST-RPT-022 | Dự kiến; cần xác nhận assertion |
| COND-RPT-100 | FR-RPT-15 | BR-RPT-20 | — | — | RSK-ACC-01 | P1 | TC-ST-RPT-012 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-101 | FR-RPT-15 | BR-RPT-20 | — | — | RSK-ACC-01 | P1 | TC-ST-RPT-002 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-102 | FR-RPT-09 | BR-RPT-24 | — | — | RSK-RPT-03 | P2 | TC-ST-RPT-014 | Dự kiến; cần xác nhận assertion |
| COND-RPT-103 | FR-RPT-16 | BR-RPT-21 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-002 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-104 | FR-RPT-16 | BR-RPT-21 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-002 | Chưa xác nhận đầy đủ condition — xem nhật ký RPT |
| COND-RPT-105 | FR-RPT-17 | BR-RPT-22 | — | — | RSK-SAV-03, RSK-RPT-03 | P2 | TC-ST-RPT-020 | Dự kiến; cần xác nhận assertion |
| COND-RPT-106 | FR-RPT-08 | BR-RPT-02 | — | — | RSK-RPT-03 | P2 | TC-ST-RPT-023 | Dự kiến; cần xác nhận assertion |
| COND-RPT-108 | FR-RPT-13 | BR-RPT-18 | — | — | RSK-TXN-06 | P3 | TC-ST-RPT-016 | Dự kiến; cần xác nhận assertion |
| COND-RPT-109 | FR-RPT-14 | BR-RPT-19 | — | — | RSK-REC-05 | P2 | TC-ST-RPT-017 | Dự kiến; cần xác nhận assertion |
| COND-RPT-110 | FR-RPT-18 | BR-RPT-23 | — | — | RSK-BUD-04 | P3 | TC-ST-RPT-021 | Dự kiến; cần xác nhận assertion |
| COND-RPT-114 | FR-RPT-10, FR-RPT-17 | BR-RPT-11, BR-RPT-22 | — | — | RSK-SAV-03, RSK-SAV-05 | P1 | TC-ST-RPT-015 | PASS V1 — assertion đối soát |
| COND-REL-001 | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | TC-ST-REL-001 | Dự kiến; cần xác nhận assertion |
| COND-REL-002 | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | TC-ST-REL-002 | Dự kiến; cần xác nhận assertion |
| COND-REL-003 | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | TC-ST-REL-003 | Dự kiến; cần xác nhận assertion |
| COND-REL-004 | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | TC-ST-REL-003 | Dự kiến; cần xác nhận assertion |
| COND-REL-012 | — | — | — | NFR-REL-08 | RSK-REL-04, RSK-USA-06 | P1 | TC-ST-REL-004, TC-ST-REL-010 | Một phần; cần đối chiếu API |
| COND-REL-013 | — | — | — | NFR-REL-10 | RSK-REL-06 | P3 | TC-ST-REL-005 | Dự kiến; cần xác nhận assertion |
| COND-REL-014 | — | — | — | NFR-REL-10 | RSK-REL-06 | P3 | TC-ST-REL-006 | Dự kiến; cần xác nhận assertion |
| COND-REL-015 | — | — | — | NFR-REL-10 | RSK-REL-06 | P3 | TC-ST-REL-007 | Dự kiến; cần xác nhận assertion |
| COND-REL-016 | — | — | — | NFR-REL-05 | RSK-REL-02 | P1 | TC-ST-REL-008 | Dự kiến; cần xác nhận assertion |
| COND-REL-020 | — | — | — | NFR-REL-06 | RSK-REL-03 | P2 | TC-ST-REL-009 | Dự kiến; cần xác nhận assertion |
| COND-USA-001 | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | TC-ST-REL-004 | Dự kiến; cần xác nhận assertion |
| COND-USA-002 | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-USA-003 | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | TC-ST-REL-007 | Dự kiến; cần xác nhận assertion |
| COND-USA-004 | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | TC-ST-AUT-010 | Dự kiến; cần xác nhận assertion |
| COND-USA-005 | — | — | — | NFR-USA-01, NFR-USA-02 | RSK-USA-01 | P3 | TC-ST-TXN-017 | Dự kiến; cần xác nhận assertion |
| COND-USA-006 | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | TC-ST-TXN-029 | Dự kiến; cần xác nhận assertion |
| COND-USA-007 | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | TC-ST-RPT-003 | Dự kiến; cần xác nhận assertion |
| COND-USA-008 | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | TC-ST-REC-009 | Dự kiến; cần xác nhận assertion |
| COND-USA-009 | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | TC-ST-REL-009 | Dự kiến; cần xác nhận assertion |
| COND-USA-010 | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | TC-ST-TXN-015 | Dự kiến; cần xác nhận assertion |
| COND-USA-011 | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | TC-ST-TXN-018 | Dự kiến; cần xác nhận assertion |
| COND-USA-012 | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | TC-ST-USA-001 | Dự kiến; cần xác nhận assertion |
| COND-USA-013 | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | TC-ST-USA-001 | Dự kiến; cần xác nhận assertion |
| COND-USA-014 | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | TC-ST-USA-002 | Dự kiến; cần xác nhận assertion |
| COND-USA-015 | — | — | — | NFR-USA-05 | RSK-USA-03 | P1 | TC-ST-USA-002 | Dự kiến; cần xác nhận assertion |
| COND-USA-016 | — | — | — | NFR-USA-06 | RSK-USA-04 | P2 | TC-ST-TXN-033 | Dự kiến; cần xác nhận assertion |
| COND-USA-017 | — | — | — | NFR-USA-06 | RSK-USA-04 | P2 | TC-ST-USA-003 | Dự kiến; cần xác nhận assertion |
| COND-USA-018 | — | — | — | NFR-USA-06 | RSK-USA-04 | P2 | TC-ST-USA-004 | Dự kiến; cần xác nhận assertion |
| COND-USA-019 | — | — | — | NFR-USA-07 | RSK-USA-05 | P3 | TC-ST-TXN-002 | Dự kiến; cần xác nhận assertion |
| COND-USA-020 | — | — | — | NFR-USA-07 | RSK-USA-05 | P3 | TC-ST-USA-005 | Dự kiến; cần xác nhận assertion |
| COND-USA-021 | — | — | — | NFR-USA-07 | RSK-USA-05 | P3 | TC-ST-USA-006 | Dự kiến; cần xác nhận assertion |
| COND-USA-022 | — | — | — | NFR-USA-08 | RSK-USA-06 | P1 | TC-ST-REL-002 | Dự kiến; cần xác nhận assertion |
| COND-USA-023 | — | — | — | NFR-USA-08 | RSK-USA-06 | P1 | TC-ST-REL-002 | Dự kiến; cần xác nhận assertion |
| COND-USA-024 | — | — | — | NFR-USA-03 | RSK-USA-02 | P3 | TC-ST-USA-007 | Dự kiến; cần xác nhận assertion |
| COND-COM-001 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-001 | Dự kiến; cần xác nhận assertion |
| COND-COM-002 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-002 | Dự kiến; cần xác nhận assertion |
| COND-COM-003 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-003 | Dự kiến; cần xác nhận assertion |
| COND-COM-004 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-004 | Dự kiến; cần xác nhận assertion |
| COND-COM-005 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-005 | Dự kiến; cần xác nhận assertion |
| COND-COM-006 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-001, TC-ST-COM-002, TC-ST-COM-003, TC-ST-COM-004 | Dự kiến; cần xác nhận assertion |
| COND-COM-014 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-006 | Dự kiến; cần xác nhận assertion |
| COND-COM-015 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-007 | Dự kiến; cần xác nhận assertion |
| COND-COM-016 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-008 | Dự kiến; cần xác nhận assertion |
| COND-COM-017 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-009 | Dự kiến; cần xác nhận assertion |
| COND-COM-018 | — | — | — | NFR-COM-01 | RSK-COM-01 | P2 | TC-ST-COM-010 | Dự kiến; cần xác nhận assertion |

## Điểm mở trước bàn giao
- BUD-101: fixture 5 triệu, 10 ngày còn lại, không phân bổ; sau chi 500k mức 450k/ngày, sửa thành 800k mức 420k/ngày; kiểm tra ngày inclusive.
- Google, AI entrypoint, decimal UI, clock, fault injection, emulator và DB riêng chưa xác minh. Không ghi BLOCKED trước khi thực thi.
- Defect: ACC-009 DEF-ACC-002; ACC-010 DEF-ACC-003; REC-024 DEF-REC-001; SAV-006 DEF-SAV-001; RPT-025 DEF-RPT-003; RPT-021 DEF-RPT-004; REL-010 liên quan DEF-AUT-004 nhưng không thay thế concurrency backend. Không tạo defect trùng.
- Ứng viên hoãn TXN-031/032 REC-012/013 BUD-006 (NC-05 chỉ khi đủ căn cứ); COM-005 (NC-04), COM-008/010 (NC-02). Chưa duyệt hoãn. AI dataset chốt sau.
- Evidence theo 11-test-cases.md; tất cả NOT RUN; chưa có PASS/FAIL. Cần duyệt chi tiết fixture, kỹ thuật, assertion và tách dataset trước thực thi.

## Bàn giao thực thi theo đợt — 25/12/2026

Đã kiểm tra nhánh testing: backend và các nhánh backend ACC/BUD/CAT/REC/RPT/SAV/TXN; frontend AUT/ACC/CAT. Sự tồn tại nhánh không chứng minh CI PASS hoặc hoàn tất FE UT/IT. feature/frontend/pubspec.yaml có flutter_test nhưng chưa có integration_test. Chưa xác minh runner Android, DB riêng, API base URL hoặc APK. Không chạy trên Render/Neon production.

### Gate bắt buộc trước chạy
1. Chốt SHA feature, phiên bản Flutter/Dart, APK, backend và schema DB. Tạo nhánh testing/system riêng khi bắt đầu thực thi; không merge feature.
2. Chuẩn bị PostgreSQL riêng, migrate/seed, tài khoản A/B giả lập, timezone Asia/Ho_Chi_Minh. Xác minh API base URL của APK trỏ đúng môi trường; emulator dùng địa chỉ host phù hợp (10.0.2.2 nếu backend chạy trên host Android emulator chuẩn). Không dùng secret production.
3. Chạy smoke thật: mở app, đăng ký/login, tạo nguồn, thu/chi, xem báo cáo, logout; lưu screenshot/log/DB đối chiếu. Nếu smoke lỗi thì điều tra trước khi chạy nhóm phụ thuộc.
4. Đối chiếu báo cáo FE/BE UT/IT theo SHA, các defect mở; không yêu cầu tất cả PASS nhưng không có lỗi chặn luồng cần chạy. Không coi nhánh test là bằng chứng.
5. Manual ST có thể chạy sau gate mà không cần integration_test. Automation chỉ thêm dependency/harness trên nhánh test, xác minh emulator và runner trước.

### Thứ tự chạy
AUT → ACC/CAT → TXN → REC → BUD/SAV → RPT → REL/USA/COM; AI hoãn chuẩn bị dataset theo quyết định trước. Mỗi TC reset fixture, ghi expected/actual, ảnh UI, log, API/DB nếu được phép. Các ca P1/P2 giữ bằng chứng theo 11-test-cases.md. Nếu thiếu khả năng môi trường sau khi thử thực thi thì BLOCKED với nguyên nhân; nếu chưa thử thì NOT RUN. Không đổi expected hoặc tự sửa sản phẩm.

### Quy tắc fixture và RTM
- Với TC tổng hợp nhiều dataset độc lập (đặc biệt RPT-006/010/016/017/021, SAV-025/026/027), chưa bàn giao chạy chính thức; tách mã mới và cập nhật RTM sau khi duyệt. Không dùng alias hoặc gộp kết quả PASS.
- TC-ST-AUT-009 tham chiếu COND-AUT-043, AUT-010 tham chiếu COND-AUT-023, ACC-008 tham chiếu COND-ACC-025, ACC-002 tham chiếu COND-ACC-052, TXN-007 tham chiếu COND-TXN-043 (điều kiện I, không tính vào mẫu số ST). ACC-010 FR-ACC-02/DC-ACC-06; ACC-009 DEF-ACC-002.
- 348/348 chỉ có tham chiếu dự kiến; chưa chứng minh assertion đầy đủ. Các ca UI khóa thao tác chỉ xác minh UI, API rejection dùng IT riêng. Không tính coverage PASS.
- Mọi ca chưa có priority căn cứ trực tiếp giữ Chờ đối chiếu, không tự gán mức từ cảm tính. Các ca chưa đủ fixture phải hoàn thiện trước khi thực thi.

### Phân loại hiện tại
- Ứng viên chạy baseline: 145
- Chờ năng lực môi trường: 31
- Chờ tách/duyệt fixture: 10
- Ứng viên hoãn; chưa duyệt: 8

### Kết luận gate
Chưa GO thực thi toàn bộ. Có thể chuẩn bị môi trường và smoke; sau smoke PASS và xác minh fixture từng ca mới chạy đợt baseline. Không có kết quả ST thực tế trong lần cập nhật này.

## Chuẩn bị ST V1 — 26/12/2026
Ưu tiên AUT-003 (login đúng) làm pilot trên emulator, backend và DB thật; sau đó AUT/ACC/CAT/TXN. Google FE và AI hoãn V2. Demo TC-UT-AUT-029 PASS theo log người kiểm thử chỉ chứng minh runner thiết bị, không phải ST. Không chạy đồng thời UT/IT có reset DB. Chưa xác nhận smoke đầy đủ, fixture, SHA working tree và video; chưa GO toàn bộ. Script ST đặt frontend/integration_test/system/, tách demo UT/IT. Giữ 194 TC và lựa chọn sơ bộ, rà soát từng ca trước chạy; không đổi expected.

## Rà soát AUT V1 — 26/12/2026
Chọn 001–004, 006–009 (8/12); không chọn 005,010 vì trùng mục tiêu validation/xác thực đã kiểm tra ở cấp thấp hơn, chấp nhận rủi ro khác biệt UI; Google 011/012 hoãn V2. Không xóa TC/RTM. AUT-007/009 cần xác minh flag đổi mật khẩu và endpoint thật; không tự sửa sản phẩm hoặc ghi PASS nếu UI bị khóa. AUT-003 pilot: tài khoản A fixture độc lập, login qua UI thật, kiểm tra hồ sơ đúng và phiên truy cập tài nguyên bảo vệ; không mock. AUT-001/002 đối chiếu số user và dữ liệu mặc định; AUT-008 kiểm tra token cũ bị từ chối qua API test. DEF-AUT-007/008: đề xuất kiểm chứng cấp ST bằng thu hồi token thật và phản hồi trì hoãn có kiểm soát; chưa cấp TC mới, chưa xác nhận fixture/khả thi, không tạo defect trùng. Không chọn lặp biên email và race API đã kiểm thử IT. Tất cả ST AUT chưa chạy.

### Thiết kế thực thi AUT V1 — revision 1

Tiền đề chung: app thật BL-01, API local 10.0.2.2:8000/api/v1, DB test đã migrate; dùng A/B có sẵn cho ca không cần user độc lập; ca đăng ký hoặc thay đổi xác thực cần fixture riêng dạng st.autNNN.<run>@example.com, mật khẩu TestFinMate123!, tên ST User A; không dùng dữ liệu thật. Với ca cần user có sẵn, ưu tiên A/B đã chuẩn bị, xác nhận user và dữ liệu mặc định; tạo fixture riêng qua API test khi cần; bắt đầu app ở trạng thái chưa đăng nhập. Không reset DB khi suite khác chạy. Mật khẩu mới NewFinMate456!. Không lưu token/mật khẩu vào log. Normal chạy không chờ trình diễn; Demo thêm khoảng chờ quan sát. API/DB đối chiếu chỉ đọc ngoại trừ chuẩn bị fixture, không thay thế thao tác UI cần kiểm thử.

| TC | Tiền đề riêng | Thao tác trên app | Assertion UI và API/DB | Minh chứng |
|---|---|---|---|---|
| TC-ST-AUT-001 | Email chưa tồn tại | Welcome → Sign Up; nhập tên/email/password/confirmation hợp lệ; Sign Up | Đăng ký thành công; DB đúng một user, một CASH và bộ danh mục mặc định theo fixture seed; không nhân bản | UI sau đăng ký, số bản ghi trước/sau |
| TC-ST-AUT-002 | Email đã có user; lưu số bản ghi | Sign Up với email trùng, dữ liệu còn lại hợp lệ | Từ chối, không tạo phiên mới; số user/CASH/danh mục không tăng | UI lỗi và số bản ghi |
| TC-ST-AUT-003 | User A tồn tại | Welcome → Log In; nhập email và mật khẩu đúng; Log In; mở Profile | Vào vùng đã xác thực, tên/email đúng A; GET users/me bằng token phiên app trả hồ sơ A | UI hồ sơ, HTTP status và ID đã che thông tin nhạy cảm |
| TC-ST-AUT-004 | User A tồn tại | Log In với email A, mật khẩu WrongFinMate123! | Không vào vùng bảo vệ, có thông báo từ chối; không có phiên app hợp lệ mới | UI lỗi, kiểm tra trạng thái phiên |
| TC-ST-AUT-006 | A đã login, lưu tên/email | Profile → Edit Profile; sửa tên thành ST User Updated; thử sửa Email; Save Changes; mở lại hồ sơ | Tên mới hiển thị và lưu DB/API; email không đổi, trường email chỉ đọc | UI trước/sau, API/DB hồ sơ |
| TC-ST-AUT-007 | A đã login; endpoint password và flag đã xác minh | Profile → Change Password; nhập mật khẩu cũ đúng, mật khẩu mới và xác nhận; submit; logout; thử login mật khẩu cũ rồi mới | Đổi thành công; mật khẩu cũ bị từ chối, mật khẩu mới đăng nhập đúng A | UI đổi mật khẩu, hai kết quả login |
| TC-ST-AUT-008 | A đã login; lưu token phiên app trong bộ nhớ test và số dữ liệu mặc định | Profile → Log Out → xác nhận; thử GET users/me bằng token cũ; login lại A | Về vùng chưa xác thực; token cũ trả 401; login lại đúng A, số CASH/danh mục không tăng | UI logout/login, HTTP status, số bản ghi |
| TC-ST-AUT-009 | A đã login; endpoint password và flag đã xác minh | Change Password; nhập mật khẩu hiện tại sai, mật khẩu mới hợp lệ và xác nhận đúng; submit; logout; login lại bằng mật khẩu cũ | Từ chối đổi; mật khẩu cũ vẫn đăng nhập được; không báo thành công | UI lỗi và login đối chứng |

Cổng kỹ thuật: kiểm tra API_BASE_URL trước khi khởi động app; mặc định mã nguồn là Render nên không chạy nếu thiếu override local. ENABLE_PASSWORD_CHANGE mặc định false; chỉ bật trên build test sau xác minh PATCH users/me/password. Kiểm tra giới hạn throttle auth và không tự tăng giới hạn để che lỗi; phân loại lỗi fixture/runner riêng. Các assertion token app cần đọc session thật qua provider hoặc cơ chế test-only không sửa logic sản phẩm. Nếu chưa lấy được token hoặc DB evidence thì không kết luận PASS toàn ca. Các ca DEF-AUT-007/008 vẫn là đề xuất mở rộng, chưa cấp ID. Chưa chạy bất kỳ ST nào.

### Quyết định dùng chung DB ST V1 — 26/12/2026
Người kiểm thử xác nhận đã tạo DB test và hai user A/B. Dùng chung finmate_test cho ST V1, A cho nghiệp vụ chính, B cho cách ly dữ liệu; user tạm chỉ khi cần đăng ký hoặc thay đổi xác thực độc lập. Mỗi ca ghi nhận trạng thái ban đầu, chuẩn bị fixture và dọn dữ liệu thuộc ca hoặc khôi phục snapshot khi cần; không phụ thuộc kết quả ca trước. AUT-007/009 ưu tiên user tạm để bảo toàn mật khẩu A/B. Không chạy đồng thời suite có reset/ghi DB; không migrate:fresh, db:wipe hoặc RefreshDatabase trên DB ST khi chưa sao lưu và xác nhận phương án khôi phục. Không xóa dữ liệu ngoài fixture. Chưa xác minh lại thông tin A/B, snapshot hoặc cấu hình DB từ máy local; không ghi thông tin đăng nhập vào Git.

### Fixture baseline ST V1 — xác minh local 26/12/2026
Nguồn: kết quả SELECT và schema psql do người kiểm thử cung cấp; chưa xác minh độc lập kết nối API hoặc snapshot.

| Thuộc tính | A | B |
|---|---|---|
| Email | finmate.st.a@example.com | finmate.st.b@example.com |
| Họ tên | FinMate Test A | FinMate Test B |
| user_id quan sát | 12 | 13 |
| account_id CASH quan sát | 4 | 5 |
| Nguồn tiền | 1 CASH ACTIVE | 1 CASH ACTIVE |
| initial_balance | 0.00 | 0.00 |
| Danh mục | 57 (9 INCOME, 48 EXPENSE) | 57 (9 INCOME, 48 EXPENSE) |
| TXN/REC/BUD/SAV | 0/0/0/0 | 0/0/0/0 |

Schema: users.user_id/full_name; accounts.account_id/user_id/initial_balance; categories.category_id/user_id; transactions.transaction_id/account_id (không có user_id); recurring_schedules.schedule_id/account_id; recurring_occurrences.occurrence_id/schedule_id; budgets.budget_id/user_id; saving_goals.goal_id/user_id; goal_contributions.contribution_id/goal_id/account_id; personal_access_tokens.id/tokenable_id/tokenable_type. Tra ID theo email, không hardcode ID quan sát. Không coi initial_balance là số dư hiện tại. Kiểm tra quyền sở hữu TXN/REC qua accounts; occurrence qua schedule. AUT-001/002/008 đối chiếu dữ liệu mặc định 1 CASH và 57 danh mục (9/48), xác minh seed khi build thay đổi. Lỗi hiển thị tiếng Việt psql WIN1252 đã chuyển client UTF8, terminal còn mojibake; chưa kết luận lỗi sản phẩm. Chờ xác nhận backup pg_dump, API local, đăng nhập thật A/B và smoke. Không lưu mật khẩu/token/dump vào Git. Không ghi PASS ST từ SELECT fixture.


### Cấu hình tài khoản fixture dùng chung ST V1 — 26/12/2026

| Thuộc tính | User A | User B |
|---|---|---|
| Mã fixture | ST-V1-USER-A | ST-V1-USER-B |
| Email | finmate.st.a@example.com | finmate.st.b@example.com |
| Vai trò kiểm thử | Chủ dữ liệu nghiệp vụ chính | Người dùng độc lập để đối chứng cách ly dữ liệu |
| Mật khẩu local | ST_PASSWORD_A | ST_PASSWORD_B |
| Trạng thái mật khẩu | Người kiểm thử xác nhận đã có | Người kiểm thử xác nhận đã có |

Hai tài khoản hiện dùng cùng mật khẩu test do người kiểm thử cung cấp; giá trị thực chỉ lưu ở cấu hình local ngoài Git, không đưa vào báo cáo công khai. Không hardcode mật khẩu trong Dart hoặc PowerShell được commit. Truyền ST_PASSWORD_A/ST_PASSWORD_B qua biến môi trường local và dart-define tương ứng khi script yêu cầu; không in giá trị vào log. Email là định danh fixture, không dùng ID DB cố định. Không dùng tài khoản này trên production. Người kiểm thử xác nhận đã sao lưu DB; chưa kiểm tra độc lập file dump. AUT-007/009 dùng user tạm riêng, không đổi mật khẩu A/B. AUT-003 lần chạy đầu build/cài APK thành công nhưng BLOCKED ở precondition do ST_PASSWORD_A rỗng; chưa kiểm chứng đăng nhập thực tế, không phải defect sản phẩm. Cần chạy lại sau khi cung cấp cấu hình hợp lệ.


### Nhật ký thực thi ST V1 — AUT-003 pilot, 26/12/2026

| Run | TC | Kết quả | Minh chứng / ghi chú |
|---|---|---|---|
| AUT-003 pilot 1 | TC-ST-AUT-003 | BLOCKED | Build/cài APK thành công; StConfig.validate báo ST_PASSWORD_A rỗng; chưa thực hiện nghiệp vụ; không phải defect. |
| AUT-003 pilot 2 | TC-ST-AUT-003 | PASS | Log PowerShell do người kiểm thử cung cấp: build 78.6s, install 2.6s, tổng 02:20, +1 All tests passed. Chạy riêng AUT-003 trên emulator, API local, ST_DEMO=true. |

Baseline BL-01; script tham chiếu testing/system commit 98ae7aa; SHA checkout thực tế và log gốc/video chưa được cung cấp, cần bổ sung khi đóng nhóm. PASS dựa trên log thực thi người kiểm thử cung cấp, không suy rộng sang TC khác. Không ghi mật khẩu/token. Các ca AUT còn lại chưa thực thi.


### AUT V1 — thực thi toàn nhóm lần 1
Log người kiểm thử: 04:19 +6 -2; AUT-001/002/003/004/006/008 pass script; 001/002/008 còn đối chiếu DB theo thiết kế. AUT-007 fail tại đăng nhập đối chứng sau đổi mật khẩu (HomeScreen timeout), nguyên nhân chưa xác minh. AUT-009 fail do pageBack tìm nút mặc định không tồn tại; mã nguồn dùng IconButton Icons.arrow_back; thông báo sai mật khẩu hiện tại đã qua assertion. Không tạo defect sản phẩm khi chưa xác minh. Commit script b285325 sửa locator và bổ sung chẩn đoán re-login; chưa chạy lại. Auth throttle 10 request/phút/IP là yếu tố cần kiểm tra, chưa xác nhận là nguyên nhân. SHA local và log gốc chưa được cung cấp. Fixture tạm quan sát: st.aut001.1798251769770021@example.com, st.aut007.1798251834003947@example.com, st.aut009.1798251939608460@example.com. Không xóa trước khi đối chiếu.


### AUT V1 — chạy lại 26/12/2026
AUT-007 và AUT-009: PASS theo log local người kiểm thử cung cấp, 02:22 +2 All tests passed; fixture st.aut009.1798252301626534@example.com. Giữ lịch sử FAIL trước sửa script; không tạo defect mới. Tổng 8/8 script PASS, trong đó 001/002/008 chờ đối chiếu DB; 5/8 PASS đầy đủ theo assertion script, 3/8 chưa đóng minh chứng DB. Hai ca không chọn và hai ca hoãn V2 không tính vào 8 ca chạy.

| Mã môi trường | Cấu hình |
|---|---|
| ENV-ST-V1-LOCAL | Windows PowerShell, D:/finmate-st-v1/frontend; Flutter integration_test, ST_DEMO=true; Laravel API thật http://10.0.2.2:8000/api/v1; PostgreSQL finmate_test; ENABLE_PASSWORD_CHANGE=true; BL-01 |
| Thiết bị | Android emulator-5554, API 37 (Android 17), sdk gphone16k x86_64 theo danh sách thiết bị đã cung cấp; không phải thiết bị vật lý |
| Nguồn kết quả | Thực thi local, không phải CI; log do người kiểm thử cung cấp |
| Phiên bản script | b285325 là commit sửa tham chiếu; SHA checkout thực tế, phiên bản Flutter/Dart tại lần chạy và log gốc chưa được xác nhận độc lập |

Quy ước bảng AUT: ngày chạy là ngày thực thi được báo cáo; môi trường/thiết bị tham chiếu cấu hình trên. Không suy rộng PASS sang V2. Các nhận định chưa chạy trong các mục lịch sử trước đó được thay thế về trạng thái hiện tại bởi nhật ký này.


### CAT V1 — rà soát thiết kế thực thi 26/12/2026
Chọn 7 TC hiện có, không thêm ID. BR-CAT-01..09, DC-CAT-01..09; dùng fixture A, tên riêng ST-CAT-<TC>-<run>, tra ID từ API, không sửa danh mục mặc định, không reset DB. Fixture riêng mỗi ca; API thật dùng chuẩn bị dữ liệu phụ và đọc đối chứng, thao tác mục tiêu qua UI. CAT-001 tạo A→B→C qua UI, xác minh parent/type/ownership; CAT-002 chuẩn bị cây riêng A→B→C và D, sửa cha A thành D qua UI, xác minh toàn cây; CAT-003 mở picker cha của A, xác minh A/B/C không thể chọn và D có thể chọn, dữ liệu không đổi; CAT-004 sửa tên, need_type và icon food→transport, giữ expected FR-CAT-04, nếu không có control icon ghi FAIL liên kết DEF-CAT-001, không tạo lỗi trùng; CAT-005 edit EXPENSE, xác minh type chỉ đọc và API giữ EXPENSE; CAT-006 chuẩn bị giao dịch thật dùng danh mục riêng, deactivate qua UI, xác minh INACTIVE/unavailable, giao dịch cũ còn và picker giao dịch mới không cho chọn; CAT-007 chuẩn bị danh mục INCOME/EXPENSE riêng, chọn loại giao dịch và xác minh picker chỉ cho chọn đúng loại. Không coi API setup là thao tác UI mục tiêu. CAT-003/007 thuộc V1, sửa nhãn hoãn V2 do phân loại nhầm trước đó. DEF-CAT-002 cần fault injection có kiểm soát, chưa chọn ST; Q-CAT-FE-01 giữ minh chứng UT/IT, không thêm ST khi chưa có oracle và fixture. Chưa viết/chạy script CAT, chưa xác nhận PASS/FAIL ST. Môi trường dự kiến ENV-ST-V1-LOCAL; không chạy song song ACC trên DB chung.


### Nhật ký CAT V1 — CAT-V1-R01 (26/12/2026)
Nguồn: log PowerShell local do người kiểm thử cung cấp. Windows, D:/finmate-st-v1/frontend, emulator-5554 Android API 37 theo cấu hình đã khai báo, Laravel API http://10.0.2.2:8000/api/v1, PostgreSQL finmate_test, ST_DEMO=true. Đường dẫn SDK trong log: flutter_windows_3.47.3-stable; chưa xác minh flutter --version hoặc SHA checkout. Script tham chiếu 2d56ca1. Build APK 74,9s; tổng 05:22; 2 PASS, 5 FAIL framework. Không phải CI.

| TC | Kết quả lần 1 | Minh chứng / phân loại | Hành động |
|---|---|---|---|
| CAT-001 | FAIL | 02:09, StateError No element, createUi dòng 89, .last trên finder rỗng | Sửa locator, chạy lại |
| CAT-002 | FAIL | 02:38, StateError No element, dòng 133, .last trên finder rỗng | Sửa locator, chạy lại |
| CAT-003 | PASS | Suy từ thứ tự suite và bộ đếm +1 trước CAT-004 | Giữ kết quả |
| CAT-004 | FAIL | 03:43, dòng 189, không có transport sau thao tác icon; tên và need type đã qua assertion | DEF-CAT-001, không tạo trùng |
| CAT-005 | FAIL | 04:06, RenderFlex ngang 35px; lỗi inspector phát sinh khi mô tả lỗi | Nghi vấn UI, xác minh riêng |
| CAT-006 | FAIL | 04:46, RenderFlex dọc 2,9px, category_widgets.dart:91; fixture ST-CAT-006-1798253323363668, transaction id 1; đã qua assertion nghiệp vụ trước khi framework báo lỗi | Nghi vấn UI, xác minh riêng |
| CAT-007 | PASS | Suy từ thứ tự suite và tổng +2 -5 | Giữ kết quả |

Sửa script CAT-001/002 tại ef524be25d5ebb098ffaf41e0b029270d92c6cdc: cuộn dropdown trước khi chọn, không dùng .last trên finder tên chưa tồn tại. Chưa chạy lại. Không tắt Flutter layout assertions, không sửa sản phẩm. Log gốc hiện do người kiểm thử cung cấp trong chat, chưa xác nhận file local. Không tính lỗi script thành defect sản phẩm. Hai overflow chưa gán defect mới trước đối soát.


### Quy tắc lưu kết quả thực thi và minh chứng chung
Áp dụng [10d-execution-log-rules.md](10d-execution-log-rules.md): XML gốc theo Run ID là minh chứng tự động chính; bảng TC lưu verdict chính thức, metadata dùng chung theo run. Không bắt buộc bảng Execution Log riêng; giữ lịch sử cũ, không ghi đè minh chứng, không suy PASS từ thiếu đối chứng.


### CAT V1 — R02 (26/12/2026)

Evidence: `CAT-V1-20261226-100538-577.xml` (user-provided local JUnit XML; 4 tests, 4 errors, 0 skipped; timestamp 2026-12-26T03:09:49, timezone unspecified). ENV-ST-V1-LOCAL, emulator-5554 API37 per preceding run context; actual checkout SHA/tool versions not supplied in XML. Script reference ef524be, actual SHA unverified. R01 retained.

| TC | Runner | Verdict | Seconds | Actual / evidence |
|---|---|---|---:|---|
| TC-ST-CAT-001 | ERROR | FAIL | 54.082 | Dropdown overflow 50px, line 192; fixture ST-CAT-001-1798254439525345; DEF-CAT-003 |
| TC-ST-CAT-002 | ERROR | FAIL | 42.082 | Dropdown overflow 50px and grid Column 2.9px, lines 192/91; DEF-CAT-003/004 |
| TC-ST-CAT-005 | ERROR | FAIL | 21.877 | Same two layout defects; DEF-CAT-003/004 |
| TC-ST-CAT-006 | ERROR | FAIL | 39.639 | Grid Column overflow 2.9px; fixture ST-CAT-006-1798254553231489, transaction 3; DEF-CAT-004 |

No No element error in R02. Inspector ancestor errors secondary to overflow diagnostics, not separate defect. Business assertions not independently certified by XML. Latest V1: 2 PASS, 5 FAIL of 7 (28.57%); no product fix; retest after fix. Raw XML remains local/user attachment, not committed.

### TXN V1 — kết quả 27/12/2026

Thiết kế 39 TC; chọn 10 Core/Risk-based, 23 không chọn và 6 AI hoãn BL-02. 9 PASS, 1 FAIL, 0 BLOCKED cuối kỳ; 90% PASS, 10/10 ca chọn đã chạy. Không suy rộng sang 39 TC. V2 chưa chạy. Thiết bị Samsung SM-G935F Android 8 API26 ARM64, USB adb reverse, API local 127.0.0.1:8000/api/v1; runner tham chiếu a36061a, SHA thực tế/metadata chưa cung cấp. Fixture user riêng từng TC. Không sửa sản phẩm.

| TC | Verdict | XML Run ID (TXN-V1-20261227-) | Giây |
|---|---|---|---:|
| TC-ST-TXN-001 | PASS | 084814-361 | 103.794 |
| TC-ST-TXN-002 | PASS | 084814-361 | 62.328 |
| TC-ST-TXN-003 | PASS | 084814-361 | 46.048 |
| TC-ST-TXN-006 | PASS | 084814-361 | 44.83 |
| TC-ST-TXN-007 | PASS | 084814-361 | 54.148 |
| TC-ST-TXN-009 | PASS | 090450-212 | 83.749 |
| TC-ST-TXN-011 | FAIL — DEF-TXN-002 | 090658-419 | 84.683 |
| TC-ST-TXN-015 | PASS | 090911-936 | 75.094 |
| TC-ST-TXN-017 | PASS | 091114-558 | 89.794 |
| TC-ST-TXN-027 | PASS | 091331-662 | 58.901 |

Run 084814-361: 5 PASS, 5 ERROR NetworkApiException tại setup updateAccount dòng 88 (009/011/015/017/027); retest riêng đã vượt qua. Nguyên nhân mạng chưa xác minh. Run 090426-370 lỗi CMD pipe trong Filter, chưa chạy TC. Hai run emulator 080856-890/081600-290 bị timeout adb trước TC; lịch sử 26/12 102117-175 lỗi locator, 103103-341 5 PASS/5 ERROR script. Giữ minh chứng cũ. XML do người kiểm thử cung cấp, chưa commit raw; cảnh báo widget run đầu cần rà soát.

Lý do không chọn: 004/005/008 biên số tiền, 010/012/013 biến thể sửa, 014/016/018/019 biến thể hủy, 020–026 ngày hiệu lực (cần thêm kiểm soát thời gian), 028 phân quyền, 029–033 truy vấn/lọc: ưu tiên luồng chính và rủi ro cache, chấp nhận khoảng trống ST V1; không khẳng định đã bao phủ ở cấp khác. 034–039 AI hoãn V2.

RTM: giữ mapping condition hiện có; COND-TXN-070 có bằng chứng FAIL cache nguồn cũ (011); các mapping còn lại chưa xác nhận từng assertion, không nâng coverage chỉ từ verdict TC. 

### TXN V1 — trạng thái hồ sơ và lưu trữ
Thực thi 10/10 ca chọn đã hoàn thành; 9 PASS/1 FAIL. ENV-ST-V1-USB, ngày 27/12/2026. XML gốc lưu local theo Run ID, không bắt buộc commit Git theo 10d; sao lưu Drive hoãn đến cuối đợt V1 theo quyết định người kiểm thử; metadata thực tế chưa xác nhận. RTM giữ mapping hiện có, COND-TXN-070 liên kết DEF-TXN-002; rà từng assertion và cảnh báo widget còn mở, không tuyên bố đóng toàn bộ hồ sơ. Không cần chạy lại toàn bộ suite chỉ vì thay đổi quy tắc lưu trữ.

### TXN — đối soát oracle thực tế (27/12/2026)
Đọc script frontend/integration_test/system/txn_system_test.dart trên testing/system; đối chiếu verdict XML đã cung cấp. Không suy coverage toàn FR/BR từ một TC.

| TC | Assertion đã đối chiếu với script | Kết quả |
|---|---|---|
| 001 | UI tạo thu, API amount/type/account/category, một TXN, bank 18 triệu | PASS |
| 002 | UI tạo chi, API bank 9.5 triệu, BUD/RPT từ 0 lên 500k, một TXN | PASS |
| 003 | UI chuyển, API source/destination, category null, bank 8 triệu/CASH 4 triệu, overview 12 triệu, một TXN | PASS |
| 006 | UI lỗi form, outcomeUnknown false, bank 10 triệu, không TXN, BUD/RPT 0 | PASS |
| 007 | Dropdown loại nguồn đi khỏi đích, UI required fields, bank/CASH không đổi, không TXN | PASS |
| 009 | UI sửa chi, API amount 800k, bank 9.2 triệu, BUD/RPT 800k, daily 450k→420k, một TXN | PASS |
| 011 | API accountId CASH, bank 10 triệu/CASH 1.5 triệu đã qua; cache BANK 9.5 triệu sai; cache CASH chưa đến assertion | FAIL DEF-TXN-002 |
| 015 | UI thông báo hủy, API isCancelled true, bank 10 triệu, BUD/RPT 0 | PASS |
| 017 | UI từ chối hủy, API isCancelled false, bank 1 triệu, hai TXN | PASS |
| 027 | UI cảnh báo thiếu tiền dành riêng và ba số tiền, API current 5 triệu/reserved 6 triệu/available -1 triệu, một TXN | PASS |

RTM condition đối chiếu trực tiếp: COND-TXN-001/002 (001), 003/004 (002), 005/006/044/047 (003: chỉ các oracle nêu trên), 068 (009), 070 (011, FAIL cache), 077 (015). Mapping khác giữ dự kiến nếu chưa đủ oracle; không tự nâng coverage. Cảnh báo hit-test run đầu: chưa có log đầy đủ để xác định thao tác cụ thể; không có assertion failure ở 5 ca PASS, không tạo defect từ cảnh báo đơn lẻ; ghi hạn chế. Thực thi hoàn thành, hồ sơ kết quả đã đối soát oracle; sao lưu Drive cuối V1, metadata và cảnh báo chi tiết còn chưa xác minh.

### ST-BUD V1 — thiết kế thực thi 10 ca (27/12/2026)
Fixture riêng từng TC, đăng ký UI, BANK 10 triệu, ngân sách 5 triệu, ngưỡng 80%, kỳ hôm nay đến hôm nay+9 theo Asia/Ho_Chi_Minh; API chỉ chuẩn bị và đối chứng, thao tác mục tiêu qua UI. Không reset DB. ENV-ST-V1-USB hoặc emulator ghi theo run. Tất cả chưa chạy.

| TC | Luồng / bước chính | Oracle UI và API | Condition dự kiến |
|---|---|---|---|
| 001 | Tạo ngân sách qua form, mở chi tiết | 5 triệu còn lại, chi 0, 0%, ngưỡng 80%, một bản ghi; kiểm tra không overflow. Biến thể tiền lớn DEF-BUD-005 chỉ khi đủ fixture, viewport và ghi riêng oracle | 039,055 |
| 002 | Tạo ngân sách rồi tạo ngân sách khác cùng kỳ | UI từ chối; API chỉ có ngân sách ban đầu, không đổi số dư | 021 |
| 004 | Mở chi tiết, giữ cache nếu khả thi, tạo chi 3 triệu qua UI, đọc lại | Chi 3 triệu, 60%, còn 2 triệu, không cảnh báo ngưỡng; BANK 7 triệu. DEF-BUD-006 chỉ kết luận tái hiện nếu chứng minh cache còn sống và id ngoài list; nếu không ghi chưa bao phủ biến thể | 041,056,060 |
| 005 | Tạo chi 4 triệu | 80%, còn 1 triệu, cảnh báo đạt ngưỡng; BANK 6 triệu | 056,060; BR-BUD-08 |
| 007 | Tạo chi 5 triệu | 100%, còn 0, cảnh báo; BANK 5 triệu | 057,060 |
| 008 | Tạo chi 6 triệu | 120%, còn -1 triệu, cảnh báo; BANK 4 triệu | 058,060 |
| 009 | Tạo chi 1 triệu, sửa tên và hạn mức thành 6 triệu | Chi vẫn 1 triệu, còn 5 triệu, tỷ lệ 16.66%; BANK 9 triệu, TXN không đổi | BR-BUD-06/07/21 |
| 010 | Tạo chi 1 triệu hôm nay, sửa kỳ bắt đầu ngày mai, kết thúc hôm nay+9 | Chi trong kỳ mới 0, còn 5 triệu, BANK 9 triệu và TXN giữ nguyên | BR-BUD-19/20/21 (19 chỉ nếu kỳ đã hết; fixture này không chứng minh 19) |
| 011 | Tạo chi 1 triệu, ngừng ngân sách, mở lịch sử | INACTIVE, chi lịch sử 1 triệu, BANK 9 triệu, TXN giữ nguyên | BR-BUD-14 |
| 015 | Tạo mục tiêu còn thiếu 2 triệu, kỳ tích lũy trùng 10 ngày ngân sách, chưa đóng góp; tạo chi 4 triệu | Phân bổ 2 triệu, hạn mức khả dụng 3 triệu, còn -1 triệu, daily -100k nếu đủ 10 ngày, cảnh báo mất cân đối, BANK 6 triệu | BR-BUD-10/11/12/13/16 |

Mapping condition dùng tiền tố COND-BUD-. Chỉ là thiết kế, không nâng coverage thực thi. DEF-BUD-005 cần dữ liệu tiền lớn và viewport hẹp; DEF-BUD-006 cần cache sống ngoài danh sách, không ép invalidate hoặc mock response. Nếu không tái hiện đúng tiền đề, ghi giới hạn và giữ kết quả IT hiện có. Không tạo thêm TC ST ngoài 10 mã chọn. Minh chứng theo 10d, sao lưu cuối V1.


### Nhật ký ACC V1 — 27/12/2026 (retest 006)

| TC | Run / evidence local | Actual | Verdict / xử lý |
|---|---|---|---|
| TC-ST-ACC-006 | XML ACC-006 timestamp 03:37:11 UTC (tên file chưa xác minh); script 905d2e4; SM-G935F API 26; 230.47s | Hai nguồn tạo qua UI ID 131/132; picker thiếu nguồn đối chứng ACTIVE 131; assertion _primePicker dòng 487 thất bại trước kích hoạt lại. | ERROR (XML); nghiệp vụ kích hoạt lại chưa đánh giá được; phát hiện DEF-ACC-004. |

Giữ expected gốc. Không tính ca 006 là PASS hoặc FAIL nghiệp vụ kích hoạt lại. Retest riêng bằng fixture tồn tại trước phiên; giữ nguyên cache trong luồng kiểm thử. Chưa có XML retest 005/010 trong lượt này. SHA sản phẩm thực tế chưa xác minh metadata.


### Tổng hợp thực thi ACC V1 — 27/12/2026

| TC | Verdict | Actual / evidence local |
|---|---|---|
| TC-ST-ACC-001 | PASS | Tạo nguồn thường; số dư và khả dụng đúng. Run ACC-V1-20261227-093419-994.xml. |
| TC-ST-ACC-002 | PASS | Sửa nguồn chưa phát sinh giao dịch; run trên. |
| TC-ST-ACC-003 | PASS | Từ chối sửa số dư ban đầu sau giao dịch; run trên. |
| TC-ST-ACC-004 | NOT RUN | Không chọn, đã phủ UT/IT. |
| TC-ST-ACC-005 | FAIL — DEF-ACC-004 | ACC-V1-20261227-111220-473.xml; 268.396s; nguồn INACTIVE 145 vẫn có trong picker nguồn chuyển; đối chứng 144 có mặt. Lịch sử và API từ chối đạt; picker nguồn nhận, REC, SAV chưa thực thi. |
| TC-ST-ACC-006 | FAIL — DEF-ACC-004 | ACC-V1-20261227-131859-450.xml; 429.112s; API ACTIVE và số dư đúng (assertion trước điểm lỗi đã qua), picker thiếu nguồn 162; đối chứng 156 có mặt; chưa thực hiện chuyển khoản. |
| TC-ST-ACC-007 | PASS | Tạo nguồn tiết kiệm, số dư và khả dụng đúng; run ban đầu. |
| TC-ST-ACC-008 | NOT RUN | Không chọn, đã phủ UT/IT. |
| TC-ST-ACC-009 | PASS | Kịch bản đảo thứ tự phản hồi bộ lọc đạt; không đóng DEF-ACC-002. |
| TC-ST-ACC-010 | FAIL | ACC-V1-20261227-103909-007.xml; 48.541s; XML ERROR do assertion; UI chặn số dư trống, DEF-ACC-003. |

8 ca chọn: 5 PASS, 3 FAIL nghiệp vụ, 0 ERROR chưa kết luận; tỷ lệ PASS 62.5%. 2 ca không chọn ngoài mẫu số. Kết thúc thực thi ST ACC V1, không đồng nghĩa nghiệm thu. Android thật SM-G935F API 26, backend local; SHA sản phẩm thực tế chưa đối chiếu metadata. Giữ XML gốc và lịch sử từng run; không đổi expected.


### ST-BUD V1 — kết thúc thực thi 27/12/2026
16 thiết kế, 10 chọn và đã thực thi, 6 không chọn; 7 PASS (70%), 2 FAIL (20%), 1 PARTIAL (10%). Đóng đợt thực thi có ngoại lệ 015, không đóng defect. Không chạy lại V1 theo quyết định người kiểm thử.
| TC-ST-BUD | Kết quả cuối | Run ID (file XML cùng tên) | Minh chứng |
|---|---|---|---|
| 001 | FAIL | BUD-V1-20261227-095348-681 | Tạo và kiểm tra cơ bản qua; viewport 360x640, overflow 1.9 px x3 và 21 px; DEF-BUD-005 |
| 002 | PASS | BUD-V1-20261227-110046-357 | Trùng kỳ bị từ chối; giữ một bản ghi và BANK 10 triệu; 494.643s |
| 004 | FAIL | BUD-V1-20261227-095348-681 | API chi 3 triệu, còn 2 triệu, 60%, NORMAL; cache 0; giữ provider bằng listener và đổi filter bằng controller (hybrid, không chứng minh luồng UI thuần); DEF-BUD-006 |
| 005 | PASS | BUD-V1-20261227-095348-681 | 80%, WARNING |
| 007 | PASS | BUD-V1-20261227-095348-681 | 100%, EXCEEDED |
| 008 | PASS | BUD-V1-20261227-095348-681 | 120%, EXCEEDED, còn -1 triệu |
| 009 | PASS | BUD-V1-20261227-095348-681 | Sửa tên/hạn mức 6 triệu, chi 1 triệu, 16.66%, BANK 9 triệu, giữ giao dịch |
| 010 | PASS | BUD-V1-20261227-095348-681 | Dời kỳ, chi trong kỳ 0, BANK 9 triệu, giữ giao dịch |
| 011 | PASS | BUD-V1-20261227-095348-681 | INACTIVE, chi lịch sử 1 triệu, BANK 9 triệu, giữ giao dịch |
| 015 | PARTIAL | BUD-V1-20261227-112047-869 | API phân bổ 2 triệu, hiệu dụng 3 triệu, chi 4 triệu, còn -1 triệu, 10 ngày, -100k/ngày, có cảnh báo; UI Planning Warnings chưa tìm thấy, chưa cuộn; 5808.057s |

Lịch sử: run 095348-681 có 6 PASS/4 errors; 002 timeout locator, 015 fixture gửi target_date thay deadline. Run 104439-667 (002) và lần chạy lại 015 trước run cuối (Run ID cần đối chiếu XML) lỗi nhiều Scrollable, chưa đến oracle. Script sửa e80691b, c6edcec; run cuối 002 PASS, 015 chỉ thiếu oracle UI. XML cuối 015 vẫn errors=1, PARTIAL là phân loại nghiệp vụ, không đổi XML. Không suy diễn cảnh báo UI đã hiển thị; xác minh thủ công sau hoặc V2. Không thêm bug mới. Chưa xác minh metadata SHA/DB, sao lưu Drive cuối baseline. Thời gian bất thường chưa xác định nguyên nhân. Không thêm ca nhập 0/ngày sai vào V1 đã chạy.

#### Ghi chú bàn giao lần chạy ST-BUD tiếp theo
- Script: frontend/integration_test/system/bud_system_test.dart, nhánh testing/system, commit b0f0e953da00252fec76ceac8dd859d7956efea6. Sửa sau thực thi V1: cuộn ListView tới Planning Warnings, tối đa 12 lượt, duration 100ms/lượt, kiểm tra hitTestable. Chưa chạy kiểm chứng bản sửa; không đổi expected hay kết quả V1 PARTIAL.
- Khi chuẩn bị V2, xác minh baseline sản phẩm và tích hợp bản sửa script vào checkout V2 trước khi chạy; ưu tiên TC-ST-BUD-015 (oracle UI), 001/004 nếu defect tương ứng đã sửa. Không tự động chạy lại toàn bộ V1. Dùng runner với -Baseline V2 -Filter TC-ST-BUD-015 và thiết bị phù hợp; lưu XML/JSON/metadata riêng V2. Nếu không tìm thấy cảnh báo, kiểm tra dữ liệu API, trạng thái provider và vùng cuộn trước khi phân loại defect. Không sửa expected để ép PASS.
- Thời gian 015 V1 bất thường 5808.057s; nguyên nhân chưa xác định. Giới hạn lượt cuộn không phải giới hạn wall-clock toàn ca. Helper/runner chung chưa sửa; cần rà soát riêng trước đợt chạy tiếp theo. Không ghi nhận tối ưu tốc độ đã được kiểm chứng.

#### Phân tích sai lệch và bảo trì kịch bản ST-BUD — tư liệu báo cáo
| TC | Hiện tượng | Phân loại | Xử lý và kết quả |
|---|---|---|---|
| 001 | Tràn layout BudgetMetric trên viewport 360x640 | Product defect DEF-BUD-005 | FAIL; giữ Open, liên kết bug cũ |
| 004 | API chi 3 triệu nhưng summary cache 0 | Product defect DEF-BUD-006, minh chứng hybrid | FAIL; giữ Open; chưa chứng minh luồng UI thuần |
| 002 | Locator trùng chữ tiêu đề/nút; sau sửa gặp nhiều Scrollable | Test script defect | Định vị FilledButton và Scrollable ngoài; chạy lại PASS |
| 015 | Fixture dùng target_date thay deadline; sau sửa gặp nhiều Scrollable | Test script/fixture defect | Sửa payload, xác nhận deadline và allocation trước giao dịch; oracle API lần cuối PASS |
| 015 | Không tìm thấy Planning Warnings ở cuối ListView | Partial verification; nghi vấn locator chưa cuộn | Sửa script cuộn có giới hạn; chưa kiểm chứng lại, giữ PARTIAL, không tạo bug mới |
| 015 | 5808.057 giây theo XML | Bất thường thời gian thực thi, nguyên nhân chưa xác định | Không quy kết lỗi thiết bị/mạng/sản phẩm; rà soát helper và metadata ở đợt sau |

**Nhận xét dùng cho báo cáo:** Kết quả tự động không đồng nhất với kết luận lỗi sản phẩm. Nhóm đối chiếu oracle API, mã nguồn giao diện và fixture để phân loại sai lệch; bảo toàn XML gốc, liên kết defect đã tồn tại, ghi nhận lịch sử sửa script và chỉ công nhận PASS khi đủ minh chứng. Với TC-015, API xác nhận các phép tính ngân sách và có cảnh báo nhưng chưa chứng minh cảnh báo hiển thị; việc bổ sung cuộn là biện pháp sửa kịch bản chưa được kiểm chứng. Đợt V1 kết thúc có ngoại lệ, không đồng nghĩa mọi yêu cầu đã đạt. Không sửa sản phẩm hoặc expected để ép PASS. Tỷ lệ PASS 7/10 ca chọn, tỷ lệ thực thi 10/10, 6 ca không chọn không tính vào mẫu số PASS; không suy diễn độ bao phủ toàn hệ thống từ các tỷ lệ này.


#### Đối chiếu RTM và lịch sử retest ACC

- ACC-005: FR-ACC-07, BR-ACC-10/11, DC-ACC-09: trạng thái, lịch sử và API từ chối đạt; picker TXN nguồn chuyển FAIL. REC/SAV và nguồn nhận chưa kiểm chứng, không ghi phủ đầy đủ.
- ACC-006: FR-ACC-08, BR-ACC-10, DC-ACC-09: trạng thái ACTIVE đạt, khả năng chọn lại nguồn FAIL; chưa chuyển khoản. Retest trung gian ACC-V1-20261227-130040-090.xml (873.603s) ERROR timeout nút Reactivate; không ghi đè lịch sử. Retest cuối script 17563b8; ACC-005 script b25e293.
- V2: retest ACC-005/006/010 sau sửa; giữ DEF-ACC-002 mở, ACC-009 chỉ đạt kịch bản đã chạy.

### REC — Đối soát thực thi V1 ngày 27/12/2026

6/24 ca có thực thi: 5 PASS đầy đủ, 1 PARTIAL (007 script PASS); 18 Not Selected. Chốt phạm vi thực thi V1 theo quyết định người kiểm thử; 009/011/015/019/021 không chạy thêm, giữ thiết kế và rủi ro chưa kiểm chứng. Không phát hiện defect mới; giữ lịch sử ERROR CI 003/005, nguyên nhân gốc chưa xác định.

| TC | Minh chứng cuối | Thời gian TC (s) | Kết quả |
|---|---|---:|---|
| 003 | REC-V1-20261227-172222-303.xml; schedule 5, account 167 | 84.033 | PASS USB; CI #11 ERROR createAccount |
| 004 | [CI #10](https://github.com/mpiceus/finmate/actions/runs/52088097333) | 21.830 | PASS |
| 005 | REC-V1-20261227-172614-443.xml; schedule 6, account 168 | 396.674 | PASS USB; CI #11 ERROR HomeScreen |
| 006 | [CI #11](https://github.com/mpiceus/finmate/actions/runs/52089655119) | 29.104 | PASS |
| 007 | CI #11 | 20.438 | PARTIAL thiết kế; script PASS, từ chối giữ PENDING, không TXN, 100k; chưa bổ sung tiền |
| 008 | CI #11 | 27.474 | PASS; replay API sau UI, không phải thao tác UI lần hai |

Script đối chiếu tại f2c25b4bf04ea74e3031d30875166eb4ff7a5ab4; local SHA chưa xác minh. Raw XML local giữ ngoài Git; artifact CI hết hạn sau 30 ngày, backup chưa xác minh.

**Chốt REC ST V1:** 6/6 script PASS, 5/6 PASS đầy đủ thiết kế, 1/6 PARTIAL. Không chạy bổ sung theo quyết định người kiểm thử. 18 Not Selected; không đồng nghĩa đã kiểm chứng. Đóng thực thi phạm vi đã chọn, không tuyên bố toàn bộ REC đạt.

Truy vết bổ sung: REC-006 → COND-REC-051 (một TXN); REC-007 → COND-REC-136 (từ chối thiếu số dư, giữ PENDING và không TXN). Condition 136 đạt, TC 007 vẫn PARTIAL do chưa chạy bước bổ sung tiền. Fixture lịch/nguồn/danh mục tạo qua API, không xác nhận coverage UI tạo lịch. Không kiểm chứng trực tiếp DB. Các defect REC hiện có không đổi trạng thái do không retest riêng.


### RPT ST V1 — chốt thực thi 27/12/2026

25 TC thiết kế; 8 chọn thực thi, 8 script PASS, 17 Not Selected. Không có defect mới; không đóng defect cũ. Phạm vi Android thật USB, Laravel/PostgreSQL test local, BL-01 theo cấu hình đợt chạy; XML không chứa SHA sản phẩm thực tế. Script đối chiếu tại 1208acddb7df737001a9b5ac37d206f73d79e1e1; 012/015 đạt ở lượt đầu. Fixture API thật, mở báo cáo qua router, thao tác đổi kỳ qua UI, kiểm tra widget/model và API; không kiểm tra trực tiếp DB hoặc toàn bộ luồng UI tạo fixture.

| TC | Actual (assertion đạt) | Minh chứng local | Thời gian (s) |
|---|---|---|---:|
| 001 | Tổng ACTIVE 12 triệu, dành riêng 1 triệu, khả dụng 11 triệu; loại nguồn INACTIVE 500k | RPT-V1-20261227-200503-176.xml | 298.264 |
| 002 | Snapshot 11 triệu không đổi khi lùi ngày rồi quay lại; thu 0 rồi 1 triệu | XML retest 002, timestamp 12:39:52, bank 191 | 157.302 |
| 003 | Thu 8 triệu, chi 2 triệu, net 6 triệu; loại chuyển nội bộ, hủy, ngoài kỳ | XML retest 003, timestamp 12:56:12, bank 195 | 383.792 |
| 004 | Thu 1 triệu, chi 3 triệu, net -2 triệu | XML retest 004, timestamp 12:48:16, bank 193 | 235.984 |
| 009 | Thu chi net 0, chuỗi không rỗng toàn 0, danh mục rỗng, tổng và số giao dịch 0 | XML retest 009 (377.011s; tên file chưa xác minh) | 377.011 |
| 012 | Nguồn INACTIVE không tính snapshot; lịch sử thu 1 triệu chi 2 triệu vẫn tính | RPT-V1-20261227-173458-070.xml | 107.402 |
| 015 | COMPLETED, tiến độ 100%, tích lũy 0, khớp summary API và hiển thị % | RPT-V1-20261227-173458-070.xml | 26.260 |
| 018 | Một kỳ xác nhận chi 500k; kỳ DUE chưa xác nhận không cộng thực tế, transactionCount 1 | RPT-V1-20261227-201134-106.xml | 172.145 |

Lịch sử: lượt đầu 8 tests, 6 ERROR (001 UnmountedRefException; 002/003/004/009/018 lỗi scroll/finder), 2 PASS. 002 retest trung gian lỗi chờ control previous-period. Sửa test harness (9edc37e2, 1dd8184, 1208acd): chờ dữ liệu, cuộn từ đầu, tìm control hit-testable, kiểm tra ngày đổi kỳ. Không sửa logic sản phẩm, không bỏ oracle. Sáu ca ERROR đã PASS khi chạy riêng; giữ lịch sử cũ. XML lưu local ngoài Git theo quy tắc evidence; tên file 002/003/004/009 chưa xác minh, định danh bằng timestamp và fixture, không bịa tên.

Giới hạn: 003 fixture tương lai nằm ngoài kỳ ngày nên chưa chứng minh độc lập COND-RPT-011 (tương lai trong kỳ); 009 không kiểm tra tỷ trọng từng danh mục khi tổng 0 (031); 012 không lọc báo cáo riêng theo nguồn (100); 002 không kiểm tra báo cáo riêng nguồn hoặc số kỳ REC/dự báo khi đổi kỳ (101/103/104); 015 không kiểm tra biểu đồ tích lũy (064); 018 không kiểm tra giá trị forecast đầy đủ (083). PASS là verdict script, không đồng nghĩa toàn bộ condition thiết kế đạt. 17 ca không chọn: 005/007/008/013/022/024 giảm lặp hoặc ưu tiên thấp hơn; 006/010/016/017/021 cần tách fixture; 011/014/019/020 phạm vi mở rộng; 023/025 cần môi trường concurrency/clock. Giữ rủi ro và thiết kế, V2 NOT RUN. Chốt thực thi phạm vi đã chọn.

**Đối soát cuối:** 8/8 script PASS; ở cấp TC thiết kế, 003 và 009 là PARTIAL do chưa kiểm chứng độc lập tương lai trong kỳ và tỷ trọng khi tổng 0. Sáu ca còn lại PASS theo expected tóm tắt của TC, không suy rộng sang mọi condition liên kết. 17 Not Selected. Không chạy bổ sung trong đợt này; giữ các khoảng trống cho hồi quy/mở rộng V2. Không có defect mới.


### SAV ST V1 — lịch sử trạng thái tạm (đã thay thế bởi kết quả cuối)
34 thiết kế, 8 chọn: 5 PASS, 2 FAIL (cùng DEF-SAV-003), 1 ERROR chưa kết luận, 26 Not Selected. V2 NOT RUN. Không sửa sản phẩm. Fixture API thật và UI; không kiểm tra trực tiếp DB. BL-01 theo cấu hình, SHA local không có trong XML.

| TC | Actual | Evidence |
|---|---|---|
| 001 | Tạo mục tiêu 3 triệu, IN_PROGRESS, tích lũy/dành riêng 0 | CI 52101636624, artifact 17973661185 |
| 005 | Từ chối giảm target dưới tích lũy, giữ target và số dư | CI 52108064779, artifact 17976083217 |
| 007 | Tích lũy 1 triệu, tiến độ 33.33%, current 10 triệu, available 9 triệu | CI 52102914520, artifact 17973876820 |
| 009 | Từ chối vượt khả dụng, không đóng góp/TXN | CI 52108064779, artifact 17976083217 |
| 012 | Giải phóng 400k từ 1 triệu, còn 600k, liên kết gốc, không TXN | CI 52108064779, artifact 17976083217 |
| 016 | Complete không hiện khi chưa đủ; route trực tiếp lỗi layout, chưa kiểm chứng guard cuối | CI 52108064779, DEF-SAV-003 |
| 017 | Đủ tiền, mở Complete qua UI thật, lỗi layout, chưa tạo expense | SAV-V1-20261227-201904-017.xml, 153.238s, DEF-SAV-003 |
| 023 | API và dropdown có CASH, finder không chọn được; lần cuối đăng ký không tới HomeScreen; chưa hủy | SAV-V1-20261227-202411-666.xml; SAV-V1-20261227-202858-776.xml; SAV-V1-20261227-203556-403.xml (404.545s) |

CI 52110196608: 016/017 ERROR khởi tạo API, 023 ERROR finder; không thay thế minh chứng defect trước/sau. 023 local 174.596s và 297.166s lỗi finder; lần 297.166s API CASH 2 triệu, bank 9 triệu, dropdown chứa CASH; chưa xác định nguyên nhân gốc. Dừng retest tự động do chi phí thời gian; không lập defect mới, không coi ERROR là PASS. 26 không chọn: 002/003/004/008/010/011/013/014/015/018/019/020/021/024 giảm lặp hoặc mở rộng fixture; 006/022/028/032 cần thời gian; 025/026/027/034 cần fixture trạng thái/quyền; 029/030/031/033 mở rộng forecast/budget. Các rủi ro chưa kiểm chứng giữ nguyên. XML local ngoài Git, artifact CI retention 30 ngày, backup chưa xác minh. Chốt đợt thực thi, không tuyên bố toàn bộ SAV đạt.


### SAV ST V1 — kết quả cuối 27/12/2026
34 thiết kế; 8 chọn: 6 PASS, 2 FAIL cùng DEF-SAV-003, 0 ERROR cuối; 26 Not Selected. V2 NOT RUN. Kết quả cuối thay thế các trạng thái tạm trước đó.

| TC | Kết quả và minh chứng |
|---|---|
| 001 | PASS; CI 52101636624 artifact 17973661185 |
| 005, 009, 012 | PASS; CI 52108064779 artifact 17976083217 |
| 007 | PASS; CI 52102914520 artifact 17973876820 |
| 016 | FAIL layout route hoàn thành, CI 52108064779; chưa kiểm chứng guard nghiệp vụ |
| 017 | FAIL layout qua UI bình thường; SAV-V1-20261227-201904-017.xml; DEF-SAV-003 |
| 023 | PASS; SAV-V1-20261227-205719-892.xml; 377.219s; bank=213 cash=212; 1 test, 0 errors/failures/skipped; kiểm tra CANCELLED, reserved=0 hai nguồn, available=current, bank 10 triệu, cash 2 triệu, giữ lịch sử, không TXN |

023 lịch sử ERROR: XML 202411-666 và 202858-776 finder CASH; 203556-403 đăng ký UI; 204731-591 router.go làm mất stack, context.pop lỗi. Script sửa fixture API, chọn Text và xác nhận ID, mở detail từ list bằng UI (1090a37); lần cuối PASS. Không tạo defect mới từ lỗi script. SHA local không có trong XML. XML lưu ngoài Git; backup chưa xác minh. 26 không chọn: 002/003/004/008/010/011/013/014/015/018/019/020/021/024 giảm lặp hoặc mở rộng fixture; 006/022/028/032 cần thời gian; 025/026/027/034 fixture trạng thái/quyền; 029/030/031/033 forecast/budget. Không suy rộng PASS toàn bộ yêu cầu. Không sửa sản phẩm.


## Tổng kết ST chức năng V1 — 27/12/2026
Đóng đợt thực thi chức năng BL-01, không đồng nghĩa nghiệm thu sản phẩm hoặc hoàn tất V2. Đếm TC duy nhất theo bảng thiết kế và kết quả cuối, không đếm retest. PARTIAL gồm script PASS nhưng thiếu oracle thiết kế.

| Nhóm | Thiết kế | Thực thi | PASS | FAIL | PARTIAL | NOT RUN |
|---|---:|---:|---:|---:|---:|---:|
| AUT | 12 | 8 | 5 | 0 | 3 | 4 |
| ACC | 10 | 8 | 5 | 3 | 0 | 2 |
| CAT | 7 | 7 | 2 | 5 | 0 | 0 |
| TXN | 39 | 10 | 9 | 1 | 0 | 29 |
| REC | 24 | 6 | 5 | 0 | 1 | 18 |
| BUD | 16 | 10 | 7 | 2 | 1 | 6 |
| SAV | 34 | 8 | 6 | 2 | 0 | 26 |
| RPT | 25 | 8 | 6 | 0 | 2 | 17 |
| Tổng chức năng | 167 | 65 | 45 | 13 | 7 | 102 |
| REL/USA/COM | 27 | 0 | 0 | 0 | 0 | 27 |
| Tổng danh mục ST | 194 | 65 | 45 | 13 | 7 | 129 |

PASS đầy đủ 45/65 = 69.23%; FAIL 13/65 = 20%; PARTIAL 7/65 = 10.77%; không còn ERROR/BLOCKED cuối trong 65 TC. Phạm vi thực thi 65/167 = 38.92% thiết kế chức năng; 65/194 = 33.51% toàn danh mục. NOT RUN gồm không chọn và hoãn V2, không phải FAIL. PARTIAL: AUT-001/002/008 thiếu DB, REC-007 thiếu bổ sung tiền và xác nhận lại, BUD-015 thiếu UI, RPT-003/009 thiếu oracle tương lai trong kỳ/tỷ trọng tổng 0. REL/USA/COM chưa thực thi theo bảng ST; AI V2 và kiểm thử phi chức năng riêng không cộng vào đây. 13 FAIL liên kết 9 defect duy nhất: DEF-ACC-003/004, DEF-CAT-001/003/004, DEF-TXN-002, DEF-BUD-005/006, DEF-SAV-003. Giữ Open, không tạo trùng. SAV-023 PASS cuối XML 205719-892. Không sửa sản phẩm. Minh chứng theo nhật ký từng nhóm; XML local và artifact CI có giới hạn lưu trữ, chưa xác minh backup toàn bộ. V2 cần phân tích ảnh hưởng và retest defect; không tuyên bố đạt tiêu chí nghiệm thu khi còn lỗi mở.
