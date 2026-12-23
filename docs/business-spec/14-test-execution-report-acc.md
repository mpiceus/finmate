# Báo cáo thực thi kiểm thử ACC

Ngày 23/12/2026. Build df8318a010cdd6195dccb1b1183ca9ec302f836e, nhánh testing/backend-acc. GitHub Actions, PHPUnit, PostgreSQL test độc lập; không deploy hoặc dùng DB production.

| Mức | Thiết kế | Thực thi | PASS | FAIL | BLOCKED | NOT RUN |
|---|---:|---:|---:|---:|---:|---:|
| UT | 12 | 12 | 12 | 0 | 0 | 0 |
| IT | 157 | 157 | 156 | 1 | 0 | 0 |
| Tổng | 169 | 169 | 168 | 1 | 0 | 0 |

Tỷ lệ thực thi bộ TC đã chọn: 100%; PASS: 99,41%. Không đồng nghĩa bao phủ toàn bộ yêu cầu hoặc mã nguồn. Đối soát JUnit trực tiếp: 169 testcase ACC, 168 không có phần tử failure/error/skipped, 1 failure ACC-157. Các nhóm khác không tính vào kết quả ACC.

## Phương pháp và retest
Core + Risk-based + Extended; EP, BVA, WB theo từng TC. ACC-001 sửa fixture đăng ký thật, không đổi expected; ACC-100–105 bổ sung đối chứng dương; ACC-059/060 kiểm tra timeline; ACC-156 đồng bộ thời gian; ACC-123/124/142 tăng cường phân trang/sắp xếp. ACC-030 dùng hai worker độc lập, barrier không chứng minh chắc chắn tranh chấp khóa đồng thời.

## Defect và rủi ro tồn dư
DEF-ACC-001 Open, Major, P3 xử lý: tổng tài sản vượt numeric(15,2), HTTP 500, SQLSTATE 22003. Không sửa sản phẩm, không ưu tiên trước demo; chưa retest sau sửa sản phẩm. ACC-155 characterization ghi nhận shortfall; không suy diễn thành quy tắc mới.

## Bằng chứng và bàn giao
[Run cuối](https://github.com/mpiceus/finmate/actions/runs/51271139690), [ZIP](https://github.com/mpiceus/finmate/actions/runs/51271139690/artifacts/17637050492). ZIP gồm junit.xml, phpunit.log, report.html, report.png, run.txt. Đã kiểm tra trực quan phần đầu PNG, đúng run/build/branch; chưa đọc trực quan toàn bộ ảnh dài. Artifact dùng chung, lưu trước khi hết hạn 30 ngày.

- [RTM thực thi và Evidence Index](12-rtm-execution-acc.md)
- [Bug Report](13-defect-report-acc.md)

Kết luận: hoàn thành thực thi và hồ sơ ACC; còn một defect mở được ghi nhận để bàn giao, không tuyên bố sản phẩm hoàn toàn không lỗi. RTM chung chưa merge; tích hợp khi tổng hợp các nhóm.
