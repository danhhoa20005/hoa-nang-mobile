# Hoa Nắng Mobile — Báo Cáo Kiểm Chứng Thực Tế (`VERIFICATION_REPORT.md`)

- **Ngày đo:** `2026-12-04`
- **Môi trường host:** macOS (`arm64`), Flutter `3.44.4` (stable), Dart `3.12.2`, Python `3.11` (`.venv` pinned), Android SDK / `adb`
- **Chuỗi commit đã kiểm chứng trên nhánh `feat/green-sunshine-rebuild-v3`:**
  - `ebb53b0` (baseline đầu đợt V2 — đã có 5.072 khóa l10n VI/EN + 22 icon Banana)
  - `2a78df2` (Batch 1: `CODE-01` rules, hooks, CI & quality gates delta)
  - `8f6dc41` (Batch 3A: Core, Home, Routing, `F-01..F-22` & `CODE-02`)
  - `9e2119f` (Batch 3B: `F-23..F-27`, `guard_shell.dart` & `CODE-02` HR)

---

## 1. Kết quả chuỗi lệnh kiểm định thực chạy (Trên mã nguồn `9e2119f`)

| # | Lệnh thực chạy (trong `mobile/`) | Kết quả tóm tắt | Exit Code |
|---|---|---|---:|
| 1 | `dart run tools/merge_arb.dart && flutter gen-l10n` | `app_vi.arb: 4269 khóa`, `app_en.arb: 4269 khóa`, `pure_l10n.dart: 803 khóa` (tổng `5.072` khóa khớp 100%, 0 lệch placeholder) | `0` |
| 2 | `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools` | `Formatted 1134 files (0 changed) in 2.64 seconds.` | `0` |
| 3 | `flutter analyze --fatal-infos --fatal-warnings` | `No issues found! (ran in 4.2s)` | `0` |
| 4 | `bash tools/check_file_length.sh` | Advisory (không chặn): `10 files >350 lines, 161 files 251-350 lines`; gọi tiếp `check_architecture.dart` (`929` lib + `195` test files, `0` violations, `0` file/feature cycles, `0` Cubit) & `check_quality_metrics.dart` (`20` baseline-held, `9` improved, `0` NEW/GREW) | `0` |
| 5 | `TZ=UTC flutter test --exclude-tags=golden --coverage -r compact` | **`+979: All tests passed!`** (`0` fail, `0` skip; tăng `+95` ca test hồi quy mới so với mốc `884` trước đó) | `0` |
| 6 | `TZ=UTC flutter test --tags=golden -r compact` | **`+14: All tests passed!`** (`0.00%` pixel diff trên cả 14 màn hình Light/Dark) | `0` |
| 7 | `TZ=Asia/Ho_Chi_Minh flutter test test/core/formatting/formatters_timezone_test.dart test/features/hr_ops/presentation/hr_drilldown_sheets_test.dart test/app/guard_shell_and_core_states_test.dart test/features/leave_requests/ test/features/personal_profile/ test/features/kitchen_ops/presentation/chef_screens_widget_test.dart -r compact` | **`+51: All tests passed!`** (xác minh bất biến múi giờ trên cả host UTC và ICT) | `0` |
| 8 | `tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py validate --all` & `registry --check --strict-unused` | `25/25` SVG PASS, `app_assets.dart` khớp 100%, `0` unused/duplicate | `0` |
| 9 | `bash -n .githooks/pre-commit mobile/tools/check_file_length.sh mobile/tools/run_quality_gates.sh` | Cú pháp Bash sạch, không lỗi | `0` |

> **Tổng kiểm thử tự động PASS:** **979** non-golden + **14** golden = **993 / 993 PASS** (`0` fail, `0` skip).

---

## 2. Độ phủ mã nguồn thực đo (`mobile/coverage/lcov.info` — `9e2119f`)

Trích xuất trực tiếp từ `mobile/coverage/lcov.info` (loại trừ `lib/l10n/gen/**`, không dùng số liệu lịch sử ngày 01/12):

| Tầng / Nhóm | Dòng được phủ (`LH`) | Tổng dòng (`LF`) | Tỷ lệ (`%`) |
|---|---:|---:|---:|
| **`core/`** | `5.344` | `5.735` | **`93,18%`** |
| **`app/`** | `788` | `1.088` | **`72,43%`** |
| **Tầng `bloc` (toàn bộ 79 BLoCs)** | `7.624` | `10.395` | **`73,34%`** |
| **Tầng `data` (mappers/repos)** | `3.932` | `5.893` | **`66,72%`** |
| **Tầng `domain` (entities/usecases)** | `2.246` | `4.237` | **`53,01%`** |
| **Tầng `ui_presentation` (pages/widgets/sheets)** | `19.831` | `32.532` | **`60,96%`** |
| **TOÀN BỘ `mobile/lib/` (trừ `l10n/gen`)** | **`40.044`** | **`60.192`** | **`66,53%`** |

---

## 3. Bằng chứng Build & Cài thiết bị thật Android (`--release` trên SHA cuối `9e2119f`)

- **Thiết bị thật:** `V2419A` (serial `10AFBL1UU600CUN`, kết nối USB)
- **Lệnh build:** `ORG_GRADLE_PROJECT_allowDebugReleaseSigning=true flutter build apk --release --dart-define=APP_ENV=staging --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1` (exit `0`, `41,1s`, R8 minify + resource shrinking bật; dùng debug-release cục bộ vì chưa có `android/key.properties` production, cơ chế fail-closed `HN-005` giữ nguyên)
- **Artifact:** `mobile/build/app/outputs/flutter-apk/app-release.apk` (`87,8 MB` fat APK gồm 3 ABI; tree-shaken `MaterialIcons-Regular.otf` giảm `96,4%`)
- **Kiểm tra 16 KB ELF (`python3 tools/check_16kb_elf.py`):** **PASS 8/8** thư viện 64-bit (`arm64-v8a` & `x86_64`)
- **Cài đặt & khởi chạy:** `adb -s 10AFBL1UU600CUN install -r` **Success** (không dùng `pm clear`), PID hoạt động `10613`, cold start sau nâng cấp `Displayed / Fully drawn: +685ms` (warm start trước đó `+191ms`), `logcat -b crash` và `*:E` sạch **0 crash / 0 lỗi Flutter**.

---

## 4. Hạng mục chưa chạy / Bị chặn bên ngoài (`NOT_RUN` / `BLOCKED_EXTERNAL`)

1. **Chụp màn hình Recents/App Switcher & kiểm định TalkBack/VoiceOver trên máy thật Android + iOS (`APP-01`, `UX-07`):** `BLOCKED_EXTERNAL` — đã xác minh mã nguồn & channel test (`native_privacy_shield_test.dart`), chưa có thao tác quan sát vật lý App Switcher và thiết bị iOS thật.
2. **Profile DevTools frame budget `p50/p95/p99` và soak test 50 vòng trên thiết bị thật Android/iOS (`PERF-03`, `PERF-04`):** `NOT_RUN` trên máy vật lý trong đợt này (chỉ mới đo cold start release `+191ms` trên `V2419A` và leak/dispose bằng unit/widget test).
3. **E2E toàn bộ 7 vai trò + nhân viên hỗ trợ với staging cô lập (`QA-05`):** `NOT_RUN` trong đợt này (không chạy probe ghi lên server staging chia sẻ nếu chưa có cửa sổ E2E riêng).
4. **Remote CI sau Batch 1 + 3A + 3B (`2a78df2`..`9e2119f`):** `NOT_RUN` vì tuân thủ mục 1 & 10 tài liệu V2 (**không tự push thẳng lên `main`**); toàn bộ cổng khớp 100% CI đã chạy và PASS cục bộ.
