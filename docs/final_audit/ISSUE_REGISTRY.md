# ISSUE REGISTRY — Danh sách lỗi P0 / P1 / P2 / P3 & Trạng thái xử lý

Tổng cộng ghi nhận **49 vấn đề** (từ baseline `4554101` đối chiếu trên `origin/Khoa 74ca36e`): **2 P0**, **19 P1**, **23 P2**, **5 P3**.
**Kết quả sau xử lý:** `0` P0 mở, `0` P1 mở, `0` P2 mở trong phạm vi nghiệm thu (`3` ghi nhận P3/môi trường ngoài phạm vi được ghi rõ trong `KNOWN_ISSUES.md`).

---

## Nhóm P0 — Lỗi chặn nghiêm trọng (2/2 ĐÃ SỬA)

| ID | Khu vực | Mô tả lỗi | Trạng thái | Commit / Bằng chứng |
|---|---|---|---|---|
| **P0-01** | Backend `Khoa` (`classroomCommunicationController.js:132`) | Đưa `tenantId` vào cả `$set` và `$setOnInsert` trong `saveClassCareReport` gây lỗi MongoDB Error 40 (`ConflictingUpdateOperators`) → `PUT /class-communication/care-reports` luôn trả **500** ở chế độ SaaS. | **FIXED** | `2754b1a` — `TCH-03` live PASS + Jest `qaReportFixes` 23/23 PASS |
| **P0-02** | Mobile `TenantModules` vs `Khoa 011f72c` | Khoa tách `care-reports` sang khóa `'daily_care'` và áp quy tắc `anyOf` cho `announcements`, `hr/internal/*`, `student-profile-change-requests`. Bản cũ gán cứng `chat`/`hr`/`feedback` làm khóa nhầm tab Sổ bé / Chăm sóc khi trường tắt `chat` nhưng bật `daily_care`. | **FIXED** | `ea544b6` — `TenantModuleGate(anyOf:)` + 6 vị trí đồng bộ + `privacy_mask_and_khoa_sync_test.dart` PASS |

---

## Nhóm P1 — Lỗi nghiêm trọng nghiệp vụ, an toàn trẻ em & bảo mật (19/19 ĐÃ SỬA)

| ID | Khu vực | Mô tả lỗi | Trạng thái | Commit / Bằng chứng |
|---|---|---|---|---|
| **P1-01** | `profile_requests`, `students` | Gửi yêu cầu cập nhật hồ sơ làm hạ `allergy.severity` (`severe` → `moderate`), mất `disease.description/medication`, mất `picker._id/photoURL/vehicle*` và **xóa trắng `emergencyContact.relationship`** khi backend duyệt. | **FIXED** | `2754b1a`, `ad9bd1a` — `profile_request_form_page_test.dart`, `profile_change_diff_khoa_test.dart` |
| **P1-02** | `pickups` | `PickupMapper` bỏ `photoURL` nhưng sheet bàn giao vẫn ép tích `photoCompared`, và coi mọi HTTP 409 là bàn giao vắng mặt. | **FIXED** | `2754b1a` — `pickup_mapper_test.dart`, `teacher_pickup_page_test.dart`, `TCH-04` live |
| **P1-03** | `auth`, `SplashPage` | `ApiClient` chỉ xử lý 401 (bỏ qua 403 `TENANT_SUSPENDED`/`TENANT_AUTH_REVOKED`/`TENANT_MISMATCH`), `SplashPage` kẹt khi khôi phục gặp lỗi. | **FIXED** | `2754b1a` — `tenant_module_gate_test.dart`, `auth_bloc_test.dart` |
| **P1-04** | `app.dart`, `auth` | Không kiểm tra lại phiên & `enabledModules` khi mở lại app từ nền; lộ nội dung học sinh/lương trên màn Recents. | **FIXED** | `2754b1a` — `AppLifecycleListener` (30s) + `_PrivacyShieldOverlay` |
| **P1-05** | `app/shell` | Không có `TenantModuleGate` ở shell/home/account nên gọi API 403 thừa khi module bị SuperAdmin tắt. | **FIXED** | `2754b1a`, `ea544b6` — `TenantModuleGate` (đơn + `anyOf`) |
| **P1-06** | `nutrition` (Teacher) | Giáo viên thiếu luồng xem giao suất & xác nhận nhận suất ăn (`GET/PUT /nutrition/servings/operations`). | **FIXED** | `2754b1a` — `P1-06` live PASS + iOS E2E |
| **P1-07** | 8 BLoC + `CareMapper` | Áp offset `+7h` hai lần (`SchoolTime.now()` rồi `SchoolTime.toSchool`) gây lệch ngày nghiệp vụ. | **FIXED** | `2754b1a` — thống nhất `DateTime.now` + `SchoolTime.dateKey` |
| **P1-08** | `attendance`, `daily_care`, `pickups` | Race condition khi đổi lớp/ngày nhanh không hủy request cũ. | **FIXED** | `2754b1a` — `restartable()` + `Cancellation` + `_generation` |
| **P1-09** | 30 chỗ `stream.firstWhere` | `Pull-to-refresh` gọi `bloc.stream.firstWhere` không có `orElse` gây crash `StateError` khi thoát màn hoặc đăng xuất giữa chừng. | **FIXED** | `2754b1a` — thay bằng `awaitBlocIdle` (`core_utils_test.dart`) |
| **P1-10** | `chat`, `notifications`, `staff_timekeeping` | Race condition khi tải thêm trang (`loadMore`) chồng lấn hoặc không khử trùng lặp ID. | **FIXED** | `2754b1a` — `_loadMoreCancellation` + dedup + `!isClosed` |
| **P1-11** | `ProfileRequestFormPage` | Chuyển từ Bé A sang Bé B khi prefill Bé B lỗi vẫn giữ dữ liệu Bé A trên form. | **FIXED** | `2754b1a` — `_clearFormFields()` ngay khi đổi trẻ (`profile_request_form_page_test.dart`) |
| **P1-12** | Release Security | `AppConfig` mặc định `dev` kể cả trong `kReleaseMode` (cho phép HTTP & HTTP logger), thiếu Android `backup_rules.xml`, `network_security_config.xml`, R8 minify. | **FIXED** | `2754b1a` — `core_utils_test.dart`, APK release R8 |
| **P1-13** | Parent Navigation | Phụ huynh không có lối điều hướng vào `/parent/leave-requests`. | **FIXED** | `2754b1a` — gắn vào `ParentHomeQuickAccess` và `AccountPage` |
| **P1-14** | `RoleShellScaffold` | Double `SafeArea` gây hụt chiều cao và khoảng trắng thừa trên Android/iOS. | **FIXED** | `2754b1a` |
| **P1-15** | Responsive 320dp/200% | Tràn viền (`RenderFlex overflow`) trên `StudentCard`, `AppCardHeader`, `AttendanceCalendar`, `TeacherPickupPage`. | **FIXED** | `2754b1a` — `phase2_responsive_and_guard_test.dart`, `teacher_pickup_page_test.dart` |
| **P1-16** | `personal_profile` (Khoa `011f72c`) | Thiếu hoàn toàn tính năng Hồ sơ cá nhân `GET /auth/me/profile` và tự cập nhật `PUT /auth/me/profile` cho Phụ huynh và Giáo viên. | **FIXED** | `764d997` — `personal_profile_test.dart`, `KHOA-01` live, iOS E2E |
| **P1-17** | `pickups` OTP (Khoa `011f72c`) | Thiếu hoàn toàn 3 endpoint đón hộ OTP (`GET /pickups/students-search?search=`, `POST /pickups/pickup-otp`, `POST /pickups/pickup-otp/:id/verify`) và giao diện xác minh 2 bước cho giáo viên. | **FIXED** | `ad9bd1a` — `pickup_otp_test.dart`, `KHOA-02` live |
| **P1-18** | Privacy Masking (Khoa `0d45b0d`) | Lương, SĐT, email, CCCD, BHXH, MST, BHYT, STK ngân hàng hiển thị dạng văn bản rõ không có che mặc định `***` chống nhìn trộm màn hình. | **FIXED** | `ea544b6`, `764d997`, `ad9bd1a` — `PrivacyMask` + `PrivacyRevealButton` trên `PayrollPage`, `AccountProfileCard`, `PersonalProfilePage`, `StudentProfilePage` |
| **P1-19** | `auth` / `ApiClient` (Khoa `011f72c`) | Chưa xử lý đồng bộ tự động `/auth/me` khi gặp `403 MODULE_DISABLED_BY_SUPERADMIN`, chưa có banner bảo trì toàn cục khi `503 MAINTENANCE_MODE`, chưa hỗ trợ `POST /auth/logout { all: true }`, `AuthMapper.tenant` chưa đọc mảng object `campuses`. | **FIXED** | `ea544b6` + bản vá `AuthMapper.tenant` — `privacy_mask_and_khoa_sync_test.dart`, `KHOA-03` live |

---

## Nhóm P2 — Kiến trúc, chất lượng mã, hành vi biên & UI/UX (23/23 ĐÃ SỬA)

| ID | Nội dung | Trạng thái |
|---|---|---|
| **P2-01..06** | Xử lý triệt để 13 `CORE_UPWARD`, 9 `FILE_CYCLE`, 1 `FEAT_CYCLE`, bổ sung `tools/check_architecture.dart`, `GetIt` `dispose:`, `StreamListenable.dispose()`, `GoRouter.errorBuilder`, bỏ `sl<PreferencesStorage>()` trong `LoginPage`. | **FIXED** (`2754b1a`) |
| **P2-07..11** | Chặn race phân trang, xác minh `requireMap` ở `changePassword`/`markAllRead`, `cancelAll()` trước `/auth/logout`, chặn `superadmin` vào `UnsupportedRolePage`. | **FIXED** (`2754b1a`) |
| **P2-12..17** | Đón trẻ phụ huynh mặc định hôm nay + ngày mai, badge `isOverdue` học phí, đủ điều hướng `NotificationLinkResolver`, chặn đơn nghỉ > 60 ngày học, tìm kiếm server `GET /chat/contacts?search=`. | **FIXED** (`2754b1a`) |
| **P2-18..22** | Thêm `FormGuardScope` chống thoát mất dữ liệu cho 6 biểu mẫu (+ `PersonalProfileEditPage`), giữ trạng thái bottom sheet khi lỗi, hiện SnackBar khi refresh thất bại, sửa layout 320dp/200% ở `AppCardHeader`, `AttendanceCalendar`, `NotificationsPage`. | **FIXED** (`2754b1a`, `764d997`) |
| **P2-23..27** | Chuẩn hóa tương phản Dark Mode, Semantics, xóa sạch `Color(0x...)` hardcode trong `app_card.dart` & `brand_mark.dart` về `lib/core/theme/app_colors.dart`, bổ sung ánh xạ `410 Gone` trong `FailureMapper`, cập nhật `AGENTS.md` (gốc & `mobile/`). | **FIXED** (`2754b1a`, `ea544b6`, `ad9bd1a`) |

---

## Nhóm P3 — Tối ưu nhỏ & Ghi nhận ngoài phạm vi

| ID | Nội dung | Trạng thái |
|---|---|---|
| **P3-01** | Giảm kích thước các file lớn (`payroll_page.dart` 296 → 130 dòng, `account_page.dart` < 250 dòng); toàn bộ `435` file đều ≤ 350 dòng (`0` lỗi cứng). 18 file nằm trong khoảng 252–332 dòng đều là file màn hình/entity tổng hợp có ghi chú rõ ràng. | **FIXED / ACCEPTED** |
| **P3-02** | Xóa 6 hằng `ApiEndpoints` chết và 4 tài liệu trùng lặp trong `mobile/docs/`. | **FIXED** (`2754b1a`) |
| **P3-03** | Bổ sung Semantics cho nút mắt che dữ liệu, thanh tìm kiếm, chuông thông báo, nút OTP đón hộ. | **FIXED** (`2754b1a`..`ad9bd1a`) |
| **P3-04** | Máy chủ Dev LAN `192.168.1.150:5001` đang chạy commit `011f72c` (chưa deploy `0d45b0d`/`74ca36e`); `docker-compose.yml` của backend chưa đặt `TZ=Asia/Ho_Chi_Minh` cho container `backend`. | **RECORDED (`KNOWN_ISSUES.md`)** |
| **P3-05** | `GET /hr/employees/:id/media/:mediaId/file` (xem file đính kèm nhân sự) có trong `0d45b0d` nhưng chưa xuất hiện trên máy chủ LAN; chưa dựng viewer PDF/video riêng trên mobile để tránh mở rộng ngoài phạm vi. | **RECORDED (`KNOWN_ISSUES.md`)** |
