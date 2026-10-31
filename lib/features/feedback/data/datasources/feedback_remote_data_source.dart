import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/teacher_evaluation.dart';
import '../models/parent_feedback_item_model.dart';
import '../models/teacher_evaluation_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Phản hồi & Đánh giá Giáo viên (`feedback`).
abstract interface class FeedbackRemoteDataSource {
  Future<List<ParentFeedbackItemModel>> getParentFeedbacks({
    String? studentId,
    String? status,
  });

  Future<ParentFeedbackItemModel> createParentFeedback({
    required String studentId,
    required String category,
    required String subject,
    required String message,
  });

  Future<TeacherEvaluationContext> getEvaluationContext({
    String? studentId,
    String? period,
  });

  Future<TeacherEvaluationModel> createTeacherEvaluation({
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

/// Triển khai [FeedbackRemoteDataSource] gọi [ApiClient].
class FeedbackRemoteDataSourceImpl implements FeedbackRemoteDataSource {
  const FeedbackRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ParentFeedbackItemModel>> getParentFeedbacks({
    String? studentId,
    String? status,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.parentFeedback,
      queryParameters: {
        if (studentId != null && studentId.isNotEmpty) 'studentId': studentId,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final raw = response is Map<String, dynamic> ? response['data'] : null;
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ParentFeedbackItemModel.fromJson)
        .toList();
  }

  @override
  Future<ParentFeedbackItemModel> createParentFeedback({
    required String studentId,
    required String category,
    required String subject,
    required String message,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.parentFeedback,
      data: {
        'studentId': studentId,
        'category': category,
        'subject': subject.trim(),
        'message': message.trim(),
      },
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi gửi góp ý không hợp lệ.',
      );
    }
    return ParentFeedbackItemModel.fromJson(data);
  }

  @override
  Future<TeacherEvaluationContext> getEvaluationContext({
    String? studentId,
    String? period,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.parentTeacherEvaluationContext,
      queryParameters: {
        if (studentId != null && studentId.isNotEmpty) 'studentId': studentId,
        if (period != null && period.isNotEmpty) 'period': period,
      },
    );
    final data =
        response is Map<String, dynamic> &&
            response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawTargets = data['eligibleTargets'];
    final targets = rawTargets is List
        ? rawTargets
              .whereType<Map<String, dynamic>>()
              .map(TeacherEvaluationModel.parseTarget)
              .toList()
        : const <EligibleEvaluationTarget>[];

    final rawEvals = data['evaluations'];
    final evals = rawEvals is List
        ? rawEvals
              .whereType<Map<String, dynamic>>()
              .map((e) => TeacherEvaluationModel.fromJson(e).toEntity())
              .toList()
        : const <TeacherEvaluationRecord>[];

    return TeacherEvaluationContext(
      currentPeriod: (data['currentPeriod'] ?? '').toString(),
      eligibleTargets: targets,
      evaluations: evals,
    );
  }

  @override
  Future<TeacherEvaluationModel> createTeacherEvaluation({
    required String studentId,
    required String teacherId,
    required String period,
    required int careRating,
    required int teachingRating,
    required int communicationRating,
    required int overallRating,
    String feedback = '',
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.parentTeacherEvaluations,
      data: {
        'studentId': studentId,
        'teacherId': teacherId,
        'period': period,
        'criteria': {
          'care': careRating,
          'teaching': teachingRating,
          'communication': communicationRating,
        },
        'overallRating': overallRating,
        'feedback': feedback.trim(),
      },
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi gửi phiếu đánh giá giáo viên không hợp lệ.',
      );
    }
    return TeacherEvaluationModel.fromJson(data);
  }
}
