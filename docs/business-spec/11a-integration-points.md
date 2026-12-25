# Điểm tích hợp và dữ liệu trao đổi (Integration Points)

[Chỉ mục](README.md) · [Test Cases](11-test-cases.md) · [RTM](12-traceability-matrix.md)

Đáp ứng mục thiết kế IT: xác định thành phần phối hợp, dữ liệu trao đổi, giao tiếp, nhất quán và xử lý lỗi. Phạm vi backend API/service/PostgreSQL; client là bên gửi HTTP mô phỏng, không tuyên bố đã kiểm thử Flutter hoặc Google thật. Nguồn: [routes](https://github.com/mpiceus/finmate/blob/feature/backend/routes/api.php), [API contracts](../api-contracts.md), [API flow](../api-flow.md), Controller và service trên feature. Các liên kết tương đối trong tài liệu trỏ nhánh hiện tại; đối chiếu mã nguồn tại [feature](https://github.com/mpiceus/finmate/tree/feature/backend/app). Mũi tên biểu diễn giao tiếp hoặc luồng dữ liệu nghiệp vụ, không nhất thiết là lời gọi trực tiếp. IP là đối tượng thiết kế, không phải trạng thái thực thi. Ánh xạ dưới đây là phân loại hồi cứu theo fixture, thao tác và nội dung TC; chưa audit từng assertion, không suy diễn coverage đầy đủ. TC validation có thể dừng trước service/DB; kiểm tra không ghi dữ liệu là mục tiêu tại biên, không khẳng định service được gọi.

## AUT

| Mã IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận / kết quả | Rủi ro và nội dung kiểm tra |
|---|---|---|---|---|
| IP-AUT-01 | AuthController / RegisterRequest → UserProvisioningService → User, Account, Category / DB | full_name, email, password, confirmation | user, CASH, default categories, token hoặc 422 | Đăng ký nguyên tử, duy nhất email, không tạo dữ liệu khi lỗi |
| IP-AUT-02 | AuthController → User / Hash / Sanctum | email, password | user, Bearer token hoặc 401/422 | Credentials, token mới, không lộ hash |
| IP-AUT-03 | AuthController → GoogleIdTokenVerifier → UserProvisioningService | id_token; identity đã xác minh | user, token hoặc 401/409/422 | Mock verifier, không gọi Google thật; chống trùng user |
| IP-AUT-04 | Sanctum → UserController / AuthController → User và token store | Bearer token, full_name | profile hoặc 401/422; logout 204 | Đúng chủ, revoke token hiện tại, không sửa field cấm |
| IP-AUT-05 | UpdatePasswordRequest → UserController → Hash / token store | current_password, password, confirmation | profile; token hiện tại giữ, token khác revoke | Sai mật khẩu không đổi dữ liệu; login mới/cũ |

### Ánh xạ TC → IP

| Mã IP (nhóm) | Mã TC |
|---|---|
| IP-AUT-01 | TC-IT-AUT-001, TC-IT-AUT-002, TC-IT-AUT-003, TC-IT-AUT-004, TC-IT-AUT-005, TC-IT-AUT-006, TC-IT-AUT-007, TC-IT-AUT-008, TC-IT-AUT-009, TC-IT-AUT-010, TC-IT-AUT-031, TC-IT-AUT-032, TC-IT-AUT-033, TC-IT-AUT-034, TC-IT-AUT-035, TC-IT-AUT-036, TC-IT-AUT-037, TC-IT-AUT-038, TC-IT-AUT-039, TC-IT-AUT-040, TC-IT-AUT-041, TC-IT-AUT-042, TC-IT-AUT-060, TC-IT-AUT-061, TC-IT-AUT-062, TC-IT-AUT-072, TC-IT-AUT-073, TC-IT-AUT-074, TC-IT-AUT-075, TC-IT-AUT-076, TC-IT-AUT-077, TC-IT-AUT-078, TC-IT-AUT-079, TC-IT-AUT-080, TC-IT-AUT-081, TC-IT-AUT-082, TC-IT-AUT-083 |
| IP-AUT-03 | TC-IT-AUT-011, TC-IT-AUT-012, TC-IT-AUT-013, TC-IT-AUT-014, TC-IT-AUT-015, TC-IT-AUT-048, TC-IT-AUT-049, TC-IT-AUT-050, TC-IT-AUT-071 |
| IP-AUT-02 | TC-IT-AUT-016, TC-IT-AUT-017, TC-IT-AUT-018, TC-IT-AUT-019, TC-IT-AUT-043, TC-IT-AUT-058, TC-IT-AUT-063, TC-IT-AUT-064, TC-IT-AUT-065, TC-IT-AUT-066, TC-IT-AUT-067 |
| IP-AUT-04 | TC-IT-AUT-020, TC-IT-AUT-021, TC-IT-AUT-022, TC-IT-AUT-023, TC-IT-AUT-028, TC-IT-AUT-029, TC-IT-AUT-030, TC-IT-AUT-051, TC-IT-AUT-052, TC-IT-AUT-053, TC-IT-AUT-054, TC-IT-AUT-055 |
| IP-AUT-05 | TC-IT-AUT-024, TC-IT-AUT-025, TC-IT-AUT-026, TC-IT-AUT-027, TC-IT-AUT-044, TC-IT-AUT-045, TC-IT-AUT-046, TC-IT-AUT-047, TC-IT-AUT-056, TC-IT-AUT-057, TC-IT-AUT-059, TC-IT-AUT-068, TC-IT-AUT-069, TC-IT-AUT-070 |

## ACC

| Mã IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận / kết quả | Rủi ro và nội dung kiểm tra |
|---|---|---|---|---|
| IP-ACC-01 | UserProvisioningService → Account / DB | user_id | CASH mặc định | Không nhân bản khi login |
| IP-ACC-02 | AccountController / FormRequest → AccountService → Account / DB | account_name,account_type,bank_name,bank_account_number,initial_balance,status,user_id | Account hoặc 422/409 | Trùng tài khoản, trường cấm, trạng thái và lịch sử |
| IP-ACC-03 | AccountController → AccountBalanceService → Account / Transaction | account_id,user_id,initial_balance,amount,date,status,source/destination | current_balance, summary | Thu chi chuyển tiền, thời điểm, số lẻ |
| IP-ACC-04 | AccountService ↔ Transaction / dữ liệu nguồn | account_id,status,initial_balance, lịch sử transaction | chấp nhận hoặc conflict; dữ liệu giữ nguyên | Không đổi initial sau lịch sử; inactive/reactivate và giao dịch |
| IP-ACC-05 | Sanctum / IndexAccountRequest → AccountController → DB / Resource | token, account_id, filter, sort, page | Account/list/pagination hoặc 401/404/422 | Phân quyền, lọc, phân trang |
| IP-ACC-06 | Account / Transaction ↔ GoalBalanceService (luồng nghiệp vụ) | current_balance, reserved_balance | available_balance, shortfall | Không tự mất reserve khi thay đổi số dư |

### Ánh xạ TC → IP

| Mã IP (nhóm) | Mã TC |
|---|---|
| IP-ACC-01 | TC-IT-ACC-001 |
| IP-ACC-02 | TC-IT-ACC-002, TC-IT-ACC-003, TC-IT-ACC-004, TC-IT-ACC-005, TC-IT-ACC-006, TC-IT-ACC-007, TC-IT-ACC-008, TC-IT-ACC-009, TC-IT-ACC-010, TC-IT-ACC-011, TC-IT-ACC-012, TC-IT-ACC-013, TC-IT-ACC-014, TC-IT-ACC-015, TC-IT-ACC-016, TC-IT-ACC-017, TC-IT-ACC-018, TC-IT-ACC-019, TC-IT-ACC-020, TC-IT-ACC-021, TC-IT-ACC-022, TC-IT-ACC-023, TC-IT-ACC-024, TC-IT-ACC-025, TC-IT-ACC-026, TC-IT-ACC-027, TC-IT-ACC-028, TC-IT-ACC-029, TC-IT-ACC-030, TC-IT-ACC-031, TC-IT-ACC-032, TC-IT-ACC-033, TC-IT-ACC-034, TC-IT-ACC-035, TC-IT-ACC-036, TC-IT-ACC-037, TC-IT-ACC-038, TC-IT-ACC-039, TC-IT-ACC-040, TC-IT-ACC-041, TC-IT-ACC-042, TC-IT-ACC-044, TC-IT-ACC-045, TC-IT-ACC-046, TC-IT-ACC-061, TC-IT-ACC-063, TC-IT-ACC-064, TC-IT-ACC-065, TC-IT-ACC-066, TC-IT-ACC-067, TC-IT-ACC-070, TC-IT-ACC-072, TC-IT-ACC-073, TC-IT-ACC-074, TC-IT-ACC-075, TC-IT-ACC-076, TC-IT-ACC-077, TC-IT-ACC-078, TC-IT-ACC-079, TC-IT-ACC-080, TC-IT-ACC-081, TC-IT-ACC-082, TC-IT-ACC-083, TC-IT-ACC-084, TC-IT-ACC-085, TC-IT-ACC-086, TC-IT-ACC-087, TC-IT-ACC-088, TC-IT-ACC-089, TC-IT-ACC-090, TC-IT-ACC-091, TC-IT-ACC-092, TC-IT-ACC-093, TC-IT-ACC-094, TC-IT-ACC-095, TC-IT-ACC-096, TC-IT-ACC-097 |
| IP-ACC-02, IP-ACC-03 | TC-IT-ACC-043, TC-IT-ACC-071 |
| IP-ACC-03, IP-ACC-04 | TC-IT-ACC-047, TC-IT-ACC-056 |
| IP-ACC-03 | TC-IT-ACC-048, TC-IT-ACC-049, TC-IT-ACC-050, TC-IT-ACC-051, TC-IT-ACC-052, TC-IT-ACC-053, TC-IT-ACC-054, TC-IT-ACC-055, TC-IT-ACC-057, TC-IT-ACC-058, TC-IT-ACC-059, TC-IT-ACC-060 |
| IP-ACC-02, IP-ACC-04 | TC-IT-ACC-062, TC-IT-ACC-068, TC-IT-ACC-069 |
| IP-ACC-02, IP-ACC-03, IP-ACC-04 | TC-IT-ACC-098, TC-IT-ACC-099, TC-IT-ACC-100, TC-IT-ACC-101, TC-IT-ACC-102, TC-IT-ACC-103, TC-IT-ACC-104, TC-IT-ACC-105, TC-IT-ACC-106, TC-IT-ACC-107, TC-IT-ACC-156, TC-IT-ACC-157 |
| IP-ACC-05 | TC-IT-ACC-108, TC-IT-ACC-109, TC-IT-ACC-110, TC-IT-ACC-111, TC-IT-ACC-112, TC-IT-ACC-113, TC-IT-ACC-114, TC-IT-ACC-115, TC-IT-ACC-116, TC-IT-ACC-117, TC-IT-ACC-118, TC-IT-ACC-119, TC-IT-ACC-120, TC-IT-ACC-121, TC-IT-ACC-122, TC-IT-ACC-123, TC-IT-ACC-124, TC-IT-ACC-125, TC-IT-ACC-126, TC-IT-ACC-127, TC-IT-ACC-128, TC-IT-ACC-129, TC-IT-ACC-130, TC-IT-ACC-131, TC-IT-ACC-132, TC-IT-ACC-133, TC-IT-ACC-134, TC-IT-ACC-135, TC-IT-ACC-136, TC-IT-ACC-137, TC-IT-ACC-138, TC-IT-ACC-139, TC-IT-ACC-140, TC-IT-ACC-141, TC-IT-ACC-142, TC-IT-ACC-143, TC-IT-ACC-144, TC-IT-ACC-145, TC-IT-ACC-146, TC-IT-ACC-147, TC-IT-ACC-148, TC-IT-ACC-149, TC-IT-ACC-150, TC-IT-ACC-151, TC-IT-ACC-152, TC-IT-ACC-153, TC-IT-ACC-154 |
| IP-ACC-02, IP-ACC-03, IP-ACC-04, IP-ACC-06 | TC-IT-ACC-155 |

## CAT

| Mã IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận / kết quả | Rủi ro và nội dung kiểm tra |
|---|---|---|---|---|
| IP-CAT-01 | UserProvisioningService → Category / DB | user_id, bộ danh mục mặc định | danh mục theo chủ | Không nhân bản, giữ lịch sử |
| IP-CAT-02 | CategoryController / FormRequest → CategoryService → Category / DB | category_name,category_type, parent_category_id, status và các trường tùy chọn theo FormRequest | Category hoặc 422/409 | Trường cấm, duy nhất, cây không chu trình |
| IP-CAT-03 | CategoryController → CategoryAvailabilityService → CategoryResource | category_id, parent_category_id, status, tổ tiên | is_available_for_transactions, children | Tính khả dụng và cây đúng |
| IP-CAT-04 | TransactionService → CategoryAvailabilityService / Category | category_id,type,user_id, trạng thái tổ tiên | cho phép hoặc từ chối transaction | Không giao dịch sai loại/chủ; lịch sử không đổi |
| IP-CAT-05 | CategoryService → DB transaction / khóa user | user_id, category_id, parent_id, thao tác đồng thời | trạng thái/cây nhất quán | Không chu trình, không mất dữ liệu |
| IP-CAT-06 | Sanctum / IndexCategoryRequest → CategoryController → DB / Resource | token, id, filter, sort, tree, page | list/tree/detail hoặc 401/404/422 | Cách ly chủ, phân trang |

### Ánh xạ TC → IP

| Mã IP (nhóm) | Mã TC |
|---|---|
| IP-CAT-01 | TC-IT-CAT-001, TC-IT-CAT-002 |
| IP-CAT-02 | TC-IT-CAT-003, TC-IT-CAT-004, TC-IT-CAT-005, TC-IT-CAT-006, TC-IT-CAT-007, TC-IT-CAT-008, TC-IT-CAT-009, TC-IT-CAT-010, TC-IT-CAT-011, TC-IT-CAT-012, TC-IT-CAT-013, TC-IT-CAT-014, TC-IT-CAT-015, TC-IT-CAT-016, TC-IT-CAT-017, TC-IT-CAT-018, TC-IT-CAT-019, TC-IT-CAT-020, TC-IT-CAT-021, TC-IT-CAT-022, TC-IT-CAT-023, TC-IT-CAT-024, TC-IT-CAT-025, TC-IT-CAT-026, TC-IT-CAT-027, TC-IT-CAT-028, TC-IT-CAT-029, TC-IT-CAT-030, TC-IT-CAT-031, TC-IT-CAT-049, TC-IT-CAT-050, TC-IT-CAT-051, TC-IT-CAT-052, TC-IT-CAT-053, TC-IT-CAT-054, TC-IT-CAT-055, TC-IT-CAT-056, TC-IT-CAT-057, TC-IT-CAT-058, TC-IT-CAT-059, TC-IT-CAT-060, TC-IT-CAT-071, TC-IT-CAT-072, TC-IT-CAT-073, TC-IT-CAT-074, TC-IT-CAT-075, TC-IT-CAT-076, TC-IT-CAT-077, TC-IT-CAT-078, TC-IT-CAT-079, TC-IT-CAT-080, TC-IT-CAT-081, TC-IT-CAT-082, TC-IT-CAT-083, TC-IT-CAT-084, TC-IT-CAT-085, TC-IT-CAT-086, TC-IT-CAT-087, TC-IT-CAT-088, TC-IT-CAT-089, TC-IT-CAT-090, TC-IT-CAT-091, TC-IT-CAT-092 |
| IP-CAT-02, IP-CAT-03 | TC-IT-CAT-032, TC-IT-CAT-033, TC-IT-CAT-034, TC-IT-CAT-035, TC-IT-CAT-036, TC-IT-CAT-037, TC-IT-CAT-038, TC-IT-CAT-039, TC-IT-CAT-040, TC-IT-CAT-041, TC-IT-CAT-042, TC-IT-CAT-043, TC-IT-CAT-044, TC-IT-CAT-045, TC-IT-CAT-046, TC-IT-CAT-047, TC-IT-CAT-048, TC-IT-CAT-061, TC-IT-CAT-062, TC-IT-CAT-063, TC-IT-CAT-064, TC-IT-CAT-065, TC-IT-CAT-066, TC-IT-CAT-095, TC-IT-CAT-096, TC-IT-CAT-097, TC-IT-CAT-098, TC-IT-CAT-099, TC-IT-CAT-100, TC-IT-CAT-101, TC-IT-CAT-102, TC-IT-CAT-103, TC-IT-CAT-104 |
| IP-CAT-02, IP-CAT-05 | TC-IT-CAT-067, TC-IT-CAT-068, TC-IT-CAT-069 |
| IP-CAT-02, IP-CAT-04, IP-CAT-05 | TC-IT-CAT-070 |
| IP-CAT-02, IP-CAT-03, IP-CAT-04 | TC-IT-CAT-093, TC-IT-CAT-094 |
| IP-CAT-03, IP-CAT-04 | TC-IT-CAT-105, TC-IT-CAT-106, TC-IT-CAT-117 |
| IP-CAT-04 | TC-IT-CAT-107, TC-IT-CAT-108, TC-IT-CAT-109, TC-IT-CAT-110, TC-IT-CAT-111, TC-IT-CAT-112, TC-IT-CAT-113, TC-IT-CAT-114, TC-IT-CAT-115, TC-IT-CAT-116, TC-IT-CAT-118, TC-IT-CAT-119 |
| IP-CAT-03, IP-CAT-06 | TC-IT-CAT-120, TC-IT-CAT-121, TC-IT-CAT-122, TC-IT-CAT-123, TC-IT-CAT-124, TC-IT-CAT-125, TC-IT-CAT-126, TC-IT-CAT-127, TC-IT-CAT-128, TC-IT-CAT-129, TC-IT-CAT-130, TC-IT-CAT-152 |
| IP-CAT-06 | TC-IT-CAT-131, TC-IT-CAT-132, TC-IT-CAT-133, TC-IT-CAT-134, TC-IT-CAT-135, TC-IT-CAT-136, TC-IT-CAT-137, TC-IT-CAT-138, TC-IT-CAT-139, TC-IT-CAT-140, TC-IT-CAT-141, TC-IT-CAT-142, TC-IT-CAT-143, TC-IT-CAT-144, TC-IT-CAT-145, TC-IT-CAT-146, TC-IT-CAT-147, TC-IT-CAT-148, TC-IT-CAT-149, TC-IT-CAT-150, TC-IT-CAT-151, TC-IT-CAT-153, TC-IT-CAT-154, TC-IT-CAT-155, TC-IT-CAT-156, TC-IT-CAT-157, TC-IT-CAT-158, TC-IT-CAT-159, TC-IT-CAT-160, TC-IT-CAT-161, TC-IT-CAT-162, TC-IT-CAT-163, TC-IT-CAT-164, TC-IT-CAT-165, TC-IT-CAT-166, TC-IT-CAT-167, TC-IT-CAT-168, TC-IT-CAT-169, TC-IT-CAT-170, TC-IT-CAT-171, TC-IT-CAT-172, TC-IT-CAT-173, TC-IT-CAT-174, TC-IT-CAT-175, TC-IT-CAT-176, TC-IT-CAT-177, TC-IT-CAT-178, TC-IT-CAT-179, TC-IT-CAT-180, TC-IT-CAT-181 |

## TXN

| Mã IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận / kết quả | Rủi ro và nội dung kiểm tra |
|---|---|---|---|---|
| IP-TXN-01 | TransactionController / FormRequest → TransactionService → Transaction / DB | account_id,category_id,transaction_type,amount,transaction_date,destination_account_id và các trường tùy chọn theo FormRequest | transaction hoặc 422/409 | Validation, CRUD, field cấm |
| IP-TXN-02 | TransactionService → AccountBalanceService / Account / CategoryAvailabilityService | user_id, nguồn/đích, category, type, amount, timeline | validation, balance/timeline hợp lệ hoặc conflict | Không âm, đúng chủ/loại, transfer hai nguồn |
| IP-TXN-03 | TransactionService ↔ RecurringOccurrence / SavingGoal-linked transaction | transaction_id, occurrence_id, saving_goal_id,status | trạng thái giao dịch/kỳ hoặc conflict | Hủy confirm, bảo vệ giao dịch hoàn thành goal |
| IP-TXN-04 | Sanctum / IndexTransactionRequest → TransactionController → DB / Resource | token, id, filters, dates, sort,page | transaction/list/pagination hoặc 401/404/422 | Không rò dữ liệu, lọc source/destination |
| IP-TXN-05 | TransactionService → FinancialLockService → PostgreSQL | user_id, account IDs, transaction mutation | commit/rollback, conflict | Race, rollback, retry |
| IP-TXN-06 | TransactionController → GoalBalanceService | user_id, current/reserved balance | reservation_warnings, available/shortfall qua API liên quan | Không tự release, cảnh báo thiếu reserve |

### Ánh xạ TC → IP

| Mã IP (nhóm) | Mã TC |
|---|---|
| IP-TXN-01, IP-TXN-02 | TC-IT-TXN-001, TC-IT-TXN-002, TC-IT-TXN-003, TC-IT-TXN-004, TC-IT-TXN-005, TC-IT-TXN-006, TC-IT-TXN-007, TC-IT-TXN-008, TC-IT-TXN-009, TC-IT-TXN-010, TC-IT-TXN-011, TC-IT-TXN-012, TC-IT-TXN-013, TC-IT-TXN-014, TC-IT-TXN-015, TC-IT-TXN-016, TC-IT-TXN-017, TC-IT-TXN-018, TC-IT-TXN-019, TC-IT-TXN-020, TC-IT-TXN-021, TC-IT-TXN-022, TC-IT-TXN-023, TC-IT-TXN-024, TC-IT-TXN-025, TC-IT-TXN-026, TC-IT-TXN-027, TC-IT-TXN-028, TC-IT-TXN-029, TC-IT-TXN-030, TC-IT-TXN-031, TC-IT-TXN-032, TC-IT-TXN-033, TC-IT-TXN-034, TC-IT-TXN-035, TC-IT-TXN-036, TC-IT-TXN-037, TC-IT-TXN-038, TC-IT-TXN-039, TC-IT-TXN-040, TC-IT-TXN-041, TC-IT-TXN-042, TC-IT-TXN-043, TC-IT-TXN-044, TC-IT-TXN-045, TC-IT-TXN-046, TC-IT-TXN-047, TC-IT-TXN-048, TC-IT-TXN-049, TC-IT-TXN-050, TC-IT-TXN-051, TC-IT-TXN-052, TC-IT-TXN-053, TC-IT-TXN-054, TC-IT-TXN-055, TC-IT-TXN-056, TC-IT-TXN-058, TC-IT-TXN-059, TC-IT-TXN-060, TC-IT-TXN-082, TC-IT-TXN-083, TC-IT-TXN-084, TC-IT-TXN-085, TC-IT-TXN-086, TC-IT-TXN-087, TC-IT-TXN-088, TC-IT-TXN-089, TC-IT-TXN-090, TC-IT-TXN-091, TC-IT-TXN-092, TC-IT-TXN-093, TC-IT-TXN-094, TC-IT-TXN-095, TC-IT-TXN-096, TC-IT-TXN-097, TC-IT-TXN-098, TC-IT-TXN-099, TC-IT-TXN-100, TC-IT-TXN-101, TC-IT-TXN-102, TC-IT-TXN-103, TC-IT-TXN-104, TC-IT-TXN-105, TC-IT-TXN-106, TC-IT-TXN-107, TC-IT-TXN-108, TC-IT-TXN-126, TC-IT-TXN-127, TC-IT-TXN-128, TC-IT-TXN-129, TC-IT-TXN-130, TC-IT-TXN-131, TC-IT-TXN-132, TC-IT-TXN-133, TC-IT-TXN-134, TC-IT-TXN-135, TC-IT-TXN-136, TC-IT-TXN-137, TC-IT-TXN-138, TC-IT-TXN-139, TC-IT-TXN-140, TC-IT-TXN-141, TC-IT-TXN-204, TC-IT-TXN-205, TC-IT-TXN-206, TC-IT-TXN-207, TC-IT-TXN-209, TC-IT-TXN-210, TC-IT-TXN-211, TC-IT-TXN-212, TC-IT-TXN-213, TC-IT-TXN-215 |
| IP-TXN-01, IP-TXN-02, IP-TXN-03 | TC-IT-TXN-057, TC-IT-TXN-110, TC-IT-TXN-111, TC-IT-TXN-208, TC-IT-TXN-214 |
| IP-TXN-02 | TC-IT-TXN-061, TC-IT-TXN-062, TC-IT-TXN-063, TC-IT-TXN-064, TC-IT-TXN-065, TC-IT-TXN-066, TC-IT-TXN-067, TC-IT-TXN-068, TC-IT-TXN-069, TC-IT-TXN-070, TC-IT-TXN-071, TC-IT-TXN-072, TC-IT-TXN-073, TC-IT-TXN-074, TC-IT-TXN-075, TC-IT-TXN-076, TC-IT-TXN-077, TC-IT-TXN-078, TC-IT-TXN-079, TC-IT-TXN-080, TC-IT-TXN-081, TC-IT-TXN-109, TC-IT-TXN-112, TC-IT-TXN-113, TC-IT-TXN-114, TC-IT-TXN-115, TC-IT-TXN-116, TC-IT-TXN-117, TC-IT-TXN-118, TC-IT-TXN-119, TC-IT-TXN-120, TC-IT-TXN-121, TC-IT-TXN-122, TC-IT-TXN-123, TC-IT-TXN-124, TC-IT-TXN-125 |
| IP-TXN-04 | TC-IT-TXN-142, TC-IT-TXN-143, TC-IT-TXN-144, TC-IT-TXN-147, TC-IT-TXN-148, TC-IT-TXN-149, TC-IT-TXN-150, TC-IT-TXN-151, TC-IT-TXN-152, TC-IT-TXN-153, TC-IT-TXN-154, TC-IT-TXN-155, TC-IT-TXN-156, TC-IT-TXN-157, TC-IT-TXN-158, TC-IT-TXN-159, TC-IT-TXN-160, TC-IT-TXN-161, TC-IT-TXN-162, TC-IT-TXN-163, TC-IT-TXN-164, TC-IT-TXN-165, TC-IT-TXN-166, TC-IT-TXN-167, TC-IT-TXN-168, TC-IT-TXN-169, TC-IT-TXN-170, TC-IT-TXN-171, TC-IT-TXN-172, TC-IT-TXN-173, TC-IT-TXN-174, TC-IT-TXN-175, TC-IT-TXN-176, TC-IT-TXN-177, TC-IT-TXN-178, TC-IT-TXN-179, TC-IT-TXN-180, TC-IT-TXN-181, TC-IT-TXN-182, TC-IT-TXN-183, TC-IT-TXN-184, TC-IT-TXN-185, TC-IT-TXN-186, TC-IT-TXN-187, TC-IT-TXN-188, TC-IT-TXN-189, TC-IT-TXN-190, TC-IT-TXN-191, TC-IT-TXN-192, TC-IT-TXN-193, TC-IT-TXN-194, TC-IT-TXN-195, TC-IT-TXN-196, TC-IT-TXN-197, TC-IT-TXN-198, TC-IT-TXN-199, TC-IT-TXN-200, TC-IT-TXN-201, TC-IT-TXN-202, TC-IT-TXN-203, TC-IT-TXN-216, TC-IT-TXN-217, TC-IT-TXN-218, TC-IT-TXN-222 |
| IP-TXN-01, IP-TXN-02, IP-TXN-04 | TC-IT-TXN-145, TC-IT-TXN-146, TC-IT-TXN-219, TC-IT-TXN-220, TC-IT-TXN-221 |
| IP-TXN-02, IP-TXN-05 | TC-IT-TXN-223, TC-IT-TXN-224, TC-IT-TXN-225, TC-IT-TXN-226, TC-IT-TXN-227, TC-IT-TXN-228, TC-IT-TXN-229, TC-IT-TXN-230, TC-IT-TXN-231, TC-IT-TXN-232, TC-IT-TXN-233, TC-IT-TXN-234, TC-IT-TXN-235, TC-IT-TXN-236, TC-IT-TXN-237, TC-IT-TXN-238 |
| IP-TXN-02, IP-TXN-06 | TC-IT-TXN-239, TC-IT-TXN-240, TC-IT-TXN-241, TC-IT-TXN-242, TC-IT-TXN-243, TC-IT-TXN-244, TC-IT-TXN-245, TC-IT-TXN-246, TC-IT-TXN-247, TC-IT-TXN-248 |

## REC

| Mã IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận / kết quả | Rủi ro và nội dung kiểm tra |
|---|---|---|---|---|
| IP-REC-01 | RecurringScheduleController / FormRequest → RecurringScheduleService → Account / CategoryAvailabilityService / DB | account_id,category_id,name,type,amount,frequency,start/end | schedule hoặc 422/409 | Đúng chủ, loại, trạng thái, dữ liệu lịch |
| IP-REC-02 | RecurringScheduleService / scheduler / manual API → OccurrenceMaterializationService → RecurringOccurrence / DB | schedule_id, revision, cursor, through, snapshot fields | created_count, PENDING snapshots | Chu kỳ, không trùng, không tạo transaction |
| IP-REC-03 | RecurringOccurrenceController → TransactionService → AccountBalanceService / Occurrence / Transaction | occurrence_id, snapshot, overrides amount/account/date/note | occurrence, transaction, balance hoặc 409/422 | Confirm atomic, retry, cancel, rollback |
| IP-REC-04 | RecurringOccurrenceController → RecurringOccurrenceService → DB | occurrence_id,status, skip/reopen | occurrence hoặc 409 | Chuyển trạng thái, không tạo transaction |
| IP-REC-05 | RecurringScheduleService → OccurrenceMaterializationService / RecurrenceCalculator / DB | revision, thay đổi lịch, pause/resume, business date | schedule, snapshot, SUPPRESSED/PENDING | Giữ lịch sử, reconcile, rollback |
| IP-REC-06 | Sanctum / Index requests → Schedule/Occurrence controllers → DB / Resource | token, IDs, filters, dates, sort,page | list/detail/pagination hoặc 401/404/422 | Đúng chủ, display_state, read-only |
| IP-REC-07 | RecurringForecastController → RecurringForecastService → AccountBalanceService / RecurrenceCalculator / DB | user_id, account_id, actual transactions, schedules, occurrences, horizon | events ACTUAL/PROJECTED, projected_balance,warnings | Không đếm đôi, thứ tự, deficit, không ghi DB |
| IP-REC-08 | Internal scheduler controller hoặc các luồng ghi đồng thời → FinancialLockService / PostgreSQL; forecast đọc đồng thời với ghi | scheduler secret, user_id, schedule lock | 401/503 hoặc created_count; commit/rollback | Secret (chỉ TC scheduler), concurrency, idempotence; môi trường test |

### Ánh xạ TC → IP

| Mã IP (nhóm) | Mã TC |
|---|---|
| IP-REC-01 | TC-IT-REC-001, TC-IT-REC-002, TC-IT-REC-003, TC-IT-REC-004, TC-IT-REC-005, TC-IT-REC-011, TC-IT-REC-012, TC-IT-REC-013, TC-IT-REC-014, TC-IT-REC-020, TC-IT-REC-021, TC-IT-REC-022, TC-IT-REC-023, TC-IT-REC-024, TC-IT-REC-025, TC-IT-REC-026, TC-IT-REC-037, TC-IT-REC-038, TC-IT-REC-039, TC-IT-REC-040, TC-IT-REC-041, TC-IT-REC-049, TC-IT-REC-050, TC-IT-REC-051, TC-IT-REC-052, TC-IT-REC-053, TC-IT-REC-054, TC-IT-REC-062, TC-IT-REC-063, TC-IT-REC-064, TC-IT-REC-065, TC-IT-REC-066, TC-IT-REC-067, TC-IT-REC-072, TC-IT-REC-073, TC-IT-REC-074, TC-IT-REC-082, TC-IT-REC-084, TC-IT-REC-085, TC-IT-REC-086, TC-IT-REC-087, TC-IT-REC-091, TC-IT-REC-092, TC-IT-REC-093, TC-IT-REC-094, TC-IT-REC-095, TC-IT-REC-266, TC-IT-REC-504 |
| IP-REC-02 | TC-IT-REC-098, TC-IT-REC-099, TC-IT-REC-100, TC-IT-REC-101, TC-IT-REC-102, TC-IT-REC-103, TC-IT-REC-105, TC-IT-REC-106, TC-IT-REC-107, TC-IT-REC-114, TC-IT-REC-117, TC-IT-REC-123 |
| IP-REC-02, IP-REC-08 | TC-IT-REC-113, TC-IT-REC-121, TC-IT-REC-122, TC-IT-REC-133, TC-IT-REC-138, TC-IT-REC-139 |
| IP-REC-03 | TC-IT-REC-148, TC-IT-REC-151, TC-IT-REC-157, TC-IT-REC-188, TC-IT-REC-189, TC-IT-REC-190, TC-IT-REC-192, TC-IT-REC-194, TC-IT-REC-201, TC-IT-REC-207, TC-IT-REC-208, TC-IT-REC-221, TC-IT-REC-233, TC-IT-REC-251, TC-IT-REC-253, TC-IT-REC-255, TC-IT-REC-260, TC-IT-REC-261, TC-IT-REC-262, TC-IT-REC-263, TC-IT-REC-264, TC-IT-REC-265 |
| IP-REC-03, IP-REC-08 | TC-IT-REC-228, TC-IT-REC-230, TC-IT-REC-239, TC-IT-REC-240 |
| IP-REC-03, IP-REC-04 | TC-IT-REC-270, TC-IT-REC-282 |
| IP-REC-03, IP-REC-04, IP-REC-08 | TC-IT-REC-302 |
| IP-REC-04 | TC-IT-REC-271, TC-IT-REC-278, TC-IT-REC-315, TC-IT-REC-316, TC-IT-REC-317, TC-IT-REC-318, TC-IT-REC-320 |
| IP-REC-05 | TC-IT-REC-331, TC-IT-REC-332, TC-IT-REC-333, TC-IT-REC-344, TC-IT-REC-349, TC-IT-REC-350, TC-IT-REC-351, TC-IT-REC-392, TC-IT-REC-415, TC-IT-REC-416, TC-IT-REC-417, TC-IT-REC-418, TC-IT-REC-419, TC-IT-REC-420, TC-IT-REC-421, TC-IT-REC-422, TC-IT-REC-423, TC-IT-REC-424, TC-IT-REC-425, TC-IT-REC-426, TC-IT-REC-427, TC-IT-REC-428, TC-IT-REC-429, TC-IT-REC-430, TC-IT-REC-440, TC-IT-REC-453, TC-IT-REC-454, TC-IT-REC-455, TC-IT-REC-466, TC-IT-REC-492, TC-IT-REC-495, TC-IT-REC-496, TC-IT-REC-497, TC-IT-REC-498, TC-IT-REC-499, TC-IT-REC-500, TC-IT-REC-501, TC-IT-REC-502, TC-IT-REC-503 |
| IP-REC-01, IP-REC-03 | TC-IT-REC-321 |
| IP-REC-03, IP-REC-05 | TC-IT-REC-334, TC-IT-REC-494 |
| IP-REC-02, IP-REC-05 | TC-IT-REC-448, TC-IT-REC-493 |
| IP-REC-06 | TC-IT-REC-096, TC-IT-REC-097, TC-IT-REC-537, TC-IT-REC-538, TC-IT-REC-539, TC-IT-REC-540, TC-IT-REC-541, TC-IT-REC-542, TC-IT-REC-543, TC-IT-REC-544, TC-IT-REC-545, TC-IT-REC-546, TC-IT-REC-547, TC-IT-REC-548, TC-IT-REC-549, TC-IT-REC-550, TC-IT-REC-551, TC-IT-REC-552, TC-IT-REC-553, TC-IT-REC-557, TC-IT-REC-560, TC-IT-REC-579, TC-IT-REC-593, TC-IT-REC-621, TC-IT-REC-622, TC-IT-REC-623, TC-IT-REC-624, TC-IT-REC-625, TC-IT-REC-626, TC-IT-REC-627, TC-IT-REC-628, TC-IT-REC-629, TC-IT-REC-630, TC-IT-REC-631, TC-IT-REC-632, TC-IT-REC-633, TC-IT-REC-634, TC-IT-REC-635, TC-IT-REC-636, TC-IT-REC-637, TC-IT-REC-646, TC-IT-REC-657, TC-IT-REC-765 |
| IP-REC-01, IP-REC-07 | TC-IT-REC-659, TC-IT-REC-671, TC-IT-REC-672 |
| IP-REC-07 | TC-IT-REC-680, TC-IT-REC-694, TC-IT-REC-699, TC-IT-REC-725, TC-IT-REC-731, TC-IT-REC-751, TC-IT-REC-752, TC-IT-REC-753, TC-IT-REC-754, TC-IT-REC-755, TC-IT-REC-756, TC-IT-REC-760 |
| IP-REC-03, IP-REC-07, IP-REC-08 | TC-IT-REC-761, TC-IT-REC-762, TC-IT-REC-763, TC-IT-REC-764 |
| IP-REC-02, IP-REC-03, IP-REC-07 | TC-IT-REC-696 |
| IP-REC-01, IP-REC-02 | TC-IT-REC-146 |
| IP-REC-01, IP-REC-05 | TC-IT-REC-147 |
| IP-REC-01, IP-REC-02, IP-REC-03 | TC-IT-REC-149, TC-IT-REC-150 |
| IP-REC-02, IP-REC-06 | TC-IT-REC-655, TC-IT-REC-656 |
| IP-REC-02, IP-REC-07 | TC-IT-REC-695, TC-IT-REC-757, TC-IT-REC-758, TC-IT-REC-759 |
| IP-REC-05, IP-REC-08 | TC-IT-REC-407, TC-IT-REC-489 |
| IP-REC-02, IP-REC-05, IP-REC-08 | TC-IT-REC-482 |
| IP-REC-04, IP-REC-06 | TC-IT-REC-274 |
| IP-REC-03, IP-REC-07 | TC-IT-REC-698 |

## BUD

| Mã IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận / kết quả | Rủi ro và nội dung kiểm tra |
|---|---|---|---|---|
| IP-BUD-01 | BudgetController / FormRequest → BudgetService → Budget / DB | name,limit,start/end,threshold,status,user_id | Budget hoặc 422/409/204 | Validation, CRUD, trường cấm, lịch sử |
| IP-BUD-02 | BudgetService → FinancialLockService → PostgreSQL | user_id, budget_id, kỳ, status | commit/rollback hoặc 409 | Chống chồng kỳ, đồng thời |
| IP-BUD-03 | BudgetSummaryService → ActualTransactionReportService → Transaction / Account | user_id, UTC range, COMPLETED EXPENSE | spent_amount, remaining, usage, warning | Biên ngày, future, transfer, confirm, sửa/hủy |
| IP-BUD-04 | BudgetSummaryService → BudgetGoalAllocationSnapshotService → GoalAllocationService / DB | Budget, goal target/deadline/saved, ngày tham chiếu | allocation, historical flag, effective/daily/warnings | Phân bổ, làm tròn, snapshot |
| IP-BUD-05 | BudgetService → BudgetGoalAllocationSnapshotService → DB | user_id, kỳ sửa, snapshot, finalized_at | snapshot cập nhật/chốt lại | Bảo toàn lịch sử và kỳ sửa |
| IP-BUD-06 | Sanctum / IndexBudgetRequest → BudgetController → DB / Resource | token, budget_id, filter, sort,page | list/detail/summary hoặc 401/404/422 | Đúng chủ, phân trang |
| IP-BUD-07 | Budget mutation ↔ Transaction / Account / SavingGoal (đối chiếu liên API) | budget dates, transaction rows, balance,saved_amount | dữ liệu tài chính không đổi | Không làm mất giao dịch hoặc thay đổi số dư |

### Ánh xạ TC → IP

| Mã IP (nhóm) | Mã TC |
|---|---|
| IP-BUD-01 | TC-IT-BUD-001, TC-IT-BUD-002, TC-IT-BUD-003, TC-IT-BUD-004, TC-IT-BUD-005, TC-IT-BUD-006, TC-IT-BUD-007, TC-IT-BUD-008, TC-IT-BUD-009, TC-IT-BUD-010, TC-IT-BUD-011, TC-IT-BUD-012, TC-IT-BUD-013, TC-IT-BUD-014, TC-IT-BUD-015, TC-IT-BUD-016, TC-IT-BUD-017, TC-IT-BUD-018, TC-IT-BUD-019, TC-IT-BUD-020, TC-IT-BUD-021, TC-IT-BUD-022, TC-IT-BUD-023, TC-IT-BUD-024, TC-IT-BUD-025, TC-IT-BUD-026, TC-IT-BUD-035, TC-IT-BUD-039, TC-IT-BUD-040, TC-IT-BUD-041, TC-IT-BUD-042, TC-IT-BUD-044, TC-IT-BUD-045, TC-IT-BUD-046, TC-IT-BUD-047, TC-IT-BUD-049, TC-IT-BUD-050, TC-IT-BUD-051, TC-IT-BUD-052, TC-IT-BUD-053, TC-IT-BUD-054 |
| IP-BUD-01, IP-BUD-02 | TC-IT-BUD-027, TC-IT-BUD-028, TC-IT-BUD-029, TC-IT-BUD-030, TC-IT-BUD-031, TC-IT-BUD-032, TC-IT-BUD-033, TC-IT-BUD-034, TC-IT-BUD-043, TC-IT-BUD-107, TC-IT-BUD-108 |
| IP-BUD-01, IP-BUD-03 | TC-IT-BUD-036, TC-IT-BUD-037, TC-IT-BUD-038 |
| IP-BUD-01, IP-BUD-03, IP-BUD-07 | TC-IT-BUD-048 |
| IP-BUD-01, IP-BUD-06 | TC-IT-BUD-055, TC-IT-BUD-056, TC-IT-BUD-057, TC-IT-BUD-058, TC-IT-BUD-059, TC-IT-BUD-060, TC-IT-BUD-061 |
| IP-BUD-03 | TC-IT-BUD-062, TC-IT-BUD-063, TC-IT-BUD-064, TC-IT-BUD-065, TC-IT-BUD-066, TC-IT-BUD-067, TC-IT-BUD-068, TC-IT-BUD-069, TC-IT-BUD-070, TC-IT-BUD-071, TC-IT-BUD-072, TC-IT-BUD-073, TC-IT-BUD-074, TC-IT-BUD-075, TC-IT-BUD-106 |
| IP-BUD-03, IP-BUD-04 | TC-IT-BUD-091 |
| IP-BUD-04 | TC-IT-BUD-076, TC-IT-BUD-077, TC-IT-BUD-078, TC-IT-BUD-079, TC-IT-BUD-080, TC-IT-BUD-081, TC-IT-BUD-082, TC-IT-BUD-083, TC-IT-BUD-084, TC-IT-BUD-085, TC-IT-BUD-092 |
| IP-BUD-04, IP-BUD-05 | TC-IT-BUD-086, TC-IT-BUD-087, TC-IT-BUD-088, TC-IT-BUD-089, TC-IT-BUD-090 |
| IP-BUD-06 | TC-IT-BUD-093, TC-IT-BUD-094, TC-IT-BUD-095, TC-IT-BUD-096, TC-IT-BUD-097, TC-IT-BUD-098, TC-IT-BUD-099, TC-IT-BUD-100, TC-IT-BUD-101, TC-IT-BUD-102, TC-IT-BUD-103, TC-IT-BUD-104, TC-IT-BUD-105 |
| IP-BUD-01, IP-BUD-04, IP-BUD-05 | TC-IT-BUD-109, TC-IT-BUD-110, TC-IT-BUD-111 |
| IP-BUD-01, IP-BUD-07 | TC-IT-BUD-112 |

## SAV

| Mã IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận / kết quả | Rủi ro và nội dung kiểm tra |
|---|---|---|---|---|
| IP-SAV-01 | SavingGoalController / FormRequest → SavingGoalService → SavingGoal / DB | user_id từ xác thực, goal_id, name, target_amount, start_date, deadline, description; payload contribution/release/completion tại biên validation | goal hoặc lỗi validation/conflict; không ghi dữ liệu khi từ chối | CRUD, trường cấm, ngày hợp lệ, target không thấp hơn saved; validation có thể dừng trước service |
| IP-SAV-02 | SavingGoalService → GoalBalanceService → GoalContribution / DB | goal_id, account_id, amount, contribution_date, note, contribution_id, entry_type, source_contribution_id | saved_amount, remainingForContribution, CONTRIBUTION/RELEASE hoặc lỗi | Giới hạn đóng góp/giải phóng, đúng chủ và trạng thái, giữ lịch sử, hiệu lực ngay kể cả ngày tương lai; hủy giải phóng đúng nguồn |
| IP-SAV-03 | GoalBalanceService → AccountBalanceService / Account / Transaction / GoalContribution (SAV–ACC) | account_id, current_balance, các khoản đóng góp và giải phóng | reserved_balance, available_balance, reservation_shortfall | Tổng reserve nhiều goal, không đổi current khi góp/release, chi thực tế không tự mất reserve |
| IP-SAV-04 | SavingGoalService → TransactionService → Account / CategoryAvailabilityService / Transaction / DB (SAV–TXN–CAT); đối chiếu API giao dịch | user_id, goal_id, expenses gồm account_id, category_id, amount, transaction_date, note; saving_goal_id, transaction_type=EXPENSE | transactions, trạng thái COMPLETED, release, hoặc lỗi; retry trả giao dịch cũ | Đủ tiền, tổng chi từng nguồn, đúng chủ/loại danh mục, hiệu lực giao dịch tương lai, không tạo trùng; TXN-056 tham chiếu bảo vệ giao dịch hoàn thành |
| IP-SAV-05 | SavingGoalController → GoalPlanningService → GoalBalanceService; đồng hồ/múi giờ nghiệp vụ | target_amount, saved_amount, status, start_date, deadline, business date | remaining_amount, progress_percentage, target_reached, số ngày, mức tiết kiệm/ngày, planning_status | Chính xác decimal, ngày bao gồm hai đầu, ngày bắt đầu tương lai, deadline null/quá hạn, trạng thái kết thúc |
| IP-SAV-06 | GoalPlanningService → GoalAllocationService / BudgetSummaryService → Budget / DB; GoalAllocationService → GoalBalanceService (SAV–BUD) | goal, budget, asOf, start/deadline, remaining, limit, spent, tổng phân bổ | allocation_amount, budget_allocations, feasibility, planning_status, forecast basis | Giao kỳ, ưu tiên NOT_FEASIBLE/AT_RISK, bằng biên, không cam kết dòng tiền khi thiếu dữ liệu; BUD-083–086 tham chiếu phân bổ |
| IP-SAV-07 | Sanctum / IndexSavingGoalRequest → SavingGoalController → DB / Resource | token, user_id, goal_id, filter, sort, page, per_page | list/detail/history/pagination hoặc 401/404/422 | Cách ly chủ, thứ tự ngày/ID, phân trang, token thu hồi |
| IP-SAV-08 | SavingGoalService → FinancialLockService → PostgreSQL transaction | user_id, account IDs, goal_id, contribution_id, các thao tác ghi đồng thời | commit/rollback, conflict, bản ghi duy nhất | Race, idempotence, rollback sau ghi thực; cần kết nối độc lập và fault injection phù hợp |
| IP-SAV-09 | SavingGoalService → BudgetGoalAllocationSnapshotService → DB | user_id, trạng thái goal, thay đổi target/deadline/contribution/release, kỳ ngân sách | snapshot chốt/cập nhật, phân bổ tương lai | Bảo toàn lịch sử, loại phân bổ tương lai khi kết thúc; TC-049 chỉ ánh xạ mục tiêu thiết kế, chưa audit assertion snapshot |

### Ánh xạ TC → IP

| Mã IP (nhóm) | Mã TC |
|---|---|
| IP-SAV-01, IP-SAV-05 | TC-IT-SAV-001, TC-IT-SAV-002, TC-IT-SAV-004 |
| IP-SAV-05 | TC-IT-SAV-003, TC-IT-SAV-005, TC-IT-SAV-006 |
| IP-SAV-02, IP-SAV-03 | TC-IT-SAV-007, TC-IT-SAV-008, TC-IT-SAV-009, TC-IT-SAV-010, TC-IT-SAV-011, TC-IT-SAV-012, TC-IT-SAV-062 |
| IP-SAV-02, IP-SAV-03, IP-SAV-08 | TC-IT-SAV-013, TC-IT-SAV-014 |
| IP-SAV-03, IP-SAV-04 | TC-IT-SAV-015 |
| IP-SAV-02, IP-SAV-03 | TC-IT-SAV-016, TC-IT-SAV-017, TC-IT-SAV-020, TC-IT-SAV-021, TC-IT-SAV-022, TC-IT-SAV-055, TC-IT-SAV-056, TC-IT-SAV-057, TC-IT-SAV-058 |
| IP-SAV-02, IP-SAV-08 | TC-IT-SAV-018 |
| IP-SAV-01 | TC-IT-SAV-019, TC-IT-SAV-063, TC-IT-SAV-064, TC-IT-SAV-065, TC-IT-SAV-066, TC-IT-SAV-067, TC-IT-SAV-068, TC-IT-SAV-069, TC-IT-SAV-070, TC-IT-SAV-071, TC-IT-SAV-072, TC-IT-SAV-073, TC-IT-SAV-074, TC-IT-SAV-075, TC-IT-SAV-076, TC-IT-SAV-077, TC-IT-SAV-078, TC-IT-SAV-079, TC-IT-SAV-080, TC-IT-SAV-081, TC-IT-SAV-082, TC-IT-SAV-083, TC-IT-SAV-084, TC-IT-SAV-087, TC-IT-SAV-088, TC-IT-SAV-089, TC-IT-SAV-090, TC-IT-SAV-091, TC-IT-SAV-092, TC-IT-SAV-093, TC-IT-SAV-096, TC-IT-SAV-097, TC-IT-SAV-098, TC-IT-SAV-099, TC-IT-SAV-100, TC-IT-SAV-101, TC-IT-SAV-102, TC-IT-SAV-103, TC-IT-SAV-104, TC-IT-SAV-106, TC-IT-SAV-107, TC-IT-SAV-112, TC-IT-SAV-113, TC-IT-SAV-114, TC-IT-SAV-115, TC-IT-SAV-116, TC-IT-SAV-117, TC-IT-SAV-118, TC-IT-SAV-126, TC-IT-SAV-127, TC-IT-SAV-128, TC-IT-SAV-129, TC-IT-SAV-130, TC-IT-SAV-131, TC-IT-SAV-132 |
| IP-SAV-07 | TC-IT-SAV-023, TC-IT-SAV-050, TC-IT-SAV-051, TC-IT-SAV-052, TC-IT-SAV-053, TC-IT-SAV-054, TC-IT-SAV-059, TC-IT-SAV-060, TC-IT-SAV-061, TC-IT-SAV-119, TC-IT-SAV-120, TC-IT-SAV-121, TC-IT-SAV-122, TC-IT-SAV-123, TC-IT-SAV-124, TC-IT-SAV-125 |
| IP-SAV-04 | TC-IT-SAV-024, TC-IT-SAV-028, TC-IT-SAV-029, TC-IT-SAV-034, TC-IT-SAV-105, TC-IT-SAV-108, TC-IT-SAV-109, TC-IT-SAV-110, TC-IT-SAV-111 |
| IP-SAV-03, IP-SAV-04, IP-SAV-05 | TC-IT-SAV-025 |
| IP-SAV-03, IP-SAV-04 | TC-IT-SAV-026, TC-IT-SAV-027, TC-IT-SAV-033 |
| IP-SAV-04, IP-SAV-08 | TC-IT-SAV-030, TC-IT-SAV-031, TC-IT-SAV-032 |
| IP-SAV-02, IP-SAV-03, IP-SAV-05 | TC-IT-SAV-035 |
| IP-SAV-01, IP-SAV-02 | TC-IT-SAV-036, TC-IT-SAV-039, TC-IT-SAV-040, TC-IT-SAV-041 |
| IP-SAV-01, IP-SAV-05 | TC-IT-SAV-037, TC-IT-SAV-038 |
| IP-SAV-01, IP-SAV-05, IP-SAV-06 | TC-IT-SAV-042, TC-IT-SAV-048 |
| IP-SAV-05, IP-SAV-06 | TC-IT-SAV-043, TC-IT-SAV-044, TC-IT-SAV-045, TC-IT-SAV-046, TC-IT-SAV-047 |
| IP-SAV-04, IP-SAV-06, IP-SAV-09 | TC-IT-SAV-049 |
| IP-SAV-01, IP-SAV-02 | TC-IT-SAV-085, TC-IT-SAV-086, TC-IT-SAV-094, TC-IT-SAV-095 |

Đối soát danh sách: 132/132 mã IT SAV có ánh xạ, không thiếu, không trùng dòng phân nhóm, không có mã ngoài danh sách. Ánh xạ theo dữ liệu/thao tác/expected thiết kế, không khẳng định mọi service được gọi hoặc mọi assertion đã có. Các ca từ chối tại validation chỉ kiểm tra biên; IP-SAV-04 gồm cả từ chối trước khi tạo transaction. IP-SAV-09 cần audit riêng oracle snapshot. Không thay đổi mã, expected hoặc trạng thái NOT RUN.

## Quy tắc duy trì

TC-IT mới phải xác định IP liên quan, input/output tại biên và expected về giao tiếp, nhất quán hoặc lỗi. Không bắt buộc một TC kiểm tra mọi khía cạnh. UT không bắt buộc IP. Không đổi mã TC, expected hoặc kết quả thực thi khi bổ sung ánh xạ. RPT/AI bổ sung khi thiết kế tương ứng. Các ánh xạ nhiều IP cần xác nhận khi audit assertion; không coi số IP có TC là tỷ lệ coverage thực thi.

## Rà soát ánh xạ — vòng 1

Đối chiếu tự động toàn bộ 1.005 mã IT của sáu nhóm: không thiếu, không trùng, không có mã ngoài danh sách. Rà soát ngữ nghĩa có trọng điểm: CAT-003 là thao tác ngừng danh mục (IP-CAT-02), không phải provisioning; BUD-066 chỉ có oracle spent=0 (IP-BUD-03), không chứng minh phân bổ goal; BUD-107/108 kiểm tra cả thao tác ghi và khóa chống chồng kỳ (IP-BUD-01/02). REC-731 kiểm tra forecast và đối chiếu giao dịch thực tế; không coi đó là kiểm chứng toàn bộ TransactionService. Chuẩn hóa tên trường API và đường dẫn routes. Kết quả này là kiểm tra thiết kế và mẫu ngữ nghĩa, chưa phải audit toàn bộ assertion hoặc xác nhận coverage thực thi. Không thay đổi trạng thái TC.

## Rà soát assertion — vòng 2 (mẫu trọng điểm)

Phân loại bằng chứng: trực tiếp = assertion quan sát response hoặc dữ liệu thực tại biên; gián tiếp = suy ra từ dữ liệu khác hoặc công thức test; chưa xác nhận = chưa tìm được liên kết TC–method chính xác hoặc chưa đọc đủ assertion. Đây là rà soát tĩnh script, không thay thế kết quả CI. Không tự chuyển trạng thái TC.

| Nhóm / IP | Script và nhánh | Assertion quan sát được | Giới hạn |
|---|---|---|---|
| AUT / IP-AUT-01 | [AuthCoreCasesTest](https://github.com/mpiceus/finmate/blob/testing/backend/backend/tests/Feature/AuthCoreCasesTest.php) | TC-002/003/005/006/007/009: HTTP 422, lỗi theo field, đối chiếu counts trước/sau | Trực tiếp với validation và số lượng bản ghi; không chứng minh mọi thuộc tính DB bất biến; FAIL vẫn giữ nguyên |
| ACC / IP-ACC-04/06 | [AccountReservationCasesTest](https://github.com/mpiceus/finmate/blob/testing/backend-acc/backend/tests/Feature/AccountReservationCasesTest.php) | Kiểm tra contribution rows, initial_balance, API reservations: reserved 800, available -300, shortfall 300 | Trực tiếp tại DB/API; chưa xác nhận toàn bộ TC-104/105/155 theo từng nhánh oracle |
| CAT / IP-CAT-02/03/06 | [CategoryApiTest](https://github.com/mpiceus/finmate/blob/testing/backend-cat/backend/tests/Feature/CategoryApiTest.php) | HTTP create/list/tree/detail, parent ID, children, availability, lỗi parent/type, DB owner | Có bằng chứng assertion theo chức năng; chưa gán method legacy cho mã TC cụ thể |
| TXN / IP-TXN-01/02/04 | [TransactionApiTest](https://github.com/mpiceus/finmate/blob/testing/backend-txn/backend/tests/Feature/TransactionApiTest.php) | HTTP create/detail/list, pagination, 409, DB count, balance API, future và transfer | Có bằng chứng assertion theo chức năng; chưa gán method legacy cho mã TC cụ thể |
| REC / IP-REC-02/03/04/05/07/08 | [RecurringConcurrencyTest](https://github.com/mpiceus/finmate/blob/testing/backend-rec/backend/tests/Feature/RecurringConcurrencyTest.php) | PostgreSQL, worker success, ngày kỳ duy nhất, status, transaction count, balance service, projected_balance | Trực tiếp với các oracle nêu trên; chưa audit từng dataset và kết quả CI |
| BUD / IP-BUD-01/03/07 | [BudgetSecurityCasesTest](https://github.com/mpiceus/finmate/blob/testing/backend-budget/backend/tests/Feature/BudgetSecurityCasesTest.php) TC-048 | INACTIVE, transaction attributes không đổi, summary spent 2 triệu; bcsub initial_balance - expense sum = 8 triệu | Trực tiếp với status, transaction, summary; gián tiếp với số dư nguồn; chưa gọi API account trong TC này |
| BUD / IP-BUD-01/02 | [BudgetConcurrencyCasesTest](https://github.com/mpiceus/finmate/blob/testing/backend-budget/backend/tests/Feature/BudgetConcurrencyCasesTest.php) | PostgreSQL test DB, worker success, HTTP statuses, ACTIVE count, kỳ không chồng | Trực tiếp với kết quả ghi đồng thời; không suy ra toàn bộ cơ chế khóa nội bộ |

Các nhánh testing/backend-cat và testing/backend-txn tại thư mục Feature hiện chỉ có các suite legacy tương ứng, chưa thấy suite chuyên biệt mang mã TC như ACC/BUD. Cần kiểm tra các thư mục test khác và lịch sử/RTM trước khi kết luận thiếu script. Chưa audit hết 1.005 TC; không công bố tỷ lệ coverage assertion. Ưu tiên xác minh mapping legacy và TC FAIL/P1 tiếp theo. Không bổ sung TC hoặc sửa script trong vòng rà soát này.

## Rà soát assertion — vòng 3

Đối chiếu đầy đủ 10 dataset của RecurringConcurrencyTest.php với TC và bảng kết quả REC. IP-REC-08 bao gồm kiểm tra nhất quán đồng thời, không đồng nghĩa kiểm tra scheduler secret hoặc chứng minh khóa nội bộ.

| TC-IT-REC | IP | Oracle thực tế trong script | Kết quả đã ghi | Giới hạn |
|---|---|---|---|---|
| 121, 122 | 02, 08 | Hai session khác PID, HTTP 200/200, đúng hai ngày, không transaction COMPLETED | PASS | Không kiểm tra mọi trường snapshot |
| 239 | 03, 08 | 200/201, một transaction COMPLETED, cùng ID, balance service | PASS | Balance expected suy từ amount DB, không assert riêng amount 100000 |
| 240 | 03, 08 | 201/409, một transaction COMPLETED, balance service | PASS | Không assert riêng amount thuộc 100000/200000 |
| 302 | 03, 04, 08 | 200/409 hoặc 201/409, trạng thái SKIPPED/CONFIRMED, count 0/1, balance | PASS | Không kiểm tra mọi field |
| 482 | 02, 05, 08 | PAUSED, không PENDING tương lai, ngày duy nhất, không transaction COMPLETED | PASS | Không assert mọi trạng thái lịch sử |
| 761, 762, 763, 764 | 03, 07, 08 | Barrier đọc/ghi, projected_balance lần lượt 900000/1100000/900000/900000, events count <= 1 | FAIL — DEF-REC-001 | Không assert đúng một event hay toàn bộ event fields; không suy ra mutation oracle đầy đủ |

CAT/TXN: đã kiểm tra thư mục tests, Feature và Unit trên hai nhánh testing/backend-cat và testing/backend-txn. Không thấy suite chuyên biệt mang mã TC ngoài các suite legacy đã nêu; bảng TC chính thức không có dòng chứa mã CAT/TXN cùng PASS/FAIL/BLOCKED. Chưa đủ căn cứ xác nhận thực thi theo từng mã; không tự gán PASS hoặc kết luận không có kiểm thử. Cần đối chiếu RTM và lịch sử CI riêng. Không thay đổi kết quả thực thi.

## Rà soát bằng chứng — vòng 4

CAT: RTM có 70 dòng chứa mã IT, không có kết quả PASS/FAIL trên các dòng đó. TXN: RTM có 137 dòng chứa mã IT, các dòng mẫu ghi Chưa thực thi; không có PASS/FAIL trên các dòng đó. GitHub Actions API trả total_count=0 cho từng nhánh testing/backend-cat và testing/backend-txn tại thời điểm rà soát. Điều này không phủ nhận suite legacy có thể đã chạy trên nhánh khác; chưa có bằng chứng ánh xạ kết quả theo từng TC chính thức. 181 CAT và 248 TXN là số mã thiết kế, không phải số đã thực thi. Giữ nguyên IP ở mức thiết kế; không tự gán PASS. Phạm vi vòng này chỉ đối chiếu tài liệu và lịch sử nhánh, không chạy test hoặc sửa sản phẩm.

## Đối soát chức năng → IP — phạm vi sáu nhóm

Căn cứ danh sách chức năng 02-function-list.md và routes API nhánh feature. Ánh xạ cấp thiết kế, không xác nhận từng assertion. Mỗi mã F dưới đây có ít nhất một IP; các IP bổ trợ có thể được kiểm tra qua luồng liên API. Không chỉnh sửa SAV, RPT, AI đang do phiên khác phụ trách.

| Chức năng | IP tương ứng |
|---|---|
| F-AUT-01 | IP-AUT-01 |
| F-AUT-02 | IP-AUT-03 |
| F-AUT-05 | IP-AUT-02 |
| F-AUT-06 | IP-AUT-03 |
| F-AUT-09 | IP-AUT-04 |
| F-AUT-10 | IP-AUT-04 |
| F-AUT-11 | IP-AUT-04 |
| F-AUT-12 | IP-AUT-05 |
| F-ACC-01 | IP-ACC-01 |
| F-ACC-02 | IP-ACC-02, IP-ACC-03 |
| F-ACC-03 | IP-ACC-03, IP-ACC-05 |
| F-ACC-04 | IP-ACC-03, IP-ACC-05 |
| F-ACC-05 | IP-ACC-03 |
| F-ACC-06 | IP-ACC-02, IP-ACC-03, IP-ACC-04 |
| F-ACC-07 | IP-ACC-02, IP-ACC-04 |
| F-ACC-08 | IP-ACC-02, IP-ACC-04 |
| F-CAT-01 | IP-CAT-01 |
| F-CAT-02 | IP-CAT-02, IP-CAT-03, IP-CAT-05 |
| F-CAT-03 | IP-CAT-02, IP-CAT-03, IP-CAT-05 |
| F-CAT-04 | IP-CAT-02, IP-CAT-03, IP-CAT-04, IP-CAT-05 |
| F-CAT-05 | IP-CAT-02, IP-CAT-03, IP-CAT-04 |
| F-CAT-06 | IP-CAT-03, IP-CAT-06 |
| F-CAT-07 | IP-CAT-03, IP-CAT-06 |
| F-TXN-01 | IP-TXN-01, IP-TXN-02, IP-TXN-05, IP-TXN-06 |
| F-TXN-02 | IP-TXN-01, IP-TXN-02, IP-TXN-05, IP-TXN-06 |
| F-TXN-03 | IP-TXN-01, IP-TXN-02, IP-TXN-05, IP-TXN-06 |
| F-TXN-04 | IP-TXN-02 |
| F-TXN-05 | IP-TXN-01 |
| F-TXN-10 | IP-TXN-01, IP-TXN-02, IP-TXN-03, IP-TXN-05, IP-TXN-06 |
| F-TXN-11 | IP-TXN-04 |
| F-TXN-12 | IP-TXN-04 |
| F-TXN-13 | IP-TXN-04 |
| F-TXN-14 | IP-TXN-04 |
| F-TXN-15 | IP-TXN-01, IP-TXN-02 |
| F-TXN-16 | IP-TXN-02 |
| F-TXN-17 | IP-TXN-01, IP-TXN-02, IP-TXN-03, IP-TXN-05 |
| F-REC-01 | IP-REC-01, IP-REC-02 |
| F-REC-02 | IP-REC-02, IP-REC-08 |
| F-REC-03 | IP-REC-03, IP-REC-08 |
| F-REC-04 | IP-REC-04, IP-REC-08 |
| F-REC-05 | IP-REC-04 |
| F-REC-06 | IP-REC-01, IP-REC-05 |
| F-REC-07 | IP-REC-05, IP-REC-08 |
| F-REC-08 | IP-REC-05 |
| F-REC-09 | IP-REC-06 |
| F-REC-10 | IP-REC-06 |
| F-REC-11 | IP-REC-02, IP-REC-06 |
| F-REC-12 | IP-REC-07, IP-REC-08 |
| F-REC-13 | IP-REC-07 |
| F-BUD-01 | IP-BUD-01, IP-BUD-02 |
| F-BUD-06 | IP-BUD-03 |
| F-BUD-07 | IP-BUD-03, IP-BUD-04, IP-BUD-06 |
| F-BUD-08 | IP-BUD-03, IP-BUD-04, IP-BUD-06 |
| F-BUD-09 | IP-BUD-03 |
| F-BUD-10 | IP-BUD-01, IP-BUD-02, IP-BUD-05, IP-BUD-07 |
| F-BUD-11 | IP-BUD-01, IP-BUD-05, IP-BUD-07 |
| F-BUD-12 | IP-BUD-03, IP-BUD-04 |
| F-BUD-13 | IP-BUD-03, IP-BUD-04 |
| F-BUD-14 | IP-BUD-03, IP-BUD-04 |

Loại trừ: F-AUT-03/04/07/08 (Facebook/Apple chưa triển khai); F-ACC-09/10 (kết nối/đồng bộ ngân hàng chưa triển khai); F-TXN-18/19/20 (đồng bộ ngân hàng chưa triển khai); F-BUD-02 (ngân sách theo danh mục chưa triển khai). F-TXN-06–09 (AI) chuyển phiên phụ trách, không phải ngoài phạm vi sản phẩm. SAV/RPT không đánh giá trong vòng này. Tổng 59 chức năng / 38 IP. Lưu ý IP-REC-06 tra cứu kỳ có thể kích hoạt materialization, không mặc định read-only DB; IP-REC-02 là điểm liên quan. Cần xác minh oracle tương ứng trước khi tuyên bố bao phủ thực thi.

## RPT — Báo cáo và thống kê

Căn cứ [11-rpt-test-cases.md](11-rpt-test-cases.md), ReportController, ReportService, ShowReportRequest trên feature. Phạm vi API/backend; không xác nhận UI hoặc kết quả thực thi.

| Mã IP | Thành phần phối hợp | Dữ liệu gửi | Dữ liệu nhận | Rủi ro/kiểm tra |
|---|---|---|---|---|
| IP-RPT-01 | Sanctum / ShowReportRequest → ReportController → ReportService | token, user_id xác thực, date_from, date_to, group_by, type | validated filters; JSON success/data/message hoặc 401/422 | Quyền, validation, mặc định, cách ly user |
| IP-RPT-02 | ReportService → ActualTransactionReportService → Transaction / Account DB | user_id, from, to, actual_to, timezone, transaction_type, amount, transaction_date | total_income, total_expense, net_cash_flow, time_series, future_dated_transactions | Biên UTC, decimal, không đếm transfer/cancelled/future vào thu chi, zero-fill |
| IP-RPT-03 | ReportService → ActualTransactionReportService / Category DB | category_id, parent_category_id, category_type, amount | hierarchy, direct_amount, aggregate_amount, percentage, uncategorized | Không đếm đôi, cây nhiều cấp, tỷ trọng |
| IP-RPT-04 | ReportService → GoalBalanceService / Account DB và actual transactions | account_id, status, amount, source/destination, reservation summaries | current_balance, reserved_balance, available_balance, reservation_shortfall, transfer_in/out | Snapshot độc lập kỳ, ACTIVE overview, lịch sử INACTIVE |
| IP-RPT-05 | ReportService → BudgetSummaryService / Budget DB | user_id, kỳ giao nhau, budget, ngày nghiệp vụ | budgets[].summary, planning_warnings | Kỳ giao nhau, summary toàn kỳ, cảnh báo ngưỡng (nghi vấn IT-005) |
| IP-RPT-06 | ReportService → GoalPlanningService / GoalBalanceService / SavingGoal / goal_contributions | goal_id, target_amount, deadline, contribution_date, entry_type, amount, group_by | planning_status, saved_amount, progress_time_series[].actual_saved, warnings | Snapshot khác chuỗi lịch sử, release, completed, future contribution |
| IP-RPT-07 | ReportService → ActualTransactionReportService / RecurringForecastService / RecurringOccurrence DB | user_id, recurring_occurrence_id, status, occurrence_date, period | actual, occurrences.due_count/overdue_count/upcoming_count, forecast | Tách actual/projected, kỳ báo cáo không đổi forecast hiện tại |
| IP-RPT-08 | ReportService overview → actual / goalBalances / budgetSummaries / goalPlanning / recurringForecast | user_id, period, ACTIVE accounts/budgets, IN_PROGRESS goals, forecast | period_metrics, current_snapshot, warning_summary | Tổng hợp đúng chủ, cảnh báo từng nhóm, snapshot độc lập kỳ |

### Ánh xạ TC → IP (61 IT)

| Mã IP (nhóm) | Mã TC |
|---|---|
| IP-RPT-01 | TC-IT-RPT-001, TC-IT-RPT-002, TC-IT-RPT-026, TC-IT-RPT-027, TC-IT-RPT-028, TC-IT-RPT-029, TC-IT-RPT-031, TC-IT-RPT-032, TC-IT-RPT-036, TC-IT-RPT-056, TC-IT-RPT-057, TC-IT-RPT-058 |
| IP-RPT-01, IP-RPT-02 | TC-IT-RPT-003, TC-IT-RPT-004, TC-IT-RPT-009, TC-IT-RPT-010, TC-IT-RPT-011, TC-IT-RPT-012, TC-IT-RPT-013, TC-IT-RPT-014, TC-IT-RPT-022, TC-IT-RPT-023, TC-IT-RPT-024, TC-IT-RPT-025, TC-IT-RPT-030, TC-IT-RPT-034, TC-IT-RPT-035, TC-IT-RPT-037, TC-IT-RPT-038, TC-IT-RPT-060, TC-IT-RPT-061 |
| IP-RPT-01, IP-RPT-05, IP-RPT-08 | TC-IT-RPT-005 |
| IP-RPT-01, IP-RPT-04, IP-RPT-08 | TC-IT-RPT-006, TC-IT-RPT-007, TC-IT-RPT-008, TC-IT-RPT-054 |
| IP-RPT-01, IP-RPT-02, IP-RPT-03 | TC-IT-RPT-015, TC-IT-RPT-016, TC-IT-RPT-017, TC-IT-RPT-018, TC-IT-RPT-019, TC-IT-RPT-020, TC-IT-RPT-021, TC-IT-RPT-033 |
| IP-RPT-01, IP-RPT-02, IP-RPT-04 | TC-IT-RPT-039, TC-IT-RPT-040, TC-IT-RPT-041 |
| IP-RPT-01, IP-RPT-05 | TC-IT-RPT-042, TC-IT-RPT-043, TC-IT-RPT-044, TC-IT-RPT-045 |
| IP-RPT-01, IP-RPT-04, IP-RPT-06 | TC-IT-RPT-046, TC-IT-RPT-047, TC-IT-RPT-048, TC-IT-RPT-049 |
| IP-RPT-01, IP-RPT-02, IP-RPT-07 | TC-IT-RPT-050, TC-IT-RPT-051 |
| IP-RPT-01, IP-RPT-06, IP-RPT-08 | TC-IT-RPT-052 |
| IP-RPT-01, IP-RPT-07, IP-RPT-08 | TC-IT-RPT-053 |
| IP-RPT-01, IP-RPT-04, IP-RPT-05, IP-RPT-06, IP-RPT-07, IP-RPT-08 | TC-IT-RPT-055 |
| IP-RPT-01, IP-RPT-02, IP-RPT-03, IP-RPT-04, IP-RPT-05, IP-RPT-06, IP-RPT-07, IP-RPT-08 | TC-IT-RPT-059 |

IP-01 là biên API chung, không có nghĩa mọi TC đều assert lỗi xác thực. TC validation 422/401 dừng tại biên; TC-059 gọi cả 7 endpoint. Các TC-001–005 giữ nguyên nghi vấn thiết kế, không xác nhận defect. Không gán UT vào IP.

### Ánh xạ F → IP và giới hạn UI

| Chức năng | IP | Phạm vi |
|---|---|---|
| F-RPT-01, F-RPT-12 | IP-RPT-04, IP-RPT-08 | Backend snapshot |
| F-RPT-02,03,04,05 | IP-RPT-02 | Dữ liệu biểu đồ; render UI chưa kiểm tra |
| F-RPT-06 | IP-RPT-03 | Backend; UI loại INCOME cần ST |
| F-RPT-08 | IP-RPT-01, IP-RPT-02 | Kỳ API; chọn kỳ lịch UI cần ST |
| F-RPT-09 | IP-RPT-05 | Backend |
| F-RPT-10,11 | IP-RPT-06 | Dữ liệu tiến độ; biểu đồ UI cần ST |
| F-RPT-13 | IP-TXN-04 (tham chiếu) | Trang chủ gọi dữ liệu giao dịch; giới hạn 5 và hiển thị chưa có TC RPT backend |
| F-RPT-14 | IP-REC-06, IP-REC-07 (tham chiếu) | Trang chủ kỳ/dự báo; giới hạn 3 và hiển thị chưa có TC RPT backend |
| F-RPT-15 | IP-RPT-04 | Backend |
| F-RPT-16 | IP-RPT-07 | Backend |
| F-RPT-17 | IP-RPT-06 | Backend |
| F-RPT-18 | IP-RPT-08 | Backend |

F-RPT-07 chưa triển khai. F-RPT-13/14 tham chiếu luồng nghiệp vụ, không xác nhận call frontend cụ thể khi chưa đọc code frontend. Giữ các khoảng trống UI/ST theo RTM RPT; không mở rộng TC trong phiên này. Không thay đổi tài liệu thiết kế TC hoặc kết quả thực thi RPT đang chạy.


## AUT frontend

Xem [17 điểm tích hợp và dữ liệu trao đổi frontend](11b-frontend-test-cases.md#điểm-tích-hợp-frontend). IT frontend dùng HTTP giả lập, không chứng minh backend thật.


## REC frontend

[14 điểm tích hợp và dữ liệu trao đổi](11c-rec-frontend-test-cases.md#điểm-tích-hợp-và-dữ-liệu-trao-đổi). IP14 chuyển ST, chưa có TC riêng; HTTP stub không chứng minh backend thật.


## BUD frontend

[12 điểm tích hợp và dữ liệu trao đổi BUD FE](11g-frontend-bud-test-cases.md#điểm-tích-hợp). Ánh xạ từng IT tại cột IP-FE-BUD trong bảng TC. HTTP stub và fake repository không chứng minh backend thật; 74 IT thiết kế, 54 chọn thực thi, tất cả NOT RUN.


## SAV frontend

[7 điểm tích hợp và dữ liệu trao đổi SAV FE](11h-frontend-sav-test-cases.md#điểm-tích-hợp-và-dữ-liệu-trao-đổi): IP-FE-SAV-01–07; screen/controller, repository, API/model, ACC, TXN/CAT, BUD, RPT/Home. 23 nhóm IT, 16 bổ sung, 7 baseline. HTTP stub không chứng minh backend thật.
