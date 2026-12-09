import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/chat/data/repositories/chat_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late ChatRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = ChatRepositoryImpl(client);
  });

  group('ChatRepositoryImpl', () {
    test('getConversations trả về ConversationPage kèm hasMore', () async {
      when(() => client.get(ApiEndpoints.conversations, query: {'page': 1, 'limit': 20}, cancellation: null))
          .thenAnswer(
            (_) async => {
              'data': [
                {
                  '_id': 'c1',
                  'otherUser': {
                    '_id': 't1',
                    'username': 'teacher',
                    'profile': {'fullName': 'Cô Mai'},
                  },
                  'student': {'_id': 's1', 'fullName': 'Bé Hân', 'className': 'Mầm 1'},
                  'unreadCount': 1,
                },
              ],
              'pagination': {'page': 1, 'limit': 20, 'total': 25, 'totalPages': 2},
            },
          );

      final res = await repo.getConversations();
      expect(res.isSuccess, isTrue);
      expect(res.valueOrNull!.items, hasLength(1));
      expect(res.valueOrNull!.hasMore, isTrue);
    });

    test('getConversations chuyển AppException thành Failure', () async {
      when(() => client.get(ApiEndpoints.conversations, query: {'page': 1, 'limit': 20}, cancellation: null))
          .thenThrow(const AppException(NetworkFailure()));

      final res = await repo.getConversations();
      expect(res.failureOrNull, const NetworkFailure());
    });

    test('openConversation trả ID hoặc MalformedResponseFailure khi thiếu _id', () async {
      when(() => client.post(ApiEndpoints.conversations, body: {'userId': 't1', 'studentId': 's1'})).thenAnswer(
        (_) async => {
          'data': {'_id': 'c99'},
        },
      );

      final ok = await repo.openConversation(userId: 't1', studentId: 's1');
      expect(ok.valueOrNull, 'c99');

      when(() => client.post(ApiEndpoints.conversations, body: {'userId': 't1', 'studentId': 's2'}))
          .thenAnswer((_) async => {'data': <String, Object?>{}});

      final bad = await repo.openConversation(userId: 't1', studentId: 's2');
      expect(bad.failureOrNull, isA<MalformedResponseFailure>());
    });

    test('getMessages truyền cursor before và đọc hasMore', () async {
      when(
        () => client.get(
          ApiEndpoints.conversationMessages('c1'),
          query: {'limit': 30, 'before': 'm10'},
          cancellation: null,
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'm9', 'senderId': 'u1', 'body': 'Tin cũ'},
          ],
          'hasMore': true,
        },
      );

      final res = await repo.getMessages('c1', before: 'm10');
      expect(res.valueOrNull!.items.single.id, 'm9');
      expect(res.valueOrNull!.hasMore, isTrue);
    });

    test('sendMessage, editMessage, deleteMessage, markRead gọi đúng endpoint', () async {
      when(() => client.post(ApiEndpoints.conversationMessages('c1'), body: {'body': 'Xin chào'})).thenAnswer(
        (_) async => {
          'data': {'_id': 'm1', 'senderId': 'u1', 'body': 'Xin chào'},
        },
      );
      when(() => client.patch(ApiEndpoints.conversationMessage('c1', 'm1'), body: {'body': 'Xin chào cô'})).thenAnswer(
        (_) async => {
          'data': {'_id': 'm1', 'senderId': 'u1', 'body': 'Xin chào cô', 'edited': true},
        },
      );
      when(() => client.delete(ApiEndpoints.conversationMessage('c1', 'm1'))).thenAnswer(
        (_) async => {
          'data': {'_id': 'm1', 'senderId': 'u1', 'body': '', 'deleted': true},
        },
      );
      when(() => client.patch(ApiEndpoints.conversationRead('c1'), body: {'upTo': 'm1'}))
          .thenAnswer((_) async => {'success': true, 'unreadCount': 0});

      expect((await repo.sendMessage('c1', 'Xin chào')).valueOrNull!.id, 'm1');
      expect((await repo.editMessage('c1', 'm1', 'Xin chào cô')).valueOrNull!.edited, isTrue);
      expect((await repo.deleteMessage('c1', 'm1')).valueOrNull!.deleted, isTrue);
      expect((await repo.markRead('c1', upTo: 'm1')).valueOrNull, 0);
    });
  });
}
