import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/class_students_page.dart';
import 'package:school_mobile/features/classrooms/presentation/pages/student_detail_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockClassStudentsBloc extends MockBloc<ClassStudentsEvent, ClassStudentsState> implements ClassStudentsBloc {}

class _MockStudentDetailBloc extends MockBloc<StudentDetailEvent, StudentDetailState> implements StudentDetailBloc {}

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  testWidgets('ClassStudentsView hiển thị thanh tìm kiếm, chip lọc, thẻ học sinh và nút tải thêm', (tester) async {
    final classBloc = _MockClassSelectorBloc();
    final studentsBloc = _MockClassStudentsBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 12)],
        selectedId: 'c1',
      ),
    );
    when(() => studentsBloc.state).thenReturn(
      ClassStudentsState(
        classroomId: 'c1',
        status: LoadStatus.success,
        students: const [StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01')],
        attendanceByStudent: const {
          's1': AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present'),
        },
        hasMore: true,
        total: 12,
        lastUpdated: DateTime(2026, 11, 30, 8),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<ClassStudentsBloc>.value(value: studentsBloc),
          ],
          child: const ClassStudentsView(),
        ),
      ),
    );

    expect(find.text('Danh sách lớp'), findsOneWidget);
    expect(find.text('Mầm 1'), findsOneWidget);
    expect(find.text('Bé Gia Hân'), findsOneWidget);
    expect(find.text('Tải thêm học sinh'), findsOneWidget);

    await tester.tap(find.text('Tải thêm học sinh'));
    verify(() => studentsBloc.add(const ClassStudentsNextPageRequested())).called(1);
  });

  testWidgets('StudentDetailView hiển thị cảnh báo dị ứng nổi bật, người đón, tăng trưởng và nút nhắn phụ huynh', (
    tester,
  ) async {
    final detailBloc = _MockStudentDetailBloc();
    when(() => detailBloc.state).thenReturn(
      StudentDetailState(
        studentId: 's1',
        status: LoadStatus.success,
        detail: StudentDetail(
          summary: const StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01', className: 'Mầm 1'),
          allergies: const ['Hải sản', 'Đậu phộng'],
          diseaseNote: 'Hen nhẹ',
          authorizedPickers: const [
            AuthorizedPicker(id: 'p1', fullName: 'Nguyễn Văn Bố', phone: '0901234567', relationship: 'Bố'),
          ],
          growthRecords: [GrowthRecord(date: DateTime(2026, 11, 1), heightCm: 98.5, weightKg: 15.2)],
          vaccinations: [VaccinationRecord(name: 'Cúm mùa (mũi 1)', date: DateTime(2026, 10, 15))],
        ),
        attendanceStatus: LoadStatus.success,
        attendanceRecords: const [
          AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present'),
        ],
        lastUpdated: DateTime(2026, 11, 30, 8),
      ),
    );

    await tester.pumpWidget(
      _wrap(BlocProvider<StudentDetailBloc>.value(value: detailBloc, child: const StudentDetailView())),
    );

    expect(find.text('Cảnh báo dị ứng & bệnh nền'), findsOneWidget);
    expect(find.text('Hải sản'), findsOneWidget);
    expect(find.text('Nhắn tin phụ huynh'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Nguyễn Văn Bố'), 250);
    expect(find.text('0901234567'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Cúm mùa (mũi 1)'), 250);
    expect(find.text('Cúm mùa (mũi 1)'), findsOneWidget);
  });

  testWidgets('StudentDetailView hiển thị AppErrorState đúng ngữ cảnh khi 403/404', (tester) async {
    final detailBloc = _MockStudentDetailBloc();
    when(() => detailBloc.state).thenReturn(
      const StudentDetailState(
        studentId: 's_other',
        status: LoadStatus.failure,
        failure: ForbiddenFailure(message: 'Ngoài lớp phụ trách'),
      ),
    );

    await tester.pumpWidget(
      _wrap(BlocProvider<StudentDetailBloc>.value(value: detailBloc, child: const StudentDetailView())),
    );

    expect(find.text('Ngoài lớp phụ trách'), findsOneWidget);
    expect(find.text('Nhắn tin phụ huynh'), findsNothing);
  });
}
