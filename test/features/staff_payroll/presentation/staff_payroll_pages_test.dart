import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/my_payroll_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_list_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/payroll_page.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/staff_leave_form_page.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/staff_leave_list_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPayrollBloc extends MockBloc<MyPayrollEvent, MyPayrollState> implements MyPayrollBloc {}

class _MockLeaveListBloc extends MockBloc<StaffLeaveListEvent, StaffLeaveListState> implements StaffLeaveListBloc {}

class _MockLeaveFormBloc extends MockBloc<StaffLeaveFormEvent, StaffLeaveFormState> implements StaffLeaveFormBloc {}

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: home,
);

void main() {
  testWidgets('PayrollView hiển thị thực lĩnh, lương cơ bản và ngày công', (tester) async {
    final bloc = _MockPayrollBloc();
    when(() => bloc.state).thenReturn(
      const MyPayrollState(
        status: LoadStatus.success,
        month: 11,
        year: 2026,
        employee: StaffEmployeeInfo(id: 'e1', fullName: 'Cô Mai'),
        payroll: PayrollSlip(
          id: 'p1',
          month: 11,
          year: 2026,
          baseSalary: 9500000,
          netSalary: 11230000,
          actualWorkDays: 26,
          standardWorkDays: 26,
          status: 'paid',
          note: 'Bảng lương tháng 11/2026',
        ),
      ),
    );

    await tester.pumpWidget(_app(BlocProvider<MyPayrollBloc>.value(value: bloc, child: const PayrollView())));
    await tester.pumpAndSettle();

    expect(find.text('Tháng 11/2026'), findsOneWidget);
    expect(find.text('Đã chi trả'), findsOneWidget);
    expect(find.textContaining('26 / 26'), findsOneWidget);
  });

  testWidgets('StaffLeaveListView hiển thị danh sách đơn nghỉ phép', (tester) async {
    final bloc = _MockLeaveListBloc();
    when(() => bloc.state).thenReturn(
      StaffLeaveListState(
        status: LoadStatus.success,
        requests: [
          StaffLeaveRequest(
            id: 'lr1',
            leaveType: StaffLeaveType.annual,
            startDate: DateTime(2026, 12, 1),
            endDate: DateTime(2026, 12, 2),
            totalDays: 2,
            reason: 'Nghỉ phép năm cùng gia đình',
            status: 'pending',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _app(BlocProvider<StaffLeaveListBloc>.value(value: bloc, child: const StaffLeaveListView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Phép năm'), findsOneWidget);
    expect(find.text('Chờ duyệt'), findsOneWidget);
    expect(find.text('Nghỉ phép năm cùng gia đình'), findsOneWidget);
  });

  testWidgets('StaffLeaveFormView hiển thị chọn loại nghỉ và nút gửi đơn', (tester) async {
    final bloc = _MockLeaveFormBloc();
    when(() => bloc.state).thenReturn(
      const StaffLeaveFormState(
        employeeStatus: LoadStatus.success,
        employee: StaffEmployeeInfo(id: 'e1', fullName: 'Cô Mai'),
      ),
    );

    await tester.pumpWidget(
      _app(BlocProvider<StaffLeaveFormBloc>.value(value: bloc, child: const StaffLeaveFormView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Loại nghỉ phép'), findsOneWidget);
    expect(find.text('Gửi đơn nghỉ phép'), findsOneWidget);
  });
}
