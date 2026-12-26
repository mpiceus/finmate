# Chuẩn bị local V1/V2 (Windows)
Giữ nguyên D:\finmate đang chạy V1, không checkout/reset/pull vào thư mục này trong lúc chạy. Tạo worktree riêng D:\finmate-v2 từ origin/testing/v2; đây mới là PREPARATION, chưa phải BL-02 xác nhận.
```powershell
git -C D:\finmate status --short --branch
git -C D:\finmate rev-parse HEAD
git -C D:\finmate fetch origin testing/v2
git -C D:\finmate worktree add --detach D:\finmate-v2 origin/testing/v2
New-Item -ItemType Directory -Force -Path D:\finmate-evidence\V1,D:\finmate-evidence\V2,D:\finmate-evidence\Regression,D:\finmate-evidence\System-Test,D:\finmate-evidence\Documents
git -C D:\finmate worktree list
```
Không chạy nếu đường dẫn V2 đã tồn tại; kiểm tra trước. Detached HEAD để giữ snapshot; khi cần phát triển V2 tạo local tracking branch riêng nếu chưa được checkout nơi khác. Không sao chép .env production. Giữ DB/port V1 hiện tại; V2 dùng DB finmate_test_v2 và port 8001 sau khi kiểm tra cấu hình, API 10.0.2.2:8001/api/v1. Không migrate/reset DB V1. Hai emulator riêng nếu cần chạy hai APK cùng application ID. Lưu APK, SHA, test revision, run log và evidence theo phiên bản. Không coi snapshot local hiện tại là baseline V1 chính thức trước khi đối soát SHA. Chốt V1 và tập hợp script sau khi FE hoàn tất; không tự ghi đè thư mục V1.
