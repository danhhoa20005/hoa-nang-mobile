import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/parent_feedback.dart';
import '../../domain/usecases/feedback_usecases.dart';

part 'feedback_list_event.dart';
part 'feedback_list_state.dart';

/// Danh sách góp ý của phụ huynh cho con đang chọn.
///
/// NOTE: Mọi event dùng chung một bucket `restartable()` để đổi con/refresh
/// luôn hủy request cũ (kèm [Cancellation] xuống tầng mạng).
class FeedbackListBloc extends Bloc<FeedbackListEvent, FeedbackListState> {
  FeedbackListBloc(this._getFeedback) : super(const FeedbackListState()) {
    on<FeedbackListEvent>(_onEvent, transformer: restartable());
  }

  final GetFeedback _getFeedback;
  Cancellation? _cancellation;

  Future<void> _onEvent(FeedbackListEvent event, Emitter<FeedbackListState> emit) async {
    final studentId = switch (event) {
      FeedbackListStarted(:final studentId) => studentId,
      FeedbackListRefreshed() => state.studentId,
    };
    if (studentId == null || studentId.isEmpty) return;
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final sameScope = studentId == state.studentId && state.status.hasContent;
    emit(
      sameScope
          ? state.copyWith(status: LoadStatus.refreshing, clearFailure: true)
          : FeedbackListState(status: LoadStatus.loading, studentId: studentId),
    );
    final result = await _getFeedback(studentId: studentId, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        // Refresh lỗi khi đã có dữ liệu: giữ dữ liệu, báo lỗi qua SnackBar.
        emit(state.copyWith(status: sameScope ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (items) => emit(
        FeedbackListState(
          status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          studentId: studentId,
          items: items,
          lastUpdated: DateTime.now(),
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
