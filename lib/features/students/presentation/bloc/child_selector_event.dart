part of 'child_selector_bloc.dart';

sealed class ChildSelectorEvent extends Equatable {
  const ChildSelectorEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm sự kiện tải/làm mới gom chung một bucket `restartable()` để request mới
/// luôn hủy request đang chạy trước đó thay vì chạy song song gây ghi đè.
sealed class ChildSelectorLoadEvent extends ChildSelectorEvent {
  const ChildSelectorLoadEvent();
}

/// Tải danh sách con khi vào Parent Shell.
final class ChildSelectorStarted extends ChildSelectorLoadEvent {
  const ChildSelectorStarted();
}

final class ChildSelectorRefreshed extends ChildSelectorLoadEvent {
  const ChildSelectorRefreshed();
}

/// Phụ huynh chọn con khác (bottom sheet).
final class ChildSelected extends ChildSelectorEvent {
  const ChildSelected(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}
