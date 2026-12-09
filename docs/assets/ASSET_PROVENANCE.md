# Asset Provenance — Nguồn Gốc & Chuỗi Chuyển Đổi (`v0.2.5+7`)

- **Ngày cập nhật:** `2026-12-08` (`v0.2.5+7`)
- **Chi phí API trả phí bên ngoài đã phát sinh:** **`$0.00 USD`** (`GEMINI_API_KEY` và `RECRAFT_API_TOKEN` không cấu hình trong repo; `tools/asset_pipeline/cli.py generate` mặc định `--dry-run`, `0` secret trong lịch sử hay manifest).
- **Provenance tự động cho vector pipeline:** Toàn bộ `25` tài nguyên SVG trong [asset_manifest.json](../../design_sources/asset_manifest.json) lưu đầy đủ khối `provenance` (`jobId`, `cacheKey` SHA-256, `promptHash`, `sourceHash`, `conversionSteps`, `toolVersions`, `promotedAt`) và được kiểm chứng qua `tools/asset_pipeline/cli.py validate --all` & `cli.py registry --check --strict-unused`.

---

## 1. Phiên Bản Công Cụ Đã Khóa (Pinned Toolchain)

| Thành phần | Phiên bản thực tế | Lockfile |
|---|---|---|
| Python | `3.11.x` (qua `.venv`) | `mobile/tools/asset_pipeline/requirements.lock` |
| Pillow | `11.3.0` | `mobile/tools/asset_pipeline/requirements.lock` |
| VTracer (VisionCortex) | `0.6.15` | `mobile/tools/asset_pipeline/requirements.lock` |
| defusedxml | `0.7.1` | `mobile/tools/asset_pipeline/requirements.lock` |
| pytest | `8.4.2` | `mobile/tools/asset_pipeline/requirements.lock` |
| SVGO | `3.3.5` | `mobile/tools/asset_pipeline/package-lock.json` |
| `@resvg/resvg-js` | `2.6.x` | `mobile/tools/asset_pipeline/package-lock.json` |
| Flutter / Dart | `3.44.4` / `3.12.2` | `mobile/pubspec.lock` |
| `flutter_svg` | `2.5.1` | `mobile/pubspec.lock` |
| `vector_graphics` / `vector_graphics_compiler` | `1.3.1` / `1.3.7` | `mobile/pubspec.lock` |

---

## 2. Nguồn Gốc Từng Nhóm Tài Nguyên Đóng Gói (`144` Tệp)

1. **`25` SVG phẳng 2D (`AppAssets.allApproved` — `18,076 B`):**
   - `15` icon hình học thuần (`feature_*`, `care_*`, `avatar_placeholder`) sinh từ `tools/asset_pipeline/providers/local_vector.py` (`hoa-nang-geometric-v1`) → tối ưu qua `SVGO 3.3.5` → kiểm định `vector_graphics_compiler 1.3.7`.
   - `10` mascot & minh họa trạng thái (`mascot_sun`, `mascot_{wave,happy,sleeping,curious}`, `illustration_{school,empty_chat,empty_care,offline,error}`) chuyển đổi từ master sáng tác nội bộ qua `Pillow → VTracer 0.6.15 → SVGO 3.3.5`.
2. **`61` PNG thương hiệu, minh họa, mascot & pattern từ bộ `Hoa_Nang_App_Asset_Kit` (`assets/kit/{logos,illustrations,mascot,patterns}/*.png`):**
   - Bộ nhận diện gốc của dự án Kindexa (`19` logo lockup `512px`, `10` minh họa 3D Glass, `29` mascot 2D `256px`, `3` pattern seamless), kiểm chứng header PNG 8-byte trong `test/core/assets/hoa_nang_kit_png_test.dart`.
3. **`45` Icon Duotone 2D đồng bộ (`assets/kit/graphics/*.png` — `1,023,404 B`):**
   - Thiết kế chuẩn Duotone 2D tinh tế (Emerald `#1B7A46`, Deep Forest `#163A2C`, Mint `#DDF3E4`, Warm Amber `#E5A93B`) bằng công cụ tạo ảnh tích hợp **Antigravity `image-generator`**, tách nền alpha sạch bằng `Pillow` về chuẩn `192×192` RGBA có vùng đệm quang học đồng nhất.
   - Đã kiểm định `45/45` mã băm SHA-256 duy nhất (`0` ảnh trùng), hiển thị trên nền sứ `HnIconPod` với `cacheWidth` / `cacheHeight` theo DPR thiết bị để tối ưu bộ nhớ GPU/RAM.
4. **`8` Ảnh nền & Splash/Onboarding WebP (`assets/backgrounds/*.webp` — `674,576 B`):**
   - Nén chuẩn WebP từ bộ tranh gốc dự án Kindexa (`splash_welcome`, `onboarding_{school,play,love}`, `{light,dark}_{soft,cartoon}_1080x2400`).
5. **Tinh gọn gói cài đặt (`G4 / ASSET-01`):**
   - Đã gỡ các khai báo thư mục legacy dư thừa (`assets/mascot/`, `assets/graphics/`, `assets/patterns/`, các tệp nháp cũ trong `assets/branding/` & `assets/backgrounds/*.svg`) khỏi `pubspec.yaml`, loại bỏ `85` tệp không tham chiếu (`-546,924 B`) khỏi bundle biên dịch.
6. **Bảo mật & Quyền riêng tư:** Tuyệt đối không sử dụng ảnh trẻ em thật, tên học sinh thật, PII hay nhãn hiệu bên thứ ba trong bất kỳ prompt hay tệp đồ họa nào.
