---
name: flutter-security-audit
description: >-
  Use when auditing security, privacy, authentication, session expiry, multi-tenant RBAC,
  network/TLS transport, child-pickup safety, PII masking, or release signing configuration
  in mobile/ and CI workflows.
---

# Quy trình Kiểm toán Bảo mật & Quyền riêng tư (School Mobile)

Quy trình kiểm toán lặp lại được theo OWASP MASVS và các bất biến an toàn trẻ em của Hoa Nắng School. Tham chiếu đầy đủ tại `docs/engineering/SECURITY_GUIDELINES.md` (`mobile/docs/engineering/SECURITY_GUIDELINES.md` ở monorepo).

## Các bước thực hiện

1. **Quét tĩnh tự động**
   ```bash
   cd mobile
   dart run tools/check_architecture.dart
   flutter analyze --fatal-infos --fatal-warnings
   ```
   Xác nhận 0 phát hiện: `PRINT`, `DEBUG_PRINT`, `SECURITY_TLS_BYPASS`, `SECURITY_HARDCODED_LAN`, `SECURITY_SECRET_LITERAL`, `EMPTY_CATCH`, `LINT_IGNORE`, `UI_TO_DATA`.

2. **Kiểm tra Xác thực, Phiên & Lưu trữ**
   - Token chỉ lưu trong `TokenStorage` (`FlutterSecureStorage`), không ghi vào `SharedPreferences`, SQLite hay tệp thường.
   - `401` và `403` (`TENANT_SUSPENDED`, `TENANT_AUTH_REVOKED`, `TENANT_MISMATCH`, `INVALID_TOKEN_PURPOSE`) kích hoạt single-flight `SessionEvents.notifyExpired`, `cancelAll()`, xóa cache phiên và xóa token.
   - Đăng xuất luôn dọn sạch token/cache dù `POST /auth/logout` lỗi mạng; `SessionScope` dùng `ValueKey('${tenant.id}:${user.id}')`.

3. **Kiểm tra Phân quyền & Cô lập phạm vi**
   - `admin` / `superadmin` bị chặn ở `UserRole.unsupported`.
   - `resolveRedirect` chặn truy cập chéo giữa 7 vai trò; `resolveNotificationLink` chỉ cho phép allowlist nội bộ.
   - Không có nút trái quyền (Teacher không duyệt đơn nghỉ học sinh; Parent không có nút thanh toán).

4. **Kiểm tra Dữ liệu trẻ em, PII & Nghiệp vụ nhạy cảm**
   - Dữ liệu nhạy cảm (hồ sơ trẻ, sức khỏe, điểm danh, đón trả, học phí, lương, CCCD/STK) giữ memory-only.
   - Trường nhạy cảm che mặc định qua `PrivacyMask` (`***`) + `_PrivacyShieldOverlay`.
   - Đón trả trẻ bắt buộc xác nhận đối chiếu danh tính ở cả UI và BLoC; hoàn tác bắt buộc lý do; không optimistic update.

5. **Kiểm tra Mạng, TLS, Cấu hình nền tảng & SDK**
   - `AppConfig.parse` ép `https://` cho `staging`/`prod`.
   - `ApiClient`: `followRedirects: false`, chỉ gửi `Authorization: Bearer` khi đúng `scheme + host + port` của `API_BASE_URL`, không retry `POST/PUT/PATCH/DELETE`.
   - `android/app/src/main/AndroidManifest.xml`: `usesCleartextTraffic="false"`, `allowBackup="false"`.
   - `ios/Runner/Info.plist`: `NSAllowsArbitraryLoads: false`.
   - Kiểm tra release workflow `.github/workflows/mobile-release.yml` fail-closed khi thiếu keystore thật.
   - Đối chiếu trạng thái cảnh báo **GHSA-frr6-h895-5pxp** (chứng chỉ trung gian eMudhra, vá từ Flutter `3.47.8` / Dart `3.13.7` cho Android/Windows/Linux).

6. **Chạy nhóm kiểm thử bảo mật cốt lõi**
   ```bash
   cd mobile && flutter test \
     test/core/network/api_client_test.dart \
     test/core/network/retry_policy_test.dart \
     test/core/platform/native_privacy_shield_test.dart \
     test/app/route_guard_test.dart \
     test/features/notifications/domain/resolve_notification_link_test.dart \
     -r expanded
   ```

## Tiêu chí hoàn thành

- 0 vi phạm nghiêm trọng/cao trên cổng tĩnh và toàn bộ bộ test bảo mật PASS.
- Mọi rủi ro tồn đọng (như nâng cấp SDK vá GHSA-frr6-h895-5pxp) được ghi rõ trạng thái, mức ảnh hưởng và hành động khuyến nghị.
