# FinMate API Gaps & Flutter Integration Risks

> Phân loại tại 2026-10-27. “Thiếu” dưới đây nghĩa là không có route/contract trong Backend hiện tại; không phải đề xuất endpoint đã tồn tại.

## 1. Trạng thái triển khai

### Đã triển khai

Toàn bộ 60 route trong `backend/routes/api.php` có controller/service thực tế: auth/users, accounts, categories, transactions, recurring schedules/occurrences/forecast, budgets, saving goals/contributions và 7 report. Không phát hiện route trỏ vào method rỗng hoặc TODO.

### Có route nhưng chưa hoàn thiện

Không phát hiện stub rõ ràng. Tuy nhiên có các contract “chưa giàu dữ liệu” cho mobile:

- Goal `summary` và `forecast` hiện gọi cùng `goalProjection`; forecast chưa có time series riêng ngoài report saving-goals.
- Transaction response không expose linkage đến recurring occurrence/schedule/saving goal dù database có.
- Recurring event actual đặt `name=null`; Flutter không có nhãn từ endpoint forecast cho actual transaction.

### API còn thiếu (không được giả lập ở Flutter API client)

- Refresh token, token expiry/session list, logout all devices, forgot/reset/change password.
- Link/unlink Google cho account đã tồn tại; conflict hiện trả 409.
- Delete account; account transaction/history endpoint riêng.
- Category reorder hoặc bulk operations.
- Upload ảnh/receipt; `image` hiện chỉ là string max 2048.
- Hard delete/explicit cancel recurring schedule; occurrence bulk confirm/skip.
- Budget theo category/envelope; budget hiện là tổng chi theo thời gian.
- Contribution pagination/detail/edit/delete.
- Dashboard composite gồm overview + recent transactions + named lookups trong một call.
- Server-driven metadata/enums/currency config; currency trong reports hard-code VND.
- API version/capability endpoint và OpenAPI schema.

## 2. Vấn đề có thể ảnh hưởng Flutter

### Cao

1. **Encoding message lỗi/thành công:** nhiều literal tiếng Việt trong source hiển thị mojibake. UI không nên phụ thuộc message hiện tại; cần chuẩn hóa UTF-8 hoặc thêm stable error code trước production.
2. **Money là string:** model Flutter phải dùng Decimal/fixed-point hoặc giữ minor units; `double` gây sai số. Percentage cũng là string.
3. **Không có stable error code:** 409 chỉ có free-text message. Flutter khó map chính xác sang dialog/action và khó localize.
4. **Transaction thiếu nested/name data:** list phải tải/cache accounts và categories rồi join bằng ID. Category/account đổi tên sẽ làm cách hiển thị lịch sử phụ thuộc cache/current lookup.
5. **Date semantics:** business timezone cố định `Asia/Ho_Chi_Minh`, timestamp transaction trả ISO-8601, date-only dùng `YYYY-MM-DD`. Flutter phải tách rõ `DateTime` và local date; không UTC-convert date-only.

### Trung bình

6. **GET transaction detail có `reservation_warnings: []`:** cùng TransactionResource nhưng wrapper khác với trực giác; client model response nên phản ánh đúng helper.
7. **PATCH rỗng hợp lệ ở nhiều endpoint:** UI nên chặn submit không thay đổi để tránh request vô ích.
8. **DELETE là soft-state transition:** category/budget/transaction/goal không thực sự biến mất theo cùng một nghĩa. Sau 204 phải refetch đúng filter/status.
9. **Future-dated transaction:** được tạo và validate timeline nhưng chưa tác động current balance; dashboard/report actual cắt tại `now`. UI cần phân biệt scheduled/future actual với current actual.
10. **Reservation không phải chuyển tiền:** contribution không giảm current balance; chỉ giảm available balance. Thiết kế dễ gây hiểu nhầm nếu chỉ hiện một số dư.
11. **Forecast có virtual negative `id`:** event `materialized=false`, `occurrence_id=null` không thể confirm. UI action phải dựa vào occurrence_id/materialized, không dựa vào `id` truthy.
12. **List joins:** API transactions/schedules/occurrences không embed account/category; cần lookup cache và fallback khi entity inactive/missing.

### Thấp/thiết kế contract

13. Không có `updated_at` trong đa số resources; khó incremental sync/cache validation.
14. Contribution history không pagination, có thể lớn.
15. Category tree bỏ pagination hoàn toàn; dữ liệu lớn có thể nặng.
16. Report dùng một Form Request chung nên một số query hợp lệ nhưng không có tác dụng trên endpoint cụ thể (`type`, `group_by`).
17. `GET|HEAD` xuất hiện trong route list nhưng Flutter chỉ cần GET.
18. Auth throttle theo IP có thể ảnh hưởng nhiều thiết bị sau NAT; Flutter phải xử lý 429.

## 3. Response: suy ra và xác minh

- **Suy ra từ code:** mọi field/shape trong `api-contracts.md` được lấy từ controller, API Resource và service return arrays.
- **Route verified:** registration đã được đối chiếu bằng Laravel route list.
- **Có test bao phủ:** repository có feature tests cho mọi module chính, bao gồm status, JSON paths, ownership, validation và business transitions.
- **Không runtime-verified trong lần lập tài liệu này:** theo yêu cầu không chạy test/call API. Không ghi payload nào là đã quan sát từ Neon/production.
- Một lần chạy test đã được bắt đầu trước khi nhận chỉ dẫn dừng, không hoàn tất và không được dùng làm bằng chứng pass/fail; tài liệu không dựa trên kết quả đó.

## 4. Khuyến nghị trước khi code Flutter rộng

1. Chốt quy ước DTO: money/percentage là string Decimal; ID là int; local date khác timestamp.
2. Tạo một error adapter chung cho 401/404/409/422/429 và 204 body rỗng.
3. Dùng lookup repositories cho account/category; luôn có fallback hiển thị `#id` khi lookup thiếu.
4. Dùng server aggregate cho dashboard/chart/budget/goal; client chỉ tổng hợp những phần được liệt kê trong `api-flow.md`.
5. Trước release nên ưu tiên sửa encoding message và bổ sung stable `error_code` nhưng đó là thay đổi Backend ngoài phạm vi giai đoạn này.
6. Figma nên thiết kế đủ state warning/conflict/empty/future/reserved, không chỉ happy path.

## 5. Không phải gap

- Không có endpoint “update balance” là chủ ý: balance được tính từ ledger.
- Không có transaction khi contribution là chủ ý: contribution là reservation ledger.
- Pending occurrence không ảnh hưởng budget/current balance là chủ ý; chỉ confirmation tạo actual transaction.
- DELETE transaction/category/budget/goal trả 204 nhưng thực hiện cancel/deactivate là lifecycle hiện hữu, không phải hard-delete bị lỗi.
