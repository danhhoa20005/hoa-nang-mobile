import 'package:equatable/equatable.dart';

/// Tập hợp sự kiện của [TeacherEvaluationBloc] quản lý đánh giá giáo viên chủ nhiệm (`P1-03`).
sealed class TeacherEvaluationEvent extends Equatable {
  const TeacherEvaluationEvent();

  @override
  List<Object?> get props => const [];
}

/// Sự kiện tải ngữ cảnh kỳ đánh giá và lịch sử phiếu đánh giá của Phụ huynh:
/// - (1) Nguồn kích hoạt: Khởi tạo [TeacherEvaluationPage] hoặc kéo làm mới tại [TeacherEvaluationForm].
/// - (2) Dữ liệu truyền vào: Mã học sinh [studentId] đang chọn.
/// - (3) Trạng thái/UseCase thực thi: Tăng `requestGeneration`, gọi [GetEvaluationContextUseCase].
final class TeacherEvaluationContextRequested extends TeacherEvaluationEvent {
  const TeacherEvaluationContextRequested({required this.studentId});

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Sự kiện thay đổi điểm sao của một tiêu chí đánh giá trên biểu mẫu:
/// - (1) Nguồn kích hoạt: Người dùng chạm chọn số sao trên [StarRatingRow].
/// - (2) Dữ liệu truyền vào: Tên tiêu chí [criterion] (`care`, `teaching`, `communication`, `overall`) và điểm [rating] (1..5).
/// - (3) Trạng thái/UseCase thực thi: Cập nhật điểm tương ứng trong `TeacherEvaluationState`.
final class TeacherEvaluationRatingChanged extends TeacherEvaluationEvent {
  const TeacherEvaluationRatingChanged({
    required this.criterion,
    required this.rating,
  });

  final String criterion;
  final int rating;

  @override
  List<Object?> get props => [criterion, rating];
}

/// Sự kiện gửi phiếu đánh giá giáo viên chủ nhiệm:
/// - (1) Nguồn kích hoạt: Nút Gửi phiếu đánh giá trên [TeacherEvaluationForm].
/// - (2) Dữ liệu truyền vào: [studentId], [teacherId], [period] và lời góp ý [feedback].
/// - (3) Trạng thái/UseCase thực thi: Chặn bấm trùng bằng `isSubmitting`, gọi [CreateTeacherEvaluationUseCase].
final class TeacherEvaluationSubmitted extends TeacherEvaluationEvent {
  const TeacherEvaluationSubmitted({
    required this.studentId,
    required this.teacherId,
    required this.period,
    required this.feedback,
  });

  final String studentId;
  final String teacherId;
  final String period;
  final String feedback;

  @override
  List<Object?> get props => [studentId, teacherId, period, feedback];
}
