import 'package:equatable/equatable.dart';
import '../../domain/entities/classroom.dart';

/// Tập hợp toàn bộ sự kiện của `ClassroomBloc` dành cho Giáo viên.
sealed class ClassroomEvent extends Equatable {
  const ClassroomEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện yêu cầu tải danh sách các lớp được phân công của Giáo viên (`GET /api/classrooms`).
///
/// - **Nguồn kích hoạt**: Khi mở trang chủ Giáo viên hoặc kéo làm mới.
/// - **Kết quả**: Nạp danh sách lớp, chọn lớp mặc định đầu tiên và phát `ClassroomStatus.success`
///   hoặc `empty` / `failure`.
final class AssignedClassroomsRequested extends ClassroomEvent {
  const AssignedClassroomsRequested();
}

/// Sự kiện phát ra khi Giáo viên chọn đổi lớp đang thao tác trên `ClassroomSelectorBar`.
///
/// - **Dữ liệu**: [classroom] là lớp học vừa được chọn.
/// - **Kết quả**: Cập nhật [ClassroomState.selectedClassroom] để các màn hình điểm danh,
///   sổ chăm sóc và danh sách học sinh tự động chuyển phạm vi sang lớp mới.
final class ActiveClassroomSelected extends ClassroomEvent {
  const ActiveClassroomSelected(this.classroom);

  final Classroom classroom;

  @override
  List<Object?> get props => [classroom];
}
