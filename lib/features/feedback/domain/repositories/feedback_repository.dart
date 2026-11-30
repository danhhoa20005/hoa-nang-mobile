import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/parent_feedback.dart';

/// Góp ý phụ huynh (`/parent-feedback`). Backend chỉ trả góp ý của chính phụ huynh.
abstract interface class FeedbackRepository {
  /// Danh sách góp ý, lọc theo học sinh phía server (`?studentId=`).
  Future<Result<List<ParentFeedback>>> getFeedback({String? studentId, Cancellation? cancellation});

  /// Gửi góp ý mới. Không retry (mutation).
  Future<Result<ParentFeedback>> submitFeedback(FeedbackDraft draft);
}
