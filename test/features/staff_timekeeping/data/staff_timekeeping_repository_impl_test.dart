import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/staff_timekeeping/data/repositories/staff_timekeeping_repository_impl.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late StaffTimekeepingRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = StaffTimekeepingRepositoryImpl(client);
  });

  group('StaffTimekeepingRepositoryImpl', () {
    test('getMyTimekeeping thành công và trả lỗi khi AppException', () async {
      when(() => client.get(ApiEndpoints.myTimekeeping, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'records': <Object?>[], 'corrections': <Object?>[]},
        },
      );
      final ok = await repo.getMyTimekeeping();
      expect(ok.isSuccess, isTrue);

      when(
        () => client.get(ApiEndpoints.myTimekeeping, cancellation: any(named: 'cancellation')),
      ).thenThrow(const AppException(ServerFailure()));
      final err = await repo.getMyTimekeeping();
      expect(err.failureOrNull, isA<ServerFailure>());
    });

    test('submitCorrection gọi POST /timekeeping/corrections đúng payload', () async {
      when(
        () => client.post(
          ApiEndpoints.timekeepingCorrections,
          body: {
            'workDate': '2026-11-28',
            'adjustmentType': 'MISSING_CHECK_IN',
            'requestedTime': '07:30',
            'reason': 'Quên chấm',
          },
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            '_id': 'cor1',
            'adjustmentType': 'MISSING_CHECK_IN',
            'requestedTime': '07:30',
            'reason': 'Quên chấm',
            'status': 'PENDING',
          },
        },
      );

      final result = await repo.submitCorrection(
        const CorrectionRequestInput(
          workDate: '2026-11-28',
          adjustmentType: 'MISSING_CHECK_IN',
          requestedTime: '07:30',
          reason: ' Quên chấm ',
        ),
      );
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.status, 'pending');
    });

    test('respondTimesheet gửi kèm version (__v) theo yêu cầu backend', () async {
      when(
        () => client.patch(
          ApiEndpoints.timesheetRespond('ts1'),
          body: {'status': 'confirmed', 'note': '', 'version': 2},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'_id': 'ts1', 'period': '2026-10', 'totalWorkdays': 26, 'status': 'confirmed', '__v': 3},
        },
      );

      final result = await repo.respondTimesheet(id: 'ts1', status: 'confirmed', note: '', version: 2);
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.status, 'confirmed');
      expect(result.valueOrNull!.version, 3);
    });
  });
}
