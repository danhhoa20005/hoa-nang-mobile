import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/student.dart';
import '../../domain/usecases/student_usecases.dart';

part 'child_selector_event.dart';
part 'child_selector_state.dart';

/// Ngữ cảnh "con đang chọn" dùng chung cho mọi màn phụ huynh.
///
/// NOTE: Các feature khác KHÔNG import BLoC này trong BLoC của mình; trang
/// (page) lắng nghe `selectedId` và phát event tương ứng cho BLoC feature, để
/// đổi con thì response cũ bị hủy (restartable) và không hiển thị nhầm trẻ.
class ChildSelectorBloc extends Bloc<ChildSelectorEvent, ChildSelectorState> {
  ChildSelectorBloc(this._getChildren) : super(const ChildSelectorState()) {
    // CONCURRENCY: Gom Started và Refreshed vào cùng một bucket restartable để
    // mọi lần tải/làm mới kế tiếp luôn hủy request đang bay trước đó.
    on<ChildSelectorLoadEvent>(_load, transformer: restartable());
    on<ChildSelected>(_onSelected);
  }

  final GetMyChildren _getChildren;
  Cancellation? _activeCancellation;

  Future<void> _load(ChildSelectorLoadEvent event, Emitter<ChildSelectorState> emit) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    emit(state.copyWith(status: state.children.isEmpty ? LoadStatus.loading : LoadStatus.refreshing));
    final result = await _getChildren(cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(status: state.children.isEmpty ? LoadStatus.failure : LoadStatus.success, failure: failure),
        );
      },
      (children) {
        if (children.isEmpty) {
          emit(const ChildSelectorState(status: LoadStatus.empty));
          return;
        }
        // NOTE: giữ lựa chọn cũ nếu con đó vẫn còn trong phạm vi quyền.
        final keep = children.any((c) => c.id == state.selectedId) ? state.selectedId : children.first.id;
        emit(ChildSelectorState(status: LoadStatus.success, children: children, selectedId: keep));
      },
    );
  }

  void _onSelected(ChildSelected event, Emitter<ChildSelectorState> emit) {
    if (!state.children.any((c) => c.id == event.studentId)) return;
    emit(state.copyWith(selectedId: event.studentId, failure: null));
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
