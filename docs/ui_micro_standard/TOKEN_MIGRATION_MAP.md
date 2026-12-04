# HOA NẮNG MOBILE — TOKEN MIGRATION MAP (`7.0.0` → `7.1.0`) & DECISION LOG

- **Nguồn chuẩn JSON:** `mobile/design-system/tokens.json` (`7.0.0` → `7.1.0`, mở rộng cộng thêm — 100% tương thích ngược)
- **Nguồn chuẩn Dart:**
  - `mobile/lib/core/theme/app_typography.dart` (`AppTypography` — `ThemeExtension<AppTypography>` + `context.appText`)
  - `mobile/lib/core/theme/app_tokens.dart` (`AppSpacing`, `AppRadius`, `AppSizes`, `AppBreakpoints`, `AppDurations`, `AppCurves`)
  - `mobile/lib/app/theme/app_tokens.dart` (re-export sạch từ `core/theme`, không tạo nguồn token thứ hai)
  - `mobile/lib/app/theme/app_theme.dart` (`AppTheme.build` gắn `typography` vào `ThemeData.extensions`, `textTheme`, `appBarTheme.titleTextStyle`)

---

## 1. Bảng ánh xạ 16 Semantic Text Styles & 15 Flutter `TextTheme` Slots

| Semantic Token (`tokens.json` v7.1.0) | Dart `context.appText.*` | Size / LineHeight | Weight | Tracking (`AppTypography`) | Flutter `TextTheme` Slot ánh xạ tường minh |
|---|---|---:|---:|---:|---|
| `display` | `display` | `32 / 40` (`1.250`) | `800` | `0.00` | `displayLarge`, `displayMedium`, `displaySmall` |
| `pageTitle` | `pageTitle` | `28 / 36` (`1.286`) | `800` | `-0.30` | `headlineLarge`, `headlineMedium` |
| `section` | `section` | `22 / 30` (`1.364`) | `800` | `0.00` | `titleLarge` |
| `subpageTitle` *(mới)* | `subpageTitle` | `21 / 28` (`1.333`) | `800` | `-0.15` | `headlineSmall` |
| `appBarTitle` *(mới)* | `appBarTitle` | `19 / 26` (`1.368`) | `800` | `-0.20` | `appBarTheme.titleTextStyle` |
| `cardTitle` | `cardTitle` | `18 / 25` (`1.389`) | `800` | `0.00` | `titleMedium` |
| `bodyEmphasis` | `bodyEmphasis` | `17 / 25` (`1.471`) | `700` | `0.00` | Truy cập trực tiếp qua `context.appText.bodyEmphasis` |
| `body` | `body` | `16 / 24` (`1.500`) | `400` | `0.00` | `bodyLarge` |
| `rowTitle` *(mới)* | `rowTitle` | `16 / 24` (`1.500`) | `700` | `0.00` | `titleSmall` |
| `formLabel` *(alias `label`)* | `formLabel` | `16 / 24` (`1.500`) | `600` | `0.00` | Truy cập trực tiếp qua `context.appText.formLabel` |
| `button` | `button` | `16 / 22` (`1.375`) | `800` | `+0.20` | `labelLarge` |
| `supporting` | `supporting` | `14 / 20` (`1.429`) | `500` | `0.00` | `bodyMedium` |
| `smallLabel` *(mới)* | `smallLabel` | `14 / 20` (`1.429`) | `600` | `0.00` | `labelMedium` |
| `caption` | `caption` | `12 / 18` (`1.500`) | `600` | `0.00` | `bodySmall` |
| `tab` | `tab` | `12 / 16` (`1.333`) | `700` | `0.00` | `labelSmall` |
| `financial` | `financial` | `26 / 34` (`1.308`) | `800` | `0.00` | Truy cập trực tiếp qua `context.appText.financial` |

- **Ngưỡng cứng mới trong `tokens.json` v7.1.0 & `AppTypography`:**
  - `minRoutineTextSize = 12` (`AppTypography.minRoutineTextSize`)
  - `minBodySize = 16` (`AppTypography.minBodySize`)
  - `paragraphGap.normal = 12`, `paragraphGap.long = 16`

---

## 2. Token Spacing, Breakpoints & Sizes bổ sung (`7.0.0` → `7.1.0`)

| Nhóm | Token JSON (`tokens.json` v7.1.0) | Hằng Dart (`app_tokens.dart`) | Giá trị (dp) | Mục đích |
|---|---|---|---:|---|
| Spacing | `spacing.paragraphNormal` | `AppSpacing.paragraphNormal` | `12` | Khoảng cách giữa 2 đoạn văn thường |
| Spacing | `spacing.paragraphLong` | `AppSpacing.paragraphLong` | `16` | Khoảng cách giữa 2 đoạn hướng dẫn/điều khoản dài |
| Spacing | `spacing.gridGap` | `AppSpacing.gridGap` | `12` | Khe hở chuẩn giữa các ô trong lưới 2–3 cột |
| Breakpoints | `breakpoints.wideMin` | `AppBreakpoints.wideMin` | `1200` | Mốc màn hình rộng/desktop/tablet ngang lớn |
| Sizes | `sizes.searchMinHeight` | `AppSizes.searchMinHeight` | `48` | Chiều cao tối thiểu chuẩn cho `AppSearchBar` (đạt >= 48dp hit target) |
| Sizes | `sizes.textAreaMinHeight` | `AppSizes.textAreaMinHeight` | `112` | Chiều cao tối thiểu vùng nhập ghi chú nhiều dòng |
| Sizes | `sizes.rowOneLineMinHeight` | `AppSizes.rowOneLineMinHeight` | `56` | Chiều cao tối thiểu hàng danh sách 1 dòng |
| Sizes | `sizes.rowTwoLineMinHeight` | `AppSizes.rowTwoLineMinHeight` | `72` | Chiều cao tối thiểu hàng danh sách 2 dòng |
| Sizes | `sizes.rowThreeLineMinHeight` | `AppSizes.rowThreeLineMinHeight` | `88` | Chiều cao tối thiểu hàng danh sách 3 dòng |
| Sizes | `sizes.dividerWidth` | `AppSizes.dividerWidth` | `1` | Độ dày đường kẻ mảnh phân tách hàng |
| Sizes | `sizes.focusRingWidth` / `focusRingOffset` | `AppSizes.focusRingWidth` / `focusRingOffset` | `2` / `2` | Viền tiêu điểm bàn phím/trợ năng |
| Sizes | `sizes.iconMetadata` / `iconFeature` | `AppSizes.iconMetadata` / `iconFeature` | `16` / `48` | Icon metadata phụ và khung icon tính năng |
| Sizes | `sizes.avatarCompact` | `AppSizes.avatarCompact` | `32` | Avatar thu gọn trong chip/tiêu đề phụ |
| Sizes | `sizes.dialogMaxWidthPhone` / `dialogMaxWidthWide` | `AppSizes.dialogMaxWidthPhone` / `dialogMaxWidthWide` | `400` / `560` | Bề rộng tối đa hộp thoại xác nhận trên điện thoại/tablet |
| Sizes | `sizes.gridTileMinWidthDefault` | `AppSizes.gridTileMinWidthDefault` | `140` | Bề rộng tối thiểu mỗi ô lối tắt lưới |

---

## 3. Shared Component Migration Log

| Thành phần | Trước | Sau | Ghi chú ảnh hưởng Golden |
|---|---|---|---|
| `AppSearchBar` (`lib/core/widgets/app_inputs.dart`) | Bọc Material `SearchBar` (ép `isDense: true` → `TextField` semantics rect chỉ cao 20dp @ 100%, 40dp @ 200%) | `Semantics(inputType: search)` + `TextField` với `OutlineInputBorder`, `TextAlignVertical.center`, `minHeight: AppSizes.searchMinHeight` (`48dp`), nút xóa `48×48dp` | 0 ảnh hưởng golden (`0.00%`); vượt `androidTapTargetGuideline` & `iOSTapTargetGuideline` trên 23 màn hình |
| `AppInlineErrorText` (`lib/core/widgets/app_states.dart`) + 9 sheet Kế toán | 11 lỗi `Text(_error!, style: TextStyle(color: error))` chỉ dùng màu đỏ | Component dùng chung có `Icons.error_outline_rounded` + `bodyMedium` + `Semantics(liveRegion: true)` | 0 ảnh hưởng golden |
| `TeacherCareFieldsSection` (`teacher_care_fields_section.dart:75`) | `TextButton.styleFrom(visualDensity: VisualDensity.compact)` | Gỡ `VisualDensity.compact`, kế thừa nút `minHeight: 48dp` của `AppTheme` | 0 ảnh hưởng golden |
| `LucianUnsavedBar` (`lucian_unsaved_bar.dart:95,115`) | `TextStyle(fontWeight: w800, fontSize: 12.5)` raw | `theme.textTheme.labelMedium?.copyWith(fontWeight: w800, color: ...)` (`14/20`) | 0 ảnh hưởng golden |
| `LucianConfirmDialog` (`lucian_confirm_dialog.dart:155,288`) | `titleLarge?.copyWith(fontSize: 18, fontWeight: w800)` | `theme.textTheme.titleMedium` (`18/25 w800`) | 0 ảnh hưởng golden |
| `LucianMorphBarChart` (`lucian_morph_bar_chart.dart:157,272`) & `GrowthChartCard` (`growth_chart_card.dart:241`) | Nhãn phụ `fontSize: 11` (`< 12sp`) | `labelSmall` (`12/16`) & `Nunito 12/16 w600` | 0 ảnh hưởng golden |
| `LucianChecklistCard` (`lucian_checklist_card.dart:319`) | Tag pill `"Còn 2"` dùng `fontSize: 11.5` (`< 12sp`) | `theme.textTheme.labelSmall?.copyWith(color: tagColor, fontWeight: w800)` (`12/16`) | **Cập nhật có chủ đích 2/14 golden** (`teacher_home_light.png` `0.08%`, `teacher_home_dark.png` `0.07%` — chỉ đúng vùng pill `"Còn 2"`) |

---

## 4. Decision Log — Các xung đột giữa Spec đề xuất v1.0 & Baseline v7.0.0 (Chờ PO duyệt)

Theo chỉ dẫn Mục 16.2 (*"không update golden hàng loạt để che regression"*) và Mục 18 (*"Nếu conflict giữa spec mới và hiện tại, ghi decision log để chủ dự án duyệt"*):

| Mã | Xung đột phát hiện | Cách xử lý an toàn hiện tại | Đề xuất cho đợt PO sign-off tiếp theo |
|---|---|---|---|
| **DEC-01** (`UI-M07`) | `AppRadius.input` = `12dp` trong khi `AppTheme.inputDecorationTheme` (v7.0.0) dùng `AppRadius.buttonRadius` = `14dp` | Giữ `AppRadius.buttonRadius` (`14dp`) trên `InputDecorationTheme` để bảo toàn pixel-perfect cho `login_light/dark.png` và toàn bộ form hiện tại | Chọn 1 phương án dứt điểm: (A) Đổi `InputDecorationTheme` sang `AppRadius.input = 12dp` và duyệt diff golden `login_*`, hoặc (B) Chính thức hóa `radius.input = 14` trong `tokens.json` v7.2.0 |
| **DEC-02** (`Typography.material2021()` tracking) | Spec đề xuất `letterSpacing = 0` trên `body`/`supporting`/`caption`/`rowTitle`/`smallLabel`/`tab`; còn `AppTheme._textTheme` v7.0.0 xây dựng trên `Typography.material2021().black.apply(...)` vốn mang sẵn tracking M3 (`0.1`–`0.5`) | `AppTypography` extension (`context.appText.*`) phát chính xác tracking của v7.1.0 (`0` / `-0.3` / `-0.15` / `-0.2` / `+0.2`), trong khi `AppTypography.toTextTheme()` kế thừa nền `Typography.material2021().black` + ghi đè tường minh `size/height/weight` cho đủ **15/15 slot** để giữ `0.00%` diff cho 12/14 golden hiện hữu | Khi PO duyệt đợt re-baseline typography toàn app, có thể chuyển `toTextTheme()` sang `letterSpacing` thuần của `AppTypography` và duyệt visual diff toàn bộ 14 golden |
| **DEC-03** (Nhãn trang trí/badge `< 12sp` bị ghim golden) | Còn 6 component hiển thị badge đếm/over-line/tab compact có `fontSize` `10`–`11.5sp` (`lucian_bell_button`, `lucian_notched_nav_bar`, `hn_status_cards`, `hn_management_layout`, `hn_quick_tile_grid`, `lucian_rolling_banner`) | Giữ nguyên trong đợt này để không thay đổi hàng loạt golden `parent_home`, `teacher_home`, `menu_teacher`, `notched_bar`, `components_teacher` mà chưa có duyệt thiết kế riêng | Đánh giá từng nhãn với Designer/PO: badge số đếm thuần trang trí (`10sp`) có thể miễn trừ nếu có semantics đầy đủ; các nhãn đọc (`10.5`–`11.5sp`) nâng lên `12sp` trong đợt re-baseline cùng `DEC-01`/`DEC-02` |
