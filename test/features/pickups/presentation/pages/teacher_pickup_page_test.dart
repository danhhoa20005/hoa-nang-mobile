import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

const _classroom = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 2);

void main() {
  late _MockClassSelectorBloc classBloc;
  late _MockTeacherPickupBloc pickupBloc;

  setUpAll(() {
    registerFallbackValue(const TeacherPickupRefreshed());
    registerFallbackValue(const ClassSelectorRefreshed());
  });

  setUp(() {
    classBloc = _MockClassSelectorBloc();
    pickupBloc = _MockTeacherPickupBloc();
    when(
      () => classBloc.state,
    ).thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'c1'));
  });

  Widget buildApp() => MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<ClassSelectorBloc>.value(value: classBloc),
        BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
      ],
      child: const TeacherPickupView(),
    ),
  );

  testWidgets('sheet bàn giao khóa nút Xác nhận cho tới khi tích Đã đối chiếu danh tính người đón', (tester) async {
    final today = SchoolTime.todayKey();
    when(() => pickupBloc.state).thenReturn(
      TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          classroomName: 'Lớp Mầm 1',
          pickupDate: today,
          summary: const PickupRosterSummary(totalStudents: 2, presentCount: 2, departedCount: 1, waitingCount: 1),
          roster: const [
            PickupRosterItem(
              studentId: 's1',
              fullName: 'Bé Gia Hân',
              attendanceStatus: 'present',
              isPresentToday: true,
              pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Mẹ Ngọc', relationship: 'Mẹ')],
            ),
            PickupRosterItem(
              studentId: 's2',
              fullName: 'Bé Bảo Ngọc',
              attendanceStatus: 'present',
              isPresentToday: true,
              departed: true,
              confirmedPickupId: 'cp2',
              departedPickerName: 'Mẹ Trang',
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Bé Gia Hân'), findsOneWidget);
    await tester.tap(find.text('Bàn giao'));
    await tester.pumpAndSettle();

    expect(find.text('Xác nhận bàn giao trẻ'), findsOneWidget);
    final confirmBtnBefore = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Xác nhận bàn giao'), matching: find.byType(FilledButton)),
    );
    expect(confirmBtnBefore.onPressed, isNull);

    await tester.tap(find.text('Đã đối chiếu danh tính người đón'));
    await tester.pumpAndSettle();

    final confirmBtnAfter = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Xác nhận bàn giao'), matching: find.byType(FilledButton)),
    );
    expect(confirmBtnAfter.onPressed, isNotNull);
  });

  testWidgets('hoàn tác chỉ hiện ở trẻ đã về và khóa nút xác nhận tới khi nhập lý do', (tester) async {
    final today = SchoolTime.todayKey();
    when(() => pickupBloc.state).thenReturn(
      TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        filter: PickupRosterFilter.departed,
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          classroomName: 'Lớp Mầm 1',
          pickupDate: today,
          summary: const PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 1, waitingCount: 0),
          roster: const [
            PickupRosterItem(
              studentId: 's2',
              fullName: 'Bé Bảo Ngọc',
              attendanceStatus: 'present',
              isPresentToday: true,
              departed: true,
              confirmedPickupId: 'cp2',
              departedPickerName: 'Mẹ Trang',
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Hoàn tác'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();

    expect(find.text('Hoàn tác bàn giao trẻ?'), findsOneWidget);
    final dialogButtons = find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(dialogButtons).onPressed, isNull);

    await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'Nhầm bé');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(dialogButtons).onPressed, isNotNull);
  });
}
