# Phase 0 Research & Architectural Decisions: Hoa Nắng Parent & Teacher Workspaces

## 1. Multi-Child & Multi-Classroom Concurrency Isolation
- **Decision**: Keep `ChildSelectorBloc` and `ClassSelectorBloc` in `SessionScope` above the router, listen at the page boundary (`ChildScope` / `ClassScope`), and process feature reload events with `bloc_concurrency`'s `restartable()` paired with an explicit `Cancellation` token and monotonic generation counter.
- **Rationale**: `restartable()` cancels the previous event handler stream subscription, while `Cancellation` aborts the underlying `Dio` `CancelToken` and the generation counter prevents late microtasks from emitting stale child/class state during rapid `A -> B -> C -> A` switching.
- **Alternatives considered**: Injecting `ChildSelectorBloc` directly into every feature BLoC constructor (rejected — creates cross-feature BLoC coupling and lifecycle leaks).

## 2. High-Consequence Write Safety & Timeout Recovery
- **Decision**: Require an explicit in-sheet/in-page Preview confirmation step before submitting attendance, care reports, private notes, student forms, growth/vaccination records, pickups, meal receipts, and profile requests; disable HTTP retries on mutations; render `AppUnknownWriteState` on `TimeoutFailure`.
- **Rationale**: Retrying non-idempotent school mutations or optimistically marking a child "handed over" can corrupt safety audit logs or mislead teachers standing at the classroom gate.
- **Alternatives considered**: Optimistic UI rollback on error (rejected — unsafe for physical child handover, attendance, and meal serving).

## 3. Parent Pending Leave Cancellation Graceful Contract (`FR-005`)
- **Decision**: Wire `PATCH /api/v1/attendance/leave-requests/:id/cancel` with a confirmation dialog displaying child name, date range, and reason; map `404/405/501` to a localized friendly notice (`rdLeaveCancelNotOpenYet`) and `409` to a conflict notice (`rdLeaveCancelNoLongerAllowed`) followed by list refresh.
- **Rationale**: `StudentLeaveRequest` schema in backend Zone 3 already defines `status: ['pending', 'approved', 'rejected', 'cancelled']`, while `schoolAttendanceRoutes.js` has not mounted the cancel route yet. Graceful status handling prevents silent fake success while making mobile immediately ready once backend mounts the route.
- **Alternatives considered**: Hiding cancellation completely or faking local removal (both rejected — violates roadmap item `23` or Constitution Principle III).

## 4. Published-Only Parent Menus & Real Child Allergy Matching (`FR-009`)
- **Decision**: Enforce `status == 'published'` filtering in both `ParentHomeMapper.todayMenu` and `NutritionBloc` when `isTeacher == false`, load the selected child's structured allergies via `GetStudentDetail`, and match dish names case-insensitively to display icon + text allergy badges.
- **Rationale**: Draft or pending-approval menus must never leak to parents before Principal approval, and parents of allergic children (`Nguyễn Minh Anh` — crustaceans) need immediate visual + textual dish warnings without relying on color alone.
- **Alternatives considered**: Trusting backend query defaults to exclude drafts (rejected — defense-in-depth client guard prevents draft exposure even if API returns mixed statuses).

## 5. Teacher Menu Categorization Without Breaking Collapsed Golden Baselines (`FR-011`)
- **Decision**: Keep the default collapsed 8-card shortcut grid under `settingsMenuAllShortcuts` (`Tất cả lối tắt`) with a `"Xem thêm"` toggle, and expand into the 3 titled business sections (`Công việc lớp học`, `Chăm sóc & bữa ăn` including `Lịch sử chăm sóc`, `Công việc & hồ sơ cá nhân`) when expanded or searched.
- **Rationale**: Satisfies both progressive disclosure on compact screens (`0.00%` pixel diff on `menu_teacher_light/dark.png`) and full 3-group business organization for teachers.
- **Alternatives considered**: Rendering all 14 cards expanded unconditionally at top of Menu (rejected — pushes account settings far offscreen and breaks compact Facebook Menu ergonomics).
