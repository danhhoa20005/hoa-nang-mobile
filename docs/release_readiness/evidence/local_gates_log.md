# NHẬT KÝ BẰNG CHỨNG CỔNG KIỂM ĐỊNH CỤC BỘ (LOCAL GATES EVIDENCE LOG)

**Ngày thực thi:** `2026-12-04`  
**Môi trường Host:** macOS arm64 (Apple Silicon)  
**Baseline Commit:** Monorepo `4a8d02d8361b67f6c7fee3ed2cc6facfdc4f1329` (`feat/green-sunshine-rebuild-v3`) · Standalone `hoa-nang-mobile` (`main`) `e704df6b408260b2c7fafae631e9fb57a31e50ad`  
**Phạm vi:** Toàn bộ lệnh kiểm định tĩnh, kiến trúc, tài nguyên, kiểm thử tự động, LCOV và build native Android/iOS đã chạy thực tế sau Wave 1. *(Tuyệt đối không chứa secret hay URL production thật.)*

---

## 1. Phiên bản Toolchain Xác minh

| Thành phần | Kết quả thực đo |
|---|---|
| Flutter SDK | `3.44.4` (channel `stable`) |
| Dart SDK | `3.12.2` |
| Xcode / iOS SDK | Xcode `26.6` (Build `17F113`), iOS SDK `26.5`, Swift `6.3.3` |
| Android SDK / Gradle | `compileSdk=36`, `targetSdk=36`, `minSdk=24`, `ndk=28.2.13676358`, AGP `9.0.1`, Gradle `9.1.0` |
| Quy mô mã nguồn hiện tại | `27` features · `79` BLoCs (`0` Cubits) · `68` pages · `919` tệp Dart trong `lib/` · `189` tệp Dart trong `test/` · `207` tệp trong `assets/` (`~5.4 MB`) |

---

## 2. Cổng Tĩnh, Bản địa hóa, Kiến trúc & Asset Pipeline

| STT | Lệnh thực thi (từ thư mục gốc mobile) | Kết quả tóm tắt thực đo | Exit Code |
|---:|---|---|---:|
| 1 | `dart run tools/merge_arb.dart && flutter gen-l10n` | Hợp nhất thành công: `1,139` khóa ở `app_vi.arb` & `1,139` khóa ở `app_en.arb` (`100%` tương đương khóa). | `0` |
| 2 | `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools` | Quét `1,114` tệp, `0` tệp thay đổi. | `0` |
| 3 | `flutter analyze --fatal-infos --fatal-warnings` | `No issues found!` (`0` lỗi, `0` cảnh báo, `0` info). | `0` |
| 4 | `bash tools/check_file_length.sh` | `0` tệp vượt giới hạn `350` dòng. | `0` |
| 5 | `dart run tools/check_architecture.dart --graph` | `0` vi phạm Clean Architecture / BLoC / bảo mật tĩnh (`RAW_DEV_LOG` đã bật), `0` chu trình tệp, `0` chu trình feature, `0` Cubit. | `0` |
| 6 | `dart run tools/check_quality_metrics.dart` | `0` vi phạm mới hoặc thoái lui so với ratchet baseline. | `0` |
| 7 | `tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py validate --all` | `25/25` SVG trong manifest PASS (SHA-256, bảo mật SVG, ngân sách). | `0` |
| 8 | `tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py registry --check --strict-unused` | PASS (`AppAssets` khớp, `0` asset dư thừa/trùng lặp). | `0` |

---

## 3. Bộ Kiểm thử Tự động & Độ phủ Mã nguồn (`884` PASS / `0` FAIL / `0` SKIP)

| STT | Lệnh thực thi | Môi trường | Kết quả thực đo | Exit Code |
|---:|---|---|---|---:|
| 9 | `TZ=UTC flutter test --exclude-tags=golden --coverage -r compact` | macOS arm64 (`TZ=UTC`) | **`870` PASS / `0` FAIL / `0` SKIP**; sinh `coverage/lcov.info`. | `0` |
| 10 | `TZ=UTC flutter test --tags=golden -r compact` | macOS arm64 (`TZ=UTC`) | **`14` PASS / `0` FAIL / `0` SKIP** (`0.00%` pixel diff; 9 ảnh baseline đã rà soát cập nhật, 7 ảnh giữ nguyên). | `0` |
| 11 | `TZ=UTC flutter test test/core/formatting/formatters_timezone_test.dart -r compact` | `TZ=UTC` | **`5/5` PASS**. | `0` |
| 12 | `TZ=Asia/Ho_Chi_Minh flutter test test/core/formatting/formatters_timezone_test.dart -r compact` | `TZ=Asia/Ho_Chi_Minh` | **`5/5` PASS**. | `0` |
| 13 | `TZ=America/Los_Angeles flutter test test/core/formatting/formatters_timezone_test.dart -r compact` | `TZ=America/Los_Angeles` | **`5/5` PASS**. | `0` |

### Trích xuất LCOV thực tế từ `mobile/coverage/lcov.info`

```text
Total LCOV (including l10n/gen)       : 37,752 / 58,380 (64.67%)  [Baseline: 63.84%, Delta: +0.83%]
Handwritten Dart (excl. l10n/gen)     : 36,745 / 55,890 (65.75%)  [Internal target >=80%: gap -14.25%]
Business logic (domain/data/bloc)     : 13,006 / 19,776 (65.77%)  [Internal target >=85%: gap -19.23%]
Auth / Network / Storage / Pickup     :  1,342 /  1,654 (81.14%)  [Internal target >=90%: gap  -8.86%]
```

---

## 4. Kiểm chứng Build Native Android & iOS

### 4.1. Android Debug Smoke, Manifest (`aapt2`) & 16 KB ELF

```bash
flutter build apk --debug --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=https://staging.invalid/api/v1
# Duration: 82.4s | Exit: 0
# Artifact: build/app/outputs/flutter-apk/app-debug.apk
# SHA256  : 3e4fc2a6381faf29b3f6d4b59eb5ffee78cdf1c2658eed95ec46dd9425340765

aapt2 dump badging build/app/outputs/flutter-apk/app-debug.apk
# Verified: compileSdkVersion='36', targetSdkVersion='36', minSdkVersion='24'
# Verified permissions (strictly minimal):
#   - android.permission.INTERNET
#   - android.permission.ACCESS_NETWORK_STATE
#   - vn.hoanang.school.school_mobile.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION

python3 tools/check_16kb_elf.py build/app/outputs/flutter-apk/app-debug.apk
# Result: 7/7 64-bit native libs PASS (p_align 0x10000 / 0x4000) | Exit: 0
```

### 4.2. Cổng Fail-Closed Ký phát hành Android (`SECURITY (HN-005)`)

```bash
flutter build appbundle --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://api.example.edu.vn/api/v1
# Expected failure without android/key.properties or KEYSTORE_* env vars:
# Output: GradleException: SECURITY (HN-005): Bản build Android release bắt buộc có android/key.properties ...
# Exit  : 1 (PASS — fail-closed gate verified)
```

### 4.3. Android Release Split-Per-ABI Size, Font Tree-Shaking & 16 KB ELF Benchmark

> Lưu ý: Chạy cục bộ với `-PallowDebugReleaseSigning=true` **chỉ để kiểm chứng R8, kích thước tải, font tree-shaking và 16 KB ELF** — tuyệt đối không phải bản ký nộp Google Play.

```bash
flutter build apk --release --split-per-abi \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://api.example.edu.vn/api/v1 \
  --android-project-arg=allowDebugReleaseSigning=true
# Duration: 103.0s | Exit: 0
# Font tree-shaking: MaterialIcons-Regular.otf 1,645,184 B -> 58,632 B (96.4% reduction)
# Artifacts:
#   app-armeabi-v7a-release.apk : 31.5 MB | SHA256: 25fd505ee897d7bf34298e7f121c02b8c024da273d5d729764d96c6d87b68157
#   app-arm64-v8a-release.apk   : 33.3 MB | SHA256: 1208e793fc6c0eaf740e943003d53117cfea6e2f2e90604d21e0ced71264b958
#   app-x86_64-release.apk      : 34.9 MB | SHA256: aa092ffc13168f92d117ef09c5424d4d0fe2f200c8f6896472d12a9c62ff9493

python3 tools/check_16kb_elf.py \
  build/app/outputs/flutter-apk/app-arm64-v8a-release.apk \
  build/app/outputs/flutter-apk/app-x86_64-release.apk
# Result: 8/8 64-bit native libs PASS | Exit: 0
#   libapp.so                     : 0x10000 (64 KB)
#   libflutter.so                 : 0x10000 (64 KB)
#   libdartjni.so                 : 0x4000  (16 KB)
#   libdatastore_shared_counter.so: 0x4000  (16 KB)
```

### 4.4. iOS Simulator Build, Privacy Manifest & Swift 6 Typecheck

```bash
flutter build ios --simulator --debug --no-codesign \
  --dart-define=APP_ENV=dev \
  --dart-define=API_BASE_URL=https://staging.invalid/api/v1
# Duration: 82.6s | Xcode 26.6 (17F113) / iOS SDK 26.5 | Exit: 0
# Verified bundled manifest: build/ios/iphonesimulator/Runner.app/PrivacyInfo.xcprivacy (3,258 bytes)

plutil -lint ios/Runner/PrivacyInfo.xcprivacy ios/Runner/Info.plist
# Result: OK on both plist files | Exit: 0

swiftc -typecheck (Swift 6.3.3 on AppDelegate.swift & SceneDelegate.swift)
# Result: 0 errors, 0 warnings | Exit: 0
```

---

## 5. Cổng chưa thực thi (`NOT_RUN / BLOCKED_EXTERNAL`)

- **Signed Android AAB (`app-release.aab`) & Signed iOS IPA (`Runner.ipa`):** `NOT_BUILT / BLOCKED_EXTERNAL` (thiếu khóa ký production tổ chức — đúng chính sách fail-closed).
- **Live GitHub Actions CI Runs:** Chờ push `FINAL_COMMIT` lên GitHub (`HN-001`).
- **Physical Device E2E, TalkBack/VoiceOver, Profile-mode Performance & 30-min Soak:** `NOT_RUN / BLOCKED_EXTERNAL` (không có thiết bị vật lý Android/iOS kết nối; OPPO CPH2001 đã ngắt kết nối).
