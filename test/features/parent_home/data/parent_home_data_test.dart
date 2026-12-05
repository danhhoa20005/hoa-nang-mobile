import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/parent_home/data/mappers/parent_home_mapper.dart';
import 'package:school_mobile/features/parent_home/data/repositories/parent_home_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('ParentHomeMapper', () {
    test('unreadCount đọc trường unread top-level và giới hạn không âm', () {
      expect(ParentHomeMapper.unreadCount({'success': true, 'data': <Object?>[], 'unread': 5}), 5);
      expect(ParentHomeMapper.unreadCount({'unread': -2}), 0);
      expect(ParentHomeMapper.unreadCount({'data': <Object?>[]}), 0);
    });

    test('todayAttendance tìm đúng bản ghi attendanceDateKey và đọc giờ đến/về', () {
      final result = ParentHomeMapper.todayAttendance([
        {'_id': 'a-old', 'attendanceDateKey': '2026-11-29', 'status': 'absent'},
        {
          '_id': 'a-today',
          'attendanceDateKey': '2026-11-30',
          'status': 'present',
          'checkInTime': '2026-11-30T00:35:00.000Z',
          'checkOutTime': '2026-11-30T09:30:00.000Z',
          'note': 'Bé ngoan',
          'recordedByName': 'Cô Mai',
        },
      ], '2026-11-30');

      expect(result, isNotNull);
      expect(result!.status, 'present');
      expect(result.checkInTime, isNotNull);
      expect(result.checkOutTime, isNotNull);
      expect(result.note, 'Bé ngoan');
      expect(ParentHomeMapper.todayAttendance(const [], '2026-11-30'), isNull);
    });

    test('todayCareReport lọc đúng dateKey hôm nay và khớp studentNotes của bé', () {
      final result = ParentHomeMapper.todayCareReport(
        [
          {
            '_id': 'c-1',
            'dateKey': '2026-11-30',
            'activities': 'Vẽ tranh',
            'meals': 'Ăn hết suất',
            'sleep': 'Ngủ ngoan 2 tiếng',
            'health': 'Tốt',
            'studentNotes': [
              {'studentId': 'stu-other', 'note': 'Lưu ý bé khác'},
              {
                'studentId': {'_id': 'stu-1'},
                'note': 'Bé ăn thêm nửa bát cơm',
              },
            ],
            'recordedByName': 'Cô Mai',
          },
        ],
        studentId: 'stu-1',
        todayKey: '2026-11-30',
      );

      expect(result, isNotNull);
      expect(result!.activities, 'Vẽ tranh');
      expect(result.privateNote, 'Bé ăn thêm nửa bát cơm');
      expect(ParentHomeMapper.todayCareReport(const [], studentId: 'stu-1', todayKey: '2026-11-30'), isNull);
    });

    test('todayMenu chọn đúng tuần, ưu tiên đúng lớp + published và đọc món chính theo dayOfWeek', () {
      // 2026-11-30 là Thứ Hai (monday)
      final monday = DateTime(2026, 11, 30);
      final menu = ParentHomeMapper.todayMenu(
        [
          {
            '_id': 'm-old',
            'classroomId': 'cls-1',
            'startDate': '2026-11-16T00:00:00.000Z',
            'endDate': '2026-11-22T00:00:00.000Z',
            'status': 'published',
            'days': [],
          },
          {
            '_id': 'm-curr',
            'classroomId': 'cls-1',
            'className': 'Lớp Mầm 1',
            'startDate': '2026-11-30T00:00:00.000Z',
            'endDate': '2026-12-06T00:00:00.000Z',
            'status': 'published',
            'days': [
              {
                'dayOfWeek': 'monday',
                'breakfast': {'dishName': 'Phở gà'},
                'lunch': {
                  'mainDish': {'dishName': 'Thịt kho trứng'},
                  'soupDish': {'dishName': 'Canh bí đỏ'},
                },
                'afternoonSnack': {'dishName': 'Sữa hạt óc chó'},
                'totalCalories': 850,
              },
            ],
          },
        ],
        classroomId: 'cls-1',
        today: monday,
      );

      expect(menu, isNotNull);
      expect(menu!.breakfast, 'Phở gà');
      expect(menu.lunch, 'Thịt kho trứng, Canh bí đỏ');
      expect(menu.afternoonSnack, 'Sữa hạt óc chó');
      expect(menu.totalCalories, 850);

      // Chủ nhật không có thực đơn tuần công bố -> null.
      final sunday = DateTime(2026, 12, 6);
      expect(ParentHomeMapper.todayMenu(const [], classroomId: 'cls-1', today: sunday), isNull);

      // C-04: Tuần đã công bố bao phủ hôm nay nhưng ngày hôm nay chưa có món -> trả TodayMenuSummary(isWeekPublished: true, hasDishes: false).
      final tuesday = DateTime(2026, 12, 1);
      final emptyDayInPublishedWeek = ParentHomeMapper.todayMenu(
        [
          {
            '_id': 'm-curr',
            'classroomId': 'cls-1',
            'className': 'Lớp Mầm 1',
            'startDate': '2026-11-30T00:00:00.000Z',
            'endDate': '2026-12-06T00:00:00.000Z',
            'status': 'published',
            'days': [
              {
                'dayOfWeek': 'monday',
                'breakfast': {'dishName': 'Phở gà'},
              },
            ],
          },
        ],
        classroomId: 'cls-1',
        today: tuesday,
      );
      expect(emptyDayInPublishedWeek, isNotNull);
      expect(emptyDayInPublishedWeek!.isWeekPublished, isTrue);
      expect(emptyDayInPublishedWeek.hasDishes, isFalse);
    });

    test('tuitionDue cộng dồn hóa đơn chưa paid/cancelled và chọn hạn gần nhất', () {
      final summary = ParentHomeMapper.tuitionDue([
        {
          '_id': '1',
          'totalAmount': 4300000,
          'paidAmount': 4300000,
          'status': 'paid',
          'dueDate': '2026-11-25T00:00:00Z',
        },
        {'_id': '2', 'totalAmount': 4000000, 'paidAmount': 0, 'status': 'cancelled', 'dueDate': '2026-11-10T00:00:00Z'},
        {
          '_id': '3',
          'totalAmount': 4500000,
          'paidAmount': 1500000,
          'status': 'partial',
          'dueDate': '2026-12-10T00:00:00Z',
        },
        {'_id': '4', 'totalAmount': 4300000, 'paidAmount': 0, 'status': 'unpaid', 'dueDate': '2026-12-05T00:00:00Z'},
      ]);

      expect(summary.totalInvoices, 4);
      expect(summary.unpaidCount, 2);
      expect(summary.totalRemaining, 7300000);
      expect(summary.nearestDueDate, DateTime.utc(2026, 12, 5));
      expect(summary.hasDue, isTrue);
    });

    test('announcements giới hạn tối đa 2 mục', () {
      final items = ParentHomeMapper.announcements([
        {'_id': '1', 'title': 'TB 1', 'content': 'C1', 'publishedAt': '2026-11-30T04:00:00Z'},
        {'_id': '2', 'title': 'TB 2', 'content': 'C2', 'publishedAt': '2026-11-29T04:00:00Z'},
        {'_id': '3', 'title': 'TB 3', 'content': 'C3', 'publishedAt': '2026-11-28T04:00:00Z'},
      ]);

      expect(items, hasLength(2));
      expect(items.map((e) => e.id), ['1', '2']);
    });
  });

  group('ParentHomeRepositoryImpl', () {
    late _MockApiClient client;
    late ParentHomeRepositoryImpl repository;

    setUp(() {
      client = _MockApiClient();
      repository = ParentHomeRepositoryImpl(client);
    });

    test('getUnreadNotifications gọi /notifications?limit=1', () async {
      when(
        () => client.get(
          ApiEndpoints.notifications,
          query: {'limit': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'success': true, 'data': <Object?>[], 'unread': 3});

      final res = await repository.getUnreadNotifications();
      expect(res.valueOrNull, 3);
    });

    test('getTodayCareReport bỏ qua gọi mạng khi classroomId rỗng', () async {
      final res = await repository.getTodayCareReport(studentId: 'stu-1', classroomId: '', todayKey: '2026-11-30');
      expect(res.isSuccess, isTrue);
      expect(res.valueOrNull, isNull);
      verifyNever(
        () => client.get(
          any(),
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      );
    });

    test('getTuitionDue chuyển AppException thành Failure', () async {
      when(
        () => client.get(ApiEndpoints.tuitionByStudent('stu-1'), cancellation: any(named: 'cancellation')),
      ).thenThrow(const AppException(ServerFailure()));

      final res = await repository.getTuitionDue(studentId: 'stu-1');
      expect(res.failureOrNull, const ServerFailure());
    });
  });
}
