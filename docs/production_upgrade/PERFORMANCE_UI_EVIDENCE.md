# KINDEXA MOBILE — BẰNG CHỨNG HIỆU NĂNG, DUNG LƯỢNG GÓI, UI/UX & TRỢ NĂNG (`G4–G6`)

- **Phiên bản ứng dụng:** `0.2.5+7` · Monorepo `HEAD`: `ec1a1a7bb7572ce21ad659657ee3960f89750303` (tham chiếu đặc tả `c5e61418373bc21a0381be811acab8d1be9cdd5c`)
- **Nguyên tắc trung thực số liệu:** Tách bạch tuyệt đối giữa **(A) Bằng chứng đo đạc/kiểm thử tự động đã thực thi trên máy kiểm định & CI** và **(B) Các phép đo phần cứng `--profile`/`--release` trên thiết bị vật lý thuộc phạm vi `DEVICE_ONLY` (`DEP-09`)** — tuyệt đối không dùng số đo máy chủ macOS hay giả lập để thay cho số đo điện thoại thật.
- **Liên kết hồ sơ gốc:** [MOBILE_PERFORMANCE_BASELINE.md](../operations/MOBILE_PERFORMANCE_BASELINE.md), [08_PERFORMANCE_REPORT.md](../release_readiness/08_PERFORMANCE_REPORT.md), [UI_MICRO_QA_REPORT.md](../ui_micro_standard/UI_MICRO_QA_REPORT.md), [ASSET_INVENTORY.md](../assets/ASSET_INVENTORY.md).

---

## 1. Bằng chứng Tinh gọn Tài nguyên & Dung lượng Gói Cài đặt (`ASSET-01`, `PERF-02`)

### 1.1. Kết quả Cắt giảm Tài nguyên Đóng gói Trước và Sau Nâng cấp `G4/G5`

| Chỉ số Tài nguyên `pubspec.yaml` | Trước `G4` (Working Tree đầu phiên) | Sau `G4/G5` (`HEAD` + Nâng cấp) | Chênh lệch thực đo | Bằng chứng Công cụ |
|---|---:|---:|---:|---|
| **Số tệp đồ họa/hình ảnh (`assets/` trừ font)** | `224` tệp | **`139` tệp** | **`-85` tệp không tham chiếu** | `asset_pipeline/cli.py registry --check --strict-unused` (`PASS`, `0` orphan/unused) |
| **Số tệp font chữ tiếng Việt (`Nunito`)** | `5` tệp TTF (`+1` `OFL.txt`) | **`5` tệp TTF** (`Regular..ExtraBold`) | Giữ nguyên `100%` dấu tiếng Việt | `verify_supply_chain.py` & `14/14` Golden `0.00%` diff |
| **Tổng số tệp đóng gói vào bundle ứng dụng** | `229` tệp | **`144` tệp** | **`-85` tệp (`-37.1%` số tệp)** | `asset_pipeline/cli.py validate --all` (`PASS`) |
| **Tổng dung lượng tài nguyên đóng gói** | `6,075,655 B` (`5.79 MiB`) | **`5,528,731 B` (`5.27 MiB`)** | **`-546,924 B` (`-534.1 KiB`)** | Đo trực tiếp trên cây `assets/` |
| **`MaterialIcons-Regular.otf` (Tree-Shaking)** | `1,645,184 B` (gốc SDK) | **`58,632 B`** (bản Release) | **`-96.4%` (`-1.51 MiB`)** | Flutter Release Icon Tree-Shaking |

### 1.2. Đối chiếu Kích thước Artifact theo Cùng Chế độ Build & Kiến trúc ABI

| Artifact / Kênh phân phối | Kiến trúc ABI | Kích thước | Căn chỉnh `16 KB ELF` | Nguồn Bằng chứng |
|---|---|---:|---|---|
| **Signed Android Release AAB (`APP_CHANNEL=store`)** | Đa ABI (Play Dynamic Delivery tự tách khi tải) | **`85.4 MB`** *(ước tải về máy `arm64`: `~22–26 MB`)* | **`PASS`** | CI Run `48012638474` tại baseline `0.2.5+7` (`c5e61418`); chờ Play Console acceptance (`DEP-07`) |
| **Universal Release APK (`APP_CHANNEL=internal`)** | Gộp 3 ABI (`arm64-v8a` + `armeabi-v7a` + `x86_64`) không nén `.so` | **`91.27 MB`** *(trước khi trừ `-0.53 MiB` asset)* | **`8/8 PASS`** | GitHub Release `v0.2.5`; nặng do chứa x3 cặp `libflutter.so` + `libapp.so` không nén chuẩn 16 KB |
| **Split-per-ABI Release APK (`arm64-v8a`)** | `arm64-v8a` (`>95%` máy Android thực tế) | **`~32.8 – 33.3 MB`** | **`PASS`** | Giảm `~63.5%` so với Universal APK; được `AppUpdateInfo.selectAssetForAbis` tự động ưu tiên tải |
| **Split-per-ABI Release APK (`armeabi-v7a`)** | `armeabi-v7a` (thiết bị 32-bit cũ) | **`~31.0 – 31.5 MB`** | **`PASS`** | Bảo toàn hỗ trợ thiết bị đời cũ của phụ huynh/nhân sự |
| **Android Debug Smoke APK (`G6`)** | Debug multi-ABI (`staging.invalid`) | Smoke build cục bộ | **`PASS` (`check_16kb_elf.py`)** | Thực thi trực tiếp trong cổng `G6` |
| **iOS Simulator Debug App (`G6`)** | `arm64` Simulator (`Xcode 26.6`, `--no-codesign`) | Smoke build cục bộ | N/A (Mach-O) | Thực thi trực tiếp trong cổng `G6` + `plutil -lint PrivacyInfo.xcprivacy` `OK` |
| **iOS App Store IPA & App Thinning Report** | `arm64` iOS `15.0+` | Chưa xuất | N/A | **`BLOCKED_EXTERNAL` (`DEP-07`)** — chờ chứng chỉ Apple Distribution Organization |

---

## 2. Bằng chứng Kiểm toán Vòng đời Tài nguyên, Bộ nhớ & Sức bền (`PERF-01`)

1. **Giải phóng Tài nguyên Lifecycle (`0` Memory/Timer Leak):**
   - Kiểm toán toàn bộ `969` tệp `lib/**/*.dart` trên `28` phân hệ: **`100%` tài nguyên sở hữu** (bao gồm `129` trường `Timer` / `StreamSubscription` / `Controller` cấp BLoC & trang cốt lõi, tổng `365/365` điểm khởi tạo `TextEditingController`, `ScrollController`, `FocusNode`, `TabController`, `PageController`, `AnimationController`, `Timer`, `StreamSubscription` trên toàn bộ page & bottom sheet) đều có lệnh `.cancel()` / `.dispose()` / `.close()` đối xứng.
   - `ops_bloc_cancellation_test.dart` xác minh toàn bộ các BLoC điều hành (`principal_ops`, `accounting_ops`, `kitchen_ops`, `hr_ops`, `guard_ops`, `staff_tasks`) hủy `CancellationToken` ngay khi `close()`, không phát state sau khi đóng.
2. **Dừng Polling Nền & Bảo vệ Pin:**
   - `ChatThreadBloc` hủy `_pollTimer` tức thì khi nhận `ChatThreadVisibilityChanged(visible: false)` hoặc `close()`.
   - `UnreadBadgesBloc` tạm dừng timer khi `UnreadBadgesLifecycleChanged(paused: true)` (ứng dụng vào background).
3. **Giới hạn Giải mã Ảnh & Dọn Bộ nhớ Phiên (`ImageCache` + Soak Test Tự động):**
   - `bootstrap.dart` khóa trần `PaintingBinding.instance.imageCache` ở **`120` ảnh / `64 MiB`**; các danh sách dài dùng `ListView.builder` / `SliverList` ảo hóa phần tử.
   - `test/qa/ops_wave4_performance_soak_test.dart` vượt qua **`60` lần đổi con/lớp liên tiếp** (gom tải qua `restartable()`, `0` rò dữ liệu chéo trẻ) và **`50` chu kỳ đăng xuất/đăng nhập liên tiếp** (`currentSize == 0`, `ChatDraftMemory` sạch `100%`).

---

## 3. Bằng chứng UI/UX Micro Design, Trợ năng & Đa Màn hình (`UX-01..05`, `A11Y-01`, `L10N-01`)

1. **Cổng UI Micro Standard & Golden Visual Regression (`0.00%` Pixel Diff):**
   - Đã khắc phục toàn bộ `7/7` vi phạm khoảng cách thô (`MIC-015`) tại `facebook_menu_cards.dart` và `account_profile_card.dart`.
   - `test/core/theme/ui_micro_standard_verification_test.dart`: **`PASS 100%`** (kiểm chứng tỷ lệ tương phản WCAG AA `>= 4.5:1` chữ thường / `>= 3.0:1` chữ lớn trên cả Light & Dark cho tất cả 7 bảng màu vai trò, vùng chạm `>= 48dp`, token bán kính/khoảng cách).
   - `TZ=UTC flutter test --tags=golden -r compact`: **`14 / 14 PASS`** (`0.00%` sai lệch pixel so với ảnh chuẩn trong `docs/ui_micro_standard/VISUAL_EVIDENCE/` — bao gồm `splash_light/dark`, `onboarding_1..3`, `login_light/dark`, `parent_home_light/dark`, `teacher_home_light/dark`, `menu_teacher_light/dark`, `components_teacher`, `notched_bar_positions`, `sunny_garden_gallery_dark`).
2. **Trợ năng Cỡ chữ `200%`, Đường cong Phi tuyến OS & Chống Cắt chữ (`A11Y-01`):**
   - `0` xuất hiện `TextOverflow.ellipsis` trong toàn bộ `lib/` (ngoài `lib/l10n/`), được khóa tự động bởi `localization_purity_test.dart`.
   - `test/core/widgets/app_readable_text_and_scale_test.dart` xác minh:
     - `AppTextScale.clampToMinimum` bảo toàn nguyên vẹn đường cong `TextScaler` phi tuyến của Android 14+/iOS (`14pt → 28pt [2.0x]`, `28pt → 40.6pt [1.45x]`, không bị kẹp phẳng tuyến tính).
     - Dựng khung hẹp `320×640` / `320×568 @ 200%` và xoay ngang `852×393` không phát sinh `RenderFlex overflowed`.
     - Tìm kiếm lối tắt Menu tiếng Việt không dấu (`'chuyen can'`, `'diem danh'`, `'don xin nghi'`) khớp chính xác 100%.
   - `RoleShellScaffold` tự động mở rộng thời gian nhấn back lần 2 thoát ứng dụng từ `2 giây` lên **`5 giây`** khi `MediaQuery.accessibleNavigationOf(context) == true`, đồng thời hỗ trợ cử chỉ chạm đơn 2 bước thay thế kéo trượt trên `LucianSlideConfirm`.

---

## 4. Các Hạng mục Thiết bị Vật lý Chưa Chạy & Điều kiện Mở khóa (`DEVICE_ONLY` — `DEP-09`)

| Hạng mục Kiểm chứng Thực địa | Mục tiêu Nghiệm thu | Lý do chưa chạy trong lượt `G6` tự động | Chủ sở hữu |
|---|---|---|---|
| **Cold Start `P95` (`N >= 20` lần/cấu hình)** | `<= 3.0s` trên Android tầm trung RAM 4 GB & iPhone thật ở bản `--profile`/`--release` (tách thời gian khởi tạo app khỏi mạng) | Cần chạy trực tiếp bản `--profile`/`--release` ký hợp lệ trên máy Android 4 GB & iPhone thực tế (không dùng bản debug hay số đo máy Mac) | QA Mobile Lab (`DEP-09`) |
| **Frame Budget `60Hz`/`120Hz` & Soak `30–60 phút`** | Jank `< 1%` khi cuộn lớp 40 trẻ & chat 200 tin; RAM sau GC ổn định, máy không nóng bất thường | Cần đo DevTools Timeline/Memory/Battery trực tiếp trên Android & iPhone thật kết nối tenant staging dữ liệu giả | QA Mobile Lab (`DEP-09`) |
| **TalkBack (Android) & VoiceOver (iOS) Toàn luồng** | Đọc đúng nhãn, vai trò, trạng thái cảnh báo dị ứng, OTP và thứ tự tiêu điểm trên 7 vai trò | Cần kiểm thử viên thao tác trực tiếp bằng trình đọc màn hình phần cứng trên Android 14–16 & iPhone iOS 17–26 | QA Mobile Lab (`DEP-09`) |
| **Màn che `FLAG_SECURE` & iOS App Switcher Blur** | Màn hình Đa nhiệm (Recents) che kín dữ liệu trẻ em/học phí/bảng lương; không nháy khi dùng Autofill | Cần chụp/quay bằng chứng phần cứng trên tối thiểu 1 máy Android thật và 1 máy iPhone thật | QA Mobile Lab (`DEP-09`) |
