import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/pages/parent_attendance_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentAttendanceBloc extends MockBloc<ParentAttendanceEvent, ParentAttendanceState>
    implements ParentAttendanceBloc {}

const _s1 = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01');
const _s2 = StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', studentCode: 'HS02');

void main() {
  setUpAll(() {
    registerFallbackValue(AttendanceStatus.present);
    registerFallbackValue(const ParentAttendanceCleared());
  });

  test('B-02: SaveClassAttendance quy cả TimeoutFailure và NetworkFailure về RowSaveStatus.unknown', () async {
    final repo = _MockAttendanceRepo();
    final useCase = SaveClassAttendance(repo);

    when(
      () => repo.createBulk(
        classroomId: 'c1',
        dateKey: '2026-12-05',
        changes: any(named: 'changes'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure()));

    final outcome = await useCase(
      classroomId: 'c1',
      dateKey: '2026-12-05',
      changes: const [AttendanceChange(studentId: 's1', status: AttendanceStatus.present, note: 'Đúng giờ')],
    );

    expect(outcome.hasUnknown, isTrue);
    expect(outcome.rows.single.status, RowSaveStatus.unknown);
  });

  blocTest<TeacherAttendanceBloc, TeacherAttendanceState>(
    'B-06: TeacherAttendanceBloc giữ nguyên nháp dirty cho dòng unknown chưa lên server và xóa dirty cho dòng đã lên server',
    build: () {
      final studentRepo = _MockStudentRepo();
      final attRepo = _MockAttendanceRepo();

      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: '',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(StudentPage(items: [_s1, _s2], page: 1, hasMore: false, total: 2)),
      );
      when(
        () => attRepo.createBulk(
          classroomId: 'c1',
          dateKey: '2026-12-05',
          changes: any(named: 'changes'),
        ),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      // Giả lập server thực chất đã lưu được s1 nhưng chưa lưu được s2 trước khi mất kết nối:
      when(
        () => attRepo.getClassAttendance(
          'c1',
          dateKey: '2026-12-05',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          AttendanceRecord(id: 'r1', studentId: 's1', dateKey: '2026-12-05', rawStatus: 'present', note: 'Vui vẻ'),
        ]),
      );

      return TeacherAttendanceBloc(
        getClassStudents: GetClassStudents(studentRepo),
        getClassAttendance: GetClassAttendance(attRepo),
        saveClassAttendance: SaveClassAttendance(attRepo),
        clock: () => DateTime(2026, 12, 5, 8),
      );
    },
    seed: () => const TeacherAttendanceState(
      classroomId: 'c1',
      dateKey: '2026-12-05',
      status: LoadStatus.success,
      rows: [
        AttendanceRow(student: _s1, draftStatus: AttendanceStatus.present, draftNote: 'Vui vẻ'),
        AttendanceRow(student: _s2, draftStatus: AttendanceStatus.absentPermission, draftNote: 'Xin nghỉ phép'),
      ],
    ),
    act: (b) => b.add(const TeacherAttendanceSubmitted()),
    verify: (b) {
      expect(b.state.outcome?.hasUnknown, isTrue);
      // s1 đã được phản ánh trên server nên không còn dirty.
      expect(b.state.rows[0].isDirty, isFalse);
      expect(b.state.rows[0].record?.id, 'r1');
      // s2 chưa có trên server nên bản nháp status + note được giữ nguyên để giáo viên đối soát và lưu lại.
      expect(b.state.rows[1].isDirty, isTrue);
      expect(b.state.rows[1].draftStatus, AttendanceStatus.absentPermission);
      expect(b.state.rows[1].draftNote, 'Xin nghỉ phép');
    },
  );

  testWidgets('B-09: ParentAttendanceView xử lý ChildScope loading/failure và xóa dữ liệu khi selectedId về null', (
    tester,
  ) async {
    final childController = StreamController<ChildSelectorState>.broadcast();
    addTearDown(childController.close);
    final childBloc = _MockChildBloc();
    final parentBloc = _MockParentAttendanceBloc();

    const loadingState = ChildSelectorState(status: LoadStatus.loading);
    whenListen(childBloc, childController.stream, initialState: loadingState);
    when(() => parentBloc.state).thenReturn(const ParentAttendanceState());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ParentAttendanceBloc>.value(value: parentBloc),
          ],
          child: const ParentAttendanceView(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(AppSkeleton), findsOneWidget);

    const failureState = ChildSelectorState(status: LoadStatus.failure, failure: NetworkFailure());
    when(() => childBloc.state).thenReturn(failureState);
    childController.add(failureState);
    await tester.pumpAndSettle();
    expect(find.byType(AppErrorState), findsOneWidget);

    const selectedState = ChildSelectorState(status: LoadStatus.success, children: [_s1], selectedId: 's1');
    when(() => childBloc.state).thenReturn(selectedState);
    when(
      () => parentBloc.state,
    ).thenReturn(ParentAttendanceState(studentId: 's1', month: DateTime(2026, 12), status: LoadStatus.success));
    childController.add(selectedState);
    await tester.pumpAndSettle();

    // Khi phiên chọn con bị xóa (selectedId == null), phát ParentAttendanceCleared để không giữ dữ liệu bé cũ.
    const clearedState = ChildSelectorState(status: LoadStatus.empty);
    when(() => childBloc.state).thenReturn(clearedState);
    childController.add(clearedState);
    await tester.pumpAndSettle();
    verify(() => parentBloc.add(const ParentAttendanceCleared())).called(1);
  });
}
