# Technical Research: Mobile-First Chat & FCM Push (`003-mobile-first-chat-fcm`)

**Date**: 2026-12-07 | **Flutter**: `3.44.4` / **Dart**: `3.12.2`

1. **SDK Resolution & FID Verification (`MF-04`, `MF-15`)**:
   - Dry-run against `pubspec.yaml` resolves `firebase_core: 5.2.0` and `firebase_messaging: 17.1.0` cleanly with `0` downgrades to existing dependencies.
   - Upstream `firebase_messaging 17.1.0` (`lib/src/messaging.dart:184-213`) natively implements `register()`, `unregister()`, `onRegistered`, and `onUnregistered` (FID mode), while `getToken()`, `deleteToken()`, and `onTokenRefresh` are `@Deprecated`.
   - Native opt-in keys verified from `firebase_messaging-17.1.0/example/`: Android `<meta-data android:name="firebase_messaging_installation_id_enabled" android:value="true" />`, iOS `FirebaseMessagingInstallationIdEnabled = true`.
2. **Native Platform & Delegate Findings (`MF-13`, `MF-14`)**:
   - Android `applicationId = vn.hoanang.school.school_mobile` (`compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`, Java 17, 16 KB ELF, fail-closed release signing). Monochrome status icon `@drawable/ic_stat_hoanang` already exists (`24dp` `#FFFFFFFF` transparent vector). Channels standardized to `hn_general_v1` and `hn_chat_v1` (`VISIBILITY_PRIVATE`).
   - iOS `PRODUCT_BUNDLE_IDENTIFIER = vn.hoanang.school.schoolMobile` (`DEVELOPMENT_TEAM = 8PH76Z79P7`). `firebase_core 5.2.0` & `firebase_messaging 17.1.0` podspecs require `s.ios.deployment_target = '15.0'`; bumping `Podfile` and `Runner.xcodeproj` from `13.0` to `15.0` satisfies CocoaPods and App Store `>= 13.0` rules.
   - `FLTFirebaseMessagingPlugin.m:664-671` chains `willPresentNotification` to `_originalNotificationCenterDelegate`. Updating `NativeSystemNotificationManager.willPresent` in `AppDelegate.swift` to return `[]` when `userInfo["gcm.message_id"] != nil` prevents duplicate iOS foreground banners while preserving local notification banners.
3. **Firebase Project & Physical Device Status (`MF-04`, `M2`)**:
   - Local `firebase projects:list` shows only personal/unrelated studio projects (`hikvision-chamcong-2026`, `justudio-37712`); no approved Hoa Nắng dev/staging project or APNs `.p8` key is provisioned, and `flutter devices` shows `0` physical Android/iPhone devices attached. Per `§6.1`, `M2` (`FTEST-01..12`) is classified `BLOCKED_EXTERNAL` without creating unapproved projects or fake config files.
4. **Feature DAG Preservation (`check_architecture.dart`)**:
   - `lib/features/chat/` already depends on `lib/features/notifications/` (`PushPermissionBanner`). Keeping push transport seams in `lib/core/platform/` and push state/signals in `lib/features/notifications/` (consumed downward by `app/` and `chat/`) guarantees `0` feature or file cycles.
