# Asset Licenses & Third-Party Notices

- **Ngày rà soát:** 30/11/2026
- **Gate bắt buộc:** 100% asset đóng gói trong bản phát hành (24/24) có `licenseStatus = approved`; không có asset không rõ nguồn gốc hoặc bị giới hạn thương mại chưa xử lý.

---

## 1. Tình Trạng Bản Quyền Từng Nhóm Asset Đóng Gói

| Nhóm | Nguồn | Giấy phép / Quyền sử dụng | Lưu ý thương mại |
|---|---|---|---|
| 15 Icon chức năng, chăm sóc & `avatar_placeholder` (`*.svg`) | First-party (`local_vector.py`) | Thuộc sở hữu dự án Hoa Nắng School | Tự do phân phối cùng ứng dụng Android/iOS. |
| 6 SVG minh họa & 3 banner WebP | Antigravity `image-generator` + VTracer local | Tài nguyên sáng tạo gốc cho dự án (`licenseStatus=approved`) | `mascot_sun.svg` là hình trang trí đề xuất, **không** đại diện cho nhãn hiệu đăng ký chính thức của trường. Không chứa ảnh thật trẻ em hay thương hiệu bên thứ ba. |
| Material Icons (điều hướng & trạng thái) | Google Material Design Icons (Flutter SDK) | Apache License 2.0 | Được phép sử dụng thương mại miễn phí trong ứng dụng di động. |

---

## 2. Giấy Phép Công Cụ Build-Time & Runtime Dependencies

| Công cụ / Thư viện | Phạm vi | Giấy phép |
|---|---|---|
| `flutter_svg`, `vector_graphics`, `vector_graphics_compiler` | Flutter runtime / dev | MIT / BSD-3-Clause |
| `VTracer` (`vtracer==0.6.15`) | Build-time local CLI only (không đóng gói vào APK/IPA) | MIT / Apache-2.0 |
| `Pillow` (`pillow==11.3.0`) | Build-time local CLI only | MIT-CMU |
| `defusedxml` (`0.7.1`) | Build-time local CLI only | PSF-2.0 |
| `SVGO` (`3.3.5`) | Build-time local CLI only | MIT |
| `@resvg/resvg-js` (`2.6.x`) | Build-time local QA preview only | MPL-2.0 |

---

## 3. Lưu Ý Khi Kích Hoạt Provider Ngoài (Gemini API / Recraft API)

- **Recraft:** Theo tài liệu chính thức của Recraft, tài sản sinh bằng gói **Free** không có quyền thương mại; chỉ đưa vào sản phẩm thương mại khi tài khoản có gói trả phí tương ứng và kiểm chứng lại điều khoản API/MCP tại thời điểm dùng.
- **Google Gemini API (Nano Banana):** Kiểm tra điều khoản dịch vụ trả phí/API của Google và chính sách công bố AI (nếu phát hành lên store có yêu cầu). Không cố tình xóa siêu dữ liệu/watermark của provider để che nguồn gốc.
