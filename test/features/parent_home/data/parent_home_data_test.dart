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

    test(
      'todayPersonalCare & todayClassCare xử lý chuẩn UTC trước 07:00 VN, chọn sentAt mới nhất và cô lập privateNote',
      () {
        // 2026-11-29T23:30:00.000Z == 2026-11-30 06:30:00 giờ VN (cùng ngày nghiệp vụ 2026-11-30).
        final personal = ParentHomeMapper.todayPersonalCare(
          [
            {
              '_id': 'p-yesterday',
              'reportDate': '2026-11-29',
              'meals': 'Bản ghi hôm qua không được lấy (P01-G)',
              'sentAt': '2026-11-29T09:00:00.000Z',
            },
            {
              '_id': 'p-early',
              'reportDate': '2026-11-29T23:30:00.000Z',
              'meals': 'Ăn sáng ít',
              'sentAt': '2026-11-30T01:00:00.000Z',
            },
            {
              '_id': 'p-latest',
              'dateKey': '2026-11-30',
              'meals': 'Bỏ bữa trưa',
              'sleep': 'Ngủ 60 phút',
              'recordedByName': 'Cô Mai',
              'sentAt': '2026-11-30T05:30:00.000Z',
            },
          ],
          studentId: 'stu-1',
          todayKey: '2026-11-30',
        );

        expect(personal, isNotNull);
        expect(personal!.dateKey, '2026-11-30');
        expect(personal.meals, 'Bỏ bữa trưa');
        expect(personal.sleep, 'Ngủ 60 phút');
        expect(personal.recordedByName, 'Cô Mai');

        // P01-G: Chỉ có dữ liệu hôm qua -> trả null cho hôm nay.
        expect(
          ParentHomeMapper.todayPersonalCare(
            [
              {'_id': 'p-old', 'dateKey': '2026-11-29', 'meals': 'Ăn hết suất'},
            ],
            studentId: 'stu-1',
            todayKey: '2026-11-30',
          ),
          isNull,
        );

        // P01-H: privateNote chỉ lấy của đúng studentId, chọn bản ghi sentAt mới nhất.
        final classCare = ParentHomeMapper.todayClassCare(
          [
            {
              '_id': 'c-older',
              'reportDate': '2026-11-29T23:45:00.000Z',
              'className': 'Lớp Mầm 1',
              'meals': 'Bản cũ',
              'sentAt': '2026-11-30T02:00:00.000Z',
            },
            {
              '_id': 'c-newer',
              'reportDate': '2026-11-29T23:45:00.000Z',
              'className': 'Lớp Mầm 1',
              'meals': 'Đa số bé ăn hết suất',
              'studentNotes': [
                {'studentId': 'stu-other', 'note': 'BÍ MẬT BÉ KHÁC'},
                {
                  'studentId': {'_id': 'stu-1'},
                  'note': 'Cần theo dõi bé uống nước ấm',
                },
              ],
              'recordedByName': 'Cô Lan',
              'sentAt': '2026-11-30T04:15:00.000Z',
            },
          ],
          studentId: 'stu-1',
          classroomId: null,
          todayKey: '2026-11-30',
        );

        expect(classCare, isNotNull);
        expect(classCare!.meals, 'Đa số bé ăn hết suất');
        expect(classCare.privateNote, 'Cần theo dõi bé uống nước ấm');
        expect(classCare.recordedByName, 'Cô Lan');

        final classCareOtherChild = ParentHomeMapper.todayClassCare(
          [
            {
              '_id': 'c-note-other',
              'dateKey': '2026-11-30',
              'studentNotes': [
                {'studentId': 'stu-other', 'note': 'BÍ MẬT BÉ KHÁC'},
              ],
            },
          ],
          studentId: 'stu-1',
          todayKey: '2026-11-30',
        );
        expect(classCareOtherChild, isNull);
      },
    );

    test('todayPickup ưu tiên confirmed > scheduled > cancelled trong đúng ngày và đúng studentId', () {
      final scheduledOnly = ParentHomeMapper.todayPickup(
        [
          {'_id': 'pk-cancelled', 'studentId': 'stu-1', 'pickupDate': '2026-11-30', 'status': 'cancelled'},
          {
            '_id': 'pk-sched',
            'studentId': 'stu-1',
            'pickupDate': '2026-11-29T23:00:00.000Z',
            'status': 'scheduled',
            'expectedPickupTime': '16:45',
            'picker': {'fullName': 'Ông Ngoại', 'relationship': 'Ông'},
          },
          {
            '_id': 'pk-other-stu',
            'studentId': 'stu-2',
            'pickupDate': '2026-11-30',
            'status': 'confirmed',
            'picker': {'fullName': 'Người lạ'},
          },
        ],
        studentId: 'stu-1',
        todayKey: '2026-11-30',
      );

      expect(scheduledOnly, isNotNull);
      expect(scheduledOnly!.status, 'scheduled');
      expect(scheduledOnly.pickerName, 'Ông Ngoại');
      expect(scheduledOnly.expectedPickupTime, '16:45');

      final confirmedWins = ParentHomeMapper.todayPickup(
        [
          {
            '_id': 'pk-sched',
            'studentId': 'stu-1',
            'pickupDate': '2026-11-30',
            'status': 'scheduled',
            'expectedPickupTime': '16:45',
          },
          {
            '_id': 'pk-conf',
            'studentId': 'stu-1',
            'pickupDate': '2026-11-30',
            'status': 'confirmed',
            'confirmedAt': '2026-11-30T09:40:00.000Z',
            'confirmedByName': 'Cô Mai',
            'picker': {'fullName': 'Mẹ Ngọc', 'relationship': 'Mẹ'},
          },
        ],
        studentId: 'stu-1',
        todayKey: '2026-11-30',
      );

      expect(confirmedWins, isNotNull);
      expect(confirmedWins!.status, 'confirmed');
      expect(confirmedWins.pickerName, 'Mẹ Ngọc');
      expect(confirmedWins.confirmedByName, 'Cô Mai');
      expect(confirmedWins.confirmedAt, DateTime.utc(2026, 11, 30, 9, 40));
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

    test('getTodayClassCare & getTodayCareReport bỏ qua gọi mạng khi classroomId rỗng (P01-C)', () async {
      final classRes = await repository.getTodayClassCare(
        studentId: 'stu-1',
        classroomId: '  ',
        todayKey: '2026-11-30',
      );
      final legacyRes = await repository.getTodayCareReport(
        studentId: 'stu-1',
        classroomId: '',
        todayKey: '2026-11-30',
      );
      expect(classRes.isSuccess, isTrue);
      expect(classRes.valueOrNull, isNull);
      expect(legacyRes.isSuccess, isTrue);
      expect(legacyRes.valueOrNull, isNull);
      verifyNever(
        () => client.get(
          any(),
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      );
    });

    test('getTodayPersonalCare & getTodayPickup gọi đúng endpoint REST theo studentId và todayKey', () async {
      when(() => client.get(ApiEndpoints.studentDailyReports('stu-1'), cancellation: any(named: 'cancellation')))
          .thenAnswer(
            (_) async => {
              'data': [
                {'_id': 'dr-1', 'dateKey': '2026-11-30', 'meals': 'Bỏ bữa sáng'},
              ],
            },
          );
      when(
        () => client.get(
          ApiEndpoints.pickups,
          query: {'studentId': 'stu-1', 'pickupDate': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'pk-1',
              'studentId': 'stu-1',
              'pickupDate': '2026-11-30',
              'status': 'confirmed',
              'picker': {'fullName': 'Bố Minh'},
            },
          ],
        },
      );

      final personalRes = await repository.getTodayPersonalCare(studentId: 'stu-1', todayKey: '2026-11-30');
      final pickupRes = await repository.getTodayPickup(studentId: 'stu-1', todayKey: '2026-11-30');

      expect(personalRes.valueOrNull?.meals, 'Bỏ bữa sáng');
      expect(pickupRes.valueOrNull?.status, 'confirmed');
      expect(pickupRes.valueOrNull?.pickerName, 'Bố Minh');
    });

    test('getTuitionDue chuyển AppException thành Failure', () async {
      when(() => client.get(ApiEndpoints.tuitionByStudent('stu-1'), cancellation: any(named: 'cancellation')))
          .thenThrow(const AppException(ServerFailure()));

      final res = await repository.getTuitionDue(studentId: 'stu-1');
      expect(res.failureOrNull, const ServerFailure());
    });
  });
}
