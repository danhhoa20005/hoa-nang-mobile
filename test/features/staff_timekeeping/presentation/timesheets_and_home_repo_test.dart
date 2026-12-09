import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/parent_home/data/repositories/parent_home_repository_impl.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/repositories/staff_timekeeping_repository.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timesheets_bloc.dart';

class _MockTimesheetRepo extends Mock implements StaffTimekeepingRepository {}

class _MockApiClient extends Mock implements ApiClient {}

const _ts1 = MonthlyTimesheet(id: 'ts1', period: '11-2026', totalWorkdays: 26, status: 'pending', version: 3);
const _ts2 = MonthlyTimesheet(
  id: 'ts2',
  period: '10-2026',
  totalWorkdays: 25,
  status: 'confirmed',
  version: 1,
  employeeNote: 'OK',
);

void main() {
  group('MyTimesheetsBloc', () {
    late _MockTimesheetRepo repo;
    final fixedNow = DateTime(2026, 11, 30, 12);
    setUp(() => repo = _MockTimesheetRepo());

    MyTimesheetsBloc build() => MyTimesheetsBloc(
      getMyTimesheets: GetMyTimesheets(repo),
      respondTimesheet: RespondTimesheet(repo),
      clock: () => fixedNow,
    );

    blocTest<MyTimesheetsBloc, MyTimesheetsState>(
      'tải trang 1, load more trang 2, và phản hồi khiếu nại đòi note bắt buộc',
      setUp: () {
        when(
          () => repo.getMyTimesheets(page: 1, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(TimesheetPage(items: [_ts1], page: 1, hasMore: true, total: 2)));
        when(() => repo.getMyTimesheets(page: 2, cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(TimesheetPage(items: [_ts2], page: 2, hasMore: false, total: 2)),
        );
      },
      build: build,
      act: (b) async {
        b.add(const MyTimesheetsLoaded());
        await Future<void>.delayed(Duration.zero);
        b.add(const MyTimesheetsLoadMore());
        await Future<void>.delayed(Duration.zero);
        b.add(const TimesheetResponded(id: 'ts1', status: 'disputed', note: '   ', version: 3));
      },
      verify: (b) {
        expect(b.state.items, [_ts1, _ts2]);
        expect(b.state.hasMore, isFalse);
        expect(b.state.respondFailure, const ValidationFailure(code: 'NOTE_REQUIRED'));
      },
    );

    blocTest<MyTimesheetsBloc, MyTimesheetsState>(
      'xác nhận bảng công gửi đúng version và cập nhật phần tử trong danh sách',
      setUp: () {
        when(() => repo.respondTimesheet(id: 'ts1', status: 'confirmed', note: 'Đúng công', version: 3)).thenAnswer(
          (_) async => const Result.success(
            MonthlyTimesheet(
              id: 'ts1',
              period: '11-2026',
              totalWorkdays: 26,
              status: 'confirmed',
              version: 4,
              employeeNote: 'Đúng công',
            ),
          ),
        );
      },
      build: build,
      seed: () => const MyTimesheetsState(status: LoadStatus.success, items: [_ts1]),
      act: (b) => b.add(const TimesheetResponded(id: 'ts1', status: 'confirmed', note: 'Đúng công', version: 3)),
      verify: (b) {
        expect(b.state.respondStatus, SubmitStatus.success);
        expect(b.state.items.single.status, 'confirmed');
        expect(b.state.items.single.version, 4);
      },
    );

    blocTest<MyTimesheetsBloc, MyTimesheetsState>(
      'refresh thất bại giữ nguyên danh sách cũ',
      setUp: () =>
          when(() => repo.getMyTimesheets(page: 1, cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      seed: () => const MyTimesheetsState(status: LoadStatus.success, items: [_ts1]),
      act: (b) => b.add(const MyTimesheetsRefreshed()),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.items, [_ts1]);
        expect(b.state.failure, isA<NetworkFailure>());
      },
    );
  });

  group('ParentHomeRepositoryImpl', () {
    late _MockApiClient client;
    late ParentHomeRepositoryImpl repo;

    setUp(() {
      client = _MockApiClient();
      repo = ParentHomeRepositoryImpl(client);
    });

    test('gọi đủ 6 endpoint dashboard phụ huynh với tham số đúng', () async {
      when(
        () => client.get(
          ApiEndpoints.notifications,
          query: {'limit': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'unread': 3, 'data': <Object?>[]});
      when(
        () => client.get(
          ApiEndpoints.attendanceByStudent('s1'),
          query: {'startDate': '2026-11-30', 'endDate': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'attendanceDateKey': '2026-11-30', 'status': 'present'},
          ],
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
            {'dateKey': '2026-11-30', 'activities': 'Vẽ tranh'},
          ],
        },
      );
      when(
        () => client.get(
          ApiEndpoints.menus,
          query: {'classroomId': 'c1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': <Object?>[]});
      when(() => client.get(ApiEndpoints.tuitionByStudent('s1'), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'totalAmount': 2000000, 'paidAmount': 500000, 'status': 'partial'},
          ],
        },
      );
      when(
        () => client.get(
          ApiEndpoints.announcements,
          query: {'classroomId': 'c1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'a1', 'title': 'Thông báo'},
          ],
        },
      );

      expect((await repo.getUnreadNotifications()).valueOrNull, 3);
      expect((await repo.getTodayAttendance(studentId: 's1', todayKey: '2026-11-30')).valueOrNull?.status, 'present');
      expect(
        (await repo.getTodayCareReport(studentId: 's1', classroomId: null, todayKey: '2026-11-30')).valueOrNull,
        isNull,
      );
      expect(
        (await repo.getTodayCareReport(
          studentId: 's1',
          classroomId: 'c1',
          todayKey: '2026-11-30',
        )).valueOrNull?.activities,
        'Vẽ tranh',
      );
      expect((await repo.getTodayMenu(classroomId: 'c1', today: DateTime(2026, 11, 30))).valueOrNull, isNull);
      expect((await repo.getTuitionDue(studentId: 's1')).valueOrNull?.totalRemaining, 1500000);
      expect((await repo.getRecentAnnouncements(classroomId: 'c1')).valueOrNull, hasLength(1));
    });
  });
}
