import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_allergy_callout.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/care_preview_sheet.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/sleep_time_helper.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/teacher_care_students_section.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockGetReports extends Mock implements GetClassCareReports {}

class _MockSaveReport extends Mock implements SaveClassCareReport {}

class _MockGetStudents extends Mock implements GetClassStudents {}

class _MockGetAlerts extends Mock implements GetClassroomDietaryAlerts {}

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

const _alerts = ClassroomDietaryAlerts(
  classroomName: 'Lớp Mầm 1',
  count: 1,
  blockedAllergens: ['Sữa bò'],
  alerts: [
    StudentDietaryAlert(
      studentId: 's1',
      studentName: 'Bé Nam',
      allergies: [StudentAllergyItem(allergen: 'Sữa bò', severity: 'severe')],
      medicalNote: 'Không dùng sữa công thức thường',
    ),
  ],
);

void main() {
  late _MockGetReports getReports;
  late _MockSaveReport saveReport;
  late _MockGetStudents getStudents;
  late _MockGetAlerts getAlerts;

  setUp(() {
    getReports = _MockGetReports();
    saveReport = _MockSaveReport();
    getStudents = _MockGetStudents();
    getAlerts = _MockGetAlerts();
    when(
      () => getReports(any(), cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => getStudents(
        classroomId: any(named: 'classroomId'),
        page: any(named: 'page'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(StudentPage(items: [], page: 1, total: 0, hasMore: false)));
  });

  blocTest<TeacherCareBloc, TeacherCareState>(
    'T03/T16: TeacherCareBloc tải cảnh báo dị ứng cùng sổ lớp',
    build: () {
      when(
        () => getAlerts('c1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_alerts));
      return TeacherCareBloc(
        getReports: getReports,
        saveReport: saveReport,
        getStudents: getStudents,
        getDietaryAlerts: getAlerts,
        today: () => '2026-12-03',
      );
    },
    act: (bloc) => bloc.add(const TeacherCareClassChanged('c1')),
    verify: (bloc) {
      expect(bloc.state.dietaryAlerts, _alerts);
      expect(bloc.state.dietaryAlertsFailure, isNull);
    },
  );

  blocTest<TeacherCareBloc, TeacherCareState>(
    'T03/T16: TeacherCareBloc ghi nhận dietaryAlertsFailure khi lỗi mạng (không nuốt lỗi)',
    build: () {
      when(
        () => getAlerts('c1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      return TeacherCareBloc(
        getReports: getReports,
        saveReport: saveReport,
        getStudents: getStudents,
        getDietaryAlerts: getAlerts,
        today: () => '2026-12-03',
      );
    },
    act: (bloc) => bloc.add(const TeacherCareClassChanged('c1')),
    verify: (bloc) {
      expect(bloc.state.dietaryAlerts, isNull);
      expect(bloc.state.dietaryAlertsFailure, isA<NetworkFailure>());
    },
  );

  testWidgets('T03/T16: CareAllergyCallout hiện cảnh báo đỏ + Thử lại khi lỗi (không nói Không có dị ứng)', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(_app(CareAllergyCallout(failure: const NetworkFailure(), onRetry: () => retried = true)));
    await tester.pumpAndSettle();

    expect(find.text('Không tải được cảnh báo dị ứng lớp'), findsOneWidget);
    expect(find.textContaining('Không có trẻ nào'), findsNothing);
    await tester.tap(find.text('Thử lại'));
    expect(retried, isTrue);
  });

  testWidgets('T16/T19: huy hiệu dị ứng hiện trong danh sách trẻ và màn xem trước sổ', (tester) async {
    const students = [StudentSummary(id: 's1', fullName: 'Bé Nam', studentCode: 'HS01')];
    await tester.pumpWidget(
      _app(
        TeacherCareStudentsSection(
          students: students,
          notes: const {'s1': 'Ăn hết khẩu phần riêng'},
          studentsFailure: null,
          dietaryAlertsByStudent: {'s1': _alerts.alerts.first},
          onRetryStudents: () {},
          onEditNote: (_) {},
          onOpenPersonalReport: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dị ứng: Sữa bò'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => showCarePreviewSheet(
              ctx,
              className: 'Lớp Mầm 1',
              draft: const CareReportDraft(
                classroomId: 'c1',
                dateKey: '2026-12-03',
                content: CareContent(meals: 'Cháo cá hồi'),
                notes: {'s1': 'Uống sữa hạt riêng'},
              ),
              students: students,
              dietaryAlerts: _alerts,
            ),
            child: const Text('Mở xem trước'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở xem trước'));
    await tester.pumpAndSettle();

    expect(find.text('Lớp có 1 trẻ cần lưu ý dị ứng/y tế'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dị ứng: Sữa bò'),
      200,
      scrollable: find.descendant(of: find.byType(DraggableScrollableSheet), matching: find.byType(Scrollable)),
    );
    expect(find.text('Dị ứng: Sữa bò'), findsOneWidget);
  });

  test('T17: formatSleepDuration từ chối end <= start và định dạng chuẩn HH:mm – HH:mm (X giờ Y phút)', () {
    expect(formatSleepDuration(const TimeOfDay(hour: 14, minute: 0), const TimeOfDay(hour: 14, minute: 0)), isNull);
    expect(formatSleepDuration(const TimeOfDay(hour: 14, minute: 30), const TimeOfDay(hour: 12, minute: 0)), isNull);
    expect(
      formatSleepDuration(const TimeOfDay(hour: 12, minute: 0), const TimeOfDay(hour: 14, minute: 15)),
      '12:00 – 14:15 (2 giờ 15 phút)',
    );
  });
}
