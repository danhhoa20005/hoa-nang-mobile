import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/chat/data/repositories/chat_repository_impl.dart';

class _Client extends Mock implements ApiClient {}

void main() {
  for (final receipt in <Map<String, Object?>>[
    {'reportId': 'synthetic-report'},
    {
      'data': {'reportId': 'synthetic-report'},
    },
  ]) {
    test('documented reportId-only acknowledgment succeeds: $receipt', () async {
      final client = _Client();
      when(() => client.post(ApiEndpoints.chatReports, body: any(named: 'body'))).thenAnswer((_) async => receipt);
      final result = await ChatRepositoryImpl(
        client,
      ).reportMessage(conversationId: 'synthetic-conversation', messageId: 'synthetic-message', reason: 'harassment');
      expect(result.valueOrNull, isTrue);
      verify(() => client.post(ApiEndpoints.chatReports, body: any(named: 'body'))).called(1);
    });
  }

  for (final receipt in <Object?>[
    <String, Object?>{},
    <String, Object?>{'success': false},
    <String, Object?>{'success': 'true'},
    <String, Object?>{'success': null},
    for (final id in <Object?>[null, '', '   ', 42]) <String, Object?>{'reportId': id},
    for (final id in <Object?>[null, '', '   ', 42])
      <String, Object?>{
        'data': <String, Object?>{'reportId': id},
      },
    for (final success in <Object?>[false, null, 'true'])
      <String, Object?>{'success': success, 'reportId': 'synthetic-report'},
    for (final success in <Object?>[false, null, 'true'])
      <String, Object?>{
        'success': success,
        'data': <String, Object?>{'reportId': 'synthetic-report'},
      },
    <String, Object?>{'_id': 'synthetic-report'},
    <String, Object?>{
      'data': <String, Object?>{'_id': 'synthetic-report'},
    },
    <String, Object?>{'success': true, 'reportId': null},
  ]) {
    test('BIZ-D05 rejects unacknowledged report receipt $receipt', () async {
      final client = _Client();
      when(() => client.post(ApiEndpoints.chatReports, body: any(named: 'body'))).thenAnswer((_) async => receipt);
      final result = await ChatRepositoryImpl(
        client,
      ).reportMessage(conversationId: 'synthetic-conversation', messageId: 'synthetic-message', reason: 'harassment');
      expect(result.failureOrNull, isA<MalformedResponseFailure>());
    });
  }
  test('BIZ-D05 valid boolean acknowledgment succeeds once', () async {
    final client = _Client();
    when(() => client.post(ApiEndpoints.chatReports, body: any(named: 'body')))
        .thenAnswer((_) async => <String, Object?>{'success': true});
    final result = await ChatRepositoryImpl(client)
        .reportMessage(conversationId: 'synthetic-conversation', messageId: 'synthetic-message', reason: 'harassment');
    expect(result.valueOrNull, isTrue);
    verify(() => client.post(ApiEndpoints.chatReports, body: any(named: 'body'))).called(1);
  });
  test('BIZ-D05 timeout never turns into acknowledgment or auto-retry', () async {
    final client = _Client();
    when(() => client.post(ApiEndpoints.chatReports, body: any(named: 'body')))
        .thenThrow(const AppException(TimeoutFailure(isMutation: true)));
    final result = await ChatRepositoryImpl(client)
        .reportMessage(conversationId: 'synthetic-conversation', messageId: 'synthetic-message', reason: 'harassment');
    expect(result.failureOrNull, isA<TimeoutFailure>());
    verify(() => client.post(ApiEndpoints.chatReports, body: any(named: 'body'))).called(1);
  });
}
