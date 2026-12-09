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
  Set<String>? _allowedStudentIds;
  String? _selectionToRestore;

  Future<void> _load(ChildSelectorLoadEvent event, Emitter<ChildSelectorState> emit) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    if (event is ChildSelectorAuthorizationChanged) {
      final allowed = event.allowedStudentIds;
      final selected = state.selectedId ?? _selectionToRestore;
      _allowedStudentIds = allowed == null ? null : Set<String>.unmodifiable(allowed);
      _selectionToRestore = allowed == null || allowed.contains(selected) ? selected : null;
      // Thu hồi quyền phải bỏ ngay dữ liệu cũ; refresh lỗi không được phục hồi quyền đã mất.
      emit(ChildSelectorState(authorizationRevision: state.authorizationRevision + 1));
    }
    if (_allowedStudentIds?.isEmpty ?? false) {
      _selectionToRestore = null;
      emit(ChildSelectorState(status: LoadStatus.empty, authorizationRevision: state.authorizationRevision));
      return;
    }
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
      (loadedChildren) {
        final allowed = _allowedStudentIds;
        final children = List<StudentSummary>.unmodifiable(
          allowed == null ? loadedChildren : loadedChildren.where((child) => allowed.contains(child.id)),
        );
        if (children.isEmpty) {
          _selectionToRestore = null;
          emit(ChildSelectorState(status: LoadStatus.empty, authorizationRevision: state.authorizationRevision));
          return;
        }
        // NOTE: giữ lựa chọn cũ nếu con đó vẫn còn trong phạm vi quyền.
        final preferred = state.selectedId ?? _selectionToRestore;
        final keep = children.any((c) => c.id == preferred) ? preferred : children.first.id;
        _selectionToRestore = null;
        emit(
          ChildSelectorState(
            status: LoadStatus.success,
            children: children,
            selectedId: keep,
            authorizationRevision: state.authorizationRevision,
          ),
        );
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
