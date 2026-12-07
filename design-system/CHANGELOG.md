# Design System Changelog — Hoa Nắng Green & Sunshine

## 7.1.0 — 2026-12-07 (UI/UX Release Audit & Motion Token Parity Sync)

- **Đồng bộ 1:1 toàn bộ 23 token chuyển động (`motion` ↔ `AppDurations`, đóng `HN-031`):**
  - Chuẩn hóa toàn bộ 28 widget `lib/core/widgets/lucian_*.dart` sang `AppDurations.*` (`press`, `release`, `selection`, `micro`, `standard`, `settled`, `medium`, `dialog`, `navigation`, `sheet`, `progress`, `emphasis`, `spring`, `springSlow`, `morph`, `success`, `wave`, `celebration`, `pulseHold`, `copyReset`, `bannerAutoAdvance`, `toastHold`, `reducedMotion`), loại bỏ hoàn toàn `Duration(milliseconds: ...)` cứng.
- **Chuẩn hóa tương phản WCAG 2.2 AA & khả năng tiếp cận cấp phát hành:**
  - Nâng độ tương phản Light/Dark `>= 4.5:1` cho nhãn nháp `ConversationTile` (`5.14:1` / `7.15:1`), dấu thời gian `MessageBubble` (`5.14:1` / `8.05:1`), nền nút gửi hoạt động `LucianSendButton` (`5.14:1` / `8.15:1`), và ngày tương lai `AttendanceCalendar` (`5.92:1`); nâng đường biên ô chưa ghi nhận / ô OTP rỗng lên `outlineInteractive` (`4.48:1` / `4.58:1`, `>= 3.0:1`).
  - Nâng cấp `LucianSlideConfirm` hỗ trợ thao tác chạm đơn 2 bước (WCAG 2.2 SC 2.5.7) + `Semantics.onTap/onIncrease`; ẩn `LucianUnsavedBar` khỏi cây ngữ nghĩa khi `visible == false`; bổ sung `CustomSemanticsAction` trên `MessageBubble` và trạng thái `checked` trên `LucianChecklistCard`; sửa lỗi nội suy ràng buộc chiều cao `LucianMorphActionButton` khi chuyển `idle ↔ busy` và cho phép `LucianRollingMetric` xuống dòng tự nhiên ở `>= 1.35x` text scale.

## 7.1.0 — 2026-12-04 (UI/UX Micro Design Standard v1.0 Adoption)

- **Bổ sung chuẩn vi mô [HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md](./HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md)** cùng `AppTypography` (`ThemeExtension<AppTypography>` / `context.appText`) tại `lib/core/theme/app_typography.dart`:
  - Ánh xạ tường minh toàn bộ **16 semantic text styles** (`display`, `pageTitle`, `section`, `subpageTitle`, `appBarTitle`, `cardTitle`, `bodyEmphasis`, `body`, `rowTitle`, `formLabel`, `button`, `supporting`, `smallLabel`, `caption`, `tab`, `financial`) và đủ **15 slot** của Flutter `TextTheme` từ một nguồn duy nhất (không rơi về default Material 2021).
  - Mở rộng `AppSpacing`, `AppBreakpoints` (`wideMin: 1200`) và `AppSizes` (`searchMinHeight`, `textAreaMinHeight`, `rowOneLine/TwoLine/ThreeLineMinHeight`, `dividerWidth`, `iconMetadata`, `iconFeature`, `avatarCompact`, `dialogMaxWidthPhone/Wide`, `gridTileMinWidthDefault`) khớp 1:1 với `design-system/tokens.json` v7.1.0.
  - Sửa đường dẫn tài liệu lỗi `HOA_NANG_UI_UX_MANIFESTO.md` → `HOA_NANG_UI_UX_MASTER_SPEC.md` trong `mobile/AGENTS.md` và `CHANGELOG.md`.
  - Bổ sung cổng kiểm định tự động chống trôi token (`ui_micro_standard_verification_test.dart`): đối chiếu 1:1 `tokens.json` ↔ Dart, đo tương phản WCAG composited, kiểm tra Flutter accessibility guidelines và ma trận stress `320dp + 200%` VI/EN Light/Dark.

## 1.0.0 — 2026-12-01 (Sunny Garden / Vườn Hoa Nắng Adoption)

- **Chuyển đổi nhận diện sang Sunny Garden / Vườn Hoa Nắng** theo [HOA_NANG_UI_UX_MASTER_SPEC.md](./HOA_NANG_UI_UX_MASTER_SPEC.md):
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
