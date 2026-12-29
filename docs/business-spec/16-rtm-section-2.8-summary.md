# Tổng hợp rà soát RTM — mục 2.8 (bản tổng hợp cập nhật)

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

## 2. Truy vết cấu trúc hiện tại

TC có liên kết 1766/1878; chưa liên kết 112; 2301 dòng cặp Condition–TC; 1423/1512 Condition có liên kết. Không đồng nhất truy vết với FULL.

| Loại | Tổng trong CSV | Có Condition | Có TC |
|---|---:|---:|---:|
| FR | 105 | 94 | 94 |
| BR | 158 | 155 | 151 |
| DC | 97 | 97 | 97 |
| NFR | 50 | 50 | 41 |

## 3. Đánh giá theo mức

| Mức | Tổng | Có liên kết | FULL | PARTIAL | UNCOVERED | UNVERIFIED |
|---|---:|---:|---:|---:|---:|---:|
| UT | 121 | 84 | 0 | 3 | 0 | 118 |
| IT | 1393 | 1233 | 42 | 124 | 0 | 1227 |
| ST | 358 | 339 | 236 | 49 | 7 | 66 |

Các trạng thái là kết quả ghi nhận trong CSV, chưa phải chứng nhận audit toàn bộ oracle. UNVERIFIED không đồng nghĩa UNCOVERED. SEC/PER chưa phân mức toàn bộ.

## 4. Rủi ro và BP
Nguồn 10-test-plan, 10a, CSV liên kết và bảng ST BP. 64/69 rủi ro có TC (P1 22/23, P2 34/36, P3 8/10); 23/23 BP có TC ST. Chỉ truy vết cấu trúc.

## 5. Thực thi và phương thức
Nguồn rtm-execution-catalog-evidence.csv; trạng thái lịch sử, chưa audit XML. 
| Nhóm | Tổng | PASS | FAIL | PARTIAL | NOT RUN | Chưa phân loại |
|---|---:|---:|---:|---:|---:|---:|
| ST V1 |194|40|13|6|124|11|
| SEC |54|44|3|7|0|0|
PER: 8/8 có ghi nhận thực thi V2, không đồng nghĩa 8 PASS. ST phương thức dự kiến 169 Hybrid/Auto, 25 Manual/Hybrid. Chưa có số lượng script xác minh cho toàn bộ 1878 TC. Không suy từ phương thức dự kiến.


## 6. Khoảng trống và giới hạn

Danh sách TC chưa liên kết trong inventory; không tự gán Condition. Chưa xác minh toàn bộ script, chất lượng TC và oracle. Không tuyên bố hoàn tất audit semantic. Số liệu cấu trúc trên thay thế baseline ở mục 2–3.
