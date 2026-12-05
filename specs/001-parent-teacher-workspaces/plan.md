# Implementation Plan: Hoa Nắng Parent & Teacher Mobile Workspaces

**Branch**: `001-parent-teacher-workspaces` | **Date**: 2026-12-05 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-parent-teacher-workspaces/spec.md`

## Summary

Deliver and verify the complete 116-item Hoa Nắng Preschool Parent & Teacher mobile roadmap (`FR-001` through `FR-019`, `SC-001` through `SC-005`) inside the Flutter `3.44.4` / Dart `3.12.2` application while preserving all 7 existing non-admin operational shells. The architecture strictly enforces Feature-First Clean Architecture (`presentation -> domain <- data`), 100% Full BLoC (`bloc_concurrency` `restartable()` + `Cancellation` + `droppable()`), memory-only PII storage, server-authoritative RBAC and `TenantModules`, `AppSpacing` 10-step micro-tokens (`4dp–64dp`), synchronized `vi/en` ARB fragments (`4,424` keys), and 5 automated quality gates plus `0.00%` pixel-diff golden baselines.

## Technical Context

**Language/Version**: Dart `3.12.2` / Flutter `3.44.4`

**Primary Dependencies**: `bloc` & `flutter_bloc`, `bloc_concurrency`, `equatable`, `get_it`, `go_router`, `dio`, `flutter_secure_storage`, `intl`, `mocktail`, `bloc_test`

**Storage**: Memory-only runtime state for all student, health, care, pickup, tuition, and payroll domain data; `FlutterSecureStorage` (`TokenStorage`) for auth tokens; `SharedPreferences` (`PreferencesStorage`) strictly for non-PII UI preferences (theme, locale, text scale, last school code, onboarding flag)

**Testing**: `flutter test` (`1,098` unit, BLoC, widget, accessibility, and linked-flow tests), `14` visual golden baselines (`0.00%` pixel diff on macOS & Linux FreeType), custom static AST/regex gates (`check_architecture.dart`, `check_quality_metrics.dart`)

**Target Platform**: Android & iOS mobile devices (`320dp` minimum width up to tablet constrained width, Light & Dark modes, `100%–200%` text scaling)

**Project Type**: Mobile application (`mobile-app`) consuming REST JSON API (`/api/v1`)

**Performance Goals**: Smooth `60 Hz` (`<= 16.67 ms` frame budget) list scrolling across rosters, care timelines, and chat threads; instant cancellation of superseded scope requests on rapid child/classroom switching

**Constraints**: Zero Cubit; zero disk persistence of child/health/financial PII; zero auto-retry on HTTP mutations; zero optimistic UI updates on child handovers, attendance, meal receipts, or tuition; `Asia/Ho_Chi_Minh` (`UTC+7`) business dates via `SchoolTime`

**Scale/Scope**: `27` feature modules (`948` `lib/` files, `206` `test/` files), `4,424` bilingual L10n keys, `116` roadmap items across Parent (`5` tabs + sub-routes) and Teacher (`5` tabs + sub-routes) workspaces

## Constitution Check

*GATE: Evaluated before Phase 0 research and re-verified after Phase 1 design — PASS (`0` violations).*

| Principle | Gate Verification | Status |
|-----------|-------------------|--------|
| **I. Child Safety, Multi-Tenant Isolation & Zero-Trust Privacy** | Memory-only domain state; `TokenStorage` for JWTs; `noteFor(studentId)` private-note isolation; `PrivacyMask` on health insurance & payroll; `0` `print()`/`debugPrint()` | PASS |
| **II. Feature-First Clean Architecture & 100% Full BLoC** | Strict `presentation -> domain <- data`; `0` Cubit verified by `check_architecture.dart`; UI controllers owned exclusively by `StatefulWidget` | PASS |
| **III. Mutation Safety, Concurrency & Honest Failure States** | No retry on `POST/PUT/PATCH/DELETE`; `AppUnknownWriteState` on write timeouts; `restartable()` + `Cancellation` + generation counter on child/class switch; `droppable()` on submit; `SessionScope` full reset on account switch | PASS |
| **IV. Micro-Token Design System, Bilingual L10n & Accessibility** | `AppSpacing` 10-step scale (`4dp–64dp`); `4,424` `vi` == `4,424` `en` ARB keys (`0` hardcoded Vietnamese literals); `>= 48dp` touch targets; `320dp` + Dark + `200%` text scale verified | PASS |
| **V. Falsifiable Testing & 5-Gate Verification** | `1,098` tests (`0` skipped, `0` `// ignore:`), `14/14` goldens at `0.00%` diff, release APK built | PASS |
| **VI. Simplicity, Deep Modules & Surgical Changes** | Cohesive feature modules without pass-through bloat; baseline structural metrics ratchet held with `10` legacy items improved | PASS |

## Project Structure

### Documentation (this feature)

```text
specs/001-parent-teacher-workspaces/
├── spec.md              # Feature specification & session clarifications
├── plan.md              # Technical implementation plan (this file)
├── research.md          # Phase 0 architectural & API contract decisions
├── data-model.md        # Phase 1 entities, constrained fields & state machines
├── quickstart.md        # Phase 1 verification, test accounts & build runbook
├── checklists/          # Built-in & domain requirements-quality checklists
│   ├── requirements.md
│   └── security-ux-rbac.md
├── contracts/           # Phase 1 REST endpoint & role boundary contracts
│   └── rest-api-contracts.md
└── tasks.md             # Phase 2 dependency-ordered task list (/speckit-tasks)
```

### Source Code (repository root)

```text
lib/
├── app/
│   ├── di/              # GetIt composition root (injector.dart)
│   ├── router/          # Role-guarded GoRouter & centralized AppPaths
│   ├── shell/           # SessionScope, ChildScope, ClassScope, TenantModuleGate, UnreadBadgesBloc
│   └── theme/           # AppTheme, RoleTheme, AppSpacing, AppRadius, AppTypography
├── core/
│   ├── bloc/            # LoadStatus, SubmitStatus, bloc helpers
│   ├── errors/          # Sealed Failure hierarchy & localized error mapping
│   ├── formatting/      # SchoolTime (UTC+7) & cached Formatters
│   ├── network/         # ApiClient (Dio) & ApiEndpoints
│   ├── result/          # Result<T> & Cancellation token
│   ├── session/         # TenantModules constants
│   ├── storage/         # TokenStorage & PreferencesStorage
│   └── widgets/         # Shared accessible design-system components
├── features/
│   ├── auth/            # Splash, Onboarding, Login (auto school-code), ChangePassword, UnsupportedRole
│   ├── students/        # Shared Student entities/repo/usecases & ChildSelectorBloc
│   ├── parent_home/     # 6-slice independent Parent Home dashboard
│   ├── teacher_home/    # 6-slice independent Teacher Home dashboard + pinned dietary alerts
│   ├── classrooms/      # ClassSelectorBloc, ClassStudentsPage, StudentDetailPage, Student/Growth/Vaccination sheets
│   ├── health/          # Parent StudentHealthPage & 5-section StudentProfilePage
│   ├── profile_requests/# Parent ProfileRequestsPage (Old -> Proposed diff) & previewed form
│   ├── attendance/      # Parent monthly calendar & Teacher bulk/diff attendance with preview
│   ├── leave_requests/  # Parent create/filter/cancel leave & Teacher read-only cross-check
│   ├── daily_care/      # Parent Care Book (isolated private notes) & Teacher Care/History/PrivateNote sheets
│   ├── pickups/         # Parent authorized pickers/schedule/cancel & Teacher roster/OTP/handover/undo
│   ├── tuition/         # Parent period/status-filtered read-only invoices, adjustments & receipts
│   ├── nutrition/       # Parent published-only allergy-aware menu & Teacher menu/day-detail/meal-servings
│   ├── announcements/   # Class announcements (same-day Care Book link, teacher preview)
│   ├── feedback/        # Parent school feedback list & submission
│   ├── notifications/   # Notification center & read/read-all sync
│   ├── chat/            # 2-way Parent-Teacher chat, class/child filters, Inbox/Archived toggle
│   ├── staff_timekeeping/# Teacher timekeeping day-detail, adjustments lifecycle, weekly schedule & notices
│   ├── staff_payroll/   # Masked read-only payslips & previewed staff personal leave
│   ├── staff_tasks/     # Status & priority-filtered assigned tasks
│   ├── personal_profile/# Staff & Parent personal account info
│   └── settings/        # Categorized FacebookAllShortcutsView Menu, Theme/Locale/TextScale, Logout
└── l10n/
    ├── arb/fragments/   # Per-feature *_vi.arb & *_en.arb fragments
    └── gen/             # Generated AppLocalizations & PureL10n

test/
├── app/                 # Router, RBAC, SessionScope account-switch, a11y & 14 Golden tests
├── core/                # Network, privacy mask, formatting & widget tests
├── features/            # Unit, BLoC, widget, ergonomic & linked Parent-Teacher flow tests
└── tools/               # Static architecture & quality-metrics gate unit tests

docs/
├── SCREEN_INVENTORY.md
└── handoff/
    ├── SCREEN_STATUS_MATRIX.md
    ├── USER_GUIDE_PARENT_TEACHER.md
    └── INTERNAL_RELEASE_HANDOFF.md
```

**Structure Decision**: Feature-first Clean Architecture inside a single Flutter package (`lib/features/<feature>/{domain,data,presentation}`) coordinated by `lib/app/shell/SessionScope` above `GoRouter`, matching the standalone repository layout published to `danhhoa20005/hoa-nang-mobile`.

## Complexity Tracking

No Constitution violations exist; no complexity exceptions required.
