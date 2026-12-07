# Tasks: Mobile-First Chat Hardening & Conditional FCM Push Integration (`003-mobile-first-chat-fcm`)

## Phase 1: Baseline & Spec Kit (`MF-01..MF-05`)
- [x] T001 Verify repo HEAD, `backend/` untouched, Firebase CLI/device status, and `74/74` baseline Chat/Notifications/Session tests (`MF-01..04`)
- [x] T002 Author Spec Kit `003-mobile-first-chat-fcm` (`spec.md`, clarifications, checklists, research, data-model, contract, plan, tasks) (`MF-05`)

## Phase 2: Chat REST, Polling & Realtime Seam (`MF-06..MF-12`, `MF-25`)
- [x] T003 Add `PageStorageKey` scroll preservation and mid-session `TenantModules.chat` guard to `ConversationsPage` & `ChatThreadPage` (`MF-06..07`, `MTEST-17`)
- [x] T004 Harden `_mergeLatestBatch` ID deduplication + chronological ordering and add coalesced `ChatThreadExternalInvalidated` event (`MF-08..12`, `MF-25`, `MTEST-19..21`)

## Phase 3: Conditional Firebase SDK & Native Hardening (`MF-13..MF-16`)
- [x] T005 Add `firebase_core` & `firebase_messaging` (`FID` mode), update `RedactedLogger` FID/token patterns, and add `AppConfig.fcmEnabled` / `fcmProdApproved` gates (`MF-15..16`)
- [x] T006 Configure Android `AndroidManifest.xml` (auto-init/analytics off, FID on, default channel/icon), localized `hn_general_v1` & `hn_chat_v1` in `MainActivity.kt`, and verified merged manifest (`MF-13`)
- [x] T007 Configure iOS `Info.plist` (`FirebaseMessagingAutoInitEnabled=false`, `FirebaseMessagingInstallationIdEnabled=true`, `remote-notification`), `Podfile`/`project.pbxproj` (`15.0`), `AppDelegate.swift` FCM foreground banner suppression, and `PrivacyInfo.xcprivacy` (`MF-14`)

## Phase 4: Push Lifecycle, Payload Security, Tap Resolver & Honest UI (`MF-17..MF-24`)
- [x] T008 Implement `PushMessagingAdapter`, `FcmPushMessagingAdapter`, `PushDeviceBindingGateway` (`UnavailablePushDeviceBindingGateway`), and `@pragma('vm:entry-point')` `firebaseMessagingBackgroundHandler` (`MF-16`, `MF-18`, `MF-20`)
- [x] T009 Implement `PushPayloadParser` (`v=1`, `expiresAt`, opaque IDs, scope negative check, URL/traversal rejection) and bounded per-session `eventId` LRU deduplicator (`MF-21..22`)
- [x] T010 Upgrade `PushNotificationBloc` (`11 <= 12` handlers) + `SchoolApp` + `SessionScope` for 5-axis state, session generation guard, foreground active-thread coalescing, cold-start/tap auth gate, and non-blocking logout `unregister()` + `cancelAll()` (`MF-17..23`)
- [x] T011 Update `AccountPreferencesCard`, `PushPermissionBanner`, and VI/EN ARB fragments (`merge_arb.dart` + `flutter gen-l10n`) for honest OS vs server push status (`MF-24`)

## Phase 5: Automated `MTEST-01..27`, Quality Gates & Native Builds
- [x] T012 Implement `test/features/notifications/fcm_mobile_first_mtest_suite_test.dart` covering `MTEST-01..27` (`27/27` PASS)
- [x] T013 Run `TZ=UTC bash tools/run_quality_gates.sh --full` (`1,263/1,263` PASS, `0` FAIL, `0` SKIP), Android Debug APK + 16 KB ELF (`7/7` PASS) + fail-closed release check (`exit 1`), and iOS Simulator build (`Xcode 26.6`, `PrivacyInfo.xcprivacy` `OK`)

## Phase 6: Handoff & Release Readiness Documentation (`§9`, `§13`, `§15`)
- [x] T014 Create `docs/handoff/CHAT_PUSH_MOBILE_READINESS.md` and `docs/handoff/CHAT_PUSH_BACKEND_CONTRACT.md`
- [x] T015 Update `docs/release_readiness/{02,03,05,06,07,10,11}*.md` and run `/speckit-converge` audit

---

## Step 9 (`/speckit-converge`) Audit Result — `2026-12-07`

- **Status**: **`Converged`** (`0` `missing`, `0` `partial`, `0` `contradicts`, `0` `unrequested` gaps against `.specify/memory/constitution.md`, `spec.md`, `plan.md`, and `tasks.md`).
- **Automated Quality Gates**: `TZ=UTC bash tools/run_quality_gates.sh --full` -> `exit 0` (`1,263/1,263` PASS, `0` FAIL, `0` SKIP, `14/14` Golden Baselines `0.00%` pixel diff, `0` architecture/Cubit/cycle violations, `4,586` VI/EN ARB keys).
- **External / Hardware Boundaries Explicitly Classified**: `M2` (`FTEST-01..12` — `BLOCKED_EXTERNAL`: company Firebase dev project + APNs `.p8` + physical Android/iPhone) and `M3/M4` (`BTEST-01..12` — `BLOCKED_EXTERNAL`: Backend `/push/devices/*` APIs, event outbox, and `HN-009` UGC moderation).
