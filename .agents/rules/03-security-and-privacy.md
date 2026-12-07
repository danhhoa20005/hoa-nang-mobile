---
trigger: model_decision
description: "Quy chuẩn bảo mật, quyền riêng tư trẻ em, cô lập multi-tenant, mạng TLS và bảo vệ dữ liệu nhạy cảm. Nạp khi sửa xác thực, phân quyền, mạng, lưu trữ, đón trả trẻ, tài chính, y tế hoặc CI/release."
---

# Quy chuẩn Bảo mật & Quyền riêng tư (School Mobile & Monorepo)

> **Phạm vi:** Xác thực, quản lý phiên, RBAC, mạng (`ApiClient`), lưu trữ cục bộ, đón trả trẻ, điểm danh, y tế, tài chính, lương, CI/CD và phát hành. Tham chiếu đầy đủ tại `docs/engineering/SECURITY_GUIDELINES.md` (hoặc `mobile/docs/engineering/SECURITY_GUIDELINES.md` trong monorepo).

## 1. Xác thực, Phiên & Phân quyền (Bất biến)

- **Lưu trữ Token:** Chỉ lưu JWT trong `TokenStorage` (`FlutterSecureStorage` — Android Keystore / iOS Keychain `first_unlock_this_device`). Tuyệt đối không lưu mật khẩu hay token vào `SharedPreferences`, SQLite, file thường hoặc log.
- **Thu hồi phiên tức thì:** Mọi phản hồi `401` hoặc `403` mang mã `TENANT_SUSPENDED`, `TENANT_AUTH_REVOKED`, `TENANT_MISMATCH`, `INVALID_TOKEN_PURPOSE` phải kích hoạt single-flight `SessionEvents.notifyExpired`, hủy toàn bộ request đang chạy (`ApiClient.cancelAll()`), xóa cache phiên, xóa token và đưa về `/login`.
- **Vai trò & Multi-Tenant từ máy chủ:** Không tạo công tắc đổi vai trò phía client; giữ `admin`/`superadmin` ở `UserRole.unsupported` trên mobile. Mọi route phải qua `resolveRedirect` chặn trái vai trò; mọi đường dẫn từ thông báo phải đi qua allowlist `resolveNotificationLink`. Backend là nguồn xác minh cuối cho `tenantId` và RBAC.
- **Cô lập tài khoản khi đăng xuất/đăng nhập lại:** `SessionScope` gắn `ValueKey('${tenant.id}:${user.id}')` để hủy triệt để BLoC ngữ cảnh cũ.

## 2. An toàn dữ liệu trẻ em & Nghiệp vụ nhạy cảm

- **Memory-only cho dữ liệu nhạy cảm:** Không lưu xuống đĩa hồ sơ trẻ em, y tế/dị ứng, điểm danh, đón trả, tin nhắn, học phí, phiếu lương, CCCD/BHXH/MST/STK ngân hàng.
- **Che mặc định (`PrivacyMask` + `_PrivacyShieldOverlay`):** SĐT, email, lương, CCCD, BHXH, MST, BHYT, STK ngân hàng mặc định hiển thị dạng che `***`, chỉ mở tạm thời tại cục bộ khi người dùng bấm nút mắt (tự ẩn lại khi rời nền/hết thời gian).
- **Không Optimistic Update cho thao tác rủi ro cao:** Đón trả trẻ, điểm danh, xác nhận suất ăn, duyệt đơn, giao dịch tài chính chỉ cập nhật trạng thái thành công sau khi server xác nhận. Bàn giao trẻ bắt buộc xác nhận đối chiếu danh tính ở cả UI lẫn BLoC; hoàn tác bàn giao bắt buộc có lý do.
- **Cấm rò rỉ trong log:** Cấm `print()`, `debugPrint()`, log token/mật khẩu/PII/nội dung tin nhắn. `RedactedLogInterceptor` chỉ ghi method, path đã che ID, mã trạng thái, độ trễ (tắt ở release).

## 3. An toàn mạng & Truyền tải

- **HTTPS bắt buộc** cho `staging` và `prod` (`AppConfig.parse` fail-closed nếu không phải `https://`). Android `main/AndroidManifest.xml` giữ `usesCleartextTraffic="false"` và `allowBackup="false"`; iOS giữ `NSAllowsArbitraryLoads: false`.
- **Cấm bypass TLS:** Tuyệt đối không dùng `badCertificateCallback` hoặc bỏ qua xác thực chứng chỉ.
- **Chống rò Token qua Redirect:** Giữ `followRedirects: false`; `AuthInterceptor` chỉ gắn header `Authorization: Bearer` khi trùng chính xác `scheme + host + port` của `API_BASE_URL`.
- **Không retry mutation:** Chỉ retry `GET` an toàn (5xx ≠ 501, 429, lỗi mạng) có backoff/jitter; cấm tuyệt đối retry `POST`, `PUT`, `PATCH`, `DELETE`.
- **Cảnh báo bảo mật SDK (GHSA-frr6-h895-5pxp):** Dự án hiện ở Flutter `3.44.4` / Dart `3.12.2`, trước bản vá thu hồi chứng chỉ trung gian eMudhra trong Flutter `3.47.8` / Dart `3.13.7` (ảnh hưởng TLS Android/Windows/Linux). Đã ghi nhận kế hoạch nâng cấp SDK trong `SECURITY_GUIDELINES.md` — không tự ý nâng SDK ngoài phạm vi tác vụ nhưng bắt buộc đưa vào hạng mục ưu tiên phát hành production.

## 4. An toàn công cụ, Dependency & Bí mật

- Không commit `.env`, `*.jks`, `*.keystore`, `*.p12`, `keystore.properties`, JWT hoặc khóa API.
- Không chạy mù quáng script cài đặt từ repository bên ngoài (`curl | sh`, `install.sh`) khi chưa kiểm tra mã nguồn và giấy phép.
- *Kiểm chứng tự động:* `dart run tools/check_architecture.dart` (`PRINT`, `DEBUG_PRINT`, `SECURITY_TLS_BYPASS`, `SECURITY_HARDCODED_LAN`, `SECURITY_SECRET_LITERAL`) + `.githooks/pre-commit` secret/conflict guard + `test/core/network/api_client_test.dart` + `test/app/route_guard_test.dart`.
