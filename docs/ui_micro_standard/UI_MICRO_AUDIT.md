# HOA NẮNG MOBILE — UI/UX MICRO DESIGN AUDIT REPORT (A0–A6)

- **Chuẩn đối chiếu:** `design-system/HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md` (v1.0) & `design-system/tokens.json` (v7.1.0)
- **Nhánh:** `feat/green-sunshine-rebuild-v3`
- **Baseline commit (`BASELINE_COMMIT`):** `c5d305beeb52e29f35d51d9f75ab5d47ec40be9f`
- **Ngày kiểm định:** `2026-12-04`
- **Phạm vi:** Toàn bộ `931` tệp Dart không sinh tự động trong `mobile/lib/` (7 workspace vai trò + subtype nhân sự, đa trường, VI/EN, Light/Dark Mode).

---

## 1. Kiểm kê tĩnh trước nâng cấp (Section 15.2 Inventory tại `c5d305b`)

| Hạng mục quét (`mobile/lib/`, bỏ qua `l10n/gen/**`) | Trước (`c5d305b`) | Phân loại & xử lý | Sau (v7.1.0) |
|---|---:|---|---:|
| `TextOverflow.ellipsis` | `0` | Đã thay bằng `AppReadableText` tự co nhẹ 1 dòng hoặc xuống dòng theo dấu cách | `0` (khóa bởi cổng tĩnh `MIC-015`) |
| `TextAlign.justify` / `forceStrutHeight` / `softWrap: false` | `1` (switch đọc enum trong `app_readable_text.dart:310`) | 0 vi phạm thực tế | `0` vi phạm (khóa bởi `MIC-015`) |
| `MaterialTapTargetSize.shrinkWrap` | `0` | 0 vi phạm | `0` (khóa bởi `MIC-015`) |
| `VisualDensity.compact` | `1` (`teacher_care_fields_section.dart:75`) | **P0 (`MIC-006`) — ĐÃ SỬA**: gỡ `VisualDensity.compact` khỏi nút Hủy | `0` (khóa bởi `MIC-015`) |
| `textScaleFactor` (deprecated) | `0` | Toàn app dùng `MediaQuery.textScalerOf` / `TextScaler` | `0` (khóa bởi `MIC-015`) |
| `TextScaler.noScaling` / clamp toàn cục | `3` (badge/avatar cố định) | **Allowlist có lý do** (xem Mục 4); 0 clamp toàn màn hình | `<= 3` (khóa bởi `MIC-015`) |
| `FittedBox` | `12` | Chỉ dùng `BoxFit.scaleDown` cho số KPI/tiền tệ VNĐ dài & ô lịch (xem Mục 4) | `12` (đã đối chiếu hợp lệ) |
| `AppSearchBar` inner `TextField` hit target (`< 48dp`) | **Phát hiện sống bởi `androidTapTargetGuideline`** (`40dp` @ 200%, `20dp` @ 100%) | **P0 (`MIC-006`) — ĐÃ SỬA** trên toàn bộ `23` màn hình: thay `Material SearchBar` (ép `isDense: true`) bằng `TextField` chuẩn `minHeight: 48` + `TextAlignVertical.center` | `0` lỗi guideline (`>= 48dp` ở 100% & 200%) |
| `raw TextStyle` báo lỗi chỉ bằng màu đỏ (`Text(_error!, style: TextStyle(color: error))`) | `11` vị trí trên `9` sheet Kế toán | **P0 (`MIC-007`) — ĐÃ SỬA**: thay bằng `AppInlineErrorText` có icon `Icons.error_outline_rounded` + `Semantics(liveRegion: true)` + `bodyMedium` | `0` |
| Cỡ chữ `< 12sp` trên text đọc/nhãn thao tác | `lucian_checklist_card` (`11.5`), `lucian_morph_bar_chart` (`11` ×2), `growth_chart_card` (`11`), `lucian_unsaved_bar` (`12.5` raw) | **P0/P1 (`MIC-003`/`MIC-002`) — ĐÃ SỬA** về semantic `labelSmall` (`12/16`) và `labelMedium` (`14/20 w800`). Các nhãn siêu nhỏ bị ghim golden (`lucian_bell_button`, `lucian_notched_nav_bar`, `hn_status_cards`, `hn_management_layout`, `hn_quick_tile_grid`, `lucian_rolling_banner`) ghi vào Decision Log để PO duyệt | Đã chốt rõ ranh giới & Decision Log |
| Link tài liệu lỗi `HOA_NANG_UI_UX_MANIFESTO.md` | `2` (`mobile/AGENTS.md:46`, `design-system/CHANGELOG.md`) | **P1 (`MIC-001` / `UI-M09`) — ĐÃ SỬA** trỏ đúng `HOA_NANG_UI_UX_MASTER_SPEC.md` và bổ sung `HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md` | `0` link chết (khóa bởi test) |

---

## 2. Đối chiếu 14 điểm lệch Baseline (`UI-M01` → `UI-M14`)

| ID | Nội dung phát hiện baseline | Trạng thái | Tệp triển khai / quyết định |
|---|---|---|---|
| `UI-M01` | Giữ `body` 16/24 w400, `supporting` 14/20 w500, `caption` 12/18 w600; bổ sung ngữ nghĩa, tracking & test dấu VI | **DONE** | `lib/core/theme/app_typography.dart`, `test/core/theme/ui_micro_standard_verification_test.dart` |
| `UI-M02` | `headlineSmall` 21/28 chưa có token tên riêng trong `tokens.json` | **DONE** | Thêm `subpageTitle` (`21/28`, w800, `-0.15`) trong `tokens.json` v7.1.0 & `AppTypography` |
| `UI-M03` | `bodyEmphasis` (17/25 w700) & `financial` (26/34 w800) chưa có slot rõ trong `AppTheme` | **DONE** | Phơi bày qua `ThemeExtension<AppTypography>` (`context.appText.bodyEmphasis`, `context.appText.financial`) |
| `UI-M04` | Phân biệt `formLabel` (16/24 w600), `rowTitle` (16/24 w700) và `button` (16/22 w800) | **DONE** | Tách đủ 3 style độc lập trong `tokens.json` v7.1.0 & `AppTypography` |
| `UI-M05` | AppBar override `19sp/w800/-0.35`, button tracking `0.3/0.25`, nav icon +1dp | **DONE (có Decision Log)** | Gắn `appBarTheme.titleTextStyle = typography.appBarTitle` (`19/26 w800 -0.2`); giữ button/nav icon tương thích golden hiện hữu (xem `TOKEN_MIGRATION_MAP.md`) |
| `UI-M06` | Giữ spacing gốc 4..64, gutter 16/20/24, button 50+4, input 54; bổ sung min constraints & gap ngữ nghĩa | **DONE** | `AppSpacing.paragraphNormal/Long/gridGap`, `AppSizes.searchMinHeight/textAreaMinHeight/row*MinHeight` |
| `UI-M07` | `AppRadius.input = 12` vs `InputDecorationTheme` đang dùng `AppRadius.buttonRadius = 14` | **DECISION LOG (PO REVIEW)** | Giữ `AppRadius.buttonRadius = 14` trên `InputDecorationTheme` để tránh lệch 14 golden baseline khi chưa có phê duyệt PO; ghi rõ phương án thống nhất tại `TOKEN_MIGRATION_MAP.md` §4 |
| `UI-M08` | Component-specific optical metrics (padding vertical 15, AppBar border 1.5, drag handle 44×5) | **DONE** | Giữ có chủ đích, không ép bội số 4 máy móc; bổ sung `AppSizes.dividerWidth = 1`, `focusRingWidth = 2`, `focusRingOffset = 2` |
| `UI-M09` | Link chết `HOA_NANG_UI_UX_MANIFESTO.md` trong `AGENTS.md` | **DONE** | Sửa `mobile/AGENTS.md` & `design-system/CHANGELOG.md`; khóa chống tái diễn bằng unit test |
| `UI-M10` | Cần đo tương phản thực tế trên Light/Dark + tất cả role + trạng thái semantic | **DONE (Automated) / PARTIAL (Device)** | Test tự động đo 100% cặp màu composited cho 3 `RoleTheme` × Light/Dark + `textContrastGuideline` ở 100%/200% |
| `UI-M11` | `Typography.material2021()` còn 3 slot kế thừa mặc định (`displayLarge`, `displayMedium`, `headlineLarge`) | **DONE** | Ánh xạ tường minh toàn bộ **15/15 slot** của `TextTheme` từ `AppTypography.toTextTheme()` |
| `UI-M12` | Xác minh Nunito 400–800 (OFL-1.1), dấu tiếng Việt, `₫` | **DONE** | 5 file font `Nunito-*.ttf` offline nguyên vẹn; kiểm chứng dấu phức hợp (`ắ ẵ ặ ế ễ ệ ₫`) trong widget test & 14 goldens |
| `UI-M13` | Hai tầng `lib/core/theme` và `lib/app/theme` không được tạo nguồn token trùng lặp | **DONE** | `lib/core/theme/` giữ toàn bộ primitive/semantic (`AppTokens`, `AppTypography`, `AppColors`); `lib/app/theme/app_tokens.dart` chỉ re-export; `AppTheme` tiêu thụ 1 nguồn duy nhất |
| `UI-M14` | Đồng bộ `design-system/` spec, changelog, token version | **DONE** | Nâng `tokens.json` → `7.1.0`, bổ sung `HOA_NANG_UI_UX_MICRO_DESIGN_STANDARD.md`, cập nhật `CHANGELOG.md` |

---

## 3. Độ phủ 7 Workspace Vai trò & Subtype Nhân sự (`MIC-010`, `MIC-016`)

Mọi chỉnh sửa đều thực hiện ở tầng design token, theme và shared widget (`lib/core/theme/`, `lib/app/theme/`, `lib/core/widgets/`, cùng các sheet/section đích), giữ nguyên 100% route guard, `TenantModules`, `PositionPolicy`, BLoC và API contract:

| Workspace / Vai trò | Route gốc & Guard | Thay đổi UI vi mô thụ hưởng | Kiểm chứng hồi quy |
|---|---|---|---|
| **Auth / Onboarding / Settings** | `/splash`, `/onboarding`, `/login`, `/settings` | `AppTypography`, `AppTheme`, Light mode mặc định, `AppSearchBar` | `golden_screens_test`, `settings_bloc_test`, `auth_bloc_test` |
| **Phụ huynh (`parent`)** | `/parent` (5 tab) | `AppTypography`, `AppSearchBar`, `AppDateSelector`, `growth_chart_card` >= 12sp | `golden_home_screens_test` (`parent_home_light/dark`), `parent_*_test` |
| **Giáo viên (`teacher`, `head_teacher`, `assistant_teacher`)** | `/teacher` (5 tab) | `AppTypography`, gỡ `VisualDensity.compact` (Sổ chăm sóc), `LucianChecklistCard` tag 12sp, `LucianUnsavedBar` 14sp, `AppSearchBar` >= 48dp | `golden_home_screens_test` (`teacher_home_light/dark`), `golden_menu_screen_test`, `daily_care_*_test` |
| **Ban Giám hiệu (`principal`, `vice_principal`)** | `/principal` (5 tab, PHT ẩn Tài chính/Lương) | `AppTypography`, `AppSearchBar` >= 48dp, `LucianConfirmDialog` semantic title | `principal_ux_upgrades_test`, `principal_ops_*_test` |
| **Kế toán (`chief_accountant`, `accountant`)** | `/accounting` (5 tab) | 9 sheet tài chính dùng `AppInlineErrorText` (icon + liveRegion + text thay vì chỉ màu đỏ), `AppSearchBar` >= 48dp | `accounting_ops_*_test`, `route_guard_test` |
| **Nhân sự (`hr`, `office_admin`)** | `/hr` (5 tab) | `AppTypography`, 6 màn hình `AppSearchBar` >= 48dp, `LucianConfirmDialog` | `hr_home_page_test`, `hr_drilldown_sheets_test` |
| **Bếp (`head_chef`, `chef`, `kitchen_helper`)** | `/chef` (5 tab, phụ bếp chỉ đọc kho/món) | `AppTypography`, 3 màn hình `AppSearchBar` >= 48dp (Sổ dị ứng, Món ăn, Kho FEFO) | `chef_screens_widget_test`, `chef_*_test` |
| **Bảo vệ (`security`) & Nhân sự hỗ trợ (`nurse`, `cleaner`, `maintenance`, `driver`)** | `/guard` (5 tab Bảo vệ; **2 tab** cho 4 subtype hỗ trợ + khóa deep-link an ninh) | `AppTypography`, 5 màn hình `AppSearchBar` >= 48dp | `guard_g01_g12_widgets_test`, `guard_safety_ux_test`, `guard_shell_and_core_states_test` |

---

## 4. Giải trình Allowlist (`TextScaler.noScaling` & `FittedBox`)

### 4.1. `TextScaler.noScaling` (`3/3` trong allowlist khóa bởi `MIC-015`)
1. `lib/core/widgets/lucian_bell_button.dart:171` — Chấm số đếm thông báo gắn góc nút chuông (`18×18dp`); toàn bộ số đếm đầy đủ được đọc bởi `Semantics` cha của nút chuông.
2. `lib/core/widgets/lucian_notched_nav_bar.dart:305` — Chấm badge số trên biểu tượng tab thanh điều hướng dưới; nhãn tab chính vẫn scale bình thường và semantics của tab thông báo đầy đủ số lượng.
3. `lib/core/widgets/app_card.dart:224` — 2 chữ cái viết tắt (initials) bên trong hình tròn avatar cố định `size × size` khi học sinh/nhân sự chưa có ảnh; tên đầy đủ hiển thị ngay bên cạnh bằng `Text` có scale bình thường.

**Khẳng định:** Không có bất kỳ clamp hay tắt `TextScaler` toàn cục nào ở `MaterialApp.builder` hoặc cấp màn hình.

### 4.2. `FittedBox(fit: BoxFit.scaleDown)` (`12` vị trí đã kiểm tra)
Toàn bộ 12 vị trí đều là `BoxFit.scaleDown` cho **số liệu KPI lớn** (`hn_status_cards`, `lucian_morph_bar_chart`, 5 hero KPI của Principal/Guard/Accountant/HR/Chef), **chuỗi tiền tệ VNĐ nhiều chữ số** (`accounting_shared_widgets`) và **số ngày trong ô lưới lịch** (`attendance_calendar`). Không dùng `FittedBox` để ép nhỏ văn bản đọc, cảnh báo dị ứng, tên trẻ hay hướng dẫn.
