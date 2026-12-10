# Sổ Cái Phát Hành Thống Nhất `G01–G12` — Khắc Phục `KINDEXA_DEEP_AUDIT_2026-12-10`

- **Ứng dụng:** Kindexa Mobile (`school_mobile` **`0.3.0+8`**, `applicationId` / `CFBundleIdentifier`: **`vn.kindexa.app`**)
- **Mốc mã nguồn (Base + Working Tree):** Nhánh `developer` (`HEAD = dca2b8cfb43cb908c3c9869793d8c859e409ca00`) tích hợp đầy đủ Draft PR #15 (`beb40793bd6bda5d2a58322c07394c4a96850be3`) + toàn bộ bản vá `KX-01..KX-19`.
- **Ngày kiểm chứng:** `2026-12-10` (`UTC`)
- **Toolchain đã khóa cổng:** `Flutter 3.47.9` / `Dart 3.13.7` (đã vá `GHSA-frr6-h895-5pxp`), `Xcode 26.6` (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`), `AGP 9.0.1 / Gradle 9.1.0` (`Android API 24–36`, `NDK 28.2.13676358`).
- **Trạng thái chương trình khắc phục:**
  - **Phạm vi mã nguồn Mobile, Kiểm thử tự động, Build Native Smoke & Pipeline CI trong kho (`In-Repo Mobile Scope`)**: **`VERIFIED_IN_REPO` (`PASS`, `exit 0`)**
  - **Quyết định xuất bản Store chính thức (`Store Submission Gate`)**: **`PARTIALLY_VERIFIED` (`NO_GO` cho đến khi đóng các cổng phụ thuộc ngoài `BLOCKED_EXTERNAL` và máy vật lý `DEVICE_ONLY` bên dưới)**
- **Ma trận truy vết chi tiết `KX-01..KX-19` / `KX-T01..KX-T35` / `AT-01..AT-52`:** Xem [TRACEABILITY_KX01_KX19.md](TRACEABILITY_KX01_KX19.md).

---

## 1. Trạng Thái 12 Cổng Phát Hành (`G01–G12`, đối chiếu Mục 11 của Báo Cáo Audit)

| Gate | Tên cổng | Trạng thái | Bằng chứng đã xác minh trên snapshot `0.3.0+8` | Điều kiện mở chặn còn lại (nếu chưa `PASS` trọn vẹn) |
|---|---|---|---|---|
| **G01** | Phiên bản, SDK đã vá & Kế hoạch định danh | **PASS (`VERIFIED_IN_REPO`)** | Đã tích hợp PR #15 + bản vá `KX-01..KX-19`; khóa cứng `Flutter 3.47.9 / Dart 3.13.7` (vá `GHSA-frr6-h895-5pxp`), chốt dòng ứng dụng mới **`vn.kindexa.app`** (không cập nhật đè lên `vn.hoanang.school.*` v0.2.5) và nâng version lên **`0.3.0+8`** đồng bộ trên `pubspec.yaml`, `AppBuildInfo`, Android & iOS (`verify_version_provenance.py` `exit 0`). | Khi Admin phát hành RC có ký mới, gỡ/đánh dấu ngừng phân phối bản APK `v0.2.5` cũ trên GitHub Releases (`AT-33..AT-36`). |
| **G02** | Thao tác ghi nhạy cảm & Khôi phục không PII | **PASS (`VERIFIED_IN_REPO`)** | Đã đóng `KX-01..KX-04`: khóa ghi dùng chung + giữ nguyên `PendingExpenseWrite`/`Idempotency-Key`, giữ `TeacherPendingPickupWrite` xuyên đổi lớp/ngày, kiểm hậu điều kiện phản hồi `GuardGateMapper`, và lưu dấu vết `PendingWriteMarker` **0 PII** qua Keychain/Keystore theo `(tenantId, userId, domain)`. `AT-01..AT-12` đều `PASS` trong `test/qa/kindexa_kx01_kx04_pending_write_recovery_test.dart` & `test/qa/kindexa_kx14_critical_ops_invariants_test.dart`. | Không còn lỗ hổng client. |
| **G03** | Quyền truy cập, 7 vai trò & Thu hồi phạm vi | **PARTIALLY_VERIFIED (`PASS` trong kho; `BLOCKED_EXTERNAL` UAT mạng ngoài)** | Toàn bộ 7 vai trò (`parent`, `teacher`, `principal`, `accountant`, `chef`, `hr`, `guard`), chặn `admin`/`superadmin`, thu hồi liên kết trẻ (`ChildSelectorAuthorizationChanged`, chặn mở sheet thông báo của trẻ bị thu hồi quyền) và hủy request trễ đạt `PASS` trong `1,754` bài test tự động. | **Đội Backend (`HN-010`, `HN-013`)**: Cấp môi trường Staging HTTPS công khai với tài khoản UAT dữ liệu tổng hợp đủ 7 vai trò để chạy biên bản nghiệm thu `AT-32`, `AT-39`. |
| **G04** | Trung thực số liệu báo cáo, Biểu đồ & Trợ năng | **PASS (`VERIFIED_IN_REPO`)** | Đã đóng `KX-06..KX-08`: `attendanceRate == null` tách biệt khỏi `0.0%` (`X/Y lớp có dữ liệu`), xóa điểm xu hướng giả `< 2` mốc, vẽ `0` đúng tại baseline, vẽ `recordedNet < 0` dưới trục `0`, bỏ `FittedBox.scaleDown` trên KPI/tiền, thanh ngang `>= 48dp`, giữ toast khi focus/`accessibleNavigation`, phóng chữ & trục ngày thật cho `GrowthChartCard`, tách nhãn `Có mặt` vs `Đã điểm danh`. `AT-16..AT-27` + `14/14` Golden macOS (`0.00%` diff) `PASS`. | Sau khi push lên GitHub, chạy 1 lượt `workflow_dispatch` (`export_linux_goldens: true`) trên `ubuntu-24.04` để đồng bộ ảnh Golden FreeType Linux cho `teacher_home_{light,dark}.png`. |
| **G05** | Kiểm thử đúng phạm vi & Cổng chất lượng `--full` | **PASS (`VERIFIED_IN_REPO`)** | `TZ=UTC bash tools/run_quality_gates.sh --full` đạt **`exit 0`**: `1,754/1,754` non-golden + `14/14` Golden + `10/10` Multi-TZ + `8/8` đột biến bị tiêu diệt (`verify_guard_mutations.py`) + `28/28` Python Asset Pipeline tests. Mở rộng `CRITICAL_PATH_PREFIXES` từ `6,715` lên **`13,833` dòng** (gồm full `notifications/` + `data/bloc` của `accounting_ops`, `guard_ops`, `kitchen_ops`), đạt **`90.33%`** (sàn `>= 90.00%`) và **`28/28` phân hệ `>= 80.13%`** (`0` hạ sàn). | Không còn lỗ hổng trong kho mã. |
| **G06** | Gói Native / Artifact Store & Chuẩn 16 KB | **PARTIALLY_VERIFIED (`PASS` compile/16KB; `BLOCKED_EXTERNAL` signing)** | Đã nâng cấp `check_16kb_elf.py` (3 tầng: `PT_LOAD >= 0x4000` + `STORED@16KB` ZIP offset + `FULL_RELRO`) và xác minh `6/6` thư viện 64-bit `PASS` trên `app-debug.apk` (`0.3.0+8`); xác minh compile `Runner.app` iOS Release `--no-codesign` (`38.2 MB`, `PrivacyInfo.xcprivacy: OK`, `Info.plist: OK`); triển khai job `build-signed-ios-ipa` & cổng kiểm `.ipa` có ký (`AT-28`, `AT-44`). | **DevOps (`HN-015`, `HN-004..006`)**: Nạp Android Play Upload Keystore & Apple Distribution Certificate `.p12` + Provisioning Profile (`vn.kindexa.app`) vào GitHub Environment `production-mobile-release` để xuất signed `.aab` + signed `.ipa` lên Play Internal / TestFlight (`AT-29`, `AT-36`). |
| **G07** | Thông báo đẩy (Push) & Vòng đời đăng xuất | **PARTIALLY_VERIFIED (`PASS` logic & wiring; `BLOCKED_EXTERNAL` / `DEVICE_ONLY`)** | Đã sửa trình tự `AuthRepositoryImpl.logout()` thu hồi `DELETE /push/devices/:bindingId` bằng JWT hợp lệ trước `/auth/logout` (`AT-13..AT-15` `PASS`), và nối cấu hình Firebase/APNs fail-closed vào `mobile-release.yml` & `android/app/build.gradle.kts` (`AT-30` `PASS`). | **DevOps & QA (`BLK-EXT-01`, `KX-T18..19`)**: Cấp dự án Firebase sản xuất (`google-services.json`, `GoogleService-Info.plist`) + khóa APNs `.p8` Tổ chức và kiểm thử nhận push thật ở 3 trạng thái (`foreground/background/terminated`) trên Android & iPhone vật lý (`AT-31`, `AT-32`). |
| **G08** | Bí mật lịch sử & Quản trị chuỗi cung ứng | **`BLOCKED_EXTERNAL`** *(Cổng quét trong kho `PASS`)* | `scan_secrets.py` quét `2,043` tệp đạt `0` lộ bí mật; `verify_supply_chain.py` xác nhận 3 workflow pin SHA đầy đủ, quyền tối thiểu, Gradle SHA-256 và lockfile sạch (`exit 0`). | 1) **Chủ môi trường (`KX-13` / `AT-37`)**: Xác nhận bằng văn bản đã xoay mật khẩu + tăng `authVersion` các tài khoản test lịch sử ở `ec1f37c`/`b661a45` và chạy `git filter-repo` theo chính sách. 2) **GitHub Admin (`KX-15` / `AT-40`)**: Bật Branch Rulesets (`protected = true`, required PR review & status checks) cho `main` và `developer`. |
| **G09** | Pháp lý, Quyền riêng tư, UGC & Khai báo Store | **`BLOCKED_EXTERNAL`** *(Cổng kiểm URL & UI `PASS`)* | `verify_distribution_channel.py` chặn mọi URL placeholder/HTTP/localhost; UI `PrivacyPage` và `ChatSafetyDialog` (báo cáo/chặn) hoạt động đúng hợp đồng. | **Pháp chế / DPO / Product (`KX-18` / `AT-48..51`)**: Xuất bản 4 URL HTTPS công khai trả `HTTP 200`, chốt SLA trực kiểm duyệt UGC 24h, ký hồ sơ Luật `91/2025/QH15` & Nghị định `356/2025/NĐ-CP`, và đối chiếu bản khai App Store Connect / Play Console. |
| **G10** | Độ ổn định, Hiệu năng vật lý & Riêng tư lớp Native | **`DEVICE_ONLY`** *(Tối ưu mã nguồn `PASS`)* | Đã chuyển phép băm SHA-256 & xác minh archive APK nội bộ trong `MainActivity.kt` sang luồng nền giới hạn kèm hủy theo `installVerificationEpoch` (`KX-19` / `AT-52` `PASS`); giữ ngân sách tài nguyên `230` tệp (`6,187,232 / 6,500,000 B`). | **QA Phòng Thiết bị (`KX-17` / `AT-45..47`)**: Đo `--profile`/`--release` trên điện thoại Android & iPhone thật (`>= 20` lần cold start, jank 60/120Hz, memory 20 vòng) và chụp bằng chứng trực tiếp màn hình Recents / App Switcher che dữ liệu nhạy cảm. |
| **G11** | Tính nhất quán Provenance & Hồ sơ phát hành | **PASS (`VERIFIED_IN_REPO`)** | Đã sửa `verify_version_provenance.py` & `mobile-release.yml` truyền nhất quán `--artifact-kind`, `--require-store-urls`, `--fcm-enabled`, băm toàn bộ gói thật, dọn sạch tham chiếu SDK cũ (`verify_doc_inventory.py` `PASS`) và hợp nhất hồ sơ theo dõi tại thư mục này (`AT-42`, `AT-43`). | Khi xuất bản RC có ký chính thức, đính kèm tệp `*-provenance.json` sinh từ đúng job CI của artifact đó. |
| **G12** | Kế hoạch vận hành, Triển khai theo nhóm & Dừng khẩn cấp | **PASS (Hồ sơ kỹ thuật sẵn sàng; gán trực vận hành trước ngày mở rollout)** | Đã thiết lập kế hoạch triển khai theo đợt (staged rollout), ngưỡng dừng khẩn cấp (stop-ship triggers), lịch trực phân loại advisory định kỳ và phương án forward-fix ở Mục 3 bên dưới. | Release Manager điền tên nhân sự trực ca thực tế trước thời điểm nhấn nút phát hành Store. |

---

## 2. Bằng Chứng Kiểm Chứng Định Lượng Trên Snapshot Hiện Tại (`2026-12-10`)

### 2.1. Cổng chất lượng hợp nhất (`TZ=UTC bash tools/run_quality_gates.sh --full` → `exit 0`)

- **Quét bí mật (`scan_secrets.py`)**: `2,043` tệp — `0` lộ thông tin xác thực (`7/7` mẫu dương tính giả lập bị bắt, `5/5` mẫu lành tính sạch).
- **Đồng bộ phiên bản & SDK (`verify_version_provenance.py`)**: `0.3.0+8` (`vn.kindexa.app`), `Flutter 3.47.9 / Dart 3.13.7` (`GHSA-frr6-h895-5pxp` remediated), `iOS 15.0` đồng bộ 100%.
- **Chuỗi cung ứng (`verify_supply_chain.py`)**: `3/3` workflow pin SHA-256 & least-privilege, Gradle wrapper SHA-256, lockfiles & giấy phép font hợp lệ.
- **Kiểm kê tài liệu & nợ cấu trúc (`verify_doc_inventory.py`)**: `28` features, `83` BLoCs / `0` Cubits, `68` pages, `4,686` khóa `vi`/`en` ARB, `quality_baseline = 0`, `assets = 230` tệp (`6,187,232 / 6,500,000 B`).
- **Đột biến chốt chặn (`verify_guard_mutations.py`)**: **`8/8` đột biến bị tiêu diệt** (`MUT-01..MUT-08`, mỗi ca đều qua positive control `exit 0` và bị chặn đúng mã quy tắc ở `exit 1`).
- **Định dạng & Phân tích tĩnh**: `1,276` tệp Dart chuẩn `120` cột (`0` thay đổi); `flutter analyze --fatal-infos --fatal-warnings` đạt **`0` vấn đề**; `check_architecture.dart` & `check_quality_metrics.dart` đạt **`0` vi phạm / `0` chu trình**.
- **Kết quả thực thi bộ kiểm thử**:
  - Unit / BLoC / Widget / Fuzz / Invariants (`TZ=UTC`, seed `0`, concurrency `2`): **`1,754 / 1,754 PASS`** (`0` fail, `0` skip)
  - Golden Visual Regression (`test/app/`): **`14 / 14 PASS`** (`0.00%` sai khác điểm ảnh trên macOS)
  - Đa múi giờ (`TZ=Asia/Ho_Chi_Minh` & `TZ=America/Los_Angeles`): **`5 / 5 PASS`** và **`5 / 5 PASS`**
  - Asset Pipeline (`tools/asset_pipeline`): **`28 / 28 PASS`** Python tests + **`25 / 25 PASS`** vector SVG + `[REGISTRY OK]`
- **Độ phủ dòng lệnh LCOV (`coverage/provenance.json` lúc `2026-12-10T05:29:40Z`, LCOV SHA-256 `4d04475043b2ee7c465eca27540843f38c5cf6b8aef4cbf3affcd468a85c08ff`)**:
  - `total`: **`80.46%`** (`70,761 / 87,942`, sàn `>= 78.50%`)
  - `handwritten`: **`85.52%`** (`64,784 / 75,757`, sàn `>= 84.00%`)
  - `domain_data_bloc`: **`87.45%`** (`23,793 / 27,206`, sàn `>= 85.50%`)
  - `critical_paths` *(mở rộng gấp đôi bao phủ `notifications/presentation` + `accounting_ops`, `guard_ops`, `kitchen_ops` data & BLoCs)*: **`90.33%`** (`12,495 / 13,833`, sàn `>= 90.00%`)
  - `safety_money` *(7 phân hệ nguyên vẹn `guard_ops + accounting_ops + kitchen_ops + notifications + health + nutrition + classrooms`)*: **`85.01%`** (`22,052 / 25,942`)
  - **`28 / 28` phân hệ**: đạt từ **`80.13%` đến `92.52%`**, vượt toàn bộ ngưỡng sàn riêng (`80.00% – 90.00%`), không hạ bất kỳ sàn nào.

### 2.2. Bằng chứng Build Native & Kiểm định 16 KB ELF / ZIP / RELRO (`2026-12-10`)

1. **Android ARM64 Debug Smoke APK (`app-debug.apk`, `0.3.0+8`, `vn.kindexa.app`)**:
   - Kích thước: `115,758,050 B` · SHA-256: `9c9ad0e3fb837917c4fe18cc7609e5503cddf7d4c372b37c2c5f90c86741a438`
   - Kết quả `python3 tools/check_16kb_elf.py build/app/outputs/flutter-apk/app-debug.apk` (**`exit 0` — `6/6` thư viện 64-bit `PASS`**):
     - `arm64-v8a/libVkLayer_khronos_validation.so`: `min p_align = 0x10000 (64 KB)`, `STORED@16KB(0x804000)`, `FULL_RELRO` (`PASS`)
     - `arm64-v8a/libdartjni.so`: `min p_align = 0x4000 (16 KB)`, `STORED@16KB(0x1690000)`, `FULL_RELRO` (`PASS`)
     - `arm64-v8a/libdatastore_shared_counter.so`: `min p_align = 0x4000 (16 KB)`, `STORED@16KB(0x16a8000)`, `FULL_RELRO` (`PASS`)
     - `arm64-v8a/libflutter.so`: `min p_align = 0x10000 (64 KB)`, `STORED@16KB(0x16ac000)`, `FULL_RELRO` (`PASS`)
     - `x86_64/libdartjni.so` & `x86_64/libdatastore_shared_counter.so`: `min p_align = 0x4000 (16 KB)`, `STORED@16KB(...)`, `FULL_RELRO` (`PASS`)
   - Provenance manifest (`--artifact-kind apk --channel internal`): `isSignedStorePackage: false`, `pushRemoteEnabled: false`, `storeUrlsValidated: false` (trung thực tuyệt đối).
2. **iOS Release Device Compile Smoke (`flutter build ios --release --no-codesign`, `0.3.0+8`, `vn.kindexa.app`)**:
   - Kết quả Xcode 26.6: `✓ Built build/ios/iphoneos/Runner.app (38.2MB)` (`Runner_unsigned_bundle.zip`: `18,647,803 B`, SHA-256: `489181d75fa102aeee6ba606a79e0b36247cfcd400de8ff874852fcafa353df0`).
   - `plutil -lint`: `PrivacyInfo.xcprivacy: OK`, `Info.plist: OK`.
   - `PlistBuddy`: `CFBundleIdentifier = vn.kindexa.app`, `CFBundleShortVersionString = 0.3.0`, `CFBundleVersion = 8`.
   - Provenance manifest (`--artifact-kind unsigned-ios-bundle --channel dev`): `isSignedStorePackage: false`, `iosDeploymentTarget: "15.0"`, `storeUrlsValidated: false`.

---

## 3. Kế Hoạch Triển Khai Vận Hành, Quản Trị Advisory & Phương Án Khẩn Cấp (`G12` / `KX-T24` / `KX-T35`)

### 3.1. Chiến lược phát hành dòng ứng dụng mới `vn.kindexa.app` (`0.3.0+8`)

1. **Không nâng cấp đè lên gói cũ `vn.hoanang.school.*`**: Vì định danh gói đã chuyển sang thương hiệu mới `vn.kindexa.app`, bản `0.3.0+8` được cài đặt như ứng dụng độc lập trên thiết bị. Thông báo hướng dẫn nhà trường yêu cầu người dùng cài ứng dụng **Kindexa** mới, đăng nhập lại và gỡ cài đặt bản thử nghiệm Hoa Nắng cũ để tránh nhầm biểu tượng hoặc giữ dữ liệu sandbox cũ.
2. **Triển khai theo nhóm có kiểm soát (Staged Rollout)**:
   - **Đợt 0 (Internal / Pilot — 48 giờ)**: Phát hành qua TestFlight Internal & Google Play Internal Testing cho 1 trường mẫu / nhóm QA nội bộ đủ 7 vai trò.
   - **Đợt 1 (`5%` người dùng — 48 giờ)** → **Đợt 2 (`20%` — 48 giờ)** → **Đợt 3 (`50%` — 72 giờ)** → **Đợt 4 (`100%`)**: Chỉ mở rộng sang đợt kế tiếp khi không vi phạm bất kỳ dấu hiệu dừng khẩn cấp nào dưới đây.

### 3.2. Dấu hiệu dừng triển khai ngay lập tức (Stop-Ship / Halt Rollout Triggers)

Tạm dừng staged rollout trên Google Play Console / App Store Connect ngay trong vòng **30 phút** nếu phát hiện bất kỳ dấu hiệu nào sau đây:
- **Sai lệch an toàn trẻ hoặc phân quyền (`P0`)**:`>= 1` trường hợp xác nhận hiển thị chéo dữ liệu trẻ/lớp/trường, bàn giao trẻ báo thành công khi server chưa ghi nhận, hoặc thông báo đẩy xuất hiện sau khi đã đăng xuất trên cùng thiết bị.
- **Sai lệch tài chính / ghi trùng (`P0`)**: `>= 1` giao dịch thu học phí, chi mua sắm, giải ngân vận hành hoặc bảng lương bị nhân đôi do lỗi client hoặc sai trạng thái khóa đối soát.
- **Độ ổn định nhị phân (`P1`)**: Tỷ lệ phiên không crash (crash-free sessions) giảm xuống dưới `99.0%` hoặc ANR vượt ngưỡng cảnh báo Android Vitals / Xcode Organizer trên nhóm thiết bị đã nhận bản cập nhật.

### 3.3. Phương án quay về trạng thái an toàn (Safe Mitigation & Forward-Fix)

- Không giả định Store cho phép hạ cấp (`downgrade`) nhị phân đã cài trên máy người dùng. Khi xảy ra sự cố:
  1. **Tạm dừng phát hành (Halt Phased Release / Staged Rollout)** trên App Store Connect và Google Play Console để ngăn thiết bị mới nhận bản lỗi.
  2. **Khóa phân hệ theo trường từ phía máy chủ (`enabledModules`)** nếu lỗi khu trú ở một phân hệ phụ trợ (ví dụ `chat`, `finance`, `nutrition`) — ứng dụng Mobile đã có `TenantModuleGate` fail-closed tự động chặn điều hướng và ẩn thao tác của phân hệ bị tắt ngay khi làm mới phiên.
  3. **Phát hành bản vá tiến (`Forward-Fix` tăng `buildNumber`, ví dụ `0.3.1+9`)** qua nhánh `developer` → `main` sau khi vượt đầy đủ `TZ=UTC bash tools/run_quality_gates.sh --full` và kiểm chứng hồi quy ca lỗi.

### 3.4. Lịch phân loại Advisory & Quản trị Phụ thuộc (`KX-15` / `KX-T24`)

- **Tần suất rà soát định kỳ**: Hàng tuần (thứ Hai) và bắt buộc chạy lại ngay trước mỗi lần cắt tag phát hành (`vX.Y.Z+N`):
  - Dart / Flutter SDK & `pubspec.lock`: kiểm tra trang cố vấn bảo mật chính thức của Dart/Flutter (`github.com/dart-lang/sdk/security/advisories`) và chạy `flutter pub outdated` + `python3 tools/verify_version_provenance.py` + `python3 tools/verify_supply_chain.py`.
  - Android Gradle / NDK & iOS CocoaPods (`ios/Podfile.lock`): rà soát GitHub Security Advisories / Dependabot Alerts trên repository.
- **SLA xử lý**:
  - Mức **Critical / High** ảnh hưởng runtime mobile (như TLS, WebView, giải mã ảnh, lưu trữ khóa): cập nhật và phát hành bản vá trong vòng **`<= 72 giờ`**.
  - Mức **Medium** hoặc chỉ ảnh hưởng công cụ build/dev-dependency: xử lý trong chu kỳ sprint kế tiếp (**`<= 14 ngày`**).
