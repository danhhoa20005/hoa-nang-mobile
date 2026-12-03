import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../domain/repositories/hr_drilldown_repository.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_audit_detail_event.dart';
import 'hr_audit_detail_state.dart';

export 'hr_audit_detail_event.dart';
export 'hr_audit_detail_state.dart';

/// BLoC tải chi tiết diff kiểm toán (`GET /hr/audit/:source/:id`) và lịch sử duyệt (`HR13`).
class HrAuditDetailBloc extends Bloc<HrAuditDetailEvent, HrAuditDetailState> {
  HrAuditDetailBloc(this._drilldownRepo, this._opsRepo) : super(const HrAuditDetailState()) {
    on<HrAuditDetailRequested>(_onDetailRequested, transformer: restartable());
    on<HrAuditHistoryRequested>(_onHistoryRequested, transformer: restartable());
  }

  final HrDrilldownRepository _drilldownRepo;
  final HrOpsRepository _opsRepo;

  Future<void> _onDetailRequested(HrAuditDetailRequested event, Emitter<HrAuditDetailState> emit) async {
    emit(state.copyWith(detailStatus: LoadStatus.loading, clearDetailFailure: true));
    final res = await _drilldownRepo.getAuditDetail(source: event.source, id: event.id);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(detailStatus: LoadStatus.failure, detailFailure: f)),
      (detail) => emit(state.copyWith(detailStatus: LoadStatus.success, detail: detail, clearDetailFailure: true)),
    );
  }

  Future<void> _onHistoryRequested(HrAuditHistoryRequested event, Emitter<HrAuditDetailState> emit) async {
    final clearCat = event.category == null || event.category!.isEmpty;
    emit(
      state.copyWith(
        historyStatus: LoadStatus.loading,
        historyCategory: event.category,
        clearHistoryCategory: clearCat,
        clearHistoryFailure: true,
      ),
    );
    final res = await _opsRepo.getAuditLogs(category: clearCat ? null : event.category, page: 1);
    if (emit.isDone) return;
    res.fold((f) => emit(state.copyWith(historyStatus: LoadStatus.failure, historyFailure: f)), (page) {
      final rows = clearCat
          ? page.rows.where((r) => r.category == 'leave' || r.category == 'timekeeping').toList(growable: false)
          : page.rows;
      emit(
        state.copyWith(
          historyStatus: rows.isEmpty ? LoadStatus.empty : LoadStatus.success,
          historyRows: rows,
          clearHistoryFailure: true,
        ),
      );
    });
  }
}
