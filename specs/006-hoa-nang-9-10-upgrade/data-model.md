# Phase 1 Data Model & Constrained Domain State: Kindexa (`006-hoa-nang-9-10-upgrade`)

## 1. `TeacherPickupState` (`lib/features/pickups/presentation/bloc/teacher_pickup_state.dart`)

Represents the date- and classroom-scoped teacher child-pickup workspace and mutation guard invariants (`HN9-002`, `HN9-005`).

- **`TeacherPickupState.needsVerificationReload`**: `bool` (non-null, default `false`). Set to `true` whenever a handover confirmation, direct handover, or undo handover fails with an indeterminate write outcome (`TimeoutFailure`, `NetworkFailure`, or post-write `MalformedResponseFailure`). MUST remain `true` across failed `_load` attempts and across validation rejections; reset to `false` ONLY when a scoped `getClassRoster` succeeds for the active `(classroomId, targetDate)`.
- **`TeacherPickupState.isStaleRosterDate`**: Computed `bool` constraint (`classRoster != null && classRoster!.pickupDate.isNotEmpty && classRoster!.pickupDate != todayKey`). Detects when a roster loaded under default "today" (`selectedDate == ''`) has crossed `00:00` in `Asia/Ho_Chi_Minh` (`SchoolTime.todayKey()`).
- **`TeacherPickupState.canMutate`**: Computed `bool` invariant requiring ALL of: `classroomId != null && classroomId!.isNotEmpty`, `classRoster != null`, `status.hasContent && status != LoadStatus.loading`, `actionStatus != SubmitStatus.submitting`, `!needsVerificationReload`, and `!isReadOnlyDate(todayKey)` (where `isReadOnlyDate` is `true` if `(selectedDate.isNotEmpty && selectedDate != todayKey) || isStaleRosterDate(todayKey)`).

## 2. `PickupClassRoster` & `PickupRosterItem` (`lib/features/pickups/domain/entities/pickup_entities.dart`)

Represents a server-returned classroom pickup roster validated against the requested scope (`HN9-006`).

- **`PickupClassRoster.classroomId`**: `String` (required, non-empty trimmed ID). MUST strictly equal the requested `targetClassId` in `PickupRepositoryImpl.getClassRoster`; missing `classroom._id` or mismatch raises `MalformedResponseFailure`.
- **`PickupClassRoster.pickupDate`**: `String` (required canonical `yyyy-MM-dd` date key). MUST strictly equal the requested `pickupDate`; missing, unparseable, or mismatched date raises `MalformedResponseFailure`.
- **`PickupClassRoster.items`**: `List<PickupRosterItem>` (required JSON `List` under key `'roster'`). Every item MUST have a non-empty `PickupRosterItem.studentId` unique within `items` (0 silent empty-ID filtering, 0 duplicate student IDs).
- **`PickupRosterItem.scheduledPickup` / `PickupRosterItem.confirmedPickup`**: Nullable `PickupRecord`. When the raw JSON field is non-null, it MUST be a JSON object (`Map<String, Object?>`) with non-empty `id` and `studentId == PickupRosterItem.studentId` (and matching `pickupDate` / `classroomId` whenever present on the sub-object).

## 3. `TeacherStudentFormState` & `ReconcileCandidate` (`lib/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart`)

Tracks draft creation/editing of classroom students and real server reconciliation after write timeouts (`HN9-003`).

- **`TeacherStudentFormState.hasUnknownWrite`**: Computed `bool` (`submitStatus == SubmitStatus.failure && (submitFailure is TimeoutFailure || submitFailure is NetworkFailure || submitFailure is MalformedResponseFailure)` or `reconcileCandidates.isNotEmpty`). While `true` (or while `isReconciling == true`), `_onSubmitted`, `_onBackToEdit`, `_onCreatePreview`, `_onEditPreview`, and all form inputs/Back/Save controls MUST remain locked.
- **`TeacherStudentFormState.isReconciling`**: `bool` (non-null, default `false`). `true` while `TeacherStudentFormReconcileRequested` queries `GetStudentDetail` (edit mode) or `GetClassStudents` + `GetStudentDetail` (create mode).
- **`TeacherStudentFormState.reconcileCandidates`**: `List<StudentSummary>` (immutable, default `const []`). Populated in create mode when `GetClassStudents` finds `>= 1` classroom students matching normalized `fullName + birthDate + gender` without a deterministic manual `studentCode` match, requiring explicit teacher confirmation rather than assuming `fullName + birthDate` is unique.

## 4. `AllergyItem` & `AllergySafetyParser` (`lib/core/network/allergy_safety_parser.dart` & `lib/features/students/domain/entities/student.dart`)

Canonical fail-closed representation of child allergy, medical, and dietary alert fields (`HN9-004`).

- **`AllergyItem.allergen`**: `String` (required, strict JSON `String`, trimmed length `>= 1`). Non-String values (`num`, `bool`, `List`, `Map`) or blank strings MUST throw `AppException(MalformedResponseFailure)`.
- **`AllergyItem.severity`**: `String` (enum-constrained to `'mild' | 'moderate' | 'severe'`, default `'moderate'` ONLY when raw field is `null` or empty `''`). Non-String raw values or unrecognized non-empty strings (e.g., `'unknown_level'`, `'critical'`, `999`) MUST throw `AppException(MalformedResponseFailure)`—never silently downgrading to `'moderate'`.
- **`DietaryStudentIdentifiable.studentId`**: `String` (required, trimmed length `>= 1` on `ClassroomStudentSummary`, `TeacherHomeAllergyAlert`, `DietaryAlertStudent`, `KitchenAllergyStudent`, and `PrincipalAllergyStudent`). Missing or empty `studentId` MUST throw `AppException(MalformedResponseFailure)`.

## 5. `StudentDetailState` (`lib/features/classrooms/presentation/bloc/student_detail_bloc.dart`)

Guards post-mutation student identity and unverified health writes (`HN9-007`).

- **`StudentDetailState.studentId`**: `String` (required active student scope). Every repository mutation (`updateStudentByTeacher`, `upsertGrowthRecord`, `deleteGrowthRecord`, `addVaccination`, `deleteVaccination`) and every `StudentDetailBloc` state update MUST verify `returnedDetail.summary.id == studentId`.
- **`StudentDetailState.hasUnknownMutation`**: `bool` (non-null, default `false`). Set to `true` when a health/growth/vaccination mutation fails with `TimeoutFailure`, `NetworkFailure`, or post-write `MalformedResponseFailure` / mismatched `studentId`. Blocks all new health mutations (`_onHealthMutation`) and persists across sheet open/close and failed refreshes until a valid `GetStudentDetail(studentId)` succeeds.

## 6. `PrincipalApprovalsState` (`lib/features/principal_ops/presentation/bloc/principal_approvals_state.dart` / `principal_approvals_event_state.dart`)

Module- and role-scoped approval segments for Principal and Vice-Principal (`HN9-010`).

- **`PrincipalApprovalsState.enabledModules`**: `Set<String>` (immutable normalized module keys; empty only when `moduleGateConfigured == true` and tenant has 0 modules).
- **`PrincipalApprovalsState.moduleGateConfigured`**: `bool` (non-null, default `false` for backward-compatible unconfigured/test contexts).
- **`PrincipalApprovalsState.allowedPrincipalSegments`**: Computed `List<PrincipalApprovalSegment>` filtered by `enabledModules` (`finance` requires `finance` or `hr`; `hr` requires `hr` or `timekeeping`; `kitchen` requires `nutrition` or `procurement`).
- **`PrincipalApprovalsState.allowedVpSegments`**: Computed `List<VpApprovalSegment>` filtered by `enabledModules` (`menus` requires `nutrition`; `leaves` requires `hr` or `attendance`; `parents` requires `feedback` or `pickups`).
- **`PrincipalApprovalsState.hasNoEnabledSegments`**: Computed `bool` (`isVicePrincipal ? allowedVpSegments.isEmpty : allowedPrincipalSegments.isEmpty`), driving the dedicated module-unavailable state without firing forbidden API requests.

## 7. `AppConfig` (`lib/app/config/app_config.dart`) & `SanitizedFaultRecord` (`lib/core/diagnostics/redacted_error_reporter.dart`)

Runtime distribution policy, feature safety gates, and zero-PII release diagnostics (`HN9-012`..`HN9-014`, `HN9-019`).

- **`AppConfig.enableChat`**: `bool` (`--dart-define=CHAT_ENABLED`, default `true`). When `false`, hides chat tabs/buttons and blocks `/parent/chat*` and `/teacher/chat*` routes in `RoleNavRegistry` and `RouteGuard`.
- **`AppConfig.privacyPolicyUrl` / `termsUrl` / `supportUrl` / `accountDeletionUrl`**: Nullable `String` validated as public `https://` FQDN (rejecting empty, `http://`, IP literals, `localhost`, `.local`, `.invalid`, `example.*`). When `isReleaseMode && channel == AppDistributionChannel.store && enforceStoreUrls`, `privacyPolicyUrl`, `termsUrl`, `supportUrl`, and (when `requireAccountDeletionUrl == true`, the default aligned with `verify_version_provenance.py`) `accountDeletionUrl` MUST be non-null or `AppConfigException` is thrown fail-closed.
- **`SanitizedFaultRecord.code` & `SanitizedFaultRecord.routePattern`**: Sanitized diagnostic strings stored in a bounded RAM ring buffer (`RedactedErrorReporter.maxEntries = 20`, wiped on logout/session expiry, `0` disk writes, `100%` `RedactedLogger.redact` applied) so `SafeDiagnosticsSheet` displays the latest session fault even in `kReleaseMode`.
