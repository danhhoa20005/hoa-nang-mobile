import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcements_repository.dart';
import '../mappers/announcements_mapper.dart';

/// Triển khai [AnnouncementsRepository] qua `/class-communication/announcements`.
class AnnouncementsRepositoryImpl implements AnnouncementsRepository {
  const AnnouncementsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<Announcement>>> getAnnouncements({String? classroomId, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.announcements,
        query: {if (classroomId != null && classroomId.isNotEmpty) 'classroomId': classroomId},
        cancellation: cancellation,
      );
      return requireDataList(body).map(AnnouncementsMapper.item).toList(growable: false);
    });
  }

  @override
  Future<Result<Announcement>> createAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  }) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.announcements,
        body: {'classroomId': classroomId, 'title': title, 'content': content},
      );
      return AnnouncementsMapper.item(requireDataMap(body));
    });
  }

  @override
  Future<Result<Set<String>>> getCareReportDateKeys({required String classroomId, Cancellation? cancellation}) {
    return guardResult(() async {
      final trimmed = classroomId.trim();
      if (trimmed.isEmpty) return const <String>{};
      final body = await _client.get(
        ApiEndpoints.careReports,
        query: {'classroomId': trimmed},
        cancellation: cancellation,
      );
      return AnnouncementsMapper.careReportDateKeys(requireDataList(body));
    });
  }
}
