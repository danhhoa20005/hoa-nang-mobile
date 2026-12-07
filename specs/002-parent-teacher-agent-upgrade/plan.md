# Implementation Plan: Parent & Teacher Comprehensive Audit, Bugfix & UX Upgrade (32 Items)

**Branch**: `feat/green-sunshine-rebuild-v3` (Spec ID: `002-parent-teacher-agent-upgrade`) | **Date**: 2026-12-06 | **Spec**: [spec.md](./spec.md)
**Input**: [spec.md](./spec.md) + `/Users/MAC/Developer/mamnon/HOA_NANG_PARENT_TEACHER_AGENT_UPGRADE_SPEC.md` (`PT-01..PT-08`, `P-01..P-12`, `T-01..T-12`)

## Summary

Upgrade the existing Hoa Nắng Flutter Mobile Parent and Teacher workspaces surgically across all 32 specification items without rebuilding the project or modifying backend endpoints:
1. **Core Truthfulness & Module Independence (`P-01`, `T-01`, `T-02`, `PT-04`)**: Split `ParentHome` care into independent `personalCare` (`/students/:id/daily-reports`) and `classCare` (`/class-communication/care-reports`) slices; add `todayCare` slice + roster-verified `PickupOverview.isAllHandedOver` to `TeacherHome`; decouple `TeacherHome` attendance headcount from `TenantModules.reports` using `/attendance/class/:id` + `/students`; and advance global `lastUpdated` only when all enabled slices succeed.
2. **Parent Experience (`P-02..P-12`)**: Add `todayPickup` status to `ParentHome` (`Đã đến trường` vs `Đã đón về`), compact header + `2x2` care grid + curated 6-item quick access; fix `ParentCareBookPage` date-accurate progress & personal-first `SliverList.builder`; distinguish future/Sunday cells + Care Book deep-link on `ParentAttendancePage`; capability-gate leave cancel (`canCancelPendingLeave = false`) + add leave preview sheet; reorder `ParentPickupPage` + multi-day handover history + OTP notification detail sheet; add `childAllergiesStatus`/`childAllergiesFailure` on `NutritionState` + today's health log on `StudentHealthPage`; enforce non-negative/nullable receipt money on `Tuition`; mask BHYT in `ProfileRequestsPage`; gate `daily_care`/`chat` on `AnnouncementsPage` + sync child on `NotificationsPage`; and organize Parent Menu into 5 non-empty groups.
3. **Teacher Experience (`T-03..T-12`)**: Flatten `TeacherHome` (pinned unverified-aware allergy alert, merged headcount + meter + separate departed badge, 6 class quick actions, cross-check wording for pending leaves, auto-refresh on route return/tab switch); separate `dietaryFailure` & `attendanceFailure` on `ClassStudentsPage` + prioritize safety/emergency sections on `StudentDetailPage`; add search, `Unmarked` filter, compact `>= 48dp` rows with `ValueKey(studentId)`, and inline bulk Undo Draft on `TeacherAttendancePage`; highlight approved-leave attendance discrepancies on `TeacherLeaveRequestsPage`; add bilingual quick-insert chips (`0` default "Normal") + `/teacher/care?studentId=` direct personal log sheet on `TeacherCarePage`; align `TeacherPickupPage` counts/labels & separate Undo; preserve nullable serving counts + `dietaryAlertsFailure` on `ClassDayMealDetailSheet`; add announcement audience summary; and render the 4-group Teacher Menu immediately by default.
4. **Cross-Cutting Quality, Accessibility & E2E (`PT-01..PT-08`)**: Add `ChildScope`/`ClassScope` to `NutritionMenuPage` & `CreatePickupPage`, include shell tabs in Menu search, upgrade Light floating-label (`#0073B1`, `4.80:1`) & nav-badge (`#CC2222`, `5.50:1`) WCAG AA contrast, make note bottom sheets scroll above soft keyboards, virtualize `TeacherCareStudentsSection` with `SliverList.builder`, implement all 12 `E2E-01..E2E-12` linked tests, update intentional golden baselines + before/after screenshots, and publish `docs/handoff/PARENT_TEACHER_UPGRADE_REPORT.md`.

## Technical Context

**Language/Version**: Dart `^3.12.2` / Flutter `3.44.4`  
**Primary Dependencies**: `bloc ^9.2.2`, `flutter_bloc ^9.1.2`, `bloc_concurrency ^0.3.1`, `equatable ^3.0.0`, `get_it ^9.3.0`, `go_router ^18.1.4`, `dio ^5.11.1`, `flutter_secure_storage ^11.2.0`, `shared_preferences ^2.5.6`, `intl ^0.20.2`  
**Storage**: In-memory only for all child/health/pickup/tuition/care/staff domain records; `FlutterSecureStorage` for auth tokens; `SharedPreferences` for UI theme/locale/text-scale/update-check metadata only  
**Testing**: `flutter_test`, `bloc_test ^10.0.1`, `mocktail ^1.0.5`, golden suite (`0.00%` pixel diff), `tools/run_quality_gates.sh --full`  
**Target Platform**: Android (`minSdk=24`, `targetSdk=36`, 16 KB ELF aligned) & iOS  
**Project Type**: Feature-first Clean Architecture mobile application (`mobile/lib/{core,app,features,l10n}`)  
**Performance Goals**: Lazy `SliverList.builder` virtualization on 35-student classes & 60-day care histories, isolated per-row rebuilds via `ValueKey` & `BlocSelector`, `<= 1–2` taps from Home to core daily tasks  
**Constraints**: `0` `Cubit`, `0` feature/file cycles, `0` backend modifications, `0` PII on disk or logs, `100%` VI/EN ARB parity, `>= 48dp` touch targets, `320dp + 200%` text-scale overflow-free, WCAG AA `>= 4.5:1` normal text contrast

## Constitution Check

*GATE: Evaluated before Phase 0 research and re-verified after Phase 1 design.*

- **Principle I (Child Safety, Multi-Tenant Isolation & Zero-Trust Privacy)**: **PASS** — Separates personal vs class care (`P-01`), surfaces unverified allergy warnings (`P-08`, `T-03`, `T-04`, `T-10`), masks BHYT in profile-request history (`P-10`), keeps OTP in memory only (`P-07`), and enforces `TenantModules` gates (`T-02`, `P-11`, `PT-02`).
- **Principle II (Feature-First Clean Architecture & 100% Full BLoC)**: **PASS** — Preserves strict `presentation -> domain <- data` boundaries and `0` `Cubit`; cross-feature communication uses URL query params (`?date=`, `?studentId=`) and route return/tab-switch refresh rather than BLoC-to-BLoC coupling (`check_architecture.dart` `0` cycles).
- **Principle III (Mutation Safety, Concurrency & Honest Failure States)**: **PASS** — Zero optimistic safety/financial writes, capability-gates missing leave-cancel endpoint (`P-06`), widens `MealReceiptSheet` unknown-write to `NetworkFailure` (`T-10`), and withholds global `lastUpdated` on partial refresh failures (`PT-04`).
- **Principle IV (Micro-Token Design System, Bilingual L10n & Accessibility)**: **PASS** — Fixes the 2 sub-AA contrast tokens (`PT-03`), wraps note bottom sheets in `SingleChildScrollView` for keyboard safety, adds student-scoped screen-reader labels (`PT-06`), and synchronizes all new VI/EN ARB keys.
- **Principle V (Falsifiable Testing & 5-Gate Verification)**: **PASS** — Covers `P01-A..P01-J`, `T-01`/`T-02` matrices, 35-student attendance, `E2E-01..E2E-12`, and all 5 quality gates + goldens.
- **Principle VI (Simplicity, Deep Modules & Surgical Changes)**: **PASS** — Modifies existing features in place without creating parallel UI kits or 1-line wrapper classes.

## Project Structure

### Documentation (`specs/002-parent-teacher-agent-upgrade/`)

```text
specs/002-parent-teacher-agent-upgrade/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── checklists/
│   ├── requirements.md
│   └── requirements-quality.md
├── contracts/
│   └── rest-api-and-capability-matrix.md
└── tasks.md
```

### Source Code Touchpoints (`mobile/`)

```text
lib/
├── app/
│   ├── router/route_guard.dart
│   ├── shell/{parent_shell.dart, teacher_shell.dart}
│   └── theme/app_theme.dart
├── core/
│   ├── logging/redacted_logger.dart
│   ├── network/api_response.dart
│   ├── theme/app_colors.dart
│   └── widgets/lucian_notched_nav_bar.dart
├── features/
│   ├── parent_home/        # P-01, P-02, P-03, PT-04
│   ├── teacher_home/       # T-01, T-02, T-03, PT-02, PT-04
│   ├── daily_care/         # P-04, T-07, T-08, PT-03, PT-06
│   ├── attendance/         # P-05, T-05, PT-03
│   ├── leave_requests/     # P-06, T-06
│   ├── pickups/            # P-07, T-09, PT-02
│   ├── nutrition/          # P-08, T-10, PT-02, PT-04
│   ├── health/             # P-08, P-10
│   ├── tuition/            # P-09
│   ├── profile_requests/   # P-10
│   ├── classrooms/         # T-04, T-08
│   ├── announcements/      # P-11, T-11
│   ├── chat/               # P-11, T-11
│   ├── notifications/      # P-07, P-11
│   └── settings/           # P-12, T-12, PT-02
├── l10n/arb/fragments/     # Synchronized VI/EN ARB fragments
└── docs/handoff/PARENT_TEACHER_UPGRADE_REPORT.md
```

**Structure Decision**: In-place surgical evolution of existing feature modules under `mobile/lib/features/`, preserving the `28`-feature DAG (`0` cycles) verified by `tools/check_architecture.dart`.
