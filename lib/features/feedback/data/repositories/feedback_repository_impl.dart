import '../../domain/entities/parent_feedback_item.dart';
import '../../domain/entities/teacher_evaluation.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../datasources/feedback_remote_data_source.dart';

/// Triển khai [FeedbackRepository] kết nối với [FeedbackRemoteDataSource].
class FeedbackRepositoryImpl implements FeedbackRepository {
  const FeedbackRepositoryImpl({required this.remoteDataSource});

  final FeedbackRemoteDataSource remoteDataSource;

  @override
  Future<List<ParentFeedbackItem>> getParentFeedbacks({
    String? studentId,
    String? status,
  }) async {
    final models = await remoteDataSource.getParentFeedbacks(
      studentId: studentId,
      status: status,
    );
    return models.map((item) => item.toEntity()).toList();
  }

  @override
  Future<ParentFeedbackItem> createParentFeedback({
    required String studentId,
    required String category,
    required String subject,
    required String message,
  }) async {
    final model = await remoteDataSource.createParentFeedback(
      studentId: studentId,
      category: category,
      subject: subject,
      message: message,
    );
    return model.toEntity();
  }

  @override
  Future<TeacherEvaluationContext> getEvaluationContext({
    String? studentId,
    String? period,
  }) {
    return remoteDataSource.getEvaluationContext(
      studentId: studentId,
      period: period,
    );
  }

  @override
  Future<TeacherEvaluationRecord> createTeacherEvaluation({
    required String studentId,
    required String teacherId,
    required String period,
    required int careRating,
    required int teachingRating,
    required int communicationRating,
    required int overallRating,
    String feedback = '',
  }) async {
    final model = await remoteDataSource.createTeacherEvaluation(
      studentId: studentId,
      teacherId: teacherId,
      period: period,
      careRating: careRating,
      teachingRating: teachingRating,
      communicationRating: communicationRating,
      overallRating: overallRating,
      feedback: feedback,
    );
    return model.toEntity();
  }
}
