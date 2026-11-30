# Test Report — School Mobile

Ngày chạy kiểm thử cuối: 30/11/2026 · Nhánh `feature/flutter-mobile` · Môi trường: macOS arm64, Flutter `3.44.4` (Dart `3.12.2`), Xcode `26.6`, iPhone 17 Simulator, Android SDK `37.0.0`, backend cục bộ Express 5 + MongoDB (dữ liệu giả `seedDemoFull.js`, `SAAS_MODE=phase1e`).

## 1. Tổng hợp cổng chất lượng (Quality Gates)

| Cổng | Lệnh thực thi | Kết quả |
|---|---|---|
| L10n ARB merge & gen | `dart run tools/merge_arb.dart && flutter gen-l10n` | **PASS** — 802 khóa từ 20 fragment, `vi`/`en` khớp 100% |
| Định dạng mã | `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test tools` | **PASS** — 482 file, 0 sai lệch |
| Phân tích tĩnh | `flutter analyze` | **PASS** — **0 issues found** |
| Quy chuẩn file/Cubit/print | `bash tools/check_file_length.sh` | **PASS** — exit 0, 0 file > 350 dòng, 0 Cubit, 0 `print()` |
| Kiến trúc & bảo mật tĩnh | Quét 391 file `lib/` | **PASS** — 0 vi phạm import tầng, 0 IP LAN hard-code, 0 SSL bypass, 0 nút trái quyền, 0 QR/OTP pickup |
| Unit / BLoC / Widget / Golden / DI & Router | `flutter test --coverage` | **PASS — 336/336 test (100%)** |
| Hợp đồng API thật (Dart repositories) | `flutter test test/integration/live_api_contract_test.dart --dart-define=LIVE_API_URL=http://127.0.0.1:5055/api/v1` | **PASS — 2/2 kịch bản đầy đủ** (19 repository + 403 parent + 404 cross-tenant) |
| E2E trên iOS Simulator (Mock) | `flutter test integration_test/app_test.dart -d 8B9922BA-F0EF-436D-820F-E031CAF30D87` | **PASS — 1/1 (6s)** |
| E2E trên iOS Simulator (Live Express + MongoDB) | `flutter test integration_test/app_test.dart -d 8B9922BA-F0EF-436D-820F-E031CAF30D87 --dart-define=LIVE_API_URL=http://127.0.0.1:5055/api/v1` | **PASS — 1/1 (7s)** |
| Build Android Debug APK | `flutter build apk --debug --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5001/api/v1` | **PASS** — `app-debug.apk` (163 MB) |
| Build Android Release APK | `flutter build apk --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1` | **PASS** — `app-release.apk` (63.3 MB, tree-shaken icons 98.3%) |
| Hồi quy Web/Backend hiện hữu | `git diff Khoa -- frontend/ backend/` & `npx jest tests/chatScope.test.js` | **PASS** — `frontend/` không đổi 0 byte; `backend/` chỉ 1 bản sửa lỗi `classroomCommunicationController.js` trên nhánh riêng (`chatScope.test.js` pass; 1 lỗi có sẵn trước baseline ở `parentStudentScope.test.js:546` đã ghi trong `KNOWN_ISSUES.md`) |

## 2. Độ phủ kiểm thử (`coverage/lcov.info`)

| Tầng | Dòng phủ / Tổng dòng | Tỷ lệ |
|---|---:|---:|
| `domain` | 873 / 1.072 | **81.4%** |
| `data` | 1.214 / 1.311 | **92.6%** |
| `bloc` | 2.619 / 3.374 | **77.6%** |
| **Tổng logic nghiệp vụ (`domain + data + bloc`)** | **4.706 / 5.757** | **81.7%** *(đạt mục tiêu ≥ 80%)* |
| `core` | 729 / 840 | **86.8%** |
| `app` | 200 / 268 | **74.6%** |
| `ui_widgets_pages` | 4.672 / 7.344 | **63.6%** |
| **Toàn dự án** | **10.307 / 14.209** | **72.5%** |

## 3. Lỗi phát hiện trong quá trình kiểm thử & đã sửa triệt để

1. **Backend `PUT /class-communication/care-reports` 500** (`ConflictingUpdateOperators` trên `tenantId` khi upsert SaaS) — phát hiện khi probe write thật, sửa trên nhánh `fix/class-care-report-upsert` (`c53182e`), xác minh trả 200 và lọc `studentNotes` theo phụ huynh.
2. **Mobile `SessionScope` `ProviderNotFoundException` khi đăng xuất** — phát hiện khi chạy `integration_test/app_test.dart` trên iPhone 17 Simulator (khi `AuthBloc` chuyển sang `unauthenticated`, `SessionScope` cũ gỡ `BlocProvider<ChildSelectorBloc>` trước khi `Navigator` hoàn tất chuyển sang `/login`). Đã tái cấu trúc `SessionScope` giữ cây ổn định phía trên `Navigator`, thay ngay bằng BLoC rỗng mới và đóng BLoC cũ ở `addPostFrameCallback`. Xác minh lại trên cả E2E mock và E2E live: pass 100%, không rò dữ liệu giữa tài khoản.

## 4. Phần chưa kiểm chứng (trung thực)

- Chưa gọi endpoint có xác thực trên server LAN `192.168.1.150:5001` (không có tài khoản test LAN).
- Chưa đo frame time DevTools / cold start trên thiết bị Android vật lý (`PERFORMANCE_REPORT.md`).
- Chưa ký release store Android/iOS (`RELEASE_GUIDE.md`).
