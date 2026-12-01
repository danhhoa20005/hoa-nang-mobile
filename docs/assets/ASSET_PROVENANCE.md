# Asset Provenance — Nguồn Gốc & Chuỗi Chuyển Đổi

- **Ngày ghi nhận:** 30/11/2026
- **Chi phí API trả phí bên ngoài đã phát sinh:** **`$0.00 USD`** (không gọi Gemini API trả phí hay Recraft API trả phí do `GEMINI_API_KEY` và `RECRAFT_API_TOKEN` không cấu hình; mặc định `cli.py generate` chạy `--dry-run`, ngân sách trả phí `$0`).
- **Provenance tự động:** Mọi tài nguyên đã duyệt trong `mobile/design_sources/asset_manifest.json` đều lưu block `provenance` gồm `jobId`, `cacheKey` (SHA-256 của prompt + source + styleVersion + vectorizeOptions + toolVersions), `promptHash`, `sourceHash`, `referenceHashes`, `conversionSteps`, `toolVersions` và `promotedAt` (không chứa API key, token hay PII).

---

## 1. Phiên Bản Công Cụ Đã Khóa (Pinned Toolchain)

| Thành phần | Phiên bản thực tế | Lockfile |
|---|---|---|
| Python | `3.11.15` (qua `uv`) | `mobile/tools/asset_pipeline/requirements.lock` |
| Pillow | `11.3.0` | `mobile/tools/asset_pipeline/requirements.lock` |
| VTracer (VisionCortex) | `0.6.15` | `mobile/tools/asset_pipeline/requirements.lock` |
| defusedxml | `0.7.1` | `mobile/tools/asset_pipeline/requirements.lock` |
| pytest | `8.4.2` | `mobile/tools/asset_pipeline/requirements.lock` |
| Node / npm | `v22.16.0` / `10.9.2` | `mobile/tools/asset_pipeline/package-lock.json` |
| SVGO | `3.3.5` | `mobile/tools/asset_pipeline/package-lock.json` |
| `@resvg/resvg-js` | `2.6.x` | `mobile/tools/asset_pipeline/package-lock.json` |
| Flutter / Dart | `3.44.4` / `3.12.2` | `mobile/pubspec.lock` |
| `flutter_svg` | `2.5.1` | `mobile/pubspec.lock` |
| `vector_graphics` / `vector_graphics_compiler` | `1.3.1` / `1.3.7` | `mobile/pubspec.lock` |

---

## 2. Nguồn Gốc Từng Nhóm Tài Nguyên

1. **15 SVG hình học (`feature_*`, `care_*`, `avatar_placeholder`):**
   - Sinh trực tiếp bằng mã hình học chuẩn trong `tools/asset_pipeline/providers/local_vector.py` (`model = hoa-nang-geometric-v1`).
   - Chuỗi xử lý: `generate --execute → validate_svg (pre) → SVGO 3.3.5 → validate_svg (post) → vector_graphics_compiler 1.3.7 → promote (SHA-256 + provenance)`.
2. **6 SVG minh họa & mascot (`mascot_sun`, `illustration_school`, `illustration_empty_chat`, `illustration_empty_care`, `illustration_offline`, `illustration_error`):**
   - Concept gốc sinh bằng công cụ tạo ảnh tích hợp **Antigravity `image-generator`** (lưu master bất biến tại `mobile/design_sources/masters/*.png`, prompt phiên bản hóa tại `mobile/design_sources/briefs/*.txt`).
   - Chuỗi xử lý: `image-generator concept → Pillow flood-fill alpha strip + optical padding → VTracer 0.6.15 (colormode=color, mode=spline, hierarchical=stacked) → viewBox normalization → validate_svg (pre) → SVGO 3.3.5 → validate_svg (post) → vector_graphics_compiler 1.3.7 → Resvg visual QA → promote (SHA-256 + provenance)`.
   - Ghi nhận vòng QA M3: ở lần trace đầu tiên, `MEDIANCUT` đã làm phai màu mái san hô/mặt trời/sóng Wi-Fi trên 4 hình phẳng; đã cập nhật `preprocess.py` (chỉ quantize pixel mờ đục hoặc tắt quantize với ảnh phẳng 4–5 màu) và re-vectorize đạt đúng sắc độ gốc.
3. **3 nhóm WebP đa mật độ (`hero_school_scene`, `explore_banner_bg`, `child_day_mascot`):**
   - Master sinh bằng **Antigravity `image-generator`**, lưu tại `mobile/design_sources/masters/*.webp`.
   - Chuỗi xử lý: `generate_density.py` (Lanczos downscale không upscale sang `1.0x`, `2.0x/`, `3.0x/`, `4.0x/`, WebP quality 90, kiểm soát ngưỡng byte/biến thể và ghi nhận RGBA decode memory).
4. **Dữ liệu cá nhân & bảo mật:** Không gửi bất kỳ ảnh thật học sinh, tên thật, PII hay secret nào tới bất kỳ công cụ tạo ảnh nào.
