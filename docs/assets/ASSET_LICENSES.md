# Asset Licenses & Third-Party Notices (`v0.2.5+7`)

- **Ngày rà soát:** `2026-12-08` (`v0.2.5+7`)
- **Gate bắt buộc:** `100%` tài nguyên đóng gói trong bản phát hành (`144/144` tệp gồm `25` SVG + `106` PNG + `8` WebP + `5` TTF) có nguồn gốc và giấy phép rõ ràng (`licenseStatus = approved`); tệp giấy phép phông chữ `assets/fonts/OFL.txt` được kiểm tra tự động bởi `python3 tools/verify_supply_chain.py`.

---

## 1. Tình Trạng Bản Quyền Từng Nhóm Asset Đóng Gói

| Nhóm tài nguyên | Số lượng | Nguồn gốc | Giấy phép / Quyền sử dụng | Lưu ý thương mại & Store |
|---|---:|---|---|---|
| Vector SVG phẳng 2D (`AppAssets.allApproved`) | `25` | First-party (`local_vector.py` & Antigravity `image-generator` + `VTracer`) | Tài nguyên gốc thuộc dự án Kindexa (`approved`) | Tự do phân phối thương mại trên Android & iOS; không chứa `<image>` hay thương hiệu bên thứ ba. |
| Bộ Kit PNG thương hiệu, mascot & pattern (`assets/kit/{logos,illustrations,mascot,patterns}/`) | `61` | First-party (`Hoa_Nang_App_Asset_Kit`) | Tài nguyên gốc thuộc dự án Kindexa (`approved`) | Pháp nhân chủ quản xác nhận đăng ký nhãn hiệu "Kindexa" trước khi nộp Store (`APL-09` / `DEP-08`). |
| Bộ Icon nghiệp vụ & sticker Duotone 2D (`assets/kit/graphics/*.png`) | `45` | First-party (Antigravity `image-generator` + `Pillow` alpha pipeline) | Tài nguyên sáng tạo gốc cho dự án (`approved`) | `45/45` tệp SHA-256 duy nhất; không mô phỏng biểu tượng độc quyền của hệ điều hành hay ứng dụng bên thứ ba. |
| Ảnh nền & Splash/Onboarding (`assets/backgrounds/*.webp`) | `8` | First-party (`Hoa_Nang_App_Asset_Kit` & bộ minh họa mầm non dự án) | Tài nguyên gốc thuộc dự án Kindexa (`approved`) | Không chứa hình chụp trẻ em thật. |
| Phông chữ `Nunito` (`assets/fonts/Nunito-*.ttf`) | `5` | Vernon Adams, Cyreal, Jacques Le Bailly (Google Fonts) | **SIL Open Font License 1.1** (`assets/fonts/OFL.txt`) | Cho phép nhúng miễn phí trong ứng dụng thương mại kèm văn bản giấy phép `OFL.txt`. |
| Material Design Icons | SDK | Flutter SDK (`uses-material-design: true`) | **Apache License 2.0** | Tự động tree-shake trên bản release. |

---

## 2. Giấy Phép Công Cụ Build-Time & Runtime Dependencies

| Công cụ / Thư viện | Phạm vi | Giấy phép |
|---|---|---|
| `flutter_svg`, `vector_graphics`, `vector_graphics_compiler` | Flutter runtime / dev | MIT / BSD-3-Clause |
| `VTracer` (`vtracer==0.6.15`) | Build-time local CLI only (không đóng gói vào APK/AAB/IPA) | MIT / Apache-2.0 |
| `Pillow` (`pillow==11.3.0`) | Build-time local CLI only | MIT-CMU |
| `defusedxml` (`0.7.1`) | Build-time local CLI only | PSF-2.0 |
| `SVGO` (`3.3.5`) | Build-time local CLI only | MIT |
| `@resvg/resvg-js` (`2.6.x`) | Build-time local QA preview only | MPL-2.0 |

---

## 3. Quy Tắc Khi Bổ Sung Tài Nguyên Mới

- Mọi SVG mới phải đi qua `tools/asset_pipeline/cli.py validate --all` và `cli.py registry --check --strict-unused`.
- Mọi PNG trong `HoaNangKitAssets` phải đi qua kiểm thử chữ ký header và độ phủ tại `test/core/assets/hoa_nang_kit_png_test.dart`.
- Không đóng gói cả thư mục chứa tệp nháp chưa dùng vào `pubspec.yaml`; luôn rà soát số tệp đóng gói thực tế trước khi phát hành.
