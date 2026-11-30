import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/health/presentation/pages/student_health_page.dart';
import 'package:school_mobile/features/health/presentation/pages/student_profile_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockStudentHealthBloc extends MockBloc<StudentHealthEvent, StudentHealthState> implements StudentHealthBloc {}

void main() {
  const summary = StudentSummary(
    id: 's1',
    fullName: 'Bé Giả Lập',
    studentCode: 'HS99',
    classroomId: 'c1',
    className: 'Lớp Mầm 1',
    gender: 'female',
  );
  final detail = StudentDetail(
    summary: summary,
    address: '123 Đường Mẫu',
    bloodType: 'A+',
    allergies: const ['Đậu phộng — Nổi mẩn', 'Sữa bò'],
    allergyItems: const [
      StudentAllergyItem(allergen: 'Đậu phộng', severity: 'severe', note: 'Nổi mẩn'),
      StudentAllergyItem(allergen: 'Sữa bò', severity: 'mild'),
    ],
    diseaseNote: 'Cần giữ ấm cổ họng',
    growthRecords: [
      GrowthRecord(date: DateTime(2026, 9, 1), heightCm: 94.0, weightKg: 13.5),
      GrowthRecord(date: DateTime(2026, 11, 1), heightCm: 96.5, weightKg: 14.2),
    ],
    vaccinations: [VaccinationRecord(name: 'Sởi', doseNumber: 2, date: DateTime(2026, 10, 12))],
    authorizedPickers: const [
      AuthorizedPicker(
        id: 'p1',
        fullName: 'Chị Mẫu',
        phone: '0900000001',
        relationship: 'Mẹ',
        vehicleType: 'Xe máy',
        vehiclePlate: '29A1-12345',
      ),
    ],
    emergencyContactName: 'Anh Mẫu',
    emergencyContactPhone: '0900000002',
  );

  Widget wrap(
    Widget child, {
    required ChildSelectorBloc childBloc,
    required StudentHealthBloc healthBloc,
    Locale locale = const Locale('vi'),
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          BlocProvider<StudentHealthBloc>.value(value: healthBloc),
        ],
        child: child,
      ),
    );
  }

  testWidgets('StudentHealthView hiển thị số liệu, badge mức độ dị ứng, mũi tiêm theo locale và Semantics biểu đồ', (
    tester,
  ) async {
    final childBloc = _MockChildSelectorBloc();
    final healthBloc = _MockStudentHealthBloc();
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1'));
    when(() => healthBloc.state).thenReturn(
      StudentHealthState(
        status: LoadStatus.success,
        studentId: 's1',
        detail: detail,
        lastUpdated: DateTime(2026, 11, 30, 8, 30),
      ),
    );

    await tester.pumpWidget(wrap(const StudentHealthView(), childBloc: childBloc, healthBloc: healthBloc));
    await tester.pumpAndSettle();

    expect(find.text('96.5 cm'), findsOneWidget);
    expect(find.text('14.2 kg'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Biểu đồ tăng trưởng Chiều cao.*2 lần đo')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Đậu phộng'), 200);
    expect(find.text('Đậu phộng'), findsOneWidget);
    expect(find.text('Nặng'), findsOneWidget);
    expect(find.text('Sữa bò'), findsOneWidget);
    expect(find.text('Nhẹ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('A+'), 200);
    expect(find.text('A+'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sởi (Mũi 2)'), 200);
    expect(find.text('Sởi (Mũi 2)'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Gửi yêu cầu cập nhật hồ sơ'), 200);
    expect(find.text('Gửi yêu cầu cập nhật hồ sơ'), findsOneWidget);
  });

  testWidgets('P2-24: StudentHealthView định dạng số mũi tiêm theo locale tiếng Anh (Dose 2)', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final healthBloc = _MockStudentHealthBloc();
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1'));
    when(
      () => healthBloc.state,
    ).thenReturn(StudentHealthState(status: LoadStatus.success, studentId: 's1', detail: detail));

    await tester.pumpWidget(
      wrap(const StudentHealthView(), childBloc: childBloc, healthBloc: healthBloc, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Sởi (Dose 2)'), 200);
    expect(find.text('Sởi (Dose 2)'), findsOneWidget);
  });

  testWidgets('StudentProfileView hiển thị mã HS, địa chỉ, giới tính chuẩn hóa và người được phép đón', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final healthBloc = _MockStudentHealthBloc();
    const otherSummary = StudentSummary(
      id: 's2',
      fullName: 'Bé Khác',
      studentCode: 'HS88',
      classroomId: 'c1',
      className: 'Lớp Mầm 1',
      gender: 'other',
    );
    final otherDetail = StudentDetail(
      summary: otherSummary,
      address: '123 Đường Mẫu',
      authorizedPickers: detail.authorizedPickers,
    );
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [otherSummary], selectedId: 's2'));
    when(
      () => healthBloc.state,
    ).thenReturn(StudentHealthState(status: LoadStatus.success, studentId: 's2', detail: otherDetail));

    await tester.pumpWidget(wrap(const StudentProfileView(), childBloc: childBloc, healthBloc: healthBloc));
    await tester.pumpAndSettle();

    expect(find.text('HS88'), findsOneWidget);
    expect(find.text('Khác'), findsOneWidget);
    expect(find.text('123 Đường Mẫu'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Chị Mẫu'), 200);
    expect(find.text('Chị Mẫu'), findsOneWidget);
    expect(find.text('Xe máy · 29A1-12345'), findsOneWidget);
  });

  testWidgets('P1-09: StudentHealthView pull-to-refresh an toàn khi BLoC đóng giữa chừng', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final healthBloc = _MockStudentHealthBloc();
    final controller = StreamController<StudentHealthState>.broadcast();
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1'));
    whenListen(
      healthBloc,
      controller.stream,
      initialState: StudentHealthState(status: LoadStatus.success, studentId: 's1', detail: detail),
    );

    await tester.pumpWidget(wrap(const StudentHealthView(), childBloc: childBloc, healthBloc: healthBloc));
    await tester.pumpAndSettle();

    final refresh = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
    final future = refresh.onRefresh();
    await controller.close();
    await expectLater(future, completes);
  });
}
