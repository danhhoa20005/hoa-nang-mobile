# HOA NẮNG MOBILE — UI/UX MICRO DESIGN QA & VERIFICATION REPORT

- **Nhánh:** `feat/green-sunshine-rebuild-v3`
- **Baseline commit (`BASELINE_COMMIT`):** `c5d305beeb52e29f35d51d9f75ab5d47ec40be9f`
- **Ngày kiểm thử:** `2026-12-04`
- **Trạng thái tổng thể:** **`PARTIAL (AUTOMATED VERIFIED · PHYSICAL DEVICE PENDING)`**
  - Toàn bộ kiểm định tĩnh, unit, widget, accessibility guidelines, WCAG composited contrast, stress `320×568` + `100%/200%` VI/EN Light/Dark + Reduced Motion, `14/14` goldens và `5/5` Quality Gates (`1,030/1,030` tests) đều **PASS (`exit 0`)**.
  - Các bài kiểm thử bắt buộc trên **thiết bị vật lý** (TalkBack Android, VoiceOver iOS, OS max nonlinear scaling thật, bàn phím thật, profiling FPS trên máy thật) đánh dấu trung thực **`NOT RUN`** do không có thiết bị kết nối USB trong môi trường kiểm định.

---

## 1. Lệnh kiểm thử thực chạy & Kết quả

| # | Lệnh thực thi (`cwd: mobile/`) | Exit code | Kết quả xác minh |
|---|---|---:|---|
| 1 | `TZ=UTC bash tools/run_quality_gates.sh --full` | `0` | **PASS 5/5 gates**: Format `1,140 files (0 changed)`, L10n `4,279/4,279` khóa + `803` pure Dart, Analyze `0 issues`, Architecture/Zero-Cubit/Security `0 violations / 0 cycles` (`932 lib + 198 test`), Structural Metrics `0 new/regressed`, Full Test Suite **`1,030/1,030 PASS`** |
| 2 | `TZ=UTC flutter test --tags=golden test/app/ -r compact` | `0` | **`14/14` goldens PASS (`0.00%` pixel diff)** (12/14 giữ nguyên 100% từ baseline `c5d305b`; 2/14 `teacher_home_light/dark.png` cập nhật có chủ đích `0.08%`/`0.07%` chỉ tại pill `"Còn 2"` của `LucianChecklistCard` khi sửa lỗi P0 `11.5sp -> 12sp`) |
| 3 | `TZ=UTC flutter test test/core/theme/ui_micro_standard_verification_test.dart -r compact` | `0` | **`13/13` test cases PASS**: đồng bộ 1:1 `tokens.json` v7.1.0 ↔ `AppTypography`/`AppTokens`, 15/15 slot `TextTheme`, WCAG composited contrast (3 `RoleTheme` × Light/Dark), 4 Flutter accessibility guidelines ở `320×568` (`100%` VI/Light, `200%` VI/Light, `200%` EN/Dark + Reduced Motion), cổng tĩnh `MIC-015` (0 vi phạm) |
| 4 | `TZ=UTC flutter test test/core/widgets/ui_ux_pro_max_audit_test.dart test/features/guard_ops/presentation/guard_g01_g12_widgets_test.dart test/features/guard_ops/presentation/guard_safety_ux_test.dart test/features/kitchen_ops/presentation/chef_screens_widget_test.dart -r compact` | `0` | **`42/42` test cases PASS** (kể cả đo căn giữa dọc `deltaY <= 1.5px` và nút xóa `>= 48dp` cho `AppSearchBar` sau khi refactor khỏi Material `SearchBar`) |
| 5 | Kiểm thử thiết bị thật (`adb devices`, TalkBack, VoiceOver, OS max nonlinear scaling, profile FPS) | — | **`NOT RUN / BLOCKED (NO_ADB_DEVICE)`** — không có máy Android/iOS vật lý cắm cổng USB |

---

## 2. Kết quả chi tiết theo hạng mục chuẩn vi mô

### 2.1. Đồng bộ Token & Tài liệu (`MIC-001`, `MIC-002`, `MIC-005`)
- **PASS:** `tokens.json` v7.1.0 khớp 1:1 với `AppTypography` (16 semantic styles), `AppSpacing`, `AppBreakpoints` (`wideMin: 1200`), `AppSizes` (`searchMinHeight`, `textAreaMinHeight`, `rowOneLine/TwoLine/ThreeLineMinHeight`, `dividerWidth`, `gridTileMinWidthDefault`).
- **PASS:** `AppTypography.toTextTheme()` ánh xạ tường minh đủ **15/15 slot** `TextTheme` (không bỏ sót `displayLarge`, `displayMedium`, `headlineLarge`).
- **PASS:** Không còn link chết `HOA_NANG_UI_UX_MANIFESTO.md` trong `mobile/AGENTS.md` hay `design-system/CHANGELOG.md`.

### 2.2. Tương phản WCAG 2.2 composited (`MIC-007`)
- **PASS (Automated):** Đã đo tự động trên toàn bộ `3 RoleTheme` (`neutral`, `parent`, `teacher`) × `2 Brightness` (`light`, `dark`):
  - Chữ chính/nền, chữ phụ/`surfaceSubtle`, `onPrimary`/`primary`, `onPrimaryContainer`/`primaryContainer`, `onSecondary`/`secondary`, `error`/`surface`, `onBrandFace`/`brandFace`, `onDangerFace`/`dangerFace`: **>= 4.5:1**.
  - 5 cặp `SemanticColors` (`success`, `info`, `warning`, `danger`, `neutral`) & 6 cặp `ActivityColors` (`meal`, `sleep`, `care`, `learning`, `attendance`, `emotion`): **>= 4.5:1**.
  - Biên tương tác `outlineInteractive`/`surfaceSubtle` & viền tiêu điểm `focusRing`/`surfaceSubtle`: **>= 3.0:1**.
- **PASS (Non-color-alone):** 11 lỗi inline trong 9 sheet Kế toán chuyển sang `AppInlineErrorText` (icon `Icons.error_outline_rounded` + `Semantics(liveRegion: true)` + text `bodyMedium`).

### 2.3. Flutter Accessibility Guidelines & Stress `320×568` (`MIC-003`, `MIC-006`, `MIC-011`)
- Tổ hợp kiểm thử trên shared micro components (`AppBar`, `AppSearchBar`, `AppDateSelector`, `AppTextField`, `AppInlineErrorText`, `AppStatusChip`, `AppFilterChip`, `HnSegmentedTabs`, `AppButton`):
  - `320×568` · `100%` · `vi` · `Light` · `disableAnimations: false` → **PASS** cả 4 guideline (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`), `0` exception/overflow.
  - `320×568` · `200%` · `vi` · `Light` · `disableAnimations: false` → **PASS** cả 4 guideline, `0` exception/overflow.
  - `320×568` · `200%` · `en` · `Dark` · `disableAnimations: true` (Reduced Motion) → **PASS** cả 4 guideline, `0` exception/overflow.
- **Lỗi thực tế bắt được nhờ test & đã sửa dứt điểm:** `androidTapTargetGuideline` phát hiện `AppSearchBar` cũ (dùng Material `SearchBar` vốn ép `isDense: true`) có `SemanticsNode` của `TextField` chỉ cao `40dp` @ `200%` (`20dp` @ `100%`) < `48dp`. Đã thay bằng `TextField` chuẩn `minHeight: 48dp` + `TextAlignVertical.center`, khắc phục đồng loạt trên **23 màn hình** toàn app.

### 2.4. Cổng tĩnh chống trôi token (`MIC-015`)
Quét toàn bộ `932` tệp Dart trong `lib/` (bỏ qua `lib/l10n/gen/`):
- `TextOverflow.ellipsis`: **`0`**
- `TextAlign.justify` (ngoài nhánh switch `app_readable_text.dart`): **`0`**
- `forceStrutHeight`: **`0`**
- `MaterialTapTargetSize.shrinkWrap`: **`0`**
- `VisualDensity.compact`: **`0`** (đã sửa `teacher_care_fields_section.dart:75`)
- `textScaleFactor` (deprecated): **`0`**
- `TextScaler.noScaling`: **`3/3`** nằm trọn trong allowlist có giải trình (`lucian_bell_button.dart`, `lucian_notched_nav_bar.dart`, `app_card.dart`).

---

## 3. Bằng chứng hình ảnh (`docs/ui_micro_standard/VISUAL_EVIDENCE/`)

Toàn bộ **16 ảnh PNG** trong `VISUAL_EVIDENCE/` được dựng hoàn toàn từ **synthetic mock fixtures** (tên giả định, **0 PII trẻ em thật, 0 thông tin đăng nhập thật**), khóa font `Nunito` (400–800), DPR `@2x`, `TZ=UTC`:

- Auth & Splash & Onboarding: `splash_light.png`, `splash_dark.png`, `onboarding_1.png`, `onboarding_2.png`, `onboarding_3.png`, `login_light.png`, `login_dark.png`
- Parent Workspace: `parent_home_light.png`, `parent_home_dark.png`
- Teacher Workspace & Menu: `teacher_home_light.png`, `teacher_home_dark.png` *(đã kiểm duyệt diff có chủ đích `0.08%` / `0.07%` tại tag `Còn 2` nâng từ `11.5sp -> 12sp`)*, `menu_teacher_light.png`, `menu_teacher_dark.png`
- Shared Components & Nav Bar: `components_teacher.png`, `sunny_garden_gallery_dark.png`, `notched_bar_positions.png`

---

## 4. Hạng mục cần hoàn tất khi có máy thật (Physical QA Sign-off Checklist)

Khi kết nối thiết bị Android (Android 14+ nonlinear font scale 200%) & iOS (Dynamic Type Accessibility XXL), cần chạy bổ sung và đính kèm kết quả vào tài liệu này trước khi đóng hoàn toàn dấu `PARTIAL`:
- [ ] Bật **TalkBack (Android)** và **VoiceOver (iOS)** duyệt thứ tự tiêu điểm trên Login, Home Phụ huynh, Điểm danh & Đón trả Giáo viên, Cổng Bảo vệ, Thanh toán Kế toán.
- [ ] Bật cỡ chữ tối đa của hệ điều hành (nonlinear scaling thật) và xác minh không che khuất CTA/trường nhập khi mở bàn phím mềm.
- [ ] Đo hiệu năng cuộn (`p95` UI/raster frame time) ở chế độ `--profile` trên danh sách lớp đông học sinh & danh sách hóa đơn Kế toán.
- [ ] Chốt 3 quyết định `DEC-01`, `DEC-02`, `DEC-03` tại `TOKEN_MIGRATION_MAP.md` §4 với Product Owner.
