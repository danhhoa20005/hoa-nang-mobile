import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/leave_requests/data/mappers/leave_request_mapper.dart';
import 'package:school_mobile/features/leave_requests/data/repositories/leave_request_repository_impl.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/parent_leave_requests_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/teacher_leave_requests_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/widgets/leave_request_card.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockLeaveRepo extends Mock implements LeaveRequestRepository {}

class _MockLeaveListBloc extends MockBloc<LeaveRequestListEvent, LeaveRequestListState>
    implements LeaveRequestListBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1', classroomId: 'cls-1');
const _classroom = Classroom(id: 'cls-1', name: 'Lớp Mầm 1', studentCount: 20);

const _pendingDec = LeaveRequest(
  id: 'lr-dec',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  requesterId: 'u-parent-1',
  requesterName: 'Chị Ngọc',
  startDate: '2026-12-05',
  endDate: '2026-12-05',
  reason: 'Bé đi khám định kỳ',
  status: 'pending',
);

const _cancelledNov = LeaveRequest(
  id: 'lr-nov',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  startDate: '2026-11-18',
  endDate: '2026-11-18',
  reason: 'Gia đình đổi lịch công tác',
  status: 'cancelled',
);

void main() {
  setUpAll(() {
    registerFallbackValue(const LeaveRequestListStarted(studentId: 'stu-1'));
    registerFallbackValue(const LeaveRequestStatusFilterChanged(null));
    registerFallbackValue(const LeaveRequestMonthFilterChanged(null));
    registerFallbackValue(const LeaveRequestCancelRequested('lr-dec'));
  });

  group('STT 21, 23, 59 — Data & Domain', () {
    test('Mapper trích requesterId và entity kiểm tra tháng/ngày chính xác', () {
      final mapped = LeaveRequestMapper.fromJson({
        '_id': 'lr-1',
        'studentId': 'stu-1',
        'requesterId': {'_id': 'u-99'},
        'startDate': '2026-11-30',
        'endDate': '2026-12-02',
        'reason': 'Nghỉ thăm ông bà',
        'status': 'cancelled',
      });
      expect(mapped.requesterId, 'u-99');
      expect(mapped.matchesMonth('2026-11'), isTrue);
      expect(mapped.matchesMonth('2026-12'), isTrue);
      expect(mapped.matchesMonth('2026-10'), isFalse);
      expect(mapped.coversDateKey('2026-12-01'), isTrue);
      expect(mapped.coversDateKey('2026-12-03'), isFalse);
    });

    test('Repository cancelLeaveRequest gọi PATCH và getClassAttendanceStatuses đọc map điểm danh', () async {
      final client = _MockApiClient();
      final repo = LeaveRequestRepositoryImpl(client);

      when(() => client.patch(ApiEndpoints.leaveRequestCancel('lr-1'))).thenAnswer((_) async => {'success': true});
      final cancelRes = await CancelLeaveRequest(repo)('lr-1');
      expect(cancelRes.isSuccess, isTrue);
      verify(() => client.patch(ApiEndpoints.leaveRequestCancel('lr-1'))).called(1);

      when(
        () => client.get(ApiEndpoints.attendanceByClass('cls-1'), query: {'date': '2026-12-05'}, cancellation: null),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'att-1', 'studentId': 'stu-1', 'status': 'absent_permission'},
            {
              '_id': 'att-2',
              'studentId': {'_id': 'stu-2'},
              'status': 'present',
            },
          ],
        },
      );

      final attRes = await repo.getClassAttendanceStatuses(classroomId: 'cls-1', dateKey: '2026-12-05');
      expect(attRes.valueOrNull, {'stu-1': 'absent_permission', 'stu-2': 'present'});
    });

    test('leaveCancelFailureMessage phân biệt 404/501 chưa mở API và 409 đã xử lý', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('vi'));
      expect(leaveCancelFailureMessage(l10n, const NotFoundFailure()), l10n.rdLeaveCancelNotOpenYet);
      expect(leaveCancelFailureMessage(l10n, const ModuleUnavailableFailure()), l10n.rdLeaveCancelNotOpenYet);
      expect(leaveCancelFailureMessage(l10n, const ServerFailure(statusCode: 405)), l10n.rdLeaveCancelNotOpenYet);
      expect(leaveCancelFailureMessage(l10n, const ConflictFailure()), l10n.rdLeaveCancelNoLongerAllowed);
    });
  });

  group('STT 21, 23, 59 — LeaveRequestListBloc', () {
    late _MockLeaveRepo repo;
    final fixedClock = DateTime.utc(2026, 12, 5, 2);

    setUp(() => repo = _MockLeaveRepo());

    blocTest<LeaveRequestListBloc, LeaveRequestListState>(
      'hủy đơn thành công tăng cancelSuccessTick và tự tải lại danh sách',
      setUp: () {
        var fetchCalls = 0;
        when(
          () => repo.getLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async {
          fetchCalls++;
          return Result.success(fetchCalls == 1 ? const [_pendingDec] : const [_cancelledNov]);
        });
        when(() => repo.cancelLeaveRequest('lr-dec')).thenAnswer((_) async => const Result.success(null));
      },
      build: () => LeaveRequestListBloc(
        GetLeaveRequests(repo),
        cancelLeaveRequest: CancelLeaveRequest(repo),
        clock: () => fixedClock,
      ),
      act: (b) async {
        b.add(const LeaveRequestListStarted(studentId: 'stu-1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const LeaveRequestCancelRequested('lr-dec'));
      },
      wait: const Duration(milliseconds: 30),
      verify: (b) {
        expect(b.state.cancelSuccessTick, 1);
        expect(b.state.allItems, const [_cancelledNov]);
        verify(() => repo.cancelLeaveRequest('lr-dec')).called(1);
      },
    );

    blocTest<LeaveRequestListBloc, LeaveRequestListState>(
      'chế độ giáo viên tải kèm map điểm danh hôm nay và lọc theo tháng/trạng thái cancelled',
      setUp: () {
        when(
          () => repo.getLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_pendingDec, _cancelledNov]));
        when(
          () => repo.getClassAttendanceStatuses(
            classroomId: 'cls-1',
            dateKey: '2026-12-05',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success({'stu-1': 'absent_permission'}));
      },
      build: () => LeaveRequestListBloc(GetLeaveRequests(repo), repository: repo, clock: () => fixedClock),
      act: (b) async {
        b.add(const LeaveRequestListStarted(classroomId: 'cls-1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const LeaveRequestMonthFilterChanged('2026-11'));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.attendanceDateKey, '2026-12-05');
        expect(b.state.attendanceByStudent['stu-1'], 'absent_permission');
        expect(b.state.visibleItems, const [_cancelledNov]);
      },
    );
  });

  group('STT 21, 23, 59 — Widget flows', () {
    late _MockLeaveListBloc listBloc;
    late _MockChildBloc childBloc;
    late _MockClassBloc classBloc;
    late _MockAuthBloc authBloc;

    setUp(() async {
      await sl.reset();
      listBloc = _MockLeaveListBloc();
      childBloc = _MockChildBloc();
      classBloc = _MockClassBloc();
      authBloc = _MockAuthBloc();
      sl.registerFactory<LeaveRequestListBloc>(() => listBloc);
      when(
        () => childBloc.state,
      ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
      when(
        () => classBloc.state,
      ).thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'cls-1'));
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(
              id: 'u-parent-1',
              username: 'parent1',
              role: UserRole.parent,
              rawRole: 'parent',
              fullName: 'Chị Ngọc',
            ),
            tenant: Tenant(id: 't1', code: 'HN', name: 'Hoa Nắng', status: 'active'),
          ),
        ),
      );
    });

    tearDown(sl.reset);

    testWidgets('ParentLeaveRequestsPage lọc tháng, chip Đã hủy và xác nhận hủy đơn chờ duyệt', (tester) async {
      tester.view.physicalSize = const Size(430, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      when(() => listBloc.state).thenReturn(
        const LeaveRequestListState(
          status: LoadStatus.success,
          studentId: 'stu-1',
          allItems: [_pendingDec, _cancelledNov],
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ParentLeaveRequestsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đã hủy (1)'), findsOneWidget);
      expect(find.text('Tất cả tháng'), findsOneWidget);
      expect(find.text('12/2026'), findsOneWidget);
      expect(find.text('11/2026'), findsOneWidget);
      // Chỉ đơn pending hiện nút Hủy đơn nghỉ (1 nút duy nhất dù có 2 đơn).
      expect(find.text('Hủy đơn nghỉ'), findsOneWidget);

      await tester.ensureVisible(find.text('11/2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('11/2026'));
      verify(() => listBloc.add(const LeaveRequestMonthFilterChanged('2026-11'))).called(1);

      final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Hủy đơn nghỉ'), 200, scrollable: listScrollable);
      await tester.ensureVisible(find.text('Hủy đơn nghỉ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hủy đơn nghỉ'));
      await tester.pumpAndSettle();

      expect(find.text('Xác nhận hủy đơn xin nghỉ'), findsOneWidget);
      expect(find.textContaining('Bé Gia Hân'), findsWidgets);
      expect(find.textContaining('Bé đi khám định kỳ'), findsWidgets);

      await tester.tap(find.widgetWithText(FilledButton, 'Hủy đơn nghỉ'));
      await tester.pumpAndSettle();
      verify(() => listBloc.add(const LeaveRequestCancelRequested('lr-dec'))).called(1);
    });

    testWidgets('TeacherLeaveRequestsPage đối chiếu điểm danh hôm nay và giữ nghiêm quy tắc 59.4', (tester) async {
      when(() => listBloc.state).thenReturn(
        const LeaveRequestListState(
          status: LoadStatus.success,
          classroomId: 'cls-1',
          allItems: [_pendingDec, _cancelledNov],
          attendanceDateKey: '2026-12-05',
          attendanceByStudent: {'stu-1': 'absent_permission'},
        ),
      );

      await tester.pumpWidget(
        BlocProvider<ClassSelectorBloc>.value(
          value: classBloc,
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const TeacherLeaveRequestsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Điểm danh trong ngày: Nghỉ có phép'), findsOneWidget);
      expect(find.text('Mở điểm danh lớp'), findsOneWidget);
      expect(find.textContaining('Đã hủy'), findsWidgets);
      // 59.4: Tuyệt đối không có nút duyệt / từ chối / hủy đơn trên màn giáo viên.
      expect(find.text('Duyệt'), findsNothing);
      expect(find.text('Từ chối'), findsNothing);
      expect(find.text('Hủy đơn nghỉ'), findsNothing);
    });
  });
}
