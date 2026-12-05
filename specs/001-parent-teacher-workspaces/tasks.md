---
description: "Dependency-ordered task list for Hoa Nắng Parent & Teacher Mobile Workspaces"
---

# Tasks: Hoa Nắng Parent & Teacher Mobile Workspaces

**Input**: Design documents from `/specs/001-parent-teacher-workspaces/`

**Prerequisites**: `plan.md`, `spec.md` (`US1–US6`, `FR-001..FR-019`, `SC-001..SC-005`), `research.md`, `data-model.md`, `contracts/rest-api-contracts.md`

**Tests**: Included per Constitution Principle V (`Falsifiable Testing & 5-Gate Automated Verification`) and `SC-002..SC-005`.

**Organization**: Organized into Setup, Foundational, 6 User Story phases (`US1` through `US6`), and Polish & Cross-Cutting Verification.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Safe to execute in parallel (disjoint file ownership, no unmet task dependency)
- **[Story]**: User story label (`[US1]`..`[US6]`) on User Story phases only
- Exact repository-relative file paths included in every task

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Shared endpoint definitions, micro-token design standards, and bilingual ARB catalog synchronization.

- [X] T001 Register growth, vaccination, leave-cancel, and timekeeping-adjustment REST paths in `lib/core/network/api_endpoints.dart` per `contracts/rest-api-contracts.md`
- [X] T002 [P] Enforce 10-step `AppSpacing` (`4dp–64dp`), `AppSizes.minTouch` (`48dp`), and `Nunito` `AppTypography` tokens in `lib/core/theme/app_tokens.dart` and `lib/core/theme/app_typography.dart` (`FR-019`, `SC-004`)
- [X] T003 [P] Synchronize bilingual Vietnamese and English localization keys (`4,424` keys) across `lib/l10n/arb/fragments/*_{vi,en}.arb` and generate `lib/l10n/gen/app_localizations.dart` (`FR-019`, `SC-004`)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core authentication, session isolation, module gating, and shared student domain contracts required before user stories.

- [X] T004 Implement auto-expanded school-code login (`FR-001`), password visibility toggle, and `/unsupported` admin role guard in `lib/features/auth/presentation/widgets/login_form.dart` and `lib/app/router/app_router.dart`
- [X] T005 [P] Implement full in-memory session reset across `ChildSelectorBloc`, `ClassSelectorBloc`, and `UnreadBadgesBloc` on logout/account switch in `lib/app/shell/session_scope.dart` (`FR-002`, `SC-002`)
- [X] T006 [P] Enforce `TenantModules` feature gating and `MODULE_DISABLED_BY_SUPERADMIN` fallback UI in `lib/app/shell/tenant_module_gate.dart` and `lib/core/session/tenant_modules.dart`
- [X] T007 Expand shared student domain entities, constrained inputs (`data-model.md`: `CreateStudentInput.classroomId`, `CreateStudentInput.fullName`, `CreateStudentInput.birthDateIso`, `CreateStudentInput.gender`, `UpdateStudentTeacherInput.healthInsuranceCode`, `UpdateStudentTeacherInput.bloodType`, `UpdateStudentTeacherInput.notes`, `UpsertGrowthRecordInput.month`, `UpsertGrowthRecordInput.weightKg`, `UpsertGrowthRecordInput.heightCm`, `UpsertGrowthRecordInput.note`, `CreateVaccinationInput.vaccineName`, `CreateVaccinationInput.doseNumber`, `CreateVaccinationInput.vaccinatedDateIso`, `CreateVaccinationInput.status`), mapper, repository, and DI bindings in `lib/features/students/domain/entities/student.dart`, `lib/features/students/data/mappers/student_mapper.dart`, `lib/features/students/data/repositories/student_repository_impl.dart`, and `lib/features/students/students_module.dart`

**Checkpoint**: Shared contracts, auth/session isolation, and bilingual L10n ready for parallel user story execution.

---

## Phase 3: User Story 1 - Safe Daily Attendance, Leave & Child Pickup Handover (Priority: P1) 🎯 MVP

**Goal**: Deliver end-to-end attendance, student leave request lifecycle (including parent pending-leave cancellation and teacher read-only cross-check), and verified guardian/OTP child pickup handover (`FR-003`, `FR-005`, `FR-007`, `FR-013`, `FR-015`).

**Independent Test**: Run `test/features/attendance/`, `test/features/leave_requests/`, and `test/features/pickups/` plus cross-role flow verification in `test/features/daily_care/parent_teacher_linked_flows_test.dart`.

### Tests for User Story 1

- [X] T008 [P] [US1] Verify leave-cancel `404/405/501`/`409` handling, month/`cancelled` filtering, and teacher attendance cross-check (`0` approve/reject buttons) in `test/features/leave_requests/leave_requests_shared_flows_test.dart` and `test/features/leave_requests/presentation/parent_leave_filter_test.dart`
- [X] T009 [P] [US1] Verify pickup preview, offline/timeout draft preservation, past-date read-only roster, OTP preselection, identity check, and reason-required undo in `test/features/pickups/pickups_shared_flows_test.dart` and `test/features/pickups/presentation/pages/teacher_pickup_page_test.dart`

### Implementation for User Story 1

- [X] T010 [P] [US1] Implement Parent monthly attendance calendar and Teacher bulk/individual attendance with draft exit guard, preview summary, and `AppUnknownWriteState` timeout recovery in `lib/features/attendance/presentation/pages/parent_attendance_page.dart` and `lib/features/attendance/presentation/pages/teacher_attendance_page.dart` (`FR-005`, `FR-013`)
- [X] T011 [P] [US1] Implement `LeaveRequest` lifecycle (`data-model.md`: `LeaveRequest.status`), month/`cancelled` filters, confirmed parent pending-leave cancel (`PATCH /attendance/leave-requests/:id/cancel`), and teacher read-only daily attendance cross-check in `lib/features/leave_requests/data/repositories/leave_request_repository_impl.dart`, `lib/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart`, `lib/features/leave_requests/presentation/pages/parent_leave_requests_page.dart`, and `lib/features/leave_requests/presentation/pages/teacher_leave_requests_page.dart` (`FR-005`, `FR-013`)
- [X] T012 [P] [US1] Implement Parent authorized pickers (school-verified badge, photo, new-picker profile-request CTA), pickup scheduling preview (`data-model.md`: `CreatePickupParams.pickupDate`, `CreatePickupParams.expectedPickupTime`, `CreatePickupParams.note`), and `scheduled`-only cancellation in `lib/features/pickups/presentation/bloc/create_pickup_bloc.dart`, `lib/features/pickups/presentation/pages/parent_pickup_page.dart`, and `lib/features/pickups/presentation/pages/create_pickup_page.dart` (`FR-007`)
- [X] T013 [US1] Implement Teacher pickup date selector & read-only past-date guard (`data-model.md`: `TeacherPickupState.selectedDate`, `TeacherHandoverRequest.identityVerified`), preselected-student 6-digit OTP verification, photo/identity verification sheet, and reason-required undo in `lib/features/pickups/presentation/bloc/teacher_pickup_state.dart`, `lib/features/pickups/presentation/pages/teacher_pickup_page.dart`, and `lib/features/pickups/presentation/widgets/handover_verification_sheet.dart` (`FR-015`)

---

## Phase 4: User Story 2 - Daily Care Book, Allergy Safety, Growth & Vaccination Tracking (Priority: P1)

**Goal**: Protect child health with prominent allergy badges, previewed daily care reports with isolated per-student private notes, and validated monthly growth & vaccination tracking (`FR-006`, `FR-011`, `FR-014`).

**Independent Test**: Run `test/features/daily_care/`, `test/features/health/presentation/student_health_page_test.dart`, and `test/features/classrooms/presentation/classrooms_pages_widget_test.dart`.

### Tests for User Story 2

- [X] T014 [P] [US2] Verify private-note per-child isolation (`noteFor(studentId)`), rapid child switching, allergy warnings, preview step, and timeout `AppUnknownWriteState` in `test/features/daily_care/parent_teacher_linked_flows_test.dart` and `test/features/daily_care/presentation/teacher_care_allergy_and_sleep_test.dart`
- [X] T015 [P] [US2] Verify BMI `5–80` validation, dose `1–20` & birthDate validation, preview step, and delete confirmation for growth and vaccination records in `test/features/classrooms/presentation/classrooms_pages_widget_test.dart`

### Implementation for User Story 2

- [X] T016 [P] [US2] Enforce `CareContent` length bounds and per-student private-note isolation (`data-model.md`: `CareContent.activities`, `ClassCareReport.studentNotes`) across Parent Care Book and Teacher Care/History/PrivateNote sheets with preview and timeout recovery in `lib/features/daily_care/domain/entities/care_entities.dart`, `lib/features/daily_care/presentation/bloc/parent_care_bloc.dart`, `lib/features/daily_care/presentation/pages/teacher_care_page.dart`, `lib/features/daily_care/presentation/pages/teacher_care_history_page.dart`, and `lib/features/daily_care/presentation/widgets/student_daily_report_sheet.dart` (`FR-006`, `FR-014`)
- [X] T017 [P] [US2] Surface pinned non-color-only student allergy alerts on Teacher Home and Parent Health/Vaccination views (including dose status & facility) in `lib/features/teacher_home/presentation/pages/teacher_home_page.dart` and `lib/features/health/presentation/pages/student_health_page.dart` (`FR-006`, `FR-011`)
- [X] T018 [US2] Implement Teacher monthly growth sheet (`data-model.md`: `UpsertGrowthRecordInput.month`, `UpsertGrowthRecordInput.weightKg`, `UpsertGrowthRecordInput.heightCm`, `UpsertGrowthRecordInput.note`) and vaccination sheet (`data-model.md`: `CreateVaccinationInput.vaccineName`, `CreateVaccinationInput.doseNumber`, `CreateVaccinationInput.vaccinatedDateIso`, `CreateVaccinationInput.status`) with preview and delete confirmation in `lib/features/classrooms/presentation/widgets/student_growth_sheet.dart`, `lib/features/classrooms/presentation/widgets/student_vaccination_sheet.dart`, and `lib/features/classrooms/presentation/bloc/student_detail_bloc.dart` (`FR-014`)

---

## Phase 5: User Story 3 - Published Menus, Class Meal Receipts & Read-Only Tuition Transparency (Priority: P2)

**Goal**: Guarantee published-only allergy-aware menus for parents, rich daily meal details and serving confirmation for teachers, and period/status-filtered read-only tuition transparency (`FR-003`, `FR-008`, `FR-009`, `FR-016`).

**Independent Test**: Run `test/features/nutrition/` and `test/features/tuition/`.

### Tests for User Story 3

- [X] T019 [P] [US3] Verify unpublished-menu blocking, unpublished-week vs empty-day states, child dish allergy badges, and teacher class day meal detail sheet in `test/features/nutrition/presentation/nutrition_menu_page_test.dart`
- [X] T020 [P] [US3] Verify period + status invoice filtering, 3-amount summary, `403/404` invoice/receipt rejection, and zero payment buttons in `test/features/tuition/presentation/tuition_filter_test.dart`, `test/features/tuition/presentation/tuition_pages_test.dart`, and `test/features/parent_home/presentation/parent_qa_rapid_switch_and_a11y_test.dart`

### Implementation for User Story 3

- [X] T021 [P] [US3] Enforce `WeeklyMenu` published-only visibility (`data-model.md`: `WeeklyMenu.status`), child allergy dish matching, weekday selector, teacher meal-serving date/history, previewed meal receipt, and class day meal detail sheet in `lib/features/parent_home/data/mappers/parent_home_mapper.dart`, `lib/features/nutrition/presentation/bloc/nutrition_bloc.dart`, `lib/features/nutrition/presentation/widgets/parent_menu_body.dart`, `lib/features/nutrition/presentation/widgets/meal_receipt_sheet.dart`, and `lib/features/nutrition/presentation/widgets/class_day_meal_detail_sheet.dart` (`FR-003`, `FR-009`, `FR-016`)
- [X] T022 [P] [US3] Implement period and status filtering, 3-amount summary (`totalAmount`, `paidAmount`, `remainingAmount` per `data-model.md`: `TuitionInvoice.status`), fee breakdown, adjustments, and read-only receipt viewer in `lib/features/tuition/presentation/bloc/tuition_list_state.dart`, `lib/features/tuition/presentation/pages/tuition_list_page.dart`, and `lib/features/tuition/presentation/bloc/tuition_detail_bloc.dart` (`FR-008`)

---

## Phase 6: User Story 4 - Student Profiles, Transfer History & Reviewed Profile Change Requests (Priority: P2)

**Goal**: Deliver the 5-section Parent Student Profile with transfer history and `Old -> Proposed` change requests, plus Teacher roster dietary badges, masked insurance reveal, monthly student attendance, and permission-gated student create/edit (`FR-004`, `FR-012`).

**Independent Test**: Run `test/features/health/presentation/student_health_page_test.dart`, `test/features/profile_requests/`, and `test/features/classrooms/presentation/classrooms_pages_widget_test.dart`.

### Tests for User Story 4

- [X] T023 [P] [US4] Verify 5-section Parent Student Profile, transfer history, and `Old -> Proposed` profile change request preview in `test/features/health/presentation/student_health_page_test.dart`, `test/features/profile_requests/presentation/profile_requests_page_test.dart`, and `test/features/profile_requests/presentation/profile_request_form_page_test.dart`
- [X] T024 [P] [US4] Verify Teacher roster dietary badges, module-gated Add Student button, masked BHYT reveal, monthly student attendance sheet, and create/edit preview in `test/features/classrooms/presentation/classrooms_pages_widget_test.dart`

### Implementation for User Story 4

- [X] T025 [P] [US4] Implement 5-section Parent Student Profile (including parallel `GetStudentTransferHistory`) and `Old -> Proposed` diff + preview sheet (`data-model.md`: `ProfileChangeWhitelist.allowedFields`, `ProfileChangeFormInput.authorizedPickers`) in `lib/features/health/presentation/bloc/student_health_bloc.dart`, `lib/features/health/presentation/pages/student_profile_page.dart`, `lib/features/profile_requests/presentation/pages/profile_requests_page.dart`, and `lib/features/profile_requests/presentation/pages/profile_request_form_page.dart` (`FR-004`)
- [X] T026 [P] [US4] Implement Teacher roster dietary alert chips, module/permission-gated student form sheet (`data-model.md`: `CreateStudentInput.classroomId`, `CreateStudentInput.fullName`, `CreateStudentInput.birthDateIso`, `CreateStudentInput.gender`, `UpdateStudentTeacherInput.healthInsuranceCode`, `UpdateStudentTeacherInput.bloodType`, `UpdateStudentTeacherInput.notes`), masked BHYT reveal, transfer history, and `StudentMonthlyAttendanceSheet` in `lib/features/classrooms/presentation/pages/class_students_page.dart`, `lib/features/classrooms/presentation/pages/student_detail_page.dart`, `lib/features/classrooms/presentation/widgets/teacher_student_form_sheet.dart`, and `lib/features/classrooms/presentation/widgets/student_monthly_attendance_sheet.dart` (`FR-012`)

---

## Phase 7: User Story 5 - Class Announcements, Two-Way Messaging & Unified Notifications (Priority: P2)

**Goal**: Connect class announcements to same-day Care Book entries, provide previewed teacher announcements, and support class/child-filtered two-way messaging with Inbox/Archived management (`FR-010`, `FR-017`).

**Independent Test**: Run `test/features/announcements/`, `test/features/chat/`, `test/features/feedback/`, and `test/features/notifications/`.

### Tests for User Story 5

- [X] T027 [P] [US5] Verify parent class-scoped announcements, same-day Care Book CTA, pagination, and teacher announcement preview in `test/features/announcements/announcements_shared_flows_test.dart`
- [X] T028 [P] [US5] Verify Inbox/Archived toggle, unarchive action, parent child filter, and teacher classroom filter/grouping in `test/features/chat/chat_shared_flows_test.dart`

### Implementation for User Story 5

- [X] T029 [P] [US5] Implement parent child-class announcement filter, `careReportDateKeys` same-day Care Book link, load-more pagination, parent feedback, and previewed teacher announcement form in `lib/features/announcements/presentation/bloc/announcements_bloc.dart`, `lib/features/announcements/presentation/pages/announcements_page.dart`, `lib/features/announcements/presentation/pages/announcement_form_page.dart`, and `lib/features/feedback/presentation/pages/feedback_list_page.dart` (`FR-010`, `FR-017`)
- [X] T030 [P] [US5] Implement two-way chat Inbox/Archived toggle + unarchive, parent multi-child filter, teacher classroom filter/grouping, and synchronized unread badges in `lib/features/chat/presentation/bloc/conversations_bloc.dart`, `lib/features/chat/presentation/pages/conversations_page.dart`, `lib/features/chat/presentation/pages/chat_contacts_page.dart`, and `lib/features/notifications/presentation/pages/notifications_page.dart` (`FR-010`, `FR-017`)

---

## Phase 8: User Story 6 - Teacher Personal Workforce Operations & Role-Scoped Account Settings (Priority: P3)

**Goal**: Complete teacher personal timekeeping day-detail & adjustment lifecycle, weekly primary/substitute schedule with internal notices, timesheets, masked payslips, personal leave, priority-filtered tasks, and 3-group Menu shortcuts (`FR-011`, `FR-018`, `FR-019`).

**Independent Test**: Run `test/features/staff_timekeeping/`, `test/features/staff_payroll/`, `test/features/staff_tasks/`, and `test/features/settings/presentation/account_page_test.dart`.

### Tests for User Story 6

- [X] T031 [P] [US6] Verify timekeeping day-detail sheet, `DRAFT/PENDING/APPROVED` adjustment lifecycle, weekly schedule navigation & primary/substitute badges, and priority-filtered tasks in `test/features/staff_timekeeping/presentation/staff_timekeeping_pages_test.dart` and `test/features/staff_tasks/staff_tasks_detail_and_filter_test.dart`
- [X] T032 [P] [US6] Verify 3-group expanded Teacher Menu (`FacebookAllShortcutsView`), Care History shortcut, and collapsed golden parity in `test/features/settings/presentation/account_page_test.dart`, `test/features/classrooms/class_selector_and_settings_test.dart`, and `test/app/golden_menu_screen_test.dart`

### Implementation for User Story 6

- [X] T033 [P] [US6] Implement timekeeping day-detail sheet, pre-filled explanation shortcut, and versioned adjustment lifecycle (`data-model.md`: `AttendanceAdjustmentItem.status`, `AttendanceAdjustmentItem.version`) in `lib/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart`, `lib/features/staff_timekeeping/presentation/bloc/my_timekeeping_adjustment_part.dart`, `lib/features/staff_timekeeping/presentation/pages/timekeeping_page.dart`, and `lib/features/staff_timekeeping/presentation/widgets/timekeeping_day_detail_sheet.dart` (`FR-018`)
- [X] T034 [P] [US6] Implement weekly schedule navigation, Mon–Sun strip, primary vs substitute badges, shift detail sheet, internal school notices, timesheets, masked payslips, and personal leave preview in `lib/features/staff_timekeeping/presentation/pages/schedule_page.dart`, `lib/features/staff_timekeeping/presentation/pages/timesheets_page.dart`, and `lib/features/staff_payroll/presentation/pages/payroll_page.dart` (`FR-018`)
- [X] T035 [P] [US6] Implement task priority filters, internal-notices shortcut, and 3-group Teacher Menu + account preferences in `lib/features/staff_tasks/presentation/pages/staff_tasks_page.dart`, `lib/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart`, and `lib/features/settings/presentation/pages/account_page.dart` (`FR-011`, `FR-018`, `FR-019`)

---

## Phase 9: Polish & Cross-Cutting Concerns

**Purpose**: Rapid scope-switch stress tests, `320dp`/Dark/`200%` accessibility verification, cross-account cleanup tests, release documentation, and full 5-gate + golden + APK verification (`SC-001..SC-005`).

- [X] T036 [P] Verify rapid `A -> B -> C -> A` child/classroom switching, unassigned teacher empty state, `320dp` Dark `200%` font ergonomics, and `SessionScope` cross-account cleanup in `test/features/parent_home/presentation/parent_qa_rapid_switch_and_a11y_test.dart`, `test/features/teacher_home/presentation/teacher_qa_unassigned_switch_and_ergonomics_test.dart`, and `test/app/session_scope_account_switch_cleanup_test.dart` (`SC-002`, `SC-003`, `SC-004`)
- [X] T037 [P] Complete release handoff documentation, screen status matrix, user guide, and screen inventory in `docs/handoff/SCREEN_STATUS_MATRIX.md`, `docs/handoff/USER_GUIDE_PARENT_TEACHER.md`, `docs/handoff/INTERNAL_RELEASE_HANDOFF.md`, and `docs/SCREEN_INVENTORY.md` (`SC-001`)
- [X] T038 Execute full 5-gate verification (`tools/run_quality_gates.sh`), `14/14` visual golden suite, and staging release APK build per `specs/001-parent-teacher-workspaces/quickstart.md` (`SC-005`)

---

## Dependencies & Execution Order

### Phase Dependencies
- **Phase 1 (Setup)** → **Phase 2 (Foundational)** → **Phases 3–8 (User Stories `US1..US6`, parallelizable across disjoint feature directories)** → **Phase 9 (Polish & Cross-Cutting Verification)**.

### Parallel Opportunities
- `US1` (`attendance`, `leave_requests`, `pickups`), `US2` (`daily_care`, `teacher_home`, `classrooms` health sheets), `US3` (`nutrition`, `tuition`), `US4` (`health`, `profile_requests`, `classrooms` roster/detail), `US5` (`announcements`, `feedback`, `chat`, `notifications`), and `US6` (`staff_timekeeping`, `staff_payroll`, `staff_tasks`, `settings`) touch disjoint feature slices once `T001–T007` are complete.

## Parallel Example: User Story 1
```text
Task T010: Attendance pages & preview in lib/features/attendance/
Task T011: LeaveRequest cancel & teacher cross-check in lib/features/leave_requests/
Task T012: Parent authorized pickers & pickup preview in lib/features/pickups/
```

## Implementation Strategy
1. Complete **Phase 1 (Setup)** + **Phase 2 (Foundational)** (`T001–T007`) as single-owner shared contracts.
2. Deliver **MVP P1 increments** (`US1` child safety/attendance/pickup + `US2` allergy/care/health) first, then **P2 increments** (`US3` menu/tuition, `US4` profile/transfer, `US5` comms/chat), then **P3 increment** (`US6` teacher workforce ops).
3. Close with **Phase 9** cross-cutting stress tests, 5-gate verification, release APK build, and `/speckit-converge` audit.

---

## Phase 10: Convergence

- [X] T039 [P] [US1] Synchronize `CreatePickupPage` with `ChildSelectorBloc` on child switch, trigger automatic list refresh on `409 ConflictFailure` in `LeaveRequestListBloc` and `ParentPickupBloc`, and clamp `TeacherPickupPage` date picker max date to `SchoolTime.todayKey()` (`data-model.md`: `TeacherHandoverRequest.photoCompared`) in `lib/features/pickups/presentation/pages/create_pickup_page.dart`, `lib/features/pickups/presentation/bloc/parent_pickup_bloc.dart`, `lib/features/pickups/presentation/pages/teacher_pickup_page.dart`, and `lib/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart` per `FR-005`, `FR-007`, `FR-015`, `SC-002` (`contradicts` / `partial`)
- [X] T040 [P] [US3] Enforce strict `classroomId` and `status == 'published'` menu isolation across multi-child parents, fix future-weekday `showDatePicker` crash in `ClassDayMealDetailSheet`, distinguish unpublished week vs empty published day on `ParentHome` & `ParentMenuBody` (eliminating `LoadStatus.refreshing` layout flip), and eliminate Vietnamese short-word false positives in `AllergenMatcher` in `lib/features/nutrition/domain/entities/nutrition_entities.dart`, `lib/features/nutrition/data/repositories/nutrition_repository_impl.dart`, `lib/features/nutrition/presentation/bloc/nutrition_meal_serving_part.dart`, `lib/features/nutrition/presentation/widgets/parent_menu_body.dart`, `lib/features/nutrition/presentation/widgets/class_day_meal_detail_sheet.dart`, `lib/features/parent_home/data/repositories/parent_home_repository_impl.dart`, `lib/features/parent_home/data/mappers/parent_home_mapper.dart`, and `lib/features/parent_home/presentation/widgets/parent_home_daily_sections.dart` per `Constitution II`, `FR-003`, `FR-009`, `FR-016`, `SC-002`, `SC-003` (`contradicts` / `partial`)
- [X] T041 [P] [US2] Fix UTC-to-`Asia/Ho_Chi_Minh` `birthDate` conversion in `StudentVaccinationSheet`, prioritize `detail.parents` in `StudentProfilePage`, require valid phone when `parent.fullName` is entered in `TeacherStudentFormBloc`, gate disabled `attendance`/`nutrition` sub-calls in `ClassStudentsBloc` and `StudentDetailBloc`, and wrap `ParentAttendancePage` + `StudentProfilePage` with `ChildScope` + monotonic `_generation` guards (`data-model.md`: `EditablePickerInput.id`, `EditablePickerInput.photoUrl`) in `lib/features/classrooms/presentation/widgets/student_vaccination_sheet.dart`, `lib/features/health/presentation/pages/student_profile_page.dart`, `lib/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart`, `lib/features/classrooms/presentation/bloc/class_students_bloc.dart`, `lib/features/classrooms/presentation/bloc/student_detail_bloc.dart`, and `lib/features/attendance/presentation/pages/parent_attendance_page.dart` per `Constitution IV`, `FR-004`, `FR-005`, `FR-012`, `FR-014` (`contradicts` / `partial`)
- [X] T042 [P] Preserve dirty `RowSaveStatus.unknown` attendance drafts on write timeout in `TeacherAttendanceBloc` and surface `AppUnknownWriteState` on `TimeoutFailure || NetworkFailure` across US1/US2/US4 (`CreatePickupPage`, `ParentPickupPage`, `LeaveRequestFormPage`, `ParentLeaveRequestsPage`, `ProfileRequestFormPage`, `StudentVaccinationSheet`, `StudentGrowthSheet`, `StudentDetailPage`, `TeacherStudentFormSheet`, `TeacherCarePage`, `StudentDailyReportSheet`) and US5/US6 (`AnnouncementFormPage`, `FeedbackFormPage`, `CorrectionRequestSheet`, `TimekeepingPage`, `TimesheetsPage`, `StaffLeaveFormPage`, `StaffTasksPage`) per `Constitution IV`, `FR-004..FR-007`, `FR-012..FR-014`, `FR-017`, `FR-018` (`missing` / `partial`)
- [X] T043 [P] [US5] Scope `AnnouncementsPage` same-day Care Book CTA to `item.classroomId == state.childClassroomId` and deep-link `?date=<yyyy-MM-dd>` into `ParentCareBookPage`, compute `TuitionListPage` 3-amount summary over status-filtered invoices plus itemized fee lines in `TuitionReceiptSheet`, and filter `SchedulePage` shifts by `shift.weekdays` on Sat/Sun in `lib/features/announcements/presentation/pages/announcements_page.dart`, `lib/features/daily_care/presentation/pages/parent_care_book_page.dart`, `lib/features/tuition/presentation/pages/tuition_list_page.dart`, `lib/features/tuition/presentation/widgets/tuition_receipt_sheet.dart`, and `lib/features/staff_timekeeping/presentation/pages/schedule_page.dart` per `FR-008`, `FR-010`, `FR-018` (`partial`)
- [X] T044 [P] [US6] Implement Store-compliant `app_update` check & notification module (`AppUpdateBloc`, 6h throttled HTTPS release check, dismissible update dialog, manual check row in `AccountPage`), align Teacher `FacebookAllShortcutsView` `hiddenCount` (`17 - 8 = 9`), compose `_pickTextSize` with ambient OS `TextScaler`, tighten `FacebookMenuTopBar` search constraints/semantics, and purge avatar/image caches on direct account switch in `lib/features/app_update/`, `lib/app/app.dart`, `lib/features/settings/presentation/pages/account_page.dart`, `lib/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart`, `lib/features/settings/presentation/widgets/facebook_menu_header.dart`, and `lib/features/settings/presentation/widgets/account_preferences_card.dart` per `FR-002`, `FR-011`, `FR-019`, `FR-020`, `SC-004` (`missing` / `partial`)
- [X] T045 [P] Replace remaining raw hex colors in `hn_motion.dart`, `splash_page.dart`, and `app_theme.dart` with canonical `AppPalette` constants (`0.00%` golden diff), snap `AppNoticeBanner` spacing in `app_feedback_states.dart` to `AppSpacing` tokens, update `README.md` L10n key count, and verify all convergence fixes with unit/widget/golden tests per `Constitution III & V`, `FR-019`, `SC-005` (`contradicts` / `partial`)
