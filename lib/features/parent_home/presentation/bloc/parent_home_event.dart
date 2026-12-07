part of 'parent_home_bloc.dart';

/// Các section tải độc lập trên trang chủ phụ huynh.
enum ParentHomeSection { attendance, personalCare, classCare, pickup, care, menu, tuition, announcements }

sealed class ParentHomeEvent extends Equatable {
  const ParentHomeEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm event tải toàn trang — dùng chung bucket `restartable()` để đổi con
/// hoặc kéo tải lại luôn hủy request cũ.
sealed class ParentHomeLoadEvent extends ParentHomeEvent {
  const ParentHomeLoadEvent();
}

/// Tải dữ liệu lần đầu khi vào tab Trang chủ với bé đang chọn.
final class ParentHomeStarted extends ParentHomeLoadEvent {
  const ParentHomeStarted({required this.studentId, this.classroomId});

  final String studentId;
  final String? classroomId;

  @override
  List<Object?> get props => [studentId, classroomId];
}

/// Phụ huynh đổi bé đang chọn: hủy request cũ, xóa dữ liệu bé cũ ngay lập tức.
final class ParentHomeChildChanged extends ParentHomeLoadEvent {
  const ParentHomeChildChanged({required this.studentId, this.classroomId});

  final String studentId;
  final String? classroomId;

  @override
  List<Object?> get props => [studentId, classroomId];
}

/// Kéo xuống tải lại toàn bộ các section của bé hiện tại.
final class ParentHomeRefreshed extends ParentHomeLoadEvent {
  const ParentHomeRefreshed();
}

/// Thử lại độc lập một section bị lỗi mà không ảnh hưởng các section khác.
final class ParentHomeSectionRetried extends ParentHomeEvent {
  const ParentHomeSectionRetried(this.section);

  final ParentHomeSection section;

  @override
  List<Object?> get props => [section];
}
