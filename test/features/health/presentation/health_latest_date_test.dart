import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/health/presentation/pages/student_health_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockHealthBloc extends MockBloc<StudentHealthEvent, StudentHealthState> implements StudentHealthBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

void main() {
  testWidgets('P12: StudentHealthView hiển thị ngày đo gần nhất dưới ô Chiều cao / Cân nặng', (tester) async {
    final healthBloc = _MockHealthBloc();
    final childBloc = _MockChildBloc();
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1', className: 'Lớp Mầm 1')],
        selectedId: 's1',
      ),
    );
    when(() => healthBloc.state).thenReturn(
      StudentHealthState(
        status: LoadStatus.success,
        studentId: 's1',
        detail: StudentDetail(
          summary: const StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1', className: 'Lớp Mầm 1'),
          growthRecords: [GrowthRecord(date: DateTime(2026, 11, 20), heightCm: 98.5, weightKg: 15.2)],
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<StudentHealthBloc>.value(value: healthBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: const StudentHealthView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Ngày đo gần nhất: 20/11/2026'), findsOneWidget);
  });
}
