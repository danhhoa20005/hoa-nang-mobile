# HOA NẮNG MOBILE — HỒ SƠ NGHIỆM THU SẴN SÀNG CHAT & PUSH NOTIFICATION (`M0` / `M1` / `M2`)

**Phiên bản:** `1.1` | **Ngày nghiệm thu:** `07/12/2026`  
**Tài liệu đối chiếu:** `HOA_NANG_MOBILE_FIRST_CHAT_FCM_INTEGRATION_SPEC.md` (`v1.0`) & `AGENTS.md`  
**Hợp đồng bàn giao Backend độc lập đi kèm:** [`docs/handoff/CHAT_PUSH_BACKEND_CONTRACT.md`](./CHAT_PUSH_BACKEND_CONTRACT.md) (`v1.1`)

---

## 1. Khối Tóm tắt Trạng thái Chuẩn (§15 Definition of Done)

```text
BASELINE_SHA: monorepo 492a50a6e8fee6a44d15f98351cc552d69f4609b | standalone hoa-nang-mobile main 12c098c26b1bc560fdc0296401283c5d9eda237e (app 0.2.0+2)
FINAL_SHA: working-tree on 492a50a6e8fee6a44d15f98351cc552d69f4609b (uncommitted awaiting user commit approval; 0 edits in backend/)
SDK_VERSIONS: Flutter 3.44.4 | Dart 3.12.2 | firebase_core 5.2.0 | firebase_messaging 17.1.0 | Firebase iOS SDK (CoreOnly/Messaging) 12.19.3 | firebase-tools 15.17.0 | flutterfire_cli 1.5.0 | com.google.gms.google-services 4.4.4 (conditional) | Xcode 26.6 (iOS SDK 26.5, min iOS 15.0) | Android compileSdk=36, targetSdk=36, minSdk=24
REGISTRATION_MODE: FID (FirebaseMessaging.instance.register / unregister / onRegistered — 0 legacy getToken calls; masked Dev clipboard channel FCM_DEV_TEST=true strictly locked to non-release APP_ENV=dev)
FIREBASE_DEV_PROJECT: NOT_CONFIGURED (firebase CLI signed into vietxua.justudio@gmail.com with 0 Hoa Nang Dev projects; google-services.json, GoogleService-Info.plist & firebase_options.dart absent & gitignored; 0 secrets in repo)
MOBILE_PREPARED: PASS (M0 + M1 + M2-Readiness verified via 27/27 MTEST + M2-READY test suite, 5/5 Quality Gates 1,264/1,264 PASS, Android APK & iOS Simulator native builds)
FCM_TRANSPORT_ANDROID: BLOCKED_EXTERNAL (honest status — physical Vivo V2419A [10AFBL1UU600CUN, Android 16 / API 36] attached, v0.2.0+2 installed, POST_NOTIFICATIONS granted & channels hn_general_v1/hn_chat_v1 verified live; awaiting approved Hoa Nang Firebase Dev google-services.json to receive real FCM HTTP v1 wave)
FCM_TRANSPORT_IOS: BLOCKED_EXTERNAL (honest status — wireless iPhone "Cháocutis1tg" iOS 18.6.2 detected, but local Xcode signing uses Free Personal Team 8PH76Z79P7 [LocalProvision=true, TimeToLive=7, 0 aps-environment] which Apple blocks from Push Notifications & APNs .p8, plus no approved GoogleService-Info.plist yet)
BACKEND_DEVICE_BINDING: BLOCKED_EXTERNAL (awaiting Backend PUT /api/v1/push/devices/current & DELETE /api/v1/push/devices/:bindingId; Mobile locked safely via UnavailablePushDeviceBindingGateway)
BACKEND_BUSINESS_PUSH: BLOCKED_EXTERNAL (awaiting Backend transactional outbox & FCM HTTP v1 FID sender)
REALTIME: BLOCKED_EXTERNAL (Mobile seam ChatThreadExternalInvalidated ready; awaiting Backend POST /api/v1/realtime/ticket + WSS/SSE)
MODERATION: BLOCKED_EXTERNAL (HN-009: Mobile shows honest ChatSafetyDialog + archive; awaiting Backend POST /api/v1/chat/reports & /chat/blocks or Store scope exclusion)
CI_URLS: Latest pushed baseline 12c098c -> https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47743008026 (Quality Gates SUCCESS) & https://github.com/danhhoa20005/hoa-nang-mobile/actions/runs/47743008160 (Asset/Hardening SUCCESS); re-run after authorized commit/push
TESTS_EXECUTED / PASS / FAIL / NOT_RUN: Automated MTEST + M2-READY + Regression = 1,264 EXECUTED / 1,264 PASS / 0 FAIL / 0 SKIP | FTEST-01..12 = 12 BLOCKED_EXTERNAL | BTEST-01..12 = 12 NOT_RUN (BLOCKED_EXTERNAL)
DEVICE_EVIDENCE: macOS arm64 automated widget/golden/unit + Physical Android Vivo V2419A (10AFBL1UU600CUN, Android 16 / API 36, arm64-v8a release APK SHA-256 c32611f82622711d7cc6a407b35c96becfbb9906610ba22c85ef370676edeb82, 16KB ELF 4/4 PASS, cold start 345ms 0 errors, POST_NOTIFICATIONS granted=true [USER_SET], channels hn_general_v1 & hn_chat_v1 active) + iOS Simulator Runner.app (Xcode 26.6, Podfile.lock Firebase 12.19.3, PrivacyInfo.xcprivacy 4,406 B OK); physical iPhone Cháocutis1tg iOS 18.6.2 inspected (blocked by Personal Team 8PH76Z79P7 lacking aps-environment)
BLOCKERS / OWNER / EXIT_CRITERIA:
  - M2 Android: User/Infra -> sign into approved Hoa Nang Firebase Dev account, run flutterfire configure for vn.hoanang.school.school_mobile, connect physical Android 13+ via USB/Wi-Fi debugging, execute FTEST-01..04 & FTEST-09..12 with real FCM HTTP v1 push.
  - M2 iOS: User/Infra -> switch Xcode signing from Personal Team 8PH76Z79P7 to Paid Apple Developer Program Team (enable Push Notifications capability -> Runner.entitlements aps-environment), upload APNs .p8 key to Firebase Dev Console, run flutterfire configure for vn.hoanang.school.schoolMobile, execute FTEST-05..12 on iPhone Cháocutis1tg.
  - M3 Backend: Backend Team -> implement signed contract v1.1 in CHAT_PUSH_BACKEND_CONTRACT.md, deploy Staging tenant A/B, pass BTEST-01..12.
  - M4 Store Release: Product/Legal/DPO/Release Owner -> resolve HN-009 (UGC report/block or disable Chat), approve FID App Privacy/Data Safety & DPIA, sign release AAB/IPA (HN-004..018).
RELEASE_DECISION: NO_GO (Production Store Submission until M2/M3/M4 hard gates clear)
```

---

## 2. Báo cáo Xác minh Cấu hình Firebase, Native, Quyền, APNs & Notification Channels (`M2 Audit`)

| Hạng mục kiểm tra | Trạng thái xác minh thực tế | Chi tiết kỹ thuật & Bằng chứng tệp nguồn |
|---|---|---|
| **Firebase CLI & Tài khoản hiện tại** | **Đã kiểm tra (`NOT_CONFIGURED`)** | `firebase --version` = `15.17.0`. Đang đăng nhập `vietxua.justudio@gmail.com` chỉ chứa 2 project khác (`hikvision-chamcong-2026`, `justudio-37712`), **`0` project Firebase Dev của Hoa Nắng**. Không tự tạo project cá nhân, không dùng project Production. |
| **FlutterFire CLI** | **Sẵn sàng (`1.5.0`)** | Đã nâng cấp `~/.pub-cache/bin/flutterfire` từ `1.3.2` lên **`1.5.0`** (loại bỏ lỗi treo prompt cập nhật tương tác). |
| **Tệp cấu hình Firebase & Chống lộ bí mật** | **An toàn (`gitignored`)** | Chưa có `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, `lib/firebase_options.dart`. Đã khóa cứng trong `mobile/.gitignore` cùng `*.p8`, `*firebase-adminsdk*.json`, `*service-account*.json`, `*.jks`, `*.keystore`. |
| **Gradle Google Services Plugin** | **Sẵn sàng (Có điều kiện)** | `android/settings.gradle.kts` khai báo `com.google.gms.google-services` `4.4.4` (`apply false`); `android/app/build.gradle.kts` tự kích hoạt `if (file("google-services.json").exists())` — giúp CI vẫn build xanh khi chưa có file, và nhận cấu hình ngay lập tức sau khi chạy `flutterfire configure`. |
| **Android `applicationId`** | **`vn.hoanang.school.school_mobile`** | Khớp `android/app/build.gradle.kts` (`compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`, 16 KB page-size ELF `useLegacyPackaging = false`). |
| **iOS `PRODUCT_BUNDLE_IDENTIFIER`** | **`vn.hoanang.school.schoolMobile`** | Khớp cả 3 cấu hình `Debug`/`Profile`/`Release` trong `ios/Runner.xcodeproj/project.pbxproj` (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`). |
| **Chế độ định danh FID (`MF-15`)** | **Chuẩn 100% FID** | `FcmPushMessagingAdapter` (`lib/core/platform/fcm_push_messaging_adapter.dart`) chỉ dùng `register()` / `unregister()` / `onRegistered` / `onUnregistered`. Native bật `firebase_messaging_installation_id_enabled=true` & `FirebaseMessagingInstallationIdEnabled=true`, tắt auto-init & analytics (`false`), `0` quyền `AD_ID`. |
| **Kênh lấy FID kiểm thử Dev (`FCM_DEV_TEST`)** | **Bảo mật & Fail-Closed** | Khi build với `--dart-define=APP_ENV=dev --dart-define=FCM_ENABLED=true --dart-define=FCM_DEV_TEST=true` (khóa cứng `false` ở staging/prod/release), mục Cài đặt thông báo hiện nút **Sao chép FID thử nghiệm (`••••xxxx`)** chép thẳng từ RAM vào Clipboard, không in ra console/log và tự xóa sạch khi đăng xuất. |
| **Quyền thông báo (`POST_NOTIFICATIONS` / `UNUserNotificationCenter`)** | **Đạt chuẩn Opt-in** | Khai báo `android.permission.POST_NOTIFICATIONS` trong `AndroidManifest.xml`; không tự bung hộp thoại ở Splash/Login; chỉ xin quyền khi người dùng bấm trên `PushPermissionBanner` hoặc bật công tắc trong Cài đặt tài khoản; tự đồng bộ lại khi quay về từ Cài đặt máy. |
| **Cấu hình APNs & Ký mã iOS** | **`BLOCKED_EXTERNAL` (Personal Team)** | Phát hiện iPhone không dây `Cháocutis1tg` (`00008027-000331943E31802E`, iOS `18.6.2`). Kiểm tra chứng chỉ & Provisioning Profile cục bộ (`d367d3d2-7216-4b1c-a092-93e4497868bd.mobileprovision`) cho thấy Team `8PH76Z79P7` (`Hoà Nguyễn Danh`) là **Free Personal Team 7 ngày** (`LocalProvision = true`, `TimeToLive = 7`), **không có quyền `aps-environment`** và không tạo được khóa APNs `.p8`. |
| **Notification Channels & Lock-screen Privacy** | **Đạt chuẩn VI/EN & Private** | Android tạo 2 kênh `hn_general_v1` (mặc định manifest) và `hn_chat_v1` đa ngôn ngữ `vi`/`en` (`res/values/strings.xml`, `res/values-en/strings.xml`), `VISIBILITY_PRIVATE` ẩn nội dung trên màn hình khóa, icon đơn sắc `@drawable/ic_stat_hoanang`. iOS đăng ký category `HN_SCHOOL_PRIVATE` (`.hiddenPreviewsShowTitle`), `UIBackgroundModes = remote-notification`, và `AppDelegate.swift` chặn banner hệ thống trùng ở foreground khi gói tin có `gcm.message_id`. |

---

## 3. Kết quả Thực tế Bộ Kiểm thử Vận chuyển Thiết bị (`FTEST-01..12`)

> **CAM KẾT TRUNG THỰC NGHIỆM THU:** Theo đúng yêu cầu của người dùng và §11/§15 của đặc tả, **`FCM_TRANSPORT_ANDROID` và `FCM_TRANSPORT_IOS` tuyệt đối KHÔNG được đánh dấu `PASS` bằng dữ liệu mô phỏng**. Toàn bộ logic xử lý phía ứng dụng của 12 kịch bản này đã được kiểm chứng tự động ở tầng `MTEST-01..27` (`PASS`), nhưng tầng vận chuyển sóng thật từ máy chủ Google FCM / Apple APNs xuống thiết bị vật lý hiện ở trạng thái **`BLOCKED_EXTERNAL`**.

| Mã test | Kịch bản kiểm chứng trên thiết bị thật | Android (`FCM_TRANSPORT_ANDROID`) | iOS (`FCM_TRANSPORT_IOS`) | Nguyên nhân chặn thực tế & Điều kiện mở khóa |
|---|---|---|---|---|
| `FTEST-01` | Android 13+: Đăng nhập → xin quyền `POST_NOTIFICATIONS` → nhận FID hợp lệ | **`BLOCKED_EXTERNAL`** *(Quyền OS & 2 channel đã `PASS` trên Vivo V2419A Android 16)* | *N/A (Android)* | Máy Vivo `V2419A` (`10AFBL1UU600CUN`, Android 16) đã cài `0.2.0+2` và cấp `POST_NOTIFICATIONS=true`; chỉ còn chờ kết nối dự án Firebase Dev (`google-services.json`) |
| `FTEST-02` | Android **Foreground**: Gửi push thật `v=1` → không nhân đôi banner khi đang mở đúng hội thoại, tự làm mới dữ liệu qua REST | **`BLOCKED_EXTERNAL`** | *N/A (Android)* | Cần dự án Firebase Dev + thiết bị Android thật nhận sóng FCM HTTP v1 |
| `FTEST-03` | Android **Background** & Màn hình khóa: Hiển thị đúng kênh `hn_chat_v1`/`hn_general_v1`, `VISIBILITY_PRIVATE`, chạm điều hướng đúng đích sau guard | **`BLOCKED_EXTERNAL`** | *N/A (Android)* | Cần dự án Firebase Dev + thiết bị Android thật |
| `FTEST-04` | Android **Terminated** (vuốt đóng hẳn app): Nhận push ngoài màn hình → chạm mở lạnh (cold start) đợi xác thực xong rồi vào đúng màn hình, không điều hướng lặp 2 lần | **`BLOCKED_EXTERNAL`** | *N/A (Android)* | Cần dự án Firebase Dev + thiết bị Android thật |
| `FTEST-05` | iPhone thật: Cấp quyền `UNUserNotificationCenter` → APNs cấp device token → SDK FCM cấp FID hợp lệ | *N/A (iOS)* | **`BLOCKED_EXTERNAL`** | Team `8PH76Z79P7` là Personal Team miễn phí thiếu `aps-environment` & APNs `.p8`; chưa có `GoogleService-Info.plist` Dev |
| `FTEST-06` | iPhone **Foreground**: Nhận push thật `gcm.message_id` → `AppDelegate.swift` chặn banner OS trùng, BLoC đồng bộ REST chuẩn xác | *N/A (iOS)* | **`BLOCKED_EXTERNAL`** | Cần Paid Apple Developer Team + APNs `.p8` trên Firebase Dev + `GoogleService-Info.plist` |
| `FTEST-07` | iPhone **Background** & Màn hình khóa: Category `HN_SCHOOL_PRIVATE` ẩn preview nhạy cảm, chạm mở đúng đích | *N/A (iOS)* | **`BLOCKED_EXTERNAL`** | Cần Paid Apple Developer Team + APNs `.p8` trên Firebase Dev |
| `FTEST-08` | iPhone **Terminated**: Nhận push từ APNs khi app đã đóng hoàn toàn → cold start vào đúng màn hình sau khi khôi phục phiên | *N/A (iOS)* | **`BLOCKED_EXTERNAL`** | Cần Paid Apple Developer Team + APNs `.p8` trên Firebase Dev |
| `FTEST-09` | **Khử trùng thông báo & Chống lộ màn hình khóa**: Gửi lặp cùng `eventId` hoặc chạm sau khi đã vào màn → chỉ xử lý 1 lần; payload `0` PII trẻ em | **`BLOCKED_EXTERNAL`** | **`BLOCKED_EXTERNAL`** | Logic parser/dedupe đã `PASS` ở `MTEST-08/09/12/13`; chờ sóng FCM/APNs thật trên máy |
| `FTEST-10` | **Đăng xuất (`Logout`)**: Gọi `cancelAll()` + `unregister()` → gửi tiếp push vào FID cũ không còn làm mở/hiển thị dữ liệu phiên cũ | **`BLOCKED_EXTERNAL`** | **`BLOCKED_EXTERNAL`** | Logic `sessionGeneration` & `unregister()` đã `PASS` ở `MTEST-15/16`; chờ gửi FCM thật sau logout |
| `FTEST-11` | **Đổi tài khoản / Đổi trường trên cùng thiết bị**: Tăng `sessionGeneration`, xóa thông báo khay hệ thống, chặn hoàn toàn payload lệch `tenantId`/`studentId` | **`BLOCKED_EXTERNAL`** | **`BLOCKED_EXTERNAL`** | Logic chặn chéo tenant/student đã `PASS` ở `MTEST-14/16/18`; chờ kiểm thử sóng thật trên máy |
| `FTEST-12` | **Tắt quyền trong Cài đặt hệ điều hành / Cài đặt ứng dụng**: Công tắc đồng bộ trung thực khi quay lại app và hủy đăng ký FID | **`BLOCKED_EXTERNAL`** | **`BLOCKED_EXTERNAL`** | Logic đồng bộ quyền OS đã `PASS` ở `MTEST-04/24/25`; chờ xác nhận trên thiết bị thật đã nối Firebase Dev |

---

## 4. Hướng dẫn Từng bước Đăng nhập, Kết nối Firebase Dev bằng FlutterFire CLI & Mở khóa `FTEST-01..12`

### Bước 1 — Chuẩn bị Dự án Firebase **DEV** Tách biệt (Tuyệt đối không dùng Production)
1. Trên [Firebase Console](https://console.firebase.google.com/), sử dụng dự án **Dev** riêng của Hoa Nắng (ví dụ `hoanang-school-dev`), **tắt Google Analytics** khi tạo project để giữ tối giản dữ liệu trẻ em.
2. *(Dành cho iOS)* Trong tài khoản **Paid Apple Developer Program (Organization)**:
   - Tạo **APNs Auth Key (`.p8`)**, ghi lại `Key ID` và `Team ID`, sau đó tải trực tiếp lên **Firebase Console → Project Settings → Cloud Messaging → Apple app configuration** cho bundle `vn.hoanang.school.schoolMobile` *(không chép file `.p8` vào thư mục repo)*.
   - Mở `mobile/ios/Runner.xcworkspace` trên Xcode → chọn target **Runner** → **Signing & Capabilities** → đổi Team từ Personal Team sang Paid Team chính thức → bấm **+ Capability** → thêm **Push Notifications** (Xcode sẽ sinh `ios/Runner/Runner.entitlements` chứa `aps-environment = development`).

### Bước 2 — Đăng nhập Firebase CLI & Cấu hình bằng FlutterFire CLI (`1.5.0`)
Chạy trực tiếp tại máy hiện tại:

```bash
export PATH="$PATH:$HOME/.pub-cache/bin"
cd /Users/MAC/Developer/school-management-mobile/mobile

# 1. Đăng xuất tài khoản cá nhân hiện tại (nếu dự án Hoa Nắng Dev nằm ở tài khoản công ty khác) và đăng nhập lại:
firebase logout
firebase login --reauth
firebase projects:list

# 2. Kết nối dự án Firebase DEV chính thức cho cả Android và iOS đúng Application ID / Bundle ID:
flutterfire configure \
  --project=<HOA_NANG_DEV_FIREBASE_PROJECT_ID> \
  --platforms=android,ios \
  --android-package-name=vn.hoanang.school.school_mobile \
  --ios-bundle-id=vn.hoanang.school.schoolMobile \
  --yes
```

> **Kiểm tra an toàn sau khi chạy:** `git status --short` sẽ vẫn **sạch** đối với `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` và `lib/firebase_options.dart` vì `mobile/.gitignore` đã chặn commit tự động các tệp cấu hình môi trường cục bộ này.

### Bước 3 — Khởi chạy Bản Dev Kiểm thử và Sao chép FID Đã Che An toàn
Kết nối điện thoại Android 13+ (bật USB Debugging) hoặc iPhone đã ký Paid Team, kiểm tra bằng `flutter devices`, sau đó chạy:

```bash
cd /Users/MAC/Developer/school-management-mobile/mobile

flutter run -d <DEVICE_ID> \
  --dart-define=APP_ENV=dev \
  --dart-define=API_BASE_URL=<DEV_OR_STAGING_HTTPS_API_URL> \
  --dart-define=FCM_ENABLED=true \
  --dart-define=FCM_DEV_TEST=true
```

1. Đăng nhập tài khoản thử nghiệm (Phụ huynh hoặc Giáo viên, tuyệt đối không dùng dữ liệu học sinh thật).
2. Vào **Menu / Tài khoản → Cài đặt ứng dụng → Thông báo đẩy ngoài màn hình**, cấp quyền thông báo hệ thống.
3. Khi dòng trạng thái hiển thị **"Chế độ kiểm thử FCM Dev (chưa liên kết máy chủ nhà trường)"**, bấm nút **"Sao chép FID thử nghiệm (`••••xxxx`)"** để chép FID từ RAM vào bộ nhớ tạm mà không lộ trên màn hình hay log.

### Bước 4 — Gửi Thông báo Thật qua FCM HTTP v1 để Nghiệm thu `FTEST-01..12`
Sử dụng Google Cloud CLI với quyền `cloudmessaging.messages.create` trên đúng dự án **Firebase Dev** (không lưu token/key vào file trong repo):

```bash
ACCESS_TOKEN="$(gcloud auth print-access-token)"
DEV_PROJECT_ID="<HOA_NANG_DEV_FIREBASE_PROJECT_ID>"
TARGET_FID="<PASTE_COPIED_FID_HERE>"

curl -sS -X POST \
  "https://fcm.googleapis.com/v1/projects/${DEV_PROJECT_ID}/messages:send" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "Content-Type: application/json; charset=utf-8" \
  -d "{
    \"message\": {
      \"token\": \"${TARGET_FID}\",
      \"notification\": {
        \"title\": \"Hoa Nắng School\",
        \"body\": \"Bạn có cập nhật mới từ nhà trường. Mở ứng dụng để xem.\"
      },
      \"data\": {
        \"v\": \"1\",
        \"type\": \"notification.refresh\",
        \"eventId\": \"evt_ftest_$(date +%s)\",
        \"expiresAt\": \"2026-12-31T23:59:59Z\"
      },
      \"android\": {
        \"priority\": \"HIGH\",
        \"notification\": {
          \"channel_id\": \"hn_general_v1\",
          \"icon\": \"ic_stat_hoanang\",
          \"visibility\": \"PRIVATE\"
        }
      },
      \"apns\": {
        \"headers\": { \"apns-priority\": \"10\", \"apns-push-type\": \"alert\" },
        \"payload\": { \"aps\": { \"sound\": \"default\", \"category\": \"HN_SCHOOL_PRIVATE\" } }
      }
    }
  }"
```

*(Lưu ý: Nếu endpoint HTTP v1 của dự án yêu cầu khóa đích riêng cho FID theo bản cập nhật Admin SDK mới nhất của Google, thay trường đích tương ứng theo phản hồi xác thực của FCM HTTP v1; ngay sau khi bạn kết nối xong dự án Dev và cắm máy, chỉ cần nhắn **"Tiếp tục chạy FTEST trên máy vừa cắm"** để tôi thực thi trực tiếp và cập nhật `FCM_TRANSPORT_ANDROID` / `FCM_TRANSPORT_IOS` sang `PASS` kèm bằng chứng thực tế).*

---

## 5. Tổng hợp Kết quả Kiểm thử Tự động `MTEST-01..27` + `M2-READY` & Runbook Rollback

- **Bộ kiểm thử tự động Mobile (`MTEST-01..27` + `M2-READY`):** **`PASS` (`22/22` nhóm kịch bản bao phủ đủ `27` MTEST + kiểm định `FCM_DEV_TEST` fail-closed & xóa sạch FID khi logout; toàn bộ suite dự án `1,264/1,264` bài kiểm thử `PASS`, `0` `FAIL`, `0` `SKIP`)**.
- **Runbook Rollback Tức thời (`0` mất dữ liệu, giữ `100%` Chat REST & Polling):**
  1. Mặc định không truyền `FCM_ENABLED` (hoặc truyền `--dart-define=FCM_ENABLED=false`) → ứng dụng chạy `NoopPushMessagingAdapter`, không khởi tạo Firebase SDK, duy trì nguyên vẹn toàn bộ luồng Chat & Thông báo qua REST API và Polling hiện tại.
  2. Tắt công tắc thông báo trong Cài đặt ứng dụng hoặc đăng xuất → ứng dụng gọi ngay `cancelAll()`, `setAutoInitEnabled(false)` và `unregister()`, xóa sạch FID và đuôi che khỏi RAM.
