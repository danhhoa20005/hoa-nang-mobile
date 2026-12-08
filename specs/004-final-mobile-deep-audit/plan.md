# Implementation Plan: Final Mobile Deep Audit & Corrective Implementation

**Branch**: `feat/green-sunshine-rebuild-v3` (`004-final-mobile-deep-audit`) | **Date**: 2026-12-08 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/004-final-mobile-deep-audit/spec.md` and `/Users/MAC/Developer/mamnon/HOA_NANG_FINAL_MOBILE_DEEP_AUDIT_FIX_SPEC.md`

## Summary

Close all 16 deep-audit findings (`AUD-01`..`AUD-16`), map and execute all 72 audit test groups (`A01-T01`..`A16-T03`), and audit all 28 features (`R01`..`R28`) against shared invariants `X01`..`X10` on Hoa Nắng Mobile without modifying `backend/`, without adding dependencies (`pubspec.lock` preserved), and without auto-committing or releasing. Every defect follows a strict failing-reproduction-first workflow before surgical Clean Architecture + Full BLoC remediation.

## Technical Context

**Language/Version**: Dart `3.12.2` / Flutter `3.44.4`, Kotlin (JVM 17, Android Gradle Plugin / Gradle `9.1.0`), Swift (iOS `15.0+`)

**Primary Dependencies**: `bloc 9.2.2`, `flutter_bloc 9.1.2`, `bloc_concurrency 0.3.1`, `equatable 3.0.0`, `dio 5.11.1`, `flutter_secure_storage 11.2.0`, `connectivity_plus 7.3.2`, `firebase_core 5.2.0`, `firebase_messaging 17.1.0`, `go_router 18.1.4`, `get_it 9.3.0`, `shared_preferences 2.5.6` (`0` new packages added; `pubspec.lock` untouched)

**Storage**: RAM-only domain caches (`SessionScope` + `SessionEvents.clearSessionCaches()`); JWT and non-PII durable revocation marker exclusively in `FlutterSecureStorage`; non-sensitive UI preferences in `SharedPreferences`; internal APK staging confined to native `cacheDir/app_updates`

**Testing**: `flutter_test`, `bloc_test 10.0.1`, `mocktail 1.0.5`, canonical Linux/macOS Golden tests (`0.00%` pixel diff), `aapt2` / Gradle manifest & compiled AAB verification

**Target Platform**: Android (`minSdk 24`, `targetSdk 36`, 16 KB ELF page-aligned) & iOS (`15.0+`)

**Project Type**: Mobile application (`mobile/` inside monorepo, mirrored standalone to `hoa-nang-mobile`)

**Performance Goals**: `60/120 Hz` smooth scrolling, bounded `25s` monotonic GET deadline, bounded `5s` logout timeout with active socket cancellation, `<= 180 MiB` streaming APK download cap with O(1) chunk memory

**Constraints**: `0` `Cubit`, `0` `TextOverflow.ellipsis` in `lib/`, `0` `// ignore:`, `0` `skip:` tests, `0` `backend/` modifications, `0` unapproved Firebase/Crashlytics/Store production enablement, `0` auto-commit/push/release

**Scale/Scope**: `28` feature modules (`970+` `lib/` Dart files, `222+` test files, `7` non-admin school roles)

## Constitution Check

*GATE: Passed prior to Phase 0 research and re-verified after Phase 1 design against Constitution v1.1.0.*

- **Principle I (Child Safety, Multi-Tenant Isolation & Zero-Trust Privacy)**: PASS — No child/financial/chat PII persisted to disk; durable logout marker stores only opaque `'active'`/`'revoked'` status; FCM payloads reject malformed IDs and gate unverified child scopes.
- **Principle II (Feature-First Clean Architecture & 100% Full BLoC)**: PASS — Pure Dart domain entities/usecases (`0` Flutter/Dio imports in `domain/`), `0` Cubit, no public BLoC methods/fields outside `Bloc` contract.
- **Principle III (Mutation Safety, Concurrency & Honest Failure States)**: PASS — Zero mutation retries; `SaveClassAttendance` & batch mutations accept `Cancellation` and distinguish `saved`, `alreadyExists`, `failed`, `unknown`, and `notAttempted`.
- **Principle IV (Micro-Token Design System, Bilingual L10n & Universal Accessibility)**: PASS — Preserves nonlinear platform `TextScaler`, `0.88x` minimum floor, `0` `TextOverflow.ellipsis`, VI/EN ARB parity, `320dp @ 200%` layout safety.
- **Principle V (Falsifiable Testing & 5-Gate Automated Verification)**: PASS — Red-before-green repro tests for every confirmed bug; all 5 gates + AAB/APK manifest checks exit `0`.
- **Principle VI (Simplicity, Deep Modules & Surgical Changes)**: PASS — Zero redundant wrappers, zero new dependencies, structural metrics ratchet preserved.

## Project Structure

### Documentation (this feature)

```text
specs/004-final-mobile-deep-audit/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── checklists/
│   ├── requirements.md
│   └── security-ux-concurrency.md
├── contracts/
│   └── audit-remediation-contracts.md
└── tasks.md
```

### Source Code (`mobile/` root)

```text
lib/
├── app/
│   ├── app.dart                                   # AUD-08 post-frame route/dialog recheck, AUD-13 TextScaler scope
│   └── config/app_config.dart                     # AUD-01 explicit AppDistributionChannel (store/internal/dev)
├── core/
│   ├── crypto/sha256_hasher.dart                  # AUD-02 pure-Dart FIPS 180-4 streaming SHA-256 (0 new deps)
│   ├── network/
│   │   ├── api_client.dart                        # AUD-09 end-to-end monotonic deadline timer + cancel token
│   │   ├── network_info.dart                      # AUD-15 epoch-ordered connectivity snapshot vs stream
│   │   └── retry_policy.dart                      # AUD-09 monotonic clock / total budget enforcement
│   ├── session/session_events.dart                # AUD-04 fault-isolated clearSessionCaches loop
│   ├── storage/token_storage.dart                 # AUD-04 durable cross-process revocation marker
│   ├── theme/app_text_scale.dart                  # AUD-13 nonlinear TextScaler wrapper with 0.88x floor
│   └── widgets/app_readable_text.dart             # AUD-13 safe long-token & accessibility scaling check
└── features/
    ├── app_update/                                # AUD-01, AUD-02, AUD-11, AUD-12, AUD-14
    ├── attendance/                                # AUD-07 batch cancellation, per-row notAttempted, response check
    ├── auth/                                      # AUD-04 start-bound generation, cancellable logout, durable clear
    ├── notifications/                             # AUD-05, AUD-06, AUD-10 single-flight FID & strict payload scope
    ├── tuition/                                   # AUD-03 strict mandatory IDs & fail-closed scope verification
    └── [other audited modules R01..R28]           # Targeted surgical fixes only where NEW-xxx defects reproduce

android/app/
├── build.gradle.kts                               # AUD-01 explicit appDistributionChannel fail-closed Store gate
└── src/
    ├── main/kotlin/.../MainActivity.kt            # AUD-01/02/12 archive identity/versionCode/signer/SHA-256 & cancel
    ├── main/res/xml/apk_installer_paths.xml       # AUD-01 move to src/selfupdate/res/xml/ so Store has 0 APK paths
    └── selfupdate/AndroidManifest.xml             # AUD-01 FileProvider + REQUEST_INSTALL_PACKAGES isolated to Internal

tools/
└── verify_distribution_channel.py                 # AUD-01 automated Store AAB / merged manifest verifier (aapt2/zip)

docs/qa/
└── FINAL_MOBILE_DEEP_AUDIT_FIX_REPORT.md          # AUD-16 authoritative report + 28-module & 72-test matrices
```

**Structure Decision**: Keep existing feature-first Clean Architecture inside `mobile/` with surgical enhancements in-place; isolate Android `FileProvider` and `apk_installer_paths.xml` strictly inside `android/app/src/selfupdate/` so Store AAB builds carry neither `REQUEST_INSTALL_PACKAGES` nor any APK `FileProvider` metadata.

## Complexity Tracking

No Constitution violations exist; no complexity exceptions required.
