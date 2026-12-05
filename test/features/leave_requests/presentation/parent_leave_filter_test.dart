import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/parent_leave_requests_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockLeaveListBloc extends MockBloc<LeaveRequestListEvent, LeaveRequestListState>
    implements LeaveRequestListBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

void main() {
  late _MockLeaveListBloc listBloc;
  late _MockChildBloc childBloc;

  setUp(() async {
    await sl.reset();
    listBloc = _MockLeaveListBloc();
    childBloc = _MockChildBloc();
    sl.registerFactory<LeaveRequestListBloc>(() => listBloc);
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1', className: 'Lớp Mầm 1')],
        selectedId: 's1',
      ),
    );
  });

  tearDown(sl.reset);

  testWidgets('P07: ParentLeaveRequestsPage có chip lọc trạng thái và AppFilterEmptyState với nút Xóa bộ lọc', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => listBloc.state).thenReturn(
      const LeaveRequestListState(
        status: LoadStatus.empty,
        studentId: 's1',
        statusFilter: 'rejected',
        allItems: [
          LeaveRequest(
            id: 'lr1',
            studentId: 's1',
            studentName: 'Bé An',
            startDate: '2026-12-03',
            endDate: '2026-12-03',
            reason: 'Bé bị cảm nhẹ',
            status: 'pending',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ChildSelectorBloc>.value(value: childBloc, child: const ParentLeaveRequestsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tất cả (1)'), findsOneWidget);
    expect(find.text('Chờ duyệt (1)'), findsOneWidget);
    expect(find.text('Từ chối (0)'), findsOneWidget);

    final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Xóa bộ lọc'), 200, scrollable: listScrollable);
    await tester.ensureVisible(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa bộ lọc'));
    verify(() => listBloc.add(const LeaveRequestStatusFilterChanged(null))).called(1);
  });
}
