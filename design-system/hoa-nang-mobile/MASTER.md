# HOA NẮNG MOBILE — DESIGN SYSTEM MASTER & APPLE HIG DOCTRINE

> **Tôn chỉ thiết kế dự án**: Hợp nhất 4 bộ kỹ năng chuẩn quốc tế — **Apple Design Skill / HIG 2026** (`dickwu/apple-design-skill`), **Mobile App UI/UX Pro Max** (`noumanzindani/mobile-app-uiux-pro-max-skill`), **UI/UX Pro Max** (`nextlevelbuilder/ui-ux-pro-max-skill`), **Flutter Skills** (`thienqo/flutter-skills`) — cùng bảng màu chuẩn từ kho mã nguồn Backend/Frontend **Hoa Nắng Visual System v2** (`Loc5783/school-management-api`).

---

## 1. Triết lý & 8 Nguyên tắc Apple HIG (`design-principles.md`)

1. **Purpose (Mục đích rõ ràng)**: Mỗi màn hình phục vụ đúng 1 nhiệm vụ trọng tâm cho Phụ huynh, Giáo viên hoặc Bảo vệ.
2. **Agency (Chủ động & Dễ phục hồi)**: Mọi thao tác quan trọng hoặc nhạy cảm có xác nhận rõ ràng, thông báo phản hồi ngay trên giao diện và dễ dàng thử lại khi lỗi mạng.
3. **Responsibility (Minh bạch & An toàn)**: Hiển thị rõ quyền hạn theo vai trò (`403` giữ phiên và giải thích rõ, `401` đăng xuất an toàn, báo rõ trạng thái xác thực người đón trẻ).
4. **Familiarity (Quen thuộc theo nền tảng)**: Điều hướng cấp cao bằng `NavigationBar` đáy (tối đa 4–5 tab, nhãn ngắn gọn, không dùng tab để chạy hành động), hành động màn hình đặt tại `AppBar` hoặc khu vực thao tác chính.
5. **Flexibility (Linh hoạt & Thích ứng)**: Hỗ trợ đầy đủ cả **Light Mode** lẫn **Dark Mode**, bố cục co giãn theo kích thước cửa sổ (`LayoutBuilder` / `MediaQuery`), hỗ trợ phóng chữ hệ thống (`Dynamic Type`).
6. **Simplicity (Tinh gọn & Phân cấp rõ)**: Mỗi thẻ (`Card`) chứa tối đa 3–4 điểm dữ liệu; dùng Progressive Disclosure (danh sách tóm tắt → màn hình chi tiết).
7. **Craft (Chỉn chu từng chi tiết)**: Lưới khoảng cách 8pt/4pt nghiêm ngặt, số liệu dùng `FontFeature.tabularFigures()`, bóng đổ mềm pha sắc xanh navy (`Color(0x124E65AE)`).
8. **Delight (Cảm xúc ấm áp nhưng không trang trí thừa)**: Điểm nhấn thương hiệu đặt đúng chỗ (Hero giới thiệu tại màn Đăng nhập và thẻ Hồ sơ bé), không lặp lại logo trên mọi thanh tiêu đề (`branding.md › Best practices`).

---

## 2. Bảng Màu Hoa Nắng Visual System v2 & Tỷ Lệ Tương Phản WCAG AA (`color.md` & `accessibility.md`)

Áp dụng quy tắc **60-30-10** và kiểm toán độ tương phản thực tế:

### 60% Neutral & Surface (Nền và Bề mặt)
| Token | Light Mode | Dark Mode | Ý nghĩa sử dụng |
| --- | --- | --- | --- |
| `background` | `#F4F8FF` (`--hn-page`) | `#0B132B` | Nền tổng thể toàn màn hình (`Scaffold`) |
| `surface` | `#FFFFFF` | `#162244` | Bề mặt thẻ (`Card`), `AppBar`, `NavigationBar`, ô nhập liệu |
| `surfaceVariant` | `#EEF4FF` | `#1E2F5D` | Nền phụ, chip lọc không kích hoạt, vùng tóm tắt |
| `border` | `#E1E8FB` (`--hn-line`) | `#2E447A` | Viền thẻ 1px sắc nét, đường phân cách mảnh |

### 30% Deep Navy Ink Typography (Văn bản & Độ tương phản đo lường)
| Token | Light Mode | Contrast trên `#FFFFFF` | Dark Mode | Contrast trên `#162244` | Chuẩn Apple HIG / WCAG |
| --- | --- | --- | --- | --- | --- |
| `textPrimary` | `#162A66` (`--hn-ink`) | **12.4 : 1** | `#F8FAFC` | **14.8 : 1** | Đạt AAA (yêu cầu ≥ 4.5:1) |
| `textSecondary` | `#4A6294` | **5.7 : 1** | `#CBD5E1` | **9.8 : 1** | Đạt AA cho chữ nhỏ ≤ 17pt (≥ 4.5:1) |
| `textMuted` | `#5E729E` | **4.6 : 1** | `#94A3B8` | **5.4 : 1** | Đạt AA cho nhãn phụ & eyebrow (≥ 4.5:1) |

### 10% Brand, Accent & 4 Tone Biểu Tượng Đặc Trưng
| Token | Hex | Contrast / Vai trò |
| --- | --- | --- |
| `primary` | `#2563EB` (`--hn-blue` đậm chuẩn AA) | **5.17 : 1** với chữ trắng `#FFFFFF` — Nút hành động chính (1 nút chính mỗi màn hình) |
| `primaryDark` | `#142C6B` (`--hn-navy`) | Nền Hero thương hiệu Hoa Nắng & nhấn đậm |
| `primaryLight` | `#E8F0FF` | Nền chỉ báo tab đang chọn & huy hiệu thông tin |
| `indigo` | `#5655DC` (`--hn-indigo`) | Điểm nhấn chuyển sắc Royal-Indigo (`#314986` → `#536BD5`) |
| `secondary` | `#059669` | Màu Emerald cho trạng thái điểm danh / lớp học tích cực |
| `accent` | `#F59E0B` | Sắc vàng Hoa Nắng (Sunflower Gold) cho điểm nhấn ấm áp |
| `toneBlueFg` / `Bg` | `#2563EB` / `#EAF2FF` | Nhóm biểu tượng Hồ sơ / Điểm danh / Học tập |
| `toneVioletFg` / `Bg` | `#7C3AED` / `#F3EEFF` | Nhóm biểu tượng Chăm sóc / Đơn từ / Giáo viên |
| `toneOrangeFg` / `Bg` | `#D97706` / `#FFF3E0` | Nhóm biểu tượng Dinh dưỡng / Học phí / Cảnh báo |
| `toneGreenFg` / `Bg` | `#059669` / `#E6F8EF` | Nhóm biểu tượng Đón trẻ / An toàn / Hoàn thành |

---

## 3. Hệ Thống Chữ (`typography.md`)

- Không dùng trọng lượng chữ mỏng (`Light` / `Thin`). Chỉ dùng `w400` (Regular), `w600` (Semibold), `w700` (Bold), `w800` (ExtraBold).
- Không có bất kỳ cỡ chữ nào nhỏ hơn `11pt` (nhỏ nhất là `kicker` `11.5pt w800` in hoa với `letterSpacing: 0.8`).
- Mọi con số thống kê, sĩ số, tiền học phí bắt buộc bật `FontFeature.tabularFigures()`.

| Style | Size / Weight / Height | Ứng dụng |
| --- | --- | --- |
| `headlineLarge` | `24pt` / `w800` / `1.25` (`letterSpacing: -0.5`) | Tiêu đề lớn tại màn Đăng nhập & Hero |
| `headlineMedium` | `20pt` / `w700` / `1.30` (`letterSpacing: -0.3`) | Tiêu đề `AppBar`, tên học sinh trên thẻ Hero |
| `titleMedium` | `16pt` / `w700` / `1.35` (`letterSpacing: -0.1`) | Tiêu đề thẻ (`AppSectionCard`), mục danh sách |
| `bodyLarge` | `16pt` / `w400` / `1.45` | Nội dung chính, văn bản nhập liệu |
| `bodyMedium` | `14pt` / `w400` / `1.45` | Mô tả phụ, thông tin chi tiết trong thẻ |
| `labelMedium` | `13pt` / `w600` / `1.30` | Nhãn nút phụ, chip trạng thái, dòng khóa-giá trị |
| `kicker` | `11.5pt` / `w800` / `1.25` (`letterSpacing: 0.8`) | Nhãn phân mục in hoa (`.card-kicker` / `.eyebrow`) |
| `metricValue` | `22pt` / `w800` / `1.20` + `tabularFigures` | Số liệu thống kê trên thẻ tổng quan |

---

## 4. Lưới Khoảng Cách 8pt, Bo Góc & Vùng Chạm (`layout.md` & `accessibility.md`)

- **Khoảng cách 8pt/4pt**: `xxs = 4`, `xs = 8`, `sm = 12`, `md = 16`, `lg = 24`, `xl = 32`, `xxl = 48`.
- **Bo góc phân cấp**:
  - `radiusSm = 10`: Chip nhỏ, nhãn phụ.
  - `radiusMd = 14`: Ô nhập liệu (`TextField`), nút bấm (`ElevatedButton`, `OutlinedButton`), biểu tượng squircle.
  - `radiusLg = 20`: Thẻ nội dung (`AppSectionCard`, `Card`).
  - `radiusXl = 24`: Khối Hero lớn (`LoginHeaderLogo`, `StudentCard` hero).
- **Vùng chạm tối thiểu**: `minTapTarget = 48.0` (vượt chuẩn 44×44pt của Apple HIG & đạt chuẩn 48×48dp của Material).
- **Kỷ luật lớp bề mặt (`liquid-glass.md`)**: Lớp nội dung (`Content layer`) dùng bề mặt đặc sắc nét với viền `1px` và bóng đổ mềm `Color(0x124E65AE)`, tuyệt đối không lạm dụng hiệu ứng làm mờ (`BackdropFilter`) lên thẻ nội dung hay dòng danh sách.

