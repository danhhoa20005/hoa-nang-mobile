# Implementation Plan: Mobile-First Chat Hardening & Conditional FCM Push Integration

**Branch**: `feat/green-sunshine-rebuild-v3` (`003-mobile-first-chat-fcm`) | **Date**: 2026-12-07 | **Spec**: [spec.md](./spec.md)

## Summary

Deliver complete `M0` + `M1` Mobile-First Chat & Push Notification readiness on Hoa Nắng Mobile without modifying `backend/` or adding unapproved `ApiEndpoints`:
1. **Chat Hardening & Realtime Seam (`MF-06..12`, `MF-25`)**: Preserve conversation list scroll via `PageStorageKey`, enforce deterministic ID deduplication + chronological ordering in `_mergeLatestBatch`, stop thread polling immediately if `TenantModules.chat` disables mid-session, and wire coalesced `ChatThreadExternalInvalidated` signals from foreground push/realtime without BLoC-to-BLoC cycles.
2. **Conditional FCM SDK & Native Hardening (`MF-13..16`)**: Add `firebase_core: ^5.2.0` and `firebase_messaging: ^17.1.0` in FID-only mode; disable native auto-init & analytics on Android/iOS; localize Android channels `hn_general_v1` & `hn_chat_v1` (`VISIBILITY_PRIVATE`, `@drawable/ic_stat_hoanang`); align iOS deployment target `15.0` and `UNUserNotificationCenter` delegate chaining so foreground FCM notifications never duplicate banners; gate activation via `AppConfig.fcmEnabled` (`false` by default and fail-closed in production).
3. **5-Axis Push Lifecycle, Security & Settings UI (`MF-17..24`)**: Build testable `PushMessagingAdapter` (`FcmPushMessagingAdapter` + `NoopPushMessagingAdapter`), `UnavailablePushDeviceBindingGateway`, `@pragma('vm:entry-point')` background handler, `PushPayloadParser` (`v=1`, TTL, scope hints, traversal blocking), bounded per-session `eventId` dedupe + generation counter in `PushNotificationBloc`, and honest VI/EN Settings disclosure in `AccountPreferencesCard`.
4. **Verification & Handoff (`MTEST-01..27`, `§9`, `§13`, `§15`)**: Implement `fcm_mobile_first_mtest_suite_test.dart` (`MTEST-01..27`), pass `run_quality_gates.sh --full` (`0` errors, `14/14` goldens `0.00%`), verify Android 16 KB APK + fail-closed release signing + iOS Simulator build, and publish `CHAT_PUSH_MOBILE_READINESS.md`, `CHAT_PUSH_BACKEND_CONTRACT.md`, and updated `docs/release_readiness/` matrices.

## Constitution Check
- **Principles I–VI**: **PASS** (`0` `Cubit`, `0` cycles, `0` PII/FID on disk or logs, `<= 12` handlers per BLoC, `<= 18` methods per class, `100%` VI/EN ARB parity, `320dp @ 200%` overflow-free, `0` backend changes).
