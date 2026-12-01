import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/pickups/data/repositories/pickup_repository_impl.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late PickupRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = PickupRepositoryImpl(client);
  });

  group('PickupRepositoryImpl', () {
    test('getPickups gọi GET /pickups với studentId', () async {
      when(
        () => client.get(
          ApiEndpoints.pickups,
          query: {'studentId': 's1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {
              '_id': 'p1',
              'studentId': 's1',
              'pickupDate': '2026-11-30',
              'status': 'scheduled',
              'picker': {'pickerId': 'pk1', 'fullName': 'Mẹ'},
            },
          ],
        },
      );

      final result = await repo.getPickups(studentId: 's1');
      expect(result.valueOrNull!.single.id, 'p1');
    });

    test('directHandover trả ConflictFailure khi server 409', () async {
      when(
        () => client.post(ApiEndpoints.directHandover, body: any(named: 'body')),
      ).thenThrow(const AppException(ConflictFailure(message: 'Học sinh đang được điểm danh Vắng mặt')));

      final result = await repo.directHandover(
        const DirectHandoverParams(studentId: 's1', pickupDate: '2026-11-30', pickerId: 'pk1'),
      );
      expect(result.failureOrNull, isA<ConflictFailure>());
    });

    test('confirmPickup trả TimeoutFailure khi timeout', () async {
      when(
        () => client.patch(ApiEndpoints.pickupConfirm('p1'), body: any(named: 'body')),
      ).thenThrow(const AppException(TimeoutFailure(isMutation: true)));

      final result = await repo.confirmPickup(const ConfirmPickupParams(pickupId: 'p1'));
      expect(result.failureOrNull, isA<TimeoutFailure>());
    });

    test('undoHandover gửi reason và trả thông điệp từ server', () async {
      when(
        () => client.post(ApiEndpoints.pickupUndo('p1'), body: {'reason': 'Bấm nhầm trẻ'}),
      ).thenAnswer((_) async => {'success': true, 'message': 'Đã hoàn tác'});

      final result = await repo.undoHandover(pickupId: 'p1', reason: 'Bấm nhầm trẻ');
      expect(result.valueOrNull, 'Đã hoàn tác');
    });

    test('cancelPickup gửi reason qua PATCH', () async {
      when(
        () => client.patch(ApiEndpoints.pickupCancel('p1'), body: {'reason': 'Đổi kế hoạch'}),
      ).thenAnswer((_) async => {'success': true, 'message': 'Đã hủy'});

      final result = await repo.cancelPickup(pickupId: 'p1', reason: 'Đổi kế hoạch');
      expect(result.valueOrNull, 'Đã hủy');
    });
  });
}
