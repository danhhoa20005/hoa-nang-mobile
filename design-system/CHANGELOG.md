# Design System Changelog — Hoa Nắng Sunny Garden

## 1.0.0 — 2026-12-01 (Sunny Garden / Vườn Hoa Nắng Adoption)

- **Chuyển đổi nhận diện sang Sunny Garden / Vườn Hoa Nắng** theo [HOA_NANG_UI_UX_MANIFESTO.md](./HOA_NANG_UI_UX_MANIFESTO.md):
  - Bảng màu semantic Light (`#FFFAF2` nền kem ấm, `#FFFFFF` bề mặt, `#28382F` chữ chính 11.91:1, `#B54D28` cam đất CTA 5.18:1, `#32654A` xanh lá vai trò giáo viên 6.78:1) và Dark (`#202A23` nền tối vườn đêm, `#303D34` bề mặt, `#FFF8EB` chữ chính 14.03:1, `#F7B66F` CTA 8.64:1, `#B2DCAC` xanh lá 9.69:1).
  - Bổ sung `ActivityColors` (`ThemeExtension`) với đủ 6 nhóm hoạt động mầm non (`meal`, `sleep`, `care`, `learning`, `attendance`, `emotion`) cho cả Light và Dark mode.
  - Chuẩn hóa đủ 5 cặp trạng thái semantic trong `SemanticColors` (`success`, `info`, `warning`, `danger`, `neutral`) đạt chuẩn WCAG 2.2 AA (`39/39` cặp kiểm chứng tự động qua `sunny_garden_tokens_test.dart`).
  - Nâng cấp biên ô nhập liệu lên `outlineInteractive` (`#8A9283` / `#9DAE98`, contrast ≥ 3.1:1) và viền focus `focusRing` (`#2B607D` / `#AAD8FF`, width `2dp`).
- **Bundle font thương hiệu Nunito v32 (SIL OFL 1.1)** tại `assets/fonts/` (`400`, `500`, `600`, `700`, `800`) hỗ trợ đầy đủ dấu tiếng Việt và ký hiệu `₫`, hoạt động 100% offline.
- **Chuẩn hóa kích thước & motion:** `AppRadius.sheet = 28`, `AppSizes.buttonMinHeight = 52`, `AppSizes.inputMinHeight = 52`, `AppBreakpoints`, `AppDurations.press = 100ms` / `standard = 200ms` / `sheet = 280ms`.
- **Component & UX Safety:**
  - Thêm `AppNoticeBanner`, `AppFilterEmptyState`, `AppConflictState`, `AppUnknownWriteState`, `AppSuccessState`.
  - Bật `showCheckmark: true` trên `AppFilterChip` (UX-07 không dùng màu làm tín hiệu duy nhất).
  - Sửa thẻ `ParentTodayRibbonSection` (UX-05/UX-06): khi chưa có dữ liệu điểm danh (`attData == null`), tuyệt đối không hiển thị dấu kiểm xanh lá — hiển thị biểu tượng đồng hồ trung tính cùng nhãn "Chưa có".
