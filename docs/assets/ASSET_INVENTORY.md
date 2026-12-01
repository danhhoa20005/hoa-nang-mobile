# Asset Inventory — Hoa Nắng School (24 Approved Assets)

Nguồn sự thật duy nhất: [asset_manifest.json](../../design_sources/asset_manifest.json) · Registry Dart sinh tự động: [app_assets.dart](../../lib/core/assets/app_assets.dart).

- **Tổng tài nguyên đóng gói (24 asset / 100% đang được tham chiếu trong `lib/`, 0 unused, 0 duplicate):**
  - `21` SVG vector thuần: **`42,529 B` (`41,5 KiB`)**
  - `3` nhóm WebP đa mật độ (`10` biến thể): **`207,798 B` (`202,9 KiB`)**
  - **Tổng dung lượng chưa nén:** **`250,327 B` (`244,5 KiB`)** (thấp hơn rất nhiều so với ngưỡng `≤ 500 KiB`).

---

## 1. Bộ Icon Chức Năng, Chăm Sóc & Placeholder Vector Thuần (`15` SVG — tổng `6,4 KiB`)

| ID | Đường dẫn đóng gói | ViewBox | Dung lượng | Shapes / Cmds | Nơi sử dụng |
|---|---|---|---:|---:|---|
| `feature_attendance` | `assets/icons/features/attendance.svg` | `0 0 48 48` | `501 B` | `6 / 8` | Parent Home, Teacher Home |
| `feature_daily_care` | `assets/icons/features/daily_care.svg` | `0 0 48 48` | `428 B` | `4 / 3` | Parent Home, Teacher Home |
| `feature_pickup` | `assets/icons/features/pickup.svg` | `0 0 48 48` | `731 B` | `9 / 12` | Parent Home, Teacher Home |
| `feature_nutrition` | `assets/icons/features/nutrition.svg` | `0 0 48 48` | `448 B` | `6 / 9` | Parent Home, Teacher Home |
| `feature_tuition` | `assets/icons/features/tuition.svg` | `0 0 48 48` | `557 B` | `7 / 11` | Parent Home |
| `feature_health` | `assets/icons/features/health.svg` | `0 0 48 48` | `360 B` | `3 / 4` | Parent Home |
| `feature_leave` | `assets/icons/features/leave.svg` | `0 0 48 48` | `484 B` | `6 / 2` | Parent Home |
| `feature_feedback` | `assets/icons/features/feedback.svg` | `0 0 48 48` | `330 B` | `4 / 12` | Parent Home |
| `feature_announcements` | `assets/icons/features/announcements.svg` | `0 0 48 48` | `377 B` | `5 / 9` | Teacher Home |
| `feature_staff_timekeeping` | `assets/icons/features/staff_timekeeping.svg` | `0 0 48 48` | `443 B` | `5 / 4` | Teacher Home |
| `care_meal` | `assets/icons/care/meal.svg` | `0 0 48 48` | `407 B` | `5 / 9` | `ParentTodayRibbonSection`, `CareContentCard` |
| `care_sleep` | `assets/icons/care/sleep.svg` | `0 0 48 48` | `398 B` | `4 / 2` | `ParentTodayRibbonSection`, `CareContentCard` |
| `care_activity` | `assets/icons/care/activity.svg` | `0 0 48 48` | `273 B` | `3 / 4` | `ParentTodayRibbonSection`, `CareContentCard` |
| `care_health` | `assets/icons/care/health.svg` | `0 0 48 48` | `424 B` | `4 / 3` | `CareContentCard` (Sổ chăm sóc) |
| `avatar_placeholder` | `assets/illustrations/avatar_placeholder.svg` | `0 0 64 64` | `263 B` | `3 / 6` | `AppAvatar` fallback khi trống tên |

---

## 2. Mascot & Minh Họa Vector Từ Nano Banana → VTracer → SVGO (`6` SVG — tổng `35,3 KiB`)

| ID | Đường dẫn đóng gói | ViewBox | Dung lượng | Shapes / Cmds | Nơi sử dụng |
|---|---|---|---:|---:|---|
| `mascot_sun` | `assets/branding/mascot_sun.svg` | `0 0 128 128` | `11,2 KiB` | `9 / 498` | `BrandMark`, `LoginPage`, `StorybookHeroBanner` |
| `illustration_school` | `assets/illustrations/school.svg` | `0 0 256 192` | `4,8 KiB` | `10 / 229` | `ChildScope` / `ClassScope` empty state |
| `illustration_empty_chat` | `assets/illustrations/empty_chat.svg` | `0 0 256 192` | `3,7 KiB` | `12 / 139` | `ConversationsPage` empty state |
| `illustration_empty_care` | `assets/illustrations/empty_care.svg` | `0 0 256 192` | `3,7 KiB` | `10 / 190` | `ParentCareBookPage` empty state |
| `illustration_offline` | `assets/illustrations/offline.svg` | `0 0 256 192` | `4,9 KiB` | `8 / 260` | `AppErrorState` (`NetworkFailure`/`TimeoutFailure`) |
| `illustration_error` | `assets/illustrations/error.svg` | `0 0 256 192` | `7,0 KiB` | `17 / 284` | `AppErrorState` (các lỗi nghiệp vụ/server khác) |

---

## 3. Banner & Minh Họa Màu Nước Đa Mật Độ WebP (`3` nhóm / `10` biến thể — tổng `202,9 KiB`)

Giữ định dạng WebP đa mật độ theo Mục 4.3 & Mục 11 (không ép minh họa màu nước giàu chuyển sắc sang SVG hàng nghìn path):

| ID | Logic size | Biến thể mật độ (không upscale) | Dung lượng biến thể | RGBA decode RAM (3x/4x) |
|---|---|---|---|---|
| `hero_school_scene` | `360×200` | `1.0x` (`7,4 KiB`), `2.0x` (`17,7 KiB`), `3.0x` (`32,5 KiB`) | `57,6 KiB` | `2,5 MiB` (3x) |
| `explore_banner_bg` | `360×168` | `1.0x` (`13,9 KiB`), `2.0x` (`39,7 KiB`), `3.0x` (`73,1 KiB`) | `126,7 KiB` | `2,1 MiB` (3x) |
| `child_day_mascot` | `64×64` | `1.0x` (`1,3 KiB`), `2.0x` (`3,3 KiB`), `3.0x` (`5,7 KiB`), `4.0x` (`8,4 KiB`) | `18,6 KiB` | `256 KiB` (4x) |

## 4. Icon Điều Hướng & Trạng Thái Giữ Nguyên

- Icon điều hướng (`NavigationBar` 5 tab Phụ huynh & 5 tab Giáo viên) và icon trạng thái (`StatusPresentation`) tiếp tục sử dụng **Material Icons** (Apache-2.0, đi kèm Flutter SDK) — không gọi AI sinh lại theo quy tắc Mục 2 & Mục 5.
