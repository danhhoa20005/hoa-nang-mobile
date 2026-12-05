# Phase 1 Data Model: Hoa Nắng Parent & Teacher Workspaces

Canonical domain entities and constrained fields under `lib/features/*/domain/entities/`. All domain entities are immutable `Equatable` value types with zero Flutter or DTO imports.

## 1. Student, Health & Profile Change Entities (`students`, `profile_requests`)

### `CreateStudentInput` (`lib/features/students/domain/entities/student.dart`)
- `CreateStudentInput.classroomId`: `String` — required, non-empty assigned classroom ID.
- `CreateStudentInput.fullName`: `String` — required, trimmed non-empty full name (`1..120` chars).
- `CreateStudentInput.birthDateIso`: `String` — required, valid calendar date `yyyy-MM-dd` not in the future.
- `CreateStudentInput.gender`: `String` — required enum `'male' | 'female'`.

### `UpdateStudentTeacherInput` (`lib/features/students/domain/entities/student.dart`)
- `UpdateStudentTeacherInput.healthInsuranceCode`: `String?` — optional, permitted `TEACHER_MUTABLE` field (`<= 30` chars, displayed masked via `PrivacyMask.code` unless explicitly revealed).
- `UpdateStudentTeacherInput.bloodType`: `String?` — optional, permitted `TEACHER_MUTABLE` blood group (`'A' | 'B' | 'AB' | 'O' | 'A+' | 'A-' | 'B+' | 'B-' | 'AB+' | 'AB-' | 'O+' | 'O-'` or empty).
- `UpdateStudentTeacherInput.notes`: `String?` — optional teacher care/observation note (`<= 2000` chars).

### `UpsertGrowthRecordInput` (`lib/features/students/domain/entities/student.dart`)
- `UpsertGrowthRecordInput.month`: `String` — required, strict pattern `^\d{4}-(0[1-9]|1[0-2])$` (`YYYY-MM`).
- `UpsertGrowthRecordInput.weightKg`: `double` — required finite decimal, `1.0 <= weightKg <= 120.0`, paired BMI `weightKg / (heightCm / 100)^2` MUST satisfy `5.0 <= bmi <= 80.0`.
- `UpsertGrowthRecordInput.heightCm`: `double` — required finite decimal, `30.0 <= heightCm <= 200.0`.
- `UpsertGrowthRecordInput.note`: `String` — optional, `<= 500` chars.

### `CreateVaccinationInput` (`lib/features/students/domain/entities/student.dart`)
- `CreateVaccinationInput.vaccineName`: `String` — required, non-empty vaccine name (`1..150` chars).
- `CreateVaccinationInput.doseNumber`: `int` — integer `1 <= doseNumber <= 20`.
- `CreateVaccinationInput.vaccinatedDateIso`: `String?` — `yyyy-MM-dd`, MUST be `>= StudentSummary.birthDate` when both are present.
- `CreateVaccinationInput.status`: `String` — enum `'completed' | 'scheduled' | 'missed'`.

### `ProfileChangeWhitelist` & `ProfileChangeFormInput` (`lib/features/profile_requests/domain/entities/profile_change_request.dart`)
- `ProfileChangeWhitelist.allowedFields`: `Set<String>` — strict backend-mirrored whitelist (`fullName`, `birthDate`, `gender`, `address`, `nationality`, `ethnicity`, `birthPlace`, `healthInsuranceCode`, `bloodType`, `allergies`, `disease`, `emergencyContact`, `authorizedPickers`) enforced by `buildProfileChangesDiff`.
- `ProfileChangeFormInput.authorizedPickers`: `List<EditablePickerInput>` — `<= ProfileChangeWhitelist.maxPickers` (`10`), preserving `EditablePickerInput.id` (`_id`) and `EditablePickerInput.photoUrl` so backend approval retains existing identity-card/photo records.

## 2. Daily Care, Attendance & Leave Entities (`daily_care`, `attendance`, `leave_requests`)

### `CareContent` & `ClassCareReport` (`lib/features/daily_care/domain/entities/care_entities.dart`)
- `CareContent.activities`: `String` — trimmed length `<= 1000` (`kCareFieldMaxLength`), at least one of `{activities, meals, sleep, health}` non-empty on save.
- `ClassCareReport.studentNotes`: `List<StudentCareNote>` — per-student private notes; `ClassCareReport.noteFor(studentId)` MUST return only the matching child's non-empty note.

### `LeaveRequest` (`lib/features/leave_requests/domain/entities/leave_request.dart`)
- `LeaveRequest.status`: `String` — `'pending' | 'approved' | 'rejected' | 'cancelled'`; parent cancel action allowed only when `status == 'pending'` and `requesterId` matches current user (or is unset in legacy payload).

## 3. Pickup, Tuition, Nutrition & Workforce Entities (`pickups`, `tuition`, `nutrition`, `staff_timekeeping`)

### `CreatePickupParams` & `TeacherHandoverRequest` (`lib/features/pickups/`)
- `CreatePickupParams.pickupDate`: `String` — `yyyy-MM-dd` `>= SchoolTime.todayKey()`; `CreatePickupParams.expectedPickupTime` matches `^([01]\d|2[0-3]):[0-5]\d$` when provided; `CreatePickupParams.note` `<= kPickupNoteMaxLength` (`500`).
- `TeacherHandoverRequest.identityVerified`: `bool` — MUST be `true` before handover submission; `photoCompared` MUST also be `true` when picker `photoUrl` is present.
- `TeacherPickupState.selectedDate`: `String` — `''` (today) or `yyyy-MM-dd`; `isReadOnlyDate` is `true` iff `selectedDate.isNotEmpty && selectedDate != todayKey`.

### `WeeklyMenu` (`lib/features/nutrition/domain/entities/nutrition_entities.dart`)
- `WeeklyMenu.status`: `String` — `'draft' | 'pending_approval' | 'published' | 'archived'`; Parent views MUST expose only `status == 'published'`.

### `TuitionInvoice` (`lib/features/tuition/domain/entities/tuition_entities.dart`)
- `TuitionInvoice.status`: `String` — `'unpaid' | 'partial' | 'paid' | 'overdue' | 'cancelled'`; `remainingAmount = max(0, totalAmount - paidAmount)` (`0` when `cancelled`).

### `AttendanceAdjustmentItem` (`lib/features/staff_timekeeping/domain/entities/timekeeping_entities.dart`)
- `AttendanceAdjustmentItem.status`: `String` — `'DRAFT' | 'PENDING' | 'APPROVED' | 'REJECTED' | 'CANCELLED'`; `submit` allowed on `DRAFT`, while `edit` and `cancel` are allowed on `DRAFT | PENDING` using optimistic concurrency `AttendanceAdjustmentItem.version`.
