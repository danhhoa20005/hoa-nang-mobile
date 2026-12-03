import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../../domain/repositories/guard_ops_repository.dart';

part 'guard_dashboard_event.dart';
part 'guard_dashboard_state.dart';

/// BLoC điều phối Tab 1 — **Trực cổng hôm nay** (`/guard/home`).
///
/// Tự thích ứng 2 chế độ:
/// - `supportStaffOnly == true` (`nurse`/`cleaner`/`maintenance`/`driver`): chỉ đọc trạng thái
///   khẩn cấp (`GET /guard/emergency-mode`), không gọi các API an ninh cổng không cần thiết.
/// - Bảo vệ trực cổng (`security`): tải song song chế độ khẩn cấp, tổng quan trực cổng rút gọn,
///   khách đang trong trường, sự cố đang mở, xe giao hàng hôm nay và sự kiện quét mặt Hikvision.
class GuardDashboardBloc extends Bloc<GuardDashboardEvent, GuardDashboardState> {
  GuardDashboardBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const GuardDashboardState()) {
    on<GuardDashboardLoaded>(_onLoaded, transformer: restartable());
    on<GuardDashboardRefreshed>(_onRefreshed, transformer: droppable());
    on<GuardDashboardVisitorCheckedOut>(_onCheckoutVisitor, transformer: droppable());
    on<GuardDashboardFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  final GuardOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadEpoch = 0;

  Future<void> _onLoaded(GuardDashboardLoaded event, Emitter<GuardDashboardState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        dateKey: targetDate,
        supportStaffOnly: event.supportStaffOnly,
        clearFailure: true,
      ),
    );
    await _fetchAll(emit, targetDate, supportStaffOnly: event.supportStaffOnly);
  }

  Future<void> _onRefreshed(GuardDashboardRefreshed event, Emitter<GuardDashboardState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    if (state.status.hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    }
    await _fetchAll(emit, targetDate, supportStaffOnly: state.supportStaffOnly);
  }

  Future<void> _fetchAll(Emitter<GuardDashboardState> emit, String dateKey, {required bool supportStaffOnly}) async {
    final epoch = ++_loadEpoch;
    final cancellation = Cancellation();

    if (supportStaffOnly) {
      final emergencyRes = await _repo.getEmergencyMode(cancellation: cancellation);
      if (emit.isDone || epoch != _loadEpoch) return;
      final active = emergencyRes.valueOrNull;
      emit(
        state.copyWith(
          status: LoadStatus.success,
          dateKey: dateKey,
          supportStaffOnly: true,
          activeEmergency: active != null && active.isActive ? active : null,
          clearEmergency: active == null || !active.isActive,
          lastUpdated: _clock(),
          clearFailure: true,
        ),
      );
      return;
    }

    final emergencyFuture = _repo.getEmergencyMode(cancellation: cancellation);
    final dashboardFuture = _repo.getDashboard(dateKey: dateKey, cancellation: cancellation);
    final visitorsFuture = _repo.getVisitors(dateKey: dateKey, cancellation: cancellation);
    final incidentsFuture = _repo.getIncidents(cancellation: cancellation);
    final deliveriesFuture = _repo.getDeliveries(dateKey: dateKey, cancellation: cancellation);
    final liveEventsFuture = _repo.getLiveScanEvents(limit: 10, cancellation: cancellation);

    final emergencyRes = await emergencyFuture;
    final dashboardRes = await dashboardFuture;
    final visitorsRes = await visitorsFuture;
    final incidentsRes = await incidentsFuture;
    final deliveriesRes = await deliveriesFuture;
    final liveEventsRes = await liveEventsFuture;
    if (emit.isDone || epoch != _loadEpoch) return;

    final summary = dashboardRes.valueOrNull;
    if (summary == null) {
      final failure = dashboardRes.failureOrNull ?? const UnknownFailure(message: 'Không thể tải tổng quan trực cổng');
      if (failure is CancelledFailure) return;
      emit(state.copyWith(status: state.summary == null ? LoadStatus.failure : LoadStatus.success, failure: failure));
      return;
    }

    final activeEmergency = emergencyRes.valueOrNull;
    final allVisitors = visitorsRes.valueOrNull ?? summary.visitorsInside;
    final insideVisitors = allVisitors.where((v) => v.isInside).toList(growable: false);
    final allIncidents = incidentsRes.valueOrNull ?? summary.incidents;
    final openIncidents = allIncidents.where((inc) => !inc.isClosed).toList(growable: false);
    final deliveries = deliveriesRes.valueOrNull ?? const <GuardSupplierDelivery>[];
    final liveEvents = liveEventsRes.valueOrNull ?? const <GuardLiveScanEvent>[];

    emit(
      state.copyWith(
        status: LoadStatus.success,
        dateKey: dateKey,
        supportStaffOnly: false,
        activeEmergency: activeEmergency != null && activeEmergency.isActive ? activeEmergency : null,
        clearEmergency: activeEmergency == null || !activeEmergency.isActive,
        summary: summary,
        visitorsInside: insideVisitors,
        openIncidents: openIncidents,
        todayDeliveries: deliveries,
        liveEvents: liveEvents,
        lastUpdated: _clock(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _onCheckoutVisitor(GuardDashboardVisitorCheckedOut event, Emitter<GuardDashboardState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.checkoutVisitor(event.visitorId);
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (
      visitor,
    ) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: 'Đã ghi nhận ${visitor.fullName} rời trường.',
        ),
      );
      await _fetchAll(emit, targetDate, supportStaffOnly: state.supportStaffOnly);
      if (!emit.isDone) emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}
