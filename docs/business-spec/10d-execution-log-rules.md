# Quy tắc nhật ký thực thi và minh chứng FinMate

Áp dụng UT, IT, ST, bảo mật, hiệu năng, tự động và hồi quy; BL-01/V1 và BL-02/V2. Căn cứ Mau_BaoCao_Testing.pdf trang 2–4, mục 1.4, 2.7, 3.1–3.4. Đây là quy tắc triển khai nội bộ bổ sung, không phải yêu cầu nguyên văn về định dạng log của giảng viên.

## 1. Trước, trong và sau thực thi
- Trước chạy: ghi Run ID duy nhất, baseline, SHA mã sản phẩm và script thực tế, revision TC, trạng thái working tree (dirty và danh sách thay đổi nếu có), ngày giờ/múi giờ, người chạy, mức/loại, mục đích, công cụ/phiên bản, OS, thiết bị/API level, backend/DB/config không chứa bí mật, fixture ID, điều kiện bắt đầu và sai khác kế hoạch. Không suy SHA từ head remote.
- Trong chạy: lưu lệnh đã loại bí mật, stdout/stderr, exit code, thời gian, TC ID, actual, assertion, trạng thái runner, dữ liệu đối chứng API/DB nếu cần. UT/IT CI lưu URL run/job/artifact; ST local lưu file log riêng. Không chạy song song trên DB chung nếu ảnh hưởng fixture.
- Sau chạy: đối soát từng TC với expected và evidence, phân loại nguyên nhân, cập nhật bảng TC, RTM, defect/QA và nhật ký. Không ghi đè lần trước; lần chạy lại có Run ID mới và liên kết lần gốc. Không lưu token, mật khẩu, dữ liệu cá nhân thật. Không tuyên bố đã lưu file local nếu chưa xác minh.

## 2. Schema nhật ký
Run header: Run ID | baseline | source SHA | script SHA | dirty state | TC revision | start/end + timezone | executor | level/type | purpose | environment ID | tool/version | device | fixture | command redacted | exit code | evidence path/URL.
Run detail: Run ID | TC ID | actual | runner result | verdict | cause | evidence | defect/QA ID | next action | previous Run ID.
Các trường chưa biết ghi Chưa xác minh, không tự điền. Bảng TC chính giữ một dòng/ID, KQ V1/V2, ngày/môi trường/thiết bị hoặc tham chiếu Run ID. Chương 2 thiết kế, Chương 3 kết quả thực tế.

## 3. Trạng thái và nguyên nhân
- PASS: đủ assertion theo expected và đối chứng cần thiết. FAIL: sai expected đã xác nhận sản phẩm. BLOCKED: không thể đánh giá đầy đủ do script, môi trường hoặc tiền đề; NOT RUN: chưa thực thi, ghi lý do (không chọn/hoãn baseline nếu có).
- Runner FAIL không đồng nghĩa sản phẩm FAIL. Lưu nguyên runner result, phân loại SCRIPT / ENV / PRODUCT / PENDING INVESTIGATION. Khi script hoặc môi trường cản trở oracle, verdict BLOCKED chờ chạy lại; nếu lỗi sản phẩm đã xác nhận vẫn FAIL. Các nhãn lịch sử FAIL script, OBSERVED, PARTIAL, PASS script chờ DB cần đối soát trước tổng hợp, không tự chuyển thành PASS.
- Lỗi giao diện Flutter overflow cần xác minh như lỗi sản phẩm tiềm năng, không tắt assertion để ép PASS. Nếu thiếu expected rõ ràng, ghi QA và căn cứ, không tự sửa BR.
- Đối chiếu defect hiện có trước tạo mới; thêm TC/evidence vào lỗi trùng. Defect gồm bước tái hiện, expected/actual, severity, priority, trạng thái, ảnh hưởng/rủi ro, baseline, retest và regression.

## 4. Lưu minh chứng
- Local: D:/finmate-evidence/<V1 hoặc V2>/<mức>/<nhóm>/<Run ID>/ hoặc thư mục nhóm với tên file chứa Run ID; log gốc bất biến, ảnh/video tiêu biểu, API/DB đã loại bí mật. Không bắt buộc video mọi TC; ưu tiên FAIL, nghiệp vụ quan trọng, lỗi khó tái hiện. Giữ log lần thất bại và chạy lại.
- GitHub: script, nhật ký tổng hợp, bảng TC, RTM, defect; URL CI và đường dẫn minh chứng local có thể đối chiếu. Không commit APK, dump DB, log chứa bí mật. Khi cần nộp, đóng gói minh chứng đã lọc riêng.
- PowerShell: dùng Tee-Object với tên file theo Run ID, reporter expanded, lưu $LASTEXITCODE ngay sau pipeline. Ghi git rev-parse HEAD, git status --short, flutter --version, flutter devices trước chạy. Không in biến mật khẩu. Nếu log cũ chỉ có bản dán, ghi rõ nguồn và thiếu file gốc.

## 5. Tổng hợp báo cáo
- 3.1: run header và sai khác kế hoạch. 3.2: bộ ca chạy, actual/verdict, minh chứng tiêu biểu, lỗi và nhận xét theo từng mức/loại. 3.2.6: tự động/hồi quy là góc nhìn bổ sung, không cộng lại TC đã thống kê ở mức UT/IT/ST.
- 3.3: defect, retest, regression, lỗi tồn tại. 3.4: số TC duy nhất theo baseline và verdict mới nhất có căn cứ, PASS/FAIL/BLOCKED/NOT RUN, độ bao phủ yêu cầu từ RTM, đối chiếu exit criteria và giới hạn. Số lượt chạy thống kê riêng; không cộng V1/V2 thành số TC duy nhất. Tỷ lệ PASS = PASS/(PASS+FAIL), công bố mẫu số và số BLOCKED/NOT RUN riêng; nếu chưa đối soát ghi tạm thời.
- Hiệu năng lưu workload, p95, throughput, error rate và ngưỡng; bảo mật lưu vai trò, phạm vi được phép và evidence đã lọc. Không đánh đồng mức kiểm thử với loại kiểm thử.
