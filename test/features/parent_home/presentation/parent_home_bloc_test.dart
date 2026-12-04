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

  ParentHomeBloc build({DateTime Function()? clock, bool Function(String module)? isModuleEnabled}) =>
      ParentHomeBloc(repository: repo, clock: clock ?? () => _fixedNow, isModuleEnabled: isModuleEnabled);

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
          .having((s) => s.tuition.data, 'data', _tuition)
          .having((s) => s.tuition.updatedAt, 'updatedAt', _fixedNow)
          .having((s) => s.lastUpdated, 'lastUpdated', _fixedNow),
    ],
  );

  group('Batch 3A regressions (STATE-01 / STATE-05 / OBS-06)', () {
    blocTest<ParentHomeBloc, ParentHomeState>(
      'STATE-01: _onRetrySection chặn phân hệ bị tắt và KHÔNG gọi repository',
      build: () => build(isModuleEnabled: (m) => m != 'finance'),
      seed: () => const ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'cls-1',
        tuition: HomeSectionState(status: LoadStatus.failure, failure: NetworkFailure()),
      ),
      act: (b) => b.add(const ParentHomeSectionRetried(ParentHomeSection.tuition)),
      verify: (b) {
        expect(b.state.tuition.status, LoadStatus.failure);
        expect(b.state.tuition.failure, isA<ForbiddenFailure>());
        expect((b.state.tuition.failure! as ForbiddenFailure).code, 'MODULE_DISABLED_BY_SUPERADMIN');
        verifyNever(
          () => repo.getTuitionDue(
            studentId: any(named: 'studentId'),
            cancellation: any(named: 'cancellation'),
          ),
        );
      },
    );

    test('STATE-01: retry section cũ bị hủy khi retry lại hoặc đổi con/load mới', () async {
      final bloc = build();
      bloc.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.tuition.data, _tuition);

      final firstRetry = Completer<Result<TuitionDueSummary>>();
      Cancellation? firstCancel;
      var retryCalls = 0;
      when(
        () => repo.getTuitionDue(
          studentId: 'stu-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        retryCalls++;
        if (retryCalls == 1) {
          firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
          return firstRetry.future;
        }
        return Future.value(
          const Result.success(TuitionDueSummary(totalRemaining: 500000, unpaidCount: 1, totalInvoices: 1)),
        );
      });

      // Gọi retry 2 lần liên tiếp cùng section tuition: lần 1 bị hủy, lần 2 thắng.
      bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(firstCancel?.isCancelled, isTrue);
      firstRetry.complete(
        const Result.success(TuitionDueSummary(totalRemaining: 9999999, unpaidCount: 9, totalInvoices: 9)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.tuition.data?.totalRemaining, 500000);
      await bloc.close();
    });

    test(
      'STATE-05: per-section updatedAt chỉ cập nhật khi section thành công và xóa refreshFailure khi retry OK',
      () async {
        final t1 = DateTime.utc(2026, 11, 30, 3, 0);
        final t2 = DateTime.utc(2026, 11, 30, 4, 0);
        final t3 = DateTime.utc(2026, 11, 30, 5, 0);
        var currentTime = t1;

        final bloc = build(clock: () => currentTime);
        bloc.add(const ParentHomeStarted(studentId: 'stu-1', classroomId: 'cls-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.attendance.updatedAt, t1);
        expect(bloc.state.tuition.updatedAt, t1);

        // Refresh lần 2: tuition thất bại → giữ nguyên updatedAt = t1, còn attendance cập nhật t2.
        currentTime = t2;
        when(
          () => repo.getTuitionDue(
            studentId: 'stu-1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.failure(ServerFailure()));
        bloc.add(const ParentHomeRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.attendance.updatedAt, t2);
        expect(bloc.state.tuition.updatedAt, t1);
        expect(bloc.state.tuition.failure, const ServerFailure());
        expect(bloc.state.refreshFailure, const ServerFailure());

        // Retry tuition thành công ở t3 → cập nhật tuition.updatedAt = t3, lastUpdated = t3 và xóa refreshFailure.
        currentTime = t3;
        when(
          () => repo.getTuitionDue(
            studentId: 'stu-1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_tuition));
        bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.tuition.updatedAt, t3);
        expect(bloc.state.lastUpdated, t3);
        expect(bloc.state.refreshFailure, isNull);
        await bloc.close();
      },
    );
  });
}
