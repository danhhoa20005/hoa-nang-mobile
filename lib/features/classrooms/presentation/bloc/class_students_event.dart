part of 'class_students_bloc.dart';

sealed class ClassStudentsEvent extends Equatable {
  const ClassStudentsEvent();

  @override
  List<Object?> get props => [];
}

/// Nhóm event tải danh sách dùng chung transformer `restartable`.
sealed class ClassStudentsFetchEvent extends ClassStudentsEvent {
  const ClassStudentsFetchEvent();
}

/// Mở tab lớp hoặc đổi lớp đang chọn.
final class ClassStudentsScopeChanged extends ClassStudentsFetchEvent {
  const ClassStudentsScopeChanged(this.classroomId);

  final String classroomId;

  @override
  List<Object?> get props => [classroomId];
}

/// Thay đổi từ khóa tìm kiếm (được debounce trước khi gọi API).
final class ClassStudentsSearchChanged extends ClassStudentsFetchEvent {
  const ClassStudentsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ClassStudentsRefreshed extends ClassStudentsFetchEvent {
  const ClassStudentsRefreshed();
}

/// Xóa danh sách lớp khi giáo viên không còn lớp được phân công.
final class ClassStudentsScopeCleared extends ClassStudentsFetchEvent {
  const ClassStudentsScopeCleared();
}

/// Tải trang tiếp theo của danh sách học sinh.
final class ClassStudentsNextPageRequested extends ClassStudentsEvent {
  const ClassStudentsNextPageRequested();
}

/// Đổi bộ lọc theo trạng thái điểm danh hôm nay.
final class ClassStudentsFilterChanged extends ClassStudentsEvent {
  const ClassStudentsFilterChanged(this.filter);

  final AttendanceStatusFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Đánh dấu server trả 403 khi thêm học sinh để ẩn nút Thêm học sinh trong phiên lớp hiện tại.
final class ClassStudentsCreateForbiddenMarked extends ClassStudentsEvent {
  const ClassStudentsCreateForbiddenMarked();
}
