---
description: "Dependency-ordered task list for Hoa Nắng 32-Item Parent & Teacher Comprehensive Upgrade"
---

# Tasks: Parent & Teacher Comprehensive Audit, Bugfix & UX Upgrade (32 Items)

**Input**: Design documents from `/specs/002-parent-teacher-agent-upgrade/`

**Prerequisites**: `plan.md`, `spec.md` (`US1–US6`, `FR-001..FR-024`, `SC-001..SC-006`), `research.md`, `data-model.md`, `contracts/rest-api-and-capability-matrix.md`

**Tests**: Included per Constitution Principle V (`Falsifiable Testing & 5-Gate Automated Verification`) and `HOA_NANG_PARENT_TEACHER_AGENT_UPGRADE_SPEC.md` §9.

**Organization**: Organized into Setup (`PT-01`), Foundational (`PT-02`, `PT-03`), 6 User Story phases (`US1` through `US6` covering `P-01..P-12`, `T-01..T-12`, `PT-04..PT-06`), and Polish & Handover (`PT-07`, `PT-08`).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Safe to execute in parallel (disjoint file ownership, no unmet task dependency)
- **[Story]**: User story label (`[US1]`..`[US6]`) on User Story phases only
- Exact repository-relative file paths and `data-model.md` `Entity.field` citations included

---

## Phase 1: Setup & Baseline Verification (`PT-01`)

**Purpose**: Record baseline commit, capture BEFORE visual snapshots, and synchronize bilingual localization fragments for all 32 items.

- [X] T001 Record baseline commit (`9a56586` / `main` `77a1b7d`), verify clean working tree, and capture BEFORE UI snapshots for Parent & Teacher screens (`FR-001`, `SC-006`) in `specs/002-parent-teacher-agent-upgrade/quickstart.md`
- [X] T002 Synchronize bilingual Vietnamese and English ARB keys for Parent/Teacher upgrades across `lib/l10n/arb/fragments/{parent_home,teacher_home,daily_care,attendance,leave_requests,pickups,nutrition,health,tuition,profile_requests,announcements,settings}_{vi,en}.arb` and generate `lib/l10n/gen/app_localizations.dart` (`FR-002..FR-022`, `SC-004`)

---

## Phase 2: Foundational Shared Infrastructure (`PT-02`, `PT-03`)

**Purpose**: Shared WCAG AA contrast tokens, log redaction, money validation helpers, and bottom-sheet keyboard safety required across user stories.

- [X] T003 [P] Upgrade Light `floatingLabelStyle` to `AppPalette.actionStrong` (`4.80:1`) and `LucianNotchedNavBar` unread badge background to `AppPalette.dangerAction` (`5.50:1`) in `lib/app/theme/app_theme.dart` and `lib/core/widgets/lucian_notched_nav_bar.dart` (`FR-022`, `SC-004`)
- [X] T004 [P] Enforce non-negative money validation in `lib/core/network/api_response.dart` and redact `pickupCode`/`pickupQrPayload` patterns in `lib/core/logging/redacted_logger.dart` (`FR-006`, `FR-008`)
- [X] T005 [P] Wrap `_StudentNoteSheet` and `_NoteSheet` in `SingleChildScrollView` so soft keyboards never clip Save/Clear actions at `320dp + 200%` text scaling in `lib/features/daily_care/presentation/widgets/student_note_sheet.dart` and `lib/features/attendance/presentation/widgets/teacher_attendance_note_sheet.dart` (`FR-022`, `SC-004`)

**Checkpoint**: Shared tokens, contrast, log redaction, and L10n catalogs ready for parallel User Story implementation.

---

## Phase 3: User Story 1 - Verified Care Attribution, Honest Teacher Checklist & Independent Attendance Progress (Priority: P1) 🎯 MVP

**Goal**: Resolve `P-01`, `T-01`, `T-02`, and `PT-04` (`lastUpdated` & partial-refresh honesty) across `parent_home` and `teacher_home`.

**Independent Test**: Run `test/features/parent_home/` (`P01-A..P01-J`) and `test/features/teacher_home/` (`T-01` checklist + `T-02` 4-way `(attendance, reports)` matrix).

### Tests for User Story 1

- [X] T006 [P] [US1] Add regression tests for all 10 `P01-A..P01-J` personal-vs-class care attribution, unassigned-class, rapid child-switch, and partial-refresh `lastUpdated` cases in `test/features/parent_home/data/parent_home_data_test.dart` and `test/features/parent_home/presentation/parent_home_page_test.dart` (`FR-002`, `FR-023`, `SC-002`)
- [X] T007 [P] [US1] Add regression tests for `T-01` verified class-care & roster-partitioned pickup checklist states, route/tab-return refresh, and `T-02` 4-way `(attendance, reports)` module combinations in `test/features/teacher_home/data/teacher_home_mapper_and_repository_test.dart` and `test/features/teacher_home/presentation/teacher_home_page_widget_test.dart` (`FR-012`, `FR-013`, `FR-023`, `SC-002`)

### Implementation for User Story 1

- [X] T008 [P] [US1] Implement independent `personalCare` and `classCare` domain/mapper/repository/BLoC slices (`data-model.md`: `SchoolTime.dateKey`, `TodayPersonalCare.dateKey`, `TodayPersonalCare.meals`, `TodayPersonalCare.sleep`, `TodayPersonalCare.activities`, `TodayPersonalCare.health`, `TodayClassCare.dateKey`, `TodayClassCare.privateNote`) and strict all-succeeded `lastUpdated` tracking in `lib/features/parent_home/domain/entities/parent_home_entities.dart`, `lib/features/parent_home/data/mappers/parent_home_mapper.dart`, `lib/features/parent_home/data/repositories/parent_home_repository_impl.dart`, and `lib/features/parent_home/presentation/bloc/parent_home_bloc.dart` (`FR-002`, `FR-023`)
- [X] T009 [P] [US1] Implement `TodayCareOverview` (`data-model.md`: `TodayCareOverview.hasSentClassReport`, `TodayCareOverview.filledCommonCount`), roster-partitioned `PickupOverview` (`data-model.md`: `PickupOverview.unmarkedCount`), `reports`-independent `getAttendanceClassOverview` (`data-model.md`: `ClassOverview.hasExactHeadcount`), strict `lastUpdated` tracking, and route/tab-return refresh in `lib/features/teacher_home/domain/entities/teacher_home_entities.dart`, `lib/features/teacher_home/data/mappers/teacher_home_mapper.dart`, `lib/features/teacher_home/data/repositories/teacher_home_repository_impl.dart`, `lib/features/teacher_home/presentation/bloc/teacher_home_bloc.dart`, and `lib/features/teacher_home/presentation/pages/teacher_home_page.dart` (`FR-012`, `FR-013`, `FR-023`)

---

## Phase 4: User Story 2 - Streamlined Parent Home, Accurate Care Timeline, Monthly Attendance & Capability-Aware Leave (Priority: P1)

**Goal**: Deliver `P-02`, `P-03`, `P-04`, `P-05`, and `P-06`.

**Independent Test**: Run `test/features/parent_home/`, `test/features/daily_care/`, `test/features/attendance/`, and `test/features/leave_requests/`.

### Tests for User Story 2

- [X] T010 [P] [US2] Verify compact child/campus selector + profile tap (`>= 2` children), arrival vs confirmed pickup hero, `2x2` care grid, due-tuition priority, curated quick access (`P-02`, `P-03`), and `P-04` Care Book date-progress/personal-first/sliver behavior in `test/features/parent_home/presentation/parent_home_page_test.dart` and `test/features/daily_care/convergence_daily_care_test.dart` (`FR-003`, `FR-004`, `SC-003`)
- [X] T011 [P] [US2] Verify future/Sunday attendance cells, same-day Care Book link (`P-05`), leave-request preview sheet, and `canCancelPendingLeave` capability gating (`P-06`) in `test/features/attendance/convergence_attendance_test.dart` and `test/features/leave_requests/leave_requests_shared_flows_test.dart` (`FR-005`)

### Implementation for User Story 2

- [X] T012 [P] [US2] Add `TodayPickupStatus` (`data-model.md`: `TodayPickupStatus.status`) and upgrade `ParentHomePage` layout (compact child/campus header with separate switch & profile actions, arrival-vs-picked-up status hero, private-note priority above `2x2` personal care grid + labeled class summary + per-slice stale retry banners, conditional due-tuition elevation, and 6-item `ParentHomeQuickAccess`) in `lib/features/parent_home/presentation/pages/parent_home_page.dart`, `lib/features/parent_home/presentation/widgets/parent_home_hero.dart`, `lib/features/parent_home/presentation/widgets/parent_home_status_hero.dart`, `lib/features/parent_home/presentation/widgets/parent_home_today_ribbon.dart`, `lib/features/parent_home/presentation/widgets/parent_home_quick_access.dart`, and `lib/features/parent_home/presentation/widgets/parent_home_daily_sections.dart` (`FR-002`, `FR-003`, `FR-023`)
- [X] T013 [P] [US2] Upgrade `ParentCareBookPage` & `ParentCareBloc` (default `Today` view with `Today / Yesterday / Pick Date / History` chips, date-accurate progress header counting personal vs class entries separately, personal-first day ordering, preserved `?date=` across child switches, strict `lastUpdated`, and `CustomScrollView` + `SliverList.builder` with `ValueKey(day.dateKey)`) in `lib/features/daily_care/presentation/bloc/parent_care_bloc.dart`, `lib/features/daily_care/presentation/pages/parent_care_book_page.dart`, and `lib/features/daily_care/presentation/widgets/parent_care_timeline.dart` (`FR-004`, `FR-023`, `SC-003`)
- [X] T014 [P] [US2] Distinguish future/Sunday cells and add same-day Care Book CTA on `ParentAttendancePage`, plus add leave review preview sheet and `canCancelPendingLeave` capability gate (`data-model.md`: `LeaveRequestListState.canCancelPendingLeave`) on `ParentLeaveRequestsPage` in `lib/features/attendance/presentation/widgets/attendance_calendar.dart`, `lib/features/attendance/presentation/pages/parent_attendance_page.dart`, `lib/features/leave_requests/leave_requests_module.dart`, `lib/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart`, `lib/features/leave_requests/presentation/bloc/leave_request_list_state.dart`, `lib/features/leave_requests/presentation/pages/leave_request_form_page.dart`, and `lib/features/leave_requests/presentation/pages/parent_leave_requests_page.dart` (`FR-005`)

---

## Phase 5: User Story 3 - Allergy-Safe Parent Pickup, Menu, Health, Tuition, Profile, Comms & 5-Group Menu (Priority: P1)

**Goal**: Deliver `P-07`, `P-08`, `P-09`, `P-10`, `P-11`, and `P-12`.

**Independent Test**: Run `test/features/pickups/`, `test/features/nutrition/`, `test/features/health/`, `test/features/tuition/`, `test/features/profile_requests/`, `test/features/announcements/`, `test/features/notifications/` (or `settings/`).

### Tests for User Story 3

- [X] T015 [P] [US3] Verify `P-07` pickup section ordering, multi-day handover history, `confirmationNote`, OTP notification detail sheet, and `P-08` unverified-allergy danger warning on `ParentMenuBody` + today's health log on `StudentHealthPage` in `test/features/pickups/pickups_shared_flows_test.dart`, `test/features/nutrition/presentation/nutrition_menu_page_test.dart`, and `test/features/health/presentation/student_health_page_test.dart` (`FR-006`, `FR-007`, `SC-002`)
- [X] T016 [P] [US3] Verify `P-09` negative/nullable receipt money guards, `P-10` BHYT masking in `ProfileRequestsPage`, `P-11` disabled `daily_care`/`chat` module gates & child-scoped notification sync, and `P-12` 5-group Parent Menu in `test/features/tuition/presentation/tuition_pages_test.dart`, `test/features/profile_requests/presentation/profile_requests_page_test.dart`, `test/features/announcements/announcements_shared_flows_test.dart`, and `test/features/settings/presentation/account_page_test.dart` (`FR-008..FR-011`)

### Implementation for User Story 3

- [X] T017 [P] [US3] Reorder `ParentPickupSections` (Today's Schedule & Schedule CTA → Recent multi-day Handover History → Verified Pickers with `profileRequestsAnyOf` gate), map `confirmationNote` (`data-model.md`: `PickupRecord.confirmationNote`), wrap `CreatePickupPage` in `ChildScope`, and open OTP detail sheet + sync child on `NotificationsPage` in `lib/features/pickups/domain/entities/pickup_entities.dart`, `lib/features/pickups/data/mappers/pickup_mapper.dart`, `lib/features/pickups/presentation/bloc/parent_pickup_bloc.dart`, `lib/features/pickups/presentation/widgets/parent_pickup_sections.dart`, `lib/features/pickups/presentation/widgets/pickup_record_card.dart`, `lib/features/pickups/presentation/pages/create_pickup_page.dart`, and `lib/features/notifications/presentation/pages/notifications_page.dart` (`FR-006`, `FR-010`, `FR-022`)
- [X] T018 [P] [US3] Track explicit child-allergy load state (`data-model.md`: `NutritionState.childAllergiesStatus`, `NutritionState.childAllergiesFailure`), default `ParentMenuBody` to today's weekday with non-dismissible unverified-allergy warning + retry, and add today's health log + `YYYY-MM` growth-chart fallback on `StudentHealthPage` in `lib/features/nutrition/presentation/bloc/nutrition_state.dart`, `lib/features/nutrition/presentation/bloc/nutrition_bloc.dart`, `lib/features/nutrition/presentation/bloc/nutrition_meal_serving_part.dart`, `lib/features/nutrition/presentation/widgets/parent_menu_body.dart`, `lib/features/health/presentation/bloc/student_health_bloc.dart`, `lib/features/health/presentation/pages/student_health_page.dart`, and `lib/features/health/presentation/widgets/growth_chart_card.dart` (`FR-007`, `SC-002`)
- [X] T019 [P] [US3] Enforce nullable receipt totals (`data-model.md`: `TuitionReceipt.totalAmount`, `TuitionReceipt.paidAmount`) + `_generation` guard + formatted active-period default in `Tuition`, mask `healthInsuranceCode` + add status filters/reviewer metadata in `ProfileRequests`, gate `daily_care`/`chat` + group announcements by date + prioritize unread/active-child chats in `Announcements`/`Chat`, and organize Parent Menu into 5 non-empty groups (`parentSections`) without tab duplication in `lib/features/tuition/domain/entities/tuition_entities.dart`, `lib/features/tuition/data/mappers/tuition_mapper.dart`, `lib/features/tuition/presentation/bloc/tuition_list_bloc.dart`, `lib/features/tuition/presentation/pages/tuition_list_page.dart`, `lib/features/profile_requests/presentation/widgets/profile_change_display_helper.dart`, `lib/features/profile_requests/presentation/pages/profile_requests_page.dart`, `lib/features/announcements/presentation/bloc/announcements_bloc.dart`, `lib/features/announcements/presentation/pages/announcements_page.dart`, `lib/features/chat/presentation/bloc/conversations_state.dart`, `lib/features/settings/presentation/widgets/facebook_menu_catalog.dart`, and `lib/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart` (`FR-008..FR-011`)

---

## Phase 6: User Story 4 - Action-First Teacher Home, Safe Roster, Fast 35-Student Attendance & Leave Cross-Check (Priority: P1)

**Goal**: Deliver `T-03`, `T-04`, `T-05`, and `T-06`.

**Independent Test**: Run `test/features/teacher_home/`, `test/features/classrooms/`, `test/features/attendance/`, and `test/features/leave_requests/`.

### Tests for User Story 4

- [X] T020 [P] [US4] Verify `T-03` Teacher Home stale/failed allergy alert, merged headcount + departed badge, 6 class quick actions, and `T-04` independent `dietaryFailure` vs `attendanceFailure` + `attendance=OFF` stat strip on `ClassStudentsPage` in `test/features/teacher_home/presentation/teacher_home_page_widget_test.dart` and `test/features/classrooms/presentation/classrooms_pages_widget_test.dart` (`FR-014`, `FR-015`, `SC-002`)
- [X] T021 [P] [US4] Verify `T-05` 35-student search, `Unmarked` filter, bulk mark-present `(N)` + inline Undo Draft, offscreen-safe full-class save, and `T-06` approved-leave attendance mismatch callout + `attendanceFailure` honesty in `test/features/attendance/presentation/teacher_attendance_bloc_test.dart` and `test/features/leave_requests/leave_requests_shared_flows_test.dart` (`FR-016`, `FR-017`, `SC-003`)

### Implementation for User Story 4

- [X] T022 [P] [US4] Upgrade `TeacherHomePage` UI (`T-03`: compact header, pinned unverified/stale-aware `DietaryAlertsSection`, merged headcount + segmented meter + separate departed badge, verified-priority checklist & next-task CTA, 6-item class `TeacherQuickActionsSection` with exact `RouteGuard` module gates, and cross-check wording for pending leaves) in `lib/features/teacher_home/presentation/widgets/teacher_home_header.dart`, `lib/features/teacher_home/presentation/widgets/teacher_home_alert_sections.dart`, `lib/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart`, `lib/features/teacher_home/presentation/widgets/teacher_home_quick_actions.dart`, and `lib/features/teacher_home/presentation/widgets/teacher_home_sections.dart` (`FR-012`, `FR-014`, `FR-022`, `FR-023`)
- [X] T023 [P] [US4] Track `dietaryFailure` (`data-model.md`: `ClassStudentsState.dietaryFailure`) and gate `attendance=OFF` stats on `ClassStudentsPage`, plus reorder `StudentDetailPage` to prioritize safety alerts, emergency contacts, and recent attendance in `lib/features/classrooms/presentation/bloc/class_students_state.dart`, `lib/features/classrooms/presentation/bloc/class_students_bloc.dart`, `lib/features/classrooms/presentation/pages/class_students_page.dart`, `lib/features/classrooms/presentation/pages/student_detail_page.dart`, and `lib/features/classrooms/presentation/widgets/student_detail_sections.dart` (`FR-015`)
- [X] T024 [P] [US4] Add search, status/`Unmarked` filters, persistent `bulkUndoSnapshot` (`data-model.md`: `TeacherAttendanceState.rows`, `TeacherAttendanceState.searchQuery`, `TeacherAttendanceState.bulkUndoSnapshot`), compact `>= 48dp` row cards, and `ValueKey(studentId)` per-row `BlocSelector` isolation on `TeacherAttendancePage`, plus add `attendanceFailure` (`data-model.md`: `LeaveRequestListState.attendanceFailure`), month filter, and approved-leave mismatch callouts on `TeacherLeaveRequestsPage` in `lib/features/attendance/presentation/bloc/teacher_attendance_event.dart`, `lib/features/attendance/presentation/bloc/teacher_attendance_state.dart`, `lib/features/attendance/presentation/bloc/teacher_attendance_bloc.dart`, `lib/features/attendance/presentation/widgets/teacher_attendance_overview.dart`, `lib/features/attendance/presentation/widgets/teacher_attendance_row_card.dart`, `lib/features/attendance/presentation/pages/teacher_attendance_page.dart`, `lib/features/leave_requests/presentation/pages/teacher_leave_requests_page.dart`, and `lib/features/leave_requests/presentation/widgets/leave_request_card.dart` (`FR-016`, `FR-017`)

---

## Phase 7: User Story 5 - Quick-Template Care, Direct Student Logs, Clear Pickup Counts, Safe Meal Counts & 4-Group Teacher Menu (Priority: P1)

**Goal**: Deliver `T-07`, `T-08`, `T-09`, `T-10`, `T-11`, and `T-12`.

**Independent Test**: Run `test/features/daily_care/`, `test/features/pickups/`, `test/features/nutrition/`, `test/features/announcements/`, `test/features/chat/`, and `test/features/settings/`.

### Tests for User Story 5

- [X] T025 [P] [US5] Verify `T-07`/`T-08` bilingual quick-insert chips (`0` default "Normal"), `/teacher/care?studentId=` direct personal log sheet with student allergies & timestamp, and `T-09` pickup stat-strip/filter parity + full picker identity + separated Undo in `test/features/daily_care/presentation/teacher_care_allergy_and_sleep_test.dart` and `test/features/pickups/presentation/pages/teacher_pickup_page_test.dart` (`FR-018`, `FR-019`)
- [X] T026 [P] [US5] Verify `T-10` `dietaryAlertsFailure` & nullable serving counts (`—` instead of `0`) on `ClassDayMealDetailSheet`, `T-11` announcement audience preview, and `T-12` default 4-group Teacher Menu ordering in `test/features/nutrition/presentation/nutrition_menu_page_test.dart`, `test/features/announcements/announcements_shared_flows_test.dart`, and `test/features/settings/presentation/account_page_test.dart` (`FR-020`, `FR-021`, `SC-002`)

### Implementation for User Story 5

- [X] T027 [P] [US5] Implement bilingual class/personal quick-insert chips (`0` default values), unverified-source allergy reminder in `CareAllergyCallout`, `/teacher/care?studentId=` deep-link opening `StudentDailyReportSheet` with full student identity + allergies + saved metadata, and `SliverList.builder` + `ValueKey(student.id)` + student-named button semantics in `lib/app/shell/teacher_shell.dart`, `lib/features/daily_care/presentation/widgets/care_quick_chips.dart`, `lib/features/daily_care/presentation/widgets/care_allergy_callout.dart`, `lib/features/daily_care/presentation/widgets/teacher_care_fields_section.dart`, `lib/features/daily_care/presentation/widgets/teacher_care_students_section.dart`, `lib/features/daily_care/presentation/widgets/student_daily_report_sheet.dart`, and `lib/features/daily_care/presentation/pages/teacher_care_page.dart` (`FR-018`, `FR-022`, `SC-003`)
- [X] T028 [P] [US5] Align `TeacherPickupPage` stat-strip labels/counts (`Unmarked` surfaced when `> 0`), compact narrow `AppBar`, render full scheduled picker name + relationship, and separate `Undo` from primary `Handover` in `lib/features/pickups/presentation/pages/teacher_pickup_page.dart`, `lib/features/pickups/presentation/widgets/teacher_roster_tile.dart`, and `lib/features/pickups/presentation/widgets/teacher_roster_list.dart` (`FR-019`)
- [X] T029 [P] [US5] Preserve nullable serving counts (`data-model.md`: `MealDeliverySummary.plannedAtCook`, `MealDeliverySummary.cookedCount`), surface `dietaryAlertsFailure` + daily-detail failure on `ClassDayMealDetailSheet`, widen `MealReceiptSheet` unknown-write to `NetworkFailure`, wrap `NutritionMenuPage` in `ChildScope`/`ClassScope`, add target audience summary on `AnnouncementFormPage` + message delivery state label on `ChatThreadPage`, and render the 4-group Teacher Menu (`teacherSections`) by default with shell-tab Menu search in `lib/features/nutrition/domain/entities/nutrition_entities.dart`, `lib/features/nutrition/data/mappers/nutrition_mapper.dart`, `lib/features/nutrition/presentation/pages/nutrition_menu_page.dart`, `lib/features/nutrition/presentation/widgets/class_day_meal_detail_sheet.dart`, `lib/features/nutrition/presentation/widgets/meal_receipt_sheet.dart`, `lib/features/announcements/presentation/pages/announcement_form_page.dart`, `lib/features/chat/presentation/pages/chat_thread_page.dart`, and `lib/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart` (`FR-020..FR-022`)

---

## Phase 8: User Story 6 - Cross-Cutting Linked E2E Matrix (`E2E-01..E2E-12`), WCAG Contrast & Scope Verification (Priority: P2)

**Goal**: Deliver `PT-02`..`PT-06` automated proofs across both roles.

**Independent Test**: Run `test/features/daily_care/parent_teacher_linked_flows_test.dart`, `test/core/theme/ui_micro_standard_verification_test.dart`, and `test/app/`.

- [X] T030 [P] [US6] Implement all 12 deterministic cross-role linked scenarios (`E2E-01` through `E2E-12`: attendance sync, labeled class care, isolated personal care/notes, leave submission & principal review, verified pickup scheduling, OTP handover without premature status, undo handover with reason, class-scoped announcement & unread sync, concurrent teacher `409` conflict reconciliation, Tenant A/B isolation, mid-session module disable, and write-timeout reconciliation) in `test/features/daily_care/parent_teacher_linked_flows_test.dart` (`FR-023`, `SC-005`)
- [X] T031 [P] [US6] Add automated WCAG 2.2 AA contrast ratio assertions (`>= 4.5:1` across Light/Dark text, floating labels, status chips, and nav badges) and `320dp + 200%` soft-keyboard bottom-sheet non-overflow tests in `test/core/theme/ui_micro_standard_verification_test.dart` (`FR-022`, `SC-004`)

---

## Phase 9: Polish, Visual Before/After Evidence, Quality Gates & Handover (`PT-07`, `PT-08`)

**Purpose**: Review and update intentionally modified golden baselines, capture AFTER UI screenshots, execute full 5-gate suite, run `/speckit-converge`, and publish `PARENT_TEACHER_UPGRADE_REPORT.md`.

- [X] T032 Review intentional UI layout upgrades on `ParentHome`, `TeacherHome`, and `Menu`, update macOS golden baselines (`test/app/goldens/{parent_home,teacher_home,menu_teacher}_{light,dark}.png`), and save complete BEFORE vs AFTER screen comparisons (`FR-024`, `SC-006`)
- [X] T033 Write comprehensive `docs/handoff/PARENT_TEACHER_UPGRADE_REPORT.md` and synchronize `docs/handoff/SCREEN_STATUS_MATRIX.md` with per-ID statuses (`PT-01..PT-08`, `P-01..P-12`, `T-01..T-12`), `E2E-01..E2E-12` results, before/after image links, and verified `BLOCKED_EXTERNAL` / `DEVICE_ONLY` items (`FR-024`, `SC-001`, `SC-006`)
- [X] T034 Execute full 5-gate verification (`TZ=UTC bash tools/run_quality_gates.sh --full` + `--tags=golden`) and final `/speckit-converge` audit confirming `0` gaps (`SC-001`, `SC-005`)

---

## Dependencies & Execution Order

1. **Phase 1 (Setup `T001–T002`)** + **Phase 2 (Foundational `T003–T005`)** complete shared L10n, contrast, money/logger guards, and sheet scroll safety first.
2. **Phase 3 (`US1`: `T006–T009`)** establishes dual-source Parent Home care (`P-01`), verified Teacher Home care/pickup checklist (`T-01`), and `reports`-independent attendance (`T-02`).
3. **Phases 4–7 (`US2–US5`: `T010–T029`)** execute in parallel waves partitioned cleanly by feature directory ownership.
4. **Phase 8 (`US6`: `T030–T031`)** + **Phase 9 (`T032–T034`)** lock in the 12 linked E2E tests, WCAG contrast proofs, visual before/after screenshots, 5 quality gates, and final `/speckit-converge` verification.

## Parallel Example: User Stories 2–5
```text
Worker A (Parent Home, Care Book & Health): T006, T008, T010, T012, T013, T018 (health slice)
Worker B (Teacher Home, Classrooms & Teacher Care): T007, T009, T020, T022, T023, T025, T027
Worker C (Attendance, Leave, Pickups, Nutrition, Tuition, Profile, Comms & Menu): T011, T014, T015, T016, T017, T018 (nutrition), T019, T021, T024, T026, T028, T029
```

## Implementation Strategy
- Deliver **MVP (`US1`: `P-01`, `T-01`, `T-02`, `PT-04`)** truthfulness fixes first, followed immediately by **Parent (`P-02..P-12`)** and **Teacher (`T-03..T-12`)** UX/safety upgrades, **Cross-Cutting E2E/A11y (`PT-02..PT-06`)**, and **Handoff/Convergence (`PT-07`, `PT-08`)**.
