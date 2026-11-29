# FinMate Design System (Figma audit)

> Nguồn audit ban đầu: Figma file `rFriWJzSwOdfRggDaLhfP2`. Các quy tắc Android tại mục 8 được xác minh trực tiếp ngày 2026-10-27 trên bản Education `mWnNjQcl4UbhDgQl2RmLQ9`, dùng Home và Transactions trong trang Light Mode làm nguồn tham chiếu chính.

## 1. Cấu trúc file

- `☀︎ FinWise App - Light Mode`: 148 top-level nodes, gồm các màn hình mobile 412–430 × 917–932 và nhãn phân khu.
- `☾ FinWise App - Dark Mode`: 127 top-level nodes, bản dark tương ứng.
- `Information Architecture`: sơ đồ phân cấp Launch → Onboarding → Auth → Home/Analysis/Transactions/Categories/Profile.
- `Design System`: Colors, Typography, Functional Icons, Buttons, Icons, Additional Elements và các bản Dark Mode.
- `Cover`: rỗng.

Không có Figma Variables. Token hiện được biểu diễn bằng 10 local paint styles, 4 local text styles và giá trị trực tiếp trên node. Điều này làm theme/spacing khó đồng bộ; khi hoàn thiện Figma nên chuẩn hóa thành variables nhưng không thay đổi trong giai đoạn phân tích này.

## 2. Màu sắc

| Token đề xuất | Giá trị quan sát | Vai trò hiện tại |
|---|---:|---|
| `surface/light` | `#FFFFFF` | Card, input, nền sáng |
| `surface/light-blue` | `#E3F2FD` | Secondary surface |
| `surface/mint` | `#F1FFF3` | Background sáng |
| `surface/dark` | `#052224` | Background dark |
| `surface/dark-deep` | `#031314` | Darkest surface |
| `text/dark` | `#093030` | Chữ/icon trên nền sáng |
| `text/dark-muted` | `#0E3E3E` | Chữ/icon phụ |
| `brand/blue-300` | `#90CAF9` | Baby blue |
| `brand/blue-400` | `#6DB6FE` | Light button |
| `brand/blue-500` | `#3299FF` / `#0068FF` | Primary action |
| `brand/blue-800` | `#0D47A1` | Emphasis/CTA đậm |
| `semantic/success` | `#00D09E` | Thu nhập/progress tích cực |
| `semantic/soft-green` | `#DFF7E2` | Success surface |
| `semantic/warm` | `#F4B5A4` | Expense/warning accent |

Local paint style đang có: Dark mode Blue Black, Background dark mode and letters, Letters and Icons, Dark Mode Green bar, Main Baby Blue, Lighter Blue, Background Blue White and Letters, Light Blue button, Blue Button, Ocean Blue Button.

Thiếu semantic token rõ ràng cho `error`, `warning`, `disabled`, `border`, `overlay` và các trạng thái backend như EXCEEDED, AT_RISK, NOT_FEASIBLE, OVERDUE, reservation shortfall và projected deficit.

## 3. Typography

Local text styles:

| Style | Font | Cỡ / line-height | Dùng cho |
|---|---|---|---|
| `Titlle` | Poppins SemiBold | 20 / 22 px | Screen title |
| `Subtitle` | Poppins Medium | 15 / Auto | Section/field label |
| `Paragraph` | Poppins Light | 13 / 15 px | Body |
| `Subtext` | League Spartan Regular | 14 / Auto | Metadata/helper |

Trong node còn dùng Poppins Regular/Medium 12–20, League Spartan 14–17 và Inter Medium/Bold 16–96. Nên giữ Poppins cho UI chính, League Spartan cho số/metadata nếu đã có chủ ý, và loại Inter khỏi màn hình sản phẩm hoặc chuẩn hóa vai trò display. Tên style `Titlle` cần được sửa chính tả khi chỉnh Figma.

## 4. Spacing, radius và layout

- Spacing phổ biến: 5, 6, 8, 10, 14, 16, 20, 24 px; trong đó 10 và 20 px chiếm ưu thế.
- Padding phổ biến: 6, 10, 14, 20 px; một số block hero dùng 36–60 px.
- Radius phổ biến: 5, 8, 10, 12, 18, 19, 20, 22, 30, 50, 100 px.
- Mobile artboard chủ yếu 430 × 932 (một số light 412 × 917); cần thống nhất một viewport chuẩn và dùng safe area.
- Đề xuất thang token không làm đổi phong cách: spacing `4/6/8/10/12/16/20/24/32`, radius `5/8/12/18/22/30/full`.

## 5. Navigation và components tái sử dụng

Bottom navigation gồm 5 mục: Home, Analysis, Transactions, Category, Profile; mỗi icon có variant On/Off. Có component `Bottom Navigation - Light Mode` và bản dark qua các component con.

Các nhóm component quan sát được:

- Button/login active–inactive, light/dark.
- Search, Calendar, Notification icon, password eye, checkbox/check point.
- Switch và các variant settings.
- Accordion FAQ.
- Income/Expense segmented control.
- Progress/check progress và cancel state.
- Category/saving icons: Food, Transport, Groceries, Rent, Gift, Medicine, Entertainment, Saving, More, Travel, New Home, Car, Wedding.
- Social/auth icons: Google, Facebook; support channel icons.
- Profile menu icons, fingerprint, camera, back action.

Tên component hiện chưa semantic (`Component 31`, `Group 355`, `Frame 85`, `Property 1=Default`). Khi chỉnh Figma, nên đổi thành cấu trúc như `Button/Primary`, `Nav/Bottom/Item`, `Input/Search`, `Switch/Setting`, `Icon/Category/Food`; không cần tạo component mới nếu component hiện có đáp ứng.

## 6. Iconography

Icon dạng component/instance, có bộ functional và category riêng cho light/dark. Backend chỉ trả `Category.icon` là chuỗi nullable, không trả asset. Flutter cần bảng mapping chuỗi → icon component/asset và fallback `More`; Figma cần quy định canonical icon keys trước khi code.

## 7. Trạng thái component còn thiếu

Các form/card hiện thiên về happy path. Cần bổ sung bằng variant/component hiện có:

- loading/skeleton, disabled/submitting, empty, offline/retry;
- field error nhiều dòng cho `errors[field][]`, form-level conflict cho 409;
- 401 session expired, 429 throttled, 500 generic;
- warning states cho budget, goal, reservation và recurring forecast;
- inactive/cancelled/completed/paused/suppressed/future states;
- lookup fallback khi account/category ID không còn trong cache.

## 8. Quy tắc Android đã xác minh trực tiếp trong Figma

Các quy tắc dưới đây là nguồn sự thật cho các màn hình Flutter/Android mới. Chúng được lấy từ cấu trúc layer thực tế, không chỉ từ ảnh chụp.

### 8.1 Viewport và chrome hệ thống

- Viewport chuẩn của Home và Transactions là **412 × 917 px**. Không dùng khung 430 × 932 của các bản nháp Accounts cũ.
- Status bar Android tham chiếu là frame `7064:2474`, kích thước **430 × 32 px**, đặt tại `(0, 0)`. Nó chứa time, mobile signal, Wi-Fi và battery dưới dạng text/vector; không dùng status bar hoặc home indicator của iOS.
- Thời gian trên status bar dùng League Spartan Medium, 13 px.
- Screen title dùng frame căn giữa theo mẫu Transactions (`7033:2608`), đặt quanh `y = 64`; text dùng local text style `Titlle` (Poppins SemiBold 20/22).
- Back action phải dùng instance `bring back`, main component `7043:3014`, kích thước **19 × 16 px**, vị trí tham chiếu quanh `(38, 69)`.
- Notification action dùng instance `Icon-Notification`, main component `7043:3066`, kích thước **30 × 30 px**, vị trí tham chiếu quanh `(346, 54)`.

### 8.2 Navigation

- Bottom navigation Light Mode phải là instance của main component `Bottom Navigation - Light Mode` (`7041:1264`), không dựng lại bằng icon/text rời.
- Kích thước component là **430 × 108 px**; trên viewport 412 × 917, vị trí tham chiếu là `x = -9`, `y = 809` (một số frame gốc dùng `y = 808`).
- Padding nội bộ đã xác minh: top 36, right 60, bottom 41, left 60; khoảng cách giữa các mục là 43 px.
- Component chứa các instance Home, Analysis, Transactions, Category và Profile. Accounts hiện không có tab riêng; vì vậy màn hình danh sách Accounts tái sử dụng navigation hiện có, còn detail/form dùng back navigation.

### 8.3 Surface, style và biến

- Nền màn hình Light Mode dùng local paint style `Main Baby Blue` (`S:c0a6d2cb8581f323261ea1b7d3c807676e5b0ae6`).
- Content surface sáng dùng local paint style `Background Blue White and Letters` khi màu/semantic tương ứng; các action dùng `Light Blue button`, `Blue Button` hoặc `Ocean Blue Button` theo component gốc.
- File hiện **không có Figma Variables/Variable Collections**. Vì vậy không được tuyên bố node đã bind variable; hiện chỉ có thể liên kết `fillStyleId`/`textStyleId` tới local styles.
- File có 10 local paint styles và 4 local text styles. Không tạo token mới nếu một local style hiện có đã biểu đạt đúng vai trò.

### 8.4 Component và layout

- Primary action tái sử dụng instance của component button `7033:729`; label được override trong instance, không detach component.
- Design System hiện không có component input/form-field tổng quát phù hợp cho Accounts. Input Accounts có thể là editable frame/auto-layout riêng, nhưng phải dùng local paint/text styles, spacing và radius đã kiểm chứng; không được báo cáo là component tái sử dụng.
- Khối content chính của các màn hình tham chiếu bắt đầu khoảng `y = 112`, rộng 430 px và thường đặt `x = -9`, với top radius lớn khoảng 58 px.
- Auto-layout được dùng cho card, form, nhóm action và danh sách để giữ padding/gap ổn định. Root screen vẫn có thể dùng absolute positioning để khớp status bar, app bar, content surface và bottom navigation của các frame gốc.

### 8.5 Typography áp dụng

- `Titlle`: screen title.
- `Subtitle`: section label, field label và label button khi component gốc dùng style này.
- `Paragraph`: body/copy chính.
- `Subtext`: metadata và helper text.
- Không đưa font hoặc weight mang phong cách iOS vào Accounts. Chỉ dùng Poppins và League Spartan theo vai trò hiện hữu trong file.

