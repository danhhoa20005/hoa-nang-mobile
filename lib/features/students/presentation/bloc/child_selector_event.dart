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

/// Quyền liên kết con thay đổi hoặc cần xác minh lại khi ứng dụng tiếp tục.
/// `null` nghĩa metadata chưa có; tập rỗng nghĩa server đã xác nhận không còn con.
final class ChildSelectorAuthorizationChanged extends ChildSelectorLoadEvent {
  const ChildSelectorAuthorizationChanged({this.allowedStudentIds});

  final Set<String>? allowedStudentIds;

  @override
  List<Object?> get props => [allowedStudentIds];
}

/// Phụ huynh chọn con khác (bottom sheet).
final class ChildSelected extends ChildSelectorEvent {
  const ChildSelected(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}
