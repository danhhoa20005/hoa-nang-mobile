# PHASE 2 — BÁO CÁO KIỂM ĐỊNH BẢO MẬT & QUYỀN RIÊNG TƯ (SECURITY)

> Đánh giá toàn diện nhóm **G (14 điểm: G1–G4)** và bộ thử nghiệm bắt buộc **`SEC-01` .. `SEC-05`** theo `PHASE_2_AUDIT_90.md` §07.
> Không tuyên bố an toàn tuyệt đối; mọi lỗ hổng/hạn chế còn lại ở phía backend hoặc hạ tầng ngoài workspace được ghi minh bạch ở Mục 4 và `KNOWN_ISSUES.md`.

---

## 1. Kết Quả Bộ Thử Nghiệm Bảo Mật Bắt Buộc (`SEC-01` .. `SEC-05`)

| Mã | Mục tiêu kiểm chứng | Môi trường & Đối tượng thử | Kết quả | Bằng chứng |
|---|---|---|---|---|
| **SEC-01** | Parent A không đọc/ghi dữ liệu con của Parent B **cùng trường** (`HOANANG-A`) và **khác trường** (`HOANANG-B`). | `parent` (`Gia Hân`, `Minh Khôi`) vs `parent2` (`Lê Minh Khang` — cùng trường `HOANANG-A`, cùng lớp `Lớp Mầm 1`) & `parent_b` (`HOANANG-B`) trên API thật. | **PASS** | `parent2` gọi `GET /students/:giaHanId`, `GET /attendance/student/:giaHanId`, `GET /students/:giaHanId/daily-reports`, `GET /finance/tuition/student/:giaHanId` đều bị **403 Forbidden**; đọc sổ chăm sóc lớp `Lớp Mầm 1` **không lộ** `PRIVATE-NOTE-GIA-HAN-PHASE2`; `parent_b` (tenant khác) bị **403/404**. (`evidence/live_api_security_test.log`) |
| **SEC-02** | Teacher không đọc/ghi lớp không được phân công; không gọi được quyền admin/HR. | `teacher` (được giao `Mầm 1` + `Lá 1`, KHÔNG giao `Chồi 1`) vs `teacher2` (chỉ giao `Chồi 1`). | **PASS** | `teacher` gọi điểm danh/roster `Chồi 1` & hồ sơ `Minh Khôi` → **403**; `teacher2` gọi `Mầm 1` & `Gia Hân` → **403**; `teacher` gọi `PATCH /attendance/leave-requests/:id/review` & `GET /hr/payroll` → **403**; backend `tests/chatScope.test.js` **3/3 PASS**. (`evidence/live_api_security_test.log`, `evidence/backend_jest_smoke.log`) |
| **SEC-03** | Token hết hạn/thu hồi trong lúc sử dụng; không giữ cache sau đổi tài khoản. | Thu hồi phiên qua `POST /auth/logout`, tái sử dụng JWT cũ gọi `GET /auth/me`; unit/BLoC test 401 & 403 (`TENANT_SUSPENDED`, `TENANT_AUTH_REVOKED`, `TENANT_MISMATCH`) + resume revalidation. | **PASS** | Token cũ trả **401 Unauthorized** và bị xóa ngay khỏi `TokenStorage`; `logout()` gọi `ApiClient.cancelAll()` trước `/auth/logout` và `sequential()` chống race với `sessionExpired`; đổi sang `parent2` không còn bất kỳ dữ liệu nào của `parent`. (`evidence/live_api_security_test.log`, `auth_bloc_test`) |
| **SEC-04** | Sửa ID payload / deep link không mở dữ liệu trái quyền; API từ chối đúng. | `parent2` truyền `studentId = giaHanId` vào `POST /pickups` và `POST /attendance/leave-requests` (ngày học hợp lệ); router test deep link trái role `/teacher/*` ↔ `/parent/*` và URL lạ (`GoRouter.errorBuilder`). | **PASS** | Cả hai mutation sửa ID đều bị server từ chối **403 Forbidden**; router chuyển hướng đúng role và không làm crash ứng dụng khi gặp deep link sai. (`evidence/live_api_security_test.log`, `di_and_router_test`) |
| **SEC-05** | Bản release không chứa token, secret, IP LAN, cleartext toàn cục, backup rò rỉ hay log PII. | Quét tự động trên `build/app/outputs/bundle/release/app-release.aab` (55 MB), `merged_manifest/release/AndroidManifest.xml`, `build/ios/iphoneos/Runner.app/Info.plist`, binary `App.framework/App` và toàn bộ `mobile/lib/`. | **PASS (0 phát hiện)** | `allowBackup="false"`, `usesCleartextTraffic="false"`, `network_security_config` bản release chỉ cho HTTPS (không có bản debug/profile trong AAB), iOS `NSAllowsArbitraryLoads=false` & không có `NSAllowsLocalNetworking`, 0 IP LAN (`192.168.1.150`, `10.0.2.2`), 0 JWT/secret, 0 `print()`. (`evidence/sec05_static_scan.log`) |

---

## 2. Cấu Hình Nền Tảng & Cơ Chế Phòng Thủ Nhiều Lớp

| Hạng mục | Cấu hình đã xác minh | Tệp nguồn |
|---|---|---|
| **Lưu trữ JWT** | Chỉ lưu trong `flutter_secure_storage` (iOS Keychain / Android EncryptedSharedPreferences/Keystore); không lưu mật khẩu hay dữ liệu trẻ xuống SharedPreferences/SQLite. | `lib/core/storage/token_storage.dart` |
| **Ép HTTPS ở Release** | `AppConfig.fromEnvironment()` ép `environment = production` khi `kReleaseMode == true` và ném `AppConfigException` nếu `API_BASE_URL` không dùng `https://`. | `lib/app/config/app_config.dart` |
| **Tắt Log ở Release/Prod** | `RedactedLogInterceptor` chỉ gắn khi `!kReleaseMode && !config.isProduction`. Không log header `Authorization`, body mật khẩu, dữ liệu trẻ/y tế/tài chính. | `lib/app/di/injector.dart` |
| **Che màn hình Recents** | `_PrivacyShieldOverlay` trong `SchoolApp` che toàn màn hình khi `AppLifecycleState != resumed && isAuthenticated`, tránh rò ảnh chụp hồ sơ trẻ/lương/tin nhắn trong trình chuyển ứng dụng. | `lib/app/app.dart` |
| **Revalidation khi Resume** | `AppLifecycleListener.onResume` gọi `AuthSessionRevalidated` (throttle 30s) để cập nhật `enabledModules` và thu hồi phiên ngay nếu trường/tài khoản bị khóa trong lúc chạy nền. | `lib/app/app.dart`, `lib/features/auth/presentation/bloc/auth_bloc.dart` |
| **Android Hardening** | `allowBackup="false"`, `data_extraction_rules.xml`, `backup_rules.xml`, `src/main/res/xml/network_security_config.xml` chặn cleartext toàn cục; `src/debug/` & `src/profile/` chỉ mở hẹp cho loopback/LAN dev và **không** nằm trong release AAB; bật R8 `isMinifyEnabled = true`, `isShrinkResources = true`. | `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts`, `android/app/proguard-rules.pro` |
| **iOS Hardening** | `NSAllowsArbitraryLoads = false`, đã loại bỏ `NSAllowsLocalNetworking` & khóa dev dư thừa khỏi `Info.plist`. | `ios/Runner/Info.plist` |
| **An toàn trẻ em** | Bảo toàn dị ứng `severe` & `_id` người đón (`P1-01`), hiển thị ảnh người đón thật khi xác minh bàn giao (`P1-02`), 0 optimistic update & reload khi 409 (`TCH-04`), phòng thủ kép `ClassCareReport.noteFor(studentId)` (`TCH-03`), không phát sinh QR/OTP ngoài hợp đồng. | `student_mapper.dart`, `pickup_mapper.dart`, `teacher_pickup_bloc.dart`, `care_entities.dart` |

---

## 3. Rủi Ro Tồn Đọng & Phạm Vi Giới Hạn (Minh Bạch)

1. **Backend `Khoa@e89df50` (`P2-28b`):** Khi quản trị viên gỡ liên kết phụ huynh khỏi một học sinh sau khi phụ huynh đã từng tạo đơn nghỉ/góp ý/yêu cầu hồ sơ, các endpoint danh sách `getLeaveRequests`, `listFeedback`, `listRequests` trên backend lọc theo `requesterId`/`parentId` mà chưa giao lại với `getLinkedStudentIds(req.user)`. Mobile không tự vượt quyền nhưng cần Backend Team vá ở nhánh backend để đảm bảo thu hồi triệt để lịch sử cũ (ghi tại `KNOWN_ISSUES.md`).
2. **Release Signing Keystore & Provisioning:** Đã sẵn sàng cấu hình đọc `android/key.properties` / biến môi trường CI, nhưng chưa chứa khóa thật trong repo (đúng chuẩn bảo mật). Cần DevOps nạp khóa khi phát hành store.
3. **Phạm vi quét phụ thuộc:** Đã chạy `flutter pub outdated` & kiểm tra mã nguồn/binary bằng script `SEC-05`. Chưa tích hợp công cụ SCA thương mại (Snyk/OSV-Scanner) trong môi trường offline hiện tại.
