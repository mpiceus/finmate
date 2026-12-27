# Thiết kế kiểm thử hiệu năng FinMate V2

Trạng thái: Chốt phương án sơ bộ; chưa thực thi. JMeter chạy local, gửi HTTPS tới Laravel trên Render và PostgreSQL Neon. Không cần Flutter để đo API; đo đầu cuối giao diện riêng.

## Kịch bản dự kiến

| Mã dự kiến | Kịch bản | API tương đối (đối chiếu routes/api.php nhánh feature) |
|---|---|---|
| PER-V2-01 | Đăng nhập email | POST auth/login |
| PER-V2-02 | Đăng nhập Google – NOT RUN (ngoài phạm vi thực thi đợt này) | POST auth/google |
| PER-V2-03 | Tổng quan | GET reports/overview; xác minh các API phối hợp |
| PER-V2-04 | Danh sách trên tập 1.000 giao dịch | GET transactions |
| PER-V2-05 | Tạo giao dịch đồng thời | POST transactions |
| PER-V2-06 | Báo cáo thu chi | GET reports/cash-flow |
| PER-V2-07 | Tải hỗn hợp | Các API nghiệp vụ đã xác minh |
| PER-V2-08 | Khảo sát giới hạn | Tăng tải hỗn hợp theo từng mức |
| PER-V2-09 | Cold start | API đọc, tách khỏi warm run |
| PER-V2-10 | AI ảnh chuyển khoản | POST transactions/scan |

## Giao thức
- Tải cơ bản 1, 5, 10 người dùng đồng thời; ramp-up 30 giây, duy trì 5 phút sau ramp-up, 3 lần lặp.
- Mở rộng 25, 50, 100, 200 người dùng, tăng dần; chỉ trên môi trường được phép, tách dữ liệu thật, dừng khi có dấu hiệu quá tải hoặc vượt hạn mức. Không mặc định áp dụng ramp-up 30 giây cho tải lớn.
- Tập dữ liệu 1.000 giao dịch/tài khoản; tối đa 200 tài khoản FinMate giả lập, token riêng. Think time đề xuất 2–5 giây.
- Google OAuth không thực thi trong đợt này; Gemini đo riêng, không tạo tải hàng loạt tới bên thứ ba; xác minh hạn mức và chi phí trước khi chạy.
- Đo đầu cuối tối thiểu 30 lần/thao tác/môi trường theo kế hoạch hiện hành; không đồng nhất API với thời gian hiển thị Flutter.

## Tiêu chí
Theo 10-test-plan.md: NFR-PER-01 p95 đầu cuối ≤ 3 giây; NFR-PER-02 p95 REST API ≤ 500 ms; NFR-PER-03 p95 tổng quan sau xác thực ≤ 2 giây; NFR-PER-06 p95 AI ≤ 60 giây. Tách cold start và AI khỏi API thông thường. Ghi p50/p95/p99, trung bình, lớn nhất, throughput, tỷ lệ lỗi; p95 nearest-rank. Không tự đặt ngưỡng đạt cho tải mở rộng nếu đặc tả chưa có.

## Quy tắc
Core + Risk-based + Extended. Không sửa expected để PASS. Phân biệt lỗi sản phẩm/script/môi trường/hạn mức; đối chiếu bug hiện có trước khi tạo mới. Lưu JTL, HTML, log từng lần chạy, cấu hình môi trường và phiên bản; không lưu token hoặc dữ liệu nhạy cảm trong bằng chứng. Đối soát dữ liệu sau ghi đồng thời. Ánh xạ TC–NFR–RTM–bug. Không tuyên bố PASS khi chưa chạy.

## Bước tiếp theo
Đối chiếu request/response, prefix, xác thực, throttle, phân trang, dữ liệu và luồng tổng quan từ mã nguồn V2 thực tế; xác minh commit triển khai Render. Sau đó chốt TC/RTM, fixture, JMX và thực thi. Mã TC ở đây là dự kiến, cần đối chiếu danh sách hiện có trước khi đăng ký chính thức. Google OAuth đã chuyển Production theo ảnh người dùng; không kiểm thử đăng nhập Google trong đợt này theo quyết định người phụ trách vì không có Gmail cá nhân phù hợp ngoài danh sách, chỉ còn email tổ chức không dùng được. PER-V2-02 giữ mã để truy vết, NOT RUN, không tính PASS/FAIL; chấp nhận rủi ro chưa đo hiệu năng và chưa xác nhận đăng nhập ngoài danh sách. Còn 9 kịch bản dự kiến thực thi. Không suy diễn Google đã được kiểm thử.

## Baseline triển khai và đối chiếu API
- Render Deploy 10, commit `fbc98e7`, trigger Manual, thời gian triển khai 37,8 giây, trạng thái thành công theo ảnh người phụ trách cung cấp. Đây là thời gian deploy, không phải thời gian phản hồi API.
- Đã đọc tại commit fbc98e7 và so sánh blob SHA với feature: AuthController.php, AppServiceProvider.php, TransactionController.php và bootstrap/app.php đều trùng. Chưa khẳng định toàn bộ repository trùng.
- Prefix /api/v1; POST auth/login nhận email/password, trả HTTP 200 và token tại $.data.token; Authorization: Bearer token cho API nghiệp vụ. POST transactions thành công HTTP 201. GET transactions phân trang mặc định 15 bản ghi, tổng số tại $.data.pagination.total.
- Throttle auth dùng chung cho register/login/google: 10 request/phút/IP. Chuẩn bị tài khoản và token tuần tự theo giới hạn trước khi đo tải nghiệp vụ; không sửa throttle. Ca đo login riêng với tốc độ hợp lệ; 429 ghi nhận riêng là giới hạn request, không tự quy kết lỗi hiệu năng. Không đưa login vào vòng lặp tải hỗn hợp.
- CSV token riêng từng tài khoản, không commit token thật; kiểm tra token trước khi chạy. Tập 1.000 giao dịch là dữ liệu nền, không phải yêu cầu trả 1.000 bản ghi mỗi request.
