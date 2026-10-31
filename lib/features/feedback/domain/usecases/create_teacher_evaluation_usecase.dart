import 'package:equatable/equatable.dart';
import '../entities/teacher_evaluation.dart';
import '../repositories/feedback_repository.dart';

/// Tham số gửi phiếu đánh giá giáo viên [CreateTeacherEvaluationUseCase].
class CreateTeacherEvaluationParams extends Equatable {
  const CreateTeacherEvaluationParams({
    required this.studentId,
    required this.teacherId,
    required this.period,
    required this.careRating,
    required this.teachingRating,
    required this.communicationRating,
    required this.overallRating,
    this.feedback = '',
  });

  final String studentId;
  final String teacherId;
  final String period;
  final int careRating;
  final int teachingRating;
  final int communicationRating;
  final int overallRating;
  final String feedback;

  @override
  List<Object?> get props => [
    studentId,
    teacherId,
    period,
    careRating,
    teachingRating,
    communicationRating,
    overallRating,
    feedback,
  ];
}

/// Tác vụ nghiệp vụ: Gửi phiếu đánh giá giáo viên chủ nhiệm (`POST /api/parent-teacher-evaluations`).
class CreateTeacherEvaluationUseCase {
  const CreateTeacherEvaluationUseCase(this._repository);

  final FeedbackRepository _repository;

  Future<TeacherEvaluationRecord> call(CreateTeacherEvaluationParams params) {
    return _repository.createTeacherEvaluation(
      studentId: params.studentId,
      teacherId: params.teacherId,
      period: params.period,
      careRating: params.careRating,
      teachingRating: params.teachingRating,
      communicationRating: params.communicationRating,
      overallRating: params.overallRating,
      feedback: params.feedback,
    );
  }
}
