import 'package:equatable/equatable.dart';
import '../../../domain/entities/student_summary.dart';

/// Tập hợp toàn bộ sự kiện của `StudentListBloc`.
///
/// Quản lý danh sách học sinh, chọn con đang xem (Phụ huynh), lọc theo lớp/từ khóa
/// và phân trang (Giáo viên).
sealed class StudentListEvent extends Equatable {
  const StudentListEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện yêu cầu tải danh sách học sinh từ `GET /api/students`.
///
/// - **Nguồn kích hoạt**: Khi mở trang chủ Phụ huynh, mở danh sách học sinh lớp,
///   đổi lớp hoặc kéo làm mới.
/// - **Dữ liệu**: [classroomId] (tùy chọn cho giáo viên), [search] (từ khóa tìm kiếm).
/// - **Kết quả**: Xóa dữ liệu lớp cũ nếu đổi lớp, tăng `requestGeneration` và phát
///   `StudentListStatus.success` hoặc `empty` / `failure`.
final class StudentListRequested extends StudentListEvent {
  const StudentListRequested({this.classroomId, this.search});

  final String? classroomId;
  final String? search;

  @override
  List<Object?> get props => [classroomId, search];
}

/// Sự kiện phát ra khi người dùng cuộn đến cuối danh sách để tải trang tiếp theo.
///
/// - **Điều kiện**: Chỉ thực thi khi `hasMore == true` và không đang tải trang tiếp theo.
/// - **Kết quả**: Gọi `GET /api/students?page=page+1` và nối thêm vào danh sách hiện tại.
final class StudentListNextPageRequested extends StudentListEvent {
  const StudentListNextPageRequested();
}

/// Sự kiện phát ra khi Phụ huynh chọn đổi bé đang theo dõi trên `ChildSelectorBar`.
///
/// - **Dữ liệu**: [student] là thực thể tóm tắt của bé được chọn.
/// - **Kết quả**: Cập nhật [StudentListState.selectedStudent] để toàn bộ màn hình con
///   tải lại dữ liệu theo đúng `student.id`.
final class ActiveChildSelected extends StudentListEvent {
  const ActiveChildSelected(this.student);

  final StudentSummary student;

  @override
  List<Object?> get props => [student];
}
