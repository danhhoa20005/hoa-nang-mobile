part of 'class_selector_bloc.dart';

sealed class ClassSelectorEvent extends Equatable {
  const ClassSelectorEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm sự kiện tải/làm mới danh sách lớp trong cùng bucket `restartable()`.
sealed class ClassSelectorLoadEvent extends ClassSelectorEvent {
  const ClassSelectorLoadEvent();
}

/// Tải lớp được giao khi vào Teacher Shell.
final class ClassSelectorStarted extends ClassSelectorLoadEvent {
  const ClassSelectorStarted();
}

final class ClassSelectorRefreshed extends ClassSelectorLoadEvent {
  const ClassSelectorRefreshed();
}

/// Giáo viên chọn lớp khác.
final class ClassSelected extends ClassSelectorEvent {
  const ClassSelected(this.classroomId);

  final String classroomId;

  @override
  List<Object?> get props => [classroomId];
}
