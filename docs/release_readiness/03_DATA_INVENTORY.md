# 03 — KIỂM KÊ DỮ LIỆU CÁ NHÂN & NHẠY CẢM (DATA INVENTORY)

**Ngày lập:** `2026-12-04`  
**Phạm vi:** Ứng dụng Hoa Nắng School (`school_mobile` v`0.1.0+1`)  
**Mục đích:** Đầu vào đối soát cho **Apple App Privacy Details**, **`ios/Runner/PrivacyInfo.xcprivacy`**, **Google Play Data Safety**, **Health Apps Declaration**, và hồ sơ **DPIA theo Luật 91/2025/QH15 & Nghị định 356/2025/NĐ-CP** (Master Plan §7).

> [!IMPORTANT]
> Theo định nghĩa của cả Apple App Store và Google Play, **truyền dữ liệu từ thiết bị lên máy chủ trường học vẫn được tính là "Collection" (Thu thập)** ngay cả khi ứng dụng **không lưu dữ liệu đó xuống bộ nhớ cục bộ của điện thoại**. Do đó, tuyệt đối **không được khai "No Data Collected"**.

---

## 1. Bảng Kiểm kê 10 Nhóm Dữ liệu Cá nhân & Nhạy cảm

| # | Nhóm dữ liệu | Trường dữ liệu cụ thể | Chủ thể / Actor | Endpoint chính | Lưu trữ cục bộ trên thiết bị | Bên nhận / Xử lý | Mục đích xử lý | Bắt buộc / Tùy chọn |
|---|---|---|---|---|---|---|---|---|
| **1** | **Tài khoản, Danh tính & Tenant** | `_id`, `username`, `role`, `position`, `fullName`, `phone`, `email`, `schoolCode`, `tenantId`, `employeeCode`/`employeeId`, `campus`, `departmentName`, `enabledModules` | Phụ huynh & 6 nhóm nhân sự (7 vai trò) | `POST /auth/login`, `GET /auth/me`, `POST /auth/me/password`, `POST /auth/logout`, `/system/accounts*` | **Không lưu hồ sơ xuống đĩa** (chỉ giữ trong RAM khi mở phiên; chỉ có `auth.lastSchoolCode` là mã trường không định danh cá nhân trong `SharedPreferences`). | Máy chủ SaaS Hoa Nắng của nhà trường (HTTPS). | Xác thực, phân quyền đa tenant, quản lý phiên và liên hệ trường học (`App Functionality`). | Bắt buộc để sử dụng app. |
| **2** | **Hồ sơ Cá nhân, Gia đình & Pháp lý HR** | `gender`, `birthDate`, `address`, `hometown`, `ethnicity`, `idCard` (CCCD/CMND), `idCardIssueDate`, `idCardIssuePlace`, `taxCode`, `socialInsuranceNumber`, `familyInfo` (vợ/chồng, số con, liên hệ khẩn cấp) | Phụ huynh (chỉ thông tin cá nhân/gia đình được phép) & Nhân sự | `GET/PUT /auth/me/profile`, `/hr/employees*` | **Không lưu xuống đĩa.** *(Cấm tự sửa trường pháp lý HR đối với phụ huynh/giáo viên tại `personal_profile_mapper.dart:116`).* | Máy chủ SaaS Hoa Nắng của nhà trường. | Hồ sơ nhân sự/phụ huynh, liên hệ khẩn cấp, nghĩa vụ BHXH/thuế theo hợp đồng lao động. | Bắt buộc theo hồ sơ trường; tự cập nhật là tùy chọn. |
| **3** | **Hồ sơ Trẻ em & Xếp lớp** | `studentId`, `studentCode`, `fullName`, `birthDate`, `classroomId`/`className`, `status`, `transferHistory`, danh sách người đón ủy quyền (`authorizedPickers`) | Học sinh mầm non (do phụ huynh & nhân sự có thẩm quyền truy cập) | `GET /students`, `GET /students/:id`, `POST /students/:id/transfer`, `GET /students/:id/transfer-history`, `GET /classrooms` | **Không lưu xuống đĩa** (`imageCache` xóa khi logout). Không gửi sang bất kỳ SDK bên thứ ba nào. | Máy chủ SaaS Hoa Nắng của nhà trường. | Quản lý học vụ, liên kết phụ huynh–học sinh và điều phối lớp học. | Bắt buộc theo hồ sơ nhập học của trường. |
| **4** | **Sức khỏe, Dị ứng, Dinh dưỡng & Chăm sóc Trẻ** *(Nhạy cảm — Health)* | Cân nặng, chiều cao (`weight`, `height`), dị ứng thực phẩm (`allergies`, `blockedAllergens`), `medicalNotes`, nhật ký ăn/ngủ/sức khỏe/hoạt động (`meals`, `sleep`, `health`, `activities`, `dailyReports`, `careReports`) | Học sinh mầm non (GV/Bếp/BGH ghi nhận; Phụ huynh theo dõi) | `GET/PUT /students/:id/daily-reports`, `GET/PUT /class-communication/care-reports`, `GET /nutrition/classrooms/:id/dietary-alerts`, `GET /nutrition/menus` | **Không lưu xuống đĩa.** Không chẩn đoán, không tư vấn điều trị y tế (`TermsPage` có miễn trừ y tế rõ ràng). | Máy chủ SaaS Hoa Nắng của nhà trường. | An toàn dị ứng bữa ăn, theo dõi sinh hoạt & phát triển thể chất tại trường (**Cần khai Google Health Apps Declaration & Apple Health**). | Bắt buộc theo dịch vụ chăm sóc bán trú. |
| **5** | **Điểm danh, Nghỉ phép & Chấm công** | Trạng thái điểm danh trẻ (`present`/`absent`/`excused`), ghi chú, đơn xin nghỉ trẻ (`fromDate`, `toDate`, `reason`), bảng chấm công nhân sự, giải trình bù công, đơn nghỉ phép nhân sự | Học sinh & Nhân sự trường | `/attendance/*`, `/timekeeping/me`, `/timekeeping/daily`, `/timekeeping/corrections*`, `/hr/leave-requests*`, `/hr/internal/my-timesheets` | **Không lưu xuống đĩa.** | Máy chủ SaaS Hoa Nắng của nhà trường. | Điểm danh an toàn đầu/cuối ngày, quản lý ngày công và nhân sự. | Bắt buộc vận hành trường học. |
| **6** | **Đón trả Trẻ, OTP & An ninh Cổng** | `pickerName`, `pickerRelationship`, `pickerPhone`, `identityCard` *(backend ẩn với phụ huynh)*, `photoURL` *(mobile chỉ nạp HTTPS — `HN-027-M8`)*, `otpCode`, sự kiện cổng, khách ra/vào, giao hàng NCC, sự cố an ninh, bàn giao ca | Phụ huynh, Người đón ủy quyền, Khách, Tài xế giao hàng, Giáo viên, Bảo vệ | `/pickups/*`, `/guard/*` | **Không lưu xuống đĩa**; không lưu ảnh cục bộ vĩnh viễn; xóa `imageCache` khi logout. | Máy chủ SaaS Hoa Nắng của nhà trường. | Xác minh bàn giao trẻ an toàn, kiểm soát an ninh cổng và nhật ký sự cố. | Bắt buộc vì an toàn trẻ em. |
| **7** | **Tin nhắn 1:1, Thông báo & Góp ý (UGC)** | Nội dung tin nhắn văn bản 1:1 (`1–2000` ký tự, không hỗ trợ đính kèm tệp), trạng thái đọc/lưu trữ (`archived`), thông báo lớp/nội bộ, góp ý phụ huynh (`subject`, `message`), yêu cầu sửa hồ sơ trẻ | Phụ huynh, Giáo viên, Ban Giám hiệu, Nhân sự | `/chat/*`, `/notifications/*`, `/class-communication/announcements`, `/parent-feedback*`, `/student-profile-change-requests*`, `/hr/internal/announcements*` | **Không lưu nội dung tin nhắn/góp ý xuống đĩa** (`chat_repository_impl.dart:15`); không ghi log nội dung tin nhắn. | Máy chủ SaaS Hoa Nắng của nhà trường. | Trao đổi giữa phụ huynh–giáo viên và tiếp nhận phản hồi phụ huynh. | Tùy chọn theo phân hệ bật của trường. |
| **8** | **Tài chính, Học phí & Lương Nhân sự** *(Nhạy cảm — Financial)* | Hóa đơn học phí, biểu phí, điều chỉnh giảm/phụ thu, biên lai, yêu cầu hoàn phí, công nợ, chi mua sắm/vận hành, sổ quỹ, lương cơ bản, phụ cấp, khấu trừ, `bankAccount` (`bankName`, `accountNumber`, `accountHolder`) | Phụ huynh (chỉ đọc học phí của con), Kế toán, BGH, HR, Nhân sự (chỉ xem phiếu lương đã duyệt của mình) | `/finance/*`, `/hr/my-payroll`, `/hr/payroll*`, `GET/PUT /auth/me/profile` | **Không lưu xuống đĩa.** Có lớp che số nhạy cảm (`PrivacyMask`) trên UI và chặn hiển thị Recents (`FLAG_SECURE` / iOS blur). | Máy chủ SaaS Hoa Nắng của nhà trường. | Minh bạch học phí ngoài app (không dùng IAP/Play Billing), hạch toán thu chi & chi trả lương nội bộ. | Bắt buộc theo chức năng trường/vai trò. |
| **9** | **Ánh xạ Thiết bị Chấm công Sinh trắc học** *(Metadata máy chấm công)* | `externalPersonId`, `deviceId`, `subjectType`, `subjectId`, danh sách sự kiện quét live (`live-events`), trạng thái thiết bị | Nhân sự (HR/BGH/Bảo vệ quản trị thiết bị tại trường) | `/timekeeping/live-events`, `/timekeeping/biometric-overview`, `/timekeeping/devices*` | **Không thu thập FaceID/TouchID hay mẫu vân tay/khuôn mặt từ điện thoại cá nhân.** App chỉ hiển thị và ánh xạ ID thiết bị chấm công đặt tại cổng trường. | Máy chủ SaaS Hoa Nắng của nhà trường. | Quản trị đồng bộ máy chấm công phần cứng của nhà trường (phân biệt rõ với dữ liệu sinh trắc học thiết bị di động). | Chỉ dành cho vai trò HR/BGH/Bảo vệ khi bật module `timekeeping`. |
| **10** | **Phiên đăng nhập, Kỹ thuật & Tùy chọn Giao diện** | JWT (`auth.jwt`), trạng thái kết nối mạng (`connectivity_plus`), 5 khóa UI không chứa PII (`themeMode`, `locale`, `haptics`, `lastSchoolCode`, `onboardingSeen`) | Mọi người dùng app | Mọi endpoint có header `Authorization: Bearer <jwt>` | **Duy nhất 2 kho lưu cục bộ:**<br>1. `FlutterSecureStorage`: khóa `auth.jwt` (`KeychainAccessibility.first_unlock_this_device`, không đồng bộ iCloud Keychain; xóa ngay fail-closed khi logout/hết hạn).<br>2. `SharedPreferences`: 5 khóa không PII (`preferences_storage.dart:25-29`). | Máy chủ SaaS Hoa Nắng (JWT); không gửi khóa UI ra ngoài. | Duy trì phiên đăng nhập an toàn, phát hiện mất mạng và ghi nhớ giao diện người dùng. | Bắt buộc (`auth.jwt`); tùy chọn (UI prefs). |

---

## 2. Kiểm toán Lưu trữ Cục bộ trên Thiết bị (Local Persistence Audit)

Xác minh trực tiếp trong `lib/core/storage/` và `pubspec.yaml` tại mốc `2026-12-04`:

| Kho lưu trữ | Khóa lưu trữ chính xác | Chứa PII / Dữ liệu trẻ? | Cơ chế bảo vệ | Hành vi khi đăng xuất (`Logout`) |
|---|---|---|---|---|
| **`FlutterSecureStorage`** (`lib/core/storage/token_storage.dart`) | `auth.jwt` (duy nhất 1 khóa) | Chỉ chứa JWT phiên (không lưu mật khẩu) | iOS Keychain `first_unlock_this_device` (không đồng bộ iCloud); Android Encrypted storage; hàng đợi tuần tự fail-closed theo `_generation` chống hồi sinh token cũ (`HN-R04`). | Xóa đồng bộ bộ nhớ đệm RAM và gọi `delete(key: 'auth.jwt')` ngay lập tức (kể cả khi offline). |
| **`SharedPreferences`** (`lib/core/storage/preferences_storage.dart`) | `settings.themeMode`, `settings.locale`, `settings.haptics`, `auth.lastSchoolCode`, `app.onboardingSeen` | **Không chứa PII / không chứa dữ liệu trẻ** | Chỉ lưu tùy chọn UI và mã trường công khai gần nhất. | Giữ tùy chọn giao diện không nhạy cảm; không lưu thông tin tài khoản. |
| **Cơ sở dữ liệu cục bộ (SQLite / Hive / Isar / Drift / File cache)** | **Không có (`0` thư viện trong `pubspec.yaml`)** | Không áp dụng | `AndroidManifest.xml` đặt `android:allowBackup="false"`, `fullBackupContent` & `dataExtractionRules` chặn sao lưu dữ liệu. | Xóa `PaintingBinding.instance.imageCache` và hủy toàn bộ BLoC trong `SessionScope`. |
| **Log & Diagnostics** | `RedactedLogger` (`lib/core/logging/redacted_logger.dart`) | **Đã lọc ẩn token, mật khẩu, PII** | Cấm tuyệt đối `dart:developer.log` thô qua cổng tĩnh `RAW_DEV_LOG` (`tools/check_architecture.dart:84`). | Không ghi file log nhạy cảm ra đĩa. |

---

## 3. Kiểm toán SDK Bên thứ ba (Third-Party SDK Audit)

Đối soát toàn bộ `dependencies` trong `pubspec.yaml` (`16` gói, đều là gói Flutter/Dart tiêu chuẩn):

| Nhóm SDK | Danh sách hiện diện trong `pubspec.yaml` | Thu thập dữ liệu / Tracking bên thứ ba? | Ghi chú Apple Privacy Manifest |
|---|---|---|---|
| **Quảng cáo (Ad Networks / Attribution)** | **Không có (`0`)** | Không | `NSPrivacyTracking = false`, `NSPrivacyTrackingDomains = []` |
| **Analytics / Telemetry / Crashlytics / Sentry / AI SDK** | **Không có (`0`)** | Không | Không gửi dữ liệu trẻ hoặc telemetry ra bên thứ ba |
| **Lưu trữ & Mạng native** | `shared_preferences: ^2.5.6`, `flutter_secure_storage: ^11.2.0`, `connectivity_plus: ^7.3.2`, `dio: ^5.11.1` | Không chia sẻ dữ liệu ra bên thứ ba; chỉ dùng cục bộ hoặc kết nối trực tiếp máy chủ trường qua HTTPS | Đã khai báo `NSPrivacyAccessedAPICategoryUserDefaults` lý do `CA92.1` trong `ios/Runner/PrivacyInfo.xcprivacy`. Cần xuất Xcode Archive Privacy Report hợp nhất toàn bộ Pods trong `HN-006`. |
| **UI / State / Routing / Assets** | `bloc`, `flutter_bloc`, `bloc_concurrency`, `equatable`, `get_it`, `go_router`, `intl`, `animations`, `flutter_svg`, `vector_graphics` | Không | Thuần Dart/Flutter runtime. |

---

## 4. So sánh Phân loại Khai báo: Apple App Privacy vs Google Play Data Safety

> [!NOTE]
> Apple và Google dùng **định nghĩa pháp lý/kỹ thuật khác nhau** cho "Collected", "Linked", "Tracking" và "Shared". Không được sao chép máy móc từ biểu mẫu này sang biểu mẫu kia; **Legal/Owner phải xác nhận lại bên xử lý phụ (ví dụ: nhà cung cấp cloud/SMS/email của backend)** trước khi bấm nộp.

| Nhóm dữ liệu (từ §1) | Apple App Privacy (`PrivacyInfo.xcprivacy` / ASC) | Google Play Data Safety | Giải thích khác biệt & Lưu ý |
|---|---|---|---|
| **1. Tên, Email, SĐT, User ID** | `Name`, `EmailAddress`, `PhoneNumber`, `UserID` — **Collected: Yes**, **Linked: Yes**, **Tracking: No**, Purpose: `App Functionality` | **Personal info** (Name, Email, Phone, User IDs) — **Collected: Yes**, **Shared: Verify backend sub-processors**, Encrypted in transit: **Yes** | JWT không phải Advertising/Tracking ID; `UserID` là mã định danh tài khoản gắn với hồ sơ người dùng. |
| **2. Địa chỉ, CCCD, MST, BHXH, Gia đình** | `SensitiveInfo` (+ `PhysicalAddress` nếu chỉnh sửa hồ sơ) — **Collected: Yes**, **Linked: Yes**, **Tracking: No**, Purpose: `App Functionality` | **Personal info** (Address, Other info) — **Collected: Yes**, Optional for parents / Required for HR, Encrypted in transit: **Yes** | Nên bổ sung `NSPrivacyCollectedDataTypePhysicalAddress` nếu Legal xác nhận trường `address` cần tách riêng ngoài `SensitiveInfo`. |
| **3 & 4. Hồ sơ trẻ, Cân nặng, Chiều cao, Dị ứng, Chăm sóc** | `Health`, `SensitiveInfo` — **Collected: Yes**, **Linked: Yes**, **Tracking: No**, Purpose: `App Functionality` | **Health and fitness** (Health info) + **Health Apps Declaration** — **Collected: Yes**, Encrypted in transit: **Yes** | Dữ liệu trẻ em do người đại diện/nhà trường quản lý; tuyệt đối không dùng cho quảng cáo/phân tích. |
| **6. Người đón, Ảnh URL, Sự cố cổng** | `OtherUserContent`, `Name`, `PhoneNumber` — **Collected: Yes**, **Linked: Yes**, **Tracking: No** | **Personal info** / **Messages & User content** — **Collected: Yes**, Encrypted in transit: **Yes** | Mobile hiện **không có tính năng chụp/upload ảnh** (`HN-028`); chỉ hiển thị `photoURL` HTTPS sẵn có từ server. |
| **7. Tin nhắn 1:1, Góp ý, Thông báo** | `OtherUserContent` — **Collected: Yes**, **Linked: Yes**, **Tracking: No**, Purpose: `App Functionality` | **Messages** (Other in-app messages) — **Collected: Yes**, Encrypted in transit: **Yes** | Chỉ áp dụng cho vai trò có module `chat`/`feedback`. |
| **8. Học phí, Lương, TK Ngân hàng** | `SensitiveInfo` *(nếu chỉnh sửa `bankAccount` trong hồ sơ nhân sự, cân nhắc khai thêm `PaymentInfo` hoặc `OtherFinancialInfo` sau khi Legal rà)* | **Financial info** (User payment info / Other financial info cho phần TK ngân hàng nhân sự & học phí) — **Collected: Yes** | Không dùng IAP/Play Billing; phụ huynh chỉ đọc học phí. |
| **9. Ánh xạ máy chấm công** | Không khai sinh trắc học cá nhân (vì app không thu thập từ điện thoại); là dữ liệu vận hành/User ID | **Không chọn** thu thập sinh trắc học thiết bị; lưu ý mô tả rõ trong review notes nếu bị hỏi về màn "Biometrics" của HR. | Đổi nhãn/giải thích rõ là *quản lý máy chấm công phần cứng tại cổng trường*. |
| **10. JWT & UI Preferences** | Không phải Tracking (`NSPrivacyTracking = false`); `UserDefaults` chỉ dùng cho cài đặt app (`CA92.1`) | Không khai Device/Other IDs cho quảng cáo; không thu thập Crash logs / Diagnostics gửi bên thứ ba. | Nếu sau này gắn Crashlytics/Sentry hoặc FCM push token, bắt buộc cập nhật lại mục này. |

---

## 5. Quản trị Lưu giữ, Quyền Dữ liệu & Phân tách Xóa Tài khoản (`HN-008`, `V1/V2`)

| Chủ thể / Loại dữ liệu | Chính sách xử lý đề xuất (Mobile UX đã thể hiện trung thực) | Giới hạn pháp lý & Vận hành cần Legal/DPO duyệt |
|---|---|---|
| **Tài khoản người lớn (Phụ huynh / Nhân sự)** | 100% tài khoản do nhà trường cấp (không có màn tự đăng ký trong app). Người dùng xem hướng dẫn yêu cầu truy cập, chỉnh sửa, rút đồng ý hoặc đề nghị vô hiệu hóa/xóa tài khoản tại `PrivacyPage` (cả trước & sau đăng nhập) và đường dẫn công khai `ACCOUNT_DELETION_URL` (khi Legal xuất bản). | Legal/DPO xác nhận: (a) quy trình xác minh danh tính người yêu cầu, (b) SLA xử lý theo Luật 91/2025/QH15 & NĐ 356/2025/NĐ-CP, (c) có cần backend self-service deletion endpoint cho Apple 5.1.1(v) / Google Play hay đủ căn cứ tài khoản tổ chức cấp. |
| **Hồ sơ trẻ em do nhà trường quản lý** | **Không cho phép tự xóa trực tiếp trên app** để tránh làm mất hồ sơ học vụ, nhật ký bàn giao an toàn, quyền tiếp cận hợp pháp của người giám hộ còn lại hoặc chứng từ tài chính bắt buộc. | Pháp nhân & Nhà trường ban hành lịch lưu giữ chính thức (retention schedule) cho hồ sơ học sinh, nhật ký y tế/dị ứng, lịch sử đón trả và chứng từ kế toán (Luật Kế toán / Giáo dục). |
| **Dữ liệu tài chính, lương & nhật ký kiểm toán (`audit`)** | Không xóa tự ý từ client; chỉ lưu trữ/ẩn danh theo chính sách lưu giữ chứng từ kế toán và lao động. | Legal/Kế toán trưởng phê duyệt thời hạn lưu giữ tối thiểu trước khi hiển thị con số cụ thể trong chính sách quyền riêng tư. |

> [!WARNING]
> **Không hard-code thời hạn lưu giữ (ví dụ: 5 năm, 10 năm) hoặc cam kết SLA xóa dữ liệu trong mã nguồn ứng dụng** cho đến khi Legal/DPO phê duyệt bằng văn bản và công bố trên URL Chính sách quyền riêng tư chính thức (`HN-007`, `HN-008`, `HN-017`).
