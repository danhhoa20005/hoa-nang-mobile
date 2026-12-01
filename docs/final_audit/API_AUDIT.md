# API AUDIT — Đồng bộ hóa, Xử lý Lỗi & Chịu lỗi Mạng

- **Phạm vi kiểm tra:** Toàn bộ 53 endpoint thuộc 21 feature của Phụ huynh & Giáo viên đối chiếu mã nguồn backend `origin/Khoa 74ca36e` và chạy kiểm chứng thực tế trên backend `Khoa` (`phase1e` + MongoDB Replica Set).

---

## 1. Kiến trúc tầng mạng (`lib/core/network/`)

| Tiêu chí | Cơ chế triển khai thực tế | Trạng thái |
|---|---|---|
| Typed Request / Response | Mọi request đi qua `ApiClient` → `JsonMap` readers (`requireMap`, `requireDataMap`, `requireDataList`, `strOr`, `intOr`, `dateTime`). Không dùng `dynamic` ở domain/presentation. | **PASS** |
| Timeout | `connectTimeout`, `receiveTimeout`, `sendTimeout` cấu hình tập trung trong `ApiConfig`. | **PASS** |
| Không tự retry thao tác ghi | `RetryPolicyInterceptor` CHỈ retry `GET` khi gặp lỗi mạng / `429` / `5xx` (trừ `501`); **tuyệt đối không retry `POST/PUT/PATCH/DELETE`**. | **PASS** |
| Mutation Timeout Recovery | `TimeoutFailure(isMutation: true)` hiển thị hướng dẫn tải lại để kiểm chứng trước khi gửi lại (chống ghi trùng thanh toán/bàn giao/đơn nghỉ). | **PASS** |
| Request Cancellation | Mọi `GET` nhận `Cancellation`, liên kết `Dio CancelToken`; `ApiClient.cancelAll()` hủy toàn bộ request đang chạy ngay khi đăng xuất hoặc thu hồi phiên. | **PASS** |
| Redirect Protection | `Dio(BaseOptions(followRedirects: false))` + `AuthInterceptor` kiểm tra đúng `host/scheme/port` của `apiUri` trước khi gắn Bearer JWT. | **PASS** |
| Duplicate Submit Protection | `droppable()` trên BLoC + khóa nút bấm (`loading: true`) trên mọi biểu mẫu và hành động xác nhận. | **PASS** |

---

## 2. Xử lý các mã lỗi đặc thù của nhánh `Khoa`

| Mã lỗi / HTTP | Xử lý trong Flutter | Kiểm chứng |
|---|---|---|
| `401 SCHOOL_CODE_REQUIRED` | Tự động mở ô nhập Mã trường (`requiresSchoolCode = true`), không xóa phiên hay báo sai mật khẩu. | `auth_bloc_test.dart` |
| `401 ACCOUNT_LOCKED` | Hiển thị đúng thông điệp tài khoản bị khóa (`authAccountLocked`). | `login_form.dart` |
| `401 TOKEN_INVALID` / `SESSION_REVOKED` / `USER_INACTIVE` / `AUTH_VERSION_MISMATCH` | `Failure.isSessionInvalidated = true` → single-flight `SessionEvents.notifyExpired` → hủy request, xóa token + cache bộ nhớ → chuyển `/login` kèm lý do. | `api_client_test.dart`, `SEC-03`, `KHOA-03` live |
| `403 TENANT_SUSPENDED` / `TENANT_AUTH_REVOKED` / `TENANT_MISMATCH` / `INVALID_TOKEN_PURPOSE` | Xử lý đồng nhất như thu hồi phiên (`isSessionInvalidated = true`), không để kẹt Splash hay vòng lặp 403. | `tenant_module_gate_test.dart` |
| `403 MODULE_DISABLED_BY_SUPERADMIN` | `ApiClient` kích hoạt `SessionEvents.notifyModuleGateDesync()` (throttle 5 giây, khớp `axiosConfig.js:81-99`) → `AuthBloc` tự gọi `GET /auth/me` cập nhật `tenant.enabledModules` + `TenantModuleGate` ẩn/khóa UI ngay. | `privacy_mask_and_khoa_sync_test.dart` |
| `403 BOT_DETECTED` | Ánh xạ rõ trên `LoginForm`. | `login_form.dart` |
| `409 Conflict` | Phân biệt `409` vắng mặt trên đón trả trẻ (mở hộp thoại `forceAbsentHandover`) vs `409` xung đột đồng thời (tự tải lại dữ liệu mới nhất + báo người dùng). | `TCH-04`, `TCH-05` live |
| `410 Gone` | Ánh xạ `ModuleUnavailableFailure(code: 'GONE')` cho các route đã khai tử (vd `/hr/recruitment`). | `privacy_mask_and_khoa_sync_test.dart` |
| `429 Rate Limited` | Đọc header `Retry-After` sang `RateLimitedFailure(retryAfter:)`. | `failure_mapper_test.dart` |
| `503 MAINTENANCE_MODE` | Hiển thị rõ tại `LoginForm` VÀ hiện `_MaintenanceOverlayBanner` toàn cục trong `SchoolApp` kèm nút `Thử lại` (`/auth/me`) và nút đóng tạm. | `privacy_mask_and_khoa_sync_test.dart` |

---

## 3. Đồng bộ dữ liệu liên vai trò & Edge Cases đã kiểm chứng

- **Đổi học sinh / Đổi lớp / Đổi tài khoản:** Hủy request cũ qua `Cancellation`; xóa sạch form cập nhật hồ sơ (`P1-11`); xóa sạch cache bộ nhớ (`SessionEvents.clearSessionCaches()`) khi logout/đổi tài khoản.
- **Giáo viên ↔ Phụ huynh ↔ Web:**
  - Giáo viên điểm danh (`POST /attendance/bulk` / `PUT /attendance/:id`) → phụ huynh đọc đúng trạng thái.
  - Phụ huynh gửi đơn nghỉ (`POST /attendance/leave-requests`) → giáo viên xem (bị chặn duyệt `403`) → nhà trường duyệt → phụ huynh thấy `approved`.
  - Giáo viên lưu sổ chăm sóc (`PUT /class-communication/care-reports`, sau khi vá lỗi MongoDB) → phụ huynh 1 thấy lưu ý riêng con mình, phụ huynh 2 cùng lớp tuyệt đối không thấy.
  - Giáo viên tìm học sinh (`GET /pickups/students-search?search=`) → gửi OTP (`POST /pickups/pickup-otp`) → phụ huynh nhận OTP trong `/notifications` → giáo viên xác minh (`POST /pickups/pickup-otp/:id/verify`) → bàn giao (`PATCH /pickups/:id/confirm`) → hoàn tác (`POST /pickups/:id/undo-handover`) đồng bộ nguyên tử.
  - Không bao giờ biến lỗi API thành danh sách rỗng hay báo thành công giả khi server chưa xác nhận.
