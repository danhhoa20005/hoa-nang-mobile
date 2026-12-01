# Hướng Dẫn Vận Hành Pipeline Đồ Họa (ASSET_PIPELINE_GUIDE)

Tài liệu dành cho Designer & Developer để tạo mới, tối ưu, kiểm định và đưa tài nguyên SVG/WebP vào ứng dụng Flutter mà không phá vỡ quy chuẩn bảo mật hay kiến trúc.

---

## 1. Cài Đặt Môi Trường Cục Bộ (1 Lần)

```bash
cd mobile/tools/asset_pipeline
uv venv .venv
uv pip install --python .venv/bin/python -r requirements.lock
npm ci
```

*(Thư mục `.venv/`, `node_modules/`, `design_sources/candidates/` — kể cả `.pipeline_checkpoint.json` — và `design_sources/previews/` đã nằm trong `mobile/.gitignore` — tuyệt đối không commit).*

---

## 2. Quy Trình Thêm / Cập Nhật Asset Mới

1. **Khai báo trong `mobile/design_sources/asset_manifest.json`:**
   - Thêm mục mới với `id` dạng `snake_case`, `output` nằm dưới `assets/...`, `logicalSize`, `viewBox` (nếu SVG), ngân sách `maxBytes` / `maxDrawables`, `status: "planned"`, `licenseStatus: "pending"`.
   - Thêm prompt vào `mobile/design_sources/briefs/<id>.txt`.
2. **Xem kế hoạch & ước tính chi phí (mặc định `--dry-run`, 0 request mạng):**
   ```bash
   cd mobile
   tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py inventory
   tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py plan --pilot --dry-run
   ```
3. **Sinh hoặc đưa master vào `design_sources/masters/`:**
   - Mặc định `generate` chạy ở chế độ an toàn `--dry-run` (không ghi file, không gọi API). Để xuất icon hình học cục bộ vào `candidates/`:
     ```bash
     tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py generate --ids feature_attendance --execute --resume
     ```
   - Nếu dùng API trả phí đã được chủ dự án cấp quyền & biến môi trường (`GEMINI_API_KEY` / `RECRAFT_API_TOKEN`):
     ```bash
     tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py generate \
       --ids <asset_id> --allow-paid --budget-usd 0.50 --resume
     ```
4. **Vectorize (raster → SVG thuần bằng VTracer) & Tối ưu (SVGO + Sanitizer):**
   *(Tự động skip `[CACHE HIT]` nếu input/prompt/style/toolVersions không đổi; thêm `--force` để chạy lại).*
   ```bash
   tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py vectorize --pending
   tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py optimize --all
   ```
   *(Với ảnh banner/minh họa màu nước giữ raster đa mật độ, chạy `cli.py density --all` để sinh `1.0x`, `2.0x/`, `3.0x/` không upscale).*
5. **Duyệt bản quyền (`licenseStatus: "approved"`), Promote, Kiểm định & Chụp Contact Sheet:**
   *(Mặc định `promote` bảo vệ asset đã `approved` khỏi bị ghi đè ngoài ý muốn; chỉ ghi đè khi truyền `--force`).*
   ```bash
   tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py promote --approved
   tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py validate --all --with-flutter-compiler
   tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py preview --all --output docs/assets/contact_sheet_qa.png
   ```
6. **Cập nhật Registry Dart tự động:**
   ```bash
   tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py registry --write
   ```

---

## 3. Lệnh Kiểm Tra CI (Không Cần API Key AI)

Đã tự động hóa qua GitHub Actions tại [`.github/workflows/mobile-asset-pipeline-ci.yml`](../../../.github/workflows/mobile-asset-pipeline-ci.yml). Chạy cục bộ tương đương:

```bash
cd mobile
tools/asset_pipeline/.venv/bin/pytest tools/asset_pipeline/tests -v
tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py validate --all --with-flutter-compiler
tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py registry --check --strict-unused
dart format --output=none --set-exit-if-changed lib test integration_test test_driver tools
flutter analyze --fatal-infos --fatal-warnings
bash tools/check_file_length.sh
flutter test -r compact
```
