import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/leave_request_form_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/parent_leave_requests_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/teacher_leave_requests_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockLeaveListBloc extends MockBloc<LeaveRequestListEvent, LeaveRequestListState>
    implements LeaveRequestListBloc {}

class _MockLeaveFormBloc extends MockBloc<LeaveRequestFormEvent, LeaveRequestFormState>
    implements LeaveRequestFormBloc {}

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1', classroomId: 'cls-1');
const _classroom = Classroom(id: 'cls-1', name: 'Lớp Mầm 1', studentCount: 20);

const _sampleRequest = LeaveRequest(
  id: 'lr-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  requesterName: 'Chị Ngọc',
  startDate: '2026-12-01',
  endDate: '2026-12-02',
  reason: 'Bé đi khám sức khỏe định kỳ',
  status: 'approved',
  reviewerName: 'Cô Hiệu Trưởng',
  reviewNote: 'Nhà trường đã duyệt đơn nghỉ.',
);

Widget _app(Widget home, {required RoleTheme role}) {
  return MaterialApp(
    theme: AppTheme.build(role, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: home,
  );
}

void main() {
  late _MockChildSelectorBloc childBloc;
  late _MockClassSelectorBloc classBloc;
  late _MockLeaveListBloc listBloc;
  late _MockLeaveFormBloc formBloc;

  setUpAll(() {
    registerFallbackValue(const LeaveRequestListStarted(studentId: 'stu-1'));
    registerFallbackValue(const LeaveRequestStatusFilterChanged('pending'));
    registerFallbackValue(
      LeaveRequestSubmitted(
        LeaveRequestDraft(
          studentId: 'stu-1',
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 1),
          reason: 'Lý do hợp lệ',
        ),
      ),
    );
  });

  setUp(() async {
    await sl.reset();
    childBloc = _MockChildSelectorBloc();
    classBloc = _MockClassSelectorBloc();
    listBloc = _MockLeaveListBloc();
    formBloc = _MockLeaveFormBloc();
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
    when(
      () => classBloc.state,
    ).thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'cls-1'));
    sl
      ..registerFactory<LeaveRequestListBloc>(() => listBloc)
      ..registerFactory<LeaveRequestFormBloc>(() => formBloc);
  });

  tearDown(() async => sl.reset());

  testWidgets('ParentLeaveRequestsPage hiển thị đơn, ghi chú duyệt và nút tạo đơn', (tester) async {
    when(() => listBloc.state).thenReturn(
      LeaveRequestListState(
        status: LoadStatus.success,
        studentId: 'stu-1',
        allItems: const [_sampleRequest],
        lastUpdated: DateTime.utc(2026, 11, 30, 4),
      ),
    );

    await tester.pumpWidget(
      BlocProvider<ChildSelectorBloc>.value(
        value: childBloc,
        child: _app(const ParentLeaveRequestsPage(), role: RoleTheme.parent),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bé đi khám sức khỏe định kỳ'), findsOneWidget);
    expect(find.text('Nhà trường đã duyệt đơn nghỉ.'), findsOneWidget);
    expect(find.text('Tạo đơn mới'), findsOneWidget);
  });

  testWidgets('TeacherLeaveRequestsPage có ClassSwitcher, AppFilterChip và TUYỆT ĐỐI KHÔNG có nút duyệt', (
    tester,
  ) async {
    when(() => listBloc.state).thenReturn(
      LeaveRequestListState(
        status: LoadStatus.success,
        classroomId: 'cls-1',
        allItems: const [_sampleRequest],
        lastUpdated: DateTime.utc(2026, 11, 30, 4),
      ),
    );

    await tester.pumpWidget(
      BlocProvider<ClassSelectorBloc>.value(
        value: classBloc,
        child: _app(const TeacherLeaveRequestsPage(), role: RoleTheme.teacher),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lớp Mầm 1'), findsOneWidget);
    expect(find.text('Bé Gia Hân'), findsOneWidget);
    expect(find.textContaining('Chờ duyệt'), findsOneWidget);
    expect(find.textContaining('Đã duyệt'), findsWidgets);
    // SECURITY: giáo viên không có bất kỳ nút duyệt hoặc từ chối nào.
    expect(find.widgetWithText(FilledButton, 'Duyệt'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Từ chối'), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.tap(find.textContaining('Chờ duyệt'));
    verify(() => listBloc.add(const LeaveRequestStatusFilterChanged('pending'))).called(1);
  });

  testWidgets('LeaveRequestFormPage hiển thị thông điệp server khi bị lỗi 409', (tester) async {
    whenListen(
      formBloc,
      Stream.fromIterable(const [
        LeaveRequestFormState(status: SubmitStatus.submitting),
        LeaveRequestFormState(
          status: SubmitStatus.failure,
          failure: ConflictFailure(message: 'Đã có đơn chờ duyệt hoặc được duyệt trong khoảng ngày này'),
        ),
      ]),
      initialState: const LeaveRequestFormState(),
    );

    await tester.pumpWidget(
      BlocProvider<ChildSelectorBloc>.value(
        value: childBloc,
        child: _app(const LeaveRequestFormPage(), role: RoleTheme.parent),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đã có đơn chờ duyệt hoặc được duyệt trong khoảng ngày này'), findsOneWidget);
  });
}
