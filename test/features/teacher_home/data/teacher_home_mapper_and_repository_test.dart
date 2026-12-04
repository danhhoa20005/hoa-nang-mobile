import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/teacher_home/data/mappers/teacher_home_mapper.dart';
import 'package:school_mobile/features/teacher_home/data/repositories/teacher_home_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('TeacherHomeMapper', () {
    test('đọc đúng shape tất cả 6 endpoint dashboard giáo viên', () {
      expect(TeacherHomeMapper.unreadCount({'success': true, 'data': <Object?>[], 'unread': 4}), 4);

      final overview = TeacherHomeMapper.classOverview({
        'className': 'Mầm 1',
        'totalStudents': 20,
        'present': 14,
        'late': 2,
        'absent': 1,
        'absentPermission': 1,
      });
      expect(overview.totalStudents, 20);
      expect(overview.absentPermission, 1);
      expect(overview.notRecordedCount, 2);

      final pickup = TeacherHomeMapper.pickupOverview({
        'summary': {'totalStudents': 20, 'presentCount': 16, 'departedCount': 10, 'waitingCount': 6},
        'roster': <Object?>[],
      });
      expect(pickup.departedCount, 10);
      expect(pickup.waitingCount, 6);

      final leaves = TeacherHomeMapper.pendingLeaves([
        {
          '_id': 'l1',
          'studentName': 'Bé Gia Hân',
          'classroomId': {'_id': 'c1', 'name': 'Mầm 1'},
          'startDate': '2026-12-01',
          'endDate': '2026-12-02',
          'reason': 'Bé sốt nhẹ',
        },
        {
          '_id': 'l2',
          'studentName': 'Bé Lớp Khác',
          'classroomId': 'c2',
          'startDate': '2026-12-01',
          'endDate': '2026-12-01',
          'reason': 'Về quê',
        },
      ], classroomId: 'c1');
      expect(leaves, hasLength(1));
      expect(leaves.single.id, 'l1');

      final dietary = TeacherHomeMapper.dietaryAlerts({
        'success': true,
        'classroomName': 'Mầm 1',
        'count': 1,
        'blockedAllergens': ['peanut', 'seafood'],
        'data': [
          {
            'studentId': 's1',
            'studentName': 'Bé Gia Hân',
            'allergies': [
              {'allergen': 'Đậu phộng', 'severity': 'high', 'note': 'Nặng'},
              'Sữa bò',
            ],
            'medicalNote': 'Hen nhẹ',
          },
        ],
      });
      expect(dietary.count, 1);
      expect(dietary.blockedAllergens, ['peanut', 'seafood']);
      expect(dietary.alerts.single.allergens, ['Đậu phộng — Nặng', 'Sữa bò']);

      final alerts = TeacherHomeMapper.operationalAlerts({
        'operationalAlerts': [
          {
            'key': 'att-missing',
            'severity': 'warning',
            'type': 'attendance',
            'title': 'Còn 2 bé chưa điểm danh',
            'message': 'Đã điểm danh 18/20 bé.',
            'link': '/attendance',
          },
        ],
      });
      expect(alerts, hasLength(1));
      expect(alerts.single.title, 'Còn 2 bé chưa điểm danh');
    });

    test('DATA-02: dietaryAlerts ném MalformedResponseFailure khi data thiếu hoặc sai kiểu', () {
      expect(
        () => TeacherHomeMapper.dietaryAlerts({'success': true, 'data': null}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => TeacherHomeMapper.dietaryAlerts({'success': true, 'data': 'bad'}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });
  });

  group('TeacherHomeRepositoryImpl', () {
    late _MockApiClient client;
    late TeacherHomeRepositoryImpl repo;

    setUp(() {
      client = _MockApiClient();
      repo = TeacherHomeRepositoryImpl(client);
    });

    test('gọi đúng endpoint/query và trả dữ liệu chuẩn', () async {
      when(
        () => client.get(
          ApiEndpoints.notifications,
          query: {'limit': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'unread': 3, 'data': <Object?>[]});
      when(() => client.get(ApiEndpoints.classReport('c1'), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'className': 'Mầm 1', 'totalStudents': 15, 'present': 12},
        },
      );
      when(
        () => client.get(
          ApiEndpoints.pickupRoster('c1'),
          query: {'pickupDate': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'summary': {'totalStudents': 15, 'presentCount': 12, 'departedCount': 5, 'waitingCount': 7},
          },
        },
      );
      when(
        () => client.get(
          ApiEndpoints.leaveRequests,
          query: {'status': 'pending'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'l1',
              'studentName': 'Bé A',
              'classroomId': 'c1',
              'startDate': '2026-12-01',
              'endDate': '2026-12-01',
              'reason': 'Ốm',
            },
          ],
        },
      );
      when(() => client.get(ApiEndpoints.dietaryAlerts('c1'), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {'classroomName': 'Mầm 1', 'count': 0, 'blockedAllergens': <Object?>[], 'data': <Object?>[]},
      );
      when(() => client.get(ApiEndpoints.dashboard, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'operationalAlerts': <Object?>[]},
        },
      );

      expect((await repo.getUnreadNotificationCount()).valueOrNull, 3);
      expect((await repo.getClassOverview('c1')).valueOrNull?.present, 12);
      expect((await repo.getPickupOverview('c1', dateKey: '2026-11-30')).valueOrNull?.waitingCount, 7);
      expect((await repo.getPendingLeaves('c1')).valueOrNull, hasLength(1));
      expect((await repo.getDietaryAlerts('c1')).valueOrNull?.count, 0);
      expect((await repo.getOperationalAlerts()).valueOrNull, isEmpty);
    });

    test('lỗi API trả Result.failure đúng loại (không nuốt thành rỗng)', () async {
      when(
        () => client.get(ApiEndpoints.classReport('c2'), cancellation: any(named: 'cancellation')),
      ).thenThrow(const AppException(ForbiddenFailure(message: 'Ngoài phạm vi')));

      final res = await repo.getClassOverview('c2');
      expect(res.failureOrNull, isA<ForbiddenFailure>());
    });
  });
}
