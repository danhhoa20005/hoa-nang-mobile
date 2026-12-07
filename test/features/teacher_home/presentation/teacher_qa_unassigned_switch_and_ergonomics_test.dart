import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/app/theme/app_tokens.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/class_students_page.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/domain/repositories/teacher_home_repository.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockTeacherHomeRepo extends Mock implements TeacherHomeRepository {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockClassStudentsBloc extends MockBloc<ClassStudentsEvent, ClassStudentsState> implements ClassStudentsBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

void main() {
  group('STT 99 & 100: Giáo viên chưa phân công lớp & đổi nhanh Lớp A -> B -> A', () {
    testWidgets('Giáo viên 0 lớp hiển thị trạng thái chưa được phân công rõ ràng trên Lớp học & Đón trả', (
      tester,
    ) async {
      final classBloc = _MockClassSelectorBloc();
      final studentsBloc = _MockClassStudentsBloc();
      final pickupBloc = _MockTeacherPickupBloc();

      when(() => classBloc.state).thenReturn(const ClassSelectorState(status: LoadStatus.empty));
      when(() => studentsBloc.state).thenReturn(const ClassStudentsState());
      when(() => pickupBloc.state).thenReturn(const TeacherPickupState());

      Widget wrap(Widget child) => MultiBlocProvider(
        providers: [
          BlocProvider<ClassSelectorBloc>.value(value: classBloc),
          BlocProvider<ClassStudentsBloc>.value(value: studentsBloc),
          BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
        ],
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      );

      await tester.pumpWidget(wrap(const ClassStudentsView()));
      await tester.pumpAndSettle();
      expect(find.textContaining('chưa được phân công'), findsOneWidget);

      await tester.pumpWidget(wrap(const TeacherPickupView()));
      await tester.pumpAndSettle();
      expect(find.textContaining('chưa được phân công'), findsOneWidget);
      verifyNever(() => pickupBloc.add(const TeacherPickupClassChanged('')));
    });

    test('TeacherHomeBloc đổi nhanh Lớp A -> B -> A bỏ qua kết quả trễ của Lớp B và xóa sạch khi Cleared', () async {
      final repo = _MockTeacherHomeRepo();
      final slowClassB = Completer<Result<ClassOverview>>();

      when(
        () => repo.getUnreadNotificationCount(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(1));
      when(
        () => repo.getTodayCareOverview(
          any(),
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(TodayCareOverview(hasSentClassReport: false)));
      when(
        () => repo.getPickupOverview(
          any(),
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          PickupOverview(totalStudents: 20, presentCount: 18, departedCount: 2, waitingCount: 16),
        ),
      );
      when(
        () => repo.getPendingLeaves(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getDietaryAlerts(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(DietaryAlertsOverview(classroomName: 'MGB3C', count: 1)));
      when(
        () => repo.getOperationalAlerts(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.getClassOverview(any(), cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
        final cid = inv.positionalArguments.first as String;
        if (cid == 'cls-B') return slowClassB.future;
        return Future.value(
          const Result.success(
            ClassOverview(
              className: 'Lớp Mầm 3C',
              totalStudents: 20,
              present: 18,
              late: 1,
              absent: 0,
              absentPermission: 1,
            ),
          ),
        );
      });

      final bloc = TeacherHomeBloc(repository: repo, clock: () => DateTime.utc(2026, 12, 5, 2));
      bloc
        ..add(const TeacherHomeStarted('cls-A'))
        ..add(const TeacherHomeStarted('cls-B'))
        ..add(const TeacherHomeStarted('cls-A'));

      await Future<void>.delayed(const Duration(milliseconds: 25));
      slowClassB.complete(
        const Result.success(
          ClassOverview(
            className: 'Lớp Chồi B (cũ)',
            totalStudents: 25,
            present: 25,
            late: 0,
            absent: 0,
            absentPermission: 0,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 25));

      expect(bloc.state.classroomId, 'cls-A');
      expect(bloc.state.classOverview.data?.className, 'Lớp Mầm 3C');

      bloc.add(const TeacherHomeCleared());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.classroomId, isNull);
      expect(bloc.state.classOverview.data, isNull);
      await bloc.close();
    });
  });

  group('STT 101: Thao tác một tay đứng lớp ở 320dp Dark + 200% font & vùng chạm >= 48dp', () {
    testWidgets('ClassStudentsView ở 320x640 Dark + 200% font không tràn và nút chính >= 48dp', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final classBloc = _MockClassSelectorBloc();
      final studentsBloc = _MockClassStudentsBloc();
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'MGB3C', studentCount: 3)],
          selectedId: 'c1',
        ),
      );
      when(() => studentsBloc.state).thenReturn(
        const ClassStudentsState(
          classroomId: 'c1',
          status: LoadStatus.success,
          students: [StudentSummary(id: 's1', fullName: 'Nguyễn Minh Anh', studentCode: '26270001')],
          attendanceByStudent: {
            's1': AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-12-05', rawStatus: 'present'),
          },
          dietaryFlagsByStudent: {'s1': ClassroomStudentDietFlag(allergensSummary: 'Tôm, cua')},
        ),
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<ClassStudentsBloc>.value(value: studentsBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.teacher, Brightness.dark),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ClassStudentsView(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final attendanceBtnRect = tester.getRect(
        find.ancestor(of: find.text('Điểm danh lớp'), matching: find.byType(Semantics)).first,
      );
      expect(attendanceBtnRect.height, greaterThanOrEqualTo(AppSizes.minTouch));
    });
  });
}
