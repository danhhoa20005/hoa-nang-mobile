# Art Direction — Hoa Nắng School (`hoa-nang-flat-v1`)

- **Phiên bản phong cách:** `hoa-nang-flat-v1`
- **Ngày cập nhật:** 30/11/2026
- **Đối tượng sử dụng:** Người lớn (Phụ huynh và Giáo viên mầm non). Thân thiện ấm áp kiểu mầm non, nhưng giữ bố cục sáng rõ, chuyên nghiệp như ứng dụng giáo dục thương mại.

---

## 1. Ngôn ngữ hình ảnh

- **Hình học 2D phẳng (Flat Rounded Geometric):** Nét bo tròn đều, mảng màu phẳng từ 2–5 màu chính, khoảng âm rộng, nhận diện rõ ngay ở kích thước `24–48 dp`. Không dùng photorealism, không dựng icon 3D nặng bóng đổ ở kích thước nhỏ.
- **Tỷ lệ bề mặt:** ~80% UI sạch thoáng (nền `#F3F8FC` sáng / `#0F1622` tối) và ~20% điểm nhấn màu pastel/minh họa; minh họa lớn chỉ đặt tại trang chủ, màn đăng nhập và trạng thái rỗng/mất mạng.
- **Tương tác vs Trang trí:**
  - Icon điều hướng (`NavigationBar`) giữ đơn sắc Material theo `ColorScheme` (`primary` khi chọn, `onSurfaceVariant` khi chưa chọn).
  - Icon chức năng truy cập nhanh (`48×48` SVG) dùng đa sắc phẳng đồng nhất một họ hình học, đặt trong ô pastel theo `QuickTileTone` (có bộ màu Sáng/Tối riêng trong `lib/core/theme/app_colors.dart`).
  - **Không nhúng chữ vào minh họa** — toàn bộ tiêu đề, nhãn, ngày tháng, CTA và badge dựng bằng Flutter `Text`/`Intl` qua `AppLocalizations` (`vi`/`en`).

---

## 2. Bảng màu tham chiếu (khớp `AppPalette`)

| Vai trò màu | Mã Hex (Sáng) | Vai trò sử dụng |
|---|---|---|
| Parent Emerald | `#0E9476` | Chủ đạo phụ huynh, nút chính, trạng thái chọn |
| Teacher Indigo | `#355FD0` | Chủ đạo giáo viên, điểm nhấn quản trị lớp |
| Vàng Hoa Nắng | `#FFC857` / `#F5B841` | Mascot mặt trời, điểm nhấn nắng ấm |
| San hô / Hồng phấn | `#FF917C` / `#F2638B` | Mái trường, điểm nhấn thực đơn, trái tim |
| Xanh bạc hà | `#22BE77` | Điểm danh, đồng cỏ, xác nhận an toàn |
| Nền trời nhạt | `#F3F8FC` | Nền trang thoáng mắt (Dark: `#0F1622`) |
| Chữ chính | `#15284B` | Độ tương phản cao chuẩn WCAG AA (Dark: `#EAF0F7`) |

---

## 3. Quy cách kỹ thuật & Ngân sách (Budgets)

| Nhóm | ViewBox chuẩn | Hiển thị logic | Ngân sách kích thước | Ngân sách phần tử vẽ | Định dạng |
|---|---|---|---|---|---|
| Icon chức năng | `0 0 48 48` | `32–48 dp` | `≤ 10 KiB` | `≤ 30` shapes | SVG thuần |
| Placeholder avatar | `0 0 64 64` | `36–64 dp` | `≤ 10 KiB` | `≤ 20` shapes | SVG thuần |
| Mascot trang trí | `0 0 128 128` | `40–128 dp` | `≤ 35 KiB` | `≤ 120` shapes | SVG thuần (traced) |
| Minh họa / Empty state | `0 0 256 192` | `160–240 dp` | `≤ 60 KiB` | `≤ 200` shapes | SVG thuần (traced) |
| Banner màu nước phức tạp | — | `360×200`, `360×168` | `≤ 180 KiB/biến thể` | — | WebP đa mật độ (`1x/2x/3x`) |

> **Lưu ý thương hiệu:** Linh vật `mascot_sun.svg` hiện là hình trang trí đề xuất theo phong cách Hoa Nắng, chưa phải nhãn hiệu/logo pháp lý chính thức của nhà trường cho tới khi nhà trường phê duyệt bộ nhận diện pháp lý.
