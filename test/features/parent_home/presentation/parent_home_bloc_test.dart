import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/domain/repositories/parent_home_repository.dart';
import 'package:school_mobile/features/parent_home/domain/usecases/parent_home_usecases.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';

class _MockParentHomeRepo extends Mock implements ParentHomeRepository {}

final _fixedNow = DateTime.utc(2026, 11, 30, 3, 0); // 10:00 giờ VN (Thứ Hai)
const _attendance = TodayAttendance(status: 'present');
const _care = TodayCareSummary(dateKey: '2026-11-30', activities: 'Vẽ tranh');
const _menu = TodayMenuSummary(lunch: 'Cơm gà');
const _tuition = TuitionDueSummary(totalRemaining: 2000000, unpaidCount: 1, totalInvoices: 2);
const _announcements = [HomeAnnouncementItem(id: 'a1', title: 'Lịch dã ngoại', content: 'Thứ Sáu này')];

void main() {
  late _MockParentHomeRepo repo;

  setUp(() {
    repo = _MockParentHomeRepo();
    when(
      () => repo.getUnreadNotifications(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(2));
    when(
      () => repo.getTodayAttendance(
        studentId: any(named: 'studentId'),
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_attendance));
    when(
      () => repo.getTodayCareReport(
        studentId: any(named: 'studentId'),
        classroomId: any(named: 'classroomId'),
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_care));
    when(
      () => repo.getTodayMenu(
        classroomId: any(named: 'classroomId'),
        today: any(named: 'today'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_menu));
    when(
      () => repo.getTuitionDue(
        studentId: any(named: 'studentId'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_tuition));
    when(
      () => repo.getRecentAnnouncements(
        classroomId: any(named: 'classroomId'),
        limit: any(named: 'limit'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_announcements));
  });

  ParentHomeBloc build() => ParentHomeBloc(
    getUnreadNotifications: GetUnreadNotifications(repo),
    getTodayAttendance: GetTodayAttendance(repo),
    getTodayCareReport: GetTodayCareReport(repo),
    getTodayMenu: GetTodayMenu(repo),
    getTuitionDue: GetTuitionDue(repo),
    getRecentAnnouncements: GetRecentAnnouncements(repo),
    clock: () => _fixedNow,
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'lỗi 1 section (tuition) KHÔNG làm hỏng các section khác',
    setUp: () => when(
      () => repo.getTuitionDue(
        studentId: 'stu-1',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(ServerFailure())),
    build: build,
    act: (b) => b.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1')),
    expect: () => [
      isA<ParentHomeState>()
          .having((s) => s.studentId, 'studentId', 'stu-1')
          .having((s) => s.attendance.status, 'attendance', LoadStatus.loading)
          .having((s) => s.tuition.status, 'tuition', LoadStatus.loading),
      isA<ParentHomeState>()
          .having((s) => s.unreadCount, 'unread', 2)
          .having((s) => s.attendance.status, 'attendance', LoadStatus.success)
          .having((s) => s.care.status, 'care', LoadStatus.success)
          .having((s) => s.menu.status, 'menu', LoadStatus.success)
          .having((s) => s.tuition.status, 'tuition', LoadStatus.failure)
          .having((s) => s.tuition.failure, 'tuitionFailure', const ServerFailure())
          .having((s) => s.announcements.status, 'announcements', LoadStatus.success),
    ],
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'đổi con hủy request cũ, xóa ngay dữ liệu bé cũ và chỉ hiện dữ liệu bé mới',
    setUp: () {
      final slowStu1 = Completer<Result<TodayAttendance?>>();
      Cancellation? firstCancel;
      when(
        () => repo.getTodayAttendance(
          studentId: 'stu-1',
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
        return slowStu1.future;
      });
      when(
        () => repo.getTodayAttendance(
          studentId: 'stu-2',
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        expect(firstCancel?.isCancelled, isTrue);
        if (!slowStu1.isCompleted) slowStu1.complete(const Result.success(TodayAttendance(status: 'absent')));
        return const Result.success(TodayAttendance(status: 'late'));
      });
    },
    build: build,
    act: (b) async {
      b.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      b.add(const ParentHomeChildChanged(studentId: 'stu-2', classroomId: 'cls-2'));
    },
    wait: const Duration(milliseconds: 50),
    expect: () => [
      isA<ParentHomeState>().having((s) => s.studentId, 'studentId', 'stu-1'),
      isA<ParentHomeState>()
          .having((s) => s.studentId, 'studentId', 'stu-2')
          .having((s) => s.attendance.data, 'oldCleared', isNull),
      isA<ParentHomeState>()
          .having((s) => s.studentId, 'studentId', 'stu-2')
          .having((s) => s.attendance.data?.status, 'newStatus', 'late'),
    ],
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'refresh lỗi giữ lại dữ liệu cũ của section và gắn refreshFailure',
    setUp: () => when(
      () => repo.getTodayAttendance(
        studentId: 'stu-1',
        todayKey: any(named: 'todayKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
    build: build,
    seed: () => const ParentHomeState(
      studentId: 'stu-1',
      classroomId: 'cls-1',
      attendance: HomeSectionState(status: LoadStatus.success, data: _attendance),
    ),
    act: (b) => b.add(const ParentHomeRefreshed()),
    expect: () => [
      isA<ParentHomeState>()
          .having((s) => s.attendance.status, 'refreshing', LoadStatus.refreshing)
          .having((s) => s.attendance.data, 'keepsData', _attendance),
      isA<ParentHomeState>()
          .having((s) => s.attendance.status, 'staysSuccess', LoadStatus.success)
          .having((s) => s.attendance.data, 'keepsData', _attendance)
          .having((s) => s.refreshFailure, 'refreshFailure', const NetworkFailure()),
    ],
  );

  blocTest<ParentHomeBloc, ParentHomeState>(
    'ParentHomeSectionRetried tải lại đúng một section bị lỗi',
    build: build,
    seed: () => const ParentHomeState(
      studentId: 'stu-1',
      classroomId: 'cls-1',
      tuition: HomeSectionState(status: LoadStatus.failure, failure: NetworkFailure()),
    ),
    act: (b) => b.add(const ParentHomeSectionRetried(ParentHomeSection.tuition)),
    expect: () => [
      isA<ParentHomeState>().having((s) => s.tuition.status, 'loading', LoadStatus.loading),
      isA<ParentHomeState>()
          .having((s) => s.tuition.status, 'success', LoadStatus.success)
          .having((s) => s.tuition.data, 'data', _tuition),
    ],
  );
}
