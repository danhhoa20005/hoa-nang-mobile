# Bằng chứng kiểm chứng rút gọn (Redacted Verification Summary)

Không chứa bí mật, token hay dữ liệu PII thật. Thực thi ngày `2026-12-01` trên nhánh `fix/production-hardening-v1` (commit mã nguồn `6e5f8cf`).

1. **Git baseline & isolation:**
   - `Khoa` / `origin/Khoa`: `74ca36e` (0 thay đổi trong `backend/`).
   - `fix/production-hardening-v1` tách từ `32b5a0a` với 5 commit chức năng: `0c91e7f`, `2f168c8`, `59e423d`, `9e2d4aa`, `6e5f8cf`.
2. **Static quality gates (`STATIC_GATES_ALL_PASS`):**
   - `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools`: `558 files (0 changed)`.
   - `flutter analyze --fatal-infos --fatal-warnings`: `No issues found!`.
   - `bash tools/check_file_length.sh`: `0` files > 350 lines (max `344`).
   - `dart run tools/check_architecture.dart`: `Scanned 446 handwritten Dart files. OK: 0 architecture violations, 0 file cycles, 0 feature cycles.`
   - Hygiene grep: `0` Cubits, `0` `print()`, `0` `TODO`/`FIXME`, `0` hardcoded cleartext runtime HTTP URLs.
3. **Asset pipeline gates (`ASSET_GATES_ALL_PASS`):**
   - Clean `uv venv` install from `tools/asset_pipeline/requirements.lock`: exit `0`.
   - `pytest tools/asset_pipeline/tests -v`: `28 passed in 2.60s` (gồm `T-R01-01`).
   - `cli.py validate --all --with-flutter-compiler`: `24/24 PASS` (`21` SVG `.vec` + `3` WebP).
   - `cli.py registry --check --strict-unused`: `[REGISTRY OK]`.
   - `npm audit --prefix tools/asset_pipeline --json`: `0 vulnerabilities` (`32` packages).
4. **Full Flutter test & real coverage:**
   - `flutter test --coverage -r compact`: `+481: All tests passed!` (`52s`, exit `0`).
   - Handwritten coverage from `coverage/lcov.info` (excluding `lib/l10n/gen/`): `13718 / 18184 = 75.44%` across `418` instrumented files.
5. **Native Android & iOS compile / fail-closed checks:**
   - `android/gradlew :app:assembleRelease --dry-run`: exit non-zero đúng mong đợi với `SECURITY (HN-005)` (`T_R12_02_FAIL_CLOSED_VERIFIED`).
   - `android/gradlew :app:compileDebugKotlin`: `BUILD SUCCESSFUL in 21s` (`ANDROID_KOTLIN_COMPILE_OK`).
   - `swiftc -parse ios/Runner/AppDelegate.swift ios/Runner/SceneDelegate.swift`: exit `0` (`IOS_SWIFT_PARSE_OK`).
6. **External environment check (`flutter devices`):**
   - Chỉ có `macos` và `chrome`; không có thiết bị Android/iOS vật lý -> ghi nhận trung thực `BLOCKED_EXTERNAL` cho physical E2E, Recents screenshot capture và Profile-mode device benchmark.
