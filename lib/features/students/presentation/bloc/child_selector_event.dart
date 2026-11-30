part of 'child_selector_bloc.dart';

sealed class ChildSelectorEvent extends Equatable {
  const ChildSelectorEvent();

  @override
  List<Object?> get props => [];
}

/// Tải danh sách con khi vào Parent Shell.
final class ChildSelectorStarted extends ChildSelectorEvent {
  const ChildSelectorStarted();
}

final class ChildSelectorRefreshed extends ChildSelectorEvent {
  const ChildSelectorRefreshed();
}

/// Phụ huynh chọn con khác (bottom sheet).
final class ChildSelected extends ChildSelectorEvent {
  const ChildSelected(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}
