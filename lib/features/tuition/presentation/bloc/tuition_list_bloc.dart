import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/tuition_entities.dart';
import '../../domain/usecases/tuition_usecases.dart';

part 'tuition_list_event.dart';
part 'tuition_list_state.dart';

/// Danh sách hóa đơn học phí của bé đang chọn (chỉ đọc).
class TuitionListBloc extends Bloc<TuitionListEvent, TuitionListState> {
  TuitionListBloc(this._getInvoices, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const TuitionListState()) {
    on<TuitionListStarted>((e, emit) => _fetch(e.studentId, isRefresh: false, emit: emit), transformer: restartable());
    on<TuitionListRefreshed>(
      (_, emit) => _fetch(state.studentId, isRefresh: true, emit: emit),
      transformer: restartable(),
    );
    on<TuitionPeriodSelected>(_onPeriodSelected);
    on<TuitionStatusFilterChanged>(_onStatusFilterChanged);
  }

  final GetStudentInvoices _getInvoices;
  final DateTime Function() _clock;
  Cancellation? _cancellation;

  Future<void> _fetch(String? studentId, {required bool isRefresh, required Emitter<TuitionListState> emit}) async {
    if (studentId == null || studentId.isEmpty) return;

    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final sameScope = studentId == state.studentId && state.status.hasContent;

    emit(
      sameScope
          ? state.copyWith(status: LoadStatus.refreshing, clearFailure: true)
          : TuitionListState(status: LoadStatus.loading, studentId: studentId),
    );

    final result = await _getInvoices(studentId, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: sameScope ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (invoices) {
        final preservedPeriod =
            isRefresh &&
                sameScope &&
                state.selectedPeriod != null &&
                invoices.any((i) => i.period.trim() == state.selectedPeriod)
            ? state.selectedPeriod
            : null;
        final preservedStatusFilter = isRefresh && sameScope ? state.statusFilter : TuitionStatusFilter.all;
        emit(
          TuitionListState(
            status: invoices.isEmpty ? LoadStatus.empty : LoadStatus.success,
            studentId: studentId,
            invoices: invoices,
            selectedPeriod: preservedPeriod,
            statusFilter: preservedStatusFilter,
            lastUpdated: _clock(),
          ),
        );
      },
    );
  }

  void _onPeriodSelected(TuitionPeriodSelected event, Emitter<TuitionListState> emit) {
    final normalized = event.period?.trim();
    if (normalized == null || normalized.isEmpty) {
      emit(state.copyWith(clearSelectedPeriod: true));
    } else {
      emit(state.copyWith(selectedPeriod: normalized));
    }
  }

  void _onStatusFilterChanged(TuitionStatusFilterChanged event, Emitter<TuitionListState> emit) {
    emit(state.copyWith(statusFilter: event.filter));
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
