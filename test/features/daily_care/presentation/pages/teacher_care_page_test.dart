import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/teacher_care_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherCareBloc extends MockBloc<TeacherCareEvent, TeacherCareState> implements TeacherCareBloc {}

const _classroom = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 2);
const _student = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01', classroomId: 'c1');

void main() {
  late _MockClassSelectorBloc classBloc;
  late _MockTeacherCareBloc careBloc;

  setUpAll(() {
    registerFallbackValue(const TeacherCareRefreshed());
    registerFallbackValue(const ClassSelectorRefreshed());
  });

  setUp(() {
    classBloc = _MockClassSelectorBloc();
    careBloc = _MockTeacherCareBloc();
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
        BlocProvider<TeacherCareBloc>.value(value: careBloc),
      ],
      child: const TeacherCareView(),
    ),
  );

  testWidgets('hiển thị form 4 mục, học sinh, mở preview và yêu cầu xác nhận gửi tới đúng phụ huynh', (tester) async {
    const draft = CareReportDraft(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      content: CareContent(activities: 'Hát múa'),
      notes: {'s1': 'Bé ăn ngon'},
    );
    when(() => careBloc.state).thenReturn(
      const TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        status: LoadStatus.success,
        students: [_student],
        draft: draft,
        baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-11-30'),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Lớp Mầm 1'), findsOneWidget);
    expect(find.text('Xem lại trước khi gửi'), findsOneWidget);

    await tester.tap(find.text('Xem lại trước khi gửi'));
    await tester.pumpAndSettle();
    expect(find.text('Xem lại sổ chăm sóc'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Bé ăn ngon'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Bé ăn ngon'), findsWidgets);

    await tester.tap(find.text('Gửi sổ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lưu ý riêng chỉ gửi tới phụ huynh của bé đó'), findsOneWidget);
  });
}
