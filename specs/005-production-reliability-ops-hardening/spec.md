# Feature Specification: Hoa Nắng Mobile — Production Reliability, Multi-Tenant Scalability & Operational Hardening (`OPS-01..OPS-12`)

**Feature Branch**: `feat/green-sunshine-rebuild-v3`
**Created**: 2026-12-08
**Status**: Approved & Clarified
**Reference Baseline**: Monorepo `HEAD` `688d8591609866381b2c524e6d5ae0fea8189bfd` (standalone mirror `ec1f37c5afe4f0537c2947aa7c19bb6262bae9c3`), App Version `0.2.4+6`

## Clarifications

### Session 2026-12-08
- **Q1: How must exposed test credentials in `docs/handoff/INTERNAL_RELEASE_HANDOFF.md` and Git history be handled?** → **A**: Immediately purge plaintext credentials from git-tracked files, move test-account storage instructions to gitignored `.local/HOA_NANG_TEST_ACCOUNTS.local.md` plus a placeholder template `docs/handoff/TEST_ACCOUNTS_TEMPLATE.example.md`, add redacted secret scanning (`tools/scan_secrets.py`) wired into quality gates/hooks/CI, never print or test-login with exposed credentials, never rewrite Git history or force-push without admin approval, and keep external session revocation/rotation marked `BLOCKED_EXTERNAL` until confirmed by the account owner.
- **Q2: How should pre-`runApp()` bootstrap failures behave for configuration vs transient storage/DI faults?** → **A**: Install redacted global error handlers and a safe `ErrorWidget.builder` before initialization; fail-closed without retry or fallback server when `AppConfigException` occurs; render a dependency-free bilingual `BootstrapRecoveryApp` with single-flight DI reset (`resetDependencies()`) and retry for recoverable storage/DI errors; degrade optional platform/Firebase hooks without blocking login.
- **Q3: Should `SharedPreferences` be replaced by `SharedPreferencesAsync` or `package_info_plus` added for `OPS-04`/`OPS-05`?** → **A**: Keep `0` unnecessary third-party dependency additions (`pubspec.lock` unchanged). Harden `SharedPreferencesStorage` in-place with safe untyped reads (`_prefs.get(key)` type-checked), an idempotent crash-safe `PreferencesMigrator` (`storage.schemaVersion`), and an explicit `reload()` seam on app resume for multi-isolate background sync; keep `pubspec.yaml` as single version authority verified at build/CI time against `AppBuildInfo`, Android, iOS, and Git tags via `tools/verify_version_provenance.py`.
- **Q4: Should Analytics or Crashlytics SDKs be enabled by default for `OPS-12`?** → **A**: No. Production Analytics/Crashlytics remain disabled (`0` third-party telemetry SDKs collecting children's or school PII). Post-release monitoring relies on platform-native diagnostics (Android Vitals, Xcode Organizer, MetricKit, Flutter DevTools) and user-controlled preview-before-copy `SafeDiagnosticSummary` until DPIA/DPO sign-off.

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Zero Tracked Credentials & Redacted Secret Governance (`OPS-01`, Priority: P0)
As a Security & Release Engineer, I need all git-tracked mobile files free of plaintext credentials and guarded by an automated redacted secret scanner across pre-commit, local quality gates, and CI so test or production secrets cannot leak into commits.

**Independent Test**: Run `python3 tools/scan_secrets.py --self-test` (synthetic positive fixtures caught, benign docs/placeholders pass) and `python3 tools/scan_secrets.py` across the tracked repository (`0` leaks, output strictly redacted).

**Acceptance Scenarios**:
1. **Given** `docs/handoff/INTERNAL_RELEASE_HANDOFF.md` previously contained plaintext QA credentials, **When** sanitized and scanned, **Then** `0` credentials remain in tracked source and `.local/` storage guidance + `<PLACEHOLDER>` template exist.
2. **Given** a developer stages a file containing a JWT, PEM key, API key, or plaintext password table, **When** `.githooks/pre-commit` or `run_quality_gates.sh` executes, **Then** the gate fails with redacted metadata (`file:line`, rule ID, length, SHA-256 prefix) without printing the secret.

---

### User Story 2 — Resilient Startup, Strict API Contracts, Safe Storage Migration & Version Provenance (`OPS-02..OPS-05`, Priority: P1 / P0 on Child & Financial Data)
As a Parent or Staff user upgrading across versions (`v0.2.1..v0.2.4+`), I need the app to recover cleanly from startup faults without a perpetual white screen, preserve valid preferences across corrupted keys or interrupted migrations, reject malformed API lists/numbers/pagination without silent data loss, and display single-source verified build provenance.

**Independent Test**: Run `flutter test test/qa/ops_wave2_core_reliability_test.dart` and `python3 tools/verify_version_provenance.py --self-test`.

**Acceptance Scenarios**:
1. **Given** `SharedPreferences` or DI throws before `runApp()`, **When** `bootstrap()` runs, **Then** `BootstrapRecoveryApp` renders with bilingual guidance and single-flight retry cleans partial `GetIt` state before re-initializing; **Given** `AppConfigException`, **Then** it fails closed with no retry or prod fallback.
2. **Given** an HTTP 200 list payload contains non-Map elements (`["corrupt", null]`), fractional integers (`3.7`), unbounded money floats (`1e25`), or contradictory pagination (`total: 0, totalPages: 5`), **When** parsed by `api_response.dart`, **Then** `MalformedResponseFailure` is raised for corrupt items/numbers and pagination `hasMore` clamps safely to `false`.
3. **Given** legacy or wrong-typed keys in `SharedPreferences` or an interrupted schema migration, **When** `SharedPreferencesStorage.initialize()` runs, **Then** valid settings survive, bad keys fall back safely without `TypeError` or global `clear()`, and `reload()` refreshes cross-isolate updates.
4. **Given** `pubspec.yaml` (`0.2.4+6`), `AppBuildInfo`, native manifests, or a CI release tag diverge, **When** `verify_version_provenance.py` runs, **Then** CI exits non-zero and emits a non-secret provenance JSON manifest on match.

---

### User Story 3 — Backend Compatibility & Multi-Tenant / School-Year Isolation (`OPS-06..OPS-07`, Priority: P1 / P0 on Data Isolation)
As a multi-child Parent or multi-class Staff member operating across school years, mid-year class transfers, module revocations, and Backend version changes, I need deterministic tenant/role/child/classroom/school-year isolation, accurate `UTC+7` business-date formatting regardless of device timezone, and non-retryable compatibility handling (`426`, `501`, `503`, unknown enums).

**Independent Test**: Run `flutter test test/qa/ops_wave3_multitenant_compatibility_test.dart`.

**Acceptance Scenarios**:
1. **Given** Backend returns `426 Upgrade Required` (or `CLIENT_UPDATE_REQUIRED` / `API_VERSION_UNSUPPORTED`) or `x-request-id`, **When** mapped by `failure_mapper.dart`, **Then** `RetryPolicyInterceptor` does not retry, `Failure` carries sanitized `requestId` and `VersionIncompatibleFailure`, and bilingual UI explains the update requirement.
2. **Given** device timezone is `UTC` and `Formatters.time` / `Formatters.dateTime` format either a UTC instant or an already-converted naive school-time `DateTime`, **When** rendered, **Then** no double `+7h` offset occurs.
3. **Given** active classroom `schoolYear` changes, a child's enrollment status changes, `TenantModules` revokes a module mid-session, or `/auth/me` returns a mismatched `user.id`/`tenant.id`, **When** scope/session updates propagate, **Then** stale views/routes close immediately and mismatched identity fails closed to signed-out.

---

### User Story 4 — Supply Chain Governance, Size Transparency, Runtime Endurance & Safe Support Diagnostics (`OPS-08..OPS-12`, Priority: P1/P2)
As an Engineering & Operations team running commercial multi-school deployments, I need automated supply-chain verification (SHA-pinned workflows, Gradle wrapper SHA-256, lockfiles, licenses), documented APK/AAB component size baselines, leak-free `50x` scope-switch endurance, preview-before-copy safe user diagnostics (`0` PII/tokens), and actionable incident/rollout runbooks.

**Independent Test**: Run `python3 tools/verify_supply_chain.py --self-test`, `flutter test test/qa/ops_wave4_performance_soak_test.dart`, and `flutter test test/qa/ops_wave5_diagnostics_support_test.dart`.

**Acceptance Scenarios**:
1. **Given** CI workflows, `gradle-wrapper.properties`, `pubspec.lock`, and `Podfile.lock`, **When** `verify_supply_chain.py` executes, **Then** unpinned third-party actions, excessive permissions, or missing Gradle SHA-256 sums are rejected.
2. **Given** `>= 50` consecutive child/classroom/tab/session transitions in automated soak tests, **When** widgets and BLoCs dispose, **Then** `0` orphaned timers/subscriptions remain and `ImageCache` stays within configured bounds (`120` entries / `64 MiB`).
3. **Given** a user opens Support or hits an `AppErrorState`, **When** viewing diagnostics, **Then** a bilingual preview dialog shows only sanitized metadata (`0.2.4+6`, channel, platform, category, error code, ID-stripped route pattern, sanitized `requestId`) before copying to clipboard, with `0` JWT, FID, OTP, ObjectId, or child PII.

## Requirements *(mandatory)*

### Functional Requirements
- **FR-001 (`OPS-01`)**: Remove all plaintext test credentials from git-tracked files, provide `.local/` off-repo storage instructions + placeholder template, harden `.gitignore`, and enforce redacted secret scanning (`tools/scan_secrets.py`) in quality gates, pre-commit hook, and CI.
- **FR-002 (`OPS-02`)**: Harden `bootstrap.dart` and `injector.dart` with pre-`runApp()` global error handlers, safe `ErrorWidget.builder`, fail-closed config handling, single-flight DI reset/retry, optional-service fault isolation, and dependency-free bilingual `BootstrapRecoveryApp`.
- **FR-003 (`OPS-03`)**: Harden `api_response.dart` (`requireDataList` strict element validation, `JsonReader.integer` non-fractional bounds check, `_parseStrictMoney` finite range guard, `PageInfo.fromJson` contradictory pagination clamping) and verify 28-feature DTO/entity contracts via table-driven and seeded fuzz tests.
- **FR-004 (`OPS-04`)**: Guard `SharedPreferencesStorage` against `TypeError` on corrupted/legacy keys, implement atomic idempotent `PreferencesMigrator` (`storage.schemaVersion = 2`) without global wipe or PII storage, and expose `reload()` on lifecycle resume for multi-isolate sync.
- **FR-005 (`OPS-05`)**: Expand `AppBuildInfo` (`appVersion`, `buildNumber`, `fullVersion`, validated hex `gitSha`) synchronized with `pubspec.yaml`, Android/iOS configs, and `mobile-release.yml` via `tools/verify_version_provenance.py` emitting non-secret provenance JSON.
- **FR-006 (`OPS-06`)**: Support non-retryable `VersionIncompatibleFailure` (`426` / `CLIENT_UPDATE_REQUIRED` / `API_VERSION_UNSUPPORTED`), extract sanitized `requestId` (`x-request-id` / `x-correlation-id` / body `requestId`), and document the Mobile–Backend compatibility matrix & capabilities proposal without inventing fake endpoints.
- **FR-007 (`OPS-07`)**: Fix naive vs UTC `SchoolTime` double-offset in `Formatters.time`/`dateTime`, fail-closed on `/auth/me` `user.id`/`tenant.id` mismatch during revalidation, propagate in-place classroom `schoolYear`/student `status` updates in `ClassScope`/`ChildScope`, and audit 28-feature multi-tenant isolation.
- **FR-008 (`OPS-08`)**: Pin `distributionSha256Sum` in `gradle-wrapper.properties`, enforce SHA-pinned GitHub Actions, least-privilege permissions, lockfiles, and license inventory via `tools/verify_supply_chain.py`.
- **FR-009 (`OPS-09`)**: Audit all `207` bundled assets, fonts, native `.so` libraries, and R8/shrinking rules without deleting dynamically referenced assets, Vietnamese glyphs, or supported ABIs; document reproducible Universal APK / Split-ABI / AAB size analysis.
- **FR-010 (`OPS-10`)**: Audit all 28 features for `StreamSubscription`, `Timer`, and `Controller` disposal symmetry, execute automated `>= 50x` endurance/scope-switch & memory/cache verification, and separate VM metrics from `DEVICE_ONLY` physical benchmarks.
- **FR-011 (`OPS-11`)**: Harden `RedactedLogger` (24-hex ObjectId, UUID, route ID masking), build `SafeDiagnosticSummary`, and provide bilingual preview-before-copy diagnostics in `AccountPage` Support and `AppErrorState` (`0` fake support links, `0` PII).
- **FR-012 (`OPS-12` & `§X`)**: Keep production Analytics/Crashlytics off by default, author the 9-scenario incident & forward-fix release recovery runbook, complete the 28-feature × 10-dimension operational matrix, and publish all 5 operational documents under `mobile/docs/operations/`.

## Success Criteria *(mandatory)*

- **SC-001**: `0` plaintext credentials in git-tracked files; `scan_secrets.py --self-test` & repo scan exit `0` with 100% redacted output.
- **SC-002**: Every `OPS-NEW-xxx` code defect follows **Reproduce → Failing Test → Root Cause → Fix → Passing Test → Full Regression** with `0` `Cubit`, `0` `TextOverflow.ellipsis`, `0` `// ignore:`, `0` `skip:` tests, and `0` `backend/` edits.
- **SC-003**: `TZ=UTC bash tools/run_quality_gates.sh --full`, `verify_version_provenance.py`, `verify_supply_chain.py`, and `verify_distribution_channel.py --run-gradle-checks` all exit `0` (`14/14` Goldens `0.00%` diff).
- **SC-004**: All 5 operational deliverables in `mobile/docs/operations/` and Spec Kit `005-production-reliability-ops-hardening` reach **`Converged`**, and the final §XI Machine-Readable Summary Block reports honest measured values (`RELEASE_DECISION` reflecting remaining external blockers).
