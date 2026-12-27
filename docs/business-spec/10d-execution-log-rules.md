# Quy tắc lưu kết quả thực thi và minh chứng FinMate

Áp dụng UT, IT, ST, API Test (Postman/Newman), bảo mật, hiệu năng, tự động và hồi quy; BL-01/V1 và BL-02/V2. Căn cứ Mau_BaoCao_Testing.pdf trang 2–4, mục 1.4, 2.7, 3.1–3.4. Đây là quy tắc triển khai nội bộ bổ sung, không phải yêu cầu nguyên văn về định dạng log của giảng viên.

## 1. Nguyên tắc áp dụng
- JUnit XML là minh chứng chính cho kiểm thử tự động UT/IT/ST. Bảng TC là nơi quản lý verdict chính thức theo từng baseline. Không bắt buộc bảng Execution Log riêng; các nhật ký cũ giữ nguyên.
- Mỗi lần chạy có Run ID riêng, lưu XML gốc không ghi đè, kể cả lần thất bại và retest. Ánh xạ tên test trong XML với TC ID; không suy PASS nếu thiếu assertion hoặc đối chứng.
- Metadata dùng chung cho một lần chạy (baseline, source/script SHA thực tế, dirty state nếu có, ngày giờ/múi giờ, môi trường, công cụ, thiết bị, fixture, mục đích) lưu trong CI run hoặc một file metadata ngắn cạnh XML nếu XML không chứa đủ. Không cần lặp metadata từng TC.
- Bảng TC cập nhật actual, verdict V1/V2, ngày chạy, môi trường/thiết bị hoặc tham chiếu metadata, evidence và defect/QA nếu có. Lần retest liên kết minh chứng gốc. Không lưu bí mật.
- Ca thủ công hoặc đối chứng DB/API ngoài assertion: lưu kết quả và minh chứng tương ứng; không tạo XML giả. Không chạy song song trên DB chung nếu ảnh hưởng fixture.

## 2. Quy ước minh chứng
- Local: `D:/finmate-evidence/<V1 hoặc V2>/<mức>/<nhóm>/<Run ID>/`; ví dụ `CAT-V1-R01.xml`, `CAT-V1-R02.xml`. CI lưu URL run/artifact và tải XML về trước khi artifact hết hạn.
- Console log, screenshot, video chỉ bổ sung khi cần điều tra, chứng minh lỗi hoặc minh họa luồng quan trọng; không bắt buộc cho mọi TC.
- PHPUnit dùng JUnit XML; Flutter cần cấu hình reporter/chuyển đổi machine report sang JUnit XML có kiểm chứng ánh xạ TC và trạng thái. Khi chưa có XML, giữ minh chứng hiện có và ghi rõ hạn chế; không tuyên bố đã xuất XML.
- Không bắt buộc sao chép từng dòng XML vào nhật ký. Các trường chưa biết ghi Chưa xác minh.

## 3. Trạng thái và nguyên nhân
- PASS: đủ assertion theo expected và đối chứng cần thiết. FAIL: sai expected đã xác nhận sản phẩm. BLOCKED: không thể đánh giá đầy đủ do script, môi trường hoặc tiền đề; NOT RUN: chưa thực thi, ghi lý do (không chọn/hoãn baseline nếu có).
- Runner FAIL không đồng nghĩa sản phẩm FAIL. Lưu nguyên runner result, phân loại SCRIPT / ENV / PRODUCT / PENDING INVESTIGATION. Khi script hoặc môi trường cản trở oracle, verdict BLOCKED chờ chạy lại; nếu lỗi sản phẩm đã xác nhận vẫn FAIL. Các nhãn lịch sử FAIL script, OBSERVED, PARTIAL, PASS script chờ DB cần đối soát trước tổng hợp, không tự chuyển thành PASS.
- Lỗi giao diện Flutter overflow cần xác minh như lỗi sản phẩm tiềm năng, không tắt assertion để ép PASS. Nếu thiếu expected rõ ràng, ghi QA và căn cứ, không tự sửa BR.
- Đối chiếu defect hiện có trước tạo mới; thêm TC/evidence vào lỗi trùng. Defect gồm bước tái hiện, expected/actual, severity, priority, trạng thái, ảnh hưởng/rủi ro, baseline, retest và regression.

## 5. Tổng hợp báo cáo
- 3.1: metadata lần chạy và sai khác kế hoạch. 3.2: bộ ca chạy, actual/verdict, minh chứng tiêu biểu, lỗi và nhận xét theo từng mức/loại. 3.2.6: tự động/hồi quy là góc nhìn bổ sung, không cộng lại TC đã thống kê ở mức UT/IT/ST.
- 3.3: defect, retest, regression, lỗi tồn tại. 3.4: số TC duy nhất theo baseline và verdict mới nhất có căn cứ, PASS/FAIL/BLOCKED/NOT RUN, độ bao phủ yêu cầu từ RTM, đối chiếu exit criteria và giới hạn. Số lượt chạy thống kê riêng; không cộng V1/V2 thành số TC duy nhất. Tỷ lệ PASS = PASS/(PASS+FAIL), công bố mẫu số và số BLOCKED/NOT RUN riêng; nếu chưa đối soát ghi tạm thời.
- Hiệu năng lưu workload, p95, throughput, error rate và ngưỡng; bảo mật lưu vai trò, phạm vi được phép và evidence đã lọc. Không đánh đồng mức kiểm thử với loại kiểm thử.

## 6. Lưu trữ ngoài Git và điều kiện đóng hồ sơ (27/12/2026)
- Git quản lý kế hoạch, TC, RTM, defect, script, cấu hình không bí mật và chỉ mục minh chứng: Run ID, tên file, verdict, baseline, ngày, môi trường, vị trí lưu, DEF/QA nếu có. Không bắt buộc commit XML/JSON/log/metadata gốc, ảnh hoặc video.
- Lưu gốc tại D:/finmate-evidence/<V1 hoặc V2>/<UT, IT, ST, API hoặc loại phù hợp>/<nhóm>/<Run ID>/; sao lưu thư mục tương ứng trong Google Drive dự án App quản lý chi tiêu, thư mục đề xuất Minh chứng kiểm thử. Giữ quyền truy cập giới hạn, lọc bí mật/dữ liệu cá nhân trước chia sẻ. Không ghi đè run cũ. CI artifact tải về trước hết hạn; Postman/Newman lưu report JSON/JUnit nếu có, không xuất token hoặc environment chứa secret.
- Điều kiện đóng: verdict và RTM đối soát, defect liên kết, minh chứng local truy xuất được; sao lưu Drive tập trung cuối đợt V1/V2, không là điều kiện đóng từng nhóm. Ghi rõ thiếu metadata hoặc backup chưa xác minh. Không coi việc chưa commit XML là blocker. Không tuyên bố đã sao lưu nếu chưa kiểm tra.
- ST Android thật: ghi model, OS/API, ABI, device ID trong metadata local, API URL, SHA, công cụ; phân biệt emulator và thiết bị thật. Không chạy hai bộ test trên cùng thiết bị/DB khi ảnh hưởng fixture; không xóa dữ liệu cá nhân hoặc reset DB.

Quyết định người kiểm thử 27/12: sao lưu Drive một lần cuối mỗi đợt V1/V2; không yêu cầu upload sau từng run/nhóm.
