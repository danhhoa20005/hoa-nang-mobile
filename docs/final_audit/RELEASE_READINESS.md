# Báo Cáo Sẵn Sàng Phát Hành (RELEASE_READINESS)

- **Ngày đánh giá:** 30/11/2026
- **Phiên bản nhánh:** `feature/khoa-mobile-complete`
- **Kết luận phát hành:** **SẴN SÀNG PHÁT HÀNH NỘI BỘ / STAGING & TIỀN PRODUCTION** (sau khi hoàn tất 3 bước hạ tầng ngoài repo bên dưới).

---

## 1. Lệnh Build Chuẩn Production

### Android (Google Play App Bundle / APK Split)
Cấu hình khóa ký release tại `mobile/android/key.properties` (không commit vào Git) hoặc biến môi trường CI (`KEYSTORE_PATH`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`):

```bash
cd mobile
flutter build appbundle --release \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
```

Hoặc APK theo từng kiến trúc CPU:
```bash
flutter build apk --release --split-per-abi \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
```

### iOS (App Store / TestFlight)
Mở `mobile/ios/Runner.xcworkspace` trên Xcode để gắn Development Team + Provisioning Profile cho Bundle ID `vn.hoanang.school.schoolMobile`, sau đó chạy:

```bash
cd mobile
flutter build ipa --release \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
```

---

## 2. Danh Sách Việc Bắt Buộc Trước Khi Đưa Lên Store / Production

| # | Hạng mục | Chủ sở hữu | Trạng thái hiện tại |
|---:|---|---|---|
| 1 | **Đưa bản vá P0 `classroomCommunicationController.js:132` lên nhánh `Khoa` & Production** | Backend Team | Đã sửa và kiểm chứng (`2754b1a`, Jest 23/23 + live `TCH-03`). Cần tạo PR merge vào `Khoa` và deploy backend trước khi giáo viên dùng Sổ chăm sóc ở chế độ SaaS. |
| 2 | **Cập nhật máy chủ Dev LAN `192.168.1.150:5001` lên commit `74ca36e` (+ bản vá P0)** | DevOps / Backend | Hiện LAN chạy `011f72c` (thiếu `0d45b0d` và `74ca36e`). Cần redeploy để QA kiểm thử thêm trên mạng LAN nội bộ. |
| 3 | **Cấu hình khóa ký Android Release Keystore & Chứng chỉ Apple Developer** | Release Manager | `build.gradle.kts` đã đọc sẵn `android/key.properties` hoặc CI env; `Info.plist` khóa ATS HTTPS (`NSAllowsArbitraryLoads = false`). Cần cung cấp keystore/cert thật khi ký bản lên Google Play / App Store. |
| 4 | **Chạy 1 lượt smoke test trên máy Android & iOS vật lý nối staging HTTPS** | QA Team | Kiểm chứng thêm khung hình AOT thực tế, bàn phím tiếng Việt (Telex/VNI) và chuyển đổi mạng Wi-Fi ↔ 4G/5G. |

---

## 3. Kiểm Tra Bảo Mật Release Đã Khóa Sẵn Trong Mã Nguồn

- `kReleaseMode` tự động ép `APP_ENV=prod` và từ chối mọi `API_BASE_URL` không dùng `https://` (`AppConfig`).
- `RedactedLogInterceptor` tắt hoàn toàn trong bản release (`0` HTTP log, `0` `print()`).
- Android release bật `isMinifyEnabled = true`, `isShrinkResources = true` (R8), `allowBackup = false`, `backup_rules.xml`, `data_extraction_rules.xml`, và `network_security_config.xml` cấm cleartext HTTP.
- iOS `Info.plist` tắt `NSAllowsArbitraryLoads`, chỉ khai báo quyền tối thiểu, hỗ trợ đầy đủ tiếng Việt (`vi`) và tiếng Anh (`en`).
- Toàn bộ thông tin nhạy cảm (lương, SĐT, email, CCCD/BHXH/MST/BHYT/STK) che mặc định (`***`) và có `_PrivacyShieldOverlay` khi thu nhỏ ứng dụng.
