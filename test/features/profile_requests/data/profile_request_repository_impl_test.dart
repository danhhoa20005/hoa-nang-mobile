import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/profile_requests/data/repositories/profile_request_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late ProfileRequestRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = ProfileRequestRepositoryImpl(client);
  });

  group('ProfileRequestRepositoryImpl', () {
    test('getRequests truyền studentId và trả danh sách', () async {
      when(
        () => client.get(
          ApiEndpoints.profileChangeRequests,
          query: {'studentId': 's1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {
              '_id': 'r1',
              'studentId': 's1',
              'studentName': 'Bé A',
              'changes': {'address': 'Mới'},
              'status': 'pending',
            },
          ],
        },
      );

      final result = await repo.getRequests(studentId: 's1');
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.single.id, 'r1');
    });

    test('createRequest gửi đúng body và map lỗi 409 ConflictFailure', () async {
      when(
        () => client.post(
          ApiEndpoints.profileChangeRequests,
          body: {
            'studentId': 's1',
            'changes': {'address': 'Mới'},
          },
          cancellation: any(named: 'cancellation'),
        ),
      ).thenThrow(const AppException(ConflictFailure(message: 'Đang có yêu cầu chờ duyệt')));

      final result = await repo.createRequest(studentId: 's1', changes: const {'address': 'Mới'});
      expect(result.failureOrNull, isA<ConflictFailure>());
    });
  });
}
