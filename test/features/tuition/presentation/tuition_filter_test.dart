import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_list_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/pages/tuition_list_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockTuitionBloc extends MockBloc<TuitionListEvent, TuitionListState> implements TuitionListBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

void main() {
  late _MockTuitionBloc tuitionBloc;
  late _MockChildBloc childBloc;

  setUp(() async {
    await sl.reset();
    tuitionBloc = _MockTuitionBloc();
    childBloc = _MockChildBloc();
    sl.registerFactory<TuitionListBloc>(() => tuitionBloc);
    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé An', classroomId: 'c1', className: 'Lớp Mầm 1')],
        selectedId: 's1',
      ),
    );
  });

  tearDown(sl.reset);

  testWidgets('P10: TuitionListPage lọc Chưa đóng / Đã đóng và hiện AppFilterEmptyState khi rỗng', (tester) async {
    when(() => tuitionBloc.state).thenReturn(
      const TuitionListState(
        status: LoadStatus.success,
        studentId: 's1',
        invoices: [
          TuitionInvoice(
            id: 'inv1',
            studentId: 's1',
            period: '12-2026',
            totalAmount: 3500000,
            paidAmount: 0,
            status: 'unpaid',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ChildSelectorBloc>.value(value: childBloc, child: const TuitionListPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Đã đóng (0)'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Đã đóng (0)'));
    await tester.pumpAndSettle();

    expect(find.text('Không có hóa đơn phù hợp bộ lọc'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Xóa bộ lọc'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();

    expect(find.text('Không có hóa đơn phù hợp bộ lọc'), findsNothing);
  });
}
