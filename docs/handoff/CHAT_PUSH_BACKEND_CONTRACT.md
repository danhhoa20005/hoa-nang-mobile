# KINDEXA — TÀI LIỆU BÀN GIAO BACKEND: HỢP ĐỒNG API, PAYLOAD, FID, TRANSACTIONAL OUTBOX, REALTIME & KIỂM DUYỆT CHAT

**Phiên bản:** `1.2` | **Ngày cập nhật:** `09/12/2026`  
**Đối tượng nhận bàn giao:** Backend Team, Infra/DevOps, Security/DPO, Product & QA Lead  
**Trạng thái:** **ĐÃ TRIỂN KHAI FULL-STACK TRONG MONOREPO (`backend/` + `mobile/`); CHỜ CẤP FIREBASE/APNS CLOUD ĐỂ BẬT PRODUCTION**  
**Đối chiếu Mobile & Backend (`M2/M3 — Full-Stack Wired`):** Flutter `3.47.9` / Dart `3.13.7`, `firebase_core 5.2.0`, `firebase_messaging 17.1.0` (chế độ **FID**), `HttpPushDeviceBindingGateway` + `schoolPushRoutes.js`, `PushPayloadParser` (`v = "1"`), `schoolChatRoutes.js` / `schoolPrincipalModerationRoutes.js` và seam `ChatThreadExternalInvalidated`.

> **NGUYÊN TẮC BẤT BIẾN GIỮA MOBILE & BACKEND:**
> 1. **Đồng bộ 100% Route Thật (`MTEST-07`):** Mọi đường dẫn trong `lib/core/network/api_endpoints.dart` (`/push/devices/current`, `/push/devices/:id`, `/chat/reports`, `/chat/blocks`, `/chat/blocks/:id`) đều khớp trực tiếp 1:1 với `backend/src/saas/routes/`. Khi chưa truyền `FCM_ENABLED=true && FCM_PROD_APPROVED=true`, Mobile giữ mặc định ở `UnavailablePushDeviceBindingGateway` (`backendBindingStatus = unavailable`, `0` request FCM ngầm).
> 2. **REST API là Nguồn sự thật duy nhất (Single Source of Truth):** Mọi nội dung tin nhắn, danh sách hội thoại, trạng thái đã đọc, hộp thư thông báo và dữ liệu học sinh đều chỉ đọc từ REST API có kiểm quyền JWT + RBAC. FCM Push và Realtime WebSocket/SSE **chỉ đóng vai trò tín hiệu báo có cập nhật (`invalidation signal`)**.
> 3. **Không chứa PII trẻ em trong Push Payload:** Cả khối `notification` lẫn `data` gửi qua FCM/APNs tuyệt đối không chứa tên trẻ, lớp, nội dung chat, sức khỏe, học phí hay mã OTP đón trả.

---

## 1. Hằng số Định danh Ứng dụng & Cấu hình Native đã Khóa trên Mobile

| Hạng mục | Giá trị đã khóa trên Mobile | Yêu cầu bắt buộc phía Backend / Infra |
|---|---|---|
| Android `applicationId` | `vn.kindexa.app` | Khai báo chính xác trong dự án Firebase **Dev/Staging** và dự án Firebase **Production** (bắt buộc tách riêng 2 project độc lập) |
| iOS `PRODUCT_BUNDLE_IDENTIFIER` | `vn.kindexa.app` | Khác kiểu chữ với Android (`schoolMobile` vs `school_mobile`); đăng ký đúng trên Apple Developer Program (**Organization**) và Firebase iOS App |
| iOS Deployment Target & Signing | `iOS 15.0+` | Phải ký bằng Apple Developer Team chính thức có quyền `Push Notifications` (`aps-environment`) và tải **APNs Auth Key (`.p8`)** trực tiếp lên Firebase Console *(Lưu ý: Personal Team miễn phí `8PH76Z79P7` hiện tại trên máy dev không được Apple cấp `aps-environment` và `.p8`)* |
| Chế độ định danh thiết bị (`MF-15`) | **`FID` (`registrationKind: "fid"`)** | Mobile chỉ dùng `FirebaseMessaging.instance.register()` / `onRegistered` / `unregister()`, bật `firebase_messaging_installation_id_enabled=true` & `FirebaseMessagingInstallationIdEnabled=true`, **0** lời gọi `getToken()` legacy |
| Auto-Init & Analytics mặc định | **TẮT (`false`)** | `firebase_messaging_auto_init_enabled=false`, `firebase_analytics_collection_enabled=false`, `FirebaseMessagingAutoInitEnabled=false`; không thu thập `AD_ID` |
| Android Notification Channels | `hn_chat_v1`, `hn_general_v1` | Kênh mặc định trong `AndroidManifest.xml`: `hn_general_v1`; small icon đơn sắc: `@drawable/ic_stat_kindexa`; `VISIBILITY_PRIVATE` |
| iOS Notification Category | `KINDEXA_PRIVATE` | Bật `.hiddenPreviewsShowTitle` khi khóa máy; `AppDelegate.swift` tự chặn banner hệ thống trùng ở foreground khi gói tin chứa `gcm.message_id` |

---

## 2. Thống nhất Hợp đồng REST API (Dưới tiền tố `/api/v1`)

### 2.1. Bảng phân định API hiện hữu (Giữ nguyên 100%) và API Backend cần bổ sung

| Phân nhóm | Phương thức & Đường dẫn (sau `/api/v1`) | Trạng thái hiện tại | Vai trò trong kiến trúc |
|---|---|---|---|
| Chat REST (Giữ nguyên) | `GET /chat/contacts`, `GET /chat/unread`, `GET/POST /chat/conversations`, `GET /chat/conversations/:id`, `GET/POST /chat/conversations/:id/messages`, `PATCH/DELETE /chat/conversations/:id/messages/:msgId`, `POST /chat/conversations/:id/read`, `POST /chat/conversations/:id/archive` | **Đang hoạt động** | Nguồn sự thật duy nhất của luồng nhắn tin PH–GV (chỉ 2 vai trò `parent` và `teacher`) |
| Hộp thư REST (Giữ nguyên) | `GET /notifications`, `PATCH /notifications/:id/read`, `POST /notifications/read-all` | **Đang hoạt động** | Nguồn sự thật duy nhất cho badge chuông thông báo của cả 7 vai trò |
| Capability phiên (`M3`) | Mở rộng response `POST /auth/login` và `GET /auth/me` | **Backend bổ sung** | Công bố cờ `pushCapability` theo trường/môi trường |
| Liên kết thiết bị (`M3`) | `PUT /push/devices/current` | **Backend bổ sung** | Upsert idempotent + rebind nguyên tử FID cho phiên đăng nhập hiện hành |
| Thu hồi thiết bị (`M3`) | `DELETE /push/devices/:bindingId` | **Backend bổ sung** | Thu hồi liên kết FID khi người dùng tắt push hoặc đăng xuất |
| Vé kết nối Realtime (`M3+`) | `POST /realtime/ticket` + `WSS /realtime/ws` | **Tùy chọn nâng cấp** | Cấp vé dùng 1 lần (60 giây) để mở WebSocket/SSE không lộ JWT trên URL |
| Kiểm duyệt Chat UGC (`M4`) | `POST /chat/reports`, `POST /chat/blocks`, `DELETE /chat/blocks/:blockedUserId`, `GET/PATCH /principal/chat-reports*` | **Bắt buộc nếu bật Chat trên Store (`HN-009`)** | Đáp ứng Apple App Store Guideline 1.2 & Google Play UGC Policy |

### 2.2. Công bố `pushCapability` trong `/api/v1/auth/login` và `/api/v1/auth/me`

Nếu trường hoặc môi trường chưa mở dịch vụ push, Server trả `enabled: false` (hoặc lược bỏ trường này — Mobile mặc định hiểu là `enabled: false`):

```json
{
  "pushCapability": {
    "enabled": true,
    "registrationKind": "fid",
    "contractVersion": "1",
    "realtimeEnabled": false,
    "moderationEnabled": false
  }
}
```

### 2.3. Upsert & Rebind Thiết bị Hiện tại (`PUT /api/v1/push/devices/current`)

- **Xác thực & Zero-Trust Multi-Tenant:** Bắt buộc Bearer JWT hợp lệ. Backend **chỉ** lấy `tenantId`, `userId`, `role`, `sessionId` từ context JWT đã xác thực (`req.user` / `req.tenant`), **tuyệt đối không nhận** `tenantId` hay `userId` từ body.
- **Quy tắc Nhiều thiết bị & Dùng chung thiết bị (Atomic Rebind — P0):**
  1. **Một tài khoản — nhiều thiết bị:** Một Phụ huynh đăng nhập trên điện thoại và iPad sẽ có 2 bản ghi `active` với 2 `registrationId` (FID) khác nhau; cả hai cùng nhận thông báo hợp lệ.
  2. **Một FID — tối đa một chủ sở hữu đang hoạt động:** Trong cùng một `firebaseEnv` (`dev` / `staging` / `prod`), một `registrationId` tại một thời điểm chỉ được ở trạng thái `active` cho **duy nhất 1 cặp `(tenantId, userId)`**. Nếu Tài khoản B gọi `PUT /api/v1/push/devices/current` với cùng `registrationId` từng gắn cho Tài khoản A (kể cả khi A đăng xuất lúc mất mạng chưa kịp gọi `DELETE`), Backend phải **thu hồi nguyên tử trong cùng transaction** toàn bộ bản ghi `active` cũ của `registrationId` đó (`status = "revoked"`, `revokedReason = "rebound_to_new_session"`) trước khi ghi bản ghi `active` cho B.

**Request Body chuẩn:**

```json
{
  "registrationKind": "fid",
  "registrationId": "f3k9mP2xQ8vL1nR4tY7wZ0",
  "platform": "android",
  "appVersion": "0.2.0+2",
  "locale": "vi",
  "notificationsAuthorized": true,
  "channels": {
    "chat": true,
    "school": true
  }
}
```

**Response `200 OK` / `201 Created`:**

```json
{
  "success": true,
  "data": {
    "bindingId": "bnd_01JEXAMPLEOPAQUEID",
    "status": "active",
    "registrationKind": "fid",
    "updatedAt": "2026-12-07T07:00:00.000Z",
    "leaseExpiresAt": "2026-12-21T07:00:00.000Z"
  }
}
```

### 2.4. Thu hồi Thiết bị (`DELETE /api/v1/push/devices/:bindingId`) & Thu hồi Tự động phía Server

- **`DELETE /api/v1/push/devices/:bindingId`:** Chỉ cho phép thu hồi khi bản ghi có `bindingId` khớp đúng `tenantId` và `userId` của JWT hiện tại. Phải **idempotent**: nếu bản ghi đã `revoked` trước đó thì vẫn trả `200 OK` (`{ "success": true, "data": { "status": "revoked" } }`). Nếu `bindingId` thuộc người dùng khác, trả `404 BINDING_NOT_FOUND` (không tiết lộ sự tồn tại).
- **5 sự kiện Backend bắt buộc tự động thu hồi binding (không chờ Mobile gọi `DELETE`):**
  1. `POST /api/v1/auth/logout` thu hồi ngay binding gắn với `sessionId` vừa đăng xuất.
  2. Đổi mật khẩu, đặt lại mật khẩu, khóa tài khoản hoặc đổi vai trò nhân sự → thu hồi toàn bộ binding của `userId`.
  3. Trường bị tạm ngưng (`TENANT_SUSPENDED`) hoặc tắt module `chat` / `notifications` → chặn gửi ngay cho phân hệ tương ứng.
  4. Hủy liên kết Phụ huynh – Học sinh hoặc chuyển lớp Giáo viên → kiểm tra lại quyền nhận ở thời điểm phát sự kiện (không bao giờ cache danh sách FID theo học sinh/lớp mà không đối chiếu quyền hiện hành).
  5. Quá hạn thuê bao (`leaseExpiresAt`, khuyến nghị `14–30` ngày không có `lastSeenAt` mới) hoặc FCM trả `UNREGISTERED` → chuyển `status = "expired"` / `"unregistered"`.

### 2.5. Thiết kế Mongoose Schema & Chỉ mục Đề xuất cho `PushDeviceBinding`

```javascript
// Gợi ý schema chuẩn cho Backend MongoDB/Mongoose (không chứa PII trẻ em)
// Lưu ý bảo mật log: ẩn trường registrationId trong toJSON / logger serializer.
{
  bindingId:        { type: String, required: true, unique: true, index: true }, // "bnd_<ulid>"
  firebaseEnv:      { type: String, enum: ['dev', 'staging', 'prod'], required: true },
  tenantId:         { type: ObjectId, required: true, index: true },
  userId:           { type: ObjectId, required: true, index: true },
  role:             { type: String, required: true },
  sessionId:        { type: String, index: true },
  registrationKind: { type: String, enum: ['fid'], required: true },
  registrationId:   { type: String, required: true }, // FID do SDK FCM cấp
  registrationHash: { type: String, required: true }, // SHA-256(firebaseEnv + ':' + registrationId) phục vụ tra cứu/log an toàn
  platform:         { type: String, enum: ['android', 'ios'], required: true },
  appVersion:       { type: String, required: true },
  locale:           { type: String, enum: ['vi', 'en'], default: 'vi' },
  notificationsAuthorized: { type: Boolean, default: true },
  channels: {
    chat:   { type: Boolean, default: true },
    school: { type: Boolean, default: true },
  },
  status:           { type: String, enum: ['active', 'revoked', 'unregistered', 'expired'], default: 'active' },
  revokedReason:    { type: String, default: null },
  lastSeenAt:       { type: Date, required: true },
  leaseExpiresAt:   { type: Date, required: true },
  purgeAfterAt:     { type: Date, required: true } // TTL index xóa hẳn sau 30 ngày kể từ khi revoked/expired
}
```

**3 chỉ mục bắt buộc:**
1. **Partial Unique Index chống trùng chủ sở hữu FID:**  
   `{ firebaseEnv: 1, registrationHash: 1 }` với `unique: true, partialFilterExpression: { status: 'active' }` — đảm bảo ở cấp độ cơ sở dữ liệu rằng 1 FID không bao giờ thuộc 2 tài khoản `active` cùng lúc.
2. **Fan-out Index tra cứu thiết bị người nhận:**  
   `{ tenantId: 1, userId: 1, status: 1, leaseExpiresAt: 1 }`.
3. **Retention TTL Index dọn rác tự động:**  
   `{ purgeAfterAt: 1 }` với `expireAfterSeconds: 0`.

### 2.6. Bảng Mã lỗi HTTP Thống nhất

| HTTP Status | `errorCode` | Ý nghĩa | Xử lý phía Mobile |
|---|---|---|---|
| `200` / `201` | — | Liên kết hoặc thu hồi thành công | Cập nhật `backendBindingStatus = linked` (hoặc `unlinked` sau `DELETE`) |
| `400` | `INVALID_REGISTRATION_PAYLOAD` | Thiếu `registrationKind: "fid"` hoặc `registrationId` sai định dạng | Đặt `failure`, không tự retry cho tới khi FID thay đổi |
| `401` | `UNAUTHORIZED` / `TOKEN_EXPIRED` | Phiên hết hạn | `AuthInterceptor` đăng xuất sạch, xóa state push trong RAM |
| `403` | `MODULE_DISABLED_BY_SUPERADMIN` / `PUSH_DISABLED` | Trường/phân hệ không bật push | Đặt `unlinked`, không retry |
| `404` | `BINDING_NOT_FOUND` | Không tìm thấy `bindingId` thuộc user hiện tại | Khi `DELETE`: coi như đã thu hồi; khi `PUT`: giữ `unavailable` |
| `409` | `REGISTRATION_CONFLICT` | Xung đột giao dịch đồng thời khi rebind | Không lặp vô hạn; đồng bộ lại ở lần resume/phiên kế tiếp |
| `429` | `RATE_LIMITED` | Vượt ngưỡng gọi cập nhật thiết bị | Tôn trọng header `Retry-After` |
| `5xx` / Timeout | `SERVER_ERROR` | Lỗi tạm thời hoặc đứt mạng | Đặt `failure`, **cấm tự động retry `PUT`/`DELETE` mù** |

---

## 3. Đặc tả Chế độ `FID` & Giao thức Gửi FCM HTTP v1

### 3.1. Tại sao dùng duy nhất `FID` (`registrationKind: "fid"`)
- Trên `firebase_messaging ^17.1.0`, API `getToken()` / `deleteToken()` / `onTokenRefresh` truyền thống đã bị đánh dấu **deprecated** để chuyển sang cơ chế **Firebase Installation ID (`FID`)** qua `register()` / `unregister()` / `onRegistered` / `onUnregistered`.
- Mobile đã khóa cứng **100% chế độ FID** để không sinh hai vòng đời định danh song song, không giữ token mồ côi sau khi đăng xuất và khớp trực tiếp với bản kê khai `NSPrivacyCollectedDataTypeDeviceID` trong `PrivacyInfo.xcprivacy`.

### 3.2. Xác thực & Endpoint FCM HTTP v1 phía Backend
- **Cấm tuyệt đối** Legacy FCM HTTP / XMPP API và Legacy Server Key.
- Sử dụng **Google OAuth 2.0 Access Token** ngắn hạn cấp từ Service Account hoặc Workload Identity Federation với quyền IAM tối thiểu chỉ gồm `cloudmessaging.messages.create` (`Firebase Cloud Messaging API Admin`).
- **Endpoint gửi:** `POST https://fcm.googleapis.com/v1/projects/<FIREBASE_PROJECT_ID>/messages:send`
- **Cấm dùng FCM Topic công khai** (`topic: "class_..."`, `"student_..."`, `"tenant_..."`): mọi thông báo của trường mầm non đều phải gửi đơn chiếc (unicast/batch HTTP v1) tới danh sách `registrationId` đang `active` và còn hạn `leaseExpiresAt` sau khi Server đã kiểm tra RBAC.
- **Lưu ý tương thích SDK Admin / HTTP v1 cho FID:** Backend cần dùng phiên bản `firebase-admin` (Node.js) mới nhất hỗ trợ trường đích FID của FCM HTTP v1 (hoặc truyền đúng trường đích cài đặt theo tài liệu phát hành FCM HTTP v1 cho FID khi dự án Firebase Dev được cấp) và kiểm chứng trực tiếp bằng `FTEST-01..08` / `BTEST-01` trước khi mở cờ `pushCapability.enabled = true`.

### 3.3. Quy tắc Xử lý Phản hồi Lỗi từ FCM HTTP v1

| Mã lỗi FCM HTTP v1 | Hành động bắt buộc của Outbox Worker phía Backend |
|---|---|
| `200 OK` (`name: "projects/.../messages/..."`) | Đánh dấu bản ghi gửi thành công, cập nhật `deliveredToFcmAt` |
| `404 UNREGISTERED` | Chuyển ngay `PushDeviceBinding.status = "unregistered"`, **không retry** cho FID này |
| `400 INVALID_ARGUMENT` | Ghi nhận lỗi cấu hình/định dạng (ẩn FID thô), đánh dấu `dead_letter`, cảnh báo kỹ thuật, **không retry** |
| `401 UNAUTHENTICATED` / `403 SENDER_ID_MISMATCH` | Nếu lỗi từng FID (`SENDER_ID_MISMATCH` do FID khác project): đánh dấu binding `revoked`; nếu lỗi chứng chỉ OAuth2 Server: giữ job chờ làm mới OAuth2 token + cảnh báo P1 |
| `429 QUOTA_EXCEEDED` | Tôn trọng `Retry-After`, lùi lịch bằng exponential backoff + jitter |
| `500 INTERNAL` / `503 UNAVAILABLE` | Retry có giới hạn bằng exponential backoff + jitter cho tới `expiresAt` của sự kiện |

---

## 4. Cấu trúc Payload Chuẩn (`v = "1"`) & Bảng Sự kiện Nghiệp vụ

### 4.1. Danh mục Dữ liệu CẤM Tuyệt đối trong Payload
Payload gửi sang Google FCM / Apple APNs (`notification` lẫn `data`) **KHÔNG BAO GIỜ** được chứa:
1. Họ tên trẻ, biệt danh, mã học sinh, ngày sinh, ảnh, tên lớp, địa chỉ trường;
2. Tình trạng sức khỏe, dị ứng, cân nặng/chiều cao, ghi chú ăn/ngủ/vệ sinh;
3. **Mã OTP đón trả 6 số**, mã QR đón trả, thông tin CCCD/SĐT người đón;
4. Số tiền học phí, công nợ, lương thưởng nhân sự;
5. Nội dung tin nhắn Chat hoặc tên người gửi;
6. JWT, mật khẩu, hoặc bất kỳ URL đầy đủ nào (`https://...`, `javascript:...`).

### 4.2. Wire Payload Mẫu Gửi qua FCM HTTP v1

```json
{
  "message": {
    "notification": {
      "title": "Kindexa",
      "body": "Bạn có tin nhắn mới từ nhà trường. Mở ứng dụng để xem."
    },
    "data": {
      "v": "1",
      "type": "chat.message.created",
      "eventId": "evt_01JEXAMPLE9K4M2P8R7V6W5X4Z",
      "conversationId": "65f000000000000000000042",
      "tenantId": "65e000000000000000000001",
      "expiresAt": "2026-12-07T07:30:00.000Z"
    },
    "android": {
      "priority": "HIGH",
      "ttl": "1800s",
      "notification": {
        "channel_id": "hn_chat_v1",
        "icon": "ic_stat_kindexa",
        "visibility": "PRIVATE",
        "tag": "hn_chat_65f000000000000000000042"
      }
    },
    "apns": {
      "headers": {
        "apns-push-type": "alert",
        "apns-priority": "10",
        "apns-expiration": "1796628600",
        "apns-collapse-id": "hn_chat_65f000000000000000000042"
      },
      "payload": {
        "aps": {
          "alert": {
            "title": "Kindexa",
            "body": "Bạn có tin nhắn mới từ nhà trường. Mở ứng dụng để xem."
          },
          "sound": "default",
          "category": "KINDEXA_PRIVATE",
          "thread-id": "hn_chat_65f000000000000000000042"
        }
      }
    }
  }
}
```

**Bản địa hóa nội dung generic theo `PushDeviceBinding.locale`:**
- Nhóm `chat.*`:
  - `vi`: Tiêu đề `"Kindexa"` — Nội dung `"Bạn có tin nhắn mới. Mở ứng dụng để xem chi tiết."`
  - `en`: Tiêu đề `"Kindexa"` — Nội dung `"You have a new message. Open the app to view details."`
- Nhóm sự kiện trường học còn lại:
  - `vi`: Tiêu đề `"Kindexa"` — Nội dung `"Bạn có cập nhật mới từ nhà trường. Mở ứng dụng để xem."`
  - `en`: Tiêu đề `"Kindexa"` — Nội dung `"You have a new school update. Open the app to view."`

### 4.3. Bảng Danh mục Sự kiện, Kênh, TTL & Đích Điều hướng An toàn

| Mã `type` (`v = "1"`) | Kênh Android | TTL (`expiresAt`) khuyến nghị | Người nhận hợp lệ (do Server lọc RBAC) | Hành vi Mobile đã lập trình sẵn (`PushPayloadParser`) |
|---|---|---|---|---|
| `chat.message.created` | `hn_chat_v1` | `30 phút` (`1800s`) | Chỉ thành viên đối phương trong cuộc trò chuyện (không gửi cho người vừa gửi; không gửi nếu cặp user đã bị block `HN-009`) | Đang mở đúng hội thoại: gộp tải REST, không bật banner trùng. Chạm từ nền: gọi `GET /api/v1/chat/conversations/:id` xác minh quyền rồi mở thread |
| `chat.refresh` | `hn_chat_v1` | `30 phút` (`1800s`) | Bên đối thoại có thay đổi danh sách hội thoại | Đồng bộ `/chat/unread` qua REST; khi chạm mở `/parent/messages` hoặc `/teacher/messages` |
| `notification.refresh` | `hn_general_v1` | `2 giờ` (`7200s`) | Tài khoản có thông báo mới trong `/notifications` | Đồng bộ badge chuông qua REST; khi chạm mở hộp thư `/<role>/notifications` |
| `pickup.updated` | `hn_general_v1` | **`10 phút` (`600s`)** | Phụ huynh / GV phụ trách lớp / Bảo vệ trực cổng liên quan bước bàn giao | TTL ngắn chống báo trễ gây hiểu nhầm; **cấm đính kèm OTP**; khi chạm mở màn Đón trả đúng vai trò (nhân sự hỗ trợ mở `/guard/home`) |
| `attendance.updated` | `hn_general_v1` | `1 giờ` (`3600s`) | Phụ huynh được liên kết hợp lệ với học sinh | Đồng bộ REST; khi chạm mở `/parent/attendance` |
| `care.updated` | `hn_general_v1` | `2 giờ` (`7200s`) | Phụ huynh có quyền xem sổ chăm sóc bé | Đồng bộ REST; khi chạm mở `/parent/care` |
| `leave.requested` | `hn_general_v1` | `2 giờ` (`7200s`) | GV lớp (chỉ xem) + Hiệu trưởng/Hiệu phó (duyệt) | GV mở `/teacher/leave-requests`; Hiệu phó mở `/principal/approvals`; Hiệu trưởng mở `/principal/operations` |
| `leave.reviewed` | `hn_general_v1` | `4 giờ` (`14400s`) | Phụ huynh tạo đơn xin nghỉ | Mở `/parent/leave-requests` |
| `tuition.updated` | `hn_general_v1` | `12 giờ` (`43200s`) | Phụ huynh có quyền xem học phí của bé | Mở `/parent/tuition` (chỉ tra cứu hóa đơn, không có cổng thanh toán online) |
| `announcement.published` | `hn_general_v1` | `12 giờ` (`43200s`) | Phụ huynh / GV thuộc phạm vi trường hoặc lớp | Mở Bảng tin lớp hoặc Hộp thư thông báo |
| `staff.notice` | `hn_general_v1` | `12 giờ` (`43200s`) | Nhân sự nội bộ thuộc đúng trường & vai trò | Mở `/<role>/internal-notices` |

---

## 5. Đặc tả Kiến trúc Transactional Outbox (Đảm bảo Nhất quán Nghiệp vụ)

### 5.1. Nguyên tắc Vàng: Không Bao Giờ Gọi FCM Trực tiếp Trong Request Nghiệp vụ
Nếu Giáo viên lưu điểm danh, xác nhận đón trả hoặc gửi tin nhắn mà Server gọi thẳng sang `fcm.googleapis.com` trong luồng HTTP request:
- Khi mạng Google chậm sẽ làm treo thao tác của Giáo viên và gây timeout `DeliveryState.unknown`;
- Khi transaction MongoDB bị rollback sau khi đã lỡ bắn FCM sẽ sinh **thông báo ma** (Mobile mở app không thấy dữ liệu).

Do đó, Backend **bắt buộc dùng mẫu Transactional Outbox**:

### 5.2. Luồng Ghi & Phát qua Outbox
1. **Bước 1 — Ghi cùng Transaction MongoDB:** Trong cùng `ClientSession` / transaction với thao tác ghi `ChatMessage`, `Notification`, `Attendance` hoặc `Pickup`, Server chèn 1 bản ghi vào collection `push_outbox_events` với `eventId = "evt_<ulid>"`.
2. **Bước 2 — Trả Response Ngay cho Mobile:** Ngay khi transaction MongoDB commit thành công, API trả `200/201` cho Mobile. **Mọi sự cố của tầng FCM tuyệt đối không bao giờ làm hỏng hay rollback nghiệp vụ nhà trường.**
3. **Bước 3 — Outbox Worker Xử lý Bất đồng bộ:**
   - Worker nhận tín hiệu từ MongoDB Change Stream (kèm quét định kỳ mỗi `2–5s` cho các bản ghi mồ côi) và claim nguyên tử bằng `findOneAndUpdate`:
     - Điều kiện: `status: 'pending'`, `nextAttemptAt <= now`, `expiresAt > now`.
     - Cập nhật: `status: 'processing'`, `lockedUntil: now + 30s`, `attempts: attempts + 1`.
   - Nếu `now >= expiresAt`: chuyển thẳng sang `status: 'expired_skipped'` (không gửi thông báo đã hết hạn).
   - Tại thời điểm xử lý, Worker truy vấn danh sách `PushDeviceBinding` đang `status: 'active'` và `leaseExpiresAt > now` của danh sách `recipientUserIds` **sau khi kiểm tra lại trạng thái `tenant.status === 'active'`, `enabledModules`, trạng thái tài khoản user và bảng `chat_blocks`**.
4. **Bước 4 — Retry Có Giới hạn & Dead-Letter:**
   - Lịch backoff cho lỗi tạm thời (`429`, `5xx`, lỗi mạng): lần 1 `+5s`, lần 2 `+20s`, lần 3 `+60s`, lần 4 `+180s`, lần 5 `+600s` (cộng jitter ngẫu nhiên `0–20%`).
   - Sau tối đa `5` lần thử thất bại hoặc quá `expiresAt`: chuyển `status: 'dead_letter'`, lưu mã lỗi đã ẩn FID để vận hành giám sát, không lặp vô tận.
   - Giữ cùng `eventId` ở mọi lần retry để bộ `PushEventDeduplicator` trên Mobile tự động khử trùng nếu một số thiết bị nhận lặp.

### 5.3. Schema Đề xuất cho `push_outbox_events`

```javascript
{
  eventId:          { type: String, required: true, unique: true }, // "evt_<ulid>"
  tenantId:         { type: ObjectId, required: true, index: true },
  type:             { type: String, required: true },               // Mã sự kiện Mục 4.3
  recipientUserIds: [{ type: ObjectId, required: true }],           // Người nhận đã tính RBAC lúc ghi
  scopeHints: {
    conversationId: { type: String, default: null },                // 24-hex ObjectId (không PII)
    notificationId: { type: String, default: null },
    studentId:      { type: String, default: null }                 // Chỉ dùng làm negative hint
  },
  status:           { type: String, enum: ['pending', 'processing', 'sent', 'expired_skipped', 'dead_letter'], default: 'pending' },
  attempts:         { type: Number, default: 0 },
  nextAttemptAt:    { type: Date, required: true, index: true },
  lockedUntil:      { type: Date, default: null },
  expiresAt:        { type: Date, required: true },
  lastErrorCode:    { type: String, default: null },
  purgeAfterAt:     { type: Date, required: true }                  // TTL xóa tự động sau 7 ngày
}
```

---

## 6. Hợp đồng Nâng cấp Realtime (`MF-26` — Tùy chọn sau `M3`)

Mobile đã cài sẵn sự kiện `ChatThreadExternalInvalidated` (`MF-25`) trong `ChatThreadBloc` để gộp mượt với bộ Polling hiện hữu. Khi Backend triển khai Realtime, hai bên thống nhất giao thức sau:

1. **Cấp vé Kết nối Ngắn hạn (`POST /api/v1/realtime/ticket`) — Cấm JWT trên Query URL:**
   - Mobile gọi `POST /api/v1/realtime/ticket` bằng Bearer JWT chuẩn.
   - Server trả vé ngẫu nhiên dùng **1 lần duy nhất**, hết hạn sau **`60 giây`**:
     ```json
     {
       "success": true,
       "data": {
         "ticket": "rtt_01JEXAMPLEOPAQUEONEUSE",
         "wsUrl": "wss://api.hoanang.vn/api/v1/realtime/ws",
         "expiresInSeconds": 60
       }
     }
     ```
   - Mobile mở kết nối `wss://api.hoanang.vn/api/v1/realtime/ws?ticket=rtt_...` (hoặc truyền header `Authorization` trên native WebSocket client). Server tiêu hủy ticket ngay khi bắt tay thành công.
2. **Kiểm quyền Subscription & Thu hồi Giữa phiên:**
   - Gói tin client đăng ký theo dõi hội thoại: `{ "op": "subscribe", "topic": "chat.conversation", "conversationId": "<24hex>" }`. Server kiểm tra `GET` quyền đọc hội thoại đúng như REST; nếu không đủ quyền trả `{ "op": "error", "code": "FORBIDDEN" }`.
   - Khi JWT hết hạn, người dùng bị khóa, đổi vai trò hoặc Superadmin tắt module `chat`: Server đẩy `{ "op": "session.revoked", "reason": "MODULE_DISABLED" }` và đóng socket với mã `4401` / `4403`.
3. **Định dạng Sự kiện Server Đẩy Xuống & Đối soát Cursor:**
   ```json
   {
     "op": "event",
     "v": "1",
     "type": "chat.message.created",
     "eventId": "evt_01JEXAMPLE9K4M2P8R7V6W5X4Z",
     "conversationId": "65f000000000000000000042",
     "cursor": "2026-12-07T07:05:12.340Z_65f000000000000000000099"
   }
   ```
   - Mobile **không cần** tin payload đầy đủ từ socket: khi nhận `chat.message.created` / `chat.message.updated` / `chat.read.updated`, Mobile kích hoạt `ChatThreadExternalInvalidated` để đồng bộ qua REST `GET /chat/conversations/:id/messages` (khử trùng theo `message.id` và sắp xếp `createdAt` đã đạt chuẩn `MTEST-20`).
   - Heartbeat ping/pong mỗi `25s`; giới hạn tối đa `3` kết nối đồng thời / tài khoản; khi mất kết nối WebSocket, Mobile **tự động kích hoạt lại Polling foreground có backoff** mà không làm gián đoạn trải nghiệm.

---

## 7. Hợp đồng Kiểm duyệt Nội dung Chat UGC (`MF-29` / Điều kiện Phát hành `HN-009`)

Để phát hành bản có bật Chat 1:1 giữa Phụ huynh và Giáo viên lên **Apple App Store (Guideline 1.2 — User-Generated Content)** và **Google Play (UGC Policy)**, Backend & Product cần chốt 1 trong 2 phương án trước mốc `M4`:

### Phương án A — Cung cấp Đầy đủ API Báo cáo, Chặn Chat & Hàng đợi Kiểm duyệt (Khuyến nghị)

1. **Báo cáo Tin nhắn / Hội thoại Vi phạm (`POST /api/v1/chat/reports`):**
   - **Quyền gọi:** `parent` hoặc `teacher` là thành viên hợp pháp của `conversationId`.
   - **Request Body:**
     ```json
     {
       "conversationId": "65f000000000000000000042",
       "messageId": "65f000000000000000000099",
       "reason": "harassment",
       "note": "Ngôn từ không phù hợp trong trao đổi."
     }
     ```
     *(`reason` thuộc tập đóng: `harassment`, `inappropriate_content`, `spam_or_scam`, `privacy_violation`, `other`; giới hạn `note <= 500` ký tự; idempotent theo `(reporterUserId, conversationId, messageId)`).*
   - **Hành vi Server:** Chụp bản sao bằng chứng bất biến (`messageSnapshot` tại thời điểm báo cáo để đối phương xóa tin cũng không mất bằng chứng kiểm duyệt), đưa vào hàng đợi của Ban Giám hiệu (`Principal` / School Admin) của đúng trường, ghi `AuditLog`, trả `201 Created` với `reportId` và cam kết SLA xử lý trong vòng **`24 giờ`**.
2. **Chặn Luồng Chat Lạm dụng (`POST /api/v1/chat/blocks` & `DELETE /api/v1/chat/blocks/:blockedUserId`):**
   - **Request Body (`POST`):** `{ "blockedUserId": "<24hex>", "conversationId": "<24hex>", "reason": "harassment" }`.
   - **Quy tắc An toàn Trẻ em Đặc thù Mầm non (Bắt buộc):**
     - Khi cặp PH–GV đang ở trạng thái `blocked`: Server từ chối `POST /chat/conversations/:id/messages` với `403 CHAT_CONVERSATION_BLOCKED`, ẩn luồng khỏi danh sách nhắn tin hoạt động và **không phát bất kỳ push `chat.*` nào** từ người bị chặn sang người chặn.
     - **TUYỆT ĐỐI KHÔNG CHẶN** các thông báo vận hành & an toàn bắt buộc của đứa trẻ ngoài Chat (điểm danh, đón trả trẻ, cảnh báo sức khỏe/dị ứng, sổ chăm sóc lớp, thông báo chính thức toàn trường) và tự động gửi thông báo nội bộ cho Ban Giám hiệu để phân công Giáo viên/văn phòng tiếp nhận kênh liên lạc thay thế cho Phụ huynh.
3. **Hàng đợi Xử lý cho Ban Giám hiệu (`GET /api/v1/principal/chat-reports` & `PATCH /api/v1/principal/chat-reports/:id/resolve`):**
   - Cho phép Hiệu trưởng xem báo cáo trong phạm vi `tenantId` của trường mình, gỡ tin vi phạm, khóa quyền nhắn tin của tài khoản lạm dụng và lưu biên bản xử lý.

### Phương án B — Khóa Tạm thời Phân hệ Chat cho Đợt Phát hành Store Đầu tiên
- Nếu Backend chưa kịp triển khai Phương án A, Server tắt `chat` trong `tenant.enabledModules` cho môi trường Store Production. Mobile đã có sẵn cơ chế ẩn hoàn toàn tab Tin nhắn, tắt đăng ký push Chat, chặn route `/parent/messages*` & `/teacher/messages*` sang `/module-unavailable` (`MTEST-17`) mà không cần sửa lại kiến trúc.

---

## 8. Ma trận Nghiệm thu Staging (`BTEST-01..12`) & Gói Bàn giao Ngược sang Mobile

### 8.1. 12 Kịch bản Nghiệm thu Bắt buộc trên Staging Tách biệt (Dữ liệu Giả lập Tenant A & Tenant B)

| Mã | Mức | Kịch bản kiểm chứng | Tiêu chí Đạt (Exit Criteria) |
|---|---|---|---|
| `BTEST-01` | P0 | Gọi `PUT /api/v1/push/devices/current` nhiều lần cho cùng `(userId, FID)` | Idempotent `200 OK`, chỉ có `1` bản ghi `active`, đúng `tenantId`/`userId` từ JWT |
| `BTEST-02` | P0 | 1 Phụ huynh đăng nhập trên 2 máy thật, GV gửi 1 tin nhắn | Cả 2 máy nhận generic push `v=1`, DB chỉ lưu 1 tin nhắn |
| `BTEST-03` | P0 | Điểm danh, sổ bé, đón trả, đơn nghỉ trên Staging | Push chỉ phát **sau** khi DB commit qua Outbox; hộp thư `/notifications` khớp `100%` |
| `BTEST-04` | P0 | Cách ly chéo Tenant A / Tenant B & học sinh gia đình khác cùng lớp | `0` push gửi chéo; cố gọi REST chi tiết trả `403`/`404` |
| `BTEST-05` | P0 | Đăng xuất A → đăng nhập B trên cùng máy | Atomic rebind thu hồi A ngay lập tức; sự kiện mới của A không còn gửi tới máy đó |
| `BTEST-06` | P0 | A bật chế độ máy bay khi đăng xuất hoặc bị khóa tài khoản từ xa | Server tự thu hồi theo phiên/lease; sự kiện mới của A không gửi tới thiết bị cũ |
| `BTEST-07` | P0 | Cố tình chèn `tenantId` lạ vào body hoặc gọi `DELETE` `bindingId` của người khác | Server bỏ qua `tenantId` giả và trả `404` cho `bindingId` khác chủ |
| `BTEST-08` | P0 | Xoay vòng FID mới hoặc gỡ cài đặt ứng dụng (`UNREGISTERED`) | Server cập nhật FID mới và tự chuyển FID cũ sang `unregistered` |
| `BTEST-09` | P0 | Cố tình ngắt kết nối Outbox Worker tới FCM khi GV lưu điểm danh | API điểm danh vẫn trả `200 OK`, dữ liệu & thông báo in-app lưu nguyên vẹn `100%` |
| `BTEST-10` | P0 | Gửi sự kiện trùng `eventId`, quá hạn `expiresAt` hoặc tắt module `chat` giữa phiên | Mobile khử trùng, bỏ đích quá hạn và chuyển hướng an toàn |
| `BTEST-11` | P0 | Kiểm chứng `POST /chat/reports` & `POST /chat/blocks` (hoặc khóa module `chat`) | Chặn chat & push chat ngay lập tức nhưng vẫn nhận đủ cảnh báo điểm danh/đón trả của trẻ |
| `BTEST-12` | P1 | (Khi bật Realtime) Mất mạng, kết nối lại bằng ticket mới, thu hồi quyền giữa phiên | Không lộ JWT trên URL, tự đồng bộ tin nhỡ qua REST và tự lùi về Polling khi đóng WSS |

### 8.2. Danh mục 9 Đầu mục Backend/Infra Bàn giao Lại cho Mobile để Mở Mốc `M3`

1. `projectId` Firebase riêng cho từng môi trường (`dev`, `staging`, `prod`) kèm file client `google-services.json` (`vn.kindexa.app`) và `GoogleService-Info.plist` (`vn.kindexa.app`) chuyển qua kênh nội bộ bảo mật.
2. Xác nhận đã gắn APNs Auth Key `.p8` của Apple Organization Team lên Firebase Console (không gửi file `.p8` cho Mobile và không đưa vào git).
3. Đường dẫn Staging đã triển khai cho `pushCapability`, `PUT /api/v1/push/devices/current`, `DELETE /api/v1/push/devices/:bindingId` kèm mẫu request/response thực tế đã che bí mật.
4. Xác nhận Outbox Worker gửi FCM HTTP v1 tương thích định danh **FID** (`registrationKind: "fid"`).
5. Bảng chốt các mã `type`, `expiresAt` (TTL) và bản dịch generic `vi`/`en`.
6. Tài khoản thử nghiệm tổng hợp (synthetic) trên Staging cho **Tenant A** và **Tenant B** (đủ vai trò Phụ huynh, Giáo viên, Hiệu trưởng, Hiệu phó, Bảo vệ).
7. Trích xuất log Server đã che PII/FID chứng minh ghi Outbox, gửi FCM HTTP v1 và thu hồi `UNREGISTERED` / `logout` hoạt động thực tế.
8. Hợp đồng triển khai Phương án A hoặc Phương án B cho `HN-009` (Kiểm duyệt UGC Chat) và tùy chọn Realtime `POST /api/v1/realtime/ticket`.
9. Văn bản phê duyệt của DPO / Pháp chế cho khai báo `Firebase Installation ID` trên Apple App Privacy, Google Play Data Safety và hồ sơ tuân thủ Luật Bảo vệ dữ liệu cá nhân.
