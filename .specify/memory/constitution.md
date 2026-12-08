# Hoa Nắng School Mobile Constitution

## Core Principles

### I. Child Safety, Multi-Tenant Isolation & Zero-Trust Privacy (NON-NEGOTIABLE)
- Every read and write operation MUST respect server-authoritative tenant (`tenantId`), role (`RBAC`), and feature-module (`TenantModules`) boundaries; client UI hiding is convenience only, never a substitute for server enforcement.
- Personal data of children, medical/allergy records, pickup identities, tuition invoices, and staff payroll MUST reside in memory only; persisting sensitive domain records to local disk is strictly forbidden. Auth credentials MUST reside exclusively in OS-backed `FlutterSecureStorage`.
- Private student care notes MUST be isolated to the exact linked child (`noteFor(studentId)`); sensitive identifiers (health insurance codes, payroll amounts) MUST be masked by default (`PrivacyMask`) with an app-switcher privacy shield (`_PrivacyShieldOverlay`).
- `print()`, `debugPrint()`, `badCertificateCallback`, and hardcoded secrets, plaintext QA credentials in git-tracked docs, or IP addresses are forbidden across production code and tracked documentation (`tools/scan_secrets.py` gate).

### II. Feature-First Clean Architecture & 100% Full BLoC (Zero-Cubit)
- Every feature under `lib/features/<feature>/` MUST maintain strict inward dependency direction: `presentation -> domain <- data`. `domain/` MUST remain pure Dart (`0` Flutter, HTTP, DTO, or UI imports); `presentation/` MUST NOT import `data/` or `ApiClient`.
- State management MUST use `Bloc<Event, State>` (`bloc`, `flutter_bloc`, `bloc_concurrency`, `equatable`) exclusively. `Cubit`, GetX, Riverpod/Provider state holders, mutable singletons, and direct API calls inside Widgets are strictly forbidden (`0` Cubit across the entire repository).
- BLoCs MUST NOT hold `BuildContext`, `TextEditingController`, `ScrollController`, `FocusNode`, `AnimationController`, navigation, or dialog calls, and MUST NOT expose public methods or fields outside the `Bloc` contract.

### III. Mutation Safety, Concurrency Discipline & Honest Failure States
- HTTP mutations (`POST`, `PUT`, `PATCH`, `DELETE`) MUST NOT auto-retry. Network or timeout failures during writes MUST surface an explicit unknown-outcome state (`AppUnknownWriteState`) prompting verification reload rather than assuming failure or success.
- Child pickup handovers, undo handovers, class attendance, meal-serving receipts, and financial records MUST NEVER use optimistic UI updates; state changes ONLY after server confirmation.
- Scope-switching loads (switching child or classroom) MUST use `restartable()` with `Cancellation` tokens and generation guards so stale responses from a previous child or classroom are discarded. User-triggered submissions MUST use `droppable()` or `sequential()` to prevent duplicate writes.
- Every screen MUST implement all 4 states (`loading`, `empty`, `error`, `success`), preserve existing data during failed pull-to-refresh, and wipe all session-scoped BLoCs (`SessionScope`) upon account logout or switch.

### IV. Micro-Token Design System, Bilingual L10n & Universal Accessibility
- All UI spacing, radii, typography (`Nunito`), and semantic colors MUST consume canonical tokens (`AppSpacing` 10-step scale `4dp–64dp`, `AppRadius`, `AppTypography`, `AppColors`). Raw spacing literals, hardcoded colors, and `TextOverflow.ellipsis` on readable content are prohibited.
- User-facing copy MUST be 100% localized in both Vietnamese and English via `lib/l10n/arb/fragments/<feature>_{vi,en}.arb` with `0` hardcoded Vietnamese strings in `lib/`.
- Every interactive control MUST provide a touch target `>= 48dp`, explicit `Semantics`, Light and Dark theme parity, and overflow-free layout down to `320dp` width at `200%` text scaling (`TextScaler.linear(2.0)`).

### V. Falsifiable Testing & 5-Gate Automated Verification (NON-NEGOTIABLE)
- Every bug fix MUST begin with a failing reproduction test; every test MUST fail when the production invariant it guards is broken (no tautological mock-echo tests, no mocking the unit under test).
- Suppressing errors via `// ignore:`, empty `catch (_) {}`, `skip: true`, or deleting tests to pass CI is strictly prohibited.
- Before any work is eligible for completion, all 5 automated gates MUST exit `0`: (1) `dart format` (`120` cols) + ARB sync, (2) `flutter analyze --fatal-infos --fatal-warnings`, (3) `check_architecture.dart` (`0` violations, `0` cycles, `0` Cubit), (4) `check_quality_metrics.dart` ratchet, and (5) full `flutter test` + `0.00%` pixel-diff golden tests.

### VI. Simplicity, Deep Modules (APoSD) & Surgical Changes
- Prefer deep, cohesive modules with simple interfaces over shallow pass-through wrappers (`1-to-1` forwarding `UseCase`s, speculative abstractions, or mechanical helper splitting). File and function length thresholds act as review advisories, whereas nesting `<= 4`, positional params `<= 3`, BLoC handlers `<= 12`, and class methods `<= 18` are enforced by baseline ratchet.
- Every line in a diff MUST trace directly to the active specification and task list; unrelated formatting or refactoring outside scope is prohibited.

## Security & Platform Constraints

- **Supported Runtime**: Flutter `3.44.4` / Dart `3.12.2` targeting Android & iOS mobile clients for the 7 non-admin school roles (`parent`, `teacher`, `principal`, `accountant`, `hr`, `chef`, `guard`); `admin` and `superadmin` accounts MUST route to `/unsupported`.
- **Role Boundaries**: Parents have strictly read-only access to tuition/receipts and official student records (requesting edits via reviewed change requests); Teachers have strictly read-only visibility into student leave approval status and personal payroll slips.
- **Timezone Discipline**: All school business dates (`yyyy-MM-dd`) MUST resolve in school time (`Asia/Ho_Chi_Minh`, `UTC+7`) via `SchoolTime`, never via raw UTC string slicing.
- **Distribution Channel & Artifact Integrity**: Store builds (`APP_CHANNEL=store`, the default for production/AAB) MUST fail-closed against external self-update permissions (`REQUEST_INSTALL_PACKAGES`), binary downloaders, and installer channels. Internal APK updates (`APP_CHANNEL=internal`) MUST verify streaming SHA-256 digest, package identity (`applicationId`), monotonic `versionCode`, and signing certificate lineage before invoking the system package installer.
- **Cross-Process Logout Durability & Versioned Storage Migration**: Session revocation MUST persist a non-PII durable revocation marker in secure storage prior to or alongside token deletion so a failed keystore delete cannot silently resurrect a logged-out session after process restart. Device preferences (`SharedPreferencesStorage`) MUST guard against corrupted/legacy key types without wiping valid settings and commit schema migrations atomically only after write verification.
- **Startup Fault Recovery & Single-Source Provenance**: Pre-`runApp()` bootstrap MUST fail-closed on invalid environment configuration and render a dependency-free bilingual recovery UI (`BootstrapRecoveryApp`) with single-flight DI reset/retry on recoverable local faults, never exposing stack traces, internal URLs, or PII. `pubspec.yaml`, `AppBuildInfo`, native manifests, and CI release tags MUST share verified single-source version and SHA-256 provenance (`tools/verify_version_provenance.py`).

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
9. `/speckit-converge` — Audit actual codebase against `constitution.md`, `spec.md`, `plan.md`, and `tasks.md` (append-only). A feature is **COMPLETE (`CONVERGED & VERIFIED`)** if and only if `/speckit-converge` reports **`Converged`** (`0` `missing`, `partial`, `contradicts`, or `unrequested` gaps) AND all 5 automated quality gates exit `0` (with any physical-hardware-only checks explicitly labeled `DEVICE_ONLY`).

## Governance

- This Constitution supersedes ad-hoc conventions across the mobile workspace. Any code or plan contradicting a `MUST` rule in Principles I–VI is classified as a `CRITICAL` finding during `/speckit-analyze` and `/speckit-converge`.
- Amendments require updating `.specify/memory/constitution.md` via `/speckit-constitution`, documenting rationale, and incrementing the semantic version (`MAJOR` for incompatible principle removals/redefinitions, `MINOR` for new principles or expanded obligations, `PATCH` for wording clarifications).
- Runtime engineering guidance in `AGENTS.md` and `.agents/rules/*.md` MUST remain aligned with this Constitution.

**Version**: 1.2.0 | **Ratified**: 2026-12-05 | **Last Amended**: 2026-12-08
