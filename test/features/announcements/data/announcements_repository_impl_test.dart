import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/announcements/data/repositories/announcements_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late AnnouncementsRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = AnnouncementsRepositoryImpl(client);
  });

  group('AnnouncementsRepositoryImpl', () {
    test('getAnnouncements truyền classroomId khi có và ánh xạ danh sách', () async {
      when(() => client.get(ApiEndpoints.announcements, query: {'classroomId': 'cls1'}, cancellation: null)).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {'_id': 'a1', 'classroomId': 'cls1', 'className': 'Lớp Mầm 1', 'title': 'Thông báo', 'content': 'Chi tiết'},
          ],
        },
      );

      final res = await repo.getAnnouncements(classroomId: 'cls1');
      expect(res.valueOrNull, hasLength(1));
      expect(res.valueOrNull!.single.title, 'Thông báo');
    });

    test('createAnnouncement gửi POST và truyền lỗi AppException thành Failure', () async {
      when(
        () => client.post(
          ApiEndpoints.announcements,
          body: {'classroomId': 'cls1', 'title': 'Lịch học', 'content': 'Nội dung'},
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            '_id': 'a2',
            'classroomId': 'cls1',
            'className': 'Lớp Mầm 1',
            'title': 'Lịch học',
            'content': 'Nội dung',
          },
        },
      );

      final ok = await repo.createAnnouncement(classroomId: 'cls1', title: 'Lịch học', content: 'Nội dung');
      expect(ok.valueOrNull!.id, 'a2');

      when(
        () => client.post(ApiEndpoints.announcements, body: {'classroomId': 'cls2', 'title': 'A', 'content': 'B'}),
      ).thenThrow(const AppException(ForbiddenFailure()));

      final forbidden = await repo.createAnnouncement(classroomId: 'cls2', title: 'A', content: 'B');
      expect(forbidden.failureOrNull, const ForbiddenFailure());
    });
  });
}
