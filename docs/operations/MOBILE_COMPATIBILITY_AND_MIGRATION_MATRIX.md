# HOA NẮNG MOBILE — MA TRẬN TƯƠNG THÍCH MOBILE ↔ BACKEND & DI TRÚ LƯU TRỮ (`OPS-03`, `OPS-04`, `OPS-06`)

- **Phiên bản Mobile hiện hành:** `0.2.4+6` (`schemaVersion = 2`)
- **Các phiên bản nâng cấp đã kiểm toán:** `v0.2.1` → `v0.2.2` → `v0.2.3` → `v0.2.4` → `v0.2.4+6`
- **Tài liệu đối chiếu API chi tiết:** [BACKEND_COMPATIBILITY_MATRIX.md](../final_audit/BACKEND_COMPATIBILITY_MATRIX.md) và [03_DATA_INVENTORY.md](../release_readiness/03_DATA_INVENTORY.md)

---

## 1. Kiểm kê Toàn bộ Dữ liệu Lưu trữ Cục bộ & Phạm vi Cô lập (`OPS-04`)

> **Bất biến Bảo mật Dữ liệu Trẻ em & Tài chính (`Constitution Principle I`):**
> **0** hồ sơ học sinh, dị ứng/y tế, mã đón trả OTP/QR, nội dung chat, thông báo, hóa đơn học phí hay bảng lương nhân sự được phép lưu xuống SQLite, Hive, tệp tạm hay `SharedPreferences`. Toàn bộ dữ liệu nghiệp vụ chỉ tồn tại trên RAM và bị xóa sạch qua `SessionEvents.clearSessionCaches()` + `purgeSessionImageCaches()` ngay khi đăng xuất hoặc đổi tài khoản/trường.

### 1.1. Bộ nhớ Bảo mật Hệ điều hành (`FlutterSecureStorage` — `lib/core/storage/token_storage.dart`)

| Khóa lưu trữ | Kiểu | Phạm vi | Cấu hình Bảo mật Native | Hành vi khi Lỗi / Reinstall / Backup |
|---|---|---|---|---|
| `auth.jwt` | `String` (JWT) | Phiên đăng nhập hiện tại | Android EncryptedSharedPreferences/Keystore (`allowBackup="false"` tại `AndroidManifest.xml`); iOS Keychain (`KeychainAccessibility.first_unlock_this_device`) | **Fail-closed:** Không sao lưu sang thiết bị khác; lỗi đọc/ghi ném `StorageFailure` tách biệt với lỗi mạng. |
| `auth.session_state` | `'active'` \| `'revoked'` (không chứa PII) | Xuyên tiến trình trên thiết bị | Như trên; được ghi `'revoked'` **TRƯỚC** khi gọi `delete(key: 'auth.jwt')` (`AUD-04`) | Chặn tuyệt đối hiện tượng hồi sinh phiên cũ sau khi kill/mở lại app nếu lệnh xóa Keychain/Keystore gặp `PlatformException`. |

### 1.2. Bộ nhớ Thiết lập Không nhạy cảm (`SharedPreferencesStorage` — `storage.schemaVersion = 2`)

| Khóa chuẩn (`v2`) | Khóa cũ (`v0.2.1..v0.2.3`) | Kiểu | Mặc định an toàn | Phạm vi | Xử lý khi hỏng kiểu / giá trị lạ (`PreferencesMigrator`) |
|---|---|---|---|---|---|
| `storage.schemaVersion` | *(chưa có)* | `int` | `0` -> `2` | Thiết bị | Chỉ đóng dấu `= 2` **sau khi** toàn bộ bước ghi & kiểm chứng `_verifyCleanTypes` thành công. |
| `settings.themeMode` | `theme_mode` | `String` | `'system'` | Thiết bị | Chuẩn hóa chữ thường, chỉ nhận `{'system', 'light', 'dark'}`; sai kiểu/ngoài tập hợp -> xóa riêng khóa này về mặc định. |
| `settings.locale` | `locale_code` | `String` | `'vi'` | Thiết bị | Chỉ nhận `{'vi', 'en'}`; sai kiểu -> xóa riêng khóa này, giữ nguyên các cài đặt khác. |
| `settings.textScale` | `text_scale` | `String` | `'normal'` | Thiết bị | Chỉ nhận bậc cỡ chữ chuẩn (`compact`, `normal`, `large`); không cho phép nhỏ hơn bậc nhỏ nhất. |
| `settings.haptics` | — | `bool` | `true` | Thiết bị | Ép kiểu an toàn từ `'true'`/`'false'`/`1`/`0`; không ném `TypeError`. |
| `app.onboardingSeen` | — | `bool` | `false` | Thiết bị | Ép kiểu an toàn; giữ nguyên trạng thái đã xem giới thiệu khi nâng cấp. |
| `auth.lastSchoolCode` | `last_school_code` | `String` | `null` | Gợi ý mã trường gần nhất (không cấp quyền) | Trim, giới hạn `<= 32` ký tự; không bao giờ dùng để suy diễn quyền truy cập. |
| `app_update.dismissedVersion` | — | `String` | `null` | Thiết bị (chỉ có ý nghĩa trên kênh `internal`) | Trim, giới hạn `<= 32` ký tự; bỏ qua hoàn toàn trên kênh `store`. |
| `app_update.lastAutoCheckMs` | — | `int` | `null` | Thiết bị | Ép kiểu an toàn từ chuỗi số nguyên không âm; âm hoặc hỏng -> xóa khóa. |
| `push.enabled` | — | `bool` | `true` | Thiết bị | Ép kiểu `bool` an toàn; đồng bộ đa isolate qua `PreferencesStorage.reload()` khi `onResume`. |
| `push.chatEnabled` | — | `bool` | `true` | Thiết bị | Như trên; vẫn chịu sự kiểm soát của quyền phiên & `TenantModules.chat`. |
| `push.schoolEnabled` | — | `bool` | `true` | Thiết bị | Như trên. |
| `push.promptDismissed` | — | `bool` | `false` | Thiết bị / UX nhắc quyền | Ép kiểu `bool` an toàn. |
| *(Khóa cấm)*: `*.jwt`, `*.token`, `*password*`, `*otp*`, `*student*`, `*medical*`, `*payroll*`, `*tuition*` | *(bất kỳ)* | — | Bị xóa ngay | Cấm lưu đĩa | `PreferencesMigrator` quét xóa ngay lập tức ở mọi lần khởi động. |

---

## 2. Kịch bản Di trú Nâng cấp & Đa Isolate (`v0.2.1` → `v0.2.4+6`)

| Kịch bản vận hành thực tế | Cơ chế bảo vệ trên `0.2.4+6` | Kết quả kiểm chứng |
|---|---|---|
| Nâng cấp trực tiếp từ `v0.2.1..v0.2.3` có khóa cũ (`theme_mode`, `locale_code`, `last_school_code`) | `_migrateLegacyAlias` chép sang khóa chuẩn nếu khóa chuẩn chưa có, rồi dọn khóa cũ. | **VERIFIED** (`ops_wave2_core_reliability_test.dart`) |
| Tệp XML/Plist `SharedPreferences` có 1 khóa bị ghi sai kiểu (`int` vào chỗ `String`) | `_prefs.get(key)` không ném `TypeError`; `PreferencesMigrator` chỉ sửa/xóa đúng khóa hỏng, bảo toàn 100% khóa hợp lệ còn lại. | **VERIFIED** (`ops_wave2_core_reliability_test.dart`) |
| Ứng dụng bị hệ điều hành đóng giữa lúc đang chạy migration | `storage.schemaVersion` vẫn bằng `0`; lần mở tiếp theo chạy lại toàn bộ bước chuẩn hóa một cách idempotent. | **VERIFIED** (`beforeCommitHook` fault injection) |
| Background isolate (ví dụ FCM background handler) cập nhật đĩa khi app đang ở nền | `_SchoolAppState._onAppResumed()` gọi `sl<PreferencesStorage>().reload()` trước khi phát sự kiện làm mới BLoC. | **VERIFIED** (`ops_wave2_core_reliability_test.dart`) |
| Gỡ cài đặt rồi cài lại trên iOS (Keychain còn giữ mục cũ) hoặc chuyển máy Android | Android `allowBackup="false"` chặn chép token sang máy mới; nếu phiên đã đăng xuất trước đó, cờ `'auth.session_state' = 'revoked'` chặn hồi sinh; nếu token cũ bị server tăng `authVersion`, `GET /auth/me` trả `401` và xóa sạch Keychain. | **VERIFIED** |

---

## 3. Ma trận Tương thích Hợp đồng Mobile ↔ Backend (`OPS-03` & `OPS-06`)

| Tình huống từ Backend / Hạ tầng | Phản ứng của Hoa Nắng Mobile (`0.2.4+6`) | Tự động Retry? | Hiển thị Người dùng (VI / EN) |
|---|---|---|---|
| **HTTP 200** nhưng mảng dữ liệu trẻ em/dị ứng/đón trả/học phí chứa phần tử không phải JSON object (`null`, chuỗi rác, số) | `requireStrictDataList` / `strictObjList` / `StudentMapper._allergyItems` ném `MalformedResponseFailure` — **không âm thầm bỏ bản ghi**. | Không | Thông báo dữ liệu phản hồi không hợp lệ, không bao giờ hiển thị "0 dị ứng" hay "0 hóa đơn" giả. |
| **HTTP 200** số tiền có phần thập phân lẻ (`15000.75`), âm trái phép, `NaN`, `Infinity` hoặc `> 10^15` VND | `_parseStrictMoney` / `requireNonNegativeMoney` ném `MalformedResponseFailure`. | Không | Báo lỗi dữ liệu không hợp lệ, không làm tròn sai số tiền. |
| **HTTP 200** phân trang mâu thuẫn (`page <= 0`, `limit < 0`, hoặc `total = 0` nhưng `totalPages = 5`) | `PageInfo.fromJson` kẹp `page >= 1`, `limit >= 0`, ép `hasMore = false` khi `total == 0`. | Không | Hiển thị trang hiện tại ổn định, chặn vòng lặp tải trang vô hạn. |
| **HTTP 200** Backend bổ sung trường JSON mới hoặc giá trị enum trạng thái / `role` / `position` mới | Trường lạ được bỏ qua an toàn; `role` lạ ánh xạ về `UserRole.unsupported` (`/unsupported`); `position` lạ giữ chế độ quyền tối thiểu (ví dụ không mở quyền cổng an ninh). | Không | Không crash, không tự mở rộng quyền. |
| **HTTP 401** (`TOKEN_INVALID`, `SESSION_REVOKED`, `USER_INACTIVE`, `AUTH_VERSION_MISMATCH`) | `SessionEvents.notifyExpired` (single-flight) -> xóa phiên cục bộ -> điều hướng `/login` kèm lý do hết phiên. | **Không** | Thông báo phiên đăng nhập hết hạn, yêu cầu đăng nhập lại. |
| **HTTP 403** `MODULE_DISABLED_BY_SUPERADMIN` | `SessionEvents.notifyModuleGateDesync` (tiết lưu 5s) -> gọi lại `GET /auth/me` cập nhật `enabledModules` -> ẩn tab & chặn route về `/module-unavailable`. | **Không** | Thông báo phân hệ đã được nhà trường tắt. |
| **HTTP 403** `TENANT_SUSPENDED` / `TENANT_AUTH_REVOKED` / `TENANT_MISMATCH` (hoặc `/auth/me` lệch `tenantId`/`userId`) | Khóa fail-closed tức thì, xóa phiên cục bộ & bộ đệm RAM (`OPS-NEW-014a`). | **Không** | Thông báo trường tạm ngưng hoặc phiên không còn hợp lệ. |
| **HTTP 404 / 410 / 501** (route chưa bật ở chế độ SaaS hoặc tính năng ngừng hỗ trợ, ví dụ `PATCH .../leave-requests/:id/cancel`) | Ánh xạ `NotFoundFailure` / `ModuleUnavailableFailure`; ẩn nút Thử lại vô ích trên `AppErrorState`. | **Không** | Báo rõ chức năng chưa được hỗ trợ trên máy chủ nhà trường. |
| **HTTP 409 / 422** (xung đột trạng thái đơn/điểm danh hoặc lỗi nghiệp vụ) | Ánh xạ `ConflictFailure` / `ValidationFailure`; giữ nguyên dữ liệu người dùng vừa nhập để kiểm tra/tải lại. | **Không** | Hiển thị thông điệp nghiệp vụ thân thiện + mã tương quan `requestId` nếu có. |
| **HTTP 426** hoặc mã lỗi `CLIENT_UPDATE_REQUIRED` / `API_VERSION_UNSUPPORTED` / `UPGRADE_REQUIRED` (`OPS-06`) | Ánh xạ `VersionIncompatibleFailure` (`_retryable = false`). | **Không** | Thông báo song ngữ VI/EN yêu cầu cập nhật phiên bản ứng dụng mới nhất. |
| **HTTP 429** (`Retry-After` delta-seconds hoặc HTTP-date) | `RetryPolicyInterceptor` chỉ đợi trên `GET` nếu `Retry-After` nằm trong tổng ngân sách deadline đọc; mutation không bao giờ retry. | Chỉ `GET` trong deadline | Thông báo thao tác quá nhanh, vui lòng thử lại sau ít giây. |
| **HTTP 503** `MAINTENANCE_MODE` | Phát `SessionEvents.notifyMaintenance` hiển thị `_MaintenanceOverlayBanner` toàn cục, không retry bão request. | **Không** | Banner thông báo hệ thống nhà trường đang bảo trì kèm nút kiểm tra lại thủ công. |
| **Timeout / Mất mạng khi gửi Mutation (`POST`/`PUT`/`PATCH`/`DELETE`)** | `TimeoutFailure(isMutation: true)` + giữ `Idempotency-Key` gắn chặt với SHA-256 body (`AUD-06`). | **Tuyệt đối không** | Hiển thị `AppUnknownWriteState` hướng dẫn tải lại xác minh kết quả trước khi gửi lại. |
