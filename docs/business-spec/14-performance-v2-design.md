# Thiết kế kiểm thử hiệu năng FinMate V2

Trạng thái: Chốt phương án sơ bộ; chưa thực thi. JMeter chạy local, gửi HTTPS tới Laravel trên Render và PostgreSQL Neon. Không cần Flutter để đo API; đo đầu cuối giao diện riêng.

## Kịch bản dự kiến

| Mã dự kiến | Kịch bản | API tương đối (đối chiếu routes/api.php nhánh feature) |
|---|---|---|
| TC-PER-AUT-001 | Đăng nhập email | POST auth/login |
| TC-PER-RPT-001 | Tổng quan | GET reports/overview; xác minh các API phối hợp |
| TC-PER-TXN-001 | Danh sách trên tập 1.000 giao dịch | GET transactions |
| TC-PER-TXN-002 | Tạo giao dịch đồng thời | POST transactions |
| TC-PER-RPT-002 | Báo cáo thu chi | GET reports/cash-flow |
| TC-PER-SYS-001 | Tải hỗn hợp | Các API nghiệp vụ đã xác minh |
| TC-PER-SYS-002 | Khảo sát giới hạn | Tăng tải hỗn hợp theo từng mức |
| TC-PER-AIQ-001 | AI ảnh chuyển khoản | POST transactions/scan |

## Giao thức
- Tải cơ bản 1, 5, 10 người dùng đồng thời; ramp-up 30 giây, duy trì 5 phút sau ramp-up, 3 lần lặp.
- Mở rộng 25, 50, 100, 200 người dùng, tăng dần; chỉ trên môi trường được phép, tách dữ liệu thật, dừng khi có dấu hiệu quá tải hoặc vượt hạn mức. Không mặc định áp dụng ramp-up 30 giây cho tải lớn.
- Tập dữ liệu 1.000 giao dịch/tài khoản; tối đa 200 tài khoản FinMate giả lập, token riêng. Think time đề xuất 2–5 giây.
- Gemini đo riêng, không tạo tải hàng loạt tới bên thứ ba; xác minh hạn mức và chi phí trước khi chạy.
- Đo đầu cuối tối thiểu 30 lần/thao tác/môi trường theo kế hoạch hiện hành; không đồng nhất API với thời gian hiển thị Flutter.

## Tiêu chí
Theo 10-test-plan.md: NFR-PER-01 p95 đầu cuối ≤ 3 giây; NFR-PER-02 p95 REST API ≤ 2.000 ms; NFR-PER-03 p95 tổng quan sau xác thực ≤ 2 giây; NFR-PER-06 p95 AI ≤ 60 giây. tách AI khỏi API thông thường. Ghi p50/p95/p99, trung bình, lớn nhất, throughput, tỷ lệ lỗi; p95 nearest-rank. Không tự đặt ngưỡng đạt cho tải mở rộng nếu đặc tả chưa có.

## Quy tắc
Core + Risk-based + Extended. Không sửa expected để PASS. Phân biệt lỗi sản phẩm/script/môi trường/hạn mức; đối chiếu bug hiện có trước khi tạo mới. Lưu JTL, HTML, log từng lần chạy, cấu hình môi trường và phiên bản; không lưu token hoặc dữ liệu nhạy cảm trong bằng chứng. Đối soát dữ liệu sau ghi đồng thời. Ánh xạ TC–NFR–RTM–bug. Không tuyên bố PASS khi chưa chạy.

## Bước tiếp theo
Đối chiếu request/response, prefix, xác thực, throttle, phân trang, dữ liệu và luồng tổng quan từ mã nguồn V2 thực tế; xác minh commit triển khai Render. Sau đó chốt TC/RTM, fixture, JMX và thực thi. Mã TC đã chuẩn hóa theo quy tắc quản lý TC. Phạm vi thực thi gồm 9 kịch bản; xác thực Google không thuộc phạm vi kiểm thử hiệu năng đợt này do thiếu tài khoản cá nhân phù hợp.

## Baseline triển khai và đối chiếu API
- Render Deploy 10, commit `fbc98e7`, trigger Manual, thời gian triển khai 37,8 giây, trạng thái thành công theo ảnh người phụ trách cung cấp. Đây là thời gian deploy, không phải thời gian phản hồi API.
- Đã đọc tại commit fbc98e7 và so sánh blob SHA với feature: AuthController.php, AppServiceProvider.php, TransactionController.php và bootstrap/app.php đều trùng. Chưa khẳng định toàn bộ repository trùng.
- Prefix /api/v1; POST auth/login nhận email/password, trả HTTP 200 và token tại $.data.token; Authorization: Bearer token cho API nghiệp vụ. POST transactions thành công HTTP 201. GET transactions phân trang mặc định 15 bản ghi, tổng số tại $.data.pagination.total.
- Throttle auth dùng chung cho register/login/google: 10 request/phút/IP. Chuẩn bị tài khoản và token tuần tự theo giới hạn trước khi đo tải nghiệp vụ; không sửa throttle. Ca đo login riêng với tốc độ hợp lệ; 429 ghi nhận riêng là giới hạn request, không tự quy kết lỗi hiệu năng. Không đưa login vào vòng lặp tải hỗn hợp.
- CSV token riêng từng tài khoản, không commit token thật; kiểm tra token trước khi chạy. Tập 1.000 giao dịch là dữ liệu nền, không phải yêu cầu trả 1.000 bản ghi mỗi request.

## Thiết kế chi tiết ca kiểm thử (baseline fbc98e7)

Điều kiện chung: môi trường riêng được phép; tài khoản thử nghiệm, token hợp lệ, dữ liệu nền xác minh trước chạy; ghi run ID, thời gian, phiên bản, cấu hình và kết quả từng lần. Với API nghiệp vụ warm: 1/5/10 users, 30s ramp, 300s hold, 3 lần; think time 2–5s. Assertion HTTP và success=true; lỗi không bị loại khỏi báo cáo. p95 API ≤2.000ms theo NFR-PER-02; đo đầu cuối NFR-PER-01/03 riêng, không suy từ JMeter.

| TC | Tiền điều kiện / dữ liệu | Thao tác | Kết quả mong đợi / NFR |
|---|---|---|---|
| TC-PER-AUT-001 | Tài khoản email/password hợp lệ | POST auth/login tuần tự, tối thiểu 30 mẫu, cách ≥7s và không có auth khác cùng IP | 200, data.token có giá trị; p95 ≤2.000ms (02); thu hồi token thử nghiệm sau đo |
| TC-PER-RPT-001 | 1.000 giao dịch/user, token riêng | GET reports/overview với khoảng ngày dữ liệu nền | 200, tổng hợp đúng fixture; p95 API ≤2.000ms (02); NFR-03 chỉ đánh giá khi đo đầy đủ luồng tổng quan |
| TC-PER-TXN-001 | 1.000 giao dịch/user | GET transactions?page=1&per_page=15; thêm biến thể page=10&per_page=100 | 200, pagination.total=1000 trên fixture đọc bất biến, đúng kích thước trang; p95 ≤2.000ms (02) |
| TC-PER-TXN-002 | Nguồn tiền ACTIVE và danh mục INCOME khả dụng của từng user | POST transactions, amount=1000, transaction_date hợp lệ, note chứa run ID và số thứ tự duy nhất | 201, transaction ID duy nhất; số giao dịch và số dư tăng đúng tổng ghi thành công, đối soát cả request timeout; p95 ≤2.000ms (02) |
| TC-PER-RPT-002 | Fixture có thu/chi nhiều ngày | GET reports/cash-flow?date_from=...&date_to=...&group_by=day | 200, tổng thu/chi khớp fixture; p95 ≤2.000ms (02) |
| TC-PER-SYS-001 | Token và fixture riêng; snapshot trước chạy | Tải hỗn hợp: 40% danh sách giao dịch, 30% tổng quan, 20% dòng tiền, 10% tạo thu nhập (tỷ trọng đề xuất, không phải thống kê người dùng thật) | Đúng response và dữ liệu, p95 từng API ≤2.000ms (02); đối soát sau chạy |
| TC-PER-SYS-002 | TC-PER-SYS-001 ổn định, môi trường riêng được phép | Tăng 25/50/100/200 users theo bậc; dừng khi lỗi tăng hoặc tài nguyên/hạn mức không cho phép | Báo cáo giới hạn quan sát được, p95, throughput, lỗi; so sánh NFR-02, không tự đặt SLA tải lớn |
| TC-PER-AIQ-001 | Ảnh chuyển khoản thử nghiệm hợp lệ, quota được xác nhận | POST transactions/scan multipart field image, tuần tự, đo riêng; mục tiêu 30 mẫu nếu ngân sách cho phép | 200, requires_confirmation=true, không tự tạo giao dịch; p95 ≤60s (06); ghi X-Request-ID, lỗi quota riêng; nếu ít mẫu ghi giới hạn thống kê |

## Hợp đồng API đã xác minh thêm
- StoreTransactionRequest: account_id, category_id, transaction_type, amount, transaction_date; INCOME dùng danh mục đúng loại, không destination_account_id. TransactionService khóa user/accounts trong DB transaction, kiểm tra timeline không âm; cần đối soát số dư, không chỉ HTTP.
- IndexTransactionRequest: per_page 1–100; page >=1; mặc định 15. Fixture đọc giữ bất biến, tách fixture ghi hoặc reset trước từng lần.
- ShowReportRequest: date_from/date_to hợp lệ, khoảng tối đa 3660 ngày, group_by day/month/year.
- ScanImage: multipart/form-data chỉ một file image, JPEG/PNG, tối đa 1.000.000 bytes và 12.000.000 pixels; không thêm query hoặc form field khác. TransactionScanController trả draft cần xác nhận, ghi duration_ms và request ID. services.php mặc định 5 scan/phút/user, connect timeout 5s, timeout 85s; giá trị Render thực tế chưa xác minh, không coi mặc định là cấu hình triển khai.
- Không chạy tải lớn trên hệ thống thật có người dùng. Dữ liệu chuẩn bị và dọn dẹp không tính vào thời gian đo. Không tự động retry POST ghi vì có thể tạo trùng.

## Dữ liệu và bằng chứng dự kiến
CSV local: user_key,email,password,token,account_id,income_category_id; không commit giá trị thật. Fixture 1.000 giao dịch/user, ngày cố định theo manifest, tổng thu/chi và số dư kỳ vọng; nhóm đọc riêng nhóm ghi. Mỗi lần chạy lưu JTL, HTML, log, manifest không chứa bí mật, bảng đối soát trước/sau. JMX dùng biến base URL, users, ramp, hold, run ID và đường dẫn CSV/ảnh; mặc định không chạy tải mở rộng. Cần xác minh URL triển khai, môi trường riêng, cấu hình AI và quyền tạo fixture trước thực thi. RTM chung liên kết các mã TC tại mục hiệu năng V2; kết quả thực thi chưa có.


## Môi trường thực thi cô lập
- Production: APK hiện tại → Render hiện tại → Neon main; không đổi cấu hình, không sinh dữ liệu hoặc chạy tải tại đây.
- Performance: JMeter local → Render service riêng, cùng baseline fbc98e7 → Neon branch testing-per từ main, ưu tiên schema-only hoặc làm sạch dữ liệu thật trước khi cấp quyền truy cập. Không sao chép bí mật vào Git.
- Tạo endpoint và credentials riêng cho branch; kiểm tra hostname/database trước mọi thao tác ghi. Backend test chỉ thay biến môi trường kết nối DB, không sửa nghiệp vụ. Tắt tác vụ nền và tích hợp gửi thông báo thật nếu không thuộc phạm vi đo; ghi lại khác biệt cấu hình. Tài nguyên Render/Neon tương đương production nếu khả thi, ghi rõ sai khác và chi phí.
- Script local sinh fixture trên DB test, lấy token qua API test, xuất CSV local; JMeter local lưu JTL/HTML. Bắt đầu 1/5/10 user, chỉ mở rộng khi có quyền và đủ tài nguyên. Chưa tạo branch/service, chưa thực thi.

### Trạng thái chuẩn bị Neon
Người dùng xác nhận qua ảnh console: testing-per đã tạo thành công bằng Schema & Data từ main do Schema only có chi phí. Chưa làm sạch dữ liệu sao chép, chưa kết nối Render test. Phải xác minh endpoint và danh sách bảng trước khi xóa dữ liệu; giữ cấu trúc, lịch sử migration và dữ liệu tham chiếu cần thiết. Không ghi credentials vào tài liệu.


### Environment verification — 2026-12-27
- Neon `testing-per`: copied data cleanup confirmed by operator; exact post-cleanup counts not archived.
- Render `finmate-backend-per`: deployment of `fbc98e7` confirmed by operator after correcting Docker build context to backend. Initial build failed because composer.lock and docker/entrypoint.sh were outside the selected context.
- POST /api/v1/auth/login with nonexistent synthetic account returned HTTP 401; registration returned success and operator confirmed the synthetic account in testing-per via SQL. No credentials or tokens retained here.
- Health endpoint evidence and token revocation remain unconfirmed. No performance measurements yet.


## Điều chỉnh tiêu chí và bằng chứng thực thi ngày 27/12/2026
Nhóm chấp thuận sửa NFR-PER-02 từ 500 ms thành 2.000 ms cho tải cơ sở trên Render/Neon cloud miễn phí, sau lượt đo đầu tiên. Đây là điều chỉnh yêu cầu sau quan sát, không phải tối ưu sản phẩm hay bằng chứng cải thiện hiệu năng. Giữ nguyên ngưỡng đầu cuối 3s, tổng quan 2s, AI 60s và mức tải 1/5/10. Không thay đổi số liệu gốc. Áp dụng ngưỡng mới thống nhất cho các lượt tiếp theo; ghi riêng kết quả theo ngưỡng cũ và mới của lượt đã chạy. Chưa kết luận toàn bộ NFR đạt.

- Fixture đã verify (operator cung cấp): 200 users, 400 accounts, 2.000 categories, 200.000 transactions, 200 budgets, 200 goals, 200 recurring; 0 vi phạm ownership/type, 0 số dư âm theo timeline, ok=true.
- Smoke TXN CLI: 4 request, 0 lỗi, avg 586 ms; GUI 3 request thành công theo operator. Không gộp vào đo chính thức.
- Run TXN-1-20261227-102205-427, script commit c53773d: warm-up 3 request; 84 request chính, 77 mẫu ổn định, 7 ngoài cửa sổ; lỗi toàn lượt 0. p50=254 ms, p95=779 ms, p99=max=1511 ms, mean=336,09 ms, throughput=0,25976 req/s (theo khoảng mẫu), 0 lỗi/429/timeout/assertion. FAIL theo ngưỡng 500 ms tại lúc đo; đáp ứng ngưỡng sửa đổi 2.000 ms khi đánh giá lại, chưa xác nhận cả 3 lần. Nguồn: console và summary.csv do operator cung cấp; JTL gốc chưa đưa lên Git. Không suy ra lỗi sản phẩm hoặc đạt NFR đầu cuối.


## Kết quả thực thi TXN-001 — 27/12/2026
Baseline sản phẩm fbc98e7, script c53773d theo phiên chạy; môi trường Render/Neon riêng. Nguồn số liệu: summary.csv do người thực thi cung cấp trong hội thoại; JTL gốc, log và manifest còn trên local, chưa đối soát trực tiếp. 30s ramp, 300s steady, warm-up riêng; 3 lần mỗi mức. Smoke TXN-1-20261227-101609-599 (4 mẫu) không tính.

| Run ID | Users | n | p50 ms | p95 ms | p99 ms | Mean ms | Max ms | Error % | req/s | Kết quả latency (2.000 ms) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| TXN-1-20261227-102205-427 | 1 | 77 | 254 | 779 | 1511 | 336.09 | 1511 | 0 | 0.25976 | PASS |
| TXN-1-20261227-103234-013 | 1 | 77 | 264 | 694 | 1561 | 350.90 | 1561 | 0 | 0.26115 | PASS |
| TXN-1-20261227-103826-392 | 1 | 75 | 258 | 550 | 1378 | 320.33 | 1378 | 0 | 0.25707 | PASS |
| TXN-5-20261227-104437-631 | 5 | 386 | 262 | 619 | 853 | 323.97 | 1310 | 0 | 1.29535 | PASS |
| TXN-5-20261227-105030-662 | 5 | 389 | 257 | 517 | 913 | 303.79 | 1580 | 0 | 1.29885 | PASS |
| TXN-5-20261227-105625-840 | 5 | 386 | 265 | 777 | 3353 | 400.49 | 7054 | 0 | 1.28839 | PASS |
| TXN-10-20261227-110220-655 | 10 | 766 | 282 | 779 | 1406 | 380.07 | 7476 | 0 | 2.56232 | PASS |
| TXN-10-20261227-110818-747 | 10 | 771 | 295 | 843 | 1406 | 389.05 | 3690 | 0 | 2.57522 | PASS |
| TXN-10-20261227-111415-711 | 10 | 755 | 316 | 859 | 1881 | 439.41 | 7591 | 0 | 2.52503 | PASS |

3.682 mẫu steady, 0 lỗi, 9/9 lượt đạt p95 theo ngưỡng sửa đổi. Cả 9 lượt không đạt ngưỡng ban đầu 500 ms. Có độ trễ đột biến tối đa 7.591 ms; chưa quy kết nguyên nhân. Không tính p95 gộp bằng trung bình percentile. Phạm vi thực thi: GET transactions per_page=15, HTTP 200 và success=true; chưa có bằng chứng assertion pagination.total, kích thước trang hoặc biến thể page=10/per_page=100, do đó chỉ chốt PASS tiêu chí latency và assertion đã chạy, không khẳng định toàn bộ thiết kế hoặc NFR đạt. Biến thể bổ sung chưa chạy, cần ghi nhận giới hạn. Không chạy lại 9 lượt chính đã hoàn thành.


## Giới hạn môi trường — 27/12/2026
- Lần chuẩn bị đo lúc 12:59:42 ICT: TXN warm-up 1 request, elapsed 32.270 ms, 1 lỗi (100%); runner dừng trước giai đoạn tải chính thức. Không gộp mẫu vào thống kê warm API hoặc kết luận lỗi sản phẩm. Chưa có responseCode/responseMessage hoặc log Render để xác minh nguyên nhân. Giữ bằng chứng local, kiểm tra service và baseline sau khi deploy lại trước khi tiếp tục.


## RPT-001 — kết quả ngày 27/12/2026
Thực thi rút gọn 30s ramp + 150s steady, một lần mỗi mức; thay đổi phương pháp vì giới hạn thời gian. Không tương đương 3 lần/300s của thiết kế gốc. Nguồn: summary.csv và console người thực thi cung cấp; chưa có JTL gốc trên Git.

| Run | Users | n | p50 ms | p95 ms | p99 ms | Mean ms | Max ms | Error % | req/s | Latency |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| RPT-1-20261227-130226-906 | 1 | 34 | 701 | 1243 | 1273 | 770.71 | 1273 | 0 | 0.23343 | PASS |
| RPT-5-20261227-130554-284 | 5 | 173 | 832 | 1481 | 2077 | 917.32 | 3468 | 0 | 1.16554 | PASS |
| RPT-10-20261227-130919-626 | 10 | 318 | 1044 | 2184 | 2565 | 1196.08 | 11246 | 0 | 2.12161 | FAIL |

525 mẫu steady; 0 lỗi; p95 mức 10 user vượt 9,2% ngưỡng 2.000 ms. TC không đạt tiêu chí latency ở toàn bộ tải cơ sở; chưa xác minh nguyên nhân, không tự thay đổi ngưỡng. Chưa đo end-to-end hoặc đối soát nội dung tổng hợp fixture đầy đủ.

## Chạy tuần tự rút gọn
Runner run-remaining.ps1 trên testing/performance-v2 (f45d941) chạy CASH 1/5/10 user, 150s steady mỗi lượt; AUT 30 request tuần tự. Có tùy chọn IncludeWrites cho WRITE/MIX, nhưng chưa xác minh runtime batch hay đối soát số dư đầy đủ, cần giám sát lần đầu và xác minh reset; không mặc định bật. Stress, AI không tự chạy. Ghi log tiến độ, dừng khi lỗi thực thi hoặc lỗi request trong summary; p95 vượt ngưỡng vẫn ghi nhận, không sửa kết quả. Kết quả không đủ 30 mẫu từng API chỉ mang tính khảo sát, đặc biệt MIX; không đánh đồng với 3 lần/300s ban đầu.


## Tổng hợp CASH, AUT, WRITE, MIX — 27/12/2026
Nguồn: bảng summary.csv đầy đủ và console do người thực thi cung cấp; JTL gốc chưa đối soát trực tiếp. Script batch 804ec73, BATCH COMPLETE. Đơn vị thời gian ms. CASH/WRITE 150s steady, MIX 180s steady, ramp 30s, AUT 30 lần tuần tự.

| Run | API/TC | n | p50 | p95 | p99 | Mean | Max | Error % | req/s |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| CASH-1-20261227-131348-941 | RPT-002 | 37 | 397 | 1562 | 1811 | 525.43 | 1811 | 0 | 0.25873 |
| CASH-5-20261227-131709-182 | RPT-002 | 186 | 403 | 1069 | 1751 | 517.75 | 3120 | 0 | 1.25054 |
| CASH-10-20261227-132355-690 | RPT-002 | 365 | 517 | 1218 | 1918 | 634.68 | 13684 | 0 | 2.43736 |
| AUT-1-20261227-132820-804 | AUT-001 | 30 | 583 | 975 | 2665 | 677.27 | 2665 | 0 | 0.13421 |
| WRITE-1-20261227-133224-054 | TXN-002 | 40 | 407 | 694 | 4768 | 547.70 | 4768 | 0 | 0.27311 |
| WRITE-5-20261227-133555-058 | TXN-002 | 181 | 458 | 1170 | 2888 | 617.57 | 3524 | 0 | 1.21497 |
| WRITE-10-20261227-133926-473 | TXN-002 | 352 | 653 | 1323 | 1703 | 770.74 | 16090 | 0 | 2.36384 |
| MIX-5-20261227-134256-166 | TXN-001 | 86 | 294 | 694 | 1941 | 372.37 | 1941 | 0 | 0.49448 |
| MIX-5-20261227-134256-166 | RPT-001 | 67 | 820 | 1397 | 1531 | 887.64 | 1531 | 0 | 0.38285 |
| MIX-5-20261227-134256-166 | RPT-002 | 44 | 392 | 1058 | 1425 | 487.11 | 1425 | 0 | 0.25444 |
| MIX-5-20261227-134256-166 | TXN-002 | 22 | 479 | 698 | 806 | 519.23 | 806 | 0 | 0.13110 |
| MIX-10-20261227-134656-270 | TXN-001 | 167 | 398 | 915 | 1719 | 456.59 | 1738 | 0 | 0.93433 |
| MIX-10-20261227-134656-270 | RPT-001 | 126 | 1074 | 1734 | 2117 | 1130.39 | 5815 | 0 | 0.70345 |
| MIX-10-20261227-134656-270 | RPT-002 | 84 | 502 | 1021 | 5301 | 603.79 | 5301 | 0 | 0.47179 |
| MIX-10-20261227-134656-270 | TXN-002 | 40 | 582 | 1557 | 4088 | 785.20 | 4088 | 0 | 0.24661 |

- Tổng hợp: TXN 3682, RPT 525, CASH 588, AUT 30, WRITE 573, MIX 636 = 6034 mẫu chính thức, 0 lỗi trong mẫu chính thức. Không tính smoke hoặc warm-up; không suy ra toàn bộ request không lỗi.
- RPT độc lập 10 user p95 2184 ms vượt ngưỡng, MIX sau đó RPT p95 1734 ms đạt ở 10 user; hai workload khác nhau, không thay thế bằng chứng độc lập. RPT đạt 2/3 mức độc lập, đạt cả 2 mức MIX; chưa có lượt RPT độc lập 10 user mới trong bảng đầy đủ. Không quy kết bug sản phẩm trước khi xác minh nguyên nhân.
- CASH/AUT/WRITE đạt tiêu chí latency trong phạm vi đo. MIX đạt p95 tất cả nhóm nhưng WRITE tại 5 user chỉ 22 mẫu, dưới 30, kết quả tham khảo. Không gộp percentile giữa các run.
- Reset sau WRITE lần lượt 46/201/386, MIX 22/41, tổng 696 giao dịch phát sinh; khớp HTTP 201 thành công toàn lượt theo batch. Verify-data ok=true sau từng lượt, bảo toàn số lượng fixture và hai kiểm tra bất biến của fixture; chưa đối soát số dư hoặc toàn bộ tác động phụ. Token AUT phát sinh chưa xác nhận thu hồi.
- CASH 10 user lần đầu warm-up thất bại 19176 ms, NoHttpResponseException; lần sau hoàn thành. Không coi lỗi kết nối là lỗi nghiệp vụ hoặc bỏ mất bằng chứng.
- Các giá trị max đột biến đến 16090 ms ở WRITE, 13684 ms CASH; ghi nhận rủi ro trải nghiệm. Chưa có phân tích nguyên nhân.
- STRESS và AI chưa chạy tại thời điểm tổng hợp batch. Không yêu cầu chạy lại toàn bộ batch.


## Stress Test — TC-PER-SYS-002 — 27/12/2026
Bước 25 người dùng, runner 60ea3a6, ramp 30s, hold 180s theo cấu hình mặc định. Nguồn: output PowerShell người thực thi cung cấp, COMPLETE lúc 15:37:47 ICT. Chưa có run ID, JTL gốc hoặc dashboard tài nguyên để kiểm chứng trực tiếp.

| API/TC | n steady | p95 (ms) | p99 (ms) | Max (ms) | Errors | Throughput (req/s, theo span của label) |
|---|---:|---:|---:|---:|---:|---:|
| TXN-001 | 270 | 3278 | 3768 | 7936 | 0 | 1.52740 |
| RPT-002 | 143 | 3583 | 4184 | 4838 | 0 | 0.80941 |
| RPT-001 | 205 | 6643 | 6863 | 7366 | 0 | 1.15143 |
| TXN-002 | 64 | 4178 | 5165 | 5165 | 0 | 0.40649 |

- 682 mẫu steady / 776 mẫu raw; 0 lỗi raw; mọi label đủ tối thiểu 30 mẫu. Cả 4 label vượt mục tiêu p95 2000 ms của tải thông thường. Stress có mục đích khám phá giới hạn, không đồng nhất việc vượt ngưỡng tải thông thường với lỗi chức năng hoặc sập hệ thống.
- So với MIX 10 user: p95 danh sách 915→3278, dòng tiền 1021→3583, tổng quan 1734→6643, tạo giao dịch 1557→4178 ms. So sánh mô tả, chưa chứng minh nguyên nhân hay giới hạn tối đa; cần đối chiếu cấu hình workload và tài nguyên.
- Runner báo COMPLETE và REVIEW REQUIRED, theo luồng runner cho thấy bước reset/verify đã qua; trích log cung cấp chưa chứa số giao dịch reset hay JSON hậu kiểm đầy đủ, cần giữ bằng chứng gốc.
- Tạm dừng tăng tải tại 25 users theo gate. Mức 50/100/200 chưa thực thi, không ghi PASS/FAIL. Đề xuất chốt stress ở 25 nếu phạm vi mục tiêu chỉ là quan sát suy giảm trên môi trường free; nếu bắt buộc tìm điểm gãy, cần xem metrics Render/Neon và phê duyệt bước tiếp theo. Chưa xác nhận bottleneck hoặc defect sản phẩm.


## Chốt Performance V2 — 27/12/2026
Giai đoạn đo API nghiệp vụ đã kết thúc; Security Testing đã thực hiện theo xác nhận của nhóm. AI đã thực thi đủ 33 mẫu trên Render. Chốt phạm vi đã thực thi, không phải xác nhận đạt toàn bộ NFR.

| TC | Trạng thái thực thi | Đánh giá |
|---|---|---|
| TC-PER-AUT-001 | Executed | PASS tiêu chí latency đo được |
| TC-PER-TXN-001 | Executed | PASS ngưỡng 2000ms đã điều chỉnh; giữ lịch sử ngưỡng 500ms |
| TC-PER-TXN-002 | Executed | PASS tiêu chí latency; reset đối soát số lượng |
| TC-PER-RPT-001 | Executed | 2/3 mức độc lập đạt; 10 user 2184ms không đạt; MIX 10 user 1734ms đạt, không phải retest tương đương |
| TC-PER-RPT-002 | Executed | PASS tiêu chí latency |
| TC-PER-SYS-001 | Executed | Các label đạt p95; WRITE 5 users 22 mẫu, dưới tối thiểu 30; kết luận giới hạn |
| TC-PER-SYS-002 | Executed, partial scope | 25 user, 0 lỗi raw, 4/4 label vượt ngưỡng tải thường. Đề xuất dừng 50/100/200 do gate, chưa xác định điểm gãy |
| TC-PER-AIQ-001 | Executed | FAIL: 32/33 thành công, 1 HTTP 504; p95 toàn bộ 35075 ms đạt ngưỡng 60000 ms |

8/8 TC đã thực thi ít nhất một kịch bản; 6749 mẫu chính thức (6034 + 682 stress + 33 AI), 1 lỗi AI trong mẫu chính thức; không tính smoke hoặc warm-up. Không đồng nhất tỷ lệ thực thi với tỷ lệ PASS. NFR end-to-end trên Flutter chưa được chứng minh bằng JMeter. Các phép kiểm schema/nghiệp vụ và đối soát số dư đầy đủ ngoài phạm vi bằng chứng hiện có.

Trước khi dùng chung môi trường cho Security: kết thúc mọi JMeter run; lưu bằng chứng local (summary, metadata, window, reset, fixture, log đã loại secrets); kiểm tra fixture 200 users lần cuối. Không commit tokens.csv, mật khẩu, .env, response chứa thông tin xác thực. JTL/log gốc chỉ đưa lên Git sau kiểm tra nội dung; giữ bản gốc local. Không seed lại hoặc chạy song song security và performance. Dùng tài khoản riêng cho security nếu có thay đổi dữ liệu, ưu tiên cách ly dữ liệu; đối soát trước khi quay lại AI. Chưa xác nhận token AUT đã thu hồi hoặc snapshot số dư từng tài khoản. Việc lưu bằng chứng local lên Git còn phụ thuộc thao tác của người thực thi.


## AI — TC-PER-AIQ-001 — 27/12/2026
- Render Laravel + FastAPI, Neon testing-per, OCR.space và Gemini thật theo log thực thi. Một user tuần tự, 11 JPEG x 3, SHA-256 kiểm tra trước khi chạy, timer 13s, không retry. Script 4fd9d6d và 9a97f54 trên testing/performance-v2. SHA runtime triển khai chưa đối chiếu độc lập.
- Hai smoke thất bại do AI_SCAN_DISABLED (503), sau bật cấu hình smoke thành công 10176 ms. Không tính smoke vào mẫu chính thức.
- Run AI-1-20261227-202244-041: 6 mẫu, 5 thành công, 1 HTTP 504; run AI-1-20261227-202924-391: tiếp tục 27 mẫu, 27 thành công. Gộp JTL giữ lỗi cũ, không thay thế mẫu. Đã đối soát results.jtl, summary.csv, verdict.json do người thực thi cung cấp.

| n | p50 ms | p95 ms | p99 ms | Mean ms | Min ms | Max ms | Errors | Error % | Rate limited | Timeout |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 33 | 14762 | 35075 | 36356 | 15456.67 | 4185 | 36356 | 1 | 3.03 | 0 | 1 |

P95 32 mẫu thành công = 34331 ms; cả hai p95 đạt ngưỡng NFR-PER-06 60000 ms trong phạm vi API. TC FAIL do không đạt HTTP 200 ở mọi mẫu. Không dùng throughput gộp 0.030006 req/s làm năng lực hệ thống vì có khoảng nghỉ giữa hai đợt và timer. Không đo UI, tải đồng thời AI, độ chính xác AI hoặc kiểm tra DB không phát sinh giao dịch độc lập.

Rủi ro RSK-PER-03 đã quan sát: mẫu 6 AI-IMG-006 (467135 bytes), request ID dac078c3-ec1a-440b-bd85-4e6cd5b08b8f; OCR timeout 30001.7 ms, FastAPI 503 AI_TIMEOUT 30051.3 ms, Laravel HTTP 504, JMeter 35075 ms. Gemini chưa được gọi ở mẫu lỗi. Chưa chứng minh defect mã nguồn; không tăng timeout hay loại mẫu lỗi. Đề xuất theo dõi độ tin cậy provider và thông báo lỗi UI, không yêu cầu chạy lại đợt này.

Bằng chứng local: testing/performance/results/AI-1-20261227-202924-391/{results.jtl,summary.csv,verdict.json,run-metadata.json,dashboard/index.html}; giữ run gốc và log Render. Không commit ảnh, ground truth hoặc secrets. Chốt thực thi có ngoại lệ, không xác nhận toàn bộ NFR đạt.
