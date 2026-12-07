import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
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

    on<ClassroomCreated>(
      (e, emit) => _runMutation(
        () => _repository.createClassroom(
          name: e.name,
          ageGroup: e.ageGroup,
          maxSize: e.maxSize,
          schoolYear: e.schoolYear,
          fullName: e.fullName,
          campus: e.campus,
        ),
        emit,
      ),
      transformer: sequential(),
    );
    on<HomeroomTeacherAssigned>(
      (e, emit) => _runMutation(
        () => _repository.assignHomeroomTeacher(classroomId: e.classroomId, teacherId: e.teacherId),
        emit,
      ),
      transformer: sequential(),
    );
    on<StudentStatusChanged>(
      (e, emit) => _runMutation(
        () => _repository.changeStudentStatus(studentId: e.studentId, status: e.status, reason: e.reason),
        emit,
      ),
      transformer: sequential(),
    );
    on<StudentTransferred>(
      (e, emit) => _runMutation(
        () => _repository.transferStudent(
          studentId: e.studentId,
          toClassroomId: e.toClassroomId,
          reason: e.reason,
          idempotencyKey: e.idempotencyKey,
        ),
        emit,
      ),
      transformer: sequential(),
    );
    on<OpsStudentLeaveReviewed>(
      (e, emit) => _runMutation(
        () => _repository.reviewStudentLeave(id: e.id, decision: e.decision, reviewNote: e.reviewNote),
        emit,
      ),
      transformer: sequential(),
    );
    on<OpsFeedbackResponded>(
      (e, emit) =>
          _runMutation(() => _repository.respondParentFeedback(id: e.id, response: e.response, status: e.status), emit),
      transformer: sequential(),
    );
    on<OpsProfileChangeReviewed>(
      (e, emit) => _runMutation(
        () => _repository.reviewProfileChangeRequest(id: e.id, decision: e.decision, reviewNote: e.reviewNote),
        emit,
      ),
      transformer: sequential(),
    );
    on<SecurityIncidentAcknowledged>(
      (e, emit) => _runMutation(() => _repository.acknowledgeIncident(e.id), emit),
      transformer: sequential(),
    );
    on<SecurityIncidentClosed>(
      (e, emit) => _runMutation(() => _repository.closeIncident(id: e.id, resolutionNote: e.resolutionNote), emit),
      transformer: sequential(),
    );
    on<OpsEmergencyResolved>(
      (e, emit) =>
          _runMutation(() => _repository.resolveEmergencyMode(id: e.id, resolutionNote: e.resolutionNote), emit),
      transformer: sequential(),
    );
  }

  final PrincipalOpsRepository _repository;
  int _loadGen = 0;
  Cancellation? _loadCancel;
  Cancellation? _filterCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _filterCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(OperationsStarted event, Emitter<PrincipalOperationsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true, clearPartialFailure: true));
    await _loadActive(emit);
  }

  Future<void> _onRefreshed(OperationsRefreshed event, Emitter<PrincipalOperationsState> emit) async {
    emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true, clearPartialFailure: true));
    await _loadActive(emit);
  }

  Future<void> _onSegmentChanged(OperationsSegmentChanged event, Emitter<PrincipalOperationsState> emit) async {
    emit(
      state.copyWith(segment: event.segment, status: LoadStatus.loading, clearFailure: true, clearPartialFailure: true),
    );
    await _loadActive(emit);
  }

  Future<void> _onFilterChanged(OperationsStudentFilterChanged event, Emitter<PrincipalOperationsState> emit) async {
    final nextClass = event.clearClassroom ? null : (event.classroomId ?? state.selectedClassroomId);
    final classroomChanged = nextClass != state.selectedClassroomId;
    _loadCancel?.cancel();
    _loadGen++;
    emit(
      state.copyWith(
        selectedClassroomId: event.classroomId,
        clearSelectedClassroom: event.clearClassroom,
        searchQuery: event.search ?? state.searchQuery,
        students: classroomChanged ? const [] : state.students,
      ),
    );
    _filterCancel?.cancel();
    final c = _filterCancel = Cancellation();
    final expectedClass = state.selectedClassroomId;
    final expectedSearch = state.searchQuery;
    final res = await _repository.getStudents(
      classroomId: expectedClass,
      search: expectedSearch.trim().isEmpty ? null : expectedSearch.trim(),
      cancellation: c,
    );
    if (emit.isDone ||
        c.isCancelled ||
        state.segment != PrincipalOpsSegment.classes ||
        state.selectedClassroomId != expectedClass ||
        state.searchQuery != expectedSearch) {
      return;
    }
    switch (res) {
      case Success(:final value):
        emit(state.copyWith(students: value, lastUpdated: DateTime.now()));
      case Err(:final failure):
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }

  Future<void> _loadActive(Emitter<PrincipalOperationsState> emit) async {
    _loadCancel?.cancel();
    _filterCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final gen = ++_loadGen;
    switch (state.segment) {
      case PrincipalOpsSegment.classes:
        await _loadClassesAndStudents(emit, c: c, gen: gen);
      case PrincipalOpsSegment.parents:
        await _loadParentsAndProfiles(emit, c: c, gen: gen);
      case PrincipalOpsSegment.security:
        await _loadSecurity(emit, c: c, gen: gen);
    }
  }

  Future<void> _loadClassesAndStudents(
    Emitter<PrincipalOperationsState> emit, {
    required Cancellation c,
    required int gen,
  }) async {
    final (classRes, studentRes, candidateRes) = await (
      _repository.getClassrooms(cancellation: c),
      _repository.getStudents(
        classroomId: state.selectedClassroomId,
        search: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
        cancellation: c,
      ),
      _repository.getTeacherCandidates(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen || state.segment != PrincipalOpsSegment.classes) return;
    final failures = [
      classRes.failureOrNull,
      studentRes.failureOrNull,
      candidateRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!classRes.isSuccess && !studentRes.isSuccess) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: classRes.failureOrNull ?? studentRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }
    final partial = failures.firstOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        classrooms: classRes.valueOrNull ?? state.classrooms,
        students: studentRes.valueOrNull ?? state.students,
        teacherCandidates: candidateRes.valueOrNull ?? state.teacherCandidates,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadParentsAndProfiles(
    Emitter<PrincipalOperationsState> emit, {
    required Cancellation c,
    required int gen,
  }) async {
    final (leaveRes, fbRes, profRes) = await (
      _repository.getStudentLeaveRequests(cancellation: c),
      _repository.getParentFeedback(cancellation: c),
      _repository.getProfileChangeRequests(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen || state.segment != PrincipalOpsSegment.parents) return;
    final failures = [
      leaveRes.failureOrNull,
      fbRes.failureOrNull,
      profRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!leaveRes.isSuccess && !fbRes.isSuccess && !profRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failures.firstOrNull, clearPartialFailure: true));
      return;
    }
    final partial = failures.firstOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        studentLeaves: leaveRes.valueOrNull ?? state.studentLeaves,
        parentFeedbacks: fbRes.valueOrNull ?? state.parentFeedbacks,
        profileChanges: profRes.valueOrNull ?? state.profileChanges,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadSecurity(
    Emitter<PrincipalOperationsState> emit, {
    required Cancellation c,
    required int gen,
  }) async {
    final (dashRes, incRes, emerRes) = await (
      _repository.getGuardDashboard(cancellation: c),
      _repository.getSecurityIncidents(cancellation: c),
      _repository.getActiveEmergencyMode(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen || state.segment != PrincipalOpsSegment.security) return;
    final failures = [
      dashRes.failureOrNull,
      incRes.failureOrNull,
      emerRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!dashRes.isSuccess && !incRes.isSuccess) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: dashRes.failureOrNull ?? incRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }
    final partial = failures.firstOrNull;
    final emergency = emerRes.valueOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        guardDashboard: dashRes.valueOrNull ?? state.guardDashboard,
        incidents: incRes.valueOrNull ?? state.incidents,
        activeEmergency: emergency,
        clearEmergency: emerRes.isSuccess && emergency == null,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _runMutation(Future<Result<String>> Function() action, Emitter<PrincipalOperationsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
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
}
