# Tasks: Hoa Nắng Mobile — Production Reliability, Multi-Tenant Scalability & Operational Hardening (`OPS-01..OPS-12`)

**Input**: `/Users/MAC/Developer/school-management-mobile/mobile/specs/005-production-reliability-ops-hardening/`

## Phase 1: Wave 0 — Baseline & Spec Kit Alignment

- [X] T001 Verify workspace baseline (`HEAD` `688d8591609866381b2c524e6d5ae0fea8189bfd`, standalone `ec1f37c5afe4f0537c2947aa7c19bb6262bae9c3`, `0.2.4+6`, `0` `backend/` edits) and preserve all `004-final-mobile-deep-audit` fixes
- [X] T002 Amend `.specify/memory/constitution.md` (`v1.2.0`), point `.specify/feature.json` to `specs/005-production-reliability-ops-hardening`, and author complete Spec Kit artifacts (`spec.md`, `plan.md`, `research.md`, `data-model.md`, `quickstart.md`, `contracts/`, `checklists/`, `tasks.md`)

---

## Phase 2: Wave 1 — Immediate Security (`OPS-01` / `OPS-NEW-001`, Priority: P0)

- [X] T003 Author redacted secret scanner `mobile/tools/scan_secrets.py` (`--staged`, `--self-test` positive/negative fixtures, zero raw secret output) and run RED scan against current working tree before sanitization
- [X] T004 Sanitize `mobile/docs/handoff/INTERNAL_RELEASE_HANDOFF.md`, create `mobile/docs/handoff/TEST_ACCOUNTS_TEMPLATE.example.md` with `<PLACEHOLDER>` fields, and harden `../.gitignore` & `mobile/.gitignore`
- [X] T005 Wire `python3 tools/scan_secrets.py` into `mobile/tools/run_quality_gates.sh`, `../.githooks/pre-commit`, and `../.github/workflows/mobile-quality-gates.yml`, then verify GREEN (`--self-test` + full repo scan `0` leaks)

---

## Phase 3: Wave 2 — Core Reliability (`OPS-02..OPS-05` / `OPS-NEW-002..009`, Priority: P0/P1)

- [X] T006 Write RED failing tests in `mobile/test/qa/ops_wave2_core_reliability_test.dart` covering `OPS-02` bootstrap fault injection/recovery, `OPS-03` malformed list/number/money/pagination + seeded fuzzing, `OPS-04` corrupted preferences/interrupted migration/`reload()`, and `OPS-05` `AppBuildInfo` provenance
- [X] T007 Implement `OPS-02` (`OPS-NEW-002`, `OPS-NEW-003`) in `mobile/lib/bootstrap.dart`, `mobile/lib/app/di/injector.dart`, and `mobile/lib/core/logging/redacted_logger.dart` (early error handlers, safe `ErrorWidget.builder`, single-flight `resetDependencies()`, dependency-free bilingual `BootstrapRecoveryApp`, fail-closed config error vs retryable storage/DI fault)
- [X] T008 [P] Implement `OPS-03` (`OPS-NEW-004`, `OPS-NEW-005`, `OPS-NEW-006`) in `mobile/lib/core/network/api_response.dart` (reject non-Map list elements in `requireDataList`, reject fractional/out-of-range integers in `JsonReader.integer`, bound `_parseStrictMoney`, clamp contradictory `PageInfo.fromJson`)
- [X] T009 [P] Implement `OPS-04` (`OPS-NEW-007`, `OPS-NEW-008`) in `mobile/lib/core/storage/preferences_storage.dart` and `mobile/lib/app/shell/app_lifecycle_observer.dart` (type-safe untyped getters, atomic idempotent `PreferencesMigrator` `schemaVersion = 2` purging any forbidden auth/PII keys without global wipe, and `reload()` on foreground resume)
- [X] T010 [P] Implement `OPS-05` (`OPS-NEW-009`) in `mobile/lib/core/config/app_build_info.dart`, `mobile/tools/verify_version_provenance.py` (`--self-test`, `--git-tag`, `--emit-manifest`), `../.github/workflows/mobile-release.yml`, and `mobile/tools/run_quality_gates.sh`; verify all Wave 2 tests GREEN

---

## Phase 4: Wave 3 — Multi-Tenant Lifecycle & Backend Compatibility (`OPS-06..OPS-07` / `OPS-NEW-010..012, 014a`, Priority: P0/P1)

- [X] T011 Write RED failing tests in `mobile/test/qa/ops_wave3_multitenant_compatibility_test.dart` covering HTTP `426`/`CLIENT_UPDATE_REQUIRED`, sanitized `x-request-id` extraction, `Formatters.time`/`dateTime` naive `SchoolTime` double-offset under `TZ=UTC`, `ClassScope`/`ChildScope` `schoolYear`/status reactivity, `TenantModules` revocation, and `/auth/me` user/tenant mismatch fail-closed logout
- [X] T012 Implement `OPS-06` (`OPS-NEW-010`) in `mobile/lib/core/errors/failure.dart`, `mobile/lib/core/network/failure_mapper.dart`, `mobile/lib/core/localization/l10n.dart`, and `mobile/lib/l10n/arb/fragments/core_{vi,en}.arb` (`VersionIncompatibleFailure`, sanitized `requestId`, `merge_arb.dart` + `flutter gen-l10n`)
- [X] T013 Implement `OPS-07` (`OPS-NEW-011`, `OPS-NEW-012`, `OPS-NEW-014a`) in `mobile/lib/core/formatting/formatters.dart`, `mobile/lib/app/shell/selection_scope.dart`, and `mobile/lib/features/auth/presentation/bloc/auth_bloc.dart`; verify all Wave 3 tests GREEN

---

## Phase 5: Wave 4 — Supply Chain, App Size & Runtime Performance (`OPS-08..OPS-10` / `OPS-NEW-013`, Priority: P1/P2)

- [X] T014 Implement `OPS-08` (`OPS-NEW-013`): compute and pin `distributionSha256Sum` in `mobile/android/gradle/wrapper/gradle-wrapper.properties`, author `mobile/tools/verify_supply_chain.py` (`--self-test` positive/negative checks on workflow SHAs, permissions, lockfiles, Gradle checksum, and font/asset licenses), and wire into `mobile/tools/run_quality_gates.sh` & CI
- [X] T015 Execute `OPS-09` full asset/font/ABI/R8 size audit across `mobile/assets/` (`207` files), `pubspec.yaml`, Android/iOS build configs (verifying dynamic asset loaders before any pruning and cleaning temporary `build/` outputs immediately)
- [X] T016 Execute `OPS-10` 28-feature resource disposal audit (`StreamSubscription`, `Timer`, `Controller`s), fix any leak found, and verify `mobile/test/qa/ops_wave4_performance_soak_test.dart` (`>= 50x` scope/tab/session transitions, bounded `ImageCache`, zero leaked subscriptions/timers)

---

## Phase 6: Wave 5 — User Support, Safe Diagnostics & Operational Documentation (`OPS-11..OPS-12` / `OPS-NEW-014b`, Priority: P1)

- [X] T017 Write RED failing tests in `mobile/test/qa/ops_wave5_diagnostics_support_test.dart` covering ObjectId/UUID/token redaction in `RedactedLogger`, `SafeDiagnosticSummary` route scrubbing & zero-PII guarantees, bilingual error messages across all 8 error categories, and preview-before-copy UI (`320dp @ 200%` Light/Dark VI/EN)
- [X] T018 Implement `OPS-11` (`OPS-NEW-014b`) in `mobile/lib/core/logging/redacted_logger.dart`, `mobile/lib/core/diagnostics/safe_diagnostics.dart`, `mobile/lib/core/widgets/app_states.dart`, `mobile/lib/features/settings/presentation/pages/account_page.dart`, and `mobile/lib/l10n/arb/fragments/{core,settings}_{vi,en}.arb`; verify Wave 5 tests GREEN
- [X] T019 [P] Author `mobile/docs/operations/MOBILE_OPERATIONAL_HARDENING_REPORT.md` (complete `OPS-01..12` + `OPS-NEW-001..` evidence + 28-feature × 10-dimension operational matrix) and `mobile/docs/operations/MOBILE_COMPATIBILITY_AND_MIGRATION_MATRIX.md`
- [X] T020 [P] Author `mobile/docs/operations/MOBILE_PERFORMANCE_BASELINE.md`, `mobile/docs/operations/MOBILE_SECURITY_INCIDENT_AND_RELEASE_RUNBOOK.md` (including `OPS-01` Git history remediation plan & 9 incident runbooks), and `mobile/docs/operations/MOBILE_BACKEND_OPERATIONAL_HANDOFF.md`, cross-linking existing `docs/release_readiness/01_ISSUE_REGISTRY.md` & `11_EXTERNAL_BLOCKERS.md`

---

## Phase 7: Wave 6 — Final Quality Gates, Spec Kit Convergence & §XI Summary

- [X] T021 Run all standalone operational verifiers (`scan_secrets.py`, `verify_version_provenance.py`, `verify_supply_chain.py`, `verify_distribution_channel.py --run-gradle-checks` + clean `build/`), `TZ=UTC bash tools/run_quality_gates.sh --full`, verify `BACKEND_EDITS == 0` & `git diff --check`, and run `/speckit-converge` to confirm `Converged`
