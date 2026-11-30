import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/classroom.dart';
import '../../domain/repositories/classroom_repository.dart';

part 'class_selector_event.dart';
part 'class_selector_state.dart';

/// Ngữ cảnh "lớp đang chọn" dùng chung cho mọi màn giáo viên.
///
/// NOTE: Giáo viên nhiều lớp đổi lớp → các trang phát event đổi lớp cho BLoC
/// feature (restartable) để response của lớp cũ không ghi đè lớp mới.
class ClassSelectorBloc extends Bloc<ClassSelectorEvent, ClassSelectorState> {
  ClassSelectorBloc(this._getClassrooms) : super(const ClassSelectorState()) {
    on<ClassSelectorLoadEvent>(_load, transformer: restartable());
    on<ClassSelected>(_onSelected);
  }

  final GetMyClassrooms _getClassrooms;
  Cancellation? _cancellation;
  int _generation = 0;

  Future<void> _load(ClassSelectorLoadEvent event, Emitter<ClassSelectorState> emit) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    emit(state.copyWith(status: state.classrooms.isEmpty ? LoadStatus.loading : LoadStatus.refreshing));
    final result = await _getClassrooms(cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(status: state.classrooms.isEmpty ? LoadStatus.failure : LoadStatus.success, failure: failure),
        );
      },
      (classrooms) {
        if (classrooms.isEmpty) {
          emit(const ClassSelectorState(status: LoadStatus.empty));
          return;
        }
        final keep = classrooms.any((c) => c.id == state.selectedId) ? state.selectedId : classrooms.first.id;
        emit(ClassSelectorState(status: LoadStatus.success, classrooms: classrooms, selectedId: keep));
      },
    );
  }

  void _onSelected(ClassSelected event, Emitter<ClassSelectorState> emit) {
    if (!state.classrooms.any((c) => c.id == event.classroomId)) return;
    emit(state.copyWith(selectedId: event.classroomId));
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
