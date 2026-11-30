part of 'class_selector_bloc.dart';

sealed class ClassSelectorEvent extends Equatable {
  const ClassSelectorEvent();

  @override
  List<Object?> get props => [];
}

/// Tải lớp được giao khi vào Teacher Shell.
final class ClassSelectorStarted extends ClassSelectorEvent {
  const ClassSelectorStarted();
}

final class ClassSelectorRefreshed extends ClassSelectorEvent {
  const ClassSelectorRefreshed();
}

/// Giáo viên chọn lớp khác.
final class ClassSelected extends ClassSelectorEvent {
  const ClassSelected(this.classroomId);

  final String classroomId;

  @override
  List<Object?> get props => [classroomId];
}
