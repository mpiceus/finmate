# FinMate Design System (Figma audit)

> Nguồn: Figma file `rFriWJzSwOdfRggDaLhfP2`, đọc ở chế độ chỉ đọc ngày 2026-10-27. File vẫn dùng tên sản phẩm cũ **FinWise** trong nhiều layer/copy; tài liệu gọi sản phẩm là **FinMate**. Không có node nào được chỉnh sửa.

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

