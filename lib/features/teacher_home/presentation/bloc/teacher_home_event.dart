part of 'teacher_home_bloc.dart';

/// Các khối dữ liệu độc lập trên màn hình Hôm nay của giáo viên.
enum TeacherHomeSection { classOverview, pickup, pendingLeaves, dietaryAlerts, operationalAlerts }

sealed class TeacherHomeEvent extends Equatable {
  const TeacherHomeEvent();

  @override
  List<Object?> get props => [];
}

sealed class TeacherHomeLoadEvent extends TeacherHomeEvent {
  const TeacherHomeLoadEvent();
}

/// Mở trang hoặc đổi lớp đang chọn.
final class TeacherHomeStarted extends TeacherHomeLoadEvent {
  const TeacherHomeStarted(this.classroomId);

  final String classroomId;

  @override
  List<Object?> get props => [classroomId];
}

final class TeacherHomeRefreshed extends TeacherHomeLoadEvent {
  const TeacherHomeRefreshed();
}

/// Xóa dữ liệu lớp hiện tại khi giáo viên không còn lớp được phân công.
final class TeacherHomeCleared extends TeacherHomeLoadEvent {
  const TeacherHomeCleared();
}

/// Thử tải lại độc lập một khối bị lỗi.
final class TeacherHomeSectionRetried extends TeacherHomeEvent {
  const TeacherHomeSectionRetried(this.section);

  final TeacherHomeSection section;

  @override
  List<Object?> get props => [section];
}
