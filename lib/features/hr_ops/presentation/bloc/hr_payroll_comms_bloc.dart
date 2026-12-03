import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_payroll_comms_event.dart';
import 'hr_payroll_comms_state.dart';

export 'hr_payroll_comms_event.dart';
export 'hr_payroll_comms_state.dart';

/// BLoC điều phối bảng lương nháp, bảng công, thông báo nội bộ & kiểm toán HR (Tab 4 HR).
class HrPayrollCommsBloc extends Bloc<HrPayrollCommsEvent, HrPayrollCommsState> {
  HrPayrollCommsBloc(this._repo, {HrPayrollMonth? initialMonth})
    : super(HrPayrollCommsState(month: initialMonth ?? HrPayrollMonth.fromDate(SchoolTime.now()))) {
    on<HrPayrollCommsStarted>(_onStarted, transformer: restartable());
    on<HrPayrollCommsRefreshed>(_onRefreshed, transformer: restartable());
    on<HrPayrollCommsSegmentChanged>((e, emit) => emit(state.copyWith(segment: e.segment)));
    on<HrPayrollMonthChanged>(_onMonthChanged, transformer: restartable());
    on<HrPayrollSalaryRevealToggled>((_, emit) => emit(state.copyWith(salaryRevealed: !state.salaryRevealed)));
    on<HrPayrollSalaryRevealHidden>((_, emit) => emit(state.copyWith(salaryRevealed: false)));
    on<HrDraftPayrollGenerated>(_onGeneratePayroll, transformer: droppable());
    on<HrMonthlyTimesheetPublished>(_onPublishTimesheet, transformer: sequential());
    on<HrInternalAnnouncementSent>(_onSendAnnouncement, transformer: droppable());
    on<HrAuditCategoryChanged>(_onAuditCategoryChanged, transformer: restartable());
    on<HrAuditLoadMoreRequested>(_onAuditLoadMore, transformer: droppable());
    on<HrPayrollCommsFeedbackCleared>(
      (_, emit) =>
          emit(state.copyWith(submitStatus: SubmitStatus.idle, clearActionFailure: true, clearActionMessage: true)),
    );
  }

  final HrOpsRepository _repo;

  Future<void> _onStarted(HrPayrollCommsStarted e, Emitter<HrPayrollCommsState> emit) =>
      _loadAll(emit, month: e.month ?? state.month, refreshing: false);

  Future<void> _onRefreshed(HrPayrollCommsRefreshed e, Emitter<HrPayrollCommsState> emit) =>
      _loadAll(emit, month: state.month, refreshing: true);

  Future<void> _onMonthChanged(HrPayrollMonthChanged e, Emitter<HrPayrollCommsState> emit) async {
    emit(state.copyWith(month: e.month, status: LoadStatus.refreshing, clearFailure: true));
    final payrollRes = await _repo.getPayroll(month: e.month.month, year: e.month.year);
    if (emit.isDone) return;
    payrollRes.fold(
      (f) => emit(state.copyWith(status: LoadStatus.success, actionFailure: f)),
      (report) => emit(state.copyWith(status: LoadStatus.success, payrollReport: report, lastUpdated: DateTime.now())),
    );
  }

  Future<void> _loadAll(
    Emitter<HrPayrollCommsState> emit, {
    required HrPayrollMonth month,
    required bool refreshing,
  }) async {
    emit(
      state.copyWith(month: month, status: refreshing ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true),
    );
    final (payrollRes, internalRes, optionsRes, auditRes) = await (
      _repo.getPayroll(month: month.month, year: month.year),
      _repo.getInternalOverview(),
      _repo.getAuditOptions(),
      _repo.getAuditLogs(category: state.selectedAuditCategory, page: 1),
    ).wait;
    if (emit.isDone) return;

    if (payrollRes is Err<HrPayrollReport> && internalRes is Err<HrInternalOverview> && auditRes is Err<HrAuditPage>) {
      emit(state.copyWith(status: LoadStatus.failure, failure: payrollRes.failure));
      return;
    }

    final page = auditRes.valueOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        payrollReport: payrollRes.valueOrNull ?? state.payrollReport,
        internalOverview: internalRes.valueOrNull ?? state.internalOverview,
        auditOptions: optionsRes.valueOrNull ?? state.auditOptions,
        auditPage: page ?? state.auditPage,
        auditRows: page?.rows ?? state.auditRows,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _onGeneratePayroll(HrDraftPayrollGenerated e, Emitter<HrPayrollCommsState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.generateDraftPayroll(month: state.month.month, year: state.month.year);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      gen,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: gen.message));
      final reloaded = await _repo.getPayroll(month: state.month.month, year: state.month.year);
      if (emit.isDone) return;
      reloaded.fold(
        (f) => emit(state.copyWith(actionFailure: f)),
        (report) => emit(state.copyWith(payrollReport: report, lastUpdated: DateTime.now())),
      );
    });
  }

  Future<void> _onPublishTimesheet(HrMonthlyTimesheetPublished e, Emitter<HrPayrollCommsState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.publishMonthlyTimesheet(employeeId: e.employeeId, period: e.period);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      msg,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: msg));
      final reloaded = await _repo.getInternalOverview();
      if (emit.isDone) return;
      reloaded.fold(
        (f) => emit(state.copyWith(actionFailure: f)),
        (ov) => emit(state.copyWith(internalOverview: ov, lastUpdated: DateTime.now())),
      );
    });
  }

  Future<void> _onSendAnnouncement(HrInternalAnnouncementSent e, Emitter<HrPayrollCommsState> emit) async {
    if (!HrAnnouncementGuard.isAllowedForHr(category: e.input.category, priority: e.input.priority)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          actionFailure: const ForbiddenFailure(
            message: 'HR không có quyền gửi thông báo Chỉ đạo hoặc mức Quan trọng/Khẩn cấp.',
          ),
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.sendInternalAnnouncement(e.input);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      msg,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: msg));
      final reloaded = await _repo.getInternalOverview();
      if (emit.isDone) return;
      reloaded.fold(
        (f) => emit(state.copyWith(actionFailure: f)),
        (ov) => emit(state.copyWith(internalOverview: ov, lastUpdated: DateTime.now())),
      );
    });
  }

  Future<void> _onAuditCategoryChanged(HrAuditCategoryChanged e, Emitter<HrPayrollCommsState> emit) async {
    final clear = e.category == null || e.category!.isEmpty;
    emit(state.copyWith(selectedAuditCategory: e.category, clearAuditCategory: clear, loadingMoreAudit: true));
    final res = await _repo.getAuditLogs(category: clear ? null : e.category, page: 1);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(loadingMoreAudit: false, actionFailure: f)),
      (page) => emit(state.copyWith(loadingMoreAudit: false, auditPage: page, auditRows: page.rows)),
    );
  }

  Future<void> _onAuditLoadMore(HrAuditLoadMoreRequested e, Emitter<HrPayrollCommsState> emit) async {
    if (!state.hasMoreAudit || state.loadingMoreAudit) return;
    final nextPage = (state.auditPage?.page ?? 1) + 1;
    emit(state.copyWith(loadingMoreAudit: true));
    final res = await _repo.getAuditLogs(category: state.selectedAuditCategory, page: nextPage);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(loadingMoreAudit: false, actionFailure: f)),
      (page) =>
          emit(state.copyWith(loadingMoreAudit: false, auditPage: page, auditRows: [...state.auditRows, ...page.rows])),
    );
  }
}
