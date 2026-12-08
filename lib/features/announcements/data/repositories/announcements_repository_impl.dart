import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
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
    if (classroomId != null && classroomId.trim().isEmpty) {
      return Future.value(const Result.success(<Announcement>[]));
    }
    final targetClassId = classroomId?.trim();
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.announcements,
        query: {if (targetClassId != null && targetClassId.isNotEmpty) 'classroomId': targetClassId},
        cancellation: cancellation,
      );
      final items = requireDataList(body).map(AnnouncementsMapper.item).toList(growable: false);
      if (targetClassId != null && targetClassId.isNotEmpty) {
        for (final item in items) {
          if (item.classroomId.isNotEmpty && item.classroomId != targetClassId) {
            throw const AppException(ForbiddenFailure());
          }
        }
      }
      return items;
    });
  }

  @override
  Future<Result<Announcement>> createAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  }) {
    final targetClassId = classroomId.trim();
    if (targetClassId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'CLASSROOM_REQUIRED')));
    }
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.announcements,
        body: {'classroomId': targetClassId, 'title': title, 'content': content},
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
