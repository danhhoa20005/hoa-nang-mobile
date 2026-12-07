import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/leave_request_form_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/parent_leave_requests_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockLeaveRepo extends Mock implements LeaveRequestRepository {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockLeaveListBloc extends MockBloc<LeaveRequestListEvent, LeaveRequestListState>
    implements LeaveRequestListBloc {}

class _MockLeaveFormBloc extends MockBloc<LeaveRequestFormEvent, LeaveRequestFormState>
    implements LeaveRequestFormBloc {}

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1', classroomId: 'cls-1');

const _pendingItem = LeaveRequest(
  id: 'lr-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  startDate: '2026-12-05',
  endDate: '2026-12-05',
  reason: 'Bé đi khám định kỳ',
  status: 'pending',
);

const _approvedItem = LeaveRequest(
  id: 'lr-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  startDate: '2026-12-05',
  endDate: '2026-12-05',
  reason: 'Bé đi khám định kỳ',
  status: 'approved',
);

void main() {
  setUpAll(() {
    registerFallbackValue(const LeaveRequestListRefreshed());
    registerFallbackValue(const LeaveRequestFormUnknownWriteCleared());
  });

  tearDown(() async => sl.reset());

  blocTest<LeaveRequestListBloc, LeaveRequestListState>(
    'B-04: hủy đơn xin nghỉ gặp 409 ConflictFailure phát cancelFailure và tự động tải lại danh sách mới nhất',
    build: () {
      final repo = _MockLeaveRepo();
      var calls = 0;
      when(
        () => repo.getLeaveRequests(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        calls++;
        return Result.success(calls == 1 ? const [_pendingItem] : const [_approvedItem]);
      });
      when(
        () => repo.cancelLeaveRequest('lr-1'),
      ).thenAnswer((_) async => const Result.failure(ConflictFailure(message: 'Đơn đã được nhà trường duyệt')));
      return LeaveRequestListBloc(
        GetLeaveRequests(repo),
        cancelLeaveRequest: CancelLeaveRequest(repo),
        canCancelPendingLeave: true,
        clock: () => DateTime.utc(2026, 12, 5, 2),
      );
    },
    act: (b) async {
      b.add(const LeaveRequestListStarted(studentId: 'stu-1'));
      await Future<void>.delayed(Duration.zero);
      b.add(const LeaveRequestCancelRequested('lr-1'));
    },
    wait: const Duration(milliseconds: 30),
    verify: (b) {
      expect(b.state.cancelFailure, isA<ConflictFailure>());
      expect(b.state.allItems.single.status, 'approved');
    },
  );

  testWidgets(
    'B-02: LeaveRequestFormPage và ParentLeaveRequestsPage hiển thị AppUnknownWriteState khi TimeoutFailure',
    (tester) async {
      await sl.reset();
      final childBloc = _MockChildBloc();
      final formBloc = _MockLeaveFormBloc();
      final listBloc = _MockLeaveListBloc();

      when(
        () => childBloc.state,
      ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
      when(() => formBloc.state).thenReturn(
        const LeaveRequestFormState(status: SubmitStatus.failure, failure: TimeoutFailure(isMutation: true)),
      );
      when(() => listBloc.state).thenReturn(
        const LeaveRequestListState(
          status: LoadStatus.success,
          studentId: 'stu-1',
          allItems: [_pendingItem],
          cancelFailure: TimeoutFailure(isMutation: true),
        ),
      );

      sl
        ..registerFactory<LeaveRequestFormBloc>(() => formBloc)
        ..registerFactory<LeaveRequestListBloc>(() => listBloc);

      await tester.pumpWidget(
        BlocProvider<ChildSelectorBloc>.value(
          value: childBloc,
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LeaveRequestFormPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      await tester.tap(find.text('Tải lại trạng thái'));
      verify(() => formBloc.add(const LeaveRequestFormUnknownWriteCleared())).called(1);

      await tester.pumpWidget(
        BlocProvider<ChildSelectorBloc>.value(
          value: childBloc,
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

      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      await tester.tap(find.text('Tải lại trạng thái'));
      verify(() => listBloc.add(const LeaveRequestListRefreshed())).called(1);
    },
  );
}
