# Chuyển Laravel Backend vào Git repository

Ngày kiểm tra: 22/10/2026.

## Kết quả

- Nguồn: `D:\finmate\backend`.
- Đích sử dụng từ nay: `D:\finmate\finmate\backend`.
- Git repository: `D:\finmate\finmate`.
- Trước sao chép: thư mục đích backend chưa tồn tại; repository sạch, chỉ có README và workflow CI được theo dõi. Không tìm thấy AGENTS.md áp dụng trong workspace.
- Sao chép toàn bộ bằng robocopy, gồm file ẩn, vendor, .env, source, migrations, scripts, tài liệu, storage và cấu hình; không dùng MOVE, MIR hoặc PURGE, không ghi đè file tồn tại.
- Kết quả copy: 1.325 thư mục, 8.665 file, không lỗi hoặc mismatch.
- Đối chiếu SHA-256 từng file sau copy: **8.665/8.665 khớp**, trước khi cập nhật bản mới.
- Bản gốc được giữ nguyên; không xóa hoặc đổi tên. Tránh chỉnh đồng thời hai bản; dùng bản trong repository làm bản làm việc.

## Cấu trúc hiện tại

```text
D:\finmate\
├── backend\                    # Bản gốc giữ để đối chiếu
├── .migration-test\            # PostgreSQL portable + dữ liệu test, ngoài Git
└── finmate\                    # Git repository
    ├── .git\
    ├── .github\workflows\ci.yml
    ├── README.md
    └── backend\                # Laravel Backend đang dùng
        ├── app\
        ├── bootstrap\
        ├── config\
        ├── database\           # Baseline, migrations và bản Laravel legacy
        ├── docs\
        ├── public\
        ├── resources\
        ├── routes\
        ├── scripts\
        ├── storage\
        ├── tests\
        ├── vendor\             # Có trên máy, Git ignore
        ├── .env                 # Giữ nguyên, Git ignore
        ├── .env.example         # Template được phép theo dõi, không chứa secret đã cấu hình
        ├── .gitignore
        ├── artisan
        ├── composer.json
        └── composer.lock
```

## Điều chỉnh sau khi xác minh copy

- Tăng cường `backend/.gitignore`: .env.*, chỉ cho phép .env.example; khóa PEM/KEY/P12/PFX và các tên credentials/service-account phổ biến. Giữ ignore vendor, auth.json, node_modules và runtime artifacts hiện có. Database SQLite, log, session/cache/view/private storage được ignore qua các .gitignore sẵn có.
- Cập nhật đường dẫn chạy Backend trong `docs/migrations/README.md` thành `D:\finmate\finmate\backend`. Các đường dẫn tài liệu nguồn bên ngoài và PostgreSQL portable giữ nguyên vì không di chuyển các thư mục đó.
- Scripts sử dụng `__DIR__`, `base_path()` và `database_path()`, không có đường dẫn thực thi tuyệt đối trỏ đến Backend cũ.
- Tạo lại Composer optimized autoload bằng `composer dump-autoload --optimize --no-scripts --no-interaction`; không chạy Composer setup/install/update hoặc script migrate.
- Xóa compiled views ở bản mới bằng `artisan view:clear` để Laravel dựng lại từ vị trí mới. Vendor autoload, runtime cache và test-results có thể khác bản gốc sau kiểm tra; source/config nghiệp vụ không bị thay đổi.

## Kết quả kiểm tra

| Kiểm tra | Kết quả |
|---|---|
| Composer validate --no-check-publish | Hợp lệ |
| Optimized autoload | Sinh thành công, 6.553 classes |
| Reflection model User và Laravel basePath | Trỏ vào Backend mới |
| SHA-256 .env, config/database.php, bootstrap/app.php, composer.json, composer.lock | Giống bản gốc từng byte |
| Artisan | Laravel Framework 12.70.1 chạy bình thường |
| PHP lint | Toàn bộ PHP trong app/bootstrap/config/database/routes/scripts/tests đạt |
| Pint các file migration/support/command/script liên quan | Đạt |
| PHPUnit sẵn có | 2 test, 2 assertions đạt |
| PostgreSQL migration suite từ vị trí mới | 37 kiểm tra đạt; chỉ 127.0.0.1:55432 |
| finmate:baseline, không --apply | Đối chiếu Neon thành công, preview chỉ đọc |
| finmate:migration-check | Chỉ đọc, không có user trùng CASH |
| Snapshot Neon từ vị trí mới | Khớp schema/lịch sử trước chuyển; transaction READ ONLY |
| Git check-ignore | .env, .env.production/testing, vendor, logs, SQLite, auth.json, private storage, PEM đều được ignore |
| Nội dung file đủ điều kiện Git | Đã kiểm tra không chứa các giá trị secret thực tế trong .env; không in giá trị secret |
| Git status | Nhận diện các file backend dưới dạng untracked `?? backend/...`; .env/vendor/runtime riêng tư không xuất hiện |
| Git staging | Không có file staged; chưa commit/push |

Kết quả migration mới: `migrations/test-results.json`. Snapshot kiểm tra sau chuyển: `migrations/neon-schema-relocated.json`. Bộ PostgreSQL test đã được dừng sau kiểm tra; dữ liệu test vẫn giữ ở vị trí cũ.

Git được gọi với `-c safe.directory=D:/finmate/finmate` trong từng lệnh do sandbox chạy bằng user khác chủ sở hữu repository; không thay đổi Git config toàn cục.

Không sửa CI, không chạy migration hoặc bất kỳ thao tác ghi nào trên Neon. Schema Neon vẫn có 8 bảng v1 và chưa có bảng migrations. Chưa triển khai API.
