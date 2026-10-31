import 'package:equatable/equatable.dart';

/// Tập hợp sự kiện của [ParentFeedbackBloc] quản lý góp ý/phản hồi Phụ huynh (`P1-03`).
sealed class ParentFeedbackEvent extends Equatable {
  const ParentFeedbackEvent();

  @override
  List<Object?> get props => const [];
}

/// Sự kiện tải danh sách phản hồi của Phụ huynh theo học sinh:
/// - (1) Nguồn kích hoạt: Khởi tạo [ParentFeedbackPage] hoặc kéo làm mới tại [ParentFeedbackForm].
/// - (2) Dữ liệu truyền vào: Mã học sinh [studentId] đang chọn.
/// - (3) Trạng thái/UseCase thực thi: Tăng `requestGeneration`, gọi [GetParentFeedbacksUseCase].
final class ParentFeedbacksRequested extends ParentFeedbackEvent {
  const ParentFeedbacksRequested({required this.studentId});

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Sự kiện người dùng chọn nhóm phân loại phản hồi trên biểu mẫu tạo mới:
/// - (1) Nguồn kích hoạt: `DropdownButtonFormField` trong [CreateParentFeedbackForm].
/// - (2) Dữ liệu truyền vào: Mã nhóm [category] (`general`, `health`, `tuition`, `service`, `complaint`).
/// - (3) Trạng thái/UseCase thực thi: Cập nhật `selectedCategory` trong `State`.
final class ParentFeedbackCategoryChanged extends ParentFeedbackEvent {
  const ParentFeedbackCategoryChanged(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}

/// Sự kiện gửi phản hồi mới tới Ban quản lý nhà trường:
/// - (1) Nguồn kích hoạt: Nút Gửi phản hồi trên [CreateParentFeedbackForm].
/// - (2) Dữ liệu truyền vào: [studentId], tiêu đề [subject] (3–160 ký tự) và nội dung [message] (10–3000 ký tự).
/// - (3) Trạng thái/UseCase thực thi: Kiểm tra độ dài hợp lệ, chặn bấm trùng bằng `isSubmitting`, gọi [CreateParentFeedbackUseCase].
final class ParentFeedbackSubmitted extends ParentFeedbackEvent {
  const ParentFeedbackSubmitted({
    required this.studentId,
    required this.subject,
    required this.message,
  });

  final String studentId;
  final String subject;
  final String message;

  @override
  List<Object?> get props => [studentId, subject, message];
}
