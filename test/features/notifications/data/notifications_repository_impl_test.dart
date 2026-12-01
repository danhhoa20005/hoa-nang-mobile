import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/notifications/data/repositories/notifications_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late NotificationsRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = NotificationsRepositoryImpl(client);
  });

  group('NotificationsRepositoryImpl', () {
    test('getNotifications đọc data, unread và pagination', () async {
      when(
        () => client.get(
          ApiEndpoints.notifications,
          query: {'page': 1, 'limit': 20, 'unread': 'true'},
          cancellation: null,
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {'_id': 'n1', 'title': 'Tiêu đề', 'message': 'Nội dung', 'isRead': false},
          ],
          'unread': 5,
          'pagination': {'page': 1, 'limit': 20, 'total': 25, 'totalPages': 2},
        },
      );

      final res = await repo.getNotifications(unreadOnly: true);
      expect(res.isSuccess, isTrue);
      expect(res.valueOrNull!.items.single.id, 'n1');
      expect(res.valueOrNull!.unreadCount, 5);
      expect(res.valueOrNull!.hasMore, isTrue);
    });

    test('markRead và markAllRead gọi đúng endpoint và báo lỗi nếu server thất bại', () async {
      when(() => client.patch(ApiEndpoints.notificationRead('n1'))).thenAnswer((_) async => {'success': true});
      when(() => client.patch(ApiEndpoints.notificationsReadAll)).thenThrow(const AppException(ServerFailure()));

      expect((await repo.markRead('n1')).isSuccess, isTrue);
      expect((await repo.markAllRead()).failureOrNull, const ServerFailure());
    });

    test('markAllRead từ chối HTTP 200 HTML bằng MalformedResponseFailure', () async {
      when(
        () => client.patch(ApiEndpoints.notificationsReadAll),
      ).thenAnswer((_) async => '<html><body>Captive Portal</body></html>');

      final res = await repo.markAllRead();
      expect(res.failureOrNull, isA<MalformedResponseFailure>());
    });
  });
}
