---
name: flutter-quality-gates
description: >-
  Use when running Automated Quality Gates, installing or debugging pre-commit hooks,
  interpreting check_architecture.dart or check_quality_metrics.dart failures, or
  tightening tools/quality_baseline.json in mobile/.
---

# Quy trình Vận hành Cổng Chất lượng Tự động (Quality Gates)

Hướng dẫn chạy, chẩn đoán và siết chặt hệ thống cổng kiểm tra tự động trong `mobile/tools/`, `.githooks/` và `.github/workflows/mobile-quality-gates.yml`.

## Bản đồ cổng kiểm tra

| Cổng | Tệp thực thi | Chặn lỗi gì |
|---|---|---|
| **1. Format** | `dart format -l 120 --output=none --set-exit-if-changed ...` | Sai định dạng code, vượt chuẩn 120 ký tự |
| **2. L10n Drift** | `dart run tools/merge_arb.dart && flutter gen-l10n` | Chưa đồng bộ ARB fragments vào `app_{vi,en}.arb` |
| **3. Static Analysis** | `flutter analyze --fatal-infos --fatal-warnings` | Lỗi kiểu (`strict-casts/raw-types/inference`), VGA 10.3.0 lints, leak tài nguyên |
| **4. Kiến trúc, Zero-Cubit & Bảo mật** | `dart run tools/check_architecture.dart` | Vi phạm tầng Clean Arch (`DOMAIN_*`, `DATA_TO_UI`, `UI_TO_DATA`, `CORE_UPWARD`), chu trình file/feature, `CUBIT`, `BLOC_*`, `PRINT`, `DEBUG_PRINT`, `LINT_IGNORE`, `EMPTY_CATCH`, `SECURITY_*`, `CONFLICT_MARKER`, `SKIPPED_TEST` |
| **5. Structural Metrics Ratchet & LOC Advisory** | `dart run tools/check_quality_metrics.dart` | Chặn nesting > 4, > 3 positional params, God BLoC > 12 handler, God Class > 18 methods, deep relative import > 4; báo cáo advisory (không chặn) cho file > 250/350 dòng và hàm logic > 40 dòng |
| **6. Kiểm thử** | `flutter test -r compact` | Hồi quy Unit, BLoC, Widget, Responsive, Golden |

## Các bước vận hành

1. **Chạy cổng nhanh (trong lúc phát triển / trước commit)**
   ```bash
   cd mobile && bash tools/run_quality_gates.sh --fast
   ```

2. **Chạy cổng đầy đủ (trước PR / trước khi báo hoàn thành)**
   ```bash
   cd mobile && bash tools/run_quality_gates.sh --full
   ```

3. **Bật Pre-commit Hook (tự chọn cho lập trình viên)**
   ```bash
   # Luôn đọc .githooks/pre-commit trước khi kích hoạt
   bash tools/install_git_hooks.sh
   ```

4. **Xử lý khi cổng báo FAIL (TUYỆT ĐỐI không vượt rào)**
   - **Cấm** thêm `// ignore:`, `--no-verify`, `skip: true`, hay nâng ngưỡng trong `quality_baseline.json` để làm xanh code mới!
   - Đọc mã lỗi cụ thể (`UI_TO_DATA`, `logic-nesting-depth`, `positional-params`, `god-class-methods`, v.v.) và sửa đúng nguyên nhân gốc:
     - `file-length` / `logic-function-length` (advisory): chỉ xem xét tách khi file/hàm thực sự ôm nhiều trách nhiệm độc lập hoặc khó theo dõi, không tách máy móc để giảm dòng.
     - `logic-nesting-depth > 4`: Dùng guard clause (early return), `switch` expression, hoặc tách hàm có ngữ nghĩa rõ (không chia máy móc).
     - `BLOC_PUBLIC_METHOD` / `BLOC_PUBLIC_FIELD`: Đưa dữ liệu vào `State` và hành động qua `Event`.
     - `LINT_IGNORE`: Sửa nguyên nhân gốc của cảnh báo lint thay vì tắt lint.

5. **Siết chặt Baseline Ratchet (chỉ khi đã giảm nợ kỹ thuật)**
   - Khi `check_quality_metrics.dart` báo có mục `IMPROVED` (nợ cũ đã giảm hoặc hết hẳn), chỉ chạy lệnh sau trong commit riêng:
     ```bash
     cd mobile && dart run tools/check_quality_metrics.dart --seed
     ```
   - Kiểm tra `git diff mobile/tools/quality_baseline.json` xác nhận **mọi giá trị chỉ giảm hoặc bị xóa**, không có mục nào tăng trần.
