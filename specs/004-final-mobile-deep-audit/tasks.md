# Tasks: Final Mobile Deep Audit & Corrective Implementation

**Input**: Design documents from `/specs/004-final-mobile-deep-audit/` (`spec.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/audit-remediation-contracts.md`, `quickstart.md`)
**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, `contracts/audit-remediation-contracts.md`

**Tests**: MANDATORY per `HOA_NANG_FINAL_MOBILE_DEEP_AUDIT_FIX_SPEC.md` §3.6 & Constitution Principle V — every confirmed defect MUST have a failing reproduction test executed BEFORE applying the production fix, followed by regression verification.

**Organization**: Tasks are grouped by foundational setup and user stories (`US1`..`US4`, mapped 1-to-1 with execution waves `W1`..`W5`) so each story can be independently reproduced, remediated, and verified.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (`[US1]`, `[US2]`, `[US3]`, `[US4]`)
- Exact file paths and `data-model.md` `Entity.field` citations are included in every task description.

---

## Phase 1: Setup & Baseline Verification (`W0`)

**Purpose**: Verify `HEAD`, baseline 5-gate status, and 28-module (`R01..R28`) read-only inventory before modifying any production file.

- [X] T001 Verify monorepo `HEAD` (`688d8591609866381b2c524e6d5ae0fea8189bfd`), drift from `1a75b625`, clean `backend/`, and baseline `TZ=UTC bash tools/run_quality_gates.sh --full` (`1,293/1,293 PASS`) in `tools/run_quality_gates.sh`
- [X] T002 Complete read-only file-by-file source audit of all 28 modules (`R01..R28`) and RBAC matrix against invariants `X01..X10` and `OperationalWriteLock.scopeGuard` across `lib/features/` and `lib/app/`

---

## Phase 2: Foundational Cryptographic & Channel Primitives (Blocking Prerequisites)

**Purpose**: Core zero-dependency SHA-256 primitive and compile-time `AppDistributionChannel` contract required by `US1` and verification scripts.

- [X] T003 [P] Write failing unit tests for pure-Dart FIPS 180-4 streaming SHA-256 (`NIST` vectors, multi-chunk streaming, empty/large buffers) and `AppDistributionChannel` (`AppConfig.channel`, `store` + self-update fail-closed `AppConfigException`) in `test/qa/final_mobile_deep_audit_w1_test.dart`
- [X] T004 Implement pure-Dart streaming `Sha256Hasher` (`lib/core/crypto/sha256_hasher.dart`) and `AppDistributionChannel` (`AppConfig.channel`, `AppDistributionChannel.store`/`internal`/`dev`) in `lib/app/config/app_config.dart`

**Checkpoint**: Foundational hashing and `AppConfig.channel` contracts compile and pass `T003`.

---

## Phase 3: User Story 1 - Channel-Isolated Distribution & Verified Internal Updates (Priority: P1) (`W1`: `AUD-01`, `AUD-02`, `AUD-11`, `AUD-12`, `AUD-14`, `NEW-003`)

**Goal**: Eliminate self-update permissions, `FileProvider` APK paths, and installer channels from Store artifacts (`AUD-01`), and enforce SemVer 2.0.0 precedence (`AUD-14`), SHA-256 + bounded streaming download (`AUD-02`), typed `StorageFailure` I/O guards (`AUD-11`), synchronized Dart/native cancel & resume archive verification (`AUD-12`), and logout download cancellation (`NEW-003`).

**Independent Test**: Run `flutter test test/qa/final_mobile_deep_audit_w1_test.dart test/features/app_update/` and `python3 tools/verify_distribution_channel.py` (`A01-T01..T03`, `A02-T01..T05`, `A11-T01..T03`, `A12-T01..T04`, `A14-T01..T03`).

### Tests for User Story 1 (MANDATORY Red-Before-Green)

- [X] T005 [US1] Write failing reproduction tests for `AppReleaseInfo.version` SemVer 2.0.0 (`A14-T01..T03`), `AppReleaseInfo.apkSha256` / `AppReleaseInfo.hasVerifiedDirectApk` & tampered cache/size cap (`A02-T01..T05`), `StorageFailure` fault injection (`A11-T01..T03`), `AppUpdateInstallStatus.verifying`/`cancelled` & `cancelPendingInstall` race (`A12-T01..T04`), and logout download abort (`NEW-003`) in `test/qa/final_mobile_deep_audit_w1_test.dart`

### Implementation for User Story 1

- [X] T006 [US1] Implement strict SemVer 2.0.0 `compareSemver` and `AppReleaseInfo.apkSha256`, `AppReleaseInfo.apkSizeBytes`, `AppReleaseInfo.hasVerifiedDirectApk`, and exact `/releases/download/<tagName>/` validation in `lib/features/app_update/domain/entities/app_release_info.dart` and `lib/features/app_update/domain/repositories/app_update_repository.dart`
- [X] T007 [US1] Implement GitHub release asset `digest` / `SHA256SUMS.txt` extraction, `180 MiB` streaming cap, `.part.<opId>` atomic rename, cache SHA-256 re-verification, `StorageFailure` filesystem guards (no shared `/tmp` fallback), and `cancelPendingInstall` MethodChannel bridge in `lib/features/app_update/data/repositories/app_update_repository_impl.dart`
- [X] T008 [US1] Update `registerAppUpdateModule` (`AppConfig.channel`), `AppUpdateInstallStatus` (`verifying`, `cancelled`), operation-scoped download/cancel handling in `lib/features/app_update/presentation/bloc/app_update_bloc.dart` (`_event.dart`, `_state.dart`, `app_update_dialog.dart`, `app_update_module.dart`), and dispatch `AppUpdateDownloadCancelled` on auth logout in `lib/app/app.dart` (`NEW-003`)
- [X] T009 [US1] Isolate `FileProvider` and `apk_installer_paths.xml` into `android/app/src/selfupdate/`, enforce `appDistributionChannel` / `APP_CHANNEL` fail-closed Gradle checks in `android/app/build.gradle.kts`, and harden `MainActivity.kt` (`BuildConfig.SELF_UPDATE_INSTALLER_ENABLED`, SHA-256 + `PackageManager.getPackageArchiveInfo` package/versionCode/minSdk/signing-cert verification on `installApk` & `onResume`, `cancelPendingInstall`, honest error propagation) in `android/app/src/main/kotlin/vn/hoanang/school/school_mobile/MainActivity.kt`
- [X] T010 [US1] Create `tools/verify_distribution_channel.py` verifying Store vs Internal Gradle flag conflicts, merged Android manifests, and compiled `.aab` manifest (`0` `REQUEST_INSTALL_PACKAGES`, `0` self-update `FileProvider`) and verify `US1` test suite turns GREEN

**Checkpoint**: `US1` (`AUD-01`, `AUD-02`, `AUD-11`, `AUD-12`, `AUD-14`, `NEW-003`) verified GREEN.

---

## Phase 4: User Story 2 - Fail-Closed Financial Scope, Durable Logout, Cancellable Batch Writes & True Network Deadlines (Priority: P1) (`W2`: `AUD-03`, `AUD-04`, `AUD-07`, `AUD-09` + Finance/Scope `NEW-xxx`)

**Goal**: Enforce mandatory scope IDs and fail-closed period locks across financial modules (`AUD-03`, `NEW-R21-02`, `NEW-R22-02`, `NEW-R22-03`, `NEW-R24-02`, `NEW-R25-02`), persist durable cross-restart logout marker (`AUD-04`), propagate `Cancellation` and `RowSaveStatus.notAttempted` in batch attendance (`AUD-07`, `NEW-020`), and enforce monotonic end-to-end network deadlines (`AUD-09`).

**Independent Test**: Run `flutter test test/qa/final_mobile_deep_audit_w2_test.dart test/features/tuition/ test/features/auth/ test/features/attendance/ test/core/network/` (`A03-T01..T04`, `A04-T01..T04`, `A07-T01..T04`, `A09-T01..T05`).

### Tests for User Story 2 (MANDATORY Red-Before-Green)

- [X] T011 [US2] Write failing reproduction tests for `TuitionInvoice.studentId`/`TuitionPayment.invoiceId`/`TuitionReceipt.invoiceId`/`TuitionAdjustment.id` & `TuitionDetailBloc` refresh (`A03-T01..T04`), `OperationalWriteLock.isPeriodClosed` & finance/payroll scope/finite numbers (`NEW-R21-02`, `NEW-R22-02..03`, `NEW-R24-02`, `NEW-R25-02`), `SecureTokenStorage._sessionStateKey` dual-instance restart & `AuthRepositoryImpl` post-write generation/logout timeout (`A04-T01..T04`), `RowSaveStatus.notAttempted` mid-loop logout & `hasUnknown` save lock (`A07-T01..T04`, `NEW-020`), and `RequestDeadlineBudget.maxTotalDuration` monotonic deadline cancellation (`A09-T01..T05`) in `test/qa/final_mobile_deep_audit_w2_test.dart`

### Implementation for User Story 2

- [X] T012 [US2] Enforce mandatory `TuitionInvoice.id`/`studentId`, `TuitionPayment.id`/`invoiceId`, `TuitionReceipt.receiptNumber`/`invoiceId`, parent-projection-aware `TuitionAdjustment.id`/`invoiceId`, strict `TuitionReceiptBloc` `expectedInvoiceId` check, and `TuitionDetailBloc` header refresh + multi-child fallback in `lib/features/tuition/`
- [X] T013 [P] [US2] Enforce fail-closed `OperationalWriteLock.isPeriodClosed` (`periodInfo == null || status != 'open'`), finite/non-negative numeric mapper checks, and `employeeId`/`period`/`invoiceId` scope validation across `lib/features/accounting_ops/`, `lib/features/staff_payroll/`, `lib/features/principal_ops/`, and `lib/features/hr_ops/`
- [X] T014 [US2] Implement `SecureTokenStorage._sessionStateKey` (`'active'` | `'revoked'`) fail-closed cold-start token check in `lib/core/storage/token_storage.dart`, post-`writeToken` generation check & `Cancellation`-backed logout timeout in `lib/features/auth/data/repositories/auth_repository_impl.dart` (`auth_remote_data_source.dart`), and per-callback `try/catch` isolation in `lib/core/session/session_events.dart`
- [X] T015 [US2] Add `RowSaveStatus.notAttempted` in `lib/features/attendance/domain/entities/attendance_entities.dart`, propagate `Cancellation` + `isScopeValid` and mandatory response ID/scope validation through `attendance_mapper.dart`, `attendance_repository.dart`, `attendance_repository_impl.dart`, `attendance_usecases.dart`, `teacher_attendance_bloc.dart`, and lock `"Lưu"` CTAs when `hasUnknown` is active in `lib/features/attendance/presentation/pages/teacher_attendance_page.dart` (`teacher_attendance_row_card.dart`)
- [X] T016 [US2] Implement `RequestDeadlineBudget.elapsedClock` (`Stopwatch`-backed injectable monotonic clock) and active per-request deadline timer cancelling Dio `CancelToken` into `TimeoutFailure` across connect, send, receive, and retry backoff in `lib/core/network/api_client.dart` and `lib/core/network/retry_policy.dart`, and verify `US2` test suite turns GREEN

**Checkpoint**: `US2` (`AUD-03`, `AUD-04`, `AUD-07`, `AUD-09`, finance/attendance `NEW-xxx`) verified GREEN.

---

## Phase 5: User Story 3 - Race-Free Push Lifecycle, Strict Scope Envelope Validation & Post-Frame Route Safety (Priority: P1) (`W3`: `AUD-05`, `AUD-06`, `AUD-08`, `AUD-10`, `NEW-RBAC-02`, `NEW-NT01`)

**Goal**: Serialize FCM FID registration/revocation across rapid account switches (`AUD-05`), preserve notification metadata keys & parent portal tab links (`AUD-05a`, `AUD-05b`), reject malformed scope envelopes & unverified parent child scopes (`AUD-06`, `AUD-06b`), re-verify session/role/module guards inside post-frame callbacks (`AUD-08`, `NEW-RBAC-02`), recover `requesting` across session switches & route OTP notifications + lifecycle polling cleanly (`AUD-10`, `AUD-10a`, `AUD-10b`, `NEW-NT01`).

**Independent Test**: Run `flutter test test/qa/final_mobile_deep_audit_w3_test.dart test/features/notifications/ test/app/` (`A05-T01..T05`, `A06-T01..T04`, `A08-T01..T04`, `A10-T01..T03`).

### Tests for User Story 3 (MANDATORY Red-Before-Green)

- [X] T017 [US3] Write failing reproduction tests for single-flight FID registration/revocation & `_safeMetaKeys`/`_resolveParentPortal` (`A05-T01..T05`), `PushPayloadParseStatus.malformedScope` vs absent optional fields, `PushSessionContext.childScopeVerified` parent gate, `recipientUserId`/`expiresAt`, and cold-start unauthenticated `pendingRoute` cleanup (`A06-T01..T04`), post-frame `(tenantId, userId)`/role/TenantModules `RoleNavRegistry.destinationForPath` query-string check (`A08-T01..T04`, `NEW-RBAC-02`), and `_permissionRequestGen` recovery + OTP alert route + background polling pause (`A10-T01..T03`, `AUD-10a`, `AUD-10b`, `NEW-NT01`) in `test/qa/final_mobile_deep_audit_w3_test.dart`

### Implementation for User Story 3

- [X] T018 [US3] Implement `PushPayloadParseStatus.malformedScope` / `missingRequiredScope`, mandatory `PushPayloadEnvelope.tenantId` on business events, `recipientUserId` match, `!parsed.isAfter(referenceNow)` expiry, fail-closed `PushSessionContext.childScopeVerified` parent check, `_safeMetaKeys` (`invoiceId`, `taskId`, `conversationId`), and `_resolveParentPortal` (`tab=care`, `tab=announcements`) in `lib/features/notifications/domain/usecases/push_payload_parser.dart`, `notifications_usecases.dart`, and `data/mappers/notifications_mapper.dart`
- [X] T019 [US3] Implement single-flight FID registration/revocation coordinator with operation-bound epoch reconciliation, `_permissionRequestGen` `try/catch` + cross-session reset, and unauthenticated `pendingRoute` clearing in `lib/features/notifications/presentation/bloc/push_notification_bloc.dart` (`_event.dart`, `_state.dart`) and fix parent loading/filter pagination state in `lib/features/notifications/presentation/pages/notifications_page.dart` (`NEW-NT01`)
- [X] T020 [US3] Normalize query strings/trailing slashes in `RoleNavRegistry.destinationForPath` (`lib/app/navigation/role_nav_registry.dart`), sync verified `ChildSelectorBloc` `allowedStudentIds` (`PushSessionContext.childScopeVerified`) from `lib/app/shell/session_scope.dart`, pause `UnreadBadgesBloc` periodic polling on background lifecycle + route OTP-only pickup alerts to `/parent/notifications` (`lib/app/shell/unread_badges_bloc.dart`), and re-verify `(tenantId, userId)`, role, position, and `resolveRedirect` inside post-frame callbacks in `lib/app/app.dart`, then verify `US3` test suite turns GREEN

**Checkpoint**: `US3` (`AUD-05`, `AUD-06`, `AUD-08`, `AUD-10`, `NEW-RBAC-02`, `NEW-NT01`) verified GREEN.

---

## Phase 6: User Story 4 - Nonlinear Accessibility Scaling, Ordered Connectivity & 28-Module Audit Convergence (Priority: P2) (`W4`: `AUD-13`, `AUD-15`, `R01..R28` `NEW-xxx`)

**Goal**: Preserve platform nonlinear `TextScaler` accessibility curves (`AUD-13`) with `0` `TextOverflow.ellipsis` and `320dp @ 200%` layout safety, order initial vs stream connectivity updates (`AUD-15`), and close all confirmed `NEW-xxx` defects across `R01..R28` (child allergy safety `NEW-014`, pickup sheet `TypeError` crash `NEW-P01`, kitchen helper RBAC `NEW-RBAC-01`, chat cross-bucket deadlock `NEW-C01..C04`, null/empty `classroomId`/`studentId` scope isolation, and honest unknown-write reconciliation).

**Independent Test**: Run `flutter test test/qa/final_mobile_deep_audit_w4_test.dart` plus affected feature test suites (`A13-T01..T05`, `A15-T01..T03`, and all `NEW-xxx` reproduction tests).

### Tests for User Story 4 (MANDATORY Red-Before-Green)

- [X] T021 [US4] Write failing reproduction tests for `FloorPreservingTextScaler` nonlinear ratio preservation & `320dp @ 200%` layouts (`A13-T01..T05`, `NEW-001`, `NEW-013`, `NEW-H02`, `NEW-N03`, `NEW-A03`), `ConnectivityEpochState.eventEpoch` ordering (`A15-T01..T03`), child safety/RBAC/crash defects (`NEW-P01`, `NEW-014`, `NEW-RBAC-01`, `NEW-004`, `NEW-005`), `OperationalWriteLock.scopeGuard` blank-scope leaks (`NEW-010`, `NEW-011`, `NEW-N02`, `NEW-A01`, `NEW-P03`, `NEW-F02`, `NEW-H01`), `OperationalWriteLock.threadScopeGen` chat & student concurrency (`NEW-C01..C04`, `NEW-016`, `NEW-017`), and `OperationalWriteLock.isUnknownWrite` reconciliation locks across forms/ops (`NEW-002`, `NEW-007`, `NEW-018`, `NEW-022`, `NEW-024`, `NEW-N01`, `NEW-P02`, `NEW-LR01`, `NEW-A02`, `NEW-F01..F03`, `NEW-R20..R28`) in `test/qa/final_mobile_deep_audit_w4_test.dart`

### Implementation for User Story 4

- [X] T022 [P] [US4] Implement `FloorPreservingTextScaler` (`baseScaler`, `extraFactor`, `minFactor: 0.88`, value equality, no `2.6x` cap on OS accessibility curves) in `lib/core/theme/app_text_scale.dart` and `ConnectivityEpochState.eventEpoch` monotonic ordering in `lib/core/network/network_info.dart`
- [X] T023 [P] [US4] Fix `320dp @ 200%` reflow and `>= 48dp` touch target issues without `TextOverflow.ellipsis` in `lib/features/splash/presentation/pages/splash_page.dart`, `lib/features/onboarding/presentation/pages/onboarding_page.dart` (`NEW-001`), `lib/features/parent_home/presentation/widgets/parent_home_status_hero.dart` (`NEW-013`), `lib/features/health/presentation/pages/student_health_page.dart` (`NEW-H02`), `lib/features/nutrition/presentation/widgets/day_menu_card.dart` & `parent_menu_page.dart` (`NEW-N03`), and `lib/features/announcements/presentation/widgets/announcement_preview_sheet.dart` (`NEW-A03`)
- [X] T024 [US4] Fix child-safety, RBAC, session-lock, and runtime-crash defects: `TeacherPickupOtpSheet` `Route<PickupRecord>` pop crash & unknown-write lock (`lib/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart`, `NEW-P01`), `TeacherHomeMapper.dietaryAlerts` non-zero effective allergy count (`lib/features/teacher_home/data/mappers/teacher_home_mapper.dart`, `NEW-014`), `ChefSafetyTab` & `ChefInventoryBloc` `isKitchenHelper` guard (`lib/features/kitchen_ops/`, `NEW-RBAC-01`), principal self-leave shortcut filter (`lib/app/shell/facebook_all_shortcuts_catalog.dart`, `NEW-004`), and `AccountPage` navigation disablement during `isSigningOut` (`lib/features/account/presentation/pages/account_page.dart`, `NEW-005`)
- [X] T025 [US4] Enforce `OperationalWriteLock.scopeGuard` against null/empty `classroomId` or `studentId` multi-class/multi-child leaks and response scope mismatches in `lib/features/students/` (`NEW-010`, `NEW-016`, `NEW-017`, `NEW-018`), `lib/features/parent_home/` (`NEW-011`), `lib/features/health/` (`NEW-H01`), `lib/features/nutrition/` (`NEW-N02`), `lib/features/pickups/` (`NEW-P03`), `lib/features/announcements/` (`NEW-A01`), and `lib/features/feedback/` (`NEW-F02`, `NEW-F03`)
- [X] T026 [US4] Fix `OperationalWriteLock.threadScopeGen` vs `refreshGen` cross-bucket mutation deadlock, `NetworkFailure` -> `DeliveryState.unknown` dedupe & retry lock, unarchive sync, `conversationId` verification before `activeConversationId`, and `studentId` filter chips in `lib/features/chat/` (`NEW-C01`, `NEW-C02`, `NEW-C03`, `NEW-C04`)
- [X] T027 [US4] Enforce `OperationalWriteLock.isUnknownWrite` true server-read reconciliation (keeping submit CTAs locked and preserving drafts when offline reload fails) and `isSubmitting` cross-bucket guards across `lib/features/auth/presentation/pages/change_password_page.dart` (`NEW-002`), `lib/features/children/presentation/pages/child_profile_page.dart` (`NEW-007`), `lib/features/care/` (`NEW-022`, `NEW-024`), `lib/features/nutrition/presentation/widgets/meal_receipt_sheet.dart` (`NEW-N01`), `lib/features/pickups/presentation/pages/create_pickup_page.dart` (`NEW-P02`), `lib/features/leave_requests/presentation/pages/leave_request_form_page.dart` (`NEW-LR01`), `lib/features/announcements/presentation/pages/announcement_form_page.dart` (`NEW-A02`), `lib/features/feedback/presentation/pages/feedback_form_page.dart` (`NEW-F01`), and `R20..R28` operational modules (`principal_ops`, `accounting_ops`, `kitchen_ops`, `hr_ops`, `guard_ops`, `support_staff`, `staff_leave`), then verify `US4` test suite turns GREEN

**Checkpoint**: `US4` (`AUD-13`, `AUD-15`, and all `R01..R28` `NEW-xxx` defects) verified GREEN.

---

## Phase 7: Polish, Full Quality Gates, Artifact Verification & Audit Dossier (`W5`: `AUD-16`)

**Purpose**: Run full 5-gate verification, native Store AAB / Internal manifest & 16 KB ELF verification, Spec Kit convergence (`/speckit-converge`), and publish the authoritative final report (`AUD-16`).

- [X] T028 Run full 5-gate verification `TZ=UTC bash tools/run_quality_gates.sh --full` (`dart format`, ARB parity, `flutter analyze`, `check_architecture.dart`, `check_quality_metrics.dart`, and full `flutter test` including `14/14` Goldens at `0.00%` diff) in `tools/run_quality_gates.sh`
- [X] T029 Run `python3 tools/verify_distribution_channel.py --run-gradle-checks` (Store AAB compiled manifest `0` `REQUEST_INSTALL_PACKAGES`, conflicted flag rejection `A01-T02`, 16 KB ELF check, and post-check build artifact cleanup) plus `plutil -lint ios/Runner/Info.plist ios/Runner/PrivacyInfo.xcprivacy` and `git status --short ../backend/` (`0` modified files)
- [X] T030 Append dated reconciliation note to `docs/qa/MOBILE_SYSTEM_HARDENING_AUDIT_REPORT.md` and author `docs/qa/FINAL_MOBILE_DEEP_AUDIT_FIX_REPORT.md` satisfying §10.1–10.3 (`AUD-01..16`, `NEW-xxx`, `R01..R28` matrix, `72` test groups `A01-T01..A16-T03`, symbol/SHA reconciliation `A16-T01..T03`, and honest `MOBILE_FIX_STATUS` / `RELEASE_DECISION`)
- [X] T031 Execute read-only `/speckit-converge` verification across `spec.md`, `plan.md`, `data-model.md`, `contracts/audit-remediation-contracts.md`, and `tasks.md` confirming `Converged` status with `0` unbuilt or unrequested work

---

## Dependencies & Execution Order

- **Phase 1 (`T001`–`T002`)**: Completed (`W0` baseline & 28-module audit).
- **Phase 2 (`T003`–`T004`)**: Blocks Phase 3 (`US1` depends on `Sha256Hasher` and `AppDistributionChannel`).
- **Phase 3 (`US1`, `T005`–`T010`)**, **Phase 4 (`US2`, `T011`–`T016`)**, **Phase 5 (`US3`, `T017`–`T020`)**, **Phase 6 (`US4`, `T021`–`T027`)**: Executed sequentially in controlled waves `W1 -> W2 -> W3 -> W4` in the primary workspace with failing reproduction tests recorded prior to each wave's implementation.
- **Phase 7 (`T028`–`T031`)**: Depends on Phases 2–6 reaching GREEN.
