# FinMate — Đặc tả nghiệp vụ và kiểm thử

Trạng thái: bộ đặc tả v0.06, rà soát ngày 22/12/2026; chưa xác nhận phê duyệt chính thức. Mốc tham chiếu đặc tả: `fbc7c9410be9c78f96c80bd42381ffb5c97ef0e3` (feature); không phải SHA mặc định của lần chạy. Xem [baseline thực thi](10b-test-baselines.md).

| Tài liệu | Mục đích |
|---|---|
| [Giới thiệu hệ thống được kiểm thử](00a-system-overview.md) | Nguồn gốc, phiên bản, kiến trúc, nghiệp vụ |
| [Đặc tả yêu cầu nghiệp vụ](00-brs.md) | BRS |
| [Danh sách nghiệp vụ](01-business-list.md) | B |
| [Danh sách chức năng](02-function-list.md) | F |
| [Quy tắc nghiệp vụ](03-business-rules.md) | BR |
| [Ràng buộc dữ liệu](04-data-constraints.md) | DC |
| [Yêu cầu](05-requirements.md) | FR, NFR |
| [Kiến trúc](06-architecture.md) | Thành phần |
| [Database](07-database.md) | Schema |
| [API](08-api-specification.md) | API |
| [Quyết định](09-decisions.md) | ADR |
| [Kế hoạch kiểm thử](10-test-plan.md) | ENV |
| [Quản lý baseline](10b-test-baselines.md) | Phạm vi và lịch sử thực thi theo phiên bản |
| [Ca kiểm thử hệ thống](11b-system-test-cases.md) | ST |
| [Ca kiểm thử](11-test-cases.md) | TC |
| [Ca kiểm thử bảo mật](11-sec-test-cases.md) | Core + Risk-based + Extended; thiết kế, NOT RUN |
| [Ma trận truy vết Security](12b-security-traceability.md) | NFR, condition, TC chuyên đề và TC gốc |
| [Điểm tích hợp và dữ liệu trao đổi](11a-integration-points.md) | IP, ánh xạ TC-IT |
| [Ma trận truy vết](12-traceability-matrix.md) | Liên kết |
| [Báo cáo lỗi](13-defect-report.md) | Defect |
| [Q&A Log](14-qa-log.md) | Nghi vấn nghiệp vụ OPEN/CLOSED |

## Quy ước
ID ổn định theo nhóm-phân hệ-số thứ tự. Phân biệt yêu cầu đã phê duyệt, đề xuất và hành vi quan sát từ code. Mỗi yêu cầu có ưu tiên, tiêu chí chấp nhận, căn cứ. Không coi code là chuẩn nghiệp vụ khi có mâu thuẫn. Một TC có thể có nhiều lần chạy theo ENV và phiên bản. Không ghi PASS khi chưa chạy.

Tài liệu hiện có: [API contracts](../api-contracts.md), [screen inventory](../screen-inventory.md), [handover](../project-handover.md), [design system](../design-system.md).

## Kiểm thử HTTP Postman
[Kế hoạch, kết quả và run](10e-postman-testing.md) · [Đối soát TC/RTM](12a-postman-v1-traceability.md). V1 đã thực thi 8/8 nhóm đã chọn; V2 chưa thực thi trong collection này.
