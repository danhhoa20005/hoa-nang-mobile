import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/teacher_care_page.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/student_daily_report_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockCareRepo extends Mock implements DailyCareRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockClassBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherCareBloc extends MockBloc<TeacherCareEvent, TeacherCareState> implements TeacherCareBloc {}

class _MockStudentDailyReportBloc extends MockBloc<StudentDailyReportEvent, StudentDailyReportState>
    implements StudentDailyReportBloc {}

const _student = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1', className: 'Lớp Mầm 1');
const _classroom = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 15);

void main() {
  setUpAll(() {
    registerFallbackValue(const TeacherCareRefreshed());
    registerFallbackValue(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-12-05'));
    registerFallbackValue(const CareReportDraft(classroomId: 'c1', dateKey: '2026-12-05'));
  });

  blocTest<TeacherCareBloc, TeacherCareState>(
    'B-02: TeacherCareBloc coi NetworkFailure khi lưu là unknown-write và xóa submitFailure sau khi đối soát server',
    build: () {
      final careRepo = _MockCareRepo();
      final studentRepo = _MockStudentRepo();
      when(() => careRepo.saveClassCareReport(any())).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(() => careRepo.getClassCareReports('c1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([
          ClassCareReport(
            id: 'rep-1',
            classroomId: 'c1',
            dateKey: '2026-12-05',
            content: CareContent(meals: 'Bé ăn hết suất'),
          ),
        ]),
      );
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(StudentPage(items: [_student], page: 1, hasMore: false, total: 1)),
      );
      return TeacherCareBloc(
        getReports: GetClassCareReports(careRepo),
        saveReport: SaveClassCareReport(careRepo),
        getStudents: GetClassStudents(studentRepo),
        today: () => '2026-12-05',
        now: () => DateTime(2026, 12, 5, 11),
      );
    },
    seed: () => const TeacherCareState(
      classroomId: 'c1',
      dateKey: '2026-12-05',
      status: LoadStatus.success,
      students: [_student],
      draft: CareReportDraft(
        classroomId: 'c1',
        dateKey: '2026-12-05',
        content: CareContent(meals: 'Bé ăn hết suất'),
      ),
      baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-12-05'),
    ),
    act: (b) async {
      b.add(const TeacherCareSubmitted());
      await Future<void>.delayed(Duration.zero);
      b.add(const TeacherCareRefreshed());
    },
    wait: const Duration(milliseconds: 30),
    verify: (b) {
      expect(b.state.submitStatus, SubmitStatus.idle);
      expect(b.state.submitFailure, isNull);
      expect(b.state.isDirty, isFalse);
    },
  );

  testWidgets('B-02: TeacherCareView và StudentDailyReportSheet hiển thị AppUnknownWriteState khi NetworkFailure', (
    tester,
  ) async {
    final classBloc = _MockClassBloc();
    final careBloc = _MockTeacherCareBloc();
    final personalBloc = _MockStudentDailyReportBloc();

    when(
      () => classBloc.state,
    ).thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'c1'));
    when(() => careBloc.state).thenReturn(
      const TeacherCareState(
        classroomId: 'c1',
        dateKey: '2026-12-05',
        status: LoadStatus.success,
        students: [_student],
        draft: CareReportDraft(
          classroomId: 'c1',
          dateKey: '2026-12-05',
          content: CareContent(meals: 'Bé ăn hết suất'),
        ),
        baseline: CareReportDraft(classroomId: 'c1', dateKey: '2026-12-05'),
        submitStatus: SubmitStatus.failure,
        submitFailure: NetworkFailure(),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherCareBloc>.value(value: careBloc),
          ],
          child: const TeacherCareView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => careBloc.add(const TeacherCareRefreshed())).called(1);

    when(() => personalBloc.state).thenReturn(
      const StudentDailyReportState(
        studentId: 's1',
        dateKey: '2026-12-05',
        status: LoadStatus.success,
        submitStatus: SubmitStatus.failure,
        submitFailure: NetworkFailure(),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (ctx) => Scaffold(
            body: TextButton(
              onPressed: () => showStudentDailyReportSheet(
                ctx,
                studentId: 's1',
                studentName: 'Bé Gia Hân',
                dateKey: '2026-12-05',
                bloc: personalBloc,
              ),
              child: const Text('Mở nhật ký bé'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở nhật ký bé'));
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
  });
}
