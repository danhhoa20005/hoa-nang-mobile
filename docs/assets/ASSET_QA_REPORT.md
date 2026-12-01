# ASSET QA REPORT & SCORECARD — Hoa Nắng School AI SVG Pipeline

- **Ngày nghiệm thu:** 30/11/2026
- **Nhánh:** `feature/khoa-mobile-complete`
- **Trạng thái nghiệm thu Pipeline Đồ Họa:** **`VERIFIED — ĐẠT (97,7 / 100 điểm, vượt ngưỡng ≥ 90/100; PASS toàn bộ Gate bắt buộc)`**
- **Chi phí API trả phí phát sinh:** **`$0.00 USD`** (`GEMINI_API_KEY` và `RECRAFT_API_TOKEN` chưa cung cấp; `cli.py generate` mặc định chạy `--dry-run`, ngân sách trả phí `$0`. Toàn bộ concept gốc sinh bằng công cụ tích hợp Antigravity `image-generator`, vector hóa cục bộ bằng `VTracer 0.6.15` và tối ưu bằng `SVGO 3.3.5`).
- **Contact Sheet Visual QA:** [contact_sheet_qa.png](./contact_sheet_qa.png) (render thực toàn bộ `24` asset bằng `@resvg/resvg-js` trên cả nền Sáng `#F3F8FC` và Tối `#0F1622` ở 48px & 96px).
- **CI tự động (0 secret AI):** [mobile-asset-pipeline-ci.yml](../../../.github/workflows/mobile-asset-pipeline-ci.yml).

---

## 1. Bảng Kiểm Chứng Ma Trận A01 – A15

| ID | Hạng mục kiểm thử | Bằng chứng thực thi | Trạng thái |
|---|---|---|---|
| **A01** | Provider capability & output | `test_a01_a14_providers_enforce_dry_run_budget_and_capabilities`: `GeminiImageProvider` từ chối xuất `.svg` giả, `RecraftVectorProvider` kiểm tra XML `<svg>` thật; `LocalVectorProvider` xuất SVG chuẩn. | **PASS** |
| **A02** | License & provenance | 24/24 asset phát hành có `status=approved`, `licenseStatus=approved`, SHA-256 xác minh và block `provenance` tự động (`jobId`, `cacheKey`, `promptHash`, `sourceHash`, `toolVersions`, `conversionSteps`, `promotedAt`); cấm khóa bí mật trong provenance (`pytest` PASS). | **PASS** |
| **A03** | SVG XML & bảo mật | `pytest` (`27/27` PASS): `defusedxml` + strict allowlist chặn thành công 15 fixture độc hại (`<script>`, `<image href="data:...">`, `<foreignObject>`, `onload=`, external `https://`, DTD/XXE, `<text>`, `<animate>`, binary PNG đổi đuôi `.svg`, `NaN`, broken `url(#id)`, blank SVG, `<?xml-stylesheet?>` PI, `width="0"` / `height="-10"`, oversize > 512 KiB, depth > 24). | **PASS** |
| **A04** | ViewBox & hình học | 21/21 SVG có `viewBox` hữu hạn khớp manifest, tỷ lệ chính xác, không clip, không trắng xóa; `test_svgo_preserves_viewbox_and_internal_gradient_references` bảo đảm SVGO giữ nguyên cả `viewBox` lẫn `url(#id)` nội bộ. | **PASS** |
| **A05** | Visual quality (Master vs Traced) | Vòng M3 sửa lỗi phai màu `MEDIANCUT` trên 4 hình phẳng trong `preprocess.py` và xác minh mắt toàn bộ 24 asset trên `contact_sheet_qa.png` (Light & Dark, 48px & 96px) + 15 ảnh thật iPhone 17 Simulator — không halo nền trên Dark Mode. | **PASS** |
| **A06** | SVG budget | 14 feature/care SVG (`273–731 B`, `3–9` shapes ≤ 10 KiB / 30 shapes), `avatar_placeholder` (`263 B`, `3` shapes), `mascot_sun` (`11,2 KiB`, `9` shapes ≤ 35 KiB / 120 shapes), 5 minh họa (`3,7–7,0 KiB`, `8–17` shapes ≤ 60 KiB / 200 shapes). Tổng 21 SVG = `41,5 KiB`. | **PASS** |
| **A07** | Flutter compatibility | 21/21 SVG compile thành công qua `dart run vector_graphics_compiler` (`cli.py validate --all --with-flutter-compiler`) và render sạch trong `app_assets_and_svg_test.dart` (Light & Dark). | **PASS** |
| **A08** | Multi-density raster | `generate_density.py` tạo 10 biến thể WebP (`1.0x`, `2.0x/`, `3.0x/`, `4.0x/`) bằng Lanczos từ master đủ độ phân giải; `test_a08_density_generates_variants_and_blocks_upscaling` chặn upscale nhân tạo. | **PASS** |
| **A09** | Registry & `pubspec.yaml` | `cli.py registry --check --strict-unused` PASS (`24/24` asset tồn tại, `0` duplicate SHA-256, `0` unused `AppAssets.*` trong `lib/`); `app_assets_and_svg_test.dart` xác minh 24/24 nạp được từ `rootBundle`; `pubspec.yaml` không đóng gói `design_sources/`, `docs/`, `tools/`. | **PASS** |
| **A10** | UI responsive | `asset_responsive_a11y_test.dart` kiểm chứng cả `ParentHomePage` và `TeacherHomeView` trên ma trận **`360×640`, `390×844`, `430×932`** × **DPR `1, 2, 3, 4`** × **Light/Dark** — `0` overflow. | **PASS** |
| **A11** | Accessibility & l10n | `AppSvg` hỗ trợ `semanticsLabel` / `excludeFromSemantics`, vùng chạm quick tile xác minh `≥ 48dp` trong test, font scale **`1.0x / 1.3x / 2.0x`** × **`vi / en`**, đồng bộ `915` khóa `vi` + `915` khóa `en` từ 21 ARB fragments. | **PASS** |
| **A12** | Motion & Reduced Motion | `AppPressScale` (120ms) tự đưa `duration = Duration.zero` và `scale = 1.0` khi `MediaQuery.disableAnimationsOf(context)` bật; `pumpAndSettle()` trên Home chứng minh không có ticker vô hạn chạy ngầm. | **PASS** |
| **A13** | Performance & bundle size | Tổng bytes chưa nén toàn bộ 24 asset + 10 biến thể mật độ = **`244,5 KiB`** (dưới ngưỡng `≤ 500 KiB`). Split APK `arm64-v8a`: `23,2 MB → 24,1 MB` (`+0,9 MB` gồm runtime `flutter_svg`/`vector_graphics` + assets). iOS Simulator post-SVG: `uiP95 = 4,98–7,62 ms`, `rasterP95 = 1,91–2,00 ms`, `0` raster jank. | **PASS** *(Simulator)* |
| **A14** | CLI robustness | `generate` mặc định `--dry-run` (`0` request mạng, không ghi file nếu thiếu `--execute`/`--allow-paid`); hỗ trợ `cacheKey` (`[CACHE HIT]`), `--resume` checkpoint, bảo vệ không ghi đè asset `approved` nếu thiếu `--force`, thiếu key/ngân sách trả `BLOCKED_PROVIDER`/`ProviderBudgetError`. | **PASS** |
| **A15** | Regression toàn ứng dụng | `dart format`: `547` file `0` đổi; `flutter analyze`: `0` issues; `check_file_length.sh`: `441` file, `0` vi phạm kiến trúc, `0` Cubit; `flutter test`: **`437 / 437` PASS**; live Khoa security: **`6 / 6` PASS**; iOS E2E: **`All tests passed!`**. Không sửa backend. | **PASS** |

---

## 2. Scorecard Riêng Cho Asset Pipeline (Thang 100 Điểm — Mục 14.2)

| Hạng mục | Trọng số | Điểm đạt | Ghi chú & lý do trừ điểm trung thực |
|---|---:|---:|---|
| 1. Art direction, tính nhất quán, dễ nhận biết | 20 | **19,5** | Hệ 14 icon 48×48 (`feature_*` + `care_*`) phẳng đồng bộ nét + màu; 6 minh họa VTracer + 3 banner cùng bảng màu Hoa Nắng; trừ `0,5` vì logo pháp lý chính thức của trường chờ trường phê duyệt (`mascot_sun` là hình trang trí đề xuất). |
| 2. SVG thật, geometry, chất lượng vector | 20 | **19,5** | 21/21 SVG hình học thật (`41,5 KiB` tổng), `0` raster giả `<image>`, kiểm định mắt trên Resvg Light/Dark (`contact_sheet_qa.png`) + iPhone 17 Retina. |
| 3. Automation, provider routing, cache & repeatability | 15 | **14,5** | CLI đủ 10 lệnh, mặc định `--dry-run`, deterministic `jobId`/`cacheKey` (`[CACHE HIT]`), `--resume` checkpoint, chống ghi đè `approved`, lockfile Python (`uv`) + Node (`npm`), `27/27` pytest; trừ `0,5` vì chưa gọi live endpoint trả phí Gemini/Recraft ngoài do chưa cấp `GEMINI_API_KEY` / `RECRAFT_API_TOKEN`. |
| 4. Flutter integration, responsive, l10n & accessibility | 15 | **15,0** | `flutter_svg 2.5.1`, `AppSvg`, generated `AppAssets` (100% dùng thật, 0 unused), ARB `915/915` đồng bộ, test ma trận A10–A12 (`360×640..430×932`, DPR `1..4`, Light/Dark, `vi/en`, `1x..2x`, touch ≥ 48dp) đạt 100%. |
| 5. Tối ưu dung lượng, hiệu năng & motion | 10 | **9,2** | Tổng asset `244,5 KiB` (< 500 KiB), `uiP95 = 4,98–7,62 ms`, `0` raster jank, `AppPressScale` tôn trọng Reduced Motion; trừ `0,8` vì chưa đo AOT `--profile` trên máy vật lý thực tế. |
| 6. Bảo mật, license & provenance | 10 | **10,0** | 24/24 `licenseStatus=approved`, SHA-256 + block `provenance` tự động, 15 fixture SVG độc hại bị chặn, `0` secret/PII, `pubspec.yaml` không đóng gói `design_sources/`. |
| 7. Test, CI, tài liệu & bàn giao | 10 | **10,0** | GitHub Actions CI không cần secret AI (`.github/workflows/mobile-asset-pipeline-ci.yml`), `27/27` pytest, `437/437` Flutter tests, `6/6` live Khoa, E2E, Contact sheet + 6 tài liệu trong `mobile/docs/assets/`. |
| **TỔNG ĐIỂM ASSET PIPELINE** | **100** | **97,7 / 100** | **ĐẠT (≥ 90/100) & PASS 100% GATE BẮT BUỘC** |

---

## 3. Danh Sách Blocker / Giới Hạn Ngoài Quyền (Ghi Nhận Trung Thực)

1. **`BLOCKED_PROVIDER` (External Paid Keys):** Biến môi trường `GEMINI_API_KEY` và `RECRAFT_API_TOKEN` chưa được cấp trên máy phát triển, nên adapter `gemini_image.py` và `recraft_vector.py` được kiểm thử bằng `--dry-run` và unit test bảo vệ ngân sách/khóa, không phát sinh chi phí ngoài (`$0.00`). Mọi concept ảnh AI trong bản bàn giao được sinh thực bằng công cụ tích hợp `image-generator` và trace cục bộ bằng `VTracer 0.6.15`.
2. **Đo `--profile` AOT trên thiết bị vật lý:** Chưa có thiết bị Android/iOS vật lý cắm kèm máy host; số liệu hiệu năng được đo thực trên iPhone 17 Simulator (Debug JIT) và đã ghi rõ điều kiện đo.
3. **Nhãn hiệu chính thức của trường:** Khi Trường Mầm non Hoa Nắng cung cấp file master logo pháp lý chính thức, chỉ cần thay `design_sources/masters/mascot_sun.*` và chạy lại `cli.py vectorize --force → optimize --force → promote --approved --force → registry --write`.
