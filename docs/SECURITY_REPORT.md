# Security Report — School Mobile

Ngày đánh giá: 30/11/2026 · Đối chiếu OWASP MASVS & yêu cầu dự án.

## 1. Xác thực & quản lý phiên

- **Lưu trữ JWT**: `FlutterSecureStorage` (Android Keystore / iOS Keychain với `KeychainAccessibility.first_unlock_this_device`, không đồng bộ iCloud). Không lưu mật khẩu người dùng ở bất kỳ nơi nào.
- **Không tự đăng ký / không giả lập quên mật khẩu / không tự tạo refresh token**: Đúng hợp đồng backend hiện tại.
- **Đổi mật khẩu**: Tăng `authVersion` phía backend ⇒ `ChangePasswordPage` phát `AuthPasswordChanged` để xóa phiên cục bộ và yêu cầu đăng nhập lại.
- **Hết phiên (401)**: Single-flight qua `SessionEvents.notifyExpired`; hủy toàn bộ request đang chạy (`ApiClient.cancelAll()`), xóa cache phiên, xóa token, chuyển về `/login` với ngữ cảnh rõ ràng. Không nhầm `SCHOOL_CODE_REQUIRED` (401 khi login) với hết phiên.
- **Đăng xuất**: Gọi `POST /auth/logout` best-effort rồi **luôn** xóa token, hủy request, xóa cache; `SessionScope` gắn `ValueKey('${tenant.id}:${user.id}')` nên đăng nhập tài khoản khác hủy hoàn toàn BLoC ngữ cảnh cũ.

## 2. Phân quyền & cô lập phạm vi

- **Vai trò từ server**: Không có nút/cơ chế đổi vai trò trên UI; vai trò ngoài `parent`/`teacher` bị chuyển tới `/unsupported`.
- **Route guard & deep link**: `resolveRedirect` chặn `/parent/*` ↔ `/teacher/*` và đường dẫn lạ (`test/app/route_guard_test.dart`).
- **Notification link allowlist**: `resolveNotificationLink` chỉ ánh xạ các đường dẫn nội bộ an toàn theo vai trò, chặn URL web/scheme lạ (`test/features/notifications/domain/resolve_notification_link_test.dart`).
- **Backend là nguồn xác minh cuối**: Đã chạy kiểm chứng live (`live_api_contract_test.dart` & `probe_write.py`):
  - Parent gọi `GET /classrooms`, `POST /attendance/bulk`, `POST /finance/payment` → **403**.
  - Teacher gọi `PATCH /attendance/leave-requests/:id/review` → **403**.
  - Teacher2 đọc roster lớp không phụ trách → **403**.
  - Tenant B đọc học sinh/điểm danh/học phí Tenant A → **404**.
  - Care report lớp: backend lọc `studentNotes` chỉ còn con liên kết của phụ huynh.
- **Không có nút thao tác trái quyền**: Không nút thanh toán ở `tuition`/`parent_home`; không nút duyệt đơn nghỉ ở `teacher/leave-requests`; không QR/OTP ở `pickups` (loại bỏ `pickupQrPayload`/`pickupCode` ngay ở tầng mapper).

## 3. Bảo mật mạng & truyền tải

- **HTTPS bắt buộc cho staging/production** (`AppConfig.parse` ném `AppConfigException` nếu không phải `https`, được kiểm thử trong `core_utils_test.dart`).
- **Android**: `android:usesCleartextTraffic="false"` và `android:allowBackup="false"` trong `main/AndroidManifest.xml`; chỉ `debug/AndroidManifest.xml` bật cleartext cho mạng LAN phát triển.
- **iOS**: `NSAllowsArbitraryLoads: false`, chỉ bật `NSAllowsLocalNetworking: true`.
- **Chứng chỉ SSL**: Không có `badCertificateCallback` hay bypass TLS.
- **Chống rò token khi redirect/host lạ**: `followRedirects: false`; `AuthInterceptor` chỉ gắn `Authorization: Bearer` khi đúng `scheme + host + port` của `API_BASE_URL` (`api_client_test.dart`).
- **Chống ghi trùng**: `RetryPolicyInterceptor` chỉ retry `GET`, TUYỆT ĐỐI không retry `POST/PUT/PATCH/DELETE` (`failure_mapper_test.dart`).

## 4. Dữ liệu nhạy cảm & quyền riêng tư

- **Memory-only**: Không lưu hồ sơ trẻ em, sức khỏe, điểm danh, tin nhắn, học phí, phiếu lương xuống SQLite/SharedPreferences/tệp đĩa.
- **Không log PII/token**: `RedactedLogInterceptor` chỉ ghi method, path đã ẩn ObjectId (`:id`), HTTP status và độ trễ (tắt ở production); `ChangePasswordEvent.toString()` ẩn mật khẩu; `check_file_length.sh` xác nhận 0 lệnh `print()` trong `lib/`.
- **An toàn trẻ em (Đón trả)**: Bàn giao yêu cầu tích xác nhận đã đối chiếu danh tính ở cả UI lẫn BLoC (`PICKUP_IDENTITY_REQUIRED`), không optimistic update, hoàn tác bắt buộc lý do.

## 5. Kết quả kiểm tra tự động (0 phát hiện nghiêm trọng)

- Quét tĩnh toàn bộ 391 file `lib/`: 0 Cubit, 0 `print()`, 0 hardcoded IP LAN (`192.168.*`), 0 `badCertificateCallback`, 0 vi phạm chiều import giữa `domain`/`data`/`presentation`, 0 `pickupQrPayload`/`pickupCode` ngoài comment bảo mật.
- Phát hiện đã xử lý ở backend: `PUT /class-communication/care-reports` 500 trên nhánh riêng `fix/class-care-report-upsert` (`c53182e`).
- Phát hiện mức thấp đã ghi nhận (chưa sửa backend vì ngoài phạm vi): `GET /attendance/leave-requests` cho phụ huynh lọc theo `requesterId` thay vì đối chiếu thêm `parentInfo.studentIds` hiện tại (`KNOWN_ISSUES.md`).
