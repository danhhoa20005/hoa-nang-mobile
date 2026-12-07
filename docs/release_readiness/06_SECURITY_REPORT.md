# 06. BÁO CÁO BẢO MẬT (OWASP MASVS v2 & SUPPLY CHAIN)

**Dự án:** Hoa Nắng School — Mobile App (`school_mobile` `0.2.0+2`)  
**Ngày kiểm định:** `2026-12-07`  
**Baseline Commit:** Monorepo `492a50a6e8fee6a44d15f98351cc552d69f4609b` (+ working tree `v0.2.0+2`) · Standalone `hoa-nang-mobile` (`main`) `12c098c26b1bc560fdc0296401283c5d9eda237e`  
**Toolchain:** Flutter `3.44.4` (stable), Dart `3.12.2`, Android `compileSdk=36` / `targetSdk=36` / `minSdk=24`, Xcode `26.6` / iOS SDK `26.5` (`IPHONEOS_DEPLOYMENT_TARGET=15.0`)  
**Trạng thái tổng thể:** `MOBILE_CONTROLS_VERIFIED` · `STAGING_PENTEST_AND_DEVICE_CHECKS_BLOCKED_EXTERNAL`

> [!IMPORTANT]
> Báo cáo này đối chiếu kiểm soát thực tế đã triển khai và kiểm chứng trong mã nguồn mobile theo chuẩn **OWASP MASVS v2**. Các hạng mục cần backend staging đang chạy, tài khoản store, hoặc thiết bị vật lý (kiểm thử BOLA/IDOR liên tenant, kiểm thử Recents/screenshot trên máy thật, Archive Privacy Report đã ký) được tách riêng ở §3 và đánh dấu trung thực là `NOT_RUN / BLOCKED_EXTERNAL` — **không suy đoán đạt**.

---

## 1. Tóm tắt điều hành

Ứng dụng xử lý dữ liệu có độ nhạy cảm cao của trẻ mầm non (điểm danh, người đón trẻ, dị ứng, dinh dưỡng, cân nặng/chiều cao, nhật ký sinh hoạt) và dữ liệu vận hành nội bộ trường học (học phí, thu chi, bảng lương, nhân sự) trên mô hình **multi-tenant** với **7 vai trò** (`parent`, `teacher`, `principal`, `accountant`, `chef`, `hr`, `guard` kèm phân loại nhân viên hỗ trợ).

Các nguyên tắc bất biến được duy trì ở mức kiến trúc:
1. **Không lưu dữ liệu trẻ em, sức khỏe, tài chính, lương xuống đĩa cục bộ** (chỉ giữ JWT phiên trong Keychain/Keystore và cài đặt UI không nhạy cảm trong `SharedPreferences`).
2. **Fail-closed toàn diện:** release build bắt buộc HTTPS, bắt buộc keystore ký thật (`SECURITY (HN-005)`), chặn tenant trạng thái `terminated`/`suspended`/`locked`/`inactive`/`disabled`, và thu hồi bộ nhớ đệm token tức thời khi logout/clear.
3. **Không tự retry mutation** và ghim `Idempotency-Key` theo vòng đời modal cho các thao tác tài chính/chuyển lớp trọng yếu.
4. **Chống rò rỉ log/PII tự động:** mọi lỗi toàn cục và log HTTP đi qua `RedactedLogger`, đồng thời bị chặn tĩnh ở cổng CI qua quy tắc `RAW_DEV_LOG`, `PRINT`, `DEBUG_PRINT`, `SECURITY_TLS_BYPASS`, `SECURITY_LAN_IP`, `SECURITY_SECRET`.

---

## 2. Đánh giá chi tiết theo OWASP MASVS v2

### 2.1. MASVS-STORAGE — Lưu trữ cục bộ & Dọn phiên

| Kiểm soát | Triển khai thực tế & Vị trí mã nguồn | Trạng thái kiểm chứng |
|---|---|---|
| Lưu JWT trong vùng an toàn OS | `SecureTokenStorage` (`lib/core/storage/token_storage.dart`) dùng `flutter_secure_storage` (`^11.2.0`), iOS đặt `KeychainAccessibility.first_unlock_this_device` (không đồng bộ qua iCloud Keychain). | **VERIFIED** (Code + Unit test) |
| Chống race-condition hồi sinh token khi logout | `SecureTokenStorage` tuần tự hóa mọi `readToken` / `writeToken` / `clear` qua hàng đợi `_tail` + bộ đếm `_generation` + cờ `_revokedInSession`; `clear()` xóa cache đồng bộ ngay lập tức (fail-closed kể cả khi Keychain/Keystore ném `PlatformException`). | **VERIFIED** (Code + Unit test) |
| Tách biệt cài đặt không nhạy cảm | `SharedPreferencesStorage` (`lib/core/storage/preferences_storage.dart`) chỉ lưu `12` khóa UI/thông báo/phiên bản không nhạy cảm (`themeMode`, `locale`, `haptics`, `pushNotifications`, `chatPush`, `schoolPush`, `pushBannerDismissed`, `lastSchoolCode`, `onboardingSeen`, `updateLastCheckMs`, `updateSkippedVersion`, `installedReleaseVersion`). Không lưu mật khẩu, token, nháp tin nhắn hay hồ sơ trẻ (`ChatDraftMemory` chỉ giữ trong RAM và xóa khi logout/đổi tài khoản). | **VERIFIED** (Code + Unit test) |
| Vô hiệu hóa sao lưu tự động Android | `AndroidManifest.xml` đặt `android:allowBackup="false"`, `android:fullBackupContent="@xml/backup_rules"` và `android:dataExtractionRules="@xml/data_extraction_rules"` (loại trừ toàn bộ `root`, `file`, `database`, `sharedpref`, `external` cho cả cloud-backup và device-transfer). | **VERIFIED** (Manifest + XML + `aapt2`) |
| Xóa sạch bộ nhớ ảnh RAM, thông báo khay & `pendingRoute` khi đổi phiên/đăng xuất | `SchoolApp` (`lib/app/app.dart`) gọi `PaintingBinding.instance.imageCache..clear()..clearLiveImages()`, `ChatDraftMemory.clearAll()`, `SystemNotificationService.cancelAll()` và chặn phát lại `pendingRoute` cũ giữa hai tài khoản (`A2-P0-01`). | **VERIFIED** (`a2_p0_security_and_mutation_safety_test.dart`) |

### 2.2. MASVS-CRYPTO — Mật mã & Export Compliance

| Kiểm soát | Triển khai thực tế & Vị trí mã nguồn | Trạng thái kiểm chứng |
|---|---|---|
| Không tự viết thuật toán mật mã tùy chỉnh | Mã hóa khóa lưu trữ do OS Keychain / Android Keystore (Tink giữ rule R8 trong `android/app/proguard-rules.pro`) và TLS hệ thống đảm nhiệm. | **VERIFIED** |
| Sinh khóa chống trùng giao dịch | `generateIdempotencyKey` (`lib/core/utils/idempotency.dart`) sinh khóa UUID ngẫu nhiên an toàn, được ghim cố định theo phiên modal. | **VERIFIED** (`idempotency_pinning_test.dart`) |
| Khai báo Apple Export Compliance | `ios/Runner/Info.plist` khai báo `ITSAppUsesNonExemptEncryption = false` (chỉ sử dụng mã hóa chuẩn HTTPS/TLS của iOS). | **VERIFIED** (`plutil -lint` PASS; xác nhận lại khi submit ASC) |

### 2.3. MASVS-AUTH — Phiên đăng nhập, Phân quyền & Cách ly Multi-Tenant

| Kiểm soát | Triển khai thực tế & Vị trí mã nguồn | Trạng thái kiểm chứng |
|---|---|---|
| Chặn tenant không hoạt động (fail-closed) | `AuthMapper.session` (`lib/features/auth/data/mappers/auth_mapper.dart`) từ chối phiên với `ForbiddenFailure(code: 'TENANT_SUSPENDED')` nếu `tenant.status` thuộc `{terminated, suspended, locked, inactive, disabled}` (không phân biệt hoa/thường). | **VERIFIED** (`auth_mapper_contract_test.dart`) |
| Cách ly trạng thái giữa các phiên / tenant | `SessionScope` (`lib/app/shell/session_scope.dart`) khởi tạo lại toàn bộ BLoC theo phiên (`ChildSelectorBloc`, `ClassSelectorBloc`, `UnreadBadgesBloc`) khi đổi người dùng/tenant, chặn rò badge hay dữ liệu trẻ cũ. | **VERIFIED** (`role_nav_registry_and_badges_test.dart`) |
| Hủy request phiên cũ & chống 401 trễ | `ApiClient.cancelAll()` (`lib/core/network/api_client.dart`) hủy toàn bộ `CancelToken` đang bay và tăng `_sessionGeneration`; phản hồi đến sau từ thế hệ cũ bị hủy (`CancelledFailure`) và không thể kích hoạt `onUnauthorized`/`onModuleGateDesync`. | **VERIFIED** (Code + Unit test) |
| Kiểm tra lại phiên khi quay lại foreground | `SchoolApp._onAppResumed()` (`lib/app/app.dart`) kích hoạt `AuthSessionRevalidated` (tiết lưu 30 giây) để cập nhật `enabledModules` và thu hồi phiên nếu admin vừa khóa. | **VERIFIED** (Code review) |
| Phân quyền tập trung 7 vai trò + phân hệ + subtype | `RoleNavRegistry` (`lib/app/navigation/role_nav_registry.dart`) + `RouteGuard` (`lib/app/router/route_guard.dart`): ẩn tab tắt theo `enabledModules`, deep link trái quyền/phân hệ chuyển về `Menu` hoặc `moduleUnavailable`; HR tab/route yêu cầu bắt buộc module `hr`; nhân viên hỗ trợ (`nurse`, v.v.) không thể truy cập lối tắt/route an ninh cổng của bảo vệ. | **VERIFIED** (`role_nav_registry_and_badges_test.dart`, `route_guard_test.dart`) |
| Kiểm thử API BOLA/IDOR liên tenant trên staging | Cần kiểm thử âm tính `403`/`404` giữa Tenant A và Tenant B, đổi `studentId`/`classroomId`/`invoiceId` trái quyền trên server đang chạy (`HN-010`). | **BLOCKED_EXTERNAL** (Chưa có tenant staging/demo công khai `HN-013`) |

### 2.4. MASVS-NETWORK — Bảo mật truyền tải & Chống rò rỉ Token

| Kiểm soát | Triển khai thực tế & Vị trí mã nguồn | Trạng thái kiểm chứng |
|---|---|---|
| Bắt buộc HTTPS trên staging & production | `AppConfig.parse` (`lib/app/config/app_config.dart`) ép `kReleaseMode` tối thiểu sang `production` và ném `AppConfigException` nếu `API_BASE_URL` không phải `https://`; các URL pháp lý (`PRIVACY_POLICY_URL`, `TERMS_URL`, `SUPPORT_URL`, `ACCOUNT_DELETION_URL`) cũng chỉ chấp nhận `https://`. | **VERIFIED** (Unit test + Code) |
| Chặn cleartext cấp hệ điều hành | Android: `usesCleartextTraffic="false"` + `android/app/src/main/res/xml/network_security_config.xml` (`cleartextTrafficPermitted="false"`, chỉ tin cậy CA hệ thống `src="system"`). iOS: `NSAllowsArbitraryLoads = false` trong `Info.plist`. | **VERIFIED** (Manifest + XML + `plutil -lint`) |
| Phạm vi gửi `Authorization: Bearer` nghiêm ngặt | `AuthInterceptor` (`lib/core/network/auth_interceptor.dart`) chỉ gắn header `Authorization` khi `target.scheme`, `target.host` và `target.port` trùng khớp 100% với `apiUri`; chủ động xóa header nếu gọi tới origin khác. | **VERIFIED** (Code + Unit test) |
| Chặn vô hiệu hóa TLS và IP LAN cứng | `tools/check_architecture.dart` kiểm tra tĩnh 100% file trong `lib/`, chặn `badCertificateCallback` (`SECURITY_TLS_BYPASS`), chuỗi HTTP trỏ tới dải địa chỉ IP nội bộ RFC 1918 (`SECURITY_LAN_IP`) và JWT literal (`SECURITY_SECRET`). | **VERIFIED** (`0` violations) |

### 2.5. MASVS-PLATFORM — Quyền tối thiểu, Edge-to-Edge & Lá chắn riêng tư Native

| Kiểm soát | Triển khai thực tế & Vị trí mã nguồn | Trạng thái kiểm chứng |
|---|---|---|
| Quyền Android tối thiểu (Least Privilege) & Chặn tự cập nhật ngoài Store (`HN-REL-09`) | Xác minh thực tế bằng `aapt2 dump badging` trên APK: chỉ gồm `INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `VIBRATE` và `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Không có quyền Camera, Location, Contacts, SMS, Storage rộng, `REQUEST_INSTALL_PACKAGES` hay Biometrics. Cờ `ENABLE_GITHUB_SELF_UPDATE` mặc định `false` trên Store build (`production`/`kReleaseMode`) nên `AppUpdateBloc` không đăng ký và không gọi `api.github.com` (`followRedirects: false` khi bật kênh nội bộ). | **VERIFIED** (`aapt2` + `a2_p0_security_and_mutation_safety_test.dart`) |
| Bảo vệ OTP & PII trên thông báo hệ điều hành | `UnreadBadgesBloc._processSchoolAlerts` lọc `RedactedLogger.redact` cho cả `title` và `message`, tự động thay thế mọi thông báo chứa OTP 6 số / `[REDACTED_OTP]` bằng chuỗi trung tính ngay cả khi thiếu `metadata.otpChallengeId`; Android đặt `NotificationCompat.VISIBILITY_PRIVATE`, iOS đăng ký `UNNotificationCategory` `HN_SCHOOL_PRIVATE` với `.hiddenPreviewsShowTitle`. | **VERIFIED** (`A2-P0-02`, `push_notification_and_alerts_test.dart`) |
| Android 16 Edge-to-Edge & Predictive Back | `MainActivity.kt` bật `WindowCompat.setDecorFitsSystemWindows(window, false)`; `bootstrap.dart` đặt `SystemUiMode.edgeToEdge` với thanh trạng thái/điều hướng trong suốt; `values-v35/styles.xml` và `values-night-v35/styles.xml` bỏ thuộc tính bar color cũ; `AndroidManifest.xml` bật `android:enableOnBackInvokedCallback="true"`. | **VERIFIED** (`redacted_logger_bootstrap_test.dart` + Build APK) |
| Lá chắn riêng tư Android (`FLAG_SECURE`) | `MainActivity.kt` (`vn.hoanang.school/privacy_shield`) bật/tắt `WindowManager.LayoutParams.FLAG_SECURE` đồng bộ theo trạng thái đăng nhập để ngăn ảnh thu nhỏ Recents và chụp màn hình. | **PARTIAL** (Code/build verified; cần test máy thật `HN-011`) |
| Lá chắn riêng tư iOS (App Switcher Blur Cover) | `AppDelegate.swift` đăng ký `NativePrivacyShieldManager`; `SceneDelegate.swift` chèn lớp phủ `UIVisualEffectView` lên `UIWindow` tại `sceneWillResignActive` và gỡ tại `sceneDidBecomeActive`. `swiftc -typecheck` (Swift 6.3.3) đạt `0` lỗi / `0` cảnh báo. | **PARTIAL** (Code/Swift typecheck/Simulator build verified; cần test iPhone/iPad thật `HN-011`; lưu ý iOS không cam kết chặn tuyệt đối screenshot phần cứng) |
| Tránh nháy lớp che Flutter khi Autofill | `shouldObscureAppForLifecycle` (`lib/app/app.dart`) chỉ bật `_PrivacyShieldOverlay` ở trạng thái `AppLifecycleState.hidden` hoặc `paused` (không bật ở `inactive` tạm thời khi mở hộp thoại Autofill Android). | **VERIFIED** (Code + Unit test; xác minh cảm quan trên máy thật trong `HN-011`) |

### 2.6. MASVS-CODE — Ghi log che PII, Phân tích tĩnh & Chống lộ mã nguồn

| Kiểm soát | Triển khai thực tế & Vị trí mã nguồn | Trạng thái kiểm chứng |
|---|---|---|
| Bộ lọc che PII & bí mật toàn cục | `RedactedLogger` (`lib/core/logging/redacted_logger.dart`) che Bearer/JWT (`[REDACTED_JWT]`), trường bí mật (`password`/`token`/`otp`/`cookie`/`secret`), email (`[REDACTED_EMAIL]`), SĐT Việt Nam (`[REDACTED_PHONE]`), CCCD 12 số (`[REDACTED_ID]`), query nhạy cảm và **tắt hoàn toàn log khi `kReleaseMode == true`**. | **VERIFIED** (`redacted_logger_bootstrap_test.dart`) |
| Tuyến bắt lỗi toàn cục đi qua bộ lọc che | `bootstrap.dart` cài `RedactedLogger.installGlobalErrorHandlers()` (`FlutterError.onError` + `PlatformDispatcher.instance.onError`) và bọc `runZonedGuarded` gọi `RedactedLogger.log`. `guardResult` (`lib/core/result/guard.dart`) cũng đi qua `RedactedLogger.log`. | **VERIFIED** (`redacted_logger_bootstrap_test.dart`) |
| Log mạng không ghi header/body/ObjectId | `RedactedLogInterceptor` (`lib/core/network/redacted_log_interceptor.dart`) chỉ ghi `METHOD path -> status (ms)`, thay 24-hex ObjectId bằng `:id` và chạy qua `RedactedLogger.redact`. Không bao giờ log header, query hay body. | **VERIFIED** (`redacted_logger_bootstrap_test.dart`) |
| Cổng kiến trúc chặn ghi log thô (`RAW_DEV_LOG`) | `tools/check_architecture.dart` cấm `print(`, `debugPrint(`, `developer.log(` (chỉ cho phép duy nhất `lib/core/logging/redacted_logger.dart`), `// ignore:`, `catch {}` rỗng, và `Cubit`. | **VERIFIED** (`0` violations; có test âm tính trong `redacted_logger_bootstrap_test.dart`) |
| R8 Minify & Resource Shrinking | `android/app/build.gradle.kts` bật `isMinifyEnabled = true`, `isShrinkResources = true` kèm `proguard-rules.pro` cho bản `release`. | **VERIFIED** (Release split-per-ABI build PASS) |
| Ký phát hành Android fail-closed | `android/app/build.gradle.kts` ném `GradleException("SECURITY (HN-005)...")` nếu chạy tác vụ release mà thiếu `android/key.properties` hoặc biến môi trường keystore (không tự fallback debug key). Đã kiểm thử thực tế: `flutter build appbundle --release` thoát mã `1`. | **VERIFIED** (Exit code `1` đúng kỳ vọng) |

### 2.7. MASVS-RESILIENCE — An toàn giao dịch & Chống ghi trùng

| Kiểm soát | Triển khai thực tế & Vị trí mã nguồn | Trạng thái kiểm chứng |
|---|---|---|
| Không tự động retry mutation | `RetryPolicyInterceptor.shouldRetry` (`lib/core/network/retry_policy.dart`) chỉ trả `true` với `GET`; tuyệt đối không retry `POST`/`PUT`/`PATCH`/`DELETE`, `401`/`403`, `503 MAINTENANCE_MODE`, `badCertificate`, hoặc request đã hủy; tôn trọng `Retry-After` và deadline tổng. | **VERIFIED** (Code + Unit tests) |
| Ghim `Idempotency-Key` theo phiên modal | Các luồng tài chính/chuyển lớp (`recordPayment`, `payRefundRequest`, `createOperatingExpenseRequest`, Principal/HR `transferStudent`) tạo khóa 1 lần khi mở sheet và giữ nguyên khóa đó nếu người dùng nhấn thử lại sau `TimeoutFailure`. | **VERIFIED** (`idempotency_pinning_test.dart`; xác nhận phía server bị chặn bởi `HN-012`/`HN-013`) |
| Không báo thành công giả (No Optimistic Success) | Hủy/lưu trữ hội thoại (`ConversationsBloc`), thao tác tài chính, đón trả và điểm danh chỉ cập nhật kết quả sau xác nhận server. `ParentHomeMapper.todayAttendance` khớp nghiêm ngặt ngày hôm nay theo UTC+7, không bao giờ lấy bản ghi hôm qua báo "đã có mặt". | **VERIFIED** (`privacy_legal_ux_test.dart`, `parent_home_mapper_safety_test.dart`) |

### 2.8. MASVS-PRIVACY — Quyền riêng tư, Minh bạch dữ liệu & UGC

| Kiểm soát | Triển khai thực tế & Vị trí mã nguồn | Trạng thái kiểm chứng |
|---|---|---|
| Apple Privacy Manifest (`PrivacyInfo.xcprivacy`) | `ios/Runner/PrivacyInfo.xcprivacy` khai báo `NSPrivacyTracking=false`, `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`), và **`10` nhóm dữ liệu** `Linked=true / Tracking=false` (`Name`, `EmailAddress`, `PhoneNumber`, `PhysicalAddress`, `UserID`, `DeviceID`, `Health`, `OtherFinancialInfo`, `OtherUserContent`, `SensitiveInfo`). Đã xác minh đóng gói trong `Runner.app` và qua `plutil -lint`. | **PARTIAL** (File + Simulator bundle verified; cần Archive Privacy Report đã ký ở `HN-006`) |
| Quyền riêng tư & Điều khoản trước/sau đăng nhập | `/privacy` và `/terms` truy cập được trước đăng nhập từ `LoginLegalFooter` (`LoginPage`) và sau đăng nhập từ `Menu`; tách biệt rõ xóa tài khoản người lớn vs hồ sơ trẻ do nhà trường quản lý; kèm miễn trừ y tế trong `TermsPage`. Hiển thị trung thực khi chưa cấu hình URL công khai. | **VERIFIED** ở tầng UI (`privacy_legal_ux_test.dart`); URL công khai & duyệt pháp lý là `BLOCKED_EXTERNAL` (`HN-007`/`HN-008`) |
| An toàn trao đổi Chat (UGC) & Thông báo đẩy FCM có điều kiện (`M1`) | Không tạo nút "Báo cáo/Chặn" giả hay nhãn "Đã kết nối push máy chủ" giả; tắt FCM auto-init & Analytics mặc định (`firebase_messaging_auto_init_enabled=false`, `firebase_analytics_collection_enabled=false`, `FirebaseMessagingAutoInitEnabled=false`); khóa cứng `FCM_ENABLED=false` trên production cho tới khi có `FCM_PROD_APPROVED=true`; dùng duy nhất chế độ FID trong RAM (che log qua `RedactedLogger`, hủy `unregister()` + `cancelAll()` + tăng `sessionGeneration` khi logout/đổi tài khoản); xác thực payload `v=1` + TTL + RBAC. | **VERIFIED** ở tầng Mobile (`fcm_mobile_first_mtest_suite_test.dart` `MTEST-01..27`); Store UGC & Backend Push là `BLOCKED_EXTERNAL` (`HN-009`, `HN-028`) |
| Không tích hợp SDK quảng cáo / theo dõi | Kiểm tra `pubspec.yaml`: chỉ dùng 16 gói chức năng + 2 gói vận chuyển FCM (`firebase_core`, `firebase_messaging`). Không có `firebase_analytics`, `firebase_crashlytics`, AdMob, Facebook SDK hay Firestore/Auth. | **VERIFIED** (`pubspec.yaml` + `MTEST-24` audit) |

### 2.9. Bảo mật Chuỗi cung ứng (Supply Chain & CI/CD — `HN-034`)

| Kiểm soát | Triển khai thực tế | Trạng thái |
|---|---|---|
| Pin GitHub Actions bằng full 40-char commit SHA | Tất cả workflow (`.github/workflows/mobile-quality-gates.yml`, `mobile-asset-pipeline-ci.yml`, `mobile-release.yml`) đã pin `actions/checkout`, `actions/upload-artifact`, `actions/setup-python`, `actions/setup-node`, `actions/setup-java`, `subosito/flutter-action` theo commit SHA đầy đủ. | **VERIFIED** |
| Khóa phiên bản phụ thuộc bắt buộc | CI chạy `flutter pub get --enforce-lockfile`, `pip install -r tools/asset_pipeline/requirements.lock`, `npm ci` (đọc `package-lock.json`). | **VERIFIED** |
| Quyền CI tối thiểu & bảo vệ khóa ký | Tất cả workflow đặt `permissions: contents: read`; `mobile-release.yml` yêu cầu GitHub Environment `production-mobile-release`, giải mã keystore vào `$RUNNER_TEMP` với `chmod 600` và dọn bằng bước `if: always() rm -f`. | **VERIFIED** |
| Giám sát cập nhật phụ thuộc định kỳ | `.github/dependabot.yml` cấu hình cập nhật hàng tuần cho 4 hệ sinh thái: `github-actions`, `pub` (`/mobile`), `pip` và `npm` (`/mobile/tools/asset_pipeline`). | **VERIFIED** |
| Quét bảo mật SVG trong asset pipeline | `tools/asset_pipeline/cli.py validate --all` kiểm tra SHA-256, loại trừ script/external ref độc hại trong SVG (`25/25` PASS). | **VERIFIED** |

---

## 3. Hạng mục Bảo mật còn lại (`NOT_RUN / BLOCKED_EXTERNAL`)

Các kiểm thử sau **chưa được thực thi** do thiếu hạ tầng ngoài phạm vi mã nguồn mobile và **bắt buộc hoàn thành trước khi đổi quyết định phát hành sang `SUBMISSION_READY`**:

| Mã | Hạng mục kiểm thử bảo mật chưa chạy | Lý do chặn | Owner xử lý |
|---|---|---|---|
| `HN-010` | Kiểm thử thâm nhập BOLA/IDOR liên tenant (Tenant A ↔ Tenant B, đổi ID học sinh/hóa đơn/tin nhắn trái vai trò, xác minh `403`/`404` và thu hồi phiên trên server thật) | Chưa có môi trường staging/demo công khai (`HN-013`) | Backend + QA |
| `HN-011` | Kiểm thử thiết bị vật lý: Android Recents/chụp màn hình (`FLAG_SECURE`), iOS App Switcher blur cover, nội dung thông báo màn hình khóa, và luồng Autofill trên Android/iOS thật | Không có thiết bị vật lý Android/iOS kết nối trong phiên kiểm định này (OPPO CPH2001 đã ngắt kết nối) | QA Device Lab |
| `HN-012` | Kiểm thử chống ghi trùng `Idempotency-Key` và điều kiện tranh chấp (race/timeout) đầu cuối với backend tài chính & chuyển lớp | Cần backend staging hỗ trợ & kiểm chứng dedup `Idempotency-Key` | Backend + QA |
| `HN-006` | Xuất và kiểm tra Xcode Privacy Report tổng hợp trên bản Archive iOS đã ký (xác minh mọi SDK chuyển tiếp như `connectivity_plus`, `flutter_secure_storage`, `shared_preferences`) | Chưa có chứng chỉ Apple Distribution / provisioning profile | DevOps / Release |
| `HN-009` | Kiểm thử 2 tài khoản đối với tính năng báo cáo tin nhắn/người dùng, chặn/bỏ chặn thực sự và hàng đợi kiểm duyệt moderator | Backend chưa cung cấp endpoint UGC moderation / block | Backend + Product/Legal |
| `HN-034` (P2) | Xuất tự động SBOM (CycloneDX/SPDX) và tích hợp cổng secret-scanning / CVE audit tự động trên CI | Đề xuất bổ sung hậu Wave 1 (không phải lỗ hổng P0 đang khai thác) | DevOps |
