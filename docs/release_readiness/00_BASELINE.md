# 00 — BASELINE & HIỆN TRẠNG KỸ THUẬT (HOA NẮNG MOBILE)

**Ngày lập:** `2026-12-07`  
**Phạm vi:** Ứng dụng di động Flutter Android/iOS **Hoa Nắng School** (`school_mobile`)  
**Phiên bản `pubspec.yaml`:** `0.2.0+2`  
**Application ID / Bundle ID:** Android `vn.hoanang.school.school_mobile` | iOS `$(PRODUCT_BUNDLE_IDENTIFIER)` (khóa chính thức trước lần publish đầu trên App Store Connect)  
**Trạng thái phát hành hiện tại:** **`NO-GO PRODUCTION`** *(toàn bộ cổng kiểm định mã nguồn Mobile & bộ test `1,242/1,242` đã XANH 100% cục bộ; chờ push xác minh lại CI trên commit mới nhất và gỡ `13` cổng phụ thuộc bên ngoài `BLOCKED_EXTERNAL`)*

---

## 1. Mốc Git & Cấu trúc Repository

Dự án tồn tại dưới hai bố cục Git cần đồng bộ chặt chẽ để tránh gãy CI/hook:

| Hạng mục | Monorepo phát triển (`school-management-mobile`) | Standalone Mirror (`hoa-nang-mobile`) |
|---|---|---|
| **Nhánh hiện hành** | `feat/green-sunshine-rebuild-v3` | `main` |
| **Baseline gốc (04/12)** | `4a8d02d8361b67f6c7fee3ed2cc6facfdc4f1329` | `e704df6b408260b2c7fafae631e9fb57a31e50ad` |
| **Vị trí mã nguồn Flutter** | Thư mục con `mobile/` (song song `backend/`, `frontend/`, `.github/`, `.githooks/`) | Gốc repository (`lib/`, `test/`, `android/`, `ios/`) |
| **Commit đã push gần nhất** | `492a50a6e8fee6a44d15f98351cc552d69f4609b` (+ working tree `v0.2.0+2` UI/UX & Release Audit) | `12c098c26b1bc560fdc0296401283c5d9eda237e` |
| **Live Green CI Runs gần nhất** | — | Commit `12c098c`: Engineering Quality Gates [`47743008026`](https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47743008026) (`success`) & Production Hardening / Asset Pipeline CI [`47743008160`](https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47743008160) (`success`, 6/6 jobs xanh) |

> [!IMPORTANT]
> Mọi số liệu cũ trong tài liệu lịch sử `docs/production_hardening/09_FINAL_SCORECARD.md` (94,5/100 hay coverage 75,44% ngày 01/12) **không được coi là hiện hành**. Toàn bộ bảng dưới đây chỉ dùng kết quả đo trực tiếp từ baseline `4a8d02d` / `e704df6` và kết quả thực chạy sau Wave 1 ngày `2026-12-04`.

---

## 2. Môi trường & Toolchain đã xác minh

| Thành phần | Phiên bản / Cấu hình xác minh | Bằng chứng / Ghi chú |
|---|---|---|
| **Flutter SDK** | `3.44.4` (channel `stable`) | `flutter --version` (local macOS) |
| **Dart SDK** | `3.12.2` (`sdk: ^3.12.2`) | `pubspec.yaml:7` |
| **Xcode** | `26.6` (Build `17F113`) | Đáp ứng mốc Apple từ 28/04/2026 (Xcode 26+) |
| **iOS SDK & Swift** | iOS SDK `26.5` / Swift `6.3.3` | `flutter build ios --simulator --no-codesign` & `swiftc -typecheck` PASS |
| **iOS Deployment Target** | `13.0` (`IPHONEOS_DEPLOYMENT_TARGET = 13.0`, `Podfile` `platform :ios, '13.0'`) | Đáp ứng mốc Apple từ 09/09/2026 (iOS 13+) |
| **Android SDK / NDK** | `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`, `ndk = 28.2.13676358` | Xác nhận từ `aapt2 dump badging` trên APK thật |
| **Android Build Stack** | AGP `9.0.1`, Gradle `9.1.0`, JVM target `17` | `useLegacyPackaging = false` (16 KB page alignment) |
| **Kiến trúc ứng dụng** | Feature-first Clean Architecture, **Full BLoC (0 Cubit)**, `dio` `^5.11.1`, `get_it` `^9.3.0`, `go_router` `^18.1.4`, `flutter_secure_storage` `^11.2.0` | Kiểm soát bởi `tools/check_architecture.dart --graph` |

---

## 3. Kiểm kê Mã nguồn (Codebase Inventory)

| Chỉ số | Baseline (`4a8d02d` / `e704df6`) | Hiện hành (`2026-12-07`, `v0.2.0+2`) | Thay đổi chính |
|---|---:|---:|---|
| **Feature modules (`lib/features/*`)** | `27` | `28` | +1 `app_update` (khóa tắt mặc định trên Store build qua `ENABLE_GITHUB_SELF_UPDATE=false`) |
| **BLoC (`*_bloc.dart`)** | `78` | `83` | `0` Cubit; bổ sung `UnreadBadgesBloc`, `AppUpdateBloc`, `StudentGrowthBloc`, `StudentVaccinationBloc`, v.v. |
| **Cubit** | `0` | `0` | Cấm tuyệt đối theo `AGENTS.md` |
| **Page files (`*_page.dart`)** | `67` | `68` (`69` lớp Page) | Đủ 7 vai trò + subtype |
| **Sheet widget files (`*sheet*.dart`)** | `92` (+1 helper) | `109` (+1 core `lucian_bottom_sheet.dart`) | Bổ sung 17 sheet chi tiết/nghiệp vụ cho Phụ huynh & Giáo viên |
| **Tổng số tệp Dart trong `lib/`** | `919` | `964` | Quét sạch bởi `tools/check_architecture.dart` (`0` vi phạm, `0` chu trình) |
| **Tổng số tệp test (`test/*_test.dart`)** | `179` | `219` (+32 ảnh golden macOS & Linux) | Bổ sung `a2_p0_security_and_mutation_safety_test.dart`, `xui_ui_ux_release_audit_test.dart`, `push_notification_and_alerts_test.dart`, v.v. |
| **Khóa bản địa hóa (`app_vi.arb` / `app_en.arb`)** | `vi`/`en` chưa đồng bộ hoàn toàn | `4,583` / `4,583` khóa (`+808` `PureL10n`, `0` diff) | 100% song ngữ VI/EN toàn bộ 7 vai trò (`localization_purity_test.dart` PASS) |
| **Tài nguyên (`assets/`)** | `207` tệp (~5,13 MB thô) | `207` tệp (~5,4 MB trên đĩa) | 25/25 SVG qua `validate --all` + `registry --check --strict-unused` |
| **Endpoint SaaS đang gọi thực tế** | `234` cặp `(method, path)` | `239` cặp `(method, path)` | Khớp 100% `assembleSaasApp.js` (`0` thay đổi backend) |

---

## 4. Lỗi Baseline trên GitHub Actions (Trước Wave 1)

Tại thời điểm kiểm toán baseline (`e704df6`), **12/12 lượt GitHub Actions gần nhất đều thất bại**:

1. **Engineering CI Run `47251919700` — `FAILED`**
   - Nguyên nhân gốc: Script kiểm tra báo `Missing root AGENTS.md or mobile/AGENTS.md`; cấu hình workflow tham chiếu đường dẫn `.githooks/` và artifact theo layout monorepo cũ không khớp khi chạy ở standalone repo.
2. **Production CI Run `47251919678` (Job `144769566388`) — `FAILED` (`821 PASS / 16 FAIL`)**
   - `14` bài test golden (`16` tệp PNG) sai khác `2.03% – 5.16%` do khác biệt rasterizer font giữa **macOS CoreText** (nơi sinh ảnh baseline) và **Linux FreeType** (runner CI).
   - `2` bài widget test lỗi phụ thuộc múi giờ `TZ=UTC` tại `test/features/hr_ops/presentation/hr_drilldown_sheets_test.dart:234` và `test/app/guard_shell_and_core_states_test.dart:344`.
   - Các job `Android smoke` và `iOS smoke` bị `SKIPPED` dây chuyền do job test thất bại.
   - Các bước `flutter analyze`, `check_architecture`, `check_quality_metrics` và `asset security` đã qua ở baseline.

---

## 5. So sánh Kết quả Kiểm thử & Độ phủ LCOV (Baseline vs Sau Wave 1)

### 5.1. Kết quả chạy Test Suite

| Môi trường / Mốc | Tổng số test | PASS | FAIL | SKIP | Ghi chú |
|---|---:|---:|---:|---:|---|
| **Baseline — Local macOS (`Asia/Ho_Chi_Minh`)** | `837` | `837` | `0` | `0` | Không phát hiện lỗi `TZ=UTC` và khác biệt font Linux |
| **Baseline — Linux CI Run `47251919678` (`TZ=UTC`)** | `837` | `821` | `16` | `0` | 14 golden (16 PNG) + 2 test timezone |
| **Hiện hành (`2026-12-07`, `v0.2.0+2`, non-golden `TZ=UTC`)** | `1,228` | `1,228` | `0` | `0` | Xác minh thêm trên `Asia/Ho_Chi_Minh` & `America/Los_Angeles` |
| **Hiện hành (`2026-12-07`, `v0.2.0+2`, canonical golden)** | `14` | `14` | `0` | `0` | `0.00%` pixel diff (`16` ảnh macOS + `16` ảnh Linux `test/app/goldens/linux/*.png`) |
| **Tổng hợp Hiện hành (Local macOS, `TZ=UTC`)** | **`1,242`** | **`1,242`** | **`0`** | **`0`** | **`0` lỗi, `0` bỏ qua (`tools/run_quality_gates.sh --full` PASS)** |

### 5.2. So sánh Độ phủ Mã nguồn (LCOV — Số liệu thực, không làm tròn giả)

| Phạm vi đo LCOV | Baseline (`4a8d02d`) | Sau Wave 1 (`04/12`) | Hiện hành (`07/12`, `v0.2.0+2`) | Mục tiêu nội bộ (Master Plan §8) | Khoảng cách còn lại |
|---|---:|---:|---:|---:|---:|
| **Toàn bộ `lib/`** *(gồm cả `4,583` khóa VI/EN `l10n/gen`)* | `36,201 / 56,709` (`63.84%`) | `37,752 / 58,380` (`64.67%`) | `52,838 / 81,850` (`64.55%`) | — | Thông số tham chiếu |
| **Mã viết tay (loại trừ `l10n/gen`)** | `35,461 / 54,663` (`64.87%`) | `36,745 / 55,890` (`65.75%`) | **`48,872 / 69,901` (`69.92%`)** | `>= 80.00%` | **`-10.08%` (`+4.17%` so với Wave 1)** |
| **Logic nghiệp vụ (`domain`/`data`/`bloc`)** | `12,750 / 19,529` (`65.29%`) | `13,006 / 19,776` (`65.77%`) | **`15,847 / 22,988` (`68.94%`)** | `>= 85.00%` | **`-16.06%` (`+3.17%` so với Wave 1)** |
| **Vùng trọng yếu (`auth`/`network`/`storage`/`pickup`)** | `1,303 / 1,584` (`82.26%`) | `1,342 / 1,654` (`81.14%`) | **`1,674 / 2,117` (`79.07%`)** | `>= 90.00%` | **`-10.93%` (`+332` dòng phủ mới)** |

> [!NOTE]
> Tỷ lệ vùng trọng yếu thay đổi từ `82.26%` xuống `81.14%` mặc dù số dòng được phủ tăng (`+39` dòng: `1,303 -> 1,342`), do bổ sung `+70` dòng mã phòng thủ mới ở xác thực, ghi log ẩn dữ liệu và khung pháp lý. Mục tiêu 80%/85%/90% là cổng nội bộ (không phải yêu cầu store) và cần tiếp tục tăng test thực chất trong Wave tiếp theo.

---

## 6. Cổng Tĩnh, Kiến trúc & Build Native đã xác minh Cục bộ (Sau Wave 1)

| Cổng kiểm tra | Lệnh / Cơ chế kiểm chứng | Kết quả (`2026-12-07`, `v0.2.0+2`) |
|---|---|---|
| **Định dạng mã nguồn** | `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools` | **PASS** — `1,193` tệp, `0` tệp sai định dạng |
| **Phân tích tĩnh** | `flutter analyze --fatal-infos --fatal-warnings` | **PASS** — `0` issues |
| **Độ dài tệp & Ratchet chất lượng** | `dart run tools/check_quality_metrics.dart` *(LOC là advisory theo `AGENTS.md`)* | **PASS** — `964` tệp, `13` chỉ số cải thiện, `0` vi phạm mới hoặc suy giảm |
| **Kiến trúc & chống rò log** | `dart run tools/check_architecture.dart` | **PASS** — `964` lib + `219` test, `0` vi phạm, `0` vòng lặp import, `0` Cubit, bật `RAW_DEV_LOG` |
| **Đồng bộ L10n** | `dart run tools/merge_arb.dart` + `flutter gen-l10n` + `localization_purity_test.dart` | **PASS** — `4,583` khóa mỗi ngôn ngữ (`vi`/`en`) + `808` `PureL10n`, `0` diff, `0` chuỗi rò rỉ |
| **Android Debug APK & Manifest** | `flutter build apk --debug` (`20.6s`) + `aapt2 dump badging` | **PASS** — `versionCode='2'`, `versionName='0.2.0'`, `targetSdkVersion='36'`, `compileSdkVersion='36'`; quyền tối thiểu (`INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `VIBRATE`); SHA-256 `f73cecd843692a2acce7d4a0a06d34a357d7eb0eac1ebb167dbfef4b5255952c` |
| **Android 16 KB ELF Alignment** | `python3 tools/check_16kb_elf.py` | **PASS** — `7/7` thư viện native 64-bit căn chỉnh `0x10000` / `0x4000` |
| **Android Release Fail-Closed Signing** | `flutter build appbundle --release` (không keystore) | **PASS** — thoát `exit 1` với `SECURITY (HN-005)` (không tự fallback debug keystore) |
| **iOS Simulator Build & Privacy Manifest** | `flutter build ios --simulator --debug --no-codesign` (`18.5s`) | **PASS** — `build/ios/iphonesimulator/Runner.app/PrivacyInfo.xcprivacy` (`4,029 B`, `9` nhóm dữ liệu) đã đóng gói trong bundle |
| **iOS Plist & Swift 6 Concurrency** | `plutil -lint` (`PrivacyInfo.xcprivacy`, `Info.plist`) + `swiftc -typecheck` (Swift `6.3.3`) | **PASS** — hợp lệ cú pháp & `@MainActor` `NativePrivacyShieldManager` không cảnh báo |

---

## 7. Trạng thái Cập nhật sau Push & Hạng mục Chặn Ngoài

- [x] Ghi mã commit xác minh trên monorepo (`4c73588e14e0bc4d69f8f65d0e969984846bdbd3`) và standalone (`a24e5ab68d60babb14e190d91996328663b5e9d5`).
- [x] Gắn URL trực tiếp 2 lượt GitHub Actions xanh 100% (`47272463362` & `47272463391`).
- [ ] Gắn SHA-256 của Android AAB và iOS IPA đã ký bằng chứng chỉ Organization sau khi tháo gỡ `HN-015`.
