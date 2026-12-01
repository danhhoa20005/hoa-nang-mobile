# 04 — Kiểm định UI/UX, Responsive & Khả năng tiếp cận (UI/UX & A11y Audit)

## 1. Hệ thống thiết kế Sunny Garden ("Vườn Hoa Nắng")

- **Typography:** Font **Nunito v32** tĩnh (SIL OFL 1.1, trọng số `400`–`800` kèm `OFL.txt`) đóng gói cục bộ trong `mobile/assets/fonts/`, hỗ trợ đầy đủ dấu tiếng Việt và ký hiệu `₫`.
- **Token & Tương phản WCAG 2.2 AA:** `design-system/tokens.json`, `AppTheme`, `SemanticColors`, `ActivityColors` đã vượt qua `39/39` bài kiểm tra tỷ lệ tương phản WCAG 2.2 AA trong `sunny_garden_tokens_test.dart` cho cả Light & Dark mode và 3 vai trò (`parent`, `teacher`, `neutral`).
- **Golden Visual Proof:** `test/app/golden_screens_test.dart` PASS toàn bộ 4 màn hình chuẩn (`login_light`, `parent_home_light`, `parent_home_dark`, `teacher_home_light`) với ảnh WebP được `precacheImage` quyết định trước khi chụp.

## 2. Sửa lỗi UX/UI trong đợt Production Hardening

| Hạng mục | Vấn đề trước khi sửa | Cải thiện đã triển khai & kiểm chứng |
|---|---|---|
| **Teacher Pickup AppBar (`HN-KI04`)** | `ClassSwitcher` đặt trong `AppBar.actions` làm cắt ngắn tiêu đề "Bàn giao trả trẻ" trên màn `320dp` hoặc font `200%`. | Chuyển `ClassSwitcher(maxWidth: null)` xuống thanh chọn lớp riêng ngay dưới `AppBar`; `AppBar` chỉ giữ tiêu đề và nút OTP. Widget test `T-R06-02 & HN-KI04` ở `320x640` + `textScaler: 2.0` PASS với `0` overflow/exception. |
| **Nhất quán đếm danh sách bàn giao (`HN-R06`)** | Học sinh chưa điểm danh bị trộn vào chip "Đang chờ", gây lệch số với thẻ thống kê. | Tách chip lọc **Chưa điểm danh**, thống nhất 1 nguồn đếm cho cả 4 thẻ thống kê & 4 chip lọc, hiển thị `AppNoticeBanner` màu cảnh báo khi lớp có học sinh chưa điểm danh. |
| **Luồng OTP đón hộ (`HN-R07`)** | Thiếu phản hồi lỗi/rỗng tìm kiếm, không có nút đổi học sinh, thiếu đồng hồ đếm ngược `expiresAt`, dễ nhầm OTP là đã bàn giao xong. | Hiển thị lỗi kèm nút **Thử lại**, thông báo rỗng, nút **Tải thêm học sinh** (phân trang), nút **Đổi học sinh** (tự khóa khi đang gửi và tự xóa trắng form khi đổi bé), chip đếm ngược `mm:ss` tự khóa nút xác minh khi hết hạn, biểu ngữ tách bạch OTP (`scheduled`) với bước bàn giao vật lý, và cảnh báo `unknownOutcome` khi timeout. |
| **Đăng xuất toàn thiết bị trung thực (`HN-R02`)** | Màn hình đăng nhập chỉ hiện "Bạn đã đăng xuất" dù thu hồi tất cả thiết bị bị rớt mạng. | `_SignedOutBanner` trên `LoginPage` phân biệt màu & thông điệp cho 5 tình huống: đã thu hồi mọi thiết bị (`confirmed`), chưa xác nhận thu hồi (`unconfirmed` — cảnh báo), thu hồi thất bại (`failed` — lỗi), đăng xuất cục bộ khi mất mạng, và lỗi xóa bộ nhớ thiết bị (`localSessionCleared == false`). |
| **Tin nhắn quá thời gian chờ (`HN-R08`)** | Tin nhắn timeout bị gắn lỗi đỏ giống lỗi gửi thất bại xác định, dễ khiến người dùng bấm gửi trùng. | Tách `DeliveryState.unknown` với màu cảnh báo và nút **Kiểm tra lại** (refresh & tự đối chiếu server) bên cạnh **Gửi lại** / **Bỏ tin**. |
| **Che thông tin nhạy cảm & Screen Reader (`HN-R11`)** | Dữ liệu mở xem (SĐT/email/CCCD/lương) không tự ẩn khi chuyển app hoặc quên tắt. | `PrivacyRevealButton` tự động che lại ngay khi ứng dụng rời foreground hoặc sau `60` giây; kiểm chứng `Semantics` tree (`T-R11-02`) không bao giờ chứa plaintext khi đang ở trạng thái che. |

## 3. Ma trận kiểm chứng Accessibility & Responsive

- **Màn hình nhỏ `320dp` + Cỡ chữ `200%` + Light/Dark:** Đã kiểm thử tự động trên `LoginPage`, `TeacherPickupView`, `TeacherRosterList`, `ParentHome`, `TeacherHome`, và bộ `AssetVisualQaTest` (`360x640`, `390x844`, `430x932`, DPR `1..4`, `vi`/`en`, `1x..2x`, `Reduced Motion`).
- **Hạn chế cần nghiệm thu thủ công trên máy thật:** Kiểm tra trực tiếp thao tác TalkBack (Android) / VoiceOver (iOS) và ảnh chụp Task Switcher/Recents trên thiết bị vật lý được ghi nhận là `BLOCKED_EXTERNAL` do máy build không gắn thiết bị vật lý.
