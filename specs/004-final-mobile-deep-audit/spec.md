# Feature Specification: Final Mobile Deep Audit & Corrective Implementation

**Feature Branch**: `feat/green-sunshine-rebuild-v3` (`004-final-mobile-deep-audit`)

**Created**: 2026-12-08

**Status**: Clarified & Approved

**Input**: User description: "Thực hiện đầy đủ FINAL MOBILE DEEP AUDIT & CORRECTIVE IMPLEMENTATION trên project Hoa Nắng Mobile hiện tại theo HOA_NANG_FINAL_MOBILE_DEEP_AUDIT_FIX_SPEC.md (AUD-01..AUD-16, 72 nhóm kiểm thử A01-T01..A16-T03, 28 phân hệ R01..R28, bất biến X01..X10)."

## Clarifications

### Session 2026-12-08
- Q: How are Store and Internal distribution channels separated without breaking existing `applicationId` or signing continuity (`AUD-01`)? → A: Introduce explicit compile-time distribution channel `APP_CHANNEL` (`store` | `internal` | `dev`), defaulting to `store` in release/bundle builds and `dev` in non-release debug builds, paired with Gradle property `appDistributionChannel`; any `store` configuration combined with `ENABLE_GITHUB_SELF_UPDATE=true` or `enableSelfUpdateInstaller=true` fails closed at both build time and runtime while keeping `applicationId` unchanged.
- Q: How is internal APK integrity and identity verified prior to launching the OS installer (`AUD-02`, `AUD-11`, `AUD-12`)? → A: Require verified SHA-256 digest (from GitHub release asset `digest` `sha256:<hex>` and/or verified `SHA256SUMS.txt` asset from the same release tag), enforce bounded streaming download with atomic `.part` rename, re-verify SHA-256 on cached reuse and native resume, and verify archive `applicationId`, monotonic `versionCode`, `minSdkVersion`, and signing certificate lineage via native `PackageManager.getPackageArchiveInfo` before launching `FileProvider` install intent.
- Q: How are parent invoice adjustments handled when the current Backend response omits `invoiceId` only for the `parent` role projection (`AUD-03`)? → A: Enforce strict mandatory `_id` and `invoiceId == targetInvoiceId` on invoices, payments, and receipts; on adjustments, reject missing `_id`, malformed/empty explicit `invoiceId`, or mismatched `invoiceId` fail-closed, while accepting parent-projected adjustment records that omit the `invoiceId` key without fabricating `invoiceId` and recording `EXT-05` for Backend projection alignment.
- Q: How does local logout remain fail-closed across app restarts if secure-storage token deletion fails (`AUD-04`)? → A: Persist a non-PII session state marker (`active` vs `revoked`) in secure storage before token deletion; on cold-start restore, if the marker is `revoked` or unreadable while a stale token remains, block session restoration, attempt cleanup, and return unauthenticated/storage-failure honestly.
- Q: How does `AppTextScale` combine in-app Small/Medium/Large presets with OS nonlinear accessibility scaling (`AUD-13`)? → A: Preserve platform nonlinear `TextScaler` curves when applying the user's in-app preset multiplier (enforcing the `0.88x` minimum floor per font size without flattening nonlinear OS accessibility curves into a fixed 14pt linear factor or capping large OS accessibility scales).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Channel-Isolated Distribution & Verified Internal Updates (Priority: P1)

School administrators and DevOps engineers distribute Store bundles without any sideloading permissions or external self-update code paths, while internal pilot testers on approved Android builds download and launch only cryptographically digest-verified, same-package, higher-version APK updates with synchronized cancel/resume lifecycle.

**Why this priority**: Prevents Google Play policy rejection (`AUD-01`) and protects school staff and parents against corrupted, mismatched, downgraded, or tampered APK packages (`AUD-02`, `AUD-11`, `AUD-12`, `AUD-14`).

**Independent Test**: Run distribution channel matrix tests, SemVer 2.0.0 precedence tests, filesystem fault-injection tests, native installer lifecycle tests, and final AAB/APK manifest inspection (`A01-T01..T04`, `A02-T01..T06`, `A11-T01..T03`, `A12-T01..T05`, `A14-T01..T03`).

**Acceptance Scenarios**:

1. **Given** a Store release configuration or conflicted Store + self-update flags, **When** configuration or Gradle build executes, **Then** self-update permissions, downloaders, and installer channels are absent or fail-closed (`A01-T01`, `A01-T02`).
2. **Given** an Internal Android build receiving a release asset with wrong SHA-256, wrong package/signer, lower versionCode, filesystem write error, or user cancellation while Unknown Sources permission is pending, **When** update runs or resumes, **Then** the file is rejected and cleaned up without launching the OS installer (`A02-T01..T05`, `A11-T01..T03`, `A12-T01..T04`).

---

### User Story 2 - Fail-Closed Financial Scope, Durable Logout, Cancellable Batch Writes & True Network Deadlines (Priority: P1)

Parents, Teachers, Accountants, and Staff view only verified in-scope financial records, remain logged out across process restarts even under keystore deletion errors, stop multi-request batch mutations immediately when a session or scope ends, and never wait past the total network request deadline.

**Why this priority**: Protects financial data integrity (`AUD-03`), prevents cross-account session resurrection or post-logout writes (`AUD-04`, `AUD-07`), and guarantees bounded wait times on unstable mobile networks (`AUD-09`).

**Independent Test**: Execute unit, BLoC, and fake-adapter timing tests covering missing/mismatched financial IDs, dual-instance secure storage restart after failed delete, mid-loop logout during 35-student attendance save, and cumulative connect + receive + backoff deadline enforcement (`A03-T01..T05`, `A04-T01..T05`, `A07-T01..T05`, `A09-T01..T05`).

**Acceptance Scenarios**:

1. **Given** invoice, payment, adjustment, or receipt payloads with missing mandatory IDs or mismatched `invoiceId`/`studentId`, **When** parsed or loaded, **Then** the client rejects unverified records with typed failure rather than displaying `0 ₫` or cross-scope data (`A03-T01..T04`).
2. **Given** user A logging out while remote revocation is unconfirmed and secure token deletion fails, **When** a new process instance starts, **Then** session A is not restored (`A04-T01..T04`).
3. **Given** a 35-row attendance save or GET retry sequence in progress, **When** logout/scope change occurs or cumulative elapsed time reaches the total deadline, **Then** remaining requests abort immediately, row outcomes distinguish `saved`/`failed`/`unknown`/`notAttempted`, and active sockets cancel on deadline (`A07-T01..T04`, `A09-T01..T05`).

---

### User Story 3 - Race-Free Push Lifecycle, Strict Scope Envelope Validation & Post-Frame Route Safety (Priority: P1)

Authenticated school users switching accounts, toggling permissions, or tapping notifications never suffer cross-session FID binding leaks, unverified child-scope navigation, stale post-frame redirects, or stuck permission spinners while production FCM remains safely disabled by default.

**Why this priority**: Eliminates cross-account notification and navigation race conditions (`AUD-05`, `AUD-06`, `AUD-08`, `AUD-10`) across shared family or school devices.

**Independent Test**: Execute controlled-completer BLoC race tests, malformed-vs-missing payload parser tests, post-frame widget navigation tests, and permission dialog session-switch tests (`A05-T01..T06`, `A06-T01..T05`, `A08-T01..T04`, `A10-T01..T04`).

**Acceptance Scenarios**:

1. **Given** pending SDK FID registration/unregistration or OS permission prompt for user A, **When** logout and login B occur before the callback resolves, **Then** stale callbacks never overwrite user B's registration state or leave `requesting` stuck (`A05-T01..T05`, `A10-T01..T03`).
2. **Given** a push payload with malformed IDs, unverified/loading parent child scope, or a post-frame route callback queued right before role/module/account change, **When** evaluated or executed on frame, **Then** invalid envelopes are rejected, unverified child routes defer or drop safely, and post-frame navigation re-verifies current session identity and module gates (`A06-T01..T04`, `A08-T01..T04`).

---

### User Story 4 - Nonlinear Accessibility Scaling, Ordered Connectivity Signals & 28-Module Audit Convergence (Priority: P2)

All 7 non-admin school roles use every screen comfortably across `320dp` to tablet widths and nonlinear OS accessibility text scaling, see accurate network link status without out-of-order snapshot reversion, and benefit from verified cross-cutting audit fixes and truthful release evidence across all 28 modules.

**Why this priority**: Preserves accessibility compliance (`AUD-13`), prevents false offline/online banner flicker (`AUD-15`), closes newly discovered cross-module edge cases (`R01..R28`), and produces an auditable release dossier (`AUD-16`).

**Independent Test**: Run nonlinear `TextScaler` and `320dp @ 200%` widget tests, out-of-order `ConnectivityNetworkInfo` stream tests, new 28-module regression tests, all 5 automated quality gates, and symbol/SHA traceability verification (`A13-T01..T06`, `A15-T01..T03`, `A16-T01..T03`).

**Acceptance Scenarios**:

1. **Given** nonlinear platform `TextScaler` combined with in-app Small/Medium/Large settings on `320dp` width, **When** business text renders, **Then** accessibility scaling curves are respected without shrinking below `0.88x` or truncating business information (`A13-T01..T05`).
2. **Given** an initial `checkConnectivity()` snapshot completing after a newer `onConnectivityChanged` stream event, **When** connectivity state emits, **Then** the newer stream state prevails (`A15-T01..T03`).
3. **Given** the completed audit across `AUD-01..16` and `R01..R28`, **When** the final report is generated, **Then** every symbol, line reference, test count, SHA, and `BLOCKED_EXTERNAL`/`DEVICE_ONLY` item matches the verified working tree (`A16-T01..T03`).

### Edge Cases

- Conflicting build flags (`APP_CHANNEL=store` with `ENABLE_GITHUB_SELF_UPDATE=true` or `-PenableSelfUpdateInstaller=true`) must fail closed rather than silently shipping `REQUEST_INSTALL_PACKAGES`.
- GitHub Release containing multiple `.apk` assets, missing SHA-256 digest, or a cached `.apk` tampered in place with identical byte length must fail closed before launching the installer.
- Process death while Android Settings "Install unknown apps" is open must not auto-launch an unverified stale APK path upon cold restart without user intent.
- Dual failure where both remote `/auth/logout` and local Keychain/Keystore write/delete fail must lock the in-memory session and report local cleanup failure honestly rather than claiming verified deletion.
- Parent push tap arriving while `ChildSelectorBloc` is still loading or has 0 linked children must defer boundedly or drop rather than navigating to child-scoped data unverified.
- Device wall-clock jumps backward or forward during a multi-retry `GET` request must not extend wait time past the monotonic 25-second request deadline.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001 (`AUD-01`)**: The application and Android build system MUST enforce explicit distribution channel isolation (`store`, `internal`, `dev`) so Store artifacts contain zero self-update permissions, downloaders, or installer entrypoints and fail closed on conflicting flags.
- **FR-002 (`AUD-02`, `AUD-11`, `AUD-12`, `AUD-14`)**: Internal Android update flows MUST compare versions using strict SemVer 2.0.0 precedence, stream-verify SHA-256 digests with bounded size caps and typed filesystem error mapping, synchronize cancellation across Dart and native `pendingInstallApkPath`, and natively verify archive `applicationId`, monotonic `versionCode`, `minSdkVersion`, and signing certificate lineage before launching the OS package installer.
- **FR-003 (`AUD-03`)**: Financial mappers, repositories, and BLoCs across `tuition`, `accounting_ops`, `staff_payroll`, and `hr_ops` MUST validate mandatory scope identifiers (`studentId`, `invoiceId`, `paymentId`, period/month/year) fail-closed instead of silently accepting empty IDs or rendering partial/unverified datasets as complete `0 ₫` totals, while preserving legitimate negative deductions/credit balances and documenting server-projected omissions.
- **FR-004 (`AUD-04`)**: Session storage and authentication repositories MUST persist a non-PII durable revocation marker across process restarts, capture session generation at operation start, cancel timed-out logout requests cleanly, and isolate cache-clearer exceptions so no single callback failure aborts full session cleanup.
- **FR-005 (`AUD-05`, `AUD-10`)**: Push notification lifecycle management MUST serialize and reconcile desired vs actual SDK FID registration/revocation using operation-bound session generations, clear `requesting` reliably across session switches and native errors without clobbering a newer session's prompt, and keep Backend device binding honestly `unavailable` until server activation.
- **FR-006 (`AUD-06`, `AUD-08`)**: Push payload parsing and post-frame navigation MUST reject malformed scope identifiers (distinguishing absent optional fields from malformed values), gate parent child-scoped actions until linked-child membership is verified, and re-verify mounted state, `(tenantId, userId)` identity, role, position, and active `TenantModules` inside post-frame navigation and auto-update dialog callbacks.
- **FR-007 (`AUD-07`)**: Sequential and batch mutations (starting with `SaveClassAttendance` and verified across operational BLoCs) MUST propagate operation-scoped `Cancellation` and session generation checks before every request, aborting immediately upon logout or scope invalidation and distinguishing `saved`, `failed`, `unknown`, and `notAttempted` row outcomes plus response record identity validation.
- **FR-008 (`AUD-09`, `AUD-15`)**: Network clients MUST enforce a true monotonic end-to-end request deadline across connect, send, receive, and retry backoff phases with active token cancellation on expiry, and `ConnectivityNetworkInfo` MUST prevent late initial `checkConnectivity()` snapshots from overwriting newer connectivity stream events.
- **FR-009 (`AUD-13`)**: Typography scaling MUST preserve platform nonlinear `TextScaler` accessibility curves when applying in-app text-scale presets (`0.88x` minimum floor, no artificial low global cap on OS accessibility enlargement) and maintain overflow-free, truncation-free rendering across `320dp @ 200%` and responsive breakpoints.
- **FR-010 (`AUD-16`, `R01..R28`, `X01..X10`)**: All 28 mobile features MUST be audited against shared invariants `X01..X10` with failing-first reproduction tests for every confirmed defect, zero modifications to `backend/`, zero unapproved auto-commits/pushes/releases, and a complete evidence-backed report (`docs/qa/FINAL_MOBILE_DEEP_AUDIT_FIX_REPORT.md`) reconciling all symbols, SHAs, test tiers, and external blockers.

### Key Entities

- **DistributionChannel (`AppDistributionChannel`)**: Compile-time channel (`store`, `internal`, `dev`) governing self-update availability and native manifest merging.
- **VerifiedApkRelease (`AppReleaseInfo`)**: Validated release metadata pairing SemVer 2.0.0 version, tag-matched HTTPS asset URL, byte size, and expected `sha256` digest.
- **DurableSessionMarker (`SecureTokenStorage`)**: Non-PII secure-storage state marker preventing logged-out tokens from resurrecting after failed delete + process restart.
- **AttendanceRowSaveOutcome (`RowSaveStatus`)**: Per-student batch mutation result distinguishing `saved`, `alreadyExists`, `failed`, `unknown` (dispatched but unconfirmed), and `notAttempted` (aborted prior to dispatch).
- **ScopedRouteIntent**: Notification or deep-link navigation request bound to originating `(tenantId, userId)` session identity, generation, and expiration.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `16/16` audit findings (`AUD-01..AUD-16`) and `100%` of newly discovered client defects (`NEW-xxx`) achieve verified terminal statuses with failing-before / passing-after reproduction tests and zero open P0 client vulnerabilities.
- **SC-002**: All `72` audit test groups (`A01-T01` through `A16-T03`) are mapped with explicit tier evidence (`PASS` for all client-executable tiers `U/B/W/I/N`, and honest `BLOCKED_EXTERNAL` / `DEVICE_ONLY` labels with owner and exit criteria for physical/staging/Store tiers `D/S/O`).
- **SC-003**: All `28/28` mobile modules (`R01..R28`) have documented file-level audit coverage against shared invariants `X01..X10`, and `backend/` has `0` modified files.
- **SC-004**: All 5 automated engineering quality gates (`dart format`, ARB sync, `flutter analyze --fatal-infos --fatal-warnings`, `check_architecture.dart`, `check_quality_metrics.dart`, and full `flutter test` including `14/14` Golden tests at `0.00%` diff) exit `0`, and compiled Store AAB manifest inspection confirms `0` occurrences of `REQUEST_INSTALL_PACKAGES`.

## Assumptions

- Existing Android `applicationId` (`vn.hoanang.school.school_mobile`) and iOS bundle identifier (`vn.hoanang.school.schoolMobile`) remain unchanged to preserve update continuity and Firebase/Store registrations.
- Production Firebase Cloud Messaging, Crashlytics, Analytics, and Store publishing remain disabled/untriggered in this task per governance constraints.
- Working tree changes remain uncommitted unless the user explicitly authorizes commit/push after reviewing the final audit report and diff.
