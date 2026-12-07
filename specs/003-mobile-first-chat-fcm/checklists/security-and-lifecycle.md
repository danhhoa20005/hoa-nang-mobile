# Security, Privacy & Session Lifecycle Checklist

**Feature**: `003-mobile-first-chat-fcm` | **Created**: 2026-12-07

- [x] **SEC-01**: Only `firebase_core` and `firebase_messaging` added (`0` Analytics, Crashlytics, Auth, Firestore, Storage, Functions).
- [x] **SEC-02**: Native auto-init OFF by default on Android (`firebase_messaging_auto_init_enabled=false`, `firebase_analytics_collection_enabled=false`) and iOS (`FirebaseMessagingAutoInitEnabled=false`).
- [x] **SEC-03**: Exclusive FID registration mode (`register()`/`unregister()`/`onRegistered`); zero calls to deprecated `getToken()`/`onTokenRefresh`/`deleteToken()`.
- [x] **SEC-04**: Raw FID, push payloads, and child PII never written to `SharedPreferences` or logs; `RedactedLogger` masks FID/token keys.
- [x] **SEC-05**: No FCM HTTP v1 send logic, Service Account JSON, APNs `.p8`, or server secret embedded in mobile source or build configs.
- [x] **SEC-06**: Top-level background handler annotated `@pragma('vm:entry-point')`, performs zero navigation/UI, zero `markRead`, zero PII persistence, and spawns zero duplicate notifications.
- [x] **SEC-07**: `PushPayloadParser` enforces `v == '1'`, valid `expiresAt` TTL, opaque ID format, and rejects external URLs, `javascript:`, `//host`, traversal, and cross-tenant `tenantId` / unlinked `studentId`.
- [x] **SEC-08**: Logout, session expiry, tenant/account switch, and same-user re-login increment session generation, wipe bounded `eventId` dedupe cache & pending routes, cancel OS notifications, disable auto-init, and call `unregister()` without blocking offline logout.
