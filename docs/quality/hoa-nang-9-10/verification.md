> Cập nhật phạm vi09/12/2026: đợt hiện tại chỉ hoàn thiện mobile theo API hiện có. Các kết quả/điểm và yêu cầu full-stack bên dưới thuộc hồ sơ lịch sử; xem [hồ sơ mobile hiện hành](../mobile-remediation-2026-12-09/README.md) để biết thay đổi và bằng chứng của nhánh remediation.

# Kindexa (Hoa Nắng Mobile) — Hồ sơ Bằng chứng Kiểm chứng Thực tế (`verification.md`)

- **Snapshot mã nguồn được kiểm chứng**: Nhánh `developer`, base commit `b94da6b079f0673501cc3c430c0b73aa878a3e49` + working-tree triển khai trọn vẹn `specs/006-hoa-nang-9-10-upgrade` (`Phase 1` → `Phase 14`, `63/63` tasks `[X]`, `school_mobile` `0.2.5+7`).
- **Môi trường kiểm định**:
  - OS: `macOS 26.5.1 (25F80) darwin-arm64`
  - Flutter / Dart SDK: `Flutter 3.47.9` (channel `stable`, vá `GHSA-frr6-h895-5pxp`) / `Dart 3.13.7`
  - Backend Runtime: `Node.js v22.16.0`, `Express 5.2.1`, `Mongoose 9.9.3`, `MongoMemoryReplSet` (`wiredTiger` Replica Set ACID)
  - Android Toolchain & Emulator: `compileSdk=36`, `targetSdk=36`, `minSdk=24`, AGP `9.0.1`, Gradle `9.1.0` (SHA-256 pinned), NDK `28.2.13676358`, AVD `Pixel_9` (`google_apis_playstore_ps16k`, `arm64-v8a`, Android 17 / API `37`, xác nhận `adb shell getconf PAGE_SIZE == 16384`)
  - iOS Toolchain & Simulator: `Xcode 26.6` / `iOS SDK 26.5`, `IPHONEOS_DEPLOYMENT_TARGET=15.0`, Simulator `iPhone 17 Pro` (`iOS 26.5`, UDID `68BA1722-0484-4646-8910-7BF7BBF432C3`)
  - Điện thoại vật lý gắn cáp USB: **`0` thiết bị vật lý** (phân biệt nghiêm ngặt `Simulator/Emulator` đã chạy `PASS` với phần cứng vật lý `DEVICE_ONLY`).
- **Nguyên tắc phân loại**: `PASS` · `FAIL` · `NOT_RUN` · `BLOCKED_EXTERNAL` · `DEVICE_ONLY` (`0` giả lập kết quả, `0` dùng CI cũ thay cho code mới).

---

## 1. Bảng Tóm tắt Các Lô Kiểm chứng Đã Thực thi Thực tế (`EV-01` – `EV-09`)

### `EV-01` — Quét Bí mật, Xuất xứ Phiên bản (`GHSA-frr6-h895-5pxp`), Supply-Chain, Kiểm kê Tài liệu (`0` Nợ Cấu trúc) & Đột biến Chốt chặn (`8/8` Mutants)
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` working tree)
- **Môi trường**: `macOS 26.5.1 arm64`, `Python 3`, `Flutter 3.47.9 / Dart 3.13.7`
- **Lệnh đã chạy**:
  ```bash
  python3 tools/scan_secrets.py --self-test && python3 tools/scan_secrets.py
  python3 tools/verify_version_provenance.py --self-test && python3 tools/verify_version_provenance.py
  python3 tools/verify_supply_chain.py --self-test && python3 tools/verify_supply_chain.py
  python3 tools/verify_coverage_ratchet.py --self-test
  python3 tools/verify_doc_inventory.py --self-test && python3 tools/verify_doc_inventory.py
  python3 tools/verify_guard_mutations.py --self-test && python3 tools/verify_guard_mutations.py
  ```
- **Thời điểm**: `2026-12-09T08:50:17Z` (trong lô `task-20395`)
- **Exit code**: `0`
- **Trạng thái**: **`PASS`**
- **Kết quả**:
  - `scan_secrets.py`: `7/7` mẫu bí mật giả lập bị bắt (đã che), quét **`2,012` tệp** — `0` rò rỉ thông tin xác thực.
  - `verify_version_provenance.py`: `0.2.5+7` đồng bộ trên `pubspec.yaml`, `AppBuildInfo`, Android & iOS; cổng chặn hạ cấp `Flutter < 3.47.8` / `Dart < 3.13.7` & `iOS < 15.0` đạt `6/6` fixture hạ cấp + `7/7` fixture Store URL lỗi.
  - `verify_supply_chain.py`: 3 workflow GitHub Actions (`mobile-quality-gates.yml`, `mobile-asset-pipeline-ci.yml`, `mobile-release.yml` kèm `verify-ios-release-archive`) ghim SHA action & quyền tối thiểu.
  - `verify_doc_inventory.py`: `28` features, `83` BLoCs / `0` Cubits, `68` pages, **`4,670` khóa `vi`/`en`**, **`quality_baseline=0` (`positional-params=0`)**, `assets=230` tệp (`6,187,232 / 6,500,000 B`).
  - `verify_guard_mutations.py`: **`8/8` safety mutants bị tiêu diệt** (`MUT-01`..`MUT-08`: `scan_secrets`, `sdk_downgrade_guard`, `supply_chain_git_dep`, `coverage_ratchet_drop`, `zero_debt_baseline_guard`, `elf_16kb_alignment_guard`, `architecture_zero_cubit_and_log_gate`, `runtime_fail_closed_child_safety_guards`).

---

### `EV-02` — Kiểm thử Bảo mật Lưu trữ Phiên, URL Pháp lý Native HTTPS & Chẩn đoán Release Không PII (`US1`)
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` working tree)
- **Môi trường**: `macOS 26.5.1 arm64`, `Flutter 3.47.9`, `TZ=UTC`
- **Lệnh đã chạy**:
  ```bash
  TZ=UTC flutter test test/core/storage/token_storage_test.dart test/app/config/app_config_test.dart \
    test/core/platform/external_link_launcher_test.dart test/core/diagnostics/ \
    test/features/settings/ test/features/auth/ test/features/app_update/ -r compact
  ```
- **Thời điểm**: chạy lại trọn gói trong cổng `--full` lúc `2026-12-09T08:55:15Z` (`task-20395`)
- **Exit code**: `0`
- **Trạng thái**: **`PASS`**
- **Kết quả**: `TokenStorage` fail-closed `StorageFailure` (`auth` LCOV đạt `92.06%`), `AppConfig` chặn host nội bộ/placeholder trên bản Store, `ExternalLinkLauncher` chỉ cho phép `https://` kèm fallback clipboard, `RedactedErrorReporter` giới hạn 20 bản ghi RAM không PII và xóa sạch khi kết thúc phiên.

---

### `EV-03` — Kiểm thử An toàn Trẻ em, Khóa `Unknown-Write`, Qua Nửa đêm `UTC+7`, Parser Dị ứng Fail-Closed, Seeded Fuzz (`600` Mẫu) & Phân hệ Động BGH (`US2`, `US3`)
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` working tree)
- **Môi trường**: `macOS 26.5.1 arm64`, `Flutter 3.47.9`, `TZ=UTC` & `TZ=Asia/Ho_Chi_Minh`
- **Lệnh đã chạy**:
  ```bash
  TZ=UTC flutter test test/core/network/allergy_safety_parser_test.dart \
    test/qa/seeded_contract_fuzz_and_fault_injection_test.dart \
    test/features/pickups/ test/features/classrooms/ test/features/students/ \
    test/features/health/ test/features/nutrition/ test/features/teacher_home/ \
    test/features/daily_care/ test/features/principal_ops/ test/app/navigation/ -r compact
  ```
- **Thời điểm**: chạy lại trọn gói trong cổng `--full` lúc `2026-12-09T08:55:15Z` (`task-20395`)
- **Exit code**: `0`
- **Trạng thái**: **`PASS`**
- **Kết quả**: Hợp đồng đón trả trẻ (`HN9-002`, `HN9-005`, `HN9-006`), đối soát `GET` thật + xác nhận học sinh trùng họ tên + ghim `Idempotency-Key` tạo học sinh (`HN9-003`, `FR-021`), parser dị ứng/bệnh lý 6 mapper (`HN9-004`), kiểm tra khớp `targetStudentId` trên 5 mutation (`HN9-007`), lọc `Principal` vs `Vice-Principal` × `TenantModules` (`HN9-010`) và **`600` mẫu seeded contract fuzz + tiêm lỗi BLoC đa sự kiện** đều đạt `100%` (`0` lọt trạng thái an toàn giả).

---

### `EV-04` — Kiểm thử Trợ năng `SemanticsAction.tap`, Phóng chữ `200%` Thật, Push/Chat Full-Stack Wiring & Asset Pipeline (`US4`, `US5`)
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` working tree)
- **Môi trường**: `macOS 26.5.1 arm64`, `Flutter 3.47.9`, `Python 3.12` (`.venv`), `TZ=UTC`
- **Lệnh đã chạy**:
  ```bash
  tools/asset_pipeline/.venv/bin/python -m pytest tools/asset_pipeline/tests -q
  tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py validate --all
  tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py registry --check --strict-unused
  ```
- **Thời điểm**: `2026-12-09T08:49:10Z` (và bộ test Flutter trong cổng `--full` lúc `2026-12-09T08:55:15Z`)
- **Exit code**: `0`
- **Trạng thái**: **`PASS`**
- **Kết quả**: `28/28` pytest Asset Pipeline, `25/25` SVG vector validation và `[REGISTRY OK] lib/core/assets/app_assets.dart` `PASS`; `SemanticsAction.tap` kích hoạt đúng `1x` khi bật / `0x` khi tắt; tỷ lệ chữ sau biến đổi đạt `1.0x` đa dòng & `>= 0.88x` đơn dòng giới hạn ở `100%/150%/200%/phi tuyến`; `MTEST-07` xác nhận `100%` đường dẫn `ApiEndpoints` (`/push/devices*`, `/chat/reports`, `/chat/blocks*`) khớp `backend/src/saas/routes/`.

---

### `EV-05` — Cổng Chất lượng Toàn diện Hợp nhất (`TZ=UTC bash tools/run_quality_gates.sh --full`)
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` final working tree)
- **Môi trường**: `macOS 26.5.1 arm64`, `Flutter 3.47.9 / Dart 3.13.7`
- **Lệnh đã chạy**:
  ```bash
  TZ=UTC bash tools/run_quality_gates.sh --full
  ```
- **Thời điểm**: `2026-12-09T08:50:17Z` → `2026-12-09T08:55:15Z` (`4m58s`, `task-20395`)
- **Exit code**: **`0`**
- **Trạng thái**: **`PASS`**
- **Kết quả chi tiết**:
  1. **Format (`page_width=120`)**: `1,252` tệp Dart (`0` thay đổi).
  2. **L10n Sync**: `app_vi.arb` (`4,670` khóa) == `app_en.arb` (`4,670` khóa), `PureL10n` (`808` khóa).
  3. **Static Analysis (`flutter analyze --fatal-infos --fatal-warnings`)**: `No issues found! (ran in 3.5s)`.
  4. **Clean Architecture & Zero-Cubit (`check_architecture.dart`)**: Quét `978` tệp `lib/` và `264` tệp `test/` — `0` Cubit, `0` vi phạm tầng/bảo mật, `0` chu trình tệp/phân hệ.
  5. **Structural Metrics Ratchet (`check_quality_metrics.dart`)**: **`0` baseline-held** (`tools/quality_baseline.json` giảm từ `29 → 0` mục), `0` vi phạm mới.
  6. **Unit / BLoC / Widget / Fuzz / 7-Role E2E (`--exclude-tags=golden --coverage`)**: **`1,592 / 1,592` `PASS`** (`0` skip, `0` fail).
  7. **Golden UI Suite (`--tags=golden`)**: **`14 / 14` `PASS`** (`0.00%` pixel diff trên macOS arm64).
  8. **Multi-Timezone Invariance (`TZ=Asia/Ho_Chi_Minh` & `TZ=America/Los_Angeles`)**: **`5 / 5` + `5 / 5` `PASS`**.
  9. **4-Tier + 28-Feature LCOV Coverage Ratchet (`verify_coverage_ratchet.py`)**:
     - `total`: **`80.12%`** (`69,024 / 86,154`, ngưỡng `>= 78.50%`)
     - `handwritten`: **`85.26%`** (`63,101 / 74,012`, ngưỡng `>= 84.00%`)
     - `domain_data_bloc`: **`87.34%`** (`22,762 / 26,062`, ngưỡng `>= 85.50%`)
     - `critical_paths`: **`90.21%`** (`5,704 / 6,323`, ngưỡng `>= 90.00%`)
     - **Toàn bộ `28/28` phân hệ đạt `>= 80.13%`** (`80.13% – 92.06%`, mọi sàn khóa trong `coverage_baseline.json` đều `>= 80.00%`).

---

### `EV-06` — Biên dịch Native Android ARM64 (`16 KB` ELF) & iOS Release `--no-codesign` trên `Flutter 3.47.9`
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` working tree)
- **Môi trường**: `macOS 26.5.1 arm64`, `Flutter 3.47.9`, `Gradle 9.1.0 / AGP 9.0.1`, `Xcode 26.6 / iOS SDK 26.5`
- **Lệnh đã chạy**:
  ```bash
  flutter build apk --debug --target-platform android-arm64 \
    --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=https://staging.kindexa.vn/api/v1
  python3 tools/check_16kb_elf.py build/app/outputs/flutter-apk/app-debug.apk

  flutter build ios --release --no-codesign \
    --dart-define=APP_ENV=prod --dart-define=APP_CHANNEL=store \
    --dart-define=API_BASE_URL=https://api.kindexa.vn/api/v1 \
    --dart-define=PRIVACY_POLICY_URL=https://kindexa.vn/privacy \
    --dart-define=TERMS_URL=https://kindexa.vn/terms \
    --dart-define=SUPPORT_URL=https://kindexa.vn/support \
    --dart-define=ACCOUNT_DELETION_URL=https://kindexa.vn/account-deletion
  plutil -lint build/ios/iphoneos/Runner.app/Info.plist build/ios/iphoneos/Runner.app/PrivacyInfo.xcprivacy
  ```
- **Thời điểm**: `2026-12-09T06:34:09Z` → `2026-12-09T06:38:29Z` (và biên dịch cài đặt lại trên `Pixel_9` & `iPhone 17 Pro` ở `EV-08`)
- **Exit code**: **`0`**
- **Trạng thái**: **`PASS`**
- **Kết quả**:
  - Android ARM64 APK (`SHA-256: 4ac9c8bedf9030636b087de1f370d5c3d6eed3a7429613f7454c288aab39dd38`): `check_16kb_elf.py` đạt **`6/6` thư viện `.so` 64-bit `PASS` (`p_align >= 0x4000`, `0` lỗi)**.
  - iOS Release `Runner.app` (`38.0 MB`, `Runner` Mach-O `SHA-256: dde9b1894004c09d300e6f23fa9e7eef8759503891d19d564456b24bf5bad1e5`): `Info.plist: OK`, `PrivacyInfo.xcprivacy: OK`.

---

### `EV-07` — Kiểm thử Hợp đồng Full-Stack Backend (`Idempotency-Key`, Push FID Outbox, Chat UGC Moderation) & Khởi tạo Nghiệm thu 2 Trường (`MongoMemoryReplSet`)
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` working tree, bao gồm bản vá 3 phát hiện hậu kiểm `DEFECT-01..03`)
- **Môi trường**: `macOS 26.5.1 arm64`, `Node.js v22.16.0`, `Jest 30.5.0`, `MongoMemoryReplSet` (`wiredTiger`)
- **Lệnh đã chạy**:
  ```bash
  cd ../backend
  npx jest tests/saas/hoaNang910FullStackContracts.test.js tests/saas/qaReportFixes.test.js \
    tests/chatScope.test.js tests/saas/phase1b5_integration_acceptance.test.js \
    tests/saas/phase1c5_integration_acceptance.test.js tests/saas/phase1d5_integration.test.js \
    tests/saas/phase1e5_integration.test.js --runInBand
  node src/scripts/seedTwoTenantQaAcceptance.js --verify --port=0
  ```
- **Thời điểm**: `2026-12-09T08:57:52Z` → `2026-12-09T08:58:54Z` (`task-20422`)
- **Exit code**: **`0`**
- **Trạng thái**: **`PASS`**
- **Kết quả**:
  - Bộ nghiệm thu tích hợp Multi-Tenant SaaS & Full-Stack Contracts: **`7/7` test suites (`151/151` tests) `PASS`** — bao phủ `POST /api/v1/students` `Idempotency-Key` (replay `200`, mismatch `409 IDEMPOTENCY_PAYLOAD_MISMATCH`, cô lập chéo trường/người gọi), `BTEST-01..11` (`PUT/DELETE /push/devices*`, atomic FID rebind, auto-revoke khi logout/đổi mật khẩu/khóa tài khoản, `PushOutboxEvent` 11 mã chuẩn `v="1"` gồm `notification.refresh`, cô lập lỗi `UNREGISTERED` từng thiết bị, hậu kiểm quyền/TTL/chặn lúc phát), và `POST /chat/reports` + `GET/POST/DELETE /chat/blocks*` (chặn gỡ ngược từ phía người bị chặn, trả `403 CHAT_CONVERSATION_BLOCKED`, giữ thông báo an toàn trẻ em) + `GET/PATCH /principal/chat-reports*`.
  - `seedTwoTenantQaAcceptance.js --verify --port=0`: **`PASS`** trên `11` tài khoản vai trò/subtype của 2 trường `KINDEXA-QA-A` & `KINDEXA-QA-B`.
  - *Ghi chú trung thực về lệnh `npm test` toàn kho `backend/` không lọc (`task-20365`, `2026-12-09T08:49:18Z`)*: **`31/41` bộ kiểm thử (`1,086/1,112` tests) `PASS`** (toàn bộ 31 bộ kiểm thử Multi-Tenant SaaS hiện hành đều xanh, `0` hồi quy do chương trình `006`); `10` bộ còn lại là các tệp chụp mốc giới hạn lịch sử Pha 1 có sẵn từ trước commit `b94da6b0` (ví dụ `phase1d1_data_boundary.test.js` kiểm tra `[GIỚI HẠN HIỆN TẠI] ... HTTP 501 Not Implemented` & index toàn cục cũ trước khi Pha 2 mở router HR/Timekeeping đa trường). Các tệp lịch sử Pha 1 này được giữ nguyên không sửa hay `skip` để bảo toàn lịch sử kiểm định backend.

---

### `EV-08` — Thực thi Runtime E2E 7 Vai trò + Chặn `Admin` Trực tiếp Với Máy chủ 2 Trường Thật trên `iPhone 17 Pro` (`iOS 26.5` Simulator) & `Pixel_9` (`16 KB` Android ARM64 `PAGE_SIZE=16384`)
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` working tree)
- **Môi trường**:
  - Server: `node src/scripts/seedTwoTenantQaAcceptance.js --serve --port=5059` (`Express 5 + MongoMemoryReplSet`, 2 trường `KINDEXA-QA-A` & `KINDEXA-QA-B`, mật khẩu ngẫu nhiên truyền qua biến phiên tạm, đã xóa sạch sau khi chạy)
  - iOS Runtime: `iPhone 17 Pro` (`iOS 26.5` Simulator, UDID `68BA1722-0484-4646-8910-7BF7BBF432C3`) → `http://127.0.0.1:5059/api/v1`
  - Android `16 KB` Runtime: `Pixel_9` (`google_apis_playstore_ps16k`, `arm64-v8a`, Android 17 / API `37`, xác nhận `adb shell getconf PAGE_SIZE` trả về **`16384`**) → `http://10.0.2.2:5059/api/v1`
- **Lệnh đã chạy**:
  ```bash
  # 1. iOS 26.5 Simulator (iPhone 17 Pro)
  flutter test integration_test/app_test.dart -d 68BA1722-0484-4646-8910-7BF7BBF432C3 \
    --dart-define=APP_ENV=dev \
    --dart-define=API_BASE_URL=http://127.0.0.1:5059/api/v1 \
    --dart-define=LIVE_QA_SCHOOL_CODE=KINDEXA-QA-A \
    --dart-define=LIVE_QA_PASSWORD=<REDACTED_EPHEMERAL_SECRET>

  # 2. Android ARM64 16 KB Page-Size Emulator (Pixel_9, PAGE_SIZE=16384)
  adb -s emulator-5554 shell getconf PAGE_SIZE   # -> 16384
  flutter test integration_test/app_test.dart -d emulator-5554 \
    --dart-define=APP_ENV=dev \
    --dart-define=API_BASE_URL=http://10.0.2.2:5059/api/v1 \
    --dart-define=LIVE_QA_SCHOOL_CODE=KINDEXA-QA-A \
    --dart-define=LIVE_QA_PASSWORD=<REDACTED_EPHEMERAL_SECRET>
  ```
- **Thời điểm**: `2026-12-09T08:12:00Z` → `2026-12-09T08:26:00Z` (`Phase 13`)
- **Exit code**: **`0`** (cả 2 nền tảng)
- **Trạng thái**: **`PASS`**
- **Kết quả**:
  - `iPhone 17 Pro` (`iOS 26.5` Simulator): **`00:47 +1: All tests passed!`** — đăng nhập thật qua giao diện, điều hướng shell & đăng xuất sạch qua đủ 7 vai trò (`parent`, `teacher`, `principal`, `accountant`, `chef`, `hr`, `guard`) và xác minh `admin_web` bị chặn tại `UnsupportedRolePage`.
  - `Pixel_9` (`PAGE_SIZE=16384` Android ARM64): **`00:58 +1: All tests passed!`** — khởi chạy toàn bộ thư viện native 64-bit trên kernel trang nhớ `16 KB` với `0` lỗi `dlopen`/`SIGSEGV`; kiểm định `AndroidManifest.xml` hợp nhất xác nhận `minSdkVersion=24`, `targetSdkVersion=36`, `allowBackup="false"`, `extractNativeLibs="false"`, `usesCleartextTraffic="false"`, `networkSecurityConfig="@xml/network_security_config"`.

---

### `EV-09` — Kiểm toán Đối kháng Độc lập (`Reviewer Subagent 0bac2bd1`) & Khép Vòng `/speckit-converge`
- **Snapshot**: `developer` (`b94da6b079f0` + `006-hoa-nang-9-10-upgrade` final working tree)
- **Thời điểm**: `2026-12-09T08:30:00Z` → `2026-12-09T09:00:00Z`
- **Trạng thái**: **`PASS` (`✅ Converged`)**
- **Kết quả**:
  - Reviewer đối kháng độc lập xác nhận `100%` tính trung thực chống gian lận (`0` Cubit, `0` `// ignore:`, `0` `skip:`, `0` `catch` rỗng, `0` `TextOverflow.ellipsis` trong `lib/`, `0` bí mật lộ lọt, `quality_baseline = 0`, `28/28` phân hệ `>= 80.13%` LCOV).
  - Phát hiện và sửa dứt điểm bằng TDD đỏ → xanh 3 điểm lệch hợp đồng hậu kiểm (`DEFECT-01`: đồng bộ mã `notification.refresh` & đủ 11 loại `PushOutboxEvent`; `DEFECT-02`: cô lập `invalid_fid` theo từng thiết bị, đính kèm `expiresAt`, hậu kiểm tenant/user/module/`ChatBlock`/TTL lúc phát outbox & bắt buộc secret mã hóa `>= 16` ký tự; `DEFECT-03`: chặn người bị chặn tự gọi `DELETE /chat/blocks/:blockerId`), đồng thời đồng bộ comment/tài liệu `CHAT_PUSH_BACKEND_CONTRACT.md` (`v1.2`, `KINDEXA_PRIVATE`, `ic_stat_kindexa`).

---

## 2. Danh mục Kiểm chứng Ngoài Kho Mã / Thiết bị Vật lý (`BLOCKED_EXTERNAL` / `DEVICE_ONLY` / `NOT_RUN`)

| Hạng mục Kiểm chứng | Phân loại | Lý do Cụ thể & Điều kiện Mở chặn |
|---|---|---|
| Xuất lại bộ ảnh Golden Linux FreeType canonical (`test/app/goldens/linux/*.png`) trên runner `ubuntu-24.04` | **`PASS` (`2026-12-09T10:12:00Z`)** | Đã kích hoạt `workflow_dispatch` (`export_linux_goldens=true`, GitHub Actions run `48278413556` trên `ubuntu-24.04` + `Flutter 3.47.9`), kiểm duyệt trực quan toàn bộ 9 tệp PNG thay đổi và đồng bộ vào `test/app/goldens/linux/*.png` ở độ dung sai `0.00%` pixel diff. |
| Đóng gói Android Signed Production `.aab` & iOS Signed Store `.ipa` + Merged Xcode Privacy Report | `BLOCKED_EXTERNAL` (`BLK-EXT-05`) | Thiếu Android Upload Keystore sản xuất và chứng chỉ Apple Developer Program cấp Tổ chức (máy hiện chỉ có Personal Team `8PH76Z79P7`). |
| Đẩy thông báo đẩy thật qua đám mây Google FCM / Apple APNs ở 3 trạng thái (`foreground/background/terminated`) | `BLOCKED_EXTERNAL` (`BLK-EXT-01`) | Toàn bộ API `/push/devices*` & `PushOutboxEvent` đã hoàn tất và `PASS`, nhưng chưa cấp dự án Firebase & khóa APNs `.p8` Tổ chức thật. |
| Phê duyệt 4 URL HTTPS pháp lý sản xuất, hồ sơ DPIA Luật DLCN `91/2025/QH15` & xoay mật khẩu QA lịch sử | `BLOCKED_EXTERNAL` (`BLK-EXT-04`) | Thuộc thẩm quyền Pháp chế/DPO và Chủ môi trường vận hành. |
| Đo hiệu năng vật lý `N >= 30` lần cold start `--profile`/`--release`, nhiệt độ/pin 30 phút, mạng `4G ↔ Wi-Fi`, TalkBack/VoiceOver phần cứng & 2 vòng UAT người dùng thật | `DEVICE_ONLY` (`BLK-DEV-01`) | Đã chạy `PASS` trên `iPhone 17 Pro` (`iOS 26.5` Simulator) và `Pixel_9` (`PAGE_SIZE=16384` Android ARM64 Emulator), nhưng hiện có `0` điện thoại vật lý gắn cáp USB vào máy phát triển. |
