import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_staff_leave_request_usecase.dart';
import '../bloc/staff_hr_bloc.dart';
import '../forms/create_staff_leave_form.dart';

/// Trang tạo đơn xin nghỉ phép dành cho nhân sự (`CreateStaffLeavePage`).
class CreateStaffLeavePage extends StatelessWidget {
  const CreateStaffLeavePage({
    super.key,
    required this.employeeId,
    required this.employeeName,
  });

  final String employeeId;
  final String employeeName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StaffHrBloc>(
      create: (ctx) => StaffHrBloc(
        createLeaveRequestUseCase: ctx.read<CreateStaffLeaveRequestUseCase>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Tạo đơn xin nghỉ phép')),
        body: SafeArea(
          child: CreateStaffLeaveForm(
            employeeId: employeeId,
            employeeName: employeeName,
          ),
        ),
      ),
    );
  }
}
