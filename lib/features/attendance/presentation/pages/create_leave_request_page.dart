import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_leave_request_usecase.dart';
import '../bloc/leave_request/leave_request_bloc.dart';
import '../forms/create_leave_request_form.dart';

/// Trang Tạo đơn xin nghỉ học mới (`Page` — chỉ khởi tạo [LeaveRequestBloc] và bọc [CreateLeaveRequestForm]).
///
/// Tuân thủ nghiêm ngặt quy tắc `R03` và `R04` (≤ 90 dòng).
class CreateLeaveRequestPage extends StatelessWidget {
  const CreateLeaveRequestPage({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  /// Mã định danh của học sinh xin nghỉ.
  final String studentId;

  /// Họ và tên của học sinh xin nghỉ.
  final String studentName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LeaveRequestBloc>(
      create: (context) => LeaveRequestBloc(
        createLeaveRequestUseCase: context.read<CreateLeaveRequestUseCase>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Gửi đơn xin nghỉ học')),
        body: SafeArea(
          child: CreateLeaveRequestForm(
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
