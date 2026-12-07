# Phase 0 Research: Parent & Teacher Comprehensive Upgrade (`002-parent-teacher-agent-upgrade`)

## 1. Personal vs Class Care Separation on `ParentHome` (`P-01`)
- **Decision**: Add two independent `HomeSectionState` slices (`personalCare` calling `GET /students/:id/daily-reports` when `daily_care` & `students` are enabled, and `classCare` calling `GET /class-communication/care-reports?classroomId=...` when `daily_care` is enabled and `classroomId` is non-empty), resolving school dates via `SchoolTime.dateKey` and selecting the latest `sentAt` record matching `todayKey`.
- **Rationale**: Reuses existing authorized backend endpoints without inventing new routes, keeps `ParentHomeBloc` decoupled from `ParentCareBloc`, and satisfies all 10 `P01-A..P01-J` acceptance cases (including unassigned children with empty `classroomId` and independent single-source failures).
- **Alternatives considered**: Merging both inside `ParentHomeRepositoryImpl` into a single `Result` — rejected because failure of one endpoint would discard or mask the other endpoint's valid state (`P01-D`, `P01-E`).

## 2. Verified `TeacherHome` Care/Pickup Checklist & `reports`-Independent Attendance (`T-01`, `T-02`)
- **Decision**:
  1. Add `todayCare` (`SectionSlice<TodayCareOverview>`) to `TeacherHomeState` reading `GET /class-communication/care-reports?classroomId=:id` filtered to `SchoolTime.todayKey()` (`hasSentClassReport == true` iff a saved report exists for today), and compute `PickupOverview` directly from `data['roster']` when present so `isAllHandedOver` requires `totalStudents > 0 && unmarkedCount == 0 && presentCount > 0 && waitingCount == 0`.
  2. When `attendance=ON` and `reports=OFF`, fetch `GET /attendance/class/:id?date=<todayKey>` (plus `GET /students?classroomId=:id&page=1&limit=1` when `students=ON` for exact `pagination.total`, falling back to `Classroom.studentCount` or `hasExactHeadcount: false`) instead of `/reports/class/:id`.
  3. Refresh `TeacherHomeBloc` upon `await context.push(...)` return and when `StatefulNavigationShell` switches back to branch `0`.
- **Rationale**: Eliminates `403 MODULE_DISABLED_BY_SUPERADMIN` when `reports=OFF`, prevents false `pickupDone = true` when unmarked children remain, and avoids direct BLoC-to-BLoC coupling.
- **Alternatives considered**: Reading `TeacherCareBloc` state directly from `TeacherHomeBloc` — forbidden by `AGENTS.md` §1 (`presentation/` BLoC isolation).

## 3. Capability-Aware Pending Leave Cancellation (`P-06`, `PT-07`)
- **Decision**: Introduce explicit `canCancelPendingLeave` (`bool`, defaulting to `false` in `leave_requests_module.dart`) on `LeaveRequestListBloc`/`LeaveRequestListState`. When `false`, hide the Cancel button on `ParentLeaveRequestsPage` and show calm teacher/school contact guidance beneath `pending` items without firing unsupported `PATCH` requests; keep full cancel confirmation + `409` refresh logic tested for `canCancelPendingLeave: true`.
- **Rationale**: Verified directly in `backend/src/saas/routes/schoolAttendanceRoutes.js` and `attendanceController.js` that no cancel route exists at HEAD (`501`/`404`), matching `HOA_NANG_PARENT_TEACHER_AGENT_UPGRADE_SPEC.md` `P-06` (*"Không tự PATCH route chưa được hỗ trợ"*).
- **Alternatives considered**: Always showing Cancel and letting it fail with `501` — rejected because `P-06` explicitly requires hiding non-executable CTAs when server capability is absent.

## 4. Honest Unverified States & `lastUpdated` Advancement (`P-08`, `T-03`, `T-04`, `T-10`, `PT-04`)
- **Decision**: Track `childAllergiesStatus`/`childAllergiesFailure` on `NutritionState`, `dietaryFailure` on `ClassStudentsState`, `attendanceFailure` on `LeaveRequestListState`, and nullable `int?` serving counts + `dailySummaryFailure` on `NutritionState`; render inline warning/danger retry banners whenever `slice.failure != null` (even if cached `hasData` is true), and advance `lastUpdated` only when every enabled slice in a load cycle succeeds.
- **Rationale**: Prevents silent false-safe displays ("No allergies", "0 servings", "Unmarked", or "Updated just now") when network or module errors occur.
- **Alternatives considered**: Clearing cached data on refresh failure — rejected because `AGENTS.md` §2 requires preserving existing content during failed pull-to-refresh while surfacing the failure.

## 5. WCAG AA Contrast, Keyboard-Safe Sheets & Sliver Virtualization (`PT-03`, `PT-06`)
- **Decision**: Use `AppPalette.actionStrong` (`#0073B1`, `4.80:1` on `#F7F7F7`) for Light `floatingLabelStyle` and `AppPalette.dangerAction` (`#CC2222`, `5.50:1` with `#FFFFFF`) for `LucianNotchedNavBar` unread badges; wrap `student_note_sheet.dart` and `teacher_attendance_note_sheet.dart` in `SingleChildScrollView`; and convert `ParentCareBookPage` and `TeacherCarePage`/`TeacherCareStudentsSection` to `CustomScrollView` + `SliverList.builder` with `ValueKey` and `BlocSelector` isolation.
- **Rationale**: Achieves `100%` measured WCAG AA compliance across Light & Dark themes, eliminates `320dp + 200%` keyboard overflow, and prevents 35-row rebuilds on every class-care keystroke.
- **Alternatives considered**: Keeping `Column` for `TeacherCareStudentsSection` — rejected due to O(N) rebuild cost per keystroke on 35-student classrooms.
