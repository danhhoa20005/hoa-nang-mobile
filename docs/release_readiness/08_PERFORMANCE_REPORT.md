# 08. BÁO CÁO HIỆU NĂNG, KÍCH THƯỚC BUILD & TÀI NGUYÊN (PERFORMANCE REPORT)

**Dự án:** Hoa Nắng School — Mobile App (`school_mobile` `0.2.0+2`)  
**Ngày kiểm định:** `2026-12-07`  
**Baseline Commit:** Monorepo `492a50a6e8fee6a44d15f98351cc552d69f4609b` (+ working tree `v0.2.0+2`) · Standalone `hoa-nang-mobile` (`main`) `12c098c26b1bc560fdc0296401283c5d9eda237e`  
**Toolchain:** Flutter `3.44.4` (stable), Dart `3.12.2`, Android `compileSdk=36` / `targetSdk=36` / `minSdk=24` / `ndk=28.2.13676358`, AGP `9.0.1`, Gradle `9.1.0`, Xcode `26.6` / iOS SDK `26.5`

> [!IMPORTANT]
> Báo cáo này tách bạch rõ hai nhóm dữ liệu:
> 1. **Số liệu đo thực tế từ bản build Release/Debug & kiểm định mã nguồn cục bộ** (kích thước APK per-ABI, tree-shaking font, kiểm tra căn chỉnh 16 KB ELF, tối ưu hóa khởi động/hủy request/cache RAM).
> 2. **Chỉ số runtime Profile-mode trên thiết bị vật lý** (cold start p95, độ trễ tap, jank 60/120Hz, soak 30 phút RAM/CPU/pin) hiện ở trạng thái **`NOT_RUN / BLOCKED_EXTERNAL`** do chưa có thiết bị vật lý Android/iOS gắn kết trong phiên kiểm định này.

---

## 1. Kích thước bản build Android Release (Split-Per-ABI) & R8

Bản build đo kích thước được thực hiện cục bộ bằng cờ `-PallowDebugReleaseSigning=true` **chỉ phục vụ đo R8 / kích thước / căn chỉnh 16 KB ELF** (thời gian build: `103.0s`) — **không phải artifact ký phát hành lên Google Play**.

| Artifact (`build/app/outputs/flutter-apk/`) | Kiến trúc (ABI) | Kích thước thực đo | SHA-256 |
|---|---|---:|---|
| `app-armeabi-v7a-release.apk` | 32-bit ARM | **31.5 MB** | `25fd505ee897d7bf34298e7f121c02b8c024da273d5d729764d96c6d87b68157` |
| `app-arm64-v8a-release.apk` | 64-bit ARM (mục tiêu chính) | **33.3 MB** | `1208e793fc6c0eaf740e943003d53117cfea6e2f2e90604d21e0ced71264b958` |
| `app-x86_64-release.apk` | 64-bit x86 | **34.9 MB** | `aa092ffc13168f92d117ef09c5424d4d0fe2f200c8f6896472d12a9c62ff9493` |

### Bản build kiểm chứng khác

| Artifact | Thời gian build | Kết quả kiểm định | SHA-256 / Ghi chú |
|---|---:|---|---|
| Android Debug APK (`app-debug.apk`, `v0.2.0+2`) | `20.6s` | `aapt2`: `compileSdk=36`, `targetSdk=36`, `minSdk=24`; quyền tối thiểu (`INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `VIBRATE`); 16 KB ELF `7/7` PASS | `f73cecd843692a2acce7d4a0a06d34a357d7eb0eac1ebb167dbfef4b5255952c` |
| iOS Simulator `Runner.app` (`--no-codesign`, `v0.2.0+2`) | `18.5s` | Build sạch Xcode `26.6` / iOS SDK `26.5`; `PrivacyInfo.xcprivacy` (`4,029 B`, `9` nhóm dữ liệu) đã nhúng & `plutil -lint` OK | Không phải signed IPA |
| Signed Android AAB (`app-release.aab`) | — | **`NOT_BUILT / BLOCKED_EXTERNAL`** (fail-closed đúng thiết kế khi thiếu production keystore) | Xem `HN-015` |
| Signed iOS IPA (`Runner.ipa`) | — | **`NOT_BUILT / BLOCKED_EXTERNAL`** (chưa có Apple Distribution cert / provisioning profile) | Xem `HN-005`, `HN-015` |

---

## 2. Tuân thủ trang nhớ 16 KB ELF trên Android 15/16 (`HN-004`)

Cấu hình `android/app/build.gradle.kts` đặt `packaging { jniLibs { useLegacyPackaging = false } }` và NDK `28.2.13676358`, bảo đảm thư viện `.so` được đóng gói không nén và căn chỉnh tối thiểu `16 KB` (`0x4000`).

Kết quả chạy `python3 tools/check_16kb_elf.py` trên các bản build:

| Gói kiểm định | Số thư viện 64-bit đạt | Chi tiết `PT_LOAD p_align` xác minh | Trạng thái |
|---|---:|---|---|
| `app-debug.apk` (`arm64-v8a`, `x86_64`) | **7 / 7 PASS** | Tất cả `≥ 0x4000` (`16 KB`) / `0x10000` (`64 KB`) | **PASS** |
| `app-arm64-v8a-release.apk` & `app-x86_64-release.apk` | **8 / 8 PASS** | `libapp.so` (`64 KB`), `libflutter.so` (`64 KB`), `libdartjni.so` (`16 KB`), `libdatastore_shared_counter.so` (`16 KB`) | **PASS** |
| Runtime trên Android 16 KB Emulator / thiết bị thật | — | Chưa chạy | **`NOT_RUN / BLOCKED_EXTERNAL`** |

---

## 3. Tối ưu hóa Font chữ & Kiểm kê Tài nguyên (`assets/`)

### 3.1. Font Tree-Shaking & Bản quyền

| Tài nguyên Font | Trạng thái tối ưu | Kích thước | Bản quyền |
|---|---|---|---|
| `MaterialIcons-Regular.otf` | Flutter icon tree-shaking khi build Release | `1,645,184 B` → **`58,632 B`** (**giảm 96.4%**) | Apache 2.0 (Flutter SDK) |
| `Nunito` (5 trọng lượng: `Regular`, `Medium`, `SemiBold`, `Bold`, `ExtraBold`) | Đóng gói đầy đủ hỗ trợ dấu tiếng Việt sắc nét | `~628 KB` tổng (`~123 KB`/weight) | SIL Open Font License (`assets/fonts/OFL.txt`) |

### 3.2. Kiểm kê thư mục `assets/` (`207` tệp, `~5.4 MB` dung lượng thô trên đĩa)

| Thư mục | Số tệp | Dung lượng thô | Ghi chú tối ưu |
|---|---:|---:|---|
| `assets/kit/` | `83` | `3.3 MB` | Bộ ảnh minh họa / mascot / logo PNG đa mật độ (chiếm tỷ trọng lớn nhất — ứng viên tối ưu nén WebP/lossless P2 sau release nếu cần giảm thêm kích thước tải store). |
| `assets/backgrounds/` | `10` | `684 KB` | Ảnh nền sáng/tối nhẹ. |
| `assets/fonts/` | `6` | `628 KB` | 5 font Nunito + `OFL.txt`. |
| `assets/branding/` | `30` | `544 KB` | Logo & biểu trưng Hoa Nắng. |
| `assets/mascot/` | `29` | `116 KB` | Vector/hình linh vật Hoa Nắng. |
| `assets/graphics/` | `22` | `88 KB` | Đồ họa phụ trợ. |
| `assets/icons/` | `14` | `56 KB` | Biểu tượng chăm sóc & tính năng. |
| `assets/illustrations/` | `10` | `40 KB` | Minh họa màn rỗng / quyền riêng tư. |
| `assets/patterns/` | `3` | `12 KB` | Hoa văn nền nhẹ. |

- **Cổng kiểm định Asset Pipeline:** `validate --all` đạt **`25/25` SVG** hợp lệ trong manifest; `registry --check --strict-unused` đạt **PASS** (0 tài nguyên thừa không dùng, 0 trùng lặp); CI có job `flutter-svg-compiler-gate` biên dịch kiểm chứng qua `vector_graphics_compiler`.

---

## 4. Tối ưu hóa Khởi động, Bộ nhớ & Hủy Request đã kiểm chứng trong mã nguồn

| Hạng mục tối ưu | Thay đổi kỹ thuật thực tế | Vị trí mã nguồn / Bằng chứng |
|---|---|---|
| **Loại bỏ độ trễ Splash giả `450ms`** | Gỡ bỏ `Future.delayed(450ms)` cản khởi động; `SchoolApp.initState()` gọi `AuthStarted` ngay trong `WidgetsBinding.instance.addPostFrameCallback` song song với khung hình đầu tiên. | `lib/app/app.dart` (`L75-L84`) |
| **Hủy request đang bay trên toàn bộ 18 Ops BLoC** | Gắn `Cancellation` và hủy token cũ khi reload/đổi bộ lọc/đóng màn hình (`close()`) trên 6 GuardOps + 7 AccountingOps + 4 KitchenOps + 1 StaffTasks BLoC, ngăn rò bộ nhớ & ghi đè dữ liệu cũ. | `test/features/guard_ops/presentation/ops_bloc_cancellation_test.dart` (**PASS**) |
| **Giải phóng `imageCache` khi đăng xuất** | Gọi `PaintingBinding.instance.imageCache..clear()..clearLiveImages()` khi kết thúc phiên nhằm giảm giữ RAM ảnh trẻ em sau đăng xuất. | `lib/app/app.dart` (`L130-L133`) |
| **Tái dựng chọn lọc (Selective Rebuilds)** | Sử dụng `context.select`, `BlocSelector`, `buildWhen`, `listenWhen` trong `SchoolApp` và các màn hình chính; tránh rebuild toàn cây khi chỉ thay đổi badge hoặc slice nhỏ. | `lib/app/app.dart`, các màn `*_home_page.dart` |
| **Hỗ trợ màn hình 120Hz ProMotion trên iOS** | `CADisableMinimumFrameDurationOnPhone = true` đã khai báo trong `ios/Runner/Info.plist`. | `ios/Runner/Info.plist` (`L5-L6`) |
| **Không polling nền khi thu nhỏ ứng dụng** | Revalidation phiên chỉ chạy theo sự kiện `onResume` với ngưỡng tiết lưu 30 giây (`_revalidateThrottle`). | `lib/app/app.dart` (`L47`, `L88-L97`) |

---

## 5. Chỉ số Hiệu năng Thiết bị Vật lý (`NOT_RUN / BLOCKED_EXTERNAL`)

Các chỉ tiêu nội bộ dưới đây (Master Plan §8) **bắt buộc đo ở chế độ `profile` hoặc `release` trên thiết bị vật lý thật**, không được đo bằng `debug` hay mô phỏng bằng lời:

| Chỉ số nội bộ | Ngưỡng mục tiêu nội bộ | Kết quả đo hiện tại | Trạng thái |
|---|---|---|---|
| Cold start p95 (không gồm mạng) | `≤ 3.0 giây` | Chưa đo | **`NOT_RUN / BLOCKED_EXTERNAL`** |
| Thời gian phản hồi chạm (tap response) | `≤ 100 ms` | Chưa đo | **`NOT_RUN / BLOCKED_EXTERNAL`** |
| Chuyển tab đã tải (cached tab switch) | `≤ 200 ms` | Chưa đo | **`NOT_RUN / BLOCKED_EXTERNAL`** |
| Frame budget 60Hz / 120Hz & tỷ lệ jank | `≤ 16.7ms` (60Hz), `≤ 8.3ms` (120Hz), jank `< 1%` | Chưa đo | **`NOT_RUN / BLOCKED_EXTERNAL`** |
| Kiểm thử sức bền 50 lần chuyển tab / đổi scope | Không tăng RAM không giới hạn, 0 request trùng/thừa | Chưa đo | **`NOT_RUN / BLOCKED_EXTERNAL`** |
| Kiểm thử ngâm 30 phút (Soak test — RAM/CPU/Pin) | Không rò rỉ RAM, không timer nền sau khi background | Chưa đo | **`NOT_RUN / BLOCKED_EXTERNAL`** |
| Play Android Vitals & Apple Organizer / MetricKit | Crash-free `≥ 99.9%`, ANR dưới ngưỡng Play | Chưa có dữ liệu beta | **`NOT_RUN / BLOCKED_EXTERNAL`** |

### Kế hoạch gỡ chặn đo đạc vật lý (`HN-016`, `HN-033`)

Khi phòng QA Device Lab cung cấp thiết bị, thực hiện đo tối thiểu 5 lần lặp trên 4 nhóm thiết bị bằng lệnh `flutter run --profile` / DevTools Performance & Memory:
1. **Android tầm thấp/trung** (ví dụ Android 11–13, RAM 4 GB, 60Hz).
2. **Android hiện đại** (Android 15/16, trang nhớ 16 KB, 90/120Hz).
3. **iPhone đời cũ còn hỗ trợ** (iOS 15–17, màn hình nhỏ).
4. **iPhone/iPad hiện đại** (iOS 18–26, ProMotion 120Hz & bố cục Adaptive `NavigationRail`).
