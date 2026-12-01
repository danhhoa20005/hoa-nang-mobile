import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/parent_feedback.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../mappers/feedback_mapper.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  const FeedbackRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<ParentFeedback>>> getFeedback({String? studentId, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.parentFeedback,
        query: {'studentId': studentId},
        cancellation: cancellation,
      );
      return requireDataList(body).map(FeedbackMapper.fromJson).toList(growable: false);
    });
  }

  @override
  Future<Result<ParentFeedback>> submitFeedback(FeedbackDraft draft) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.parentFeedback, body: FeedbackMapper.toJson(draft));
      return FeedbackMapper.fromJson(requireDataMap(body));
    });
  }
}
