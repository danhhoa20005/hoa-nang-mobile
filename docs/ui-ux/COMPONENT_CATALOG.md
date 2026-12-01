# COMPONENT CATALOG — Sunny Garden Design System (`v1.0.0`)

Nguồn token chuẩn: [`design-system/tokens.json`](../../design-system/tokens.json) · Theme: [`lib/app/theme/app_theme.dart`](../../lib/app/theme/app_theme.dart) · Bảng màu: [`lib/core/theme/app_colors.dart`](../../lib/core/theme/app_colors.dart) & [`lib/core/theme/activity_colors.dart`](../../lib/core/theme/activity_colors.dart).

| Manifesto ID (§8) | Flutter Widget thực tế | Đường dẫn mã nguồn | Tokens & Hành vi bắt buộc | Kiểm thử |
|---|---|---|---|---|
| `HNButton` | `AppButton` | `lib/core/widgets/app_button.dart` | `minHeight 52`, radius `20`, variants `primary/tonal/outlined/text/danger`, disable khi `loading=true` | `golden_screens_test.dart` |
| `HNIconButton` | `IconButton` + `Tooltip` | `lib/app/theme/app_theme.dart`, `storybook_hero_banner.dart` | Vùng chạm `≥ 48dp`, `tooltip` / `semanticLabel` đầy đủ | `asset_responsive_a11y_test.dart` |
| `HNField` | `AppTextField` | `lib/core/widgets/app_text_field.dart` | Biên `outlineInteractive` (≥ 3.1:1), focus `focusRing` 2dp, label/error inline | `golden_screens_test.dart` |
| `HNSelect` / `HNDatePicker` | `AppDateSelector`, `AppSearchBar` | `lib/core/widgets/app_inputs.dart` | Đổi ngày theo múi giờ trường, tìm kiếm `restartable()` | `test/features/attendance/`, `test/features/daily_care/` |
| `HNChoiceChip` | `AppFilterChip` | `lib/core/widgets/app_status_chip.dart` | `showCheckmark: true` (UX-07 không chỉ dùng màu), `minTouch ≥ 48dp` | `manifesto_ui_states_test.dart` |
| `HNCheckbox` / `HNRadio` | `CheckboxListTile` trong `HandoverVerificationSheet` | `lib/features/pickups/presentation/widgets/handover_verification_sheet.dart` | Mặc định `false`, kiểm tra độc lập từng bước (HN-002) | `test/features/pickups/` |
| `HNAvatar` | `AppAvatar` | `lib/core/widgets/app_card.dart` | Ký tự viết tắt theo bảng màu Sunny Garden; fallback `AppAssets.avatarPlaceholder` khi trống tên | `app_assets_and_svg_test.dart` |
| `HNChildSwitcher` | `ChildSwitcher` | `lib/features/students/presentation/widgets/child_switcher.dart` | Chỉ con có quyền; đổi bé hủy request cũ & reset scope | `test/features/students/` |
| `HNClassSwitcher` | `ClassSwitcher` | `lib/features/classrooms/presentation/widgets/class_switcher.dart` | Ngữ cảnh lớp rõ, không tái dùng roster lớp cũ | `test/features/classrooms/` |
| `HNStatusChip` | `AppStatusChip`, `StatusPresentation` | `lib/core/widgets/app_status_chip.dart`, `status_presentation.dart` | Luôn có icon + chữ + màu WCAG AA (`SemanticColors`) | `golden_screens_test.dart` |
| `HNNoticeBanner` | `AppNoticeBanner` | `lib/core/widgets/app_feedback_states.dart` | `info/warning/danger/success`, `liveRegion` cho cảnh báo, không tự ẩn | `manifesto_ui_states_test.dart`, `golden_screens_test.dart` |
| `HNFeatureTile` | `PastelQuickGridCard`, `PastelQuickTile` | `lib/core/widgets/pastel_quick_tile.dart` | Ánh xạ từ `ActivityColors` (Sunny Garden §4.2), SVG `48×48`, co 2–4 cột, hit ≥ 48dp | `asset_responsive_a11y_test.dart` |
| `HNMetricCard` | `StatTile` | `lib/core/widgets/domain_cards.dart` | Đơn vị/nhãn rõ, không sinh số 0 giả khi unknown | `golden_screens_test.dart` |
| `HNListRow` | `InfoRow`, `StudentCard`, `NotificationTile` | `lib/core/widgets/domain_cards.dart` | Bố cục thoáng, xếp dọc ở 320dp + 200% font | `phase2_responsive_and_guard_test.dart` |
| `HNActivityCard` | `CareContentCard`, `ParentTodayRibbonSection` | `lib/features/daily_care/presentation/widgets/care_content_card.dart`, `parent_home_today_ribbon.dart` | 4 icon `care_*` SVG, UX-05/06 không hiện dấu kiểm xanh khi chưa có dữ liệu | `manifesto_ui_states_test.dart` |
| `HNAttendanceRow` | `TeacherAttendanceRowCard` | `lib/features/attendance/presentation/widgets/teacher_attendance_row_card.dart` | Trạng thái `draftStatus == null` mặc định, chọn tường minh | `test/features/attendance/` |
| `HNPickupVerification` | `HandoverVerificationSheet`, `TeacherPickupOtpSheet` | `lib/features/pickups/presentation/widgets/` | Checklist độc lập + OTP xác minh + chặn bàn giao trẻ vắng nếu chưa xác nhận | `test/features/pickups/` |
| `HNInvoiceCard` | `TuitionInvoiceCard` | `lib/features/tuition/presentation/` | Số tiền parse nghiêm ngặt (`requireMoney`), 0 nút thanh toán giả | `test/features/tuition/` |
| `HNChatBubble` / `HNChatComposer` | `MessageBubble`, `ChatThreadPage` | `lib/core/widgets/domain_cards.dart`, `lib/features/chat/` | `sending/sent/failed`, giữ draft + retry/discard, keyboard safe | `test/features/chat/` |
| `HNBottomNav` / Rail | `RoleShellScaffold` | `lib/app/shell/role_shell_scaffold.dart` | `NavigationBar` trên mobile, `NavigationRail` ở `≥ 840dp`, giữ tab state | `test/app/` |
| `HNBottomSheet` / `HNDialog` | `showAppBottomSheet`, `showAppConfirmDialog`, `showAppReasonDialog` | `lib/core/widgets/app_dialogs.dart` | Radius `28` (sheet) / `24` (dialog), drag handle, xác nhận rõ hậu quả | `test/core/widgets/` |
| `HNEmptyState` / `E02` | `AppEmptyState`, `AppFilterEmptyState` | `lib/core/widgets/app_states.dart`, `app_feedback_states.dart` | Tách biệt True empty (SVG) & Filter empty | `manifesto_ui_states_test.dart` |
| `HNSkeleton` / `E01` | `AppSkeleton` | `lib/core/widgets/app_skeleton.dart` | Dừng khi `disableAnimations`, announce loading một lần | `lib/core/widgets/app_skeleton.dart` |
| `HNErrorState` / `E03–E08` | `AppErrorState`, `AppOfflineBanner`, `AppConflictState`, `AppUnknownWriteState`, `AppSuccessState` | `lib/core/widgets/app_states.dart`, `app_feedback_states.dart`, `app_offline_banner.dart` | Đủ trạng thái lỗi, offline, xung đột, chưa rõ kết quả ghi, thành công điềm tĩnh | `manifesto_ui_states_test.dart`, `app_assets_and_svg_test.dart` |
