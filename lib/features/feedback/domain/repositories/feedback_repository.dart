import '../entities/parent_feedback_item.dart';
import '../entities/teacher_evaluation.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Phản hồi Phụ huynh & Đánh giá Giáo viên (`feedback` — `P1-03`).
abstract interface class FeedbackRepository {
  /// Tải danh sách phản hồi của phụ huynh (`GET /api/parent-feedback`).
  Future<List<ParentFeedbackItem>> getParentFeedbacks({
    String? studentId,
    String? status,
  });

  /// Gửi phản hồi mới tới nhà trường (`POST /api/parent-feedback`).
  Future<ParentFeedbackItem> createParentFeedback({
    required String studentId,
    required String category,
    required String subject,
    required String message,
  });

  /// Tải ngữ cảnh kỳ đánh giá giáo viên chủ nhiệm (`GET /api/parent-teacher-evaluations/context`).
  Future<TeacherEvaluationContext> getEvaluationContext({
    String? studentId,
    String? period,
  });

  /// Gửi phiếu đánh giá giáo viên chủ nhiệm (`POST /api/parent-teacher-evaluations`).
  Future<TeacherEvaluationRecord> createTeacherEvaluation({
    required String studentId,
    required String teacherId,
    required String period,
    required int careRating,
    required int teachingRating,
    required int communicationRating,
    required int overallRating,
    String feedback = '',
  });
}
