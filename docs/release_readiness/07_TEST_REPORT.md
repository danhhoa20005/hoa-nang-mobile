# 07. BÁO CÁO KIỂM THỬ & ĐỘ PHỦ MÃ NGUỒN (TEST & COVERAGE REPORT)

**Dự án:** Hoa Nắng School — Mobile App (`school_mobile` `0.2.0+2`)  
**Ngày kiểm định:** `2026-12-07`  
**Baseline Commit:** Monorepo `492a50a6e8fee6a44d15f98351cc552d69f4609b` (+ working tree `v0.2.0+2`) · Standalone `hoa-nang-mobile` (`main`) `12c098c26b1bc560fdc0296401283c5d9eda237e`  
**Tổng kết bộ test tự động cục bộ:** **`1,264` PASS / `0` FAIL / `0` SKIP** (thoát mã `0`)

---

## 1. Môi trường & Bộ công cụ xác minh

| Thành phần | Phiên bản / Cấu hình thực đo |
|---|---|
| Host OS | macOS arm64 (Apple Silicon) |
| Flutter SDK | `3.44.4` (channel `stable`) |
| Dart SDK | `3.12.2` |
| Android Toolchain | `compileSdk=36`, `targetSdk=36`, `minSdk=24`, `ndk=28.2.13676358`, AGP `9.0.1`, Gradle `9.1.0` |
| iOS Toolchain | Xcode `26.6` (Build `17F113`), iOS SDK `26.5`, Swift `6.3.3`, `IPHONEOS_DEPLOYMENT_TARGET=15.0` |
| Biến múi giờ kiểm thử | `TZ=UTC` (mặc định CI), `TZ=Asia/Ho_Chi_Minh`, `TZ=America/Los_Angeles` |
| Cấu hình tag test | `dart_test.yaml` khai báo tag `golden` để tách chạy macOS arm64 (`0.00%` pixel diff) |

---

## 2. Kết quả chạy kiểm thử tự động (Post-Wave 1)

### 2.1. Tổng hợp các bộ kiểm thử Flutter

| Bộ kiểm thử | Lệnh thực thi chính xác | Môi trường | PASS | FAIL | SKIP | Exit |
|---|---|---|---:|---:|---:|---:|
| Unit, Mapper, Repository, BLoC, Widget, Security, XUI & FCM `MTEST-01..27` + `M2-READY` Gate Tests | `TZ=UTC flutter test --exclude-tags=golden -r compact` | macOS arm64 (`TZ=UTC`) | **1,250** | **0** | **0** | `0` |
| Golden Visual Regression Suite (`0.00%` pixel diff — 16 macOS + 16 Linux PNGs) | `TZ=UTC flutter test --tags=golden -r compact` | macOS arm64 (`TZ=UTC`) | **14** | **0** | **0** | `0` |
| Timezone Invariance — UTC | `TZ=UTC flutter test test/core/formatting/formatters_timezone_test.dart -r compact` | `TZ=UTC` | **5** | **0** | **0** | `0` |
| Timezone Invariance — Trường học (ICT) | `TZ=Asia/Ho_Chi_Minh flutter test test/core/formatting/formatters_timezone_test.dart -r compact` | `TZ=Asia/Ho_Chi_Minh` | **5** | **0** | **0** | `0` |
| Timezone Invariance — Âm giờ (PST/PDT) | `TZ=America/Los_Angeles flutter test test/core/formatting/formatters_timezone_test.dart -r compact` | `TZ=America/Los_Angeles` | **5** | **0** | **0** | `0` |
| **Tổng bộ kiểm thử tự động hợp nhất (`tools/run_quality_gates.sh --full`)** | `TZ=UTC bash tools/run_quality_gates.sh --full` | macOS arm64 (`TZ=UTC`) | **1,264** | **0** | **0** | **`0`** |

> [!NOTE]
> Cổng `tools/check_architecture.dart` tự động quét toàn bộ thư mục `test/` để chặn `skip: true` hoặc `skip: '...'` (`SKIPPED_TEST`). Mọi test trong con số `884` đều thực chạy và đạt mà không bỏ qua bất kỳ ca kiểm thử nào.

### 2.2. Cổng phân tích tĩnh, kiến trúc, bản địa hóa & tài nguyên (Tất cả thoát mã `0`)

| Cổng kiểm định | Lệnh thực thi | Kết quả đo được (`2026-12-07`) | Exit |
|---|---|---|---:|
| Đồng bộ L10n ARB & Thuần khiết ngôn ngữ | `dart run tools/merge_arb.dart && flutter gen-l10n` + `localization_purity_test.dart` | `4,588` khóa trong `app_vi.arb` & `app_en.arb` + `808` `PureL10n` (**100% tương đương khóa, `0` chuỗi rò rỉ**) | `0` |
| Định dạng mã nguồn | `dart format -l 120 --output=none --set-exit-if-changed lib test integration_test tools` | `1,196` tệp được quét, `0` tệp sai định dạng | `0` |
| Phân tích tĩnh nghiêm ngặt | `flutter analyze --fatal-infos --fatal-warnings` | `0` vấn đề | `0` |
| Kiến trúc, Zero-Cubit, Cycle & Bảo mật tĩnh | `dart run tools/check_architecture.dart` | `966` lib + `220` test, `0` vi phạm, `0` chu trình tệp/feature, `0` Cubit, bật cổng `RAW_DEV_LOG` | `0` |
| Ratchet chỉ số chất lượng *(LOC là advisory)* | `dart run tools/check_quality_metrics.dart` | `13` chỉ số cải thiện, `0` vi phạm mới hoặc thoái lui | `0` |
| Kiểm định `XUI-01..24` & `A2-P0` | `flutter test test/qa/a2_p0_security_and_mutation_safety_test.dart test/qa/xui_ui_ux_release_audit_test.dart` | `16/16` ca kiểm thử bảo mật P0, tương phản WCAG 2.2 AA, `320×568 @ 200%`, `ReducedMotion` & `Semantics` PASS | `0` |

### 2.3. Các nhóm kiểm thử mới bổ sung trong Wave 1

| Tệp kiểm thử mới | Issue liên kết | Phạm vi xác minh chính |
|---|---|---|
| `test/core/formatting/formatters_timezone_test.dart` | `HN-003`, `HN-026` | Chuyển đổi `SchoolTime.toSchool`/`dateKey`/`todayKey` UTC → ICT (UTC+7), biên 16:59Z/17:00Z/cuối năm, định dạng 24h ổn định ở `vi`/`en` dưới 3 múi giờ. |
| `test/core/logging/redacted_logger_bootstrap_test.dart` | `HN-004`, `HN-011` | Che JWT/Bearer/SĐT VN/CCCD/email/password trong `RedactedLogger`, `guardResult`, `RedactedLogInterceptor`, `installGlobalErrorHandlers`, edge-to-edge trong `bootstrap.dart`, và test âm tính cổng `RAW_DEV_LOG`. |
| `test/features/settings/presentation/privacy_legal_ux_test.dart` | `HN-007`, `HN-008`, `HN-009` | Route `/privacy` và `/terms` trước đăng nhập, chân trang `LoginPage`, hiển thị URL HTTPS & thông báo trung thực khi chưa cấu hình, bản EN khớp ngữ nghĩa VI, miễn trừ y tế, archive thật trong `ConversationsBloc`, hộp thoại an toàn chat `showChatSafetyDialog`. |
| `test/features/accounting_ops/presentation/idempotency_pinning_test.dart` | `HN-012` | Ghim cố định `Idempotency-Key` qua lần thử lại sau `TimeoutFailure` ở các sheet `recordPayment`, `payRefundRequest`, `createOperatingExpenseRequest` và luồng chuyển lớp Principal/HR. |
| `test/app/role_nav_registry_and_badges_test.dart` | `HN-010`, `HN-019`, `HN-021` | Ẩn tab theo `enabledModules`, fallback về `Menu`, chặn deep link tab tắt & module `hr`, ẩn lối tắt an ninh với nhân viên hỗ trợ, `UnreadBadgesBloc` và cô lập `SessionScope` khi đổi tài khoản/tenant. |
| `test/core/widgets/adaptive_nav_accessibility_test.dart` | `HN-022`, `HN-024`, `HN-025`, `HN-026` | `LucianNotchedNavBar` không tràn ở `320dp` + `200%` font & ẩn tab động; `NavigationRail` không tràn ở landscape `852x393` + `200%`; vùng chạm `≥ 48dp`; trạng thái an toàn `ParentTodayStatusHero`, `TeacherTodayBentoGrid` 0 học sinh, `DietaryAlertsSection` 0 cảnh báo, nhãn `LastUpdatedLabel` quá 15 phút. |
| `test/features/auth/data/auth_mapper_contract_test.dart` | `HN-010`, `HN-027` | Đọc `employeeCode` ưu tiên từ `employeeInfo.employeeId`; chặn phiên fail-closed khi `tenant.status` là `terminated`/`suspended`/`locked`/`inactive`/`disabled`. |
| `test/features/personal_profile/data/personal_profile_mapper_contract_test.dart` | `HN-027` | Trích xuất tên lớp cho `linkedChildren` từ object lồng `classroomId.fullName`/`name`. |
| `test/features/parent_home/data/parent_home_mapper_safety_test.dart` | `HN-024` | Xác nhận `ParentHomeMapper.todayAttendance` không bao giờ fallback sang bản ghi ngày hôm qua khi hôm nay chưa có điểm danh. |
| `test/features/guard_ops/presentation/ops_bloc_cancellation_test.dart` | `HN-031`, `HN-032` | Xác nhận hủy `Cancellation` khi reload và `close()` trên toàn bộ **18 ops BLoC** (6 GuardOps, 7 AccountingOps, 4 KitchenOps, 1 StaffTasks). |
| `test/features/notifications/fcm_mobile_first_mtest_suite_test.dart` | `HN-021`, `HN-028` (`M1`) | Kiểm chứng trọn bộ **`MTEST-01..27`**: khởi tạo FCM có điều kiện (`FCM_ENABLED=false` mặc định, khóa cứng production), đăng ký FID theo phiên, khử trùng `eventId`, chống rò cross-tenant/cross-student, cold-start tap trước auth, gộp poll+push Chat không trùng tin, `320dp @ 200%` VI/EN Light/Dark và UI trung thực. |

---

## 3. Kiểm định Golden Visual Regression (`HN-002`)

Baseline trước đây có 14 ca test golden thất bại trên Linux runner do khác biệt bộ kết xuất font/raster so với macOS arm64 (sai khác 2,03–5,16%). Wave 1 đã tách tag `golden` trong `dart_test.yaml`, cấu hình job riêng `golden-tests-macos` trên runner `macos-15` (arm64) với ngưỡng nghiêm ngặt **`0.00%` pixel diff** (không tăng tolerance che lỗi).

Toàn bộ **14 ca test golden (16 ảnh PNG)** đều **PASS (`0.00%` diff)**:

### 3.1. 9 ảnh baseline đã được rà soát và cập nhật có lý do rõ ràng

| Ảnh baseline cập nhật | Lý do thay đổi giao diện đã rà soát | Issue liên kết |
|---|---|---|
| `test/app/goldens/login_light.png` | Bổ sung chân trang pháp lý trước đăng nhập `LoginLegalFooter` (`Quyền riêng tư · Điều khoản sử dụng · Hỗ trợ`). | `HN-007`, `HN-008` |
| `test/app/goldens/login_dark.png` | Đồng bộ chân trang pháp lý trước đăng nhập ở chế độ Dark mode. | `HN-007`, `HN-008` |
| `test/app/goldens/menu_teacher_light.png` | Cập nhật bản địa hóa nhãn menu, bổ sung mục Điều khoản & đồng bộ token giao diện. | `HN-007`, `HN-020`, `HN-029` |
| `test/app/goldens/menu_teacher_dark.png` | Đồng bộ cập nhật màn Menu giáo viên ở chế độ Dark mode. | `HN-007`, `HN-020`, `HN-029` |
| `test/app/goldens/notched_bar_positions.png` | Chuyển `LucianNotchedNavBar` từ chiều cao cố định `54dp` / active pill hard-code sang chiều cao thích ứng an toàn chữ lớn và semantic color token. | `HN-022`, `HN-029` |
| `test/app/goldens/parent_home_light.png` | Áp dụng thanh điều hướng thích ứng mới, chuẩn hóa copy/badge & token Green & Sunshine. | `HN-020`, `HN-022`, `HN-024`, `HN-029` |
| `test/app/goldens/parent_home_dark.png` | Đồng bộ cập nhật Parent Home ở chế độ Dark mode. | `HN-020`, `HN-022`, `HN-024`, `HN-029` |
| `test/app/goldens/teacher_home_light.png` | Áp dụng thanh điều hướng thích ứng mới, vùng chạm `≥ 48dp` cho nút CTA cảnh báo & chuẩn hóa nhãn. | `HN-020`, `HN-022`, `HN-024`, `HN-029` |
| `test/app/goldens/teacher_home_dark.png` | Đồng bộ cập nhật Teacher Home ở chế độ Dark mode. | `HN-020`, `HN-022`, `HN-024`, `HN-029` |

### 3.2. 7 ảnh baseline giữ nguyên 100% (`0.00%` pixel diff không cần cập nhật)

- `components_teacher.png`, `sunny_garden_gallery_dark.png`
- `splash_light.png`, `splash_dark.png`
- `onboarding_1.png`, `onboarding_2.png`, `onboarding_3.png`

---

## 4. Độ phủ mã nguồn thực đo (Real LCOV — `mobile/coverage/lcov.info`)

Số liệu dưới đây được trích xuất trực tiếp từ `mobile/coverage/lcov.info` tạo ra bởi lần chạy `TZ=UTC flutter test --exclude-tags=golden --coverage -r compact`. **Không sử dụng số liệu cũ `75.44%` từ báo cáo ngày 01/12.**

### 4.1. Đối chiếu với mục tiêu nội bộ (Master Plan §8)

| Phạm vi đo | Dòng phủ / Tổng dòng (`LH / LF`) | Độ phủ thực tế (`2026-12-07`) | Mục tiêu nội bộ | Chênh lệch (Gap) | Trạng thái cổng nội bộ |
|---|---:|---:|---:|---:|---|
| **Tổng LCOV toàn dự án** *(gồm cả `4,583` khóa VI/EN `l10n/gen`)* | `52,838 / 81,850` | **64.55%** | Theo dõi | — | Đúng thực tế song ngữ đầy đủ |
| **Mã nguồn viết tay** *(loại trừ `l10n/gen`)* | `48,872 / 69,901` | **69.92%** *(tăng `+4.17%` từ `65.75%`)* | `≥ 80.00%` | **`-10.08%`** | **CHƯA ĐẠT mục tiêu nội bộ** |
| **Logic nghiệp vụ (`domain` + `data` + `bloc`)** | `15,847 / 22,988` | **68.94%** *(tăng `+3.17%` từ `65.77%`)* | `≥ 85.00%` | **`-16.06%`** | **CHƯA ĐẠT mục tiêu nội bộ** |
| **Lõi bảo mật & nghiệp vụ trọng yếu** *(Auth / Network / Storage / Pickup)* | `1,674 / 2,117` | **79.07%** *(+332 dòng phủ mới)* | `≥ 90.00%` | **`-10.93%`** | **CHƯA ĐẠT mục tiêu nội bộ** |

> [!WARNING]
> Độ phủ mã nguồn là **chỉ tiêu chất lượng nội bộ**, không phải điều kiện xét duyệt của Apple/Google. Tuy nhiên, báo cáo ghi nhận trung thực khoảng trống hiện tại (đặc biệt ở các phân hệ vận hành mới bổ sung như `hr_ops`, `kitchen_ops`, `principal_ops`, `accounting_ops`) để ưu tiên bổ sung test thực chất trong đợt tiếp theo thay vì làm đẹp số liệu.

### 4.2. Phân rã độ phủ theo tầng & các phân hệ nổi bật

| Tầng / Phân hệ | Dòng phủ / Tổng dòng | Độ phủ thực (`2026-12-07`) | Ghi chú |
|---|---:|---:|---|
| `lib/core/` | `5,994 / 6,467` | **92.69%** | Mạng, lưu trữ, formatters, logging, system notifications, core widgets |
| `features/settings` | `1,581 / 1,738` | **90.97%** | Privacy, Terms, Account, Preferences |
| `features/health` | `735 / 822` | **89.42%** | Hồ sơ sức khỏe, biểu đồ tăng trưởng, mã BHYT che PII |
| `features/leave_requests` | `841 / 952` | **88.34%** | Đơn nghỉ học sinh (Parent + Teacher) |
| `features/attendance` | `1,285 / 1,482` | **86.71%** | Điểm danh lịch tháng & điểm danh lớp |
| `features/announcements` | `498 / 583` | **85.42%** | Thông báo lớp & nhà trường |
| `features/app_update` | `210 / 246` | **85.37%** | Cổng `ENABLE_GITHUB_SELF_UPDATE=false` trên Store build |
| `features/teacher_home` | `1,008 / 1,189` | **84.78%** | Trang chủ Giáo viên |
| `features/auth` | `1,042 / 1,242` | **83.90%** | Xác thực, đổi mật khẩu, fail-closed tenant |
| `features/profile_requests` | `1,146 / 1,368` | **83.77%** | Yêu cầu cập nhật hồ sơ trẻ |
| `features/notifications` | `627 / 753` | **83.27%** | Trung tâm thông báo & xin quyền đẩy |
| `features/tuition` | `785 / 957` | **82.03%** | Học phí Phụ huynh (chỉ đọc) |
| `features/parent_home` | `1,262 / 1,557` | **81.05%** | Trang chủ Phụ huynh |
| `features/nutrition` | `1,467 / 1,815` | **80.83%** | Thực đơn & dị ứng |
| `lib/app/` | `1,055 / 1,358` | **77.69%** | Router, DI, `RoleNavRegistry`, `UnreadBadgesBloc`, shells, theme |
| `features/chat` | `1,495 / 1,999` | **74.79%** | Chat Phụ huynh ↔ Giáo viên, nháp RAM, sửa/xóa/lưu trữ |
| `features/guard_ops` | `3,445 / 5,264` | **65.44%** | Tăng mạnh nhờ bộ test G01–G12 & che PII |
| `features/accounting_ops` | `3,687 / 6,393` | **57.67%** | Đã bổ sung test ghim `Idempotency-Key` cấp trang (`A2-P0-04`) |
| `features/principal_ops` | `4,501 / 8,086` | **55.66%** | Điều hành & phê duyệt Ban Giám hiệu |
| `features/kitchen_ops` | `3,238 / 6,195` | **52.27%** | Kho & an toàn thực phẩm |
| `features/hr_ops` | `3,286 / 6,547` | **50.19%** | Nhân sự, lịch trực & audit |

---

## 5. Nhóm kiểm thử chưa chạy (`NOT_RUN / BLOCKED_EXTERNAL`)

| Nhóm kiểm thử | Phạm vi yêu cầu (Master Plan §8) | Trạng thái | Nguyên nhân chặn |
|---|---|---|---|
| **Live GitHub Actions CI** | Cả 2 workflow `Mobile Engineering Quality Gates` & `Mobile Production Hardening & Asset Pipeline CI` xanh trên `FINAL_COMMIT` | `IN_PROGRESS` | Chờ Lead commit/push nhánh lên GitHub để lấy live run URL (`HN-001`) |
| **Integration E2E trên máy thật** | `integration_test/` trên Android tầm thấp/trung + Android 15/16 (gồm 16 KB page), iPhone cũ + iOS mới, iPad — đủ 7 vai trò & phân loại hỗ trợ | `NOT_RUN / BLOCKED_EXTERNAL` | Không có thiết bị vật lý kết nối (OPPO CPH2001 đã ngắt kết nối) & chưa có tenant demo công khai (`HN-013`, `HN-016`) |
| **Live Staging API Contract** | Kiểm thử hợp đồng API thật 7 vai trò + BOLA/IDOR liên tenant + `Idempotency-Key` dedup | `NOT_RUN / BLOCKED_EXTERNAL` | Chưa có backend staging/demo công khai (`HN-010`, `HN-012`, `HN-013`, `HN-027`) |
| **Accessibility thực tế (Screen Reader)** | TalkBack (Android), VoiceOver (iOS), thứ tự focus bàn phím vật lý, Reduce Motion trên thiết bị thật | `NOT_RUN / BLOCKED_EXTERNAL` | Widget test đã kiểm tra 200% font & touch target `≥ 48dp`, nhưng chưa có kiểm thử screen reader vật lý (`HN-016`) |
| **Resilience & Mạng xấu** | Mạng 2G/3G chập chờn, mất mạng giữa mutation, `401`/`403`/`429`/`503`, kill app/resume, đổi giờ/ngày thực tế | `NOT_RUN / BLOCKED_EXTERNAL` | Mới kiểm thử mô phỏng ở unit/BLoC; cần chạy thực địa với staging + máy thật (`HN-016`) |
| **Usability Testing** | Thử nghiệm thực tế với đại diện phụ huynh/giáo viên/nhân viên (mục tiêu nội bộ `≥ 90%` task success) | `NOT_RUN / BLOCKED_EXTERNAL` | Chờ bản TestFlight / Play Closed Testing + tenant demo (`HN-018`, `HN-024`) |
