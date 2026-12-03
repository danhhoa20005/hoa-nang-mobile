import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/staff_timekeeping/data/mappers/staff_timekeeping_mapper.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/internal_notices_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timesheets_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/internal_notices_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/widgets/timekeeping_lists.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockGetTimesheets extends Mock implements GetMyTimesheets {}

class _MockRespondTimesheet extends Mock implements RespondTimesheet {}

class _MockNoticesBloc extends MockBloc<InternalNoticesEvent, InternalNoticesState> implements InternalNoticesBloc {}

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  late _MockGetTimesheets getTimesheets;
  late _MockRespondTimesheet respondTimesheet;

  setUp(() {
    getTimesheets = _MockGetTimesheets();
    respondTimesheet = _MockRespondTimesheet();
  });

  blocTest<MyTimesheetsBloc, MyTimesheetsState>(
    'S03: HTTP 409 ConflictFailure khi phản hồi bảng công tự động tải lại revision mới nhất từ server',
    build: () {
      var calls = 0;
      when(
        () => getTimesheets(
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        calls++;
        return Result.success(
          TimesheetPage(
            items: [
              MonthlyTimesheet(
                id: 'ts1',
                period: '2026-11',
                totalWorkdays: calls == 1 ? 25 : 26,
                status: 'pending',
                version: calls == 1 ? 0 : 1,
                revision: calls == 1 ? 1 : 2,
              ),
            ],
            page: 1,
            hasMore: false,
            total: 1,
          ),
        );
      });
      when(
        () => respondTimesheet(
          id: any(named: 'id'),
          status: any(named: 'status'),
          note: any(named: 'note'),
          version: any(named: 'version'),
        ),
      ).thenAnswer((_) async => const Result.failure(ConflictFailure(code: 'STALE_VERSION')));
      return MyTimesheetsBloc(getMyTimesheets: getTimesheets, respondTimesheet: respondTimesheet);
    },
    act: (bloc) async {
      bloc.add(const MyTimesheetsLoaded());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TimesheetResponded(id: 'ts1', status: 'confirmed', note: '', version: 0));
    },
    verify: (bloc) {
      expect(bloc.state.items.first.version, 1);
      expect(bloc.state.items.first.revision, 2);
      expect(bloc.state.items.first.totalWorkdays, 26);
      expect(bloc.state.respondStatus, SubmitStatus.failure);
      expect(bloc.state.respondFailure, isA<ConflictFailure>());
      expect(bloc.state.respondFailure?.message, contains('phiên bản mới'));
    },
  );

  testWidgets('S01: TimekeepingRecordsList hiển thị chip nguồn chấm công đã Việt hóa', (tester) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: TimekeepingRecordsList(
            records: [
              TimekeepingRecord(id: '1', workDate: DateTime(2026, 12, 1), source: 'biometric'),
              TimekeepingRecord(id: '2', workDate: DateTime(2026, 12, 2), source: 'manual'),
              TimekeepingRecord(id: '3', workDate: DateTime(2026, 12, 3), source: 'correction'),
            ],
            lastUpdated: null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Máy chấm công'), findsOneWidget);
    expect(find.text('Thủ công'), findsOneWidget);
    expect(find.text('Điều chỉnh'), findsOneWidget);
  });

  testWidgets('S04: StaffTimekeepingMapper ánh xạ targetRoles và InternalNoticesView hiển thị phạm vi đối tượng', (
    tester,
  ) async {
    final mapped = StaffTimekeepingMapper.notice({
      '_id': 'n1',
      'title': 'Họp giao ban đầu tuần',
      'message': 'Đúng 07:30 tại phòng hội đồng',
      'category': 'meeting',
      'priority': 'high',
      'targetRoles': ['teacher', 'chef'],
    });
    expect(mapped.targetRoles, ['teacher', 'chef']);

    final noticesBloc = _MockNoticesBloc();
    when(() => noticesBloc.state).thenReturn(InternalNoticesState(status: LoadStatus.success, items: [mapped]));
    await tester.pumpWidget(
      _app(BlocProvider<InternalNoticesBloc>.value(value: noticesBloc, child: const InternalNoticesView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Giáo viên'), findsOneWidget);
    expect(find.text('Bếp / Dinh dưỡng'), findsOneWidget);
  });
}
