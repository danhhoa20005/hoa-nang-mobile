# Kindexa Mobile Constitution

## Core Principles

### I. Child Safety, Multi-Tenant Isolation & Zero-Trust Privacy (NON-NEGOTIABLE)
- Every read and write operation MUST respect server-authoritative tenant (`tenantId`), role (`RBAC`), position subtype (`vice-principal`, support staff), and feature-module (`TenantModules`) boundaries; client UI hiding is convenience only, never a substitute for server enforcement.
- Personal data of children, medical/allergy records, pickup identities, tuition invoices, and staff payroll MUST reside in memory only; persisting sensitive domain records to local disk is strictly forbidden. Auth credentials and durable session markers MUST reside exclusively in OS-backed `FlutterSecureStorage` and fail closed (`StorageFailure`) on unexpected type or platform errors.
- Child allergy, dietary restriction, medical condition, and pickup roster parsers MUST fail closed (`MalformedResponseFailure`) on non-list payloads, wrong-typed elements, missing/duplicate student identifiers, mismatched classroom/date scope, or unverified allergy entries—never silently downgrading malformed safety data into empty or "no allergy" states.
- Private student care notes MUST be isolated to the exact linked child (`noteFor(studentId)`); sensitive identifiers (health insurance codes, payroll amounts) MUST be masked by default (`PrivacyMask`) with an app-switcher privacy shield (`_PrivacyShieldOverlay`).
- `print()`, `debugPrint()`, `badCertificateCallback`, and hardcoded secrets, plaintext QA credentials in git-tracked docs, or IP addresses are forbidden across production code and tracked documentation (`tools/scan_secrets.py` gate).

### II. Feature-First Clean Architecture & 100% Full BLoC (Zero-Cubit)
- Every feature under `lib/features/<feature>/` MUST maintain strict inward dependency direction: `presentation -> domain <- data`. `domain/` MUST remain pure Dart (`0` Flutter, HTTP, DTO, or UI imports); `presentation/` MUST NOT import `data/` or `ApiClient`.
- State management MUST use `Bloc<Event, State>` (`bloc`, `flutter_bloc`, `bloc_concurrency`, `equatable`) exclusively. `Cubit`, GetX, Riverpod/Provider state holders, mutable singletons, and direct API calls inside Widgets are strictly forbidden (`0` Cubit across the entire repository).
- BLoCs MUST NOT hold `BuildContext`, `TextEditingController`, `ScrollController`, `FocusNode`, `AnimationController`, navigation, or dialog calls, and MUST NOT expose public methods or fields outside the `Bloc` contract.

### III. Mutation Safety, Concurrency Discipline & Honest Failure States
- HTTP mutations (`POST`, `PUT`, `PATCH`, `DELETE`) MUST NOT auto-retry. Network, timeout, or post-write malformed/mismatched-identity failures during mutations MUST surface an explicit unknown-outcome state (`AppUnknownWriteState`) and enforce a BLoC-level mutation lock (`canMutate == false`) blocking duplicate submissions, edits, back/preview bypasses, or undo actions until a real scoped server `GET` reconciliation succeeds (retaining the lock if the verification `GET` fails).
- Child pickup handovers, undo handovers, class attendance, meal-serving receipts, student health updates, and financial records MUST NEVER use optimistic UI updates; state changes ONLY after server confirmation and post-mutation identity verification (`expectedStudentId` / `expectedClassroomId` / `expectedDateKey`).
- Date-scoped operational rosters (such as teacher child pickup) MUST compare loaded roster effective dates against `SchoolTime.todayKey()` (`Asia/Ho_Chi_Minh`, `UTC+7`) so rosters held across midnight become read-only/stale and block mutations until reloaded, without mislabeling yesterday's data as today's.
- Scope-switching loads (switching child, classroom, or tenant module availability) MUST use `restartable()` with `Cancellation` tokens and generation guards so stale responses—both success and failure—from a previous scope are discarded. User-triggered submissions MUST use `droppable()` or `sequential()` to prevent duplicate writes.
- Every screen MUST implement all required states (`loading`, `empty`, `error`, `success`, plus `unknown` and `module-unavailable` where applicable), keep scope/segment selectors accessible outside error bodies, preserve existing data during failed pull-to-refresh, and wipe all session-scoped BLoCs (`SessionScope`) upon account logout or switch.

### IV. Micro-Token Design System, Bilingual L10n & Universal Accessibility
- All UI spacing, radii, typography (`Nunito`), and semantic colors MUST consume canonical tokens (`AppSpacing` 10-step scale `4dp–64dp`, `AppRadius`, `AppTypography`, `AppColors`). Raw spacing literals, hardcoded colors, routine typography below `12sp`, and `TextOverflow.ellipsis` on critical readable content are prohibited.
- Text rendering MUST respect OS accessibility text scaling (`100%` to `200%`, `TextScaler.linear(2.0)`): adaptive text widgets MUST prefer multi-line wrapping/reflow and MUST NOT divide out or paint-shrink text below the OS-requested scale factor to hide layout overflow.
- User-facing copy MUST be 100% localized in both Vietnamese and English via `lib/l10n/arb/fragments/<feature>_{vi,en}.arb` with `0` hardcoded Vietnamese strings in `lib/`.
- Every interactive control MUST provide a touch target `>= 48dp`, parity across supported runtime themes (the current product is Light-only; Dark remains an optional component compatibility test), overflow-free layout down to `320dp` width at `200%` text scaling, and complete `Semantics`—any interactive wrapper using `excludeSemantics: true` MUST expose `SemanticsAction.tap` (`onTap`) when enabled and omit executable tap actions when disabled or loading.

### V. Falsifiable Testing, Coverage Ratchet & Honest Verification Gates (NON-NEGOTIABLE)
- Every bug fix MUST begin with a failing reproduction test; every test MUST fail when the production invariant it guards is broken (no tautological mock-echo tests, no mocking the unit under test).
- Suppressing errors via `// ignore:`, empty `catch (_) {}`, `skip: true`, relaxing golden tolerances, or raising baseline debt ceilings to pass CI is strictly prohibited.
- Before any work is eligible for completion, all automated gates in `TZ=UTC bash tools/run_quality_gates.sh --full` MUST exit `0`: (0) redacted secret scan, version provenance & supply-chain checks, (1) `dart format` (`120` cols) + ARB sync, (2) `flutter analyze --fatal-infos --fatal-warnings`, (3) `check_architecture.dart` (`0` violations, `0` cycles, `0` Cubit), (4) `check_quality_metrics.dart` ratchet, and (5) full `flutter test` (`0.00%` pixel-diff golden tests + multi-timezone suite) + LCOV coverage ratchet (`tools/verify_coverage_ratchet.py`) with transparent `total`, `handwritten` (excluding `lib/l10n/gen`), `domain/data/bloc`, and `critical_paths` denominators.
- Verification records MUST strictly separate `PASS`, `FAIL`, `NOT_RUN`, `BLOCKED_EXTERNAL`, and `DEVICE_ONLY` with commit SHA, environment, command, timestamp, and exit code; unexecuted or mock-only checks MUST NEVER be labeled production/device `PASS`.

### VI. Simplicity, Deep Modules (APoSD) & Surgical Changes
- Prefer deep, cohesive modules with simple interfaces over shallow pass-through wrappers (`1-to-1` forwarding `UseCase`s, speculative abstractions, or mechanical helper splitting). File (`350` LOC) and function (`40` LOC) length thresholds act strictly as review advisories—never split cohesive linear code into fragmented micro-files merely to satisfy line counts—whereas nesting `<= 4`, positional params `<= 3`, BLoC handlers `<= 12`, and class methods `<= 18` are enforced by baseline ratchet (tightening only downward).
- Every line in a diff MUST trace directly to the active specification and task list; unrelated formatting or refactoring outside scope is prohibited.

## Security & Platform Constraints

- **Supported Runtime & Patched TLS Floor**: Flutter `3.47.9` / Dart `3.13.7+` (minimum `Flutter >= 3.47.8` / `Dart >= 3.13.7` remediating Android outbound TLS advisory `GHSA-frr6-h895-5pxp`), Android `compileSdk=36` / `targetSdk=36` / `minSdk=24` (`16 KB` ELF alignment), and iOS minimum deployment target `15.0` (built with Xcode `26+` / iOS `26` SDK) targeting the 7 non-admin school roles (`parent`, `teacher`, `principal`, `accountant`, `hr`, `chef`, `guard`); `admin` and `superadmin` accounts MUST route to `/unsupported`.
- **Role & Capability Boundaries**: Parents have strictly read-only access to tuition/receipts and official student records (requesting edits via reviewed change requests); Teachers have strictly read-only visibility into student leave approval status and personal payroll slips; Principal vs Vice-Principal and multi-module tenants MUST filter segments and API calls strictly to enabled `TenantModules` and role permissions.
- **Timezone Discipline**: All school business dates (`yyyy-MM-dd`) MUST resolve in school time (`Asia/Ho_Chi_Minh`, `UTC+7`) via `SchoolTime`, never via raw UTC string slicing or device-local timezone assumptions.
- **Distribution Channel, Legal URLs & Feature Safety Gates**: Store builds (`APP_CHANNEL=store`, default for production/AAB/IPA) MUST fail-closed against external self-update permissions (`REQUEST_INSTALL_PACKAGES`), installer channels, Personal development signing teams, and missing/placeholder public `https://` legal/support URLs, while providing direct external browser opening (with copy fallback) and compile-time safety gating (`CHAT_ENABLED`, `FCM_ENABLED` + `FCM_PROD_APPROVED`) when external backend moderation or push transport is not yet provisioned.
- **Cross-Process Logout Durability, Versioned Storage & Safe Release Diagnostics**: Session revocation MUST persist a non-PII durable revocation marker in secure storage prior to or alongside token deletion (`fail-closed` on `TypeError`/`PlatformException`). Device preferences (`SharedPreferencesStorage`) MUST guard against corrupted key types and migrate atomically. Uncaught release-mode runtime/network faults MUST record only sanitized, non-PII diagnostic metadata in bounded RAM (`0` disk PII, `0` unapproved third-party telemetry SDKs) surfaced via user-previewed `SafeDiagnosticSummary`.

## 9-Command SDD Completion Workflow

All specification-driven features and roadmaps MUST execute the complete 9-command GitHub Spec Kit (`v1.4.8`) lifecycle:

1. `/speckit-constitution` — Maintain governing principles in `.specify/memory/constitution.md`.
2. `/speckit-specify` — Capture technology-agnostic user stories, `FR-###`, `SC-###`, and `checklists/requirements.md`.
3. `/speckit-clarify` — Resolve high-impact ambiguities directly into `spec.md` before technical design.
4. `/speckit-plan` — Produce `plan.md`, `research.md`, `data-model.md`, `contracts/`, and `quickstart.md` passing Constitution Check.
5. `/speckit-checklist` — Generate domain requirements-quality checklists (`checklists/*.md`).
6. `/speckit-tasks` — Decompose work into phased, dependency-ordered tasks (`tasks.md`) with `[P]` parallel markers.
7. `/speckit-analyze` — Perform read-only cross-artifact alignment analysis (`0` `CRITICAL`/`HIGH` conflicts before coding).
8. `/speckit-implement` — Check checklist gates, execute phased tasks, verify tests, and mark completed tasks `[X]`.
9. `/speckit-converge` — Audit actual codebase against `constitution.md`, `spec.md`, `plan.md`, and `tasks.md` (append-only). A feature is **COMPLETE (`CONVERGED & VERIFIED`)** if and only if `/speckit-converge` reports **`Converged`** (`0` `missing`, `partial`, `contradicts`, or `unrequested` gaps) AND all automated quality gates exit `0` (with any external or physical-hardware checks honestly classified as `BLOCKED_EXTERNAL` or `DEVICE_ONLY`).

## Amendment 2026-12-09

Version 2.0.0 reconciles Principle IV with the existing owner-approved Light-only runtime described in `docs/production_upgrade/IMPLEMENTATION_REPORT.md`. It removes the obsolete runtime Dark-mode obligation; component Dark tests remain useful compatibility checks. Full OS-requested text scaling, 48dp targets, and all safety and verification obligations remain mandatory.

## Governance

- This Constitution supersedes ad-hoc conventions across the mobile workspace. Any code or plan contradicting a `MUST` rule in Principles I–VI is classified as a `CRITICAL` finding during `/speckit-analyze` and `/speckit-converge`.
- Amendments require updating `.specify/memory/constitution.md` via `/speckit-constitution`, documenting rationale, and incrementing the semantic version (`MAJOR` for incompatible principle removals/redefinitions, `MINOR` for new principles or expanded obligations, `PATCH` for wording clarifications).
- Runtime engineering guidance in `AGENTS.md` and `.agents/rules/*.md` MUST remain aligned with this Constitution.

**Version**: 2.0.0 | **Ratified**: 2026-12-05 | **Last Amended**: 2026-12-09
