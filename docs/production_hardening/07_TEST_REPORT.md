# 07 — Báo cáo Kiểm thử & Độ phủ thực đo (Test & Coverage Report)

- **Ngày thực thi:** 01/12/2026
- **Commit kiểm thử:** `6e5f8cf` trên nhánh `fix/production-hardening-v1`

## 1. Tổng hợp kết quả kiểm thử tự động

| Bộ kiểm thử | Lệnh thực chạy | Kết quả | Thời gian |
|---|---|---|---|
| **Flutter full suite + coverage** | `flutter test --coverage -r compact` | **481 / 481 PASS** (`0` fail, `0` skip) | `52s` |
| **Asset Pipeline pytest** | `tools/asset_pipeline/.venv/bin/python -m pytest tools/asset_pipeline/tests -v` | **28 / 28 PASS** (`0` fail, `0` skip) | `2.60s` |
| **Asset validate + `.vec` compile + registry** | `cli.py validate --all --with-flutter-compiler && cli.py registry --check --strict-unused` | **24 / 24 PASS** | ~4s |
| **Static analysis** | `flutter analyze --fatal-infos --fatal-warnings` | **0 issues** | `6.4s` |
| **Format check** | `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools` | **558 files, 0 changed** | `1.22s` |
| **File length gate (`<= 350` lines)** | `bash tools/check_file_length.sh` | **PASS (`0` files > 350 lines)** | `<1s` |
| **Architecture & cycle gate** | `dart run tools/check_architecture.dart` | **PASS (`446` files, `0` violations, `0` cycles)** | `<1s` |
| **Android Kotlin compile smoke** | `cd android && ./gradlew :app:compileDebugKotlin` | **BUILD SUCCESSFUL** (bao gồm `MainActivity.kt` `FLAG_SECURE`) | `21s` |
| **Android fail-closed release signing (`T-R12-02`)** | `cd android && ./gradlew :app:assembleRelease --dry-run` | **FAIL-CLOSED VERIFIED** (từ chối đúng `SECURITY (HN-005)`) | `18s` |
| **iOS Swift syntax check** | `cd ios && swiftc -parse Runner/AppDelegate.swift Runner/SceneDelegate.swift` | **PASS** | `<1s` |
| **Node dependency audit** | `npm audit --prefix tools/asset_pipeline --json` | **0 vulnerabilities (`32` pkgs)** | `<1s` |
| **Physical Android/iOS E2E (`integration_test/`)** | Không có thiết bị vật lý gắn trên host (`flutter devices`: chỉ `macos`, `chrome`) | **BLOCKED_EXTERNAL** | — |

**Tổng cộng tự động:** **`509 / 509` test PASS** (`481` Flutter + `28` Python), `0` failed, `0` skipped.

## 2. Ánh xạ test hồi quy theo Master Plan (`T-R01-01` .. `T-R12-02`)

| Mã test | Hạng mục | Tệp test thực thi | Trạng thái |
|---|---|---|---|
| `T-R01-01` | `requirements.lock` không đường dẫn local | `tools/asset_pipeline/tests/test_asset_pipeline.py` | **PASS** |
| `T-R02-01..02` | `LogoutOutcome` (`unconfirmed` / `confirmed` / `localSessionCleared=false`) + banner `LoginPage` | `test/features/auth/data/auth_repository_impl_test.dart`, `auth_bloc_test.dart`, `login_page_test.dart` | **PASS** |
| `T-R03-01..02` | `AuthBloc._epoch`, `ApiClient._send` `skipAuth` generation, `AuthUserProfileSynced` userId/tenantId | `test/features/auth/presentation/auth_bloc_test.dart`, `test/core/network/api_client_test.dart` | **PASS** |
| `T-R04-01..02` | `SecureTokenStorage` race/fail-closed + `StorageFailure` + cô lập prefs | `test/core/storage/token_storage_test.dart`, `test/features/auth/data/auth_repository_impl_test.dart` | **PASS** |
| `T-R05-01..02` | Từ chối `/auth/me` thiếu tenant, ID rỗng, tenant `suspended`, `moduleGateConfigured` sai kiểu | `test/features/auth/data/auth_repository_impl_test.dart` | **PASS** |
| `T-R06-01..02` + `HN-KI04` | Phân hoạch rời nhau `waiting`/`unmarked`/`departed`/`absent`, AppBar 320dp + 200% font | `test/features/pickups/presentation/bloc/teacher_pickup_bloc_test.dart`, `teacher_pickup_page_test.dart` | **PASS** |
| `T-R07-01..03` | Tìm kiếm OTP lỗi/phân trang, `unknownOutcome`, countdown `expiresAt` khóa nút verify | `test/features/pickups/pickup_otp_test.dart` | **PASS** |
| `T-R08-01..02` | `DeliveryState.unknown` khi timeout, giữ `clientMessageId`, tự đối chiếu khi refresh | `test/features/chat/presentation/chat_thread_bloc_test.dart` | **PASS** |
| `T-R09-01..02` | `markRead` chỉ chốt khi thành công + khôi phục polling sau lỗi refresh | `test/features/chat/presentation/chat_thread_bloc_test.dart` | **PASS** |
| `T-R10-01..02` | `Retry-After` HTTP-date/delta vượt deadline không nén 10s, không retry `503 MAINTENANCE_MODE`/SSL/POST, hủy backoff tức thời | `test/core/network/retry_policy_test.dart` | **PASS** |
| `T-R11-01..02` | Platform channel `NativePrivacyShield`, auto-hide background/timeout, Semantics không lộ plaintext | `test/core/platform/native_privacy_shield_test.dart` | **PASS (chụp Recents máy thật: BLOCKED_EXTERNAL)** |
| `T-R12-01..02` | YAML workflows hợp lệ + Gradle release fail-closed | Local `yaml.safe_load` + `./gradlew :app:assembleRelease --dry-run` | **PASS (Remote CI chờ duyệt push)** |

## 3. Độ phủ mã nguồn thực đo (`coverage/lcov.info`)

Loại trừ mã sinh tự động (`lib/l10n/gen/`, `*.g.dart`):

- **Tổng độ phủ mã viết tay:** **`75.44%`** (`13,718 / 18,184` dòng thực thi trên `418` tệp được đo) — **Đạt ngưỡng `>= 75%`**.

| Mô-đun / Lớp trọng yếu | Dòng phủ / Tổng | Tỷ lệ |
|---|---|---|
| `lib/core/storage/token_storage.dart` | `47 / 47` | **100.00%** |
| `lib/core/platform/native_privacy_shield.dart` | `8 / 8` | **100.00%** |
| `lib/features/tuition/data/` | `75 / 75` | **100.00%** |
| `lib/features/attendance/data/` | `45 / 47` | **95.74%** |
| `lib/core/widgets/` | `880 / 931` | **94.52%** |
| `lib/features/settings/` | `315 / 338` | **93.20%** |
| `lib/features/auth/data/` | `103 / 112` | **91.96%** |
| `lib/core/network/failure_mapper.dart` | `43 / 47` | **91.49%** |
| `lib/core/logging/redacted_logger.dart` | `20 / 22` | **90.91%** |
| `lib/core/network/retry_policy.dart` | `54 / 60` | **90.00%** |
| `lib/features/pickups/data/` | `176 / 201` | **87.56%** |
| `lib/features/chat/data/` | `67 / 77` | **87.01%** |
| `lib/core/network/api_client.dart` | `39 / 47` | **82.98%** |
| `lib/features/chat/presentation/bloc/` | `410 / 495` | **82.83%** |
| `lib/features/auth/presentation/bloc/` | `149 / 188` | **79.26%** |
| `lib/features/pickups/presentation/bloc/` | `545 / 696` | **78.30%** |
| `lib/features/attendance/presentation/bloc/` | `168 / 216` | **77.78%** |
| `lib/features/personal_profile/` (toàn feature) | `379 / 732` | **51.78%** *(chủ yếu nhánh UI form edit — theo dõi tăng thêm ở P3)* |
