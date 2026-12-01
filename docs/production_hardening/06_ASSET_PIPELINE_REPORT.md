# 06 — Báo cáo Asset Pipeline & Chuỗi cung ứng (Asset Pipeline Report)

## 1. Sửa lỗi chặn CI `HN-R01` (P0)

- **Nguyên nhân gốc:** File `mobile/tools/asset_pipeline/requirements.lock` trước hardening có dòng `-e file:///Users/MAC/Developer/school-management-mobile/mobile/tools/asset_pipeline`, khiến `pip install -r tools/asset_pipeline/requirements.lock` trên GitHub Actions runner (`run 46564923093`) thất bại vì đường dẫn cục bộ không tồn tại.
- **Bản sửa (`0c91e7f`):**
  - Loại bỏ hoàn toàn đường dẫn `file://` và `-e` cục bộ khỏi `requirements.lock`; chỉ giữ 8 gói ngoài đã khóa phiên bản cố định (`defusedxml==0.7.1`, `iniconfig==2.3.1`, `packaging==26.4`, `pillow==11.3.0`, `pluggy==1.7.0`, `pygments==2.21.0`, `pytest==8.4.2`, `vtracer==0.6.15`).
  - Bổ sung test hồi quy `test_t_r01_01_requirements_lock_has_no_local_paths` (`T-R01-01`) trong `tools/asset_pipeline/tests/test_asset_pipeline.py` chặn mọi dòng chứa `file://`, `/Users/`, `/home/`, `C:\`, hoặc `-e `.
  - Xác minh thực tế bằng môi trường ảo sạch `uv venv` + `uv pip install -r tools/asset_pipeline/requirements.lock` → cài đặt sạch và chạy `pytest` thành công.

## 2. Kết quả chạy đầy đủ cổng kiểm định Asset Pipeline

| Cổng kiểm định | Lệnh thực chạy | Kết quả |
|---|---|---|
| Python unit & security tests | `tools/asset_pipeline/.venv/bin/python -m pytest tools/asset_pipeline/tests -v` | **PASS (`28/28` in `2.60s`)** |
| SVG sanitizer + manifest + Flutter `.vec` compiler | `cli.py validate --all --with-flutter-compiler` | **PASS (`24/24`: `21` pure SVG `.vec` + `3` multi-density WebP)** |
| Registry đồng bộ & chống asset thừa | `cli.py registry --check --strict-unused` | **PASS (`lib/core/assets/app_assets.dart` up-to-date, `0` unused)** |
| Kiểm tra lỗ hổng Node/SVGO | `npm audit --prefix tools/asset_pipeline --json` | **PASS (`0` vulnerabilities across `32` packages)** |
| Kiểm tra Flutter runtime & visual QA | `test/core/assets/asset_visual_qa_test.dart`, `test/app/golden_screens_test.dart` | **PASS (`rootBundle`, DPR `1..4`, Light/Dark, `vi`/`en`, `1x..2x`, `4` golden PNG)** |

## 3. Kiểm soát bản quyền & bảo mật asset

- **21 SVG thuần:** Không chứa `<script>`, `<foreignObject>`, `<image>` nhúng base64, event handler, URL ngoài, DTD/XXE, `<text>`, hay SMIL animate (được kiểm tra tự động trong `test_a03_rejects_malicious_or_invalid_svg_fixtures`).
- **3 WebP đa mật độ:** `hero_school_scene` (`1x/2x/3x`), `explore_banner_bg` (`1x/2x/3x`), `child_day_mascot` (`1x/2x/3x/4x`), tổng dung lượng toàn bộ asset `244.5 KiB`.
- **Font Nunito v32:** Đóng gói tĩnh `400`–`800` kèm giấy phép `mobile/assets/fonts/OFL.txt` (SIL Open Font License 1.1).
- **Không đóng gói khóa API tạo ảnh:** Công cụ AI chỉ là build-time tooling, mặc định `--dry-run`, không tồn tại trong APK/IPA.
