# SECURITY AUDIT — Kiểm định Bảo mật & Quyền riêng tư Dữ liệu Trẻ em

- **Trạng thái:** **PASS (0 lỗ hổng P0/P1 mở; 100% kịch bản cách ly đa tenant & phân quyền đã kiểm chứng trên backend Khoa thực tế)**

---

## 1. Bảng kiểm 19 hạng mục bảo mật (Mục 10)

| # | Hạng mục | Cơ chế triển khai & Kiểm chứng | Kết quả |
|---:|---|---|---|
| 1 | **JWT Secure Storage** | Chỉ lưu JWT trong `FlutterSecureStorage` (`SecureTokenStorage`); không lưu vào `SharedPreferences`, SQLite hay file thường. | **PASS** |
| 2 | **Session Expiration** | 401 hết hạn kích hoạt single-flight `SessionEvents.notifyExpired`, hủy mọi request, xóa token + cache, điều hướng `/login`. | **PASS** |
| 3 | **Session Revocation** | Xử lý cả `401` (`SESSION_REVOKED`, `AUTH_VERSION_MISMATCH`, `USER_INACTIVE`) lẫn `403` (`TENANT_SUSPENDED`, `TENANT_AUTH_REVOKED`, `TENANT_MISMATCH`, `INVALID_TOKEN_PURPOSE`). Hỗ trợ `POST /auth/logout { all: true }` thu hồi mọi thiết bị. Kiểm tra lại `/auth/me` khi quay lại từ nền (throttle 30s). | **PASS** |
| 4 | **Role-based Navigation** | Vai trò chỉ đọc từ server (`/auth/login`, `/auth/me`), không chọn trên UI. `resolveRedirect` chặn tuyệt đối Parent mở `/teacher/*` và Teacher mở `/parent/*`; vai trò không hỗ trợ (`admin`, `principal`, `superadmin`...) chuyển `UnsupportedRolePage`. | **PASS** |
| 5 | **Backend Authorization** | Kiểm chứng thực tế: Teacher bị `403` khi duyệt đơn nghỉ học sinh (`PATCH /attendance/leave-requests/:id/review`) và khi gọi `/hr/payroll`; Parent không có quyền `PUT /students/:id` hay xác nhận bàn giao. | **PASS** |
| 6 | **Cross-tenant Data Leakage** | Kiểm chứng live `SEC-01`: Phụ huynh `KINDEXA-B` thử đọc hồ sơ & học phí học sinh `KINDEXA-A` bị chặn `403/404`. | **PASS** |
| 7 | **Cross-classroom Data Leakage** | Kiểm chứng live `SEC-02`: Giáo viên lớp Mầm 1 + Lá 1 thử đọc điểm danh, danh sách đón trẻ, chi tiết học sinh lớp Chồi 1 đều bị chặn `403`; `GET /pickups/students-search` chỉ trả học sinh lớp được phân công. | **PASS** |
| 8 | **Cross-student Data Leakage** | Kiểm chứng live `SEC-01`: Phụ huynh 2 cùng trường & cùng lớp Mầm 1 thử đọc chi tiết, điểm danh, sổ bé, học phí, tạo lịch đón, gửi đơn nghỉ cho con Phụ huynh 1 đều bị `403`; không lộ lưu ý riêng trong sổ chăm sóc lớp. | **PASS** |
| 9 | **IDOR / BOLA** | Mọi ID thực thể gửi lên đều bị backend đối chiếu `tenantId` + phạm vi con/lớp; không tin tưởng ID từ UI. | **PASS** |
| 10 | **Deep Link Security** | `GoRouter.redirect` chạy trước mọi route, kể cả deep link trực tiếp; `GoRouter.errorBuilder` xử lý route lạ an toàn; `NotificationLinkResolver` kiểm tra whitelist trước khi điều hướng. | **PASS** |
| 11 | **Sensitive Data Logging** | `RedactedLogInterceptor` chỉ bật ở `!kReleaseMode && !config.isProduction`, không log header `Authorization`, body, mật khẩu hay PII; `0` lệnh `print()`. | **PASS** |
| 12 | **Cache Isolation** | Dữ liệu trẻ, sức khỏe, điểm danh, tin nhắn, học phí, lương, hồ sơ cá nhân chỉ giữ trong RAM của BLoC (không lưu đĩa) và được xóa sạch qua `SessionEvents.clearSessionCaches()` khi đăng xuất/đổi phiên. | **PASS** |
| 13 | **HTTPS Enforcement** | `kReleaseMode` ép `APP_ENV=prod` và từ chối mọi URL không phải `https://`; Android `network_security_config.xml` (release) cấm `cleartextTrafficPermitted`; `Dio` tắt `followRedirects` và kiểm tra trùng host trước khi gắn Bearer JWT. | **PASS** |
| 14 | **API Error Handling** | Không lộ stack trace hay chi tiết nội bộ; phân biệt rõ lỗi mạng/timeout/401/403/409/422/429/501/503. | **PASS** |
| 15 | **Account Switching** | `_resetLocal()` hủy mọi request đang chạy, xóa cache bộ nhớ, xóa token trước khi ghi token mới; `SplashPage` hỗ trợ chuyển tài khoản an toàn. | **PASS** |
| 16 | **File Storage & Backup** | Android đặt `allowBackup="false"` kèm `backup_rules.xml` & `data_extraction_rules.xml` loại trừ mọi kho khóa/prefs khỏi cloud backup. | **PASS** |
| 17 | **Android Permissions** | Chỉ khai báo quyền tối thiểu (`INTERNET`, `ACCESS_NETWORK_STATE`), không yêu cầu vị trí/danh bạ/SMS/bộ nhớ ngoài thừa. | **PASS** |
| 18 | **iOS Permissions** | `Info.plist` sạch, không chứa `NSAllowsArbitraryLoads` mở rộng bừa bãi trong bản release, không xin quyền camera/photo thừa. | **PASS** |
| 19 | **Dependency Security & Privacy Masking** | Không cài package bên thứ 3 thừa; bổ sung `_PrivacyShieldOverlay` che màn Recents + **`PrivacyMask` (`***`) mặc định** cho lương, SĐT, email, CCCD, BHXH, MST, BHYT, STK ngân hàng đồng bộ Khoa `0d45b0d`. | **PASS** |

---

## 2. Quy tắc bảo vệ dữ liệu trẻ em trong kiểm thử

- Toàn bộ fixture unit test, live test (`KINDEXA-A` / `KINDEXA-B`), ảnh chụp màn hình E2E và tài liệu chỉ sử dụng **dữ liệu giả lập 100%** (tuyệt đối không dùng dữ liệu thật của trẻ em ngoài đời).
- Kiểm thử giao diện Phụ huynh và Giáo viên dùng đúng tài khoản `parent` / `parent2` / `teacher` / `teacher2` trên môi trường cô lập (không dùng `admin` thay thế cho UI Parent/Teacher; `admin` chỉ dùng để mô phỏng bước duyệt đơn nghỉ phía nhà trường trên web trong bài test vòng tròn `PAR-02`).
- Không gọi bất kỳ webhook production nào để phát sinh điểm danh thử nghiệm.
