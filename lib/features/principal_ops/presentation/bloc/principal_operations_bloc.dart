import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import 'principal_operations_event_state.dart';

export 'principal_operations_event_state.dart';

/// BLoC Điều hành trường: Lớp & Học sinh, Phụ huynh & Hồ sơ, An ninh cổng.
class PrincipalOperationsBloc extends Bloc<PrincipalOperationsEvent, PrincipalOperationsState> {
  PrincipalOperationsBloc(this._repository) : super(const PrincipalOperationsState()) {
    on<OperationsStarted>(_onStarted, transformer: restartable());
    on<OperationsRefreshed>(_onRefreshed, transformer: restartable());
    on<OperationsSegmentChanged>(_onSegmentChanged, transformer: restartable());
    on<OperationsStudentFilterChanged>(_onFilterChanged, transformer: restartable());

    on<ClassroomCreated>(_onCreateClassroom, transformer: sequential());
    on<HomeroomTeacherAssigned>(_onAssignHomeroom, transformer: sequential());
    on<StudentStatusChanged>(_onChangeStudentStatus, transformer: sequential());
    on<StudentTransferred>(_onTransferStudent, transformer: sequential());
    on<OpsStudentLeaveReviewed>(_onReviewStudentLeave, transformer: sequential());
    on<OpsFeedbackResponded>(_onRespondFeedback, transformer: sequential());
    on<OpsProfileChangeReviewed>(_onReviewProfileChange, transformer: sequential());
    on<SecurityIncidentAcknowledged>(_onAcknowledgeIncident, transformer: sequential());
    on<SecurityIncidentClosed>(_onCloseIncident, transformer: sequential());
    on<OpsEmergencyResolved>(_onResolveEmergency, transformer: sequential());
  }

  final PrincipalOpsRepository _repository;

  Future<void> _onStarted(OperationsStarted event, Emitter<PrincipalOperationsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true));
    await _loadActive(emit);
  }

  Future<void> _onRefreshed(OperationsRefreshed event, Emitter<PrincipalOperationsState> emit) async {
    emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    await _loadActive(emit);
  }

  Future<void> _onSegmentChanged(OperationsSegmentChanged event, Emitter<PrincipalOperationsState> emit) async {
    emit(state.copyWith(segment: event.segment, status: LoadStatus.loading, clearFailure: true));
    await _loadActive(emit);
  }

  Future<void> _onFilterChanged(OperationsStudentFilterChanged event, Emitter<PrincipalOperationsState> emit) async {
    emit(
      state.copyWith(
        selectedClassroomId: event.classroomId,
        clearSelectedClassroom: event.clearClassroom,
        searchQuery: event.search ?? state.searchQuery,
      ),
    );
    final res = await _repository.getStudents(
      classroomId: state.selectedClassroomId,
      search: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
    );
    if (emit.isDone) return;
    switch (res) {
      case Success(:final value):
        emit(state.copyWith(students: value, lastUpdated: DateTime.now()));
      case Err(:final failure):
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }

  Future<void> _loadActive(Emitter<PrincipalOperationsState> emit) async {
    switch (state.segment) {
      case PrincipalOpsSegment.classes:
        await _loadClassesAndStudents(emit);
      case PrincipalOpsSegment.parents:
        await _loadParentsAndProfiles(emit);
      case PrincipalOpsSegment.security:
        await _loadSecurity(emit);
    }
  }

  Future<void> _loadClassesAndStudents(Emitter<PrincipalOperationsState> emit) async {
    final res = await Future.wait<Object?>([
      _repository.getClassrooms(),
      _repository.getStudents(
        classroomId: state.selectedClassroomId,
        search: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
      ),
      _repository.getTeacherCandidates(),
    ]);
    if (emit.isDone) return;
    final classRes = res[0]! as Result<List<PrincipalClassroom>>;
    final studentRes = res[1]! as Result<List<PrincipalStudent>>;
    final candidateRes = res[2]! as Result<List<TeacherCandidate>>;

    if (!classRes.isSuccess && !studentRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: classRes.failureOrNull ?? studentRes.failureOrNull));
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.success,
        classrooms: classRes.valueOrNull ?? state.classrooms,
        students: studentRes.valueOrNull ?? state.students,
        teacherCandidates: candidateRes.valueOrNull ?? state.teacherCandidates,
        clearFailure: true,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadParentsAndProfiles(Emitter<PrincipalOperationsState> emit) async {
    final res = await Future.wait<Object?>([
      _repository.getStudentLeaveRequests(),
      _repository.getParentFeedback(),
      _repository.getProfileChangeRequests(),
    ]);
    if (emit.isDone) return;
    final leaveRes = res[0]! as Result<List<StudentLeaveItem>>;
    final fbRes = res[1]! as Result<List<ParentFeedbackItem>>;
    final profRes = res[2]! as Result<List<ProfileChangeRequestItem>>;

    if (!leaveRes.isSuccess && !fbRes.isSuccess && !profRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: leaveRes.failureOrNull ?? fbRes.failureOrNull));
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.success,
        studentLeaves: leaveRes.valueOrNull ?? state.studentLeaves,
        parentFeedbacks: fbRes.valueOrNull ?? state.parentFeedbacks,
        profileChanges: profRes.valueOrNull ?? state.profileChanges,
        clearFailure: true,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadSecurity(Emitter<PrincipalOperationsState> emit) async {
    final res = await Future.wait<Object?>([
      _repository.getGuardDashboard(),
      _repository.getSecurityIncidents(),
      _repository.getActiveEmergencyMode(),
    ]);
    if (emit.isDone) return;
    final dashRes = res[0]! as Result<GuardLiveDashboard>;
    final incRes = res[1]! as Result<List<SecurityIncidentItem>>;
    final emerRes = res[2]! as Result<EmergencyModeInfo?>;

    if (!dashRes.isSuccess && !incRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: dashRes.failureOrNull ?? incRes.failureOrNull));
      return;
    }
    final emergency = emerRes.valueOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        guardDashboard: dashRes.valueOrNull ?? state.guardDashboard,
        incidents: incRes.valueOrNull ?? state.incidents,
        activeEmergency: emergency,
        clearEmergency: emerRes.isSuccess && emergency == null,
        clearFailure: true,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _runMutation(Future<Result<String>> Function() action, Emitter<PrincipalOperationsState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final res = await action();
    if (emit.isDone) return;
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: value, actionTick: state.actionTick + 1),
        );
        await _loadActive(emit);
      case Err(:final failure):
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }

  Future<void> _onCreateClassroom(ClassroomCreated e, Emitter<PrincipalOperationsState> emit) => _runMutation(
    () => _repository.createClassroom(
      name: e.name,
      ageGroup: e.ageGroup,
      maxSize: e.maxSize,
      schoolYear: e.schoolYear,
      fullName: e.fullName,
      campus: e.campus,
    ),
    emit,
  );

  Future<void> _onAssignHomeroom(HomeroomTeacherAssigned e, Emitter<PrincipalOperationsState> emit) =>
      _runMutation(() => _repository.assignHomeroomTeacher(classroomId: e.classroomId, teacherId: e.teacherId), emit);

  Future<void> _onChangeStudentStatus(StudentStatusChanged e, Emitter<PrincipalOperationsState> emit) => _runMutation(
    () => _repository.changeStudentStatus(studentId: e.studentId, status: e.status, reason: e.reason),
    emit,
  );

  Future<void> _onTransferStudent(StudentTransferred e, Emitter<PrincipalOperationsState> emit) => _runMutation(
    () => _repository.transferStudent(
      studentId: e.studentId,
      toClassroomId: e.toClassroomId,
      reason: e.reason,
      idempotencyKey: e.idempotencyKey,
    ),
    emit,
  );

  Future<void> _onReviewStudentLeave(OpsStudentLeaveReviewed e, Emitter<PrincipalOperationsState> emit) => _runMutation(
    () => _repository.reviewStudentLeave(id: e.id, decision: e.decision, reviewNote: e.reviewNote),
    emit,
  );

  Future<void> _onRespondFeedback(OpsFeedbackResponded e, Emitter<PrincipalOperationsState> emit) =>
      _runMutation(() => _repository.respondParentFeedback(id: e.id, response: e.response, status: e.status), emit);

  Future<void> _onReviewProfileChange(OpsProfileChangeReviewed e, Emitter<PrincipalOperationsState> emit) =>
      _runMutation(
        () => _repository.reviewProfileChangeRequest(id: e.id, decision: e.decision, reviewNote: e.reviewNote),
        emit,
      );

  Future<void> _onAcknowledgeIncident(SecurityIncidentAcknowledged e, Emitter<PrincipalOperationsState> emit) =>
      _runMutation(() => _repository.acknowledgeIncident(e.id), emit);

  Future<void> _onCloseIncident(SecurityIncidentClosed e, Emitter<PrincipalOperationsState> emit) =>
      _runMutation(() => _repository.closeIncident(id: e.id, resolutionNote: e.resolutionNote), emit);

  Future<void> _onResolveEmergency(OpsEmergencyResolved e, Emitter<PrincipalOperationsState> emit) =>
      _runMutation(() => _repository.resolveEmergencyMode(id: e.id, resolutionNote: e.resolutionNote), emit);
}
