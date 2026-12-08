# Implementation Plan: Hoa Nắng Mobile — Production Reliability, Multi-Tenant Scalability & Operational Hardening (`OPS-01..OPS-12`)

**Branch**: `feat/green-sunshine-rebuild-v3` | **Date**: 2026-12-08 | **Spec**: [spec.md](file:///Users/MAC/Developer/school-management-mobile/mobile/specs/005-production-reliability-ops-hardening/spec.md)

## Summary

Harden Hoa Nắng Mobile (`0.2.4+6`, monorepo `HEAD` `688d8591609866381b2c524e6d5ae0fea8189bfd` / standalone `ec1f37c5afe4f0537c2947aa7c19bb6262bae9c3`) across all 12 operational domains (`OPS-01..OPS-12`) and 28 features without adding third-party runtime SDKs, modifying `backend/`, or regressing the verified `004-final-mobile-deep-audit` working tree (`1,328` baseline tests). Execute in strict waves: Wave 1 (`OPS-01` P0 credential purge & redacted secret scanner) → Wave 2 (`OPS-02..05` startup recovery, strict API response & pagination contracts, crash-safe preference migration, single-source version provenance) → Wave 3 (`OPS-06..07` Backend compatibility `426`/`requestId` & multi-tenant/school-year/`SchoolTime` isolation) → Wave 4 (`OPS-08..10` supply-chain gates, Gradle SHA-256 pinning, asset/size audit, `50x` runtime endurance) → Wave 5 (`OPS-11..12` preview-before-copy safe diagnostics, ObjectId/UUID log redaction, 9-scenario incident runbook & 5 operational docs) → Wave 6 (full quality gates & Spec Kit convergence).

## Technical Context

- **Language / Runtime**: Dart `3.12.2`, Flutter `3.44.4` (`pubspec.lock` preserved unchanged; `0` new dependencies)
- **Architecture**: Feature-first Clean Architecture (`presentation -> domain <- data`), 100% Full `Bloc<Event, State>` (`0` `Cubit`), Design System Green & Sunshine (`AppColors`, `AppTypography` Nunito, `AppSpacing`, `AppRadius`), Bilingual L10n (`lib/l10n/arb/fragments/*_{vi,en}.arb`)
- **Storage**: `FlutterSecureStorage` (JWT + durable `'auth.session_state'`, fail-closed) + `SharedPreferencesStorage` (non-PII device/UX preferences with versioned `PreferencesMigrator` `schemaVersion = 2` and cross-isolate `reload()`); `0` child/health/chat/finance PII on disk
- **Target Platforms**: Android (`minSdk 24`, `targetSdk 36`, 16 KB ELF aligned, R8 + shrinkResources, `allowBackup=false`) & iOS (`15.0+`, `UIScene`, `PrivacyInfo.xcprivacy`)
- **Constraints**: `BACKEND_EDITS = 0`; `0` `TextOverflow.ellipsis` in `lib/`; `0` plaintext credentials printed or logged; host disk budget `~1.1 GiB` free (clean temporary `build/` outputs immediately after native Gradle verification).

## Constitution Check (`v1.2.0`)

- **Principle I (Child Safety, Multi-Tenant Isolation & Zero-Trust Privacy)**: PASS — Purges tracked test credentials (`OPS-01`), blocks cross-identity `/auth/me` revalidation drift (`OPS-07`), redacts ObjectIds/UUIDs/tokens (`OPS-11`), keeps `0` PII on disk and `0` third-party telemetry SDKs (`OPS-12`).
- **Principle II (Clean Architecture & 100% Full BLoC)**: PASS — All recovery/diagnostic UI and state transitions respect layer boundaries with `0` `Cubit` and pure-Dart `domain/`.
- **Principle III (Mutation Safety & Concurrency)**: PASS — `426`/`410`/`501` never auto-retry; `requireDataList` fails closed instead of silently dropping corrupt medical/tuition records.
- **Principle IV (Micro-Tokens, Bilingual L10n & Universal A11y)**: PASS — Recovery & diagnostic views use canonical tokens, VI/EN parity, `>= 48dp` targets, `Semantics`, and `320dp @ 200%` text scaling without `TextOverflow.ellipsis`.
- **Principle V (Falsifiable Testing & 5-Gate Verification)**: PASS — Every `OPS-NEW-xxx` fix starts with a failing test (`Red -> Green`) and passes all 5 automated quality gates + new secret/provenance/supply-chain gates.
- **Principle VI (Simplicity & Surgical Changes)**: PASS — Deep cohesive enhancements to existing modules (`bootstrap.dart`, `api_response.dart`, `preferences_storage.dart`, `app_build_info.dart`, `redacted_logger.dart`) without wrapper bloat or new packages.

## Project Structure

### Documentation (this feature & §X deliverables)
```text
mobile/specs/005-production-reliability-ops-hardening/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── operational-hardening-contracts.md
├── checklists/
│   ├── requirements.md
│   └── ops-security-reliability.md
└── tasks.md

mobile/docs/operations/
├── MOBILE_OPERATIONAL_HARDENING_REPORT.md
├── MOBILE_COMPATIBILITY_AND_MIGRATION_MATRIX.md
├── MOBILE_PERFORMANCE_BASELINE.md
├── MOBILE_SECURITY_INCIDENT_AND_RELEASE_RUNBOOK.md
└── MOBILE_BACKEND_OPERATIONAL_HANDOFF.md
```

### Source Code & Tooling Touched
```text
mobile/
├── docs/handoff/
│   ├── INTERNAL_RELEASE_HANDOFF.md          # OPS-01 sanitized
│   └── TEST_ACCOUNTS_TEMPLATE.example.md    # OPS-01 placeholder template
├── android/gradle/wrapper/
│   └── gradle-wrapper.properties            # OPS-08 distributionSha256Sum pinned
├── lib/
│   ├── bootstrap.dart                       # OPS-02 pre-runApp recovery, single-flight retry, ErrorWidget.builder
│   ├── app/di/injector.dart                 # OPS-02 resetDependencies() + single-flight guard
│   ├── app/shell/
│   │   ├── app_lifecycle_observer.dart      # OPS-04 preferences reload() on resume
│   │   └── selection_scope.dart             # OPS-07 schoolYear & student status reactivity
│   ├── core/
│   │   ├── config/app_build_info.dart       # OPS-05 buildNumber, fullVersion, hex gitSha
│   │   ├── diagnostics/safe_diagnostics.dart# OPS-11 SafeDiagnosticSummary + route ID scrubber
│   │   ├── errors/failure.dart              # OPS-06 VersionIncompatibleFailure + requestId
│   │   ├── formatting/formatters.dart       # OPS-07 naive vs UTC SchoolTime guard
│   │   ├── localization/l10n.dart           # OPS-06/11 localized error taxonomy & requestId hint
│   │   ├── logging/redacted_logger.dart     # OPS-02/11 ObjectId/UUID/path redaction & safe ErrorWidget
│   │   ├── network/
│   │   │   ├── api_response.dart            # OPS-03 strict list element, integer, money & PageInfo validation
│   │   │   └── failure_mapper.dart          # OPS-06 HTTP 426 + sanitized x-request-id extraction
│   │   ├── storage/preferences_storage.dart # OPS-04 untyped type-safe reads, PreferencesMigrator v2, reload()
│   │   └── widgets/app_states.dart          # OPS-11 optional preview-before-copy diagnostic trigger
│   ├── features/
│   │   ├── auth/presentation/bloc/auth_bloc.dart # OPS-07 fail-closed on /auth/me user/tenant mismatch
│   │   └── settings/presentation/pages/account_page.dart # OPS-11 preview-before-copy diagnostic dialog
│   └── l10n/arb/fragments/                  # VI/EN ARB keys for recovery, 426, and safe diagnostics
├── tools/
│   ├── scan_secrets.py                      # OPS-01 redacted secret scanner + --self-test
│   ├── verify_version_provenance.py         # OPS-05 version/build/tag/hash provenance gate + --self-test
│   ├── verify_supply_chain.py               # OPS-08 workflow SHA/permissions/Gradle checksum/lockfile gate
│   └── run_quality_gates.sh                 # Wired with secret, provenance & supply-chain gates
└── test/qa/
    ├── ops_wave2_core_reliability_test.dart
    ├── ops_wave3_multitenant_compatibility_test.dart
    ├── ops_wave4_performance_soak_test.dart
    └── ops_wave5_diagnostics_support_test.dart
```
*(Plus root `../.gitignore`, `../.githooks/pre-commit`, and `../.github/workflows/{mobile-quality-gates.yml,mobile-release.yml}`)*
