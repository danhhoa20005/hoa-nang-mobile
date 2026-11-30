# Design System — Hoa Nắng School (tên làm việc)

Material 3, một design system dùng chung, hai theme theo vai trò. Prototype tham chiếu: `school_mobile_prototype.html` (dữ liệu giả, chỉ visual spec — không dùng WebView).

## Màu

| Token | Parent | Teacher |
|---|---|---|
| primary | `#087E71` | `#345BC5` |
| primaryContainer | `#DDF4EA` | `#E8EEFF` |
| onPrimaryContainer (deep) | `#07584E` | `#24428F` |

Chung: background `#F5F7FA`, surface `#FFFFFF`, text `#182337`, muted `#596779`, border `#E3E8EF`.
Ngữ nghĩa (`SemanticColors` ThemeExtension, có bản dark): success `#16794C`, warning `#94540D/#A35F12`, danger `#B52D3A`, info `#2D6CB5`, neutral `#5E6B7D` + container tương ứng.
Dark mode: background `#0F1520`, surface `#182130`, surfaceHigh `#212C3D`, text `#E7ECF3`, muted `#A2AEBF`.

Nguồn: `lib/app/theme/app_colors.dart`, `app_theme.dart`.

## Typography

Roboto/SF hệ thống (hỗ trợ đầy đủ dấu tiếng Việt, không cần license font). Thang: headlineSmall 28/700, titleLarge 20/700, titleMedium 16/700, body 16/14/12.5, label 15/13/12. Hỗ trợ text scale tới 200% (không cố định chiều cao text).

## Tokens

| Nhóm | Giá trị |
|---|---|
| Spacing | 4, 8, 12, 16, 20, 24, 32 (`AppSpacing.xxs…xxl`) |
| Radius | 8, 12, 16, 20, 24 (`AppRadius`); card 20, input 12, chip pill |
| Touch target | ≥ 48dp (`AppSizes.minTouch`), nút 52dp |
| Motion | 160 / 240 / 320 ms (`AppDurations`); tắt khi Reduced Motion |

## Component library (`lib/core/widgets/`)

| Component | File | Ghi chú |
|---|---|---|
| AppButton (primary/tonal/outlined/text/danger, loading) | `app_button.dart` | loading tự disable chống bấm đúp |
| AppTextField (ẩn/hiện mật khẩu) | `app_text_field.dart` | |
| AppCard, AppAvatar (chữ viết tắt), AppSectionHeader | `app_card.dart` | Không dùng ảnh trẻ khi chưa có chính sách cache |
| AppStatusChip, AppFilterChip | `app_status_chip.dart` | icon + chữ, không chỉ màu |
| AppEmptyState, AppErrorState | `app_states.dart` | Error phân biệt mạng/quyền/module |
| AppSkeleton | `app_skeleton.dart` | Reduced motion aware |
| AsyncContent, LastUpdatedLabel | `async_content.dart` | loading/empty/error/success + pull-to-refresh |
| showAppConfirmDialog, showAppReasonDialog, showAppBottomSheet | `app_dialogs.dart` | |
| AppSearchBar, pickAppDate, AppDateSelector | `app_inputs.dart` | |
| AppOfflineBanner | `app_offline_banner.dart` | tín hiệu connectivity |
| StatusPresentation, InfoRow, StatTile | `status_presentation.dart` | map trạng thái API → nhãn/tông/icon |
| StudentCard, NotificationTile, MessageBubble | `domain_cards.dart` | |
| ChildSwitcher / ClassSwitcher | `features/students|classrooms/presentation/widgets/` | ngữ cảnh vai trò |

## Navigation

- Parent: Trang chủ · Sổ bé · Đón trẻ · Tin nhắn · Tài khoản.
- Teacher: Hôm nay · Lớp học · Chăm sóc · Tin nhắn · Cá nhân.
- < 840dp: `NavigationBar`; ≥ 840dp: `NavigationRail` (tablet/landscape).
- Màn chi tiết đẩy lên root navigator (che bottom nav), chuyển cảnh `FadeForwardsPageTransitionsBuilder` (Android) / Cupertino (iOS).
