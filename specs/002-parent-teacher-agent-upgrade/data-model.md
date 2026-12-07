# Phase 1 Data Model: Parent & Teacher Comprehensive Upgrade (`002-parent-teacher-agent-upgrade`)

Canonical domain entities and state contracts introduced or refined across `lib/features/`. Every constrained `Entity.field` below is pure immutable Dart (`Equatable`) and explicitly cited in `tasks.md`.

## 1. Parent Home Dual-Care & Pickup Entities (`lib/features/parent_home/domain/entities/parent_home_entities.dart`)

### `TodayPersonalCare`
- `TodayPersonalCare.dateKey`: `String` — required `yyyy-MM-dd` resolved in `Asia/Ho_Chi_Minh` (`SchoolTime.dateKey`), MUST equal `todayKey`.
- `TodayPersonalCare.meals`: `String` — trimmed child-specific meal note (`''` when unrecorded; never populated from class care report).
- `TodayPersonalCare.sleep`: `String` — trimmed child-specific sleep note (`''` when unrecorded).
- `TodayPersonalCare.activities`: `String` — trimmed child-specific activity note (`''` when unrecorded).
- `TodayPersonalCare.health`: `String` — trimmed child-specific health note (`''` when unrecorded).

### `TodayClassCare`
- `TodayClassCare.dateKey`: `String` — required `yyyy-MM-dd` matching `todayKey`.
- `TodayClassCare.privateNote`: `String` — child-isolated note matching active `studentId` only (`''` when absent).

### `TodayPickupStatus`
- `TodayPickupStatus.status`: `String` — `'scheduled' | 'confirmed' | 'cancelled'`; arrival status hero displays `'confirmed'` handover only when `status == 'confirmed'` or `TodayAttendance.checkOutTime != null`.

## 2. Teacher Home Checklist & Independent Overview Entities (`lib/features/teacher_home/domain/entities/teacher_home_entities.dart`)

### `TodayCareOverview`
- `TodayCareOverview.hasSentClassReport`: `bool` — `true` iff a saved `ClassroomDailyCareReport` exists on the server for active `classroomId` and `todayKey`.
- `TodayCareOverview.filledCommonCount`: `int` — `0 <= filledCommonCount <= 4` count of non-empty shared class care categories.

### `PickupOverview` & `ClassOverview`
- `PickupOverview.unmarkedCount`: `int` — `>= 0` count of enrolled students without an attendance mark today; `isAllHandedOver` requires `totalStudents > 0 && unmarkedCount == 0 && presentCount > 0 && waitingCount == 0`.
- `ClassOverview.hasExactHeadcount`: `bool` — `true` when `totalStudents` comes from `/reports/class/:id` or `/students` pagination; `false` when `students` module is disabled and no exact roster total is available.

## 3. Allergy, Meal Serving, Leave, Tuition & Attendance Contracts

### `NutritionState` & `MealDeliverySummary` (`lib/features/nutrition/`)
- `NutritionState.childAllergiesStatus`: `LoadStatus` — `'initial' | 'loading' | 'empty' | 'success' | 'failure'`; Parent Weekly Menu MUST NOT treat `failure` as zero allergies.
- `NutritionState.childAllergiesFailure`: `Failure?` — non-null whenever student-detail allergy lookup fails or `students` module is disabled.
- `MealDeliverySummary.plannedAtCook`: `int?` — nullable `>= 0` serving count (`null` when unrecorded/unavailable; never coerced to `0`).
- `MealDeliverySummary.cookedCount`: `int?` — nullable `>= 0` serving count (`null` when unrecorded/unavailable; never coerced to `0`).

### `ClassStudentsState` (`lib/features/classrooms/presentation/bloc/class_students_state.dart`)
- `ClassStudentsState.dietaryFailure`: `Failure?` — independent failure for `/nutrition/servings/classroom/:id/dietary-alerts` (`null` when healthy or module disabled).

### `LeaveRequestListState` (`lib/features/leave_requests/presentation/bloc/leave_request_list_state.dart`)
- `LeaveRequestListState.canCancelPendingLeave`: `bool` — server capability flag (`false` by default while backend cancel endpoint is absent).
- `LeaveRequestListState.attendanceFailure`: `Failure?` — independent failure when Teacher leave list cannot load daily class attendance for cross-checking.

### `TeacherAttendanceState` (`lib/features/attendance/presentation/bloc/teacher_attendance_state.dart`)
- `TeacherAttendanceState.searchQuery`: `String` — trimmed case-insensitive student name/code filter; `pendingChanges` and save submissions MUST always evaluate full `TeacherAttendanceState.rows`, never filtered `visibleRows`.
- `TeacherAttendanceState.bulkUndoSnapshot`: `Map<String, AttendanceStatus?>?` — pre-bulk draft statuses enabling persistent one-tap undo prior to server submission.

### `TuitionReceipt` (`lib/features/tuition/domain/entities/tuition_entities.dart`)
- `TuitionReceipt.totalAmount`: `int?` — nullable non-negative integer (`>= 0` when present; negative values rejected as `MalformedResponseFailure`).
- `TuitionReceipt.paidAmount`: `int?` — nullable non-negative integer (`>= 0` when present; negative values rejected as `MalformedResponseFailure`).

### `PickupRecord` (`lib/features/pickups/domain/entities/pickup_entities.dart`)
- `PickupRecord.confirmationNote`: `String` — optional server-confirmed handover note (`''` when empty).
