import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/care_entities.dart';
import '../../domain/repositories/daily_care_repository.dart';
import '../mappers/care_mapper.dart';

/// Triển khai [DailyCareRepository] qua REST.
///
/// SECURITY: không cache dữ liệu chăm sóc/sức khỏe trẻ xuống đĩa. Mutation
/// không retry (ApiClient/RetryPolicy chỉ retry GET).
class DailyCareRepositoryImpl implements DailyCareRepository {
  const DailyCareRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<ClassCareReport>>> getClassCareReports(String classroomId, {Cancellation? cancellation}) {
    final targetClassId = classroomId.trim();
    if (targetClassId.isEmpty) return Future.value(const Result.success([]));
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.careReports,
        query: {'classroomId': targetClassId},
        cancellation: cancellation,
      );
      return requireDataList(body)
          .map(CareMapper.classReport)
          .where((r) => r.classroomId == targetClassId && r.dateKey.isNotEmpty)
          .toList(growable: false);
    });
  }

  @override
  Future<Result<String?>> saveClassCareReport(CareReportDraft draft) {
    return guardResult(() async {
      final body = await _client.put(ApiEndpoints.careReports, body: CareMapper.draftBody(draft));
      return requireMap(body).str('message');
    });
  }

  @override
  Future<Result<List<StudentDailyReport>>> getStudentDailyReports(String studentId, {Cancellation? cancellation}) {
    final targetStudentId = studentId.trim();
    if (targetStudentId.isEmpty) return Future.value(const Result.success([]));
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.studentDailyReports(targetStudentId), cancellation: cancellation);
      return requireDataList(body)
          .where((json) {
            if (json.containsKey('studentNotes')) return false;
            final itemStudentId = json.id('studentId');
            return itemStudentId == null || itemStudentId.isEmpty || itemStudentId == targetStudentId;
          })
          .map(CareMapper.dailyReport)
          .where((r) => r.dateKey.isNotEmpty)
          .toList(growable: false);
    });
  }

  @override
  Future<Result<String?>> saveStudentDailyReport({
    required String studentId,
    required String dateKey,
    required CareContent content,
  }) {
    return guardResult(() async {
      final body = await _client.put(
        ApiEndpoints.studentDailyReports(studentId),
        body: CareMapper.dailyBody(dateKey, content),
      );
      return requireMap(body).str('message');
    });
  }
}
