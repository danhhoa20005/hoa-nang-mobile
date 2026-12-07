# Feature Specification: Mobile-First Chat Hardening & Conditional FCM Push Integration

**Feature Branch**: `feat/green-sunshine-rebuild-v3` (`003-mobile-first-chat-fcm`)  
**Created**: 2026-12-07  
**Status**: Approved & Clarified  
**Source Authority**: `HOA_NANG_MOBILE_FIRST_CHAT_FCM_INTEGRATION_SPEC.md` (`v1.0`, `MF-01..MF-29`, `MTEST-01..27`, `FTEST-01..12`, `BTEST-01..12`)

## Clarifications

### Session 2026-12-07
- **Q1: Which FCM registration identifier mode is used?** → **FID (`register()` / `unregister()` / `onRegistered` / `onUnregistered`) exclusively**, verified in `firebase_messaging 17.1.0` where `getToken()` / `onTokenRefresh` are `@Deprecated`. Native opt-in enabled via `firebase_messaging_installation_id_enabled=true` (Android) and `FirebaseMessagingInstallationIdEnabled=true` (iOS); never mixed with legacy token calls.
- **Q2: How is default/CI/production runtime isolated before Firebase project & Backend contract approval?** → Native auto-init is disabled by default (`firebase_messaging_auto_init_enabled=false`, `firebase_analytics_collection_enabled=false`, `FirebaseMessagingAutoInitEnabled=false`). `AppConfig.fcmEnabled` (`--dart-define=FCM_ENABLED=true`) defaults to `false` and is forced `false` in `production` / `kReleaseMode` unless `--dart-define=FCM_PROD_APPROVED=true` is explicitly supplied after M3/M4 sign-off.
- **Q3: Does Mobile call `/push/devices/current` before Backend delivers the contract?** → **No.** `ApiEndpoints` remains unchanged (`0` unapproved endpoints); `UnavailablePushDeviceBindingGateway` reports `PushBackendBindingStatus.unavailable` with `0` fake HTTP calls, and Settings UI honestly states remote background push awaits school server activation.
- **Q4: How are iOS foreground notifications and active-thread suppression coordinated?** → `NativeSystemNotificationManager.willPresent` suppresses automatic OS banners for remote FCM messages (`gcm.message_id != nil`), delegating foreground handling to `PushNotificationBloc` so active threads coalesce-refresh silently while inactive screens trigger server-authoritative `UnreadBadgesRefreshed` without duplicate banners.
- **Q5: What minimum iOS deployment target is required by `firebase_core 5.2.0` / `firebase_messaging 17.1.0`?** → `15.0` (verified in `firebase_core.podspec` & `firebase_messaging.podspec`), updated consistently across `ios/Podfile` and `ios/Runner.xcodeproj/project.pbxproj`.

## User Scenarios & Testing

### User Story 1 - Hardened 1:1 Parent–Teacher Chat over Existing REST & Polling (Priority: P0)
Parents and Teachers exchange messages reliably over the existing REST API and foreground polling with scroll preservation, deterministic message-ID merging, unknown-write recovery on timeout, and zero fake read receipts or moderation buttons.

**Acceptance Scenarios**:
1. **Given** a Parent or Teacher refreshing or filtering conversations, **When** new data arrives, **Then** scroll position, child/class scope filter, unread count, and archived state remain intact without leaking out-of-scope children (`MF-06..07`).
2. **Given** older messages loading or simultaneous poll + push invalidation occurring, **When** batches merge, **Then** messages deduplicate by server ID, preserve chronological order, keep scroll position stable, and reconcile `DeliveryState.unknown` items matched on server (`MF-08..12`, `MTEST-19..21`).

### User Story 2 - Safe Default Boot & Conditional FCM SDK Lifecycle (Priority: P0)
The app boots cleanly with zero startup hang or crash when Firebase config files or `FCM_ENABLED` are absent, and initializes `firebase_core` + `firebase_messaging` in FID mode only when explicitly enabled and authenticated.

**Acceptance Scenarios**:
1. **Given** default build (`FCM_ENABLED=false` or missing `google-services.json` / `GoogleService-Info.plist`), **When** app launches, **Then** REST Chat and Notification Inbox work normally with `0` Firebase init crashes or unintended registrations (`MTEST-01..02`).
2. **Given** an authenticated user granting notification permission in an FCM-enabled dev build, **When** registration runs, **Then** `onRegistered` is subscribed before `register()`, bounded APNs readiness is checked on iOS, raw FID stays in RAM only (never persisted to `SharedPreferences` or logs), and `backendBindingStatus` remains `unavailable` (`MTEST-03..07`).

### User Story 3 - Foreground, Background, Cold-Start Tap & Multi-Tenant Session Isolation (Priority: P0)
Incoming push signals never fabricate UI data or increment badges blindly; taps validate schema `v=1`, TTL, auth session, tenant, module gates, and role allowlists; and logout/account switch revokes local state and increments session generation atomically.

**Acceptance Scenarios**:
1. **Given** a foreground push for the currently open `conversationId`, **When** `onMessage` arrives, **Then** no duplicate banner appears, scroll does not jump if scrolled up, and `ChatThreadBloc` + `UnreadBadgesBloc` perform a coalesced REST refresh (`MTEST-08..09`).
2. **Given** cold-start `getInitialMessage()`, `onMessageOpenedApp`, or local tap with valid/malformed/expired/cross-tenant payloads, **When** processed, **Then** duplicate `eventId`s execute at most once, unauthorized or expired targets are discarded to safe role Home/Inbox, and logout/re-login increments generation so stale callbacks are ignored (`MTEST-10..18`).

### User Story 4 - Honest Settings UI, Accessibility & Bilingual L10n (Priority: P1)
Account Settings and pre-permission banners clearly distinguish OS permission, local foreground/polling alerts, and remote server push availability across VI/EN, Light/Dark, `320dp @ 200%` text scale, and screen readers.

**Acceptance Scenarios**:
1. **Given** OS permission denied or permanently denied, **When** user views Settings, **Then** clear guidance and an Open OS Settings action appear while Chat and Notification Inbox remain fully usable (`MTEST-04`, `MTEST-22..23`, `MF-24`).
2. **Given** Backend binding is `unavailable`, **When** OS permission is granted, **Then** Settings never claims server push is active while closed, and `ChatSafetyDialog` never renders fake Report/Block buttons (`MTEST-25`).

### User Story 5 - Realtime Seam & Complete Backend Handoff Contract (Priority: P1)
Mobile exposes a clean invalidation seam for future WebSocket/SSE upgrades and delivers verifiable readiness + Backend contract documentation separating `M0..M4`.

**Acceptance Scenarios**:
1. **Given** `CHAT_PUSH_MOBILE_READINESS.md` and `CHAT_PUSH_BACKEND_CONTRACT.md`, **When** reviewed by Backend/Infra/QA, **Then** device binding endpoints, FID schema, generic non-PII `v=1` payloads, 9 event types, channels `hn_general_v1`/`hn_chat_v1`, revocation rules, and `M0..M4` statuses are unambiguously documented (`§9`, `§15`).

## Functional Requirements

- **FR-001..005 (Chat & Seam `MF-06..12`, `MF-25`)**: Preserve `ConversationsPage` scroll via `PageStorageKey`; deduplicate and timestamp-order merged server messages in `ChatThreadBloc`; stop thread polling immediately if `TenantModules.chat` disables mid-session; coalesce external push/realtime invalidations into `ChatThreadInvalidated` without BLoC-to-BLoC imports.
- **FR-006..010 (Conditional FCM & Native `MF-13..16`)**: Add only `firebase_core` and `firebase_messaging`; disable native auto-init & analytics on Android/iOS; enable FID native flags; configure localized Android channels `hn_general_v1` and `hn_chat_v1` with `@drawable/ic_stat_hoanang` and `VISIBILITY_PRIVATE`; gate runtime via `AppConfig.fcmEnabled` (default `false`, prod fail-closed).
- **FR-011..018 (5-Axis State, Payload Security & Lifecycle `MF-17..23`)**: Model `PushConfigStatus`, `SystemNotificationPermission`, `PushSdkRegistrationStatus`, and `PushBackendBindingStatus` independently; validate `v=1` payloads, `expiresAt`, and `tenantId`/`studentId` hints via `PushPayloadParser`; deduplicate `eventId` in bounded per-session RAM LRU; register minimal `@pragma('vm:entry-point')` background handler; increment generation and call `setAutoInitEnabled(false)` + `unregister()` + `cancelAll()` on logout/switch.
- **FR-019..025 (Honest UI, Quality Gates & Handoff `MF-24`, `§9`, `§13`, `§15`)**: Update `AccountPreferencesCard` and VI/EN ARB fragments with honest remote-push status; keep `0` `backend/` modifications and `0` fake `ApiEndpoints`; pass `MTEST-01..27`, `run_quality_gates.sh --full`, Android 16 KB APK & fail-closed release check, and iOS Simulator build; publish handoff & updated release-readiness docs.

## Success Criteria

- **SC-001**: `100%` of `MTEST-01..27` automated acceptance cases pass with falsifiable assertions (`0` skipped tests, `0` lint ignores).
- **SC-002**: Default build (`FCM_ENABLED=false`, no Firebase config files) boots cleanly and passes `100%` of existing + new unit, widget, accessibility, security, and `14/14` golden tests (`0.00%` pixel diff).
- **SC-003**: `0` occurrences of raw FID/token, child PII, OTP, or message bodies in `SharedPreferences`, logs, or push payload contracts.
- **SC-004**: Android Debug APK (`compileSdk=36`, `targetSdk=36`, 16 KB ELF aligned, release signing fail-closed) and iOS Simulator `Runner.app` (`iOS 15.0+`, `plutil -lint` clean) build cleanly with `0` modifications to `backend/`.
