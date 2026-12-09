# Asset Inventory — Kindexa (`144` Bundled Assets · `v0.2.5+7`)

- **Ngày cập nhật:** `2026-12-08` (`v0.2.5+7`)
- **Nguồn sự thật:**
  - Pipeline SVG: [asset_manifest.json](../../design_sources/asset_manifest.json) → [app_assets.dart](../../lib/core/assets/app_assets.dart) (`25` SVG phẳng 2D đã duyệt).
  - Bộ Kit PNG & Duotone 2D: [hoa_nang_kit_assets.dart](../../lib/core/assets/hoa_nang_kit_assets.dart) (`106` PNG) & [brand_mark.dart](../../lib/features/auth/presentation/widgets/brand_mark.dart) (`8` WebP nền/onboarding).
- **Tổng tài nguyên đóng gói trong `pubspec.yaml` (`144` tệp — đã loại `85` tệp SVG/PNG legacy không tham chiếu khỏi gói cài đặt, tiết kiệm `546,924 B`):**
  - `25` SVG vector thuần (`AppAssets.allApproved`): **`18,076 B` (`17.7 KiB`)**
  - `106` PNG (`HoaNangKitAssets.allPngAssets`): **`4,208,483 B` (`4.01 MiB`)**
  - `8` WebP nền & minh họa Splash/Onboarding: **`674,576 B` (`658.8 KiB`)**
  - `5` phông chữ `Nunito` (`400/500/600/700/800`): **`627,596 B` (`612.9 KiB`)** (kèm `assets/fonts/OFL.txt` kiểm định chuỗi cung ứng)
  - **Tổng dung lượng tài nguyên đóng gói chưa nén:** **`5,528,731 B` (`5.27 MiB`)**

---

## 1. Bộ Vector SVG Phẳng 2D Thuần (`25` SVG — `18,076 B`)

Được kiểm định tự động qua `tools/asset_pipeline/cli.py validate --all`, `cli.py registry --check --strict-unused` và `test/core/assets/app_assets_and_svg_test.dart` (`0` `<image>`, `0` `<script>`, `0` `<text>`, `0` gradient):

| Nhóm | Số lượng | Đường dẫn | Nơi sử dụng |
|---|---:|---|---|
| Icon tính năng (`feature_*`) | `10` | `assets/icons/features/*.svg` | Lối tắt nghiệp vụ & ánh xạ fallback `AppSvg` |
| Icon sổ chăm sóc (`care_*`) | `4` | `assets/icons/care/{meal,sleep,activity,health}.svg` | `ParentTodayRibbonSection`, `CareContentCard` |
| Mascot biểu cảm SVG (`mascot_*`) | `5` | `assets/branding/mascot_sun.svg`, `assets/illustrations/mascot/{wave,happy,sleeping,curious}.svg` | `HnMascot`, `BrandMark`, trạng thái rỗng |
| Minh họa trạng thái (`illustration_*`, `avatar_placeholder`) | `6` | `assets/illustrations/{avatar_placeholder,school,empty_chat,empty_care,offline,error}.svg` | `AppAvatar`, `AppErrorState`, `ConversationsPage`, `ParentCareBookPage` |

---

## 2. Bộ Kit PNG Thương Hiệu & `45` Icon Duotone 2D (`106` PNG — `4,208,483 B`)

Được kiểm chứng chữ ký PNG 8-byte và độ phủ ánh xạ `AppAssets -> HoaNangKitAssets.resolvePng` tại `test/core/assets/hoa_nang_kit_png_test.dart`:

| Nhóm | Số lượng | Đường dẫn | Dung lượng | Ghi chú kiểm toán |
|---|---:|---|---:|---|
| Logo & Brand Lockups (`512px`) | `19` | `assets/kit/logos/*.png` | `~612 KiB` | Light / Dark / Mono Green / Mono White / Mono Black |
| Minh họa 3D Glass & Reference | `10` | `assets/kit/illustrations/*.png` | `~1.92 MiB` | `BrandMark`, `LoginPage`, `BrandKitPage` |
| Mascot 2D biểu cảm & trạng thái (`256px`) | `29` | `assets/kit/mascot/*.png` | `~615 KiB` | Gồm `1` cặp alias có chủ đích (`searching.png` ≡ `state_no_results.png`) |
| **Icon nghiệp vụ & sticker Duotone 2D (`192px`)** | **`45`** | `assets/kit/graphics/*.png` | **`1,023,404 B`** | **`45/45` mã băm SHA-256 phân biệt (`0` trùng lặp)**; bảng màu Emerald `#1B7A46` + Forest `#163A2C` + Warm Amber `#E5A93B` đồng bộ trên `HnIconPod` |
| Họa tiết lặp seamless (`patterns`) | `3` | `assets/kit/patterns/{sprout,flower,cloud}_tile.png` | `~85 KiB` | Họa tiết nền thẻ thương hiệu & `BrandKitPage` |

---

## 3. Ảnh Nền & Minh Họa Splash / Onboarding WebP (`8` WebP — `674,576 B`)

| Tệp đóng gói | Dung lượng | Nơi sử dụng |
|---|---:|---|
| `assets/backgrounds/splash_welcome.webp` | `51,604 B` | `SplashPage`, `BrandKitPage` |
| `assets/backgrounds/onboarding_school.webp` | `141,490 B` | `OnboardingPage` (Slide 1), `BrandKitPage` |
| `assets/backgrounds/onboarding_play.webp` | `142,968 B` | `OnboardingPage` (Slide 2), `BrandKitPage` |
| `assets/backgrounds/onboarding_love.webp` | `158,392 B` | `OnboardingPage` (Slide 3), `BrandKitPage` |
| `assets/backgrounds/light_soft_1080x2400.webp` | `33,384 B` | `LoginPage` (Light), `golden_screens_test.dart` |
| `assets/backgrounds/dark_soft_1080x2400.webp` | `41,628 B` | `LoginPage` (Dark), `golden_screens_test.dart` |
| `assets/backgrounds/light_cartoon_1080x2400.webp` | `54,616 B` | `HoaNangBrandAssets`, `BrandKitPage` |
| `assets/backgrounds/dark_cartoon_1080x2400.webp` | `50,494 B` | `HoaNangBrandAssets`, `BrandKitPage` |

---

## 4. Phông Chữ & Biểu Tượng Hệ Thống (`5` TTF — `627,596 B`)

- **Phông chữ `Nunito` (`Regular 400`, `Medium 500`, `SemiBold 600`, `Bold 700`, `ExtraBold 800`):** đóng gói offline 100% trong `assets/fonts/` (không tải font qua mạng lúc runtime), kèm giấy phép gốc `assets/fonts/OFL.txt`.
- **Icon điều hướng thanh đáy & trạng thái:** sử dụng **Material Icons** đi kèm Flutter SDK (Apache-2.0) với chế độ `flutter build ... --tree-shake-icons` mặc định trên bản release.
