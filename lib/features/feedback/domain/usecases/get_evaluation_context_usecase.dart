import 'package:equatable/equatable.dart';
import '../entities/teacher_evaluation.dart';
import '../repositories/feedback_repository.dart';

/// Tham số truy vấn ngữ cảnh đánh giá giáo viên [GetEvaluationContextUseCase].
class GetEvaluationContextParams extends Equatable {
  const GetEvaluationContextParams({this.studentId, this.period});

  final String? studentId;
  final String? period;

  @override
  List<Object?> get props => [studentId, period];
}

/// Tác vụ nghiệp vụ: Tải ngữ cảnh kỳ đánh giá giáo viên chủ nhiệm (`GET /api/parent-teacher-evaluations/context`).
class GetEvaluationContextUseCase {
  const GetEvaluationContextUseCase(this._repository);

  final FeedbackRepository _repository;

  Future<TeacherEvaluationContext> call([
    GetEvaluationContextParams params = const GetEvaluationContextParams(),
  ]) {
    return _repository.getEvaluationContext(
      studentId: params.studentId,
      period: params.period,
    );
  }
}
