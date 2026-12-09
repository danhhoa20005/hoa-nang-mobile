# KINDEXA MOBILE — BẰNG CHỨNG THỰC THI KIỂM THỬ, QUALITY GATES & ĐỘ BAO PHỦ LCOV (`G6`)

- **Ngày giờ thực thi kiểm chứng cuối (`G6`):** `2026-12-08T18:53:10+07:00` → `2026-12-08T19:02:51+07:00` (`Asia/Ho_Chi_Minh`, kiểm thử chuẩn hóa dưới `TZ=UTC`, `TZ=Asia/Ho_Chi_Minh` và `TZ=America/Los_Angeles`)
- **Phiên bản & Mốc mã nguồn:**
  - `pubspec.yaml` / `AppBuildInfo`: **`0.2.5+7`**
  - Baseline tham chiếu đặc tả (standalone `kindexa` `main`): `c5e61418373bc21a0381be811acab8d1be9cdd5c`
  - Monorepo `HEAD` (`feat/green-sunshine-rebuild-v3`): `ec1a1a7bb7572ce21ad659657ee3960f89750303` (`WORKTREE_DIRTY = true` — giữ nguyên thay đổi chưa commit của phiên làm việc)
- **Môi trường & Toolchain thực chạy:**
  - `Flutter 3.44.4` (stable) · `Dart 3.12.2` · `macOS` (`darwin-arm64`)
  - `Xcode 26.6` (`17F113`, iOS Simulator SDK `26.5`)
  - `Android SDK 37.0.0` (`compileSdk / targetSdk = 36`, `minSdk = 24`, Gradle `9.1.0` SHA-256 pinned, NDK `28.2.13676358`)
- **CI URLs đối chiếu tại Baseline `c5e61418` (`v0.2.5+7`):**
  - CI Quality Gates: https://github.com/danhhoa20005/kindexa/actions/runs/48012638270 (`1,335` non-golden + `14` golden = `1,349` PASS)
  - CI Native & Asset Pipeline: https://github.com/danhhoa20005/kindexa/actions/runs/48012638256 (`PASS`)
  - CI Signed Release AAB (`85.4 MB`, `16 KB ELF` PASS): https://github.com/danhhoa20005/kindexa/actions/runs/48012638474 (`PASS`)
  *(Lưu ý: Do tuân thủ lệnh không tự động commit/push, các thay đổi `G1–G6` trong working tree mới được xác minh `100% PASS` cục bộ và sẽ tạo CI run mới sau khi Chủ dự án phê duyệt push).*

---

## 1. Bảng Kết quả Thực thi Toàn bộ Lệnh Cổng Kỹ thuật, Bảo mật, Asset & Native (Mục 13.1 & 13.2)

| # | Lệnh thực thi tại `mobile/` | Exit Code | Kết quả & Bằng chứng đầu ra thực tế |
|---:|---|---:|---|
| 1 | `flutter pub get --enforce-lockfile` | `0` | Khớp tuyệt đối `pubspec.lock`, `0` gói trôi phiên bản |
| 2 | `dart run tools/merge_arb.dart && flutter gen-l10n` | `0` | `app_vi.arb: 4,642 khóa` · `app_en.arb: 4,642 khóa` (`100%` parity) · `pure_l10n.dart: 808 khóa thuần Dart` |
| 3 | `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools` | `0` | `Formatted 1,216 files (0 changed)` |
| 4 | `flutter analyze --fatal-infos --fatal-warnings` | `0` | `No issues found!` (`0` errors, `0` warnings, `0` infos) |
| 5 | `dart run tools/check_architecture.dart --graph` | `0` | Quét `969` tệp `lib/` & `237` tệp `test/` trên `28` phân hệ: **`0` vi phạm kiến trúc/BLoC/bảo mật, `0` `Cubit`, `0` file cycles, `0` feature cycles** |
| 6 | `dart run tools/check_quality_metrics.dart` | `0` | Quét `969` tệp: **`0` vi phạm mới/hồi quy, `13` chỉ số legacy được cải thiện** |
| 7 | `TZ=UTC flutter test --exclude-tags=golden --coverage -r compact` | `0` | **`1,375 / 1,375 PASS` (`0` FAIL, `0` SKIP)** trong `03m01s`; xuất `coverage/lcov.info` |
| 8 | `TZ=UTC flutter test --tags=golden -r compact` | `0` | **`14 / 14 PASS` (`0` FAIL, `0` SKIP, `0.00%` pixel diff)** trong `02m05s` |
| 9 | `TZ=Asia/Ho_Chi_Minh flutter test test/core/formatting/formatters_timezone_test.dart -r compact` | `0` | **`5 / 5 PASS`** (không cộng trùng vào tổng số bài test) |
| 10 | `TZ=America/Los_Angeles flutter test test/core/formatting/formatters_timezone_test.dart -r compact` | `0` | **`5 / 5 PASS`** (không cộng trùng vào tổng số bài test) |
| 11 | `python3 tools/scan_secrets.py --self-test && python3 tools/scan_secrets.py` | `0` | `--self-test`: `7/7` dương (đã che) & `5/5` âm; quét `1,949` tệp: **`0` lộ lọt thông tin xác thực** |
| 12 | `python3 tools/verify_version_provenance.py --self-test && python3 tools/verify_version_provenance.py` | `0` | `1/1` hợp lệ & `6/6` lệch version + **cổng URL Store `1/1` hợp lệ & `7/7` URL sai bị chặn**; đồng bộ `0.2.5+7` trên cả 4 nguồn |
| 13 | `python3 tools/verify_supply_chain.py --self-test && python3 tools/verify_supply_chain.py` | `0` | `3/3` hợp lệ & `6/6` giả mạo bị bắt; 3 workflow ghim SHA 40-hex & quyền tối thiểu, Gradle SHA-256 pinned, `OFL.txt` hợp lệ |
| 14 | `python3 tools/verify_distribution_channel.py --run-gradle-checks` | `0` | Bắt `3/3` tổ hợp xung đột `store` + self-update; Store merged manifest có **`0`** `REQUEST_INSTALL_PACKAGES`/`FileProvider`; Internal merged manifest đủ quyền |
| 15 | `tools/asset_pipeline/.venv/bin/python -m pytest tools/asset_pipeline/tests -q` | `0` | **`28 passed in 1.56s`** |
| 16 | `tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py validate --all` | `0` | Toàn bộ `25/25` vector SVG đạt ngân sách kích thước/shape/command & bảo mật |
| 17 | `tools/asset_pipeline/.venv/bin/python tools/asset_pipeline/cli.py registry --check --strict-unused` | `0` | `[REGISTRY OK] lib/core/assets/app_assets.dart verified up-to-date` (`0` asset thừa) |
| 18 | `flutter build apk --debug --target-platform android-arm64 --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=https://staging.invalid/api/v1` *(chạy tách ABI tuần tự do ổ đĩa máy chủ còn `2.1 GiB` trống)* | `0` | `✓ Built build/app/outputs/flutter-apk/app-debug.apk` (`35.6s`) |
| 19 | `python3 tools/check_16kb_elf.py build/app/outputs/flutter-apk/app-debug.apk` | `0` | **`6 / 6` thư viện 64-bit (`arm64-v8a`, `x86_64`) đạt `p_align >= 0x4000` (`16 KB`–`64 KB`)**, `0` lỗi (`2` thư viện 32-bit `SKIP` đúng chuẩn) |
| 20 | `flutter build ios --simulator --debug --no-codesign --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=https://staging.invalid/api/v1` | `0` | `✓ Built build/ios/iphonesimulator/Runner.app` (`34.6s`, `pod install` `873ms`) |
| 21 | `plutil -lint ios/Runner/PrivacyInfo.xcprivacy ios/Runner/Info.plist build/ios/iphonesimulator/Runner.app/PrivacyInfo.xcprivacy` | `0` | Cả 3 tệp nguồn và bản đóng gói trong `Runner.app` đều báo **`OK`** |

---

## 2. Thống kê Kiểm thử Tự động (Không Cộng Trùng)

- **Tập bài kiểm thử độc nhất (`Disjoint Test Count`):**
  - Non-golden (`--exclude-tags=golden`): **`1,375` bài** (`1,375 PASS`, `0 FAIL`, `0 SKIP`) — tăng **`+39` bài hồi quy & hợp đồng thực chất** so với baseline đầu phiên (`1,336 PASS / 1 FAIL`, và `+40` bài so với CI `c5e61418` `1,335 PASS`).
  - Golden (`--tags=golden`): **`14` bài** (`14 PASS`, `0 FAIL`, `0 SKIP`, `0.00%` sai lệch pixel).
  - **Tổng số bài kiểm thử độc nhất thực chạy:** **`1,389` bài (`1,389 PASS`, `0 FAIL`, `0 SKIP`)**.
  - *(Các lượt chạy lặp `formatters_timezone_test.dart` dưới `TZ=Asia/Ho_Chi_Minh` và `TZ=America/Los_Angeles` được ghi nhận làm bằng chứng đa múi giờ nhưng **không cộng thêm** vào tổng `1,389`).*

---

## 3. Bảng Đối chiếu Độ Bao phủ LCOV Trước và Sau Nâng cấp (`QA-01`)

> **Quy tắc mẫu số minh bạch:** Giữ nguyên công thức phân tầng LCOV giữa `G0-04` (Baseline) và `G6` (Final), tuyệt đối không loại bớt tệp khó test để làm đẹp tỷ lệ phần trăm.

| Tầng Độ Bao phủ (`coverage/lcov.info`) | Baseline `G0-04` (`LH / LF`) | Sau Nâng cấp `G6` (`LH / LF`) | Thay đổi Thực tế | Mục tiêu Nội bộ (`QA-01`) & Phân tích Khoảng trống Còn lại |
|---|---:|---:|---:|---|
| **`LCOV_TOTAL`** *(Toàn bộ `lib/`, gồm cả `12,071` dòng L10n VI/EN sinh tự động)* | `55,149 / 84,870` (**`64.98%`**) | **`57,183 / 85,041` (`67.24%`)** | **`+2,034` dòng (`+2.26%`)** | Chứa `lib/l10n/gen/app_localizations_{vi,en}.dart` (`4,642 × 2` getter chuỗi song ngữ). |
| **`HANDWRITTEN`** *(Loại `lib/l10n/gen/` & `*.g.dart`)* | `51,091 / 72,799` (**`70.18%`**) | **`53,050 / 72,970` (`72.70%`)** | **`+1,959` dòng (`+2.52%`)** | Mục tiêu nội bộ `>= 80%` (còn cách `-7.30%` / `5,326` dòng, chủ yếu nằm ở các nhánh UI/bottom-sheet phụ của 5 vai trò vận hành). |
| **`DOMAIN_DATA_BLOC`** *(`features/*/{domain,data,bloc}` + `core/{network,storage,crypto,errors,result,session,utils,formatting}`)* | `16,991 / 24,309` (**`69.90%`**) | **`19,828 / 25,536` (`77.65%`)** | **`+2,837` dòng (`+7.75%`)** | Mục tiêu nội bộ `>= 85%` (còn cách `-7.35%` / `1,878` dòng, phần lớn là `props` Equatable của các lớp `Event`/`Entity` thuần dữ liệu và nhánh BLoC drilldown phụ). |
| **`CRITICAL_PATHS` *(Logic lõi phi giao diện: `auth`, `network`, `storage`, `crypto`, `pickups`, `tuition`, `route_guard`, `app_config`)*** | `2,511 / 3,063` (**`81.98%`**) | **`2,690 / 3,134` (`85.83%`)** | **`+179` dòng (`+3.85%`)** | Mục tiêu nội bộ `>= 90%` (còn cách `-4.17%` / `131` dòng, chủ yếu là các hằng số đường dẫn chưa gọi trực tiếp trong `api_endpoints.dart` và `props` của `teacher_pickup_event.dart` / `pickup_otp_entities.dart`). *(Nếu tính gộp cả UI page/widget của `auth`/`pickups`/`tuition`: `5,073 / 6,169 = 82.23%`).* |

---

## 4. Tầng Kiểm thử Chưa Chạy & Lý do Trung thực

1. **Staging Live Multi-Tenant & Push (`STAGING_LIVE` — `BLOCKED_EXTERNAL`):** Chưa chạy `BTEST-01..06` / `BTEST-01..12` trên server thật vì chưa được cấp cặp Tenant Staging A/B dữ liệu giả tách biệt trường thật (`DEP-02`, `DEP-03`, `DEP-05`).
2. **Thiết bị Vật lý & Trợ năng Phần cứng (`PHYSICAL_DEVICE` — `DEVICE_ONLY`):** Chưa chạy `FTEST-01..12`, TalkBack/VoiceOver phần cứng và benchmark `--profile` `>= 20` cold starts / soak 30–60 phút (`DEP-04`, `DEP-09`).
