import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/guard_ops/data/repositories/guard_ops_repository_impl.dart';

class _Api extends Mock implements ApiClient {}

Map<String, Object?> _validRoster() => {
  'classroom': {'_id': 'class-a', 'name': 'Synthetic class'},
  'pickupDate': '2026-12-09',
  'roster': [
    {
      'studentId': 'student-a',
      'fullName': 'Synthetic student',
      'scheduledPickup': {
        '_id': 'pickup-a',
        'studentId': 'student-a',
        'classroomId': 'class-a',
        'pickupDate': '2026-12-09',
      },
      'pickerOptions': <Object?>[],
    },
  ],
};

void main() {
  late _Api api;
  late GuardOpsRepositoryImpl repository;
  late Map<String, Object?> payload;

  setUp(() {
    api = _Api();
    repository = GuardOpsRepositoryImpl(api);
    payload = _validRoster();
    when(() => api.get(ApiEndpoints.pickupRoster('class-a'), query: any(named: 'query')))
        .thenAnswer((_) async => {'data': payload});
  });

  Future<void> expectMalformed() async {
    final result = await repository.getPickupRoster(classroomId: 'class-a', pickupDate: '2026-12-09');
    expect(result.failureOrNull, isA<MalformedResponseFailure>());
  }

  test('valid guard roster retains class/date/student linkage', () async {
    final result = await repository.getPickupRoster(classroomId: 'class-a', pickupDate: '2026-12-09');
    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull!.items.single.scheduledPickup!.studentId, 'student-a');
  });

  test('empty class or invalid requested date never reaches the network', () async {
    for (final args in [('', '2026-12-09'), ('class-a', '2026-02-30'), ('class-a', 'yesterday')]) {
      final result = await repository.getPickupRoster(classroomId: args.$1, pickupDate: args.$2);
      expect(result.failureOrNull, isA<ValidationFailure>());
    }
    verifyNever(() => api.get(any(), query: any(named: 'query')));
  });

  for (final value in [
    null,
    <String, Object?>{},
    {'_id': ''},
    {'_id': 'class-b'},
  ]) {
    test('reject missing/empty/wrong classroom: $value', () async {
      payload['classroom'] = value;
      await expectMalformed();
    });
  }

  for (final value in [null, '', '2026-02-30', '2026-12-08', 9]) {
    test('reject missing/invalid/wrong pickupDate: $value', () async {
      payload['pickupDate'] = value;
      await expectMalformed();
    });
  }

  test('missing roster cannot become a valid empty classroom', () async {
    payload.remove('roster');
    await expectMalformed();
  });

  for (final value in [
    null,
    'invalid',
    [1],
  ]) {
    test('reject malformed roster list: $value', () async {
      payload['roster'] = value;
      await expectMalformed();
    });
  }

  test('reject blank and duplicate student IDs', () async {
    payload['roster'] = [
      {'studentId': '   '},
    ];
    await expectMalformed();
    payload['roster'] = [
      {'studentId': 'student-a'},
      {'studentId': 'student-a'},
    ];
    await expectMalformed();
  });

  for (final key in ['scheduledPickup', 'confirmedPickup']) {
    test('reject $key with wrong shape or cross-student/date/class linkage', () async {
      for (final nested in <Object?>[
        'invalid',
        <String, Object?>{},
        {'_id': 'pickup-a', 'studentId': 'student-b'},
        {'_id': 'pickup-a', 'studentId': 'student-a', 'pickupDate': '2026-12-08'},
        {'_id': 'pickup-a', 'studentId': 'student-a', 'classroomId': 'class-b'},
      ]) {
        payload['roster'] = [
          {'studentId': 'student-a', key: nested},
        ];
        await expectMalformed();
      }
    });
  }

  test('reject contradictory confirmed pickup IDs', () async {
    payload['roster'] = [
      {
        'studentId': 'student-a',
        'confirmedPickupId': 'pickup-b',
        'confirmedPickup': {'_id': 'pickup-a', 'studentId': 'student-a'},
      },
    ];
    await expectMalformed();
  });
}
