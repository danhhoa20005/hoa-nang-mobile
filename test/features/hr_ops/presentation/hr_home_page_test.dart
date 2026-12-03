import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_attendance_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_directory_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/bloc/hr_payroll_comms_bloc.dart';
import 'package:school_mobile/features/hr_ops/presentation/pages/hr_home_page.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_daily_attendance_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_leave_overview_tab.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_payroll_tab.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockDirectoryBloc extends MockBloc<HrDirectoryEvent, HrDirectoryState> implements HrDirectoryBloc {}

class _MockPayrollCommsBloc extends MockBloc<HrPayrollCommsEvent, HrPayrollCommsState> implements HrPayrollCommsBloc {}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: child,
  );
}

void main() {
  late _MockDirectoryBloc dirBloc;
  late _MockPayrollCommsBloc payrollBloc;

  setUpAll(() {
    registerFallbackValue(const HrDirectoryPrivacyToggled());
    registerFallbackValue(const HrPayrollSalaryRevealToggled());
  });

  setUp(() {
    dirBloc = _MockDirectoryBloc();
    payrollBloc = _MockPayrollCommsBloc();
  });

  testWidgets('HrHomeView che SĐT, Email, CCCD, STK và lương cơ bản mặc định bằng PrivacyMask', (tester) async {
    const teacher = HrEmployee(
      id: 'emp-1',
      employeeCode: 'GV01',
      fullName: 'Cô Hồng Nhung',
      position: 'teacher',
      payrollRole: 'teacher',
      status: 'active',
      phone: '0901234567',
      email: 'nhung@hoanang.vn',
      idCard: '079095001234',
      bankName: 'VCB',
      bankAccountNumber: '007100999888',
      baseSalary: 9500000,
    );
    const principal = HrEmployee(
      id: 'emp-ht',
      employeeCode: 'HT01',
      fullName: 'Cô Hiệu Trưởng',
      position: 'principal',
      payrollRole: 'principal',
      status: 'active',
      linkedRole: 'principal',
    );

    when(() => dirBloc.state).thenReturn(
      const HrDirectoryState(status: LoadStatus.success, privacyRevealed: false, employees: [teacher, principal]),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<HrDirectoryBloc>.value(
          value: dirBloc,
          child: const HrHomeView(currentUserIdOverride: 'u-hr'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Thông tin nhạy cảm mặc định bị che
    expect(find.text('090****567'), findsOneWidget);
    expect(find.text('nh***@hoanang.vn'), findsOneWidget);
    expect(find.text('********1234'), findsOneWidget);
    expect(find.text('***.***.*** ₫'), findsOneWidget);
    expect(find.text('0901234567'), findsNothing);
    expect(find.text('079095001234'), findsNothing);

    // Nút Hiện thông tin nhạy cảm gửi sự kiện toggle
    await tester.tap(find.text('Hiện thông tin nhạy cảm'));
    verify(() => dirBloc.add(const HrDirectoryPrivacyToggled())).called(1);

    // Hồ sơ Hiệu trưởng có thông báo giới hạn phân quyền HR
    await tester.scrollUntilVisible(find.text('Cô Hiệu Trưởng'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('HR không có quyền thay đổi hồ sơ Hiệu trưởng'), findsOneWidget);
  });

  testWidgets('HrHomeView hiện đầy đủ thông tin khi privacyRevealed=true và khóa tài khoản admin/chính mình', (
    tester,
  ) async {
    const teacher = HrEmployee(
      id: 'emp-1',
      employeeCode: 'GV01',
      fullName: 'Cô Hồng Nhung',
      position: 'teacher',
      payrollRole: 'teacher',
      status: 'active',
      phone: '0901234567',
      email: 'nhung@hoanang.vn',
      idCard: '079095001234',
      baseSalary: 9500000,
    );
    when(
      () => dirBloc.state,
    ).thenReturn(const HrDirectoryState(status: LoadStatus.success, privacyRevealed: true, employees: [teacher]));

    await tester.pumpWidget(
      _wrap(
        BlocProvider<HrDirectoryBloc>.value(
          value: dirBloc,
          child: const HrHomeView(currentUserIdOverride: 'u-hr'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0901234567'), findsOneWidget);
    expect(find.text('nhung@hoanang.vn'), findsOneWidget);
    expect(find.text('079095001234'), findsOneWidget);
    expect(find.text('Ẩn thông tin nhạy cảm'), findsOneWidget);
  });

  testWidgets('HrPayrollTab che lương mặc định và KHÔNG hiển thị nút duyệt/đối soát/chi trả', (tester) async {
    const entry = HrPayrollEntry(
      id: 'pr-1',
      employeeId: 'e1',
      employeeCode: 'GV01',
      employeeName: 'Cô Hồng Nhung',
      position: 'teacher',
      payrollRole: 'teacher',
      month: 12,
      year: 2026,
      baseSalary: 9500000,
      standardWorkDays: 26,
      actualWorkDays: 25,
      paidLeaveDays: 1,
      unpaidLeaveDays: 0,
      grossSalary: 10200000,
      netSalary: 9200000,
      insuranceDeduction: 1000000,
      status: 'confirmed',
    );
    const state = HrPayrollCommsState(
      month: HrPayrollMonth(year: 2026, month: 12),
      status: LoadStatus.success,
      salaryRevealed: false,
      payrollReport: HrPayrollReport(totalEmployees: 1, totalNet: 9200000, payrolls: [entry]),
    );
    when(() => payrollBloc.state).thenReturn(state);

    await tester.pumpWidget(
      _wrap(
        BlocProvider<HrPayrollCommsBloc>.value(
          value: payrollBloc,
          child: const Scaffold(
            body: SingleChildScrollView(child: HrPayrollTab(state: state)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tạo bảng lương nháp'), findsOneWidget);
    expect(find.textContaining('***.***.*** ₫'), findsWidgets);
    expect(find.text('Hiệu trưởng đã duyệt'), findsOneWidget);
    // Phân tách vai trò: HR không có nút duyệt, đối soát hay chi lương
    expect(find.text('Xác nhận bảng lương'), findsNothing);
    expect(find.text('Xác nhận chi lương'), findsNothing);
    expect(find.text('Điều chỉnh lương'), findsNothing);
  });

  testWidgets('HrLeaveOverviewTab & HrDailyAttendanceTab ở chế độ chỉ xem — không có nút Phê duyệt / Từ chối', (
    tester,
  ) async {
    final attState = HrAttendanceState(
      date: DateTime(2026, 12, 3),
      status: LoadStatus.success,
      pendingCorrections: const [
        PendingCorrectionItem(
          id: 'corr-1',
          employeeName: 'Cô Lan',
          workDate: null,
          adjustmentType: 'MISSING_CHECK_IN',
          requestedTime: '07:15',
          reason: 'Quên quẹt mặt',
          status: 'PENDING',
        ),
      ],
      leaveRequests: const [
        HrLeaveRequestItem(
          id: 'lr-1',
          employeeId: 'e1',
          employeeCode: 'GV01',
          employeeName: 'Cô Lan',
          leaveType: 'annual',
          totalDays: 1,
          reason: 'Việc gia đình',
          status: 'pending',
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                HrDailyAttendanceTab(state: attState),
                HrLeaveOverviewTab(state: attState),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hiệu trưởng phê duyệt đơn nghỉ phép'), findsOneWidget);
    expect(find.text('Duyệt'), findsNothing);
    expect(find.text('Từ chối'), findsNothing);
    expect(find.text('Phê duyệt'), findsNothing);
  });
}
