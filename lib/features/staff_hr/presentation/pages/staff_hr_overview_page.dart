import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_staff_leave_request_usecase.dart';
import '../../domain/usecases/get_my_payroll_usecase.dart';
import '../../domain/usecases/get_my_staff_leave_requests_usecase.dart';
import '../bloc/staff_hr_bloc.dart';
import '../bloc/staff_hr_event.dart';
import '../forms/staff_hr_overview_form.dart';

/// Trang Hồ sơ Nhân sự Cá nhân: Phiếu lương & Đơn nghỉ phép (`StaffHrOverviewPage`).
class StaffHrOverviewPage extends StatelessWidget {
  const StaffHrOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StaffHrBloc>(
      create: (ctx) => StaffHrBloc(
        getMyLeaveRequestsUseCase: ctx.read<GetMyStaffLeaveRequestsUseCase>(),
        createLeaveRequestUseCase: ctx.read<CreateStaffLeaveRequestUseCase>(),
        getMyPayrollUseCase: ctx.read<GetMyPayrollUseCase>(),
      )..add(const StaffHrOverviewRequested()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Nghỉ phép & Phiếu lương')),
        body: const SafeArea(child: StaffHrOverviewForm()),
      ),
    );
  }
}
