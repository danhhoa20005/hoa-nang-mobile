# ASSET MANIFEST — Sunny Garden Assets & Bundled Fonts (Manifesto §7 & §19.1)

- **Nguồn sự thật máy đọc (JSON):** [`design_sources/asset_manifest.json`](../../design_sources/asset_manifest.json)
- **Registry Dart sinh tự động:** [`lib/core/assets/app_assets.dart`](../../lib/core/assets/app_assets.dart) (kiểm tra CI bằng `cli.py registry --check --strict-unused`)
- **Contact Sheet Visual QA:** [`docs/assets/contact_sheet_qa.png`](../assets/contact_sheet_qa.png)
- **Hồ sơ chi tiết pipeline đồ họa:** [`docs/assets/ASSET_INVENTORY.md`](../assets/ASSET_INVENTORY.md), [`ASSET_PROVENANCE.md`](../assets/ASSET_PROVENANCE.md), [`ASSET_LICENSES.md`](../assets/ASSET_LICENSES.md), [`ASSET_QA_REPORT.md`](../assets/ASSET_QA_REPORT.md) (`97,7 / 100`).

---

## 1. Tài Nguyên Đồ Họa Đóng Gói (`24` Approved Assets — `244,5 KiB` tổng)

| Nhóm | Số lượng | Định dạng | Tổng dung lượng | License | Trạng thái QA |
|---|---:|---|---:|---|---|
| Icon chức năng (`assets/icons/features/*.svg`) | 10 | Pure SVG (`48×48`) | `4,6 KiB` | First-party (`approved`) | PASS (SVGO + `vector_graphics_compiler`) |
| Icon chăm sóc (`assets/icons/care/*.svg`) | 4 | Pure SVG (`48×48`) | `1,5 KiB` | First-party (`approved`) | PASS (SVGO + `vector_graphics_compiler`) |
| Placeholder avatar (`assets/illustrations/avatar_placeholder.svg`) | 1 | Pure SVG (`64×64`) | `0,3 KiB` | First-party (`approved`) | PASS (không dùng ảnh trẻ thật) |
| Mascot & minh họa (`assets/branding/`, `assets/illustrations/`) | 6 | Pure SVG (`128²` / `256×192`) | `35,3 KiB` | Antigravity `image-generator` + VTracer (`approved`) | PASS (Visual QA Light/Dark + `.vec`) |
| Banner & mascot màu nước (`assets/images/` + `2.0x/3.0x/4.0x`) | 3 (`10` biến thể) | WebP đa mật độ | `202,9 KiB` | Antigravity `image-generator` (`approved`) | PASS (Lanczos không upscale) |

## 2. Font Thương Hiệu Bundle Nội Bộ (`assets/fonts/`)

| Tệp font | Trọng lượng | Dung lượng | Nguồn & Giấy phép | Hỗ trợ tiếng Việt |
|---|---|---:|---|---|
| `assets/fonts/Nunito-Regular.ttf` | 400 | `123 KiB` | Google Fonts Nunito v32 — **SIL Open Font License 1.1** (`assets/fonts/OFL.txt`) | Đầy đủ dấu tiếng Việt + `₫` |
| `assets/fonts/Nunito-Medium.ttf` | 500 | `123 KiB` | Google Fonts Nunito v32 — SIL OFL 1.1 | Đầy đủ dấu tiếng Việt + `₫` |
| `assets/fonts/Nunito-SemiBold.ttf` | 600 | `123 KiB` | Google Fonts Nunito v32 — SIL OFL 1.1 | Đầy đủ dấu tiếng Việt + `₫` |
| `assets/fonts/Nunito-Bold.ttf` | 700 | `123 KiB` | Google Fonts Nunito v32 — SIL OFL 1.1 | Đầy đủ dấu tiếng Việt + `₫` |
| `assets/fonts/Nunito-ExtraBold.ttf` | 800 | `122 KiB` | Google Fonts Nunito v32 — SIL OFL 1.1 | Đầy đủ dấu tiếng Việt + `₫` |

## 3. Lưu Ý Phê Duyệt Thương Hiệu & Bên Thứ Ba

- **Logo chính thức của trường:** `mascot_sun.svg` là hình trang trí đề xuất theo hướng Sunny Garden, **chưa** thay thế logo pháp lý chính thức cho đến khi Trường Mầm non Hoa Nắng phê duyệt.
- **Material Icons:** Apache License 2.0 (tích hợp sẵn Flutter SDK). Không sử dụng SF Symbols hoặc asset không rõ bản quyền.
- **Không đóng gói nguồn thô:** `design_sources/`, `tools/`, `docs/` không xuất hiện trong `pubspec.yaml` (được kiểm tra tự động bởi `cli.py registry --check`).
