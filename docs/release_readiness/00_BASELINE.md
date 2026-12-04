# 00 — BASELINE & HIỆN TRẠNG KỸ THUẬT (HOA NẮNG MOBILE)

**Ngày lập:** `2026-12-04`  
**Phạm vi:** Ứng dụng di động Flutter Android/iOS **Hoa Nắng School** (`school_mobile`)  
**Phiên bản `pubspec.yaml`:** `0.1.0+1`  
**Application ID / Bundle ID:** Android `vn.hoanang.school.school_mobile` | iOS `$(PRODUCT_BUNDLE_IDENTIFIER)` (khóa chính thức trước lần publish đầu trên App Store Connect)  
**Trạng thái phát hành hiện tại:** **`NO-GO PRODUCTION`** *(cả 2 GitHub Actions CI đều đã XANH 100% trên `a24e5ab`; chỉ còn các cổng phụ thuộc bên ngoài `BLOCKED_EXTERNAL`)*

---

## 1. Mốc Git & Cấu trúc Repository

Dự án tồn tại dưới hai bố cục Git cần đồng bộ chặt chẽ để tránh gãy CI/hook:

| Hạng mục | Monorepo phát triển (`school-management-mobile`) | Standalone Mirror (`hoa-nang-mobile`) |
|---|---|---|
| **Nhánh baseline** | `feat/green-sunshine-rebuild-v3` | `main` |
| **Baseline Commit SHA** | `4a8d02d8361b67f6c7fee3ed2cc6facfdc4f1329` | `e704df6b408260b2c7fafae631e9fb57a31e50ad` |
| **Vị trí mã nguồn Flutter** | Thư mục con `mobile/` (song song `backend/`, `frontend/`, `.github/`, `.githooks/`) | Gốc repository (`lib/`, `test/`, `android/`, `ios/`) |
| **Trạng thái Wave 1–3** | Đã hoàn thiện, kiểm chứng cục bộ và commit sạch | Đã đồng bộ fast-forward và xác minh 2/2 CI workflow xanh |
| **Verified Code Commit SHA** | `4c73588e14e0bc4d69f8f65d0e969984846bdbd3` | `a24e5ab68d60babb14e190d91996328663b5e9d5` |
| **Live Green CI Runs (`a24e5ab`)** | — | Engineering Quality Gates: `https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47272463362` (`success`)<br>Production Hardening & Asset Pipeline CI: `https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47272463391` (`success`, 6/6 jobs xanh kể cả Android 16 KB ELF & iOS macOS 26 / Xcode 26) |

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

| Chỉ số | Baseline (`4a8d02d` / `e704df6`) | Sau Wave 1 (`2026-12-04`, pre-commit) | Thay đổi chính |
|---|---:|---:|---|
| **Feature modules (`lib/features/*`)** | `27` | `27` | Giữ nguyên kiến trúc 27 phân hệ |
| **BLoC (`*_bloc.dart`)** | `78` | `79` | +1 `UnreadBadgesBloc` (`lib/app/shell/unread_badges_bloc.dart`) |
| **Cubit** | `0` | `0` | Cấm tuyệt đối theo `AGENTS.md` |
| **Page files (`*_page.dart`)** | `67` | `68` | +1 `TermsPage` (`lib/features/settings/presentation/pages/terms_page.dart`) |
| **Sheet widget files (`*/widgets/*sheet*.dart`)** | `92` (+1 helper) | `92` (+1 helper, +1 core `lucian_bottom_sheet.dart`) | 93 tệp khớp mẫu `*sheet*.dart` dưới `lib/features/*/widgets/` |
| **Tổng số tệp trong `lib/`** | `956` | `963` (`919` tệp `.dart` + ARB/l10n) | Thêm `RoleNavRegistry`, `UnreadBadgesBloc`, `TermsPage`, `LoginLegalFooter`, `ChatSafetyDialog` |
| **Tổng số tệp trong `test/`** | `195` | `205` (gồm 16 ảnh golden PNG) | +10 tệp unit/widget test mới cho bảo mật, timezone, idempotency, a11y, contract |
| **Khóa bản địa hóa (`app_vi.arb` / `app_en.arb`)** | `vi`/`en` chưa đồng bộ hoàn toàn | `1,139` / `1,139` khóa (0 diff) | `merge_arb.dart` + `flutter gen-l10n` PASS |
| **Tài nguyên (`assets/`)** | `207` tệp (~5,13 MB thô) | `207` tệp (~5,4 MB trên đĩa; không phải kích thước tải store) | 25/25 SVG qua `validate --all` + `registry --check --strict-unused` |
| **Endpoint SaaS đang gọi thực tế** | `234` cặp `(method, path)` | `236` cặp `(method, path)` | +2 endpoint chat thật: `GET /chat/unread`, `PATCH /chat/conversations/:id/archive` |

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
| **Sau Wave 1 — Local macOS (`TZ=UTC`, non-golden)** | `870` | `870` | `0` | `0` | Đã xác minh thêm trên `Asia/Ho_Chi_Minh` & `America/Los_Angeles` |
| **Sau Wave 1 — Local macOS (`TZ=UTC`, canonical golden)** | `14` | `14` | `0` | `0` | `0.00%` pixel diff (9 ảnh baseline đã review cập nhật đúng UI Wave 1; tách tag `golden` qua `dart_test.yaml`) |
| **Tổng hợp Sau Wave 1 (Local macOS, `TZ=UTC`)** | **`884`** | **`884`** | **`0`** | **`0`** | **0 lỗi, 0 bỏ qua; chờ xác minh live CI Linux/macOS sau push** |

### 5.2. So sánh Độ phủ Mã nguồn (LCOV — Số liệu thực, không làm tròn giả)

| Phạm vi đo LCOV | Baseline (`4a8d02d` / `e704df6`) | Sau Wave 1 (`2026-12-04`) | Biến động | Mục tiêu nội bộ (Master Plan §8) | Khoảng cách còn lại |
|---|---:|---:|---:|---:|---:|
| **Toàn bộ `lib/`** | `36,201 / 56,709` (`63.84%`) | `37,752 / 58,380` (`64.67%`) | `+0.83%` | — | Thông số tham chiếu |
| **Mã viết tay (loại trừ `l10n/gen`)** | `35,461 / 54,663` (`64.87%`) | `36,745 / 55,890` (`65.75%`) | `+0.88%` | `>= 80.00%` | **`-14.25%` (chưa đạt mục tiêu nội bộ)** |
| **Logic nghiệp vụ (`domain`/`data`/`bloc`)** | `12,750 / 19,529` (`65.29%`) | `13,006 / 19,776` (`65.77%`) | `+0.48%` | `>= 85.00%` | **`-19.23%` (chưa đạt mục tiêu nội bộ)** |
| **Vùng trọng yếu (`auth`/`network`/`storage`/`pickup`)** | `1,303 / 1,584` (`82.26%`) | `1,342 / 1,654` (`81.14%`) | `-1.12%` *(+70 dòng mới)* | `>= 90.00%` | **`-8.86%` (chưa đạt mục tiêu nội bộ)** |

> [!NOTE]
> Tỷ lệ vùng trọng yếu thay đổi từ `82.26%` xuống `81.14%` mặc dù số dòng được phủ tăng (`+39` dòng: `1,303 -> 1,342`), do bổ sung `+70` dòng mã phòng thủ mới ở xác thực, ghi log ẩn dữ liệu và khung pháp lý. Mục tiêu 80%/85%/90% là cổng nội bộ (không phải yêu cầu store) và cần tiếp tục tăng test thực chất trong Wave tiếp theo.

---

## 6. Cổng Tĩnh, Kiến trúc & Build Native đã xác minh Cục bộ (Sau Wave 1)

| Cổng kiểm tra | Lệnh / Cơ chế kiểm chứng | Kết quả (`2026-12-04`) |
|---|---|---|
| **Định dạng mã nguồn** | `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test tools` | **PASS** — `1,114` tệp, `0` tệp sai định dạng |
| **Phân tích tĩnh** | `flutter analyze --fatal-infos --fatal-warnings` | **PASS** — `0` issues |
| **Giới hạn độ dài tệp** | `bash tools/check_file_length.sh` | **PASS** — `0` tệp vượt `350` dòng |
| **Kiến trúc & chống rò log** | `dart run tools/check_architecture.dart --graph` | **PASS** — `0` vi phạm, `0` vòng lặp import, đã bật luật `RAW_DEV_LOG` |
| **Thước đo chất lượng** | `dart run tools/check_quality_metrics.dart` | **PASS** — `0` vi phạm mới hoặc suy giảm |
| **Đồng bộ L10n** | `dart run tools/merge_arb.dart` + `flutter gen-l10n` | **PASS** — `1,139` khóa mỗi ngôn ngữ (`vi`/`en`), `0` diff |
| **Asset Pipeline** | `validate --all` + `registry --check --strict-unused` | **PASS** — `25/25` SVG đạt, `0` asset mồ côi |
| **Android Debug APK & Manifest** | `flutter build apk --debug` (`82.4s`) + `aapt2 dump badging` | **PASS** — `targetSdkVersion='36'`, `compileSdkVersion='36'`, `minSdk='24'`; chỉ có quyền `INTERNET`, `ACCESS_NETWORK_STATE` và signature receiver |
| **Android 16 KB ELF Alignment** | `python3 tools/check_16kb_elf.py` | **PASS** — `7/7` thư viện native 64-bit căn chỉnh `0x10000` / `0x4000` |
| **Android Release Fail-Closed Signing** | Build release không keystore | **PASS** — thoát `exit 1` (không tự fallback debug keystore) |
| **iOS Simulator Build & Privacy Manifest** | `flutter build ios --simulator --no-codesign` (`82.6s`) | **PASS** — `build/ios/iphonesimulator/Runner.app/PrivacyInfo.xcprivacy` (`3,258 B`) đã đóng gói trong bundle |
| **iOS Plist & Swift 6 Concurrency** | `plutil -lint` (`PrivacyInfo.xcprivacy`, `Info.plist`) + `swiftc -typecheck` (Swift `6.3.3`) | **PASS** — hợp lệ cú pháp & `@MainActor` `NativePrivacyShieldManager` không cảnh báo |

---

## 7. Trạng thái Cập nhật sau Push & Hạng mục Chặn Ngoài

- [x] Ghi mã commit xác minh trên monorepo (`4c73588e14e0bc4d69f8f65d0e969984846bdbd3`) và standalone (`a24e5ab68d60babb14e190d91996328663b5e9d5`).
- [x] Gắn URL trực tiếp 2 lượt GitHub Actions xanh 100% (`47272463362` & `47272463391`).
- [ ] Gắn SHA-256 của Android AAB và iOS IPA đã ký bằng chứng chỉ Organization sau khi tháo gỡ `HN-015`.
