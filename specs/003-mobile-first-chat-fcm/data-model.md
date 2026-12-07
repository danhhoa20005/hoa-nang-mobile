# Data Model: Mobile-First Chat & FCM Push (`003-mobile-first-chat-fcm`)

## 1. Independent Push Axes (`lib/core/platform/push_messaging_adapter.dart` & `PushNotificationState`)

- `PushConfigStatus`: `disabled` (default `FCM_ENABLED=false` or prod unapproved) | `devReady` (`FCM_ENABLED=true` in dev/staging) | `productionApproved` | `unavailable` (missing native Firebase config / unsupported platform / init failure).
- `SystemNotificationPermission`: `notDetermined` | `granted` | `provisional` | `denied` | `permanentlyDenied` | `unsupported`.
- `PushSdkRegistrationStatus`: `idle` | `registering` | `registered` | `failure` | `unavailable`.
- `PushBackendBindingStatus`: `unavailable` (current M1 truth — `0` backend push routes) | `unlinked` | `linking` | `linked` | `failure` | `revocationPending`.
- `PushSessionContext` (RAM only): `generation` (`int`, increments on every login/logout/expiry/switch), `tenantId`, `userId`, `role`, `position`, `enabledModules`, `moduleGateConfigured`, `allowedStudentIds`.

## 2. Validated Push Envelope (`PushPayloadEnvelope`, Schema `v = "1"`)

- `version`: `'1'` (required; any other value rejected).
- `type`: allowlisted string (`notification.refresh`, `chat.refresh`, `chat.message.created`, `attendance.updated`, `care.updated`, `pickup.updated`, `leave.requested`, `leave.reviewed`, `tuition.updated`, `announcement.published`, `staff.notice`).
- `eventId`: opaque `[A-Za-z0-9_.:-]{4,128}` (deduplicated per session generation in bounded `128`-entry RAM FIFO/LRU set).
- `conversationId`: optional `24`-char hex ObjectId (`^[a-fA-F0-9]{24}$`).
- `notificationId`: optional opaque ID.
- `tenantId` / `studentId`: optional scope hints used ONLY for negative validation (mismatch rejects immediately; match still requires REST verification).
- `expiresAt`: optional ISO-8601 UTC timestamp (if `< now`, event is expired and target navigation is dropped).
