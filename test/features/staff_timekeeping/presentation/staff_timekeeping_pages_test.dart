import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/internal_notices_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_staffing_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timesheets_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/internal_notices_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/schedule_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/timekeeping_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/timesheets_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockTimekeepingBloc extends MockBloc<MyTimekeepingEvent, MyTimekeepingState> implements MyTimekeepingBloc {}

class _MockStaffingBloc extends MockBloc<MyStaffingEvent, MyStaffingState> implements MyStaffingBloc {}

class _MockTimesheetsBloc extends MockBloc<MyTimesheetsEvent, MyTimesheetsState> implements MyTimesheetsBloc {}

class _MockNoticesBloc extends MockBloc<InternalNoticesEvent, InternalNoticesState> implements InternalNoticesBloc {}

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: home,
);

void main() {
  testWidgets('TimekeepingView hiển thị lịch sử chấm công và nút gửi điều chỉnh', (tester) async {
    final bloc = _MockTimekeepingBloc();
    when(() => bloc.state).thenReturn(
      MyTimekeepingState(
        status: LoadStatus.success,
        data: MyTimekeepingData(
          records: [
            TimekeepingRecord(
              id: 'r1',
              workDate: DateTime(2026, 11, 28),
              workday: 1,
              status: 'present',
              finalized: true,
              shift: const TimekeepingShiftInfo(name: 'Ca sáng', startTime: '07:30', endTime: '17:00'),
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyTimekeepingBloc>.value(value: bloc, child: const TimekeepingView())));
    await tester.pumpAndSettle();

    expect(find.text('Chấm công của tôi'), findsOneWidget);
    expect(find.textContaining('Ca sáng'), findsOneWidget);
    expect(find.text('Gửi điều chỉnh công'), findsOneWidget);
  });

  testWidgets('ScheduleView hiển thị lớp phụ trách', (tester) async {
    final bloc = _MockStaffingBloc();
    when(() => bloc.state).thenReturn(
      MyStaffingState(
        status: LoadStatus.success,
        selectedDate: DateTime(2026, 11, 30),
        data: const MyStaffingData(
          date: '2026-11-30',
          classrooms: [
            StaffingClassroom(id: 'c1', name: 'Lớp Mầm 1', assignedNames: ['Cô Mai']),
          ],
        ),
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyStaffingBloc>.value(value: bloc, child: const ScheduleView())));
    await tester.pumpAndSettle();

    expect(find.text('Lớp Mầm 1'), findsOneWidget);
    expect(find.text('Cô Mai'), findsOneWidget);
  });

  testWidgets('TimesheetsView hiển thị nút xác nhận và phản hồi cho bảng công pending', (tester) async {
    final bloc = _MockTimesheetsBloc();
    when(() => bloc.state).thenReturn(
      const MyTimesheetsState(
        status: LoadStatus.success,
        items: [MonthlyTimesheet(id: 'ts1', period: '2026-10', totalWorkdays: 26, status: 'pending', version: 0)],
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyTimesheetsBloc>.value(value: bloc, child: const TimesheetsView())));
    await tester.pumpAndSettle();

    expect(find.text('Kỳ công 10/2026'), findsOneWidget);
    expect(find.text('Xác nhận đúng'), findsOneWidget);
    expect(find.text('Phản hồi sai lệch'), findsOneWidget);
  });

  testWidgets('InternalNoticesView hiển thị thông báo nội bộ và badge khẩn', (tester) async {
    final bloc = _MockNoticesBloc();
    when(() => bloc.state).thenReturn(
      const InternalNoticesState(
        status: LoadStatus.success,
        items: [
          InternalNotice(
            id: 'n1',
            title: 'Họp đầu tuần',
            message: 'Mời giáo viên họp lúc 12:15',
            category: 'meeting',
            priority: 'urgent',
            location: 'Phòng Hội đồng',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _app(BlocProvider<InternalNoticesBloc>.value(value: bloc, child: const InternalNoticesView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Họp đầu tuần'), findsOneWidget);
    expect(find.text('Khẩn'), findsOneWidget);
    expect(find.text('Phòng Hội đồng'), findsOneWidget);
  });

  testWidgets('DATA-03: TimekeepingView hiển thị đúng chip trạng thái absent/unknown, không báo xanh 1 công', (
    tester,
  ) async {
    final bloc = _MockTimekeepingBloc();
    when(() => bloc.state).thenReturn(
      MyTimekeepingState(
        status: LoadStatus.success,
        data: MyTimekeepingData(
          records: [
            TimekeepingRecord(id: 'r-abs', workDate: DateTime(2026, 11, 28), workday: 0, status: 'absent'),
            TimekeepingRecord(id: 'r-unk', workDate: DateTime(2026, 11, 29), workday: 0, status: 'weird_status'),
          ],
        ),
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyTimekeepingBloc>.value(value: bloc, child: const TimekeepingView())));
    await tester.pumpAndSettle();

    expect(find.text('Vắng'), findsOneWidget);
    expect(find.text('Không xác định'), findsOneWidget);
    expect(find.text('1 công'), findsNothing);
  });
}
