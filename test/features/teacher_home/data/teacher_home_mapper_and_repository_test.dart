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
    test('đọc đúng shape tất cả endpoint dashboard giáo viên (bao gồm todayCareOverview & summary fallback)', () {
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
      expect(overview.hasExactHeadcount, isTrue);

      final pickupSummaryOnly = TeacherHomeMapper.pickupOverview({
        'summary': {'totalStudents': 20, 'presentCount': 16, 'departedCount': 10, 'waitingCount': 6},
      });
      expect(pickupSummaryOnly.departedCount, 10);
      expect(pickupSummaryOnly.waitingCount, 6);

      final care = TeacherHomeMapper.todayCareOverview(
        [
          {'_id': 'cr-other-class', 'classroomId': 'c2', 'reportDate': '2026-11-30', 'activities': 'Lớp khác'},
          {'_id': 'cr-yesterday', 'classroomId': 'c1', 'reportDate': '2026-11-29', 'activities': 'Hôm qua'},
          {
            '_id': 'cr-today',
            'classroomId': {'_id': 'c1', 'name': 'Mầm 1'},
            // 2026-11-29T18:30:00Z = 01:30 ngày 2026-11-30 theo giờ trường VN (UTC+7).
            'reportDate': '2026-11-29T18:30:00.000Z',
            'activities': 'Tạo hình lá cây',
            'meals': 'Đa số bé ăn hết suất',
            'sleep': 'Ngủ sâu giấc',
            'health': '',
            'recordedByName': 'Cô Lan',
            'sentAt': '2026-11-30T08:45:00.000Z',
            'studentNotes': [
              {'studentId': 's1', 'note': 'Bé ăn chậm'},
              {'studentId': 's2', 'note': '   '},
            ],
          },
        ],
        classroomId: 'c1',
        dateKey: '2026-11-30',
      );
      expect(care.hasSentClassReport, isTrue);
      expect(care.filledCommonCount, 3);
      expect(care.studentNotesCount, 1);
      expect(care.recordedByName, 'Cô Lan');
      expect(care.sentAt, DateTime.parse('2026-11-30T08:45:00.000Z'));

      final unsentCare = TeacherHomeMapper.todayCareOverview(
        [
          {'_id': 'cr-old', 'classroomId': 'c1', 'reportDate': '2026-11-28', 'meals': 'Cũ'},
        ],
        classroomId: 'c1',
        dateKey: '2026-11-30',
      );
      expect(unsentCare.hasSentClassReport, isFalse);
      expect(unsentCare.filledCommonCount, 0);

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

    test('T-01: pickupOverview phân hoạch trực tiếp roster — 1 đã về + 24 chưa ĐD KHÔNG BAO GIỜ hoàn tất', () {
      final rosterWithUnmarked = <Map<String, Object?>>[
        {'studentId': 's1', 'attendanceStatus': 'present', 'isPresentToday': true, 'departed': true},
        for (var i = 2; i <= 25; i++)
          {'studentId': 's$i', 'attendanceStatus': 'unmarked', 'isPresentToday': false, 'departed': false},
      ];
      final partial = TeacherHomeMapper.pickupOverview({
        'summary': {'totalStudents': 25, 'presentCount': 1, 'departedCount': 1, 'waitingCount': 0},
        'roster': rosterWithUnmarked,
      });
      expect(partial.totalStudents, 25);
      expect(partial.presentCount, 1);
      expect(partial.departedCount, 1);
      expect(partial.waitingCount, 0);
      expect(partial.unmarkedCount, 24);
      expect(partial.isAllHandedOver, isFalse);

      // Lớp rỗng 0 bé và lớp vắng toàn bộ đều KHÔNG được báo isAllHandedOver == true.
      final emptyClass = TeacherHomeMapper.pickupOverview({'roster': <Object?>[]});
      expect(emptyClass.totalStudents, 0);
      expect(emptyClass.isAllHandedOver, isFalse);

      final allAbsent = TeacherHomeMapper.pickupOverview({
        'roster': [
          {'studentId': 's1', 'attendanceStatus': 'absent', 'departed': false},
          {'studentId': 's2', 'attendanceStatus': 'absent_permission', 'departed': false},
        ],
      });
      expect(allAbsent.totalStudents, 2);
      expect(allAbsent.presentCount, 0);
      expect(allAbsent.absentCount, 2);
      expect(allAbsent.unmarkedCount, 0);
      expect(allAbsent.isAllHandedOver, isFalse);

      // Tất cả trẻ có mặt đã bàn giao và không còn trẻ chưa điểm danh -> isAllHandedOver == true.
      final allDone = TeacherHomeMapper.pickupOverview({
        'roster': [
          {'studentId': 's1', 'attendanceStatus': 'present', 'isPresentToday': true, 'departed': true},
          {'studentId': 's2', 'attendanceStatus': 'late', 'isPresentToday': true, 'departed': true},
          {'studentId': 's3', 'attendanceStatus': 'absent_permission', 'isPresentToday': false, 'departed': false},
        ],
      });
      expect(allDone.totalStudents, 3);
      expect(allDone.presentCount, 2);
      expect(allDone.departedCount, 2);
      expect(allDone.waitingCount, 0);
      expect(allDone.unmarkedCount, 0);
      expect(allDone.absentCount, 1);
      expect(allDone.isAllHandedOver, isTrue);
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
          ApiEndpoints.careReports,
          query: {'classroomId': 'c1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'cr1',
              'classroomId': 'c1',
              'dateKey': '2026-11-30',
              'meals': 'Ăn ngon miệng',
              'sleep': 'Ngủ đủ giấc',
              'recordedByName': 'Cô Mai',
            },
          ],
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
      final care = (await repo.getTodayCareOverview('c1', dateKey: '2026-11-30')).valueOrNull!;
      expect(care.hasSentClassReport, isTrue);
      expect(care.filledCommonCount, 2);
      expect((await repo.getPickupOverview('c1', dateKey: '2026-11-30')).valueOrNull?.waitingCount, 7);
      expect((await repo.getPendingLeaves('c1')).valueOrNull, hasLength(1));
      expect((await repo.getDietaryAlerts('c1')).valueOrNull?.count, 0);
      expect((await repo.getOperationalAlerts()).valueOrNull, isEmpty);
    });

    test('T-02: getAttendanceClassOverview dựng sĩ số từ /attendance + /students mà KHÔNG gọi /reports/*', () async {
      when(
        () => client.get(
          ApiEndpoints.attendanceByClass('c1'),
          query: {'date': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'studentId': 's1', 'status': 'present'},
            {'studentId': 's2', 'status': 'late'},
            {'studentId': 's3', 'status': 'absent_permission'},
          ],
        },
      );
      when(
        () => client.get(
          ApiEndpoints.students,
          query: {'classroomId': 'c1', 'page': 1, 'limit': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 's1', 'fullName': 'Bé 1'},
          ],
          'pagination': {'page': 1, 'limit': 1, 'total': 20, 'totalPages': 20},
        },
      );

      final exact = (await repo.getAttendanceClassOverview(
        'c1',
        dateKey: '2026-11-30',
        canReadStudents: true,
        className: 'Mầm 1',
      )).valueOrNull!;
      expect(exact.totalStudents, 20);
      expect(exact.present, 1);
      expect(exact.late, 1);
      expect(exact.absentPermission, 1);
      expect(exact.notRecordedCount, 17);
      expect(exact.hasExactHeadcount, isTrue);

      clearInteractions(client);
      when(
        () => client.get(
          ApiEndpoints.attendanceByClass('c1'),
          query: {'date': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'studentId': 's1', 'status': 'present'},
            {'studentId': 's2', 'status': 'absent'},
          ],
        },
      );

      final recordedOnly = (await repo.getAttendanceClassOverview(
        'c1',
        dateKey: '2026-11-30',
        canReadStudents: false,
      )).valueOrNull!;
      expect(recordedOnly.recordedCount, 2);
      expect(recordedOnly.hasExactHeadcount, isFalse);
      expect(recordedOnly.notRecordedCount, 0);
      verifyNever(
        () => client.get(
          ApiEndpoints.students,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      );
      verifyNever(() => client.get(ApiEndpoints.classReport('c1'), cancellation: any(named: 'cancellation')));
      verifyNever(() => client.get(ApiEndpoints.dashboard, cancellation: any(named: 'cancellation')));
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
