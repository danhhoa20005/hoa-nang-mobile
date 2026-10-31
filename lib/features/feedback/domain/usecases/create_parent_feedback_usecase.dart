import 'package:equatable/equatable.dart';
import '../entities/parent_feedback_item.dart';
import '../repositories/feedback_repository.dart';

/// Tham số gửi phản hồi mới [CreateParentFeedbackUseCase].
class CreateParentFeedbackParams extends Equatable {
  const CreateParentFeedbackParams({
    required this.studentId,
    required this.category,
    required this.subject,
    required this.message,
  });

  final String studentId;
  final String category;
  final String subject;
  final String message;

  @override
  List<Object?> get props => [studentId, category, subject, message];
}

/// Tác vụ nghiệp vụ: Gửi phản hồi riêng của Phụ huynh tới nhà trường (`POST /api/parent-feedback`).
class CreateParentFeedbackUseCase {
  const CreateParentFeedbackUseCase(this._repository);

  final FeedbackRepository _repository;

  Future<ParentFeedbackItem> call(CreateParentFeedbackParams params) {
    return _repository.createParentFeedback(
      studentId: params.studentId,
      category: params.category,
      subject: params.subject,
      message: params.message,
    );
  }
}
