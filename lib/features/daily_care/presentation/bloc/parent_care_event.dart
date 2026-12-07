part of 'parent_care_bloc.dart';

sealed class ParentCareEvent extends Equatable {
  const ParentCareEvent();

  @override
  List<Object?> get props => [];
}

/// Trang mở lần đầu hoặc phụ huynh đổi con.
final class ParentCareStudentChanged extends ParentCareEvent {
  const ParentCareStudentChanged({
    required this.studentId,
    this.classroomId,
    this.force = false,
    this.studentsModuleEnabled,
    this.initialDateKey,
  });

  final String studentId;
  final String? classroomId;

  /// Tải lại kể cả khi cùng trẻ (ví dụ lớp của trẻ vừa đổi).
  final bool force;

  /// Trạng thái bật/tắt module `students` từ phiên hiện tại (nếu truyền từ UI).
  final bool? studentsModuleEnabled;

  /// Ngày lọc khởi tạo từ deep-link `?date=` (nếu có), gộp nguyên tử cùng sự kiện chọn bé.
  final String? initialDateKey;

  @override
  List<Object?> get props => [studentId, classroomId, force, studentsModuleEnabled, initialDateKey];
}

/// Kéo để tải lại / bấm thử lại.
final class ParentCareRefreshed extends ParentCareEvent {
  const ParentCareRefreshed();
}

/// Lọc theo ngày (`null` = Lịch sử tất cả các ngày).
final class ParentCareFilterChanged extends ParentCareEvent {
  const ParentCareFilterChanged(this.dateKey);

  final String? dateKey;

  @override
  List<Object?> get props => [dateKey];
}
