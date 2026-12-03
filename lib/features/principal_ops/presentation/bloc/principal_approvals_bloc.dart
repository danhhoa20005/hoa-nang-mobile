import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import 'principal_approvals_event_state.dart';

export 'principal_approvals_event_state.dart';

/// BLoC Trung tâm Phê duyệt hợp nhất cho Hiệu trưởng & Phó Hiệu trưởng.
///
/// SECURITY: Không dùng cập nhật lạc quan — luôn chờ server xác nhận,
/// xử lý 403/409 trung thực và tải lại hàng đợi sau mọi thao tác duyệt/từ chối.
class PrincipalApprovalsBloc extends Bloc<PrincipalApprovalsEvent, PrincipalApprovalsState> {
  PrincipalApprovalsBloc(this._repo) : super(const PrincipalApprovalsState()) {
    on<ApprovalsStarted>(_onStarted, transformer: restartable());
    on<ApprovalsRefreshed>(_onRefreshed, transformer: restartable());
    on<ApprovalsMonthChanged>(_onMonthChanged, transformer: restartable());
    on<PrincipalSegmentChanged>(_onPrincipalSeg, transformer: restartable());
    on<VicePrincipalSegmentChanged>(_onVpSeg, transformer: restartable());
    on<PayrollConfirmed>(
      (e, emit) => _run(() => _repo.confirmPayroll(e.id), emit, principalOnly: true),
      transformer: sequential(),
    );
    on<PayrollReopened>(
      (e, emit) => _run(() => _repo.reopenPayroll(id: e.id, reason: e.reason), emit, principalOnly: true),
      transformer: sequential(),
    );
    on<OperatingExpenseReviewed>(
      (e, emit) => _run(
        () => _repo.reviewOperatingExpense(id: e.id, decision: e.decision, reviewNote: e.reviewNote),
        emit,
        principalOnly: true,
      ),
      transformer: sequential(),
    );
    on<RefundRequestReviewed>(
      (e, emit) => _run(
        () => _repo.reviewRefundRequest(id: e.id, decision: e.decision, reviewNote: e.reviewNote),
        emit,
        principalOnly: true,
      ),
      transformer: sequential(),
    );
    on<AccountingPeriodToggled>(_onTogglePeriod, transformer: sequential());
    on<StaffLeaveReviewed>(
      (e, emit) =>
          _run(() => _repo.reviewStaffLeave(id: e.id, approved: e.approved, rejectionReason: e.rejectionReason), emit),
      transformer: sequential(),
    );
    on<TimekeepingCorrectionReviewed>(
      (e, emit) => _run(
        () => e.approved
            ? _repo.approveTimekeepingCorrection(id: e.id, version: e.version, reviewNote: e.reviewNote)
            : _repo.rejectTimekeepingCorrection(id: e.id, version: e.version, reviewNote: e.reviewNote),
        emit,
      ),
      transformer: sequential(),
    );
    on<MenuReviewed>(
      (e, emit) => _run(
        () => e.approved
            ? _repo.approveMenu(id: e.id, note: e.noteOrReason)
            : _repo.returnMenu(id: e.id, reason: e.noteOrReason),
        emit,
      ),
      transformer: sequential(),
    );
    on<KitchenRequestReviewed>(
      (e, emit) => _run(() => _repo.reviewKitchenRequest(id: e.id, status: e.status, approvalNotes: e.notes), emit),
      transformer: sequential(),
    );
    on<ProcurementRequestReviewed>(
      (e, emit) => _run(
        () => _repo.reviewProcurementRequest(id: e.id, status: e.status, rejectionReason: e.rejectionReason),
        emit,
        principalOnly: true,
      ),
      transformer: sequential(),
    );
    on<VpStudentLeaveReviewed>(
      (e, emit) => _run(() => _repo.reviewStudentLeave(id: e.id, decision: e.decision, reviewNote: e.reviewNote), emit),
      transformer: sequential(),
    );
    on<VpFeedbackResponded>(
      (e, emit) => _run(() => _repo.respondParentFeedback(id: e.id, response: e.response, status: e.status), emit),
      transformer: sequential(),
    );
    on<VpProfileChangeReviewed>(
      (e, emit) =>
          _run(() => _repo.reviewProfileChangeRequest(id: e.id, decision: e.decision, reviewNote: e.reviewNote), emit),
      transformer: sequential(),
    );
  }

  final PrincipalOpsRepository _repo;

  PrincipalApprovalsState _loadingState({
    LoadStatus status = LoadStatus.loading,
    bool? isVicePrincipal,
    String? month,
    PrincipalApprovalSegment? principalSegment,
    VicePrincipalApprovalSegment? vpSegment,
  }) => state.copyWith(
    status: status,
    isVicePrincipal: isVicePrincipal,
    month: month,
    principalSegment: principalSegment,
    vpSegment: vpSegment,
    clearFailure: true,
    clearSubmitFailure: true,
    clearWriteRecoveryFailure: true,
  );

  Future<void> _onStarted(ApprovalsStarted e, Emitter<PrincipalApprovalsState> emit) async {
    final month = e.month ?? (state.month.isNotEmpty ? state.month : _currentMonth());
    emit(_loadingState(isVicePrincipal: e.isVicePrincipal, month: month));
    await _loadActive(emit);
  }

  Future<void> _onRefreshed(ApprovalsRefreshed e, Emitter<PrincipalApprovalsState> emit) async {
    emit(_loadingState(status: LoadStatus.refreshing));
    await _loadActive(emit);
  }

  Future<void> _onMonthChanged(ApprovalsMonthChanged e, Emitter<PrincipalApprovalsState> emit) async {
    emit(_loadingState(month: e.month));
    await _loadActive(emit);
  }

  Future<void> _onPrincipalSeg(PrincipalSegmentChanged e, Emitter<PrincipalApprovalsState> emit) async {
    emit(_loadingState(principalSegment: e.segment));
    await _loadActive(emit);
  }

  Future<void> _onVpSeg(VicePrincipalSegmentChanged e, Emitter<PrincipalApprovalsState> emit) async {
    emit(_loadingState(vpSegment: e.segment));
    await _loadActive(emit);
  }

  Future<void> _onTogglePeriod(AccountingPeriodToggled e, Emitter<PrincipalApprovalsState> emit) {
    final m = state.month.isNotEmpty ? state.month : _currentMonth();
    return _run(
      () => e.close
          ? _repo.closeAccountingPeriod(month: m, reason: e.reason)
          : _repo.reopenAccountingPeriod(month: m, reason: e.reason),
      emit,
      principalOnly: true,
    );
  }

  Future<void> _loadActive(Emitter<PrincipalApprovalsState> emit) async {
    if (state.isVicePrincipal) {
      await _loadVp(emit);
      return;
    }
    switch (state.principalSegment) {
      case PrincipalApprovalSegment.finance:
        final m = state.month.isNotEmpty ? state.month : _currentMonth();
        final p = m.split('-');
        final res = await Future.wait<Object?>([
          _repo.getPayrolls(
            month: int.tryParse(p.last) ?? SchoolTime.now().month,
            year: int.tryParse(p.first) ?? SchoolTime.now().year,
          ),
          _repo.getOperatingExpenseRequests(),
          _repo.getRefundRequests(),
          _repo.getAccountingPeriod(m),
        ]);
        final r0 = res[0]! as Result<List<PayrollApprovalItem>>;
        final r1 = res[1]! as Result<List<OperatingExpenseApprovalItem>>;
        final r2 = res[2]! as Result<List<RefundApprovalItem>>;
        final r3 = res[3]! as Result<AccountingPeriodInfo>;
        if (!r0.isSuccess && !r1.isSuccess && !r2.isSuccess && !r3.isSuccess) {
          emit(state.copyWith(status: LoadStatus.failure, failure: r0.failureOrNull ?? r1.failureOrNull));
          return;
        }
        emit(
          state.copyWith(
            status: LoadStatus.success,
            payrolls: r0.valueOrNull ?? state.payrolls,
            operatingExpenses: r1.valueOrNull ?? state.operatingExpenses,
            refunds: r2.valueOrNull ?? state.refunds,
            accountingPeriod: r3.valueOrNull ?? state.accountingPeriod,
            clearFailure: true,
            lastUpdated: DateTime.now(),
          ),
        );
      case PrincipalApprovalSegment.hr:
        final res = await Future.wait<Object?>([
          _repo.getStaffLeaveRequests(),
          _repo.getPendingTimekeepingCorrections(),
        ]);
        final r0 = res[0]! as Result<List<StaffLeaveApprovalItem>>;
        final r1 = res[1]! as Result<List<TimekeepingCorrectionItem>>;
        if (!r0.isSuccess && !r1.isSuccess) {
          emit(state.copyWith(status: LoadStatus.failure, failure: r0.failureOrNull ?? r1.failureOrNull));
          return;
        }
        emit(
          state.copyWith(
            status: LoadStatus.success,
            staffLeaves: r0.valueOrNull ?? state.staffLeaves,
            timekeepingCorrections: r1.valueOrNull ?? state.timekeepingCorrections,
            clearFailure: true,
            lastUpdated: DateTime.now(),
          ),
        );
      case PrincipalApprovalSegment.kitchen:
        final res = await Future.wait<Object?>([
          _repo.getPendingMenus(),
          _repo.getKitchenRequests(),
          _repo.getProcurementRequests(),
        ]);
        final r0 = res[0]! as Result<List<WeeklyMenuApprovalItem>>;
        final r1 = res[1]! as Result<List<KitchenRequestApprovalItem>>;
        final r2 = res[2]! as Result<List<ProcurementRequestApprovalItem>>;
        if (!r0.isSuccess && !r1.isSuccess && !r2.isSuccess) {
          emit(state.copyWith(status: LoadStatus.failure, failure: r0.failureOrNull ?? r1.failureOrNull));
          return;
        }
        emit(
          state.copyWith(
            status: LoadStatus.success,
            menus: r0.valueOrNull ?? state.menus,
            kitchenRequests: r1.valueOrNull ?? state.kitchenRequests,
            procurementRequests: r2.valueOrNull ?? state.procurementRequests,
            clearFailure: true,
            lastUpdated: DateTime.now(),
          ),
        );
    }
  }

  Future<void> _loadVp(Emitter<PrincipalApprovalsState> emit) async {
    switch (state.vpSegment) {
      case VicePrincipalApprovalSegment.menus:
        final r = await _repo.getPendingMenus();
        r.fold(
          (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
          (v) => emit(
            state.copyWith(status: LoadStatus.success, menus: v, clearFailure: true, lastUpdated: DateTime.now()),
          ),
        );
      case VicePrincipalApprovalSegment.leaves:
        final res = await Future.wait<Object?>([
          _repo.getStaffLeaveRequests(),
          _repo.getStudentLeaveRequests(status: 'pending'),
        ]);
        final r0 = res[0]! as Result<List<StaffLeaveApprovalItem>>;
        final r1 = res[1]! as Result<List<StudentLeaveItem>>;
        if (!r0.isSuccess && !r1.isSuccess) {
          emit(state.copyWith(status: LoadStatus.failure, failure: r0.failureOrNull ?? r1.failureOrNull));
          return;
        }
        emit(
          state.copyWith(
            status: LoadStatus.success,
            staffLeaves: r0.valueOrNull ?? state.staffLeaves,
            studentLeaves: r1.valueOrNull ?? state.studentLeaves,
            clearFailure: true,
            lastUpdated: DateTime.now(),
          ),
        );
      case VicePrincipalApprovalSegment.parents:
        final res = await Future.wait<Object?>([
          _repo.getParentFeedback(status: 'pending'),
          _repo.getProfileChangeRequests(status: 'pending'),
        ]);
        final r0 = res[0]! as Result<List<ParentFeedbackItem>>;
        final r1 = res[1]! as Result<List<ProfileChangeRequestItem>>;
        if (!r0.isSuccess && !r1.isSuccess) {
          emit(state.copyWith(status: LoadStatus.failure, failure: r0.failureOrNull ?? r1.failureOrNull));
          return;
        }
        emit(
          state.copyWith(
            status: LoadStatus.success,
            parentFeedbacks: r0.valueOrNull ?? state.parentFeedbacks,
            profileChanges: r1.valueOrNull ?? state.profileChanges,
            clearFailure: true,
            lastUpdated: DateTime.now(),
          ),
        );
    }
  }

  Future<void> _run(
    Future<Result<String>> Function() action,
    Emitter<PrincipalApprovalsState> emit, {
    bool principalOnly = false,
  }) async {
    if (principalOnly && state.isVicePrincipal) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ForbiddenFailure(message: 'Phó Hiệu trưởng không có quyền phê duyệt tài chính/lương.'),
          actionTick: state.actionTick + 1,
        ),
      );
      return;
    }
    emit(
      state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearWriteRecoveryFailure: true),
    );
    final res = await action();
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: value, actionTick: state.actionTick + 1),
        );
        await _loadActive(emit);
      case Err(:final failure):
        final isRecovery = failure is TimeoutFailure || failure is NetworkFailure || failure is ConflictFailure;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.failure,
            submitFailure: failure,
            writeRecoveryFailure: isRecovery ? failure : null,
            clearWriteRecoveryFailure: !isRecovery,
            actionTick: state.actionTick + 1,
          ),
        );
        if (failure is ForbiddenFailure || failure is ConflictFailure) {
          await _loadActive(emit);
        }
    }
  }

  static String _currentMonth() {
    final now = SchoolTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }
}
