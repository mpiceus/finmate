# Tổng hợp rà soát RTM — mục 2.8 (bản đối soát chưa hoàn tất)

Baseline 099c6f0, ngày 29/12/2026. Không thêm TC, Condition, yêu cầu hoặc test script; không chạy lại. 97 TC 11i lưu trữ, không tính.

## 1. Danh mục mã duy nhất
Nguồn rtm-official-tc-inventory.csv, mẫu số 1878 mã; nhóm theo mã, không phải phân loại nội dung.
| Module | UT | IT | ST | SEC | PER | Tổng |
|---|---:|---:|---:|---:|---:|---:|
| ACC | 17 | 192 | 10 | 0 | 0 | 219 |
| AIQ | 0 | 11 | 0 | 0 | 1 | 12 |
| AUT | 37 | 106 | 12 | 0 | 1 | 156 |
| BUD | 34 | 186 | 16 | 0 | 0 | 236 |
| CAT | 40 | 203 | 7 | 0 | 0 | 250 |
| REC | 36 | 249 | 24 | 0 | 0 | 309 |
| RPT | 6 | 61 | 25 | 0 | 2 | 94 |
| SAV | 6 | 155 | 34 | 0 | 0 | 195 |
| TXN | 6 | 277 | 39 | 0 | 2 | 324 |
| SYS | 0 | 0 | 0 | 0 | 2 | 2 |
| SEC | 0 | 0 | 0 | 54 | 0 | 54 |
| COM | 0 | 0 | 10 | 0 | 0 | 10 |
| REL | 0 | 0 | 10 | 0 | 0 | 10 |
| USA | 0 | 0 | 7 | 0 | 0 | 7 |
| Tổng | 182 | 1440 | 194 | 54 | 8 | 1878 |

## 2. Truy vết
410 yêu cầu chi tiết, 383 có TC (93,41%); 1512 Condition, 1423 có TC (94,11%); 1736 cặp; 1411 TC đích, 467 chưa có liên kết trung tâm. Nguồn hai CSV RTM và danh mục chi tiết. Không đồng nhất tỷ lệ truy vết với FULL.
| Loại | Tổng | Có Condition | Có TC |
|---|---:|---:|---:|
| FR |105|94|94|
| BR |158|155|151|
| DC |97|97|97|
| NFR |50|50|41|

## 3. Phạm vi đánh giá theo mức
Nguồn rtm-condition-level-review.csv. Mẫu số là cặp Condition × mức yêu cầu. CSV là danh sách công việc chưa xác minh, không phải kết quả audit semantic.
| Mức | Tổng | Có liên kết cùng mã mức | Chưa có | UNVERIFIED trong CSV |
|---|---:|---:|---:|---:|
| UT |121|83|38|121|
| IT |1393|1228|165|1393|
| ST |358|79|279|358|

Chưa tổng hợp FULL/PARTIAL/UNCOVERED thực chất; không diễn giải các ô chưa đánh giá thành 0 bao phủ. SEC/PER chưa phân mức đầy đủ.

## 4. Rủi ro và BP
Nguồn 10-test-plan, 10a, CSV liên kết và bảng ST BP. 64/69 rủi ro có TC (P1 22/23, P2 34/36, P3 8/10); 23/23 BP có TC ST. Chỉ truy vết cấu trúc.

## 5. Thực thi và phương thức
Nguồn rtm-execution-catalog-evidence.csv; trạng thái lịch sử, chưa audit XML. 
| Nhóm | Tổng | PASS | FAIL | PARTIAL | NOT RUN | Chưa phân loại |
|---|---:|---:|---:|---:|---:|---:|
| ST V1 |194|40|13|6|124|11|
| SEC |54|44|3|7|0|0|
PER: 8/8 có ghi nhận thực thi V2, không đồng nghĩa 8 PASS. ST phương thức dự kiến 169 Hybrid/Auto, 25 Manual/Hybrid. Chưa có số lượng script xác minh cho toàn bộ 1878 TC. Không suy từ phương thức dự kiến.

## 6. Khoảng trống và chất lượng
89 Condition chưa có liên kết: TXN22 BUD11 SAV10 RPT3 PER9 REL6 COM8 MAI20. Chi tiết và lý do trong 12-traceability-matrix.md. 27 yêu cầu chưa có TC. 467 TC chưa có liên kết trung tâm, 279 Condition thiếu liên kết ST cùng mức: chưa hoàn tất rà soát nội dung. Chưa thống kê số TC có lỗi chất lượng, tính độc lập hoặc khả năng chạy; không tuyên bố đã kiểm tra toàn bộ. Các rủi ro còn lại gồm sai biến thể biên, nhất quán tài chính, hợp đồng API, hiệu năng UI và khả năng tái lập.

## 7. Trạng thái
Đã xác nhận phạm vi và thống kê cấu trúc. Chưa đạt điều kiện kết thúc audit mục 2.8: cần đối soát semantic, truy vết ngược, script và evidence. Không dùng bản này như chứng nhận hoàn tất.
