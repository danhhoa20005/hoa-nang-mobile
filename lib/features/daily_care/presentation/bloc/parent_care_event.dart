part of 'parent_care_bloc.dart';

sealed class ParentCareEvent extends Equatable {
  const ParentCareEvent();

  @override
  List<Object?> get props => [];
}

/// Trang mở lần đầu hoặc phụ huynh đổi con.
final class ParentCareStudentChanged extends ParentCareEvent {
  const ParentCareStudentChanged({required this.studentId, this.classroomId, this.force = false});

  final String studentId;
  final String? classroomId;

  /// Tải lại kể cả khi cùng trẻ (ví dụ lớp của trẻ vừa đổi).
  final bool force;

  @override
  List<Object?> get props => [studentId, classroomId, force];
}

/// Kéo để tải lại / bấm thử lại.
final class ParentCareRefreshed extends ParentCareEvent {
  const ParentCareRefreshed();
}

/// Lọc theo ngày (`null` = tất cả).
final class ParentCareFilterChanged extends ParentCareEvent {
  const ParentCareFilterChanged(this.dateKey);

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}
