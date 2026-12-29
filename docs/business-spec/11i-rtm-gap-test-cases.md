# Ca kiểm thử bổ sung truy vết — 29/12/2026

Các ca mới dành cho biến thể phân trang chưa có liên kết. Không thay thế ca cũ; chưa thực thi, chưa chọn vào baseline lịch sử. Đường dẫn SAV cần đối chiếu với hợp đồng API trước chạy.

| TC ID | Condition | Requirement | Tiền điều kiện | Thao tác | Expected | Execution |
|---|---|---|---|---|---|---|
| TC-IT-BUD-1022 | COND-BUD-122 | FR-BUD-07, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?page=-1 | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1023 | COND-BUD-123 | FR-BUD-07, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?page=1.5 | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1024 | COND-BUD-124 | FR-BUD-07, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?page=abc | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1026 | COND-BUD-126 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=1 | HTTP 200; per_page=1; đúng 1 bản ghi thuộc A; total=60; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1027 | COND-BUD-127 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=50 | HTTP 200; per_page=50; đúng 50 bản ghi thuộc A; total=60; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1029 | COND-BUD-129 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=0 | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1030 | COND-BUD-130 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=-1 | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1032 | COND-BUD-132 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=1.5 | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-BUD-1033 | COND-BUD-133 | FR-BUD-07, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /budgets?per_page=abc | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1059 | COND-SAV-159 | FR-SAV-06, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /savings-goals?page=-1 | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1061 | COND-SAV-161 | FR-SAV-06, DC-COM-04 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /savings-goals?page=abc | HTTP 422; lỗi trường page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1064 | COND-SAV-164 | FR-SAV-06, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /savings-goals?per_page=50 | HTTP 200; per_page=50; đúng 50 bản ghi thuộc A; total=60; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1067 | COND-SAV-167 | FR-SAV-06, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /savings-goals?per_page=-1 | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
| TC-IT-SAV-1070 | COND-SAV-170 | FR-SAV-06, DC-COM-05 | A có 60 bản ghi hợp lệ, B có 2; token A; chụp snapshot DB trước request | GET /savings-goals?per_page=abc | HTTP 422; lỗi trường per_page; DB không đổi | NOT RUN — bổ sung thiết kế, chưa có script |
