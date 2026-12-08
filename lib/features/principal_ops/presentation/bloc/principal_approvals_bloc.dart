import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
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
  int _loadGen = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  PrincipalApprovalsState _loadingState({
    LoadStatus status = LoadStatus.loading,
    bool? isVicePrincipal,
    String? month,
    bool clearMonthScoped = false,
    PrincipalApprovalSegment? principalSegment,
    VicePrincipalApprovalSegment? vpSegment,
  }) => state.copyWith(
    status: status,
    isVicePrincipal: isVicePrincipal,
    month: month,
    payrolls: clearMonthScoped ? const [] : null,
    clearAccountingPeriod: clearMonthScoped,
    principalSegment: principalSegment,
    vpSegment: vpSegment,
    clearFailure: true,
    clearPartialFailure: true,
    clearSubmitFailure: true,
    clearWriteRecoveryFailure: true,
  );

  Future<void> _onStarted(ApprovalsStarted e, Emitter<PrincipalApprovalsState> emit) async {
    final month = e.month ?? (state.month.isNotEmpty ? state.month : _currentMonth());
    final monthChanged = state.month.isNotEmpty && state.month != month;
    emit(_loadingState(isVicePrincipal: e.isVicePrincipal, month: month, clearMonthScoped: monthChanged));
    await _loadActive(emit);
  }

  Future<void> _onRefreshed(ApprovalsRefreshed e, Emitter<PrincipalApprovalsState> emit) async {
    final prevRecovery = state.writeRecoveryFailure;
    emit(_loadingState(status: LoadStatus.refreshing));
    await _loadActive(emit, restoreRecoveryOnFailure: prevRecovery);
  }

  Future<void> _onMonthChanged(ApprovalsMonthChanged e, Emitter<PrincipalApprovalsState> emit) async {
    emit(_loadingState(month: e.month, clearMonthScoped: true));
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

  bool _isStale(
    Cancellation c,
    int gen, {
    required bool isVp,
    String? month,
    PrincipalApprovalSegment? principalSeg,
    VicePrincipalApprovalSegment? vpSeg,
  }) =>
      c.isCancelled ||
      gen != _loadGen ||
      state.isVicePrincipal != isVp ||
      (month != null && state.month.isNotEmpty && state.month != month) ||
      (principalSeg != null && state.principalSegment != principalSeg) ||
      (vpSeg != null && state.vpSegment != vpSeg);

  Future<void> _loadActive(Emitter<PrincipalApprovalsState> emit, {Failure? restoreRecoveryOnFailure}) async {
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final gen = ++_loadGen;
    if (state.isVicePrincipal) {
      await _loadVp(emit, c: c, gen: gen, restoreRecoveryOnFailure: restoreRecoveryOnFailure);
      return;
    }
    switch (state.principalSegment) {
      case PrincipalApprovalSegment.finance:
        final m = state.month.isNotEmpty ? state.month : _currentMonth();
        final p = m.split('-');
        final (r0, r1, r2, r3) = await (
          _repo.getPayrolls(
            month: int.tryParse(p.last) ?? SchoolTime.now().month,
            year: int.tryParse(p.first) ?? SchoolTime.now().year,
            cancellation: c,
          ),
          _repo.getOperatingExpenseRequests(cancellation: c),
          _repo.getRefundRequests(cancellation: c),
          _repo.getAccountingPeriod(m, cancellation: c),
        ).wait;
        if (emit.isDone || _isStale(c, gen, isVp: false, month: m, principalSeg: PrincipalApprovalSegment.finance)) {
          return;
        }
        _emitBatch(
          emit,
          [r0, r1, r2, r3],
          () => state.copyWith(
            payrolls: r0.valueOrNull ?? state.payrolls,
            operatingExpenses: r1.valueOrNull ?? state.operatingExpenses,
            refunds: r2.valueOrNull ?? state.refunds,
            accountingPeriod: r3.valueOrNull ?? state.accountingPeriod,
          ),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
        );
      case PrincipalApprovalSegment.hr:
        final (r0, r1) = await (
          _repo.getStaffLeaveRequests(cancellation: c),
          _repo.getPendingTimekeepingCorrections(cancellation: c),
        ).wait;
        if (emit.isDone || _isStale(c, gen, isVp: false, principalSeg: PrincipalApprovalSegment.hr)) return;
        _emitBatch(
          emit,
          [r0, r1],
          () => state.copyWith(
            staffLeaves: r0.valueOrNull ?? state.staffLeaves,
            timekeepingCorrections: r1.valueOrNull ?? state.timekeepingCorrections,
          ),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
        );
      case PrincipalApprovalSegment.kitchen:
        final (r0, r1, r2) = await (
          _repo.getPendingMenus(cancellation: c),
          _repo.getKitchenRequests(cancellation: c),
          _repo.getProcurementRequests(cancellation: c),
        ).wait;
        if (emit.isDone || _isStale(c, gen, isVp: false, principalSeg: PrincipalApprovalSegment.kitchen)) return;
        _emitBatch(
          emit,
          [r0, r1, r2],
          () => state.copyWith(
            menus: r0.valueOrNull ?? state.menus,
            kitchenRequests: r1.valueOrNull ?? state.kitchenRequests,
            procurementRequests: r2.valueOrNull ?? state.procurementRequests,
          ),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
        );
    }
  }

  Future<void> _loadVp(
    Emitter<PrincipalApprovalsState> emit, {
    required Cancellation c,
    required int gen,
    Failure? restoreRecoveryOnFailure,
  }) async {
    switch (state.vpSegment) {
      case VicePrincipalApprovalSegment.menus:
        final r = await _repo.getPendingMenus(cancellation: c);
        if (emit.isDone || _isStale(c, gen, isVp: true, vpSeg: VicePrincipalApprovalSegment.menus)) return;
        _emitBatch(
          emit,
          [r],
          () => state.copyWith(menus: r.valueOrNull ?? state.menus),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
        );
      case VicePrincipalApprovalSegment.leaves:
        final (r0, r1) = await (
          _repo.getStaffLeaveRequests(cancellation: c),
          _repo.getStudentLeaveRequests(status: 'pending', cancellation: c),
        ).wait;
        if (emit.isDone || _isStale(c, gen, isVp: true, vpSeg: VicePrincipalApprovalSegment.leaves)) return;
        _emitBatch(
          emit,
          [r0, r1],
          () => state.copyWith(
            staffLeaves: r0.valueOrNull ?? state.staffLeaves,
            studentLeaves: r1.valueOrNull ?? state.studentLeaves,
          ),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
        );
      case VicePrincipalApprovalSegment.parents:
        final (r0, r1) = await (
          _repo.getParentFeedback(status: 'pending', cancellation: c),
          _repo.getProfileChangeRequests(status: 'pending', cancellation: c),
        ).wait;
        if (emit.isDone || _isStale(c, gen, isVp: true, vpSeg: VicePrincipalApprovalSegment.parents)) return;
        _emitBatch(
          emit,
          [r0, r1],
          () => state.copyWith(
            parentFeedbacks: r0.valueOrNull ?? state.parentFeedbacks,
            profileChanges: r1.valueOrNull ?? state.profileChanges,
          ),
          restoreRecoveryOnFailure: restoreRecoveryOnFailure,
        );
    }
  }

  void _emitBatch(
    Emitter<PrincipalApprovalsState> emit,
    List<Result<Object?>> results,
    PrincipalApprovalsState Function() onSuccess, {
    Failure? restoreRecoveryOnFailure,
  }) {
    if (emit.isDone) return;
    final failures = results.map((r) => r.failureOrNull).whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;
    if (results.every((r) => !r.isSuccess)) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: failures.firstOrNull,
          writeRecoveryFailure: restoreRecoveryOnFailure,
          clearPartialFailure: true,
        ),
      );
      return;
    }
    final partial = failures.firstOrNull;
    emit(
      onSuccess().copyWith(
        status: LoadStatus.success,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _run(
    Future<Result<String>> Function() action,
    Emitter<PrincipalApprovalsState> emit, {
    bool principalOnly = false,
  }) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    if (principalOnly && state.isVicePrincipal) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: ForbiddenFailure(message: PureL10n.pPrinVpNoFinanceApproval()),
          actionTick: state.actionTick + 1,
        ),
      );
      return;
    }
    emit(
      state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearWriteRecoveryFailure: true),
    );
    final res = await action();
    if (emit.isDone) return;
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
