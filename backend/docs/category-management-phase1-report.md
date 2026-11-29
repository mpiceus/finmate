# FinMate Category Management (WBS 4.2.6) — báo cáo hoàn tất

Thời điểm: 22/10/2026 (Asia/Bangkok). Trạng thái: **hoàn tất; đã dừng trước Transactions API**.

## API đã triển khai

Tất cả endpoint dùng `auth:sanctum` và scope theo `user_id` của Bearer token:

- `GET /api/v1/categories`: danh sách phẳng có pagination, filter `type`, `status`, `parent_id`, cùng sorting whitelist.
- `GET /api/v1/categories?tree=true`: trả toàn bộ kết quả đã filter ở dạng cây; không phân trang để tránh cắt rời quan hệ cha/con.
- `POST /api/v1/categories`: tạo danh mục INCOME hoặc EXPENSE, cha hoặc con, trả `201`.
- `GET /api/v1/categories/{category}`: chi tiết thuộc user; category của user khác trả `404`.
- `PATCH /api/v1/categories/{category}`: cập nhật các trường được phép, trả `200`.
- `DELETE /api/v1/categories/{category}`: soft delete bằng `status=INACTIVE`, trả `204`; không xóa row.

## Quy tắc dữ liệu

- Hỗ trợ `INCOME` và `EXPENSE`.
- `category_type` bất biến sau khi tạo. PATCH chứa trường này trả `422`.
- `need_type` hỗ trợ `REQUIRED`, `ESSENTIAL`, `WANT` hoặc `NULL`, nhưng chỉ áp dụng cho EXPENSE. INCOME với `need_type` khác `NULL` trả `422`.
- Parent phải thuộc cùng user và có cùng `category_type`.
- Không cho self-parent hoặc chu trình nhiều cấp.
- Có thể đưa category về root bằng `parent_category_id=null`.
- Có thể sửa tên, icon, need type và trạng thái ngay cả khi category đã được transaction tham chiếu.
- DELETE chỉ chuyển INACTIVE, nên `category_id` và toàn bộ FK lịch sử vẫn giữ nguyên.
- 57 danh mục mặc định không bị xóa; soft delete một mục vẫn giữ đủ 57 row.

Việc tạo/sửa cấu trúc cây dùng PostgreSQL transaction advisory lock theo user để tránh cập nhật cây đồng thời vượt qua validation.

## Trạng thái khả dụng theo cây

`CategoryAvailabilityService` tính trường API `is_available_for_transactions` mà không thêm cột schema. Category chỉ khả dụng khi chính nó và mọi ancestor đều `ACTIVE`.

Khi parent chuyển `INACTIVE`:

- trạng thái các child không bị cascade;
- child vẫn lưu `ACTIVE` trong database;
- child và mọi descendant trả `is_available_for_transactions=false`;
- khi parent được kích hoạt lại, các descendant vốn ACTIVE tự động khả dụng trở lại.

Transactions API tương lai phải tái sử dụng quy tắc này trước khi tạo giao dịch. WBS này chưa tạo endpoint giao dịch.

## Validation và response

Validation dùng Form Request riêng cho list, create và update. Output dùng `CategoryResource`, gồm dữ liệu category, trạng thái khả dụng và `children` khi trả dạng cây.

Response tiếp tục dùng envelope `success`, `data`, `message`; validation trả `422`, ownership ẩn bằng `404`, thiếu hoặc sai token trả `401`, soft delete thành công trả `204`.

## Kiểm thử

Feature Tests chạy trên PostgreSQL local riêng `127.0.0.1:55432/finmate_auth_test`; guard trong `tests/TestCase.php` từ chối database target khác.

- Toàn bộ suite: **35 passed, 270 assertions**.
- Category tests: create/list/filter/pagination/tree/detail/update/soft delete; INCOME/EXPENSE; ba need type; immutable type; parent khác user/khác loại; self-parent và cycle nhiều cấp; effective availability qua nhiều ancestor; kích hoạt lại parent; category đã có transaction; giữ 57 default rows; ownership; authentication và HTTP methods.
- Authentication, User Profile và Account regression suites tiếp tục đạt.
- Laravel Pint: đạt.
- Route list xác nhận đúng 5 Category routes với `auth:sanctum`.

Không chạy test hoặc thao tác ghi trên Neon. Không sửa schema, không tạo/chạy migration, không commit, push hoặc deploy.

