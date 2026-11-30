import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/parent_feedback.dart';
import '../repositories/feedback_repository.dart';

class GetFeedback {
  const GetFeedback(this._repository);

  final FeedbackRepository _repository;

  Future<Result<List<ParentFeedback>>> call({required String studentId, Cancellation? cancellation}) =>
      _repository.getFeedback(studentId: studentId, cancellation: cancellation);
}

class SubmitFeedback {
  const SubmitFeedback(this._repository);

  final FeedbackRepository _repository;

  /// NOTE: Kiểm tra lại ràng buộc trước khi gọi API để không gửi dữ liệu
  /// chắc chắn bị backend từ chối (400).
  Future<Result<ParentFeedback>> call(FeedbackDraft draft) async {
    final trimmed = FeedbackDraft(
      studentId: draft.studentId,
      category: draft.category,
      subject: draft.subject.trim(),
      message: draft.message.trim(),
    );
    if (!trimmed.isValid) return const Result.failure(ValidationFailure());
    return _repository.submitFeedback(trimmed);
  }
}
