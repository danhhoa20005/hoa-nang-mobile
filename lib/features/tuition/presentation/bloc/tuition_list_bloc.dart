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
    on<TuitionListEvent>(_onEvent, transformer: restartable());
  }

  final GetStudentInvoices _getInvoices;
  final DateTime Function() _clock;
  Cancellation? _cancellation;

  Future<void> _onEvent(TuitionListEvent event, Emitter<TuitionListState> emit) async {
    final studentId = switch (event) {
      TuitionListStarted(:final studentId) => studentId,
      TuitionListRefreshed() => state.studentId,
    };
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
      (invoices) => emit(
        TuitionListState(
          status: invoices.isEmpty ? LoadStatus.empty : LoadStatus.success,
          studentId: studentId,
          invoices: invoices,
          lastUpdated: _clock(),
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
