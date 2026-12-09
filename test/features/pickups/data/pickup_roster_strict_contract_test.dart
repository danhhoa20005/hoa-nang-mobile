import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/pickups/data/mappers/pickup_mapper.dart';
import 'package:school_mobile/features/pickups/data/repositories/pickup_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

Map<String, Object?> _validRosterPayload({
  Object? classroom = const {'_id': 'c1', 'name': 'Lớp Mầm 1'},
  Object? pickupDate = '2026-12-08',
  Object? roster = #useDefault,
}) => {
  'success': true,
  'data': {
    if (classroom != #omit) 'classroom': classroom,
    if (pickupDate != #omit) 'pickupDate': pickupDate,
    if (roster != #omit)
      'roster': identical(roster, #useDefault)
          ? [
              {
                'studentId': 's1',
                'fullName': 'Bé Gia Hân',
                'attendanceStatus': 'present',
                'isPresentToday': true,
                'scheduledPickup': {
                  '_id': 'sp1',
                  'studentId': 's1',
                  'pickupDate': '2026-12-08',
                  'classroomId': 'c1',
                  'status': 'scheduled',
                  'picker': {'pickerId': 'pk1', 'fullName': 'Mẹ Ngọc'},
                },
              },
            ]
          : roster,
  },
};

void main() {
  late _MockApiClient client;
  late PickupRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = PickupRepositoryImpl(client);
  });

  group('HN9-006 — Strict Pickup Roster Scope & Linkage Contract', () {
    test('chấp nhận payload hợp lệ khớp đúng classroomId, pickupDate và liên kết scheduled/confirmedPickup', () async {
      when(
        () => client.get(
          ApiEndpoints.pickupRoster('c1'),
          query: {'pickupDate': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => _validRosterPayload());

      final res = await repo.getClassRoster(classroomId: 'c1', pickupDate: '2026-12-08');
      expect(res.isSuccess, isTrue);
      expect(res.valueOrNull?.classroomId, 'c1');
      expect(res.valueOrNull?.pickupDate, '2026-12-08');
      expect(res.valueOrNull?.roster.single.studentId, 's1');
      expect(res.valueOrNull?.roster.single.scheduledPickup?.id, 'sp1');
    });

    test('từ chối pickupDate yêu cầu sai định dạng yyyy-MM-dd trước khi gọi mạng', () async {
      for (final badDate in const ['', '   ', '08/12/2026', '2026-2-8', '2026-02-31', '2026-13-01']) {
        final res = await repo.getClassRoster(classroomId: 'c1', pickupDate: badDate);
        expect(res.failureOrNull, isA<ValidationFailure>(), reason: 'badDate="$badDate" phải bị chặn');
      }
      verifyZeroInteractions(client);
    });

    test('từ chối thiếu classroom, classroom._id rỗng hoặc classroom._id lệch targetClassId', () async {
      final invalidCases = <Map<String, Object?>>[
        _validRosterPayload(classroom: #omit),
        _validRosterPayload(classroom: null),
        _validRosterPayload(classroom: 'c1'),
        _validRosterPayload(classroom: const {'name': 'Lớp Mầm 1'}),
        _validRosterPayload(classroom: const {'_id': '   ', 'name': 'Lớp Mầm 1'}),
        _validRosterPayload(classroom: const {'_id': 'c2-other-class', 'name': 'Lớp Chồi 2'}),
      ];

      for (final payload in invalidCases) {
        when(
          () => client.get(
            ApiEndpoints.pickupRoster('c1'),
            query: {'pickupDate': '2026-12-08'},
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => payload);

        final res = await repo.getClassRoster(classroomId: 'c1', pickupDate: '2026-12-08');
        expect(res.failureOrNull, isA<MalformedResponseFailure>());
      }
    });

    test('từ chối thiếu pickupDate, pickupDate sai định dạng hoặc lệch ngày yêu cầu', () async {
      final invalidDates = <Object?>[#omit, null, '', '   ', 20261208, 'not-a-date', '2026-02-31', '2026-12-07'];

      for (final rawDate in invalidDates) {
        when(
          () => client.get(
            ApiEndpoints.pickupRoster('c1'),
            query: {'pickupDate': '2026-12-08'},
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => _validRosterPayload(pickupDate: rawDate));

        final res = await repo.getClassRoster(classroomId: 'c1', pickupDate: '2026-12-08');
        expect(res.failureOrNull, isA<MalformedResponseFailure>(), reason: 'pickupDate=$rawDate phải fail-closed');
      }
    });

    test('từ chối thiếu key roster, roster == null hoặc roster không phải List', () async {
      for (final badRoster in <Object?>[#omit, null, 'not-a-list', const <String, Object?>{}, 123]) {
        when(
          () => client.get(
            ApiEndpoints.pickupRoster('c1'),
            query: {'pickupDate': '2026-12-08'},
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => _validRosterPayload(roster: badRoster));

        final res = await repo.getClassRoster(classroomId: 'c1', pickupDate: '2026-12-08');
        expect(res.failureOrNull, isA<MalformedResponseFailure>(), reason: 'roster=$badRoster phải fail-closed');
      }
    });

    test('từ chối phần tử roster thiếu/rỗng studentId hoặc trùng lặp studentId (không lọc bỏ im lặng)', () {
      expect(
        () => PickupMapper.classRoster({
          'classroom': {'_id': 'c1', 'name': 'Mầm 1'},
          'pickupDate': '2026-12-08',
          'roster': [
            {'studentId': 's1', 'fullName': 'Bé A'},
            {'studentId': '   ', 'fullName': 'Bé Thiếu Mã'},
          ],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => PickupMapper.classRoster({
          'classroom': {'_id': 'c1', 'name': 'Mầm 1'},
          'pickupDate': '2026-12-08',
          'roster': [
            {'studentId': 's1', 'fullName': 'Bé A'},
            {'studentId': 's1', 'fullName': 'Bé Trùng Mã'},
          ],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });

    test(
      'từ chối scheduledPickup và confirmedPickup sai kiểu, thiếu _id hoặc lệch studentId/pickupDate/classroomId',
      () {
        final brokenSubPickups = <Map<String, Object?>>[
          // scheduledPickup không phải Map
          {'studentId': 's1', 'fullName': 'Bé A', 'scheduledPickup': 'sp-id-only'},
          // scheduledPickup thiếu _id/id
          {
            'studentId': 's1',
            'fullName': 'Bé A',
            'scheduledPickup': {'studentId': 's1', 'status': 'scheduled'},
          },
          // scheduledPickup gắn nhầm studentId của bé khác
          {
            'studentId': 's1',
            'fullName': 'Bé A',
            'scheduledPickup': {'_id': 'sp1', 'studentId': 's2-other-child', 'status': 'scheduled'},
          },
          // scheduledPickup gắn nhầm ngày cũ
          {
            'studentId': 's1',
            'fullName': 'Bé A',
            'scheduledPickup': {'_id': 'sp1', 'studentId': 's1', 'pickupDate': '2026-12-07', 'status': 'scheduled'},
          },
          // scheduledPickup gắn nhầm lớp khác
          {
            'studentId': 's1',
            'fullName': 'Bé A',
            'scheduledPickup': {'_id': 'sp1', 'studentId': 's1', 'classroomId': 'c2-other', 'status': 'scheduled'},
          },
          // confirmedPickup không phải Map
          {'studentId': 's1', 'fullName': 'Bé A', 'confirmedPickup': 999},
          // confirmedPickup thiếu _id/id
          {
            'studentId': 's1',
            'fullName': 'Bé A',
            'confirmedPickup': {'studentId': 's1', 'status': 'confirmed'},
          },
          // confirmedPickup gắn nhầm studentId của bé khác
          {
            'studentId': 's1',
            'fullName': 'Bé A',
            'confirmedPickup': {'_id': 'cp1', 'studentId': 's9-wrong-child', 'status': 'confirmed'},
          },
          // confirmedPickup gắn nhầm ngày khác
          {
            'studentId': 's1',
            'fullName': 'Bé A',
            'confirmedPickup': {'_id': 'cp1', 'studentId': 's1', 'pickupDate': '2026-12-01', 'status': 'confirmed'},
          },
          // confirmedPickup gắn nhầm lớp khác
          {
            'studentId': 's1',
            'fullName': 'Bé A',
            'confirmedPickup': {
              '_id': 'cp1',
              'studentId': 's1',
              'classroomId': {'_id': 'c99'},
              'status': 'confirmed',
            },
          },
        ];

        for (final badItem in brokenSubPickups) {
          expect(
            () => PickupMapper.classRoster({
              'classroom': {'_id': 'c1', 'name': 'Mầm 1'},
              'pickupDate': '2026-12-08',
              'roster': [badItem],
            }),
            throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
            reason: 'badItem=$badItem phải ném MalformedResponseFailure',
          );
        }
      },
    );
  });
}
